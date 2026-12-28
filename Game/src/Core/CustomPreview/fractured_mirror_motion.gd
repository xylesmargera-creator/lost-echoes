extends Node2D

@export var void_plate: Texture2D

const DISTANCE_SHADER := preload("res://shaders/custom/fractured_mirror_distance.gdshader")
const GLASS_SHADER := preload("res://shaders/custom/fractured_mirror_glass.gdshader")
const SHARDS := [
        {"points": [[549, 21], [591, 56], [599, 94], [582, 136], [542, 148], [551, 96]],
         "amplitude": Vector2(5, 8), "phase": 4.46, "tilt": 2.25, "period": 10.7, "rim": [3, 4]},
        {"points": [[851, 158], [898, 166], [922, 175], [967, 205], [1030, 254], [1058, 284], [983, 274], [906, 254], [888, 246]],
         "amplitude": Vector2(8, 9), "phase": 2.61, "tilt": 1.8, "period": 12.2, "rim": [3, 4]},
        {"points": [[1066, 386], [1084, 394], [1113, 428], [1081, 422], [1068, 417]],
         "amplitude": Vector2(4, 6), "phase": 3.0, "tilt": 2.6, "period": 10.6, "rim": [1, 2]},
        {"points": [[1282, 441], [1320, 383], [1358, 352], [1357, 391], [1336, 417], [1304, 432]],
         "amplitude": Vector2(5, 8), "phase": 0.73, "tilt": 2.1, "period": 11.8, "rim": [1, 2]},
        {"points": [[1101, 253], [1127, 247], [1154, 222], [1145, 219], [1116, 232], [1084, 249], [1053, 255]],
         "amplitude": Vector2(4, 7), "phase": 1.87, "tilt": 1.8, "period": 12.9, "rim": [1, 2]},
        {"points": [[598, 445], [673, 433], [720, 454], [767, 477], [767, 533], [713, 511], [650, 478]],
         "amplitude": Vector2(8, 10), "phase": 5.44, "tilt": 1.7, "period": 12.8, "rim": [2, 3]},
        {"points": [[888, 624], [943, 656], [1029, 686], [1092, 716], [1159, 751], [1025, 747], [955, 738], [922, 701]],
         "amplitude": Vector2(9, 9), "phase": 3.41, "tilt": 1.25, "period": 16.2, "rim": [2, 3]},
        {"points": [[594, 138], [687, 138], [716, 141], [763, 152], [809, 169], [926, 283], [850, 267], [823, 259], [770, 245], [715, 232], [680, 223], [648, 214], [623, 202], [604, 181]],
         "amplitude": Vector2(11, 13), "phase": 1.44, "tilt": 1.6, "period": 11.6, "rim": [3, 4]},
        {"points": [[824, 280], [862, 295], [900, 309], [944, 327], [982, 342], [1019, 352], [1067, 363], [1094, 375], [1042, 373], [1012, 364], [981, 373], [900, 386], [839, 377], [790, 363], [807, 319]],
         "amplitude": Vector2(8, 10), "phase": 4.20, "tilt": 1.35, "period": 13.1, "rim": [6, 7]},
        {"points": [[756, 546], [826, 489], [884, 456], [946, 435], [1078, 462], [1036, 494], [966, 540], [877, 542]],
         "amplitude": Vector2(9, 12), "phase": 5.2, "tilt": 1.65, "period": 12.7, "rim": [3, 4]},
        {"points": [[855, 584], [960, 544], [1070, 505], [1150, 495], [1210, 495], [1063, 645], [944, 618], [902, 601]],
         "amplitude": Vector2(9, 10), "phase": 2.3, "tilt": 1.35, "period": 13.9, "rim": [3, 4]},
        {"points": [[1143, 605], [1187, 574], [1224, 550], [1279, 513], [1326, 484], [1381, 457], [1442, 431], [1498, 413], [1542, 398], [1581, 414], [1604, 440], [1634, 466], [1589, 554], [1520, 611], [1432, 679], [1332, 651], [1276, 637]],
         "amplitude": Vector2(12, 14), "phase": 0.92, "tilt": 1.45, "period": 15.4, "rim": [5, 6]}
]

@onready var distance := get_parent() as TextureRect
var distance_material: ShaderMaterial
var fragments: Array[Dictionary] = []
var motes: Array[Dictionary] = []
var elapsed := 0.0

func _ready() -> void:
    set_process(false)
    hide()
    if distance == null or distance.texture == null or void_plate == null:
        return

    texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
    var art_size := distance.texture.get_size()
    add_plate("CleanVoid", void_plate, art_size)
    var stationary := add_plate("DistancePainting", distance.texture, art_size)

    var mask := SubViewport.new()
    mask.name = "ShardApertures"
    mask.size = Vector2i(art_size)
    mask.transparent_bg = true
    mask.render_target_update_mode = SubViewport.UPDATE_ONCE
    add_child(mask)
    for spec in SHARDS:
        var opening := Polygon2D.new()
        opening.polygon = padded(outline(spec.points), 3.3)
        opening.antialiased = true
        mask.add_child(opening)

    distance_material = ShaderMaterial.new()
    distance_material.shader = DISTANCE_SHADER
    distance_material.set_shader_parameter("aperture", mask.get_texture())
    stationary.material = distance_material

    var particles := Node2D.new()
    particles.name = "GlassMotes"
    add_child(particles)
    add_motes(particles)
    var glass_layer := Node2D.new()
    glass_layer.name = "Glass"
    add_child(glass_layer)
    for spec in SHARDS:
        add_shard(glass_layer, spec)

    update_motion(0.0)
    distance.resized.connect(fit_art)
    # The original painting covers the arena while the mask renders once.
    await RenderingServer.frame_post_draw
    if is_inside_tree():
        fit_art()
        distance.self_modulate.a = 0.0
        show()
        set_process(true)

