#version 430

#include "Library/common.glsl"
#include "Library/TAA/blend.glsl"

uniform sampler2D texColor(0), texColor(1), texColor(2);

in vec2 uv;

RT(outRT0, outRT1); /* RENDERTARGETS: 0,1 */

void main() {
	#ifdef USER_TAA
		blendTAA(texColor(0), texColor(1), texColor(2), uv, outRT0, outRT1);
	#else
		outRT0 = resample2DRaw(texColor(0), ivec2(viewSize * uv));
	#endif
}