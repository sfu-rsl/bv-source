#include "extern_defs.h"
#include "osi/include/allocator.h"

#define LOG_TAG "l2c_csm"
#include "osi/include/log.h"

#define LOG_ENTRANCE()      \
  do {                      \
    LOG_VERBOSE("Entered"); \
  } while (0)

namespace complexity_helpers {
void ch_l2c_csm_open_credit_based_conn(Handle<CCB> h_ccb, Handle<CI> h_ci) {
  LOG_ENTRANCE();
  auto p_ccb = h_ccb.using_native();
  tL2C_CONN_INFO* p_ci = h_ci.native;
  // Source:
  // l2c_csm.cc->l2c_csm_w4_l2ca_connect_rsp->L2CEVT_L2CA_CREDIT_BASED_CONNECT_RSP
  for (int i = 0; i < p_ccb->p_lcb->pending_ecoc_conn_cnt; i++) {
    uint16_t cid = p_ccb->p_lcb->pending_ecoc_connection_cids[i];
    tL2C_CCB* temp_p_ccb = l2cu_find_ccb_by_cid(p_ccb->p_lcb, cid);
    auto it = std::find(p_ci->lcids.begin(), p_ci->lcids.end(), cid);
    if (it != p_ci->lcids.end()) {
      temp_p_ccb->chnl_state = CST_OPEN;
    } else {
      l2cu_release_ccb(temp_p_ccb);
    }
  }
  p_ccb->p_lcb->pending_ecoc_conn_cnt = 0;
  memset(p_ccb->p_lcb->pending_ecoc_connection_cids, 0,
         L2CAP_CREDIT_BASED_MAX_CIDS);
}

void ch_l2c_csm_close_credit_based_conn(Handle<CCB> h_ccb, bool is_local) {
  LOG_ENTRANCE();
  auto p_ccb = h_ccb.using_native();
  if (is_local) {
    // Source:
    // l2c_csm.cc->l2c_csm_w4_l2ca_disconnect_rsp->L2CEVT_L2CA_CREDIT_BASED_CONNECT_RSP_NEG
    alarm_cancel(p_ccb->l2c_ccb_timer);
    for (int i = 0; i < p_ccb->p_lcb->pending_ecoc_conn_cnt; i++) {
      uint16_t cid = p_ccb->p_lcb->pending_ecoc_connection_cids[i];
      tL2C_CCB* temp_p_ccb = l2cu_find_ccb_by_cid(p_ccb->p_lcb, cid);
      l2cu_release_ccb(temp_p_ccb);
    }

    p_ccb->p_lcb->pending_ecoc_conn_cnt = 0;
    memset(p_ccb->p_lcb->pending_ecoc_connection_cids, 0,
           L2CAP_CREDIT_BASED_MAX_CIDS);
  } else {
    // Source: l2c_csm.cc->l2c_csm_w4_l2cap_connect_rsp->L2CEVT_TIMEOUT
    tL2C_LCB* p_lcb = p_ccb->p_lcb;
    for (int i = 0; i < p_lcb->pending_ecoc_conn_cnt; i++) {
      uint16_t cid = p_lcb->pending_ecoc_connection_cids[i];
      tL2C_CCB* temp_p_ccb = l2cu_find_ccb_by_cid(p_lcb, cid);
      LOG(WARNING) << __func__ << ": lcid= " << loghex(cid);
      (*p_ccb->p_rcb->api.pL2CA_Error_Cb)(p_ccb->local_cid, L2CAP_CONN_TIMEOUT);
      l2cu_release_ccb(temp_p_ccb);
    }
    p_lcb->pending_ecoc_conn_cnt = 0;
    memset(p_lcb->pending_ecoc_connection_cids, 0, L2CAP_CREDIT_BASED_MAX_CIDS);
  }
}

void ch_l2c_csm_close_config_conn(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  auto p_ccb = h_ccb.using_native();
  tL2C_CCB* temp_p_ccb;
  for (temp_p_ccb = p_ccb->p_lcb->ccb_queue.p_first_ccb; temp_p_ccb;
       temp_p_ccb = temp_p_ccb->p_next_ccb) {
    if ((temp_p_ccb->in_use) && (temp_p_ccb->reconfig_started)) {
      (*temp_p_ccb->p_rcb->api.pL2CA_DisconnectInd_Cb)(temp_p_ccb->local_cid,
                                                       false);
      l2cu_release_ccb(temp_p_ccb);
    }
  }
}

void ch_l2c_csm_config_fixed_data_ind(Handle<CCB> h_ccb,
                                      NativeHandle<BT_HDRW> p_data) {
  LOG_ENTRANCE();
  auto p_ccb = h_ccb.using_native();
  if (l2cb.fixed_reg[p_ccb->local_cid - L2CAP_FIRST_FIXED_CHNL]
          .pL2CA_FixedData_Cb != nullptr) {
    p_ccb->metrics.rx(((BT_HDR*)(p_data))->len);
    (*l2cb.fixed_reg[p_ccb->local_cid - L2CAP_FIRST_FIXED_CHNL]
          .pL2CA_FixedData_Cb)(p_ccb->local_cid, p_ccb->p_lcb->remote_bd_addr,
                               (BT_HDR*)(p_data));
  } else {
    if (p_data != nullptr) osi_free_and_reset((void**)&p_data.ptr);
  }
}

void ch_l2c_csm_indicate_credit_based_connection_open(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  tL2C_CCB* p_ccb = h_ccb.using_native();
  LOG_DEBUG("Calling CreditBasedConnect_Ind_Cb(), num of cids: %d",
            p_ccb->p_lcb->pending_ecoc_conn_cnt);
  std::vector<uint16_t> pending_cids;
  for (int i = 0; i < p_ccb->p_lcb->pending_ecoc_conn_cnt; i++) {
    uint16_t cid = p_ccb->p_lcb->pending_ecoc_connection_cids[i];
    if (cid != 0) pending_cids.push_back(cid);
  }

  (*p_ccb->p_rcb->api.pL2CA_CreditBasedConnectInd_Cb)(
      p_ccb->p_lcb->remote_bd_addr, pending_cids, p_ccb->p_rcb->psm,
      p_ccb->peer_cfg.mtu, p_ccb->remote_id);
}

void ch_l2c_csm_indicate_connection_open(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  tL2C_CCB* p_ccb = h_ccb.using_native();
  if (p_ccb->connection_initiator == L2CAP_INITIATOR_LOCAL) {
    (*p_ccb->p_rcb->api.pL2CA_ConnectCfm_Cb)(p_ccb->local_cid, L2CAP_CONN_OK);
  } else {
    (*p_ccb->p_rcb->api.pL2CA_ConnectInd_Cb)(
        p_ccb->p_lcb->remote_bd_addr, p_ccb->local_cid, p_ccb->p_rcb->psm,
        p_ccb->remote_id);
  }
  if (p_ccb->chnl_state == CST_OPEN && !p_ccb->p_lcb->is_transport_ble()) {
    (*p_ccb->p_rcb->api.pL2CA_ConfigCfm_Cb)(
        p_ccb->local_cid, p_ccb->connection_initiator, &p_ccb->peer_cfg);
  }
}

using Impl::AbsTypes::DataPossibleView;

shared_ptr<CFG> ch_l2c_csm_send_config_req_set_and_get_our_cfg(
    Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  // Source: l2c_csm.cc->l2c_csm_send_config_req
  tL2C_CCB* p_ccb = h_ccb.using_native();
  tL2CAP_CFG_INFO config{};
  config.mtu_present = true;
  config.mtu = p_ccb->p_rcb->my_mtu;
  p_ccb->max_rx_mtu = config.mtu;
  if (p_ccb->p_rcb->ertm_info.preferred_mode != L2CAP_FCR_BASIC_MODE) {
    config.fcr_present = true;
    config.fcr = kDefaultErtmOptions;
  }
  p_ccb->our_cfg = config;

  return to_dafny<tL2CAP_CFG_INFO*, shared_ptr<CFG>>(&p_ccb->our_cfg).value();
}
shared_ptr<CFG> ch_l2c_csm_send_config_rsp_ok_get_cfg() {
  LOG_ENTRANCE();
  // Source: l2c_csm.cc->l2c_csm_send_config_rsp
  tL2CAP_CFG_INFO config{};
  config.result = L2CAP_CFG_OK;

  return to_dafny<tL2CAP_CFG_INFO, shared_ptr<CFG>>(config).value();
}

bool ch_is_ccb_destroyed(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  return !h_ccb.using_native()->in_use;
}
}  // namespace complexity_helpers
namespace CommonTypes {

template <typename T>
struct Option;

template <>
Option<Impl::Types::CsmEvent>::Option() {
  Option_None<Impl::Types::CsmEvent> COMPILER_result_subStruct;
  v = COMPILER_result_subStruct;
}
}  // namespace CommonTypes
namespace complexity_helpers {
using CommonTypes::Option;
using Impl::Types::CsmEvent;

Option<CsmEvent> ch_CCB_maybe_single_event_since(Handle<CCB> h_ccb,
                                                 ExeCheckpoint checkpoint) {
                                                  LOG_ENTRANCE();
  auto& checkpoint_stats = checkpoint.stats;
  auto& current_stats = h_ccb.using_native()->csm_stats;
  auto diff = checkpoint_stats.total_events - current_stats.total_events;

  ASSERT_LOG(diff <= 1, "Expected at most one event to have happened.");

  if (diff == 0) {
    return Option<CsmEvent>::create_None();
  }

  uint16_t i = 0;
  for (; i < sizeof(current_stats.events); i++) {
    if (checkpoint_stats.events[i].occurrence <
        current_stats.events[i].occurrence) {
      break;
    }
  }

  if (i >= sizeof(current_stats.events)) {
    throw "Unexpected: Couldn't find the event.";
  }

  auto found_event = (tL2CEVT)i;
  LOG_DEBUG("Noticed event happened since the checkpoint: %d", found_event);

  auto event = to_dafny<tL2CEVT, CsmEvent>(found_event).value();
  return Option<CsmEvent>::create_Some(event);
}

}  // namespace complexity_helpers
