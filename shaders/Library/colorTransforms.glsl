#define LINSRGB_TO_ACESCG(v) (MAT3_LINSRGB_TO_ACESCG * (v))
#define ACESCG_TO_LINSRGB(v) (MAT3_ACESCG_TO_LINSRGB * (v))
#define REC709_TO_REC2020(v) (MAT3_REC709_TO_REC2020 * (v))
#define REC2020_TO_REC709(v) (MAT3_REC2020_TO_REC709 * (v))
#define LINSRGB_TO_LMS(v)    (MAT3_LINSRGB_TO_LMS * (v))
#define LMS_TO_LINSRGB(v)    (MAT3_LMS_TO_LINSRGB * (v))
#define LMSCBRT_TO_OKLAB(v)  (MAT3_LMSCBRT_TO_OKLAB * (v))
#define OKLAB_TO_LMSCBRT(v)  (MAT3_OKLAB_TO_LMSCBRT * (v))
#define LINSRGB_TO_OKLAB(v)  (MAT3_LMSCBRT_TO_OKLAB * LMS_TO_LMSCBRT(MAT3_LINSRGB_TO_LMS * (v)))
#define OKLAB_TO_LINSRGB(v)  (MAT3_LMS_TO_LINSRGB * LMSCBRT_TO_LMS(MAT3_OKLAB_TO_LMSCBRT * (v)))

const float PQ_M1              =  0.1593017578125;
const float PQ_M2              =  78.84375;
const float PQ_C1              =  0.8359375;
const float PQ_C2              =  18.8515625;
const float PQ_C3              =  18.6875;
const float PQ_C               =  10000.0;
const float GT7_PEAK           =  2.5;
const float GT7_SDR_CORRECTION =  0.4;
const float GT7_BLEND_RATIO    =  0.6;
const float GT7_FADE_START     =  0.98;
const float GT7_FADE_END       =  1.16;
const float GT7_MID            =  0.538;
const float GT7_LINEAR_SEC     =  0.444;
const float GT7_TOE            =  1.28;
const float GT7_KA             =  2.963333333;
const float GT7_KB             = -3.373351238;
const float GT7_KC             = -0.539568345;
const float GT7_TARGET_UCS     =  0.602559155;
const float GT7_MAX_INPUT      =  3.67927;

const mat3 MAT3_LINSRGB_TO_ACESCG = transpose(mat3(             // CAT16. 
     0.608852023276198,  0.341401305941441,  0.049746670782362,
     0.068288187470839,  0.913617081573837,  0.018094730955324,
     0.020165883750256,  0.105415657286260,  0.874418458963485
));

const mat3 MAT3_ACESCG_TO_LINSRGB = transpose(mat3(             // CAT16. 
     1.716064755973429, -0.631503851046589, -0.084560904926841,
    -0.127788322535776,  1.144195648644215, -0.016407326108438,
    -0.024170432527587, -0.123374915078695,  1.147545347606283
));

const mat3 MAT3_REC709_TO_REC2020 = transpose(mat3(
     0.627403895934699,  0.329283038377884,  0.043313065687417,
     0.069097289358232,  0.919540395075458,  0.011362315566309,
     0.016391438875150,  0.088013307877226,  0.895595253247624
));

const mat3 MAT3_REC2020_TO_REC709 = transpose(mat3(
     1.660491002108435, -0.587641138788549, -0.072849863319885,
    -0.124550474521591,  1.132899897125960, -0.008349422604369,
    -0.018150763354905, -0.100578898008007,  1.118729661362913
));

const mat3 MAT3_LINSRGB_TO_LMS = transpose(mat3(
	 0.412221470800000,  0.536332536300000,  0.051445992900000,
	 0.211903498200000,  0.680699545100000,  0.107396956600000,
	 0.088302461900000,  0.281718837600000,  0.629978700500000
));

const mat3 MAT3_LMS_TO_LINSRGB = transpose(mat3(
	 4.076741662100000, -3.307711591300000,  0.230969929200000,
	-1.268438004600000,  2.609757401100000, -0.341319396500000,
	-0.004196086300000, -0.703418614700000,  1.707614701000000
));

const mat3 MAT3_LMSCBRT_TO_OKLAB = transpose(mat3(
	 0.210454255300000,  0.793617785000000, -0.004072046800000,
	 1.977998495100000, -2.428592205000000,  0.450593709900000,
	 0.025904037100000,  0.782771766200000, -0.808675766000000
));

const mat3 MAT3_OKLAB_TO_LMSCBRT = transpose(mat3(
	 1.000000000000000,  0.396337777400000,  0.215803757300000,
	 1.000000000000000, -0.105561345800000, -0.063854172800000,
	 1.000000000000000, -0.089484177500000, -1.291485548000000
));

