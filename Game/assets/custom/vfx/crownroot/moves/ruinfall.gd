extends Node2D
# The move owns the fall, contact and cancellation. The drawing clock is in
# 60 Hz units relative to a single impact, independent of the display rate.
# The cuts follow a 627-unit drawing grid on the original intact stone.
const LIGHT=preload("res://assets/custom/vfx/crownroot/textures/soft_light.png")
const IVORY=Color("fff6cc")
const MINT=Color("b8ffe5")
const JADE=Color("24e9bd")
const MOSS=Color("aad753")
const AMBER=Color("ffc25d")
const CINDER=Color("bd6834")
const INK=Color("182137")
const TEAL=Color("097d78")
const GRIT=Color("74685e")
const UP=Vector2.UP
const DOWN=Vector2.DOWN
const R=Vector2.RIGHT
const ROCK_SCALE=[1.54,1.43,1.62,1.48,1.86]
const LEAN=[-.19,.28,-.35,.17,-.05]
const SPIN=[1.12,-1.47,.86,-1.22,1.35]
const SIDE=[-103.,88.,-73.,107.,-29.]
var art
var factor
var anchor
const FOOT=Vector2.ZERO
var variant_index:int
var age_frames:float
var launch:float
var launch_bounds:Rect2
var pieces=[]
var seams=[]

func pts(input):
    var line=PackedVector2Array()
    for c in input:line.append(Vector2(c[0],c[1]))
    return line

func path(a):
    var result=PackedVector2Array()
    for l in a:result.append_array(l)
    return result

func rev(v):
    var copy=v.duplicate()
    copy.reverse()
    return copy

func piece(poly,center,speed,turn,depth):
    var points=PackedVector2Array()
    var uv=PackedVector2Array()
    for p in poly:
        points.append(p-center)
        uv.append(p/627.)
    assert(Geometry2D.triangulate_polygon(points).size()>0)
    pieces.append({"points":points,"uv":uv,"center":center,"velocity":speed,"spin":turn,"z":depth})

func prepare(texture:Texture2D,pivot:Vector2,base_scale:float,index:int):
    art=texture
    factor=base_scale*texture.get_width()/627.
    anchor=pivot*(627./texture.get_width())
    variant_index=index
    var transform_at_launch=Transform2D(LEAN[index]+SPIN[index],Vector2.ONE*factor*ROCK_SCALE[index],0.,Vector2.ZERO)
    launch_bounds=transform_at_launch*Rect2(-anchor,Vector2.ONE*627.)
    age_frames=-32.
    texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
    # Adjacent pieces share their actual jagged edges down to the last vertex.
    # Trace the seams along the moss break, dressed lip and faults of the stone.
    var a=pts([[244,0],[244,154],[277,165],[302,199],[308,220],[334,232]])
    var b=pts([[334,232],[374,209],[403,169],[395,132],[400,0]])
    var c=pts([[334,232],[326,245],[315,282],[290,297],[258,287]])
    var d=pts([[258,287],[212,312],[205,337],[150,353],[0,356]])
    var e=pts([[334,232],[373,267],[378,293],[411,324],[421,359],[460,369],[627,356]])
    var f=pts([[258,287],[279,330],[270,357],[311,380],[318,413],[363,435]])
    var g=pts([[363,435],[392,426],[415,389],[421,359],[460,369],[627,356]])
    var j=pts([[363,435],[385,468],[365,500],[386,555],[386,627]])
    seams=[a.slice(1),b.slice(0,4),c,d.slice(0,3),e.slice(0,6),f,g.slice(0,4),j.slice(0,4)]
    # The northeast and east cracks meet at 421,359.
    e=pts([[334,232],[373,267],[378,293],[411,324],[421,359]])
    g=pts([[363,435],[392,426],[415,389],[421,359]])
    piece(path([a,c,d,pts([[0,0]])]),Vector2(192,207),Vector2(-15.9,-4.5),-.106,0)
    piece(path([b,pts([[627,0],[627,356],[460,369]]),rev(e)]),Vector2(435,213),Vector2(15.7,-5.8),.112,1)
    piece(path([f,g.slice(1),rev(e).slice(1),c.slice(1,4)]),Vector2(350,335),Vector2(10.3,1.9),-.143,2)
    piece(path([rev(d),f.slice(1),j.slice(1),pts([[0,627]])]),Vector2(298,424),Vector2(-8.1,2.8),.089,3)
    piece(path([rev(g),j.slice(1),pts([[627,627],[627,356],[460,369]])]),Vector2(411,453),Vector2(5.3,6.6),.165,4)
    piece(path([a,b.slice(1)]),Vector2(325,150),Vector2(-10.2,-8.7),.138,5)

