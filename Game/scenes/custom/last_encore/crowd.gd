extends Node2D

# Use the approved concert audience as an atlas. Each wrist and the whole
# glow stick share one rigid transform. The opening is below the screen edge.
const FANS := preload("res://assets/custom/environments/last_encore/last_encore_foreground.png")
const INK := Color("03010a")
const RISE := .255
const FALL := .215
const TRAVEL := 506.0
# Source rectangles, joint positions and neutral angles, in the original PNG.
const HANDS := [
    [Rect2(417,681,148,152),Vector2(450,830),.458],
    [Rect2(1253,696,136,130),Vector2(1348,826),-.48],
    [Rect2(182,652,143,148),Vector2(222,796),.46],
    [Rect2(1077,771,65,81),Vector2(1127,848),-.22],
]
const HEADS := [
    [Rect2(261,795,125,117),Vector2(329,909)],
    [Rect2(535,816,133,121),Vector2(599,932)],
    [Rect2(986,834,103,101),Vector2(1038,927)],
    [Rect2(1239,817,106,108),Vector2(1293,918)],
    [Rect2(1396,835,104,92),Vector2(1448,919)],
]
# Distance from edge, shoulder height, scale, grip, phase lag and lean.
# Larger silhouettes frame the wings. Leave room under the combo and grade.
const REAR := [
    [18,980,.66,1,.13,-.04],[89,965,.70,2,.48,.12],
    [174,1000,.63,0,1.12,-.14],[245,973,.63,1,.54,.07],
    [328,1012,.57,2,.92,.16],[401,1010,.54,0,1.71,-.07],
    [463,1020,.51,1,1.17,-.08]
]
const FRONT := [
    [57,966,1.08,1,.36,.06],[157,1045,.83,3,1.85,-.13],
    [226,1015,.86,0,1.03,-.01],[322,1061,.75,1,1.73,.14],
    [413,1052,.68,2,.56,-.11]
]

const LIGHTS := [Color("14ceff"),Color("ff218f"),Color("a452ff")]
var halo := GradientTexture2D.new()
var lift := 0.0
var beat := 0.0
var crest := 0.0
var front := Node2D.new()

# Submit one set of triangles per texture and depth. This avoids separate
# draw calls and per-frame triangulation for every moving silhouette.
class Batch:
    var points := PackedVector2Array()
    var uv := PackedVector2Array()
    var colors := PackedColorArray()
    var indices := PackedInt32Array()

    func convex(polygon: PackedVector2Array, tint: Color) -> void:
        var start := points.size()
        points.append_array(polygon)
        for i in polygon.size():
            colors.append(tint)
            if i>=2:
                indices.append(start)
                indices.append(start+i-1)
                indices.append(start+i)

    func sprite(rect: Rect2, pivot: Vector2, transform: Transform2D, tint: Color,
            dimensions: Vector2, cut := Vector2.ZERO) -> void:
        var region := PackedVector2Array([rect.position,rect.position+Vector2(rect.size.x-cut.x,0)])
        if cut.y>0.0:
            region.append(rect.position+Vector2(rect.size.x,cut.y))
        region.append(rect.end)
        region.append(rect.position+Vector2(0,rect.size.y))
        var vertices := PackedVector2Array()
        for p in region:
            vertices.append(transform*(p-pivot))
            uv.append(p/dimensions)
        convex(vertices,tint)

    func submit(layer: Node2D, image: Texture2D = null) -> void:
        var tex := image.get_rid() if image else RID()
        RenderingServer.canvas_item_add_triangle_array(layer.get_canvas_item(),indices,points,colors,
            uv,PackedInt32Array(),PackedFloat32Array(),tex)
        points = PackedVector2Array()
        colors = PackedColorArray()
        indices = PackedInt32Array()
        uv = PackedVector2Array()

var bodies := Batch.new()
var sprites := Batch.new()
var spill := Batch.new()

func _init() -> void:
    name = "Audience"
    var g := Gradient.new()
    g.offsets = PackedFloat32Array([0,.27,.54,.8,1])
    g.colors = PackedColorArray([Color.WHITE,Color(1,1,1,.62),Color(1,1,1,.27),Color(1,1,1,.06),Color(1,1,1,0)])
    halo.gradient = g
    halo.fill = GradientTexture2D.FILL_RADIAL
    halo.fill_from = Vector2(.5,.5)
    halo.fill_to = Vector2(1,.5)
    halo.width = 96
    halo.height = 96
    front.name = "FrontRow"
    front.draw.connect(_draw_front)
    for layer in [self,front]:
        layer.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
        layer.hide()

func follow(full: bool, delta: float, phase: float) -> void:
    beat = phase
    lift = move_toward(lift,1.0 if full else 0.0,delta / (RISE if full else FALL))
    # Smooth ascent, with the jump crest just after the downbeat.
    crest = .5+.5*cos(TAU*(beat-.08))
    visible = lift > 0.0
    front.visible = visible
    if visible:
        position.y = TRAVEL*(1.0-smoothstep(0.0,1.0,lift))
        front.position.y = position.y * .46
        queue_redraw()
        front.queue_redraw()

