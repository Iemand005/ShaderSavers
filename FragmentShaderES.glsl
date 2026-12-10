#version 300 es
precision highp float;

out vec4 FragColor;

uniform vec2 resolution;
uniform float time;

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
