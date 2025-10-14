#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 color;
    // float u_time;
};

void main() {
    vec2 uv = qt_TexCoord0;
    uv -= vec2(0.5);
    uv = abs(uv);
    uv += vec2(0.5);
    float d = max(uv.x, uv.y);
    float d1 = 0.2;
    float p0 = 0.5;
    // float n = 0.5*(0.2-d)/(0.2*d-0.5*0.2);
    float n = d*(d1-p0)/d1/(d-p0);
    // n -= fract(u_time);
    fragColor = vec4(0., 0., 0., 0.);
    // float faceGlow = (floor(abs(n))-fract(u_time))/10.;
    float faceGlow = min(floor(-n-1)/10., 1.);
    fragColor = mix(fragColor, color, faceGlow);
    // float factor = step(0.9, fract(n));
    float factor = smoothstep(0.89, 0.91, fract(n));
    fragColor = mix(fragColor, color, factor);
}
