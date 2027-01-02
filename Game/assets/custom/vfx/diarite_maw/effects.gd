extends Node2D
# All samples are indexed by event and frame time. No gameplay or random state.
var level=0
var arena
var glow
const GOLD=Color("ffb420")
const PALE=Color("fff6af")
const HEAT=Color("ff640c")
const DARK=Color("16142a")
const WHITE=Color("fffeda")
func rnd(i:float):
    return fposmod(sin(i*1254.525+45.742)*32591.56,1.)
func dim(x):
    return clampf(x,0.,1.)
func halo(p,w,h,c,alpha):
    if alpha<=.001:return
    var e=Vector2(w,h)
    draw_texture_rect(glow,Rect2(p-e*.5,e),false,Color(c,dim(alpha)))
func tri(a,b,c,ink):
    draw_colored_polygon(PackedVector2Array([a,b,c]),ink)
func star(p,r,k):
    halo(p,r*4,r*4,GOLD,k*.45)
    for i in 4:
        var a=Vector2.from_angle(PI*i*.5+.16)*r*(.8 if i%2==0 else 1.33)
        var v=a.orthogonal()*.11
        tri(p-v,p+a,p+v,Color(PALE,dim(k)))
    halo(p,r,r,WHITE,k)

func rock(p,w,h,ang,k,lit):
    var axis=Vector2.from_angle(ang)*h
    var side=Vector2.from_angle(ang).orthogonal()*w
    var a=p+axis
    var b=p+axis*.16+side
    var c=p-axis*.64+side*.56
    var d=p-axis*.74-side*.37
    var e=p+axis*.26-side*.81
    var f=p+axis*.17-side*.24
    var L=Color("ffd771") if lit else Color("9a7660")
    var M=Color("dc6a15") if lit else Color("584956")
    var N=Color("81321a") if lit else Color("272436")
    var S=Color("fffad4") if lit else Color("eeba7d")
    draw_colored_polygon(PackedVector2Array([a,b,c,d,e]),Color(N,k))
    tri(a,b,f,Color(L,k))
    tri(a,f,e,Color(S,k))
    tri(b,c,f,Color(M,k))
    tri(c,d,f,Color(M.lerp(N,.5),k))
    if w>5.:
        draw_polyline(PackedVector2Array([a,b,c,d,e,a]),Color(DARK,k*.91),1.5,true)
        draw_line(f,a,Color(S,k),1.1,true)

func ribs(center,t,r,weight):
    if t<0. or t>1.16:return
    var spread=1.-pow(1.-dim(t/.31),3.)
    var amount=weight*(1.-smoothstep(.24,1.14,t))
    if level==1:
        halo(center,790.*spread,192.,HEAT,.78*amount)
        halo(center,664.*spread,38.,GOLD,.98*amount)
    for j in 17:
        var v=Vector2.from_angle(TAU*j/17.+.04)
        v.y*=.19
        var here=center+v*34.
        for i in 6:
            var u=(i+1.)/6.
            var aim=v*r*spread*u*(.74+.46*rnd(901+j))
            aim+=Vector2(rnd(j*81.+i)-.5,.37*(rnd(j*54.+i)-.5))*70.*spread
            var point=center+aim
            var width=(1.-u*.87)*amount
            if level==1 and width>.018:
                draw_line(here,point,Color(HEAT,width*.57),15.*width,true)
                draw_line(here,point,Color(GOLD,amount),5.*width,true)
                draw_line(here,point,Color(PALE,amount),1.6*width,true)
            here=point

