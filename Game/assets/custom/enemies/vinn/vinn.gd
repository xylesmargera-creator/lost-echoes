extends Node2D
const BOUNDS=[
    [96,0,800,1516,4],   # rest, repaired behind both hands
    [170,222,352,450,2], # paired forearms from glove to folded cuff
    [240,144,394,310,2], # touch
    [70,146,238,342,2],  # beckon
    [184,286,360,486,2], # upper sleeve with restored backing
    [652,660,788,868,2], # relaxed hand
    [654,660,788,820,2], # fist
    [660,700,770,830,2], # opposition of thumb
    [660,730,770,850,2]  # curled fingers behind index
]
const Spring=preload("res://assets/custom/enemies/vinn/springs.gd")
const Strikes=preload("res://assets/custom/enemies/vinn/strikes.gd")
var mats=[]
var rig_nodes=[]
var ink_set=[]
var idle_mesh
var snap_mesh
var beckon_hand
var snap_hand
var idle_shader=preload("res://assets/custom/enemies/vinn/beckon.gdshader")
var snap_shader=preload("res://assets/custom/enemies/vinn/vinn.gdshader")
var inviting=false
var response=[]
var handles=Spring.CHANNELS
var world=Node2D.new()
var actor=Node2D.new()
var fist=preload("res://assets/custom/enemies/vinn/fist.gd").new()
var orbit=preload("res://assets/custom/enemies/vinn/orbit.gd").new()
var ward=preload("res://assets/custom/enemies/vinn/ward.gd").new()

var air=ColorRect.new()
var pressure=Strikes.new()
var dialogue=preload("res://assets/custom/enemies/vinn/speech.gd").new()
var snap_cast=preload("res://assets/custom/enemies/vinn/scatter.gd").new()
var orb=ColorRect.new()
var emissive=ColorRect.new()
var lens=ColorRect.new()
var core=ColorRect.new()
var sparks=preload("res://assets/custom/enemies/vinn/discharge.gd").new()
var keys_db
var shots={}
var feet=Vector2.ZERO
var scale_art=304./1483.
var contacts=[]
var orb_wrap=Node2D.new()
var well=ColorRect.new()
var forks=preload("res://assets/custom/enemies/vinn/well.gd").new()
var glass=ColorRect.new()
var overlay=preload("res://assets/custom/enemies/vinn/vinn_hud.gd").new()
const MIDDLE=Vector2(960,540)
const TOP=Vector2(960,172)

var mode="idle"
var elapsed=0.
var recovery_age=0.
var age_total=0.
var victim
var impact_age=10.
var well_t=-1.
var parked_age=0.
var pings=[]
var stack_i=0
var debuff_age=-100.
var release_age=-100.
var pressure_start=0.
func mesh_for(part:int)->ArrayMesh:
    # Full size in bind coordinates, local meshes over the two overlays.
    var b=[80,194,214,330,2] if part in [3,9] else BOUNDS[3 if part==13 else part]
    var step=b[4]
    var bounds=Rect2i(b[0],b[1],b[2]-b[0],b[3]-b[1])
    var verts=PackedVector3Array()
    var uv=PackedVector2Array()
    var indices=PackedInt32Array()
    var cols=int(bounds.size.x/step)+1
    for y in range(bounds.position.y,bounds.end.y+1,step):
        for x in range(bounds.position.x,bounds.end.x+1,step):
            var k=verts.size()
            verts.append(Vector3(x,y,0.0))
            uv.append(Vector2(x/1037.0,y/1516.0))
            if x<bounds.end.x and y<bounds.end.y:
                indices.append_array(PackedInt32Array([k,k+1,k+cols,k+1,k+cols+1,k+cols]))
    if part in [1,2]:
        var binding=ARM if part==1 else HAND
        verts.clear()
        uv.clear()
        indices.clear()
        for i in binding.a.size():
            verts.append(Vector3(binding.a[i][0],binding.a[i][1],0))
            uv.append(Vector2(binding.b[i][0]/1037.0,binding.b[i][1]/1516.0))
        for tri in binding.tri:indices.append_array(PackedInt32Array(tri))
    var arrays=[]
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX]=verts
    arrays[Mesh.ARRAY_TEX_UV]=uv
    arrays[Mesh.ARRAY_INDEX]=indices
    var mesh=ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
    return mesh


func point(p):
    return Vector2(p[0],p[1])
func ground(p):
    return feet+p*scale_art

var restoration=preload("res://assets/custom/enemies/vinn/diamond_heal.gd").new()
var diamond=preload("res://assets/custom/enemies/vinn/diamond.gd").new()
var amplified=false
var mass_cast=preload("res://assets/custom/enemies/vinn/mass_cast.gd").new()
var mass_cards=preload("res://assets/custom/enemies/vinn/mass_cards.gd").new()
var mass_layer
var mass_sky
var mass_live=false
var mass_age=0.
var mass_intent

