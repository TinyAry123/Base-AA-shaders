/*

Copyright (C) 2013 Jorge Jimenez (jorge@iryoku.com)
Copyright (C) 2013 Jose I. Echevarria (joseignacioechevarria@gmail.com)
Copyright (C) 2013 Belen Masia (bmasia@unizar.es)
Copyright (C) 2013 Fernando Navarro (fernandn@microsoft.com)
Copyright (C) 2013 Diego Gutierrez (diegog@unizar.es)

Permission is hereby granted, free of charge, to any person obtaining a
copy of this software and associated documentation files (the
"Software"), to deal in the Software without restriction, including
without limitation the rights to use, copy, modify, merge, publish,
distribute, sublicense, and/or sell copies of the Software, and to
permit persons to whom the Software is furnished to do so, subject to
the following conditions:

The above copyright notice and this permission notice shall be included
in all copies or substantial portions of the Software. As clarification,
there is no requirement that the copyright notice and permission be
included in binary releases of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS
OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.
IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY
CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT,
TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE
SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.


*/

/*

This version has been majorly changed and heavily edited, both for implementation and in order to port to GLSL. 

How to use SMAA. 

Pass 1: call colorEdgeDetectionSMAA(texColor, uv) --> outputs vec2 binary edges --> write to ".xy" components of a fullscreen buffer "texEdge". 
Pass 2: call blendingWeightCalculationSMAA(texArea, texSearch, texEdge, uv), "texArea" and "texSearch" are pre-computed --> outputs vec4 linear weights --> write to ".xyzw" components of a fullscreen buffer "texBlend". 
Pass 3: call neighborhoodBlendingSMAA(texColor, texBlend, uv) --> outputs anti-aliased color --> write to main color buffer. 

SMAA T2x, T4x specific jitters for fixed-blending TAA, or leave as-is for general TAA. 
Set "subsampleIndices" accordingly in "blendingWeightCalculationSMAA" (bottom-to-top y-axis). 

| S# |  Camera Jitter   |  subsampleIndices    |
+----+------------------+----------------------+
|  0 |  ( 0.25, -0.25)  |   vec4(1, 1, 1, 0)   |
|  1 |  (-0.25,  0.25)  |   vec4(2, 2, 2, 0)   |

| S# |   Camera Jitter   |   subsampleIndices   |
+----+-------------------+----------------------+
|  0 |  ( 0.375, -0.125) |   vec4(5, 3, 1, 3)   |
|  1 |  (-0.125,  0.375) |   vec4(4, 6, 2, 3)   |
+----+-------------------+----------------------+
|  2 |  ( 0.125, -0.375) |   vec4(3, 5, 1, 4)   |
|  3 |  (-0.375,  0.125) |   vec4(6, 4, 2, 4)   |

*/

// Configurables. 

#define SMAA_MAX_SEARCH_STEPS      32
#define SMAA_MAX_SEARCH_STEPS_DIAG 16
// #define SMAA_THRESHOLD             0.0625 // Uncomment to change threshold. 

#if defined SMAA_THRESHOLD
    #define SMAA_THRESHOLD_FINAL (SMAA_THRESHOLD * SMAA_THRESHOLD * SMAA_THRESHOLD * SMAA_THRESHOLD)
#else
    #define SMAA_THRESHOLD_FINAL 0.0000152587890625 // SMAA_THRESHOLD = 0.0625. Use this default precalculated value if no explicit threshold is defined. 
#endif

vec2 colorEdgeDetectionSMAA(sampler2D texColor, vec2 uv) {
    ivec2 ij = ivec2(viewSize * uv); 

    vec3 colorC  = resample2DRaw(texColor, ij).xyz;
    vec3 colorL  = resample2DRawClamp(texColor, ivec2(-1,  0) + ij).xyz;
    vec3 colorR  = resample2DRawClamp(texColor, ivec2( 1,  0) + ij).xyz;
    vec3 colorB  = resample2DRawClamp(texColor, ivec2( 0, -1) + ij).xyz;
    vec3 colorT  = resample2DRawClamp(texColor, ivec2( 0,  1) + ij).xyz;
    vec3 colorLL = resample2DRawClamp(texColor, ivec2(-2,  0) + ij).xyz;
    vec3 colorBB = resample2DRawClamp(texColor, ivec2( 0, -2) + ij).xyz;

    vec3 dDXC = colorC - colorL;
    vec3 dDXL = colorL - colorLL;
    vec3 dDXR = colorR - colorC;
    vec3 dDYC = colorC - colorB;
    vec3 dDYB = colorB - colorBB;
    vec3 dDYT = colorT - colorC;

    vec3 eX = dDXC * (dDXC - clamp(dDXC, min(dDXL, dDXR), max(dDXL, dDXR)));
    vec3 eY = dDYC * (dDYC - clamp(dDYC, min(dDYB, dDYT), max(dDYB, dDYT)));

    return step(SMAA_THRESHOLD_FINAL, vec2(dot(eX, eX), dot(eY, eY)));
}

