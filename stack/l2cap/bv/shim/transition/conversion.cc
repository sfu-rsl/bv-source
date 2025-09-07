#include "bv_types.h"
#include "the_pro.h"

#define LOG_TAG "l2c_csm"
#include "osi/include/log.h"

using Impl::Types::ChannelState;
using Impl::Types::CsmEvent;
using Impl::Types::ConfigInfo;
using Impl::Types::LeConfigInfo;

using extern_types::NativeHandle;

using std::make_shared;
using std::shared_ptr;
using std::optional;

template <>
optional<tL2C_CHNL_STATE> to_native(ChannelState state) {
  if (state.is_ChannelState_CST__CLOSED()) {
    return CST_CLOSED;
  } else if (state.is_ChannelState_CST__ORIG__W4__SEC__COMP()) {
    return CST_ORIG_W4_SEC_COMP;
  } else if (state.is_ChannelState_CST__TERM__W4__SEC__COMP()) {
    return CST_TERM_W4_SEC_COMP;
  } else if (state.is_ChannelState_CST__W4__L2CAP__CONNECT__RSP()) {
    return CST_W4_L2CAP_CONNECT_RSP;
  } else if (state.is_ChannelState_CST__W4__L2CA__CONNECT__RSP()) {
    return CST_W4_L2CA_CONNECT_RSP;
  } else if (state.is_ChannelState_CST__CONFIG()) {
    return CST_CONFIG;
  } else if (state.is_ChannelState_CST__OPEN()) {
    return CST_OPEN;
  } else if (state.is_ChannelState_CST__W4__L2CAP__DISCONNECT__RSP()) {
    return CST_W4_L2CAP_DISCONNECT_RSP;
  } else if (state.is_ChannelState_CST__W4__L2CA__DISCONNECT__RSP()) {
    return CST_W4_L2CA_DISCONNECT_RSP;
  } else {
    return std::nullopt;
  }
}

template <>
optional<ChannelState> to_dafny(tL2C_CHNL_STATE state) {
  switch (state) {
    case CST_CLOSED:
      return ChannelState::create_CST__CLOSED();

    case CST_ORIG_W4_SEC_COMP:
      return ChannelState::create_CST__ORIG__W4__SEC__COMP();

    case CST_TERM_W4_SEC_COMP:
      return ChannelState::create_CST__TERM__W4__SEC__COMP();

    case CST_W4_L2CAP_CONNECT_RSP:
      return ChannelState::create_CST__W4__L2CAP__CONNECT__RSP();

    case CST_W4_L2CA_CONNECT_RSP:
      return ChannelState::create_CST__W4__L2CA__CONNECT__RSP();

    case CST_CONFIG:
      return ChannelState::create_CST__CONFIG();

    case CST_OPEN:
      return ChannelState::create_CST__OPEN();

    case CST_W4_L2CAP_DISCONNECT_RSP:
      return ChannelState::create_CST__W4__L2CAP__DISCONNECT__RSP();

    case CST_W4_L2CA_DISCONNECT_RSP:
      return ChannelState::create_CST__W4__L2CA__DISCONNECT__RSP();
  }
}

template <>
optional<LeConfigInfo> to_dafny(tL2CAP_LE_CFG_INFO le_conn_cfg) {
  return LeConfigInfo(le_conn_cfg.credits);
}

template <>
void sync_to_native(LeConfigInfo& le_conn_cfg, tL2CAP_LE_CFG_INFO* p_le_conn_cfg) {
  p_le_conn_cfg->credits = le_conn_cfg.credits;
}

template <>
optional<shared_ptr<CFG_LE>> to_dafny(tL2CAP_LE_CFG_INFO* p_le_cfg) {
  if (!p_le_cfg) {
    return std::nullopt;
  }

  auto le_cfg = make_shared<CFG_LE>();
  le_cfg->__ctor(NativeHandle<shared_ptr<CFG_LE>>(p_le_cfg));

  return le_cfg;
}


template <>
optional<shared_ptr<CI>> to_dafny(tL2C_CONN_INFO* p_ci) {
  if (!p_ci) {
    return std::nullopt;
  }

  auto ci = make_shared<CI>();
  ci->__ctor(NativeHandle<shared_ptr<CI>>(p_ci));

  return ci;
}

template <>
optional<shared_ptr<CFG>> to_dafny(tL2CAP_CFG_INFO* p_cfg) {
  if (!p_cfg) {
    return std::nullopt;
  }

  auto cfg = make_shared<CFG>();
  cfg->__ctor(NativeHandle<shared_ptr<CFG>>(p_cfg));

  return cfg;
}

template <>
optional<shared_ptr<CFG>> to_dafny(tL2CAP_CFG_INFO d_cfg) {
  auto cfg = make_shared<CFG>();
  cfg->__ctor(NativeHandle<shared_ptr<CFG>>(d_cfg));

  return cfg;
}


