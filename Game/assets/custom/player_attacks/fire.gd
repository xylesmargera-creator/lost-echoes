extends Node2D
const HANDS=[Vector2(106,200),Vector2(135,170),Vector2(204,274),Vector2(194,303),Vector2(212,264)]
var player:AnimatedSprite2D
var primary=true
var staged=false
var rate=1.
var received=false
var foe:Control
var contact:Node2D
var mask:ShaderMaterial
var arm=Polygon2D.new()
var aura=Node2D.new()
var edge=Node2D.new()
var effects=Node2D.new()
var jets=[]
var glow:Texture2D
var t=0.
var age=0.
var dt=-1.
var prev=-1
var pose=0
var hand=Vector2.ZERO
var tip=Vector2.ZERO
var sw=0.
var energy=0.
var power=0.
var form=0.
var sweep=0.
var foot=Vector2.ZERO
var sparks=[]
var root=Vector2.ZERO
var hit=Vector2.ZERO
var active=false
var lastpos=Vector2.ZERO
var fade=0.
func material(sh):
 var m=ShaderMaterial.new()
 m.shader=sh
 return m
func mesh_grid(cols,rows,fn):
 var pts=PackedVector2Array()
 var uv=PackedVector2Array()
 var idx=PackedInt32Array()
 for i in range(cols+1):
  for j in range(rows+1):
   var u=float(i)/cols
   var v=float(j)/rows
   pts.push_back(fn.call(u,v))
   uv.push_back(Vector2(u,v))
   if i<cols and j<rows:
    var a=i*(rows+1)+j
    var b=a+rows+1
    idx.append_array(PackedInt32Array([a,b,a+1,b,b+1,a+1]))
 var arr=[]
 arr.resize(Mesh.ARRAY_MAX)
 arr[Mesh.ARRAY_VERTEX]=pts
 arr[Mesh.ARRAY_TEX_UV]=uv
 arr[Mesh.ARRAY_INDEX]=idx
 var obj=ArrayMesh.new()
 obj.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
 return obj

func _ready():
 player=get_parent()
 player.frame_changed.connect(_sync_recovery)
 mask=material(preload("res://assets/custom/player_attacks/mask.gdshader"))
 scale=Vector2.ONE*4.672
 process_priority=500
 hide()
 var rng=RandomNumberGenerator.new()
 rng.seed=319
 for i in 400:
  sparks.append(Vector4(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
 var gradient=Gradient.new()
 gradient.offsets=PackedFloat32Array([0,.12,.32,.6,1])
 gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.78),Color(1,1,1,.38),Color(1,1,1,.12),Color(1,1,1,0)])
 var gr=GradientTexture2D.new()
 gr.gradient=gradient
 gr.width=256
 gr.height=256
 gr.fill=GradientTexture2D.FILL_RADIAL
 gr.fill_from=Vector2(.5,.5)
 gr.fill_to=Vector2(1,.5)
 glow=gr

 add_child(arm)
 add_child(aura)
 var poly=PackedVector2Array([Vector2(139,209),Vector2(147,196),Vector2(163,199),Vector2(182,204),Vector2(196,241),Vector2(214,266),Vector2(210,287),Vector2(193,279),Vector2(165,254),Vector2(141,228)])
 arm.polygon=poly
 var uv=PackedVector2Array()
 for p in poly: uv.append(p*4.672)
 arm.uv=uv
 var fire=preload("res://assets/custom/player_attacks/flame.gdshader")
 for i in 3:
  var o=MeshInstance2D.new()
  o.material=material(fire)
  o.material.set_shader_parameter("kind",i)
  add_child(o)
  jets.append(o)
 add_child(edge)
 add_child(effects)
 aura.draw.connect(light)
 edge.draw.connect(sword)
 effects.draw.connect(burst)

func start_cast():
 show()
 player.material=mask
 active=true
 received=false
 age=0.
 t=0.
 dt=-1.
 prev=-1
func S(a,b,p):return smoothstep(a,b,p)
# Focus can change to recovery after this effect's normal tick. Update the
# mask and blade with the sprite so they never cut into the new pose.
func _sync_recovery():
 if active and prev==3 and player.frame==4:
  _advance(0.)

func _process(delta):
 if not active:return
 _advance(delta)

