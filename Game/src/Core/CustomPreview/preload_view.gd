extends Control
# The two live C# canvases own input, completion, travel, labels and the Range.
# This control only paints their current state. Never advance the meter here.
const IVORY=Color("f7f1e4")
const GOLD=Color("eac688")
const INK=Color("090718")
const CENTER=Vector2(0,464)
const BAR=Vector2(0,787)
const HALFW=424.
const TITLE=preload("res://fonts/kreon_bold.ttf")
const REGULAR=preload("res://fonts/kreon_regular.ttf")
const SKY=preload("res://shaders/custom/loading_nether.gdshader")
var fonts={"title":TITLE, "small":REGULAR}
var art: Texture2D
var surface: Control
var gear: Node2D
var meter: ProgressBar
var caption: Label
var heading: Label
var percent: Label
var peril: Label
var back: Button
var paint: CanvasItem
var sky: TextureRect
var scale_ui=1.
var now=0.
var age=0.
var charge=0.
var ink: Color
var deep: Color
var special=false
var failed=false
var approach=false
var abyss=false
var fractured=false
var bounce=0.
var glow_tex: GradientTexture2D
var star_field: Node2D
var redraw_interval=0.0
var threads=[]
var hover=0.
static var field: ImageTexture

func attach(surface_node: Control, image: Texture2D, journey: bool, void_island: bool, fissure: bool, mirror: bool):
    surface=surface_node
    art=image
    approach=journey
    abyss=void_island
    fractured=mirror
    special=abyss or fissure
    mouse_filter=Control.MOUSE_FILTER_IGNORE
    name="PreloadPresentation"
    surface.add_child(self)
    surface.move_child(self,1)
    sky=surface.get_node("NetherWallpaper")
    gear=surface.get_node("LoadingGear")
    meter=surface.get_node("PreloadProgress")
    heading=surface.get_node("Heading")
    caption=surface.get_node("Flavor")
    percent=surface.get_node("Caption" if journey else "ProgressValue")
    peril=surface.get_node_or_null("Echo")
    var palette=["8ceafe","8151e4","4467bc","813fba"] if journey else ["95f3db","5a8ecd","376fa5","795bba"]
    if abyss:palette=["f4a2ff","ae47e0","5940aa","972f9f"]
    elif fissure or mirror:palette=["ffbf87","bb699f","6651bc","ae4577"]
    var rng=RandomNumberGenerator.new()
    rng.seed=30124
    var g=Gradient.new()
    g.offsets=PackedFloat32Array([0,.09,.26,.56,1])
    g.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.92),Color(1,1,1,.53),Color(1,1,1,.12),Color.TRANSPARENT])
    glow_tex=GradientTexture2D.new()
    glow_tex.width=192
    glow_tex.height=192
    glow_tex.fill=GradientTexture2D.FILL_RADIAL
    glow_tex.fill_from=Vector2(.5,.5)
    glow_tex.fill_to=Vector2(1,.5)
    glow_tex.gradient=g
    if field==null:
        # A local deterministic field, independent of all run RNG streams.
        var buffer=PackedByteArray()
        buffer.resize(128*128)
        var dust_rng=RandomNumberGenerator.new()
        dust_rng.seed=372
        for i in buffer.size():buffer[i]=dust_rng.randi()%256
        field=ImageTexture.create_from_image(Image.create_from_data(128,128,false,Image.FORMAT_L8,buffer))
    var m=ShaderMaterial.new()
    m.shader=SKY
    sky.stretch_mode=TextureRect.STRETCH_SCALE
    sky.material=m
    m.set_shader_parameter("wallpaper",sky.texture)
    m.set_shader_parameter("dust",field)
    tint(palette)
    # Cache the faint star field in a retained canvas item. Pan it as one
    # transform so loading frames don't have to queue hundreds of dots.
    star_field=Node2D.new()
    star_field.show_behind_parent=true
    star_field.draw.connect(paint_stars)
    add_child(star_field)
    for side in [-1,1]:
        for i in 6:
            var points=[]
            var a=Vector2(rng.randf_range(460,1130),rng.randf_range(65,950))
            for j in 6:
                points.append(Vector2(a.x*side,a.y))
                a+=Vector2.from_angle(rng.randf_range(-1.3,1.3))*rng.randf_range(48,137)
            threads.append(points)

    style(heading,TITLE,67,IVORY)
    style(percent,TITLE,38,IVORY)
    if peril:style(peril,REGULAR,29,ink)
    style(caption,caption.get_theme_font("font") if special else REGULAR,26 if special else 32,Color("ebe3fc") if special else Color("e2ddee"))
    caption.add_theme_constant_override("line_spacing",5)
    caption.clip_text=true
    meter.draw.connect(track)
    gear.draw.connect(draw_gear)
    meter.value_changed.connect(progress_changed)
    surface.resized.connect(layout)
    layout()
    progress_changed(meter.value)

