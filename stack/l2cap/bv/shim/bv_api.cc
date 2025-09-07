#include "bv_api.h"

#include "bv_config.h"
#include "bv_types.h"
#include "extern_defs.h"
#include "the_pro.h"

#define LOG_TAG "l2c_csm"
#include "osi/include/log.h"

using Impl::AbsTypes::DataPossibleView;
using Impl::AbsTypes::ExternalHandle;
using Impl::Types::CsmEvent;

using extern_types::NativeHandle;
using opaque_types::IgnorableData;

using std::make_shared;
using std::optional;
using std::shared_ptr;

#ifdef BV_DEBUG
#define DEBUG_ASSERT(...) ASSERT(__VA_ARGS__)
#else
#define DEBUG_ASSERT(...)
#endif

#define ASSERT_NOT_DESTROYED(ccb) \
  DEBUG_ASSERT(                   \
      !complexity_helpers::ch_is_ccb_destroyed(ccb->GetExternalHandle()))

#define ASSERT_NONNULL_LCB(ccb) \
  ASSERT(ccb->p__lcb__o != nullptr && ccb->p__lcb__o->handle.ptr != nullptr)

#define ASSERT_VIEW_AVAILABLE(data_view) \
  DEBUG_ASSERT(data_view.is_DataPossibleView_View())

// Duplication of what is found in generated_partial.cpp
template <typename T>
Impl::AbsTypes::DataPossibleView<T>::DataPossibleView() {
  DataPossibleView_Unavailable<T> COMPILER_result_subStruct;
  v = COMPILER_result_subStruct;
}

template <typename T>
CommonTypes::Option<T>::Option() {
  Option_None<T> COMPILER_result_subStruct;
  v = COMPILER_result_subStruct;
}

void bv_l2c_csm_closed(tL2C_CCB* p_ccb, tL2CEVT event, void* p_data) {
  if (p_ccb->p_rcb == NULL) {
    // LOG_ERROR("LCID: 0x%04x  st: CLOSED  evt: %s p_rcb == NULL",
    //           p_ccb->local_cid, l2c_csm_get_event_name(event));
    LOG_ERROR("LCID: 0x%04x  st: CLOSED  evt: %d p_rcb == NULL",
              p_ccb->local_cid, event);
    return;
  }

  auto ci_data_view = DataPossibleView<shared_ptr<CI>>();
  ci_data_view = DataPossibleView<shared_ptr<CI>>::create_Unavailable();
  if (event == L2CEVT_LP_CONNECT_CFM_NEG) {
    tL2C_CONN_INFO* p_ci = (tL2C_CONN_INFO*)p_data;
    ci_data_view = DataPossibleView<shared_ptr<CI>>::create_View(
        to_dafny<tL2C_CONN_INFO*, shared_ptr<CI>>(p_ci).value());
  }

  auto data_view = DataPossibleView<IgnorableData>();
  data_view = DataPossibleView<IgnorableData>::create_Unavailable();
  switch (event) {
    case L2CEVT_L2CAP_DATA:
    case L2CEVT_L2CA_DATA_WRITE: {
      data_view = DataPossibleView<IgnorableData>::create_View(
          to_dafny<void*, IgnorableData>(p_data).value());
      break;
    }
    default:
      break;
  }

  auto ccb = to_dafny<tL2C_CCB*, shared_ptr<CCB>>(p_ccb).value();
  auto dfy_event = to_dafny<tL2CEVT, CsmEvent>(event).value();

#pragma region Preconditions
  DEBUG_ASSERT(ccb->chnl__state.is_ChannelState_CST__CLOSED());
  ASSERT_NOT_DESTROYED(ccb);
  ASSERT_NONNULL_LCB(ccb);
  ASSERT(ccb->fcr__cfg__tries > 0);
  if ((dfy_event.is_CsmEvent_L2CEVT__LP__CONNECT__CFM__NEG()) && true) {
    ASSERT_VIEW_AVAILABLE(ci_data_view);
  }
  if ((dfy_event.is_CsmEvent_L2CEVT__L2CAP__DATA() ||
       dfy_event.is_CsmEvent_L2CEVT__L2CA__DATA__WRITE()) &&
      true) {
    ASSERT_VIEW_AVAILABLE(data_view);
  }
#pragma endregion

  Impl::Csm::Closed::__default::l2c__csm__closed(ccb, dfy_event, ci_data_view,
                                                 data_view);
  sync_to_native<CCB, tL2C_CCB*>(*ccb, p_ccb);
}

