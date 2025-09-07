#include "bv_log.h"
#include "l2c_api.h"
#include "dafny_utils.h"
#include "param_passing_utils.h"

//

template <>
struct get_default<CommonLib::BT__HDR > {
  static CommonLib::BT__HDR call() {
    return CommonLib::BT__HDR();
  }
};

namespace Types {
  template <>
  bool __default::is__someptr(dfy::BT__HDR__PTR p) {
    return (p) != (nullptr);
    // TODO: find a way of not duplicating the body, e.g. solve the recursion problem when we write:
    //return Types::__default::is__someptr<dfy::BT__HDR>(p);
  }
  
  template <>
  void Pointer__some<dfy::BT__HDR>::__ctor(dfy::BT__HDR elt)
  {
    (this)->derefptr = elt;
    // TODO: find a way of not duplicating the body, e.g. solve the recursion problem when we write:
    //return Types::__default::__ctor(elt);
  }
  
  template <>
  dfy::BT__HDR__PTR __default::someptr(dfy::BT__HDR elt) {
    dfy::BT__HDR__PTR p = nullptr;
    dfy::BT__HDR__PTR _nw0 = std::make_shared<Types::Pointer__some <dfy::BT__HDR> > ();
    _nw0->__ctor(elt);
    p = _nw0;
    return p;
    // TODO: find a way of not duplicating the body, e.g. solve the recursion problem when we write:
    //return Types::__default::someptr<dfy::BT__HDR>(elt);
  }
  
  template <>
  dfy::tL2CAP__LE__CFG__INFO__PTR0 __default::someptr(dfy::tL2CAP__LE__CFG__INFO0 elt) {
    dfy::tL2CAP__LE__CFG__INFO__PTR0 p = nullptr;
    dfy::tL2CAP__LE__CFG__INFO__PTR0 _nw0 = std::make_shared<Types::Pointer__some <dfy::tL2CAP__LE__CFG__INFO0> > ();
    _nw0->__ctor(elt);
    p = _nw0;
    return p;
    // TODO: find a way of not duplicating the body, e.g. solve the recursion problem when we write:
    //return Types::__default::someptr<dfy::tL2CAP__LE__CFG__INFO0>(elt);
  }
}

//

void bt_hdr_show_cxx(BT_HDR* header) {
  LOG_INFO("  event: %d", header->event);
  LOG_INFO("  len: %d", header->len);
  LOG_INFO("  offset: %d", header->offset);
  LOG_INFO("  layer_specific: %d", header->layer_specific);
  if (header->len > 0) {
    for (uint16_t i = 0; i < header->offset + header->len; ++i) {
      LOG_INFO("  data_ptr: %d", header->data[i]);
    }
  }
}

void bt_hdr_ptr_show_cxx(BT_HDR* header) {
  if (header == nullptr) {
    LOG_INFO("  ptr: null");
  } else {
    LOG_INFO("  ptr: some");
    bt_hdr_show_cxx(header);
  }
}

//

void bt_hdr0_show_dfy(dfy::BT__HDR0 header_dafny) {
  LOG_INFO("  event: %d", header_dafny.event);
  LOG_INFO("  len: %d", header_dafny.len);
  LOG_INFO("  offset: %d", header_dafny.offset);
  LOG_INFO("  layer_specific: %d", header_dafny.layer__specific);
  if (header_dafny.len > 0) {
    for (uint16_t i = 0; i < header_dafny.offset + header_dafny.len; ++i) {
      LOG_INFO("  data_ptr: %d", header_dafny.data__ptr.at(i));
    }
  }
}

void bt_hdr_show_dfy(dfy::BT__HDR header_dafny) {
  bt_hdr0_show_dfy(header_dafny->to__datatype());
}

void bt_hdr_ptr_show_dfy(dfy::BT__HDR__PTR header_dafny) {
  if (Types::__default::is__someptr <dfy::BT__HDR> (header_dafny)) {
    LOG_INFO("  ptr: some");
    bt_hdr_show_dfy(header_dafny->derefptr);
  } else {
    LOG_INFO("  ptr: null");
  }
}

//

void bt_hdr_init_cxx(BT_HDR* header_src, uint16_t data_size_src) {
  header_src->event = 11;
  header_src->len = 5;
  header_src->len = std::min(header_src->len, data_size_src);
  header_src->offset = header_src->len == 0? 777 : data_size_src - header_src->len;
  header_src->layer_specific = 44;

  for (uint16_t i = 0; i < data_size_src; ++i) {
    header_src->data[i] = static_cast<uint8_t>(i + 1);
  }
}

void bt_hdr_ptr_init_cxx(BT_HDR* header_src, uint16_t data_size_src) {
  if (header_src != nullptr) {
    bt_hdr_init_cxx(header_src, data_size_src);
  }
}

//

dfy::BT__HDR0 bt_hdr0_init_dfy(BT_HDR* header) {
  return CommonLib::BT__HDR0(header->event, header->len, header->offset,
                             header->layer_specific, array_of_bt_hdr(header));
}

dfy::BT__HDR bt_hdr_init_dfy(BT_HDR* header) {
  auto header_dfy = CommonLib::BT__HDR();
  header_dfy.from__datatype(bt_hdr0_init_dfy(header));
  return std::make_shared<CommonLib::BT__HDR>(header_dfy);
}

dfy::BT__HDR__PTR bt_hdr_ptr_init_dfy(BT_HDR* header) {
  if (header == nullptr) {
    return std::make_shared<Types::Pointer__some<dfy::BT__HDR>>();
  } else {
    return Types::__default::someptr <dfy::BT__HDR> (bt_hdr_init_dfy(header));
  }
}

//

dfy::tL2CAP__LE__CFG__INFO0 tl2cap_le_cfg_info0_init_dfy(tL2CAP_LE_CFG_INFO* peer_cfg) {
  return dfy::tL2CAP__LE__CFG__INFO0(peer_cfg->result, peer_cfg->mtu, peer_cfg->mps, peer_cfg->credits, 0);
}

dfy::tL2CAP__LE__CFG__INFO__PTR0 tl2cap_le_cfg_info_ptr0_init_dfy(tL2CAP_LE_CFG_INFO* peer_cfg) {
  if (peer_cfg == nullptr) {
    return std::make_shared<Types::Pointer__some<dfy::tL2CAP__LE__CFG__INFO0>>();
  } else {
    return Types::__default::someptr <dfy::tL2CAP__LE__CFG__INFO0> (tl2cap_le_cfg_info0_init_dfy(peer_cfg));
  }
}

//

void bt_hdr0_copy_cxx(dfy::BT__HDR0 header_src, BT_HDR* header_dst) {
  header_dst->event = header_src.event;
  header_dst->len = header_src.len;
  header_dst->offset = header_src.offset;
  header_dst->layer_specific = header_src.layer__specific;
  array_copy_full(header_src.data__ptr.sptr.get(), header_src.offset, header_src.len, header_dst->data);
}

void bt_hdr_copy_cxx(dfy::BT__HDR header_src, BT_HDR* header_dst) {
  bt_hdr0_copy_cxx(header_src->to__datatype(), header_dst);
}

void bt_hdr_ptr_copy_cxx(dfy::BT__HDR__PTR header_src, BT_HDR*& header_dst) {
  if (Types::__default::is__someptr <dfy::BT__HDR> (header_src)) {
    bt_hdr_copy_cxx(header_src->derefptr, header_dst);
  } else {
    header_dst = nullptr;
  }
}
