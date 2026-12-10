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

#define STEPS 6
#define BIAS 0.0001 // makes sure a miss can never be zero

float4 ps_main(in float2 texCoord : TEXCOORD0) : COLOR0
{
    float2 disp = float2(xPos, yPos) * float2(fPixelWidth, fPixelHeight) * dist;

    // Brighter is always nearer

    float2 dStep = disp * -1.0 / (STEPS - 1);   // Distance and direction between samples

    // Since samples need to be compared in pairs in the loop
    // our first sample is calculated here.
    float2 uv = texCoord + disp * focus;
    float e = BIAS - tex2D(depth, uv).r;
    
    // Pair of most accurate samples found
    float4 hit = float4(uv, 0.0, -0.01);

    for(int i = 1; i < STEPS; i++)
    {
        float2 uvStep = uv + dStep;
        float eStep = (i / (STEPS - 1.0) + BIAS) - tex2D(depth, uvStep).r;

        hit = (e * eStep < 0.0) ? float4(uv, e, eStep) : hit;

        uv = uvStep;
        e  = eStep;
    }

    float2 result = hit.xy + hit.z / (hit.z - hit.w) * dStep;
    
    // Check of sudden gaps in the result edges
    if(abs(hit.z - hit.w) > 2.0 / (STEPS - 1))
    {
        result = hit.xy + dStep;
    }

    result = (e <= 2.0 * BIAS) ? uv : result;
    result = saturate(result);

    float4 output = tex2D(img, result);

    if(overlay)
    {
        output = tex2D(bg, result);
    }

    return output;
}

technique tech_main { pass P0 { PixelShader  = compile ps_2_0 ps_main(); }}