func begin_mass(layer):
    begin("mass",0)
    mass_layer=layer
    # The lifted pose crosses the intent line. Restore only a visible
    # telegraph and only after her boots have touched down again.
    var intent=world.get_parent().get_parent().get_node_or_null("%Intents")
    if is_instance_valid(intent) and intent.visible:
        mass_intent=intent
        intent.hide()
    fist.level=0
    fist.entering=false
    ward.age=-1.
    ward.held=false
    ward.drawing=false

func ignite_mass():
    if mode!="mass" or not is_instance_valid(mass_layer):return
    open_sky()

func open_sky():
    mass_sky=preload("res://assets/custom/enemies/vinn/mass_sky.gd").new()
    mass_layer.add_child(mass_sky)
    mass_sky.setup(get_parent().get_node("%CombatSceneContainer"),get_parent().get_node("%BackCombatVfxContainer"))
    mass_cards.start(mass_sky)
    mass_age=0.
    mass_live=true

var shift_age:float:
    get:return mass_sky.shift_age if is_instance_valid(mass_sky) else 10.

func shift_mass(blue):
    if mass_live:mass_sky.reverse_field(blue)

func absorb(origin,index,count,initial):
    if mass_live:mass_cards.add_card(origin,index,count,initial)

func finish_mass(charges):
    if mode!="mass":return
    if is_instance_valid(mass_intent):mass_intent.show()
    mass_intent=null
    mass_cast.finish(ward)
    fist.level=charges
    mode="idle"

func stop_mass():
    mass_live=false
    if is_instance_valid(mass_sky):mass_sky.close()
    if is_instance_valid(mass_cards):
        mass_cards.cards.clear()
        mass_cards.hide()

func _exit_tree():
    if is_instance_valid(mass_sky) and not mass_sky.is_queued_for_deletion():
        mass_sky.queue_free()

