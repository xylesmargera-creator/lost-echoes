extends Control
# Draw moving light and props over the fixed illustration and under the existing room UI.
const WORLD=preload("res://assets/custom/vfx/event_scenes/landscape.gdshader")
const names=["","RikoScene","KeikoScene","KikuScene","JourneyScenery","RuikoScene","AlyanraArt","Arrival","Lake","Scenery","Backstage","Statue"]
const shades=["","ffb760","56deff","ff4175","eaffb1","ffc149","ffeea4","ff243e","47f8ff","b9efff","f85aff","d490ff"]
var art
var tex
var action
var mat
var n=0
var t=0.
var age=-1.
var enter=false
var h=0.
var k=0.
var accent
var loading=0.
var hotspot
func _ready():
 art=get_parent()
 n=names.find(str(art.name))
 if n<=0:
  set_process(false)
  return
 mouse_filter=MOUSE_FILTER_IGNORE
 size=Vector2(640,360)
 scale=art.size/size
 tex=art.texture
 accent=Color(shades[n])
 mat=ShaderMaterial.new()
 mat.shader=WORLD
 mat.set_shader_parameter("scene_id",n)
 art.material=mat
 hotspot=Vector2.ZERO
 make_glow()

# Native buttons are recreated by the Journey, Lake and Ruiko stage builders.
# Keep the ambient layer on the original painting through those transitions.
func watch(btn:Button):
 if btn.button_down.is_connected(_press.bind(btn)):return
 btn.mouse_entered.connect(_enter.bind(btn))
 btn.focus_entered.connect(_enter.bind(btn))
 btn.mouse_exited.connect(_leave.bind(btn))
 btn.focus_exited.connect(_leave.bind(btn))
 btn.button_down.connect(_press.bind(btn))
 btn.tree_exiting.connect(_leave.bind(btn))

func _enter(btn:Button):
 if btn.disabled:return
 action=btn
 enter=true

func _leave(btn:Button):
 if action==btn:
  enter=false
  action=null

func _press(btn:Button):
 if btn.disabled:return
 action=btn
 age=0.

func _process(dt):
 if !is_visible_in_tree() or n<=0:return
 if art.texture!=tex:
  # The caravan swaps the entire arrival illustration for a delivery note.
  if art.material==mat:art.material=null
  hide()
  set_process(false)
  return
 var usable=is_instance_valid(action) and action.is_visible_in_tree() and !action.disabled
 if !usable:enter=false
 dt=minf(dt,.064)
 h=move_toward(h,1. if enter and usable else 0.,dt*5.2)
 if usable:
  hotspot=get_global_transform().affine_inverse()*action.get_global_rect().get_center()
 t+=dt
 if age>=0.:age+=dt
 k=smoothstep(.0,.09,age)*(1.-smoothstep(.17,.79,age))
 loading=smoothstep(.01,.46,t)
 mat.set_shader_parameter("time_s",t)
 mat.set_shader_parameter("focus",h)
 mat.set_shader_parameter("trigger",k)
 mat.set_shader_parameter("amount",loading)
 queue_redraw()

var white=Color("fffaeb")
var soft
func make_glow():
 soft=GradientTexture2D.new()
 var grad=Gradient.new()
 grad.offsets=PackedFloat32Array([0.,.065,.16,.29,.49,.79,1.])
 grad.colors=PackedColorArray([Color.WHITE,ink(Color.WHITE,.84),ink(Color.WHITE,.5),ink(Color.WHITE,.27),ink(Color.WHITE,.095),ink(Color.WHITE,.012),Color.TRANSPARENT])
 soft.gradient=grad
 soft.width=128
 soft.height=128
 soft.fill=GradientTexture2D.FILL_RADIAL
 soft.fill_from=Vector2(.5,.5)
 soft.fill_to=Vector2(1.,.5)
func ink(c,a):
 return Color(c,clampf(a*loading,0.,1.))
func rnd(i,j=0.):
 return fposmod(sin(i*34.7+j*53.34+2.331)*32243.49,1.)
func vec(a):
 return Vector2(cos(a),sin(a))
func glow(p,d,c,a):
 draw_texture_rect(soft,Rect2(p-d,d*2.),false,ink(c,a))
func twinkle(p,d,a,c,rot=.0):
 if a<.01:return
 glow(p,Vector2.ONE*d*1.9,c,a*.71)
 for j in 4:
  var dir=vec(rot+j*PI*.5)
  var r=d*(1. if j%2==0 else .7)
  var off=dir.orthogonal()*.64
  draw_polygon(PackedVector2Array([p+off,p+dir*r,p-off]),PackedColorArray([ink(white,a),ink(c,0.),ink(white,a)]))
 draw_circle(p,maxf(.48,d*.097),ink(white,a),true,-1.,true)
