// This header is meant to be used only once in generated_partial.cpp for small customizations.

#include "bv_config.h"

#define LOG_TAG "l2c_csm"
#include "osi/include/log.h"
using namespace std::literals;

#ifdef BV_DEBUG
#define L_LOG(...) bv_logging::l_log(__VA_ARGS__)
#else
#define L_LOG(...) // No-op
#endif

namespace bv_logging {
    constexpr bool l_is_logging_enabled() {
        #ifdef BV_DEBUG
        return true;
        #else
        return false;
        #endif
    }
}