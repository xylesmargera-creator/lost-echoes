extends Node2D
# All geometry here is relative to the target. No emitter or path from the caster.
const EDGE=Color("f10b2b")
const LIT=Color("ff4050")
const RUBY=Color("c10824")
const WINE=Color("690b24")
const INK=Color("190918")
const GLOW=Color("fe102c")
var f=0.
var radius=0.
var pulse=0.
var gain=0.
func play(i,r,k,g):
    f=float(i)
    radius=r
    pulse=k
    gain=g
    queue_redraw()
func h(j:float):
    return fposmod(sin(53.22*j+32.76)*1452.98,1.)
func unit_range(x):
    return clampf(x,0.,1.)
func v(a):return Vector2.from_angle(a)

func spike(a:Vector2,b:Vector2,w:float,c:Color,alpha:float):
    if alpha<.012 or w<.04 or a.distance_squared_to(b)<.04:return
    var u=(b-a).orthogonal().normalized()*w
    var mid=a.lerp(b,.39)
    draw_colored_polygon(PackedVector2Array([a,mid+u,b,mid-u*.72]),Color(c,alpha))
    draw_polyline(PackedVector2Array([a,mid+u,b]),Color(EDGE,alpha*.9),.84,true)

# Taper both colour and alpha. Keep the low-energy end transparent even at full charge.
func strand(line,colour,width,alpha,fade_in,fade_out):
    if alpha<.012 or line.size()<2:return
    var colors=PackedColorArray()
    for n in line.size():
        var t=n/float(line.size()-1)
        var mask=smoothstep(-.02,fade_in,t)*(1.-smoothstep(fade_out,1.,t))
        # At the top of the sphere, let the current fall behind the silhouette.
        var face=Vector2(-13.,-87.) if f>=101. else Vector2(17.,-111.)
        mask*=.17+.83*smoothstep(12.,34.,line[n].distance_to(face))
        colors.append(Color(colour,clampf(alpha*mask,0.,1.)))
    draw_polyline_colors(line,colors,width,true)

# A short wedge of the warped shell. The flanks flex at different rates.
func fracture(a,span,r0,r1,bow,w,energy,seed):
    if energy<.015:return
    var outer=PackedVector2Array()
    var inner=PackedVector2Array()
    var opacity=[]
    var shift=seed*39.+f*.103
    for j in 17:
        var t=j/16.
        var fade=sin(PI*t)
        var crimp=(h(seed*12.+j)-.46)*.84
        var root=lerpf(r0,r1,t)+fade*(bow+w*(sin(shift+t*7.)*.6+crimp))
        var along=v(a+span*t+fade*w/maxf(30.,root)*.4*cos(t*13.+shift))
        var peak=1.+1.47*float(j==7 or j==11)-.53*float(j==8 or j==12)
        var width=(.60+.49*sin(3.*t+.15)+.43*crimp)*w*fade
        var k=energy*smoothstep(0.,.21,t)*(1.-smoothstep(.47,1.,t))
        if f>=101.:k*=.15+.85*smoothstep(13.,33.,(along*root).distance_to(Vector2(-13.,-87.)))
        var p=along*(root+width*peak)
        var q=along*(root-width*.34)
        if j>0:
            var ka=opacity[j-1]
            draw_primitive(PackedVector2Array([outer[j-1],p,q,inner[j-1]]),PackedColorArray([Color(INK,ka),Color(INK,k),Color(WINE,k*.86),Color(WINE,ka*.86)]),PackedVector2Array())
        outer.append(p)
        inner.append(q)
        opacity.append(k)
    strand(outer,INK,1.44,.89*energy,.18,.50)
    strand(inner,GLOW,4.0,.3*energy,.2,.52)
    strand(inner,EDGE,1.19,.96*energy,.2,.49)

# Electrical channels are seeded per discharge, with an afterglow over several frames.
func current(path,weight,intensity,warm,thin=false):
    if intensity<.026:return
    var front=.11 if not thin else .035
    strand(path,Color("cf001e"),weight*9.2,intensity*.18,front,.45)
    strand(path,Color("ff0025"),weight*4.0,intensity*.40,front,.56)
    strand(path,Color("fa001e"),weight*1.98,intensity*.89,front,.70)
    strand(path,Color("ff4252"),weight*1.05,intensity*1.07,front,.68)
    strand(path,Color("fff1d2"),weight*.49,intensity*warm,front,.55)

