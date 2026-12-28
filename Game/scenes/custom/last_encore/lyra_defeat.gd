extends Node2D
## Shared silhouette and foil for Lyra. Defeat plays automatically from Hurt.
## Combat startup drives formation on the outstretched pose and owns its lifetime.
signal finished

const POSE := preload("res://assets/custom/enemies/lyra/lyra_hurt.png")
const FX := preload("lyra_defeat.gdshader")
const ANCHOR := Vector2(546, 1512)
const HOLD := 0.22
const SWEEP := 1.18
const TAIL := 1.06
const DURATION := HOLD + SWEEP + TAIL
const COLUMNS := 100
const ROWS := 150

var forming := false
var hurt_pose: Texture2D = POSE
var ground: Vector2 = ANCHOR
var shadow_opacity := 1.0
var _time := 0.0
var _body := Sprite2D.new()
var _flecks := MultiMeshInstance2D.new()

func _material(fragments: bool) -> ShaderMaterial:
    var mat := ShaderMaterial.new()
    mat.shader = FX
    mat.set_shader_parameter("fragments", fragments)
    mat.set_shader_parameter("forming", forming)
    mat.set_shader_parameter("mask_image", hurt_pose)
    mat.set_shader_parameter("source_size", hurt_pose.get_size())
    return mat

func _ready() -> void:
    _body.texture = hurt_pose
    _body.centered = false
    _body.position = -ground
    _body.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
    _body.material = _material(false)
    add_child(_body)

    # A single draw for the particles. Their seed and trajectory come from the
    # grid index, independent of frame rate and of the combat RNG.
    var quad := QuadMesh.new()
    quad.size = Vector2.ONE
    var field := MultiMesh.new()
    field.transform_format = MultiMesh.TRANSFORM_2D
    field.mesh = quad
    field.instance_count = COLUMNS * ROWS
    field.custom_aabb = AABB(Vector3(-1100,-2300,-1), Vector3(4450,4100,2))
    for i in field.instance_count:
        field.set_instance_transform_2d(i, Transform2D.IDENTITY)
    _flecks.position = -ground
    _flecks.multimesh = field
    _flecks.material = _material(true)
    _flecks.material.set_shader_parameter("grid", Vector2(COLUMNS, ROWS))
    add_child(_flecks)
    if forming:
        set_process(false)
        form_at(0.0)
    else:
        sample_at(0.0)

# First gather at the floor, then the front climbs past the crown.
func form_at(progress: float) -> void:
    var phase := lerpf(-0.31, 1.11, clampf(progress, 0.0, 1.0))
    _body.visible = phase >= 0.0
    _flecks.visible = phase < 1.0
    shadow_opacity = smoothstep(0.0, 0.15, phase)
    _body.material.set_shader_parameter("phase", phase)
    _flecks.material.set_shader_parameter("phase", phase)

func sample_at(seconds: float) -> void:
    _time = clampf(seconds, 0.0, DURATION)
    var phase := (_time-HOLD)/SWEEP
    _body.visible = phase < 1.0
    _flecks.visible = phase > 0.0 and _time < DURATION
    shadow_opacity = 1.0-smoothstep(0.04, 0.44, phase)
    _body.material.set_shader_parameter("phase", phase)
    _flecks.material.set_shader_parameter("phase", phase)

func _process(delta: float) -> void:
    sample_at(_time + delta)
    if _time >= DURATION:
        set_process(false)
        finished.emit()
        queue_free()