func _grip(x: float, y: float, row: Array, side: int, i: int, back: bool) -> void:
    var s: float = row[2]
    var hand: int = row[3]
    if side < 0 and hand != 3:
        hand = (hand+1)%3
    var lag: float = row[4] + (.0 if side>0 else .52)
    var sway := PI*beat-lag+.16*sin(.54*PI*beat+lag)+(.65*sin(i*2.9+side) if back else 0.0)
    var base := Vector2(x,y-s*(10.0*crest+4.0*sin(sway)))
    var lean: float = side*row[5]
    # The upper arm leads the forearm, then the wrist follows. The two
    # endpoints are derived from fixed lengths even at a reversal.
    var upper := lean+.21*sin(sway)+side*.08
    var lower := lean+.39*sin(sway-.31)+.048*sin(2.0*sway+i)
    var wrist := lean+.62*sin(sway-.56)+.07*sin(2.0*sway+i)
    var elbow := base+Vector2.UP.rotated(upper)*(91.0*s)
    var palm := elbow+Vector2.UP.rotated(lower)*(92.0*s)
    var tint := Color(.74,.67,.91,.98) if back else Color.WHITE
    var ink := Color("100924") if back else INK
    # Neighboring sections share their joint edges, with fixed widths at
    # shoulder, elbow and wrist so the swinging silhouettes cannot split.
    var tangent := Vector2.RIGHT.rotated(upper*.5)*(18.0*s)
    var normal := Vector2.RIGHT.rotated((upper+lower)*.5)*(13.0*s)
    var grip := Vector2.RIGHT.rotated(lower)*(9.3*s)
    var cuff := palm+Vector2.UP.rotated(lower)*s*5.0
    var hem := Vector2(base.x,1100.0)
    bodies.convex(PackedVector2Array([base-tangent,base+tangent,hem+Vector2(48*s,0),hem-Vector2(48*s,0)]),ink)
    bodies.convex(PackedVector2Array([base-tangent,base+tangent,elbow+normal,elbow-normal]),ink)
    bodies.convex(PackedVector2Array([elbow-normal,elbow+normal,cuff+grip,cuff-grip]),ink)
    var h: Array = HANDS[hand]
    if hand != 3:
        var center := -81.0 if hand==0 else (-67.0 if hand==1 else -76.0)
        var opacity := (.37 if back else .56)+.19*crest
        var transform := Transform2D(wrist,Vector2(94,166)*s,0.0,palm)
        spill.sprite(Rect2(0,0,1,1),Vector2(.5,.5-center/166.0),transform,Color(LIGHTS[hand],opacity),Vector2.ONE)
    var pose := Transform2D(wrist-float(h[2]),Vector2.ONE*s,0.0,palm)
    sprites.sprite(h[0],h[1],pose,tint,FANS.get_size())

func _fan(x: float, y: float, s: float, i: int, back: bool) -> void:
    var wave := beat*PI-.71*i
    var bounce := .5+.5*cos(TAU*beat-.24*(i%5))
    var neck := Vector2(x+s*7.0*sin(wave),y-s*(bounce*9.0+4.0*sin(wave*.53)))
    var ink := Color("100924") if back else INK
    var head: Array = HEADS[i%HEADS.size()]
    var pose := Transform2D(.068*sin(wave-.35),Vector2.ONE*s,0.0,neck)
    bodies.convex(pose*PackedVector2Array([Vector2(-94,162),Vector2(-82,37),
        Vector2(-71,19),Vector2(-24,4),Vector2(24,4),Vector2(70,19),
        Vector2(84,39),Vector2(96,162)]),ink)
    bodies.convex(pose*PackedVector2Array([Vector2(-25,7),Vector2(-19,-20),
        Vector2(19,-20),Vector2(25,7)]),ink)
    # Trim the diagonal at the neighboring hand on the last two heads.
    var cut := Vector2.ZERO
    if i%HEADS.size()==3:
        cut = Vector2(18,30)
    elif i%HEADS.size()==4:
        cut = Vector2(15,46)
    sprites.sprite(head[0],head[1],pose,Color.WHITE,FANS.get_size(),cut)

func _draw() -> void:
    for depth in 2:
        var back := depth==0
        var hands: Array = REAR if back else FRONT
        for side in [1,-1]:
            var edge := 0 if side==1 else 1920
            for i in hands.size():
                var row: Array = hands[i]
                _grip(edge+side*float(row[0]),row[1],row,side,i,back)
        bodies.submit(self)
        spill.submit(self,halo)
        sprites.submit(self,FANS)
        for side in [1,-1]:
            var edge := 0 if side==1 else 1920
            for i in (9 if back else 5):
                var x := 28.0+i*58 if back else 18.0+i*108
                var y := (964.0 if back else 1012.0) + .128*x+15.0*cos(i*2.7+side)
                var s := (.72 if back else 1.12)-x*.00041+.1*sin(i*1.1+side)
                _fan(edge+side*x,y,s,i*3+side+6+depth,back)
        bodies.submit(self)
        sprites.submit(self,FANS)

func _draw_front() -> void:
    # Shallow foreground across the very bottom, below the key lettering.
    for i in 21:
        var x := -12.0+i*98
        var distance := minf(x,1920.0-x)
        var side := 1.0-smoothstep(60,540,distance)
        var y := 1123.0-57.0*side+5.0*sin(i*3.1)
        _fan(x,y,.81+side*.36,i*2+1,false)
    bodies.submit(front)
    sprites.submit(front,FANS)
