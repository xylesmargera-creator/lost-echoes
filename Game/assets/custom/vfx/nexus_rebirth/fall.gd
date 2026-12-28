extends Node2D
var dot:Texture2D
var glow:Texture2D
var layer:int
var t:float
var impact:float
var pull:float
var seal:float
var center:Vector2
var scale_f:float
var grip:float
const WHITE=Color("fdf8ff")
const PEARL=Color("f3bbff")
const LILAC=Color("c585ff")
const VIOLET=Color("983aff")
const BLUE=Color("8372ff")
var seeds:Array[Vector4]=[]

func _ready():
    var add:=CanvasItemMaterial.new()
    add.blend_mode=CanvasItemMaterial.BLEND_MODE_ADD
    material=add
    var rng:=RandomNumberGenerator.new()
    rng.seed=187421
    for i in 740:seeds.append(Vector4(rng.randf(),rng.randf(),rng.randf(),rng.randf()))

func update_fx(now:float,bang:float,rush:float,snap:float,local:Vector2,k:float,force:float):
    t=now
    impact=bang
    pull=rush
    seal=snap
    center=local
    scale_f=k
    grip=force
    queue_redraw()
func bell(x:float)->float:return exp(-x*x)
func flat(tex:Texture2D,xy:Vector2,w:float,z:float,c:Color,v:float):
    if v<.006 or w<.04 or z<.04:return
    var box:=Vector2(w,z)
    draw_texture_rect(tex,Rect2(xy-box*.5,box),false,Color(c,v))
func haze(p:Vector2,size:float,c:Color,k:float):
    flat(glow,p,size,size,c,k)
func star(p:Vector2,size:float,c:Color,k:float,turn:float=0.):
    if size<1. or k<.015:return
    haze(p,size*3.,c,k*.58)
    draw_set_transform(p,turn)
    var u:=Vector2.ZERO
    for i in 2:
        var w:=size*(.78 if i==0 else 1.)
        var unit:=Vector2.RIGHT if i==0 else Vector2.DOWN
        var b:=unit.orthogonal()
        var points:=PackedVector2Array([-unit*w,-b*w*.106,unit*w,b*w*.106])
        draw_colored_polygon(points,Color(c,k*.67))
        flat(glow,u,w*3. if i==0 else w*.52,w*3. if i==1 else w*.52,c,k)
    flat(dot,u,size*.72,size*.72,WHITE,k)
    draw_set_transform(Vector2.ZERO)

func mark(p:Vector2,angle:float,l:float,w:float,c:Color,v:float):
    if v<.012:return
    draw_set_transform(p,angle)
    flat(glow,Vector2.ZERO,(l+w)*1.95,w*5.,c,v*.44)
    flat(dot,Vector2.ZERO,l,w,c,v)
    draw_set_transform(Vector2.ZERO)



func shaft(angle:float,span:float,dist:float,b:float):
    for j in 2:
        var w:=PackedVector2Array()
        for i in 27:
            var u:=i/26.
            var v:=seeds[(int(angle*47.)+i+73*j)%730]
            var q:=Vector2.from_angle(angle+u*span)
            w.append(q*(dist+4.*sin(18.*u+t*24.+j)+9.*(v.z-.55)))
        draw_polyline(w,Color(VIOLET,.46*b),6.,true)
        draw_polyline(w,Color(PEARL,.84*b),1.25,true)