func _advance(delta):
 delta*=rate
 pose=player.frame
 if pose!=prev:
  age=0.
  prev=pose
  if pose==3:dt=0.
 else:
  age+=delta
 if dt>=0.:dt+=delta
 t+=delta
 root=player.offset/4.672
 var progress=player.frame_progress
 if pose==3:progress=S(0.,.122,age)
 if pose==4:progress=S(0.,.155,age)
 mask.set_shader_parameter("pose",pose)
 form=[S(.0,1.52,progress),S(.0,1.52,1.+progress),1.,1.,1.-S(.17,.95,progress)][pose]
 power=(.26+.74*form)*(1.-.49*S(0.,.26,dt))
 mask.set_shader_parameter("fire",power)
 var pivot=Vector2(155,212)
 var turn=-1.60*(1.-S(-.06,.96,progress)) if pose==2 else 0.
 arm.visible=pose==2
 if arm.visible:
  arm.texture=player.sprite_frames.get_frame_texture(player.animation,2)
  arm.rotation=turn
  arm.position=root+pivot-pivot.rotated(turn)
 hand=root+HANDS[pose]
 if pose==2:hand=root+pivot+(HANDS[2]-pivot).rotated(turn)
 var angles=[lerpf(-1.22,-1.053,progress),lerpf(-1.053,-1.16,progress),lerpf(-1.06,.556,progress),lerpf(.499,.43,progress),lerpf(-2.586,-2.61,progress)]
 sw=angles[pose]
 var reach=[226.,221.,205.,188.,218.][pose]
 tip=hand+Vector2.from_angle(sw)*reach*(.104+.896*form)
 sweep=progress if pose==2 else (1. if pose==3 else 0.)
 energy=S(.00,.54,sweep)*(1.-S(.043,.235,dt))
 hit=Vector2(213,-86)
 var axis=tip-hand
 var norm=axis.normalized().orthogonal()
 if norm.y>0:norm=-norm
 var lift=clampf(dt,0.,.3)*210.
 for i in 3:
  var jet=jets[i]
  var strength=[energy,form*.94,S(-.001,.042,dt)*(1.-S(.054,.265,dt)) if pose==3 else 0.][i]
  jet.visible=strength>.008
  if not jet.visible:continue
  jet.material.set_shader_parameter("clock",t*1.52)
  jet.material.set_shader_parameter("strength",strength)
  if i==0:
   jet.mesh=mesh_grid(50,2,func(u,v):
    var m=lerpf(.02+.30*S(.025,.20,dt),maxf(.021,sweep),u)
    var center=path(m)
    var out=Vector2.from_angle(lerpf(-1.33,.34,m))
    return center+out*(v-.696)*(205.+46.*sin(m*PI))+Vector2(20.,-lift)*(1.-u))
  elif i==1:
   jet.mesh=mesh_grid(16,2,func(u,v):return hand+axis*(.06+u*1.02)+norm*(v-.31)*(60.+67.*power)*sqrt(form))
  else:
   jet.mesh=mesh_grid(20,2,func(u,v):return Vector2(157.+u*226.+v*29.,2.-v*176.))
 for o in [aura,edge,effects]:o.queue_redraw()
func path(m):
 var a=Vector2(46,-410)
 var b=Vector2(262,-365)
 var c=Vector2(308,-168)
 var d=Vector2(221,-25)
 var end=tip if pose==2 else d
 var adjust=end-a.bezier_interpolate(b,c,d,maxf(sweep,.01))
 return a.bezier_interpolate(b,c,d,m)+adjust*pow(clampf(m/maxf(sweep,.01),0.,1.),2)
func blob(o,center,size,color):
 o.draw_texture_rect(glow,Rect2(center-size,size*2),false,color)

func light():
 if pose==4:
  aura.draw_polyline(PackedVector2Array([root+Vector2(150,289),root+Vector2(164,261),root+Vector2(187,246)]),Color("8a1b30"),11.,true)
 if form<.99:
  var a=.4+.6*sin(PI*form)
  blob(aura,hand,Vector2.ONE*65.,Color(1.,.32,.014,.61*a))
 for j in range(3,10):
  blob(aura,hand.lerp(tip,j*.1),Vector2.ONE*(39.+45.*power),Color(1.,.21,.015,.121*form))
 if energy>0.:
  for i in 13:blob(aura,path(sweep*i/12.),Vector2(96,97),Color(1.,.25,.012,.14*energy))
func shape(o,pts,col):
 o.draw_colored_polygon(PackedVector2Array(pts),col)
