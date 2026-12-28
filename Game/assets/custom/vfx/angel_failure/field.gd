extends Node2D
# Both layers use a 1920 x 1080 reference space over the entire frozen viewport.
# Their animation is driven by the defeat sequence, even while the room is paused.
const EXTENT=Vector2(1920.,1080.)
var roll:=RandomNumberGenerator.new()
var rear:=preload("res://assets/custom/vfx/angel_failure/debris.gd").new()
var world:ShaderMaterial
var fore:ShaderMaterial
var near_field:Node2D

func build(front:Node2D):
    near_field=front
    roll.seed=420166
    world=make_world(false)
    rear.glow=preload("res://assets/custom/vfx/abyssal_map_nova/textures/soft_light.png")
    rear.spark=preload("res://assets/custom/vfx/abyssal_map_nova/textures/spark.png")
    add_child(rear)
    fore=make_world(true)
    # Draw once without contributing any pixels before time-stop. This lets
    # the renderer prepare the instancing pipeline during the opening hold.
    world.set_shader_parameter("time",-6.)
    rear.tick(-6.,-1.)
    near_field.hide()

func set_layout(extent:Vector2,anchor:Vector2):
    if extent.x<=0. or extent.y<=0.:return
    scale=extent/EXTENT
    near_field.scale=scale
    rear.anchor=anchor/scale
    fore.set_shader_parameter("angel_x",rear.anchor.x)

func freeze(photo:Texture2D):
    world.set_shader_parameter("plate",photo)
    show()
    advance(-4.75)

# Map the same frozen sprite into the source picture. On release the rectangles
# take on their ink color here so they never carry a second copy of the body.
func mask_player(tex:Texture2D,pose:Transform2D,offset:Vector2,centered:bool,flip_h:bool,flip_v:bool):
    var dim:=tex.get_size()
    var inv:=pose.affine_inverse()
    var left:=offset-dim*.5 if centered else offset
    var u:=Vector3(inv.x.x,inv.y.x,inv.origin.x-left.x)/dim.x
    var v:=Vector3(inv.x.y,inv.y.y,inv.origin.y-left.y)/dim.y
    if flip_h:u=Vector3(0.,0.,1.)-u
    if flip_v:v=Vector3(0.,0.,1.)-v
    world.set_shader_parameter("body_pose",tex)
    world.set_shader_parameter("body_u",u)
    world.set_shader_parameter("body_v",v)
    world.set_shader_parameter("has_body",true)

func advance(t:float):
    world.set_shader_parameter("time",t)
    fore.set_shader_parameter("time",t)
    near_field.visible=t>.5
    rear.tick(t,t+4.75)

func wave_position(progress:float)->float:
    return rear.wave_position(progress*1.25)

func tiled_world(pool:Array):
    # Integer cuts tile the original picture exactly until each shard detaches.
    var y:=0
    while y<1080:
        var h:=mini(1080-y,roll.randi_range(6,16))
        var x:=0
        while x<1920:
            var w:=mini(1920-x,roundi(h*roll.randf_range(1.13,3.54)))
            var p:=Vector2(x+w*.5,y+h*.5)
            pool.append(Color(x,y,w,h))
            if roll.randf()<.82:
                var s:=roll.randf_range(1.4,5.1)
                pool.append(Color(p.x+roll.randf_range(-6.,6.),p.y,s*roll.randf_range(1.3,4.2),-s))
            x+=w
        y+=h

func foam(pool:Array,n:int,lo:float,hi:float,w0:float,w1:float,kind:float):
    for i in n:
        var f:=roll.randf()
        pool.append(Color(roll.randf_range(-135.,2055.),roll.randf_range(lo,hi),lerpf(w0,w1,f*f),kind))

func close_up(pool:Array):
    # Offset, overlapping dark rectangular strips. The front can be measured
    # in isolation and is completely opaque at the end of the sequence.
    for j in 40:
        for i in 18:
            pool.append(Color(-156.+141.*i,1390.+j*65.,roll.randf_range(204.,272.),0.))
    # A broken, finer leading edge over the broad strips.
    foam(pool,1390,0.,1.,6.,69.,5.)
    foam(pool,460,.58,2.52,3.,22.,1.)
    foam(pool,2410,2.25,4.6,4.,39.,1.)
    foam(pool,1890,3.07,4.99,4.,49.,2.)
    foam(pool,412,3.12,4.97,17.,124.,3.)
    foam(pool,79,3.39,4.72,72.,248.,4.)

func make_world(near_layer:bool)->ShaderMaterial:
    var holder:Node=near_field if near_layer else self
    var pool:Array=[]
    if near_layer:
        close_up(pool)
    else:
        tiled_world(pool)
    var art:=MultiMeshInstance2D.new()
    var mesh:=MultiMesh.new()
    mesh.transform_format=MultiMesh.TRANSFORM_2D
    mesh.use_custom_data=true
    mesh.mesh=QuadMesh.new()
    mesh.instance_count=pool.size()
    for i in pool.size():
        mesh.set_instance_transform_2d(i,Transform2D.IDENTITY)
        mesh.set_instance_custom_data(i,pool[i])
    mesh.custom_aabb=AABB(Vector3(-320,-360,-1),Vector3(2560,1800,2))
    art.multimesh=mesh
    var mat:=ShaderMaterial.new()
    mat.shader=preload("res://assets/custom/vfx/angel_failure/fracture.gdshader")
    mat.set_shader_parameter("foreground",near_layer)
    art.material=mat
    holder.add_child(art)
    return mat
