extends Node2D
const WH=Color("fff5df")
const SKY=Color("79dcff")
const RED=Color("ff6864")
const ORANGE=Color("ff8a37")
const GOLD=Color("ffca61")
const GOOD=Color("8affbe")
const LILAC=Color("c296ff")
const DARK=Color("080b19")

# All anchors are local to the current authored sprite or converted from the
# native UI canvas. No world-size or camera assumptions, no texture readbacks.
var kind=""
var target
var ally
var resting=false
var body
var t=0.
var ink
static var grad
var B=Vector2.ZERO
var M=Vector2.ZERO
var size_=Vector2.ZERO
var scale_=1.
var events=0
var move=""
var pose=""
var wind=0.
var age=99.
var landed=99.
var stopped=false
var damage=0
var n=0
var b=0
var old=0
var peak=1
var changed=99.
var grew=99.
var loss=99.
var pulse=99.
var mark=99.
var stolen=99.
var saved=0
var charged=0
var trails=[]
var quiet=false
var disposable=false

func _ready():
    ink=self
    disposable=kind in ["spores","burnt"]
    if not disposable:body=get_parent()
    if not grad:make_light()

func make_light():
    var g=Gradient.new()
    g.offsets=PackedFloat32Array([0,.075,.22,.46,.74,1])
    g.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.92),Color(1,1,1,.68),Color(1,1,1,.26),Color(1,1,1,.058),Color.TRANSPARENT])
    grad=GradientTexture2D.new()
    grad.gradient=g
    grad.width=256
    grad.height=256
    grad.fill=GradientTexture2D.FILL_RADIAL
    grad.fill_from=Vector2(.5,.5)
    grad.fill_to=Vector2(1,.5)

func state(value,extra):
    old=n
    if value>n or (value==0 and extra>b):grew=0.
    if value<n:loss=0.
    if value>n:peak=maxi(value,n)
    if extra>b:stolen=0.
    if extra<b:mark=0.
    n=value
    b=extra
    changed=0.
    events+=1

func begin(id,trigger,delay):
    pose=trigger
    move=id
    age=0.
    wind=delay
    landed=99.
    saved=n
    charged=b
    events+=1

func land(blocked,hp):
    landed=0.
    stopped=blocked
    damage=hp
    events+=1

func reflect_hit():
    pulse=0.
    events+=1

func redirect():
    pulse=0.
    events+=1

func center(item):
    var q=item.size*.5 if item is Control and not item is TextureRect else Vector2.ZERO
    return get_global_transform_with_canvas().affine_inverse()*(item.get_global_transform_with_canvas()*q)

var inscriptions=[]
func inscribe(node):
    if is_instance_valid(node):inscriptions.append([node,t+inscriptions.size()*.043])

func to_hand(origin,c):
    for rec in inscriptions:
        if not is_instance_valid(rec[0]) or not rec[0].is_visible_in_tree():continue
        var item=rec[0]
        var q=get_global_transform_with_canvas().affine_inverse()*(item.get_global_transform_with_canvas()*Vector2(64,-119))
        var v=t-rec[1]
        ribbon(origin,origin.lerp(q,.51)+Vector2(87,-196),q,v,c,6,.45,.21,14.)
        if v>.45:particles(q,v-.45,c,7,64,.28,-20,-1.7,3.8,3)

func card(node):
    if is_instance_valid(node):trails.append([center(node),t+trails.size()*.03])

func gulp(source,dest):
    trails.append([source,t+trails.size()*.12,dest])
    events+=1

func _process(delta):
    t+=delta
    age+=delta
    landed+=delta
    changed+=delta
    grew+=delta
    loss+=delta
    pulse+=delta
    mark+=delta
    stolen+=delta
    if disposable:
        if t>1.3:queue_free()
        else:queue_redraw()
        return
    if not is_instance_valid(body):return
    if inscriptions.size() and t-inscriptions[-1][1]>1.:inscriptions.clear()
    if trails.size() and t-trails[-1][1]>1.28:trails.clear()
    var off=n==0 and b==0 and minf(minf(landed,age),minf(changed,pulse))>1.55 and trails.is_empty()
    if off and quiet:return
    quiet=off
    transform=body.transform.affine_inverse()
    queue_redraw()

func pt(x,y):
    return body.transform*(body.offset+body.texture.get_size()*Vector2(x,y))

func _draw():
    if quiet or not is_instance_valid(target) or not target.is_inside_tree():return
    M=get_global_transform_with_canvas().affine_inverse()*target.get_global_transform_with_canvas().origin
    if disposable:
        penalty()
        return
    if not body or not body.texture:return
    B=body.position
    size_=body.texture.get_size()*body.scale
    scale_=clampf(size_.y/435.,.5,1.52)
    var u=landed if landed<9 else minf(-.002,age-wind)
    match kind:
        "glass_scorpion":glass()
        "glowcap_sovereign":sap()
        "first_seraph":sunlight()
        "crownroot_matriarch":nursery()
        "oathbreaker_executioner":headsman(u)
        "rootbound_warden":bastion(u)
        "crystal_gorger":gorger()
        "spore_lantern_moth":moth()
        "mnemonic_archon":book()
        "forgechain_golem":golem(u)
        "hurryhare":watch()
        "hollowhorn":antler()
        "tribute_collector":tithe()
        "teapot_trickster":kettle(u)
func a(c,opacity):
    return Color(c,clampf(opacity*c.a,0,1))
func s(x):
    return smoothstep(0.,1.,x)
func cue(u,l,r):
    return s((u-l)/(r-l))
