extends Node2D
# All coordinates are relative to the card anchor at 960,432.
const GOLD=Color("ffb833")
const BRASS=Color("f4750b")
const ICE=Color("78eaff")
const BONE=Color("fff2b0")
const LIGHT=Color("fffef3")
const IRIS=Color("9941ff")
const LILAC=Color("ec96ff")
const BLUE=Color("4a55ff")
const INK=Color("08041d")
const VOID=Color("130931")
var spark:Texture2D
var blur:Texture2D
var layer:=0
var t:=0.
var exit_age:=-1.
var pts:Array[Vector4]=[]
var h:=0.
var front:=false
var dark:=false
var hit:=0.
var tip:=Vector2.ZERO
var cardxy:=Vector2.ZERO

# Join each pair of edges with one indexed strip. The topology stays fixed
# while the control points move. Submit the antialiased edges as whole paths.
static var feather_indices:=strip_indices(16)
static var lash_indices:=strip_indices(26)

static func strip_indices(samples:int)->PackedInt32Array:
    var indices:=PackedInt32Array()
    for i in range(samples-1):
        var j:=2*i
        indices.append_array(PackedInt32Array([j,j+1,j+3,j,j+3,j+2]))
    return indices

func _ready():
    if layer!=0:
        var mat:=CanvasItemMaterial.new()
        mat.blend_mode=CanvasItemMaterial.BLEND_MODE_ADD
        material=mat
    var rng:=RandomNumberGenerator.new()
    rng.seed=427604
    for i in 560:pts.append(Vector4(rng.randf(),rng.randf(),rng.randf(),rng.randf()))

# The iris, fracture glow and steel arc can produce more than a thousand
# short strokes. Batch their cores and two soft edges into a single canvas draw.
var streak_points:=PackedVector2Array()
var streak_color:=PackedColorArray()
var streak_indices:=PackedInt32Array()

func stroke(p:Vector2,q:Vector2,c:Color,width:float):
    if c.a<.004 or width<.01:return
    var u:=(q-p).normalized().orthogonal()
    var edge:=u*(width*.5+1.06)
    var core:=u*maxf(0.,width*.5-.25)
    var fade:=Color(c,0.)
    var i:=streak_points.size()
    streak_points.append_array(PackedVector2Array([p-edge,q-edge,p-core,q-core,p+core,q+core,p+edge,q+edge]))
    streak_color.append_array(PackedColorArray([fade,fade,c,c,c,c,fade,fade]))
    streak_indices.append_array(PackedInt32Array([i,i+1,i+3,i,i+3,i+2,i+2,i+3,i+5,i+2,i+5,i+4,i+4,i+5,i+7,i+4,i+7,i+6]))

func flush_strokes():
    if streak_points.is_empty():return
    RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),streak_indices,streak_points,streak_color)
    streak_points.clear()
    streak_color.clear()
    streak_indices.clear()

func bell(a:float)->float:return exp(-a*a)
func easeout(a:float)->float:return 1.-pow(1.-clampf(a,0.,1.),3.)
func radial(p:Vector2,s:Vector2,c:Color,a:float,dot:=false):
    if a<.008 or s.x<.4:return
    draw_texture_rect(spark if dot else blur,Rect2(p-s*.5,s),false,Color(c,a))
func shine(p:Vector2,s:float,c:Color,a:float,rot:=0.):
    if s<.7 or a<.01:return
    radial(p,Vector2.ONE*s*3.4,c,a*.56)
    var u:=Vector2.from_angle(rot)*s
    var v:=u.orthogonal()
    var glow:=PackedColorArray([Color(c,a)])
    var uv:=PackedVector2Array()
    draw_primitive(PackedVector2Array([p+u*.87,p+v*.126,p-u*.87,p-v*.126]),glow,uv)
    draw_primitive(PackedVector2Array([p+v,p+u*.126,p-v,p-u*.126]),glow,uv)
    draw_primitive(PackedVector2Array([p+u*.095,p+v*.095,p-u*.095,p-v*.095]),PackedColorArray([Color(LIGHT,a)]),uv)
func rim(p:Vector2,q:Vector2,c:Color,size:float,a:float):
    if a<.001 or size<.01:return
    stroke(p,q,Color(c,.13*a),size*6.)
    stroke(p,q,Color(c,.46*a),size*2.)
    stroke(p,q,Color(c.lerp(LIGHT,.53),a),size)