func fit_art() -> void:
    if distance.size.x > 0.0 and distance.size.y > 0.0:
        scale = distance.size / distance.texture.get_size()

func _process(delta: float) -> void:
    elapsed += delta
    update_motion(elapsed)

func add_plate(plate_name: String, art: Texture2D, art_size: Vector2) -> TextureRect:
    var panel := TextureRect.new()
    panel.name = plate_name
    panel.texture = art
    panel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    panel.stretch_mode = TextureRect.STRETCH_SCALE
    panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
    panel.size = art_size
    add_child(panel)
    return panel

func add_shard(glass_layer: Node2D, spec: Dictionary) -> void:
    var points := outline(spec.points)
    var center := Vector2.ZERO
    for point in points:
        center += point
    center /= points.size()

    var cutout := padded(points, 1.7)
    var local := PackedVector2Array()
    for point in cutout:
        local.append(point - center)
    var glass := Polygon2D.new()
    glass.position = center
    glass.polygon = local
    glass.uv = cutout
    glass.texture = distance.texture
    glass.antialiased = true
    var material := ShaderMaterial.new()
    material.shader = GLASS_SHADER
    glass.material = material
    glass_layer.add_child(glass)

    var rim := Line2D.new()
    rim.antialiased = true
    rim.width = 1.35
    rim.default_color = Color(0.61, 0.73, 0.91, 0.0)
    glass.add_child(rim)
    fragments.append({"glass": glass, "material": material, "rim": rim, "center": center,
        "a": points[spec.rim[0]] - center, "b": points[spec.rim[1]] - center, "amplitude": spec.amplitude,
        "phase": spec.phase, "tilt": spec.tilt, "period": spec.period})

func outline(raw: Array) -> PackedVector2Array:
    var points := PackedVector2Array()
    for coords in raw:
        points.append(Vector2(coords[0], coords[1]))
    return points

func padded(points: PackedVector2Array, pixels: float) -> PackedVector2Array:
    var contours := Geometry2D.offset_polygon(points, pixels, Geometry2D.JOIN_MITER)
    return points if contours.is_empty() else contours[0]

func add_motes(parent: Node) -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = 71348
    for n in range(24):
        var flake := Polygon2D.new()
        var size := rng.randf_range(0.8, 3.7)
        flake.antialiased = true
        flake.polygon = PackedVector2Array([Vector2(-size, 0), Vector2(size * .86, -size * .40),
                Vector2(size * .21, size * .72)])
        flake.color = Color(0.55, 0.68, 0.87, 0.16)
        var area := Vector2(rng.randf_range(485.0, 1480.0), rng.randf_range(105.0, 690.0))
        var pivot := area.lerp(Vector2(1194, 385), rng.randf_range(0.0, 0.59))
        parent.add_child(flake)
        motes.append({"node": flake, "rest": pivot, "phase": rng.randf_range(0.0, TAU),
            "distance": rng.randf_range(4.0, 19.0), "turn": rng.randf_range(-PI, PI)})

func update_motion(elapsed: float) -> void:
    distance_material.set_shader_parameter("seconds", elapsed)
    for item in fragments:
        var glass: Polygon2D = item.glass
        var wave: float = TAU * elapsed / item.period + item.phase
        var drift: Vector2 = item.amplitude
        glass.position = item.center + Vector2(cos(wave + 0.27) * drift.x, sin(wave) * drift.y)
        glass.rotation = deg_to_rad(item.tilt) * sin(wave + 0.38)
        glass.scale = Vector2(1.0 + 0.014 * sin(wave + 0.82), 1.0 + 0.009 * cos(wave - 0.34))
        item.material.set_shader_parameter("turn", sin(wave - 0.62))
        var rim: Line2D = item.rim
        var a: Vector2 = item.a
        var b: Vector2 = item.b
        var sweep := 0.12 + 0.59 * (0.5 + 0.5 * sin(wave + 0.46))
        rim.points = PackedVector2Array([a.lerp(b, sweep), a.lerp(b, minf(sweep + 0.23, 1.0))])
        rim.default_color.a = 0.025 + 0.18 * pow(0.5 + 0.5 * cos(wave + 0.36), 4.0)
    for item in motes:
        var flake: Polygon2D = item.node
        var wave: float = TAU * elapsed / 15.8 + item.phase
        flake.position = item.rest + Vector2(cos(wave), sin(wave + 0.7)) * item.distance
        flake.rotation = item.turn + 0.30 * sin(wave)
        flake.color.a = 0.08 + 0.30 * pow(0.5 + 0.5 * cos(wave + 0.2), 3.0)
