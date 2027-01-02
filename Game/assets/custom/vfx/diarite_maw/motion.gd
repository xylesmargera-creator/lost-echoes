extends Node2D
# Socket coordinates, floor and contacts come from the combat presentation.
const Effects=preload("res://assets/custom/vfx/diarite_maw/effects.gd")
const Plates=preload("res://assets/custom/vfx/diarite_maw/carapace.gdshader")
const Den=Vector2(0,-88)
var actor:Sprite2D
var carapace=MeshInstance2D.new()
var paint=ShaderMaterial.new()
var sockets
var first:Texture2D
var meshes={}
var planes=[]
var anchor:Node2D
var receiver:CanvasItem
var clip=""
var age=0.
var clock=0.
var events={}
var glints=[]
var feet=Vector2.ZERO
var source=Vector2.ZERO
var crest=Vector2.ZERO
var center=Vector2.ZERO
var bite=Vector2.ZERO
var crown=Vector2.ZERO
var contact=Vector2.ZERO
var charge=0.
var breath=0.
var dimming=0.
var impulse=0.
var upright=false

func setup(texture):
    first=texture
    actor=get_parent()
    sockets=JSON.parse_string(FileAccess.get_file_as_string("res://assets/custom/enemies/diarite_maw/mouths.json"))
    carapace.name="Carapace"
    paint.shader=Plates
    carapace.material=paint
    carapace.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
    add_child(carapace)
    # A sibling keeps the ground effects fixed when the body dives or hides.
    call_deferred("add_planes")
    RenderingServer.frame_pre_draw.connect(sync)

func add_planes():
    if not is_inside_tree():return
    anchor=Node2D.new()
    anchor.name="MawArena"
    actor.get_parent().add_child(anchor)
    var radiant=Gradient.new()
    radiant.offsets=PackedFloat32Array([0.,.11,.25,.49,.79,1.])
    radiant.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.84),Color(1,1,1,.55),Color(1,1,1,.17),Color(1,1,1,.034),Color(1,1,1,0)])
    var glow=GradientTexture2D.new()
    glow.fill=GradientTexture2D.FILL_RADIAL
    glow.fill_from=Vector2(.5,.5)
    glow.fill_to=Vector2(1.,.5)
    glow.width=384
    glow.height=384
    glow.gradient=radiant
    for i in 6:
        var layer=Effects.new()
        layer.level=i
        layer.glow=glow
        layer.arena=self
        if i in [0,1,3]:
            var additive=CanvasItemMaterial.new()
            additive.blend_mode=CanvasItemMaterial.BLEND_MODE_ADD
            layer.material=additive
        layer.z_as_relative=false
        layer.z_index=[-16,-8,2,3,4,-19][i]
        planes.append(layer)
        anchor.add_child(layer)
    sync()

func _exit_tree():
    if RenderingServer.frame_pre_draw.is_connected(sync):
        RenderingServer.frame_pre_draw.disconnect(sync)
    if is_instance_valid(anchor):anchor.queue_free()

