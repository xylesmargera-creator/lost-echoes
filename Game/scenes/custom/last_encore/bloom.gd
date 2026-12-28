extends Control

# Additive spill on its own canvas item. Keep the opaque fret faces and the
# letterforms in the board's normal blend pass.
var board
var line := GradientTexture2D.new()

func _ready() -> void:
    board = get_parent()
    mouse_filter = MOUSE_FILTER_IGNORE
    var add := CanvasItemMaterial.new()
    add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
    material = add
    var g := Gradient.new()
    g.offsets = PackedFloat32Array([0,.16,.32,.5,.68,.84,1])
    g.colors = PackedColorArray([Color(1,1,1,0),Color(1,1,1,.09),Color(1,1,1,.48),
            Color.WHITE,Color(1,1,1,.48),Color(1,1,1,.09),Color(1,1,1,0)])
    line.gradient = g
    line.width = 128
    line.height = 4
    line.fill_to = Vector2.RIGHT

func _hue(lane: int) -> Color:
    var c: Color = board.PALETTE[lane]
    return Color(c.r*c.r,c.g*c.g,c.b*c.b)

func _light(pos: Vector2, width_px: float, height_px: float, tint: Color, strength: float) -> void:
    var dim := Vector2(width_px,height_px)
    draw_texture_rect(board.aura,Rect2(pos-dim*.5,dim),false,Color(tint,strength))

func _orient(lane: int, y: float, s: float) -> void:
    draw_set_transform_matrix(Transform2D(Vector2(s,0),Vector2((lane-2)*board.SLOPE*s,s),board._point(lane,y)))

# The haze widens with the lane. A narrow bright core stays inside the trail.
func _ribbon(lane: int, half: float, upper: float, lower: float, tint: Color, power: float, fade_top: float) -> void:
    if lower-upper < 1:
        return
    var p := PackedVector2Array([board._point(lane-half,upper),board._point(lane+half,upper),
            board._point(lane+half,lower),board._point(lane-half,lower)])
    var a := Color(tint,power*fade_top)
    var b := Color(tint,power)
    var uv := PackedVector2Array([Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN])
    draw_polygon(p,PackedColorArray([a,a,b,b]),uv,line)

func _keys() -> void:
    var run = board.run
    for i in 5:
        var c := _hue(i)
        var flash := exp(-maxf(0,run.time-run.flashes[i])*8.0)
        var held := 1.0 if run.down[i] else 0.0
        var strength: float = .40 + .08*board.pulse + .25*held + .35*flash
        var top: float = board.HIT-(166+88*held+flash*142)
        _ribbon(i,.53,top,board.HIT-36,c,.52*strength,0)
        _orient(i,board.HIT,1)
        _light(Vector2(0,8),270,218,c,strength*.46)
        _light(Vector2(0,49),238,94,c,strength)
        _light(Vector2(0,39+held*8),208,23,c,strength*1.35)
        _light(Vector2(0,-53+held*8),195,56,c,strength*.87)
        for side in [-1,1]:
            _light(Vector2(side*66,0),64,155,c,strength*.85)
        if flash>.02:
            _light(Vector2(0,-30),255,135,c.lightened(.18),flash*.46)
        draw_set_transform(Vector2.ZERO)

func _note(row: Array, active: bool) -> void:
    var t: float = row[0]-board.run.time
    if t >= board.DEPTH:
        return
    var lane := int(row[1])
    var c := _hue(lane)
    var contact: float = board.STRIKE if active else board._depth(t)
    var s: float = board.fret_scale(contact)
    var y: float = board.STRIKE if active else board.fret_center(contact)
    var fade := smoothstep(board.TOP,board.TOP+64,y) * smoothstep(0.0,.11,board.run.time)
    if row[2]>0:
        var tail: float = board._depth(row[3]-board.run.time)
        var start := smoothstep(board.TOP,board.TOP+64,tail)
        _ribbon(lane,.55,tail,y,c,(.81 if active else .64)*fade,start)
        _ribbon(lane,.17,tail,y,c.lightened(.34),.6*fade,start)
        _orient(lane,tail,s)
        _light(Vector2.ZERO,142,58,c,.77*start)
        _light(Vector2.ZERO,105,14,c.lightened(.52),start)
        if active:
            var phase := fposmod(board.run.time/board.run.beat,1.0)
            _orient(lane,lerpf(tail,y,phase),s)
            _light(Vector2.ZERO,104,72,c.lightened(.3),.82)
    _orient(lane,y,s)
    if active:
        fade *= .4
    _light(Vector2.ZERO,238,141,c,.56*fade)
    _light(Vector2(0,-20),215,58,c,.70*fade)
    _light(Vector2(0,21),197,48,c,.67*fade)
    _light(Vector2(0,-16),156,16,c.lightened(.4),.62*fade)
    draw_set_transform(Vector2.ZERO)

func _draw() -> void:
    if board.run==null or board.mode=="RESULTS":
        return
    _keys()
    if board.shows_notes():
        var run = board.run
        for i in range(run.cursor,run.notes.size()):
            if run.notes[i][0]-run.time>=board.DEPTH:
                break
            if run.status[i]==0:
                _note(run.notes[i],false)
        for i in run.active:
            if i>=0:
                _note(run.notes[i],true)