func stones(center,t,k,seed):
    if t<0. or t>1.8:return
    for i in 78:
        var j=seed+i
        var u=t-rnd(j*3.71)*.14
        if u<0.:continue
        var d=1. if i%2 else -1.
        var speed=224.+rnd(j+192.)*535.
        var rise=278.+rnd(j+43.)*777.
        var y=-rise*u+1100.*u*u
        var air=rise/1100.
        var x=d*(speed*u+35.+rnd(j-12.)*73.)
        var hr=center+Vector2(x,0.)
        var lift=1.
        if u>air:
            var age=u-air
            x=d*(speed*air+35.+rnd(j-12.)*73.+speed*.5*age)
            y=-.30*rise*age+1100.*age*age
            lift=1.-smoothstep(0.,.3*air,age)
            if lift<.01:continue
            hr=center+Vector2(x,0.)
        var end=hr+Vector2(0.,minf(y,0.))*k
        var w=(1.9+10.8*pow(rnd(j*1.13),2.))*k
        if i%13==0:w*=1.6
        var spin=j*42.+d*u*(3.8+rnd(j)*12.)
        halo(hr,3.8*w,1.2*w,Color("170f23"),.53*lift*(1.-dim(-y/236.)))
        rock(end,w,w*(1.12+rnd(j+1)*1.14),spin,lift,i%4==0)

func mist(at,t,scale_fx,opacity):
    if t<0. or t>1.55:return
    for j in 27:
        var u=t-rnd(j+1.)*.22
        if u<0.:continue
        var x=(1. if j%2 else -1.)*(24.+rnd(j+55.)*120.+(1.-exp(-u*3.5))*rnd(j+22.)*378.)
        var y=-24.-u*(60.+rnd(164.+j)*90.)
        var p=at+Vector2(x,y)*scale_fx
        var size=(72.+rnd(j*4.)*166.+u*265.)*scale_fx
        var k=opacity*(1.-smoothstep(.13,1.11,u))*smoothstep(0.,.115,u)
        var tone=Color("473a3e").lerp(Color("de9861"),(.25+.75*rnd(76.+j))*(1.-dim(u*1.6)))
        halo(p,size*1.32,size,tone,k*.52)
func pressure(p,t,r,scale_y):
    if t<0. or t>.47:return
    var radius=r*(1.-pow(1.-dim(t/.47),2.3))
    var k=(1.-smoothstep(.04,.44,t))
    if radius<1.:return
    for j in 9:
        var line=PackedVector2Array()
        for i in 16:
            var a=TAU*(j+float(i)/18.)/9.
            line.append(p+Vector2(cos(a),sin(a)*scale_y)*radius)
        draw_polyline(line,Color(HEAT,k*.34),18.*k+.1,true)
        draw_polyline(line,Color(GOLD,k*.85),3.7*k+.1,true)
        draw_polyline(line,Color(WHITE,k),1.6*k+.1,true)
func flash_blast(p,t,wide,up):
    if t<0. or t>.52:return
    var power=exp(-t*8.)
    halo(p,880*wide,570*wide,HEAT,power)
    halo(p,770*wide,102*wide,PALE,power*1.3)
    halo(p,230*wide,350*wide,WHITE,power*1.68)
    for j in 44:
        var a=TAU*rnd(j+323.)
        var d=Vector2.from_angle(a)
        if up:d.y=-absf(d.y)
        var speed=(230.+470.*rnd(j*5.))*wide
        var u=t-.054*rnd(j+490.)
        if u<=0.:continue
        var length=speed*(1.-pow(1.-dim(u/.46),2.))*.76
        var h=p+length*d
        var w=(3.+11.*rnd(j+114.))*exp(-u*6.)*wide
        var k=1.-smoothstep(.04,.44,u)
        var root=h-d*minf(264.*power*wide,length)
        var cross=d.orthogonal()*w
        tri(h,root+cross,root-cross,Color(GOLD,.72*k))
        tri(h,root+cross*.36,root-cross*.36,Color(PALE,.83*k))
        if j%4==0:star(h,9.,k)
func embers(p,t,speed,seed,spread=1.):
    if t<=0. or t>1.64:return
    for i in 98:
        var j=i+seed
        var u=t-rnd(j*.17)*.09
        if u<0.:continue
        var d=Vector2.from_angle(-PI*rnd(j))
        var life=.34+rnd(j+53.)*.96
        var k=1.-smoothstep(.22,life,u)
        if k<.002:continue
        var v=d*(.26+.89*rnd(j*13.))*speed
        var from=p+Vector2((rnd(j*2.7)-.5)*245.*spread,0)
        var g=586.+rnd(j+6.)*540.
        var at=from+v*u+Vector2(0,g*.5*u*u)
        if at.y>p.y+45.:continue
        var streak=(v+Vector2(0,g*u))*(.012+rand_length(j)*.032)
        draw_line(at,at-streak,Color(GOLD,k*.84),1.+rnd(j+118.)*2.,true)
        halo(at,24.,24.,HEAT,k*.69)
        if i%9==0:star(at,6.,k)