vec2 searchDiagonal1SMAA(sampler2D texEdge, ivec2 direction, ivec2 ij, out vec2 e) {
    int i   = 0;
    float w = 1.0;

    while (i < SMAA_MAX_SEARCH_STEPS_DIAG && w > 0.9) {
        i++;

        e = resample2DRawClamp(texEdge, ij + direction * i).xy;
        w = 0.5 * (e.x + e.y);
    }

    return vec2(i - 1, w);
}

vec2 searchDiagonal2SMAA(sampler2D texEdge, vec2 direction, vec2 xy, out vec2 e) {
    xy.x += 0.25;
    
    float i = 0.0;
    float w = 1.0;

    while (i < float(SMAA_MAX_SEARCH_STEPS_DIAG) && w > 0.9) {
        i++;

        e = resample2DLinear(texEdge, texelSize * (xy + direction * i)).xy;
        e = round(vec2(e.x * abs(5.0 * e.x - 3.75), e.y));
        w = 0.5 * (e.x + e.y);
    }

    return vec2(i - 1.0, w);
}

vec2 calculateDiagonalWeightsSMAA(sampler2D texArea, sampler2D texEdge, vec4 subsampleIndices, vec2 xy, ivec2 ij, vec2 e) {
    vec4 d;
    vec2 end, weights;

    if (e.x > 0.0) {
        d.xz =  searchDiagonal1SMAA(texEdge, ivec2(-1,  1), ij, end);
        d.x  += float(end.y > 0.9);
    } else d.xz = vec2(0.0);
    
    d.yw = searchDiagonal1SMAA(texEdge, ivec2(1, -1), ij, end);

    if (d.x + d.y > 2.0) {
        vec2 cc;

        if (d.z < 0.9) {
            vec2 c = resample2DLinear(texEdge, texelSize * (xy + vec2(-(0.75 + d.x), d.x))).xy;

            cc.x = (round(c.x * abs(5.0 * c.x - 3.75)) + 2.0 * round(c.y));
        } else cc.x = 0.0;

        if (d.w < 0.9) {
            vec2 c = resample2DLinear(texEdge, texelSize * (xy + vec2(1.0 + d.y, -(0.25 + d.y)))).xy;

            cc.y = (round(c.x * abs(5.0 * c.x - 3.75)) + 2.0 * round(c.y));
        } else cc.y = 0.0;

        weights = resample2DLinear(texArea, vec2(0.503125, 1.0 / 1120.0 + subsampleIndices.z / 7.0) + vec2(0.00625, 1.0 / 560.0) * (d.xy + 20.0 * cc)).xy;
    } else weights = vec2(0.0);

    d.xz = searchDiagonal2SMAA(texEdge, vec2(-1.0, -1.0), xy, end);
    
    if (resample2DRawClamp(texEdge, ivec2( 1,  0) + ij).x > 0.0) {
        d.yw =  searchDiagonal2SMAA(texEdge, vec2( 1.0,  1.0), xy, end);
        d.y  += float(end.y > 0.9);
    } else d.yw = vec2(0.0, 0.0);

    if (d.x + d.y > 2.0) {
        vec2 cc;

        if (d.z < 0.9) {
            vec2 coord = xy - d.xx;

            vec2 c = vec2(resample2DLinear(texEdge, texelSize * (vec2( 0.0, -1.0) + coord)).x, resample2DLinear(texEdge, texelSize * (vec2(-1.0,  0.0) + coord)).y);

            cc.x = c.x + 2.0 * c.y;
        } else cc.x = 0.0;

        if (d.w < 0.9) {
            vec2 c = resample2DLinear(texEdge, texelSize * (vec2( 1.0,  0.0) + xy + d.yy)).xy;

            cc.y = c.x + 2.0 * c.y;
        } else cc.y = 0.0;

        weights += resample2DLinear(texArea, vec2(0.503125, 1.0 / 1120.0 + subsampleIndices.w / 7.0) + vec2(0.00625, 1.0 / 560.0) * (d.xy + 20.0 * cc)).yx;
    }

    return weights;
}