func setup(body,hero):
    victim=hero
    body.get_parent().add_child(world)
    world.position=body.position
    # Respect the combat layer order. Only the internal paper-doll parts are sorted.
    world.z_index=body.z_index
    var tex=[]
    for i in 13:tex.append(load("res://assets/custom/enemies/vinn/art/layer_%02d.png"%i))
    air.size=Vector2(1920,1080)
    air.material=ShaderMaterial.new()
    air.material.shader=load("res://assets/custom/enemies/vinn/gravity.gdshader")
    air.z_index=1
    add_child(air)
    ink_set=tex
    # The pressure column draws behind her. Only the near arcs pass in front.
    world.add_child(restoration)
    world.add_child(actor)
    actor.z_index=0
    actor.scale=body.scale
    scale_art=body.scale.x
    feet=(body.offset+Vector2(429,1494))*actor.scale
    restoration.prepare(feet,scale_art/(304./1483.))
    world.add_child(orbit)
    world.move_child(orbit,actor.get_index())
    orbit.prepare(feet,scale_art/(304./1483.),get_parent().get_node("%BackCombatVfxContainer"))
    actor.position=body.offset*actor.scale
    response=Spring.cache()
    for part in 10:
        var mat=ShaderMaterial.new()
        mat.shader=load("res://assets/custom/enemies/vinn/vinn.gdshader")
        mat.set_shader_parameter("piece",part)
        mat.set_shader_parameter("shut",tex[9])
        mat.set_shader_parameter("other_arm",tex[3] if part==2 else tex[10])
        mats.append(mat)
        var drawing=MeshInstance2D.new()
        drawing.mesh=mesh_for(part)
        drawing.texture=tex[11 if part==3 else (12 if part==9 else part)]
        drawing.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
        drawing.material=mat
        actor.add_child(drawing)
        rig_nodes.append(drawing)
    for part in [0,4,1,2,3,6,9,8,7,5]:actor.move_child(rig_nodes[part],-1)
    idle_mesh=mesh_for(13)
    snap_mesh=rig_nodes[3].mesh
    beckon_hand=tex[3]
    snap_hand=rig_nodes[3].texture
    add_child(pressure)
    pressure.z_index=3
    var copy=BackBufferCopy.new()
    copy.copy_mode=BackBufferCopy.COPY_MODE_VIEWPORT
    copy.z_index=1
    add_child(copy)
    lens.set_meta("buffer",copy)
    world.add_child(snap_cast)
    for node in [emissive,orb]:
        node.size=Vector2(410,410)
        node.position=-node.size*0.5
        node.material=ShaderMaterial.new()
        node.material.shader=load("res://assets/custom/enemies/vinn/orb.gdshader")
        node.material.set_shader_parameter("light_only",node==emissive)
        node.z_index=5 if node==emissive else 17
        snap_cast.add_child(node)
    add_child(dialogue)
    dialogue.z_index=27
    dialogue.prepare()
    pressure.hide()
    snap_cast.hide()
    dialogue.hide()
    air.hide()
    keys_db=POSES
    contacts=range(101,174,8)
    var grid=ArrayMesh.new()
    var vertices=PackedVector3Array()
    var uv=PackedVector2Array()
    var indices=PackedInt32Array()
    for y in range(0,1521,8):
        for x in range(0,1041,8):
            var k=vertices.size()
            vertices.append(Vector3(mini(1037,x),mini(1516,y),0))
            uv.append(Vector2(mini(1037,x)/1037.,mini(1516,y)/1516.))
            if x<1040 and y<1520:
                indices.append_array(PackedInt32Array([k,k+1,k+131,k+1,k+132,k+131]))
    var arrays=[]
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX]=vertices
    arrays[Mesh.ARRAY_TEX_UV]=uv
    arrays[Mesh.ARRAY_INDEX]=indices
    grid.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
    for name in keys_db:
        var db=keys_db[name]
        var sprite=MeshInstance2D.new()
        sprite.position=feet
        sprite.scale=Vector2.ONE*scale_art
        sprite.mesh=grid
        sprite.z_index=0
        sprite.texture=load("res://assets/custom/enemies/vinn/"+db.image)
        sprite.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
        sprite.material=ShaderMaterial.new()
        sprite.material.shader=load("res://assets/custom/enemies/vinn/body.gdshader")
        sprite.material.set_shader_parameter("center",point(db.origin))
        sprite.material.set_shader_parameter("hair",point(db.hair))
        sprite.material.set_shader_parameter("palm",point(db.hand))
        sprite.material.set_shader_parameter("boots",Vector4(db.boots[0],db.boots[1],db.boots[2],db.boots[3]))
        world.add_child(sprite)
        sprite.hide()
        shots[name]=sprite
    world.add_child(fist)
    fist.prepare(body,get_parent().get_node("%BackCombatVfxContainer"))
    world.add_child(diamond)
    world.add_child(mass_cast)
    mass_cast.prepare(get_parent().get_node("%BackCombatVfxContainer"))
    add_child(mass_cards)
    world.add_child(ward)
    ward.prepare(feet,scale_art/(304./1483.),get_parent().get_node_or_null("%BackCombatVfxContainer"))
    lens.size=Vector2(1920,1080)
    lens.material=ShaderMaterial.new()
    lens.material.shader=load("res://assets/custom/enemies/vinn/lens.gdshader")
    lens.z_index=2
    add_child(lens)
    core.size=Vector2(410,410)
    core.material=ShaderMaterial.new()
    core.material.shader=load("res://assets/custom/enemies/vinn/horizon.gdshader")
    core.z_index=9
    add_child(core)
    sparks.z_index=10
    add_child(sparks)
    glass.size=Vector2(1920,1080)
    glass.z_index=2
    glass.material=ShaderMaterial.new()
    glass.material.shader=load("res://assets/custom/enemies/vinn/lens.gdshader")
    add_child(glass)
    add_child(orb_wrap)
    orb_wrap.z_index=15
    well.size=Vector2(410,410)
    well.position=-well.size*.5
    well.material=ShaderMaterial.new()
    well.material.shader=load("res://assets/custom/enemies/vinn/horizon.gdshader")
    orb_wrap.add_child(well)
    orb_wrap.add_child(forks)
    add_child(overlay)
    overlay.z_index=20
    overlay.setup()
    for n in [lens,core,sparks,glass,orb_wrap]:n.hide()
    for c in [lens,core,air,emissive,orb,well,glass]:c.mouse_filter=Control.MOUSE_FILTER_IGNORE
    rig_time(0,11.0,-2.)
func begin(act,n):
    mode=act
    elapsed=0.
    amplified=mode=="attack" and n!=0
    if mode=="rage":
        dialogue.pin_diamond(get_global_transform_with_canvas().affine_inverse()*diamond.mouth())
    elif mode=="dialogue":
        # The world camera has settled. Project the resting mouth just once
        # into the unscaled dialogue layer so breathing cannot move the text.
        var mouth=actor.get_global_transform_with_canvas()*Vector2(404.,227.)
        dialogue.pin(get_global_transform_with_canvas().affine_inverse()*mouth,n!=0)
    elif mode=="broken":
        recovery_age=0.
        # Register the mouth once so the speech stays fixed while Vinn exhales.
        dialogue.pin_reply(get_global_transform_with_canvas().affine_inverse()*fist.knee_mouth())
    else:dialogue.hide()
    if mode=="passive":pressure_start=age_total
    if mode=="ward":ward.cast()
    if mode=="charge":fist.entering=true
    if mode=="capture":
        well_t=0.
        parked_age=0.
        overlay.gap=clampf(floor(42./maxi(1,n-1)),1.,10.)
        overlay.amount=n
        overlay.turns=3
        pings.clear()
        for j in n:
            pings.append(180.+overlay.gap*j)
            pings.append(782.+overlay.gap*j)
    if mode=="release":
        parked_age+=well_t-765.
        well_t=765.
        overlay.turns=0
    if mode=="dead":
        fist.finish()
        world.hide()
        hide()
