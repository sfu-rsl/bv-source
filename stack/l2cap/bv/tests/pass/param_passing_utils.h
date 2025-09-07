#pragma once

using namespace std::literals;
#include "the_pro.h"

namespace dfy {
  using BT__HDR0 = CommonLib::BT__HDR0;
  using BT__HDR = std::shared_ptr<CommonLib::BT__HDR>;
  using BT__HDR__PTR0 = std::shared_ptr<Types::Pointer__some<CommonLib::BT__HDR0>>;
  using BT__HDR__PTR = std::shared_ptr<Types::Pointer__some<std::shared_ptr<CommonLib::BT__HDR>>>;

  using tL2CAP__LE__CFG__INFO0 = CommonLib__L2cApi::tL2CAP__LE__CFG__INFO0;
  using tL2CAP__LE__CFG__INFO = std::shared_ptr<CommonLib__L2cApi::tL2CAP__LE__CFG__INFO>;
  using tL2CAP__LE__CFG__INFO__PTR0 = std::shared_ptr<Types::Pointer__some<CommonLib__L2cApi::tL2CAP__LE__CFG__INFO0>>;
  using tL2CAP__LE__CFG__INFO__PTR = std::shared_ptr<Types::Pointer__some<std::shared_ptr<CommonLib__L2cApi::tL2CAP__LE__CFG__INFO>>>;
}

void bt_hdr_show_cxx(BT_HDR* header);
void bt_hdr_ptr_show_cxx(BT_HDR* header);

void bt_hdr0_show_dfy(dfy::BT__HDR0 header_dafny);
void bt_hdr_show_dfy(dfy::BT__HDR header_dafny);
void bt_hdr_ptr_show_dfy(dfy::BT__HDR__PTR header_dafny);

void bt_hdr_init_cxx(BT_HDR* header_src, uint16_t data_size_src);
void bt_hdr_ptr_init_cxx(BT_HDR* header_src, uint16_t data_size_src);

dfy::BT__HDR0 bt_hdr0_init_dfy(BT_HDR* header);
dfy::BT__HDR bt_hdr_init_dfy(BT_HDR* header);
dfy::BT__HDR__PTR bt_hdr_ptr_init_dfy(BT_HDR* header);

dfy::tL2CAP__LE__CFG__INFO0 tl2cap_le_cfg_info0_init_dfy(tL2CAP_LE_CFG_INFO* peer_cfg);
dfy::tL2CAP__LE__CFG__INFO__PTR0 tl2cap_le_cfg_info_ptr0_init_dfy(tL2CAP_LE_CFG_INFO* peer_cfg);

void bt_hdr0_copy_cxx(dfy::BT__HDR0 header_src, BT_HDR* header_dst);
void bt_hdr_copy_cxx(dfy::BT__HDR header_src, BT_HDR* header_dst);
void bt_hdr_ptr_copy_cxx(dfy::BT__HDR__PTR header_src, BT_HDR*& header_dst);