#define $declare(type)                             \
                                                   \
type LMS_TO_LMSCBRT(type v) {                      \
    return sign(v) * pow(abs(v), type(1.0 / 3.0)); \
}                                                  \

$declare(float)
$declare(vec2)
$declare(vec3)
$declare(vec4)

#undef $declare

#define $declare(type)        \
                              \
type LMSCBRT_TO_LMS(type v) { \
	return v * v * v;         \
}                             \

$declare(float)
$declare(vec2)
$declare(vec3)
$declare(vec4)

#undef $declare

#define $declare(type, ...)    \
                               \
type LINSRGB_TO_SRGB(type v) { \
    return type(__VA_ARGS__);  \
}                              \

#define $expression(v) 809.0 / 258400.0 >= v ? 12.92 * v : 1.055 * pow(v, 5.0 / 12.0) - 0.055

$declare(float, $expression(v))
$declare(vec2, $expression(v.x), $expression(v.y))
$declare(vec3, $expression(v.x), $expression(v.y), $expression(v.z))
$declare(vec4, $expression(v.x), $expression(v.y), $expression(v.z), $expression(v.w))

#undef $expression
#undef $declare

#define $declare(type, ...)    \
                               \
type SRGB_TO_LINSRGB(type v) { \
    return type(__VA_ARGS__);  \
}                              \

#define $expression(v) v <= 0.04045 ? v / 12.92 : pow((0.055 + v) / 1.055, 2.4)

$declare(float, $expression(v))
$declare(vec2, $expression(v.x), $expression(v.y))
$declare(vec3, $expression(v.x), $expression(v.y), $expression(v.z))
$declare(vec4, $expression(v.x), $expression(v.y), $expression(v.z), $expression(v.w))

#undef $expression
#undef $declare

#define $declare(type)                                                              \
                                                                                    \
type tonemapACES(type v) {                                                          \
    return step(0.0, v) * (v * (0.03 + 2.51 * v) / (v * (0.59 + 2.43 * v) + 0.14)); \
}                                                                                   \

$declare(float)
$declare(vec2)
$declare(vec3)
$declare(vec4)

#undef $declare

float LINEAR_TO_ST2084(float v) {
    float y  = v * 100.0 / PQ_C;
    float ym = pow(max(y, 0.0), PQ_M1);
    
    return pow((PQ_C1 + PQ_C2 * ym) / (1.0 + PQ_C3 * ym), PQ_M2);
}

float ST2084_TO_LINEAR(float v) {
    float np = pow(clamp(v, 0.0, 1.0), 1.0 / PQ_M2);
    float l  = max(np - PQ_C1, 0.0) / (PQ_C2 - PQ_C3 * np);
    
    return pow(l, 1.0 / PQ_M1) * PQ_C / 100.0;
}

vec3 RGB_TO_ICTCP(vec3 v) {
    const mat3 LMS = transpose(mat3(
         1688.0,  2146.0,  262.0 ,
         683.0 ,  2951.0,  462.0 ,
         99.0  ,  309.0 ,  3688.0
    )) / 4096.0;

    const mat3 ICTCP = transpose(mat3(
         2048.0 ,  2048.0 ,  0.0   ,
         6610.0 , -13613.0,  7003.0,
         17933.0, -17390.0, -543.0
    )) / 4096.0;

    vec3 lms = LMS * v;
    
    return ICTCP * vec3(
        LINEAR_TO_ST2084(lms.x),
        LINEAR_TO_ST2084(lms.y),
        LINEAR_TO_ST2084(lms.z)
    );
}

vec3 ICTCP_TO_RGB(vec3 v) {
    const mat3 LMS = transpose(mat3(
         1.0,  0.00860904,  0.111030,
         1.0, -0.00860904, -0.111030,
         1.0,  0.56003100, -0.320627
    ));

    const mat3 RGB = transpose(mat3(
         3.4366100, -2.5064500,  0.0698454,
        -0.7913300,  1.9836000, -0.1922710,
        -0.0259499, -0.0989137,  1.1248600
    ));

    vec3 lms = LMS * v;
    
    return max(RGB * vec3(
        ST2084_TO_LINEAR(lms.x),
        ST2084_TO_LINEAR(lms.y),
        ST2084_TO_LINEAR(lms.z)
    ), 0.0);
}

