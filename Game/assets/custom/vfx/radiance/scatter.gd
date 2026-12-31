extends Node2D
var kind=0
var frame=0
var muzzle=Vector2.ZERO
var goal=Vector2.ZERO
var ground=0.
var impacts=[]
var fire=0
var stop=0
const GOLD=Color(1,.63,.055)
const ICE=Color(.19,.89,1.)
const VIOLET=Color(.49,.39,1)
const AMBER=Color(1,.2,.04)
func tick(k,t,m,g,y,u,left):
    kind=k;frame=t*60.;muzzle=m;goal=g;ground=y
    fire=frame-u*60.;stop=frame+left*60.
    queue_redraw()
func h(i):
    return fposmod(sin(i*352.195+12.4)*772.47,1.0)
func facet(p,d,w,l,tint,a):
    var n=Vector2(-d.y,d.x)
    var pts=PackedVector2Array([p+d*l,p+n*w,p-d*l*.69,p-n*w])
    draw_colored_polygon(pts,Color(tint.darkened(.21),a))
    draw_colored_polygon(PackedVector2Array([pts[0],pts[1],pts[2]]),Color(tint.lightened(.67),a))
    draw_line(pts[0],pts[3],Color(1,1,1,a),1.25,true)
func mote(p,d,w,l,tint,a):
    draw_line(p-d*l,p,Color(tint,a*.24),w*2.7,true)
    draw_line(p-d*l,p,Color(tint,a),w,true)
    draw_line(p-d*l*.44,p,Color(1,.98,.86,a*.95),w*.61,true)
func _draw():
    var t=frame/60.
    if frame<30:return
    var u=(frame-fire)/60.
    var last=(frame-stop)/60.
    var g=goal
    if u<0 and kind!=0:
        var w=clampf((frame-30.)/float(fire-30),0.,1.)
        for i in range(23 if kind==1 else 50):
            var phase=fposmod(u*(1.4+h(i)*1.5)+h(i+170),1.)
            var p=Vector2.from_angle(i*4.32+u*.64)
            var k=muzzle+p*(1.-phase*phase)*(170.+h(i+32)*140.)
            if kind==2:
                k.y=lerp(muzzle.y,k.y,.75)
                mote(k,-p,1.5+h(i+60)*3.,8.+43.*phase*phase,AMBER,w*sin(PI*phase))
            else:
                facet(k,p,4.+h(i+1)*4.,7.+h(i+64)*11.,ICE,w*sin(PI*phase))
    if kind==0 and u>.55 and last<.22:
        for i in range(12):
            var delta=(u-.55)*.21
            var dir=Vector2.from_angle(i*TAU/12.+delta)
            var hit_age=clampf((u-.55-i*.015)/.34,0.,1.)
            var p=g+Vector2(0,-187)+dir*(191.+(1.-hit_age)*120.)
            facet(p,dir,6.,21.+(17. if i%3==0 else 0.),GOLD,(1.-smoothstep(-.15,.22,last))*hit_age)
    if kind==0 and last<.2:
        for i in range(41):
            var c=fposmod(t*1.35+h(i)*2.,1.)
            var a=smoothstep(.55,1.28,t)*sin(PI*c)*(1.-smoothstep(-.3,.19,last))
            var p=Vector2(g.x+(h(i+86)-.5)*356.,ground*(1.-c))
            facet(p,Vector2.UP,1.5+h(i+22)*3.,4.+h(i+8)*11.,GOLD,a)
    if kind==2 and u>=0:
        for j in range(5):
            for i in range(18):
                var seed=j*51+i
                var age=u-j*.078
                if age<0 or age>.61:continue
                var dir=Vector2.from_angle(h(seed+1)*3.2+1.5)
                var v=dir*(340.+h(seed+18)*588.)
                var p=muzzle+v*age+Vector2(0,456.*age*age)
                mote(p,(v+Vector2(0,912.*age)).normalized(),1.7+h(seed+3)*3.,12.+h(seed+31)*62.,AMBER,1.-smoothstep(.0,.48,age))
    for j in impacts.size():
        var age=t-impacts[j]
        if age<0 or age>.88:continue
        for i in (38 if kind==0 else 17 if kind==1 else 87):
            var seed=i+125*j+810
            var mag=h(seed+2)
            var side=1. if i%2 else -1.
            var life=.34+.51*h(seed+1)
            if age>life:continue
            var col=GOLD
            var v=Vector2((183.+h(seed+5)*574.)*side,-122.-530.*mag)
            var gravity=1490.
            if kind==1:
                v=Vector2.from_angle(h(seed+4)*TAU)*(192.+420.*mag)
                gravity=775.
                col=ICE if i%3 else VIOLET
            if kind==2:
                v=Vector2.from_angle(h(seed+4)*4.8+.78)*(344.+770.*mag)
                gravity=1390.
                col=AMBER
            var pos=g+v*age+Vector2(0,gravity*.5*age*age)
            var dir=v+Vector2(0,age*gravity)
            if pos.y>ground+3:
                pos.y=ground-(pos.y-ground)*.24
                dir.y*=-.24
            var a=(1.-smoothstep(.08,life,age))*(1.0 if kind!=2 else .8)
            if kind==1 or (i%4==0 and kind==0):
                facet(pos,dir.normalized().rotated(age*(h(seed+41)-.5)*7.0),2.+mag*4.,6.+mag*13.,col,a)
            else:
                mote(pos,dir.normalized(),1.8+h(seed+11)*3.,(15.+mag*39.)*a,col,a)
