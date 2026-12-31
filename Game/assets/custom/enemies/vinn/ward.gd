extends Node2D
# Actor-space presentation. A single clock owns every phase and the field
# survives independently of Vinn's subsequent idle or damage reaction.
const ROOT="res://assets/custom/enemies/vinn/"
const NAMES=["draw","compress","unfold"]
const ANCHORS=[Vector2(590,1230),Vector2(475,1483),Vector2(578,1229)]
const BASE=[291./1215.,263./1478.,309./1205.]
const PIVOT=[Vector2(634,575),Vector2(511,710)]
const SOURCE=[Vector2(546,395),Vector2(373,497),Vector2(554,365)]
const UPPER=[Vector2(518.,316.),Vector2(348.,450.)]
const LOWER=[Vector2(562.,479.),Vector2(397.,554.)]
var shots=[]
var shell=ColorRect.new()
var bolts=preload("res://assets/custom/enemies/vinn/ward_current.gd").new()
var age=-1.
var held=false
var released=-1.
var recoil=10.
var drawing=false
var center=Vector2.ZERO
var upper=Vector2.ZERO
var lower=Vector2.ZERO
var zoom=1.

# The combat room draws this layer after the bridge and before the actors.
# A separate copy keeps the Ward out of attack and Event Horizon refraction.
var wave_copy:BackBufferCopy
var waves:ColorRect

func prepare_waves(stage:Node2D):
    wave_copy=BackBufferCopy.new()
    wave_copy.name="GravityWardRefraction"
    wave_copy.copy_mode=BackBufferCopy.COPY_MODE_VIEWPORT
    wave_copy.hide()
    stage.add_child(wave_copy)
    waves=ColorRect.new()
    waves.mouse_filter=Control.MOUSE_FILTER_IGNORE
    waves.material=ShaderMaterial.new()
    waves.material.shader=preload("res://assets/custom/enemies/vinn/ward_space.gdshader")
    wave_copy.add_child(waves)
    visibility_changed.connect(sync_wave_visibility)

func sync_wave_visibility():
    if is_instance_valid(wave_copy) and not is_visible_in_tree():wave_copy.hide()

func _exit_tree():
    if is_instance_valid(wave_copy):wave_copy.queue_free()

func refract(f:float,source:Vector2):
    if not is_instance_valid(wave_copy):return
    # Match the expanding shell, then let its front outrun the stationary
    # shield. No screen copy during the hold, on hit or at expiry.
    var active=held and f>90. and f<151. and is_visible_in_tree()
    wave_copy.visible=active
    if not active:return
    var screen=get_viewport_rect().size
    wave_copy.transform=wave_copy.get_parent().get_global_transform_with_canvas().affine_inverse()
    waves.size=screen
    var origin=get_global_transform_with_canvas()*source
    var corner=Vector2(maxf(origin.x,screen.x-origin.x),maxf(origin.y,screen.y-origin.y))
    var span=maxf(1480.,corner.length())
    var travel=clampf((f-95.)/56.,0.,1.)
    var radius=165.+minf(f-95.,0.)*15.+(span+322.-165.)*travel*(1.22-.22*travel)
    var envelope=smoothstep(90.,96.,f)*(1.-smoothstep(134.,151.,f))
    waves.material.set_shader_parameter("viewport_size",screen)
    waves.material.set_shader_parameter("origin",origin)
    waves.material.set_shader_parameter("radius",radius)
    waves.material.set_shader_parameter("intensity",envelope)

func prepare(foot,k,stage=null):
    if stage!=null:prepare_waves(stage)
    zoom=k
    position=foot
    scale=Vector2.ONE*k
    for j in 3:
        var cut=MeshInstance2D.new()
        var tex=load(ROOT+"art/ward_"+NAMES[j]+".png")
        var dimensions=tex.get_size()
        var grid=PlaneMesh.new()
        grid.orientation=PlaneMesh.FACE_Z
        grid.size=dimensions
        grid.subdivide_width=159
        grid.subdivide_depth=189
        grid.center_offset=Vector3(dimensions.x*.5,dimensions.y*.5,0.)
        cut.mesh=grid
        cut.texture=tex
        cut.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
        cut.material=ShaderMaterial.new()
        cut.material.shader=preload("res://assets/custom/enemies/vinn/ward_actor.gdshader")
        cut.material.set_shader_parameter("key",j)
        cut.material.set_shader_parameter("anchor",ANCHORS[j])
        cut.material.set_shader_parameter("source",SOURCE[j])
        cut.scale=Vector2.ONE*BASE[j]
        add_child(cut)
        shots.append(cut)
        cut.hide()
    shell.size=Vector2(620.,560.)
    shell.position=Vector2(-310.,-430.)
    shell.mouse_filter=Control.MOUSE_FILTER_IGNORE
    shell.material=ShaderMaterial.new()
    shell.material.shader=preload("res://assets/custom/enemies/vinn/ward.gdshader")
    add_child(shell)
    add_child(bolts)
    hide()

