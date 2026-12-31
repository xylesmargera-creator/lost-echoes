extends Node2D
# Every mark sits behind the unchanged character sprite. One-height headroom
# falloff is shared with the screen shader. No overhead projectile shapes.
var sec:float
var stack:int
var dt:float
var power:float
var impact:float
var release:float
func set_time(t,i,d,_r,h,w,_c,f,_next):
    sec=t
    stack=i
    dt=d
    power=w
    impact=h
    release=f
    queue_redraw()
func h(j:float):
    return fposmod(sin(53.22*j+32.76)*1452.98,1.)
func _draw():
    var load_amt=power+.7*impact
    if load_amt<.001 and release<.01:return
    var u=stack/4.0
    var age=clampf(dt,0.,.66)
    for s in [-1,1]:
        # Atmospheric shock spreading low and parallel to the arena floor.
        for j in 17:
            var r=h(j+s*147)
            var k=clampf((age-r*.075)/(.27+.27*h(j+81)),0.,1.)
            var f=sin(PI*k)*(1-k)
            if f<.01:continue
            var y=lerpf(-2.,(h(j+s*6)-.47)*32.,k)
            var x=s*(25.+(90.+230.*r)*(1-pow(1-k,2.1)))
            var from=Vector2(x*.55,y*.54)
            var to=Vector2(x,y)
            var tint=Color(1.,.016,.082,.39*f)
            draw_line(from,to,tint,3.8,true)
            draw_line(from,to,Color(1.,.28,.19,.64*f),.76,true)
        # Sparse compression seams on the floor, near the two feet.
        for j in 3:
            var pts=PackedVector2Array()
            var a=s*(55.+j*23)
            var seed=floor(sec*13.)+j*31.7
            var vis=(.58*impact+.31*power)*h(seed+j)
            if vis<.04:continue
            for k in 8:
                var q=k/7.
                pts.append(Vector2(a+s*q*(78.+42.*u),-2.-(h(seed+k)-.48)*7.-j*2))
            draw_polyline(pts,Color(1.,.015,.031,vis*.31),4.,true)
            draw_polyline(pts,Color(1.,.098,.089,vis),1.25,true)