float searchLengthSMAA(sampler2D texSearch, float offset, vec2 e) {
    return resample2DLinear(texSearch, vec2(0.0078125 + 1.03125 * offset, 2.03125) + vec2(0.5, -2.0) * e).x;
}

float searchXMinusSMAA(sampler2D texSearch, sampler2D texEdge, vec2 xy, float end) {
    float i = 0.0;
    float c = xy.x;
    float t = texelSize.y * xy.y;
    vec2 e  = vec2(0.0, 1.0);

    while (c > end && e.x == 0.0 && e.y > 0.8281) {
        e = resample2DLinear(texEdge, vec2(texelSize.x * c, t)).xy;
        c = xy.x - 2.0 * ++i;
    }
    
    return 3.25 + c - 255.0 * searchLengthSMAA(texSearch, 0.0, e) / 127.0;
}

float searchXPlusSMAA(sampler2D texSearch, sampler2D texEdge, vec2 xy, float end) {
    float i = 0.0;
    float c = xy.x;
    float t = texelSize.y * xy.y;
    vec2 e  = vec2(0.0, 1.0);

    while (c < end && e.x == 0.0 && e.y > 0.8281) {
        e = resample2DLinear(texEdge, vec2(texelSize.x * c, t)).xy;
        c = xy.x + 2.0 * ++i;
    }
    
    return c + 255.0 * searchLengthSMAA(texSearch, 0.5, e) / 127.0 - 3.25;
}

float searchYMinusSMAA(sampler2D texSearch, sampler2D texEdge, vec2 xy, float end) {
    float i = 0.0;
    float c = xy.y;
    float t = texelSize.x * xy.x;
    vec2 e  = vec2(1.0, 0.0);

    while (c > end && e.x > 0.8281 && e.y == 0.0) {
        e = resample2DLinear(texEdge, vec2(t, texelSize.y * c)).xy;
        c = xy.y - 2.0 * ++i;
    }
    
    return 3.25 + c - 255.0 * searchLengthSMAA(texSearch, 0.0, e.yx) / 127.0;
}

float searchYPlusSMAA(sampler2D texSearch, sampler2D texEdge, vec2 xy, float end) {
    float i = 0.0;
    float c = xy.y;
    float t = texelSize.x * xy.x;
    vec2 e  = vec2(1.0, 0.0);

    while (c < end && e.x > 0.8281 && e.y == 0.0) {
        e = resample2DLinear(texEdge, vec2(t, texelSize.y * c)).xy;
        c = xy.y + 2.0 * ++i;
    }
    
    return c + 255.0 * searchLengthSMAA(texSearch, 0.5, e.yx) / 127.0 - 3.25;
}

vec2 areaSMAA(sampler2D texArea, float offset, vec2 d, float e1, float e2) {
    return resample2DLinear(texArea, vec2(0.003125, (0.00625 + offset) / 7.0) + vec2(0.00625, 1.0 / 560.0) * (d + 16.0 * round(4.0 * vec2(e1, e2)))).xy;
}

void horizontalCornerRoundingSMAA(sampler2D texEdge, vec3 coords, vec2 d, inout vec2 weights) {
    vec2 h = step(d.xy, d.yx);

    weights *= clamp(1.0 - 0.75 * (h.x * vec2(
        resample2DLinear(texEdge, texelSize * (vec2( 0.0,  1.0) + coords.xz)).x,
        resample2DLinear(texEdge, texelSize * (vec2( 0.0, -2.0) + coords.xz)).x
    ) + h.y * vec2(
        resample2DLinear(texEdge, texelSize * (vec2( 1.0,  1.0) + coords.yz)).x,
        resample2DLinear(texEdge, texelSize * (vec2( 1.0, -2.0) + coords.yz)).x
    )) / (h.x + h.y), 0.0, 1.0);
}

