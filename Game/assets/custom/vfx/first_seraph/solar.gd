extends Node2D
# All distances are arena-local. The overlay shares the combat VFX transform.
const DAWN=Color("ffb027")
const ICE=Color("ffffdf")
const AMBER=Color("ff620a")
const PALE=Color("ffea80")
var glow:GradientTexture2D
var phase=0
var age=0.0
var a=Vector2.ZERO
var b=Vector2.ZERO
var wh=Vector2.ZERO
var slash_position=Vector2.ZERO
var shade:Node2D

func _ready():
    glow=GradientTexture2D.new()
    glow.width=256
    glow.height=256
    glow.fill=GradientTexture2D.FILL_RADIAL
    glow.fill_from=Vector2(.5,.5)
    glow.fill_to=Vector2(1.,.5)
    var g=Gradient.new()
    g.offsets=PackedFloat32Array([0.,.09,.22,.45,.72,1.])
    g.colors=PackedColorArray([Color.WHITE,Color(Color.WHITE,.8),Color(Color.WHITE,.46),Color(Color.WHITE,.17),Color(Color.WHITE,.044),Color(Color.WHITE,0.)])
    glow.gradient=g
    var m=CanvasItemMaterial.new()
    m.blend_mode=CanvasItemMaterial.BLEND_MODE_ADD
    material=m
    shade=Node2D.new()
    shade.show_behind_parent=true
    add_child(shade)
    shade.draw.connect(shadow_pass)

func shadow_pass():
    var alpha=0.
    if phase==1:alpha=.44*smoothstep(0.,.74,age)
    if phase==2:alpha=.44*(1.-smoothstep(.34,.81,age))
    if phase==3:alpha=.62*smoothstep(0.,.76,age)*(1.-smoothstep(1.70,2.88,age))
    shade.draw_rect(Rect2(-2500,-1700,6900,4400),Color(.035,.008,.077,alpha))

func charge(t,p,s):
    phase=1
    age=t
    a=p
    b=s
    refresh()

func slash(t,p,q):
    phase=2
    age=t
    a=p
    b=q
    slash_position=a.lerp(b,age*3.)
    refresh()

func ascend(t,p,s,extent):
    phase=3
    age=t
    a=p
    b=s
    wh=extent.abs()
    refresh()

func refresh():
    queue_redraw()
    shade.queue_redraw()

func h(n):
    return fposmod(sin(n*187.27+7.82)*18590.137,1.)

func spot(p,w,ht,c,opacity):
    if opacity<.002 or w<.04 or ht<.04:return
    var r=Vector2(w,ht)
    draw_texture_rect(glow,Rect2(p-r,r*2),false,Color(c,opacity))

func dart(p,d,len,w,c,k):
    if k<=.003 or len<.1 or w<.06:return
    var n=Vector2(-d.y,d.x)*w
    draw_colored_polygon(PackedVector2Array([p-d*len*.24,p+n,p+d*len,p-n]),Color(c,k))

func star(p,size,k):
    if size<.2 or k<=.003:return
    spot(p,size,size,DAWN,k*.85)
    for i in 4:
        dart(p,Vector2.from_angle(PI*.5*i),size*(.92 if i%2 else .58),size*.054,ICE,k)
    draw_circle(p,size*.067,Color(ICE,k),true,-1.,true)

func wheel(p,r,spin,k,n):
    if k<.004 or r<4.:return
    draw_arc(p,r,0.,TAU,136,Color(DAWN,k*.76),1.6,true)
    draw_arc(p,r*.979,0.,TAU,136,Color(PALE,k*.65),.9,true)
    for i in n:
        var angle=spin+i*TAU/n
        var v=Vector2.from_angle(angle)
        var big=i%3==0
        var tip=p+v*r
        var span=TAU/n
        draw_arc(p,r*1.081,angle+.13*span,angle+.87*span,7,Color(DAWN,k*.8),2.0,true)
        dart(tip,v,r*(.28 if big else .11),r*(.031 if big else .015),PALE,k)
        if big:
            var u=v.orthogonal()
            var end=tip+v*r*.38
            draw_polyline(PackedVector2Array([tip-u*6.,end,tip+u*6.]),Color(DAWN,k*.82),1.15,true)
            star(tip,r*.073,k)
        else:
            draw_circle(p+v*r*1.16,1.7,Color(PALE,k))