# Layer order in the indexed idle mesh: throat, sunk teeth, cutting teeth,
# foreground lip. The sampled artwork stays in bind coordinates throughout.
# The opening is asymmetric. On the right the front teeth hide the back row.
# Each section starts where the previous section ends.
func mouth_layers(pts,uvs,faces):
    var north=PackedVector2Array([
        Vector2(113,299),Vector2(112,291),Vector2(110,286),Vector2(116,286),
        Vector2(115,279),Vector2(116,274),Vector2(119,271),Vector2(126,274),
        Vector2(125.6,267),Vector2(126,261),Vector2(128.7,259),Vector2(136,264),
        Vector2(136.8,255),Vector2(138.7,251),Vector2(141.5,254),Vector2(147.4,258.2),
        Vector2(149.5,252),Vector2(151.3,247.7),Vector2(158.9,255.7),Vector2(160,251.3),
        Vector2(164.2,246.3),Vector2(169.5,255.6),Vector2(172,252),Vector2(174,249.6)])
    var east=PackedVector2Array([
        Vector2(174,249.6),Vector2(179.4,257.2),Vector2(184.8,250.9),Vector2(185.7,253.4),
        Vector2(186.5,262),Vector2(190.8,259.4),Vector2(194.5,258),Vector2(195.6,269.7),
        Vector2(201.6,266),Vector2(205.5,264),Vector2(204.7,277.4),
        Vector2(213.6,274),Vector2(218.5,271.3),Vector2(224.6,268.9),
        Vector2(222.1,277.1),Vector2(220.3,286.7),Vector2(230.8,282.7),
        Vector2(229.4,289.5),Vector2(226.1,295.9),Vector2(232,296.6),Vector2(231.1,300)])
    var south=PackedVector2Array([
        Vector2(231.1,300),Vector2(225,302.7),Vector2(219.3,309.2),Vector2(215,315.2),
        Vector2(224.7,318.1),Vector2(222,322.2),Vector2(221,324.3),Vector2(213.7,327.5),
        Vector2(209,330),Vector2(216.1,336.2),Vector2(218.5,340.7),Vector2(205,340.4),
        Vector2(202,340.7),Vector2(207.2,353),Vector2(194,349),Vector2(193.6,356.3),
        Vector2(183.6,353.1),Vector2(181.3,358.3),Vector2(174,357)])
    var west=PackedVector2Array([
        Vector2(174,357),Vector2(172.9,355.4),Vector2(166.2,362.8),Vector2(162.6,355),
        Vector2(151,365),Vector2(150.7,353),Vector2(138.5,359.4),
        Vector2(139,347),Vector2(126.9,349.3),Vector2(127.9,340.3),
        Vector2(114.1,338.7),Vector2(119.4,329.8),Vector2(112,325),Vector2(115,323.1),
        Vector2(112,314.7),Vector2(110,311.4),Vector2(112.6,306.2),Vector2(113,299)])
    var opening=PackedVector2Array()
    for part in [north,east,south,west]:
        opening.append_array(part.slice(0,part.size()-1))
    add_cut(pts,uvs,faces,opening,2.,Transform2D.IDENTITY)

    # Root, tip and silhouette of individual crystals on idle frame 001.
    # Reuse the visible crowns to complete the hidden half of the wheel.
    var cuts=[
        [Vector2(126,282),Vector2(137.5,295.4),PackedVector2Array([
            Vector2(125,281.6),Vector2(128.7,280.3),Vector2(131.8,281),
            Vector2(135,284.3),Vector2(136,288.8),Vector2(138.1,295.9),
            Vector2(132.4,294.5),Vector2(127.1,291.5),Vector2(124.2,288.2),
            Vector2(123,285.2)])],
        [Vector2(120.5,300),Vector2(136.1,309.5),PackedVector2Array([
            Vector2(120.2,299.6),Vector2(123,296.5),Vector2(127,296.6),
            Vector2(131.1,299.3),Vector2(133,303.4),Vector2(136.5,309.9),
            Vector2(130.6,310.5),Vector2(126,309.2),Vector2(122.5,307.4),
            Vector2(120.3,304.2)])],
        [Vector2(123,314),Vector2(138.7,320.8),PackedVector2Array([
            Vector2(122,313.3),Vector2(124.8,311.2),Vector2(129,311.4),
            Vector2(132.5,313.6),Vector2(139.3,320.8),Vector2(133.2,324.4),
            Vector2(128.3,323.5),Vector2(123,319.8),Vector2(121.8,317)])],
        [Vector2(145,240),Vector2(147,257),PackedVector2Array([
            Vector2(140.1,242.6),Vector2(142.8,240.1),Vector2(146,239.7),
            Vector2(149.1,241.5),Vector2(150.9,245.4),Vector2(147,257.6),
            Vector2(140.6,251.2),Vector2(138.2,246.6)])],
        [Vector2(130,332),Vector2(144.3,329.4),PackedVector2Array([
            Vector2(129,332.6),Vector2(130.6,328.9),Vector2(134.3,327.6),
            Vector2(138.2,327.8),Vector2(144.7,329.5),Vector2(138.4,336.4),
            Vector2(134.3,338.7),Vector2(130,337.1)])],
        [Vector2(132,268.6),Vector2(142.7,284.4),PackedVector2Array([
            Vector2(131,269.8),Vector2(133,268.1),Vector2(137.2,269.7),
            Vector2(140.5,273.5),Vector2(141.3,279.9),Vector2(143,285),
            Vector2(136,282.7),Vector2(132,279.8),Vector2(129.6,275.4),
            Vector2(129.7,272.3)])],
        [Vector2(119,255),Vector2(124.4,272.1),PackedVector2Array([
            Vector2(113.5,254),Vector2(117,251.1),Vector2(120.8,251.5),
            Vector2(124.5,255.8),Vector2(125.1,260.3),Vector2(124.7,272.4),
            Vector2(118.2,268.2),Vector2(113,262.7),Vector2(111.6,258.2)])]]
    # Front and far planes are coaxial in perspective. A single angular
    # phase drives both, each crown retaining its own fixed proportions.
    var pattern=[1,4,0,3,5,0,2,6,0,1,3,4,2,5,1,0,6,2,3,0,4,1,5,2,0]
    # Place each row's darker sockets first. Their bases overlap behind
    # the blades and turn with them, including behind the foreground lip.
    for pass_id in 4:
        var deep=pass_id<2
        var socket=pass_id%2==0
        var total=22 if deep else 27
        var center=Vector2(181.,302.) if deep else Vector2(172.,302.)
        for i in total:
            var id=pattern[(i+8 if deep else i)%pattern.size()]
            var tooth=cuts[id]
            var angle=TAU*i/total+(.11 if deep else .02)+.007*sin(i*3.4)
            var outer=43.6 if deep else 59.4
            var length=(13.5 if deep else 18.5)+1.1*sin(i*2.7+.3)
            var scale=clampf(length/tooth[0].distance_to(tooth[1]),.81 if deep else 1.03,.94 if deep else 1.19)
            var turn=angle+PI+.175+.072*sin(i*4.05)-tooth[0].direction_to(tooth[1]).angle()
            var origin=center+Vector2.from_angle(angle)*(outer+.85*sin(i*1.72))
            if socket:
                origin+=Vector2.from_angle(angle)*(4. if deep else 5.2)
                scale*=1.28
            var bind=Transform2D(turn,Vector2.ONE*scale,0.,origin-tooth[0].rotated(turn)*scale)
            var bank=(6. if deep else 4.)+(4. if socket else 0.)
            add_cut(pts,uvs,faces,tooth[2],bank,bind)
    # Restore the four parts of the fixed rim over the travelling roots.
    # All four strips stop well inside the opaque jaw.
    var corners=[Vector2(94,299),Vector2(174,219),Vector2(253,300),Vector2(174,378)]
    var parts=[north,east,south,west]
    for i in 4:
        var patch=parts[i].duplicate()
        var a=corners[i]
        var b=corners[(i+1)%4]
        patch.append(b)
        patch.append(Vector2(a.x,b.y) if i%2==0 else Vector2(b.x,a.y))
        patch.append(a)
        add_cut(pts,uvs,faces,patch,0.,Transform2D.IDENTITY)

