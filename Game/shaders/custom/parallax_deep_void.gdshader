shader_type canvas_item;
render_mode unshaded;

uniform vec2 panel_size = vec2(600.0,400.0);
uniform vec2 vertices[8];
uniform int vertex_count = 6;
uniform vec4 top_tint : source_color;
uniform vec4 bottom_tint : source_color;
uniform vec4 edge_tint : source_color;
uniform vec3 accent : source_color = vec3(0.4,0.35,0.7);
uniform float edge_width = 1.0;
uniform float reflection = 0.04;
uniform float frame_mode = 0.0;
uniform float facet = 0.0;
uniform vec2 notch_size = vec2(0.0);
uniform vec2 notch_center = vec2(1.0,0.5);

void fragment() {
    vec4 inherited_tint = COLOR;
    vec2 pixel = UV * panel_size;
    float distance_to_edge = -100000.0;
    for (int i = 0; i < 8; i++) {
        if (i >= vertex_count) { break; }
        vec2 a = vertices[i] * panel_size;
        vec2 b = vertices[(i + 1) % vertex_count] * panel_size;
        vec2 e = b - a;
        vec2 v = pixel - a;
        float signed_distance = (v.x * e.y - v.y * e.x) / max(length(e),0.001);
        distance_to_edge = max(distance_to_edge, signed_distance);
    }
    if (notch_size.x > 0.0 && notch_size.y > 0.0) {
        vec2 nq = abs(pixel - notch_center * panel_size) - notch_size;
        float cut_distance = length(max(nq,vec2(0.0))) + min(max(nq.x,nq.y),0.0);
        distance_to_edge = max(distance_to_edge,-cut_distance);
    }
    float coverage = 1.0 - smoothstep(-0.8,0.4,distance_to_edge);
    float border = smoothstep(-edge_width-0.8,-edge_width+0.2,distance_to_edge);
    vec4 tint = mix(top_tint,bottom_tint,UV.y);
    // Ordinary alpha transmission preserves the approved 98%-opaque glass.
    // Do not take the canvas screen snapshot: native blur passes own that copy.
    vec3 fill = tint.rgb;
    float diagonal = 1.0-smoothstep(0.0,0.48,abs(UV.x*0.75+UV.y*0.30-0.37));
    fill += accent * reflection * diagonal * diagonal;
    // Broad calm facets, not grids, scanning lines or circuitry.
    float plane = 1.0-smoothstep(-0.003,0.003,UV.x-UV.y*0.34-0.12);
    fill += accent * facet * plane;
    float strength = edge_tint.a;
    if (frame_mode > 0.5 && frame_mode < 1.5) {
        strength *= 0.13+0.87*pow(abs(UV.x-UV.y),2.0);
    } else if (frame_mode > 1.5) {
        strength *= 0.17+0.83*pow(1.0-UV.y,4.0);
    }
    vec3 edge = mix(edge_tint.rgb,edge_tint.rgb*vec3(0.68,0.9,1.2),UV.x);
    COLOR = vec4(mix(fill,edge,border*strength),coverage*tint.a) * inherited_tint;
}