float lumaCurveGT7(float v) {
    if (v <= 0.0) return 0.0;
    
    float weightLinear = smoothstep(0.0, GT7_MID, v);
    float weightToe    = 1.0 - weightLinear;
    float shoulder     = GT7_KA + GT7_KB * exp(v * GT7_KC);
    
    if (v < GT7_LINEAR_SEC * GT7_PEAK) return weightToe * GT7_MID * pow(v / GT7_MID, GT7_TOE) + weightLinear * v;
    
    return shoulder;
}

float chromaCurveGT7(float v) {
    return 1.0 - smoothstep(GT7_FADE_START, GT7_FADE_END, v);
}

vec3 tonemapGT7(vec3 v) {
    vec3 rgb2020 = REC709_TO_REC2020(v);

    vec3  ucs         = RGB_TO_ICTCP(rgb2020);
    vec3  skewedRgb   = vec3(lumaCurveGT7(rgb2020.x), lumaCurveGT7(rgb2020.y), lumaCurveGT7(rgb2020.z));
    vec3  skewedUcs   = RGB_TO_ICTCP(skewedRgb);
    float chromaScale = chromaCurveGT7(ucs.x / GT7_TARGET_UCS);
    vec3  scaledUcs   = vec3(skewedUcs.x, ucs.yz * chromaScale);
    vec3  scaledRgb   = ICTCP_TO_RGB(scaledUcs);
    vec3  blended     = mix(skewedRgb, scaledRgb, GT7_BLEND_RATIO);
    vec3  mapped2020  = clamp(blended * GT7_SDR_CORRECTION, 0.0, 1.0);

    return REC2020_TO_REC709(mapped2020);
}

vec3 ditherNoise(vec2 xy) {
    uvec3 v = 1013904223u + 1664525u * uvec3(xy, floatBitsToUint(float(frameCounter)));
    
    v.x += v.y * v.z;
    v.y += v.z * v.x;
    v.z += v.x * v.y;
    v   ^= v >> 16u;
    v.x += v.y * v.z;
    v.y += v.z * v.x;
    v.z += v.x * v.y;
    
    return vec3(v.yzx) / 4294967295.0;
}

vec4 resample2DLinearLM(sampler2D tex, vec2 uv) {
    ivec2 texSizeInt  = textureSize(tex, 0);
    ivec2 texMaxIndex = texSizeInt - 1;
    
    vec2 xyTCMin = texSizeInt * uv - 0.5;
    vec2 xyTC00  = floor(xyTCMin);
    vec2 t       = xyTCMin - xyTC00;
    ivec2 ij00   = ivec2(xyTC00);

    #define $interpolateY(dx)                                                                          \
                                                                                                       \
    mix(                                                                                               \
        SRGB_TO_LINSRGB(resample2DRaw(tex, clamp(ivec2(dx, 0) + ij00, ivec2(0, 0), texMaxIndex)).xyz), \
        SRGB_TO_LINSRGB(resample2DRaw(tex, clamp(ivec2(dx, 1) + ij00, ivec2(0, 0), texMaxIndex)).xyz), \
        t.y                                                                                            \
    )                                                                                                  \

    return vec4(LINSRGB_TO_ACESCG(mix($interpolateY(0), $interpolateY(1), t.x)), 1.0);

    #undef $interpolateY
}

vec4 resample2DCatmullRomLM(sampler2D tex, vec2 uv) {
    ivec2 texSizeInt  = textureSize(tex, 0);
    ivec2 texMaxIndex = texSizeInt - 1;
    
    vec2 xyTCMin = texSizeInt * uv - 1.5;
    vec2 xyTC00  = floor(xyTCMin);
    vec2 t       = xyTCMin - xyTC00;
    ivec2 ij00   = ivec2(xyTC00);

    #define $interpolateY(dx)                                                                          \
                                                                                                       \
    mixCatmullRom(                                                                                     \
        SRGB_TO_LINSRGB(resample2DRaw(tex, clamp(ivec2(dx, 0) + ij00, ivec2(0, 0), texMaxIndex)).xyz), \
        SRGB_TO_LINSRGB(resample2DRaw(tex, clamp(ivec2(dx, 1) + ij00, ivec2(0, 0), texMaxIndex)).xyz), \
        SRGB_TO_LINSRGB(resample2DRaw(tex, clamp(ivec2(dx, 2) + ij00, ivec2(0, 0), texMaxIndex)).xyz), \
        SRGB_TO_LINSRGB(resample2DRaw(tex, clamp(ivec2(dx, 3) + ij00, ivec2(0, 0), texMaxIndex)).xyz), \
        t.y                                                                                            \
    )                                                                                                  \

    return vec4(LINSRGB_TO_ACESCG(mixCatmullRom($interpolateY(0), $interpolateY(1), $interpolateY(2), $interpolateY(3), t.x)), 1.0);

    #undef $interpolateY
}