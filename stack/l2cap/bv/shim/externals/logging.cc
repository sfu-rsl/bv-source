#include <cstdio>

#include "DafnyRuntime.h"
#include "extern_defs.h"

#define LOG_TAG "l2c_csm"
#include "osi/include/log.h"

namespace bv_logging {
using std::string;

// NOTE: At moment, it is not possible to call a macro from Dafny so we cannot replace this function with a macro
// in order to have the correct location in the logs.
void l_log(DafnyString location, Impl::External::Logging::LogLevel level, DafnyString message) {
  std::string loc = ToVerbatimString(location);
  std::string msg = ToVerbatimString(message);
  if (level.is_LogLevel_Debug()) {
    LOG_DEBUG("%s: %s", loc.c_str(), msg.c_str());
  } else if (level.is_LogLevel_Info()) {
    LOG_INFO("%s: %s", loc.c_str(), msg.c_str());
  } else if (level.is_LogLevel_Warn()) {
    LOG_WARN("%s: %s", loc.c_str(), msg.c_str());
  } else if (level.is_LogLevel_Error()) {
    LOG_ERROR("%s: %s", loc.c_str(), msg.c_str());
  }
}

template <typename T>
DafnyString fmt(DafnyString format_d, T data) {
  string format = ToVerbatimString(format_d);
  int size = std::snprintf(nullptr, 0, format.c_str(), data) + 1;
  if (size <= 0) {
    throw std::runtime_error("Error during formatting.");
  }
  string result(static_cast<size_t>(size), '\0');
  sprintf(result.data(), format.c_str(), data);
  return DafnySequenceFromString(result.substr(0, size - 1));
}

DafnyString l_fmt_uint8(DafnyString format, uint8_t num) {
  return fmt(format, num);
}

DafnyString l_fmt_uint16(DafnyString format, uint16_t num) {
  return fmt(format, num);
}

DafnyString l_fmt_uint32(DafnyString format, uint32_t num) {
  return fmt(format, num);
}

}  // namespace logging