# The enclosing rectangle includes the full rotated canvas, even when the
# sprite editor changes the scale. Never spawn the visible stone inside the HUD.
func sample_at(age:float,top:float=0.):
    age_frames=age
    if age<0.:
        launch=top-maxf(133.,launch_bounds.end.y+2.)
    queue_redraw()

func h(x):return fposmod(sin(x*36.743+54.2)*47356.262,1.)
func mixa(c,a):return Color(c,clampf(a,0.,1.))
func shine(p,w,ht,col,energy):
    if energy<.01 or ht<1. or w<1.:return
    draw_texture_rect(LIGHT,Rect2(p-Vector2(w,ht)*.5,Vector2(w,ht)),false,mixa(col,energy))
func spike(a,b,w,col,bias=.27):
    if w<.17 or a.distance_squared_to(b)<.5 or col.a<.01:return
    var c=a.lerp(b,bias)
    var n=(b-a).normalized().orthogonal()*w
    draw_colored_polygon(PackedVector2Array([a,c+n,b,c-n]),col)
func oval(pos,rx,ry,c):
    if rx<.1 or ry<.1 or c.a<=.01:return
    draw_set_transform(pos,0.,Vector2(1.,ry/rx))
    draw_circle(Vector2.ZERO,rx,c,true,-1,true)
    draw_set_transform(Vector2.ZERO)
func rim(pos,rx,ry,angle,arc,w,c):
    if w<.22 or rx<2. or ry<1.:return
    w=minf(w,ry*.55)
    var poly=PackedVector2Array()
    var steps=25
    for j in steps:
        var a=angle+arc*(float(j)/(steps-1)-.5)
        poly.append(pos+Vector2(cos(a)*rx,sin(a)*ry))
    for j in steps:
        var x=float(steps-j-1)/(steps-1)
        var a=angle+arc*(x-.5)
        var gain=sin(PI*x)*w
        poly.append(pos+Vector2(cos(a)*(rx-gain),sin(a)*(ry-gain)))
    # Taper the ends to points without repeated polygon vertices.
    draw_colored_polygon(poly.slice(0,steps)+poly.slice(steps+1,steps*2-1),c)

func leaf(p,dir,length,col,alpha):
    if length<1. or alpha<.03:return
    var along=Vector2.from_angle(dir)*length
    var across=along.orthogonal()*.42
    var m=p+along*.1
    draw_colored_polygon(PackedVector2Array([p-along,m+across,p+along,p-across*.77]),mixa(INK,alpha))
    draw_colored_polygon(PackedVector2Array([p-along,m+across*.85,p+along]),mixa(col,alpha))
    draw_colored_polygon(PackedVector2Array([p-along,p-across*.57,p+along]),mixa(Color("4a8a45"),alpha))
    spike(p-along,p+along,.65,mixa(IVORY,alpha*.8))

func pebble(p,angle,r,alpha,hot=0.):
    if r<.6 or alpha<.04:return
    var v=Vector2.from_angle(angle)*r
    var n=v.orthogonal()
    var a=p-v*.86-n*.46
    var b=p-v*.48+n*.78
    var c=p+v*.78+n*.56
    var d=p+v*.94-n*.23
    var e=p+v*.1-n*.73
    draw_colored_polygon(PackedVector2Array([a,b,c,d,e]),mixa(INK,alpha))
    draw_colored_polygon(PackedVector2Array([p.lerp(a,.79),p.lerp(b,.86),p.lerp(c,.91),p.lerp(d,.88)]),mixa(Color("ac9f8b").lerp(AMBER,hot),alpha))
    draw_colored_polygon(PackedVector2Array([p.lerp(a,.79),p.lerp(b,.88),p.lerp(c,.9),p+n*.16]),mixa(Color("e5dfc9").lerp(IVORY,hot),alpha))
    draw_colored_polygon(PackedVector2Array([p.lerp(d,.86),p.lerp(e,.76),p.lerp(a,.8),p+n*.16]),mixa(Color("545261"),alpha))
