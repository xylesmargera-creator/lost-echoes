extends Node2D
# The screen shader separates the two sides. Fine, tumbling pieces of
# mirror glass leave the fault and catch its red light as it seals.
const INK=Color("100716")
const RUBY=Color("ee082d")
const HEAT=Color("ffb69e")
var frame=-1.

func h(i):
    return fposmod(sin(i*42.13+15.2)*4291.31,1.)

func _ready():
    hide()

func render(f:float,point:Vector2):
    position=point
    frame=f
    visible=f>=0. and f<78.
    if visible:queue_redraw()

func _draw():
    var t=frame/60.
    var life=1.-smoothstep(.69,1.29,t)
    if life<.006:return
    for j in 94:
        var side=-1. if j%2==0 else 1.
        var y=(h(j*83)-.56)*691.
        var age=t-.14*absf(y)/340.-.093*h(j+13)
        if age<0.:continue
        var k=1.-exp(-4.3*age)
        var alpha=life*smoothstep(.0,.07,age)*(1.-smoothstep(.52,1.24,age))
        if alpha<.014:continue
        var rate=h(j+88)
        var dir=Vector2(side,(h(j*37)-.6)*1.3).normalized()
        var p=Vector2(-.46*y,y)+dir*(21.+(60.+208.*h(j*101))*k)
        p.y+=age*age*(46.+58.*rate)
        var axis=dir.rotated(side*age*(1.9+5.*rate))
        var length=(3.+19.*pow(h(j+129),3.))*sqrt(alpha)
        var across=axis.orthogonal()*(.13+.34*absf(sin(age*11.+float(j))))*length
        var tip=p+axis*length
        if length*across.length()<1.:continue
        draw_colored_polygon(PackedVector2Array([p-across,p+across,tip]),Color(INK,alpha))
        draw_line(p+across,tip,Color(HEAT if j%7==0 else RUBY,alpha),1.4,true)
        if j%3==0:draw_line(p-across,tip,Color(RUBY,.57*alpha),.86,true)
    var blast=exp(-19.*t)
    if blast>.012:
        draw_arc(Vector2.ZERO,39.+460.*(1.-exp(-10.*t)),0.,TAU,92,Color(HEAT,blast*.73),.5+5.*blast,true)
