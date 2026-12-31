extends BackBufferCopy

# Layer_00 is behind the independent MirrorPlatform and the combatants.
var field=ColorRect.new()
var debris=preload("res://assets/custom/enemies/vinn/mass_debris.gd").new()
var age=0.
var eating=0.
var stage
var focus=Vector2.ZERO
var closing=false
var strength=0.
var radius=0.
var absorbed=0.
var painting
var near_glass
var near_tint=Color.WHITE
var hidden_painting=false

# Keep an independent angular clock. Reversing never seeks through the
# formation, the swallowing animation, or the eight-second audio loop.
var spin_time=0.
var blue=false
var cool=0.
var shift_age=10.
var nova_copy:BackBufferCopy
var nova:ColorRect

func setup(scene,arena=null):
    stage=scene
    name="VinnSupermassive"
    copy_mode=BackBufferCopy.COPY_MODE_VIEWPORT
    var layer=get_parent()
    painting=layer.get_node_or_null("FracturedMirrorDistance")
    near_glass=layer.get_node_or_null("../Foreground/FracturedMirrorForeground/NearGlassSilhouette")
    if is_instance_valid(near_glass):near_tint=near_glass.modulate
    field.mouse_filter=Control.MOUSE_FILTER_IGNORE
    field.material=ShaderMaterial.new()
    field.material.shader=preload("res://assets/custom/enemies/vinn/mass_space.gdshader")
    add_child(field)
    add_child(debris)
    debris.material=ShaderMaterial.new()
    debris.material.shader=preload("res://assets/custom/enemies/vinn/mass_lightning.gdshader")
    if arena!=null:
        # Same copy layer as Gravity Ward, after the platform and before
        # actors, cards and HUD. Leave it off outside the short refraction.
        nova_copy=BackBufferCopy.new()
        nova_copy.name="VinnMassNova"
        nova_copy.copy_mode=BackBufferCopy.COPY_MODE_VIEWPORT
        nova_copy.hide()
        arena.add_child(nova_copy)
        nova=ColorRect.new()
        nova.mouse_filter=Control.MOUSE_FILTER_IGNORE
        nova.material=ShaderMaterial.new()
        nova.material.shader=preload("res://assets/custom/enemies/vinn/ward_space.gdshader")
        nova_copy.add_child(nova)
    paint(0.)

func reverse_field(to_blue):
    if closing or blue==to_blue:return
    blue=to_blue
    shift_age=0.

func refract(screen,unit):
    if not is_instance_valid(nova_copy):return
    nova_copy.visible=not closing and shift_age>.19 and shift_age<1.38 and is_visible_in_tree()
    if not nova_copy.visible:return
    nova_copy.transform=nova_copy.get_parent().get_global_transform_with_canvas().affine_inverse()
    nova.size=screen
    var u=clampf((shift_age-.19)/1.19,0.,1.)
    var corner=Vector2(maxf(focus.x,screen.x-focus.x),maxf(focus.y,screen.y-focus.y))
    var distance=lerpf(118.*unit,corner.length()+465.*unit,u*(1.34-.34*u))
    var weight=smoothstep(.0,.08,u)*(1.-smoothstep(.76,1.,u))
    var params={"viewport_size":screen,"origin":focus,"radius":distance,"intensity":weight,
        "nova_scale":unit,"blue_shift":1. if blue else 0.}
    for key in params:nova.material.set_shader_parameter(key,params[key])

func scenery(amount):
    # The stage keeps animating offscreen. Return visibility only if this
    # effect took it, including teardown in the middle of a cast.
    if is_instance_valid(painting):
        if amount>=1. and painting.visible:
            painting.hide()
            hidden_painting=true
        elif amount<1. and hidden_painting:
            painting.show()
            hidden_painting=false
    if is_instance_valid(near_glass):
        var tint=near_tint
        tint.a*=1.-smoothstep(.0,.68,amount)
        near_glass.modulate=tint

func paint(fade:float):
    if not is_instance_valid(stage):return
    var screen=get_viewport_rect().size
    transform=get_parent().get_global_transform_with_canvas().affine_inverse()
    var stage_xf=stage.get_global_transform_with_canvas()
    var unit=stage_xf.get_scale().x
    focus=stage_xf*(stage.size*Vector2(.5,.342))
    field.size=screen
    strength=fade*(.085*smoothstep(.0,.13,age)+.915*smoothstep(.18,.83,age))
    absorbed=smoothstep(.09,1.52,age)*fade
    scenery(absorbed)
    # The release has two hits. The second opens the disk. The field WAV
    # loops every eight seconds with two slower electrical swells.
    var blast=exp(-pow(abs(age-.72)*5.5,2.))
    var beat=fposmod(age,8.)
    var surge=exp(-pow(abs(beat-2.95)*4.,2.))+.84*exp(-pow(abs(beat-6.46)*3.,2.))
    var recoil=exp(-pow(abs(shift_age-.33)*6.8,2.))
    var inward=exp(-pow(abs(shift_age-.157)*12.,2.))
    var size_px=strength*(280.+4.*sin(age*2.3)+eating*7.+blast*24.+32.*recoil-39.*inward)
    radius=size_px*unit
    var params={"viewport":screen,"center":focus,"unit_px":unit,"radius":size_px,"mass":strength,"age":age,"ingest":eating,"consumed":absorbed,"burst":blast+recoil,"surge":surge,"spin_time":spin_time,"blue_shift":cool}
    for key in params:field.material.set_shader_parameter(key,params[key])
    debris.position=focus
    debris.scale=Vector2.ONE*unit
    debris.material.set_shader_parameter("blue_shift",cool)
    debris.paint(age,strength,eating,size_px,absorbed,blast+surge+recoil,spin_time,1.-2.*cool)
    refract(screen,unit)

func tick(delta):
    if closing:return
    age+=delta
    shift_age+=delta
    var blend=smoothstep(.09,.49,shift_age)
    var next=blend if blue else 1.-blend
    spin_time+=delta*(1.-cool-next)
    cool=next
    eating=move_toward(eating,0.,delta*2.7)
    paint(1.)

func close():
    if closing:return
    closing=true
    if is_instance_valid(nova_copy):nova_copy.hide()
    var tw=create_tween()
    tw.tween_method(unwind,0.,1.,.72).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    tw.tween_callback(queue_free)

func unwind(u):
    eating=0.
    paint(1.-u)

func _exit_tree():
    if is_instance_valid(nova_copy):nova_copy.queue_free()
    scenery(0.)

