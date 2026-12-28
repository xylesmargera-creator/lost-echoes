extends Node2D
# One local seed for reproducible paths. No gameplay state.
const SUN=Color("ffaf32")
const AQUA=Color("28ecff")
const PEARL=Color("fff0b8")
const LILAC=Color("df98ff")
const IRIS=Color("994cff")
const WHITE=Color("fffff1")
var dot:Texture2D
var glow:Texture2D
var t:=0.
const MID=Vector2(960,382)
var target:=Vector2(1680,99)
var meeting:=false
var intro:=false
var spec:Dictionary
var accent:Color
var side:=174.
var front:=false
var tone:Color
var id:int
var a:float
var h:float
var b:float
var r:float
var item:Vector2
var spin:float
var size_px:float
var pale:Color
var randset:Array[Vector4]=[]

func _ready():
    var add:=CanvasItemMaterial.new()
    add.blend_mode=CanvasItemMaterial.BLEND_MODE_ADD
    material=add
    var rng:=RandomNumberGenerator.new()
    rng.seed=482041+id*715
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


func setup(time:float,lift:float,hit:float,collect:float,rise:float,point:Vector2,turn:float,scale_px:float):
    t=time
    a=lift
    h=hit
    b=collect
    r=rise
    item=point
    spin=turn
    size_px=scale_px
    pale=tone.lerp(WHITE,.61)
    queue_redraw()

func strip(points:PackedVector2Array,thick:float,clr:Color,k:float):
    if k<.009:return
    for i in range(1,points.size()):
        var f:=float(i)/(points.size()-1.)
        var p:=points[i]
        var q:=points[i-1]
        var width_px:=thick*f*(2.3-1.26*f)
        if p.distance_squared_to(q)>.003:
            draw_line(q,p,Color(clr,k*f),maxf(.55,width_px),true)
            draw_line(q,p,Color(WHITE,.84*k*f),maxf(.61,thick*.19*f),true)

func chest():
    var lip:=Vector2(960,540.+130.*smoothstep(1.09,1.79,t)+208.)
    if meeting:
        return
    if id==0:
        var glint:=bell((t-.815)*11.)
        star(Vector2(960,785),74.*glint,SUN,glint,.3*t)
        flat(glow,Vector2(960,734),937,65,PEARL,glint*.59)
    if t<1.09:return
    var lit:=smoothstep(-.25,.04,a)*(1.-smoothstep(-.01,.31,b))
    var fire:=bell((a-.08)*6.)
    if lit>.001:
        flat(glow,lip-Vector2(0,51),760,222,tone,(.49+fire)*lit)
        flat(glow,lip-Vector2(0,31),805,22,pale,(.60+fire)*lit)
    for i in 117:
        var v:=randset[i]
        var dt:=a+.16-v.w*.44
        var ttl:=.55+v.x*.48
        if dt<0. or dt>ttl:continue
        var x:=(v.y-.5)*586.
        var speed:=330.+v.x*510.
        var vel:=Vector2(x*(.24+v.z*.74),-speed+510.*dt)
        var at:=lip+Vector2(x,-31.)+Vector2(vel.x,-speed+255.*dt)*dt
        var bright:=smoothstep(0.,.062,dt)*(1.-smoothstep(.29,ttl,dt))
        mark(at,vel.angle(),(14.+90.*v.z*fire)*bright,4.+v.z*8.,pale if i%4==0 else tone,bright)
        if i%11==0:star(at,20.*bright,pale,bright,.7*dt)
    if id==0:coins(lip)
    if id==0:lit*=smoothstep(.0,.46,a)
    for i in 66:
        var v:=randset[127+i]
        var u:=fposmod(t*(.24+.32*v.x)+v.z,1.)
        var at:=lip+Vector2((v.y-.5)*641.+sin(3.*t+TAU*v.z)*18.,-30.-u*(355.+336.*v.w))
        var life:=sin(PI*u)*lit
        mark(at,-1.55,9.+v.x*14.,6.+v.x*5.,pale if i%3==0 else tone,life)
        if i%9==0:star(at,14.*life,WHITE,life)

