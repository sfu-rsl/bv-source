#include "bv_log.h"
#include "l2c_api.h"
#include "param_passing_utils.h"

/*
void bv_L2CA_Register(uint16_t psm, const tL2CAP_APPL_INFO& p_cb_info,
                      bool enable_snoop, tL2CAP_ERTM_INFO* p_ertm_info,
                      uint16_t my_mtu, uint16_t required_remote_mtu,
                      uint16_t sec_level) {
  LOG_INFO("%s", ToVerbatimString(L2cApi::__default::L2CA__Register()).c_str());
  return;
}
*/

namespace param_passing_string {
  void test() {
    LOG_INFO("%s", ToVerbatimString(param__passing__string::__default::test()).c_str());
  }
}
