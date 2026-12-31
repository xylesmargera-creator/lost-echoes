shader_type canvas_item;
render_mode unshaded;
uniform int key;
uniform vec2 anchor;
uniform vec2 drive;
uniform vec2 hair_flow;
uniform float angle;
uniform float lift;
uniform float backlight;
uniform vec2 source;
uniform float tension;
varying vec2 ink;
vec2 rotate_at(vec2 p,vec2 origin,float a){
    vec2 d=p-origin;
    return origin+mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*d;
}
void vertex(){
    vec2 p=VERTEX;
    ink=p;
    UV.y=1.-UV.y;
    // The drawings supply the stance and full arm lengths. Transfer the
    // torso's rotation only across the waist. No sliding knees or cuffs.
    float belt=key==1?710.:(key==0?575.:538.);
    vec2 spine=vec2(key==1?511.:(key==0?634.:578.),belt);
    float waist=key==2?smoothstep(412.,574.,p.y):
                (key==1?smoothstep(640.,764.,p.y):smoothstep(535.,612.,p.y));
    vec2 q=p;
    if(key==2){
        // Shoulder pivots. The extended glove is below belt height, in
        // clear space outside the hip. Carry it with the entire arm.
        float distal=smoothstep(763.,839.,p.x)*(1.-smoothstep(656.,810.,p.y));
        waist*=1.-distal;
        float forward_arm=(1.-smoothstep(464.,558.,p.x))*(1.-smoothstep(291.,412.,p.y));
        float trailing_arm=smoothstep(708.,784.,p.x)*smoothstep(277.,327.,p.y);
        // From the armpit to the cuff the negative space runs diagonally
        // between the sleeve and loose jacket hem.
        // Stop that boundary at the cuff. It must not cross the separated thumb.
        trailing_arm*=smoothstep(-7.,17.,p.x-.925*min(p.y,466.)-386.);
        trailing_arm*=1.-smoothstep(655.,810.,p.y);
        q=rotate_at(q,vec2(556.,261.),forward_arm*lift);
        q=rotate_at(q,vec2(719.,310.),-trailing_arm*lift*.83);
    }
    q=mix(rotate_at(q,spine,angle)+drive,p,waist);
    float root=key==1?565.:(key==0?669.:739.);
    float edge=key==1?255.:(key==0?217.:250.);
    float hair=smoothstep(root,root+156.,p.x)*(1.-smoothstep(edge-46.,edge,p.y));
    q+=hair*hair_flow;
    VERTEX=q-anchor;
}
void fragment(){
    vec4 c=texture(TEXTURE,UV);
    vec2 d=ink-source;
    float focus=exp(-dot(d,d)/42360.);
    float edge=max(0.,1.-texture(TEXTURE,UV+vec2(.004,.0024)).a);
    vec3 scarlet=vec3(1.,.026,.061);
    c.rgb+=scarlet*(.32*tension*focus+.75*edge*backlight);
    COLOR=c;
}