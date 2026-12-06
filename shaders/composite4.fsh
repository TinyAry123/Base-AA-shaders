#version 430

#include "Library/common.glsl"
#include "Library/SMAA/SMAA.glsl"

uniform sampler2D texColor(0), texColor(9);

in vec2 uv;

RT(outRT0); /* RENDERTARGETS: 0 */

void main() {
	#ifdef USER_SMAA
		outRT0 = neighborhoodBlendingSMAA(texColor(0), texColor(9), uv);
	#else
		outRT0 = resample2DRaw(texColor(0), ivec2(viewSize * uv));
	#endif
}