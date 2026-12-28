extends "res://src/Core/CustomPreview/event_service.gd"
# Keep the service typography and real event buttons. Only this scene gets
# the split, thorn-shaped trim and the animated emblems below.
const GIFTS={
    "Exchange":["371957","100b24","b57bff","f4dcff"],
    "Witness":["471447","13071f","ee62df","fce0ff"],
    "Draft":["142c62","090d29","6acfff","d9faff"],
    "Vitality":["50152c","190d25","fa6381","ffd3bd"],
    "Essence":["43145c","160820","f082fc","ffdafb"],
    "Knowledge":["391450","130728","cc79ff","ffe1ff"],
    "Piece":["113754","090e2b","68ece8","d0ffff"],
    "Bargain":["55263d","210d28","f6ac65","ffebbf"],
    "Equipment":["432139","1a0b27","ff9e54","ffe5a0"],
    "No":["1f1b35","090920","afabdb","edf1ff"],
    "Yes":["501952","1e092b","e498ff","fff0ff"]
}
var outcome=false
var rest_y=730.
var small=false
var selected=0
var selection_age=0.
var pointing=false
var back=preload("res://assets/custom/cards/shared_card_back.png")

func _ready():
    mouse_filter=Control.MOUSE_FILTER_IGNORE
    var g=Gradient.new()
    g.offsets=PackedFloat32Array([0,.2,.54,1])
    g.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.62),Color(1,1,1,.15),Color.TRANSPARENT])
    gleam=GradientTexture2D.new()
    gleam.gradient=g
    gleam.width=192
    gleam.height=192
    gleam.fill=GradientTexture2D.FILL_RADIAL
    gleam.fill_from=Vector2(.5,.5)
    gleam.fill_to=Vector2(1,.5)

func palette_for(key):
    kind=key
    var colors=GIFTS[key]
    hi=Color(colors[0])
    lo=Color(colors[1])
    accent=Color(colors[2])
    rim=Color(colors[3])

func bind_choice(key,title,description,index,image):
    host=get_parent()
    palette_for(key)
    small=key in ["Yes","No"]
    label=title
    subtitle=description
    texture=image
    host.self_modulate=Color.TRANSPARENT
    var chrome=host.get_node_or_null("ParallaxChrome")
    if chrome:chrome.hide()
    size=host.size
    pivot_offset=size*.5
    delay=.84 if small else .12*index
    modulate.a=0.
    host.mouse_entered.connect(func():pointing=true;age=0.)
    host.mouse_exited.connect(func():pointing=false)
    host.button_down.connect(func():hit=0.;held=true)
    host.button_up.connect(func():held=false)

func reward(key,image):
    palette_for(key)
    texture=image
    outcome=true
    position=Vector2(960,733)
    modulate.a=0.

func select_gift(chosen):
    selected=1 if chosen else -1
    selection_age=0.
    hit=0.

func reset_gift():
    selected=0
    pointing=false
    held=false
    selection_age=0.
    t=0.
    modulate.a=0.

func _process(dt):
    if kind=="" or not is_visible_in_tree():return
    t+=dt
    age+=dt
    hit+=dt
    if outcome:
        var bloom=smoothstep(.04,.53,t)
        modulate.a=bloom
        scale=Vector2.ONE*(.28+1.12*bloom+.18*sin(PI*bloom))
        position.y=rest_y+86.*(1.-bloom)-9.*sin(t*1.6)
        queue_redraw()
        return
    hover=move_toward(hover,1. if pointing and not host.disabled else 0.,6.*dt)
    press=move_toward(press,1. if held else 0.,dt*10.)
    selection_age+=dt
    var chosen=smoothstep(0.,.32,selection_age) if selected!=0 else 0.
    var show_face=smoothstep(delay,delay+.42,t)
    modulate.a=show_face*(1.-chosen*.92 if selected==-1 else 1.)
    position.y=34.*pow(1.-show_face,2)-hover*7.+press*4.-selected*chosen*10.
    scale=Vector2.ONE*(.94+.06*show_face+.021*hover-.045*press+chosen*selected*.036)
    queue_redraw()

func paint_icon(img,where,turn,height,tint=Color.WHITE):
    var dim=img.get_size()*(height/img.get_height())
    draw_set_transform(where,turn,Vector2.ONE)
    draw_texture_rect(img,Rect2(-dim*.5,dim),false,tint)
    draw_set_transform(Vector2.ZERO)