void verticalCornerRoundingSMAA(sampler2D texEdge, vec3 coords, vec2 d, inout vec2 weights) {
    vec2 h = step(d.xy, d.yx);

    weights *= clamp(1.0 - 0.75 * (h.x * vec2(
        resample2DLinear(texEdge, texelSize * (vec2( 1.0,  0.0) + coords.zx)).y,
        resample2DLinear(texEdge, texelSize * (vec2(-2.0,  0.0) + coords.zx)).y
    ) + h.y * vec2(
        resample2DLinear(texEdge, texelSize * (vec2( 1.0,  1.0) + coords.zy)).y,
        resample2DLinear(texEdge, texelSize * (vec2(-2.0,  1.0) + coords.zy)).y
    )) / (h.x + h.y), 0.0, 1.0);
}

vec4 blendingWeightCalculationSMAA(sampler2D texArea, sampler2D texSearch, sampler2D texEdge, vec2 uv) {
    const float endStep = 2.0 * float(SMAA_MAX_SEARCH_STEPS);
    
    vec2 xy  = 0.5 + floor(viewSize * uv);
    ivec2 ij = ivec2(xy);

    vec4 subsampleIndices = vec4(0.0);
    vec4 weights          = vec4(0.0);

    vec2 e = resample2DRaw(texEdge, ij).xy;

    if (e.g > 0.0) {
        weights.xy = calculateDiagonalWeightsSMAA(texArea, texEdge, subsampleIndices, xy, ij, e);

        if (weights.x == -weights.y) {
            vec3 coords = vec3(
                searchXMinusSMAA(texSearch, texEdge, vec2(-0.25, -0.125) + xy, xy.x - (0.25 + endStep)),
                searchXPlusSMAA(texSearch, texEdge, vec2( 1.25, -0.125) + xy, 1.25 + endStep + xy.x),
                xy.y - 0.25
            );

            vec2 d = abs(round(coords.xy - xy.xx));

            weights.xy = areaSMAA(
                texArea,
                subsampleIndices.y,
                sqrt(d),
                resample2DLinear(texEdge, texelSize * (vec2( 0.0,  0.0) + coords.xz)).x,
                resample2DLinear(texEdge, texelSize * (vec2( 1.0,  0.0) + coords.yz)).x
            );

            horizontalCornerRoundingSMAA(texEdge, vec3(coords.xy, xy.y), d, weights.xy);
        } else e.r = 0.0;
    }

    if (e.r > 0.0) {
        vec3 coords = vec3(
            searchYMinusSMAA(texSearch, texEdge, vec2(-0.125, -0.25) + xy, xy.y - (0.25 + endStep)),
            searchYPlusSMAA(texSearch, texEdge, vec2(-0.125,  1.25) + xy, 1.25 + endStep + xy.y),
            xy.x - 0.25
        );

        vec2 d = abs(round(coords.xy - xy.yy));

        weights.zw = areaSMAA(
            texArea,
            subsampleIndices.x,
            sqrt(d),
            resample2DLinear(texEdge, texelSize * (vec2( 0.0,  0.0) + coords.zx)).y,
            resample2DLinear(texEdge, texelSize * (vec2( 0.0,  1.0) + coords.zy)).y
        );

        verticalCornerRoundingSMAA(texEdge, vec3(coords.xy, xy.x), d, weights.zw);
    }

    return weights;
}

vec4 neighborhoodBlendingSMAA(sampler2D texColor, sampler2D texBlend, vec2 uv) {
    vec2 xy  = 0.5 + floor(viewSize * uv);
    ivec2 ij = ivec2(xy);

    vec4 a = vec4(
        resample2DRawClamp(texBlend, ivec2( 1,  0) + ij).w,
        resample2DRawClamp(texBlend, ivec2( 0,  1) + ij).y,
        resample2DRaw(texBlend, ij).zx
    );

    if (a.x + a.y + a.z + a.w < 1e-5) return resample2DRaw(texColor, ij);

    vec2 t;
    vec4 coords;

    if (max(a.x, a.z) < max(a.y, a.w)) {
        t      = a.yw / (a.y + a.w);
        coords = texelSize.xyxy * (xy.xyxy + vec4(0.0, a.y, 0.0, -a.w));
    } else {
        t      = a.xz / (a.x + a.z);
        coords = texelSize.xyxy * (xy.xyxy + vec4(a.x, 0.0, -a.z, 0.0));
    }

    return t.x * resample2DLinear(texColor, coords.xy) + t.y * resample2DLinear(texColor, coords.zw);
}