func shadow(i,t,fade):
    var anchor_pos=FOOT+Vector2(0,2.)
    var focus=pow(t,1.9)
    var r=(31.+66.*focus)*ROCK_SCALE[i]*.72
    oval(anchor_pos,r,12.+10.*focus,mixa(INK,(.12+focus*.36)*fade))
    oval(anchor_pos,r*.69,10.+3.*focus,mixa(INK,.34*focus*fade))
    shine(anchor_pos,245.,38.,JADE,.46*focus*fade)
    for sign_ in [-1,1]:
        var v=Vector2(sign_,0.)
        var p=anchor_pos+v*(75.+41.*focus)
        for k in 4:
            var u=clampf((t-.36-h(k+11.*sign_)*.34)*2.65,0.,1.)
            var loc=p+v*(k*12.-27.)-DOWN*(12.+h(i+k)*37.)*u
            leaf(loc,k*2.7+sign_*u*3.,(4.+h(k+sign_)*4.)*u,MOSS,fade)

func incoming(i,age,at,scale,rot):
    var center=at
    var u=clampf(1.+age/32.,0.,1.)
    var speed=u*u
    var dir=(at-Vector2(FOOT.x+SIDE[i],launch)).normalized()
    if dir.length_squared()<.2:dir=DOWN
    var n=dir.orthogonal()
    var sz=scale*3.
    var phase=94.+44.*i+age
    shine(at,354*sz,393*sz,TEAL,speed*.62)
    for j in 17:
        var seed=i*41.+j*23.
        var sign_=1. if j%2==0 else -1.
        var v=h(seed)
        var s=fposmod(phase*.047+h(seed+3.),1.)
        var x=(32.+61.*v)*sign_*sz
        var behind=(14.+s*197.)*speed
        var p=center+n*x-dir*behind
        var w=(1.1+2.*h(seed-9.))*sin(s*PI)
        var dt=(22.+h(seed+5.)*104.)*u
        spike(p-dir*dt,p,w,mixa(TEAL,.83*speed),.81)
        spike(p-dir*dt*.87,p,w*.57,mixa(MINT,.94*speed),.72)
        if j%3==0:leaf(p-dir*6.,seed+age*.185,6.*sz,MOSS,sin(PI*s))
        elif j%2==0:pebble(p,seed+age*.16,(3.+v*6.)*sz,sin(PI*s))
    # Slipstream attached to the two shoulders of this rotating piece.
    for sign_ in [-1,1]:
        var a=Vector2(128,181) if sign_<0 else Vector2(498,206)
        var root=at+((a-anchor)*scale).rotated(rot)
        for j in 3:
            var x=fposmod(float(j)*.37+phase*.083+sign_*.3,1.)
            var crest=root-dir*(48.+119.*x)*sz+n*sign_*(12.+39.*x*x)
            var k=sin(x*PI)*speed
            spike(crest-dir*43.+n*sign_*13.,crest,3.8*sz*k,mixa(TEAL,k))
            spike(crest-dir*29.+n*sign_*8.,crest,1.85*sz*k,mixa(MINT,k))
            if j==2:pebble(crest,age*.18,8.*k,k)
        var sweep=sin(phase*.47+sign_+i*7.)
        var end=root-dir*(53.+speed*(50.+39.*sweep))*sz+n*sign_*sz*(29.+sweep*4.)
        var axis=n*sign_
        spike(end-axis*14.,root+dir*27.,12.*sz,mixa(TEAL,.31*speed),.83)
        spike(end-axis*12.,root+dir*28.,4.3*sz,mixa(JADE,.68*speed),.89)
        spike(end+axis*4.,root+dir*14.,1.57*sz,mixa(MINT,.87*speed),.91)
        var wing=at+axis*67.*sz
        spike(wing-dir*(79.+26.*sweep)*speed+axis*16.,wing+dir*18.,3.1*sz,mixa(IVORY,.67*speed),.73)
    var pos=at-(anchor*scale).rotated(rot)
    draw_set_transform(pos,rot,Vector2.ONE*scale)
    draw_texture_rect(art,Rect2(0,0,627,627),false)
    var build=smoothstep(.21,.98,u)
    # The hairline light follows the same cuts that separate at impact.
    for j in seams.size():
        var line=seams[j]
        var intense=build*(.69+.3*h(j+i))
        if j%3==0:intense*=build
        draw_polyline(line,mixa(Color("0b3145"),intense),14.,true)
        draw_polyline(line,mixa(TEAL,intense),9.,true)
        draw_polyline(line,mixa(JADE,intense),6.,true)
        draw_polyline(line,mixa(IVORY,intense),2.6,true)
    draw_set_transform(Vector2.ZERO)
    var jewel=at+((Vector2(334.,232.)-anchor)*scale).rotated(rot)
    shine(jewel,132.,111.,JADE,build*.43)
    shine(jewel,31.,29.,MINT,build*.93)
    var pressure=smoothstep(.64,1.,u)
    if pressure>.02:
        var spot=at+dir*38.*sz
        rim(spot,73.*sz,52.*sz,PI*.5,2.38,4.2,mixa(IVORY,pressure*.87))
        rim(spot,81.*sz,58.*sz,PI*.48,1.73,2.,mixa(JADE,pressure))
        for sign_ in [-1.,1.]:
            var a=spot+n*sign_*69.*sz+dir*17.*sz
            spike(a,a-dir*102.*pressure,2.25*sz,mixa(IVORY,pressure))

