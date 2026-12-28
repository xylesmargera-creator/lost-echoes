shader_type canvas_item;
render_mode unshaded;

// The mesh follows the cutting edge. U travels from the raised axe to impact.
// V measures distance inward from the polished outside of the blade.
uniform float head = 0.0;
uniform float tail = 0.0;
uniform float fade = 1.0;

float line_at(float d, float half_width) {
    return 1.0 - smoothstep(half_width * 0.4, half_width, abs(d));
}

void fragment() {
    float u = UV.x;
    float v = UV.y;
    float run = max(0.01, head - tail);
    float s = clamp((u - tail) / run, 0.0, 1.0);
    float cap = smoothstep(0.0, 0.033, head-u);
    float pressure = pow(max(0.0, sin(3.14159 * pow(s, 1.42))), 0.72);
    float edge = 0.26 - 0.13 * pressure;
    float width = 0.63 * pressure;
    float d = v - edge;
    float inner = d / max(0.002, width);
    // Cold silver lip, saturated turquoise bevel, transparent feather inside.
    float lip = line_at(d, 0.015 + 0.042 * pressure);
    float tint = smoothstep(-0.02,0.07,d) * (1.0-smoothstep(0.21,1.0,inner));
    float wash = exp(-abs(d)*9.0) * pressure;
    float flash = line_at(inner - 0.23 + s*0.18, 0.046) * pressure;
    float echo = line_at(d + 0.038 + 0.064 * pressure, 0.017) * smoothstep(0.16,0.48,s);
    float filament = line_at(d - width*0.89, 0.018) * smoothstep(0.53,0.94,s);
    float bands = sin((inner+s*0.43)*52.0 + s*3.0);
    vec3 cyan = mix(vec3(0.0,0.43,0.62), vec3(0.04,1.0,0.93),
                    clamp(1.0-inner + 0.11*bands,0.0,1.0));
    vec3 silver = vec3(0.94,1.0,1.0);
    vec3 color = mix(cyan, silver, clamp(lip+flash*0.54+echo*0.42,0.0,1.0));
    float body = max(lip, tint*(0.78+0.07*bands));
    float alpha = max(body+0.37*wash,max(echo*0.77,filament*0.64));
    alpha *= cap * smoothstep(0.0,0.22,s) * fade;
    COLOR = vec4(color, clamp(alpha,0.0,1.0));
}