func add_cut(pts,uvs,faces,polygon,bank,bind):
    var triangles=Geometry2D.triangulate_polygon(polygon)
    assert(triangles.size()==3*(polygon.size()-2))
    var start=pts.size()
    for point in polygon:
        var v=bind*point
        pts.append(Vector3(v.x,v.y,0.))
        uvs.append(point/640.+Vector2(bank,0.))
    for index in triangles:faces.append(start+index)


func mesh_for(size:Vector2):
    if meshes.has(size):return meshes[size]
    var mesh=ArrayMesh.new()
    var pts=PackedVector3Array()
    var uvs=PackedVector2Array()
    var faces=PackedInt32Array()
    var n=104 if size.x==640 else 2
    for j in n+1:
        for i in n+1:
            var uv=Vector2(float(i)/n,float(j)/n)
            var xy=size*uv
            pts.append(Vector3(xy.x,xy.y,0.))
            uvs.append(uv)
            if i>=n or j>=n:continue
            var k=j*(n+1)+i
            faces.append_array(PackedInt32Array([k,k+1,k+n+2,k,k+n+2,k+n+1]))
    if size==Vector2(640,640):
        mouth_layers(pts,uvs,faces)
    var data=[]
    data.resize(Mesh.ARRAY_MAX)
    data[Mesh.ARRAY_VERTEX]=pts
    data[Mesh.ARRAY_TEX_UV]=uvs
    data[Mesh.ARRAY_INDEX]=faces
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
    meshes[size]=mesh
    return mesh

func aim_at(target):
    receiver=target

func mark(event):
    if clip=="die":return
    events[event]=[clock,Engine.get_process_frames()]
    if event=="contact":
        contact=actor.transform*(actor.offset+bite)

func since(event):
    if not events.has(event):return -20.
    var stamp=events[event]
    if stamp[1]==Engine.get_process_frames():stamp[0]=clock
    return clock-stamp[0]

func spark(point):
    if clip=="shards" and is_instance_valid(anchor):
        glints.append([clock,anchor.to_local(point)])

func emitting():
    return is_instance_valid(anchor) and anchor.visible