func coins(lip:Vector2):
    # The coins flip about their local Y axis. Project thickness separately from the face.
    for i in 27:
        var v:=randset[290+i]
        var dt:=a-.28*v.x+.03
        var x:=(1. if i%2==0 else -1.)*(97.+174.*v.y)
        var at:=lip+Vector2(x*(1.+dt*(.43+.75*v.w)), -46.-(790.+525.*v.z)*dt+941.*dt*dt)
        if dt<0. or at.y>866.:continue
        var alpha:=smoothstep(0.,.095,dt)*(1.-smoothstep(.73,1.20,dt))
        var diam:=8.+10.*v.y
        var rot:=dt*(9.+v.x*8.)+v.y*PI
        var face:=absf(cos(rot))
        haze(at,diam*6.,SUN,alpha*.50)
        draw_set_transform(at,dt*2.+v.x,Vector2(face*.89+.11,1.))
        draw_circle(Vector2.ZERO,diam,Color(SUN,alpha),true,-1.,true)
        draw_arc(Vector2.ZERO,diam,0,TAU,24,Color(PEARL,alpha),2.,true)
        draw_arc(Vector2.ZERO,.73*diam,.5,4.9,19,Color(PEARL,alpha*.83),1.2,true)
        draw_set_transform(Vector2.ZERO)
        star(at,diam*1.6*pow(face,8.),PEARL,alpha*pow(face,8.),-.36)

func orbit():
    var settle:=smoothstep(-.24,.15,h)
    var gone:=1.-smoothstep(.0,.25,b)
    var life:=settle*gone
    if life>.01:
        var wide:float=maxf(spec.diameter*.5+22.,172.)
        var center:=MID+Vector2(0,5.*sin(3.1*h))
        haze(center,840.,tone,.56*life)
        for j in 2:
            var radius:=wide+9.*j+9.*sin(h*2.7+j*.28)-69.*(1.-settle)+59.*(1.-gone)
            var cuts:=3 if spec.tier=="Epic" else 2
            for m in cuts:
                var theta:=TAU*m/cuts+(.68 if j==0 else -.73)*h-.8+j*1.7
                var len_arc:=TAU/cuts*(.87 if j==0 else .60)
                var arc:=PackedVector2Array()
                for n in 51:
                    arc.append(center+Vector2.from_angle(theta+n*len_arc/50.)*radius)
                strip(arc,2.4 if j==0 else 1.4,tone,.59*life)
                star(arc[-1],11.+sin(h*7.+m)*4.,pale,life,theta*.3)
        for sign_x in [-1,1]:
            var origin:=Vector2(960+sign_x*(side),104. if id==0 else 162.)
            var end:=origin+Vector2(sign_x*147.*settle,0)
            draw_line(origin,end,Color(tone,life*.6),1.4,true)
            star(origin,8.,pale,.8*life)
            star(end,5.,pale,.9*life)
    for i in 132:
        var v:=randset[191+i]
        var dt:=h+.085-v.z*.175
        var life_sec:=.36+v.w*.54
        if dt<=.0 or dt>life_sec:continue
        var ang:=v.x*TAU
        var pos:=MID+Vector2.from_angle(ang)*Vector2(1.23,.86)*(92.+(157.+v.y*320.)*cubic_out(dt/life_sec))
        var strength:=smoothstep(.0,.05,dt)*(1.-smoothstep(.06,life_sec,dt))
        if pos.y<254.:
            strength*=lerpf(.015,1.,smoothstep(196.,254.,pos.y)+smoothstep(197.,287.,absf(pos.x-960.))*(1.-smoothstep(196.,254.,pos.y)))
        mark(pos,ang,(11.+v.y*130.)*strength,4.+v.w*8.,tone if i%3==2 else pale,strength*.98)
        if i%6==0:star(pos,(8.+v.z*16.)*strength,pale,strength,ang)
    for i in 45:
        var v:=randset[i+339]
        var pos:=MID+Vector2.from_angle(v.y*TAU+.16*t)*Vector2(1.27,.91)*(165.+132.*v.x)
        var shine:=life*bell(sin(t*3.1+v.w*TAU)*3.2)
        if pos.y<235. and absf(pos.x-960.)<252.:shine*=smoothstep(174.,235.,pos.y)
        star(pos,shine*(16.*v.z+6.),pale,shine,.12)
    if spec.tier=="Epic" and h>.0 and b<.15 and spec.motif!="corrupted":
        # Three crescent wakes chase each other around the weapon.
        for j in 3:
            var w:=h-.38-.16*j
            if w<=-.07:continue
            var blaze:=smoothstep(-.07,.06,w)*(1.-smoothstep(.09,.86,w))*gone
            var arc:=PackedVector2Array()
            for n in 38:
                var f:=n/37.
                var angle:=-.5*PI+TAU*j/3.+2.13*(cubic_out(w/.75)-1.+f)
                arc.append(item+Vector2.from_angle(angle)*(206.-43.*f+28.*sin(PI*f)))
            strip(arc,16.*blaze,tone,blaze*.91)
            star(arc[-1],31.*blaze,pale,.82*blaze)
    var hit:=maxf(0.,h+.03)
    var wave:=cubic_out(hit/.54)
    if hit>0 and wave<1.:
        var glow_pos:=MID-Vector2(0,10)
        draw_arc(glow_pos,106.+238.*wave,0,TAU,108,Color(pale,.83*(1.-wave)),6.*(1.-wave)+.5,true)
        flat(glow,glow_pos,1394,57,pale,(1.-wave)*.93)
        flat(glow,glow_pos,1011,273,tone,(1.-wave)*.83)

