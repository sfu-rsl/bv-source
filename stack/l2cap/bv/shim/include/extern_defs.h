// The header to be included by the Dafny-generated source code

#include "bv_overrides.h"
#include "bv_types.h"

using Impl::Types::ConfigInfo;
using Impl::Types::LeConfigInfo;
using Impl::Types::CsmEvent;
using RawAddressW = opaque_types::RawAddress;
using BT_HDRW = opaque_types::BT_HDR;
using opaque_types::ExeCheckpoint;

using extern_types::NativeHandle;
using Impl::AbsTypes::ExternalHandle;

using std::shared_ptr;

template <typename T>
using Handle = ExternalHandle<shared_ptr<T>>;

namespace stack_extern {
void se_l2cu_release_ccb(Handle<CCB> h_ccb);

void se_l2cu_send_peer_connect_req(Handle<CCB> h_ccb);
void se_l2cu_reject_ble_connection(Handle<CCB> h_ccb, uint8_t remote_id,
                                   /* TODO */ uint8_t result);
void se_l2cu_send_peer_connect_rsp(Handle<CCB> h_ccb, uint16_t result,
                                   uint16_t status);

void se_l2cu_send_peer_disc_req(Handle<CCB> h_ccb);
void se_l2cu_send_peer_disc_rsp(Handle<LCB> h_lcb, uint16_t remote_id,
                                uint16_t local_cid, uint16_t remote_cid);
void se_l2cu_send_peer_credit_based_conn_res(Handle<CCB> h_ccb,
                                             Handle<CI> h_ci);

void se_l2cu_disconnect_chnl(Handle<CCB> h_ccb);

void se_l2cu_send_peer_config_rsp(Handle<CCB> h_ccb, Handle<CFG> h_cfg);
void se_l2cu_send_credit_based_reconfig_req(Handle<CCB> h_ccb,
                                            Handle<CFG_LE> le_cfg);
uint8_t se_l2cu_process_peer_cfg_req(Handle<CCB> h_ccb, Handle<CFG> h_cfg);
void se_l2cu_process_peer_cfg_rsp(Handle<CCB> h_ccb, Handle<CFG> h_cfg);

void se_l2c_link_adjust_allocation();

void se_l2cu_process_our_cfg_req_and_send_peer(Handle<CCB> h_ccb,
                                               Handle<CFG> h_cfg);
void se_l2cu_process_our_cfg_req_and_send_peer_from_our_cfg(Handle<CCB> h_ccb);
void se_l2cu_process_our_cfg_rsp(Handle<CCB> h_ccb, Handle<CFG> h_cfg);

tL2CAP_LE_RESULT_CODE se_l2ble_sec_access_req(RawAddressW bd_addr, uint16_t psm,
                                              bool is_originator,
                                              Handle<CCB> h_ccb);
tBTM_STATUS se_btm_sec_l2cap_access_req(RawAddressW bd_addr, uint16_t psm,
                                        bool is_originator, Handle<CCB> h_ccb);
void se_btm_sec_abort_access_req(RawAddressW bd_addr);

void se_l2cble_credit_based_conn_req(Handle<CCB> h_ccb);
void se_l2cble_credit_based_conn_res(Handle<CCB> h_ccb, uint16_t result);
void se_l2cble_send_peer_disc_req(Handle<CCB> h_ccb);
void se_l2cble_send_flow_control_credit(Handle<CCB> h_ccb, uint16_t credit);

void se_l2c_fcr_proc_tout(Handle<CCB> h_ccb);
void se_l2c_fcr_start_timer(Handle<CCB> h_ccb);
void se_l2c_fcr_adj_monitor_retran_timeout(Handle<CCB> h_ccb);
void se_l2c_fcr_proc_ack_tout(Handle<CCB> h_ccb);
bool se_l2c_fcr_chk_chan_modes(Handle<CCB> h_ccb);

void se_l2c_enqueue_peer_data(Handle<CCB> h_ccb, NativeHandle<BT_HDRW> p_data);

void se_alarm_set_on_mloop(Handle<CCB> h_ccb, uint64_t interval_ms);
void se_alarm_cancel(Handle<CCB> h_ccb);
void se_alarm_cancel_lcb(Handle<LCB> h_lcb);

bool se_BTM_SetLinkPolicyActiveMode(RawAddressW remote_bda);
void se_acl_disconnect_from_handle(Handle<CCB> h_ccb, uint8_t reason);
void se_btm_acl_notif_conn_collision(RawAddressW remote_bda);

void se_l2c_csm_osi_free(opaque_types::IgnorableData p_data);

bool se_xmit_hold_queue_is_empty(Handle<CCB> h_ccb);
void se_l2c_link_check_send_pkts_null(Handle<LCB> h_lcb, uint16_t local_cid);
}  // namespace stack_extern

