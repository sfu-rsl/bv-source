include "param_passing_utils.dfy"

module param_passing_class {
  import opened NativeTypes
  import opened Types
  import opened CommonLib

  import opened param_passing_utils

  const LOG_TAG := "[param_passing_class] "

  method test(header_src: BT_HDR, len_src: uint16_t, len_dst: uint16_t) returns (header_dst: BT_HDR)
    modifies header_src
    requires well_formed(header_src)
    ensures well_formed_len(header_src, len_src)
    ensures well_formed_len(header_dst, len_dst)
  {
    show(header_src);
    init_replace(header_src, len_src);
    header_dst := init_return(len_dst);
  }
}