func flight_y(y,vy,t,ground,g,bounce):
    # Solve the first time of contact and two diminishing rebounds analytically.
    var gap=maxf(0.,ground-y)
    var speed=sqrt(vy*vy+2.*gap*g)
    var land=(speed-vy)/g
    if t<land:return y+vy*t+.5*g*t*t
    t-=land
    speed*=bounce
    for j in 2:
        var span=2.*speed/g
        if t<span:return ground-speed*t+.5*g*t*t
        t-=span
        speed*=.42
    return ground

func broken(i,t,p,scale,rot):
    for j in pieces.size():
        var part=pieces[j]
        var c=p+((part.center-anchor)*scale).rotated(rot)
        var seed=h(i*23.+j)
        var v=part.velocity*Vector2(.86+.23*seed,.89+.18*seed)
        var decay=1.-smoothstep(20.+j*.3,35.+3.*seed,t)
        if decay<.02:continue
        var ground=FOOT.y-(30.-j*.9)*scale*2.4+seed*8.-5.
        var y=flight_y(c.y,v.y,t,ground,1.43,.25)
        var dist=v.x*(1.-exp(-.060*t))/.060
        var pos=Vector2(c.x+dist,y)
        var angle=rot+part.spin*minf(24.,t)
        var sz=scale*(1.-.39*smoothstep(.5,11.,t))*(.33+.67*decay)
        var tint=1.-smoothstep(0.,6.,t)
        oval(Vector2(pos.x,FOOT.y+1.),34.*sz*3.,5.,mixa(INK,.35*decay*smoothstep(FOOT.y-93.,FOOT.y,y)))
        # Give each rotating fragment a dark core and a freshly exposed lit face.
        var depth=smoothstep(.15,4.,t)*decay*(.68+.54*seed)
        var thick=Vector2(4.+3.*sin(angle),9.+2.*cos(angle))*depth
        for sl in [1.,.72,.46,.22]:
            draw_set_transform(pos+thick*sl,angle,Vector2.ONE*sz)
            var rock=Color("222036") if sl>.88 else Color("626276") if sl>.56 else Color("83828e")
            rock=rock.lerp(Color("48ecc4"),tint*.71*(1.-sl))
            draw_polygon(part.points,PackedColorArray([mixa(rock,decay)]),part.uv,art)
        draw_set_transform(pos,angle,Vector2.ONE*sz)
        draw_polygon(part.points,PackedColorArray([mixa(Color.WHITE.lerp(MINT,tint*.31),decay)]),part.uv,art)
        draw_set_transform(Vector2.ZERO)
        if t<9.:
            shine(pos,122.*tint,99.*tint,JADE,tint*.83)

