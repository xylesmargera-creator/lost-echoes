shader_type canvas_item;

// Coordinates below are landmarks on the two original 1672 x 941 paintings.
// AtlasTexture supplies full-image UVs even as the carousel crop changes size.
uniform bool shayla = false;
varying vec4 tint;

void vertex() {
    tint = COLOR;
}

float zone(vec2 p, vec2 center, vec2 radius) {
    vec2 d = (p - center) / radius;
    return 1.0 - smoothstep(0.12, 1.0, dot(d, d));
}

vec2 mai_pose(vec2 p, float t) {
    float breath = sin(t*1.72);
    float body = zone(p, vec2(1200.0,220.0), vec2(430.0,480.0));
    vec2 q = p + vec2(1.5*sin(t*1.72-0.7), 3.8*breath) * body;
    // Keep the scarf knot still while each length catches a travelling gust.
    float left = zone(p, vec2(875.0,441.0), vec2(175.0,180.0));
    float right = zone(p, vec2(1580.0,310.0), vec2(244.0,204.0));
    float fold = zone(p, vec2(1540.0,479.0), vec2(183.0,104.0));
    q.y += left * (14.0*sin(3.0*t + p.x*0.020) + 4.0*sin(5.3*t+p.x*0.033));
    q.y += right * (21.0*sin(3.0*t - p.x*0.020) + 5.0*sin(4.8*t-p.x*0.027));
    q.y += fold * 10.0*sin(3.0*t-p.x*0.024+1.9);
    float locks = zone(p, vec2(995.0,233.0), vec2(150.0,185.0));
    float curl = zone(p, vec2(1330.0,272.0), vec2(68.0,76.0));
    q += locks * vec2(6.0*sin(t*2.7-p.y*.020), 11.0*sin(t*3.0+p.x*.023-p.y*.011));
    q += curl * vec2(4.0*sin(t*3.1-p.y*.035), 5.5*sin(t*3.4+p.x*.031));
    q.x += zone(p,vec2(1190.0,20.0),vec2(75.0,60.0))*5.0*sin(t*3.7+p.y*.038);
    return q;
}

vec2 shayla_pose(vec2 p, float t) {
    float lift = sin(2.05*t);
    vec2 q = p + vec2(2.8*sin(2.05*t-.7), 5.2*lift)
               * zone(p,vec2(1240.0,244.0),vec2(430.0,540.0));
    // The ponytail moves away from its tie. The loose curl trails the gust.
    float tail = zone(p,vec2(931.0,159.0),vec2(212.0,213.0));
    float lock = zone(p,vec2(1377.0,343.0),vec2(77.0,100.0));
    q += tail * vec2(7.0*sin(t*2.2+p.x*.016), 17.0*sin(t*2.65+p.x*.019-p.y*.010)+4.0*sin(t*4.6+p.x*.024));
    q += lock * vec2(7.0*sin(t*3.2-p.y*.031),4.0*cos(t*3.2-p.y*.031));
    float cape = zone(p,vec2(948.0,694.0),vec2(200.0,182.0));
    q.y += cape * (12.0*sin(t*2.65+p.x*.018-p.y*.009) + 4.0*sin(t*4.2+p.x*.032));
    // Float the painted facets as rigid shapes, with a soft falloff in the sky.
    q += zone(p,vec2(1491.0,300.0),vec2(83.0,157.0)) * vec2(6.0*cos(t*1.9),13.0*sin(t*1.9));
    q += zone(p,vec2(1546.0,49.0),vec2(94.0,82.0)) * vec2(8.0*sin(t*2.1),7.0*cos(t*2.1));
    q += zone(p,vec2(1492.0,770.0),vec2(72.0,83.0)) * vec2(5.0*sin(t*2.4),10.0*sin(t*2.4+1.2));
    return q;
}

