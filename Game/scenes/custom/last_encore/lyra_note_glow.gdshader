shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;

// The art is centred in its sprite-editor rectangle. Grow the quad around
// the anchor to leave room for light, keeping the drawn symbol the same size.
varying vec4 tint;

void vertex() {
    tint = COLOR;
    VERTEX *= 1.68;
    UV = (UV - .5) * 1.68 + .5;
}

float mask_at(sampler2D tex, vec2 uv, float level) {
    vec2 side = min(uv, 1.0 - uv);
    return textureLod(tex, uv, level).a * smoothstep(-.018,.012,min(side.x,side.y));
}

void fragment() {
    vec2 dx = dFdx(UV);
    vec2 dy = dFdy(UV);
    vec4 paint = textureGrad(TEXTURE, UV, dx, dy);
    if (TEXTURE_PIXEL_SIZE.x > .5) {
        COLOR = vec4(tint.rgb*tint.a, tint.a);
    } else {
        vec2 side = min(UV,1.0-UV);
        float fill = paint.a * smoothstep(-.004,.003,min(side.x,side.y));
        // Two soft radii derived from the actual silhouette. Filter from the
        // imported mip chain to preserve a soft halo even on the tiny notes.
        float level = clamp(log2(max(length(dx),length(dy)) / TEXTURE_PIXEL_SIZE.x),3.7,6.0);
        float inner = 0.0;
        float outer = 0.0;
        for (int i=0; i<8; i++) {
            float a = (float(i)+.5)*TAU/8.0;
            vec2 dir = vec2(cos(a),sin(a));
            inner += mask_at(TEXTURE, UV + dir*.043, level+1.);
            outer += mask_at(TEXTURE, UV + dir*.101, level+2.);
        }
        inner *= .125;
        outer *= .125;
        float body = fill * .54;
        vec3 light = tint.rgb;
        vec3 glass = mix(paint.rgb,light,.36);
        float edge = max(0.,fill-inner);
        float glow = (.55*inner + .46*outer)*(1.0-.71*fill) + .61*edge;
        float falloff = smoothstep(-.31,-.01,min(side.x,side.y));
        // Only the glass obscures the stage. Its luminous contour adds light.
        COLOR = vec4(glass*body + light*glow*falloff,body) * tint.a;
    }
}
