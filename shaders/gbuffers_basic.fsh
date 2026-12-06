#version 430

#include "Library/common.glsl"
#include "Library/colorTransforms.glsl"

uniform sampler2D texLM;

in float lightAO;
in vec2  uvLM;
in vec3  colorBase;

RT(outRT0); /* RENDERTARGETS: 0 */

void main() {
	outRT0.xyz = lightAO * colorBase * resample2DLinearLM(texLM, uvLM).xyz;
}