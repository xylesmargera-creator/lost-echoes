shader_type canvas_item;
render_mode unshaded, blend_add;

// All facets in one mesh. A fixed per-quad seed keeps them stable even if the
// map camera is moving. Widths are expressed in the 720p preview's units.
uniform bool wave;
uniform float age;
uniform float radius;
uniform float island_height = 148.0;
uniform float salt;
uniform vec2 direction = vec2(1.0,0.0);

varying vec2 st;
varying vec4 tint;
varying float kind;

float rnd(float i) {
    vec3 u = fract(vec3(i,i+4.0,i+9.0) * vec3(0.1031,0.1237,0.1179));
    u += dot(u,u.yzx+33.33);
    return fract((u.x+u.y)*u.z);
}
float fade(float a, float b, float x) {
    float z = clamp((x-a)/(b-a),0.0,1.0);
    return z*z*(3.0-2.0*z);
}
vec2 ray(float a) { return vec2(cos(a),sin(a)); }
vec3 pearl(float x) {
    if (x<0.2) return vec3(1.0,0.9,0.57);
    if (x<0.4) return vec3(0.60,0.78,1.0);
    if (x<0.6) return vec3(0.89,0.94,1.0);
    if (x<0.8) return vec3(0.81,0.67,1.0);
    return vec3(1.0,0.99,0.91);
}