func wing(side:float):
    # The long primaries fan first. Two shorter ranks follow the crest.
    for j in 3:
        for i in range(10-j*2):
            var u:=i/(9.-j*2.)
            var f:=easeout((h+.052-u*.083-j*.047)/(.38+.06*j))
            if f<.02:continue
            var wave:=sin(h*2.7-u*2.)*9.+sin(h*1.35)*12.
            var x:=(673.-u*287.-120.*j)*(1.-.055*sin(PI*u))
            var y:=-275.+u*478.-29.*sin(PI*u)+j*19.+wave
            var end:=Vector2(side*x,y)
            var root:=Vector2(side*(138.-27.*j),-57.+u*178.)
            var leaf:=end-root
            var a:=(.36+.44*bell((h-.28-u*.148)*5.)+.09*cos(4.*h-i))*(1.-smoothstep(.72,2.52,h)*.34)
            var k:=(1.-u*.39)*(1.-j*.11)
            var last:=Vector2.ZERO
            var lower:=PackedVector2Array()
            var upper:=PackedVector2Array()
            var base:=PackedVector2Array()
            var crest:=PackedVector2Array()
            var base_color:=PackedColorArray()
            var crest_color:=PackedColorArray()
            var lower_rim:=PackedColorArray()
            var upper_rim:=PackedColorArray()
            var halfw:=(34.-9.*u-3.*j)*f
            var c:=GOLD if j==0 else BONE
            var dir:=leaf.normalized().orthogonal()*side
            var streak:=0.
            for z in 16:
                var b:=z/15.
                var v:=b*f
                var center:=root+leaf*v+Vector2(0,(86.-u*39.-14.*j)*sin(PI*v))
                var wid:=halfw*pow(maxf(.0,sin(PI*b)),.74)*(.65+.57*v)
                var low:=center+dir*wid
                var high:=center-dir*wid*.42
                streak=bell((h-.128-.19*b-.095*u)*12.)
                var bright:=a*(.36+.64*b)
                base.append(center)
                base.append(low)
                crest.append(center)
                crest.append(high)
                lower.append(low)
                upper.append(high)
                base_color.append(Color(BRASS,.485*bright))
                base_color.append(Color(GOLD,.12*bright))
                crest_color.append(Color(GOLD,.4*bright))
                crest_color.append(Color(c,.865*bright))
                upper_rim.append(Color(BONE,(.65+streak*.32)*bright))
                lower_rim.append(Color(GOLD,.74*bright))
                last=center
            RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),feather_indices,base,base_color)
            RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),feather_indices,crest,crest_color)
            draw_polyline_colors(upper,upper_rim,1.9*k,true)
            draw_polyline_colors(lower,lower_rim,1.3*k,true)
            shine(last,(6.+12.*streak)*k,GOLD,a*.88,PI*.21)
    # A comet writes two counter-curving accents behind the longest feathers.
    for i in 2:
        var v:=easeout((h+.03-.086*i)/(.56+.1*i))
        var last:=Vector2.ZERO
        for z in 43:
            var u:=z*v/42.
            var p:=Vector2(side*(128.+u*(637.-105.*i)),142.-291.*u+140.*sin(u*3.99+i*.33)+sin(t*2.+u*3.)*10.+i*74.)
            if z>0 and v>.02:
                stroke(last,p,Color(GOLD,(.45+.49*bell((h-.25)*6.))*sin(PI*z/44.)),3.9-2.1*i)
            last=p
        shine(last,17.+19.*bell((h-.31)*10.),BONE,.8*v)

