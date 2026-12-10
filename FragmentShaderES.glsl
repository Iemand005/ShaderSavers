#version 300 es
precision highp float;

out vec4 FragColor;

uniform vec2 resolution;
uniform float time;

mat2 rot(float a) {
    float s = sin(a), c = cos(a);
    return mat2(c, -s, s, c);
}

float smin(float a, float b, float k) {
    float h = clamp(0.5 + 0.5 * (b - a) / k, 0.0, 1.0);
    return mix(b, a, h) - k * h * (1.0 - h);
}

float map(vec3 p) {
    p.xy *= rot(time * 0.1);
    p.xz *= rot(time * 0.05);

    float sphere1 = length(p) - (1.2 + 0.3 * sin(time * 2.0));

    vec3 p2 = p;
    p2.x += sin(time * 1.5) * 2.0;
    p2.z += cos(time * 1.8) * 1.5;
    float sphere2 = length(p2) - 0.6;

    vec3 p3 = p;
    p3.yz *= rot(time * 0.8);
    vec2 q = vec2(length(p3.xz) - 2.5, p3.y);
    float torus = length(q) - 0.2;

    float vloeistof = smin(sphere1, sphere2, 0.6);
    vloeistof = smin(vloeistof, torus, 0.4);
    vloeistof += sin(p.x * 4.0 + time) * sin(p.y * 4.0 + time) * sin(p.z * 4.0) * 0.05;

    return vloeistof;
}

void main() {
    vec2 uv = (gl_FragCoord.xy - 0.5 * resolution.xy) / resolution.y;

    vec3 ro = vec3(0.0, 0.0, -5.0);
    vec3 rd = normalize(vec3(uv, 1.0));

    float dO = 0.0;
    int maxSteps = 60;
    float dS = 0.0;

    for (int i = 0; i < maxSteps; i++) {
        vec3 p = ro + rd * dO;
        dS = map(p);
        dO += dS;
        if (dO > 10.0 || abs(dS) < 0.001) break;
    }

    vec3 color = vec3(0.0);

    if (dS < 0.001) {
        vec3 p = ro + rd * dO;
        color.r = 0.5 + 0.5 * sin(p.x + time);
        color.g = 0.5 + 0.5 * sin(p.y + time * 1.3 + 2.0);
        color.b = 0.5 + 0.5 * sin(p.z + time * 1.6 + 4.0);
        color *= 1.2 - (dO * 0.15);
    } else {
        color = vec3(0.02, 0.01, 0.05) * (1.0 - length(uv));
    }

    color += vec3(0.3, 0.1, 0.5) * (1.0 / (1.0 + dO * dO * 0.2));
    color = clamp(color, 0.0, 1.0);
    color = pow(color, vec3(0.4545));

    FragColor = vec4(color, 1.0);
}
