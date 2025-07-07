sampler2D img: register(s0);
sampler2D bg: register(s1);
sampler2D depth;

float dist;
float xPos;
float yPos;
bool overlay;

float4 ps_main(in float2 texCoord : TEXCOORD0) : COLOR0
{
    float d = tex2D(depth, texCoord).x;
    float2 offset = float2(xPos, yPos);

    float2 disp = (offset-0.5) * (1.0 - d) * dist;
    float2 warpedUV = texCoord + disp;

    //clamp displacement
    float maxDist = 0.2;
    float dlen = length(disp);
    if (dlen > maxDist)
    {
        disp = normalize(disp) * maxDist;
    }

    /*
    //blur
    float4 col = float4(0.0, 0.0, 0.0, 0.0);
    int samples = 10;
    for (int i = 0; i < samples; ++i)
    {
        float t = float(i) / float(samples - 1);
        float2 sampleCol = clamp(texCoord + disp * t, 0.0, 1.0);
        col += tex2D(img, sampleCol);
    }
    col /= float(samples);
    */
    
    float4 output = tex2D(img, warpedUV);

    if(overlay)
    {
        output = tex2D(bg, warpedUV);
    }

    return output;

}

technique tech_main { pass P0 { PixelShader  = compile ps_2_0 ps_main(); }}