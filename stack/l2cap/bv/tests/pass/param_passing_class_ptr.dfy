include "param_passing_utils.dfy"

module param_passing_class_ptr {
  import opened NativeTypes
  import opened Types
  import opened CommonLib

  import opened param_passing_utils

  const LOG_TAG := "[param_passing_class_ptr] "

  method test(header_src: Pointer<BT_HDR>, len_src: len, len_dst: len) returns (header_dst: Pointer<BT_HDR>)
    modifies match derefptr(header_src) {
               case Some(ref) => ref
               case None => null
             }
    requires well_formed_ptr(header_src)
    ensures header_src != null && len_src != len_null
            ==> well_formed_ptr_len(header_src, len_src)
    ensures well_formed_ptr_len(header_dst, len_dst)
  {
    if header_src == null {
      // print LOG_TAG, "During: (header_src == null)", "\n";
    } else {
      show(header_src.ref);
      if len_src == len_null {
        // print LOG_TAG, "During: (len_src == len_null)", "\n";
      } else {
        init_replace_ptr(header_src, len_src);
      }
    }
    header_dst := init_return_ptr(len_dst);
  }
}