# A continued fight resumes settled effects without replaying casts or hits.
func resume_fight(pressure,warded,charges,turns,held,holes,prepared):
    begin("idle",0)
    if pressure>0:
        stack(pressure)
        debuff_age=2.
    if warded:
        ward.guard(true)
        ward.age=4.
    charge_level(charges)
    if turns>0:
        well_t=360.
        overlay.turns=turns
        overlay.amount=held
    if holes>0:
        orbit.deploy(holes)
        orbit.guarded=prepared
        orbit.advance(1.2)

func resume_mass(layer,blue,lost):
    mass_layer=layer
    open_sky()
    mass_age=8.
    mass_sky.age=mass_age
    mass_sky.blue=blue
    mass_sky.tick(0.)
    mass_cards.swallowed=lost

func hold(turns,n):
    overlay.turns=turns
    overlay.amount=n
    pings.append(well_t)
func register_pose(path,origin,scale_factor,shift):
    if path.get_file()=="super_release.png":
        mass_cast.register_pose(path,origin,scale_factor,shift)
    elif path.get_file().begins_with("diamond_"):
        diamond.register_pose(path,origin,scale_factor,shift)
    elif path.get_file().begins_with("fist_"):
        fist.register_pose(path,origin,scale_factor,shift)
    else:ward.register_pose(path,origin,scale_factor,shift)
var in_counter=false
func counter_prompt(active):
    in_counter=active
    overlay.visible=not active
func charge_level(value):
    if not is_instance_valid(fist):return
    fist.level=value
    fist.entering=false
func focus_pair(camera:Callable):
    fist.begin_focus(victim,camera)
func feed(pile,on):
    fist.feed(pile,on)
func fed():
    fist.flash=1.
func diamond_heal(amount):
    if mode!="dead":restoration.start(amount)
func diamond_gained(title):
    if mode!="dead":restoration.reveal_title(title)
func finish_diamond():
    diamond.hide()
    if mode=="rage":
        dialogue.hide()
        mode="idle"
func finish_recovery():
    if mode!="broken":return
    dialogue.hide()
    mode="idle"
func finish_punch():
    fist.finish()
    overlay.modulate.a=1.
    if mode=="punch":mode="idle"
func orbit_start(count):
    orbit.deploy(count)
func orbit_guard(ready):
    orbit.guarded=ready
func orbit_collapse(safe,armed):
    orbit.collapse(safe,armed)
func orbit_stop():
    # The Mirror shatter can free the actor before combat clears its powers.
    if is_instance_valid(orbit):orbit.stop()
func guard(on):
    ward.guard(on)
func deflect()->bool:
    return ward.deflect()
func hurt():
    impact_age=0.
func stack(n):
    if n==0:
        release_age=0.
    else:
        release_age=-100.
        stack_i=n
        debuff_age=0.
func rig_time(i,cycle,clk):
    var invite=mode=="ward" or (mode=="passive" and elapsed>=4.36) or mode=="idle" or (mode=="attack" and elapsed>=3.55)
    if inviting!=invite:
        inviting=invite
        for part in 9:
            mats[part].shader=idle_shader if inviting else snap_shader
            mats[part].set_shader_parameter("piece",part)
            mats[part].set_shader_parameter("shut",ink_set[9])
            mats[part].set_shader_parameter("other_arm",ink_set[3] if part==2 else ink_set[10])
        rig_nodes[3].mesh=idle_mesh if inviting else snap_mesh
        rig_nodes[3].texture=beckon_hand if inviting else snap_hand
        rig_nodes[9].visible=not inviting
    var sheet=Spring.sample(response,cycle)
    for sh in mats:
        sh.set_shader_parameter("sec",cycle)
        if not inviting:sh.set_shader_parameter("clock",clk)
        for k in handles.size():sh.set_shader_parameter(handles[k],sheet[k])
func wave(f,a,b,c,d):
    return smoothstep(a,b,f)*(1.-smoothstep(c,d,f))
func dot_at(f,x,width):
    var dx=(f-x)/width
    return exp(-dx*dx)
func pose_name(f):
    if f<39:return ""
    if f<62:return "attack_01"
    if f<68:return "extension"
    if f<190:return "attack_02"
    if f<196:return "extension"
    if f<204:return "attack_01"
    return ""
