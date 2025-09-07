include "../../src/NativeTypes.dfy"
include "../../src/Types.dfy"
include "../../src/CommonLib.dfy"


module param_passing_utils {

  import opened NativeTypes
  import opened Types
  import opened CommonLib

  const LOG_TAG := "[param_passing_utils] "

  ghost function well_formed0_raw(len : uint16_t, offset: uint16_t, data_ptr: array?<uint8>) : bool {
    len <= UINT16_MAX - offset
    && (len == 0 <==> data_ptr == null)
    && (data_ptr != null
        ==>
          data_ptr.Length == offset as int + len as int)
  }

  ghost function well_formed0_raw_len(data_ptr: array?<uint8>, len : uint16_t) : bool {
    if data_ptr == null then
      len == 0
    else
      data_ptr.Length == len as int
  }

  ghost function well_formed0(header: BT_HDR0) : bool {
    well_formed0_raw(header.len, header.offset, header.data_ptr)
  }

  ghost function well_formed(header: BT_HDR) : bool
    reads header`len
    reads header`offset
    reads header`data_ptr {
    well_formed0_raw(header.len, header.offset, header.data_ptr)
  }

  ghost function well_formed0_len(header: BT_HDR0, len: uint16_t) : bool {
    well_formed0(header)
    && well_formed0_raw_len(header.data_ptr, len)
  }

  ghost function well_formed_len(header: BT_HDR, len: uint16_t) : bool
    reads header`len
    reads header`offset
    reads header`data_ptr {
    well_formed(header)
    && well_formed0_raw_len(header.data_ptr, len)
  }

  method show0(header_src : BT_HDR0)
    requires well_formed0(header_src)
  {
    // print LOG_TAG, "During:", "\n";
    // print LOG_TAG, "  event: ", header_src.event, "\n";
    // print LOG_TAG, "  len: ", header_src.len, "\n";
    // print LOG_TAG, "  offset: ", header_src.offset, "\n";
    // print LOG_TAG, "  layer_specific: ", header_src.layer_specific, "\n";
    if header_src.len > 0 {
      var i := 0;
      while i < header_src.offset + header_src.len {
        // print LOG_TAG, "  data_ptr: ", header_src.data_ptr[i] as uint16_t, "\n";
        i := i + 1;
      }
    }
  }

  method show(header_src : BT_HDR)
    requires well_formed(header_src)
  {
    var header_src := header_src.to_datatype();
    show0(header_src);
  }

  method init0(len_dst: uint16_t) returns (header: BT_HDR0)
    ensures well_formed0_len(header, len_dst)
  {
    var offset : uint16_t;
    var len : uint16_t;
    var data_ptr : array?<uint8_t>;
    if len_dst > 0 {
      offset := 3;
      if len_dst <= offset {
        offset := len_dst - 1;
      }
      len := len_dst - offset;
      data_ptr := new uint8_t[len_dst];

      var i : uint16_t := len_dst;
      var cpt := 0;
      while i > 0 {
        i := i - 1;
        cpt := cpt % 0xF0 + 11;
        data_ptr[i] := cpt;
      }
    } else {
      offset := 10;
      len := 0;
      data_ptr := null;
    }
    header := BT_HDR (111,
                      len,
                      offset,
                      333,
                      data_ptr);
  }

  method init_return(len_dst: uint16_t) returns (header_dst: BT_HDR)
    ensures well_formed_len(header_dst, len_dst)
  {
    var header_dst0 := init0(len_dst);
    header_dst := new BT_HDR.from_datatype(header_dst0);
  }

  method init_replace(header_dst: BT_HDR, len_dst: uint16_t)
    modifies header_dst
    ensures well_formed_len(header_dst, len_dst)
  {
    var header_dst0 := init0(len_dst);
    header_dst.from_datatype0(header_dst0);
  }

  ghost function well_formed_ptr(ptr: Pointer<BT_HDR>) : bool
    reads ptr
    reads match derefptr(ptr) {
            case Some(ref) => ref
            case _ => null
          }
  {
    ptr == null
    || well_formed(ptr.ref)
  }

  datatype len = len (size: uint16_t)
               | len_null

  ghost function well_formed_ptr_len(ptr: Pointer<BT_HDR>, len: len) : bool
    reads ptr
    reads match derefptr(ptr) {
            case Some(ref) => ref
            case _ => null
          }
  {
    if ptr == null then
      len == len_null
    else
      len != len_null
      && well_formed_len(ptr.ref, len.size)
  }

  method init_return_ptr(len_dst: len) returns (header_dst: Pointer<BT_HDR>)
    ensures well_formed_ptr_len(header_dst, len_dst)
  {
    if len_dst == len_null {
      header_dst := null;
    } else {
      var bt_hdr := init_return(len_dst.size);
      header_dst := new Ref(bt_hdr);
    }
  }

  method init_replace_ptr(header_dst: Pointer<BT_HDR>, len_dst: len)
    modifies match derefptr(header_dst) {
               case Some(ref) => ref
               case _ => null
             }
    requires header_dst != null
    requires len_dst != len_null
    ensures well_formed_ptr_len(header_dst, len_dst)
  {
    if header_dst == null {
      // print LOG_TAG, "During: (ignoring creation of null pointer)", "\n";
    } else {
      init_replace(header_dst.ref, len_dst.size);
    }
  }

}