func swirl():
    if a<0. or h>.74:return
    var fade:=smoothstep(.0,.18,a)*(1.-smoothstep(-.065,.51,h))
    for j in (3 if spec.tier=="Epic" else 2):
        var pts:=PackedVector2Array()
        var angle:=j*TAU/(3. if spec.tier=="Epic" else 2.)-PI*.5
        var end:=angle+spin+(.34 if spec.tier=="Epic" else 0.)
        var trail:=4.3*(1.-smoothstep(-.08,.70,h))
        for n in 42:
            var f:=n/41.
            var p:=end-(1.-f)*trail
            var radius:=(211.+55.*(1.-f))*(.44+.56*r)
            var axis:=(.36+.64*r)
            pts.append(item+Vector2(cos(p),sin(p)*axis)*radius+Vector2(0,(1.-r)*(1.-f)*278.))
        strip(pts,12.*fade,tone,fade)
        star(pts[-1],45.*fade,pale,fade,end)
        haze(pts[-1],120.,tone,fade)

func light_item():
    if a<.0 or b>.21:return
    for j in mini(spec.spots.size(),3 if spec.tier=="Epic" or spec.kind=="Gem" else 2):
        var spot:Array=spec.spots[j]
        var pos:Vector2=item+Vector2(spot[0],spot[1]).rotated(spin)*size_px
        var power:=bell((h-.39-j*.18)*10.)
        star(pos,(45. if j==0 else 28.)*power,accent.lerp(WHITE,.52),power,(h-.44)*.92)
        flat(glow,pos,214.,11.,pale,power*.76)
    if spec.key=="blacksteel_visor":
        var flash:=bell((h-.43)*6.8)
        var edge:=item+Vector2(-.237,-.051)*size_px
        mark(edge+Vector2(68,-14),-.225,192.,8.,accent,flash*.96)
        mark(edge+Vector2(-14,-4),.255,47.,7.,accent,flash*.94)
        flat(glow,edge,510.,7.,accent,flash*.89)
    var charge:=bell((b-.04)*16.)
    haze(item,size_px*2.,pale,.70*charge)
    var tip:=Vector2(960,700 if spec.equip else 640)
    flat(glow,tip,421.,88.,tone,.48*bell(b*19.))

