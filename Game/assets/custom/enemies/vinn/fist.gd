extends Node2D
# All time is supplied by Vinn's combat clock. The real creature and UI stay put.
const POINTS=[Vector2(959.,447.),Vector2(899.,396.),Vector2(60.,306.)]
const GRIP=[Vector2(262.,211.),Vector2(378.,367.),Vector2(599.,464.)]
const BELT=[Vector2(790.,529.),Vector2(654.,608.),Vector2(747.,581.),
    Vector2(585.,632.),Vector2(682.,650.),Vector2(718.,664.)]
const RISE=3
const BRACE=4
const KNEEL=5
const KNEE_MOUTH=Vector2(402.,305.)
var anchors=[]
var actor
var entering=false
const PULSES=3
const BEAT=16.0
const EXPOSURE=19.0
var echoes=[]
var recipient:Node2D
var home_x=0.
var shift_x=0.
var tracker:Callable
var magnification=1.
var focus_weight=0.
var base_zoom=1.
var level=0
var drawing=false
var poses=[]
var view:BackBufferCopy
var sheet=ColorRect.new()
var tear=preload("res://assets/custom/enemies/vinn/fist_crack.gd").new()
var fx=preload("res://assets/custom/enemies/vinn/fist_energy.gd").new()
var mouth=Node2D.new()
var disk=ColorRect.new()
var current=preload("res://assets/custom/enemies/vinn/well.gd").new()
var feeding=false
var intake=0.
var flash=0.
var travel=0.
var engaged=false
var contact=Vector2.ZERO

func prepare(body,stage):
    actor=body
    view=BackBufferCopy.new()
    view.name="SingularityBridge"
    view.copy_mode=BackBufferCopy.COPY_MODE_VIEWPORT
    view.hide()
    stage.add_child(view)
    view.add_child(sheet)
    sheet.mouse_filter=Control.MOUSE_FILTER_IGNORE
    sheet.material=ShaderMaterial.new()
    sheet.material.shader=preload("res://assets/custom/enemies/vinn/fist_space.gdshader")
    view.add_child(tear)
    mouth.name="DiscardSingularity"
    mouth.hide()
    mouth.add_child(disk)
    disk.size=Vector2(410.,410.)
    disk.position=-disk.size*.5
    disk.mouse_filter=Control.MOUSE_FILTER_IGNORE
    disk.material=ShaderMaterial.new()
    disk.material.shader=preload("res://assets/custom/enemies/vinn/horizon.gdshader")
    mouth.add_child(current)
    mouth.z_index=22
    add_child(fx)
    fx.z_index=1
    visibility_changed.connect(sync_visibility)

func register_pose(path,origin,scale_factor,shift):
    var sprite=MeshInstance2D.new()
    sprite.texture=load(path)
    sprite.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
    var mesh=PlaneMesh.new()
    mesh.orientation=PlaneMesh.FACE_Z
    mesh.size=sprite.texture.get_size()
    mesh.center_offset=Vector3(mesh.size.x*.5,mesh.size.y*.5,0.)
    mesh.subdivide_width=129
    mesh.subdivide_depth=109
    sprite.mesh=mesh
    sprite.material=ShaderMaterial.new()
    sprite.material.shader=preload("res://assets/custom/enemies/vinn/fist_actor.gdshader")
    sprite.material.set_shader_parameter("root",origin)
    sprite.material.set_shader_parameter("spine",BELT[poses.size()])
    if poses.size()<RISE:
        sprite.material.set_shader_parameter("glove",POINTS[poses.size()])
    else:
        sprite.material.set_shader_parameter("recovery",poses.size()-RISE+1)
    anchors.append(origin)
    sprite.position=shift
    sprite.scale=Vector2.ONE*scale_factor
    sprite.hide()
    if poses.is_empty():
        # Each exposure shares the loaded pose, including its mesh and alpha.
        for n in PULSES:
            var exposure=MeshInstance2D.new()
            exposure.mesh=sprite.mesh
            exposure.texture=sprite.texture
            exposure.texture_filter=sprite.texture_filter
            exposure.material=sprite.material.duplicate()
            exposure.hide()
            echoes.append(exposure)
            add_child(exposure)
    poses.append(sprite)
    add_child(sprite)

