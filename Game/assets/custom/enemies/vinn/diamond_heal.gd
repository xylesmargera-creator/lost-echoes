extends Node2D
# A short independent layer on the existing Vinn rig. It never owns a pose
# or waits on gameplay, and moves with the fighter if the next card focuses her.
const DURATION=1.02
const INK=Color("230714")
# Match the modulated label colors from vfx_heal_num.tscn.
const HEAL_TINT=Color(.137093,.97,.0776)
const HEAL_TEXT=HEAL_TINT*Color(1.,.964706,.886275)
const HEAL_EDGE=HEAL_TINT*Color(.21,.202685,.1869)
const TYPE=preload("res://themes/kreon_bold_glyph_space_two.tres")
var age=0.
var restored=0
var title=""
var title_at=0.
var front=Node2D.new()
var captions=Node2D.new()
var layers=[]

func prepare(ground,k):
    position=ground
    scale=Vector2.ONE*k
    hide()
    for near_side in [false,true]:
        var layer=ColorRect.new()
        layer.mouse_filter=Control.MOUSE_FILTER_IGNORE
        layer.size=Vector2(400.,400.)
        layer.position=Vector2(-200.,-360.)
        layer.z_index=2 if near_side else 0
        layer.material=ShaderMaterial.new()
        layer.material.shader=preload("res://assets/custom/enemies/vinn/diamond_heal.gdshader")
        layer.material.set_shader_parameter("near_side",near_side)
        layers.append(layer)
        add_child(layer)
    add_child(front)
    front.z_index=3
    front.draw.connect(draw_streams)
    add_child(captions)
    captions.z_index=4
    captions.draw.connect(draw_gain)

func start(amount):
    age=0.
    title=""
    restored=amount
    show()
    advance(0.)

func reveal_title(text):
    if not visible:return
    title_at=age
    title=text

func advance(delta):
    age+=delta
    if age>=DURATION:
        hide()
        return
    for layer in layers:layer.material.set_shader_parameter("age",age)
    front.queue_redraw()
    captions.queue_redraw()

func mote(i,u):
    # The orbit tightens vertically and horizontally toward her sternum.
    var radius=(1.-u)*(114.+41.*sin(i*41.7))+6.
    var a=i*2.39996+u*(1.9+.74*sin(i*1.77))
    return Vector2(cos(a)*radius,-198.+(1.-u)*(54.+112.*sin(i*3.4))+.39*radius*sin(a))

func draw_streams():
    for i in 46:
        var t=(age-.33*fposmod(i*.61803,1.))/.58
        if t<=0. or t>=1.:continue
        var fade=smoothstep(.03,.25,t)*(1.-smoothstep(.72,1.,t))
        if fade<.01:continue
        var tip=mote(i,t*t)
        var tail=mote(i,maxf(0.,t*t-.066-.039*sin(i)))
        if tail.distance_squared_to(tip)<.36:continue
        var width=(tail-tip).orthogonal().normalized()*(1.1+.63*cos(i))
        var mid=tip.lerp(tail,.38)
        front.draw_colored_polygon(PackedVector2Array([tip,mid+width,tail,mid-width]),Color(.054,.002,.025,fade))
        front.draw_line(mid+width,tip,Color(1.,.04,.086,fade),1.45,true)
        if i%4==0:front.draw_circle(tip,1.29,Color(1.,.42,.14,fade),true,-1.,true)

func caption(s,at,size,color,a,edge=Color(.63,.012,.062)):
    var pos=at.round()-Vector2(round(TYPE.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x*.5),0.)
    captions.draw_string_outline(TYPE,pos,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,9,Color(INK,a*.92))
    captions.draw_string_outline(TYPE,pos,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,4,Color(edge,a))
    captions.draw_string(TYPE,pos,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color(color,a))

func draw_gain():
    if restored<=0:return
    var u=smoothstep(0.,.34,age)
    var fade=1.-smoothstep(.72,DURATION,age)
    var label_center=Vector2(-207.,-216.)
    caption("+%d"%restored,label_center+Vector2(0.,18.*(1.-u)),51,HEAL_TEXT,smoothstep(0.,.09,age)*fade,HEAL_EDGE)
    if not title.is_empty():
        var size=32
        while size>14 and TYPE.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>216.:size-=1
        caption(title,label_center+Vector2(0.,39.),size,Color("ffbb99"),fade*smoothstep(0.,.085,age-title_at))
