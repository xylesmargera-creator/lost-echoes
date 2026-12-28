extends Node2D
# Tide Slash. Traces in quarter-size source texture coordinates.
const SEA=Color("1555bd")
const POOL=Color("098be3")
const CYAN=Color("2fdbfb")
const IVORY=Color("adf9ff")
const CORE=Color("f7ffff")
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
var pose=0
var prev=-1
var timer=0.
var age=0.
var hit=-1.
var goal=Vector2.ZERO
var cluster=[]
var idle=false
var anchor=Vector2.ZERO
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

var slices=[]
var front=Node2D.new()
func _ready():
 holder=get_parent()
 process_priority=800
 z_index=4
 texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 var sh=preload("res://assets/custom/player_attacks/suppress.gdshader")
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
 var fluid=preload("res://assets/custom/player_attacks/liquid.gdshader")
 for i in 14:
  var strip=MeshInstance2D.new()
  strip.material=ShaderMaterial.new()
  strip.material.shader=fluid
  strip.material.set_shader_parameter("phase",i*6.477)
  strip.material.set_shader_parameter("kind",1 if i>3 else 0)
  add_child(strip)
  slices.append(strip)
 add_child(front)
 front.draw.connect(surface)
func start_cast():
 received=false
 active=true
 if primary:holder.material=matte
 timer=0.
 age=0.
 hit=-1.
 prev=-1
 idle=false
 contact=null
 show()
func S(a,b,p):return smoothstep(a,b,p)
func _process(delta):
 delta*=rate
 if active and (not is_instance_valid(foe) or not foe.is_inside_tree()):
  get_parent().get_node("PlayerAttackEffects").finish(false)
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
  matte.set_shader_parameter("charge",S(.05,.25,timer)*(1.-S(.005,.15,hit)))
 scale=Vector2.ONE/absf(holder.scale.x)
 if is_instance_valid(contact):
  if hit<0.:
   hit=0.
  anchor=foe.get_parent().to_local(contact.global_position)
  # Use a surface point for a close strike while the native hit stays registered on the body.
  var broad=S(225.,540.,foe.size.x)
  anchor.x=foe.position.x+foe.size.x*lerpf(.29,.12,broad)
  anchor.y-=foe.size.y*.064*broad
  goal=to_local(foe.get_parent().to_global(anchor))
 elif hit>=0.:
  goal=to_local(foe.get_parent().to_global(anchor))
 if hit>=0.:hit+=delta
 if idle:
  active=false
  hide()
 if active:flow()
 front.queue_redraw()
 queue_redraw()

func halo(p,w,h,c):
 draw_texture_rect(glow,Rect2(p-Vector2(w,h),Vector2(w,h)*2.),false,c)
func poly(p,c):
 var pts=PackedVector2Array(p)
 if c.a>.015 and Geometry2D.triangulate_polygon(pts).size()>0:front.draw_colored_polygon(pts,c)
func tint(c,a):return Color(c,clampf(a,0.,1.))
func gleam(p,r,theta,a):
 if a<.03 or r<1.:return
 var d=Vector2.from_angle(theta)*r
 var n=d.orthogonal()
 poly([p+d,p+n*.11,p-d,p-n*.11],tint(CORE,a))
 poly([p+n*.69,p+d*.08,p-n*.69,p-d*.08],tint(IVORY,a))

func drop(p,d,r,a):
 if a<.028 or r<.42:return
 if r<1.6:
  front.draw_circle(p,r,tint(IVORY,a),true,-1.,true)
  return
 var m=d.normalized()*r
 var n=m.orthogonal()
 poly([p-m*2.15,p-m*.58+n*.79,p+n,p+m*.7+n*.74,p+m,p+m*.71-n*.68,p-n,p-m*.62-n*.74],tint(POOL,a))
 front.draw_circle(p+m*.12,r*.83,tint(CYAN,a),true,-1.,true)
 front.draw_circle(p+m*.25+Vector2(-.26,-.32)*r,r*.41,tint(CORE,a),true,-1.,true)
# Thin, moving filaments inside the baked water shapes. They carry very little mass.
func path_point(a,b,c,d,u):
 return a.bezier_interpolate(b,c,d,clampf(u,0.,1.))