func tint(palette):
    ink=Color(palette[0])
    deep=Color(palette[1])
    sky.material.set_shader_parameter("sky",Color(palette[2]))
    sky.material.set_shader_parameter("rim",Color(palette[3]))

func progress_changed(_value:float):
    charge=meter.ratio
    bounce=smoothstep(.95,1.,charge)
    sky.material.set_shader_parameter("charge",charge)
    gear.queue_redraw()
    meter.queue_redraw()

func interrupted(button:Button, destination:String):
    failed=true
    back=button
    # Keep the existing, fully wired native action as the hit target.
    back.self_modulate=Color.TRANSPARENT
    tint(["e7b994","aa6281","4c478e","814060"])
    star_field.queue_redraw()
    peril.text=destination
    peril.add_theme_color_override("font_color",ink)
    caption=surface.get_node("Stage")
    style(caption,REGULAR,32,Color("e2ddee"))
    layout()
    gear.queue_redraw()
    meter.queue_redraw()
    queue_redraw()

func style(label:Label,font:Font,fs:int,col:Color):
    label.add_theme_font_override("font",font)
    label.add_theme_font_size_override("font_size",fs)
    label.add_theme_color_override("font_color",col)
    label.add_theme_color_override("font_outline_color",Color("080715bd"))
    label.add_theme_constant_override("outline_size",6)

func place(node:Control,at:Vector2,extent:Vector2):
    node.scale=Vector2.ONE*scale_ui
    node.size=extent
    node.position=position+(at-extent*.5)*scale_ui

func layout():
    var viewport=surface.size
    if viewport.x<=0 or viewport.y<=0:return
    scale_ui=minf(viewport.x/1360.,viewport.y/1080.)
    position=Vector2(viewport.x*.5,(viewport.y-1080.*scale_ui)*.5)
    scale=Vector2.ONE*scale_ui
    sky.material.set_shader_parameter("aspect",viewport.x/viewport.y)
    gear.position=viewport*.5
    meter.size=Vector2(2*HALFW,24)*scale_ui
    meter.position=position+BAR*scale_ui-meter.size*.5
    place(heading,Vector2(0,133),Vector2(1270,85))
    if peril:place(peril,Vector2(0,195),Vector2(1260,49))
    place(percent,BAR-Vector2(0,49),Vector2(220,58))
    if special and not failed:place(caption,Vector2(0,906),Vector2(1170,169))
    else:place(caption,Vector2(0,875),Vector2(1170,85))
    if back:place(back,Vector2(0,957),Vector2(336,66))
    gear.queue_redraw()
    meter.queue_redraw()
    queue_redraw()

func _process(delta):
    if not is_visible_in_tree():return
    now+=delta
    if not failed:age+=delta
    redraw_interval+=delta
    if redraw_interval<1./30.:return
    redraw_interval=fmod(redraw_interval,1./30.)
    star_field.position=Vector2(7.*sin(now*.16),-12.*sin(now*.095))
    if not failed:meter.queue_redraw()
    elif back:
        hover=move_toward(hover,1. if back.is_hovered() or back.has_focus() else 0.,delta*5.)
    sky.material.set_shader_parameter("age",now)
    queue_redraw()