func windup():
    var t=age
    var k=smoothstep(0.,.28,t)
    var s=smoothstep(.35,1.,t)
    wheel(b,47.+56.*t,t*.95,k*.97,18)
    spot(b,151.,144.,DAWN,k*.86)
    for i in 63:
        var f=fposmod(h(i)*.81+t*(.92+h(i+60)*.48),1.)
        var d=Vector2.from_angle(h(i+902)*TAU+.36*f)
        var p=a+d*(32.+(1.-f)*(213.+h(i+20)*180.))
        dart(p,-d,7.+46.*f,1.+1.8*h(i+80),PALE,k*sin(f*PI))
    for j in 3:
        var o=t*3.1+TAU*j/3.
        var rad=169.-s*98.
        draw_arc(a,rad,o,o+1.53,42,Color(DAWN,k*.92),2.,true)
        draw_arc(a,rad+7.,o+.5,o+1.8,36,Color(PALE,k*.7),1.,true)
        star(a+Vector2.from_angle(o+1.53)*rad,17.,k)
    spot(a,190.+s*54.,146.+s*74.,AMBER,k*.87)
    spot(a,100.+s*496.,9.+9.*s,DAWN,s)
    star(a,36.+s*70.,k)
    spot(a,64.,64.,ICE,s)
    if t>.7:
        bow(a+Vector2(-47,0),166.*s,21.,s*.9,0.)

# A swept blade built from nested, tapered ribbons, all facing the same direction.
func bow(p,r,width,k,tilt):
    if k<.006 or r<4.:return
    for j in 5:
        var v=PackedVector2Array()
        var colors=PackedColorArray()
        var layers=[3.9,1.86,1.05,.64,.27]
        var pigment=[AMBER,AMBER,DAWN,PALE,ICE][j]
        var q=[.12,.42,.95,.98,1.][j]*k
        for side in [1,-1]:
            for i in 53:
                var t=(i/52.*2.-1.)*side
                var fold=maxf(.003,1.-t*t)
                var x=.61*r*t*t+width*(.32+side*layers[j]*.5)*pow(fold,1.28)
                v.append(p+Vector2(x,t*r).rotated(tilt))
                colors.append(Color(pigment,q*minf(1.,fold*6.)))
        draw_polygon(v,colors)

func flare():
    var t=age
    var p=slash_position
    var k=1.-smoothstep(.395,.544,t)
    var radius=176.+78.*smoothstep(0.,.3,t)
    var att=1.-smoothstep(.025,.43,t)
    spot(a,310.,271.,AMBER,att)
    spot(a,595.,20.,PALE,att)
    wheel(a,71.+t*335.,.59+t*.43,att*.94,18)
    if k>0.:
        for i in 68:
            var u=h(51+i)*1.95-.975
            var w=h(i+200)
            var o=Vector2(radius*.61*u*u+fmod(t*1815.+h(i)*605.,645.),u*radius)
            var pos=p+o.rotated(.16)
            var alpha=k*clampf((a.x-pos.x)/225.+.57,0.,1.)
            dart(pos,Vector2(.997,-.08),w*183.+32.,.8+2.7*h(i+42),DAWN,alpha*.67)
        for i in [3,2,1]:
            bow(p+Vector2(65.,-12.)*i,radius-i*11.,18.,k*(.42-i*.086),.16)
        spot(p+Vector2(65,0),263.,365.,AMBER,k*.62)
        bow(p,radius,49.,k,.16)
        bow(p-Vector2(18.,0.),radius*.95,6.,k*.9,.16)
        star(p+Vector2(7.,0.),83.,k)
        spot(p,420.,12.,PALE,k)
        for s in [-1,1]:
            var tail=p+Vector2(radius*.61,s*radius).rotated(.16)
            star(tail,38.,k*.9)
            spot(tail+Vector2(125.,0),239.,8.,DAWN,k)
    if t<.3333:return
    var g=clampf((t-.3333)/.59,0.,1.)
    var blast=1.-smoothstep(0.,.47,g)
    var q=1.-(1.-g)*(1.-g)
    spot(b,602.,494.,AMBER,blast*.94)
    spot(b,137.,236.,ICE,blast)
    spot(b,753.,20.,PALE,blast)
    for i in 47:
        var angle=h(i)*TAU
        var d=Vector2.from_angle(angle)
        var len=(79.+h(i+60)*355.)*q
        var center=b+d*len+Vector2(-154.*q,95.*g*g)
        dart(center,d,(1.-g)*(17.+h(i+200)*97.),(1.-g)*4.7,PALE,(1.-g)*.89)
        if i%5==1:star(center,26.*(1.-g),1.-g)
    for i in 3:
        var d=Vector2.from_angle(-1.04+i*PI)
        dart(b,d,346.+135.*q,21.*blast,ICE,blast)
    star(b,144.*blast,blast)
    var size=53.+240.*q
    draw_set_transform(b,-.32,Vector2(.4,1.))
    draw_arc(Vector2.ZERO,size,0.,TAU,96,Color(DAWN,blast),6.*blast+.1,true)
    draw_set_transform(Vector2.ZERO)


