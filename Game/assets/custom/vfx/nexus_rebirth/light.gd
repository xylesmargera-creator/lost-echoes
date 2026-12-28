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




const ICE=Color("89ccff")
const DEEP=Color("4257fc")
const SKY=Color("80a9ff")
const AXIS=.36

func band(points:PackedVector2Array,tone:Color,width:float,k:float):
    if k<.007:return
    draw_polyline(points,Color(tone,k*.078),width*9.,true)
    draw_polyline(points,Color(tone,k*.25),width*3.,true)
    draw_polyline(points,Color(tone.lightened(.42),k),width,true)

# Branches grow from the leading points of the lightning split.
func fork(a:Vector2,b:Vector2,seed_index:int,k:float,energy:float):
    var n:=(b-a).orthogonal().normalized()
    var steps=PackedVector2Array()
    for j in 17:
        var q=j/16.
        var dice=seeds[(seed_index+j)%720]
        var off=(dice.x-.5)*53.*sin(PI*q)+sin(q*14.+t*9.)*8.*sin(PI*q)
        var at=a.lerp(b,q)+n*off
        steps.append(at)
    band(steps,SKY,energy,k)
    var end=steps[9]+(b-steps[9])*.43+n*65.
    band(PackedVector2Array([steps[9],steps[9].lerp(end,.58)-n*12.,end]),LILAC,1.35,k*.8)

func ripple(pos:Vector2,radius:float,aspect:float,slant:float,k:float,strength:float):
    if k<.005:return
    for i in 7:
        var a=seeds[132+i]
        var start=TAU*(i+.1)/7.+t*.46
        var span=TAU/7.*(.71+a.z*.27)
        var w=PackedVector2Array()
        for j in 34:
            var u=j/33.
            var theta=start+u*span
            var unit=Vector2.from_angle(theta)*Vector2(1.,aspect)
            w.append(pos+unit.rotated(slant)*radius*(1.+.04*(a.x-.5)+.011*sin(theta*7.+t*4.)))
        band(w,ICE if i%2 else LILAC,(1.6+3.*a.x)*strength,k*(.35+.64*a.y))

func pieces(u:float):
    for i in 178:
        var a:=seeds[i]
        var age=u-.12*a.y
        if age<0. or age>1.75:continue
        var q=age/(1.15+.6*a.w)
        if q>=1.:continue
        var radius=139.+(1.-pow(1.-q,3.))*(380.+a.x*930.)
        var angle=i*2.399963+.073*sin(i)+.29*q
        var unit=Vector2.from_angle(angle)
        var pos=(unit*Vector2(1.,.75)*radius).rotated(-.22)
        var alpha=smoothstep(.0,.075,age)*(1.-smoothstep(.16,1.,q))
        var color=ICE if i%3 else LILAC
        var len=(19.+115.*a.y)*pow(1.-q,3.)
        mark(pos,pos.angle()+.12*q,maxf(4.,len),2.1+4.*a.z,color,.97*alpha)
        if i%6==0:star(pos,(7.+a.x*14.)*(1.-q),WHITE,alpha,a.y+age)
        if i%7==1:
            var sz=(7.+16.*a.z)*(1.-q)
            if sz<1. or alpha<.012:continue
            var long=unit.rotated(angle+age*7.)*sz
            var short=long.orthogonal()*.33
            draw_colored_polygon(PackedVector2Array([pos+long,pos+short,pos-long*.55,pos-short]),Color(color,.74*alpha))
            draw_colored_polygon(PackedVector2Array([pos+long,pos+short,pos-long*.55]),Color(WHITE,.82*alpha))