func filament(a,b,c,d,w,color,phase=0.):
 if color.a<.02 or w<.04:return
 var u=[]
 var v=[]
 for j in 23:
  var k=j/22.
  var p=path_point(a,b,c,d,k)
  var n=(path_point(a,b,c,d,k+.012)-path_point(a,b,c,d,k-.012)).normalized().orthogonal()
  var h=pow(maxf(0.,sin(k*PI)),.72)
  var bend=sin(k*11.+phase-timer*48.)+.37*sin(k*23.-timer*65.)
  p+=n*(bend*w*.11*h)
  var r=n*w*.5*h*(1.+.21*bend)
  u.append(p+r)
  v.push_front(p-r)
 poly(u+v,color)
func sprite_point(x,y):
 return (holder.offset+Vector2(x,y)*4.)*holder.scale.y

func ribbon(idx,a,b,c,d,w,power,u0=0.,u1=1.):
 if power<.018 or u1-u0<.04:return
 var strip=slices[idx]
 strip.visible=true
 strip.material.set_shader_parameter("clock",timer*1.35)
 strip.material.set_shader_parameter("strength",power)
 strip.mesh=mesh_grid(44,3,func(u,v):
  var m=lerpf(u0,u1,u)
  var p=path_point(a,b,c,d,m)
  var diff=path_point(a,b,c,d,m+.01)-path_point(a,b,c,d,m-.01)
  var n=diff.normalized().orthogonal()
  var edge=sin(m*PI)
  return p+n*((v-.5)*w*(.44+.56*edge)+sin(m*11.-timer*44.)*edge*w*.033))
func path():
 # A single diagonal stroke, tracking the painted gesture and travelling through the follow-through.
 var reach=S(.181,.273,timer)
 var lift=S(.108,.203,timer)
 var finish=S(.0,.175,hit)
 var pulse=sin(finish*PI)
 var a=Vector2(-94.,-184.+lift*68.)
 var b=Vector2(12.,-138.+lift*45.)
 var c=Vector2(178.+reach*99.,-171.+reach*46.)
 var d=Vector2(110.+reach*12.,-231.-lift*32.)
 if pose==1:
  d=sprite_point(386,147)
  b.y=-134.
  a.y=-171.
  c=Vector2(173.,-193.)
 if pose==2:
  d=sprite_point(389,131)+Vector2(21.*reach,-17.*reach)
  c=Vector2(176.+reach*55.,-147.)
 if pose>=3:
  d=Vector2(135.-98.*finish,-271.+6.*finish)
  c=Vector2(292.-114.*finish,-164.-86.*finish)
  b+=Vector2(32.,-16.)
 var w=(42.+lift*42.+reach*35.)*(1.-finish*.66)
 var strength=(.60+.38*S(.14,.26,timer))*(1.-S(.09,.221,hit))
 return [a,b,c,d,w,strength]
