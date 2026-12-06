const float TAA_NEIGHBORHOOD_SCALE = inversesqrt(2.0);

const vec2 offsetsXYTAA[9] = vec2[9](
    vec2(-1.0, -1.0) * TAA_NEIGHBORHOOD_SCALE,
    vec2(-1.0,  0.0) * TAA_NEIGHBORHOOD_SCALE,
    vec2(-1.0,  1.0) * TAA_NEIGHBORHOOD_SCALE,
    vec2( 0.0, -1.0) * TAA_NEIGHBORHOOD_SCALE,
    vec2( 0.0,  0.0) * TAA_NEIGHBORHOOD_SCALE,
    vec2( 0.0,  1.0) * TAA_NEIGHBORHOOD_SCALE,
    vec2( 1.0, -1.0) * TAA_NEIGHBORHOOD_SCALE,
    vec2( 1.0,  0.0) * TAA_NEIGHBORHOOD_SCALE,
    vec2( 1.0,  1.0) * TAA_NEIGHBORHOOD_SCALE
);

void blendTAA(sampler2D texA, sampler2D texB, sampler2D texC, vec2 uv, out vec4 blendedA, out vec4 iterN1A) {
    vec2 xyTC      = floor(viewSize * uv);
    vec2 xyN0Remap = frameMod2 + xyTC;

    vec2 uvN1Unj    = resample2DLinear(texC, texelSize * xyN0Remap).xy;
    vec2 uvN1       = jitterN1 + uvN1Unj;
    vec3 colorN1    = resample2DLinear(texB, uvN1).xyz;
    vec2 positionN1 = 0.5 * viewSize * (uvN1Unj + resample2DLinear(texC, uvN1).zw);

    vec2 positionMin = vec2( 1e10);
    vec2 positionMax = vec2(-1e10);
    vec3 colorMin    = vec3( 1e10);
    vec3 colorMax    = vec3(-1e10);

    for (int i = 0; i < 9; i++) {
        vec2 uvTemp = texelSize * (xyN0Remap + offsetsXYTAA[i]);

        vec3 colorTemp    = resample2DLinear(texA, uvTemp).xyz;
        vec2 positionTemp = offsetsXYTAA[i] + viewSize * resample2DLinear(texC, uvTemp).xy;

        colorMin    = min(colorMin, colorTemp);
        colorMax    = max(colorMax, colorTemp);
        positionMin = min(positionMin, positionTemp.xy);
        positionMax = max(positionMax, positionTemp.xy);
    }

    iterN1A = resample2DRaw(texA, ivec2(xyTC));

    vec2 temp = 0.25 + xyTC + 0.5 * frameMod2;

    #define $d0 distance(colorN1, clamp(colorN1, colorMin, colorMax))
    #define $d1 distance(positionN1, clamp(positionN1, 0.5 * (temp + positionMin), 0.5 * (temp + positionMax)))

    #if USER_TAA_DEBUG == 1
        blendedA.w = min(length(max((16.0 * vec2($d0, $d1) - 1.0) / 3.0, 0.0)), 1.0);
    #elif USER_TAA_DEBUG == 2
        blendedA.w = clamp((16.0 * $d0 - 1.0) / 3.0, 0.0, 1.0);
    #elif USER_TAA_DEBUG == 3
        blendedA.w = clamp((16.0 * $d1 - 1.0) / 3.0, 0.0, 1.0);
    #else
        blendedA.xyz = mix(0.5 * (iterN1A.xyz + colorN1), resample2DLinear(texA, texelSize * temp).xyz, min(length(max((16.0 * vec2($d0, $d1) - 1.0) / 3.0, 0.0)), 1.0));
    #endif

    #undef $d0
    #undef $d1
}