extends Node2D
# Layered geometric discharges. Each branch has a dark silhouette, red corona,
# crisp broken edge and a short hot interior, visible at the combat camera scale.
const RED=Color("f00625")
const BLACK=Color("120916")
const LIT=Color("ffb29c")
const HOT=Color("ff3741")
var f=0.
var point=Vector2.ZERO
var r=0.
var top=Vector2.ZERO
var bottom=Vector2.ZERO
var energy=0.
var grow=0.
var hit=0.
var flare=0.
var decay=0.
func render(t,center,size,a,b,live,amount,strike,bloom,release):
    f=t
    point=center
    r=size
    top=a
    bottom=b
    energy=live
    grow=amount
    hit=strike
    flare=bloom
    decay=release
    queue_redraw()

func rnd(n):
    return fposmod(sin(n*16.1763+33.41)*49312.645,1.)
func tint(col,a):
    return Color(col,clampf(a,0.,1.))
func v(a):return Vector2.from_angle(a)

func bolt(start,end,k,width,amp,power,branch=true):
    if power<.025:return
    var vein=PackedVector2Array([start])
    var axis=end-start
    var normal=axis.normalized().orthogonal()
    for i in range(1,8):
        var u=i/8.
        var off=(rnd(k+float(i)*.83)-.5)*amp
        vein.append(start+axis*(u+.092*(rnd(k*.27+i)-.5))+normal*off*sin(u*PI))
    vein.append(end)
    draw_polyline(vein,tint(RED,.28*power),width*5.,true)
    draw_polyline(vein,tint(BLACK,.97*power),width*2.9,true)
    draw_polyline(vein,tint(RED,power),width*1.65,true)
    for i in range(1,7):
        if rnd(k*2.+i)>.22:draw_line(vein[i],vein[i+1],tint(LIT,power*.85),width*.65,true)
    if branch:
        var s=vein[3]
        var d=axis.rotated((-.79 if rnd(k)<.5 else .79))*.54
        bolt(s,s+d,k+303.,width*.55,amp*.61,power*.91,false)

# A taper on both sides of each broken orbital segment, with an ink-dark centre.
func shard(angle,length,radius,w,opacity,spin,tilt=0.,ratio=1.):
    if opacity<.015:return
    var path=PackedVector2Array()
    var colors=PackedColorArray()
    var light=PackedVector2Array()
    for j in 49:
        var t=j/48.
        var axis=v(angle+length*(t-.5))
        var radial=(axis*Vector2(1.,ratio)).rotated(tilt)
        var pt=point+radial*(radius+spin*(t-.5))
        var amp=pow(maxf(0.,sin(t*PI)),.74)*(.68+.7*t)
        var side=(axis*Vector2(ratio,1.)).rotated(tilt)
        path.append(pt)
        light.append(pt+side*amp*w*.43)
        colors.append(tint(RED,opacity*amp))
    draw_polyline_colors(path,colors,w+1.5,true)
    for i in colors.size():colors[i]=tint(BLACK,colors[i].a)
    draw_polyline_colors(path,colors,w,true)
    for i in colors.size():colors[i]=tint(HOT,colors[i].a)
    draw_polyline_colors(light,colors,1.08,true)
func _draw():
    if energy<.01:return
    var frame=floor(f*.242)
    var live=energy*(1.-grow)
    if f<95.:
        for i in 3:
            var angle=i*TAU/3.+f*.123
            shard(angle,1.92,r+4.,3.2,live,9.)
        # Alternating contact points under each glove. The outside forks extend
        # past the black silhouette, rather than disappearing into the corona.
        for j in 2:
            var palm=top if j==0 else bottom
            var k=frame+59.*j
            palm=palm.lerp(point+v(.66 if j==1 else -2.52)*r,smoothstep(78.,85.,f))
            var offset=-1. if j==0 else 1.
            var a=(palm-point).angle()
            var source=point+v(a+offset*.71)*r*.77
            var target=palm+Vector2(8.*(rnd(k)-.5),0.)
            var joint=point+v(a+offset*(.63+.32*rnd(k)))*(r+14.+rnd(k+1.)*7.)
            bolt(source,joint,k,1.05,9.,live)
            bolt(joint,target,k+51.,.94,9.,live,false)
            bolt(point+v(a-offset*.45)*r*.87,target+Vector2(-6.,1.),k+87.,.66,8.,live,false)
        for j in 4:
            var a=j*PI*.5+frame*.69
            var t=rnd(frame+j*71.)
            bolt(point+v(a)*r,point+v(a+.52)*(r+11.+14.*t),frame+j*47.,.72,12.,live*(.22+.61*t),false)
    if f<81.:return
    var burst=exp(-pow((f-93.)/8.,2.))
    var strength=energy*(.62+.31*flare+.42*hit)
    if burst>.02:
        for j in 32:
            var a=j*2.4+rnd(j)*.41
            var inner=47.+rnd(j+23.)*101.+maxf(0.,f-86.)*5.2
            var outer=inner+8.+rnd(j+5.)*35.
            var start=point+v(a)*inner
            var end=point+v(a+.013)*outer
            var cusp=start.lerp(end,.33)+v(a+PI*.5)*(1.+rnd(j+4.)*2.)
            draw_colored_polygon(PackedVector2Array([start,cusp,end]),tint(RED,energy*burst))
            draw_line(start,cusp,tint(BLACK,energy*burst),1.31,true)
            if j%5==1:bolt(start,end,frame+j,.94,16.,burst*energy)
    # Rotating fragments guard the front. The shorter return arcs leave the
    # centre, face and hands readable between strikes.
    for j in 6:
        var a=PI+TAU*j/6.+f*.006
        var half=.50+.19*sin(f*.036+1.2*j)
        var alpha=(.72+.21*cos(a-PI)+.17*hit)*strength
        shard(a,half,r+3.+6.*sin(f*.028+j),5.1+3.*flare,alpha,17.)
        if j%2==1:shard(a+.4,half*.74,r-8.,2.3,alpha*.8,-12.)
    # Oblique red-black accretion paths. Occlude arcs through the far side.
    for j in 2:
        var phase=f*.013+PI*j
        var tilt=-.45+.13*sin(f*.012)
        for k in 2:
            var a=phase+PI*.5*k
            if sin(a)>-.24:
                shard(a,1.41,r*1.09,3.8,energy*(.40+.53*burst)*smoothstep(0.,.61,grow),12.,tilt,.31)
    for j in 5:
        var k=floor(f*.25)+j*13.
        var a=PI+sin(j*3.1+floor(f/19.)*.76)*.90
        var p=(burst+.85*hit+.59*float(rnd(k)>.82))*energy
        bolt(point+v(a)*(r-4.),point+v(a+.25+.23*rnd(k+9.))*(r+2.),k,1.,14.,p)
    for j in 26:
        var u=fposmod(f*.014+rnd(26.+j),1.)
        var a=2.4*j+u*.48
        var at=point+v(a)*(r-7.+28.*u)
        var trail=at+v(a+1.19)*(2.+rnd(j)*7.)
        draw_line(at,trail,tint(HOT,energy*sin(u*PI)*.74),1.22,true)