func span(u,l,r,fade=.2):
    return cue(u,l,l+fade)*(1.-cue(u,r-fade,r))
func blip(u,dur=.5):
    return sin(PI*clampf(u/dur,0.,1.))
func hit(u,rate=9.):
    return exp(-rate*u) if u>=0 else 0.
func zrand(n):
    return fposmod(sin(n*43.7582+3.238)*14640.38,1.)
func polar(ang,len_=1.):
    return Vector2.from_angle(ang)*len_
func glow(p,r,c,aspect=1.):
    if r<.2 or c.a<.004:return
    var v=Vector2(r,r*aspect)
    ink.draw_texture_rect(grad,Rect2(p-v,2*v),false,c)
func line(l,r,c,width=2.):
    if c.a>.003:ink.draw_line(l,r,c,maxf(width,.55),true)
func disc(p,r,c):
    if r>.1 and c.a>.003:ink.draw_circle(p,r,c,true,-1,true)
func ring(p,r,c,width=2.,start=0.,finish=TAU):
    if r>.3 and c.a>.002:ink.draw_arc(p,r,start,finish,64,c,width,true)
func poly(arr,c):
    if c.a<.004 or absf((arr[1]-arr[0]).cross(arr[2]-arr[0]))<1.:return
    ink.draw_colored_polygon(PackedVector2Array(arr),c)
func diamond(p,r,c,stretch=1.):
    poly([p-Vector2(0,r*stretch),p+Vector2(r,0),p+Vector2(0,r*stretch),p-Vector2(r,0)],c)
func spark(p,r,c,power=1.):
    if power<=.005 or r<.1:return
    glow(p,r*2,a(c,power*.94))
    diamond(p,r*.2,a(c.lerp(Color.WHITE,.74),power),5.)
    diamond(p,r*.83,a(WH,power),.13)
func particles(p,u,c,count=26,power=230.,life=.66,gravity=390.,angle=0.,spread=TAU,kind=0):
    if u<0 or u>life*1.35:return
    for j in count:
        var v=u/life-zrand(j*7)*.09
        var f=span(v,-.06,.63+.55*zrand(j+6),.14)
        if f<=0:continue
        var dir=polar(angle+spread*(zrand(j+49)-.5))
        var vel=dir*power*(.35+.9*zrand(j*3.1+34))
        var pos=p+vel*(1-exp(-v*1.55))+Vector2(0,gravity*u*u)
        var r=(2+zrand(j*1.3+2)*6)*f
        var tone=c.lerp(WH,zrand(j+41)*.54)
        if kind==1:
            spark(pos,r*1.9,c,f)
        elif kind==2:
            var tip=polar(j+v*6.,r*1.9)
            var half=tip.orthogonal()*.43
            poly([pos-tip,pos+tip,pos+half],a(c,f))
            poly([pos-tip,pos+tip,pos-half],a(tone,f))
            line(pos-tip,pos+tip,a(WH,f*.8),1.25)
        elif kind==3:
            glow(pos,r*5,a(c,f*.31))
            disc(pos,r*.81,a(tone,f*.86))
            disc(pos+Vector2(-.27,-.32)*r,r*.28,a(WH,f))
        elif kind==4:
            glow(pos,r*12*(.6+v),a(c,.24*f*(1-v)))
        else:
            var tip=(vel.normalized()+Vector2(0,3.8*u*u))*r*(1.9+zrand(j)*3)
            glow(pos,r*3.4,a(c,.7*f))
            line(pos-tip,pos,a(tone,f),r*.48)
            line(pos-tip*.42,pos,a(WH,f),r*.24)
func impact(p,u,c=GOLD,big=1.):
    if u<0 or u>.75:return
    var e=hit(u,9)
    glow(p,174*big,a(c,e))
    glow(p,86*big,a(WH,e))
    ring(p,(14+97*(1-e))*big,a(c,e),7*e+1)
    for j in 9:
        var b=polar(j*TAU/9+.39)
        var tip=p+(38+zrand(j+3)*112)*(1.3-e)*big*b
        var side=b.orthogonal()*e*13*big
        poly([p-side,tip,p+side],a(WH,e))
    particles(p,u,c,15,168*big,.46,250)
func slash(p,u,c,angle=-.6,len_=168.):
    if u<0 or u>.38:return
    var f=hit(u,8.)
    var b=polar(angle,len_)
    var q=b.orthogonal()*.112*f
    glow(p,len_,a(c,f*.65),.56)
    poly([p-b,p+q,p+b*1.15,p-q],a(c,f))
    line(p-b*.9,p+b,a(WH,f),5*f)
func ribbon(p,control,q,u,c,width=9.,travel=.48,tail=.32,lift=.0):
    if u<0 or u>travel+tail:return
    var last=null
    for i in 32:
        var dt=(i/31.)
        var v=(u-(1.-dt)*tail)/travel
        if v<0 or v>1:continue
        var z=p.bezier_interpolate(p.lerp(control,.8),q.lerp(control,.8),q,v)
        z.y+=sin(v*TAU*1.6+t*7.)*sin(v*PI)*lift
        var r=dt*width
        glow(z,r*4.2,a(c,.15))
        if last!=null:
            line(last,z,a(c,.66),r*2.)
            line(last,z,c.lerp(WH,.69),r*.87)
        last=z
        if i==31:spark(z,width*2.7,c)
func stream(p,q,u,c,lift=-166.,width=6.,travel=.5):
    for j in 3:
        var mid=(p+q)*.5+Vector2(j*40,(1.-j*.42)*lift)
        ribbon(p,mid,q,u-j*.058,c,width*(1-j*.21),travel,.36,39)
    particles(q,u-travel,c,18,106,.55,-60,0,TAU,1)