func sync_visibility():
    if not is_visible_in_tree():
        if is_instance_valid(view):view.hide()
        if is_instance_valid(mouth):mouth.hide()

func _exit_tree():
    finish()
    if is_instance_valid(view):view.queue_free()
    if is_instance_valid(mouth):mouth.queue_free()

func feed(pile,on):
    feeding=on
    if on:
        if not mouth.is_inside_tree():pile.add_child(mouth)
        mouth.position=pile.size*.5
        mouth.show()
        flash=0.

func sink(delta,age):
    if not feeding and intake<=0.:return
    intake=move_toward(intake,1. if feeding else 0.,delta*(6. if feeding else 3.8))
    mouth.visible=intake>0.
    var size=smoothstep(.0,1.,intake)
    flash=maxf(0.,flash-4.9*delta)
    mouth.scale=Vector2.ONE*(.77+.11*flash)*size
    var radius=54.+flash*5.+sin(age*8.)*2.
    var params={"age":age*60.,"bloom":flash*.56,"power":size,"pulse":.31+flash*.6,"radius":radius,"swallow":.35}
    for key in params:disk.material.set_shader_parameter(key,params[key])
    current.play(age*60.,radius,.3+flash*.46,size)

func begin_focus(hero,camera:Callable):
    # This parent carries the body, companion art and ground shadow. Keep its
    # combat slot and the caster fixed. Only the player's visual root travels.
    recipient=hero.get_parent()
    home_x=recipient.position.x
    var basis=recipient.get_parent().get_global_transform().affine_inverse()
    var knuckle=basis*to_global(center(2))
    var foot=basis*hero.global_position
    shift_x=knuckle.x+13.-foot.x
    tracker=camera
    base_zoom=get_global_transform_with_canvas().get_scale().x
    engaged=true

func contract(seconds):
    if not engaged or not is_instance_valid(recipient):return
    var f=seconds*60.+.0001
    # Accelerate into the last few frames, then let both the scene and the
    # player's silhouette spring back. The two clocks meet at contact (78).
    var gather=.12*smoothstep(7.,38.,f)+.88*pow(clampf((f-24.)/54.,0.,1.),1.81)
    var release=clampf((f-80.)/47.,0.,1.)
    var rebound=pow(1.-release,2.1)-.022*sin(PI*release)*smoothstep(.5,.8,release)
    travel=gather*rebound
    recipient.position.x=home_x+shift_x*travel
    # Zoom against the remaining gap, not a second time curve. In particular
    # the lens must release as fast as the player on the recoil.
    var distance=clampf(travel,0.,1.)
    focus_weight=distance*(.60+.40*distance*distance)
    if tracker.is_valid():
        var aim=Vector2(center(2).x*.48,center(2).y+11.)
        tracker.call(to_global(aim),focus_weight)
    magnification=get_global_transform_with_canvas().get_scale().x/base_zoom

func finish():
    if engaged and is_instance_valid(recipient):recipient.position.x=home_x
    if engaged and tracker.is_valid() and is_inside_tree():tracker.call(global_position,0.)
    engaged=false
    tracker=Callable()
    recipient=null
    magnification=1.
    focus_weight=0.
    travel=0.
    for ghost in echoes:ghost.hide()
    drawing=false
    for shot in poses:shot.hide()
    fx.hide()
    if is_instance_valid(view):view.hide()

func center(j):
    return poses[j].position+(POINTS[j]-anchors[j])*poses[j].scale

func knee_mouth():
    return get_global_transform_with_canvas()*(poses[KNEEL].position+(KNEE_MOUTH-anchors[KNEEL])*poses[KNEEL].scale)

