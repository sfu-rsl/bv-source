#include "extern_defs.h"

#define LOG_TAG "l2c_csm"
#include "osi/include/log.h"

namespace bv_common {
    void c_assert(bool condition) { ASSERT(condition); }
}