func seal():
    var build:=easeout(t/.5)
    var rad:=(202.+105.*build-91.*smoothstep(.42,.865,t)+114.*easeout(h/.39))*build
    var intensity:=build*(.83-.37*smoothstep(.31,1.81,h))
    if rad<1.:return
    for j in 3:
        var r:=rad*(1.+.045*j)
        var a:=intensity*(.74 if j!=1 else .27)
        draw_arc(Vector2.ZERO,r,0.,TAU,165,Color(GOLD,a),1.3 if j!=2 else 2.45,true)
    for i in 84:
        var angle:=i*TAU/84.+.117*t+.8*(1.-easeout(h/.72))
        var dir:=Vector2.from_angle(angle)
        var ortho:=dir.orthogonal()
        var p:=dir*rad*1.044
        var b:=i%7==0
        if b:
            var q:=dir*rad*1.089
            var head:=q+dir*29.
            draw_polyline(PackedVector2Array([p-dir*16.,q+ortho*11.,head,q-ortho*11.,p-dir*16.]),Color(BONE,intensity),1.8,true)
            shine(q,12.,BONE,intensity,angle)
        else:
            stroke(p,p+dir*(13. if i%2==0 else 6.),Color(GOLD,intensity*.84),1.5)
    for side in [-1.,1.]:
        var theta:float=side*PI*.5+t*1.06+easeout(t/.96)*4.7
        draw_arc(Vector2.ZERO,rad*1.08,theta-1.42,theta,57,Color(BONE,intensity),2.1,true)
        shine(Vector2.from_angle(theta)*rad*1.08,22.+24.*hit,BONE,intensity)
        wing(side)

func lashes(side:float,shadow:bool):
    # Black, faceted barbs grow down the rim of a single torn opening.
    var birth:=smoothstep(.008,.21,t)
    var f:=easeout((h+.012)/.354)
    for i in 10:
        var u:=i/9.
        var q:=pts[45+i+int(side+1.)*7]
        var base:=Vector2((-22.+159.*smoothstep(.727,.862,t))*side,(u-.5)*(23.+328.*smoothstep(.701,.921,t)))
        var length:=(154.+q.x*310.+96.*sin(PI*u))*(.62+f*.42-.16*smoothstep(.31,.9,h))*birth
        var reach:=easeout((t-.05*q.y)/.415)*(.65+.35*f)
        var last:=Vector2.ZERO
        var top:=Vector2.ZERO
        var bot:=Vector2.ZERO
        var prev_top:=Vector2.ZERO
        var fill:=PackedVector2Array()
        var ink:=PackedColorArray()
        var tops:=PackedVector2Array()
        var bots:=PackedVector2Array()
        var upper_rim:=PackedColorArray()
        var lower_rim:=PackedColorArray()
        var shift:=q.z*6.+t*(1.12+q.y)+1.55*(1.-f)
        var lean:=(u-.5)*357.+sin(shift)*55.
        for z in 26:
            var k:=z/25.
            var v:=k*reach
            var mid:=base+Vector2(side*v*length,v*lean+sin(v*6.+shift)*sin(v*PI)*64.)
            var norm:=Vector2(-lean*side,length).normalized()
            var w:=(15.+39.*q.w)*pow(1.-k,1.14)*(.86+.13*sin(v*13.+shift))
            top=mid-norm*w
            bot=mid+norm*w
            if shadow:
                fill.append(top)
                fill.append(bot)
                ink.append(INK.lerp(VOID,.5))
                ink.append(INK)
                if z%6==1 and k<.98:
                    var spike:=top+Vector2(side*(1.-k)*65.,-w*1.58)
                    draw_primitive(PackedVector2Array([top,spike,prev_top+norm*w]),PackedColorArray([VOID]),PackedVector2Array())
                    stroke(top,spike,Color(IRIS,.67),1.2)
            else:
                var alpha:=(.23+.46*bell((h-.16-k*.12)*9.))*birth
                tops.append(top)
                bots.append(bot)
                upper_rim.append(Color(LILAC if i%3==0 else IRIS,alpha))
                lower_rim.append(Color(BLUE,alpha*.62))
            prev_top=top
            last=mid
        if shadow:
            RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),lash_indices,fill,ink)
        else:
            draw_polyline_colors(tops,upper_rim,1.86,true)
            draw_polyline_colors(bots,lower_rim,1.58,true)
            radial(last,Vector2.ONE*38.,IRIS,.6*(1.-u*.46))
