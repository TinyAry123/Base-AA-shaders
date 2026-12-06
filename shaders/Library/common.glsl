#include "modSettings.glsl"
#include "identifiers.glsl"
#include "user.glsl"

#define resample2DRaw(tex, ij)      texelFetch(tex, ij, 0)
#define resample2DRawClamp(tex, ij) texelFetch(tex, clamp(ij, ivec2(0, 0), textureSize(tex, 0) - 1), 0)
#define resample2DLinear(tex, uv)   texture(tex, uv)

uniform int  frameCounter, frameMod2;
uniform vec2 viewSize, texelSize;
uniform vec3 cameraPosition, cameraPositionN1;
uniform mat4 M4(GBMODEL, GBVIEW), M4(GBVIEW, GBMODEL), M4(GBVIEW, GBCLIP0), M4(GBNDC, GBCLIP1), M4(N1GBMODEL, N1GBVIEW), M4(N1GBVIEW, N1GBCLIP0);

ivec2 viewMaxIndex = ivec2(viewSize) - 1;

vec2 jitterN0XY  = vec2(0.5 * frameMod2 - 0.25);
vec2 jitterN0    = texelSize * jitterN0XY;
vec2 jitterN0NDC = texelSize * (frameMod2 - 0.5);
vec2 jitterN1XY  = -jitterN0XY;
vec2 jitterN1    = -jitterN0;
vec2 jitterN1NDC = -jitterN0NDC;

#define $declare(type0, type1)                                                                                \
                                                                                                              \
type0 mixCatmullRom(type0 a, type0 b, type0 c, type0 d, type1 t) {                                            \
    return b + t * (0.5 * (c - a) + t * (a + 2.0 * c + 0.5 * (t * (d + 3.0 * (b - c) - a) - (d + 5.0 * b)))); \
}                                                                                                             \

$declare(float, float)
$declare(vec2, float)
$declare(vec2, vec2)
$declare(vec3, float)
$declare(vec3, vec3)
$declare(vec4, float)
$declare(vec4, vec4)

#undef $declare

vec3 projectAndDivide(mat4 matrix, vec3 vector) {
    vec4 vectorTransformed = matrix * vec4(vector, 1.0);

    return vectorTransformed.xyz / vectorTransformed.w;
}

vec4 resample2DPoint(sampler2D tex, vec2 uv) {
    vec2 texSize = textureSize(tex, 0);

    return resample2DRaw(tex, clamp(ivec2(texSize * uv), ivec2(0, 0), ivec2(texSize) - 1));
}

vec4 resample2DSmooth(sampler2D tex, vec2 uv) {
    vec2 texSize = textureSize(tex, 0);

    vec2 xyTCMin = texSize * uv - 0.5;
    vec2 xyTC00  = floor(xyTCMin);
    vec2 t       = xyTCMin - xyTC00;

    return resample2DLinear(tex, (0.5 + xyTC00 + t * t * (3.0 - 2.0 * t)) / texSize);
}

vec4 resample2DCatmullRom(sampler2D tex, vec2 uv) {
    ivec2 texSizeInt  = textureSize(tex, 0);
    ivec2 texMaxIndex = texSizeInt - 1;
    
    vec2 xyTCMin = texSizeInt * uv - 1.5;
    vec2 xyTC00  = floor(xyTCMin);
    vec2 t       = xyTCMin - xyTC00;
    ivec2 ij00   = ivec2(xyTC00);

    #define $interpolateY(dx)                                                     \
                                                                                  \
    mixCatmullRom(                                                                \
        resample2DRaw(tex, clamp(ivec2(dx, 0) + ij00, ivec2(0, 0), texMaxIndex)), \
        resample2DRaw(tex, clamp(ivec2(dx, 1) + ij00, ivec2(0, 0), texMaxIndex)), \
        resample2DRaw(tex, clamp(ivec2(dx, 2) + ij00, ivec2(0, 0), texMaxIndex)), \
        resample2DRaw(tex, clamp(ivec2(dx, 3) + ij00, ivec2(0, 0), texMaxIndex)), \
        t.y                                                                       \
    )                                                                             \

    return mixCatmullRom($interpolateY(0), $interpolateY(1), $interpolateY(2), $interpolateY(3), t.x);

    #undef $interpolateY
}

vec4 resample2DCatmullRom9Taps(sampler2D tex, vec2 uv) {
    vec2 texSize = textureSize(tex, 0);
    vec2 pixSize = 1.0 / texSize;

    vec2 xy  = uv * texSize;
    vec2 xy1 = round(xy);

    vec2 f = 0.5 + xy - xy1;

    vec2 w0 = f * (-0.5 + f * (1.0 - 0.5 * f));
    vec2 w1 = 1.0 + f * f * (-2.5 + 1.5 * f);
    vec2 w2 = f * (0.5 + f * (2.0 - 1.5 * f));
    vec2 w3 = f * f * (-0.5 + 0.5 * f);

    vec2 w12 = w1 + w2;

    vec2 uv0 = pixSize * (xy1 - 1.5);
    vec2 uv3 = pixSize * (xy1 + 1.5);
    vec2 uvc = pixSize * (xy1 + w2 / w12 - 0.5);

    return (
        resample2DPoint(tex, uv0) * w0.x * w0.y +                  // TODO: Optimize
        resample2DLinear(tex, vec2(uvc.x, uv0.y)) * w12.x * w0.y + 
        resample2DPoint(tex, vec2(uv3.x, uv0.y)) * w3.x * w0.y + 
        resample2DLinear(tex, vec2(uv0.x, uvc.y)) * w0.x * w12.y + 
        resample2DLinear(tex, uvc) * w12.x * w12.y + 
        resample2DLinear(tex, vec2(uv3.x, uvc.y)) * w3.x * w12.y + 
        resample2DPoint(tex, vec2(uv0.x, uv3.y)) * w0.x * w3.y + 
        resample2DLinear(tex, vec2(uvc.x, uv3.y)) * w12.x * w3.y + 
        resample2DPoint(tex, uv3) * w3.x * w3.y
    );
}