extends Node2D
# One local seed for reproducible paths. No gameplay state.
const SUN=Color("ffaf32")
const AQUA=Color("28ecff")
const PEARL=Color("fff0b8")
const LILAC=Color("df98ff")
const IRIS=Color("994cff")
const WHITE=Color("fffff1")
@export var dot:Texture2D
@export var glow:Texture2D
var t:=0.
var ascend:=false
var randset:Array[Vector4]=[]

func _ready():
    var add:=CanvasItemMaterial.new()
    add.blend_mode=CanvasItemMaterial.BLEND_MODE_ADD
    material=add
    var rng:=RandomNumberGenerator.new()
    rng.seed=882402
    for i in 550:randset.append(Vector4(rng.randf(),rng.randf(),rng.randf(),rng.randf()))

func bell(a:float)->float:return exp(-a*a)
func cubic_out(a:float)->float:return 1.-pow(1.-clampf(a,0.,1.),3.)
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

func path(d:float,s:float)->Vector2:
    var origin:=Vector2(480*s,141)
    var top:=Vector2(0,-95)
    var toe:=Vector2(0,200)
    if d<.43:
        return origin.bezier_interpolate(Vector2(422*s,-178),Vector2(116*s,84),top,smoothstep(.035,.43,d))
    if d<.88:
        var k:=(d-.43)/.45
        return top.bezier_interpolate(Vector2(205*s,-393), Vector2(391*s,-41),toe,k)
    return toe.bezier_interpolate(Vector2(-54*s,124),Vector2(5*s,29),Vector2(0,-16),smoothstep(.88,1.,d))

func bond_threads(h:float):
    for side:float in [-1.,1.]:
        var c:=SUN if side<0. else AQUA
        var delay:=.22 if side<0. else .46
        var f:=clampf((t-delay)/(1.5-delay),0.,1.)
        var lead:=smoothstep(-.105,.056,t-delay)*(1.-smoothstep(.01,.21,h))
        if lead<.002:continue
        var p:=path(f,side)
        haze(p,224,c,lead*1.17)
        star(p,28.+34.*bell((t-delay)*9.),c,lead,.13*sin(t*8.))
        for line in 4:
            var recent:=p
            for i in range(1,90):
                var q:=i/90.
                var d:=maxf(0.,f-q*.7)
                var a:=d*18.+.4*line
                var k:=q*(1.-q)*4.
                var xy:=path(d,side)+k*Vector2(cos(a),sin(a*1.44))*float(line)*7.
                var v:=lead*pow(1.-q,1.26)
                if line==0:
                    haze(xy,98.*(1.-q),c,.23*v)
                    draw_line(recent,xy,Color(c,v*.53),14.*(1.-q),true)
                    draw_line(recent,xy,Color(c.lerp(WHITE,.88),v),5.*(1.-q),true)
                else:
                    draw_line(recent,xy,Color(c,v*.89),2.6*(1.-q),true)
                recent=xy
                if d<=0.:break
        for i in 106:
            var r:=randset[i]
            var d:=f-.43*r.x
            if d<0.:continue
            var xy:=path(d,side)+Vector2.from_angle(r.y*TAU)*(13.+r.z*91.)*r.x
            var v:=(1.-r.x)*lead
            mark(xy,r.y*TAU,3.+r.w*10.,3.+r.w*6.,c.lerp(WHITE,r.z),v)

