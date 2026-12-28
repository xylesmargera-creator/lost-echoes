shader_type canvas_item;
render_mode unshaded, blend_disabled;

// RGB holds the precomputed ridges and dust. A is the star layer.
// No procedural noise, loops, additional canvas passes or screen reads.
uniform sampler2D sky_field : filter_linear_mipmap,repeat_disable;
uniform vec2 camera=vec2(0.);
uniform vec2 pivot=vec2(.5);
uniform float zoom=1.;
uniform float density=0.;

// The rectangle is opaque. Evaluate the shared camera and animation
// parameters on its four corners, leaving only local detail per pixel.
varying flat vec4 view_data;
varying flat vec4 offsets;
varying flat vec3 clock_angle;

void vertex() {
    float aspect=abs(SCREEN_MATRIX[1][1]/SCREEN_MATRIX[0][0]);
    vec2 pan=camera*vec2(aspect,1.);
    pan*=inversesqrt(1.+dot(pan,pan));
    // Keep both layers within the texture even at full zoom-out.
    pan.y*=mix(.237,.61,smoothstep(.3,1.,zoom));
    float vista=min(1.,1.89/aspect);
    view_data=vec4(aspect,vista,vista*pow(clamp(zoom,.3,3.),-.074),1.-.27*density);
    float phase=TIME*.00174532925;
    clock_angle=phase*vec3(53.,37.,728.);
    vec2 drift=sin(vec2(19.,-23.)*phase+vec2(.56,1.82));
    offsets=vec4(.5-pan*vec2(.088/2.4,.088/1.2),drift*vec2(.012,.017)-.019*pan);
}

void fragment() {
    vec2 aspect=vec2(view_data.x,1.);
    vec2 screen=(SCREEN_UV-.5)*aspect;
    vec2 world=(SCREEN_UV-pivot)*aspect;
    vec2 point=screen*view_data.z;
    vec2 st=point*vec2(1./2.4,1./1.2)+offsets.xy;
    // As the graph grows, move the two depths together. Large maps
    // need only one extra texture fetch, with no change of star pattern.
    vec2 flow=sin(clock_angle.xy+point.yx*4.6)*vec2(.005,.008);
    vec4 field=texture(sky_field,st+flow);
    vec3 mist=field.rgb;
    float stars=field.a;
    if (density<1.) {
        stars=texture(sky_field,st+mix(offsets.zw,flow,density)).a;
    }
    float flicker=.86+.19*sin(clock_angle.z+st.x*369.+st.y*281.);
    vec3 light=mix(vec3(.57,.72,1.),vec3(1.,.79,.72),smoothstep(.2,.8,fract(st.x*14.+st.y*19.)));
    float opening=1.-.84*exp(-dot(world,world)*6.8);
    float edges=1.-.41*smoothstep(.63,1.04,length(screen)*view_data.y);
    float quiet=1.-.68*smoothstep(.315,.506,abs(screen.y));
    vec3 base=texture(TEXTURE,UV).rgb;
    vec3 sky=mist*(.18+.82*opening)*.74+vec3(.006,.007,.018);
    sky+=stars*light*flicker*(.41+.59*opening)*.87;
    COLOR=vec4(base*.94+sky*edges*quiet*view_data.w,1.);
}
