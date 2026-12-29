extends Node2D
# A single clock for both panes. Each piece draws in its own host's local
# coordinates so the portrait clip, layout editor and story interlude still work.
const SKY = preload("res://shaders/custom/dialogue_sky.gdshader")
enum Layer { DIALOGUE, SKY_BACK, PORTRAIT_RIM, NAME, TEXT_SKY }
var layer := Layer.DIALOGUE
var host: Control
var sky: ShaderMaterial
var back: Node2D
var rim_layer: Node2D
var name_layer: Node2D
var text_field: Node2D
var lights: Array[Node2D]=[]
var halos: Array[Node2D]=[]
var last_size=Vector2.ZERO
var last_tint=Color.TRANSPARENT
var last_pulse=-1.
var last_width=-1.
var speaker: Label
var words: RichTextLabel
var face: TextureRect
var tint=Color("d3b6ff")
var lab_width=0.0
var tm=0.0
var pulse=0.0
var blank=0.0
var dots=[]
var edge=Color("919bd5")
var night=Color("040715")
var frost=Color("eef4ff")
var start_color: Color
var target: Color
var start_blank=0.
var age=0.
var elapsed=0.
var started=false
var settled=false
var text_lift=0.
var face_lift=0.
var move_face=false
var editing=false

func use_sky(panel, portrait):
    host=panel
    sky=ShaderMaterial.new()
    sky.shader=SKY
    sky.set_shader_parameter("portrait",portrait)
    panel.get_node("ParallaxChrome/Glass").material=sky

func part(parent,anchor,kind):
    var piece=get_script().new()
    piece.name="DialogueInk"
    piece.layer=kind
    piece.host=anchor
    parent.add_child(piece)
    piece.set_process(false)
    return piece

func setup(portrait: Panel, panel: Panel, title: Label, body: RichTextLabel):
    speaker=title
    words=body
    use_sky(panel,false)
    back=part(portrait.get_node("ParallaxChrome"),portrait,Layer.SKY_BACK)
    back.use_sky(portrait,true)
    rim_layer=part(portrait,portrait,Layer.PORTRAIT_RIM)
    name_layer=part(title,title,Layer.NAME)
    tint=speaker.get_theme_color("font_color")
    var rng=RandomNumberGenerator.new()
    rng.seed=835927
    for i in 121:
        dots.append(Vector4(rng.randf(),rng.randf(),rng.randf_range(.27,1.16),rng.randf_range(.0,TAU)))
    # Keep the existing paint order: arcs, constellation, border and glint.
    text_field=part(self,panel,Layer.TEXT_SKY)
    text_field.show_behind_parent=true
    for i in 85:
        if i%12==1:halos.append(retain(back,draw_halo,10.,true))
        lights.append(retain(back,draw_point,i,true))
    for i in range(86,121):
        lights.append(retain(text_field,draw_point,i,false))
    var caption_light=retain(name_layer,draw_halo,31.,true)
    caption_light.position=Vector2(-26,29)
    halos.append(caption_light)
    set_process(false)

func speak(portrait,editor_open):
    # Cancel an unfinished entrance before a rapid advance or a portrait edit.
    finish_entrance()
    move_face=portrait!=face
    face=portrait
    start_color=tint
    target=speaker.get_theme_color("font_color")
    start_blank=blank
    editing=editor_open
    age=1. if editing else 0.
    started=true
    settled=false
    set_process(true)
    refresh()

func finish_entrance():
    if not started or settled:return
    words.position.y-=text_lift
    text_lift=0.
    words.modulate.a=1.
    speaker.modulate.a=1.
    if face:
        face.position.y-=face_lift
        face.modulate.a=1.
    face_lift=0.
    settled=true

func _process(delta):
    if not is_visible_in_tree():return
    elapsed+=delta
    if age>1.0 and elapsed<1./30.-.0001:return
    tm+=elapsed
    age+=elapsed
    elapsed=0.
    refresh()