func _draw():
    if layer<0:
        for i in 500:
            var a:=seeds[i]
            var p:=Vector2(a.x*1920.,a.y*1080.)
            var bright:=.53+.24*sin(t*(1.+a.z*2.)+42.*a.w)
            if a.w>.976:star(p,1.+a.z*3.,LILAC,bright*.65)
            else:draw_circle(p,.4+a.z,Color(BLUE,bright*.45),true,-1.,true)
        return
    if t>5.42:
        var rise:=smoothstep(7.33,7.94,t)*(1.-smoothstep(8.95,9.52,t))
        if layer==0 and rise>.001:
            for i in 45:
                var a:=seeds[i]
                var u:=fposmod(t*(.30+a.x*.26)+i*.117,1.)
                var v:=Vector2.from_angle(i*2.39996+.16*sin(t*1.7+i))*Vector2(1.,.57)
                mark(v*(26.+u*577.),v.angle(),20.+46.*a.z,4.+a.w*3.,LILAC if i%3 else PEARL,rise*sin(u*PI))
        return
    var press:=smoothstep(.48,1.35,t)*(1.-smoothstep(4.26,5.23,t))
    var surge:=bell((t-1.11)*6.)
    var seam:=bell((t-5.06)*17.)
    if layer==0:
        haze(Vector2.ZERO,829.,VIOLET,press*(.22+.32*surge+.6*impact+.27*pull))
        return
    for i in 217:
        var v:=seeds[i+75]
        var age:=fposmod(v.y+t*(.16+.2*v.z)+.49*smoothstep(2.6,4.21,t),1.)
        var radius:=(40.+(1.-age)*(270.+310.*v.x))
        var ang:=v.w*TAU-age*(.13+1.6*grip)-.48*grip*t
        var unit:=Vector2.from_angle(ang)
        var at:=unit*radius*Vector2(1.13,.77)
        var visible_f:=press*smoothstep(126.*scale_f+25.,186.*scale_f+49.,radius)*sin(PI*age)*(.35+.74*pull)
        mark(at,ang+.54*grip,(3.+v.x*7.)*(1.+4.*pull),1.+v.z*3.,LILAC if i%3 else BLUE,visible_f)
        if i%13==0:star(at,5.+v.z*5.,PEARL,visible_f)
    for k in 2:
        var start:=2.851 if k==1 else .81
        for i in 86:
            var v:=seeds[326+i+k*86]
            var dt:=t-start-v.x*.25
            var life:=.42+.5*v.y
            if dt<0. or dt>life:continue
            var alpha:=smoothstep(.0,.04,dt)*(1.-smoothstep(.16,life,dt))
            var ang:=v.z*TAU
            var dist:=155.+(1.-pow(1.-dt/life,2.4))*(54.+232.*v.w)
            var xy:=Vector2.from_angle(ang)*dist
            var color:=PEARL if i%3==0 else VIOLET
            mark(xy,ang,(9.+34.*v.w)*(1.-dt/life),2.+v.y*5.,color,alpha)
            if i%7==0:star(xy,5.+v.w*7.,color,.74*alpha,dt)
    if t>2.68 and t<3.55:
        var dt:=clampf((t-2.85)/.58,0.,1.)
        for k in 5:
            var angle:=k*TAU/5.+.41*dt
            shaft(angle,.31+.57*dt,158.+99.*dt,bell((t-2.91-.022*k)*9.))
        for k in 3:
            var va:=k*2.094-.31
            var hit:=bell((t-2.88-k*.03)*12.)
            star(Vector2.from_angle(va)*148.,45.*hit,PEARL,hit,.24)
    if t>2.93 and t<4.4:
        for i in 94:
            var v:=seeds[532+i]
            var dt:=t-3.-v.z*.96
            if dt<0. or dt>.38:continue
            var u:=dt/.38
            var ang:=v.x*TAU-1.45*u-3.*t
            var r:=(49.+v.w*199.)*(1.-u*u)
            var at:=Vector2.from_angle(ang)*Vector2(1.,.72)*r
            mark(at,ang+.89-u*.88,13.+v.y*45.,1.5+4.*v.x,LILAC,sin(PI*u)*.51)
    flat(glow,Vector2.ZERO,1450.,111.,VIOLET,.39*impact+surge*.24+seal*.69)
    flat(glow,Vector2.ZERO,1080.,14.,PEARL,.16*impact+seal*.75+seam*.92)
    haze(Vector2.ZERO,430.,VIOLET,impact*.16+seal+.45*seam)
    star(Vector2.ZERO,100.*seal+42.*seam,PEARL,seal+seam,t*.63)

