#include "extern_defs.h"
#include "l2c_int.h"
#include "stack/btm/btm_sec.h"
#include "stack/include/acl_api.h"

#define LOG_TAG "l2c_csm"
#include "osi/include/log.h"

#define LOG_ENTRANCE()      \
  do {                      \
    LOG_VERBOSE("Entered"); \
  } while (0)

#define LOG_EXIT()           \
  do {                       \
    LOG_VERBOSE("Exiting"); \
  } while (0)

namespace stack_extern {
void se_l2cu_release_ccb(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  l2cu_release_ccb(h_ccb.using_native());
  LOG_EXIT();
  // TODO: Add assertion on unmodified fields
}

void se_l2cu_send_peer_connect_req(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  l2cu_send_peer_connect_req(h_ccb.using_native());
  LOG_EXIT();
}

void se_l2cu_reject_ble_connection(Handle<CCB> h_ccb, uint8_t remote_id,
                                   /* TODO */ uint8_t result) {
  LOG_ENTRANCE();
  l2cu_reject_ble_connection(h_ccb.using_native(), remote_id,
                             static_cast<tL2CAP_LE_RESULT_CODE>(result));
  LOG_EXIT();
}

void se_l2cu_send_peer_connect_rsp(Handle<CCB> h_ccb, uint16_t result,
                                   uint16_t status) {
  LOG_ENTRANCE();
  l2cu_send_peer_connect_rsp(h_ccb.using_native(), result, status);
  LOG_EXIT();
}

void se_l2cu_send_peer_disc_req(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  l2cu_send_peer_disc_req(h_ccb.using_native());
  LOG_EXIT();
}

void se_l2cu_send_peer_disc_rsp(Handle<LCB> h_lcb, uint16_t remote_id,
                                uint16_t local_cid, uint16_t remote_cid) {
  LOG_ENTRANCE();
  l2cu_send_peer_disc_rsp(h_lcb.native, remote_id, local_cid, remote_cid);
  LOG_EXIT();
}

void se_l2cu_send_peer_credit_based_conn_res(Handle<CCB> h_ccb,
                                             Handle<CI> h_ci) {
  LOG_ENTRANCE();
  l2cu_send_peer_credit_based_conn_res(h_ccb.using_native(), h_ci.native->lcids,
                                       h_ci.native->l2cap_result);
  LOG_EXIT();
}

void se_l2cu_disconnect_chnl(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  l2cu_disconnect_chnl(h_ccb.using_native());
}

void se_l2cu_send_peer_config_rsp(Handle<CCB> h_ccb, Handle<CFG> h_cfg) {
  LOG_ENTRANCE();
  l2cu_send_peer_config_rsp(h_ccb.using_native(), h_cfg.native);
  LOG_EXIT();
}

void se_l2cu_send_credit_based_reconfig_req(Handle<CCB> h_ccb,
                                            Handle<CFG_LE> le_cfg) {
  LOG_ENTRANCE();
  l2cu_send_credit_based_reconfig_req(h_ccb.using_native(), le_cfg.native);
  LOG_EXIT();
}

uint8_t se_l2cu_process_peer_cfg_req(Handle<CCB> h_ccb, Handle<CFG> h_cfg) {
  LOG_ENTRANCE();
  auto result = l2cu_process_peer_cfg_req(h_ccb.using_native(), h_cfg.native);
  LOG_EXIT();
  return result;
}

void se_l2cu_process_peer_cfg_rsp(Handle<CCB> h_ccb, Handle<CFG> h_cfg) {
  LOG_ENTRANCE();
  l2cu_process_peer_cfg_rsp(h_ccb.using_native(), h_cfg.native);
  LOG_EXIT();
}

void se_l2c_link_adjust_allocation() {
  LOG_ENTRANCE();
  l2c_link_adjust_allocation();
  LOG_EXIT();
}

void se_l2cu_process_our_cfg_req_and_send_peer(Handle<CCB> h_ccb,
                                               Handle<CFG> h_cfg) {
  LOG_ENTRANCE();
  auto p_ccb = h_ccb.using_native();
  l2cu_process_our_cfg_req(p_ccb, h_cfg.native);
  l2cu_send_peer_config_req(p_ccb, h_cfg.native);
  LOG_EXIT();
}

void se_l2cu_process_our_cfg_req_and_send_peer_from_our_cfg(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  auto p_ccb = h_ccb.using_native();
  l2cu_process_our_cfg_req(p_ccb, &p_ccb->our_cfg);
  l2cu_send_peer_config_req(p_ccb, &p_ccb->our_cfg);
  LOG_EXIT();
}

void se_l2cu_process_our_cfg_rsp(Handle<CCB> h_ccb, Handle<CFG> h_cfg) {
  LOG_ENTRANCE();
  l2cu_process_our_cfg_rsp(h_ccb.using_native(), h_cfg.native);
  LOG_EXIT();
}

tL2CAP_LE_RESULT_CODE se_l2ble_sec_access_req(RawAddressW bd_addr, uint16_t psm,
                                              bool is_originator,
                                              Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  auto result = l2ble_sec_access_req(bd_addr, psm, is_originator,
                                     &l2c_link_sec_comp2, h_ccb.using_native());
  LOG_EXIT();
  return result;
}

tBTM_STATUS se_btm_sec_l2cap_access_req(RawAddressW bd_addr, uint16_t psm,
                                        bool is_originator, Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  auto result = btm_sec_l2cap_access_req(
      bd_addr, psm, is_originator, &l2c_link_sec_comp, h_ccb.using_native());
  LOG_EXIT();
  return result;
}

void se_btm_sec_abort_access_req(RawAddressW bd_addr) {
  LOG_ENTRANCE();
  btm_sec_abort_access_req(bd_addr);
  LOG_EXIT();
}

void se_l2cble_credit_based_conn_req(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  l2cble_credit_based_conn_req(h_ccb.using_native());
  LOG_EXIT();
}

void se_l2cble_credit_based_conn_res(Handle<CCB> h_ccb, uint16_t result) {
  LOG_ENTRANCE();
  l2cble_credit_based_conn_res(h_ccb.using_native(), result);
  LOG_EXIT();
}

void se_l2cble_send_peer_disc_req(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  l2cble_send_peer_disc_req(h_ccb.using_native());
  LOG_EXIT();
}

void se_l2cble_send_flow_control_credit(Handle<CCB> h_ccb, uint16_t credit) {
  LOG_ENTRANCE();
  l2cble_send_flow_control_credit(h_ccb.using_native(), credit);
  LOG_EXIT();
}

void se_l2c_fcr_proc_tout(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  l2c_fcr_proc_tout(h_ccb.using_native());
  LOG_EXIT();
}
void se_l2c_fcr_start_timer(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  l2c_fcr_start_timer(h_ccb.using_native());
  LOG_EXIT();
}
void se_l2c_fcr_adj_monitor_retran_timeout(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  l2c_fcr_adj_monitor_retran_timeout(h_ccb.using_native());
  LOG_EXIT();
}

void se_l2c_fcr_proc_ack_tout(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  l2c_fcr_proc_ack_tout(h_ccb.using_native());
  LOG_EXIT();
}

bool se_l2c_fcr_chk_chan_modes(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  auto result = l2c_fcr_chk_chan_modes(h_ccb.using_native());
  LOG_EXIT();
  return result;
}

void se_l2c_enqueue_peer_data(Handle<CCB> h_ccb, NativeHandle<BT_HDRW> p_data) {
  LOG_ENTRANCE();
  l2c_enqueue_peer_data(h_ccb.using_native(), (BT_HDR*)(p_data));
  LOG_EXIT();
}

void se_alarm_set_on_mloop(Handle<CCB> h_ccb, uint64_t interval_ms) {
  LOG_ENTRANCE();
  alarm_set_on_mloop(h_ccb.using_native()->l2c_ccb_timer, interval_ms,
                     l2c_ccb_timer_timeout, h_ccb.using_native());
  LOG_EXIT();
}

void se_alarm_cancel(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  alarm_cancel(h_ccb.using_native()->l2c_ccb_timer);
  LOG_EXIT();
}

void se_alarm_cancel_lcb(Handle<LCB> h_lcb) {
  LOG_ENTRANCE();
  alarm_cancel(h_lcb.native->l2c_lcb_timer);
  LOG_EXIT();
}

void se_l2c_link_check_send_pkts(Handle<LCB> h_lcb, uint16_t local_cid) {
  LOG_ENTRANCE();
  l2c_link_check_send_pkts(h_lcb.native, local_cid, NULL);
  LOG_EXIT();
}

bool se_BTM_SetLinkPolicyActiveMode(RawAddressW remote_bda) {
  LOG_ENTRANCE();
  auto result = BTM_SetLinkPolicyActiveMode(remote_bda);
  LOG_EXIT();
  return result;
}

void se_acl_disconnect_from_handle(Handle<CCB> h_ccb, uint8_t reason) {
  LOG_ENTRANCE();
  auto p_ccb = h_ccb.using_native();
  acl_disconnect_from_handle(p_ccb->p_lcb->Handle(),
                             to_hci_status_code(reason));
  LOG_EXIT();
}

void se_btm_acl_notif_conn_collision(RawAddressW remote_bda) {
  LOG_ENTRANCE();
  btm_acl_notif_conn_collision(remote_bda);
  LOG_EXIT();
}

void se_l2c_csm_osi_free(opaque_types::IgnorableData p_data) {
  LOG_ENTRANCE();
  osi_free((void*)p_data);
  LOG_EXIT();
}

bool se_xmit_hold_queue_is_empty(Handle<CCB> h_ccb) {
  LOG_ENTRANCE();
  auto result = fixed_queue_is_empty(h_ccb.using_native()->xmit_hold_q);
  LOG_EXIT();
  return result;
}

void se_l2c_link_check_send_pkts_null(Handle<LCB> h_lcb, uint16_t local_cid) {
  LOG_ENTRANCE();
  l2c_link_check_send_pkts(h_lcb.native, local_cid, NULL);
  LOG_EXIT();
}

}  // namespace stack_extern
