shader_type canvas_item;
render_mode unshaded;

uniform bool has_energy = true;
uniform int diamond_style=0;
// The gallery loops the preview. A live counter drives the sweep on recharge.
uniform float sunrise=-1.;
varying vec4 item_tint;

// Follow the hand-painted ridge of the diamond, including its curved shoulders.
const vec2 RIDGE[8] = {
    vec2(.501, .036), vec2(.654, .271), vec2(.809, .502), vec2(.656, .719),
    vec2(.492, .941), vec2(.332, .723), vec2(.189, .503), vec2(.344, .265)
};

void vertex() {
    item_tint = COLOR;
}

float wake(float along, float head, float length) {
    float age = fract(head - along);
    float taper = max(1.0 - age / length, 0.0);
    return taper * taper * smoothstep(0.0, .016, age);
}

float loop_distance(float a, float b) {
    return abs(fract(a - b + .5) - .5);
}

void fragment() {
    vec4 art = texture(TEXTURE, UV);
    float opacity = art.a < .03 ? 0.0 : (art.a > .97 ? 1.0 : art.a);
    vec3 rgb = art.rgb;

    if (has_energy) {
        float closest = 1.0;
        float side = 0.0;
        float along = 0.0;
        for (int i = 0; i < 8; i++) {
            vec2 start = RIDGE[i];
            vec2 edge = RIDGE[(i + 1) % 8] - start;
            float u = clamp(dot(UV - start, edge) / dot(edge, edge), 0.0, 1.0);
            vec2 offset = UV - start - u * edge;
            float distance_to_edge = length(offset);
            if (distance_to_edge < closest) {
                closest = distance_to_edge;
                along = (float(i) + u) / 8.0;
                side = dot(offset, normalize(vec2(-edge.y, edge.x)));
            }
        }

        float lead = fract(TIME * .54);
        float tail = fract(lead + .48);
        float current = wake(along, lead, .29) + .67 * wake(along, tail, .22);
        float counterflow = .31 * wake(1.0 - along, fract(TIME * .39 + .27), .16);
        float flicker = .82 + .18 * sin(along * TAU * 23.0 - TIME * 13.0);
        float curl = .007 * sin(along * TAU * 15.0 - TIME * 8.6);
        float filament = (1.0 - smoothstep(.007, .025, max(closest - .016, abs(side - curl)))) * current * flicker;
        float outer = (1.0 - smoothstep(.012, .050, closest)) * (current + counterflow);
        float inner = (1.0 - smoothstep(.006, .023, abs(side - .018 - curl)))
            * (1.0 - smoothstep(.026, .043, closest)) * counterflow;

        float sparks = 0.0;
        for (int i = 0; i < 4; i++) {
            float corner = float(i) * .25;
            float charge = 1.0 - smoothstep(.012, .055, min(loop_distance(lead, corner), loop_distance(tail, corner)));
            vec2 pos = abs(UV - RIDGE[i * 2]);
            float ray = (1.0 - smoothstep(.003, .012, min(pos.x, pos.y)))
                * (1.0 - smoothstep(.006, .048, max(pos.x, pos.y)));
            float core = 1.0 - smoothstep(.006, .022, length(pos));
            sparks += charge * (.38 * ray + .63 * core);
        }

        float glow = clamp(.43 * outer + .64 * filament + .25 * inner + .75 * sparks, 0.0, 1.0);
        vec3 current_color = mix(vec3(.12, .58, 1.0), vec3(.79, .96, 1.0), clamp(filament + sparks, 0.0, 1.0));
        rgb = mix(rgb, current_color, .8 * glow);
        opacity = max(opacity, .74 * glow);
        if(diamond_style!=0){
            vec3 tint=vec3(.22,.74,1.);
            float v=0.;
            if(diamond_style==1){
                tint=mix(vec3(1.,.31,.04),vec3(1.,.91,.37),1.-UV.y);
                float progress=sunrise<0. ? fract(TIME*.49) : sunrise;
                v=exp(-abs(UV.y+progress*1.6-1.32)*9.);
            }else if(diamond_style==2){
                tint=vec3(.67,.27,1.);
                float fade=fract(TIME*.64);
                float ghost=exp(-abs(closest-.09*fade)*120.)*(1.-fade);
                opacity=max(opacity,ghost*.88);
                v=ghost*1.2;
            }else if(diamond_style==3){
                tint=vec3(.16,.56,1.);
                float spark=fract(TIME*1.75);
                float distortion=(sin(along*177.+TIME*29.)+.47*sin(along*372.-TIME*19.))*.012;
                v=exp(-abs(side-distortion)*148.)*(.42+1.72*wake(along,spark,.35));
                opacity=max(opacity,min(1.,v*.91));
            }else if(diamond_style==4){
                tint=mix(vec3(1.,.085,.06),vec3(.85,.008,.042),UV.y);
                v=.65*UV.y*(.72+.28*sin(TIME*4.+UV.x*16.));
                for(int j=0;j<5;j++){
                    float i=float(j);
                    float age=fract(TIME*.56+i*.394);
                    vec2 mote=vec2(.5+(.29+.04*sin(age*12.+i))*cos(i*3.59),.78-.57*age);
                    float hot=exp(-length(UV-mote)*96.)*(1.-age);
                    opacity=max(opacity,hot);
                    v+=hot*2.1;
                }
            }else{
                tint=along<.25 ? vec3(1.,.32,.08) : along<.5 ? vec3(.18,.61,1.) : along<.75 ? vec3(.12,.98,.69) : vec3(.83,.27,1.);
                v=1.2*exp(-loop_distance(along,lead)*44.);
            }
            float lum=dot(rgb,vec3(.25,.58,.17));
            float light=smoothstep(.03,.38,lum);
            vec3 lit=tint*(lum*1.38+light*.23+glow*.42);
            vec3 specular_light=vec3(.68*pow(lum,3.0));
            vec3 rim=(tint+.46)*v*exp(-closest*13.);
            // Keep Emberheart's specular cuts and moving embers in the red palette.
            if(diamond_style==4){
                specular_light*=vec3(1.,.38,.33);
                rim=vec3(1.45,.12,.08)*v*exp(-closest*13.);
            }
            rgb=lit+specular_light+rim;
        }

    }

    COLOR = vec4(rgb, opacity) * item_tint;
}
