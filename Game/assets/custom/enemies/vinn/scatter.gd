extends Node2D
# Branches start from fixed radial faults. They change brightness before their geometry changes.
var frame=0.0
const EDGE=Color("f20536")
const HOT=Color("ffb096")
const DARK=Color("0a0317")
func tick(t):
    frame=t*60.-92.
    queue_redraw()
func h(j:float)->float:
    return fposmod(sin(53.22*j+32.76)*1452.98,1.)
func cut(a:Vector2,b:Vector2,width:float,energy:float,bright:bool):
    if energy<.015 or a.distance_squared_to(b)<.04:return
    var u=(b-a).normalized().orthogonal()*width
    var p=a.lerp(b,.39)
    var path=PackedVector2Array([a,p+u,b,p-u*.58])
    draw_colored_polygon(path,Color(HOT if bright else DARK,energy))
    draw_polyline(PackedVector2Array([a,p+u,b]),Color(EDGE,energy),.87,true)

func wire(start:Vector2,stop:Vector2,seed:float,power:float,width:float):
    if power<.025:return
    var axis=stop-start
    var side=axis.normalized().orthogonal()
    var path=PackedVector2Array([start])
    for k in range(1,7):
        var offset=(h(seed+k*17)-.5)*min(15.,axis.length()*.58)
        path.append(start+axis*(k/7.)+side*offset)
    path.append(stop)
    draw_polyline(path,Color(1.,0.,.056,.21*power),width*4,true)
    draw_polyline(path,Color(DARK,power),2.85*width,true)
    draw_polyline(path,Color(EDGE,power),width*1.72,true)
    draw_polyline(path,Color(HOT,power*.85),width*.44,true)
    if width>1.0:
        var fork=path[3]+side*(9.+h(seed)*7.)+axis*.27
        cut(path[3],fork,width*1.06,power,false)
        cut(fork,fork+axis*.26,width*.69,power,true)

func _draw():
    var f=frame
    if f<0. or f>88.:return
    var lead=smoothstep(.0,2.,f)
    var hard=smoothstep(57.,68.,f)
    var live=lead*(1.-smoothstep(67.,72.,f))
    # Short, staccato inward discharges. No sideways sweep through the hand.
    for j in 35:
        var n=Vector2.from_angle(2.399963*j+.23*h(j))
        var d=h(j+81)
        var k=clampf((f-2.7*h(j-54.))/(4.+d*6.),0.,1.)
        if k>.0 and k<1.:
            var x=36.+(1.-k)*(18.+37*d)
            var gain=1.-abs(2.*k-1.)
            cut(n*(x+16.),n*(x-13.),1.3+2.9*h(j+81.),gain,j%4==0)
            if j%5==1:wire(n*(x+13),n*26.,j,gain,.9)
    # A broken, thorn-edged corona hugs the mass. Small facets blink on fixed axes.
    for j in 22:
        var a=2.399963*j+.17
        var n=Vector2.from_angle(a)
        var tangent=n.orthogonal()
        var seed=floor((f+h(j)*4.)/4.0)
        var level=h(j*1.133+seed)
        var root=36.6-3.1*hard
        var op=live*(.32+.68*level)
        var w=1.4+2.7*h(34+j)
        var p=n*(root+3.1+h(j)*3.)
        var length=8.+h(j+93.)*11.
        cut(p-tangent*length,p+tangent*length*.42+n*(w-.6),w,op,false)
        if level>.51:
            cut(p-tangent*4.,p+n*(6.+10.*level)+tangent*6.,w*.69,op,false)
    for j in 9:
        var seed=floor((f+3.*h(j))/3.)
        var a=j*TAU/9.+.18*h(seed+34.*j)
        var n=Vector2.from_angle(a)
        var level=h(seed*.53+1.71*j)
        var power=live*minf(1.,(.29+.99*hard)*.58+level*.9)
        if level>.40-hard*.14:
            wire(n*(30.-hard*3.),n*(42.+level*22.)+n.orthogonal()*(h(37.+j)-.46)*35.,seed+15.*j,power,.62+level*.76)
    # During collapse the shell cleaves along its faults. Black fragments retain
    # their hard red edge for a few frames before extinction, without a drifting tail.
    if f<65.:return
    for j in 72:
        var val=h(j*1.37+47.)
        var q=clampf((f-65.-val*5.7)/(8.+h(912.+j)*9.),0.,1.)
        if q<=0. or q>=1.:continue
        var n=Vector2.from_angle(j*2.399963+.2*val)
        var r=21.+h(j+26)*13.+(21.+62.*h(11.+j))*(1.-pow(1.-q,2.7))
        var pos=n*r
        # Keep the discharge clear of the glasses and eyes on the right.
        if n.x>.42:pos.x*=1.-.44*smoothstep(.42,.93,n.x)
        var strength=smoothstep(0.,.12,q)*(1.-smoothstep(.34,1.,q))
        var axis=(n+n.orthogonal()*(h(j*3.2)-.5)*1.6).normalized()
        var width=(2.+3.7*val)*(1.-q*.72)
        var extent=axis*(width*2.45)
        cut(pos-extent,pos+extent,width,strength,j%9==0)
        if j%4==0:
            wire(pos-extent*2.8,pos+extent*1.25,j+floor(q*4.),strength,1.15)
