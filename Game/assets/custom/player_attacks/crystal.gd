extends Node2D
const GEM=[Vector2(1321,837),Vector2(1411,799),Vector2(1548,764),Vector2(1678,837),Vector2(1545,910),Vector2(1411,877)]
const CENTER=Vector2(1500,837)
var holder:AnimatedSprite2D
var matte=ShaderMaterial.new()
var sample_tex:Texture2D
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
var phase=0.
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
func _ready():
 holder=get_parent()
 process_priority=800
 z_index=4
 texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 var shader=preload("res://assets/custom/player_attacks/lift.gdshader")
 matte.shader=shader
 var rng=RandomNumberGenerator.new()
 rng.seed=2128
 for i in 145:cluster.append(Vector4(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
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
func start_cast():
 received=false
 rest=holder.get_parent().position
 active=true
 if primary:holder.material=matte
 sample_tex=holder.sprite_frames.get_frame_texture(holder.animation,2)
 timer=0.
 age=0.
 hit=-1.
 prev=-1
 in_flight=false
 contact=null
 show()
func S(a,b,p):return smoothstep(a,b,p)
func target():
 var unit=foe.get_parent()
 var bounds=foe.position
 var height=unit.to_local(to_global(Vector2(0,-211.11))).y
 var contact_y=clampf(height,bounds.y+foe.size.y*.18,bounds.y+foe.size.y*.82)
 return to_local(unit.to_global(Vector2(bounds.x+foe.size.x*.46,contact_y)))
func _process(delta):
 delta*=rate
 if active and (not is_instance_valid(foe) or not foe.is_inside_tree()):
  get_parent().get_node("PlayerAttackEffects").retire(self)
  return
 if not active:return
 pose=holder.frame
 phase=holder.frame_progress
 if prev!=pose:
  age=0.
  prev=pose
 else:age+=delta
 timer+=delta
 # Stage the caster and her native ground shadow as one visual while the camera closes in.
 var stage=(1.-pow(1.-clampf(timer/.14,0.,1.),3.))
 if pose==4:stage=pow(1.-clampf(age/.176,0.,1.),3.)
 if staged:holder.get_parent().position=rest-Vector2(172.*stage*signf(holder.scale.x),0)
 scale=Vector2.ONE/absf(holder.scale.x)
 palm=(holder.offset+[Vector2(557,983),Vector2(965,916),Vector2(1309,836),Vector2(1360,836),Vector2(578,1250)][pose])*holder.scale.y
 matte.set_shader_parameter("pose",pose)
 matte.set_shader_parameter("time",timer)
 matte.set_shader_parameter("decay",S(.008,.123,age) if pose==3 else 0.)
 if pose<2:
  flight=0.
  point=palm
 elif pose<4:
  goal=target()
  if is_instance_valid(contact):
   if hit<0.:
    hit=0.
   goal=to_local(contact.global_position)
  flight=clampf(phase,0.,1.) if pose==2 else 1.
  # Use one world-space line through the entire launch, independent of the forward lunge.
  if not in_flight:
   source_world=to_global(Vector2(palm.x,-211.11))
   target_world=to_global(goal)
   in_flight=true
  start_line=to_local(source_world)
  if hit<0.:goal=to_local(target_world)
  axis=(goal-start_line).normalized()
  var travel=start_line.distance_to(goal)
  var x=flight*(.88+.12*flight)
  point=start_line+axis*lerpf(29.,travel-178.*.157,x)
 elif is_instance_valid(contact):goal=to_local(contact.global_position)
 if hit>=0.:hit+=delta
 queue_redraw()

func halo(p,w,h,c):
 draw_texture_rect(glow,Rect2(p-Vector2(w,h),Vector2(w,h)*2.),false,c)
func poly(p,c):
 var pts=PackedVector2Array(p)
 if Geometry2D.triangulate_polygon(pts).size()>0:draw_colored_polygon(pts,c)
func ink(pts,c,w):
 draw_polyline(PackedVector2Array(pts),c,w,true)
func facet(p,d,h,w,col):
 if h<.6 or w<.17 or col.a<.02:return
 var n=d.orthogonal()*w
 poly([p+d*h,p+n,p-d*h*.65,p-n],col)
func glint(p,r,a,rot=0.):
 if r<1.6 or a<.025:return
 var d=Vector2.from_angle(rot)
 halo(p,r*1.6,r*1.6,Color(.77,.21,1.,.51*a))
 facet(p,d,r,r*.111,Color(1,.89,1,a))
 facet(p,d.orthogonal(),r*.81,r*.103,Color(.96,.91,1,a))
func arc(p,rad,start,arc_size,col,thick,tilt):
 var pts=PackedVector2Array()
 for i in 33:
  pts.append(p+(Vector2.from_angle(start+arc_size*i/32.)*rad).rotated(tilt))
 ink(pts,col,thick)
func gem(p,rot,sc,a):
 var uv=PackedVector2Array()
 var pts=PackedVector2Array()
 for v in GEM:
  pts.append(p+((v-CENTER)*sc).rotated(rot))
  uv.append(v/Vector2(1752.,2336.))
 if sc.x>.10:
  var outline=pts.duplicate()
  outline.append(pts[0])
  ink(outline,Color(.25,.02,.56,.87*a),4.4)
 draw_polygon(pts,PackedColorArray([Color(1,1,1,a)]),uv,sample_tex)
 pts.append(pts[0])
 ink(pts,Color(1,.78,1,a*.93),1.28)
func charge():
 var size=S(0.,.09,timer) if pose==0 else .95+phase*.28
 var r=23.*size if pose==0 else 31.*size
 var p=palm
 var rot=timer*17.
 halo(p,75*size,68*size,Color(.61,.04,1.,.42))
 halo(p,46*size,46*size,Color(1.,.57,1.,.38))
 if r>.1:
  for i in 3:
   var b=rot+i*TAU/3.
   arc(p,Vector2(r,r*.87),b,1.22,Color(.94,.69,1.,.83),1.1,-.38)
   glint(p+(Vector2.from_angle(b)*Vector2(r,r*.87)).rotated(-.38),6.,.94,b)
 for i in 26:
  var seed=cluster[i]
  var t=fposmod(seed.z+timer*6.,1.)
  var d=Vector2.from_angle(seed.x*TAU+rot*.42)
  var q=p+d*(r*.19+(1.-t)*(43.+seed.y*29.))
  facet(q,d,5.*sin(t*PI),1.2*sin(t*PI),Color(.97,.68,1.,sin(t*PI)))
 if pose==1:
  glint(p+Vector2(1,-13),11.+8.*phase,1.,rot*.28)
  glint(p+Vector2(-6,4),7.,.84,-rot*.24)
  halo(p,55,5,Color(1.,.93,1.,.76*S(.5,1.,phase)))
func stream():
 var t=maxf(0.,hit)
 var a=1.-S(.009,.129,t)
 if a<.005:return
 var start=start_line+axis*maxf(0.,(palm-start_line).dot(axis))
 if hit>=0.:start=palm
 var end=point if hit<0. else goal
 var d=end-start
 var n=d.normalized().orthogonal()

 # A fading helix wrapping a tapered, faceted luminous wake.
 var tail=S(.001,.12,t)*.985
 for i in 4:
  var left=[]
  var right=[]
  for j in 34:
   var x=lerpf(tail,1.,j/33.)
   var h=sin(x*PI)
   var amp=(0. if i==0 else 1.)*(3.5+i*1.3)*sin(x*8.6+float(i)*2.094-timer*29.)*h
   var pos=start+d*x+n*amp
   var w=[11.,2.8,1.9,1.25][i]*(.11+.89*sin(PI*x))*(.035+.965*S(tail,tail+.112,x))*(.2+.8*x)
   left.append(pos-n*w)
   right.push_front(pos+n*w)
  var coords=PackedVector2Array(left+right)
  if Geometry2D.triangulate_polygon(coords).size()>0:
   draw_colored_polygon(coords,[Color(.57,.05,1.,.51*a),Color(.97,.51,1.,.93*a),Color(.66,.34,1.,.78*a),Color(1.,.92,1.,a)][i])
 for j in 17:
  var x=lerpf(tail,1.,j/16.)
  halo(start+d*x,34.,24.,Color(.58,.13,1.,.145*a))
 if t==0.:
  var sc=.157+.059*sin(PI*flight)
  halo(point,69.,59.,Color(.78,.11,1.,.77))
  halo(point,56.,28.,Color(1.,.77,1.,.76))
  gem(point,axis.angle(),Vector2(sc,sc*(1.+.11*sin(flight*PI*2))),1.)
  glint(point+Vector2(7,-10).rotated(axis.angle()),11.,.98,flight*2.)
  glint(point+axis*27.,8.,.98)
  for j in 4:
   var phi=flight*5.7+j*PI*.5
   var sat=point-axis*(29.+9.*j)+axis.orthogonal()*sin(phi)*(18.+j*3.)*S(.025,.43,flight)
   if (sat-start).dot(d)>0:gem(sat,axis.angle()-.37*cos(phi),Vector2(.04,.038),.91)
 for j in 28:
  var seed=cluster[j]
  var x=fposmod(seed.x+timer*6.,1.)
  if x<tail:continue
  var q=start+d*x+n*((seed.z-.5)*42.)
  facet(q,d.normalized(),(3.+seed.y*7.)*sin(PI*x),1.2,Color(.99,.74,1.,a*.85))
func impact():
 var t=hit
 if t>.302 or pose==4:return
 var a=1.-S(.01,.19,t)
 var c=goal
 if a>.018:
  halo(c,188,153,Color(.23,.015,.44,a*.94))
  halo(c,158,123,Color(.63,.08,1.,a*.96))
  halo(c,100,81,Color(1.,.75,1.,a*.94))
  halo(c,199,21,Color(.87,.64,1.,a*.86))
  var radius=21.+98.*(1.-pow(a,2.))
  for j in 5:
   var phi=j*TAU/5.-t*3.
   arc(c,Vector2(radius*.76,radius),phi,.93,Color(.74,.37,1.,.64*a),4.3*a+.1,-.28)
   arc(c,Vector2(radius*.76,radius),phi,.82,Color(1.,.91,1.,.94*a),1.9*a+.1,-.28)
  for j in 12:
   var v=Vector2.from_angle(j*TAU/12.+.23)
   var r=(54.+cluster[j].w*66.)*a
   facet(c+v*radius*.35,v,r,r*.111,Color(.75,.29,1.,.79*a))
   facet(c+v*radius*.35,v,r*.87,r*.05,Color(1.,.97,1.,a))
  glint(c,85*a,a,.24)
 for j in range(30,132):
  var seed=cluster[j]
  var u=t-.032*seed.w
  var life=.15+.092*seed.z
  if u<.0 or u>=life:continue
  var q=u/life
  var d=Vector2.from_angle(seed.x*TAU)
  var vel=d*(380.+seed.y*990.)+Vector2(144,-145)
  var loc=c+vel*(1.-exp(-u*7.))*.143+Vector2(0,830*u*u)
  var fade=1.-S(.45,1.,q)
  if j<48:
   var spin=d.angle()+u*(seed.w*22.-11.)
   var sc=(.036+.043*seed.z)*(.53+.47*fade)
   halo(loc,29.,28.,Color(.63,.06,1.,.57*fade))
   gem(loc,spin,Vector2(sc,sc*(.5+.55*absf(sin(spin*2.)))),fade)
   glint(loc+Vector2(3,-2),6.*(1.-q),fade,spin)
  elif j<70:
   glint(loc,3.+seed.z*10.,fade,seed.w+u*3.)
  else:
   facet(loc,vel.normalized(),(7.+seed.z*13.)*fade,1.45*fade,Color(.95,.67,1.,fade))
func _draw():
 if not active:return
 if primary and pose<=1:charge()
 if pose==2 or pose==3:
  var k=1.-S(.01,.145,hit)
  if primary and k>.01:
   halo(palm,61,65,Color(.81,.17,1.,k*.47))
   for j in 3:
    var angle=timer*17.+TAU*j/3.
    var size=Vector2(17.,41.)*(1.+.45*flight)
    arc(palm,size,angle,1.33,Color(1.,.82,1.,k*.84),1.58,-.12)
    glint(palm+(Vector2.from_angle(angle)*size).rotated(-.12),8.,k,angle)
  stream()
 if hit>0. and hit<.36:impact()
