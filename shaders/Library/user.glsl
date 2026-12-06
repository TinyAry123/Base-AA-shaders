#define USER_TAA
// #define USER_SMAA
#define USER_GAMMA       2.2             // [2.2 2.4]. 
#define USER_TAA_DEBUG   0               // [0 1 2 3]. 
#define USER_TONEMAPPER  0               // [0 1 2]. 
#define USER_ZOOM_LEVEL  1               // [1 2 4 8 16]. 
#define USER_ZOOM_FILTER resample2DPoint // [resample2DPoint resample2DLinear resample2DSmooth resample2DCatmullRom]. 

#ifdef USER_SMAA
    #undef USER_TAA
#endif