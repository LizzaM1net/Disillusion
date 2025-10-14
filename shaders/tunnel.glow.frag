#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

// layout(binding = 1) uniform sampler2D qt_Texture0;

float getDistanceFromHollowSquare(vec2 pos) {
    float s = 0.08;
    float r = 0.02;

    pos = abs(pos);

    bool isOutside = pos.x > s || pos.y > s;

    if (isOutside) return abs(length(max(pos - s,vec2(0)))-r);

    // Handle inside of square

    // This line prevented sharp diagonal lines, uncomment this line to get the shortest distance
    return 1.0 / dot(1.0 / abs(pos - s),vec2(1))+r;
    return min(abs(pos.x - r), abs(pos.y - r));

}

//https://www.shadertoy.com/view/3s3GDn
float getGlow(float dist, float radius, float intensity) {
    return pow(radius/dist, intensity);
}

void main(void) {
    float intensity = 1.3;
    float radius = 0.015;
    vec2 uv = qt_TexCoord0.st;
    vec2 centre = vec2(0.5, 0.5);
    vec2 pos = uv- centre;

    float dist1 = getDistanceFromHollowSquare(pos - vec2(0.0, +0.11));
    float dist2 = getDistanceFromHollowSquare(pos - vec2(0.0, -0.11));
    float dist3 = getDistanceFromHollowSquare(pos - vec2(-0.22, +0.11));
    float dist4 = getDistanceFromHollowSquare(pos - vec2(+0.22, +0.11));

    float glow1 = getGlow(dist1, radius, intensity);
    float glow2 = getGlow(dist2, radius, intensity);
    float glow3 = getGlow(dist3, radius, intensity);
    float glow4 = getGlow(dist4, radius, intensity);

    vec3 col =
          + glow1 * clamp(vec3(1.0,0.0,0.0), 0.05, 1.0)
            + glow2 * clamp(vec3(0.0,1.0,0.0), 0.05, 1.0)
            + glow3 * clamp(vec3(0.0,0.0,1.0), 0.05, 1.0)
            + glow4 * clamp(vec3(0.0,0.6,0.6), 0.05, 1.0);

    //Tone mapping
    col = 1.0 - exp(-col);

    //Gamma
    col = pow(col, vec3(0.888));

    // fragColor = texture(qt_Texture0, qt_TexCoord0.st);
    fragColor = vec4(col, 1.);
}
