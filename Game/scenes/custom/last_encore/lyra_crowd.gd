extends "res://scenes/custom/last_encore/crowd.gd"

# Combat has no rhythm lanes. Fill the space between the stage wings with
# a smaller jumping row, still using the concert's linked arm and wrist poses.
const MIDDLE := [
    [538,1033,.65,0,.62,.06],[653,1047,.57,1,1.42,-.19],
    [752,1031,.72,2,.76,.10],[884,1043,.62,0,1.4,-.14]
]
var age := 0.0
var lights := ShaderMaterial.new()

func _ready() -> void:
    lights.shader = preload("res://scenes/custom/last_encore/lyra_lights.gdshader")
    material = lights
    front.material = lights
    set_process(false)

func cheer(tint: Color) -> void:
    lights.set_shader_parameter("support", tint)
    age = 0.0
    set_process(true)

func _process(delta: float) -> void:
    age += delta
    follow(age < 1.53, delta, age * 2.45)
    if not visible:
        set_process(false)

func _draw() -> void:
    for side in [1,-1]:
        var edge := 0 if side == 1 else 1920
        for i in MIDDLE.size():
            var row: Array = MIDDLE[i]
            _grip(edge + side * float(row[0]), row[1], row, side, i, false)
    bodies.submit(self)
    spill.submit(self,halo)
    sprites.submit(self,FANS)
    for i in 12:
        _fan(510 + 82*i, 1060.0 + 13.0*cos(i*3.1), .76 + .08*sin(i*1.7), i+2, false)
    bodies.submit(self)
    sprites.submit(self,FANS)
    super._draw()