// Two depths of small drifting cinders or wind motes, inside the card only.
float flecks(vec2 p, float t, vec2 speed, float cell, float size) {
    vec2 grid = (p - t*speed)/cell;
    vec2 id = floor(grid);
    vec3 hash = fract(vec3(id.xyx) * vec3(.1031,.1030,.0973));
    hash += dot(hash, hash.yzx+33.33);
    vec3 seed = fract((hash.xxy + hash.yzz)*hash.zyx);
    vec2 d = (fract(grid) - .22 - .56*seed.xy)*cell;
    d += 10.0 * vec2(sin(t*2.6+seed.z*TAU), cos(t*1.6+seed.x*TAU));
    d = vec2(dot(d,normalize(speed)),dot(d,normalize(vec2(-speed.y,speed.x))));
    d /= vec2(1.0+seed.y*1.6,1.0) * size;
    float r = abs(d.x) + abs(d.y);
    return (1.0-smoothstep(.15,1.3,r)+.38*exp(-.55*r*r))
           * smoothstep(-.45,.9,sin(t*3.0+seed.z*TAU));
}

float glint(vec2 d, float phase) {
    float peak = pow(max(0.0,cos(phase)), 16.0);
    vec2 a = abs(d);
    float cross_light = max(0.0,1.0-(sqrt(a.x)+sqrt(a.y*.72))*.23);
    return peak * (cross_light * 1.8 + .5*exp(-dot(d,d)*.004));
}

void fragment() {
    float t = TIME;
    vec2 canvas = vec2(1672.0,941.0);
    vec2 p = UV * canvas;
    vec2 q = shayla ? shayla_pose(p,t) : mai_pose(p,t);
    vec4 art = texture(TEXTURE, q/canvas);
    vec3 c = art.rgb;
    float strength = smoothstep(.16,1.0,tint.r);
    vec3 light;
    float particles;
    if (shayla) {
        // Chase light along the painted wind trails and through the violet facets.
        float wind = smoothstep(.025,.20,c.g-c.r) * smoothstep(.62,.95,c.g);
        float stream = .5+.5*cos(.021*q.x + .009*q.y - t*4.8);
        light = vec3(.34,.62,.48)*wind*stream*stream;
        float violet = smoothstep(.12,.38,c.b-c.g)*smoothstep(.59,.95,c.b);
        light += vec3(.48,.33,.68)*violet*pow(.5+.5*cos(q.y*.067+q.x*.02+t*3.9),4.0);
        light += vec3(.94,.8,1.0)*(glint(q-vec2(1289.0,196.0),t*2.1)
              + glint(q-vec2(1253.0,419.0),t*2.1-1.0)
              + glint(q-vec2(1493.0,258.0),t*2.1-3.1)
              + glint(q-vec2(1498.0,756.0),t*2.1-4.1));
        vec2 gust = vec2(p.x,p.y + 52.0*sin(p.x*.008-t*1.6));
        particles = flecks(gust,t,vec2(-145.0,35.0),112.0,2.1)
                  + flecks(gust,t,vec2(-235.0,60.0),183.0,3.3);
        light += vec3(.62,1.0,.9)*particles;
        // Keep both painted eyes clear of light and particles, following the head tilt.
        vec2 face = q-vec2(1253.0,254.0);
        face.y -= 0.38*face.x;
        strength *= smoothstep(1.0,1.45,length(face/vec2(109.0,49.0)));
    } else {
        float fire = smoothstep(.14,.43,c.r-c.b)*smoothstep(.48,.96,c.r);
        float pulse = .5+.29*sin(.022*q.x+.036*q.y+4.5*t)+.21*sin(q.y*.068+6.9*t);
        light = vec3(.44,.21,.045)*fire*pulse*pulse;
        light += vec3(1.0,.81,.45)*glint(q-vec2(1202.0,399.0),t*1.55);
        particles = flecks(p,t,vec2(39.0,-117.0),101.0,2.45)
                  + flecks(p,t,vec2(87.0,-203.0),156.0,3.9);
        light += vec3(1.0,.48,.092)*particles;
        strength *= smoothstep(1.0,1.55,length((q-vec2(1204.0,204.0))/vec2(95.0,65.0)));
    }
    COLOR = vec4(min(vec3(1.0),c+strength*light),art.a) * tint;
}