func cracks(side:float):
    for i in 7:
        var seed0:=int((side+1.)*65)+i*17
        var q:=pts[seed0]
        var climb:=(i-3.)/3.
        var x:=Vector2(142.*side,climb*156.)
        var age:=h-q.x*.109+.025
        var length:=easeout(age/.275)
        if length<.01:continue
        var opacity:=.25+.75*bell((age-.166)*5.)
        if dark:opacity+=.72*bell((h-.318-.127*(i%3))*19.)
        var run:=Vector2(side*(447.+q.z*298.),climb*299.)
        for k in range(1,17):
            var y:=Vector2(142.*side,climb*156.)+length*(run*k/16.+Vector2((pts[seed0+k].x-.5)*70.,(pts[seed0+k].y-.5)*97.))
            var z:=1.-k/17.
            rim(x,y,IRIS if i%3!=0 else BLUE,1.9*z+.5,opacity*z)
            if k%4==1:
                var j:=y+Vector2(side*length*(50.+pts[k].x*90.),(q.y-.5)*158.)
                rim(y,j,LILAC,1.34,opacity*z*.76)
            x=y
        shine(x,18.,LILAC,opacity*.72,.46)

func ribbons():
    # Two orbiting crescents pass alternately behind and in front of the turning face.
    var e:=smoothstep(.0,.159,t)*(1.-smoothstep(.04,.44,h))
    if e<.02:return
    var r:=454.-310.*smoothstep(.0,.915,t)+423.*easeout(h/.59)
    for j in 2:
        var c:=IRIS if dark else GOLD
        if j==1:c=BLUE if dark else BONE
        var xy:=Vector2.ZERO
        var f:=0.
        for i in 52:
            var u:=i/51.
            var th:=t*10.+j*PI-(1.-u)*2.68
            f=sin(th)
            var pt:=Vector2(cos(th)*r,f*r*.36).rotated(-.32+.17*sin(t*5.))+Vector2(0.,(1.-t/.9)*(-222.+444.*j))
            if i>0 and front==(f>0.):
                rim(xy,pt,c,u*u*4.5+.45,e*u)
            xy=pt
        if front==(f>0.):
            radial(xy,Vector2.ONE*127.,c,e*.96)
            shine(xy,37.,c,e)
func scatter():
    var tint:=IRIS if dark else GOLD
    for i in 440:
        var q:=pts[i]
        if front!=(i%4==0):continue
        var c:=tint
        if q.x>.72:c=LILAC if dark else BONE
        if q.w<.19:c=BLUE if dark else ICE
        var p:=Vector2.ZERO
        var a:=1.
        var scale:=1.+q.x*3.1
        var spin:=q.w*8.+t*(1.+q.x)
        var flight:=Vector2.ZERO
        if i<128:
            var speed:=(.38+q.x*.42)*t
            var ph:=q.y*TAU
            p=Vector2(1.59,1.)*Vector2.from_angle(ph)*(117.+q.w*399.)
            p.y+=68.*sin(speed*1.72+q.z*6.)-57.*speed
            a=(.35+.41*sin(spin*2.7))*smoothstep(.0,.56,t)*(1.-smoothstep(278.,444.,absf(p.y)))
        elif i<238:
            var phase:=clampf(t*1.13-.27*q.z,.0,1.)
            var rad:=586.*(1.-phase*phase)+1.
            p=Vector2.from_angle(q.x*TAU+phase*2.)*Vector2(rad*1.32,rad*.79)
            a=sin(phase*PI)*.74
            flight=-p*.046
        else:
            var age:=h+.014-.163*q.z
            if age<0.:continue
            var ttl:=.55+1.94*q.w
            var power:=age/ttl
            if power>=1.:continue
            var dir:=Vector2.from_angle(TAU*q.y)*Vector2(1.5,.87)
            var delay:=.053+.26*q.z
            var radi:=115.+(117.+394.*q.z)*(1.-exp(-age*5.3))
            p=dir*radi+Vector2(0,(86.*q.x-43.)*age-56.*age+age*age*(86. if dark else 38.))
            a=pow(1.-power,1.14)*smoothstep(0.,delay*.32,age)
            scale+=7.6*q.w
            flight=dir*74.*exp(-age*6.2)
            spin+=age*3.3
        if a<.02:continue
        if front and h>.03:
            a*=smoothstep(.77,1.22,maxf(absf(p.x)/186.,absf(p.y)/261.))
        a*=1.-smoothstep(277.,393.,absf(p.y))
        if a<.01:continue
        if layer==0:
            if dark and i>237 and i%3==0:
                var dir:=Vector2.from_angle(spin)
                var normal:=dir.orthogonal()
                var z:=scale*1.77
                var right:=p+dir*z
                var outer:=p+normal*z*.48
                draw_primitive(PackedVector2Array([right,outer,p-dir*z,p-normal*z*.25]),PackedColorArray([Color(INK,a)]),PackedVector2Array())
                stroke(right,outer,Color(LILAC,a),1.3)
            continue
        if flight.length()>1.4:
            stroke(p,p-flight,Color(c,a*.7),scale*.23)
        if i%7==0:
            shine(p,scale*1.62,c,a,spin)
        else:
            radial(p,Vector2.ONE*scale*6.,c,a*.4)
            if dark or i%3==0:
                var dir:=Vector2.from_angle(spin)
                var normal:=dir.orthogonal()
                draw_primitive(PackedVector2Array([p+dir*scale*1.35,p+normal*scale*.41,p-dir*scale,p-normal*scale*.43]),PackedColorArray([Color(c,a)]),PackedVector2Array())
            else:
                radial(p,Vector2.ONE*(6.+scale*2.2),c,a*1.07,true)
