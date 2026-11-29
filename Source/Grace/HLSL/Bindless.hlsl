// grace no_compile

#ifndef GRACE_BINDLESS_HLSL_H
#define GRACE_BINDLESS_HLSL_H

#define _GRACE_BINDLESS_STORAGE_IMAGE_BINDING 0
#define _GRACE_BINDLESS_SAMPLED_IMAGE_BINDING 1
#define _GRACE_BINDLESS_COMBINED_IMAGE_SAMPLER_BINDING 2
#define _GRACE_BINDLESS_SAMPLER_BINDING 3

#define _GRACE_BINDLESS_TEXTURE_SLOT_DECL(resource, type, binding_slot)     \
    [[vk::binding(binding_slot, 0)]]                                        \
    resource<type> __##resource##_##type[];                                 \
                                                                            \
    [[vk::binding(binding_slot, 0)]]                                        \
    resource<type##2> __##resource##_##type##2[];                           \
                                                                            \
    [[vk::binding(binding_slot, 0)]]                                        \
    resource<type##3> __##resource##_##type##3[];                           \
                                                                            \
    [[vk::binding(binding_slot, 0)]]                                        \
    resource<type##4> __##resource##_##type##4[];


namespace Grace
{

_GRACE_BINDLESS_TEXTURE_SLOT_DECL(RWTexture1D, float, _GRACE_BINDLESS_STORAGE_IMAGE_BINDING);
_GRACE_BINDLESS_TEXTURE_SLOT_DECL(RWTexture1D, uint, _GRACE_BINDLESS_STORAGE_IMAGE_BINDING);
_GRACE_BINDLESS_TEXTURE_SLOT_DECL(RWTexture1D, int, _GRACE_BINDLESS_STORAGE_IMAGE_BINDING);

_GRACE_BINDLESS_TEXTURE_SLOT_DECL(RWTexture2D, float, _GRACE_BINDLESS_STORAGE_IMAGE_BINDING);
_GRACE_BINDLESS_TEXTURE_SLOT_DECL(RWTexture2D, uint, _GRACE_BINDLESS_STORAGE_IMAGE_BINDING);
_GRACE_BINDLESS_TEXTURE_SLOT_DECL(RWTexture2D, int, _GRACE_BINDLESS_STORAGE_IMAGE_BINDING);

_GRACE_BINDLESS_TEXTURE_SLOT_DECL(RWTexture3D, float, _GRACE_BINDLESS_STORAGE_IMAGE_BINDING);
_GRACE_BINDLESS_TEXTURE_SLOT_DECL(RWTexture3D, uint, _GRACE_BINDLESS_STORAGE_IMAGE_BINDING);
_GRACE_BINDLESS_TEXTURE_SLOT_DECL(RWTexture3D, int, _GRACE_BINDLESS_STORAGE_IMAGE_BINDING);

_GRACE_BINDLESS_TEXTURE_SLOT_DECL(Texture1D, float, _GRACE_BINDLESS_SAMPLED_IMAGE_BINDING);
_GRACE_BINDLESS_TEXTURE_SLOT_DECL(Texture1D, uint, _GRACE_BINDLESS_SAMPLED_IMAGE_BINDING);
_GRACE_BINDLESS_TEXTURE_SLOT_DECL(Texture1D, int, _GRACE_BINDLESS_SAMPLED_IMAGE_BINDING);

_GRACE_BINDLESS_TEXTURE_SLOT_DECL(Texture2D, float, _GRACE_BINDLESS_SAMPLED_IMAGE_BINDING);
_GRACE_BINDLESS_TEXTURE_SLOT_DECL(Texture2D, uint, _GRACE_BINDLESS_SAMPLED_IMAGE_BINDING);
_GRACE_BINDLESS_TEXTURE_SLOT_DECL(Texture2D, int, _GRACE_BINDLESS_SAMPLED_IMAGE_BINDING);

_GRACE_BINDLESS_TEXTURE_SLOT_DECL(Texture3D, float, _GRACE_BINDLESS_SAMPLED_IMAGE_BINDING);
_GRACE_BINDLESS_TEXTURE_SLOT_DECL(Texture3D, uint, _GRACE_BINDLESS_SAMPLED_IMAGE_BINDING);
_GRACE_BINDLESS_TEXTURE_SLOT_DECL(Texture3D, int, _GRACE_BINDLESS_SAMPLED_IMAGE_BINDING);

[[vk::binding(_GRACE_BINDLESS_SAMPLER_BINDING, 0)]]   \
SamplerState __SamplerState[];

#define _GRACE_BINDLESS_HANDLE_DECL(resource, alias)    \
    template <typename T>                               \
    struct resource##Handle { uint id; };               \
    template <typename T>                               \
    struct alias##Handle { uint id; };

_GRACE_BINDLESS_HANDLE_DECL(RWTexture1D, StorageImage1D);
_GRACE_BINDLESS_HANDLE_DECL(RWTexture2D, StorageImage2D);
_GRACE_BINDLESS_HANDLE_DECL(RWTexture3D, StorageImage3D);
_GRACE_BINDLESS_HANDLE_DECL(Texture1D, SampledImage1D);
_GRACE_BINDLESS_HANDLE_DECL(Texture2D, SampledImage2D);
_GRACE_BINDLESS_HANDLE_DECL(Texture3D, SampledImage3D);

struct SamplerStateHandle { uint id; };
typedef SamplerStateHandle SamplerHandle;

#define _GRACE_BINDLESS_DESCRIPTOR_HEAP_OP_OVERLOAD_DECL(resource, name, type)              \
    resource<type> operator[](name##Handle<type> handle) {                                  \
        return __##resource##_##type[handle.id];                                            \
    }                                                                                       \
                                                                                            \
    resource<type##2> operator[](name##Handle<type##2> handle) {                            \
        return __##resource##_##type##2[handle.id];                                         \
    }                                                                                       \
                                                                                            \
    resource<type##3> operator[](name##Handle<type##3> handle) {                            \
        return __##resource##_##type##3[handle.id];                                         \
    }                                                                                       \
                                                                                            \
    resource<type##4> operator[](name##Handle<type##4> handle) {                            \
        return __##resource##_##type##4[handle.id];                                         \
    }

