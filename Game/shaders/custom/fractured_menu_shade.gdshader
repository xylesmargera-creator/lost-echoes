shader_type canvas_item;
render_mode unshaded;
void fragment(){
    vec2 p=UV*vec2(1920.,1080.);
    float edge=smoothstep(.57,1.23,length((UV-vec2(.54,.46))*vec2(1.43,1.42)));
    // Center-cover loses part of the dark left margin in narrower windows.
    p.x-=.58*max(0.,960.-540.*SCREEN_PIXEL_SIZE.y/SCREEN_PIXEL_SIZE.x);
    float t=smoothstep(503.,944.-p.y*.16,p.x);
    float shade=1.-(1.-.38*edge)*mix(.074,1.,t);
    COLOR=vec4(mix(vec3(.006,.004,.021),vec3(.014,.007,.036),t),shade);
}