namespace ptr_getters {
ExeCheckpoint CCB_exe_checkpoint(Handle<CCB> h_ccb);

uint16_t CCB_local_cid(Handle<CCB> h_ccb);
uint16_t CCB_remote_id(Handle<CCB> h_ccb);
bool CCB_connection_initiator(Handle<CCB> h_ccb);
bool CCB_ecoc(Handle<CCB> h_ccb);
uint8_t CCB_fcrb_num_tries(Handle<CCB> h_ccb);
bool CCB_fcrb_wait_ack(Handle<CCB> h_ccb);
uint16_t CCB_rcb_psm(Handle<CCB> h_ccb);
uint8_t CCB_rcb_ertm_info_preferred_mode(Handle<CCB> h_ccb);
uint16_t CCB_rcb_coc_cfg_credits(Handle<CCB> h_ccb);
uint8_t CCB_our_cfg_fcr_mode(Handle<CCB> h_ccb);
ConfigInfo CCB_copy_our_cfg(Handle<CCB> h_ccb);
uint8_t CCB_peer_cfg_fcr_mode(Handle<CCB> h_ccb);
uint8_t CCB_peer_cfg_fcr_max_transmit(Handle<CCB> h_ccb);

RawAddressW LCB_remote_bd_addr(Handle<LCB> h_lcb);
bool LCB_w4_info_rsp(Handle<LCB> h_lcb);
uint32_t LCB_peer_ext_fea(Handle<LCB> h_lcb);
tBT_TRANSPORT LCB_is_ble(Handle<LCB> h_lcb);
uint8_t LCB_pending_ecoc_conn_cnt(Handle<LCB> h_lcb);

ConfigInfo CFG_copy(Handle<CFG> h_cfg);
uint16_t CFG_flags(NativeHandle<shared_ptr<CFG>> native);
ConfigInfo CFG_copy(NativeHandle<shared_ptr<CFG>> native);

uint8_t CI_status(Handle<CI> h_ci);
uint16_t CI_l2cap_result(Handle<CI> h_ci);
uint16_t CI_l2cap_status(Handle<CI> h_ci);
uint16_t CI_remote_cid(Handle<CI> h_ci);
uint16_t CI_peer_mtu(Handle<CI> h_ci);
}  // namespace ptr_getters

namespace ptr_setters {
void CCB_update_our_cfg(Handle<CCB> h_ccb, ConfigInfo our_cfg);
void CCB_clear_cached_peer_cfg(Handle<CCB> h_ccb);
void CCB_remove_timeout_if_only_channel(Handle<CCB> h_ccb);
void CCB_init_le_coc_configs(Handle<CCB> h_ccb);

void CFG_update(NativeHandle<shared_ptr<CFG>> native, ConfigInfo cfg);
}  // namespace ptr_setters

namespace cb_callers {
void CCB_callback_ConfigInd(Handle<CCB> h_ccb, Handle<CFG> h_cfg);
void CCB_callback_DisconnectInd(Handle<CCB> h_ccb, bool should_ack);
void CCB_callback_DataInd_with_metrics(Handle<CCB> h_ccb,
                                       NativeHandle<BT_HDRW> p_buf);
void CCB_callback_Error(Handle<CCB> h_ccb, uint16_t error_code);
void CCB_callback_CreditBasedConnectInd(Handle<CCB> h_ccb);
void CCB_callback_CreditBasedConnectCfm(Handle<CCB> h_ccb, uint16_t peer_mtu,
                                        uint16_t result);
void CCB_callback_CreditBasedReconfigCompleted(Handle<CCB> h_ccb,
                                               bool is_local_cfg,
                                               Handle<CFG_LE> le_cfg);
}  // namespace cb_callers

namespace complexity_helpers {
void ch_l2c_csm_open_credit_based_conn(Handle<CCB> h_ccb, Handle<CI> h_ci);
void ch_l2c_csm_close_credit_based_conn(Handle<CCB> h_ccb, bool is_local);

void ch_l2c_csm_close_config_conn(Handle<CCB> h_lcb);

void ch_l2c_csm_config_fixed_data_ind(Handle<CCB> h_ccb,
                                      NativeHandle<BT_HDRW> p_data);

void ch_l2c_csm_indicate_credit_based_connection_open(Handle<CCB> h_ccb);
void ch_l2c_csm_indicate_connection_open(Handle<CCB> h_ccb);

shared_ptr<CFG> ch_l2c_csm_send_config_req_set_and_get_our_cfg(
    Handle<CCB> h_ccb);
shared_ptr<CFG> ch_l2c_csm_send_config_rsp_ok_get_cfg();

bool ch_is_ccb_destroyed(Handle<CCB> h_ccb);
CommonTypes::Option<CsmEvent> ch_CCB_maybe_single_event_since(Handle<CCB> h_ccb, ExeCheckpoint checkpoint);
}  // namespace complexity_helpers

namespace bv_logging {
using DafnyString = DafnySequence<char>;

// void l_log(Impl::External::Logging::LogLevel level, DafnyString message);
// #define l_log(LEVEL, MSG) \
// do { \
//   std::string msg = ToVerbatimString(message);  \
//   if (level.is_LogLevel_Debug()) {              \
//     LOG_DEBUG("%s", msg.c_str());               \
//   } else if (level.is_LogLevel_Info()) {        \
//     LOG_INFO("%s", msg.c_str());                \
//   } else if (level.is_LogLevel_Warn()) {        \
//     LOG_WARN("%s", msg.c_str());                \
//   } else if (level.is_LogLevel_Error()) {       \
//     LOG_ERROR("%s", msg.c_str());               \
//   }                                             \
// } while(0)

void l_log(DafnyString location, Impl::External::Logging::LogLevel level,
           DafnyString message);
DafnyString l_fmt_uint8(DafnyString format, uint8_t num);
DafnyString l_fmt_uint16(DafnyString format, uint16_t num);
DafnyString l_fmt_uint32(DafnyString format, uint32_t num);
}  // namespace bv_logging

namespace bv_common {
void c_assert(bool condition);
}  // namespace bv_common