void bv_l2c_csm_orig_w4_sec_comp(tL2C_CCB* p_ccb, tL2CEVT event, void* p_data) {
  auto data_view = DataPossibleView<IgnorableData>();
  data_view = DataPossibleView<IgnorableData>::create_Unavailable();
  switch (event) {
    case L2CEVT_L2CAP_DATA:
    case L2CEVT_L2CA_DATA_WRITE: {
      data_view = DataPossibleView<IgnorableData>::create_View(
          to_dafny<void*, IgnorableData>(p_data).value());
      break;
    }
    default:
      break;
  }

  auto ccb = to_dafny<tL2C_CCB*, shared_ptr<CCB>>(p_ccb).value();
  auto dfy_event = to_dafny<tL2CEVT, CsmEvent>(event).value();

#pragma region Preconditions
  DEBUG_ASSERT(ccb->chnl__state.is_ChannelState_CST__ORIG__W4__SEC__COMP());
  ASSERT_NOT_DESTROYED(ccb);
  ASSERT_NONNULL_LCB(ccb);
  if ((dfy_event.is_CsmEvent_L2CEVT__L2CAP__DATA() ||
       dfy_event.is_CsmEvent_L2CEVT__L2CA__DATA__WRITE()) &&
      true) {
    ASSERT_VIEW_AVAILABLE(data_view);
  }
#pragma endregion

  Impl::Csm::OrigW4SecComp::__default::l2c__csm__orig__w4__sec__comp(
      ccb, dfy_event, data_view);
  sync_to_native<CCB, tL2C_CCB*>(*ccb, p_ccb);
}

void bv_l2c_csm_term_w4_sec_comp(tL2C_CCB* p_ccb, tL2CEVT event, void* p_data) {
  auto ci_data_view = DataPossibleView<shared_ptr<CI>>::create_Unavailable();
  if (event == L2CEVT_SEC_COMP_NEG) {
    tL2C_CONN_INFO* p_ci = (tL2C_CONN_INFO*)p_data;
    ci_data_view = DataPossibleView<shared_ptr<CI>>::create_View(
        to_dafny<tL2C_CONN_INFO*, shared_ptr<CI>>(p_ci).value());
  }

  auto data_view = DataPossibleView<IgnorableData>();
  data_view = DataPossibleView<IgnorableData>::create_Unavailable();
  switch (event) {
    case L2CEVT_L2CAP_DATA:
    case L2CEVT_L2CA_DATA_WRITE: {
      data_view = DataPossibleView<IgnorableData>::create_View(
          to_dafny<void*, IgnorableData>(p_data).value());
      break;
    }
    default:
      break;
  }

  auto ccb = to_dafny<tL2C_CCB*, shared_ptr<CCB>>(p_ccb).value();
  auto dfy_event = to_dafny<tL2CEVT, CsmEvent>(event).value();
  auto ci_status_opt = CommonTypes::Option<uint8_t>::create_None();

#pragma region Preconditions
  DEBUG_ASSERT(ccb->chnl__state.is_ChannelState_CST__TERM__W4__SEC__COMP());
  ASSERT_NOT_DESTROYED(ccb);
  ASSERT_NONNULL_LCB(ccb);
  if ((dfy_event.is_CsmEvent_L2CEVT__SEC__ACCESS() ||
       dfy_event.is_CsmEvent_L2CEVT__SEC__COMP__NEG() ||
       dfy_event.is_CsmEvent_L2CEVT__SEC__ACCESS__NEG()) &&
      true) {
    DEBUG_ASSERT(data_view.is_DataPossibleView_View() ||
                 ci_status_opt.is_Option_Some());
  }
  if ((dfy_event.is_CsmEvent_L2CEVT__L2CAP__DATA() ||
       dfy_event.is_CsmEvent_L2CEVT__L2CA__DATA__WRITE()) &&
      true) {
    ASSERT_VIEW_AVAILABLE(data_view);
  }
#pragma endregion

  Impl::Csm::TermW4SecComp::__default::l2c__csm__term__w4__sec__comp(
      ccb, dfy_event, ci_data_view, CommonTypes::Option<uint8_t>::create_None(),
      data_view);
  sync_to_native<CCB, tL2C_CCB*>(*ccb, p_ccb);
}