func _draw():
    if t<-.16 or t>5.33:return
    var burst=bell((t-.948)*10.)
    var first=bell((t-.32)*12.)
    var pin=bell((t-1.205)*9.)
    var accumulation=smoothstep(-.1,.28,t)*(1.-smoothstep(.47,1.05,t))
    var wake=smoothstep(.71,1.55,t)*(1.-smoothstep(2.12,2.95,t))
    var radius=157.*scale_f
    if layer==0:
        haze(Vector2.ZERO,1110.,VIOLET,.31*pull+.28*burst+.32*impact)
        haze(center,4.7*radius,DEEP,wake*.35+impact*.31+seal*.3)
        haze(center,3.2*radius,LILAC,wake*.49+impact*.44+seal*.48)
        # Jets of light follow the outer edge of the returning sphere.
        for i in 57:
            var a=seeds[51+i]
            var ang=i*2.39996+.06*sin(t*4.6+i)
            var v=Vector2.from_angle(ang)*Vector2(1.,.83)
            var n=180.+880.*a.x
            var power=(.094*burst+.071*wake+impact*.228)*(.6+.58*a.w)
            var dir=v.rotated(.23)
            mark(dir*n*.48,dir.angle(),n,9.+33.*a.y,SKY if i%3 else LILAC,power)
        var away=clampf((t-1.978)/.9,0.,1.)
        ripple(Vector2.ZERO,86.+(1.-pow(1.-away,2.8))*1160.,.42,-.19,sin(away*PI)*.64,1.05)
        ripple(Vector2.ZERO,172.+(1.-pow(1.-away,2.3))*860.,.43,-.19,sin(away*PI)*.49,.62)
        var ending=clampf((t-3.52)/.74,0.,1.)
        ripple(center,143.+(1.-pow(1.-ending,2.7))*549.,.91,.54,sin(PI*ending)*.54,.59)
        if t>=.32 and t<=3.69:
            for i in 14:
                var a=seeds[441+i]
                var side=1. if i%2==0 else -1.
                var flip=1. if i%4>1 else -1.
                var x=.26+a.z*.46
                var at=Vector2(side*x*901.,flip*(1.-x)*146.*pull).rotated(AXIS)
                var end=at+Vector2(side*(75.+a.x*135.),flip*(61.+165.*a.y)).rotated(AXIS)
                var jolt=.87*bell((t-.42-.54*x)*9.)+.52*bell((t-1.03-a.x*.28)*14.)+.78*bell((t-1.98-a.w*.21)*11.)+.53*bell((t-3.33+a.y*.326)*10.)
                fork(at,end,55+29*i,jolt*smoothstep(x-.17,x+.12,grip),2.15+.96*a.x)
        # Pinpoint of light far behind the shield before emergence.
        var pos=Vector2(-15.,2.)
        star(pos,81.*pin,WHITE,pin,.18)
        haze(pos,275.,ICE,pin*.86)
        for i in 144:
            var a=seeds[204+i]
            var age=fposmod(a.z+(t*.43+.23*smoothstep(1.48,2.,t))*(.77+.53*a.y),1.)
            var ang=i*2.399963-.7*age+.5*t
            var dir=(Vector2.from_angle(ang)*Vector2(1.,.61)).rotated(.36)
            var at=dir*(36.+age*age*(191.+751.*a.x))
            var k=sin(age*PI)*wake
            mark(at,at.angle()-.16,6.+age*age*(15.+50.*a.w),1.9+3.*a.w,ICE if i%2 else LILAC,k)
            if i%11==0:star(at,10.+6.*a.w,ICE,k,.25)
        return
    if t<.95:
        haze(Vector2.ZERO,464.,SKY,accumulation*.39+first)
        star(Vector2.ZERO,29.*accumulation+77.*first,WHITE,accumulation+.52*first,.36)
        for i in 55:
            var a=seeds[330+i]
            var f=clampf((t+.03+a.x*.34)*1.58,0.,1.)
            var v=Vector2.from_angle(i*2.399963)
            var pt=v*(1.-f*f)*(147.+360.*a.y)
            mark(pt,v.angle(),8.+36.*a.z,2.+4.*a.w,SKY,sin(f*PI)*accumulation)
    if grip>.10:
        for i in [-1,1]:
            var edge=Vector2.from_angle(AXIS)*i*minf(855.,grip*880.)
            var power=.78*bell((t-.64)*6.8)+.53*bell((t-3.19)*7.)
            star(edge,64.*power,ICE,power,AXIS)
            haze(edge,164.,LILAC,power)
    # Two curls shed from the shield as the last of the surface clears.
    if t>1.82 and t<2.88:
        var w=smoothstep(1.82,2.29,t)
        var q=smoothstep(2.12,2.88,t)
        for k in 2:
            var points=PackedVector2Array()
            for j in 59:
                var u=j/58.
                var phase=k*PI+.17-.91*w+u*1.93-1.11*q
                var offset=Vector2.from_angle(phase)
                var extent=radius*(.996+.08*q)+u*u*(117.+q*430.)+q*120.
                points.append(center+offset*extent)
            var gain=w*(1.-q)*.68
            band(points,ICE if k==0 else LILAC,2.15*(1.-q)+.25,gain)
            for j in 12:
                var idx=3+j*5
                var at=points[idx]
                var power=gain*bell((j-10.*q)*.39)
                star(at,18.+5.*cos(t*6.+j),WHITE,power,.35)
    pieces(t-2.014)
    var arc=smoothstep(1.56,2.13,t)*(1.-smoothstep(2.28,3.07,t))+.79*seal
    if arc>.01:
        for i in 5:
            var a=seeds[30+i]
            var ang=i*TAU/5.+2.*t
            var pt=center+Vector2.from_angle(ang)*radius
            var power=arc*(.52+.39*sin(8.*t+float(i)))
            star(pt,41.*power,PEARL if i%2 else ICE,power,.19)
            haze(pt,162.,SKY,power*.71)
    var left=center+Vector2.from_angle(-2.22)*radius
    var gleam=bell((t-3.72)*5.8)
    star(left,55.*gleam,WHITE,gleam,.22)
    flat(glow,left,471.,8.,PEARL,gleam*.9)
    for i in 91:
        var a=seeds[500+i]
        var age=(t-3.07-.7*a.z)/1.35
        if age<0. or age>1.:continue
        var ang=float(i)*2.39996-.35*age
        var pt=center+Vector2.from_angle(ang)*(142.+(1.-pow(1.-age,2.))*(100.+414.*a.x))
        var power=sin(age*PI)*(.44+.51*a.y)
        if i%6==0:star(pt,7.+a.z*6.,ICE,power,age*.57)
        else:flat(dot,pt,4.+a.z*6.,4.+a.z*6.,LILAC,power)
    var hit=first+burst*.57+impact*.41+seal*.47
    var where=center if t>1.45 else Vector2.ZERO
    flat(glow,where,2310.,92.,BLUE,hit*.6)
    flat(glow,where,1702.,14.,ICE,hit*.96)
    haze(where,572.,ICE,first*.47+burst*.27+impact*.064)

