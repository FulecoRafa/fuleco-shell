#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float time;
    float viewportWidth;
    float viewportHeight;
} ubuf;

float hash21(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

float valueNoise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(
        mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
        mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0)), f.x),
        f.y
    );
}

float fbm(vec2 p) {
    float value = 0.0;
    float amplitude = 0.52;
    mat2 rotation = mat2(0.80, 0.60, -0.60, 0.80);
    for (int octave = 0; octave < 5; ++octave) {
        value += amplitude * valueNoise(p);
        p = rotation * p * 2.03 + 17.17;
        amplitude *= 0.48;
    }
    return value;
}

float softMass(vec2 p, vec2 center, vec2 scale, float phase) {
    vec2 q = (p - center) / scale;
    float body = exp(-dot(q, q) * 1.25);
    float displacement = fbm(q * 1.65 + vec2(phase, -phase * 0.71));
    return body * smoothstep(0.22, 0.92, displacement + body * 0.45);
}

void main() {
    vec2 uv = qt_TexCoord0;
    float aspect = ubuf.viewportWidth / max(ubuf.viewportHeight, 1.0);
    vec2 p = vec2((uv.x - 0.5) * aspect, uv.y - 0.5);
    float t = ubuf.time * 0.035;

    float lowerLeft = softMass(p, vec2(-0.58, 0.37), vec2(0.72, 0.28), t);
    float upperRight = softMass(p, vec2(0.53, -0.23), vec2(0.47, 0.33), -t * 0.83 + 4.1);
    float lowerRight = softMass(p, vec2(0.48, 0.43), vec2(0.54, 0.22), t * 0.61 + 8.7);
    float purple = clamp(lowerLeft + upperRight * 0.92 + lowerRight * 0.48, 0.0, 1.0);

    vec3 color = vec3(0.0025, 0.003, 0.0025);
    color += vec3(0.075, 0.012, 0.17) * purple;
    color += vec3(0.16, 0.025, 0.34) * pow(purple, 2.15);

    vec2 pixels = uv * vec2(ubuf.viewportWidth, ubuf.viewportHeight);
    vec2 dotCell = abs(fract((pixels + 0.5) / 24.0) - 0.5) * 24.0;
    float dotGrid = 1.0 - smoothstep(0.55, 1.15, length(dotCell));
    vec2 majorCell = abs(fract(pixels / 96.0) - 0.5) * 96.0;
    float majorGrid = 1.0 - smoothstep(0.25, 0.85, min(majorCell.x, majorCell.y));

    color += vec3(0.29, 0.31, 0.25) * dotGrid * 0.19;
    color += vec3(0.22, 0.16, 0.34) * majorGrid * (0.055 + purple * 0.08);
    fragColor = vec4(color * ubuf.qt_Opacity, ubuf.qt_Opacity);
}
