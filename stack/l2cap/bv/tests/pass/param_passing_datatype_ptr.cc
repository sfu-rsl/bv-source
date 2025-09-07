#include <inttypes.h>

#include "bv_log.h"
#include "l2c_api.h"
#include "dafny_utils.h"
#include "param_passing_utils.h"

namespace param_passing_datatype_ptr {

  bool test_dfy(uint16_t lcid, tL2CAP_LE_CFG_INFO* peer_cfg) {
    auto ptr = tl2cap_le_cfg_info_ptr0_init_dfy(peer_cfg);
    bool result = L2cApi::__default::L2CA__GetPeerLECocConfig(lcid, ptr);
    LOG_INFO("bv_L2CA_GetPeerLECocConfig: result from dafny = %d", result);
    LOG_INFO(
        "bv_L2CA_GetPeerLECocConfig: config from dafny = (result: %d, mtu: %d, "
        "mps: %d, credits: %d)",
        peer_cfg->result, peer_cfg->mtu, peer_cfg->mps, peer_cfg->credits);
    return result;
  }

}
