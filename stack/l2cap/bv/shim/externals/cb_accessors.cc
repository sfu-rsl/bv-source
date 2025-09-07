#include "extern_defs.h"

#define LOG_TAG "l2c_csm"
#include "osi/include/log.h"

#define LOG_ENTRANCE()      \
  do {                      \
    LOG_VERBOSE("Entered"); \
  } while (0)

#define LOG_EXIT()          \
  do {                      \
    LOG_VERBOSE("Exiting"); \
  } while (0)

namespace ptr_getters {
ExeCheckpoint CCB_exe_checkpoint(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  return ExeCheckpoint(h_ccb.using_native()->csm_stats);
}
uint16_t CCB_local_cid(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  return h_ccb.using_native()->local_cid;
}

uint16_t CCB_remote_id(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  return h_ccb.using_native()->remote_id;
}

bool CCB_connection_initiator(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  return h_ccb.using_native()->connection_initiator;
}

bool CCB_ecoc(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  return h_ccb.using_native()->ecoc;
}

uint8_t CCB_fcrb_num_tries(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  return h_ccb.using_native()->fcrb.num_tries;
}

bool CCB_fcrb_wait_ack(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  return h_ccb.using_native()->fcrb.wait_ack;
}

uint16_t CCB_rcb_psm(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  return h_ccb.using_native()->p_rcb->psm;
}

uint8_t CCB_rcb_ertm_info_preferred_mode(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  return h_ccb.using_native()->p_rcb->ertm_info.preferred_mode;
}

uint16_t CCB_rcb_coc_cfg_credits(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  return h_ccb.using_native()->p_rcb->coc_cfg.credits;
}

uint8_t CCB_our_cfg_fcr_mode(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  return h_ccb.using_native()->our_cfg.fcr.mode;
}

ConfigInfo CCB_copy_our_cfg(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  tL2CAP_CFG_INFO* our_cfg = &h_ccb.using_native()->our_cfg;
  return ConfigInfo(
      our_cfg->result, our_cfg->mtu_present, our_cfg->mtu, our_cfg->fcr_present,
      Impl::Types::FcrOptions(our_cfg->fcr.mode, our_cfg->fcr.rtrans_tout,
                              our_cfg->fcr.mon_tout),
      our_cfg->ext_flow_spec_present);
}

uint8_t CCB_peer_cfg_fcr_mode(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  return h_ccb.using_native()->peer_cfg.fcr.mode;
}

uint8_t CCB_peer_cfg_fcr_max_transmit(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  return h_ccb.using_native()->our_cfg.fcr.max_transmit;
}

RawAddressW LCB_remote_bd_addr(Handle<LCB> h_lcb) {
  LOG_ENTRANCE();
  return RawAddressW(h_lcb.native->remote_bd_addr);
}

bool LCB_w4_info_rsp(Handle<LCB> h_lcb) {
  LOG_ENTRANCE();
  return h_lcb.native->w4_info_rsp;
}

uint32_t LCB_peer_ext_fea(Handle<LCB> h_lcb) {
  LOG_ENTRANCE();
  return h_lcb.native->peer_ext_fea;
}

tBT_TRANSPORT LCB_is_ble(Handle<LCB> h_lcb) {
  LOG_ENTRANCE();
  return h_lcb.native->transport == BT_TRANSPORT_LE;
}

uint8_t LCB_pending_ecoc_conn_cnt(Handle<LCB> h_lcb) {
  LOG_ENTRANCE();
  return h_lcb.native->pending_ecoc_conn_cnt;
}

uint8_t CI_status(Handle<CI> h_ci) {
  LOG_ENTRANCE();
  return h_ci.native->status;
}

uint16_t CI_l2cap_result(Handle<CI> h_ci) {
  LOG_ENTRANCE();
  return h_ci.native->l2cap_result;
}

uint16_t CI_l2cap_status(Handle<CI> h_ci) {
  LOG_ENTRANCE();
  return h_ci.native->l2cap_status;
}

uint16_t CI_remote_cid(Handle<CI> h_ci) {
  LOG_ENTRANCE();
  return h_ci.native->remote_cid;
}

uint16_t CI_peer_mtu(Handle<CI> h_ci) {
  LOG_ENTRANCE();
  return h_ci.native->peer_mtu;
}

uint16_t CFG_flags(NativeHandle<shared_ptr<CFG>> native) {
  LOG_ENTRANCE();
  return native->flags;
}

ConfigInfo CFG_copy(NativeHandle<shared_ptr<CFG>> native) {
  LOG_ENTRANCE();
  // FIXME: Duplicate code
  tL2CAP_CFG_INFO* src = native;
  ConfigInfo cfg;
  cfg.result = src->result;
  cfg.mtu__present = src->mtu_present;
  cfg.mtu = src->mtu;
  cfg.fcr__present = src->fcr_present;
  cfg.fcr.mode = src->fcr.mode;
  cfg.fcr.rtrans__tout = src->fcr.rtrans_tout;
  cfg.fcr.mon__tout = src->fcr.mon_tout;
  cfg.ext__flow__spec__present = src->ext_flow_spec_present;
  return cfg;
}
}  // namespace ptr_getters

