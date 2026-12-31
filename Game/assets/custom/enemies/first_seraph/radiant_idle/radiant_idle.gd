@static_unload
extends MeshInstance2D
# The torso owns the node. Back layers draw behind it and the motes in front.
# Geometry, masks and the warmed cloth cycle are immutable across actors.
const PLATES = preload("plates.gd")
const LIGHT = preload("sun.gdshader")
const MOTION = preload("motion.gd")
const MOTES = preload("motes.gd")
const ORDER = [2,5,1,4,0,3,7,8,9,11,6]
static var grids = {}
static var cuts = {}
static var cycle
var layers: Array[MeshInstance2D] = []
var motes: Node2D
var last_time = -1.
var shift = Vector2.ZERO

func prepare(original: Texture2D, wings: Texture2D):
    if cycle == null:
        cycle = MOTION.new()
        for i in [6,8,9,11]:
            cuts[i] = PLATES.matte(i)
        for i in ORDER:
            grids[i] = PLATES.grid(i)
    for i in ORDER:
        var layer = self if i == 6 else MeshInstance2D.new()
        if layer != self:
            layer.name = "Plane%d" % i
            layer.show_behind_parent = true
            add_child(layer)
        layer.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
        layer.mesh = grids[i]
        layer.texture = wings if i < 6 else original
        var mat = ShaderMaterial.new()
        mat.shader = LIGHT
        mat.set_shader_parameter("piece",i)
        if cuts.has(i): mat.set_shader_parameter("matte",cuts[i])
        if i == 8: mat.set_shader_parameter("hand_mask",cuts[9])
        layer.material = mat
        layers.push_back(layer)
    motes = MOTES.new()
    motes.name = "Sunlight"
    add_child(motes)

func sample_at(t: float, tint: Color):
    # The pose owner sets position to the editor-corrected offset before each call.
    if self_modulate != tint:
        for layer in layers:
            layer.self_modulate = tint
        motes.self_modulate = tint
    if t != last_time:
        last_time = t
        var values = cycle.key(t)
        shift = Vector2(5.*sin(values.phase*2.),values.hover)
        for j in ORDER.size():
            var i = ORDER[j]
            var mat = layers[j].material
            mat.set_shader_parameter("phase",values.phase)
            mat.set_shader_parameter("power",values.power)
            mat.set_shader_parameter("shoulder",values.shoulder)
            if i < 6:
                var angles = cycle.wing(t,i)
                mat.set_shader_parameter("flap",angles[0])
                mat.set_shader_parameter("span",angles[1])
            else:
                mat.set_shader_parameter("breath",values.breath)
                mat.set_shader_parameter("cloth",values.cloth)
                mat.set_shader_parameter("wrist",values.wrist)
                if i == 6:
                    mat.set_shader_parameter("nod",values.nod)
                    mat.set_shader_parameter("wind",values.wind)
        motes.tick(t,values)
    position += shift