func refresh():
    pulse=pow(max(0.,1.-age/.9),1.36)
    tint=start_color.lerp(target,smoothstep(.0,.36,age))
    blank=lerp(start_blank,1. if face==null else 0.,smoothstep(.0,.215,age))
    if not settled:
        if age>=.24:
            finish_entrance()
        else:
            var offset=round(4.*(1.-smoothstep(.0,.215,age)))
            words.position.y+=offset-text_lift
            text_lift=offset
            words.modulate.a=lerp(.08,1.,smoothstep(.0,.19,age))
            speaker.modulate.a=lerp(.44,1.,smoothstep(.0,.215,age))
            if face and move_face:
                var appear=smoothstep(.0,.24,age)
                face.modulate.a=lerp(.18,1.,appear)
                var lift=7.*(1.-appear)
                face.position.y+=lift-face_lift
                face_lift=lift
    var size=host.size
    var changed_size=size!=last_size
    var changed_color=tint!=last_tint
    var trim_changed=changed_color or pulse!=last_pulse
    var width=speaker.get_theme_font("font").get_string_size(speaker.text,HORIZONTAL_ALIGNMENT_LEFT,-1,speaker.get_theme_font_size("font_size")).x
    name_layer.lab_width=width
    for part_node in [self,back,rim_layer,name_layer]:
        part_node.modulate=part_node.host.self_modulate
        part_node.tm=tm
        part_node.pulse=pulse
        part_node.tint=tint
        part_node.blank=blank
    update_lights(changed_size)
    # The end mark and orbit keep moving between lines. The other trim
    # only changes during the entrance or a layout/color adjustment.
    queue_redraw()
    back.queue_redraw()
    if trim_changed or rim_layer.host.size!=rim_layer.last_size:
        rim_layer.last_size=rim_layer.host.size
        rim_layer.queue_redraw()
    if trim_changed or width!=last_width:name_layer.queue_redraw()
    if changed_size or changed_color:
        text_field.tint=tint
        text_field.queue_redraw()
    last_width=width
    last_size=size
    last_tint=tint
    last_pulse=pulse
    for mat in [sky,back.sky]:
        mat.set_shader_parameter("tint",Vector3(tint.r,tint.g,tint.b))
        mat.set_shader_parameter("light",pulse)
        mat.set_shader_parameter("time",tm)
        mat.set_shader_parameter("empty",blank)

func _draw():
    if not host:return
    var bounds=Rect2(Vector2.ZERO,host.size)
    match layer:
        Layer.DIALOGUE:
            rim(bounds,false)
            end_mark(bounds)
        Layer.SKY_BACK:
            cosmos(bounds)
        Layer.TEXT_SKY:
            text_sky(bounds)
        Layer.PORTRAIT_RIM:
            rim(bounds,true)
        Layer.NAME:
            caption()

func wire(a,b,c,width=1.0):
    draw_line(a,b,c,width,true)

func line(points,c,width=1.0):
    draw_polyline(PackedVector2Array(points),c,width,true)

func beam(a,b,col,fade,width=1.0):
    draw_polyline_colors(PackedVector2Array([a,b]),PackedColorArray([col,fade]),width,true)

func poly(points,col):
    draw_colored_polygon(PackedVector2Array(points),col)

func gleam(at,r,c):
    var pts=PackedVector2Array()
    var cols=PackedColorArray()
    for idx in 21:
        var w=float(idx)/20
        pts.append(at+Vector2.RIGHT*r*lerp(-1.,1.,w))
        cols.append(Color(c,c.a*pow(1.0-abs(2*w-1),3.0)))
    draw_polyline_colors(pts,cols,1.7,true)

func lamp(center,r,col):
    for i in 10:
        var f=1.-i*.096
        draw_circle(center,r*f,Color(col,col.a*(.018+.25*pow(1.-f,2))),true,-1,true)

func star(pt,r,c):
    paint_star(self,pt,r,c)

