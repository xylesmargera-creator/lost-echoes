extends Node2D

## Extend only the parts of the painting that a camera translation can uncover.
## The original rectangle and the scale of its art stay fixed.
@export var extend_top := false
@export var extend_bottom := false
@onready var painting := get_parent() as TextureRect

func _ready() -> void:
    painting.resized.connect(queue_redraw)

func _draw() -> void:
    if painting.texture == null:
        return
    var pixels := painting.texture.get_size()
    var fit := painting.size / pixels
    for y in range(-1 if extend_top else 0, 2 if extend_bottom else 1):
        for x in range(-1, 2):
            if x == 0 and y == 0:
                continue
            var strip := Rect2(Vector2.ZERO, pixels)
            if x != 0:
                strip.size.x = pixels.x * 0.20
                if x > 0:
                    strip.position.x = pixels.x - strip.size.x
            if y != 0:
                strip.size.y = pixels.y * 0.25
                if y > 0:
                    strip.position.y = pixels.y - strip.size.y
            var pivot := Vector2(painting.size.x * 2.0 if x > 0 else 0.0, painting.size.y * 2.0 if y > 0 else 0.0)
            var flip := Vector2(-1.0 if x != 0 else 1.0, -1.0 if y != 0 else 1.0)
            draw_set_transform(pivot, 0.0, flip * fit)
            draw_texture_rect_region(painting.texture, strip, strip)
