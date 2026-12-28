extends Node2D
# The map supplies the clock. Positions are local to the Nexus at the 2.1x
# focus zoom. The returned offsets drive its real camera and nebula together.
const NEXUS = preload("res://assets/custom/map_echoes/origin_nexus.png")
const TEAR = preload("res://assets/custom/map_echoes/nexus_grab_cinematic/frame_10.png")
const SPARK = preload("res://assets/custom/vfx/abyssal_map_nova/textures/spark.png")
const FOG = preload("res://assets/custom/vfx/abyssal_map_nova/textures/soft_light.png")
const GRIP = 3.26

var arrival:Sprite2D
var arrival_mat:=ShaderMaterial.new()
var rear
var front
var arrival_shell:=ShaderMaterial.new()
var rift:Sprite2D
var iris:Sprite2D
var nexus:Sprite2D
var rift_mat:=ShaderMaterial.new()
var globe:MeshInstance3D
var sphere:=ShaderMaterial.new()
var rope:Array[MeshInstance3D]=[]
var cast:SubViewport
var group:Node3D
var dust
var fore

func sprite(tex:Texture2D,width:float)->Sprite2D:
    var s:=Sprite2D.new()
    s.texture=tex
    s.scale=Vector2.ONE*width/tex.get_width()
    add_child(s)
    return s

func particles(script:GDScript,layer:int):
    var m=script.new()
    m.layer=layer
    m.dot=SPARK
    m.glow=FOG
    add_child(m)
    return m

func make_grasp():
    globe=MeshInstance3D.new()
    cast=SubViewport.new()
    group=Node3D.new()
    cast.size=Vector2i(1050,1050)
    cast.transparent_bg=true
    cast.own_world_3d=true
    cast.msaa_3d=Viewport.MSAA_2X
    cast.render_target_update_mode=SubViewport.UPDATE_ALWAYS
    add_child(cast)
    var camera:=Camera3D.new()
    camera.projection=Camera3D.PROJECTION_ORTHOGONAL
    camera.size=840.
    camera.position=Vector3(0,0,1200)
    camera.far=2400.
    cast.add_child(camera)
    camera.current=true
    cast.add_child(group)
    var shell:=SphereMesh.new()
    shell.radius=157.
    shell.height=314.
    shell.radial_segments=160
    shell.rings=96
    globe.mesh=shell
    sphere.shader=preload("res://assets/custom/vfx/nexus_rebirth/sphere.gdshader")
    sphere.set_shader_parameter("nexus",NEXUS)
    globe.material_override=sphere
    group.add_child(globe)
    for k in 4:
        var skin:=PlaneMesh.new()
        skin.subdivide_width=314 if k==0 else 158
        skin.subdivide_depth=98 if k==0 else 16
        var mat:=ShaderMaterial.new()
        mat.shader=preload("res://assets/custom/vfx/nexus_rebirth/coil.gdshader")
        mat.set_shader_parameter("thread",float(k))
        var tube:=MeshInstance3D.new()
        tube.mesh=skin
        tube.material_override=mat
        tube.custom_aabb=AABB(Vector3(-425,-425,-425),Vector3(850,850,850))
        tube.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        group.add_child(tube)
        rope.append(tube)
    iris=Sprite2D.new()
    iris.texture=cast.get_texture()
    iris.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
    iris.scale=Vector2.ONE*.8
    add_child(iris)


func _ready():
    texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
    dust=particles(preload("res://assets/custom/vfx/nexus_rebirth/fall.gd"),0)
    rift=sprite(TEAR,756.)
    rift_mat.shader=preload("res://assets/custom/vfx/nexus_rebirth/rift.gdshader")
    rift.material=rift_mat
    arrival=sprite(TEAR,1830.)
    arrival_mat.shader=preload("res://assets/custom/vfx/nexus_rebirth/arrival.gdshader")
    arrival.material=arrival_mat
    arrival.rotation=.36
    arrival_shell.shader=preload("res://assets/custom/vfx/nexus_rebirth/return.gdshader")
    arrival_shell.set_shader_parameter("nexus",NEXUS)
    rear=particles(preload("res://assets/custom/vfx/nexus_rebirth/light.gd"),0)
    nexus=sprite(NEXUS,326.)
    make_grasp()
    fore=particles(preload("res://assets/custom/vfx/nexus_rebirth/fall.gd"),1)
    front=particles(preload("res://assets/custom/vfx/nexus_rebirth/light.gd"),1)