func advance(delta,animation,frame,death):
    var dt=minf(delta,.25)
    clock+=dt
    age+=dt
    if animation!=clip:
        clip=animation
        age=0.
        receiver=null
        events.clear()
        if clip=="die":
            glints.clear()
            if is_instance_valid(anchor):anchor.hide()
    while glints.size()>0 and clock-glints[0][0]>.12:
        glints.pop_front()
    var resting=clip=="idle"
    var tex=first if resting else actor.texture
    if tex!=carapace.texture:
        carapace.texture=tex
        carapace.mesh=mesh_for(tex.get_size())
        var p=sockets.get(tex.resource_path.get_file().get_basename(),[175.,298.,343.,83.])
        bite=Vector2(p[0],p[1])
        crown=Vector2(p[2],p[3])
        paint.set_shader_parameter("mouth",bite)
        paint.set_shader_parameter("size_px",tex.get_size())
        paint.set_shader_parameter("rest",float(resting))
    upright=clip=="special" or (clip=="burrow" and frame>0)
    var progress=0.
    var kick=0.
    var heat=0.
    charge=0.
    dimming=0.
    impulse=0.
    var strike=since("contact")
    if clip=="shards":
        charge=smoothstep(0.,.4,age)
        if events.has("shard"):
            kick=1.-clampf(since("shard")/.055,0.,1.)
    elif clip=="ability":
        charge=smoothstep(0.,.34,age)
        dimming=.20*charge
        heat=1.8*smoothstep(0.,.24,since("release"))
        if since("peak")>=0.:impulse=.22*exp(-16.*since("peak"))
    elif clip=="burrow":
        var lift=since("rise")
        progress=clampf(lift/.76 if lift<.76 else 1.-(lift-.76)/.3,0.,1.)
        charge=smoothstep(.05,.70,progress) if upright else smoothstep(0.,.28,age)
        dimming=.29*smoothstep(.35,1.08,age)*(1.-smoothstep(1.38,1.9,age))
        if strike>=0.:
            heat=1.98*exp(-12.*strike)
            impulse=.17*exp(-18.*strike)
    elif clip=="special":
        var travel=clampf((age-.24)/.50,0.,1.)
        progress=1.-(.35*travel+.65*travel*travel)
        charge=.24+.69*(1.-progress)
        dimming=.34*smoothstep(0.,.38,age)*(1.-smoothstep(.72,1.45,age))
        if strike>=0.:
            heat=2.*exp(-10.*strike)
            impulse=.21*exp(-18.*strike)
    dimming+=.18*charge
    var recoil=Vector2(5.,-3.)*kick/actor.scale
    carapace.position=actor.offset+recoil
    idle_pose(resting,smoothstep(0.,.70,age))
    paint.set_shader_parameter("time_s",clock)
    paint.set_shader_parameter("breath",breath)
    paint.set_shader_parameter("charge",charge)
    paint.set_shader_parameter("kick",kick)
    paint.set_shader_parameter("heat",heat)
    paint.set_shader_parameter("collapse",clampf(death/.75,0.,1.) if clip=="die" else -1.)
    paint.set_shader_parameter("rush",progress)
    paint.set_shader_parameter("upright",float(upright))

func sync():
    if not is_instance_valid(anchor) or clip=="":return
    anchor.visible=visible and clip!="die"
    if not anchor.visible:return
    anchor.modulate.a=modulate.a
    var targeted=is_instance_valid(receiver)
    if targeted:feet=anchor.to_local(receiver.global_position)
    var clipped=upright and targeted and actor.z_index==-1
    paint.set_shader_parameter("floor_px",receiver.global_position.y if clipped else 100000.)
    source=actor.transform*(carapace.position+bite)
    center=actor.transform*(carapace.position+carapace.texture.get_size()*.5)
    crest=actor.transform*(carapace.position+crown)
    for plane in planes:
        plane.queue_redraw()

# One slow draw of the neck. The jaw follows the nape, the inner row
# keeps grinding as the neck settles. All angles are radians from the bind pose.
func idle_pose(resting,envelope):
    var u=TAU*fposmod(clock,12.)/6.
    breath=.46+.30*sin(u-1.10)+.11*sin(2.*u-.65)
    if not resting:return
    var flex=.026*sin(u+.18)+.004*sin(2.*u-.12)
    var bend=.042*sin(u-.49)+.006*sin(2.*u-.60)
    var tilt=.058*sin(u-1.08)+.009*sin(2.*u-1.58)
    # The wheel turns once per two lifts. Only the neck eases in on
    # recovery. Ramping a wrapped angle would rewind the wheel on hit.
    var turn=.5*u+.047*sin(u-.45)-.012*sin(2.*u)
    paint.set_shader_parameter("idle_mix",envelope)
    paint.set_shader_parameter("flex",flex)
    paint.set_shader_parameter("bend",bend)
    paint.set_shader_parameter("bite",tilt)
    paint.set_shader_parameter("wheel",turn)
