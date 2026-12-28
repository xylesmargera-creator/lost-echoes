extends Node2D
# Wind Slash test. There is only one cast path. The smaller curls rotate about it.
const HAND=[Vector2(272,141),Vector2(414,168),Vector2(406,181),Vector2(346,192),Vector2(288,192)]
const MINT=Color("69eaae")
const IVORY=Color("fbffce")
const JADE=Color("078c79")
const LIME=Color("b1ff89")
const CORE=Color("fcfff2")
var holder:AnimatedSprite2D
var matte=ShaderMaterial.new()
var glow:Texture2D
var foe:Control
var contact:Node2D
var active=false
var primary=true
var staged=false
var rate=1.
var received=false
var rest=Vector2.ZERO
var pose=0
var prev=-1
var timer=0.
var age=0.
var hit=-1.
var flight=0.
var palm=Vector2.ZERO
var goal=Vector2.ZERO
var axis=Vector2.RIGHT
var point=Vector2.ZERO
var cluster=[]
var source_world=Vector2.ZERO
var target_world=Vector2.ZERO
var start_line=Vector2.ZERO
var in_flight=false
var idle=false
var zoom=1.
var target_size=1.
var anchor=Vector2.ZERO
func _ready():
 holder=get_parent()
 process_priority=800
 z_index=4
 texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 var sh=preload("res://assets/custom/player_attacks/clean.gdshader")
 matte.shader=sh
 var rng=RandomNumberGenerator.new()
 rng.seed=6517
 for i in 168:cluster.append(Vector4(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
 var gradient=Gradient.new()
 gradient.offsets=PackedFloat32Array([0,.09,.26,.54,.8,1])
 gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.92),Color(1,1,1,.56),Color(1,1,1,.17),Color(1,1,1,.033),Color(1,1,1,0)])
 var gr=GradientTexture2D.new()
 gr.gradient=gradient
 gr.width=256
 gr.height=256
 gr.fill=GradientTexture2D.FILL_RADIAL
 gr.fill_from=Vector2(.5,.5)
 gr.fill_to=Vector2(1,.5)
 glow=gr
 hide()
 zoom=absf(holder.get_parent().global_scale.x)
func start_cast():
 zoom=absf(holder.get_parent().global_scale.x)
 received=false
 rest=holder.get_parent().position
 active=true
 if primary:holder.material=matte
 timer=0.
 age=0.
 hit=-1.
 prev=-1
 idle=false
 in_flight=false
 contact=null
 target_size=clampf(foe.size.y/270.,.83,1.27)
 show()
func S(a,b,p):return smoothstep(a,b,p)
func target():
 return to_local(foe.get_parent().to_global(foe.position+foe.size*Vector2(.46,.52)))
func _process(delta):
 delta*=rate
 if active and (not is_instance_valid(foe) or not foe.is_inside_tree()):
  get_parent().get_node("PlayerAttackEffects").retire(self)
  return
 if not active:return
 timer+=delta
 if not idle:
  pose=holder.frame
  if prev!=pose:
   age=0.
   prev=pose
  else:age+=delta
  matte.set_shader_parameter("pose",pose)
 var stage=clampf((absf(holder.get_parent().global_scale.x)/zoom-1.)/.28,0.,1.)
 if staged:holder.get_parent().position=rest-Vector2(190.*stage*signf(holder.scale.x),0)
 scale=Vector2.ONE/absf(holder.scale.x)
 if not idle:palm=(holder.offset+HAND[pose])*holder.scale.y
 if pose>=2 or in_flight:
  goal=target()
  if not in_flight:
   source_world=to_global(palm)
   target_world=to_global(goal)
   in_flight=true
  start_line=to_local(source_world)
  axis=(to_local(target_world)-start_line).normalized()
  if is_instance_valid(contact):
   if hit<0.:
    hit=0.
   goal=to_local(contact.global_position)
   anchor=foe.get_parent().to_local(contact.global_position)
  elif hit>=0.:
   goal=to_local(foe.get_parent().to_global(anchor))
  else:
   goal=to_local(target_world)
  flight=clampf((timer-.116)/.082,0.,1.)
  point=start_line.lerp(goal,.175+.825*(flight*(.73+.27*flight)))
 if hit>=0.:hit+=delta
 if idle and (stage<.003 and hit>.195 or timer>.8):
  get_parent().get_node("PlayerAttackEffects").retire(self)
 queue_redraw()