void bv_l2c_csm_w4_l2cap_connect_rsp(tL2C_CCB* p_ccb, tL2CEVT event,
                                     void* p_data) {
  auto ci_data_view = DataPossibleView<shared_ptr<CI>>::create_Unavailable();
  switch (event) {
    case L2CEVT_L2CAP_CONNECT_RSP:
    case L2CEVT_L2CAP_CONNECT_RSP_PND:
    case L2CEVT_L2CAP_CREDIT_BASED_CONNECT_RSP:
    case L2CEVT_L2CAP_CREDIT_BASED_CONNECT_RSP_NEG: {
      tL2C_CONN_INFO* p_ci = (tL2C_CONN_INFO*)p_data;
      ci_data_view = DataPossibleView<shared_ptr<CI>>::create_View(
          to_dafny<tL2C_CONN_INFO*, shared_ptr<CI>>(p_ci).value());
      break;
    }
    default:
      break;
  }

  auto data_view = DataPossibleView<IgnorableData>();
  data_view = DataPossibleView<IgnorableData>::create_Unavailable();
  switch (event) {
    case L2CEVT_L2CAP_DATA:
    case L2CEVT_L2CA_DATA_WRITE: {
      data_view = DataPossibleView<IgnorableData>::create_View(
          to_dafny<void*, IgnorableData>(p_data).value());
      break;
    }
    default:
      break;
  }

  auto ccb = to_dafny<tL2C_CCB*, shared_ptr<CCB>>(p_ccb).value();
  auto dfy_event = to_dafny<tL2CEVT, CsmEvent>(event).value();

#pragma region Preconditions
  DEBUG_ASSERT(ccb->chnl__state.is_ChannelState_CST__W4__L2CAP__CONNECT__RSP());
  ASSERT_NOT_DESTROYED(ccb);
  if (((dfy_event.is_CsmEvent_L2CEVT__L2CAP__CONNECT__RSP() ||
        dfy_event.is_CsmEvent_L2CEVT__L2CAP__CONNECT__RSP__PND() ||
        dfy_event.is_CsmEvent_L2CEVT__L2CAP__CONNECT__RSP__NEG() ||
        dfy_event.is_CsmEvent_L2CEVT__L2CAP__CREDIT__BASED__CONNECT__RSP() ||
        dfy_event
            .is_CsmEvent_L2CEVT__L2CAP__CREDIT__BASED__CONNECT__RSP__NEG() ||
        dfy_event.is_CsmEvent_L2CEVT__L2CAP__INFO__RSP() ||
        dfy_event.is_CsmEvent_L2CEVT__TIMEOUT()) &&
       true) ||
      (dfy_event.is_CsmEvent_L2CEVT__L2CA__DISCONNECT__REQ() &&
       ccb->remote__cid != 0)) {
    ASSERT_NONNULL_LCB(ccb);
  }
  if ((dfy_event.is_CsmEvent_L2CEVT__L2CAP__CONNECT__RSP() ||
       dfy_event.is_CsmEvent_L2CEVT__L2CAP__CONNECT__RSP__PND() ||
       dfy_event.is_CsmEvent_L2CEVT__L2CAP__CONNECT__RSP__NEG() ||
       dfy_event.is_CsmEvent_L2CEVT__L2CAP__CREDIT__BASED__CONNECT__RSP() ||
       dfy_event
           .is_CsmEvent_L2CEVT__L2CAP__CREDIT__BASED__CONNECT__RSP__NEG()) &&
      true) {
    ASSERT_VIEW_AVAILABLE(ci_data_view);
  }
  if ((dfy_event.is_CsmEvent_L2CEVT__L2CAP__DATA() ||
       dfy_event.is_CsmEvent_L2CEVT__L2CA__DATA__WRITE()) &&
      true) {
    ASSERT_VIEW_AVAILABLE(data_view);
  }
  if ((dfy_event.is_CsmEvent_L2CEVT__L2CAP__CREDIT__BASED__CONNECT__RSP() ||
       dfy_event
           .is_CsmEvent_L2CEVT__L2CAP__CREDIT__BASED__CONNECT__RSP__NEG()) &&
      true) {
    ASSERT(ccb->p__lcb__o->is__ble());
  }
#pragma endregion

  Impl::Csm::W4L2capConnectRsp::__default::l2c__csm__w4__l2cap__connect__rsp(
      ccb, dfy_event, ci_data_view, data_view);
  sync_to_native<CCB, tL2C_CCB*>(*ccb, p_ccb);
}