func register_pose(path,origin,scale_factor,shift):
    for j in 3:
        if path==shots[j].texture.resource_path:
            shots[j].material.set_shader_parameter("anchor",origin)
            shots[j].scale=Vector2.ONE*scale_factor/zoom
            shots[j].position=(shift-position)/zoom

func cast():
    held=false
    age=0.
    released=-1.
    recoil=10.

func guard(on):
    if on:
        held=true
        released=-1.
        age=maxf(age,84./60.)
    elif age>=0.:
        released=0.
        held=false

func deflect()->bool:
    if not held or recoil<.105:return false
    recoil=0.
    return true

func bell(x,w):
    return exp(-x*x/(w*w))

func pose(f):
    var j=0 if f<40. else (1 if f<80. else 2)
    drawing=f>=10. and f<143.
    for i in 3:shots[i].visible=drawing and i==j
    if not drawing:return
    var m=shots[j].material
    var drive=Vector2.ZERO
    var angle=0.
    var lift=0.
    var flow=Vector2.ZERO
    var charge=smoothstep(18.,64.,f)*(1.-smoothstep(80.,101.,f))
    if j==0:
        var shift=smoothstep(10.,41.,f)
        drive=Vector2(1.7,-1.7).lerp(Vector2(-1.9,1.9),shift)
        angle=lerpf(.019,-.034,shift)
        flow=Vector2(9.*shift,-5.*shift)
    elif j==1:
        var pull=smoothstep(41.,77.,f)
        var lean=bell(f-74.,6.)
        drive=Vector2(1.7-3.5*pull,-2.+3.6*pull+1.35*lean)
        angle=.021-.054*pull-.008*lean
        flow=Vector2(11.*pull+2.*sin(f*.39),-8.*pull+3.*sin(f*.21))
    else:
        var push=bell(f-88.,6.)
        var recover=smoothstep(111.,144.,f)
        var follow=bell(f-96.,9.)
        var recoil_body=bell(f-104.,7.)
        var strike=smoothstep(79.,91.,f)
        drive=Vector2(-2.*(1.-strike)+1.4*follow,3.*(1.-strike)-3.*push+1.5*recoil_body+2.*recover)
        angle=-.028*(1.-strike)+.028*push-.021*recover
        lift=-.057*(1.-strike)+.042*push-.053*recover
        flow=Vector2(11.*follow-4.*recoil_body,-9.*follow+4.*recoil_body+6.*recover)
    var state={"drive":drive,"angle":angle,"lift":lift,"hair_flow":flow,"tension":charge,"backlight":bell(f-88.,9.)+.24*charge}
    for key in state:m.set_shader_parameter(key,state[key])
    if j<2:
        var pivot=PIVOT[j]
        var origin=shots[j].position
        var unit=shots[j].scale.x
        var place=pivot+drive-ANCHORS[j]
        center=origin+(place+(SOURCE[j]-pivot).rotated(angle))*unit
        upper=origin+(place+(UPPER[j]-pivot).rotated(angle))*unit
        lower=origin+(place+(LOWER[j]-pivot).rotated(angle))*unit

func tick(delta):
    if age<0.:return
    age+=delta
    recoil+=delta
    if released>=0.:released+=delta
    if released>.56 or (not held and released<0. and age>2.65):
        drawing=false
        age=-1.
        hide()
        return
    var f=age*60.
    pose(f)
    visible=f>=10.
    var bloom=smoothstep(83.,98.,f)
    var live=smoothstep(15.,26.,f)*(1.-smoothstep(.08,.54,released))
    var squeeze=smoothstep(52.,78.,f)
    var spark=bell(f-84.,2.6)
    var flare=bell(f-95.,4.)
    var hit=exp(-recoil*8.)
    var power=1.-smoothstep(83.,94.,f)
    var seed=live*(8.4+5.9*smoothstep(21.,43.,f)-5.8*squeeze+.73*sin(f*.71))
    var size=lerpf(seed,156.+14.*flare+1.6*sin(age*2.7)-10.*hit,bloom)
    var rise=Vector2(0.,-40.*smoothstep(77.,83.,f))
    var foot=(center+rise).lerp(Vector2(0.,-156.),bloom)
    var field={"time":age,"decay":released,"rebound":recoil,"core":foot,"size":size,"mass":power,"arc":power,"spread":bloom,"shock":spark,"pulse":clampf(flare+hit,0.,1.),"life":live}
    for key in field:shell.material.set_shader_parameter(key,field[key])
    bolts.render(f,foot,size,upper,lower,live,bloom,hit,flare,released)
    refract(f,foot)