func normal(i,focus):
    var f=float(i)
    var key=pose_name(i)
    var z=1.56 if amplified else 1.
    actor.visible=key.is_empty()
    for name in shots:shots[name].visible=key==name
    var count=0
    var pulse=0.
    for c in contacts:
        if i>=c:
            count+=1
            pulse+=dot_at(f,c+.44,2.38)
    var finish=dot_at(f,179.5,3.)
    var strength=wave(f,68.,81.,174.,188.)
    var acting=wave(f,67.,76.,178.,191.)
    var hand=feet
    if not key.is_empty():
        var db=keys_db[key]
        var sh=shots[key].material
        var motion=Vector2.ZERO
        var hair_offset=Vector2.ZERO
        var bend=0.
        var tilt=0.
        if key=="attack_01":
            var load_up=wave(f,37.,55.,56.,63.)
            motion=Vector2(15.,7.)*load_up-Vector2(19.,2.)*smoothstep(56.,63.,f)
            if i>=196:motion=Vector2(-16.,2.)*(1.-smoothstep(196.,204.,f))
            hair_offset=Vector2(-8.,3.)*load_up
            bend=-7.*load_up
            tilt=.018*load_up
        elif key=="extension":
            var u=(f-62.)/6. if i<68 else 1.-(f-190.)/6.
            motion=Vector2(35.-u*84.,7.-u*12.)
            hair_offset=Vector2(25.*u,3.)
            bend=-8.*u
        elif key=="attack_02":
            var release=dot_at(f,70.2,4.7)
            var slow=sin((f-70.)*.113)
            motion=Vector2(-18.*release+2.1*pulse+12.*smoothstep(176.,191.,f),2.6*slow-3.*release)
            bend=-11.*release
            hair_offset=Vector2(21.*dot_at(f,75.,6.)+4.*pulse+6.*slow,-7.*release-4.*slow)
            tilt=-.011*release
        var pivot=Vector2(db.origin[0],630)
        hand=ground(pivot+(point(db.hand)-pivot).rotated(tilt)-point(db.origin)+motion)
        sh.set_shader_parameter("motion",motion)
        sh.set_shader_parameter("trail",hair_offset)
        sh.set_shader_parameter("tilt",tilt)
        sh.set_shader_parameter("bend",bend)
        sh.set_shader_parameter("charge",acting*(.36+.19*pulse+.52*dot_at(f,101.,3.)))
        sh.set_shader_parameter("impact",0.)
    # Aim at her chest in the active native Mai pose, near the centre of mass.
    var target=focus+Vector2(-16,-151)
    # The entire visible cast shares one target-space origin. No hand-to-target path.
    var is_live=f>=69 and f<190
    var burst=dot_at(f,102.,3.2)
    var pull=smoothstep(68.,100.,f)
    var inflow=wave(f,68.,77.,96.,102.)
    var seed=10.4*smoothstep(78.,98.,f)
    var grow=smoothstep(99.,103.,f)
    var live=1.-smoothstep(174.,185.,f)
    var radius=lerpf(seed,52.8+1.6*count/10.+1.9*pulse,grow)
    radius=(radius+11.5*dot_at(f,103.,2.8)-3.*dot_at(f,108.,3.1))*live
    lens.visible=is_live
    core.visible=is_live
    sparks.visible=is_live
    if is_live:
        var anchor=target
        var v={"origin":anchor,"mag":z,"age":f-69.,"strength":strength,"pressure":pulse,"pull":pull,"flash":burst,"fade":live}
        for id in v:lens.material.set_shader_parameter(id,v[id])
        core.scale=Vector2.ONE*z
        core.position=target-core.size*.5*z
        sparks.scale=Vector2.ONE*z
        var a={"age":f-69.,"bloom":burst,"power":strength,"pulse":pulse,"radius":radius,"swallow":inflow}
        for id in a:core.material.set_shader_parameter(id,a[id])
        sparks.position=target
        sparks.play(i,radius,pulse,strength)
        # Undoing the half-size offset on a shaken canvas can lose a float ULP.
        assert(sparks.position==target and (core.position+core.size*.5*z).distance_to(target)<.001)

