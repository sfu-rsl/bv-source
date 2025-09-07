#include "bv_log.h"
#include "l2c_api.h"
#include "dafny_utils.h"
#include "osi/include/allocator.h"
#include "param_passing_utils.h"

namespace param_passing_fun_ptr {

  void test() {
    tL2CA_CONNECT_IND_CB* cb = [](const RawAddress& addr, uint16_t cid,
                                  uint16_t psm, uint8_t id) {
      LOG_INFO("CallBack got called: addr = %s, cid = %d, psm = %d, id = %d",
               addr.ToString().c_str(), cid, psm, id);
    };
    param__passing__fun__ptr::__default::TestCallingCallback(
        param__passing__fun__ptr::ConnectIndicatorCallback((uint64_t)cb));
  }
  
}
