extends Node2D
# This drawing owns the levitation. The first two drawings come from the
# original compression rig and the wide casting stance breaks the landing.
var shot=MeshInstance2D.new()
var clock=-1.
var impact=0.
var origin=Vector2.ZERO
var drawing=false
var k=1.

# A transient stage refraction and three separate exposures of the launch.
# They are timed by the same 60 Hz choreography as the source pose.
const TAKEOFF=84.
const BEAT=11.
const EXPOSURE=17.
const PULSES=3
var afterimages=[]
var backdrop:BackBufferCopy
var lens:ColorRect
var squeeze=0.
var point=Vector2.ZERO

func prepare(stage:Node2D):
    backdrop=BackBufferCopy.new()
    backdrop.name="SupermassiveIntake"
    backdrop.copy_mode=BackBufferCopy.COPY_MODE_VIEWPORT
    backdrop.hide()
    stage.add_child(backdrop)
    lens=ColorRect.new()
    lens.mouse_filter=Control.MOUSE_FILTER_IGNORE
    lens.material=ShaderMaterial.new()
    lens.material.shader=preload("res://assets/custom/enemies/vinn/mass_pull.gdshader")
    backdrop.add_child(lens)
    visibility_changed.connect(sync_backdrop)

func sync_backdrop():
    if is_instance_valid(backdrop) and not is_visible_in_tree():backdrop.hide()

func _exit_tree():
    if is_instance_valid(backdrop):backdrop.queue_free()

func contract(f,ward):
    if not is_instance_valid(backdrop):return
    backdrop.visible=f>0. and f<TAKEOFF+21. and is_visible_in_tree()
    if not backdrop.visible:
        squeeze=0.
        return
    var u=clampf(f/TAKEOFF,0.,1.)
    var t=(f-TAKEOFF)/60.
    var load_in=.56*smoothstep(.0,.83,u)+.44*smoothstep(.56,.98,u)
    squeeze=load_in*(1.-smoothstep(.0,.137,t))
    # Preserve the last seed position through the kickback, even as the
    # raised pose replaces the charging drawing and the camera starts shaking.
    var xf=get_global_transform_with_canvas()
    if f<TAKEOFF:
        point=xf.affine_inverse()*(ward.get_global_transform_with_canvas()*ward.center)
    backdrop.transform=backdrop.get_parent().get_global_transform_with_canvas().affine_inverse()
    lens.size=get_viewport_rect().size
    var data={"viewport_size":lens.size,"seed_position":xf*point,"foot_y":(xf*origin).y,
              "unit_px":maxf(xf.get_scale().x,.001),"squeeze":squeeze,
              "progress":u,"release_time":t}
    for key in data:lens.material.set_shader_parameter(key,data[key])

func displacement(f):
    var t=(f-TAKEOFF)/60.
    var rise=smoothstep(.0,.32,t)
    var y=(34.+48.*rise+5.*sin(t*6.))*(1.-smoothstep(169.,195.,f))
    return Vector2(-12.*rise,-y)*k

func expose(f):
    var glint=0.
    for i in afterimages.size():
        var ghost=afterimages[i]
        var start=TAKEOFF+i*BEAT
        var u=(f-start)/EXPOSURE
        ghost.visible=shot.visible and u>0. and u<1.
        if not ghost.visible:continue
        # Freeze the cloth, body angle and height at this beat. Let the
        # exposure expand from her chest as she continues to rise.
        var swell=1.+(.46+.075*i)*(1.-pow(1.-u,2.4))
        var chest=Vector2(-20.,-189.)*k
        ghost.position=origin+displacement(start)+chest*(1.-swell)
        ghost.scale=shot.scale*swell
        var opacity=smoothstep(.0,.13,u)*pow(1.-u,1.04)
        ghost.material.set_shader_parameter("afterimage",opacity)
        glint+=exp(-pow((u-.17)*8.,2.))
    shot.material.set_shader_parameter("pulse",glint)

