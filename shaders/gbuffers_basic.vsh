#version 430

#include "Library/common.glsl"
#include "Library/colorTransforms.glsl"

uniform mat4 M4(VIEW, CLIP0);

in ivec2 vaUV2;
in vec2  vaUV0;
in vec3  vaPosition;
in vec4  vaColor;

out float lightAO;
out vec2  uvLM;
out vec3  colorBase;

mat4 M4(MODEL, CLIP0) = M4(VIEW, CLIP0) * M4(MODEL, VIEW);

void main() {
	lightAO     = SRGB_TO_LINSRGB(vaColor.w);
	uvLM        = 0.03125 + 0.00390625 * vaUV2;
	colorBase   = LINSRGB_TO_ACESCG(SRGB_TO_LINSRGB(vaColor.xyz));
	gl_Position = M4(MODEL, CLIP0) * vec4(vaPosition, 1.0);

	#ifdef USER_TAA
		gl_Position.xy += gl_Position.w * jitterN0NDC;
	#endif
}