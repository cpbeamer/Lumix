#if defined(LUMIX_SIMD_VT_H_) == defined(HWY_TARGET_TOGGLE)
#ifdef LUMIX_SIMD_VT_H_
#undef LUMIX_SIMD_VT_H_
#else
#define LUMIX_SIMD_VT_H_
#endif

#include <hwy/highway.h>

HWY_BEFORE_NAMESPACE();
namespace lumix {
namespace HWY_NAMESPACE {

namespace hn = hwy::HWY_NAMESPACE;

}  // namespace HWY_NAMESPACE
}  // namespace lumix
HWY_AFTER_NAMESPACE();

#if HWY_ONCE

namespace lumix {

typedef void (*PrintFunc)(const char32_t* chars, size_t count);

}  // namespace lumix

#endif  // HWY_ONCE

#endif  // LUMIX_SIMD_VT_H_