func paint_star(piece: Node2D,pt,r,c):
    var v=Vector2(0,r)
    var h=Vector2(r*.71,0)
    var a=Vector2(.115,.16)*r
    var b=Vector2(-a.x,a.y)
    piece.draw_colored_polygon(PackedVector2Array([pt-v,pt-b,pt+h,pt+a,pt+v,pt+b,pt-h,pt-a]),c)

func jewel(pt,w,h,c):
    var x=Vector2(w,0)
    var y=Vector2(0,h)
    poly([pt-y,pt+x,pt+y,pt-x],Color(c,.93))
    poly([pt-y,pt-x,pt],c.lerp(frost,.63))
    poly([pt+x,pt+y,pt],c.darkened(.42))
    poly([pt+y,pt-x,pt],c.darkened(.16))

# Retain the antialiased vector commands in internal canvas children.
# A moving point needs a transform and tint, not a new tessellation.
func retain(parent: Node2D, paint: Callable, value, behind: bool) -> Node2D:
    var piece=Node2D.new()
    piece.show_behind_parent=behind
    piece.draw.connect(paint.bind(value,piece))
    parent.add_child(piece,false,Node.INTERNAL_MODE_BACK)
    return piece

func draw_halo(radius: float, piece: Node2D):
    for i in 10:
        var f=1.-i*.096
        piece.draw_circle(Vector2.ZERO,radius*f,Color(Color.WHITE,.018+.25*pow(1.-f,2)),true,-1,true)

func text_point(i: int) -> Vector2:
    var d=dots[i]
    return Vector2(host.size.x-20-348*d.x,19+d.y*(host.size.y-38))

func draw_point(i: int, piece: Node2D):
    if (i<85 and i%12==1) or (i>=86 and i%10==0):
        paint_star(piece,Vector2.ZERO,1. if i<85 else 5.1,Color.WHITE)
    else:
        piece.draw_circle(Vector2.ZERO,dots[i].z,Color.WHITE,true,-1,true)
    if i>86:
        var delta=text_point(i-1)-text_point(i)
        if delta.length()<97:
            piece.draw_line(Vector2.ZERO,delta,Color(Color.WHITE,.18),1.,true)

func update_lights(resized: bool):
    var col=tint.lerp(frost,.64)
    var span=back.host.size-Vector2(34,28)
    var halo=0
    for i in 85:
        var z=dots[i]
        var p=Vector2(z.x,fposmod(z.y-tm*(.007+.014*z.z),1.0))
        var intensity=(.53+.46*sin(z.w+tm*z.z*1.35))*smoothstep(.0,.13,min(p.y,1.-p.y))
        var point=lights[i]
        point.position=Vector2(17,15)+p*span
        if i%12==1:
            halos[halo].position=point.position
            halos[halo].self_modulate=Color(tint,.21*intensity)
            halo+=1
            point.scale=Vector2.ONE*(2.1+3.45*intensity)
            point.self_modulate=Color(col,intensity)
        else:
            point.self_modulate=Color(col,intensity*(.63+.24*z.z))
    halos[halo].self_modulate=Color(tint,.30+pulse*.27)
    for i in range(86,121):
        var point=lights[i-1]
        if resized:
            point.position=text_point(i)
            point.queue_redraw()
        var d=dots[i]
        point.self_modulate=Color(tint,(.32+.25*sin(tm+d.w))*(1.-d.x))