func sword():
 if form<.014:return
 edge.draw_set_transform(hand,sw,Vector2(hand.distance_to(tip)/225.,.38+.62*sqrt(form)))
 edge.draw_line(Vector2(-3,0),Vector2(29,0),Color("632512"),8.,true)
 edge.draw_line(Vector2(1,-2),Vector2(29,-2),Color("ffc541"),2.,true)
 var blade=PackedVector2Array([Vector2(16,-4),Vector2(35,-9),Vector2(74,-8),Vector2(83,-11),Vector2(99,-7),Vector2(159,-10),Vector2(184,-15),Vector2(225,0),Vector2(184,15),Vector2(159,10),Vector2(99,7),Vector2(83,11),Vector2(74,8),Vector2(35,9),Vector2(16,4)])
 shape(edge,blade,Color("d7470f"))
 edge.draw_polyline(blade,Color("ffb32a"),2.,true)
 for signum in [-1,1]:
  var side=PackedVector2Array([Vector2(32,0),Vector2(76,6*signum),Vector2(87,8*signum),Vector2(107,4*signum),Vector2(179,12*signum),Vector2(225,0)])
  shape(edge,side,Color("fff495") if signum<0 else Color("ff9226"))
  var guard=PackedVector2Array([Vector2(15,0),Vector2(19,15*signum),Vector2(33,28*signum),Vector2(45,28*signum),Vector2(33,21*signum),Vector2(29,12*signum),Vector2(40,0)])
  shape(edge,guard,Color("9d2b10"))
  edge.draw_polyline(guard,Color("ffb23b"),2.,true)
  edge.draw_line(Vector2(24,7*signum),Vector2(34,21*signum),Color("fff08a"),1.7,true)
 shape(edge,[Vector2(37,0),Vector2(182,-5),Vector2(225,0),Vector2(178,4)],Color("fffed1"))
 edge.draw_circle(Vector2(27,0),7,Color("ff761c"))
 edge.draw_circle(Vector2(27,0),4,Color("fffbc4"))
 edge.draw_set_transform(Vector2.ZERO)

 if energy>.01:
  for k in 2:
   var pts=PackedVector2Array()
   for i in 40:
    var r=lerpf(sweep*(.091+.17*k+.31*S(.04,.2,dt)),sweep,i/39.)
    pts.append(path(r)+Vector2.from_angle(-1.33+1.67*r)*(3.-k*12.))
   edge.draw_polyline(pts,Color(1.,.88,.5,energy*.86),(3.9-1.6*k)*energy+.2,true)
func spark(p,dir,len,w,col):
 if w<.17 or len<.31:return
 var n=dir.orthogonal()*w
 shape(effects,[p+dir*len,p+n,p-dir*len*.43,p-n],col)

func burst():
 var o=effects
 if form<.99:
  var point=tip
  var s=.36+.64*sin(PI*form)
  blob(o,point,Vector2.ONE*79.,Color(1.,.38,.014,.83*s))
  blob(o,point,Vector2(51,11),Color(1.,.96,.54,.91*s))
  blob(o,point,Vector2(13,40),Color(1.,.8,.21,.9*s))
  for j in 35:
   var a=sparks[j]
   var dir=Vector2.from_angle(a.x*TAU)
   var k=fposmod(a.w+t*5.,1.)
   if pose==0:k=1.-k
   spark(point+dir*(5.+66.*k*k),dir,7.*(1.-k),1.6*(1.-k),Color(1.,.73,.14,s))
 for j in 47:
  var a=sparks[j]
  var k=fposmod(a.y+t*2.7,1.)
  var p=hand.lerp(tip,.15+.87*a.z)+Vector2((a.w-.5)*47.,-106.*k)*k
  var amp=sin(k*PI)*form
  spark(p,Vector2(.23,-1.).rotated(a.w-.5),amp*4.5,amp*1.25,Color(1.,.55+.45*a.w,.075,amp))
 if pose==3 or pose==2:
  for j in range(50,180):
   var a=sparks[j]
   if a.y>sweep:continue
   var age2=(sweep-a.y)*.112+maxf(0.,dt)
   if age2>.27:continue
   var d=Vector2.from_angle(lerpf(-1.3,.51,a.y)+a.x*.96-.43)
   var q=path(a.y)+d*age2*(80.+440.*a.z)-Vector2(0,age2*98.)
   var k=sin(PI*age2/.27)
   spark(q,d,k*(4.+12.*a.w),k*1.94,Color(1.,.25+a.z*.72,.034,k))
 if dt>=0 and pose==3:
  var c=hit
  blob(o,c,Vector2(133,103),Color(1.,.36,.015,.67*exp(-dt*12.)))
  for j in range(181,370):
   var a=sparks[j]
   var u=dt-.025*a.z
   var life=.086+a.w*.245
   if u<=.0 or u>life:continue
   var v=Vector2.from_angle(TAU*a.x)*(180.+706.*a.y)+Vector2(172,-121)
   var pos=c+v*u+Vector2(0,550*u*u)
   if pos.y>0.:pos.y*=-.23
   var k=1.-u/life
   spark(pos,v.normalized(),k*(4.+16.*a.z),k*(1.+a.y*2.),Color(1.,.38+.56*k,.08+.48*k,k))
