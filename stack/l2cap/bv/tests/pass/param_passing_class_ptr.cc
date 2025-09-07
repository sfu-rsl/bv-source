#include "bv_log.h"
#include "l2c_api.h"
#include "dafny_utils.h"
#include "osi/include/allocator.h"
#include "param_passing_utils.h"

namespace param_passing_class_ptr {

  void test_dfy(BT_HDR* header_src0,
                BT_HDR*& header_dst0,
                param__passing__utils::len len_dst0,
                BT_HDR*& header_dst1,
                param__passing__utils::len len_dst1) {
    auto header_src0_dfy = bt_hdr_ptr_init_dfy(header_src0);
  
    LOG_INFO("Before (dfy) src0:");
    bt_hdr_ptr_show_dfy(header_src0_dfy);
    
    auto header_src1_dfy = param__passing__class__ptr::__default::test(header_src0_dfy, len_dst0, len_dst1);
    
    LOG_INFO("After (dfy) src0:");
    bt_hdr_ptr_show_dfy(header_src0_dfy);
    bt_hdr_ptr_copy_cxx(header_src0_dfy, header_dst0);
  
    LOG_INFO("After (dfy) src1:");
    bt_hdr_ptr_show_dfy(header_src1_dfy);
    bt_hdr_ptr_copy_cxx(header_src1_dfy, header_dst1);
  }

  void test0(BT_HDR* header_src0,
             BT_HDR*& header_dst0,
             param__passing__utils::len len_dst0,
             BT_HDR*& header_dst1,
             param__passing__utils::len len_dst1) {
    LOG_INFO("Before (cxx) src0:");
    bt_hdr_ptr_show_cxx(header_src0);
    
    LOG_INFO("Before (cxx) dst0:");
    bt_hdr_ptr_show_cxx(header_dst0);
      
    LOG_INFO("Before (cxx) dst1:");
    bt_hdr_ptr_show_cxx(header_dst1);
    
    test_dfy(header_src0,
             header_dst0,
             len_dst0,
             header_dst1,
             len_dst1);
    
    LOG_INFO("After (cxx) src0:");
    bt_hdr_ptr_show_cxx(header_src0);
      
    LOG_INFO("After (cxx) dst0:");
    bt_hdr_ptr_show_cxx(header_dst0);
      
    LOG_INFO("After (cxx) dst1:");
    bt_hdr_ptr_show_cxx(header_dst1);
  }
  
  void test1() {
    uint16_t data_size_src0 = 7;
    uint16_t data_size_dst0 = 8;
    uint16_t data_size_dst1 = 9;
  
    BT_HDR* header_src0 = reinterpret_cast<BT_HDR*>(new char[sizeof(BT_HDR) + data_size_src0]);
    // /*TODO*/ BT_HDR* header_src0 = (BT_HDR*)osi_malloc(sizeof(BT_HDR) + data_size_src0);
  
    BT_HDR* header_dst0 = reinterpret_cast<BT_HDR*>(new char[sizeof(BT_HDR) + data_size_dst0]);
    // /*TODO*/ BT_HDR* header_dst0 = (BT_HDR*)osi_malloc(sizeof(BT_HDR) + data_size_dst0);
    
    BT_HDR* header_dst1 = reinterpret_cast<BT_HDR*>(new char[sizeof(BT_HDR) + data_size_dst1]);
    // /*TODO*/ BT_HDR* header_dst1 = (BT_HDR*)osi_malloc(sizeof(BT_HDR) + data_size_dst1);
  
    bt_hdr_ptr_init_cxx(header_src0, data_size_src0);
  
    test0(header_src0,
          header_dst0,
          param__passing__utils::len::create_len(data_size_dst0),
          header_dst1,
          param__passing__utils::len::create_len(data_size_dst1));
    
    // /*TODO*/ osi_free(header_src0);
    // /*TODO*/ osi_free(header_dst0);
    // /*TODO*/ osi_free(header_dst1);
  }

  void test2() {
    uint16_t data_size_src0 = 7;
    uint16_t data_size_dst0 = 8;
    uint16_t data_size_dst1 = 9;
  
    BT_HDR* header_src0 = reinterpret_cast<BT_HDR*>(new char[sizeof(BT_HDR) + data_size_src0]);
    // /*TODO*/ BT_HDR* header_src0 = (BT_HDR*)osi_malloc(sizeof(BT_HDR) + data_size_src0);
  
    BT_HDR* header_dst0 = reinterpret_cast<BT_HDR*>(new char[sizeof(BT_HDR) + data_size_dst0]);
    // /*TODO*/ BT_HDR* header_dst0 = (BT_HDR*)osi_malloc(sizeof(BT_HDR) + data_size_dst0);
    
    BT_HDR* header_dst1 = reinterpret_cast<BT_HDR*>(new char[sizeof(BT_HDR) + data_size_dst1]);
    // /*TODO*/ BT_HDR* header_dst1 = (BT_HDR*)osi_malloc(sizeof(BT_HDR) + data_size_dst1);
  
    bt_hdr_ptr_init_cxx(header_src0, data_size_src0);
    
    test0(header_src0,
          header_dst0,
          param__passing__utils::len::create_len(data_size_dst0),
          header_dst1,
          param__passing__utils::len::create_len__null());
    
    // /*TODO*/ osi_free(header_src0);
    // /*TODO*/ osi_free(header_dst0);
    // /*TODO*/ osi_free(header_dst1);
  }

  void test() {
    test1();
    test2();
  }
}
