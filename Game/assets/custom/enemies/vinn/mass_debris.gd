extends "res://assets/custom/enemies/vinn/discharge.gd"

# Share the normal gravity attack's drawn fractures, tapered channels and
# red-black palette. The larger sphere has its own persistent rhythm.
var time=0.
var swallowed=0.
var storm=0.
var spin_time=0.
var spin_dir=1.
func paint(t,m,w,size_px,amount,charge,phase,direction):
    spin_time=phase
    spin_dir=direction
    storm=charge
    time=t
    f=t*21.
    gain=m
    pulse=w
    radius=size_px
    swallowed=amount
    queue_redraw()

func _draw():
    if gain<.008:return
    var born=1.-smoothstep(.72,1.66,time)
    var r=radius
    for i in 202:
        var k=h(i+.77)
        var t=fposmod(time*(.14+.27*k)+h(i+231.),1.)
        var a=i*2.399963-spin_time*.19-t*t*2.52*spin_dir
        var distance=r+12.+(1.-t)*(1.-t)*932.
        var fade=gain*smoothstep(0.,.17,t)*(1.-smoothstep(.86,1.,t))
        var dir=v(a)
        var p=dir*distance
        var along=(dir*.47+dir.orthogonal()*(.56+.9*t)*spin_dir).normalized()
        var normal=along.orthogonal()
        var length=(3.+47.*k*k)*(1.+born+.44*storm)
        var tail=p+along*length
        if i%5==2:
            # Glass splinters vanish along with the source painting.
            if swallowed>=1.:continue
            var wing=normal*length*.17
            var pts=PackedVector2Array([tail,p+wing,p-.36*along*length,p-wing*.56])
            fade*=1.-swallowed
            draw_colored_polygon(pts,Color(INK,.95*fade))
            draw_polyline(pts.slice(0,3),Color(.78,.61,.8,.58*fade),1.2,true)
            draw_line(p-wing*.56,tail,Color(EDGE,.95*fade),1.45,true)
        else:
            if k>.80:
                spike(tail,p,1.56,Color("ff7b5d"),.75*fade)
            else:
                draw_line(tail,p,Color(EDGE,.59*fade),.48+1.35*k,true)
            if k>.72:draw_circle(p,1.6,Color(LIT,.8*fade))
    if gain<.23:return
    for j in 8:
        var cycle=time*(.45+.35*h(j+23.))+.38*j
        var age=fposmod(cycle,1.)
        var key=floor(cycle)+51.*j
        var a=j*TAU/8.+.39*h(key)+(.54*age+.17*sin(age*PI))*spin_dir
        var energy=gain*pow(sin(PI*age),.74)
        var start=r*(.83+.19*h(key+37.))
        var stop=r*(1.17+.28*h(key+78.)-.12*age)
        var width=(16.+13.*h(key+79.))*gain
        fracture(a,.62+.42*h(key+74.),start,stop,r*.16,width,energy,key)
    for j in 8:
        var cycle=time*(1.67+.55*h(j+2.))+j*.62
        var age=fposmod(cycle,1.)
        var key=floor(cycle)+j*41.+23.
        var dir=1. if h(key+13.)>.26 else -1.
        var a=j*TAU/8.+.46*(h(key)-.5)+spin_time*.37+age*.24*spin_dir
        var power=gain*duration(age)
        var reach=r*(1.14+.27*h(key+23.)+.19*pulse+born*.57-.16*age)
        var span=dir*(.27+.38*h(key+31.))
        var w=2.2+1.45*h(key+22.)
        lightning(a-.32*dir,.49*dir,r*.68,r*1.03,w*.48,power*.77,key+14.,age,false)
        lightning(a,span,r*.91,reach,w,power,key,age,true)

    # A fork spreads along each wing of the disk on the opening impact
    # and on the two electrical crests. Stay outside the central shadow.
    if storm>.025:
        for j in 6:
            var az=PI*(j%2)-.14+.38*(floor(j*.5)-1.)
            var key=91.*j+floor(time/2.)
            var spread=(.33+.36*h(key+35.))*(1. if j<3 else -1.)
            var reach=r*(1.45+.84*h(key+17.)+.39*storm)
            lightning(az,spread,r*.96,reach,3.8,gain*storm,key,storm,true)

