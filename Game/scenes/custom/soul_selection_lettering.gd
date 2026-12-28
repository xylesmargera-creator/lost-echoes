@tool
extends Control

# Match the shared live card lettering in NUserFireCardTitles.
const ART_SIZE := Vector2(1060, 1484)
const OUTLINE := Color("#050609")

@export var typeface: Font
@export var card_title: String
@export var card_type: String

func _ready() -> void:
	resized.connect(queue_redraw)

func _draw() -> void:
	if typeface == null:
		return
	var face_scale := minf(size.x / ART_SIZE.x, size.y / ART_SIZE.y)
	if face_scale <= 0.0:
		return
	draw_set_transform((size - ART_SIZE * face_scale) * 0.5, 0.0, Vector2.ONE * face_scale)

	var title_size := 72
	while title_size > 40 and typeface.get_string_size(card_title, HORIZONTAL_ALIGNMENT_LEFT, -1, title_size).x > 690:
		title_size -= 1
	draw_string_outline(typeface, Vector2(180, 122), card_title, HORIZONTAL_ALIGNMENT_CENTER, 700, title_size, 4, OUTLINE)
	draw_string(typeface, Vector2(180, 122), card_title, HORIZONTAL_ALIGNMENT_CENTER, 700, title_size, Color.WHITE)
	draw_string_outline(typeface, Vector2(180, 169), card_type, HORIZONTAL_ALIGNMENT_CENTER, 700, 40, 3, OUTLINE)
	draw_string(typeface, Vector2(180, 169), card_type, HORIZONTAL_ALIGNMENT_CENTER, 700, 40, Color.WHITE)
