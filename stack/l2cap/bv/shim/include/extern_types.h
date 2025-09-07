// Types that are expected by BV's Dafny code

#pragma once

#include "bt_types.h"
#include "l2c_int.h"
#include "types/raw_address.h"

namespace extern_types {
template <typename T>
struct NativeHandle;
template <typename T>
NativeHandle<T> get_NativeHandle_default() {
  return NativeHandle<T>();
}
}  // namespace extern_types

namespace opaque_types {
struct RawAddress {
  ::RawAddress addr;

  RawAddress() = default;
  RawAddress(const ::RawAddress& a) : addr(a) {}

  operator ::RawAddress() const { return addr; }
};

struct BT_HDR {
  ::BT_HDR header;

  BT_HDR() = default;
  BT_HDR(const ::BT_HDR& h) : header(h) {}

  operator ::BT_HDR() const { return header; }
};

struct IgnorableData {
  void* p_data;

  IgnorableData() = default;
  IgnorableData(void* ptr) : p_data(ptr) {}

  operator void*() const { return p_data; }
};

struct ExeCheckpoint {
  ::tL2CAP_CSM_STATS stats;
  ExeCheckpoint() = default;
  ExeCheckpoint(const ::tL2CAP_CSM_STATS& s) : stats(s) {}

  operator ::tL2CAP_CSM_STATS() const { return stats; }
};
}  // namespace opaque_types