void vertex() {
    int index = VERTEX_ID / 4;
    int count = wave ? 345 : 135;
    bool glint = index>=count && index<2*count;
    int id = glint ? index-count : index;
    float i = float(id);
    float seed = i+salt*13.0;
    float z = max(0.001,length(MODEL_MATRIX[0].xy)/1.5);
    float a = TAU*rnd(seed);
    float w = mix(0.51,1.62,rnd(seed+201.0));
    vec3 hue = pearl(rnd(seed+603.0));
    float opacity = 0.0;
    float turn = a;
    vec2 size = vec2(0.0);
    vec2 offset = vec2(0.0);
    kind = 0.0;
    if (wave) {
        if (id<345) {
            bool shed = id>=142;
            float start = mix(shed?2.62:0.14,shed?3.04:2.6,rnd(seed+13.0));
            float x = (age-start)/mix(0.32,0.68,rnd(seed+74.0));
            float spin = mix(-1.9,1.9,rnd(seed+259.0));
            float drift = mix(8.0,108.0,rnd(seed+595.0))*x;
            offset = ray(a+spin*x*0.097)*(radius*z*(shed?0.992:0.93)-drift*(shed?sin(7.0*a)*0.57:1.0));
            opacity = fade(3.44,3.21,age)*fade(0.0,0.12,x)*fade(1.0,0.29,x)*(0.64+0.36*cos(14.0*x+i));
            turn = a+x*spin;
            kind = id%4==0 ? 1.0 : 3.0;
            size = w*vec2(5.2,1.73);
            if (glint) {
                kind = id%4==0 ? 2.0 : 0.0;
                opacity *= id%4==0 ? 0.65 : 0.27;
                size = w*vec2(9.0,8.0);
            }
        } else {
            // Initial splinters from the source Mirror.
            float dt = age-0.012-rnd(seed+9.0)*0.074;
            float x = dt / mix(0.18,0.59,rnd(seed+13.0));
            vec2 v = ray(a)*mix(103.0,616.0,rnd(seed+41.0));
            v.y = v.y*0.83-22.0;
            offset = v*dt*(1.0-0.4*x)+vec2(0.0,5.0*dt*dt);
            opacity = fade(0.0,0.05,x)*fade(1.0,0.26,x);
            kind = id%4==0 ? 3.0 : 1.0;
            size = w*vec2(8.0,1.6);
        }
    } else {
        float h = z*island_height;
        float s = h/135.0;
        float k = age;
        float angle = atan(direction.y,direction.x);
        vec2 cross_axis = vec2(-direction.y,direction.x);
        if (id<135) {
            float delay = mix(-0.041,0.17,rnd(seed+74.0));
            float v = mix(0.49,1.42,rnd(seed+55.0));
            float shift = mix(-0.56,0.60,rnd(seed+872.0));
            w *= max(0.48,pow(s,0.82));
            turn = angle+a;
            if (id%3==0) {
                float x = (k-0.24-delay)/0.53;
                offset = ray(turn-0.61+0.61*x)*h*mix(v,0.21+0.18*abs(shift),fade(0.0,1.0,x)) + direction*h*0.14*(1.0-x);
                opacity = fade(0.0,0.36,x)*fade(1.0,0.78,x);
                size = w*vec2(5.9,1.35);
                turn -= 0.36;
                kind = 1.0;
            } else {
                float x = (k-0.035-delay)/0.82;
                vec2 axis = ray(turn);
                offset = h*(axis*0.12+(axis*v+direction*0.19)*(x*(1.71-0.85*x))+vec2(0.0,0.32*x*x));
                opacity = fade(0.0,0.084,x)*fade(0.93,0.25,x)*(0.6+0.4*sin(11.0*x+a));
                size = w*vec2(3.3+4.8*abs(shift),1.38);
                turn += shift*x*5.0;
                kind = id%2==0 ? 1.0 : 3.0;
            }
            // Dust and small highlights follow the same path as the larger flecks.
            if (glint) {
                kind = id%7==0 ? 2.0 : 0.0;
                size = w*(id%7==0 ? vec2(10.0,11.0) : vec2(5.2,4.3));
                opacity *= id%7==0 ? 0.99 : 0.45;
            } else {
                opacity *= 1.26;
            }
        } else if (id<283) {
            float x = (k-mix(0.735,0.916,rnd(seed+5.0)))/0.38;
            float lateral = mix(-0.37,0.37,rnd(seed+12.0));
            offset = cross_axis*h*lateral + direction*h*(0.39-abs(lateral))*(id%2==0?-1.0:1.0) - vec2(0.0,29.0*x*s);
            opacity = 1.38*fade(0.0,0.09,x)*fade(1.0,0.16,x);
            turn = 0.19;
            hue = vec3(1.0,0.85,0.58);
            size = s*vec2(12.0,15.0);
            kind = 2.0;
        } else {
            // Radial impact and the final bright seam travel in opposite directions.
            float flash = fade(0.0,0.07,k)*fade(0.30,0.08,k);
            float seal = fade(0.70,0.85,k)*fade(1.18,0.88,k);
            turn = angle;
            if (id==283) {
                size = s*vec2(118.0,82.0); hue = vec3(1.0,0.79,0.43); opacity = flash*0.14;
            } else if (id==284) {
                size = s*vec2(99.0,64.0); hue = vec3(1.0,1.0,0.91); opacity = flash*1.04;
                turn += 0.39; kind = 2.0;
            } else if (id==285) {
                size = s*vec2(133.0,3.8); hue = vec3(0.97,0.87,0.67); opacity = flash*0.83;
                turn += 0.06; kind = 1.0;
            } else if (id==286) {
                size = s*vec2(135.0,117.0); hue = vec3(0.67,0.67,1.0);
                opacity = 0.082*fade(0.0,0.28,k)*fade(1.15,0.66,k);
            } else if (id==287) {
                size = s*vec2(108.0,86.0); hue = vec3(1.0,0.84,0.59); opacity = seal*0.12;
            } else {
                size = s*vec2(47.0,4.0); hue = vec3(1.0,0.94,0.75); opacity = seal*0.68;
                turn += PI/2.0; kind = 1.0;
                offset = direction*(0.86-k)*h*3.4;
            }
        }
    }
    st = UV*2.0-1.0;
    vec2 axis = ray(turn);
    vec2 displacement = mat2(axis,vec2(-axis.y,axis.x))*(size*st);
    VERTEX = opacity<0.004 ? vec2(0.0) : (offset+displacement)/z;
    tint = vec4(hue,opacity);
}

void fragment() {
    vec2 u = abs(st);
    float r = length(st);
    float mask = 0.0;
    vec3 col = tint.rgb;
    if (kind<0.5) {
        mask = exp(-r*r*5.0)+0.72*exp(-r*r*49.0);
    } else if (kind<1.5) {
        mask = exp(-1.6*pow(u.x+0.045,2.0)-u.y*u.y*9.5)*smoothstep(0.0,0.44,1.0-u.x);
        mask += 0.65*exp(-abs(st.x-0.48)*6.0-u.y*14.0);
    } else if (kind<2.5) {
        mask = exp(-r*4.0)+0.83*(exp(-u.x*2.7-u.y*23.0)+exp(-u.y*2.7-u.x*23.0));
    } else {
        mask = 1.0-smoothstep(0.72,0.93,u.y+u.x*0.93);
        col *= st.y< -0.12*st.x ? 1.18 : 0.45;
        col += 0.32*exp(-abs(st.x+st.y+0.73)*18.0);
    }
    COLOR = vec4(col,clamp(mask*tint.a,0.0,1.0));
}
