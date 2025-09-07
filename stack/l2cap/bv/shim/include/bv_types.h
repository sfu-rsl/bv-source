// Provides types from both sides and the connects them (pre the_pro.h)

#pragma once

#include "dafny_types.h"
#include "extern_types.h"
#include "l2c_int.h"

//////////// Specialization: NativeHandle
namespace extern_types {
using std::shared_ptr;

template <>
struct NativeHandle<shared_ptr<CCB>> {
  t_l2c_ccb* ptr;
  NativeHandle(t_l2c_ccb* p = nullptr) : ptr(p) {}
  t_l2c_ccb& operator*() { return *ptr; }
  t_l2c_ccb* operator->() { return ptr; }
  operator t_l2c_ccb*() { return ptr; }
};

template <>
struct NativeHandle<shared_ptr<LCB>> {
  t_l2c_linkcb* ptr;
  NativeHandle(t_l2c_linkcb* p = nullptr) : ptr(p) {}
  t_l2c_linkcb& operator*() { return *ptr; }
  t_l2c_linkcb* operator->() { return ptr; }
  operator t_l2c_linkcb*() { return ptr; }
};

template <>
struct NativeHandle<shared_ptr<CI>> {
  tL2C_CONN_INFO* ptr;
  NativeHandle(tL2C_CONN_INFO* p = nullptr) : ptr(p) {}
  tL2C_CONN_INFO& operator*() { return *ptr; }
  tL2C_CONN_INFO* operator->() { return ptr; }
  operator tL2C_CONN_INFO*() { return ptr; }
};

template <>
struct NativeHandle<shared_ptr<CFG>> {
  std::shared_ptr<tL2CAP_CFG_INFO> held_data;
  tL2CAP_CFG_INFO* ptr;
  NativeHandle(tL2CAP_CFG_INFO* p = nullptr) : held_data(nullptr), ptr(p) {}
  NativeHandle(tL2CAP_CFG_INFO& data)
      : held_data(std::make_shared<tL2CAP_CFG_INFO>(data)),
        ptr(held_data.get()) {}

  tL2CAP_CFG_INFO& operator*() { return *ptr; }
  tL2CAP_CFG_INFO* operator->() { return ptr; }
  operator tL2CAP_CFG_INFO*() { return ptr; }
};

template <>
struct NativeHandle<shared_ptr<CFG_LE>> {
  tL2CAP_LE_CFG_INFO* ptr;
  NativeHandle(tL2CAP_LE_CFG_INFO* p = nullptr) : ptr(p) {}
  tL2CAP_LE_CFG_INFO& operator*() { return *ptr; }
  tL2CAP_LE_CFG_INFO* operator->() { return ptr; }
  operator tL2CAP_LE_CFG_INFO*() { return ptr; }
};

template <>
struct NativeHandle<opaque_types::BT_HDR> {
  BT_HDR* ptr;
  NativeHandle(BT_HDR* p = nullptr) : ptr(p) {}
  BT_HDR& operator*() { return *ptr; }
  BT_HDR* operator->() { return ptr; }
  operator BT_HDR*() { return ptr; }
};
}  // namespace extern_types

//////////// Conversion: Definitions {

template <typename TDafny, typename TNative>
std::optional<TNative> to_native(TDafny entity);

template <typename TDafny, typename TNative>
void sync_to_native(TDafny& src, TNative dst);

template <typename TNative, typename TDafny>
std::optional<TDafny> to_dafny(TNative entity);

template <typename TNative, typename TDafny>
void sync_to_dafny(TNative src, TDafny& dst);

template <typename TDafny, typename TNative>
struct NativeUseSyncedScope {
  TDafny& dfy;
  TNative native;

  NativeUseSyncedScope(TDafny& dfy, TNative native) : dfy(dfy), native(native) {
    sync_to_native<TDafny, TNative>(this->dfy, this->native);
  }

  ~NativeUseSyncedScope() {
    sync_to_dafny<TNative, TDafny>(this->native, this->dfy);
  }

  TNative operator->() { return native; }
  operator TNative() { return native; }
};
//////////// } Conversion: Definitions