func rand_length(j):return rnd(j+31.7)
func debris(center,t,k,seed,fracture=true):
    if level==1 and fracture:ribs(center,t,545.*k,1.)
    if level==2:
        mist(center,t,k,.87)
        stones(center,t,k,seed)
    if level==3:
        pressure(center,t,531.*k,.189)
        flash_blast(center,t,k,true)
        embers(center,t,724.*k,seed)
func shear(center,t):
    if t<-.41 or t>.47:return
    var k=smoothstep(-.4,.02,t)*(1.-smoothstep(0.,.39,t))
    halo(center,772,484,HEAT,k*.54)
    halo(center,1560,26,PALE,k*.68)
    for j in 23:
        var d=Vector2.from_angle(TAU*rnd(j*7.))
        var len=(.5+rnd(54.+j))*(124.+226.*dim(t*3.3+.64))*k
        var r=d.orthogonal()*k*(4.+rnd(j)*12.)
        if k>.01:tri(center-r,center+r,center+d*len,Color(GOLD,k*.72))
        if j%2==0:star(center+d*len,9.,k)
func background():
    var den=arena.Den
    for i in 44:
        var x=(rnd(i+34.)-.5)*629.+21.*sin(arena.clock*.61+i)-54.
        var u=fposmod(rnd(i+5.)+arena.clock*(.056+.04*rnd(85.+i)),1.)
        var p=den+Vector2(x,15.-535.*u)
        var k=sin(u*PI)*(.39+.61*rnd(4.+i*5.))
        halo(p,11.,11.,GOLD,k)
        if i%3==0:star(p,3.,k)
    if not arena.actor.visible or arena.upright:return
    halo(arena.center,972.,828.,GOLD,.14+.067*arena.breath)
    halo(arena.crest,490.,448.,GOLD,.21+.16*arena.breath)

func _draw():
    if not is_instance_valid(arena) or arena.clip=="die":return
    if level==0:
        background()
        return
    if level==5:
        if arena.dimming>.005:draw_rect(Rect2(-3500,-2000,6000,4000),Color(.026,.028,.082,arena.dimming))
        return
    if level==4:
        if arena.impulse>.005:draw_rect(Rect2(-3500,-2000,6000,4000),Color(1.,.88,.56,arena.impulse))
        return
    if level==3:
        for glint in arena.glints:
            halo(glint[1],104,68,PALE,(1.-(arena.clock-glint[0])/.12)*.72)
    var t=arena.age
    var feet=arena.feet
    var den=arena.Den
    var hit=arena.since("contact")
    match arena.clip:
        "shards":
            if level==3:
                halo(arena.source,292.,191.,HEAT,.28*arena.charge)
                halo(arena.source,143.,57.,GOLD,.31*arena.charge)
        "burrow":
            if not is_instance_valid(arena.receiver):return
            if level==1:
                var tremor=smoothstep(.34,.61,t)*(1.-smoothstep(1.19,1.47,t))
                var p=den.lerp(feet,smoothstep(.37,1.05,t))
                halo(p,505.,67.,GOLD,tremor*.77)
                halo(p,583.,199.,HEAT,tremor*.53)
                ribs(feet,t-.70,385.,.8)
            debris(den,arena.since("dive")-.07,.64,51.)
            debris(feet,arena.since("rise")-.22,1.,92.)
            debris(den,arena.since("return"),.49,204.,false)
            if level==3 and hit>=0.:
                flash_blast(arena.contact,hit,.84,false)
                pressure(arena.contact,hit,378.,.89)
                halo(arena.contact,1420.,296.,GOLD,.62*exp(-hit*12.))
        "special":
            if not is_instance_valid(arena.receiver):return
            if level==1:ribs(feet,t-.43,417.,.66)
            debris(feet,hit,.86,140.)
        "ability":
            if level==3:shear(arena.crest,arena.since("release")-.19)