func halo(p,w,h,c):
 draw_texture_rect(glow,Rect2(p-Vector2(w,h),Vector2(w,h)*2.),false,c)
func poly(p,c):
 var pts=PackedVector2Array(p)
 if c.a>.015 and Geometry2D.triangulate_polygon(pts).size()>0:draw_colored_polygon(pts,c)
func tint(c,a):return Color(c,clampf(a,0.,1.))
func gleam(p,r,theta,a):
 if a<.03 or r<1.:return
 var d=Vector2.from_angle(theta)*r
 var n=d.orthogonal()
 poly([p+d,p+n*.11,p-d,p-n*.11],tint(CORE,a))
 poly([p+n*.69,p+d*.08,p-n*.69,p-d*.08],tint(IVORY,a))
func mote(p,d,r,a):
 if r<.9 or a<.025:return
 var n=d.orthogonal()*r*.17
 poly([p+d*r,p+n,p-d*r*.68,p-n],tint(IVORY,a))
func leaf(p,rot,r,phase,a):
 if r<1. or a<.03:return
 var d=Vector2.from_angle(rot)*r
 var n=d.orthogonal()*(.13+.26*absf(sin(phase)))
 var mid=p+n*.17
 poly([p-d,p-d*.37+n,p+d*.41+n*.81,p+d,p+d*.21-n*.73,p-d*.51-n*.82],tint(Color("147d59"),a))
 poly([p-d*.92,p-d*.38+n*.87,p+d*.37+n*.77,p+d*.96,mid],tint(LIME if cos(phase)>0 else MINT,a))
 poly([p-d*.8,mid,p+d*.87,p+d*.19-n*.52,p-d*.35-n*.64],tint(Color("43c371"),a))

# Variable width, two-tone crescent. Its edge and inner ridge have separate taper.
func stroke_curve(pts,widths,c,shine):
 if c.a<.01:return
 var outer=[]
 var inner=[]
 var ridge=[]
 for i in pts.size():
  var n=(pts[mini(i+1,pts.size()-1)]-pts[maxi(0,i-1)]).normalized().orthogonal()
  var d=n*maxf(.045,widths[i])
  outer.append(pts[i]+d*.52)
  inner.push_front(pts[i]-d*.48)
  ridge.push_front(pts[i]+d*.1)
 poly(outer+inner,c)
 if shine.a>.015:poly(outer+ridge,shine)
func swoop(a,b,c,d,w,color,edge):
 var pts=[]
 var widths=[]
 for i in 25:
  var x=float(i)/24.
  pts.append(a.bezier_interpolate(b,c,d,x))
  widths.append(w*pow(maxf(0.,sin(PI*x)),.83)*(.35+.97*x))
 stroke_curve(pts,widths,color,edge)
func curl(center,rad,angle,length,tilt,w,color,edge):
 var pts=[]
 var widths=[]
 for i in 30:
  var x=float(i)/29.
  var theta=angle+x*length
  var r=rad*(.78+.22*x)
  pts.append(center+(Vector2.from_angle(theta)*r).rotated(tilt))
  widths.append(w*pow(maxf(0.,sin(PI*x)),.7)*(.48+.93*x))
 stroke_curve(pts,widths,color,edge)
func charge():
 var size=S(0.,.065,timer)
 var open=S(.055,.122,timer)
 var a=size*(1.-S(.112,.15,timer))
 if a<.01:return
 var center=palm+Vector2(7.+open*15.,0)
 halo(center,65.+open*47.,61.+open*22.,Color(.19,1.,.61,.35*a))
 halo(center,34.,32.,Color(.9,1.,.65,.58*a))
 for j in 4:
  var s=cluster[j]
  var rad=Vector2(28.+j*4.3+open*22.,15.+j*3.45+open*32.)*(.44+.56*size)
  var angle=j*TAU/4.+timer*31.
  var drift=Vector2(-5.+j*2.,(j-1.6)*(1.+open*4.))
  curl(center+drift,rad,angle,1.35+s.x*.76,-.55+.28*j,(4.+s.z*5.)*(.77+.69*open),tint(MINT,.88*a),tint(IVORY,.93*a))
  if j%2==0:
   curl(center+drift,rad*1.15,angle-.44,1.62,-.55+.28*j,1.7,tint(CORE,a),Color.TRANSPARENT)
 for i in 30:
  var r=cluster[i]
  var x=fposmod(r.w+timer*6.8,1.)
  var dir=Vector2.from_angle(r.y*TAU+timer*13.)
  var p=center+dir*(13.+(1.-x)*(64.+r.z*28.))
  if i%7==0:leaf(p,dir.angle()+1.25,4.+r.z*2.,timer*24.+i,sin(PI*x)*a)
  else:mote(p,dir.orthogonal(),(3.+r.x*5.)*sin(x*PI),a)
 if open>.22:
  var k=(1.-S(.103,.14,timer))*open
  gleam(center+Vector2(12.,0),27.*k,-.2,k)
