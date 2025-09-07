#include "bv_log.h"
#include "l2c_api.h"
#include "dafny_utils.h"
#include "osi/include/allocator.h"
#include "param_passing_utils.h"

namespace param_passing_class {

  void test_dfy(BT_HDR* header_src0,
                BT_HDR* header_dst0,
                uint16_t len_dst0,
                BT_HDR* header_dst1,
                uint16_t len_dst1) {
    auto header_src0_dfy = bt_hdr_init_dfy(header_src0);
  
    LOG_INFO("Before (dfy) src0:");
    bt_hdr_show_dfy(header_src0_dfy);
    
    auto header_src1_dfy = param__passing__class::__default::test(header_src0_dfy, len_dst0, len_dst1);
    
    LOG_INFO("After (dfy) src0:");
    bt_hdr_show_dfy(header_src0_dfy);
    bt_hdr_copy_cxx(header_src0_dfy, header_dst0);
  
    LOG_INFO("After (dfy) src1:");
    bt_hdr_show_dfy(header_src1_dfy);
    bt_hdr_copy_cxx(header_src1_dfy, header_dst1);
  }

  void test() {
    uint16_t data_size_src0 = 7;
    uint16_t data_size_dst0 = 8;
    uint16_t data_size_dst1 = 9;
  
    BT_HDR* header_src0 = reinterpret_cast<BT_HDR*>(new char[sizeof(BT_HDR) + data_size_src0]);
    // /*TODO*/ BT_HDR* header_src0 = (BT_HDR*)osi_malloc(sizeof(BT_HDR) + data_size_src0);
  
    BT_HDR* header_dst0 = reinterpret_cast<BT_HDR*>(new char[sizeof(BT_HDR) + data_size_dst0]);
    // /*TODO*/ BT_HDR* header_dst0 = (BT_HDR*)osi_malloc(sizeof(BT_HDR) + data_size_dst0);
    
    BT_HDR* header_dst1 = reinterpret_cast<BT_HDR*>(new char[sizeof(BT_HDR) + data_size_dst1]);
    // /*TODO*/ BT_HDR* header_dst1 = (BT_HDR*)osi_malloc(sizeof(BT_HDR) + data_size_dst1);
  
    bt_hdr_init_cxx(header_src0, data_size_src0);
  
    LOG_INFO("Before (cxx) src0:");
    bt_hdr_show_cxx(header_src0);
      
    LOG_INFO("Before (cxx) dst0:");
    bt_hdr_show_cxx(header_dst0);
      
    LOG_INFO("Before (cxx) dst1:");
    bt_hdr_show_cxx(header_dst1);
    
    test_dfy(header_src0,
             header_dst0,
             data_size_dst0,
             header_dst1,
             data_size_dst1);
    
    LOG_INFO("After (cxx) src0:");
    bt_hdr_show_cxx(header_src0);
      
    LOG_INFO("After (cxx) dst0:");
    bt_hdr_show_cxx(header_dst0);
      
    LOG_INFO("After (cxx) dst1:");
    bt_hdr_show_cxx(header_dst1);
      
    // /*TODO*/ osi_free(header_src0);
    // /*TODO*/ osi_free(header_dst0);
    // /*TODO*/ osi_free(header_dst1);
  }

}