func flow():
 for node in slices:node.hide()
 if pose==0:
  var p=sprite_point(95,180)
  var g=S(.003,.084,timer)
  for i in 3:
   var a=Vector2.from_angle(29.*timer+i*TAU/3.)*(24.+i*8.)*(.44+.62*g)
   var b=a.orthogonal()
   ribbon(i,p-a*.79,p-a*.8-b*1.77,p+a*1.85-b*1.21,p+a*.49+b*.76,27.+i*6.,g)
 elif pose<=3:
  var nodes=path()
  var a=nodes[0]
  var b=nodes[1]
  var c=nodes[2]
  var d=nodes[3]
  var w=nodes[4]
  var gain=nodes[5]
  var eat=S(.012,.205,hit)
  var start=.64*eat
  var drift=sin(timer*33.)
  ribbon(0,a,b,c,d,w,gain,start,1.)
  ribbon(1,a+Vector2(-12,10),b+Vector2(32.,25.),c+Vector2(27.,-5.),d+Vector2(-9.,-21.),w*.36,gain*.94,start*.82,minf(1.,.55+S(.095,.201,timer)*.48))
  ribbon(2,a+Vector2(7,-3),b+Vector2(-12,-32),c-Vector2(34.,-12.*drift),d+Vector2(-15.,12.),w*.27,gain,.11+start,.98)
  var slash=S(.183,.266,timer)*(1.-S(.022,.137,hit))
  # Detached comb of white water carries only the outer edge into the enemy.
  var edge=clampf(to_local(foe.get_parent().to_global(foe.position)).x+35.,158.,210.)
  var x=lerpf(157.,edge,slash)
  var cut=S(.195,.307,timer)
  ribbon(3,Vector2(x-59.,-264.),Vector2(x+47.,-219.),Vector2(x+14.,-103.),Vector2(26.,-79.),85.,slash,.58*S(.014,.13,hit),.13+.87*cut)
  if pose==2 or pose==3:
   var trim=.91 if pose==2 else 1.-S(.089,.244,hit)
   ribbon(4,Vector2(-72,-107),Vector2(9,-122),Vector2(93,-149),Vector2(116,-213.),24.,trim)
  if pose==2:
   var grip=sprite_point(379,144)
   ribbon(13,grip-Vector2(7.,-8.),grip+Vector2(8.,-13.),d+Vector2(11.,2.),d+Vector2(22.,43.),20.,.89)
  if pose==1:
   ribbon(4,Vector2(-92,-178),Vector2(-18,-144),Vector2(102,-165),d,28.,1.)
 elif pose==4:
  var g=1.-S(.0,.175,age)
  ribbon(0,Vector2(5,-102),Vector2(99.,-108.),Vector2(156.,-170.),Vector2(92.,-219.),21.,g)
  ribbon(1,Vector2(-81,-217),Vector2(-158,-159),Vector2(-108.,-96.),Vector2(3.,-97.),17.,g*.74)
 if hit>=0. and hit<.197:
  for i in 8:
   var s=cluster[109+i]
   var t=clampf(hit/(.118+.071*s.w),0.,1.)
   var v=Vector2.from_angle(PI*(.9+i*.182+.085*s.x))
   var r=(52.+s.z*68.)*(.18+.82*(1.-pow(1.-t,2.)))
   var end=goal+v*r+Vector2(0,52.*t*t)
   var start=goal.lerp(end,t*t)
   var arc=Vector2(v.x*8.,-39.)*sin(t*PI)
   ribbon(i+5,start,start.lerp(end,.48)-arc*.2,end+arc,end,22.+24.*s.y,(1.-S(.44,1.,t))*.93)
func _draw():
 if not active:return
 if pose==0:halo(sprite_point(95,179),69,69,tint(CYAN,.48*S(.0,.075,timer)))
 elif pose<4:
  var flowpath=path()
  for i in 9:
   var p=path_point(flowpath[0],flowpath[1],flowpath[2],flowpath[3],i*.105+.12)
   halo(p,60.,53.,tint(CYAN,flowpath[5]*.17))
 if hit>=0. and hit<.251:
  var flash=1.-S(.01,.115,hit)
  halo(goal,122.,115.,tint(CYAN,.58*flash))
  halo(goal,68.,61.,tint(CORE,.85*flash))
func flecks():
 # Close-range spray carries the momentum across the gap to the near side.
 var age2=timer-.205
 if age2<=0. or age2>.195:return
 var origin=sprite_point(382,164) if pose==2 else sprite_point(388,179)
 var face=to_local(foe.get_parent().to_global(foe.position+Vector2(foe.size.x*.13,foe.size.y*.32)))
 var span=clampf(face.x-origin.x+16.,46.,127.)
 for i in 36:
  var s=cluster[i+29]
  var t=clampf((age2-s.w*.051)/(.066+.071*s.z),0.,1.)
  if t<=0. or t>=1.:continue
  var lift=Vector2(span*(.58+.57*s.y),(s.z-.44)*83.)
  var p=origin+Vector2((s.w-.5)*15.,(s.x-.48)*63.)+lift*t+Vector2(0,39.*t*t)
  var a=sin(t*PI)
  var d=(lift+Vector2(0,78.*t)).normalized()
  if i%4==0:
   filament(p-d*27.,p-d*19.+Vector2(0,-2),p-d*7.,p,2.4,tint(IVORY,a*.8))
  drop(p,d,1.+s.x*s.x*3.,a)