# Real time to authored time. The pose keys, dialogue and C# shadow track
# all read the same 60 Hz clock. Preserve the full pause on the ground.
const DROP_FRAMES=10.
const RISE_FRAMES=14.
const LANDED_KEY=18.
const LIFT_KEY=100.
const STANDING_KEY=126.
func recovery_time(seconds:float) -> float:
    var frame=seconds*60.
    var lift=DROP_FRAMES+(LIFT_KEY-LANDED_KEY)
    if frame<DROP_FRAMES:
        return (frame*LANDED_KEY/DROP_FRAMES)/60.
    if frame<lift:
        return (LANDED_KEY+frame-DROP_FRAMES)/60.
    return (LIFT_KEY+(frame-lift)*(STANDING_KEY-LIFT_KEY)/RISE_FRAMES)/60.

# Separate drawings for each change of support. Keep the shin and hand
# planted on contact. Only the head and shoulders absorb the settling beat.
func recover(f):
    var j=RISE if f<12. or f>=111. else (BRACE if f<LANDED_KEY or f>=LIFT_KEY else KNEEL)
    drawing=true
    for k in poses.size():poses[k].visible=k==j
    for ghost in echoes:ghost.hide()
    fx.hide()
    var wind=0.
    var lean=Vector2.ZERO
    var hair=Vector2.ZERO
    var step_in=0.
    if j==RISE:
        var down=smoothstep(5.,13.,f) if f<12. else 1.-smoothstep(110.,126.,f)
        wind=lerpf(.147,-.053,down)
        lean=Vector2(73.,-89.).lerp(Vector2(-28.,86.),down)
        hair=Vector2(22.,-25.) if f<12. else Vector2(20.,27.)*down
        step_in=1.-down if f>=111. else 0.
    elif j==BRACE:
        var drop=smoothstep(11.,18.,f) if f<18. else 1.-smoothstep(99.,111.,f)
        wind=.036-.086*drop
        lean=Vector2(26.,-80.).lerp(Vector2(-8.,38.),drop)
        hair=Vector2(32.,-26.) if f<18. else Vector2(33.,24.)
    else:
        var contact=smoothstep(17.,23.,f)*(1.-smoothstep(23.,39.,f))
        var exhale=sin((f-39.)*.098)*smoothstep(27.,49.,f)
        var rise=smoothstep(88.,101.,f)
        wind=-.068*contact+.012*exhale+.025*rise
        lean=Vector2(-19.*contact-17.*rise,31.*contact+4.*exhale-33.*rise)
        hair=Vector2(14.*contact-7.*exhale,-24.*contact+4.*exhale+17.*rise)
    var mat=poses[j].material
    mat.set_shader_parameter("wind",wind)
    mat.set_shader_parameter("lean",lean)
    mat.set_shader_parameter("hair",hair)
    mat.set_shader_parameter("step_in",step_in)

