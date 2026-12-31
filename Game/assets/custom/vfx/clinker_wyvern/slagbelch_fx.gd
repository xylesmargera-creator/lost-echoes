extends Node2D
# All positions supplied by the combat presenter are in its live canvas.
# Work in 720-high units so the same texture detail fits narrow and wide views.
const SPLASHES := 5
const DROPS_PER_HIT := 47
const STREAM_DROPS := 99
const JET := preload("res://assets/custom/vfx/clinker_wyvern/slagbelch_jet.gdshader")
const DROPS := preload("res://assets/custom/vfx/clinker_wyvern/slagbelch_drops.gdshader")

var jet := ColorRect.new()
var copy := BackBufferCopy.new()
var spray := MultiMeshInstance2D.new()
var surface := ShaderMaterial.new()
var droplets := ShaderMaterial.new()
var elapsed := 0.0
var contacts := PackedFloat32Array()
var hit_count := 0
var unit := 1.0
var bounds := Rect2()
var raised := false
var pose := Transform2D.IDENTITY


func prepare(screen: Vector2, empowered: bool) -> void:
	unit = screen.y / 720.0
	bounds = Rect2(Vector2.ZERO, screen)
	surface.shader = JET
	droplets.shader = DROPS
	contacts.resize(SPLASHES)
	contacts.fill(-100.0)
	droplets.set_shader_parameter(&"hits", contacts)
	both(&"power", 1.0 if empowered else 0.0)
	copy.z_index = -1
	# The Foundry canvas may be scaled and letterboxed. A local copy rect
	# can miss the top and left of the jet on a stretched viewport.
	copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	add_child(copy)
	jet.z_index = -1
	jet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	jet.material = surface
	add_child(jet)
	# One instanced draw for all five bursts and the continuous shedding.
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_2D
	batch.mesh = QuadMesh.new()
	batch.instance_count = SPLASHES * DROPS_PER_HIT + STREAM_DROPS
	for i in batch.instance_count:
		batch.set_instance_transform_2d(i, Transform2D.IDENTITY)
	batch.custom_aabb = AABB(Vector3.ZERO, Vector3(screen.x, screen.y, 1.0))
	spray.multimesh = batch
	spray.material = droplets
	droplets.set_shader_parameter(&"unit_size", unit)
	spray.hide()
	add_child(spray)


func both(key: StringName, value: Variant) -> void:
	surface.set_shader_parameter(key, value)
	droplets.set_shader_parameter(key, value)


func cover(area: Rect2) -> void:
	# Limit shading to the active region, including glow and reflected light.
	var visible_area := Rect2(area.position * unit, area.size * unit).intersection(bounds)
	jet.position = visible_area.position
	jet.size = visible_area.size
	surface.set_shader_parameter(&"region", Vector4(jet.position.x, jet.position.y, jet.size.x, jet.size.y) / unit)


func prime(transform_in_canvas: Transform2D, is_raised: bool) -> void:
	pose = transform_in_canvas
	raised = is_raised
	var grille := pose * (Vector2(464, 708) if raised else Vector2(347, 609)) / unit
	var jaw := pose * Vector2(121, 364) / unit
	surface.set_shader_parameter(&"grille", grille)
	surface.set_shader_parameter(&"nozzle", jaw)
	cover(Rect2(grille, Vector2.ZERO).expand(jaw).grow(116.0))


func charge(fraction: float) -> void:
	# Follow the bent neck of the raised charge pose, in source sprite pixels.
	const PATH := [Vector2(464, 663), Vector2(456, 582), Vector2(388, 528),
		Vector2(340, 396), Vector2(282, 352), Vector2(202, 344), Vector2(121, 364)]
	var along := smoothstep(0.0, 0.95, fraction) * (PATH.size() - 1)
	var index := mini(int(along), PATH.size() - 2)
	var point: Vector2 = PATH[index].lerp(PATH[index + 1], along - index)
	surface.set_shader_parameter(&"relay", pose * point / unit)
	surface.set_shader_parameter(&"charge_time", fraction if raised else fraction - 1.0)


func configure(muzzle: Vector2, target: Vector2, bridge: float, travel: float) -> void:
	var start := muzzle / unit
	var end := target / unit
	var floor_y := bridge / unit
	cover(Rect2(start, Vector2.ZERO).expand(end).expand(Vector2(end.x, floor_y)).grow(144.0))
	both(&"nozzle", start)
	both(&"contact", end)
	both(&"bridge_y", floor_y)
	surface.set_shader_parameter(&"flight", travel)
	surface.set_shader_parameter(&"releasing", true)
	spray.show()


func seek(age: float) -> void:
	elapsed = age
	both(&"age", elapsed)


func pulse() -> void:
	if hit_count < SPLASHES:
		contacts[hit_count] = elapsed
		hit_count += 1
		surface.set_shader_parameter(&"last_hit", elapsed)
		droplets.set_shader_parameter(&"hits", contacts)


func finish() -> void:
	both(&"stop_time", elapsed)
