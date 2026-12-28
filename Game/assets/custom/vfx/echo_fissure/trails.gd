extends Node2D
# Local randomness leaves the expedition and its reward rolls untouched.
var t:= -1.0
@export var glint:Texture2D
@export var fog:Texture2D
var motes:Array[Vector4]=[]
const UVIOLET=Color("8037ff")
const LILAC=Color("d89aff")
const STAR=Color("fff1ff")
func _ready():
    var add:=CanvasItemMaterial.new()
    add.blend_mode=CanvasItemMaterial.BLEND_MODE_ADD
    material=add
    var random:=RandomNumberGenerator.new()
    random.seed=8137
    for i in 420:
        motes.append(Vector4(random.randf(),random.randf(),random.randf(),random.randf()))

func mote(p:Vector2,vel:Vector2,sz:float,a:float,c:Color,stretch:float,halo:float):
    if a<.008: return
    var tint:=Color(c,a)
    var s:=sz*halo
    draw_texture_rect(fog,Rect2(p-Vector2.ONE*s*.5,Vector2.ONE*s),false,Color(UVIOLET,a*.75))
    draw_set_transform(p,vel.angle())
    var size:=Vector2(sz*stretch,sz)
    draw_texture_rect(glint,Rect2(-size*.5,size),false,tint)
    draw_set_transform(Vector2.ZERO)

func swirl(q:Vector4,f:float,k:float)->Vector2:
    var r:float=(111.+q.z*131.)*pow(maxf(0.,1.-f),.69)+7.
    var angle:float=q.x*TAU+1.66*f+2.42*f*f+k*.43
    return Vector2.from_angle(angle)*r

func _draw():
    if t<-.09 or t>2.66: return
    var h:=t-1.35
    if h<0.:
        var gather:=smoothstep(-.05,.46,t)*(1.-smoothstep(1.11,1.34,t))
        var spin:float=.80*t+3.1*smoothstep(.10,1.32,t)+2.35*smoothstep(.63,1.29,t)
        # Curves wind inward with a narrower leading edge and individual glints.
        for j in 12:
            var q:=motes[j+126]
            var a:float=q.x*.8+float(j)*TAU/6.+spin
            var fall:float=(1.-.94*smoothstep(.75,1.34,t))
            var prev:=Vector2.ZERO
            var br:float=(.5+.5*sin(q.z*TAU+4.4*t))*gather
            var l:float=1.6+q.y*2.15
            for i in 44:
                var u:=i/43.
                var r:float=(36.+q.z*60.+pow(1.-u,1.24)*(60.+q.w*74.))*fall
                var p:=Vector2.from_angle(a+(u-1.)*l)*r
                if i>0:
                    var e:float=br*pow(sin(u*PI),1.2)
                    draw_line(prev,p,Color(UVIOLET,e*.13),1.+7.*e,true)
                    draw_line(prev,p,Color(LILAC.lerp(STAR,q.z),e*.85),.16+1.63*q.z*e,true)
                prev=p
        for i in 216:
            var q:=motes[i]
            var birth:float=-.07+.96*q.y
            var duration:float=minf(1.34-birth,.49+q.z*.56)
            var f:float=(t-birth)/duration
            if f<0. or f>=1.:continue
            var p:=swirl(q,f,t)
            var old:=swirl(q,maxf(f-.02,0.),t-.015)
            var a:float=pow(sin(f*PI),.64)*(.58+q.w*.42)
            var sz:float=1.4+5.46*pow(q.w,3.)
            if q.w>.7:
                var last:=p
                for m in range(1,11):
                    var u:=m*.1
                    var s:=swirl(q,maxf(0.,f-u*.08),t-u*.056)
                    draw_line(last,s,Color(UVIOLET,a*(1.-u)*.67),.36+sz*.18*(1.-u),true)
                    last=s
            mote(p,p-old,sz,a,UVIOLET.lerp(STAR,q.w*.94),1.+2.5*f,5.3)
    if h<-.04: return
    for i in range(32,400):
        var q:=motes[i]
        var elapsed:float=h-q.z*q.z*.145+.015
        var f:float=elapsed/(.36+.84*q.w)
        if f<=0. or f>=1.:continue
        var a:float=q.x*TAU
        if i%3==0: a=.48+(i%2)*PI+(q.x-.5)*.49
        var dir:=Vector2.from_angle(a)
        var travel:float=1.-pow(1.-f,3.8)
        var dist:float=24.+(105.+172.*q.y)*travel
        var p:=dir.rotated((q.z-.5)*.5*f)*dist
        p.y-=28.*elapsed*elapsed
        var alpha:float=smoothstep(.0,.04,f)*(1.-smoothstep(.07,.96,f))*(.53+.47*pow(sin(q.y*13.+elapsed*14.),2.))
        var rad:float=(1.08+q.y*q.y*4.08)*(1.-.45*f)
        var color:=UVIOLET.lerp(STAR,(1.-f)*(.18+.82*q.w))
        mote(p,dir,rad,alpha,color,1.+6.*pow(1.-f,4.),4.6)
        if i%5==1:
            var side:=dir.rotated(f*6.*(q.x-.5)).orthogonal()
            # When a spark turns edge-on its four corners become collinear.
            if alpha < .008 or absf(dir.cross(side)) < .035: continue
            var len_px:float=rad*(2.-f)
            draw_colored_polygon(PackedVector2Array([p+side*rad*.45,p-dir*len_px,p-side*rad*.36,p+dir*len_px*.34]),Color(LILAC,alpha*.6))
    # A thin lens star converges on the slash. No full-screen whiteout.
    var peak:float=exp(-pow((h-.043)/.064,2.))
    if peak>.006:
        for i in 2:
            var d:=Vector2.from_angle(.489+i*1.571)
            var side:=d.orthogonal()
            var w:float=(259.-i*170.)*pow(peak,.36)
            for s in [-1,1]:
                draw_colored_polygon(PackedVector2Array([d*s*w,side*3.1,-side*3.1]),Color(STAR,peak*.88))
                draw_colored_polygon(PackedVector2Array([d*s*w*.81,side*10.,-side*10.]),Color(UVIOLET,peak*.29))