func bell(x:float)->float:return exp(-x*x)
func linear(a:float,b:float,x:float)->float:return clampf((x-a)/(b-a),0.,1.)

func swallow(seconds:float)->Vector3:
    var t:=seconds-.4
    var bang:=bell((seconds-GRIP)*13.)
    var rush:=smoothstep(2.94,3.48,t)*(1.-smoothstep(4.10,4.42,t))
    var reclose:=smoothstep(4.28,5.33,t)
    var pull:=smoothstep(3.045,4.33,t)
    var fall:=1.-pow(1.-pull,1.28)
    var snap:=bell((t-4.211)*17.)
    var surge:=bell((t-.97)*8.)
    var draw_in:=smoothstep(1.11,2.94,t)
    var seam:=smoothstep(.52,1.64,t)
    var force:=smoothstep(2.40,2.94,t)
    var drag:=bell((t-3.23)*6.8)

    var count_in:=maxf(0.,seconds-GRIP)
    var skid:=Vector2(sin(count_in*70.),.7*sin(count_in*91.))*exp(-count_in*12.)*10.
    var push:=.21*draw_in+.041*bang-.106*fall-.11*reclose

    arrival.hide()
    rear.hide()
    front.hide()
    nexus.hide()
    dust.show()
    fore.show()
    rift.visible=t>.52
    if rift.visible:
        rift.scale=Vector2(1.-reclose*.56,1.-reclose*.78)*756./rift.texture.get_width()
        rift_mat.set_shader_parameter("time",t)
        rift_mat.set_shader_parameter("spread",pow(seam,.62)*(1.-smoothstep(4.88,5.37,t)))
        rift_mat.set_shader_parameter("strike",bang+.33*surge)
        rift_mat.set_shader_parameter("spin",.27*t+1.43*pow(smoothstep(2.6,4.94,t),1.3))
        rift_mat.set_shader_parameter("rush",rush)
        rift_mat.set_shader_parameter("drain",smoothstep(2.3,3.32,t)*(1.-.72*reclose))
        rift_mat.set_shader_parameter("flash",snap*.93+bell((t-5.06)*20.)*.60)

    iris.visible=t<4.33
    cast.render_target_update_mode=SubViewport.UPDATE_ALWAYS if iris.visible else SubViewport.UPDATE_DISABLED
    iris.position=Vector2.ZERO
    iris.modulate=Color.WHITE
    globe.material_override=sphere
    var travel:=smoothstep(3.035,4.19,t)
    var twist:=PI*2.*travel-.19
    var distance:=sin(PI*travel)*(113.-51.*travel)
    var orbit:=Vector2(cos(twist)*distance,-sin(twist)*distance*.62)
    var motion:=Vector2(-12.*bell((t-2.66)*7.)+23.*bang-13.*drag,16.*bang-37.*drag)+orbit
    var factor:=(1.-fall)*(1.+.045*bang+.094*drag)
    # Kick out of the rift, traverse the front, then curl behind and cinch.
    var phase:=linear(1.38,3.01,t)
    var lead:=-.98+5.88*(phase-.074*sin(TAU*phase)+.535*(1.-phase)*smoothstep(.80,1.,phase))
    if iris.visible:
        group.position=Vector3(motion.x,-motion.y,0)
        group.scale=Vector3.ONE*maxf(.0004,factor)
        group.rotation=Vector3(.19*force-.53*fall,-.25*force+.56*fall,.13*force-.087*bang+.10*drag+1.78*fall)
        sphere.set_shader_parameter("t",t)
        sphere.set_shader_parameter("glow",.59*bang+.34*surge+.19*drag)
        sphere.set_shader_parameter("force",draw_in)
        sphere.set_shader_parameter("catch_angle",PI-.78*lead)
        for tube in rope:
            tube.visible=t>1.38
            var mat:=tube.material_override
            mat.set_shader_parameter("t",t)
            mat.set_shader_parameter("lead",lead)
            mat.set_shader_parameter("clamp_force",force)
            mat.set_shader_parameter("sting",bang)
            mat.set_shader_parameter("eye_wake",smoothstep(1.66,2.91,t))
            mat.set_shader_parameter("fall",fall)
    for m in [dust,fore]:
        m.update_fx(t,bang,rush,snap,motion,factor,force)

    return Vector3(skid.x,skid.y,push)