template <>
optional<NativeHandle<opaque_types::BT_HDR>> to_dafny(BT_HDR* p_buf) {
  if (!p_buf) {
    return std::nullopt;
  }

  return NativeHandle<opaque_types::BT_HDR>(p_buf);
}

template <>
optional<opaque_types::IgnorableData> to_dafny(void* p_data) {
  return opaque_types::IgnorableData(p_data);
}

template <>
optional<CsmEvent> to_dafny(tL2CEVT event) {
  switch (event) {
    case L2CEVT_LP_CONNECT_CFM:
      return CsmEvent::create_L2CEVT__LP__CONNECT__CFM();
    case L2CEVT_LP_CONNECT_CFM_NEG:
      return CsmEvent::create_L2CEVT__LP__CONNECT__CFM__NEG();
    case L2CEVT_LP_CONNECT_IND:
      return CsmEvent::create_L2CEVT__LP__CONNECT__IND();
    case L2CEVT_LP_DISCONNECT_IND:
      return CsmEvent::create_L2CEVT__LP__DISCONNECT__IND();
    case L2CEVT_SEC_COMP:
      return CsmEvent::create_L2CEVT__SEC__COMP();
    case L2CEVT_SEC_COMP_NEG:
      return CsmEvent::create_L2CEVT__SEC__COMP__NEG();
    case L2CEVT_L2CAP_CONNECT_REQ:
      return CsmEvent::create_L2CEVT__L2CAP__CONNECT__REQ();
    case L2CEVT_L2CAP_CONNECT_RSP:
      return CsmEvent::create_L2CEVT__L2CAP__CONNECT__RSP();
    case L2CEVT_L2CAP_CONNECT_RSP_PND:
      return CsmEvent::create_L2CEVT__L2CAP__CONNECT__RSP__PND();
    case L2CEVT_L2CAP_CONNECT_RSP_NEG:
      return CsmEvent::create_L2CEVT__L2CAP__CONNECT__RSP__NEG();
    case L2CEVT_L2CAP_CONFIG_REQ:
      return CsmEvent::create_L2CEVT__L2CAP__CONFIG__REQ();
    case L2CEVT_L2CAP_CONFIG_RSP:
      return CsmEvent::create_L2CEVT__L2CAP__CONFIG__RSP();
    case L2CEVT_L2CAP_CONFIG_RSP_NEG:
      return CsmEvent::create_L2CEVT__L2CAP__CONFIG__RSP__NEG();
    case L2CEVT_L2CAP_DISCONNECT_REQ:
      return CsmEvent::create_L2CEVT__L2CAP__DISCONNECT__REQ();
    case L2CEVT_L2CAP_DISCONNECT_RSP:
      return CsmEvent::create_L2CEVT__L2CAP__DISCONNECT__RSP();
    case L2CEVT_L2CAP_INFO_RSP:
      return CsmEvent::create_L2CEVT__L2CAP__INFO__RSP();
    case L2CEVT_L2CAP_DATA:
      return CsmEvent::create_L2CEVT__L2CAP__DATA();
    case L2CEVT_L2CA_CONNECT_REQ:
      return CsmEvent::create_L2CEVT__L2CA__CONNECT__REQ();
    case L2CEVT_L2CA_CONNECT_RSP:
      return CsmEvent::create_L2CEVT__L2CA__CONNECT__RSP();
    case L2CEVT_L2CA_CONNECT_RSP_NEG:
      return CsmEvent::create_L2CEVT__L2CA__CONNECT__RSP__NEG();
    case L2CEVT_L2CA_CONFIG_REQ:
      return CsmEvent::create_L2CEVT__L2CA__CONFIG__REQ();
    case L2CEVT_L2CA_CONFIG_RSP:
      return CsmEvent::create_L2CEVT__L2CA__CONFIG__RSP();
    case L2CEVT_L2CA_DISCONNECT_REQ:
      return CsmEvent::create_L2CEVT__L2CA__DISCONNECT__REQ();
    case L2CEVT_L2CA_DISCONNECT_RSP:
      return CsmEvent::create_L2CEVT__L2CA__DISCONNECT__RSP();
    case L2CEVT_L2CA_DATA_READ:
      return CsmEvent::create_L2CEVT__L2CA__DATA__READ();
    case L2CEVT_L2CA_DATA_WRITE:
      return CsmEvent::create_L2CEVT__L2CA__DATA__WRITE();
    case L2CEVT_TIMEOUT:
      return CsmEvent::create_L2CEVT__TIMEOUT();
    case L2CEVT_SEC_RE_SEND_CMD:
      return CsmEvent::create_L2CEVT__SEC__RE__SEND__CMD();
    case L2CEVT_ACK_TIMEOUT:
      return CsmEvent::create_L2CEVT__ACK__TIMEOUT();
    case L2CEVT_L2CA_SEND_FLOW_CONTROL_CREDIT:
      return CsmEvent::create_L2CEVT__L2CA__SEND__FLOW__CONTROL__CREDIT();
    case L2CEVT_L2CAP_RECV_FLOW_CONTROL_CREDIT:
      return CsmEvent::create_L2CEVT__L2CAP__RECV__FLOW__CONTROL__CREDIT();
    case L2CEVT_L2CAP_CREDIT_BASED_CONNECT_REQ:
      return CsmEvent::create_L2CEVT__L2CAP__CREDIT__BASED__CONNECT__REQ();
    case L2CEVT_L2CAP_CREDIT_BASED_CONNECT_RSP:
      return CsmEvent::create_L2CEVT__L2CAP__CREDIT__BASED__CONNECT__RSP();
    case L2CEVT_L2CAP_CREDIT_BASED_CONNECT_RSP_NEG:
      return CsmEvent::create_L2CEVT__L2CAP__CREDIT__BASED__CONNECT__RSP__NEG();
    case L2CEVT_L2CAP_CREDIT_BASED_RECONFIG_REQ:
      return CsmEvent::create_L2CEVT__L2CAP__CREDIT__BASED__RECONFIG__REQ();
    case L2CEVT_L2CAP_CREDIT_BASED_RECONFIG_RSP:
      return CsmEvent::create_L2CEVT__L2CAP__CREDIT__BASED__RECONFIG__RSP();
    case L2CEVT_L2CA_CREDIT_BASED_CONNECT_REQ:
      return CsmEvent::create_L2CEVT__L2CA__CREDIT__BASED__CONNECT__REQ();
    case L2CEVT_L2CA_CREDIT_BASED_CONNECT_RSP:
      return CsmEvent::create_L2CEVT__L2CA__CREDIT__BASED__CONNECT__RSP();
    case L2CEVT_L2CA_CREDIT_BASED_CONNECT_RSP_NEG:
      return CsmEvent::create_L2CEVT__L2CA__CREDIT__BASED__CONNECT__RSP__NEG();
    case L2CEVT_L2CA_CREDIT_BASED_RECONFIG_REQ:
      return CsmEvent::create_L2CEVT__L2CA__CREDIT__BASED__RECONFIG__REQ();
  }
}