func gather(h:float):
    var pull:=smoothstep(.52,1.48,t)*(1.-smoothstep(-.04,.04,h))
    for k:float in [.27,.85]:
        var d:=t-k
        if d<0. or d>.69:continue
        var radius:=(1.-exp(-d*4.6))*347.
        var w:=pow(1.-d/.7,2.)
        draw_arc(Vector2.ZERO,radius,0.,TAU,130,Color(PEARL,w*.79),3.7*w,true)
        draw_arc(Vector2.ZERO,radius+6.,0.,TAU,130,Color(IRIS,w*.7),8.*w,true)
        star(Vector2(0,-19),67.*w,PEARL,w)
    if pull<.01:return
    for i in 205:
        var m:=randset[i]
        var f:=pow(clampf(1.-(t-.43-m.z*.42)/(1.16-m.z*.4),0.,1.),.66)
        var a:=m.x*TAU+2.42*f
        var p:=Vector2.from_angle(a)*Vector2(772,579)*(m.y+.4)*f
        var c:=PEARL if i%4==0 else LILAC
        mark(p,a+.56,6.+m.w*71.*pull,2.+m.y*7.,c,pull*m.z)
    star(Vector2.ZERO,62.*pull,WHITE,pull)

# Swept, layered remiges. The control points rotate out from the heart.
func quill(root:Vector2,tip:Vector2,curve:Vector2,width:float,c:Color,v:float,lines:int):
    if v<.008:return
    var normal:=(tip-root).normalized().orthogonal()
    var last:=root
    var top:=last
    var bot:=last
    for j in range(1,lines+1):
        var f:=float(j)/lines
        var pos:=root.lerp(tip,f)+curve*f*(1.-f)*4.
        var o:=normal*width*pow(sin(f*PI),.8)*(1.-.56*f) if j!=lines else Vector2.ZERO
        var tint:=c.lerp(PEARL,.41*f)
        var poly:=[top,pos+o,pos-o,bot]
        if j==1:poly.pop_back()
        if j==lines:poly.remove_at(1)
        draw_colored_polygon(PackedVector2Array(poly),Color(tint,v*(.27+.54*f)))
        draw_line(top,pos+o,Color(tint,v*.94),maxf(1.2,width*.113),true)
        draw_line(last,pos,Color(WHITE,v*.49),maxf(1.,width*.058),true)
        last=pos
        top=pos+o
        bot=pos-o

func wings(h:float):
    if h<.0:return
    var drift:=sin((h-.56)*2.5)*10.
    var linger:=.19+.78*exp(-maxf(0.,h-.67)*2.75)
    for i in 10:
        var q:=i/9.
        var progress:=cubic_out((h-q*.145)/.61)
        if progress<=.02:continue
        var bend:=sin(q*PI)
        var flare:=bell((h-.572-.091*q)*8.)
        var w:=(.43+.31*flare)*linger*smoothstep(.0,.32,progress)
        for side:float in [-1.,1.]:
            var a:=Vector2(side*(73.+50.*q),31.+q*53.)
            var b:=Vector2(side*(646.-279.*q+49.*sin(q*PI)-24.*(i%2)), -337.+498.*q+drift+19.*bend)
            b.x*=.18+.82*progress
            b.y+=260.*(1.-progress)
            var ctrl:=Vector2(side*(32.+12.*q),88.-82.*q)
            quill(a,b,ctrl,25.-7.*q,IRIS.lerp(PEARL,.06+.5*(1.-q)),w,22)
            haze(b,104.,LILAC,w*.86)
            if i%3==0:star(b,15.+17.*flare,PEARL,w*.9)