func chips(i,t,at):
    for j in 38:
        var seed=74.*i+j*7.9
        var side=1. if j%2==0 else -1.
        var z=h(seed)
        var a=t-h(seed+81.)*3.
        if a<0:continue
        var f=1.-smoothstep(14.,21.+z*17.,a)
        if f<=.01:continue
        var speed=(4.+z*15.)*(.92+.19*h(seed+21.))
        var d=Vector2(side,lerpf(-1.22,1.32,h(seed+12.))).normalized()
        var start=at+d*(13.+h(seed+220.)*31.)
        var projected=(1.-exp(-a*.043))/.043
        var r=(2.7+8.*h(seed+4.))*f
        var y=flight_y(start.y,d.y*speed,a,FOOT.y-r*.5-5.+h(seed+43.)*12.,1.22,.39)
        var p=Vector2(start.x+d.x*speed*projected,y)
        if j%5==1:
            leaf(p,seed+a*.31,r*1.12,MOSS,f)
        else:
            if a<10.:
                spike(p-d*27.*(1.-a/10.),p,1.8,mixa(IVORY,(1.-a/10.)*.88))
            pebble(p,seed+a*(.13+.16*z),r,f,1.-smoothstep(0.,9.,a))
func puff(loc,r,seed,alpha):
    # A scalloped stone-dust silhouette with a sharp lit ridge and a lower shadow.
    if r<2. or alpha<.03:return
    var shell=PackedVector2Array()
    var step=TAU/36.
    for j in 36:
        var a=j*step
        var distance=r*(.88+.113*sin(a*4.+seed)+.057*cos(7.*a+seed))
        shell.append(Vector2(cos(a),sin(a)*.74)*distance)
    draw_set_transform(loc)
    draw_colored_polygon(shell,mixa(Color("61574d"),alpha*.86))
    draw_set_transform(loc-Vector2(1,r*.14),0.,Vector2(.94,.89))
    draw_colored_polygon(shell,mixa(Color("c3a576"),alpha))
    draw_set_transform(loc-Vector2(1,r*.33),0.,Vector2(.86,.64))
    draw_colored_polygon(shell,mixa(Color("edd5a1"),alpha*.92))
    draw_set_transform(Vector2.ZERO)
    rim(loc-UP*(-.24*r),r*.79,r*.55,4.49,1.93,2.4,mixa(IVORY,alpha*.85))

func ground_hit(i,age):
    var t=age-8.
    if t<0. or t>=38.:return
    var force=ROCK_SCALE[i]*.66
    var swell=1.-exp(-t*.142)
    var fade=1.-smoothstep(4.,24.,t)
    var r=(55.+177.*swell)*force
    var at=FOOT+Vector2(0.,2.)
    shine(at,354.,75.,AMBER,fade*.56)
    if fade>.01:
        rim(at,r,13.+17.*swell,.53*PI,2.76,6.*fade,mixa(INK,fade*.81))
        rim(at-UP*2.,r,13.+17.*swell,.53*PI,2.76,3.8*fade,mixa(IVORY,fade))
        rim(at,r*.78,9.+15.*swell,.44*PI,2.83,2.9*fade,mixa(AMBER,fade))
    for sign_ in [-1.,1.]:
        var v=Vector2(sign_,0.)
        var origin=at+v*48.
        if fade>.05:
            for j in 6:
                var edge=origin+v*(14.+19.*j+14.*h(i+j))
                var tail=edge+v*(68.+19.*h(i*78.+j))*swell
                var col=IVORY if j%2 else GRIT
                spike(edge+UP*(3.+h(j*91.)*10.),tail+UP*7.,(1.+h(j*7.))*fade,mixa(col,fade))
        for j in 7:
            var x=h(17.*i+sign_*j*13.)
            var a=t-(.35+j*.59+x*4.)
            if a<0:continue
            var life=a/(16.+11.*x)
            if life>=1.:continue
            var s=sin(PI*life)
            var lift=h(i*41.+j*35.+sign_*52.)
            var pos=origin+v*((9.+j*21.)+(28.+lift*51.)*life)+UP*(3.+life*(14.+76.*x)+lift*10.)
            puff(pos,(12.+19.*x)*sqrt(s)*force,25.*x,.80*(1.-smoothstep(.31,1.,life)))
        for j in 14:
            var x=h(i*23.+j*13.+sign_)
            var a=t-(3.+j*.34)
            if a<0. or a>23.:continue
            var len=11.+x*12.
            var f=1.-a/len
            if f<0:continue
            var dir=(v+UP*x*.65).normalized()
            var loc=origin+v*(36.+x*52.)+dir*(126.*(1.-f))+DOWN*a*a*.2
            spike(loc-dir*f*27.,loc,2.35*f,mixa(IVORY,f))
            if j%3==0:pebble(loc,x*6.+a*.29,4.9*f,1.)