void bv_l2c_csm_w4_l2ca_connect_rsp(tL2C_CCB* p_ccb, tL2CEVT event,
                                    void* p_data) {
  auto ci_data_view = DataPossibleView<shared_ptr<CI>>::create_Unavailable();
  switch (event) {
    case L2CEVT_L2CA_CREDIT_BASED_CONNECT_RSP:
    case L2CEVT_L2CA_CONNECT_RSP_NEG:
    case L2CEVT_L2CA_CREDIT_BASED_CONNECT_RSP_NEG: {
      tL2C_CONN_INFO* p_ci = (tL2C_CONN_INFO*)p_data;
      ci_data_view = DataPossibleView<shared_ptr<CI>>::create_View(
          to_dafny<tL2C_CONN_INFO*, shared_ptr<CI>>(p_ci).value());
      break;
    }
    default:
      break;
  }

  auto data_view = DataPossibleView<IgnorableData>();
  data_view = DataPossibleView<IgnorableData>::create_Unavailable();
  switch (event) {
    case L2CEVT_L2CAP_DATA:
    case L2CEVT_L2CA_DATA_WRITE: {
      data_view = DataPossibleView<IgnorableData>::create_View(
          to_dafny<void*, IgnorableData>(p_data).value());
      break;
    }
    default:
      break;
  }

  auto ccb = to_dafny<tL2C_CCB*, shared_ptr<CCB>>(p_ccb).value();
  auto dfy_event = to_dafny<tL2CEVT, CsmEvent>(event).value();

#pragma region Preconditions
  DEBUG_ASSERT(ccb->chnl__state.is_ChannelState_CST__W4__L2CA__CONNECT__RSP());
  ASSERT_NOT_DESTROYED(ccb);
  if ((dfy_event.is_CsmEvent_L2CEVT__L2CA__CREDIT__BASED__CONNECT__RSP() ||
       dfy_event.is_CsmEvent_L2CEVT__L2CA__CREDIT__BASED__CONNECT__RSP__NEG() ||
       dfy_event.is_CsmEvent_L2CEVT__L2CA__CONNECT__RSP() ||
       dfy_event.is_CsmEvent_L2CEVT__L2CA__CONNECT__RSP__NEG() ||
       dfy_event.is_CsmEvent_L2CEVT__L2CAP__INFO__RSP() ||
       dfy_event.is_CsmEvent_L2CEVT__L2CA__DISCONNECT__REQ() ||
       dfy_event.is_CsmEvent_L2CEVT__TIMEOUT()) &&
      true) {
    ASSERT_NONNULL_LCB(ccb);
  }
  if ((dfy_event.is_CsmEvent_L2CEVT__L2CA__CREDIT__BASED__CONNECT__RSP() ||
       dfy_event.is_CsmEvent_L2CEVT__L2CA__CREDIT__BASED__CONNECT__RSP__NEG() ||
       dfy_event.is_CsmEvent_L2CEVT__L2CA__CONNECT__RSP__NEG()) &&
      true) {
    ASSERT_VIEW_AVAILABLE(ci_data_view);
  }
  if ((dfy_event.is_CsmEvent_L2CEVT__L2CAP__DATA() ||
       dfy_event.is_CsmEvent_L2CEVT__L2CA__DATA__WRITE()) &&
      true) {
    ASSERT_VIEW_AVAILABLE(data_view);
  }
  {
    auto ci_l2cap_result = [&ci_data_view]() {
      return ci_data_view.dtor_view()->l2cap__result();
    };
    if (dfy_event.is_CsmEvent_L2CEVT__L2CA__CONNECT__RSP() &&
        ci_data_view.is_DataPossibleView_View() &&
        ci_l2cap_result() != Impl::Constants::__default::L2CAP__CONN__OK) {
      ASSERT(ci_l2cap_result() ==
             Impl::Constants::__default::L2CAP__CONN__PENDING);
    } else if (dfy_event
                   .is_CsmEvent_L2CEVT__L2CA__CREDIT__BASED__CONNECT__RSP()) {
      ASSERT(ci_l2cap_result() == Impl::Constants::__default::L2CAP__CONN__OK);
    } else if (dfy_event.is_CsmEvent_L2CEVT__L2CA__CONNECT__RSP__NEG()) {
      ASSERT(ci_l2cap_result() != Impl::Constants::__default::L2CAP__CONN__OK &&
             ci_l2cap_result() !=
                 Impl::Constants::__default::L2CAP__CONN__PENDING);
    } else if (
        dfy_event
            .is_CsmEvent_L2CEVT__L2CA__CREDIT__BASED__CONNECT__RSP__NEG()) {
      ASSERT(ci_l2cap_result() != Impl::Constants::__default::L2CAP__CONN__OK);
    }
  }
  if (dfy_event.is_CsmEvent_L2CEVT__L2CAP__INFO__RSP() &&
      ccb->p__lcb__o->is__ble()) {
    ASSERT(ccb->fcr__cfg__tries > 0);
  }
#pragma endregion

  Impl::Csm::W4L2caConnectRsp::__default::l2c__csm__w4__l2ca__connect__rsp(
      ccb, dfy_event, ci_data_view, data_view);
  sync_to_native<CCB, tL2C_CCB*>(*ccb, p_ccb);
}

