extends Node2D
var spark:Texture2D
var glow:Texture2D
var t:float
var breeze:float
const ICE=Color("719aff")
const UV=Color("9352ff")
const PEARL=Color("deeaff")
const BLUE=Color("3047fc")
const SKY=Color("48c8ff")
const ZERO=Vector2.ZERO
var seeds=[]
func _ready():
    var rng:=RandomNumberGenerator.new()
    rng.seed=41301
    for i in 820:
        seeds.append(Vector4(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
    var mat:=CanvasItemMaterial.new()
    mat.blend_mode=CanvasItemMaterial.BLEND_MODE_ADD
    material=mat
func tick(timer:float,f:float):
    t=timer
    breeze=f
    queue_redraw()

func splat(at:Vector2,size:Vector2,ink:Color,a:float,pattern=null):
    if a<.002 or size.x<.5:return
    var m=pattern if pattern else glow
    draw_texture_rect(m,Rect2(at-size*.5,size),false,Color(ink,a))

func ray(center:Vector2,w:float,h:float,ink:Color,power:float):
    splat(center,Vector2(w,h),ink,power)
    splat(center,Vector2(.44*w,.44*h),PEARL,power*.85)
    splat(center,Vector2(h*3.,h*3.),ink,power*.88,spark)

var anchor:=Vector2(295.,603.)

func wave_position(cue:float)->float:
    var z:=clampf((cue-.02)/1.108,0.,1.)
    return -.044+1.236*lerpf(z,z*z*(3.-2.*z),.19)

func grey_wave():
    var z:=clampf((breeze-.02)/1.108,0.,1.)
    var x:=wave_position(breeze)
    var wake:=smoothstep(.02,.135,breeze)*(1.-smoothstep(1.02,1.228,breeze))
    for j in 52:
        var y:=j*22.-13.
        var h:=(y/1080.-.548)*1.92
        var here:=(x-.126*h*h+.005*sin(14.*h+z*15.)+.003*sin(24.*h-19.*z))*1920.
        var lum:=.56+.44*sin(9.*z+float(j)*.7)
        var ink:=BLUE if j%3 else UV
        splat(Vector2(here-26.,y),Vector2(131.,164.),ink,wake*(.28+lum*.37))
        if j%4==0:ray(Vector2(here-11.,y),89.+78.*lum,4.,ICE,wake*.82)
    for i in 550:
        var v:Vector4=seeds[i]
        var y:=v.y*1142.-28.+(v.w-.5)*122.*z
        var h:=(y/1080.-.548)*1.92
        var edge:=x-.126*h*h+.005*sin(14.*h+z*15.)
        var gap:=v.x*v.x*lerpf(.18,.38,v.z)+.012*sin(v.y*92.+z*8.)-.006
        var at:=Vector2((edge-gap)*1920.,y)
        var hot:=1.-smoothstep(.0,.32,gap)
        var tint:=UV if v.z<.39 else (BLUE if v.z<.89 else SKY)
        var hgt:=1.4+7.7*v.w*v.w
        var w:=hgt*(1.6+2.9*v.y)
        var lum:=wake*hot*(.46+.48*absf(sin(z*8.+v.z*32.)))
        draw_rect(Rect2(at-Vector2(w,hgt)*.5,Vector2(w,hgt)),Color(tint,lum))
        draw_line(at-Vector2(1.7*w,0.),at,Color(tint,lum*.45),hgt*.28,true)
        splat(at,Vector2(3.2*w,hgt*4.4),tint,lum*.64)
    draw_set_transform(anchor-Vector2(295.,603.))
    var birth:=smoothstep(.094,.257,breeze)*(1.-smoothstep(.35,.76,breeze))
    var halo:=Vector2(291.,469.)
    splat(Vector2(293.,602.),Vector2(488.,451.),BLUE,birth*.69)
    ray(halo,260.*birth+46.,6.,ICE,birth*.9)
    ray(Vector2(298.,746.),141.+240.*birth,9.,BLUE,birth*.86)
    for i in 124:
        var v:Vector4=seeds[i+550]
        var f:=(breeze-.105-.31*v.w)/(.34+.45*v.z)
        if f<=0. or f>=1.:continue
        var side:=1.-2.*float(i%2)
        var at:=Vector2(289.+side*(10.+80.*v.x+f*f*135.),468.+285.*v.y-f*78.)
        var s:=1.+3.*v.z
        var ink:=ICE if i%2 else UV
        var a:=sin(f*PI)*.81
        draw_rect(Rect2(at,Vector2(s*2.35,s)),Color(ink,a))
        splat(at,Vector2.ONE*s*8.,ink,a*.86,spark)

func _draw():
    if breeze>0. and breeze<1.25:grey_wave()
    # A thin indigo edge along the second rise separates the black stacks.
    draw_set_transform(Vector2.ZERO)
    if t>2.91 and t<4.57:
        var ride:=clampf((t-2.95)/2.06,0.,1.)
        var base:=1390.-2590.*ride*ride*(2.42-1.42*ride)
        var power:=smoothstep(2.94,3.54,t)*(1.-smoothstep(4.09,4.52,t))
        for j in 59:
            var x:=j*35.-41.
            var lane:=sin(x*.0091)+.52*cos(x*.021)
            var y:=base+lane*112.-166.
            var v:Vector4=seeds[322+j]
            var here:=Vector2(x,y)
            var ink:=BLUE if j%5>1 else UV
            splat(here,Vector2(268.,437.),ink,power*(.086+.22*v.y))
            splat(here-Vector2(11.,.0),Vector2(97.,232.),ink,power*.187)
            if j%6==1:ray(here,86.,8.,ICE,power*.77)
    if t<-.13 or t>4.68:return
    var ridge:=1080.-(t-.15)*356.4356
    draw_set_transform(anchor-Vector2(295.,603.))
    var aura:=smoothstep(.93,1.85,t)*(1.-smoothstep(3.39,4.16,t))
    splat(Vector2(295.,603.),Vector2(611.,554.),Color("334aff"),aura*.34)
    splat(Vector2(247.,672.),Vector2(452.,305.),Color("713ad4"),aura*.17)
    var bokeh:=smoothstep(1.24,2.1,t)*(1.-smoothstep(3.6,4.16,t))
    for j in 145:
        var w:Vector4=seeds[303+j]
        var d:=fposmod((t-.52)*(.31+w.w*.36)+w.z,1.)
        var sign_x:=1. if j%2==0 else -1.
        var pos:=Vector2(304.+sign_x*(30.+w.x*w.x*474.+34.*sin(4.2*d+w.y*16.)),798.-d*450.)
        var m:=sin(d*PI)*bokeh
        var ink:=BLUE if j%4 else UV
        var size:=.55+w.w*w.w*2.7
        draw_line(pos,pos+Vector2(sign_x*size*2.,size*4.),Color(ink,m*.41),size*.55,true)
        splat(pos,Vector2.ONE*size*8.,ink,.83*m,spark)
        if j%8==0:ray(pos,18.*size,1.4*size,ink,m*.96)
    draw_set_transform(Vector2.ZERO)
    for i in 43:
        var x:=i*48.-50.
        var y:=ridge+34.*sin(x*.008+ridge*.012)+20.*cos(x*.021-ridge*.01)
        var v:Vector4=seeds[22+i]
        var b:=Vector2(x,y)
        var lum:=.56+.42*sin(t*4.8+v.w*5.2)
        splat(b+Vector2(0,51),Vector2(316.,219.),BLUE if i%3 else UV,lum*.25)
        splat(b,Vector2(142.,109.),PEARL,lum*.27)
        if i%4==0:ray(b,240.,8.,ICE,.44*lum)
    for i in 820:
        var v:Vector4=seeds[i]
        var x:=v.x*2010.-45.
        var start:=-.045+3.46*v.y
        var age:=t-start
        if age<=0.:continue
        var f:=age/(.46+v.z*1.17)
        if f>1.:continue
        var y:=minf(1084.,1080.-(start-.15)*356.4356)
        var vel:=Vector2(78.*sin(x*.014+age*2.7)+(v.y-.5)*95.,-128.-253.*v.z-100.*age)
        var b:=Vector2(x,y)+vel*age
        var alpha:=sin(f*PI)*.88
        var s:=1.+v.w*v.w*4.
        var c:=PEARL if i%4==0 else (UV if i%3==0 else ICE)
        draw_line(b,b-vel*.022,Color(c,alpha*.6),s*.71,true)
        if i%4==2:ray(b,9.*s,1.3*s,c,alpha)
        else:splat(b,Vector2.ONE*s*8.,c,alpha,spark)