func halo(p,w,h,c,a):
    if a<.002:return
    var v=Vector2(w,h)
    paint.draw_texture_rect(glow_tex,Rect2(p-v*.5,v),false,Color(c,a))

func stroke(a,b,c,width=1.):
    paint.draw_line(a,b,c,width,true)

func poly(pts,c):
    paint.draw_colored_polygon(PackedVector2Array(pts),c)

func star(p,r,c,aspect=1.28):
    if r<.7:return
    if r<=6.5:
        # Keep the small glints in the halo batch rather than switching between
        # textures and separately tessellated polygons for each mote.
        var thin=maxf(1.35,r*.45)
        var a=Vector2(r*1.35,thin)
        var b=Vector2(thin,r*aspect*1.35)
        paint.draw_texture_rect(glow_tex,Rect2(p-a,a*2.),false,c)
        paint.draw_texture_rect(glow_tex,Rect2(p-b,b*2.),false,c)
        return
    var x=Vector2(r,0)
    var y=Vector2(0,aspect*r)
    poly([p-x,p-(x+y)*.19,p-y,p+(x-y)*.19,p+x,p+(x+y)*.19,p+y,p+(y-x)*.19],c)

func stone(p,w,h,c):
    var x=Vector2(w,0)
    var y=Vector2(0,h)
    poly([p-x,p-y,p+x,p+y],c.darkened(.2))
    poly([p-x,p-y,p],c.lightened(.42))
    poly([p+y,p+x,p],c.darkened(.58))
    paint.draw_polyline(PackedVector2Array([p-x,p-y,p+x,p+y,p-x]),Color(IVORY,.79),1.2,true)

func type_line(s,p,fs,c,face="title",space=0.):
    var f=fonts[face]
    var base_y=roundf(p.y+(f.get_ascent(fs)-f.get_descent(fs))*.5)
    if space==0:
        var at=Vector2(-roundf(f.get_string_size(s,0,-1,fs).x*.5)+p.x,base_y)
        paint.draw_string_outline(f,at,s,0,-1,fs,6,Color("06051ac5"))
        paint.draw_string(f,at,s,0,-1,fs,c)
        return
    var span=-space
    for letter in s:span+=f.get_string_size(letter,0,-1,fs).x+space
    var x=p.x-span*.5
    for letter in s:
        paint.draw_string(f,Vector2(roundf(x),base_y),letter,0,-1,fs,c)
        x+=f.get_string_size(letter,0,-1,fs).x+space

func paint_stars():
    var rng=RandomNumberGenerator.new()
    rng.seed=30124
    paint=star_field
    for i in 1450:
        var p=Vector2(rng.randf_range(-1390,1390),rng.randf_range(-90,1190))
        var speed=rng.randf()
        var light=rng.randf_range(.24,.98)
        if absf(p.x)<600 and (p.y>689 or p.y<246):light*=.34
        var c=Color(ink.lerp(IVORY,speed),(.23+.65*speed)*light)
        if speed>.97:
            halo(p,24,24,ink,.43*light)
            star(p,2+light*4,c)
        else:
            # Consecutive texture rects batch. Individual antialiased discs
            # otherwise cost a separate polygon for every star on every draw.
            var r=1.65+speed*speed*1.95
            paint.draw_texture_rect(glow_tex,Rect2(p-Vector2.ONE*r,Vector2.ONE*(2*r)),false,c)
    for i in threads.size():
        var previous=null
        for j in threads[i].size():
            var p=threads[i][j]+Vector2(3*cos(now*.11+i),-now*.27)
            var k=.55+.38*sin(now*.6+j+i*2.3)
            if previous!=null:stroke(previous,p,Color(ink,.106),1.2)
            paint.draw_circle(p,1.8,Color(IVORY,k*.66),true,-1,true)
            if j%3==0:
                halo(p,31,31,ink,.25*k)
                star(p,4.,Color(IVORY,.84*k))
            previous=p

