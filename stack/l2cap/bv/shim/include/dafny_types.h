// Types that are defined in BV's Dafny code
// (should not depend on the generated code)

#pragma once

namespace Impl::Types {
class ChannelControlBlock;
class LinkControlBlock;
class ConfigAccessor;
class ConfigAccessorLe;
class ConnectionInfo;
struct ChannelState;
struct CsmEvent;
struct ConfigInfo;
struct LeConfigInfo;
}  // namespace Impl::Types

namespace Impl::AbsTypes {
template <typename T>
struct ExternalHandle;
}

using CCB = Impl::Types::ChannelControlBlock;
using LCB = Impl::Types::LinkControlBlock;
using CI = Impl::Types::ConnectionInfo;
using CFG = Impl::Types::ConfigAccessor;
using CFG_LE = Impl::Types::ConfigAccessorLe;
