shader_type canvas_item;
uniform float dissolve_progress : hint_range(0.0, 1.0) = 1.0;
varying vec4 tint;
void vertex() { tint = COLOR; }
float hash_cell(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7))) * 43758.5453); }
float noise_field(vec2 p) {
    vec2 i=floor(p), f=fract(p); vec2 u=f*f*(3.0-2.0*f);
    return mix(mix(hash_cell(i),hash_cell(i+vec2(1.0,0.0)),u.x),mix(hash_cell(i+vec2(0.0,1.0)),hash_cell(i+vec2(1.0,1.0)),u.x),u.y);
}
void fragment() {
    vec4 original=texture(TEXTURE,UV)*tint;
    float grains=noise_field(UV*vec2(42.0,58.0))*.74+noise_field(UV*vec2(102.0,133.0))*.26;
    float edge=grains-mix(-.12,1.12,dissolve_progress);
    float visible=smoothstep(-.035,.035,edge);
    float rim=(1.0-smoothstep(.0,.09,abs(edge)))*smoothstep(.02,.12,dissolve_progress);
    COLOR=vec4(mix(original.rgb,vec3(.95,.025,.075),rim*.8),original.a*visible);
}
