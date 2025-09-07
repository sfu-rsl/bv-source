#include "bv_log.h"
#include "l2c_api.h"
#include "dafny_utils.h"
#include "osi/include/allocator.h"
#include "param_passing_utils.h"

namespace param_passing_fun_ptr_callback {

  typedef uint64_t bv_RawAddress;

  void CallConnectIndicatorCallback(param__passing__fun__ptr::ConnectIndicatorCallback cb,
                                    bv_RawAddress addr, uint16_t cid,
                                    uint16_t psm, uint8_t id) {
    auto fnptr = (tL2CA_CONNECT_IND_CB*)cb.fnptr;

    uint8_t addr_bytes[6];
    for (int i = 0; i < 6; i++) {
      addr_bytes[i] = (addr >> (8 * i)) & 0xff;
    }
    fnptr(RawAddress(addr_bytes), cid, psm, id);
  }
  
}  // namespace param_passing_fun_ptr_callback