func blade(front,dir,r,deep,wide,a,twist,main):
 if a<.02:return
 var perp=Vector2(-dir.y,dir.x)
 var pts=[]
 var widths=[]
 for j in 53:
  var u=j/52.
  var v=2.*u-1.
  var d=pow(absf(v),2.15)*deep
  var wiggle=(sin(v*6.+timer*41.)*.014+twist*v*.12)*r
  var p=front-dir*(wide*.48+d*(1.-twist*v*.19))+perp*(v*r+wiggle)
  pts.append(p)
  widths.append(wide*pow(maxf(0.,1.-v*v),1.23)*(1.+.083*sin(v*9.+timer*42.)+.09*v))
 if main:
  stroke_curve(pts,widths.map(func(w):return 1.16*w),tint(JADE,a*.96),tint(MINT,a))
  stroke_curve(pts,widths,tint(Color("4adc95"),a),tint(Color("bdff92"),a))
  var ridge=[]
  for j in pts.size():ridge.append(pts[j]+dir*(widths[j]*.067))
  stroke_curve(ridge,widths.map(func(w):return .54*w),tint(Color("e0ffab"),a),tint(CORE,a))
  for j in range(6,47,4):
   halo(pts[j],50.,46.,Color(.55,1.,.57,.14*a))
 else:stroke_curve(pts,widths,tint(MINT,a),tint(IVORY,a))
func launch():
 var t=maxf(0.,hit)
 var a=1.-S(.002,.092,t)
 if a<.012:return
 var n=Vector2(-axis.y,axis.x)
 var x=flight
 var k=S(.0,.48,x)
 var r=59.+47.*k+9.*sin(PI*x)+t*308.
 var pos=point+axis*minf(81.,1150.*t)
 var depth=43.+51.*k
 var origin=palm
 var span=pos-origin
 var size=span.length()
 var ribbon=1.-S(.0,.11,t)
 # Streams open out from the palm, with a clearing down the middle.
 for j in 6:
  var side=1. if j%2==0 else -1.
  var seed=cluster[j+5]
  var v=side*(.17+.083*j)
  var end=pos-axis*(17.+v*v*depth)+n*(v*r)

  var curve=n*(side*(13.+seed.y*14.)+sin(timer*55.+j*1.65)*13.)
  var root=origin+n*(v*24.)-axis*minf(37.,size*.11)
  var start=root.lerp(end,clampf(j*.082+.17*sin(j*4.+timer*25.)+S(.0,.095,t)*.93,0.,.98))
  if start.distance_to(end)<25.:continue
  swoop(start,start.lerp(end,.33)+curve,start.lerp(end,.75)+curve*.54,end,4.4+5.9*seed.w,tint(JADE,a*.51),tint(MINT,.75*a))
 for j in 2:
  var side=1. if j==0 else -1.
  var apex=pos-axis*25.+n*side*15.
  var base=pos-axis*(depth*1.44)+n*side*r*.83
  swoop(base,base+axis*85.-n*side*24.,apex-axis*51.+n*side*6.,apex,8.,tint(MINT,.92*a),tint(IVORY,a))
 # Convex front and separated wind teeth from the original third pose.
 halo(pos-axis*24.,111.,94.,Color(.13,.96,.53,.42*a))
 blade(pos-axis*27.+n*6.,axis.rotated(.035),r*.79,depth*.76,12.,a*.81,-.61,false)
 blade(pos,axis,r,depth,22.+15.*k,a,.33,true)
 blade(pos+axis*9.-n*3.,axis.rotated(-.07),r*.86,depth*.82,3.8,.93*a,.55,false)
 for j in 5:
  var s=cluster[10+j]
  var side=1. if j%2==0 else -1.
  var root=pos-axis*(depth*(.98+s.w*.72))+n*(side*r*(.61+s.z*.49))
  var end=pos-axis*(8.+s.x*39.)+n*side*r*.56
  var bulge=n*side*(28.+s.y*31.)
  swoop(root,root.lerp(end,.47)+bulge,end-axis*18.+bulge*.54,end,(2.3+s.x*4.)*a,tint(MINT,a),tint(IVORY,a))
 for j in 44:
  var s=cluster[j+22]
  var v=fposmod(timer*7.+s.y,1.)
  var q=origin+span*v+n*((s.x-.5)*(45.+111.*v)+11.*sin(timer*34.+s.z*TAU))
  if j%6==0:leaf(q,axis.angle()+sin(s.y*13.+timer*18.),4.+4.4*s.z,timer*60.+s.x*4.,ribbon*sin(v*PI))
  else:mote(q,axis,3.+s.w*9.,sin(v*PI)*a)
 gleam(pos-axis*10.,12.+sin(PI*x)*8.,axis.angle(),a)
