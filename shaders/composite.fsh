#version 430

#include "Library/common.glsl"
#include "Library/colorTransforms.glsl"
#include "Library/TAA/reproject.glsl"

uniform sampler2D texColor(0), texColor(1), texDepth(0);

in vec2 uv;

RT(outRT0, outRT2); /* RENDERTARGETS: 0,2 */

void main() {
	#ifdef USER_TAA
		vec2 xyTC = floor(viewSize * uv);
		ivec2 ij  = ivec2(xyTC);

		float temp = 0.5 * frameMod2;

		outRT0 = vec4(resample2DRaw(texColor(0), ij).xyz, resample2DRaw(texDepth(0), ij).x);
		outRT2 = vec4(N0SCREEN_TO_N1SCREEN(vec3(texelSize * (0.75 + xyTC - temp), outRT0.w)).xy, N1SCREEN_TO_N0SCREEN(vec3(texelSize * (0.25 + temp + xyTC), resample2DRaw(texColor(1), ij).w)).xy);
	#else
		outRT0 = resample2DRaw(texColor(0), ivec2(viewSize * uv));
	#endif
}