func dust(p,u,c=Color("dfbd8c"),r=1.):
    if u<0 or u>1.:return
    for i in [-1,1]:
        particles(p,u,c,17,161*r,.65,140,-PI*.5+i*1.18,.66,4)
        particles(p,u,c,10,124*r,.54,290,-PI*.5+i*.86,1.05,2)
    glow(p,(110+270*u)*r,a(c,hit(u,5)*.8),.12)
func cracks(p,u,r,c):
    if u<0 or u>1.3:return
    var f=span(u,-.04,1.23,.25)
    for j in 9:
        var b=polar(j*TAU/9+.3,r*(.66+.36*zrand(j)))*Vector2(1,.34)
        var old=p
        for i in 8:
            var v=(i+1)/8.
            if v>cue(u,-.04,.21):break
            var z=p+v*b+Vector2(zrand(j*10+i)*28-14,zrand(j+i*10)*33-16)
            line(old,z,a(DARK,f),10-7*v)
            line(old,z,a(c,f*(1.-u*.8)),6-5*v)
            old=z
func present(p,u,c,level=1.):
    if u<0 or u>1.26:return
    var f=blip(u,.98)*level
    glow(p,298,a(c,f*.48))
    particles(p+Vector2(0,90),u,c,30,219,.83,-134,-PI*.5,2.4,1)
func facet(p,r,phi,c,f=1.):
    if f<.009 or r<1:return
    var x=polar(phi,r*.59)
    var y=x.orthogonal()*1.75
    var z=p-x*.19-y*.13
    var v=[p+x,p+x*.76+y*.71,p+y,p-x*.8+y*.52,p-x,p-x*.39-y*.82,p-y,p+x*.78-y*.66]
    for j in v.size():
        var b=v[(j+1)%v.size()]
        var shade_=c.lerp(Color("162761"),.26+sin(j*3.6+phi)*.32).lerp(WH,maxf(0,sin(j*2.3+t*4.+phi))*.59)
        poly([v[j],z,b],a(shade_,f*.74))
        line(v[j],b,a(WH,.88*f),maxf(1.,r*.028))
    line(p-x*.8+y*.52,p+x*.78-y*.66,a(WH,.59*f),2.)
func flower(p,r,f):
    if f<.01:return
    glow(p,r*2.74,a(GOOD,f*.58))
    for j in 6:
        var v=polar(j*PI/3+t*.49,r)
        var b=v.orthogonal()*.35
        poly([p,p+.51*v+b,p+v,p+.51*v-b],a(Color("ffebbf"),f))
        poly([p,p+.51*v-b,p+v],a(Color("ff8fb7"),f))
    disc(p,r*.25,a(GOLD,f))
    spark(p,r*.54,GOLD,f)
func rootvine(p,q,phase,growth,color,rad=11.):
    if growth<.03:return
    var last=p
    var axis=(q-p).normalized().orthogonal()
    for j in range(1,27):
        var m=j/26.*growth
        var tip=p.lerp(q,m)+axis*(sin(m*13.+phase)*17+cos(m*6.4+phase)*23)*sin(m*PI)
        var thickness=rad*(1.1-.85*m)
        line(last,tip,Color("271920"),thickness*2.52)
        line(last,tip,Color("845337"),thickness*1.9)
        line(last-axis*thickness*.42,tip-axis*thickness*.42,Color("dba660"),thickness*.34)
        line(last+axis*thickness*.59,tip+axis*thickness*.59,a(color,.9),thickness*.25)
        if j in [5,13,19,22]:
            var b=polar(phase+j*2.04,21*growth)
            var o=b.orthogonal()*.33
            poly([tip,tip+b*.45+o,tip+b,tip+b*.4-o],color)
            line(tip,tip+b,Color("547622"),1.9)
        last=tip
    spark(last,14,color,growth)
func seal(p,rad,angle,c,f):
    if f<.01:return
    var r=rad*(1.+.26*sin(f*PI))
    glow(p,r*1.52,a(c,.46*f))
    for j in 2:
        var pt_=p+polar(angle+j*PI/4,r)
        for i in range(1,5):
            var q=p+polar(angle+i*PI*.5+j*PI/4,r)
            line(pt_,q,a(c,f),2.1)
            pt_=q
    ring(p,r*.72,a(c,f),2.)
    for j in 8:diamond(p+polar(angle+j*PI/4,r),3,a(WH,f))
func chain(x,y,slack):
    var last=x
    var count=clampi(int(x.distance_to(y)/22.),6,18)
    var z=y+((x-y).normalized()*53)
    for i in count:
        var f=(i+1.)/count
        var mid=x.lerp(z,f)+Vector2(0.,slack*4*f*(1.-f))
        var off=(mid-last)
        var a0=last+off*.5
        var w=off.length()*.68+2.
        var b=Vector2(w,4 if i%2 else 9.)
        ink.draw_set_transform(a0,off.angle(),Vector2(1.,b.y/b.x))
        ring(Vector2.ZERO,w,Color("190f18"),10.)
        ring(Vector2.ZERO,w,Color("845243"),6.)
        ring(Vector2.ZERO,w-1,Color("ffc48b"),2.,3.2,5.87)
        ink.draw_set_transform(Vector2.ZERO)
        last=mid
