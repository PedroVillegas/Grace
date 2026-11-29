// grace entry VertMain, vs_6_4
// grace entry FragMain, ps_6_4

#include <Grace/Shaders/Bindless.hlsl>

struct Vertex
{
    float3 position;
    float2 uv;
};

struct PushConstants {
    Grace::BufferFromPtr<Vertex> vertexBufferPtr;
    float4x4 mvp;
    Grace::SampledImage2DHandle<float4> textureIndex;
    Grace::SamplerStateHandle linearWrapSamplerIndex;
};

[[vk::push_constant]]
PushConstants PushConst;


struct VSOutput
{
    float4 Position : SV_POSITION;
    [[vk::location(0)]] float2 TexCoords : TEXCOORD0;
};

VSOutput VertMain(uint vertexId : SV_VertexID)
{ 
    Vertex v = PushConst.vertexBufferPtr.Load(vertexId);

    VSOutput output;
    output.Position = mul(PushConst.mvp, float4(v.position, 1.0));
    output.TexCoords = v.uv;
    return output;
}

float4 FragMain(VSOutput input) : SV_TARGET
{
    SamplerState s = Grace::__bindlessDescriptorHeap[PushConst.linearWrapSamplerIndex];
    Texture2D<float4> t = Grace::__bindlessDescriptorHeap[PushConst.textureIndex];
    float4 c = t.Sample(s, input.TexCoords);
    return c;
}