void bv_l2c_csm_config(tL2C_CCB* p_ccb, tL2CEVT event, void* p_data) {
  auto cfg_data_view = DataPossibleView<shared_ptr<CFG>>::create_Unavailable();
  switch (event) {
    case L2CEVT_L2CAP_CONFIG_REQ:
    case L2CEVT_L2CAP_CONFIG_RSP:
    case L2CEVT_L2CAP_CONFIG_RSP_NEG:
    case L2CEVT_L2CA_CONFIG_REQ:
    case L2CEVT_L2CA_CONFIG_RSP: {
      tL2CAP_CFG_INFO* p_cfg = (tL2CAP_CFG_INFO*)p_data;
      cfg_data_view = DataPossibleView<shared_ptr<CFG>>::create_View(
          to_dafny<tL2CAP_CFG_INFO*, shared_ptr<CFG>>(p_cfg).value());
      break;
    }
    default:
      break;
  }

  auto le_data_view =
      DataPossibleView<shared_ptr<CFG_LE>>::create_Unavailable();
  switch (event) {
    case L2CEVT_L2CAP_CREDIT_BASED_RECONFIG_REQ:
    case L2CEVT_L2CAP_CREDIT_BASED_RECONFIG_RSP:
    case L2CEVT_L2CA_CREDIT_BASED_RECONFIG_REQ: {
      tL2CAP_LE_CFG_INFO* p_cfg_le = (tL2CAP_LE_CFG_INFO*)p_data;
      le_data_view = DataPossibleView<shared_ptr<CFG_LE>>::create_View(
          to_dafny<tL2CAP_LE_CFG_INFO*, shared_ptr<CFG_LE>>(p_cfg_le).value());
      break;
    }
    default:
      break;
  }

  auto buf_data_view = DataPossibleView<
      NativeHandle<opaque_types::BT_HDR>>::create_Unavailable();
  switch (event) {
    case L2CEVT_L2CAP_DATA:
    case L2CEVT_L2CA_DATA_WRITE: {
      BT_HDR* p_buf = static_cast<BT_HDR*>(p_data);
      buf_data_view =
          DataPossibleView<NativeHandle<opaque_types::BT_HDR>>::create_View(
              to_dafny<BT_HDR*, NativeHandle<opaque_types::BT_HDR>>(p_buf)
                  .value());
      break;
    }
    default:
      break;
  }

  auto data_view = DataPossibleView<IgnorableData>();
  data_view = DataPossibleView<IgnorableData>::create_Unavailable();
  switch (event) {
    case L2CEVT_L2CA_DATA_WRITE: {
      if (p_ccb->config_done & OB_CFG_DONE) {
      } else {
        data_view = DataPossibleView<IgnorableData>::create_View(
            to_dafny<void*, IgnorableData>(p_data).value());
      }
      break;
    }
    default:
      break;
  }

  auto ccb = to_dafny<tL2C_CCB*, shared_ptr<CCB>>(p_ccb).value();
  auto dfy_event = to_dafny<tL2CEVT, CsmEvent>(event).value();

#pragma region Preconditions
  DEBUG_ASSERT(ccb->chnl__state.is_ChannelState_CST__CONFIG());
  ASSERT_NOT_DESTROYED(ccb);
  ASSERT_NONNULL_LCB(ccb);
  if ((dfy_event.is_CsmEvent_L2CEVT__L2CAP__CONFIG__REQ() ||
       dfy_event.is_CsmEvent_L2CEVT__L2CAP__CONFIG__RSP() ||
       dfy_event.is_CsmEvent_L2CEVT__L2CAP__CONFIG__RSP__NEG() ||
       dfy_event.is_CsmEvent_L2CEVT__L2CA__CONFIG__REQ() ||
       dfy_event.is_CsmEvent_L2CEVT__L2CA__CONFIG__RSP() ||
       dfy_event.is_CsmEvent_L2CEVT__L2CA__RECONFIG__RSP()) &&
      true) {
    ASSERT_VIEW_AVAILABLE(cfg_data_view);
  }
  if ((dfy_event.is_CsmEvent_L2CEVT__L2CAP__CREDIT__BASED__RECONFIG__REQ() ||
       dfy_event.is_CsmEvent_L2CEVT__L2CAP__CREDIT__BASED__RECONFIG__RSP() ||
       dfy_event.is_CsmEvent_L2CEVT__L2CA__CREDIT__BASED__RECONFIG__REQ()) &&
      true) {
    ASSERT_VIEW_AVAILABLE(le_data_view);
  }
  if ((dfy_event.is_CsmEvent_L2CEVT__L2CAP__DATA() ||
       dfy_event.is_CsmEvent_L2CEVT__L2CA__DATA__WRITE()) &&
      (ccb->config__done & 0x02) != 0) {
    ASSERT_VIEW_AVAILABLE(buf_data_view);
  }
  if (dfy_event.is_CsmEvent_L2CEVT__L2CAP__DATA()) {
    ASSERT_VIEW_AVAILABLE(buf_data_view);
  }
  if ((dfy_event.is_CsmEvent_L2CEVT__L2CA__DATA__WRITE()) &&
      (ccb->config__done & 0x02) != 0) {
    ASSERT_VIEW_AVAILABLE(data_view);
  }
  if (dfy_event.is_CsmEvent_L2CEVT__L2CAP__CONFIG__RSP__NEG()) {
    ASSERT(ccb->fcr__cfg__tries > 0);
  }
#pragma endregion

  Impl::Csm::Config::__default::l2c__csm__config(
      ccb, to_dafny<tL2CEVT, CsmEvent>(event).value(), cfg_data_view,
      le_data_view, buf_data_view, data_view);
  sync_to_native<CCB, tL2C_CCB*>(*ccb, p_ccb);
}