func scatter(h:float):
    if h<0.:return
    for i in (476 if ascend else 324):
        var m:=randset[i]
        var age:=h-(.59 if ascend and i>=298 else 0.)-m.x*m.x*.105
        var span:=.51+2.55*m.y
        if age<0. or age>span:continue
        var v:=pow(1.-age/span,1.42)
        var a:=m.z*TAU
        var u:=Vector2.from_angle(a)
        var radius:=(60.+(203.+m.w*730.)*(1.-exp(-age*3.1)))
        var p:=u*radius*Vector2(1.,.75)+Vector2(12.*sin(m.x*TAU+age*3.),34.*age*age)
        if p.y>193. and absf(p.x)<314.:continue
        var c:=SUN if p.x<0. else AQUA
        if ascend:c=IRIS if i%2 else LILAC
        if i%3==0:c=PEARL
        if i%10==0:
            star(p,(12.+m.w*20.)*v,c,v,.35*age)
        else:
            mark(p,a,6.+(11.+m.x*134.)*exp(-age*5.),2.+m.x*9.,c.lerp(WHITE,m.w),v)
    if ascend and h>.38:
        for i in 37:
            var m:=randset[i+71]
            var time:=h-.38-m.x*.92
            if time<.0:continue
            var age:=time/(1.46+2.27*m.w)
            if age>1.:continue
            var side:=1. if i%2 else -1.
            var spread:=1.-exp(-4.*time)
            var xy:=Vector2(side*(163.+spread*(120.+m.y*572.)+44.*sin(4.*time+m.x*25.)), -289.*m.z*spread+146.*age+age*age*536.)
            var c:=PEARL if i%3 else LILAC
            var length:=21.+m.w*61.
            var a:=(.7*sin(4.5*time+m.y*25.)-1.11)*side
            var d:=Vector2.from_angle(a)
            var w:=absf(sin(m.w*TAU+time*3.9))
            var v:=smoothstep(0.,.19,time)*(1.-smoothstep(.29,1.,age))*.81
            quill(xy,xy+d*length,d.orthogonal()*side*length*.17,length*(.049+w*.145),c,v,8)
            haze(xy+d*length*.5,length*1.6,c,v*.32)

func quiet(h:float):
    var age:=smoothstep(-.37,.32,h)
    if age<=.01:return
    for i in 163:
        var m:=randset[i]
        var d:=fposmod(m.w+.25*h,1.)
        var p:=Vector2((m.x-.5)*1760.+26.*sin(5.*d+11.*m.y),633.-1180.*d)
        if absf(p.x)<330. and p.y>185.:continue
        var c:=SUN if p.x<0. else AQUA
        if ascend:c=LILAC
        if i%3==0:c=PEARL
        var v:=age*sin(d*PI)*(.45+.35*sin(t*4.1+m.x*32.))
        if i%7==0:star(p,9.+11.*m.z,c,v,.2)
        else:mark(p,-1.45,7.+9.*m.z,3.+4.*m.z,c,v)
    # Framing strokes only appear after the unseal.
    var on:=.67 if ascend else .37
    var g:=smoothstep(on+.09,on+.52,h)
    if g<.01:return
    for side:float in [-1.,1.]:
        var c:=PEARL if ascend else (SUN if side<0. else AQUA)
        var anchor:=Vector2(86.*side,249)
        var len_x:=g*225.
        for j in 17:
            var p:=anchor+Vector2(len_x*side*j/17.,0.)
            draw_line(p,p+Vector2(len_x*side/17.,0),Color(c,g*(.79-j*.045)),1.6,true)
        star(anchor,9.*g,c,g)
        var spark:=bell((h-on-.45)*5.5)
        star(anchor+Vector2(len_x*side*.73,0),24.*spark,c,spark)
    if ascend:
        star(Vector2(-223.,-86.),27.,LILAC,bell((h-1.87)*4.))
    else:
        star(Vector2(-162.,-97.),30.,PEARL,bell((t-2.19)*7.))
        star(Vector2(171.,-64.),24.,AQUA,bell((t-2.42)*7.))
        star(Vector2(7.,178.),26.,WHITE,bell((t-2.815)*7.))

func _draw():
    var h:=t-(1.65 if ascend else 1.5)
    quiet(h)
    if ascend:
        if h<.05:gather(h)
        wings(h)
    elif h<.22:
        bond_threads(h)
    if h<5.04:scatter(h)
    if h>-.08:
        var v:=bell((h-.047)*9.)
        star(Vector2.ZERO,158.*v,PEARL,1.3*v)
        if ascend:
            var w:=bell((h-.59)*7.)
            flat(glow,Vector2(0,21.),1528.,54.,LILAC,.66*w)