#define _GRACE_BINDLESS_DESCRIPTOR_HEAP_RESOURCE_AND_ALIAS_OVERLOADS(resource, alias, type)     \
    _GRACE_BINDLESS_DESCRIPTOR_HEAP_OP_OVERLOAD_DECL(resource, resource, type)                  \
    _GRACE_BINDLESS_DESCRIPTOR_HEAP_OP_OVERLOAD_DECL(resource, alias, type)

struct BindlessDescriptorHeap
{
    _GRACE_BINDLESS_DESCRIPTOR_HEAP_RESOURCE_AND_ALIAS_OVERLOADS(RWTexture1D, StorageImage1D, float);
    _GRACE_BINDLESS_DESCRIPTOR_HEAP_RESOURCE_AND_ALIAS_OVERLOADS(RWTexture1D, StorageImage1D, uint);
    _GRACE_BINDLESS_DESCRIPTOR_HEAP_RESOURCE_AND_ALIAS_OVERLOADS(RWTexture1D, StorageImage1D, int);
    
    _GRACE_BINDLESS_DESCRIPTOR_HEAP_RESOURCE_AND_ALIAS_OVERLOADS(RWTexture2D, StorageImage2D, float);
    _GRACE_BINDLESS_DESCRIPTOR_HEAP_RESOURCE_AND_ALIAS_OVERLOADS(RWTexture2D, StorageImage2D, uint);
    _GRACE_BINDLESS_DESCRIPTOR_HEAP_RESOURCE_AND_ALIAS_OVERLOADS(RWTexture2D, StorageImage2D, int);
    
    _GRACE_BINDLESS_DESCRIPTOR_HEAP_RESOURCE_AND_ALIAS_OVERLOADS(RWTexture3D, StorageImage3D, float);
    _GRACE_BINDLESS_DESCRIPTOR_HEAP_RESOURCE_AND_ALIAS_OVERLOADS(RWTexture3D, StorageImage3D, uint);
    _GRACE_BINDLESS_DESCRIPTOR_HEAP_RESOURCE_AND_ALIAS_OVERLOADS(RWTexture3D, StorageImage3D, int);

    _GRACE_BINDLESS_DESCRIPTOR_HEAP_RESOURCE_AND_ALIAS_OVERLOADS(Texture1D, SampledImage1D, float);
    _GRACE_BINDLESS_DESCRIPTOR_HEAP_RESOURCE_AND_ALIAS_OVERLOADS(Texture1D, SampledImage1D, uint);
    _GRACE_BINDLESS_DESCRIPTOR_HEAP_RESOURCE_AND_ALIAS_OVERLOADS(Texture1D, SampledImage1D, int);
    
    _GRACE_BINDLESS_DESCRIPTOR_HEAP_RESOURCE_AND_ALIAS_OVERLOADS(Texture2D, SampledImage2D, float);
    _GRACE_BINDLESS_DESCRIPTOR_HEAP_RESOURCE_AND_ALIAS_OVERLOADS(Texture2D, SampledImage2D, uint);
    _GRACE_BINDLESS_DESCRIPTOR_HEAP_RESOURCE_AND_ALIAS_OVERLOADS(Texture2D, SampledImage2D, int);
    
    _GRACE_BINDLESS_DESCRIPTOR_HEAP_RESOURCE_AND_ALIAS_OVERLOADS(Texture3D, SampledImage3D, float);
    _GRACE_BINDLESS_DESCRIPTOR_HEAP_RESOURCE_AND_ALIAS_OVERLOADS(Texture3D, SampledImage3D, uint);
    _GRACE_BINDLESS_DESCRIPTOR_HEAP_RESOURCE_AND_ALIAS_OVERLOADS(Texture3D, SampledImage3D, int);

    SamplerState operator[](SamplerStateHandle handle) {
        return __SamplerState[handle.id];
    }
};

static BindlessDescriptorHeap __bindlessDescriptorHeap;

template <typename T>
struct BufferFromPtr {
    uint64_t baseAddr;

    T Load(uint index) {
        return vk::RawBufferLoad<T>(baseAddr + sizeof(T) * index);
    }

    T operator[](uint index) {
        return Load(index);
    }
};

} // namespace Grace
    
#endif // GRACE_BINDLESS_HLSL_H