func route(progress:float)->Vector2:
    var s:=smoothstep(.0,.58,progress)
    return MID.lerp(target,s)-Vector2(44.,92.)*(4.*s*(1.-s))

func receipt():
    if b<0.:return
    if id==0:
        for i in 37:
            var v:=randset[i]
            var k:=clampf((b-.10*v.x)/.50,.0,1.)
            var p:=MID+Vector2.from_angle(TAU*v.y)*(73.+v.z*161.)*sin(k*PI)+Vector2(0,-486.*k*k)
            star(p,(9.+v.w*25.)*sin(PI*k),PEARL,sin(PI*k))
        return
    if b<.83 and not front:
        for j in 3:
            var pts:=PackedVector2Array()
            for n in 34:
                var f:=n/33.
                var dt:=b-(1.-f)*(.18+.053*j)
                var mid:=route(dt)
                var s:=smoothstep(.0,.58,dt)
                var offset:=Vector2(.44,1.)*float(j-1)*sin(PI*s)*54.
                pts.append(mid+offset)
            strip(pts,16. if j==1 else 4.,tone,smoothstep(.03,.18,b)*(1.-smoothstep(.57,.74,b)))
        for j in 81:
            var v:=randset[400+j]
            var dt:=b-.50*v.x-.065
            if dt<0. or dt>.25:continue
            var p:=route(b-dt)+Vector2.from_angle(TAU*v.y)*dt*409.
            star(p,(4.+v.z*15.)*(1.-dt*4.),pale,1.-dt*4.,.13)
    if not front:return
    var impact:=bell((b-.577)*16.)
    flat(glow,target,440.,152.,tone,.88*impact)
    flat(glow,target,543.,14.,pale,.93*impact)
    star(target,64.*impact,pale,impact)
    for j in 24:
        var dt:=b-.53
        if dt<0. or dt>.46:continue
        var v:=randset[j+450]
        var p:=target+Vector2.from_angle(TAU*v.z)*Vector2(1.66,.86)*cubic_out(dt/.44)*(61.+v.x*64.)
        star(p,(7.+v.w*12.)*sin(PI*dt/.46),pale,1.-dt/.46)