namespace ptr_setters {
void CCB_update_our_cfg(Handle<CCB> h_ccb, ConfigInfo our_cfg) {
  LOG_ENTRANCE();
  tL2CAP_CFG_INFO* dst = &h_ccb.using_native()->our_cfg;
  dst->result = our_cfg.result;
  dst->mtu_present = our_cfg.mtu__present;
  dst->mtu = our_cfg.mtu;
  dst->fcr_present = our_cfg.fcr__present;
  dst->fcr.mode = our_cfg.fcr.mode;
  dst->fcr.rtrans_tout = our_cfg.fcr.rtrans__tout;
  dst->fcr.mon_tout = our_cfg.fcr.mon__tout;
  dst->ext_flow_spec_present = our_cfg.ext__flow__spec__present;
}

void CCB_clear_cached_peer_cfg(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  tL2C_CCB* p_ccb = h_ccb.using_native();
  p_ccb->peer_cfg.mtu_present = false;
  p_ccb->peer_cfg.flush_to_present = false;
  p_ccb->peer_cfg.qos_present = false;
}

void CCB_remove_timeout_if_only_channel(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  tL2C_CCB* p_ccb = h_ccb.using_native();
  if ((p_ccb == p_ccb->p_lcb->ccb_queue.p_first_ccb) &&
      (p_ccb == p_ccb->p_lcb->ccb_queue.p_last_ccb)) {
    p_ccb->p_lcb->idle_timeout = 0;
  }
}

void CCB_init_le_coc_configs(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  tL2C_CCB* p_ccb = h_ccb.using_native();
  p_ccb->local_conn_cfg = p_ccb->p_rcb->coc_cfg;
  p_ccb->remote_credit_count = p_ccb->p_rcb->coc_cfg.credits;
}

void CFG_update(NativeHandle<shared_ptr<CFG>> native, ConfigInfo cfg) {
  LOG_ENTRANCE();
  // FIXME: Duplicate code
  tL2CAP_CFG_INFO* dst = native;
  dst->result = cfg.result;
  dst->mtu_present = cfg.mtu__present;
  dst->mtu = cfg.mtu;
  dst->fcr_present = cfg.fcr__present;
  dst->fcr.mode = cfg.fcr.mode;
  dst->fcr.rtrans_tout = cfg.fcr.rtrans__tout;
  dst->fcr.mon_tout = cfg.fcr.mon__tout;
  dst->ext_flow_spec_present = cfg.ext__flow__spec__present;
}
}  // namespace ptr_setters

namespace cb_callers {
void CCB_callback_ConfigInd(Handle<CCB> h_ccb, Handle<CFG> h_cfg) {
  LOG_ENTRANCE();
  (h_ccb.using_native()->p_rcb->api.pL2CA_ConfigInd_Cb)(
      h_ccb.using_native()->local_cid, h_cfg.native);
  LOG_EXIT();
}

void CCB_callback_DisconnectInd(Handle<CCB> h_ccb, bool should_ack) {
  LOG_ENTRANCE();
  (h_ccb.using_native()->p_rcb->api.pL2CA_DisconnectInd_Cb)(
      h_ccb.using_native()->local_cid, should_ack);
  LOG_EXIT();
}

void CCB_callback_DataInd_with_metrics(Handle<CCB> h_ccb,
                                       NativeHandle<BT_HDRW> p_buf) {
  LOG_ENTRANCE();
  auto p_ccb = h_ccb.using_native();
  auto p_data = (BT_HDR*)(p_buf);
  if ((p_ccb->p_rcb) && (p_ccb->p_rcb->api.pL2CA_DataInd_Cb) && p_buf) {
    if (p_data) p_ccb->metrics.rx(static_cast<BT_HDR*>(p_data)->len);
    (p_ccb->p_rcb->api.pL2CA_DataInd_Cb)(p_ccb->local_cid, (BT_HDR*)(p_data));
  }
  LOG_EXIT();
}

void CCB_callback_Error(Handle<CCB> h_ccb, uint16_t error_code) {
  LOG_ENTRANCE();
  (h_ccb.using_native()->p_rcb->api.pL2CA_Error_Cb)(
      h_ccb.using_native()->local_cid, error_code);
  LOG_EXIT();
}

void CCB_callback_CreditBasedConnectCfm(Handle<CCB> h_ccb, uint16_t peer_mtu,
                                        uint16_t result) {
  LOG_ENTRANCE();
  (h_ccb.using_native()->p_rcb->api.pL2CA_CreditBasedConnectCfm_Cb)(
      h_ccb.using_native()->p_lcb->remote_bd_addr,
      h_ccb.using_native()->local_cid, peer_mtu, result);
  LOG_EXIT();
}

void CCB_callback_CreditBasedReconfigCompleted(Handle<CCB> h_ccb,
                                               bool is_local_cfg,
                                               Handle<CFG_LE> h_le_cfg) {
  LOG_ENTRANCE();
  (h_ccb.using_native()->p_rcb->api.pL2CA_CreditBasedReconfigCompleted_Cb)(
      h_ccb.using_native()->p_lcb->remote_bd_addr,
      h_ccb.using_native()->local_cid, is_local_cfg, h_le_cfg.native);
  LOG_EXIT();
}
}  // namespace cb_callers