func cosmos():
    # Slow motes at the sides keep moving even when measured progress pauses.
    for i in 67:
        var side=-1 if i%2==0 else 1
        var u=fposmod(i*.618034+now*(.034+.001*(i%13)),1.)
        var p=Vector2(side*(267+u*(780+i%8*42)),461+sin(7.5*u+i*4.4)*(90+305*u)-side*u*94)
        var k=sin(PI*u)
        halo(p,22,22,ink,.35*k)
        star(p,k*(2+i%4),Color(IVORY,.84*k))

func arc(r,a,b,c,w):
    paint.draw_arc(CENTER,r,a,b,maxi(12,int((b-a)*r*.35)),c,w,true)

func ray(r,angle):
    return CENTER+r*Vector2.from_angle(angle)

func wing(side):
    var tip=CENTER+Vector2(side*321,0)
    var a=CENTER+Vector2(side*219,-12)
    var b=CENTER+Vector2(side*219,12)
    for shift in [-1,1]:
        var root=CENTER+Vector2(side*222,0)
        var far=CENTER+Vector2(side*378,0)
        stroke(root+Vector2(0,shift*13),tip,Color(GOLD,.7),1.1)
        stroke(root+Vector2(0,shift*7),tip,Color(GOLD,.4),1.1)
        stroke(tip,far,Color(GOLD,.55),1.)
    poly([a,CENTER+Vector2(side*257,0),b],Color("291b34"))
    paint.draw_polyline(PackedVector2Array([a,CENTER+Vector2(side*257,0),b]),GOLD,1.6,true)
    stone(CENTER+Vector2(side*229,0),7,8,ink)
    halo(tip,40,40,GOLD,.37)
    star(tip,7,GOLD)
    paint.draw_circle(CENTER+Vector2(side*384,0),2,GOLD,true,-1,true)