func splash():
 var t=hit
 var p=goal
 var flare=1.-S(.005,.102,t)
 var strength=1.-S(.081,.277,t)
 gleam(p,64.*flare,-.72,.91*flare)
 for j in 9:
  var s=cluster[120+j]
  var dir=Vector2.from_angle(PI*(1.025+j*.133+.05*s.x))
  var k=clampf(t/(.097+s.w*.086),0.,1.)
  if k>=1.:continue
  var reach=dir*(45.+s.z*58.)
  var tip2=p+reach*(1.-pow(1.-k,2.))+Vector2(0,33.*k*k)
  var back=p.lerp(tip2,k*k)
  var mid=back.lerp(tip2,.58)+Vector2(0,-20.*sin(k*PI))
  var taper=sin(k*PI)
  filament(back,mid,mid,tip2,11.*taper,tint(POOL,taper*.75))
  filament(back,mid,mid,tip2,7.*taper,tint(CYAN,taper))
  filament(back,mid-Vector2(0,3.),mid-Vector2(0,3.),tip2,3.*taper,tint(CORE,taper))
  drop(tip2,dir,s.y*2.+1.8,taper)
 for i in 83:
  var s=cluster[i]
  var k=clampf(t/(.135+s.z*.18),0.,1.)
  var d=Vector2.from_angle(TAU*s.x)
  var vel=d*(29.+s.w*87.)+Vector2(16.,-27.)
  var pos=p+vel*k*(1.7-.7*k)+Vector2(0,1470.*t*t)
  var alpha=strength*(1.-S(.58,1.,k))*(1.-S(-18.,-3.,pos.y))
  drop(pos,vel+Vector2(0,650.*t),.55+s.y*s.y*4.1,alpha)
  if i%11==0:gleam(pos,9.*s.w,-.5,alpha)

func surface():
 if not active:return
 if pose==0:
  var p=sprite_point(94,177)
  for j in 31:
   var s=cluster[j]
   var a=Vector2.from_angle(s.x*TAU+timer*26.)
   drop(p+a*(16.+s.y*35.),a.orthogonal(),.67+s.z*2.35,S(0.,.04,timer))
  gleam(p+Vector2(22,-18),10.,-.38,S(.0,.075,timer))
 if pose>=1 and pose<=3:
  var line=path()
  var a=line[0]
  var b=line[1]
  var c=line[2]
  var d=line[3]
  var w=line[4]
  var power=line[5]
  for i in 77:
   var s=cluster[i]
   var t=fposmod(timer*(2.5+s.x*1.7)+s.y,1.)
   var pos=path_point(a,b,c,d,t)
   var m=(path_point(a,b,c,d,t+.01)-pos).normalized()
   var n=m.orthogonal()
   var offset=(s.z-.5)*w*1.09
   var opacity=power*sin(t*PI)
   var q=pos+n*offset
   drop(q,m,.69+pow(s.w,2.)*3.1,opacity)
   if i%9==0:gleam(q,11.*s.w,-.38,opacity)
   if i%5==1:
    var k=path_point(a,b,c,d,t-.17)
    filament(k+n*offset*.8,k.lerp(q,.41)+n*7.,q-m*11.,q,2.1,tint(IVORY,.83*opacity))
 if pose==2 or pose==3:
  flecks()
  var cut=S(.195,.307,timer)
  var x=lerpf(157.,clampf(to_local(foe.get_parent().to_global(foe.position)).x+35.,158.,210.),S(.183,.266,timer)*(1.-S(.022,.137,hit)))
  var a=Vector2(x-59.,-269.)
  var b=Vector2(x+47.,-219.)
  var c=Vector2(x+14.,-103.)
  var d=Vector2(26.,-79.)
  var pos=path_point(a,b,c,d,cut)
  var amt=sin(cut*PI)*S(.19,.254,timer)
  gleam(pos,28.*amt,.82,amt*.89)
  for j in 35:
   var s=cluster[98+j]
   var u=clampf(cut-s.x*.40,0.,1.)
   var q=path_point(a,b,c,d,u*.87+.13)
   drop(q+Vector2(s.y-.39,s.z-.5)*41.,Vector2(.58,1.),s.w*3.6+.7,amt)
 if hit>=0. and hit<.28:splash()