func clockface(p,r,phase,f,solid=false):
    if f<.01:return
    var gold_=Color("ffce72")
    glow(p,r*1.4,a(GOLD,.33*f))
    if solid:disc(p,r,a(Color("2f1833"),f))
    ring(p,r,a(gold_,f),3.7)
    ring(p,r*.91,a(gold_,f*.68),2.)
    for j in 60:
        var v=polar(j*PI/30,r)
        if j%5 and solid:continue
        line(p+v*.93,p+v*(.76 if j%5==0 else .87),a(WH,f*.9),3.2 if j%5==0 else 1.4)
        if j%15==0:spark(p+v,11,GOLD,f)
    for off in [polar(phase,r*.82),polar(phase/4+2,r*.57)]:
        line(p-off*.12,p+off,a(Color("50223e"),f),6)
        line(p-off*.12,p+off,a(WH,f),3.4)
    disc(p,5,a(GOLD,f))


func glass():
    var point=pt(.19,.62)
    if n or loss<.92:
        var ratio=float(n)/peak
        for j in 17:
            var v=[[-264,-143,72,-.34],[-183,-116,64,.55],[-123,-202,81,.26],[-66,-130,73,.98],[7,-231,102,.6],[82,-182,79,.87],[174,-170,73,.61],[232,-208,57,1.3],[258,-277,57,2.92],[241,-331,55,2.47],[186,-380,52,2.03],[120,-407,48,1.72],[60,-404,48,1.33],[8,-370,49,.97],[-31,-328,39,.63],[-69,-179,56,-.92],[-188,-175,54,-.74]][j]
            var f=cue(grew,j*.016,.31+j*.016)
            var slot=((j*7)%17)/17.
            if slot>=ratio:
                if slot>=float(old)/peak:continue
                f*=1.-cue(loss,0,.24)
            var pos=B+Vector2(v[0],v[1]-12)*scale_
            facet(pos,v[2]*scale_*f,v[3]+.042*sin(3*t+j),SKY,f*.86)
        if loss<.9:particles(point,loss,SKY,19 if n else 54,166 if n else 320,.66,330,-1.47,5.4,2)
    if pulse<.9:
        stream(point,M,pulse,SKY,-135,11,.26)
        impact(M,pulse-.26,SKY,.68)
    if b or (pose=="Pincers" and age<1.38):
        var f=cue(stolen,0.,.39)*(1.-cue(landed,.01,.26))
        for i in [-1,1]:
            var q=pt(.089,.7)+Vector2(0,i*55)
            if pose=="Pincers" and age<.19:q=pt(.046,.314)+Vector2(0,i*42)
            glow(q,65,a(SKY,.65*f))
            spark(q,26,WH,f)
            if pose=="Pincers" and age<.8:
                ribbon(q,(q+M)*.5+Vector2(-36,i*122),M,age-.16,SKY,10,.26,.23)
                if not stopped:slash(M,landed,SKY,i*.78)
        if pose=="Pincers" and landed<1.:
            particles(M,landed,SKY,37,220,.61,210,0,TAU,2)
            if stopped:ring(M+Vector2(-100,0),171,a(SKY,hit(landed,4)),10.,-.98,.98)

func sap():
    var p=pt(.477,.645)
    var c=Color("4dfff4")
    if n:
        var r=(50.+6*sin(t*4.))*cue(grew,0.,.45)*sqrt(n/50.)
        glow(p,r*3.4,a(c,.72))
        disc(p,r,Color(.02,.58,.66,.85))
        for j in 12:disc(p+Vector2(-j*.47,j*1.6),r*(1.-j*.076),a(Color("7ffff6"),.19))
        ring(p,r,WH,2.4)
        ring(p,r*.79,WH,4.,3.59,4.6)
        spark(p+Vector2(-.61,-.44)*r,r*.49,WH)
        for j in 22:
            var f=fposmod(t*.74+j*.213,1.)
            var q=p+polar(j*2.39+t*.32,r+148*(1.-f))
            disc(q,4*sin(f*PI),WH)
            glow(q,18,a(c,.7*sin(f*PI)))
    if loss<1.:
        particles(p,loss,c,29,143,.62,446,-1.4,4.,3)
        if not n and old and pose=="Heal":present(pt(.5,.46),loss,GOOD)

func sunlight():
    if not n and not b and mark>1.:return
    var p=pt(.51,.28 if resting else .107)
    var r=31.+minf(b*2.65,33.)+6*blip(stolen,.86)
    var f=cue(grew,0.,.4) if n or b else 1.-cue(mark,0,.38)
    glow(p,r*3.,a(GOLD,f*.59))
    for j in 12:
        var ang=j*PI/6+t*1.22
        var q=p+polar(ang,r+18+13*sin(j*4.+t*4.))
        line(p+polar(ang,r),q,a(GOLD,f*.74),2.6)
        spark(q,11,WH,f*.8)
    ring(p,r,a(GOLD,f*.81),2.3)
    ring(p,r-6,a(WH,f*.51))
    if stolen<1.2:stream(M,p,stolen,GOLD,-149.,11.,.44)
    if charged and landed<1.:
        for i in [-1,1]:slash(M,landed,GOLD,i*.63)
        particles(M,landed,GOLD,36,214,.74,230,0,TAU,1)

