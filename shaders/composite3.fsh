#version 430

#include "Library/common.glsl"
#include "Library/SMAA/SMAA.glsl"

uniform sampler2D texColor(8), texColor(14), texColor(15);

in vec2 uv;

RT(outRT9); /* RENDERTARGETS: 9 */

void main() {
	#ifdef USER_SMAA
		outRT9 = blendingWeightCalculationSMAA(texColor(14), texColor(15), texColor(8), uv);
	#endif
}