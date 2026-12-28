extends Node2D

# Coordinates are relative to the center crystal. Screen order is always
# (Instability, Stability). The map owns timing, numeric values and interaction.
const V = Color("c07aff")
const B = Color("60dfff")
const G = Color("ffda8b")
@onready var glow: ShaderMaterial = $Flow.material
@onready var front: Node2D = $Jewel
var ink: Font
var button: Button
var heading: Node2D
var left: Node2D
var right: Node2D
var action: Node2D
var value := Vector2.ZERO
var pulse := Vector2.ZERO
var full := Vector2.ZERO
var step := Vector2.ZERO
var clock := 0.0
var phase := 3.0
var gold := 0.0

func _ready():
    front.draw.connect(jewel)
    texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

# Keep the four existing control identities for layout overrides, native text,
# tooltip routing and button input. Self modulation leaves their art visible.
func art(host: Control, origin: Vector2, paint: Callable) -> Node2D:
    host.self_modulate = Color.TRANSPARENT
    var canvas := Node2D.new()
    canvas.name = "MeterArt"
    canvas.position = origin
    canvas.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
    host.add_child(canvas)
    canvas.draw.connect(paint)
    return canvas

func bind_controls(title: Label, instability: Label, stability: Label, summon: Button, font: Font):
    ink = font
    button = summon
    heading = art(title,Vector2(250,16),draw_title)
    left = art(instability,Vector2(246,50),draw_instability)
    right = art(stability,Vector2(-10,50),draw_stability)
    action = art(summon,Vector2(138,-33),draw_action)
    button.mouse_entered.connect(action.queue_redraw)
    button.mouse_exited.connect(action.queue_redraw)
    button.button_down.connect(action.queue_redraw)
    button.button_up.connect(action.queue_redraw)

func begin_change(delta: Vector2):
    step = delta.sign()
    phase = 3.0 if step == Vector2.ZERO else 0.0
    glow.set_shader_parameter("change",step)

func set_percentages(percent: Vector2):
    value = percent.clamp(Vector2.ZERO, Vector2(100,100))
    full = Vector2(1 if value.x >= 100 else 0,1 if value.y >= 100 else 0)
    glow.set_shader_parameter("ratio",value*.01)
    glow.set_shader_parameter("summit",full)
    queue_redraw()
    left.queue_redraw()
    right.queue_redraw()

func _process(delta: float):
    phase += delta
    if not is_visible_in_tree() or not button: return
    clock += delta
    pulse = step.abs()*smoothstep(0,.27,phase)*(1.-smoothstep(.97,1.7,phase))
    glow.set_shader_parameter("time",clock)
    glow.set_shader_parameter("impulse",pulse)
    front.queue_redraw()
    var enabled := not button.disabled and full.y == 1.
    var next_gold := 0.0
    if enabled:
        next_gold = smoothstep(1.13,1.39,phase) if step.y>0 else 1.
    if gold != next_gold or (step.y>0 and phase<2.2):
        gold = next_gold
        action.queue_redraw()

func draw_title():
    for s in [-1,1]:
        var tint = V if s==-1 else B
        sparkle(heading,Vector2(158*s,0),5,tint)
        # A tapered two-unit triangle can disappear between pixels at 4:3.
        stroke(heading,[Vector2(170*s,0),Vector2(240*s,0)],Color(tint,.72),1.7)
    label(heading,"DIMENSIONAL STABILITY",Vector2(0,8),22,Color("e1e4ff"))

func draw_instability():
    channel_text(left,-1,"INSTABILITY",V,value.x)

func draw_stability():
    channel_text(right,1,"STABILITY",B,value.y)

func channel_text(canvas: Node2D, side: int, title: String, color: Color, amount: float):
    var pale := color.lightened(.5)
    label(canvas,title,Vector2(115*side,-28),17,pale)
    var percent := mini(99,roundi(amount)) if amount<100. else 100
    label(canvas,"%d%%"%percent,Vector2(225*side,-29),22,Color.WHITE.lerp(pale,.37))

func poly(node,pts,col):
    node.draw_colored_polygon(PackedVector2Array(pts),col)

func stroke(node,pts,col,w=1.0):
    node.draw_polyline(PackedVector2Array(pts),col,w,true)

func label(canvas: Node2D, text: String, center: Vector2, sz: int, col: Color):
    var font_size=sz*4
    var dx=ink.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x*.5
    var at=Vector2(round(center.x*4-dx),center.y*4)
    canvas.draw_set_transform(Vector2.ZERO,0,Vector2(.25,.25))
    canvas.draw_string_outline(ink,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,9,Color("08081bd9"))
    canvas.draw_string(ink,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,col)
    canvas.draw_set_transform(Vector2.ZERO)

func sparkle(node,pos,r,col):
    if r<.35 or col.a<.003: return
    if node == heading or node == action:
        # Keep the fixed four-point accents legible even at half scale.
        node.draw_line(pos-Vector2(r,0),pos+Vector2(r,0),col,1.3,true)
        node.draw_line(pos-Vector2(0,r),pos+Vector2(0,r),col,1.3,true)
    var points=[]
    for i in 8:
        points.append(pos+Vector2.from_angle(PI*i/4.)*r*(1. if i%2==0 else .19))
    poly(node,points,col)