func nursery():
    if not n and loss>1.25:return
    var healing=pose=="Heal" and age<1.25
    for j in 11:
        var pt_=[[-340,-356],[-277,-406],[-201,-365],[-238,-316],[-282,-335],[-136,-382],[-83,-403],[-47,-333],[-133,-328],[-152,-278],[-108,-247]][j]
        var pos=B+Vector2(pt_[0]*.78,pt_[1]*.77)*scale_+Vector2(0,sin(t*4.+j)*3)
        var slot=(j*7%11)/11.
        var f=cue(grew,j*.022,.27+j*.022)
        if slot>=float(n)/peak:
            if slot>=float(old)/peak:continue
            f*=1.-cue(loss,.24 if healing else .0,.68 if healing else .18)
            if not healing:particles(pos,loss,GOOD,6,108,.61,319,0,TAU,2)
            else:ribbon(pos,pos+Vector2(-27,-72),pt(.43,.58),loss-j*.013,GOLD,5.,.53,.28)
        flower(pos,(20.+3*sin(j)+13*blip(loss,.72))*f,f)
    if healing:present(pt(.43,.58),age,GOOD)

# Heavy edge lacquer, hanging ropes and separate gravity-driven cast-off.
# No emissive motes on this weapon.
const TAR=Color("230612")
const CLOT=Color("66091b")
const WET=Color("be1021")
const EDGE=Color("fd4840")

func drop(p,r,axis,l,f):
    var end_=p+axis*l
    var wing=axis.orthogonal()*r
    poly([p-wing*.34,end_-wing,end_+wing,p+wing*.34],a(TAR,f))
    line(p,end_,a(CLOT,f),r*1.41)
    disc(end_,r*1.11,a(TAR,f))
    disc(end_-wing*.14,.83*r,a(WET,f))
    line(end_-wing*.57-axis*r*.27,end_-wing*.26-axis*r*.6,a(EDGE,.8*f),r*.3)

func sword(grip,tip,f,still):
    var norm=(tip-grip).normalized().orthogonal()
    if norm.y<0:norm=-norm
    var r=11.*f
    for j in 28:
        var w=j/28.
        var p=grip.lerp(tip,w)+norm*r
        var q=grip.lerp(tip,w+.042)+norm*r
        var thick=r*(.48+zrand(j)*.82)*sin(w*2.7+.3)
        line(p,q,a(TAR,f),thick+4)
        line(p,q,a(WET,f),thick)
        line(p-norm*.39*thick,q-norm*.4*thick,a(EDGE,.83*f),1.85)
        if j%3==2:
            var h=fposmod(t*.88+zrand(j),1.)
            var length=r*(.68+zrand(j+6)*3.1)*(h+.35)
            drop(p,thick*.44,Vector2.DOWN,length,f)
            if still:
                var fall=h*h*360
                if fall+p.y<B.y:drop(p+Vector2(0,fall),r*.29,Vector2.DOWN,5+h*24,f)

func cut(p,angle,u,factor):
    if u<0 or u>.89:return
    var f=1.-cue(u,.24,.82)
    var direction=polar(angle)
    var norm=direction.orthogonal()
    for j in 28:
        var w=j/28.
        if w>cue(u,-.033,.073):break
        var mid=p+direction*(w-.5)*318*factor
        var end_=mid+direction*14*factor
        var wide=(14+18*zrand(j+8))*sin(w*PI)*f*factor
        line(mid,end_,a(TAR,f),wide*1.46)
        line(mid,end_,a(WET,f),wide)
        line(mid+norm*wide*.3,end_+norm*wide*.3,a(EDGE,f*.83),wide*.16)
        if j%3==1:
            drop(mid,wide*.25,Vector2.DOWN,(21+zrand(j)*128)*cue(u,0,.68),f)
    for j in 43:
        var v=u-zrand(j)*.061
        if v<0:continue
        var speed=Vector2(-117.-zrand(j)*516,-476.+zrand(71+j)*595)
        var q=p+speed*v+Vector2(0,641*v*v)+direction*(zrand(j+38)-.5)*134
        var axis=(speed+Vector2(0,1282*v)).normalized()
        var thick=(1.34+zrand(j+51)*4.7)*factor
        if q.y<B.y:
            drop(q,thick,axis,10+zrand(j+18)*47,f)
        else:
            var pos=Vector2(q.x,B.y-3)
            line(pos-Vector2(thick*2,0),pos+Vector2(thick*2,0),a(CLOT,f),thick)

var sweep_origin=Vector2.ZERO
func headsman(u):
    if resting and n:sword(pt(.632,.489),pt(.026,.384),.52+.48*n/20.,true)
    if wind==0 or age>wind+1.:return
    var sentence=move=="BLOOD_SENTENCE"
    if body.texture.resource_path.contains("_special_"):
        if body.texture.resource_path.ends_with("_1.png"):sword(pt(.49,.33),pt(.97,.05),1.,false)
        else:sword(pt(.61,.55),pt(.044,.896),1.,false)
    # Continuous hand-to-tip sweep. The red silhouette has a dark trailing rim.
    if u>=-.24 and u<.32:
        var head=cue(u,-.226,.036)
        var tail=cue(u,-.062,.279)
        if body.texture.resource_path.ends_with("_special_1.png"):sweep_origin=pt(.967,.055)-B
        var origin=B+sweep_origin
        var end_=M+Vector2(-104,121 if not sentence else 47)
        var prev=null
        for j in 55:
            var w=lerpf(tail,head,j/54.)
            var pos=origin.bezier_interpolate(origin+Vector2(-137,-116),M+Vector2(57,-302),end_,w)
            var dir=(M-origin).normalized()
            var r=sin(j*PI/54.)*(38 if sentence else 52)*(1.+.24*zrand(j))*minf(1.,(head-tail)*3.)
            if prev!=null:
                line(prev,pos,TAR,r*1.3)
                line(prev,pos,CLOT,r*1.08)
                line(prev+Vector2(0,-r*.19),pos+Vector2(0,-r*.19),WET,r*.72)
                line(prev+Vector2(0,-r*.46),pos+Vector2(0,-r*.46),EDGE,r*.12)
                if j%4==0 and r>2:
                    var rake=dir.rotated(.23+.56*zrand(j+6))
                    var thick=Vector2(0.,r*.23)
                    var tip=pos+rake*r*(.84+zrand(j)*1.09)
                    poly([pos-thick,tip,pos+thick],CLOT)
                    poly([pos-thick*.86,tip,pos],WET)
                    drop(tip-rake*9,r*.061,rake,14.,.92)
                if j>8 and j<50:
                    var gap=Vector2(0,r*.74+4.)
                    line(prev-gap,pos-gap,CLOT,maxf(1.2,r*.093))
                    line(prev+gap,pos+gap,WET,maxf(1.1,r*.057))
            prev=pos
    if u<0:return
    if stopped or damage<=0:
        ring(M-Vector2(109,0),143,a(SKY,hit(u,5)),13,-1.,1.)
        return
    if sentence:
        cut(M+Vector2(-2,-24),2.61,u,.87)
        cut(M+Vector2(1,9),-2.32,u-.096,.79)
    else:cut(M,2.24,u,1.31)

