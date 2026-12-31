extends Node2D
var sec=0.
var key={}
func tick(t,values):
    sec=t;key=values
    queue_redraw()
func h(i):
    return fposmod(sin(i*335.33+1.6)*510.734,1.)
func sparkle(p,r,a):
    var gold=Color(1.,.72,.1,a)
    var light=Color(1.,.993,.85,a)
    draw_circle(p,r*.72,Color(1,.62,.086,a*.17),true,-1,true)
    draw_colored_polygon(PackedVector2Array([p-Vector2(0,r*1.6),p+Vector2(r*.17,-r*.15),p+Vector2(r,0),p+Vector2(r*.17,r*.15),p+Vector2(0,r*1.6),p+Vector2(-r*.17,r*.15),p-Vector2(r,0),p-Vector2(r*.17,r*.15)]),light)
    draw_circle(p,r*.25,light,true,-1,true)
func _draw():
    if key.is_empty():return
    var u=key.phase
    for i in 82:
        var age=fposmod(sec*(3.+i%3)/12.+h(i+12),1.)
        var p=Vector2(768.+(-1. if i%2 else 1.)*(203.+h(i+70)*605.+63.*age),80.+h(i+90)*970.-age*196.+31.*sin(u*4.+i))
        var life=sin(age*PI)
        var r=1.7+h(i+3)*1.6
        if i%4==0:sparkle(p,r*(1.+h(i+27)*2.7),life*life*.94)
        else:draw_circle(p,r,Color(1.,.85,.29,life*.73),true,-1,true)
    var c=Vector2(786.+2.8*sin(u*2.),113.+5.*sin(4.*u-1.)-4.*key.breath)
    for i in 20:
        draw_circle(c,71.+i*4.9,Color(1.,.67,.04,.019*(1.-i*.049)),true,-1,true)
    for i in range(10):
        var p=c+Vector2.from_angle(i*TAU/10.+u)*Vector2(66.+3.*sin(u*4.),66.)
        sparkle(p,2.+3.4*pow(max(0.,cos(u*5.+i)),3.),.76)
    sparkle(c,9.+key.power*17.,.98)
    var chest=Vector2(680.,458.)+Vector2(9.,-89.).rotated(-.013*key.breath+.007*sin(2.*u))+key.shoulder
    sparkle(chest,4.+key.power*12.,.82)