func _draw():
    for s in [-1,1]:
        var color = V if s==-1 else B
        var amt = value.x if s==-1 else value.y
        var lit = full.x if s==-1 else full.y
        var pale = color.lightened(.5)
        draw_set_transform(Vector2.ZERO,0,Vector2(s,1))
        var outline = [Vector2(0,-29),Vector2(44,-19),Vector2(210,-19),Vector2(218,-22),Vector2(254,-22),Vector2(279,0),Vector2(254,22),Vector2(218,22),Vector2(210,19),Vector2(44,19),Vector2(0,29),Vector2(0,-29)]
        poly(self,outline,Color("090b21"))
        stroke(self,outline,Color("040312"),4)
        stroke(self,outline,color.lerp(Color("9492bd"),.55-lit*.5),1.2)
        for k in [-1,1]:
            draw_set_transform(Vector2.ZERO,0,Vector2(s,k))
            poly(self,[Vector2(22,25),Vector2(47,15),Vector2(164,15),Vector2(65,17)],color.darkened(.45))
            stroke(self,[Vector2(27,16),Vector2(247,16),Vector2(265,0)],color.darkened(.35),1.5)
            poly(self,[Vector2(209,18),Vector2(220,20),Vector2(253,20),Vector2(275,0),Vector2(265,0),Vector2(250,16)],color.darkened(.35 if k==-1 else .63))
            stroke(self,[Vector2(221,20),Vector2(253,20),Vector2(275,0)],pale if k==-1 else color,1.6)
            poly(self,[Vector2(239,13),Vector2(250,13),Vector2(262,0),Vector2(248,11)],pale)
            for i in range(1,10):
                var x=33+22.5*i
                var h=6 if i==5 else 3
                stroke(self,[Vector2(x,11),Vector2(x,11+h)],pale if amt>=i*10 else Color("57547d"),1.7 if i==5 else 1)
        draw_set_transform(Vector2.ZERO)

func draw_action():
    var fade = Color("737795").lerp(G,gold)
    var fill = Color("0c0c22f0").lerp(Color("392344"),gold)
    var text = Color("9e9eb6").lerp(Color("ffecb9"),gold)
    if not button.disabled and button.is_hovered():
        fill = Color("502b70") if button.button_pressed else fill.lightened(.14)
        fade = Color("ce9aff") if button.button_pressed else Color("fff5d6")
        text = Color.WHITE
    var btn = [Vector2(-137,49),Vector2(-122,34),Vector2(122,34),Vector2(137,49),Vector2(122,64),Vector2(-122,64),Vector2(-137,49)]
    poly(action,btn,fill)
    stroke(action,btn,fade,1.45)
    label(action,button.text,Vector2(0,56),19,text)
    if gold>0.:
        for s in [-1,1]:
            sparkle(action,Vector2(s*111,49),6,G)
            stroke(action,[Vector2(s*144,49),Vector2(s*166,49)],G)
        if step.y>0. and phase>1.17 and phase<2.1:
            var u=(phase-1.17)/.93
            sparkle(action,Vector2(244*u-122,34),10*sin(PI*u),Color.WHITE)

func jewel():
    var peak=max(pulse.x,pulse.y)
    var blink=pow(max(0.,cos(clock*2.7)),6)
    for s in [-1,1]:
        var color = V if s==-1 else B
        var energy = pulse.x if s==-1 else pulse.y
        var charge = full.x if s==-1 else full.y
        var amount = value.x if s==-1 else value.y
        var dir = sign(step.x if s==-1 else step.y)
        var x = 33+225*amount/100.
        front.draw_set_transform(Vector2.ZERO,0,Vector2(s,1))
        if energy>0.:
            for j in 17:
                var age = fposmod(clock*1.35+j*.277,1.)
                var v = (9+j%4*5)*age*(1 if j%2==0 else -1)
                var pos = Vector2(x-dir*(7+j%6*8)*age,v)
                if pos.x>31 and pos.x<267:
                    sparkle(front,pos,1+j%4,Color(color.lightened(.43),energy*(1.-age)))
        if charge>0.:
            for j in 22:
                var u=fposmod(clock*.55+j*.376,1.)
                var pos=Vector2(45+fposmod(j*113.31,213.),(14+u*18)*(1 if j%2==0 else -1))
                sparkle(front,pos,1+j%3,Color(color.lightened(.5),sin(u*PI)*charge*.84))
        if charge>0. and dir>0 and phase<2.1:
            var u=smoothstep(1.09,2.1,phase)
            for k in [-1,1]:
                var q=Vector2(257-210*u,k*(15+4*sin(PI*u)))
                stroke(front,[q,q+Vector2(27,0)],Color(color,sin(PI*u)),2)
                sparkle(front,q,10*sin(PI*u),Color.WHITE)
        # Wing tips and inner cut glass
        front.draw_set_transform(Vector2.ZERO,0,Vector2(s,1)*(1.+peak*.055))
        var crown=[Vector2(0,-29),Vector2(31,0),Vector2(0,29)]
        poly(front,crown,Color("080b20"))
        stroke(front,crown,color.lightened(.35),1.5)
        poly(front,[Vector2(0,-25),Vector2(14,-7),Vector2(25,0),Vector2(0,24)],color.darkened(.4))
        poly(front,[Vector2(0,-24),Vector2(10,-6),Vector2(0,0)],color.lightened(.42))
        poly(front,[Vector2(0,0),Vector2(10,-6),Vector2(23,0)],color)
        poly(front,[Vector2(0,0),Vector2(6,7),Vector2(23,0)],color.darkened(.24))
        poly(front,[Vector2(0,0),Vector2(6,7),Vector2(0,22)],color.lightened(.08))
        stroke(front,[Vector2(0,-25),Vector2(23,0),Vector2(0,25)],Color(color.lightened(.48),.82))
        poly(front,[Vector2(23,-13),Vector2(45,-18),Vector2(29,-7)],color.darkened(.41))
        stroke(front,[Vector2(23,-13),Vector2(45,-18)],color.lightened(.43))
    front.draw_set_transform(Vector2.ZERO)
    sparkle(front,Vector2.ZERO,9+7*peak+4*blink,Color("f7fbff"))