func bastion(u):
    var leaf=Color("a5d841")
    if n or loss<.92:
        for i in 7:
            var slot=(i*3%7)/7.
            var f=cue(grew,i*.046,.41+i*.04)
            var toe=B+Vector2(-200+32*i,1)*scale_
            var cap=B+Vector2(-131+(i-3)*34,-(331-24*abs(i-2)))*scale_
            if slot>=float(n)/peak:
                if slot>=float(old)/peak:continue
                f*=1.-cue(loss,0,.24)
                if n or b:particles(cap+Vector2(0,111),loss,leaf,11,166,.62,375,-1.7,4.2,2)
            if resting:rootvine(toe,cap,i*2.65,f,leaf,11.)
    if wind>0 and age<wind+1.3:
        var ground=M+Vector2(0,136)
        if u<0:
            dust(B,age)
            glow(pt(.28,.22),126,a(GOLD,blip(age,wind)*.7))
        else:
            cracks(ground,u,211,ORANGE)
            dust(ground,u,GOLD,1.23)
            for i in range(-2,3):
                var pos=ground+Vector2(i*62,6*sin(i))
                var f=span(u,.017*abs(i),.84,.17)
                rootvine(pos,pos+Vector2(-39,-209+42*abs(i)),i,f,leaf,14.)

func gorger():
    var jaw=pt(.227,.567)
    for i in 9:
        var pos=B+Vector2(-151+37*i,-167-81*sin(i*.43))*scale_
        var slot=(i*5%9)/9.
        if n>0 and slot<float(n)/peak:
            var f=cue(grew,i*.026,.37+i*.026)
            facet(pos,(39+zrand(i)*23)*f,i*.13-.54,GOLD,f)
            glow(pos,60,a(GOLD,.3*f))
        elif loss<.77 and slot<float(old)/peak and not b:
            particles(pos,loss,GOLD,12,159,.6,335,0,TAU,2)
        if b and stolen<.86:ribbon(pos,pos-Vector2(81,97),jaw,stolen-i*.024,GOLD,6.,.4,.21)
    if b:glow(jaw,126,a(GOLD,.44+.16*sin(8*t)))
    if move in ["GORGED_BITE","SHARD_GULP"] and landed<1.:particles(M,landed,GOLD,36,184,.58,250,0,TAU,2)
    for trace in trails:
        var v=t-trace[1]
        if v<0 or not is_instance_valid(trace[0]) or not is_instance_valid(trace[2]):continue
        var src=center(trace[0])
        var dest=center(trace[2])
        ribbon(src,(src+jaw)*.5-Vector2(0,140),jaw,v,GOLD,9,.42,.25)
        if v<.415:
            var w=cue(v,0,.44)
            var q=src.lerp(jaw,w)-Vector2(0,88*sin(w*PI))
            var r=Vector2(24,34)*(1.-w*.47)
            draw_set_transform(q,5*w)
            draw_rect(Rect2(-r,2*r),DARK)
            draw_rect(Rect2(-r,2*r),GOLD,false,3.)
            diamond(Vector2.ZERO,11,GOLD,1.36)
            draw_set_transform(Vector2.ZERO)
        particles(jaw,v-.42,GOLD,14,79,.39,77,0,TAU,2)
        ribbon(jaw,jaw+Vector2(0,-120),dest,v-.44,LILAC,5,.36,.19)

func moth():
    var p=pt(.49,.53)
    if n:
        for j in [-1,1]:
            var disp=Vector2(j*(22+14*cos(t*5)),sin(t*4)*14)
            draw_texture_rect(body.texture,Rect2(pt(0,0)+disp,size_),false,a(SKY,.21))
        for j in 21:spark(p+Vector2(.47*size_.x*sin(j*4.+t),.46*size_.y*cos(6*j+t*.72)),10,LILAC,.44+.4*sin(t*5.+j))
    to_hand(p,Color("d4f863"))
    if stolen<1.17:
        stream(p,M,stolen,GOOD,-90,8,.35)
        particles(M,stolen-.35,Color("d4f863"),37,168,.8,153,0,TAU,3)

func penalty():
    var hot=kind=="burnt"
    var c=ORANGE if hot else Color("c6f677")
    for tr in trails:
        var p=tr[0]
        ribbon(p,p+Vector2(85,-188),M,t-tr[1],c,6,.24,.22)
    particles(M,t-.16,c,24,124,.66,224,-1.6,4.6,3)
    if hot:particles(M,t-.13,WH,47,146,.73,-122,-1.49,2.04,4)