func lightning(a:float,span:float,near_r:float,far_r:float,width:float,k:float,seed:float,age:float,shoot:bool):
    if k<.025:return
    var line=PackedVector2Array()
    var count=16
    var space=minf(1.,far_r/95.)
    var twitch=.85*sin(f*1.98+seed)
    for i in range(count+1):
        var t=i/float(count)
        var curve=sin(PI*t)
        var step=seed*167.+i*1.12
        var radial=(h(step)*2.-1.)*(7.6+4.9*float(i%3==0))
        var crack=sin(t*12.+seed)*4.6+cos(t*6.+age*4.)*2.7
        var reach=lerpf(near_r,far_r,t)+curve*(radial+crack+twitch*h(step+.87)*2.1)*space
        var az=a+span*(.61*t+.39*t*t)+curve*(h(step+3.1)-.5)*.167
        line.append(v(az)*reach)
    var heat=.76+.29*cos(age*7.7)
    for j in (3 if shoot else 1):
        var base=2+j*4+int(h(seed+j)*3.)
        var p=line[base]
        var dir=(line[base+1]-line[base-1]).normalized().rotated((.41+.87*h(seed+j*5.))*(1. if j%2==0 else -1.))
        var side=dir.orthogonal()
        var branch=PackedVector2Array([p])
        var extent=(17.+22.*h(seed+4.*j))*space*(1. if shoot else .55)
        for i in range(1,8):
            var x=i/7.
            var b=dir*(x+(h(seed+j+i)-.5)*.15)+side*((h(seed+i+j*7.6)-.5)*.31+x*x*.18)
            branch.append(p+b*extent)
        current(branch,width*.54,k*.86,heat*.71,true)
        if j==0 and shoot:
            var twig=PackedVector2Array([branch[3],branch[3]+side*4.,branch[4]+side*6.,branch[4]+side*13.+dir*7.])
            current(twig,width*.41,k*.73,.61,true)
    current(line,width,k,heat)
    if shoot and line[5].distance_to(Vector2(-13.,-87.))>25.:
        draw_circle(line[5],width*1.47,Color(Color("ff283b"),.52*k),true,-1.,true)
        draw_circle(line[5],width*.66,Color(Color("ffefd8"),.92*k),true,-1.,true)

func duration(t):
    return smoothstep(-.035,.13,t)*(1.-smoothstep(.18,1.,t))*(.87+.13*cos(t*14.))
func wind_in():
    var q=unit_range((f-68.)/32.)
    var swell=sin(PI*q)
    var small=1.-q
    var turn=5.1*q+3.45*q*q
    for j in 4:
        var a=turn+j*TAU/4.+.38*h(j)
        var r=(117.+48.*h(j+13.))*pow(small,.81)+13.
        var span=1.89+.83*swell+.30*h(j)
        var stop=5.+r*(.09+.19*h(j*13.))
        var power=smoothstep(.0,.21,q)*(1.-smoothstep(.955,1.,q))
        fracture(a,span,r,stop,-3.,(4.+4.7*h(j+85.))*(.43+.65*swell),power,j)
        var age=fposmod(f-67.+2.68*j,10.)/10.
        var seed=floor((f-67.+2.68*j)/10.)+j*71.
        lightning(a+span*.07,span*.83,r*.94,stop+6.,1.54,power*(.30+.7*duration(age)),seed,age,false)
    for j in 65:
        var start=h(j+21)*.51
        var z=unit_range((q-start)/(1.-start))
        var opacity=sin(z*PI)
        if opacity<.02:continue
        var r=(1.-pow(z,1.52))*(71.+95.*h(j+43))
        var a=j*2.399963+turn*(.51+.55*h(j+16))
        var dir=v(a)
        var c=dir*r
        var t=dir.orthogonal()*(.32+.68*(1.-z))-dir*.31
        spike(c-t*(6.+h(j)*22.),c+t*5.,.53+2.2*h(11.+j),EDGE if j%3==0 else INK,opacity)
    draw_circle(Vector2.ZERO,2.+11.*pow(q,4.),Color(INK,.98*q),true,-1,true)


