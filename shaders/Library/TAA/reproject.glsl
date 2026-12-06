mat4 M4(GBMODEL, GBCLIP0)    = M4(GBVIEW, GBCLIP0) * M4(GBMODEL, GBVIEW);
mat4 M4(N1GBVIEW, N1GBMODEL) = inverse(M4(N1GBMODEL, N1GBVIEW));
mat4 M4(N1GBNDC, N1GBCLIP1)  = inverse(M4(N1GBVIEW, N1GBCLIP0));

vec4 positionN0CameraToN1Camera = vec4(cameraPosition - cameraPositionN1, 0.0);

vec3 N0SCREEN_TO_N1SCREEN(vec3 v) { // N0 --> N1 UV-space. 
    vec4 positionN0CLIP1 = M4(GBNDC, GBCLIP1) * vec4(2.0 * v - 1.0, 1.0);

    vec4 positionN1CLIP0 = (M4(N1GBVIEW, N1GBCLIP0) * M4(N1GBMODEL, N1GBVIEW)) * vec4((positionN0CameraToN1Camera + M4(GBVIEW, GBMODEL) * vec4(positionN0CLIP1.xyz / positionN0CLIP1.w, 1.0)).xyz, 1.0);

    return 0.5 + 0.5 * positionN1CLIP0.xyz / positionN1CLIP0.w;
}

vec3 N1SCREEN_TO_N0SCREEN(vec3 v) { // N1 --> N0 UV-space. 
    vec4 positionN1CLIP1 = M4(N1GBNDC, N1GBCLIP1) * vec4(2.0 * v - 1.0, 1.0);

    vec4 positionN0CLIP0 = M4(GBMODEL, GBCLIP0) * vec4((M4(N1GBVIEW, N1GBMODEL) * vec4(positionN1CLIP1.xyz / positionN1CLIP1.w, 1.0) - positionN0CameraToN1Camera).xyz, 1.0);

    return 0.5 + 0.5 * positionN0CLIP0.xyz / positionN0CLIP0.w;
}