func burst():
 var t=hit
 var c=goal
 var s=target_size
 var f=1.-S(.0,.122,t)
 var u=1.-exp(-t*14.)
 var fade=1.-S(.075,.231,t)
 var n=Vector2(-axis.y,axis.x)
 if f>.018:
  halo(c,161.*s,155.*s,Color(.05,.69,.45,.66*f))
  halo(c,109.*s,77.*s,Color(.89,1.,.52,.83*f))
  halo(c,169.*s,14.*s,Color(.91,1.,.75,.79*f))
  gleam(c,79.*s*f,axis.angle()-.16,f)
  for j in 8:
   var a=j*TAU/8.+.16
   var d=Vector2.from_angle(a)
   var r=(32.+cluster[j].w*67.)*s*f
   var end=c+d*r
   poly([end,c+d*r*.18+n.rotated(a)*7.*f,c-d*4.,c+d*r*.18-n.rotated(a)*7.*f],tint(IVORY,f*.87))
 # Splitting gust sweeps past the native impact, curls and breaks up.
 if fade>.01:
  for j in 6:
   var signum=1. if j%2==0 else -1.
   var b=cluster[j+8]
   var start=c-axis*(17.+31.*u)+n*signum*13.
   var end=c+axis*(31.+u*(53.+b.y*81.))*s+n*(signum*(37.+u*124.)*s*(.59+b.x*.57))
   var rise=n*signum*s*(28.+92.*u)
   var control=c+axis*(45.+b.x*86.)*s

   var root=start.lerp(control+rise*.56,S(.031,.22,t)*.84)
   swoop(root,control+rise*(.15+b.z*.51),end-axis*26.-rise*.44,end,(6.+12.*b.w)*fade,tint(JADE,fade*.88),tint(IVORY,.91*fade))
  for j in 4:
   var phi=j*PI*.5+t*11.4
   var rad=(29.+107.*u)*s*(.82+j*.056)
   curl(c,Vector2(rad,rad*(.74+.061*j)),phi,1.24,-.49+.24*j,9.*fade,tint(MINT,.91*fade),tint(CORE,fade*.91))
 for j in range(42,158):
  var seed=cluster[j]
  var delay=seed.w*.026
  var life=.097+seed.z*.164
  if t<=delay or t>=life+delay:continue
  var age2=t-delay
  var k=age2/life
  var d=Vector2.from_angle(seed.x*TAU)
  var vel=d*(375.+seed.y*733.)+axis*443.
  var p=c+vel*(1.-exp(-age2*6.))*.178*s+n*(16.*sin(7.*k+seed.y*TAU)*k)
  var strength=1.-S(.5,1.,k)
  if j<62:
   leaf(p,d.angle()+age2*(seed.w*35.-18.),(4.+seed.y*6.)*strength,age2*40.+seed.w*8.,strength)
  elif j<77:gleam(p,(4.+seed.y*9.)*strength,d.angle()+age2,strength)
  else:mote(p,vel.normalized(),(6.+seed.y*15.)*strength,strength)
func _draw():
 if not active:return
 if primary and not idle and timer<.19:charge()
 if in_flight and hit<.095:launch()
 if hit>0 and hit<.294:burst()
