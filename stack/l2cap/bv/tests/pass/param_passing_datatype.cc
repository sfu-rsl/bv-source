#include "bv_log.h"
#include "l2c_api.h"
#include "dafny_utils.h"
#include "osi/include/allocator.h"
#include "param_passing_utils.h"

namespace param_passing_datatype {

  void test_dfy(BT_HDR* header_src, BT_HDR* header_dst, uint16_t len_dst) {
    CommonLib::BT__HDR0 header_dafny = bt_hdr0_init_dfy(header_src);
  
    LOG_INFO("Before (dfy):");
    bt_hdr0_show_dfy(header_dafny);
    
    header_dafny = param__passing__datatype::__default::test(header_dafny, len_dst);
  
    LOG_INFO("After (dfy):");
    bt_hdr0_show_dfy(header_dafny);
  
    bt_hdr0_copy_cxx(header_dafny, header_dst);
  }

  void test() {
    uint16_t data_size_src = 7;
    uint16_t data_size_dst = 9;
  
    BT_HDR* header_src = reinterpret_cast<BT_HDR*>(new char[sizeof(BT_HDR) + data_size_src]);
    // /*TODO*/ BT_HDR* header_src = (BT_HDR*)osi_malloc(sizeof(BT_HDR) + data_size_src);
  
    BT_HDR* header_dst = reinterpret_cast<BT_HDR*>(new char[sizeof(BT_HDR) + data_size_dst]);
    // /*TODO*/ BT_HDR* header_dst = (BT_HDR*)osi_malloc(sizeof(BT_HDR) + data_size_dst);
  
    bt_hdr_init_cxx(header_src, data_size_src);
    
    LOG_INFO("Before (cxx) src:");
    bt_hdr_show_cxx(header_src);
    
    LOG_INFO("Before (cxx) dst:");
    bt_hdr_show_cxx(header_dst);
    
    test_dfy(header_src, header_dst, data_size_dst);
    
    LOG_INFO("After (cxx) src:");
    bt_hdr_show_cxx(header_src);
      
    LOG_INFO("After (cxx) dst:");
    bt_hdr_show_cxx(header_dst);
      
    // /*TODO*/ osi_free(header_src);
    // /*TODO*/ osi_free(header_dst);
  }

}
