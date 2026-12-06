#version 430

#include "Library/common.glsl"
#include "Library/colorTransforms.glsl"

uniform float     transparentCheck;
uniform sampler2D texGB, texLM;

in float lightAO;
in vec2  uvGB, uvLM;
in vec3  colorBase;

RT(outRT0); /* RENDERTARGETS: 0 */

void main() {
	outRT0 = texture(texGB, uvGB);

	if (outRT0.w < transparentCheck) discard;

	outRT0 = vec4(lightAO * colorBase * LINSRGB_TO_ACESCG(SRGB_TO_LINSRGB(outRT0.xyz)) * resample2DLinearLM(texLM, uvLM).xyz, inversesqrt(2.0));
}