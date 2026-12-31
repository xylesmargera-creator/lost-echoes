extends Node2D
# All coordinates are local to the combat VFX layer. The mask tracks the
# actor's actual pose, including impact scaling and camera movement.
const LIGHT=preload("light.gdshader")
const RIM=preload("rim.gdshader")
const SCATTER=preload("scatter.gd")
const CHARGE=[.50,.89,2.]
const TRAVEL=[.55,.50,.20]
const TINT=[Vector3(1,.73,.11),Vector3(.34,.91,1),Vector3(1,.24,.079)]
var kind:int
var body:Node2D
var sheet=ColorRect.new()
var rim=Sprite2D.new()
var sparks=SCATTER.new()
var paused:Callable
var elapsed=0.
var released=-1.
var contact=-1.
var remaining=10.
var muzzle=Vector2.ZERO
var goal=Vector2.ZERO
var ground=0.
var finished=false

func prepare(index:int,actor:Node2D,check:Callable):
    kind=index
    body=actor
    paused=check
    sheet.name="Radiance"
    sheet.mouse_filter=Control.MOUSE_FILTER_IGNORE
    sheet.material=ShaderMaterial.new()
    sheet.material.shader=LIGHT
    sheet.material.set_shader_parameter("kind",kind)
    add_child(sheet)
    rim.material=ShaderMaterial.new()
    rim.material.shader=RIM
    rim.material.set_shader_parameter("light_tint",TINT[kind])
    add_child(rim)
    add_child(sparks)
    process_priority=90

func warm():
    set_process(false)
    aim(Vector2(214,103),Vector2(70,118),156.)
    fire()
    elapsed=.55
    pulse()
    render()
    rim.texture=GradientTexture2D.new()
    rim.position=goal
    rim.show()

func aim(origin:Vector2,destination:Vector2,floor_y:float):
    muzzle=origin
    goal=destination
    ground=floor_y
    render()

func fire():
    released=elapsed
    render()

func pulse():
    if contact<0.:contact=elapsed
    sparks.impacts.push_back(elapsed+.5)
    render()

func end_cast(seconds:float):
    finished=true
    remaining=seconds

func _process(delta):
    if paused.is_valid() and paused.call():return
    elapsed+=delta
    if finished:
        remaining-=delta
        if remaining<=-.35:
            queue_free()
            return
    render()

func render():
    var inv=get_global_transform_with_canvas().affine_inverse()
    var area=inv*get_viewport_rect()
    sheet.position=area.position
    sheet.size=area.size
    var u=minf(-.023,elapsed-CHARGE[kind]) if released<0. else elapsed-released
    var at=minf(-.001,u-TRAVEL[kind]) if contact<0. else elapsed-contact
    if contact<0. and released>=0.:u=minf(u,TRAVEL[kind])
    var since=20. if sparks.impacts.is_empty() else elapsed+.5-sparks.impacts.back()
    var mat=sheet.material
    mat.set_shader_parameter("canvas_area",Vector4(area.position.x,area.position.y,area.size.x,area.size.y))
    mat.set_shader_parameter("floor_y",ground)
    mat.set_shader_parameter("goal",goal)
    mat.set_shader_parameter("muzzle",muzzle)
    mat.set_shader_parameter("seconds",elapsed+.5)
    mat.set_shader_parameter("time",u)
    mat.set_shader_parameter("at",at)
    mat.set_shader_parameter("fade",remaining)
    mat.set_shader_parameter("impact_age",since)
    if kind==1:
        var dist=muzzle.distance_to(goal)
        var limit=dist+maxf(1000.,area.size.x)
        var tip=minf(limit,lerpf(64.,dist,smoothstep(-.015,.50,u))+maxf(0.,at)*3500.)
        var tail=(1.-smoothstep(-.04,.16,remaining))*limit
        mat.set_shader_parameter("extent",Vector2(tail,tip))
    sparks.tick(kind,elapsed+.5,muzzle,goal,ground,u,remaining)
    rim.hide()
    if not is_instance_valid(body) or not body.is_inside_tree() or not body.is_visible_in_tree():return
    if body is AnimatedSprite2D and body.sprite_frames!=null:
        rim.texture=body.sprite_frames.get_frame_texture(body.animation,body.frame)
    elif body is Sprite2D:
        rim.texture=body.texture
    else:return
    rim.transform=inv*body.get_global_transform_with_canvas()
    rim.centered=body.centered
    rim.offset=body.offset
    rim.flip_h=body.flip_h
    rim.flip_v=body.flip_v
    rim.show()
    var strength=smoothstep(-.367 if kind==0 else -.10,0.,at)*smoothstep(-.1,.2,remaining)
    rim.material.set_shader_parameter("strength",strength*[.83,.68,.59][kind])
    rim.material.set_shader_parameter("flash",exp(-since*18.6))
