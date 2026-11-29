// grace no_compile

#ifndef GRACE_BINDLESS_GLSL
#define GRACE_BINDLESS_GLSL

#define _GRACE_BINDLESS_STORAGE_IMAGE_BINDING 0
#define _GRACE_BINDLESS_SAMPLED_IMAGE_BINDING 1
#define _GRACE_BINDLESS_COMBINED_IMAGE_SAMPLER_BINDING 2
#define _GRACE_BINDLESS_SAMPLER_BINDING 3

// layout(set = 0, binding = _GRACE_BINDLESS_STORAGE_IMAGE_BINDING) uniform image1D uGraceStorageImages1D[];
// layout(set = 0, binding = _GRACE_BINDLESS_STORAGE_IMAGE_BINDING) uniform image2D uGraceStorageImages2D[];
// layout(set = 0, binding = _GRACE_BINDLESS_STORAGE_IMAGE_BINDING) uniform image3D uGraceStorageImages3D[];

layout(set = 0, binding = _GRACE_BINDLESS_SAMPLED_IMAGE_BINDING) uniform texture1D uGraceSampledImages1D[];
layout(set = 0, binding = _GRACE_BINDLESS_SAMPLED_IMAGE_BINDING) uniform texture2D uGraceSampledImages2D[];
layout(set = 0, binding = _GRACE_BINDLESS_SAMPLED_IMAGE_BINDING) uniform texture3D uGraceSampledImages3D[];

layout(set = 0,
       binding = _GRACE_BINDLESS_COMBINED_IMAGE_SAMPLER_BINDING) uniform sampler1D uGraceCombinedImageSamplers1D[];
layout(set = 0,
       binding = _GRACE_BINDLESS_COMBINED_IMAGE_SAMPLER_BINDING) uniform sampler2D uGraceCombinedImageSamplers2D[];
layout(set = 0,
       binding = _GRACE_BINDLESS_COMBINED_IMAGE_SAMPLER_BINDING) uniform sampler3D uGraceCombinedImageSamplers3D[];

layout(set = 0, binding = _GRACE_BINDLESS_SAMPLER_BINDING) uniform sampler uGraceSamplers[];

#endif // GRACE_BINDLESS_GLSL
