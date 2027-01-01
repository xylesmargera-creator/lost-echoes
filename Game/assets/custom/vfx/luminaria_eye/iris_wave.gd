extends Node2D

# Keep the sampling rectangle fixed to the viewport while its optical center
# follows the eye anchor. Copy only the stage drawn so far, once per frame.
const WAVE = preload("res://assets/custom/vfx/luminaria_eye/iris_wave.gdshader")
var arena: Control
var eye_in_arena := Vector2.ZERO
var time := 0.0
var hit_time := -1.0
var motion := 0.0
var pulse := 0.0
var punch := 0.0
var plane := ColorRect.new()
var lens := ShaderMaterial.new()

func _ready() -> void:
    var scene := BackBufferCopy.new()
    scene.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
    add_child(scene)
    lens.shader = WAVE
    plane.mouse_filter = Control.MOUSE_FILTER_IGNORE
    plane.material = lens
    add_child(plane)
    var anchor := (get_parent() as Node2D).get_global_transform_with_canvas()
    eye_in_arena = arena.get_global_transform_with_canvas().affine_inverse() * anchor.origin
    _process(0.0)

func impact(multiplier: float) -> void:
    hit_time = time
    motion = clampf(multiplier, 0.0, 1.0)

func _process(delta: float) -> void:
    time += delta
    if time >= 2.40:
        hide()
        set_process(false)
        return
    var anchor := (get_parent() as Node2D).get_global_transform_with_canvas()
    transform = anchor.affine_inverse()
    plane.size = get_viewport_rect().size
    # The camera shakes the stage but leaves this full-screen quad and HUD
    # alone. Keep the optical center on the moving, painted eye.
    var eye := arena.get_global_transform_with_canvas() * eye_in_arena
    lens.set_shader_parameter("pupil", eye / plane.size)
    if hit_time >= 0.0:
        var age := time - hit_time
        pulse = smoothstep(0.0, 0.060, age) * (1.0 - smoothstep(0.060, 0.34, age))
        punch = motion * pulse
        lens.set_shader_parameter("surge", Vector2(pulse, punch))
    lens.set_shader_parameter("phase", time)

