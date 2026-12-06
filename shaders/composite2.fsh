#version 430

#include "Library/common.glsl"
#include "Library/SMAA/SMAA.glsl"

uniform sampler2D texColor(0);

in vec2 uv;

RT(outRT8); /* RENDERTARGETS: 8 */

void main() {
	#ifdef USER_SMAA
		outRT8.xy = colorEdgeDetectionSMAA(texColor(0), uv);
	#endif
}