# A secondary gesture reflects the artwork while the primary glow keeps its rarity.
func signature(style:String,ink:Color):
    var fade:=smoothstep(-.16,.22,h)*(1.-smoothstep(-.06,.20,b))
    if fade<.008:return
    var clock:=h+.17
    if style=="gift":
        # Two arcs draw a small heart around the parcel.
        for j in [-1,1]:
            var line:=PackedVector2Array()
            var finish:=smoothstep(-.06,.76,h)
            for i in 55:
                var p:=PI*(1.-finish*i/54.)
                var q:=Vector2(j*16.*pow(sin(p),3.),-13.*cos(p)+5.*cos(2.*p)+2.*cos(3.*p)+cos(4.*p))
                line.append(item+Vector2(13.7,11.8)*q-Vector2(0,24))
            strip(line,7.,ink,fade)
            star(line[-1],26.,pale,fade)
    if style=="sun" or style=="origin" or style=="scroll" or spec.kind=="Gem":
        var count_fx:=16 if style=="sun" else 8
        var axis:=clock*.37
        if style=="origin":axis=0.
        for j in count_fx:
            var u:=Vector2.from_angle(j*TAU/count_fx+axis)
            var gain:=.5+.47*sin(4.7*h-j*1.57)
            var origin:=item+u*177.
            var length_px:=(161. if j%2==0 else 83.)*(.60+.38*gain)
            if style=="sun":length_px*=1.35
            mark(origin,u.angle(),length_px,7.+gain*7.,ink,fade*(.32+.52*gain))
            star(origin,7.+gain*15.,pale,fade)
        if style=="origin" or spec.kind=="Gem" or style=="scroll":
            for j in 2:
                draw_arc(item,170.-j*9.,axis+j*.18,TAU+axis+j*.18,4,Color(ink,.55*fade),1.9,true)
    if style=="fracture" or style=="fractured" or style=="corrupted":
        for j in 8:
            var v:=randset[315+j]
            var angle:=j*PI/4.+.39
            var k:=smoothstep(-.06,.28+v.w*.13,h)
            var pulse:=.44+.50*bell((h-.43-.055*j)*6.)
            var u:=Vector2.from_angle(angle)
            var last:=item+u*112.
            for i in 7:
                var rnd:=randset[322+j*7+i]
                var xy:=item+u*(112.+k*(i+1)*(14.+10.*v.y))+u.orthogonal()*(rnd.z-.5)*53.*k
                xy.y=maxf(208.,xy.y)
                draw_line(last,xy,Color(ink,pulse*fade),4.6-.58*i,true)
                if i%2==1:mark(xy,angle+.6,31.,6.,ink,pulse*fade)
                last=xy
            star(last,16.*pulse,pale,fade)
    if style=="Wind" or style=="unravel" or style=="Soul Crystal" or style=="abyss" or style=="corrupted" or style=="Water":
        for j in 3:
            var curve:=PackedVector2Array()
            var speed:float=4.8 if style=="Wind" else 3.27
            for i in 46:
                var f:=i/45.
                var angle:=j*TAU/3.+speed*clock+f*2.83
                var q:=Vector2.from_angle(angle)
                var rr:=193.+23.*sin(f*3.1+2.*clock)
                if style=="abyss" or style=="corrupted":rr=(335.-180.*f)
                if style=="unravel":rr=132.+116.*f
                q*=rr
                if style=="Wind" or style=="Water":
                    q*=Vector2(1.47,.62)
                    q=q.rotated(-.47 if style=="Wind" else .19)
                    q.y+=(j-1)*39.
                if style=="Soul Crystal":q*=Vector2(1.13,.91)
                if q.y<0.:q.y=maxf(q.y,-181.+minf(.41*absf(q.x),75.))
                curve.append(item+q)
            strip(curve,9.-2*j,ink,.91*fade)
            haze(curve[-1],92.,ink,fade*.84)
            star(curve[-1],26.,ink.lerp(WHITE,.46),fade)
    if style=="Fire" or style=="Water" or style=="Soul Crystal":
        for j in 34:
            var v:=randset[310+j]
            var age:=fposmod(v.y+clock*(.43+.64*v.z),1.)
            var life:=fade*sin(age*PI)
            var p:=item+Vector2((-1. if j%2 else 1.)*(97.+v.x*153.+11.*sin(7.*age+v.y*TAU)),204.-age*364.)
            if style=="Fire":
                mark(p,-1.34+.42*sin(clock*5.+v.z*TAU),19.+50.*v.w,11.+13.*v.w,ink,life)
                haze(p,77.,ink,.34*life)
            elif style=="Water":
                draw_arc(p,3.+v.w*9.,0.,TAU,18,Color(ink,.66*life),1.44,true)
                haze(p+Vector2(-3,-3),25.,pale,life)
            else:
                mark(p,PI*.5,19.+24.*v.z,14.,ink,life)
                star(p,12.,pale,life)
    if spec.kind=="Weapon" and spec.motif==style:
        var wave:=bell((h-.42)*7.)
        mark(item,-.65,851.,12.,ink,wave*.91)
        mark(item,.75,632.,6.,pale,wave*.74)
    if spec.kind in ["Boots","Gloves"] and spec.motif==style:
        for j in 2:
            var age:=h-.17-.145*j
            if age<0. or age>.64:continue
            var center:=item+Vector2(122.*(2*j-1),89.)
            var v:=cubic_out(age/.64)
            draw_arc(center,126.*v+11.,0,TAU,48,Color(pale,fade*(1.-v)),5.-4.*v,true)

func _draw():
    if intro:
        chest()
        return
    if front:
        light_item()
    else:
        chest()
        orbit()
        swirl()
        signature(spec.motif,accent)
        if spec.fractured and spec.motif!="fractured":signature("fractured",Color("ffc764"))
        if spec.corrupted and spec.motif!="corrupted":signature("corrupted",Color("ff3660"))
    receipt()