func tick(delta,mode,seconds,age,player,hurt):
    sink(delta,age)
    var f=seconds*60.+.0001
    # A power can resolve a render frame late. The enter latch hands off
    # directly to the live charge count, with no free frame for the idle rig.
    var charge=mode=="charge" and (entering or level>0)
    var cast=mode=="punch" and f<164.
    var cancel=mode=="broken" and f<STANDING_KEY
    if cancel and f>=6.:
        recover(f)
        return
    var sequence=cast and f<143.
    drawing=sequence or (not hurt and (charge or level>0 or cancel))
    var j=0 if not sequence or f<36. or f>=133. else (1 if f<72. or f>=115. else 2)
    for k in poses.size():poses[k].visible=drawing and j==k
    for ghost in echoes:ghost.hide()
    fx.hide()
    if not cast and not drawing:return
    var transform2=get_parent().get_global_transform_with_canvas()
    var target=player+Vector2(-13.,-151.)*magnification
    var pull=smoothstep(7.,70.,f)*(1.-smoothstep(78.,102.,f)) if cast else 0.
    var hit=exp(-maxf(0.,f-78.)*.16) if cast and f>=78. else 0.
    if cast:
        view.visible=f>=7. and f<158. and is_visible_in_tree()
        if view.visible:
            view.transform=view.get_parent().get_global_transform_with_canvas().affine_inverse()
            sheet.size=get_viewport_rect().size
            sheet.visible=pull>.001 or f>=78.
            var t=maxf(0.,f-78.)/60.
            var seam=target+Vector2(-106.,0.)*magnification
            var zoom=sqrt(magnification)
            var params={"rift":seam,"rift_scale":zoom,"origin":target,"glove":transform2*Vector2(0.,center(2).y),
                "shift":shift_x*travel*magnification,"viewport_size":sheet.size,
                "pull":pull,"phase":f/60.,"time_after":t,
                "strike":(1.-smoothstep(.26,.97,t)) if f>=78. else 0.}
            for key in params:sheet.material.set_shader_parameter(key,params[key])
            tear.scale=Vector2.ONE*zoom
            tear.render(f-78.,seam)
    if not drawing:return
    var amount=clampf(float(level)/6.,0.,1.)
    var power=.54+.53*amount+.09*sin(age*7.)
    var pulse=0.
    if charge and f<76.:
        for k in PULSES:
            pulse+=exp(-pow((f-5.-k*BEAT)/2.85,2.))
        power=lerpf(smoothstep(0.,48.,f)+.43*pulse,power,smoothstep(49.,76.,f))
    if cancel:power=(1.-smoothstep(.0,6.,f))*1.48
    if cast:power=(.88+.67*pull)*(1.-smoothstep(82.,116.,f))
    var wind=.006*sin(age*3.1)
    var shift=Vector2(0.,3.8*sin(age*3.1))
    var hair=Vector2(5.*sin(age*4.2),4.*cos(age*5.2))
    if charge:
        wind+=.044*(1.-smoothstep(0.,36.,f))
        shift.x+=14.*(1.-smoothstep(0.,33.,f))
    if cancel:
        var lose=smoothstep(0.,6.,f)
        wind-=.063*lose
        shift+=Vector2(-29.,43.)*lose
        hair+=Vector2(21.,-18.)*lose
    if cast:
        var gather=smoothstep(0.,35.,f)
        var coil=smoothstep(36.,68.,f)
        var recoil=smoothstep(84.,116.,f)
        if j==0:
            wind=-.053*gather if f<36. else .017
            shift=Vector2(-13.,-5.)*gather
        elif j==1:
            wind=.039*coil
            shift=Vector2(14.,6.)*coil
        else:
            wind=.023*(1.-smoothstep(72.,78.,f))+.019*recoil
            shift=Vector2(11.,-2.)*(1.-smoothstep(72.,78.,f))+Vector2(7.,4.)*recoil
        hair+=Vector2(14.*pull+11.*hit,-8.*pull)
    var mat=poses[j].material
    for entry in [["wind",wind],["lean",shift],["hair",hair],["power",power+hit]]:
        mat.set_shader_parameter(entry[0],entry[1])
    mat.set_shader_parameter("pulse",pulse)
    if charge and f<60.:
        var chest=poses[0].position+Vector2(-13.,-154.)
        for k in PULSES:
            var u=(f-2.-k*BEAT)/EXPOSURE
            if u<=0. or u>=1.:continue
            var ghost=echoes[k]
            var swell=1.+(.29+.056*k)*(1.-pow(1.-u,2.))
            ghost.position=chest+(poses[0].position-chest)*swell
            ghost.scale=poses[0].scale*swell
            for key in ["wind","lean","hair"]:
                ghost.material.set_shader_parameter(key,mat.get_shader_parameter(key))
            ghost.material.set_shader_parameter("afterimage",1.16*smoothstep(0.,.13,u)*pow(1.-u,1.22))
            ghost.show()
    var pivot=BELT[j]
    var offset=poses[j].position+(pivot+shift-anchors[j])*poses[j].scale
    var point=offset+(POINTS[j]-pivot).rotated(wind)*poses[j].scale
    var grip=offset+(GRIP[j]-pivot).rotated(wind)*poses[j].scale
    var inverse=get_global_transform_with_canvas().affine_inverse()
    fx.source=inverse*target
    contact=get_global_transform_with_canvas()*point
    fx.render(grip,point,age,power,pull*(1.-smoothstep(63.,73.,f)),hit)
