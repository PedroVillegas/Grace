// grace entry VertMain, vs_6_4
// grace entry FragMain, ps_6_4

#include <Grace/Shaders/Bindless.hlsl>

struct VSOutput
{
    float4 Position : SV_POSITION;
    [[vk::location(0)]] float4 Colour : COLOR0;
};

VSOutput VertMain(uint vertexId : SV_VertexID)
{ 
    const float2 positions[] = {
        float2(0.0, -0.5),
        float2(0.5, 0.5),
        float2(-0.5, 0.5),
    };

    const float3 colours[] = {
        float3(1.0, 0.0, 0.0),
        float3(0.0, 1.0, 0.0),
        float3(0.0, 0.0, 1.0),
    };

    VSOutput output;
    output.Position = float4(positions[vertexId], 0.0, 1.0);
    output.Colour = float4(colours[vertexId], 1.0);
    return output;
}

float4 FragMain(VSOutput input) : SV_TARGET
{
    return input.Colour;
}