func orbit():
    var t=gear.rotation/.72
    var breath=.5+.5*sin(t*1.94)
    var lit=.7+.3*charge
    halo(CENTER,743,710,deep,.39+.1*breath)
    halo(CENTER,462,548,ink,.16+.15*charge)
    paint.draw_circle(CENTER,208,Color("04062086"),true,-1,true)
    arc(209,0,TAU,Color(GOLD,.28),1.)
    arc(205,0,TAU,Color(GOLD,.67),1.4)
    arc(191,0,TAU,Color(ink,.24),1.2)
    arc(175,0,TAU,Color(ink,.21),1.4)
    var slow=t*.045
    var major_ticks=PackedVector2Array()
    var minor_ticks=PackedVector2Array()
    for j in 120:
        var a=j*TAU/120.+slow
        var major=j%10==0
        var length=13 if major else 8 if j%5==0 else 4
        var ticks=major_ticks if major else minor_ticks
        ticks.append(ray(202,a))
        ticks.append(ray(202-length,a))
    paint.draw_multiline(major_ticks,Color(GOLD,.9),1.65,true)
    paint.draw_multiline(minor_ticks,Color(GOLD,.38),1.0,true)
    for j in 4:
        var a=PI*.5*j
        arc(216,a+.14,a+1.43,Color(GOLD,.52),1.15)
        arc(223,a+.31,a+1.26,Color(ink,.25),1.)
        for k in [-1,1]:
            var b=a+k*.14
            paint.draw_circle(ray(216,b),2.6,GOLD,true,-1,true)
        var d=ray(216,a+.785398)
        paint.draw_circle(d,11,Color("100c23"))
        paint.draw_circle(d,8,Color(GOLD,.64),false,1.35,true)
        stone(d,3.8,5.5,ink.lerp(IVORY,.23))
    for side in [-1,1]:
        wing(side)
        var v=Vector2(0,side)
        var h=Vector2(1,0)
        var p=CENTER+v*209
        poly([p-h*12,p+v*31,p+h*12,p-v*16],Color("20142c"))
        paint.draw_polyline(PackedVector2Array([p-h*12,p+v*31,p+h*12,p-v*16,p-h*12]),GOLD,1.6,true)
        star(p+v*4,7,IVORY,2.1)
    # Opposite rotations, like the live loading gear.
    for j in 2:
        var a=t*.66+j*PI-.72
        var b=-t*.8+j*PI+.08
        var inner=PackedVector2Array()
        var outer=PackedVector2Array()
        var cold=PackedColorArray()
        var warm=PackedColorArray()
        for k in 56:
            var u=k/55.
            inner.append(ray(184,a-1.42+u*1.42))
            outer.append(ray(211,b+u*.88))
            cold.append(Color(ink,.04+.72*u))
            warm.append(Color(GOLD,.63*(1.-u)))
        paint.draw_polyline_colors(inner,cold,2.4,true)
        paint.draw_polyline_colors(outer,warm,1.6,true)
        var p=ray(184,a)
        halo(p,52,52,ink,.76)
        star(p,6.+breath*2,Color.WHITE)
        var q=ray(211,b)
        halo(q,26,26,GOLD,.63)
        star(q,4.2,IVORY)
    for i in 34:
        var u=fposmod(t*.14+i*.618,1.)
        var p=CENTER+Vector2(sin(i*7.448+t*.14)*139,149-292*u)
        if p.distance_to(CENTER)<170:
            halo(p,17,17,ink,.34*sin(u*PI))
            star(p,(1.8+i%4)*sin(u*PI),Color(IVORY,.84))
    if fractured:
        # Small, pale slivers follow the fractured map island.
        for j in 9:
            var phase=j*2.39+t*.1
            var point=ray(154+9*sin(2*t+j),phase)
            var axis=Vector2.from_angle(phase+t*.43)
            var cross=axis.orthogonal()
            var a=point+axis*(8+j%4)
            var b=point-axis*(4+j%5)
            var c=point+cross*3
            var d=point-cross*4
            var luster=.57+.35*sin(t*2.1+j)
            poly([a,c,b,d],Color("18101f"))
            poly([a,c,b],Color(IVORY,luster))
            stroke(b,d,Color(GOLD,.87),1.2)
            stroke(d,a,Color(GOLD,.6),1.)
            halo(a,25,25,IVORY,.41*luster)
    var extent=354. if approach else 399. if abyss else 296.
    var sz=art.get_size()*(extent/maxf(art.get_width(),art.get_height()))
    var float_at=CENTER+Vector2(0,0 if failed else sin(t*1.65)*6)
    var growth=1. if failed else 1.-.092*(1.-smoothstep(0.,.75,age))
    sz*=growth
    halo(float_at,315,307,ink,.21+.16*breath)
    if failed:
        paint.draw_texture_rect(art,Rect2(float_at-sz*.5,sz),false,Color(.66,.62,.7,.62))
    else:
        paint.draw_texture_rect(art,Rect2(float_at-sz*.5,sz),false,Color.WHITE)
    if approach:
        var pin=float_at+Vector2(54,-46)*growth
        halo(pin,84,84,ink,.47+.41*breath)
        star(pin,8+14*breath,Color(IVORY,.84))
    if not failed:
        halo(CENTER,605,75,IVORY,.43*bounce)
        halo(CENTER,464,484,ink,.34*bounce)
        for i in 18:
            var t0=fposmod(i*.618+t*.168,1.)
            var p=ray(145+120*t0,TAU*i/18.+sin(t*1.05+i)*.12)
            star(p,(2.+i%5)*sin(t0*PI),Color(IVORY,.74*lit))

func headline():
    var top="LOST ECHOES" if approach else "PREPARING ECHO" if not failed else "ECHO TRAVEL"
    var angle=0. if failed else 17*(1.-smoothstep(0.,.61,age))
    var y=67.-angle
    type_line(top,Vector2(0,y),23,GOLD,"small",5.)
    var span=155 if not approach else 135
    for side in [-1,1]:
        stroke(Vector2(span*side,y),Vector2(side*(span+79),y),Color(GOLD,.61),1.3)
        star(Vector2(side*span,y),5,GOLD)
        paint.draw_circle(Vector2(side*(span+85),y),1.7,GOLD)
    if approach:
        for i in [-1,0,1]:
            star(Vector2(i*21,196),6 if i==0 else 3,GOLD)