func book():
    if not n:return
    var p=pt(.741,.307)
    var c=LILAC if n==2 else RED
    to_hand(p,c)
    for i in 12:
        var l=changed-i*.033
        if l>=0 and l<.47:
            var lift=blip(l,.47)
            var a0=p+Vector2(0,-29*lift)
            var v=Vector2(50*cos(PI*l/.47),-58*lift)
            var z=Vector2(3,29)
            if absf(v.cross(z))>6:poly([a0,a0+v,a0+v+z,a0+z],a(WH,lift))
            line(a0+v,a0,a(GOLD,lift),2)
    seal(p,67,t*.55,c,.43+.54*blip(changed,.88))
    if changed<1.:particles(p,changed,c,17,137,.7,-120,-1.58,2.1,2)

# Reuse the two attack textures directly. Clip the baked chain/liquid out
# with normalized contours and articulate the loose pieces around pivots.
var raised
var raised_size
func patch(tex,uv,pivot,at,dim,angle=0.):
    var points=PackedVector2Array()
    for v in uv:points.append(at+((v-pivot)*dim).rotated(angle))
    draw_polygon(points,PackedColorArray([Color.WHITE]),PackedVector2Array(uv),tex)

func golem(u):
    if wind==0 or resting or not body.texture.resource_path.contains("_special_"):return
    var first=body.texture.resource_path.ends_with("_1.png")
    var tex=body.texture
    if first:
        raised=tex
        raised_size=size_
        patch(tex,[Vector2(0,0),Vector2(.435,0),Vector2(.44,.131),Vector2(.54,.185),Vector2(.617,.234),Vector2(.686,.326),Vector2(1,.393),Vector2(1,1),Vector2(0,1)],Vector2.ZERO,pt(0,0),size_)
    else:
        patch(tex,[Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,1),Vector2(0,.91),Vector2(.262,.85),Vector2(.32,.793),Vector2(.378,.749),Vector2(.431,.685),Vector2(.429,.604),Vector2(.396,.611),Vector2(.374,.652),Vector2(.334,.659),Vector2(.303,.635),Vector2(.28,.65),Vector2(.266,.596),Vector2(0,.588)],Vector2.ZERO,pt(0,0),size_)
    var hand=pt(.425,.196) if first else pt(.354,.618)
    var landing=M+Vector2(44 if not stopped else 94,16)
    var reach=clampf(hand.distance_to(landing)*.52,133.,229.)
    var mace
    var angle
    var slack
    if first and u<0:
        var w=cue(age,.11,wind)
        mace=hand+polar(-.047+sin(age*14.)*.28-w*w*2.9,reach)*Vector2(1,.81)
        mace=mace.lerp(M+Vector2(28,-158),cue(age,wind-.174,wind-.071))
        mace=mace.lerp(landing,cue(age,wind-.092,wind+.014))
        slack=-29*cos(age*10.)*(1.-w)
        angle=age*13.
    else:
        var rebound=blip(u,.41)
        var pull=cue(u,.17,.4)
        mace=landing.lerp(hand+Vector2(-104,34),pull)+Vector2(74,-98 if not stopped else -187)*rebound
        slack=12+45*rebound
        angle=7.-u*3.
    chain(hand,mace,slack)
    if raised:
        patch(raised,[Vector2(.727,0),Vector2(1,0),Vector2(1,.38),Vector2(.685,.36),Vector2(.712,.228),Vector2(.735,.192),Vector2(.73,.115)],Vector2(.858,.177),mace,raised_size,angle)
    glow(mace,84,a(ORANGE,.26+.36*blip(u+.21,.47)))
    if u<0:particles(mace,age-.17,ORANGE,21,112,.38,165,-.4,1.3,0)
    else:
        impact(landing,u,SKY if stopped else ORANGE)
        particles(landing,u,SKY if stopped else ORANGE,35,212,.61,386,-1.7,4.7,2 if stopped else 0)
        if not stopped:
            dust(M+Vector2(0,138),u)
            cracks(M+Vector2(0,138),u,164,ORANGE)

func watch():
    if n:
        var p=pt(.705,.436)
        var phase=t*6+n if n>1 else .27+sin(t*51.)*.063
        clockface(p,36+blip(changed,.41)*12,phase,1.,true)
        if n==1:
            line(p-Vector2(25,27),p+Vector2(25,27),RED,5.)
            particles(p,loss,GOLD,27,157,.49,211,0,TAU,2)
        elif loss<.52:particles(p,loss,GOLD,17,88,.43,190,0,TAU,2)
    if move=="BORROWED_TIME_STRIKE":
        if landed<.73:
            clockface(M,79+107*cue(landed,0,.61),-t*9.,1.-cue(landed,0,.6))
            particles(M,landed,GOLD,34,205,.57,244,0,TAU,2)
        elif saved==1 and age<.87:
            clockface(pt(.52,.38),85,t*.11,1.-cue(age,0,.75))
            particles(pt(.52,.4),age,GOLD,41,227,.61,343,0,TAU,2)

