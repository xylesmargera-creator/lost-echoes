extends Node2D
# All entries are presentation only. The combat model owns the actual cards.
var cards=[]
var sky
var serial=0
var back=preload("res://assets/custom/cards/shared_card_back.png")
var clock=0.
var swallowed=0
var last_end=-100.

func start(well):
    sky=well
    texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
    z_index=22
    show()

func add_card(origin,i,count,initial):
    serial+=1
    var launch=get_global_transform_with_canvas().affine_inverse()*origin
    var gap=minf(.093,.63/maxf(1.,count-1.))
    var windup=.48 if sky.age<.5 else .28
    var delay=(windup if initial else 0.)+float(i)*gap
    var len=.88+.044*sin(serial*3.48)
    # Carry the launch color through the entire flight, even across a flip.
    cards.append([launch,serial,clock+delay,len,sky.blue])
    queue_redraw()

func advance(delta):
    clock+=delta
    for i in range(cards.size()-1,-1,-1):
        var c=cards[i]
        if clock>=c[2]+c[3]:
            sky.eating=1.
            cards.remove_at(i)
            swallowed+=1
            last_end=clock
    queue_redraw()

func path_at(c,t,dst):
    var dir=c[0]-dst
    var theta=dir.angle()
    var progress=t*t*(1.71-.71*t)
    var arc=sin(PI*t)*(.32+.056*sin(c[1]*8.46))
    # The right-hand discard stack arcs under Vinn and her raised hands.
    var turn=-1. if dir.x>520. else 1.
    var travel=turn*(progress*progress*progress*3.7*(-1. if c[4] else 1.)+arc*progress)
    var r=dir.length()*pow(1.-progress,1.18)
    var p=dst+Vector2.from_angle(theta-travel)*r
    p.y-=48.*sin(t*PI)
    return p

func _draw():
    if not is_instance_valid(sky):return
    var dst=get_global_transform_with_canvas().affine_inverse()*sky.focus
    for c in cards:
        var t=(clock-c[2])/c[3]
        if t<0. or t>=1.:continue
        var blue=c[4]
        var mid=path_at(c,t,dst)
        var trail=PackedVector2Array()
        var colors=PackedColorArray()
        var size=sin(t*PI)
        for k in 14:
            var u=k/13.
            var p=path_at(c,maxf(0.,t-(1.-u)*.145),dst)
            trail.append(p)
            colors.append(Color(Color("184fff") if blue else Color(.96,.025,.065),size*u*u*.74))
        if t>.016:
            draw_polyline_colors(trail,colors,12.,true)
            for k in 14:colors[k]=Color(Color("83d3ff") if blue else Color(1.,.51,.36),colors[k].a)
            draw_polyline_colors(trail,colors,2.4,true)
        var shrink=1.-smoothstep(.48,.88,t)
        var width=(78.+size*44.)*shrink
        if width<1.:continue
        var roll=.22*sin(c[1]*1.3)-.31-4.8*t*t*(-1. if blue else 1.)
        var tilt=.18+.82*abs(cos(t*5.21+c[1]*.32))
        var heat=smoothstep(.35,.76,t)
        draw_set_transform(mid,roll,Vector2(width*tilt,width*1.41))
        draw_rect(Rect2(-.54,-.54,1.08,1.08),Color(Color("134fff") if blue else Color(.96,.045,.086),.2+.43*heat))
        draw_texture_rect(back,Rect2(-.5,-.5,1.,1.),false,Color.WHITE.lerp(Color("205aff") if blue else Color(1.,.32,.19),heat))
        draw_set_transform(Vector2.ZERO,0.,Vector2.ONE)
    var beat=clock-last_end
    if beat<.29:
        var ratio=beat/.29
        for i in 12:
            var dir=Vector2.from_angle(2.4*i+serial)
            var p=dst+dir*(8.+ratio*(35.+18.*cos(i*13.4)))
            draw_line(p,p+dir*(1.-ratio)*23.,Color(Color("4ba1ff") if sky.blue else Color(1.,.29,.21),1.-ratio),2.,true)