func cosmos(portrait):
    draw_set_transform(portrait.get_center())
    var silver=tint.lerp(frost,.27)
    for k in [0,1]:
        var a=.26+PI*k+.056*sin(.42*tm)
        var r=145.0+float(k)*5.
        draw_arc(Vector2.ZERO,r,a,a+2.55,76,Color(silver,.32),1.25,true)
        draw_arc(Vector2.ZERO,r+6,a+.14,a+2.42,72,Color(silver,.18),1.,true)
        draw_arc(Vector2.ZERO,r-7,a+.72,a+1.24,22,Color(silver,.44),1.25,true)
        jewel(Vector2.from_angle(a)*r,2.5,4.,tint)
        for j in 17:
            var u=Vector2.from_angle(a+.2+j*.13)
            wire(u*(r+3),u*(r+5),Color(tint,.44),1.1)
    if blank>.01:
        var o=Vector2(0,sin(tm*1.5)*2.5)
        var glint=.5+.5*sin(tm*1.6)
        lamp(o,96,Color(tint,(.33+.13*glint)*blank))
        for i in 4:
            var v=(i*PI*.5+.7854)+.065*sin(tm*.7)
            var xy=Vector2.from_angle(v)
            draw_arc(o,67,v-.55,v+.55,44,Color(silver,.34*blank),1.,true)
            draw_arc(o,76,v-.37,v+.37,34,Color(silver,.4*blank),1.3,true)
            wire(o+xy*49,o+xy*83,Color(silver,.33*blank))
            star(o+xy*91,3.8,Color(silver,.8*blank))
        for d in [1,-1]:
            var a=Vector2(0,d*93)
            var x=Vector2(55*d,0)
            var h=Vector2(0,7*d)
            beam(o+a,o+x,Color(silver,.81*blank),Color(tint,.07*blank),1.6)
            beam(o+x,o-a,Color(tint,.72*blank),Color(tint,.13*blank),1.6)
            wire(o+a*1.14,o+a*1.33,Color(tint,.54*blank))
            wire(o+x*.75,o+x*1.5,Color(tint,.58*blank))
            var u=o+a*.73
            poly([u,o+x*.68,o+x*.36,o+h*2.95],Color(tint,.46*blank))
            poly([u,o-x*.68,o-x*.36,o+h*2.95],Color(tint,.22*blank))
            line([o-x*.68,u,o+x*.68],Color(silver,.87*blank),1.6)
        star(o,41+3*glint,Color(tint,blank))
        star(o,27+glint*3,Color(frost,blank))
    draw_set_transform(Vector2.ZERO)

func text_sky(panel):
    draw_set_transform(panel.position)
    var w=panel.size.x
    var h=panel.size.y
    var o=Vector2(w-99,h*.51)
    for radius in [83,90,134,182]:
        draw_arc(o,radius,PI-.38,PI+.44,29,Color(tint,.085),1.,true)
    draw_set_transform(Vector2.ZERO)

# First and last points of each feather leave the picture itself clear.
func corner(pt,sx,sy,full):
    draw_set_transform(pt,0.,Vector2(sx,sy))
    var cool=edge.lerp(tint,.34)
    var hi=frost.lerp(tint,.36)
    var lens=1.0 if full else .73
    poly([Vector2(1,1),Vector2(33,1),Vector2(12,12),Vector2(1,33)],Color("101326"))
    poly([Vector2(1,1),Vector2(8,8),Vector2(6,61*lens),Vector2(1,79*lens)],Color(cool,.43))
    poly([Vector2(1,1),Vector2(86*lens,1),Vector2(59*lens,6),Vector2(8,8)],Color(cool,.72))
    line([Vector2(3,62*lens),Vector2(3,3),Vector2(68*lens,3)],Color(hi,.68),1.2)
    poly([Vector2(7,7),Vector2(26,7),Vector2(7,26)],Color(night,.92))
    line([Vector2(9,43*lens),Vector2(9,26),Vector2(26,9),Vector2(51*lens,9)],Color(cool,.9),1.2)
    line([Vector2(9,18),Vector2(9,9),Vector2(18,9)],Color(hi,.93),1.4)
    if full:
        beam(Vector2(15,35),Vector2(15,87),Color(cool,.47),Color(cool,0))
        beam(Vector2(35,15),Vector2(97,15),Color(cool,.47),Color(cool,0))
        line([Vector2(12,37),Vector2(12,31),Vector2(31,12),Vector2(38,12)],Color(hi,.78),1.)
    draw_set_transform(Vector2.ZERO)

