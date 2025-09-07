// Connects types from both sides and overrides templates (post the_pro.h)

#pragma once

#include "bv_types.h"
#include "the_pro.h"

template <>
void sync_to_dafny(tL2C_CCB* p_ccb, CCB& ccb);
template <>
void sync_to_native(CCB& ccb, tL2C_CCB* p_ccb);

//////////// Specialization: ExternalHandle
namespace Impl::AbsTypes {
using extern_types::NativeHandle;
using std::shared_ptr;

template <>
struct ExternalHandle<shared_ptr<CCB>> {
  CCB* dfy;

  ExternalHandle(CCB* p) : dfy(p), native(p->handle) {}
  
  NativeUseSyncedScope<CCB, tL2C_CCB*> using_native() {
    return NativeUseSyncedScope<CCB, tL2C_CCB*>(*this->dfy, this->native);
  }

  tL2C_CCB* unsafe_access_native() {
    return this->native;
  }

  private:
    NativeHandle<shared_ptr<CCB>> native;
};

template <>
struct ExternalHandle<shared_ptr<LCB>> {
  NativeHandle<shared_ptr<LCB>> native;
  LCB* dfy;

  ExternalHandle(LCB* p) : native(p->handle), dfy(p) {}
};

template <>
struct ExternalHandle<shared_ptr<CI>> {
  NativeHandle<shared_ptr<CI>> native;
  CI* dfy;

  ExternalHandle(CI* p) : native(p->handle), dfy(p) {}
};

template <>
struct ExternalHandle<shared_ptr<CFG>> {
  NativeHandle<shared_ptr<CFG>> native;
  CFG* dfy;

  ExternalHandle(CFG* p) : native(p->handle), dfy(p) {}
};

template <>
struct ExternalHandle<shared_ptr<CFG_LE>> {
  NativeHandle<shared_ptr<CFG_LE>> native;
  CFG_LE* dfy;

  ExternalHandle(CFG_LE* p) : native(p->handle), dfy(p) {}
};
}  // namespace Impl::AbsTypes

namespace extern_types {
using Impl::AbsTypes::ExternalHandle;
template <typename T>
ExternalHandle<T> new_external_handle(typename T::element_type* p) {
  return ExternalHandle<T>(p);
}
}  // namespace extern_types