func symbol(origin):
    var pos=origin+Vector2(0,2.1*sin(2.6*t)-3.*hover)
    var energy=hover+.36
    halo(pos,220,192,accent,.48+.24*hover)
    var spin=t*1.28+hover*.38
    match kind:
        "Draft":
            var roll=sin(2.2*t)*.042+.13*hover
            for i in [-1,1,0]:
                var step_pos=pos+Vector2(i*(39.+hover*8.),7 if i!=0 else -9.-5.*hover)
                paint_icon(back,step_pos,i*(.36+roll),103. if i else 115.)
            spark(pos+Vector2(0,-62),6.+energy*3.,PAPER)
        "Exchange":
            var breath=.5+.5*sin(3.2*t)
            halo(pos+Vector2(12,-16),106,126,Color("d62aff"),.52*breath)
            paint_icon(texture,pos+Vector2(0,-hover*5),-.035+.025*sin(t*1.7),152.+11.*hover)
            halo(pos+Vector2(18,-23),64,60,Color("ef49ff"),.33*breath+.16*hover)
        "Witness":
            var gaze=.5+.5*sin(2.1*t)
            halo(pos+Vector2(0,-10),160,120,Color("a700aa"),.72*gaze)
            paint_icon(texture,pos,.032*sin(1.7*t),144.+8.*hover+4.*gaze)
            halo(pos+Vector2(3,-11),77,55,Color("f450f9"),.22*gaze+.19*hover)
        "Essence":
            for i in 2:
                var theta=spin+i*PI
                draw_arc(pos,65.,theta-.96,theta,30,accent,2,true)
                spark(pos+Vector2.from_angle(theta)*65.,5.+hover*4.,PAPER)
            paint_icon(texture,pos,sin(t*2)*.08,156.+8.*hover)
        "Vitality":
            var beat=pow(maxf(0.,sin(t*5.)),6.)
            halo(pos,170+42*beat,160+42*beat,accent,.35*beat)
            paint_icon(texture,pos,0,133.+8*beat+5.*hover)
        "Knowledge":
            var flame=.5+.5*sin(t*3.4)
            paint_icon(texture,pos,0,146.+9.*hover)
            halo(pos+Vector2(7,-24),98,75,accent,.19+.27*flame)
        "Piece":
            paint_icon(texture,pos+Vector2(0,3.*sin(t*1.6)),sin(t*1.6)*.06,161.+9.*hover)
            halo(pos+Vector2(32,-3),64,74,accent,.18+.14*sin(t*3.))
        "Bargain":
            paint_icon(texture,pos,sin(t*1.85)*.065-.12*hover,145.+10.*hover)
            halo(pos+Vector2(-39,-17),50,50,accent,.25+.14*sin(t*4.))
        "Equipment":
            paint_icon(texture,pos,-.04-.06*hover,134.+7.*hover)
            halo(pos+Vector2(0,-9),112,49,Color("d038ff"),.67+.27*sin(t*4.))
            spark(pos+Vector2(31,-44),5.+4.*sin(4.3*t),rim)
    if kind=="Witness" or kind=="Exchange":return
    for i in 9:
        var frac=fposmod(t*.53+i*.39,1.)
        var ray=Vector2.from_angle(i*2.4+t*.38)
        spark(pos+ray*(61.+frac*25.),(1.8+energy*2.2)*sin(PI*frac),rim)

func corners(center,x,y):
    # Stepped silver corners with a beveled point over each tip.
    var pts=[]
    for i in 4:
        var dx=1 if i in [1,2] else -1
        var dy=1 if i>=2 else -1
        var offsets=[Vector2(0,0),Vector2(14,y-20),Vector2(31,y-16),Vector2(45,y)]
        if i%2:offsets.reverse()
        for v in offsets:
            if v.x==0 and i>=2:continue
            pts.append(center+Vector2(dx*(x-v.x),dy*v.y))
    return pts

func _draw():
    if kind=="":return
    if outcome:
        halo(Vector2.ZERO,480,310,INK,.94)
        var f=smoothstep(.1,1.1,t)
        for i in 22:
            var dir=Vector2.from_angle(2.4*i)
            var o=dir*(32.+f*(75+34.*sin(2.4*i)))
            line(o,o+dir*(1.-f)*57.,a(rim,(1.-f)*.85),2.)
            spark(o,(1.-f)*6.,rim)
        symbol(Vector2.ZERO)
        return
    var p=size*.5
    var pulse=1.-smoothstep(0.,.43,hit)
    var edge=accent.lerp(rim,.36+.6*hover)
    halo(p,size.x*1.42,size.y*1.88,INK,1.)
    halo(p,size.x*1.31,size.y*1.67,accent,.26+.29*hover)
    var outside=corners(p,p.x,p.y)
    poly(outside,INK)
    path(outside+[outside[0]],edge,2.4)
    var inside=corners(p,p.x-8,p.y-7)
    var colors=PackedColorArray()
    for pt in inside:
        var ramp=clampf((pt.y+pt.x*.04)/size.y,0.,1.)
        colors.append(hi.lerp(lo,ramp).lerp(accent,.08*hover+.17*pulse))
    draw_polygon(PackedVector2Array(inside),colors)
    path(inside+[inside[0]],a(edge,.67),1.6)
    for sign_y in [-1,1]:
        var y=p.y+sign_y*(p.y-6)
        var scan=fposmod(.29*t+sign_y*.22,1.)
        if age<.76:scan=smoothstep(0.,.76,age)
        spark(Vector2(51+scan*(size.x-102),y),sin(PI*scan)*(4+3*hover),PAPER)
        for sign_x in [-1,1]:
            var corner=Vector2(p.x+sign_x*(p.x-43),y)
            poly([corner+Vector2(0,sign_y*9),corner+Vector2(sign_x*16,-sign_y*9),
                corner+Vector2(-sign_x*31,0)],edge)
    if small:
        lettering(ink,label,Vector2(p.x-ink.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,38).x*.5,p.y+2),38,165,PAPER,3)
        for i in [-1,1]:spark(p+Vector2(i*(83.-hover*6),0),6+2*hover,edge)
        return
    symbol(Vector2(112,106))
    var bar=Vector2(213,106)
    for i in [-1,1]:
        var tip=bar+Vector2(-14,i*78)
        path([bar,tip,tip+Vector2(14,13*i),tip+Vector2(89,13*i)],a(edge,.7),1.7)
        poly([bar+Vector2(0,i*25),bar+Vector2(6,0),bar+Vector2(-4,0)],edge)
    spark(bar,6+3*hover,PAPER)
    lettering(ink,label,Vector2(245,54),43,520,rim,3)
    var copy=subtitle.split("\n")
    for j in copy.size():
        lettering(regular,copy[j],Vector2(245,111+j*37),26,524,Color("fff4f1"),2)
    for j in 2:
        var v=Vector2(787+j*12+hover*9,106)
        path([v+Vector2(-6,-12),v+Vector2(5,0),v+Vector2(-6,12)],a(edge,.9-.39*j),3.)
    if pulse>0.:halo(p,940,308,accent,.35*pulse)
