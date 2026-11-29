// grace no_compile

#ifndef GRACE_BINDLESS_SLANG_H
#define GRACE_BINDLESS_SLANG_H

#define _GRACE_BINDLESS_STORAGE_IMAGE_BINDING 0
#define _GRACE_BINDLESS_SAMPLED_IMAGE_BINDING 1
#define _GRACE_BINDLESS_COMBINED_IMAGE_SAMPLER_BINDING 2
#define _GRACE_BINDLESS_SAMPLER_BINDING 3

namespace Grace
{

[[vk::binding(_GRACE_BINDLESS_STORAGE_IMAGE_BINDING, 0)]]
__DynamicResource StorageImages[];

[[vk::binding(_GRACE_BINDLESS_SAMPLED_IMAGE_BINDING, 0)]]
__DynamicResource SampledImages[];

[[vk::binding(_GRACE_BINDLESS_SAMPLER_BINDING, 0)]]
SamplerState Samplers[];

}

#endif // GRACE_BINDLESS_SLANG_H