func contact(i,t,at,scale):
    if t>=19.:return
    var m=scale*3.
    var flash=exp(-t*.34)
    var p=at+DOWN*36.*m
    var f=1.-smoothstep(.4,8.75,t)
    var a=1.-exp(-t*.32)
    shine(p,311.*m,316.*m,TEAL,f*.64)
    shine(p,490.*m,81.*m,AMBER,flash*.86)
    var n=1.-smoothstep(1.,16.,t)
    if n>.02:
        for j in range(3):
            var r=(57.+107.*a)*m*(1.-.12*j)
            var tilt=PI*.5 if j<2 else PI*1.5
            var width=(6.3 if j==0 else 3.2)*n
            rim(p,r,r*(.58 if j==2 else .41),tilt,2.66,width,mixa(TEAL,n))
            rim(p-UP*2.,r,r*(.58 if j==2 else .41),tilt,2.66,width*.64,mixa(IVORY,n))
    if f>.01:
        # A downward impulse with a short hot core, then a readable opening.
        for j in 17:
            var seed=i*81.+j*13.
            var angle=j*2.39996+i*.64
            var d=Vector2.from_angle(angle)
            var power=(.62+.51*h(seed))*(1.38 if d.y>.5 else .93)
            var size=power*(60.+68.*a)*m
            var end=p+d*size
            var back=p+d*size*(.16+.63*a)
            var w=(7.1+3.*h(seed+8.))*f*m
            var hue=AMBER if j%3 else JADE
            spike(back-d*14.,end,w*1.65,mixa(CINDER if j%3 else TEAL,f*.91))
            spike(back-d*10.,end,w*1.08,mixa(hue,f))
            spike(back-d*7.,end-d*11.,w*.47,mixa(IVORY,f*1.45))
        var down=(FOOT-p).length()
        for sign_ in [-1.,1.]:
            var v=(DOWN+R*sign_*.37).normalized()
            var lead=p+v*down*(.68+.41*a)
            var root=p+v*down*a*.54
            spike(root,lead,9.*f,mixa(AMBER,f))
            spike(root,lead,4.3*f,mixa(IVORY,f))
        var flare=1.-smoothstep(0.,5.,t)
        spike(p-Vector2(165.,-19.)*m,p+Vector2(165.,-19.)*m,5.*flare,mixa(IVORY,flare),.5)
        shine(p,183.*m,169.*m,AMBER,f*.9)
        shine(p,105.*m,100.*m,IVORY,flash)
        if flash>.1:draw_circle(p,21.*flash,IVORY,true,-1,true)
    for j in 24:
        var v=Vector2.from_angle(2.4*j+i)
        var u=t/(10.+h(j*9.)*8.)
        if u>1.:continue
        var loc=p+v*(46.+u*(99.+73.*h(j*1.3+i)))+DOWN*u*u*27.
        spike(loc-v*35.*(1.-u),loc,2.7*(1.-u),mixa(IVORY if j%3 else JADE,1.-u))

func stone(i,age):
    var scale=factor*ROCK_SCALE[i]
    var rot=LEAN[i]
    var at=FOOT+Vector2(0.,-220.)
    if age<0.:
        var u=clampf(1.+age/32.,0.,1.)
        var origin=Vector2(FOOT.x+SIDE[i],launch)
        var pos=origin.lerp(at,.14*u+.86*u*u)
        var angle=rot+SPIN[i]*(1.-u)
        shadow(i,u,1.)
        incoming(i,age,pos,scale,angle)
    else:
        var t=maxf(0.,age-1.)
        shadow(i,1.,1.-smoothstep(0.,8.,age))
        if age<1.:incoming(i,0.,at,scale,rot)
        else:broken(i,t,at,scale,rot)
        chips(i,t,at+DOWN*32.)
        contact(i,age,at,scale)
        ground_hit(i,age)

func _draw():
    stone(variant_index,age_frames)