func register_pose(path,anchor,scale_factor,shift):
    var grid=PlaneMesh.new()
    shot.texture=load(path)
    grid.orientation=PlaneMesh.FACE_Z
    grid.size=shot.texture.get_size()
    grid.center_offset=Vector3(grid.size.x*.5,grid.size.y*.5,0.)
    grid.subdivide_width=99
    grid.subdivide_depth=137
    shot.mesh=grid
    shot.material=ShaderMaterial.new()
    shot.material.shader=preload("res://assets/custom/enemies/vinn/mass_actor.gdshader")
    shot.material.set_shader_parameter("anchor",anchor)
    shot.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
    shot.scale=Vector2.ONE*scale_factor
    origin=shift
    k=scale_factor/.229
    for i in PULSES:
        var ghost=MeshInstance2D.new()
        ghost.mesh=shot.mesh
        ghost.texture=shot.texture
        ghost.texture_filter=shot.texture_filter
        ghost.material=shot.material.duplicate()
        ghost.material.set_shader_parameter("time",i*BEAT/60.)
        ghost.hide()
        afterimages.append(ghost)
        add_child(ghost)
    add_child(shot)
    shot.hide()
    hide()

func set_cast(f,ward):
    clock=f/60.
    drawing=true
    show()
    var time=maxf(0.,(f-TAKEOFF)/60.)
    shot.visible=f>=TAKEOFF and f<194.
    impact=exp(-time*3.1)
    if shot.visible:
        ward.hide()
        shot.position=origin+displacement(f)
        shot.material.set_shader_parameter("time",time)
        shot.material.set_shader_parameter("flash",impact)
    else:
        ward.show()
        if f<TAKEOFF:
            # Load the arms, crush the seed even tighter and drop the centre of gravity.
            var frame=lerpf(10.,39.95,f/38.) if f<38. else lerpf(40.,79.9,(f-38.)/46.)
            ward.pose(frame)
            var gain=smoothstep(1.,23.,f)
            var r=8.+14.*smoothstep(4.,47.,f)-15.*smoothstep(55.,82.,f)
            var field={"time":clock,"decay":-1.,"rebound":10.,"core":ward.center,"size":r,"mass":1.,"arc":1.,"spread":0.,"shock":0.,"pulse":.31,"life":gain}
            for key in field:ward.shell.material.set_shader_parameter(key,field[key])
            ward.bolts.render(frame,ward.center,r,ward.upper,ward.lower,gain,0.,0.,0.,-1.)
        else:
            ward.pose(102.+(f-194.)*2.15)
            ward.shell.hide()
            ward.bolts.hide()
    contract(f,ward)
    expose(f)
    queue_redraw()

func finish(ward):
    drawing=false
    squeeze=0.
    for ghost in afterimages:ghost.hide()
    hide()
    shot.hide()
    ward.hide()
    for part in ward.shots:part.hide()
    ward.drawing=false
    ward.shell.show()
    ward.bolts.show()

func _draw():
    if not drawing:return
    var u=clock
    var force=smoothstep(0.,1.3,u)*(1.-smoothstep(1.63,3.33,u))
    var flare=exp(-abs(u-1.49)*5.5)
    for i in 41:
        var t=fposmod(u*(.64+.44*abs(sin(i*12.)))+i*.618,1.)
        var dir=-1. if i%2==0 else 1.
        var side=dir*(38.+67.*abs(sin(i*56.)))
        var p=Vector2(side*(1.44-.48*t)+sin(9.*t+i)*9.,-365.*t*t)
        var v=Vector2(-dir*4.,-7.-17.*t)
        var a=pow(sin(PI*t),2.)*force
        draw_line(p*k,(p+v)*k,Color(.98,.024,.083,a*.85),1.6,true)
        if i%4==0:draw_circle(p*k,2.1,Color(1.,.51,.4,a))
    if flare>.008:
        var radius=62.+smoothstep(1.36,1.97,u)*172.
        for j in 3:
            var points=PackedVector2Array()
            for i in 41:
                var a=i*.141+j*2.+u*2.
                points.append(Vector2(cos(a)*radius,sin(a)*(.27*radius)-12.*j-3.)*k)
            draw_polyline(points,Color(1.,.035,.13,.69*flare),2.6,true)
