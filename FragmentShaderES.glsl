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
    float phase = time * 0.12;
    float redWidth = 0.25 + 0.08 * sin(phase);
    float blueWidth = 0.25 + 0.08 * sin(phase + 1.5707963);
    float greenWidth = 0.25 + 0.08 * sin(phase + 3.1415926);
    float redBlueEdge = redWidth;
    float blueGreenEdge = redWidth + blueWidth;
    float greenYellowEdge = redWidth + blueWidth + greenWidth;
    float x = gl_FragCoord.x / resolution.x;
    float blend = 0.045;

    vec3 color = mix(vec3(1.0, 0.0, 0.0), vec3(0.0, 0.0, 1.0),
        smoothstep(redBlueEdge - blend, redBlueEdge + blend, x));
    color = mix(color, vec3(0.0, 1.0, 0.0),
        smoothstep(blueGreenEdge - blend, blueGreenEdge + blend, x));
    color = mix(color, vec3(1.0, 1.0, 0.0),
        smoothstep(greenYellowEdge - blend, greenYellowEdge + blend, x));
    FragColor = vec4(color, 1.0);
}