func departure():
    var t=age
    var u=smoothstep(.15,1.72,t)
    var fade=1.-smoothstep(1.72,2.52,t)
    var center=b.lerp(a,smoothstep(.6,1.72,t))
    var size=wh.x/780.
    var rise=smoothstep(0.,.46,t)
    var radius=(58.+139.*rise-158.*smoothstep(1.,1.72,t))*size
    var lit=rise*fade
    var pulse=exp(-pow((t-1.756)/.167,2.))
    var after=maxf(0.,t-1.7)
    var fall=1.-smoothstep(1.77,3.09,t)
    var open=1.-exp(-4.2*after)
    # The halo keeps its original center until it descends to the cuirass.
    spot(center,326.,360.,AMBER,lit*.65)
    spot(center,636.,15.,DAWN,lit*.85)
    wheel(center,radius,t*.43,lit,24)
    wheel(center,radius*.73,-t*.58,lit*.84,12)
    star(center,34.+71.*u,lit)
    var sky=Vector2(center.x,center.y-195.)
    for j in 17:
        var peak=h(j+88)
        var x=(h(j+22)-.5)*wh.x*.98*(1.-u*.7)
        var w=2.+21.*peak
        var energy=smoothstep(.06+j*.028,.91,t)*(.5+.5*peak)*fade
        spot(sky+Vector2(x,90.*sin(j)),w,543.+peak*309.,DAWN,energy*.33)
    # Curved light paths follow the six wings into the seal.
    for j in 6:
        var side=-1. if j<3 else 1.
        var band=(j%3)-1.
        var edge=a+Vector2(wh.x*(side*.399+.041),wh.y*(band*.361+.061))
        var tangent=Vector2(side*wh.x*.168,-wh.y*.228)
        for i in 41:
            var id=j*71+i
            var life=(t-h(id)*.6-.08)/(.77+h(id+57)*.37)
            if life<=0. or life>=1.:continue
            var sweep=life*life
            var p=edge.lerp(center,sweep)+tangent*sin(life*TAU)*.32
            p.y+=sin(life*PI)*(-43.+band*61.)
            p+=Vector2(h(id+43)-.5,h(id+563)-.5)*(1.-life)*116.
            var alpha=sin(PI*life)
            var aim=p.direction_to(center).rotated(.36*sin(id+life*3.))
            dart(p,aim,6.+h(id+2)*32.,1.+3.*h(id+8),PALE,alpha)
            if i%5==1:star(p,12.+h(id)*16.,alpha)
    if t>1.3:
        spot(a,476.,405.,DAWN,pulse*1.35)
        spot(a,1216.,32.,ICE,pulse)
        spot(a,198.,989.,DAWN,pulse*.88)
        star(a,26.+270.*pulse,pulse)
    if after>0.:
        var col=1.-smoothstep(.07,.96,after)
        var base_point=a+Vector2(0.,wh.y*.54)
        spot(a,80.+185.*open,1150.,DAWN,col)
        spot(a,12.+36.*open,1260.,ICE,col)
        spot(base_point,512.,63.,DAWN,col*.86)
        for j in 23:
            var angle=j*TAU/23.+.27
            var d=Vector2.from_angle(angle)
            var head=53.+h(j)*490.
            dart(a+d*open*head*.66,d,head*.7*col,3.+h(j+76)*9.,PALE,col*.88)
        for i in 2:
            var r=(58.+open*(432.-i*97.))*size
            draw_arc(a,r,0.,TAU,150,Color(PALE,col*.78),1.+col*3.,true)
        draw_set_transform(base_point,0.,Vector2(1.,.165))
        draw_arc(Vector2.ZERO,60.+open*496.,0.,TAU,145,Color(DAWN,col*.79),5.,true)
        draw_set_transform(Vector2.ZERO)
        for j in 156:
            var d=Vector2.from_angle(h(j+119)*TAU)
            var f=1.-exp(-after*(1.9+1.7*h(j+312)))
            var p=a+d*f*(53.+h(j+40)*378.)
            p+=Vector2(21.*sin(j+4.*after)*f,-after*after*(35.+125.*h(j+45)))
            var power=fall*(.58+.42*sin(t*9.+j))*(1.-smoothstep(.53+h(j)*.6,1.45,after))
            var length=3.+h(j+88)*17.+(1.-f)*45.
            dart(p,d.rotated(after*1.4),length,1.+2.7*h(j),PALE,power)
            if j%4==0:star(p,12.+h(j+24)*21.,power)
            else:spot(p,18.,17.,DAWN,power*.76)

func _draw():
    if phase==1:windup()
    if phase==2:flare()
    if phase==3:departure()

