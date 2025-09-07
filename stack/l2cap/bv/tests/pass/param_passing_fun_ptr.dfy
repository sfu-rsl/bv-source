include "param_passing_utils.dfy"

module param_passing_fun_ptr {
  import opened NativeTypes
  import opened Types
  import opened CommonLib

  import opened param_passing_utils

  const LOG_TAG := "[param_passing_fun_ptr] "

  type voidptr = uint64

  datatype ConnectIndicatorCallback = ConnectIndicatorCallback(fnptr: voidptr)

  method {:extern "param_passing_fun_ptr_callback", "CallConnectIndicatorCallback"} CallConnectIndicatorCallback(
    cb: ConnectIndicatorCallback, addr: RawAddress, cid: uint16_t, psm: uint16_t, id: uint8_t)

  method TestCallingCallback(callback: ConnectIndicatorCallback) {
    CallConnectIndicatorCallback(callback, 0x1122334455, 10, 20, 30);
  }
}