void bv_l2c_csm_open(tL2C_CCB* p_ccb, tL2CEVT event, void* p_data) {
  auto cfg_data_view = DataPossibleView<shared_ptr<CFG>>::create_Unavailable();
  switch (event) {
    case L2CEVT_L2CAP_CONFIG_REQ:
    /* case L2CEVT_L2CA_RECONFIG_RSP: */
    case L2CEVT_L2CA_CONFIG_RSP: {
      tL2CAP_CFG_INFO* p_cfg = (tL2CAP_CFG_INFO*)p_data;
      cfg_data_view = DataPossibleView<shared_ptr<CFG>>::create_View(
          to_dafny<tL2CAP_CFG_INFO*, shared_ptr<CFG>>(p_cfg).value());
      break;
    }
    default:
      break;
  }

  auto le_data_view =
      DataPossibleView<shared_ptr<CFG_LE>>::create_Unavailable();
  switch (event) {
    case L2CEVT_L2CAP_CREDIT_BASED_RECONFIG_REQ:
    case L2CEVT_L2CA_CREDIT_BASED_RECONFIG_REQ: {
      tL2CAP_LE_CFG_INFO* p_cfg_le = (tL2CAP_LE_CFG_INFO*)p_data;
      le_data_view = DataPossibleView<shared_ptr<CFG_LE>>::create_View(
          to_dafny<tL2CAP_LE_CFG_INFO*, shared_ptr<CFG_LE>>(p_cfg_le).value());
      break;
    }
    default:
      break;
  }

  auto buf_data_view = DataPossibleView<
      NativeHandle<opaque_types::BT_HDR>>::create_Unavailable();
  switch (event) {
    case L2CEVT_L2CAP_DATA:
    case L2CEVT_L2CA_DATA_WRITE: {
      BT_HDR* p_buf = static_cast<BT_HDR*>(p_data);
      buf_data_view =
          DataPossibleView<NativeHandle<opaque_types::BT_HDR>>::create_View(
              to_dafny<BT_HDR*, NativeHandle<opaque_types::BT_HDR>>(p_buf)
                  .value());
      break;
    }
    default:
      break;
  }

  auto credit_data_view = DataPossibleView<uint16_t>::create_Unavailable();
  switch (event) {
    case L2CEVT_L2CA_SEND_FLOW_CONTROL_CREDIT:
    case L2CEVT_L2CAP_RECV_FLOW_CONTROL_CREDIT: {
      BT_HDR* p_buf = static_cast<BT_HDR*>(p_data);
      credit_data_view =
          DataPossibleView<uint16_t>::create_View(*(uint16_t*)p_data);
      break;
    }
    default:
      break;
  }

  auto ccb = to_dafny<tL2C_CCB*, shared_ptr<CCB>>(p_ccb).value();
  auto dfy_event = to_dafny<tL2CEVT, CsmEvent>(event).value();

#pragma region Preconditions
  DEBUG_ASSERT(ccb->chnl__state.is_ChannelState_CST__OPEN());
  ASSERT_NOT_DESTROYED(ccb);
  ASSERT_NONNULL_LCB(ccb);
  if ((dfy_event.is_CsmEvent_L2CEVT__L2CAP__CONFIG__REQ() ||
       dfy_event.is_CsmEvent_L2CEVT__L2CA__CONFIG__RSP() ||
       dfy_event.is_CsmEvent_L2CEVT__L2CA__RECONFIG__RSP()) &&
      true) {
    ASSERT_VIEW_AVAILABLE(cfg_data_view);
  }
  if ((dfy_event.is_CsmEvent_L2CEVT__L2CAP__CREDIT__BASED__RECONFIG__REQ() ||
       dfy_event.is_CsmEvent_L2CEVT__L2CA__CREDIT__BASED__RECONFIG__REQ()) &&
      true) {
    ASSERT_VIEW_AVAILABLE(le_data_view);
  }
  if ((dfy_event.is_CsmEvent_L2CEVT__L2CAP__DATA() ||
       dfy_event.is_CsmEvent_L2CEVT__L2CA__DATA__WRITE()) &&
      true) {
    ASSERT_VIEW_AVAILABLE(buf_data_view);
  }
  if ((dfy_event.is_CsmEvent_L2CEVT__L2CA__SEND__FLOW__CONTROL__CREDIT() ||
       dfy_event.is_CsmEvent_L2CEVT__L2CAP__RECV__FLOW__CONTROL__CREDIT()) &&
      true) {
    ASSERT_VIEW_AVAILABLE(credit_data_view);
  }
  if ((dfy_event.is_CsmEvent_L2CEVT__L2CAP__CONFIG__REQ() ||
       dfy_event.is_CsmEvent_L2CEVT__L2CA__CONFIG__RSP()) &&
      true) {
    ASSERT((((ccb->config__done & ~IB_CFG_DONE) | IB_CFG_DONE) & OB_CFG_DONE) ==
           0);
  }
  DEBUG_ASSERT(ccb->fcrb__num__tries() < UINT8_MAX);
#pragma endregion

  Impl::Csm::Open::__default::l2c__csm__open(
      ccb, to_dafny<tL2CEVT, CsmEvent>(event).value(), cfg_data_view,
      le_data_view, buf_data_view, credit_data_view);
  sync_to_native<CCB, tL2C_CCB*>(*ccb, p_ccb);
}