func antler():
    var c=Color("e4ff88")
    if n and (resting or (wind>0 and landed>1.)):
        for j in 3:
            var p=pt(.071+j*.073,.424+.042*j)
            if j<n-1:
                glow(p,44,a(c,.89))
                line(p-Vector2(9,-9),p+Vector2(8,-21),WH,4.)
                spark(p,19,c)
            elif j==n-1:particles(p,loss,c,15,99,.48,212,-1.6,4.,2)
    if move=="ANTLER_CHARGE" and age<1.09:
        dust(B,age)
        for j in 5:
            var off=Vector2(44+16*j,-53-j*44)
            var f=blip(age,.48)
            line(B+off,B+off+Vector2(141+33*j,-17)*f,a(c,f*(.28 if saved==1 else .61)),4.)
        particles(M,landed,c,15 if saved==1 else 40,173,.61,312,-1.1,4.,2)

func tithe():
    if not n or not is_instance_valid(ally) or not ally.is_visible_in_tree():return
    var bookpos=pt(.732,.366)
    var end_=get_global_transform_with_canvas().affine_inverse()*ally.get_global_transform_with_canvas().origin
    var red=Color("f22b4d")
    var unfold=span(grew,0.,1.16,.27)
    var paper=bookpos-Vector2(0,79)
    if unfold>.02:
        var x=Vector2(42*unfold,0)
        var y=Vector2(-7,54*unfold)
        poly([paper-x-y,paper+x-y,paper+x+y,paper-x+y],a(Color("ffe3a2"),unfold))
        for i in 5:
            var z=paper+y*(i*.21-.76)
            line(z-x*.71,z+x*(.35+.3*cos(i)),a(DARK,unfold),2.6)
        disc(paper+y*.56,13,a(Color("ae1b2c"),unfold))
        diamond(paper+y*.56,6,a(GOLD,unfold))
    for j in 2:
        var prev=bookpos
        for i in 35:
            var f=(i+1.)/35
            if f>cue(grew,.1,.76):break
            var q=bookpos.lerp(end_,f)+Vector2(0,sin(f*PI)*(-79+sin(t*3.)*18)+sin(f*PI*4+t*4+j*PI)*9)
            line(prev,q,CLOT,7.)
            line(prev,q,red,4.)
            line(prev,q,Color("ffb098"),1.4)
            if absf(f-pulse*2.7)<.075:glow(q,34,a(RED,.65))
            prev=q
    seal(end_,42,t,red,.67*cue(grew,.44,.81))
    particles(end_,pulse-.26,red,19,133,.53,224,0,TAU,3)

var spout=Vector2.ZERO
func kettle(u):
    if wind==0:return
    var dst=M+Vector2(18,0)
    if not resting and body.texture.resource_path.contains("_special_"):
        var tex=body.texture
        if tex.resource_path.ends_with("_1.png"):
            var lid=[Vector2(.406,.26),Vector2(.402,.208),Vector2(.51,.119),Vector2(.54,0),Vector2(.667,0),Vector2(.682,.132),Vector2(.77,.215),Vector2(.792,.294)]
            patch(tex,[Vector2(0,0),Vector2(.54,0),Vector2(.51,.119),Vector2(.402,.208),Vector2(.406,.26),Vector2(.792,.294),Vector2(.77,.215),Vector2(.682,.132),Vector2(.667,0),Vector2(1,0),Vector2(1,1),Vector2(0,1)],Vector2.ZERO,pt(0,0),size_)
            patch(tex,lid,Vector2(.62,.27),pt(.62,.27)-Vector2(0,absf(sin(age*26))*17),size_,.12*sin(age*34))
            particles(pt(.616,.22),age,WH,36,117,.61,-134,-1.6,1.41,4)
            spout=pt(.066,.36)
        else:
            patch(tex,[Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,1),Vector2(0,.8),Vector2(.09,.786),Vector2(.166,.597),Vector2(.156,.568),Vector2(.125,.584),Vector2(.113,.56),Vector2(.1,.49),Vector2(0,.434)],Vector2.ZERO,pt(0,0),size_)
            spout=pt(.144,.554)
    if u>=-.3 and u<1.3:
        var amber=Color("ff942e")
        var spit=spout
        var q=dst+Vector2(0,6)
        var start=cue(u,-.30,-.005)
        var fin=cue(u,.01,.23)
        for j in 4:
            var prev=null
            for i in range(65):
                var f=i/64.
                if f<fin or f>start:continue
                var v=spit.bezier_interpolate(spit+Vector2(-74,-128),q+Vector2(44,-89),q,f)
                v+=Vector2(5*cos(t*13+j+f*10),sin(14*t+f*18+j)*(2+f*9))*sin(f*PI)
                if prev!=null:
                    var w=(1.+.47*sin(t*33+f*41.+j))*(1.-fin)
                    line(prev,v,Color("9d4113") if not j else amber,9.+w*8.)
                    line(prev,v,Color("ffc45a"),3+w*4)
                    line(prev-Vector2(0,1.9),v-Vector2(0,1.9),Color("fff5bf"),1.8)
                    if i%2==0:glow(v,27,a(ORANGE,.08))
                prev=v
        for j in 32:
            var f=fmod((u+.645)*1.6+.1*j,1.)
            if f<fin or f>start:continue
            var point=spit.bezier_interpolate(spit+Vector2(-72,-122),q+Vector2(46,-93),q,f)
            point+=Vector2(sin(f*13.+j),cos(f*4.+j))*(12+zrand(j)*43)*sin(f*PI)
            disc(point,2+j%5,GOLD)
            disc(point,1+j%2,WH)
        particles(dst,u,amber,65,194,.86,364,-1.97,4.,3)
        particles(dst,u,WH,42,158,.89,-159,-1.4,2.4,4)
        for j in 3:particles(dst,u-j*.14,WH,12,126,.81,-180,-1.57,2.,4)
    impact(dst,u,GOLD)
