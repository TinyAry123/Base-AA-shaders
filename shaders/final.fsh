#version 430

#include "Library/common.glsl"
#include "Library/colorTransforms.glsl"

uniform sampler2D texColor(0), texColor(8);

in vec2 uv;

RT(outRT0); /* RENDERTARGETS: 0 */

void main() {
	#if USER_ZOOM_LEVEL == 1
		#define $sample resample2DRaw(texColor(0), ivec2(viewSize * uv))
	#else
		#define $sample USER_ZOOM_FILTER(texColor(0), 0.5 + (uv - 0.5) / float(USER_ZOOM_LEVEL))
	#endif

	#if defined USER_TAA && USER_TAA_DEBUG != 0
        #define $color vec3($sample.w)
	#else
		#define $color $sample.xyz
    #endif

    #if USER_TONEMAPPER == 0
        vec3 color = tonemapGT7(ACESCG_TO_LINSRGB(GT7_MAX_INPUT * $color));
    #elif USER_TONEMAPPER == 1
        vec3 color = tonemapACES(ACESCG_TO_LINSRGB($color));
    #else
        vec3 color = ACESCG_TO_LINSRGB($color);
    #endif

    #undef $sample
    #undef $color

    outRT0.xyz = clamp((ditherNoise(0.5 + floor(viewSize * uv)) - 0.5) / 255.0 + pow(color, vec3(1.0 / USER_GAMMA)), 0.0, 1.0);
}