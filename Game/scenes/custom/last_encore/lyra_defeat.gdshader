shader_type canvas_item;
render_mode unshaded;

uniform float phase = -0.2;
uniform bool fragments = false;
uniform bool forming = false;
uniform sampler2D mask_image : filter_linear, repeat_disable;
uniform vec2 source_size;
uniform vec2 grid;
varying flat vec4 mote;
varying flat float sparkle;

float random_at(vec2 p) {
    vec3 n = fract(p.xyx * vec3(0.1031, 0.1030, 0.0973));
    n += dot(n, n.yzx + 33.33);
    return fract((n.x+n.y)*n.z);
}

// Body and particle vertices sample the same travelling breakup front.
float release_at(vec2 uv) {
    vec2 p = uv * vec2(70.0,105.0);
    // Turn the dissolve grain off the texture axes and subdivide each cell.
    p = mat2(vec2(0.83,0.56),vec2(-0.56,0.83))*p*1.35;
    vec2 cell = floor(p);
    vec2 q = fract(p);
    float facets = mix(random_at(cell),random_at(cell+0.381),step(q.x,q.y));
    float bands = sin(p.x*0.51+p.y*0.28)+sin(p.y*0.39-p.x*0.19);
    float cut = forming ? 1.0-uv.y : 0.36*uv.x + 0.64*(1.0-uv.y);
    return clamp(0.04+0.92*cut + 0.017*bands + (facets-0.5)*0.103, 0.012, 0.988);
}

void vertex() {
    mote = vec4(0.0);
    sparkle = 0.0;
    if (fragments) {
        float id = float(INSTANCE_ID);
        vec2 cell = vec2(mod(id,grid.x),floor(id/grid.x));
        float a = random_at(cell+11.7);
        float b = random_at(cell+78.2);
        float c = random_at(cell+29.8);
        float d = random_at(cell+51.6);
        vec2 uv = (cell+vec2(a,b))/grid;
        float distance_to_front = phase-release_at(uv);
        float age = forming ? -distance_to_front/mix(0.13,0.31,c) : distance_to_front/mix(0.41,0.88,c);
        float opacity = textureLod(mask_image,uv,0.0).a;
        if (opacity < 0.45 || age <= 0.0 || age >= 1.0) {
            VERTEX = vec2(0.0);
        } else {
            // Light foil leaves in a curl, accelerates and catches the light.
            float wind = age*(0.62+0.38*age);
            vec2 flight = vec2(0.78+1.00*b,-0.46-0.98*a)*wind;
            float drift = sin(3.14159*age);
            float swirl = (uv.y*8.0+uv.x*3.0)-age*7.0;
            flight += (vec2(cos(swirl),sin(swirl))*0.064+vec2(a-0.5,b-0.5)*0.14)*drift;
            vec2 center = uv*source_size + source_size.x*flight;
            if (forming) {
                // Inbound spiral from the lit floor. At age zero each fleck
                // lands on the very texel that becomes solid this frame.
                float turn = age*4.5 + 6.28318*b;
                float side = (a-0.5)*1.32 + 0.24*cos(turn);
                vec2 floor_point = vec2(source_size.x*(0.5+side), source_size.y*(0.99-0.024*d));
                center = mix(uv*source_size, floor_point, age*age);
                center += source_size.x*drift*vec2(0.21*sin(turn) + (a-0.5)*0.45, -0.11-0.13*c);
            }
            float spin = (age*(3.0+d*10.0)+21.0*b);
            float glint = pow(max(0.0,cos(spin*2.0)),6.0);
            float scale = (6.0+14.0*d)*(1.0-0.58*age);
            bool star = d>0.96;
            float tilt = star ? 0.12 : spin*0.64;
            vec2 dir = vec2(cos(tilt),sin(tilt));
            vec2 local = (UV-0.5)*scale;
            if (star) {
                local *= (1.55+2.7*glint);
            } else {
                local *= vec2(0.35+0.65*abs(cos(spin)),1.0+age);
            }
            VERTEX = center + dir*local.x + vec2(-dir.y,dir.x)*local.y;
            vec3 tint = random_at(cell+5.9)>0.52 ? vec3(0.83,0.90,1.0) : vec3(0.0,0.94,0.87);
            float strength = (1.0-smoothstep(0.43,1.0,age)) * (0.65+0.35*glint);
            mote = vec4(mix(tint,vec3(1.0),0.84*glint), strength);
            sparkle = star ? 1.0 : 0.0;
        }
    }
}

void fragment() {
    if (fragments) {
        vec2 q = abs(UV*2.0-1.0);
        float diamond = 1.0-smoothstep(0.62,1.0,q.x+q.y);
        float star = 1.0-smoothstep(0.62,1.0,q.x+q.y+q.x*q.y*12.0);
        float glow = pow(max(0.0,1.0-length(q)),3.0);
        float alpha = mix(diamond,star+0.72*glow,sparkle);
        COLOR = vec4(mote.rgb,mote.a*min(alpha,1.0));
    } else {
        vec4 original = texture(TEXTURE,UV);
        original.a = original.a < 0.03 ? 0.0 : (original.a>0.97 ? 1.0 : original.a);
        float left = release_at(UV)-phase;
        if (forming) left = -left;
        float hot = 1.0-smoothstep(0.0,0.044,left);
        float band = (1.0-smoothstep(0.0,0.105,left))*smoothstep(-0.02,0.06,phase);
        vec3 silver = vec3(0.88,0.94,1.0);
        vec3 border = mix(vec3(0.01,0.96,0.87),silver,hot);
        vec3 lit = mix(original.rgb,border,band);
        COLOR = vec4(lit,original.a*smoothstep(-0.009,0.006,left));
    }
}