func ribbon(p,q,w,c,a):
 var tangent=(q-p).normalized().orthogonal()*w
 draw_polygon(PackedVector2Array([p+tangent,p-tangent,q]),PackedColorArray([ink(white,a),ink(c,a),ink(c,.0)]))
func wheel(p,r,sgn,c,a,j):
 draw_arc(p,r,0.,TAU,104,ink(c,a*.65),.37,true)
 draw_arc(p,r+2.,0.,TAU,104,ink(c,a*.47),.39,true)
 for i in j:
  var ang=TAU*i/j+sgn
  var b=vec(ang)
  var big=i%5==0
  var q=p+b*r
  draw_line(q,q+b*(4.7 if big else 1.8),ink(c,a),.58 if big else .4,true)
  if big:
   var side=b.orthogonal()
   var v=q+5.6*b
   draw_polyline(PackedVector2Array([v-b*3.,v+side*1.5,v+b*3.,v-side*1.5,v-b*3.]),ink(white,a),.5,true)
   draw_arc(p,r-2.,ang,ang+3.1*TAU/j,13,ink(white,a*.8),.54,true)
func rain(p,r,skew,a,c):
 for j in 2:
  var points=PackedVector2Array()
  for i in 39:
   var v=vec((float(i)/38.+j)*PI+.33*t)
   points.append(p+Vector2(r*v.x,r*skew*v.y+.39*sin(i*.64+t*2.)))
  draw_polyline(points,ink(c,a*(.55 if j==0 else 1.)),.64,true)
  twinkle(points[16],3.,a,c)
