include "param_passing_utils.dfy"

module param_passing_datatype {
  import opened NativeTypes
  import opened Types
  import opened CommonLib

  import opened param_passing_utils

  const LOG_TAG := "[param_passing_datatype] "

  method test(header_src: BT_HDR0, len_dst: uint16_t) returns (header_dst: BT_HDR0)
    requires well_formed0(header_src)
    ensures well_formed0(header_dst)
    ensures
      header_dst.data_ptr != null
      ==>
        header_dst.data_ptr.Length == len_dst as int
  {
    show0(header_src);
    header_dst := init0(len_dst);
  }
}