func frame_poly(w,h):
    return PackedVector2Array([Vector2(-w,0),Vector2(12-w,-h),Vector2(w-12,-h),Vector2(w,0),Vector2(w-12,h),Vector2(12-w,h)])

func track():
    var t=0. if failed else age
    var ratio=meter.ratio
    paint=meter
    var x=2*HALFW*ratio-HALFW
    paint.draw_set_transform(meter.size*.5,0,Vector2.ONE*scale_ui)
    var outline=frame_poly(HALFW+14,11.)
    poly(outline,INK)
    paint.draw_polyline(PackedVector2Array(Array(outline)+[outline[0]]),Color(GOLD,.92),1.5,true)
    stroke(Vector2(-HALFW,-7),Vector2(HALFW,-7),Color("47385f"),1.1)
    if ratio>0:
        var w=2*HALFW*ratio
        var a=Vector2(-HALFW,0)
        var b=Vector2(x,0)
        halo(Vector2(x-w*.5,0),w*.96,64,deep,.27)
        var seg=maxi(1,ceili(w/22.))
        for i in seg:
            var u=i/float(seg)
            var v=(i+1)/float(seg)
            var mid=deep.lerp(ink,.06+.94*u)
            var end=deep.lerp(ink,.06+.94*v)
            var sh=.19+.12*cos(t*3.1-u*10.)
            var z=a.lerp(b,u).x
            var y=a.lerp(b,v).x+.15
            paint.draw_polygon(PackedVector2Array([Vector2(z,-6),Vector2(y,-6),Vector2(y,6),Vector2(z,6)]),PackedColorArray([mid.lightened(sh),end.lightened(sh),end.darkened(.42),mid.darkened(.42)]))
        stroke(a-Vector2(0,5),b-Vector2(0,5),Color(IVORY,.51),1.2)
        for k in 17:
            var u=fposmod(k*.318+t*.32,1.)
            var p=Vector2(x-minf(w,149)*u,sin(k*6.92)*u*24.)
            star(p,3.3*(1.-u),Color(IVORY,.88))
        halo(b,124,39,ink,.89)
        halo(b,32,55,ink,.55)
        star(b,11+sin(t*3),Color.WHITE,1.39)
    for side in [-1,1]:
        var p=Vector2((HALFW+17)*side,0)
        stroke(p,p+Vector2(side*75,0),Color(GOLD,.71),1.)
        poly([p+Vector2(-18,0),p+Vector2(0,17),p+Vector2(18,0),p+Vector2(0,-17)],INK)
        stone(p,14,15,GOLD)
        stone(p,8.5,10,ink if side==-1 or charge==1. else Color("524278"))
        star(p+Vector2(43*side,0),4.3,GOLD)
        paint.draw_circle(p+Vector2(79*side,0),1.7,GOLD)
    paint.draw_set_transform(Vector2.ZERO)

func recovery():
    var c=Vector2(0,957)
    paint.draw_set_transform(c)
    var q=frame_poly(168.,32.)
    poly(q,Color("15112a").lerp(Color("453359"),hover))
    paint.draw_polyline(PackedVector2Array(Array(q)+[q[0]]),GOLD,1.7,true)
    for side in [-1,1]:
        star(Vector2(side*133,0),6+hover*2,GOLD)
    type_line(back.text,Vector2.ZERO,29,IVORY)
    paint.draw_set_transform(Vector2.ZERO)

func draw_gear():
    paint=gear
    # Cancel the rotating node's transform for the upright island.
    gear.draw_set_transform(Vector2(0,-540*scale_ui).rotated(-gear.rotation),-gear.rotation,Vector2.ONE*scale_ui)
    orbit()
    gear.draw_set_transform(Vector2.ZERO)

func _draw():
    if not surface:return
    paint=self
    cosmos()
    headline()
    if failed:recovery()
