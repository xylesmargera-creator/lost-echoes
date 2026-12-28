extends Node2D

const FLOW_TRAVEL := 0.18

var jet: ColorRect
var jet_material: ShaderMaterial
var elapsed := 0.0
var stop_time := INF
var last_contact := -INF


func configure(screen: Vector2, muzzle: Vector2, target: Vector2) -> void:
	jet = ColorRect.new()
	jet.size = screen
	jet.z_index = -1
	jet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	jet_material = ShaderMaterial.new()
	jet_material.shader = preload("res://assets/custom/vfx/clinker_wyvern/slagbelch_jet.gdshader")
	jet_material.set_shader_parameter("viewport_size", screen)
	jet_material.set_shader_parameter("nozzle", muzzle)
	jet_material.set_shader_parameter("contact", target)
	jet.material = jet_material
	add_child(jet)
	jet.hide()


func seek(age: float) -> void:
	elapsed = age
	var forward := clampf(age / FLOW_TRAVEL, 0.0, 1.0)
	var back := clampf((age - stop_time) / FLOW_TRAVEL, 0.0, 1.09)
	jet.visible = age >= 0.0 and back < 1.02
	if jet.visible:
		jet_material.set_shader_parameter("age", age)
		jet_material.set_shader_parameter("impact_age", minf(1.0, age - last_contact))
		jet_material.set_shader_parameter("leading_edge", forward)
		jet_material.set_shader_parameter("trailing_edge", back - 0.065)
		jet_material.set_shader_parameter("strength", 1.0 - smoothstep(0.52, 1.05, back))


func pulse() -> void:
	last_contact = elapsed
	jet_material.set_shader_parameter("impact_age", 0.0)


func finish() -> void:
	stop_time = elapsed
