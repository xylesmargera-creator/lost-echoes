shader_type canvas_item;
render_mode unshaded;

uniform float travel_time = 0.0;
instance uniform float lane = 0.0;

void fragment() {
    // Break the long conductors into uneven lengths that actually overtake the scenery.
    float x = SCREEN_UV.x;
    float seed = fract(sin(lane * 72.391 + 1.7) * 1573.48);
    float flow = fract((x + travel_time * mix(1.05, 2.4, seed)) * mix(1.2, 3.1, seed) + lane * .419);
    float packet = smoothstep(.015, .048, flow) * (1.0 - smoothstep(.28, .77, flow));
    COLOR.a *= .13 + .87 * packet;
}
