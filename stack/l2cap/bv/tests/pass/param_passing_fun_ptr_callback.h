#pragma once

namespace param_passing_fun_ptr_callback {

  typedef uint64_t bv_RawAddress;

  void CallConnectIndicatorCallback(param__passing__fun__ptr::ConnectIndicatorCallback cb,
                                    bv_RawAddress addr, uint16_t cid,
                                    uint16_t psm, uint8_t id);
  
}  // namespace param_passing_fun_ptr_callback