func crown():
    var elapsed=f-101.
    var p=radius/54.
    var show=gain*smoothstep(99.,103.,f)*(1.-smoothstep(175.,184.,f))
    # Each dark fault has its own lifetime, shear and drift. Leave broad open spaces.
    for j in 6:
        var w=elapsed/(19.+9.*h(j+31.))+j*.391
        var age=fposmod(w,1.)
        var seed=floor(w)+61.*j
        var a=j*TAU/6.+.57*h(seed)+.54*age+.17*sin(age*PI)
        var span=.72+.47*h(seed+74.)
        var r0=p*(42.+17.*h(seed+37.))
        var r1=p*(77.+30.*h(seed+78.)-17.*age)
        var width=(7.+4.*h(seed+79.))*p
        fracture(a,span,r0,r1,12.*p,width,show*pow(sin(PI*age),.79),seed)
    # A thin, uneven red fault on the surface, then an outward discharge beyond it.
    for j in 7:
        var cycle=11.+3.*h(j+6.)
        var w=(elapsed+1.+float(j)*cycle/7.)/cycle
        var age=fposmod(w,1.)
        var seed=floor(w)+j*33.+15.
        var side=1. if h(seed+13.)>.26 else -1.
        var az=j*TAU/7.+.55*(h(seed)-.5)+elapsed*.027+age*.24
        var visible=show*duration(age)
        var reach=(104.+41.*h(seed+23.)+pulse*8.-age*22.)*p
        var angle=side*(.35+.68*h(seed+31.))
        var wt=1.66+.89*h(seed+22.)
        lightning(az-.32*side,.49*side,radius*.46,radius*1.08,wt*.55,visible*.78,seed+14.,age,false)
        lightning(az,angle,radius*.82,reach,wt,visible,seed,age,true)
    for j in 48:
        var q=fposmod(h(j*3.4)+elapsed*.019,1.)
        var angle=j*2.399963+elapsed*.042+q*.7
        var r=(114.-q*42.+25.*h(13.+j))*p
        var tip=v(angle)*r
        var strength=sin(q*PI)*show
        if j%4==1:
            spike(tip,tip+v(angle+.89)*7.,1.4,INK,strength)
        else:
            draw_circle(tip,1.0+1.35*h(j),Color(EDGE if j%3!=0 else INK,strength*.76),true,-1,true)
func erupt():
    # Keep one outward burst. Channels start outside the central void.
    var u=unit_range((f-100.)/13.)
    var start=1.-pow(1.-u,2.73)
    var op=sin(PI*pow(u,.63))
    for j in 15:
        var a=j*2.399963+.14*h(j)
        var n=v(a)
        var reach=51.+h(j+24)*86.
        var head=n*(radius+reach*start)
        var gap=.78+.36*h(j+13.)
        var tail=n.rotated(.08+.09*h(j))*(radius*gap+reach*u*u*.91)
        var w=1.6+h(j+31.)*4.2
        spike(tail,head,w,INK if j%3 else LIT,.79*op)
    for j in 6:
        var r=radius*.68+69.*start
        var a=j*TAU/6.+.22*u+.2*h(j+28.)
        fracture(a,.90,1.10*r,r*1.45,7.*start,4.0,op,j+21.)
        lightning(a,.29+.39*h(j+11.),radius*.84,r*(1.39+.29*h(j+81.)),2.0,op*.97,j+98.,u,true)
func _draw():
    if f<69. or f>=190.:return
    if f<100.:wind_in()
    if f>100. and f<184.:crown()
    if f>100. and f<113.:erupt()
    if f>=175.:
        var q=unit_range((f-175.)/14.)
        for j in 24:
            var a=j*2.399963+q*2.8
            var r=(61.+54.*h(j))*(1.-q)
            spike(v(a)*r,v(a+.35)*r*.58,2.9*(1.-q),INK,sin(q*PI))
            if j%6==0:
                lightning(a,.57,r*.21,r*1.31,1.24,sin(q*PI),j+33.,q,false)
