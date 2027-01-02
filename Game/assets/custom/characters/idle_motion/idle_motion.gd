extends Node2D

# The parent still controls the current pose, speed, facing and world transform.
# Only the drawing of the two loop poses changes.
class Rig:
    var root: Node2D
    var face: ShaderMaterial
    var blinks: PackedFloat32Array
    var surfaces: Array[ShaderMaterial] = []
    var shadows: Array[SubViewport] = []
    var clock := 0.0

    func _init(parent: Node2D, scene: PackedScene):
        root = scene.instantiate()
        # Give every mesh one visible-in-tree update to build its draw list.
        # An initially hidden flight rig would miss the first takeoff draw.
        root.modulate = Color.TRANSPARENT
        parent.add_child(root)
        blinks = root.get_meta("blinks")
        face = root.get_node("body").material
        for part in root.get_children():
            surfaces.append(part.material)

    # A caster uses the exact skinned geometry, with no viewport sampler of
    # its own. Only receiving layers darken, including along moving folds.
    func cast(sources: Array, receivers: Array, strength: float, margin: Vector2):
        var canvas: Vector2 = root.get_meta("canvas")
        var target := SubViewport.new()
        target.disable_3d = true
        target.transparent_bg = true
        target.render_target_update_mode = SubViewport.UPDATE_DISABLED
        target.size = Vector2i((canvas + margin) * 0.54)
        var proxy := Node2D.new()
        proxy.scale = Vector2(target.size) / (canvas + margin)
        proxy.position = margin * proxy.scale
        target.add_child(proxy)
        root.add_child(target)
        shadows.append(target)
        for key in sources:
            var original: MeshInstance2D = root.get_node(key)
            var caster := MeshInstance2D.new()
            caster.mesh = original.mesh
            caster.texture = original.texture
            caster.texture_filter = original.texture_filter
            var mat := ShaderMaterial.new()
            mat.shader = original.material.shader
            for param in [&"skin", &"palette", &"size_px", &"mai"]:
                mat.set_shader_parameter(param, original.material.get_shader_parameter(param))
            caster.material = mat
            surfaces.append(mat)
            proxy.add_child(caster)
        for key in receivers:
            var mat: ShaderMaterial = root.get_node(key).material
            mat.set_shader_parameter(&"blocker", target.get_texture())
            mat.set_shader_parameter(&"attenuation", strength)
            mat.set_shader_parameter(&"margin", margin)

    func display(enabled: bool):
        root.visible = enabled
        for target in shadows:
            target.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE if enabled else SubViewport.UPDATE_DISABLED

    func advance(seconds: float):
        clock = fposmod(clock + seconds, 12.0)
        var close := 0.0
        for event in blinks:
            var d := clock - event
            close = maxf(close, smoothstep(-0.082, -0.009, d) * (1.0 - smoothstep(0.036, 0.142, d)))
        # The packed matrices are sampled at 120 Hz, interpolated by the shader.
        var tick := minf(clock * 120.0, 1439.9998)
        for mat in surfaces:
            mat.set_shader_parameter(&"tick", tick)
        face.set_shader_parameter(&"lid", close)

var actor: AnimatedSprite2D
var ground: Rig
var flight: Rig
var active: Rig
var elapsed := 0.0

func setup(rest: PackedScene, air: PackedScene, base_scale: float, base_offset: Vector2):
    actor = get_parent()
    ground = Rig.new(self, rest)
    if air:
        var margin := Vector2(45.0, 0.0)
        ground.cast(["body", "reach", "bracer", "fist", "guard"], ["cape", "west", "east"], 0.26, margin)
        ground.cast(["guard"], ["body"], 0.185, margin)
        flight = Rig.new(self, air)
        flight.cast(["body", "left", "right", "nearleg", "farleg"], ["cape", "west", "east"], 0.245, margin)
        flight.cast(["body"], ["nearleg", "farleg"], 0.16, margin)
    else:
        var margin := Vector2(310.0, 0.0)
        ground.cast(["body", "rear", "guard"], ["silk"], 0.245, margin)
        ground.cast(["body", "rear", "guard", "silk"], ["silkFar"], 0.31, margin)
        ground.cast(["guard"], ["body"], 0.185, margin)
    # Activate the incoming layers as soon as the sprite changes pose.
    # A first show during frame_pre_draw can miss the canvas redraw queue.
    actor.animation_changed.connect(refresh)
    align_ground(base_scale, base_offset)
    refresh()
    RenderingServer.frame_post_draw.connect(finish_setup, CONNECT_ONE_SHOT)

func finish_setup():
    if ground != active:
        ground.display(false)
    if flight and flight != active:
        flight.display(false)

func align_ground(base_scale: float, base_offset: Vector2):
    if flight and actor.animation == &"aerial_loop":
        flight.root.position = actor.offset
    if actor.animation != &"idle_loop" or base_scale <= 0.0:
        return
    var art := ground.root
    var anchor: Vector2 = art.get_meta("anchor")
    art.scale = Vector2.ONE * (290.0 / (float(art.get_meta("height")) * base_scale))
    art.position = actor.offset - base_offset - anchor * art.scale

func _enter_tree():
    RenderingServer.frame_pre_draw.connect(refresh)

func _exit_tree():
    RenderingServer.frame_pre_draw.disconnect(refresh)
    if actor:
        RenderingServer.canvas_item_set_self_modulate(actor.get_canvas_item(), actor.self_modulate)

func _process(delta: float):
    if actor and actor.is_playing() and actor.is_visible_in_tree():
        elapsed += delta * actor.get_playing_speed()

func refresh():
    if not actor:
        return
    var wanted: Rig
    if actor.is_visible_in_tree():
        match actor.animation:
            &"idle_loop": wanted = ground
            &"aerial_loop": wanted = flight
    var changed := wanted != active
    if changed:
        if active:
            active.display(false)
        active = wanted
        if active:
            active.display(true)
        else:
            RenderingServer.canvas_item_set_self_modulate(actor.get_canvas_item(), actor.self_modulate)
    if active:
        # Keep the sprite's logical tint intact for combat scripts that save
        # and restore it. Hide only its own draw, never its children or effects.
        RenderingServer.canvas_item_set_self_modulate(actor.get_canvas_item(), Color.TRANSPARENT)
        active.root.modulate = actor.self_modulate
        if active == flight:
            active.root.position = actor.offset
        if changed or elapsed != 0.0:
            active.advance(elapsed)
    elapsed = 0.0
