#define transparentCheck           alphaTestRef
#define cameraPositionN1           previousCameraPosition
#define MAT4_UV_TO_UV              textureMatrix
#define MAT4_MODEL_TO_VIEW         modelViewMatrix
#define MAT4_GBMODEL_TO_GBVIEW     gbufferModelView
#define MAT4_GBVIEW_TO_GBMODEL     gbufferModelViewInverse
#define MAT4_N1GBMODEL_TO_N1GBVIEW gbufferPreviousModelView
#define MAT4_N1GBVIEW_TO_N1GBMODEL gbufferPreviousModelViewInverse
#define MAT4_VIEW_TO_CLIP0         projectionMatrix
#define MAT4_GBVIEW_TO_GBCLIP0     gbufferProjection
#define MAT4_GBNDC_TO_GBCLIP1      gbufferProjectionInverse
#define MAT4_N1GBVIEW_TO_N1GBCLIP0 gbufferPreviousProjection
#define MAT4_N1GBNDC_TO_N1GBCLIP1  gbufferPreviousProjectionInverse
#define M4(a, b)                   MAT4_##a##_TO_##b
#define texLM                      lightmap
#define texGB                      gtexture
#define texColor(n)                colortex##n
#define texDepth(n)                depthtex##n
#define RT(...)                    out vec4 __VA_ARGS__