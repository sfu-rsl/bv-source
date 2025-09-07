#include <inttypes.h>

#include "bv_log.h"
#include "l2c_api.h"
#include "dafny_utils.h"
#include "osi/include/allocator.h"
#include "param_passing_utils.h"

namespace param_passing_ref {

  uint16_t test_dfy(uint16_t psm, const RawAddress& p_bd_addr) {
    // Naive approach but let's see how it works
    uint64 p_bd_addr_64 = 0;
    for (int i = 0; i < 6; i++) {
      p_bd_addr_64 |= ((uint64)p_bd_addr.address[i]) << (8 * i);
    }
    
    LOG_INFO("L2CA_ConnectReq: Sending address to dafny = %s, %" PRIx64,
             p_bd_addr.ToString().c_str(), p_bd_addr_64);
    uint16_t cid = L2cApi::__default::L2CA__ConnectReq(psm, p_bd_addr_64);
    LOG_INFO("L2CA_ConnectReq: cid from dafny = %x", cid);
    return cid;
  }
  
}
