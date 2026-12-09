sampler2D img: register(s0);
sampler2D bg: register(s1);
sampler2D depth: register(s2);

float dist;
float focus;
float xPos;
float yPos;
bool overlay;

// clickteam object size variables
float fPixelWidth;
float fPixelHeight;

float4 ps_main(in float2 texCoord : TEXCOORD0) : COLOR0
{
    float2 disp =  float2(xPos, yPos) * float2(fPixelWidth, fPixelHeight) * dist;

    float2 result = texCoord + disp * (focus - (tex2D(depth, texCoord).r));
    result = saturate(result);

    float4 output = tex2D(img, result);

    if(overlay)
    {
        output = tex2D(bg, result);
    }

    return output;

}

technique tech_main { pass P0 { PixelShader  = compile ps_2_0 ps_main(); }}