func rebirth(seconds:float)->Vector3:
    var u:=seconds-7.22
    var ejection:=bell((u-2.051)*12.6)
    var return_camera:=smoothstep(.06,1.96,u)*(1.-smoothstep(2.42,4.35,u))
    var settle:=bell((u-3.59)*8.55)

    var zoom:=.241*return_camera+.038*ejection+.014*settle
    var dt:=maxf(0.,u-2.037)
    var offset:=Vector2(-45.,48.)*bell((u-2.58)*2.12)
    offset+=Vector2(sin(53.*dt),sin(70.*dt))*exp(-dt*11.)*10.
    dust.hide()
    fore.hide()
    rift.hide()
    rear.show()
    front.show()
    arrival.visible=u>.22 and u<3.83
    var span:=smoothstep(.28,.92,u)*(1.-smoothstep(2.87,3.62,u))*1.12
    var opened:=smoothstep(.53,1.27,u)*(1.-smoothstep(2.58,3.54,u))
    var rush_out:=smoothstep(1.70,2.38,u)
    var rupture:=bell((u-.936)*11.3)
    var flow:=smoothstep(.25,.36,u)*(1.-smoothstep(3.47,3.66,u))
    arrival_mat.set_shader_parameter("time",u)
    arrival_mat.set_shader_parameter("span",span)
    arrival_mat.set_shader_parameter("opening",opened)
    arrival_mat.set_shader_parameter("release",rush_out)
    arrival_mat.set_shader_parameter("recoil",ejection+.55*settle)
    arrival_mat.set_shader_parameter("fire",rupture+.42*ejection)
    arrival_mat.set_shader_parameter("wake",flow)
    # Come up the tunnel on a curved, accelerating path. The overshoot
    # and pitch settle once the shield is completely through.
    var appear:=smoothstep(1.06,1.96,u)
    var spring:=smoothstep(1.79,2.52,u)
    var rest:=smoothstep(2.53,3.89,u)
    var z:=.345*appear+1.175*spring-.52*rest-.053*bell((u-3.58)*6.7)
    var at:=Vector2(-15.,2.)*(1.-smoothstep(1.13,2.12,u))+Vector2(62.,-92.)*bell((u-2.52)*2.64)+Vector2(-7.,9.)*bell((u-3.62)*6.1)
    var restore:=smoothstep(3.50,4.26,u)
    for tube in rope:tube.visible=false
    iris.visible=z>.001 and restore<1.
    cast.render_target_update_mode=SubViewport.UPDATE_ALWAYS if u>.95 and restore<1. else SubViewport.UPDATE_DISABLED
    iris.position=at
    iris.modulate.a=1.-restore
    globe.material_override=arrival_shell
    var k:=1.-smoothstep(1.13,2.82,u)
    group.position=Vector3.ZERO
    group.scale=Vector3.ONE*maxf(.001,z)
    group.rotation=Vector3(-.442*k+.07*bell((u-2.52)*4.),-.535*k,.68*k-.109*bell((u-2.49)*3.))
    arrival_shell.set_shader_parameter("time",u)
    arrival_shell.set_shader_parameter("flare",.74*ejection+.38*rupture+.42*settle)
    arrival_shell.set_shader_parameter("charge",1.-smoothstep(2.48,3.78,u))
    nexus.visible=restore>0.
    nexus.position=at
    nexus.scale=Vector2.ONE*327.6/nexus.texture.get_width()*maxf(.0001,z)
    nexus.rotation=0.
    nexus.modulate=Color(1.,1.,1.,restore)
    for layer in [rear,front]:
        layer.update_fx(u,ejection,opened,settle,at,z,span)

    return Vector3(offset.x,offset.y,zoom)