func _draw():
 if !n or !visible:return
 var beat=.5+.5*sin(t*3.)
 match n:
  1:
   # The second burst is triggered only by the player.
   for i in 103:
    var j=i%59
    var burst=i>=59
    var cycle=fposmod(t*1.11+rnd(j),1.)
    var u=cycle if !burst else (age-rnd(j)*.09)*1.78
    if u<.0 or u>=1.:continue
    var v=Vector2((-143.+rnd(j,2)*192.)*(1.1 if burst else .78),-39.-rnd(j,1)*171.)
    var p=Vector2(110.+27.*rnd(j,3),246.)+v*u+Vector2(0.,126.*u*u)
    var a=(1.-u)*(.44+.56*rnd(j,4))*(1.55 if burst else 1.)
    glow(p,Vector2.ONE*(2.5+3.*rnd(j,4)),Color("ff6c14"),a)
    ribbon(p,p-(v+Vector2(0,252.*u))*.057,.34+.43*rnd(j),accent,a*1.3)
   for i in 27:
    var p=Vector2(561.+rnd(i)*77.+7.*sin(t*3.+i),220.-fposmod(t*(47.+rnd(i,3)*52.)+173.*rnd(i,4),179.))
    ribbon(p,p+Vector2(1.,6.),.54,accent,.78)
   twinkle(Vector2(143,84),11.,.2+.65*k,accent,.31)
  2:
   var dial=Vector2(294,166)
   wheel(dial,26.+3.*h+8.*k,t*.43,accent,.62+.24*h,40)
   wheel(dial,33.+3.*h+10.*k,-t*.29,Color("ffe698"),.47+.3*h,25)
   for j in 3:
    twinkle(dial+vec(t*1.6+j*TAU/3.)*(33.+3.*h+10.*k),6.,.89,accent,.45)
   for i in 38:
    var p=Vector2(354.+rnd(i)*232.+10.*cos(t*.87+i),fposmod(305.*rnd(i,2)-t*(8.+rnd(i,4)*10.),305.))
    glow(p,Vector2.ONE*3.,Color("ffe4a9"),.52)
    draw_circle(p,.71,ink(white,.4+.29*sin(t*3.+i)),true,-1.,true)
   if age>0.:
    for j in 11:
     var u=clampf((age-.023*j)*1.77,0.,1.)
     var p=dial.bezier_interpolate(Vector2(402,128),Vector2(464,242),Vector2(391,325),u)
     twinkle(p,9.-.44*j,sin(u*PI),accent)
  3:
   var gem=Vector2(376,274)
   twinkle(gem,10.+6.*h,.5+.28*beat+.34*h,Color("ff3560"),t*.4)
   for i in 33:
    var p=Vector2(421.+rnd(i)*168.+10.*sin(t+i),211.-fposmod(rnd(i,3)*171.+t*(14.+rnd(i,2)*22.),171.))
    ribbon(p,p+Vector2(1.,3.7),.49,Color("fe573b"),.54)
   for i in 3:
    var f=fposmod(t*.82+.33*i,1.)
    var p=Vector2(376.+3.6*sin(i+t*2.),274.)
    var line=PackedVector2Array()
    for j in 22:
     var u=f*(1.-j/22.)
     line.append(p+Vector2(6.*sin(i+6.*u)+9.*sin(u*3.),-u*(34.+18.*h)))
    draw_polyline(line,ink(accent,.48*sin(PI*f)),.58,true)
   var shine=Vector2(203.+fposmod(t*85.,117.),251.+fposmod(t*85.,117.)*.125)
   twinkle(shine,8.,pow(sin(fposmod(t*85.,117.)/117.*PI),3.)*.84,white,.23)
  4:
   for i in 20:
    var d=rnd(i,2)
    var p=Vector2(fposmod(317.*rnd(i)+t*(15.+d*27.),339.)-13.,fposmod(rnd(i,3)*340.+t*(13.+d*21.),356.)+6.*sin(t*2.+i))
    var v=vec(i+sin(t*2.7+i))*(2.2+3.9*d)
    var b=v.orthogonal()*(.10+.35*absf(sin(i+t*3.)))
    var leaf=Color("6d982c").lerp(Color("f3e879"),d)
    draw_polygon(PackedVector2Array([p-v,p+b,p+v,p-b]),PackedColorArray([ink(leaf,.77),ink(leaf.lightened(.47),.91),ink(leaf,.95),ink(leaf.darkened(.56),.91)]))
   var f=fposmod(t*.45+.06,1.)
   twinkle(Vector2(549,278).lerp(Vector2(575,151),f),12.,sin(PI*f)*.91,accent,.18)
   twinkle(Vector2(578,153),14.,.74*k,white)
  5:
   var gems=[Vector2(49,106),Vector2(30,139),Vector2(58,145),Vector2(91,318),Vector2(114,325),Vector2(73,307),Vector2(271,198),Vector2(345,148),Vector2(288,46)]
   for j in gems.size():
    var b=pow(.5+.5*cos(j*1.94-t*4.3),7.)
    twinkle(gems[j],(13. if j<6 else 7.)+3.*k,b+.48*k,accent,-.28)
   for i in 32:
    var p=Vector2(219.+rnd(i,2)*187.,218.-fposmod(214.*rnd(i)+t*(9.+rnd(i)*19.),187.))
    glow(p,Vector2.ONE*3.,accent,.51)
    draw_circle(p,.58,ink(white,.4+.29*sin(t*3.+i)),true,-1.,true)
   var end=Vector2(195,83)
   twinkle(end.lerp(Vector2(265,95),beat),11.,pow(sin(beat*PI),2.)*.88,white,.16)
  6:
   for i in 14:
    var p=Vector2(409.+213.*rnd(i,3),245.-fposmod(t*19.+211.*rnd(i,5),212.))
    twinkle(p,9.,pow(.5+.5*cos(t*4.4+i*8.),3.),accent,.16)
  7:
   # Coordinates live on the two sloping glass panels.
   var o=Vector2(575.,127.)
   for j in 3:
    var a=t*(1.9 if j!=1 else -2.35)+j*2.7
    var ring=PackedVector2Array()
    for i in 40:
     var d=vec(a+i*.101)*(15.+6.*j)
     ring.append(o+Vector2(d.x-.26*d.y,d.y-.25*d.x))
    draw_polyline(ring,ink(Color("ff5c51"),.81),1.,true)
    glow(ring[39],Vector2.ONE*4.,accent,.94)
   for i in 7:
    var p=Vector2(532.+i*8.,255.-i*.86)
    var x=15.+sin(t*5.2-i*.94)*9.+10.*h
    draw_line(p,p+Vector2(.58*x,-x),ink(accent,.68),2.,true)
   for i in 5:
    var p=Vector2(373.+5.*i,149.-i*4.72)
    var x=40.+17.*cos(t*3.1+i*.83)
    draw_line(p,p+Vector2(x,-x*.26),ink(Color("ff6267"),.74),.74,true)
   for j in 2:
    var u=fposmod(t*1.17+.5*j,1.)
    rain(Vector2(377.,234.),(23.+8.*h+14.*k)*u,.34,1.-u,accent)
   var xy=[Vector2(392,226),Vector2(417,200),Vector2(463,189),Vector2(502,148),Vector2(530,141),Vector2(556,129)]
   for i in 5:
    var v=fposmod(t*1.2-.084*i,1.)
    draw_line(xy[i],xy[i+1],ink(accent,.38+.32*h),.7,true)
    ribbon(xy[i].lerp(xy[i+1],v),xy[i],1.,white,.72)
    glow(xy[i].lerp(xy[i+1],v),Vector2.ONE*6.,accent,.84)
  8:
   var pools=[Vector2(228,270),Vector2(509,278),Vector2(336,216),Vector2(139,233),Vector2(347,314)]
   for i in 5:
    var v=fposmod(t*.56+i*.37,1.)
    var p=pools[i]
    var c=accent if i%2==0 else Color("c48aff")
    glow(p,Vector2(48,6),c,.52*(1.-v))
    rain(p,6.+58.*v,.139,.81*(1.-v),c)
    rain(p,3.+45.*v,.14,.45*(1.-v),c)
   if age>=0.:
    for i in 3:
     var u=clampf(age-i*.12,.0,1.)
     rain(Vector2(417,246),4.+177.*u,.22,.93*(1.-u),accent)
   for i in 54:
    var j=rnd(i,5)
    var p=Vector2(25.+335.*rnd(i)+9.*cos(t*1.5+i),195.-fposmod(rnd(i,3)*132.+t*(7.+14.*j),137.))
    var a=.46+.42*cos(i+3.*t)
    glow(p,Vector2.ONE*(4.+4.*j),accent,a)
    draw_circle(p,.47+.69*j,ink(white,a),true,-1.,true)
  9:
   for i in 114:
    var j=rnd(i,3)
    var x=fposmod(695.*rnd(i)+t*(95.+213.*j),695.)-24.
    var p=Vector2(x,217.+(.173*x)+rnd(i,6)*69.+9.*sin(t*3.+x*.022+i))
    if p.y>354.:continue
    ribbon(p,p-Vector2(7.+14.*j,1.9+3.2*j),.28+.32*j,Color("ffc57a"),.24+.52*j)
   var ice=[Vector2(225,128),Vector2(428,66),Vector2(388,122),Vector2(528,137),Vector2(32,268),Vector2(139,209)]
   for i in ice.size():
    var b=pow(.5+.5*cos(t*3.86+4.*i),7.)
    twinkle(ice[i],14.+9.*k,b+.54*k,accent,-.5)
   for i in 3:
    var v=fposmod(.48*t+.31*i,1.)
    var p=ice[i+1]+Vector2(62.*v,116.*v)
    ribbon(p,p-Vector2(12.,23.),1.16,accent,.91*sin(PI*v))
  10:
   for i in 5:
    var p=Vector2(458.+i*21.,292.+i*2.)
    var c=Color("f555ff").lerp(Color("65e9ff"),i*.24)
    var a=pow(.5+.5*cos(7.*t-i*1.33),4.)+k*.44
    glow(p,Vector2(13.,44.),c,.6*a)
    draw_line(p-Vector2(5.,.65),p+Vector2(5.,.65),ink(white,a),1.25,true)
   for i in 23:
    var p=Vector2(428.+i*5.7,184.)
    var v=.52+.35*sin(t*6.+i*1.03)+.24*sin(t*4.-i*.39)
    draw_line(p,p+Vector2(0.,-2.-(10.+7.*h+11.*k)*v),ink(accent,.31+.4*v),2.,true)
   for i in 5:
    twinkle(Vector2(438.+i*25.,109.-i*10.4),9.,.38+.45*absf(sin(t*3.+i)),accent,.09)
  11:
   var p=Vector2(191,35)
   var b=Color("eacfff")
   var phase=.3+.81*h+.25*k
   draw_arc(p,29.+4.*h,-1.03+phase,1.86+phase,58,ink(b,.42+.4*h),.7,true)
   twinkle(p+vec(-1.03+phase)*(29.+4.*h),12.,.81,b,.12)
   for j in 17:
    var side=1. if j%2==1 else -1.
    var u=fposmod(t*.17+rnd(j,1),1.)
    var x=320.+side*(172.+rnd(j,2)*133.+14.*sin(j+4.*u))
    var q=Vector2(x,318.-u*161.)
    var op=sin(PI*u)*(.58+.16*cos(j+t*2.))
    glow(q,Vector2(8.,14.),accent,op)
    var tail=PackedVector2Array()
    for i in 14:
     tail.append(q+Vector2(2.8*sin(i*.27)*cos(t*3.+j+i*.27),-i*.91))
    draw_polyline(tail,ink(accent,op*.7),.68,true)
    draw_circle(q,1.,ink(b,op),true,-1.,true)
   if age>0.:
    for j in 13:
     var u=clampf(age*1.33-.013*j,0.,1.)
     var q=p.bezier_interpolate(Vector2(218,15),Vector2(267,112),Vector2(306,99),u)
     twinkle(q,7.-j*.25,sin(u*PI),b,.36)
 # A warm or cool accent frames the actual button, leaving the label untouched.
 if h>.01 and is_instance_valid(action) and action.is_visible_in_tree():
  var ext=action.size/6.
  for side in [-1,1]:
   var pt=hotspot+Vector2((ext.x+4.+(1.-h)*13.+k*8.)*side,0)
   glow(pt,Vector2(24.,23.),accent,.83*h)
   twinkle(pt,7.+4.*k,h,accent,.0)
   ribbon(pt,pt+Vector2(side*(13.+9.*beat),0.),.68,accent,.8*h)
