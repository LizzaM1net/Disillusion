#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 color;
    float u_time;
};

float smax(float a, float b, float k) {
    float h = clamp(0.5 + 0.5 * (a - b) / k, 0.0, 1.0);
    // return h;
    return mix(b, a, h) + k * h * (1.0 - h);
}

// void main() {
//     vec2 uv = qt_TexCoord0;
//     uv -= vec2(0.5);
//     uv = abs(uv);
//     uv += vec2(0.5);
//     float d = smax(uv.x, uv.y, 0.03);
//     fragColor = vec4(vec3(step(0.9, d)), 1.);
//     // fragColor = vec4(vec3(d), 1.);
// }

void main() {
    vec2 uv = qt_TexCoord0;
    uv = 0.5 - abs(uv-0.5);
    float f = min(uv.x, uv.y);
    float d = 1.-smax(uv.x, uv.y, 0.1 * (f - 0.5));
    float d1 = 0.2;
    float p0 = 0.5;
    float n = d*p0/d1/(d-p0);
    fragColor = vec4(0., 0., 0., 0.);
    fragColor = mix(fragColor, color, floor(n)/10.);
    return;
    n += fract(u_time);
    fragColor = vec4(0., 0., 0., 0.);
    fragColor = mix(fragColor, color, n/10.);
    return;
    // Tunnel walls
    float wallGlow = (ceil(n)-fract(u_time));
    fragColor = mix(fragColor, color, 1.-exp(wallGlow));
    // Tunnel edges
    float edgeBlur = smoothstep(-0.75, -0.5, -d);
    float factor = smoothstep(0.9-edgeBlur, 0.95, fract(n)*2.-1.);
    // float factor = step(0.95, fract(n));
    fragColor = mix(fragColor, color, factor);
    // float h = clamp(0.5 + 0.5 * (uv.x - uv.y) / 0.1 / floor(n), 0.0, 1.0);
    // fragColor = vec4(vec3(abs(mod(n, 2.)-1.)), 1.);
}
