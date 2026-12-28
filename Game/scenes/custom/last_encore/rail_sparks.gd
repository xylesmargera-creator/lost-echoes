extends MultiMeshInstance2D

# Use the deck's projection to anchor one continuous fountain to each edge.
# Particle motion stays on the GPU. Only the song position and accent change.
const SHOWER := preload("rail_fountains.gdshader")
const SPARK := preload("res://assets/custom/vfx/abyssal_map_nova/textures/spark.png")
const SECTIONS := 48
const PER_SECTION := 39
var board
var shader_material := ShaderMaterial.new()

func _init() -> void:
    name = "RailSparks"
    texture = SPARK
    shader_material.shader = SHOWER
    material = shader_material
    hide()

func _ready() -> void:
    var stream := MultiMesh.new()
    stream.transform_format = MultiMesh.TRANSFORM_2D
    stream.use_custom_data = true
    var quad := QuadMesh.new()
    quad.size = Vector2.ONE
    stream.mesh = quad
    stream.instance_count = 2*SECTIONS*PER_SECTION
    var index := 0
    var low: float = board.TOP
    var high: float = 1110.0 # jets below the crop fill the bottom corners
    shader_material.set_shader_parameter("rail_y",Vector2(low,high))
    for side in [-1,1]:
        for row in SECTIONS:
            for k in PER_SECTION:
                # Halo and hot foot of each overlapping jet, then staggered
                # streaks, short sparks and embers across its full width.
                var offset := .5 if k<2 else (k-1.5)/(PER_SECTION-2.0)
                var depth := (row+offset)/SECTIONS
                var y := lerpf(low,high,depth)
                var origin: Vector2 = board._point(2.0+side*2.65,y)
                stream.set_instance_transform_2d(index,Transform2D(0.0,origin))
                stream.set_instance_custom_data(index,Color(side,depth,k,absf(origin.x-960.0)))
                index += 1
    multimesh = stream

func follow(full: bool, phase: float, interval: float, kick: float = 0.0) -> void:
    visible = full
    if full:
        shader_material.set_shader_parameter("song_seconds",phase*interval)
        shader_material.set_shader_parameter("accent",kick)