func slash():
    if dark or h<.16 or h>.773:return
    var k:=clampf((h-.166)/.243,0.,1.)
    var a:=smoothstep(.16,.29,h)*(1.-smoothstep(.36,.693,h))
    var p:=Vector2.ZERO
    for i in 72:
        var u:=k*i/71.
        var q:=Vector2(1330.*u-665.,157.-417.*u+149.*sin(PI*u+.47))
        if i>0 and k>.003:
            rim(p,q,GOLD,.64+sin(PI*i/71.)*5.7,a*.86)
        p=q
    shine(p,35.,BONE,a)
func collect():
    var e:=exit_age
    if e<.0 or dark:return
    if e<.5:
        for j in 3:
            var last:=Vector2.ZERO
            for i in 34:
                var u:=smoothstep(.0,.425,e-.186*(1.-i/33.))
                var p:=tip*u+Vector2(0.,-224.*sin(PI*u))
                p+=Vector2(0.,sin(PI*u)*sin(11.*u+j*TAU/3.)*32.)
                if i>0 and last.distance_to(p)>.01:rim(last,p,BONE if j==0 else GOLD,1.+3.*i/33.,i/33.*.8)
                last=p
    radial(cardxy,Vector2.ONE*169.,GOLD,smoothstep(.04,.22,e)*(1.-smoothstep(.41,.64,e)))
    var u:=e-.425
    if u<-.096:return
    shine(tip,79.,BONE,bell(u*13.))
    radial(tip,Vector2(472.,45.),GOLD,bell(u*12.))
    if u<.0:return
    for i in 38:
        var q:=pts[i]
        var p:=tip+Vector2.from_angle(q.x*TAU)*(40.+132.*q.y)*easeout(u/.422)
        shine(p,3.+q.w*13.,GOLD,1.-smoothstep(.0,.533,u),u*2.)
func _draw():
    h=t-.9
    hit=bell(h*10.)
    front=layer==2
    if t<0.:return
    if layer==0:
        if dark:
            for j in [-1.,1.]:lashes(j,true)
            scatter()
            flush_strokes()
        return
    if not front:
        if dark:
            for j in [-1.,1.]:
                lashes(j,false)
                cracks(j)
        else:seal()
    if front:
        var c:=LILAC if dark else BONE
        radial(Vector2.ZERO,Vector2(1382.,51.),c,hit*.94)
        radial(Vector2.ZERO,Vector2(781.,444.),c,hit*.29)
        slash()
        for j in [-1.,1.]:
            shine(Vector2(j*178.,-210.),35.+31.*hit,c,.9*bell((h-.23)*5.))
            shine(Vector2(j*177.,205.),33.,c,.98*bell((h-.41)*6.))
        if h>.26 and t<3.96:
            var shift:=(h-.26)*.76
            for j in [-1.,1.]:
                var progress:=fmod(shift+(.5 if j<0. else .0),1.)
                var q:=cardxy+Vector2(j*174.,-188.+progress*388.)
                shine(q,12.+3.*sin(shift*7.),c,.64*pow(sin(progress*PI),2.))
    ribbons()
    scatter()
    if front:collect()
    flush_strokes()
