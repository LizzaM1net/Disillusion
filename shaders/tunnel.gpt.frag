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

// void main() {
//     vec2 uv = qt_TexCoord0;
//     uv -= vec2(0.5);
//     uv = abs(uv);
//     uv += vec2(0.5);
//     float f = min(uv.x, uv.y);
//     float d = smax(uv.x, uv.y, 0.1 * (f - 0.5));
//     float d1 = 0.2;
//     float p0 = 0.5;
//     float n = d*(-p0)/d1/(d-p0);
//     n -= fract(u_time);
//     fragColor = vec4(0., 0., 0., 0.);
//     // Tunnel walls
//     float wallGlow = (floor(abs(n))-fract(u_time))/10.;
//     fragColor = mix(fragColor, color, 1.-exp(-wallGlow));
//     // Tunnel edges
//     float factor = smoothstep(0.93, 0.95, abs(fract(n)*2.-1.));
//     // float factor = step(0.95, fract(n));
//     fragColor = mix(fragColor, color, factor);
//     // float h = clamp(0.5 + 0.5 * (uv.x - uv.y) / 0.1 / floor(abs(n)), 0.0, 1.0);
//     // fragColor = vec4(vec3(abs(mod(n, 2.)-1.)), 1.);
// }

float sdRoundRect(vec2 p, vec2 size, float r) {
    vec2 d = abs(p) - size + vec2(r);
    return length(max(d, 0.0)) - r;
}

float layerRoundedRects(vec2 p, float spacing, float r) {
    float dn = max(abs(p.x/2.), abs(p.y/2.));
    dn = 0.5-dn;

    float d1 = 0.2;
    float p0 = 0.5;
    float n = dn*(d1-p0)/d1/(dn-p0);

    float layerIndex = floor(n);

    // return floor(n)/10.;
    // Получаем расстояние от центра по максимальной оси — псевдо-радиус
    // float layerIndex = floor(max(abs(p.x), abs(p.y)) / spacing);

    // Ограничим layerIndex, чтобы не было отрицательных значений
    layerIndex = max(layerIndex, 0.0);

    // return layerIndex/10.;

    // Вычислим размер текущего слоя прямоугольника
    float s = layerIndex * spacing;

    // Вычислим SDF до этого прямоугольника
    float d = sdRoundRect(p, vec2(s), 0.1*s);

    return d;
    return step(0.08, d) - step(0.1, d);

    // Нарисуем границу прямоугольника
    float edge = 0.01;
    return smoothstep(edge, -edge, d);
}

void main() {
    vec2 uv = qt_TexCoord0 * 2.0 - 1.0;
    float glow = layerRoundedRects(uv, 0.1, 0.5);
    fragColor = vec4(glow * color.rgb, glow) * qt_Opacity;
}