func rim(bounds,is_hero):
    var w=bounds.size.x
    var h=bounds.size.y
    var cool=edge.lerp(tint,.28)
    var hi=frost.lerp(tint,.42)
    draw_set_transform(bounds.position)
    var area=Rect2(Vector2.ZERO,bounds.size)
    draw_rect(area,Color("020515f4"),false,5.0)
    draw_rect(area.grow(-.75),Color(cool,.75),false,1.5)
    draw_rect(area.grow(-4.3),Color("07091bb8"),false,4.)
    draw_rect(area.grow(-6.5),Color(cool,.42),false,1.)
    for sign_ in [-1,1]:
        var y=1 if sign_==-1 else h-1
        var mid=Vector2(w*.5,y)
        var up=Vector2(0,sign_)
        if is_hero:
            beam(mid,mid-Vector2(98,0),Color(tint,.9),Color(tint,0),1.9)
            beam(mid,mid+Vector2(98,0),Color(tint,.9),Color(tint,0),1.9)
            gleam(mid,79,Color(hi,.75+pulse*.25))
        else:
            var h1=Vector2(8,y)
            beam(h1,h1+Vector2(w*.58,0),Color(tint,.73),Color(tint,0),1.9)
            beam(Vector2(w-2,y),Vector2(w-317,y),Color(cool,.61),Color(cool,0),1.8)
            if sign_==-1 and pulse>0:
                gleam(Vector2(12+(1.-pulse)*(w-24),y),222,Color(hi,min(1.,pulse*4)))
    draw_set_transform(Vector2.ZERO)
    if is_hero:
        corner(bounds.position,1,1,true)
        corner(bounds.position+Vector2(0,h),1,-1,true)
        corner(bounds.position+Vector2(w,0),-1,1,true)
        corner(bounds.end,-1,-1,true)
    else:
        corner(bounds.position+Vector2(w,0),-1,1,true)
        corner(bounds.end,-1,-1,true)

func caption():
    draw_set_transform(Vector2(-80,-10))
    var pt=Vector2(54,39)
    var hi=tint.lerp(frost,.53)
    for sign_ in [-1,1]:
        var x=Vector2(14*sign_,0)
        var y=Vector2(0,20*sign_)
        line([pt+x*.8+y*.22,pt+y,pt-x*.8+y*.22],Color(hi,.92),1.45)
        poly([pt+y*1.02,pt+x*.42+y*.59,pt+y*.81,pt-x*.42+y*.59],tint)
        wire(pt+x*.94,pt+x*1.27,Color(hi,.97),1.36)
    star(pt,13+pulse*1.65,Color(tint,.96))
    star(pt,8+pulse*2,frost)
    var a=Vector2(80+lab_width+21,39)
    wire(a,a+Vector2(22,0),Color(tint,.83),1.3)
    jewel(a+Vector2(29,0),4,5.8,tint)
    beam(a+Vector2(37,0),a+Vector2(287,0),Color(tint,.85),Color(tint,0.),1.15)
    beam(a+Vector2(37,3.8),a+Vector2(126,3.8),Color(tint,.39),Color(tint,0.),1.)
    gleam(a+Vector2(32+104*(1.-pulse),0),75,Color(frost,pulse*.8))
    draw_set_transform(Vector2.ZERO)

func end_mark(panel):
    var w=panel.size.x
    var h=panel.size.y
    # A quiet mark near the end of the bottom border.
    var p=Vector2(w-82,h-25)
    for k in 3:
        var q=p+Vector2(14*k,0)
        var l=.45+.21*sin(k*-1.37+tm*2.7)
        var r=3.0 if k!=1 else 5.2
        jewel(q,r,r*1.4,edge.lerp(tint,l).darkened(.61-l*.75))
    beam(p-Vector2(12,0),p-Vector2(145,0),Color(tint,.48),Color(tint,0),1.)
    draw_set_transform(Vector2.ZERO)