template <>
optional<shared_ptr<LCB>> to_dafny(t_l2c_linkcb* p_lcb) {
  if (!p_lcb) {
    // This case is special as we handle null lcb in Dafny.
    return shared_ptr<LCB>(nullptr);
  }

  auto lcb = make_shared<LCB>();
  lcb->__ctor(NativeHandle<shared_ptr<LCB>>(p_lcb));

  return lcb;
}


template <>
void sync_to_dafny(tL2C_CCB* p_ccb, CCB& ccb) {
  LOG_VERBOSE("syncing CCB to dafny");
  if (!p_ccb) {
    return;
  }

  ccb.handle = NativeHandle<shared_ptr<CCB>>(p_ccb);
  ccb.chnl__state =
      to_dafny<tL2C_CHNL_STATE, ChannelState>(p_ccb->chnl_state).value();
  ccb.peer__conn__cfg =
      to_dafny<tL2CAP_LE_CFG_INFO, LeConfigInfo>(p_ccb->peer_conn_cfg).value();
  ccb.remote__cid = p_ccb->remote_cid;
  ccb.config__done = p_ccb->config_done;
  ccb.remote__config__rsp__result = p_ccb->remote_config_rsp_result;
  ccb.flags = p_ccb->flags;
  ccb.fcr__cfg__tries = p_ccb->fcr_cfg_tries;
  ccb.p__lcb__o = to_dafny<t_l2c_linkcb*, shared_ptr<LCB>>(p_ccb->p_lcb).value();
}

template <>
void sync_to_native(CCB& ccb, tL2C_CCB* p_ccb) {
  LOG_VERBOSE("syncing CCB to native");

  if (!p_ccb) {
    return;
  }

  // TODO: Do assertion on the handle

  p_ccb->chnl_state = to_native<ChannelState, tL2C_CHNL_STATE>(ccb.chnl__state).value();
  sync_to_native<LeConfigInfo, tL2CAP_LE_CFG_INFO*>(ccb.peer__conn__cfg, &p_ccb->peer_conn_cfg);
  p_ccb->remote_cid = ccb.remote__cid;
  p_ccb->config_done = ccb.config__done;
  p_ccb->remote_config_rsp_result = ccb.remote__config__rsp__result;
  p_ccb->flags = ccb.flags;
  p_ccb->fcr_cfg_tries = ccb.fcr__cfg__tries;
}

template <>
optional<shared_ptr<CCB>> to_dafny(tL2C_CCB* p_ccb) {
  if (!p_ccb) {
    return std::nullopt;
  }

  auto ccb = make_shared<CCB>();
  sync_to_dafny(p_ccb, *ccb);

  return ccb;
}