void bv_l2c_csm_w4_l2cap_disconnect_rsp(tL2C_CCB* p_ccb, tL2CEVT event,
                                        void* p_data) {
  auto data_view = DataPossibleView<IgnorableData>();
  data_view = DataPossibleView<IgnorableData>::create_Unavailable();
  switch (event) {
    case L2CEVT_L2CAP_DATA:
    case L2CEVT_L2CA_DATA_WRITE: {
      data_view = DataPossibleView<IgnorableData>::create_View(
          to_dafny<void*, IgnorableData>(p_data).value());
      break;
    }
    default:
      break;
  }

  auto ccb = to_dafny<tL2C_CCB*, shared_ptr<CCB>>(p_ccb).value();
  auto dfy_event = to_dafny<tL2CEVT, CsmEvent>(event).value();

#pragma region Preconditions
  DEBUG_ASSERT(
      ccb->chnl__state.is_ChannelState_CST__W4__L2CAP__DISCONNECT__RSP());
  ASSERT_NOT_DESTROYED(ccb);
  ASSERT_NONNULL_LCB(ccb);
  if ((dfy_event.is_CsmEvent_L2CEVT__L2CAP__DATA() ||
       dfy_event.is_CsmEvent_L2CEVT__L2CA__DATA__WRITE()) &&
      true) {
    ASSERT_VIEW_AVAILABLE(data_view);
  }
#pragma endregion

  Impl::Csm::W4L2capDisconnectRsp::__default::
      l2c__csm__w4__l2cap__disconnect__rsp(ccb, dfy_event, data_view);
  sync_to_native<CCB, tL2C_CCB*>(*ccb, p_ccb);
}