func pool(t):
    var i=roundi(t)
    var slide=smoothstep(240.,282.,t)
    var small=smoothstep(222.,254.,t)
    var expel=wave(t,764.,783.,823.,858.)
    var closing=1.-smoothstep(836.,866.,t)
    var center=MIDDLE.lerp(TOP,slide)+Vector2(0.,39.*smoothstep(765.,781.,t))
    var energy=0.
    for at in pings:energy=maxf(energy,dot_at(t,at,4.3))
    var age=t-94.+parked_age
    var inside=smoothstep(-1.,8.,age)
    var life=inside*closing
    var cast=69.+clampf(age,0.,18.)*32./18.+maxf(0.,age-18.)
    var rise=smoothstep(98.,103.,cast)
    var amp=lerpf(2.02,.87,small)+expel*.22+.08*energy
    amp*=1.-.84*smoothstep(841.,866.,t)
    var rad=lerpf(12.*smoothstep(71.,98.,cast),54.+.96*sin(.13*age)+2.4*energy,rise)+10.*dot_at(cast,103.,2.8)
    var flare=dot_at(cast,102.,3.2)+.55*dot_at(t,779.,4.7)
    var pulse=.14+.74*energy+.10*sin(.159*age)
    glass.visible=t>=94. and t<277.
    orb_wrap.visible=t>=94. and t<866. and not in_counter
    orb_wrap.position=center
    orb_wrap.scale=Vector2.ONE*amp
    orb_wrap.modulate.a=life*overlay.modulate.a
    if glass.visible:
        var v={"origin":center,"mag":amp,"age":cast-69.,"strength":life*(1.-smoothstep(223.,274.,t)),"pressure":pulse,"pull":rise,"flash":flare,"fade":closing}
        for id in v:glass.material.set_shader_parameter(id,v[id])
    if orb_wrap.visible:
        var a={"age":cast-69.,"bloom":flare,"power":life,"pulse":pulse,"radius":rad,"swallow":inside*(1.-rise)}
        for id in a:well.material.set_shader_parameter(id,a[id])
        forks.play(cast,rad,pulse,life*(1.-small*.22))
    overlay.frame_at(t,center,world.get_global_transform_with_canvas().origin+Vector2(-63,-250))
func gravity(t,player):
    var i=maxi(stack_i,1)
    var since=release_age
    var dt=debuff_age if stack_i else t-2.965
    var next=i
    var charge=smoothstep(-.25,-.01,dt) if dt<0. else 0.
    var hit=smoothstep(-0.047,0.025,dt)*exp(-max(0.0,dt-0.037)*5.35)
    var lock=smoothstep(-0.06,0.04,dt)
    var phase=(i-1+lock)/4.0
    var lifted=smoothstep(-0.02,0.18,since)
    var freed=smoothstep(0.0,0.08,since)*exp(-max(0.0,since-0.08)*4.3)
    var weight=(0.2*smoothstep(0.0,0.25,phase)+phase*0.57)*(1.0-lifted)
    var boss=world.get_global_transform_with_canvas().origin
    var k=fist.magnification
    pressure.scale=Vector2.ONE*k
    pressure.position=player
    pressure.visible=weight>.001 or hit>.001 or freed>.01
    air.visible=pressure.visible or charge>0.
    var vals={"foot":player,"caster":boss,"sec":t,"strike":hit,"pull":charge,"power":weight,"release_wave":freed,"mag":k,"progress":phase}
    for key in vals:air.material.set_shader_parameter(key,vals[key])
    pressure.set_time(t,i,dt,since,hit,weight,charge,freed,next)
func _process(delta):
    if mode=="dead" or not is_instance_valid(world):return
    if not is_instance_valid(victim):return
    var fist_delta=delta
    if mode=="broken":
        recovery_age+=delta
        var next_time=fist.recovery_time(recovery_age)
        fist_delta=next_time-elapsed
        elapsed=next_time
    else:
        elapsed+=delta
    age_total+=delta
    if restoration.visible:restoration.advance(delta)
    orbit.advance(delta)
    impact_age+=delta
    if debuff_age>=0.:debuff_age+=delta
    if release_age>=0.:release_age+=delta
    if mode=="punch":
        fist.contract(elapsed)
        # Keep the held cards and turns intact while the hit number crosses the HUD.
        overlay.modulate.a=1.-smoothstep(.31,.74,fist.focus_weight)
    var player=victim.get_global_transform_with_canvas().origin
    var i=roundi(elapsed*60.)
    var t=elapsed
    var cycle=fposmod(age_total+11.61,12.)
    var clk=-2.
    # Stay on the glasses side of the rig until the camera is home.
    if mode=="opening":cycle=11.+.45*sin(elapsed*1.35)
    if mode=="dialogue":cycle=fposmod(11.+elapsed*.71,12.)
    if mode=="pullback":cycle=1.53+minf(.48,elapsed*1.05)
    if mode=="passive":
        if t<4.36:
            cycle=fposmod(t+2.01,12.)
            clk=t
        else:cycle=fposmod(t-2.66+0.14*smoothstep(4.36,5.1,t),12.)
    if mode=="orbit" or mode=="capture":
        cycle=fposmod(elapsed+2.01+1.65*smoothstep(2.,4.49,elapsed),12.)
        clk=elapsed
    if mode=="attack":
        cycle=fposmod(11.45+1.69*sin(i*TAU/240.),12.) if i<240 else fposmod(11.45+i/60.-4.,12.)
    if mode=="ward":cycle=fposmod(10.32+elapsed,12.)
    rig_time(i,cycle,clk)
    if mode=="mass":mass_cast.set_cast(t*60.,ward)
    else:ward.tick(delta)
    if mass_live:
        mass_age+=delta
        mass_sky.tick(delta)
        mass_cards.advance(delta)
    if mode in ["dialogue","broken","rage"]:dialogue.tick(elapsed)
    diamond.visible=mode=="rage" and i>=8 and i<162
    if diamond.visible:diamond.pose(60.*t)
    snap_cast.position=Vector2(-321.,-1434.)*actor.scale
    snap_cast.scale=Vector2(.86,.86)
    snap_cast.visible=mode=="passive" and t>=1.51 and t<=3.24
    if snap_cast.visible:
        snap_cast.tick(t)
        for node in [orb,emissive]:node.material.set_shader_parameter("sec",t)
    if mode=="passive" or stack_i>0:gravity(age_total-pressure_start,player)
    normal(i if mode=="attack" else 0,player)
    fist.tick(fist_delta,mode,elapsed,age_total,player,impact_age<.34 or diamond.visible)
    if ward.drawing or fist.drawing or mass_cast.drawing or diamond.visible:actor.hide()
    lens.get_meta("buffer").visible=lens.visible or (well_t>=92. and well_t<278.)
    if impact_age<.34 and not diamond.visible and not mass_cast.drawing and not ward.drawing and not fist.drawing and not (mode=="attack" and i<204):
        actor.hide()
        var hit=shots["hurt"]
        hit.show()
        var sh=hit.material
        var impulse=exp(-impact_age*5.2)
        sh.set_shader_parameter("motion",Vector2(36.,-11.)*sin(impact_age*13.)*impulse)
        sh.set_shader_parameter("trail",Vector2(-36.,-10.)*impulse)
        sh.set_shader_parameter("impact",impulse*.78)
    if well_t>=0:
        well_t+=delta*60.
        if well_t>=660. and well_t<765.:
            well_t-=300.
            parked_age+=300.
        pool(well_t)
        if well_t>900.:well_t=-1.
    else:overlay.frame_at(-1.,Vector2.ZERO,Vector2.ZERO)


