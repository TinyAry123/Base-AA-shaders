#version 430

#include "Library/common.glsl"

uniform mat4 M4(MODEL, VIEW), M4(VIEW, CLIP0);

in vec2 vaUV0;
in vec3 vaPosition;

out vec2 uv;

mat4 M4(MODEL, CLIP0) = M4(VIEW, CLIP0) * M4(MODEL, VIEW);

void main() {
	uv          = vaUV0;
	gl_Position = M4(MODEL, CLIP0) * vec4(vaPosition, 1.0);
}