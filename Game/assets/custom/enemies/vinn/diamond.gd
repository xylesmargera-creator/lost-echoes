extends Node2D
const BEATS=[32.,62.,92.]
var poses=[]
var echoes=[]
var seal=ColorRect.new()
var k=1.
var nudge=Vector2.ZERO

func register_pose(path,anchor,scale_factor,shift):
    var sprite=MeshInstance2D.new()
    var grid=PlaneMesh.new()
    sprite.texture=load(path)
    grid.orientation=PlaneMesh.FACE_Z
    grid.size=sprite.texture.get_size()
    grid.center_offset=Vector3(grid.size.x*.5,grid.size.y*.5,0.)
    grid.subdivide_width=78
    grid.subdivide_depth=121
    sprite.mesh=grid
    sprite.material=ShaderMaterial.new()
    sprite.material.shader=preload("res://assets/custom/enemies/vinn/diamond_actor.gdshader")
    sprite.material.set_shader_parameter("anchor",anchor)
    sprite.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
    sprite.scale=Vector2.ONE*scale_factor
    sprite.position=shift
    sprite.hide()
    hide()
    if path.get_file()=="diamond_bend.png":
        k=scale_factor/.188
        nudge=shift
        sprite.material.set_shader_parameter("bent",true)
        for beat in BEATS:
            var ghost=MeshInstance2D.new()
            ghost.texture=sprite.texture
            ghost.mesh=grid
            ghost.texture_filter=sprite.texture_filter
            ghost.material=sprite.material.duplicate()
            ghost.material.set_shader_parameter("time",beat/60.)
            ghost.material.set_shader_parameter("angle",-.023)
            ghost.hide()
            echoes.append(ghost)
            add_child(ghost)
        seal.size=Vector2(384.,336.)
        seal.mouse_filter=Control.MOUSE_FILTER_IGNORE
        seal.material=ShaderMaterial.new()
        seal.material.shader=preload("res://assets/custom/enemies/vinn/black_diamond.gdshader")
        seal.z_index=3
        add_child(seal)
    poses.append(sprite)
    add_child(sprite)

func mouth():
    var bend=poses[1]
    var anchor=bend.material.get_shader_parameter("anchor")
    return get_global_transform_with_canvas()*(nudge+(Vector2(207.,494.)-anchor)*bend.scale)

func pose(f):
    var bent=f>=22. and f<146.
    poses[0].visible=not bent
    poses[1].visible=bent
    var sh=poses[1 if bent else 0].material
    var pulse=0.
    var tension=0.
    for i in BEATS.size():
        var ghost=echoes[i]
        var age=f-BEATS[i]
        var u=age/31.
        ghost.visible=u>0. and u<1.
        if ghost.visible:
            var swell=1.+(.42+.075*i)*(1.-pow(1.-u,2.1))
            var origin=Vector2(-20.,-145.)*k
            ghost.position=nudge+origin*(1.-swell)+Vector2(6.*u,-21.*u)*k
            ghost.scale=poses[1].scale*swell
            ghost.material.set_shader_parameter("afterimage",smoothstep(0.,.11,u)*pow(1.-u,.88))
        pulse+=exp(-pow((age-1.)/4.2,2.))
        if age>=0.:tension+=21.*sin(age*.36)*exp(-age*.105)
    var load_in=smoothstep(8.,23.,f)*(1.-smoothstep(144.,162.,f))
    var flex=smoothstep(13.,31.,f)*(1.-smoothstep(137.,156.,f))
    # Pass through the same head height on either side of the change of drawing.
    var a=.097-.336*load_in
    if not bent:tension+=56.*load_in*load_in
    if bent:
        a=.244*(1.-flex)-.024-.042*pulse+.012*sin(.20*f)
        tension+=6.*sin(.17*f)-83.*(1.-flex)
    sh.set_shader_parameter("angle",a)
    sh.set_shader_parameter("tension",tension)
    sh.set_shader_parameter("time",f/60.)
    sh.set_shader_parameter("pulse",pulse)
    sh.set_shader_parameter("step_out",(-83.*(1.-flex)) if bent else (76.*flex))
    seal.visible=f>=21. and f<156.
    if seal.visible:
        seal.scale=Vector2.ONE*k
        seal.position=nudge+(Vector2(-89.,-129.)-seal.size*.5)*k
        seal.material.set_shader_parameter("frame",f)
        seal.material.set_shader_parameter("pulse",pulse)
        seal.material.set_shader_parameter("beats",Vector3(BEATS[0],BEATS[1],BEATS[2]))