# Registration data from Vinnâ€™s approved idle and cast studies.
const ARM={"a":[[294.0,272.0],[244.0,424.0],[271.0,265.0],[281.0,268.0],[294.0,277.0],[310.0,274.0],[315.0,277.0],[257.0,294.0],[263.0,303.0],[276.0,309.0],[296.0,313.0],[309.0,310.0],[257.0,316.0],[294.0,321.0],[249.0,334.0],[291.0,338.0],[244.0,342.0],[231.0,379.0],[248.0,378.0],[265.0,373.0],[286.0,361.0],[292.0,347.0],[296.0,356.0],[205.0,365.0],[213.0,379.0],[210.0,402.0],[218.0,410.0],[232.0,418.0],[257.0,415.0],[283.0,404.0],[300.0,385.0],[296.0,370.0],[218.0,354.0],[233.0,394.0],[257.0,397.0],[286.0,289.0],[268.0,367.0],[220.0,385.0],[265.0,284.0],[311.0,291.0],[235.0,345.0],[171.0,224.0],[334.0,224.0],[350.0,269.0],[328.0,364.0],[336.0,446.0],[177.0,450.0],[170.0,334.0]],"b":[[184.0,304.0],[257.0,462.0],[163.0,310.0],[168.0,310.0],[185.0,310.0],[199.0,298.0],[202.0,300.0],[176.0,345.0],[190.0,350.0],[207.0,347.0],[223.0,334.0],[227.0,323.0],[196.0,363.0],[232.0,348.0],[207.0,385.0],[246.0,365.0],[211.0,397.0],[224.0,426.0],[240.0,419.0],[255.0,407.0],[267.0,390.0],[250.0,370.0],[272.0,382.0],[202.0,414.0],[207.0,427.0],[223.0,450.0],[228.0,456.0],[237.0,460.0],[268.0,446.0],[287.0,426.0],[294.0,401.0],[281.0,392.0],[204.0,406.0],[228.0,442.0],[257.0,432.0],[198.0,325.0],[249.0,398.0],[217.0,433.0],[171.0,333.0],[211.0,310.0],[207.0,400.0],[66.58217466020933,366.2098109670364],[173.69973441649742,241.96719262615215],[218.51445086705203,259.34393063583815],[276.46820809248555,338.5433526011561],[344.2279331354476,386.33291673176063],[242.78792376191223,510.1552882362131],[149.76972348070615,439.2599593813467]],"tri":[[42,2,41],[44,43,45],[30,44,45],[11,43,44],[13,11,44],[11,13,10],[47,25,46],[7,47,41],[7,12,47],[12,7,8],[43,5,42],[6,5,43],[5,0,42],[39,11,10],[39,6,43],[11,39,43],[39,5,6],[46,1,45],[15,13,44],[21,15,44],[12,15,14],[22,21,44],[3,2,42],[0,3,42],[7,38,8],[3,38,2],[2,38,41],[38,7,41],[35,39,10],[38,35,8],[27,1,46],[1,28,45],[27,28,1],[30,31,44],[31,22,44],[36,16,14],[15,36,14],[36,15,21],[9,35,10],[35,9,8],[13,9,10],[9,12,8],[15,9,13],[9,15,12],[35,4,39],[5,4,0],[39,4,5],[4,3,0],[4,38,3],[4,35,38],[25,26,46],[26,27,46],[31,29,19],[29,31,30],[29,30,45],[28,29,45],[34,28,27],[29,34,19],[34,29,28],[24,25,47],[23,24,47],[24,32,17],[32,24,23],[32,23,47],[12,32,47],[31,20,22],[22,20,21],[20,36,21],[20,31,19],[36,20,19],[26,33,27],[33,34,27],[33,26,25],[34,18,19],[18,36,19],[18,33,17],[33,18,34],[36,18,16],[32,40,17],[40,18,17],[18,40,16],[16,40,14],[40,12,14],[40,32,12],[37,24,17],[33,37,17],[24,37,25],[37,33,25]]}
const HAND={"a":[[294.0,272.0],[275.0,263.0],[307.0,275.0],[282.0,258.0],[297.0,222.0],[307.0,208.0],[323.0,199.0],[341.0,186.0],[347.0,183.0],[359.0,183.0],[368.0,183.0],[379.0,184.0],[380.0,190.0],[371.0,194.0],[358.0,194.0],[352.0,196.0],[354.0,205.0],[325.0,209.0],[333.0,219.0],[335.0,240.0],[344.0,230.0],[361.0,207.0],[363.0,212.0],[353.0,228.0],[341.0,251.0],[324.0,262.0],[307.0,250.0],[317.0,238.0],[306.0,215.0],[316.0,215.0],[244.0,127.0],[401.0,128.0],[419.0,215.0],[415.0,291.0],[259.0,307.0],[245.0,228.0]],"b":[[184.0,304.0],[163.0,305.0],[199.0,296.0],[156.0,297.0],[127.0,275.0],[112.0,264.0],[112.0,245.0],[98.0,228.0],[99.0,220.0],[106.0,199.0],[115.0,192.0],[130.0,182.0],[133.0,187.0],[127.0,197.0],[120.0,204.0],[115.0,226.0],[127.0,245.0],[128.0,255.0],[146.0,253.0],[167.0,265.0],[165.0,251.0],[151.0,231.0],[162.0,234.0],[175.0,243.0],[181.0,267.0],[193.0,279.0],[176.0,282.0],[156.0,272.0],[119.0,266.0],[140.0,263.0],[30.753067483052405,297.64565706417153],[88.96977843992126,151.83477075809222],[176.53941653803835,166.82004630993964],[245.84015140624,198.27490518304887],[203.8162661033718,349.35764100700516],[125.15458166950539,333.5671564664086]],"tri":[[34,2,33],[2,25,33],[5,6,17],[5,35,30],[23,32,33],[2,26,25],[35,1,34],[3,1,35],[0,26,2],[26,0,3],[0,1,3],[0,2,34],[1,0,34],[22,18,21],[23,22,32],[4,3,35],[5,4,35],[26,24,25],[19,24,26],[25,24,33],[24,23,33],[20,19,18],[20,22,23],[22,20,18],[24,20,23],[20,24,19],[18,16,21],[16,15,21],[16,18,17],[6,16,17],[15,16,6],[31,8,30],[22,12,32],[12,22,21],[28,5,17],[28,4,5],[28,29,4],[18,29,17],[29,28,17],[7,15,6],[7,8,15],[8,7,30],[7,5,30],[5,7,6],[13,12,21],[19,27,18],[27,29,18],[27,19,26],[29,27,4],[27,26,3],[4,27,3],[13,11,12],[32,11,31],[12,11,32],[9,8,31],[15,14,21],[14,13,21],[8,14,15],[9,14,8],[10,11,13],[14,10,13],[10,14,9],[11,10,31],[10,9,31]]}
const POSES={"attack_01":{"image":"art/attack_01.png","origin":[451,1500],"hand":[289,335],"boots":[224.5,1495,638.5,1502],"hair":[540,180]},"extension":{"image":"art/extension.png","origin":[512,1500],"hand":[162,309],"boots":[275,1494,698,1502],"hair":[590,185]},"attack_02":{"image":"art/attack_02.png","origin":[619,1497],"hand":[76,283],"boots":[337,1493,870,1498],"hair":[688,170]},"hurt":{"image":"art/hurt.png","origin":[442,1498],"hand":[477,371],"boots":[184.5,1492,658.5,1500],"hair":[694,200]}}
