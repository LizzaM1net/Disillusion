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
    return mix(a, b, h) - k * h * (1.0 - h);
}

void main() {
    vec2 uv = qt_TexCoord0;
    uv = 0.5 - abs(uv-0.5);
    float f = min(uv.x, uv.y);
    float d = smax(uv.x, uv.y, 0.05 * (0.5 - f));
    float d1 = 0.2;
    float p0 = 0.5;
    float n = -d*p0/d1/(d-p0)+u_time;
    // Tunnel walls
    float wallAlpha = 0.28;
    float wallFactor = (1.-pow(1.-wallAlpha, ceil(n) - fract(u_time)));
    fragColor = color*wallFactor;
    // Tunnel edges;
    float factor = smoothstep(0.9, 0.95, abs(fract(n)*2-1));
    fragColor = mix(fragColor, color, factor);
    // Tunnel rails
    float railFactor = 1.-smoothstep(0.3, 0.5, abs(uv.x - uv.y) / 0.05 / (0.5 - f));
    fragColor = mix(fragColor, color, railFactor*(1.-2.*f));

    // Vanish outside
    float outsideFactor = step(0., -(d-0.01));
    fragColor = mix(fragColor, vec4(0.), outsideFactor);
    // Frame
    float frameFactor = smoothstep(-0.008, -0.004, -abs(d-0.01));
    fragColor = mix(fragColor, color, frameFactor);
}