void bv_l2c_csm_w4_l2ca_disconnect_rsp(tL2C_CCB* p_ccb, tL2CEVT event,
                                       void* p_data) {
  auto data_view = DataPossibleView<IgnorableData>();
  data_view = DataPossibleView<IgnorableData>::create_Unavailable();
  switch (event) {
    case L2CEVT_L2CAP_DATA:
    case L2CEVT_L2CA_DATA_WRITE: {
      data_view = DataPossibleView<IgnorableData>::create_View(
          to_dafny<void*, IgnorableData>(p_data).value());
      break;
    }
    default:
      break;
  }

  auto ccb = to_dafny<tL2C_CCB*, shared_ptr<CCB>>(p_ccb).value();
  auto dfy_event = to_dafny<tL2CEVT, CsmEvent>(event).value();

#pragma region Preconditions
  DEBUG_ASSERT(
      ccb->chnl__state.is_ChannelState_CST__W4__L2CA__DISCONNECT__RSP());
  ASSERT_NOT_DESTROYED(ccb);
  ASSERT_NONNULL_LCB(ccb);
  if ((dfy_event.is_CsmEvent_L2CEVT__L2CAP__DATA() ||
       dfy_event.is_CsmEvent_L2CEVT__L2CA__DATA__WRITE()) &&
      true) {
    ASSERT_VIEW_AVAILABLE(data_view);
  }
#pragma endregion

  Impl::Csm::W4L2caDisconnectRsp::__default::
      l2c__csm__w4__l2ca__disconnect__rsp(ccb, dfy_event, data_view);
  sync_to_native<CCB, tL2C_CCB*>(*ccb, p_ccb);
}
