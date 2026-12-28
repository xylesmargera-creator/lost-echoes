extends Node2D
## Lyra's basic attack, in ground-root coordinates at the authored pose scales.
## Start at Lift, switch to Attack 1 at RAISE and to Attack 2 at HIT.
## A pose driver can disable processing and use sample_at with its own clock.
signal finished

const RAISE := 9.0/30.0
const HIT := 19.0/30.0
const SWEEP := 0.14
# Ground-root spacing in the centered attack shot, measured at 92% size.
const READY_GAP := 234.0
const HIT_GAP := 201.0
const FOLLOW_THROUGH := 9.0
const STEP_FORWARD := 6.0
const DURATION := HIT + 0.46
const EDGE := preload("lyra_swing.gdshader")
const GLOW := preload("res://assets/custom/vfx/abyssal_map_nova/textures/soft_light.png")
const SPARK := preload("res://assets/custom/vfx/abyssal_map_nova/textures/spark.png")
const ICE := Color(0.06, 1.0, 0.91)
const WHITE := Color(0.90, 0.97, 1.0)
const CONTACT := Vector2(-226,-96)
const HIGH := Vector2(125,-394)
const SEGMENTS := 96

var _time := 0.0
var _head := 0.0
var _tail := 0.0
var _fade := 0.0
var _arc := MeshInstance2D.new()
var _edge := ShaderMaterial.new()

func _path(u: float) -> Vector2:
    return HIGH.bezier_interpolate(Vector2(-44,-454), Vector2(-267,-324), CONTACT, u)

func _tangent(u: float) -> Vector2:
    return (_path(u+0.001)-_path(u-0.001)).normalized()

func _ready() -> void:
    var light := CanvasItemMaterial.new()
    light.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
    material = light
    var positions := PackedVector2Array()
    var uv := PackedVector2Array()
    for i in SEGMENTS+1:
        var u := float(i)/SEGMENTS
        var across := _tangent(u).orthogonal()
        for v in [0.0, 1.0]:
            positions.push_back(_path(u) + across*(v-0.26)*80.0)
            uv.push_back(Vector2(u,v))
    var arrays := []
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX] = positions
    arrays[Mesh.ARRAY_TEX_UV] = uv
    var strip := ArrayMesh.new()
    strip.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLE_STRIP, arrays)
    _arc.mesh = strip
    _edge.shader = EDGE
    _arc.material = _edge
    _arc.show_behind_parent = true
    add_child(_arc)
    sample_at(0.0)

func sample_at(seconds: float) -> void:
    _time = clampf(seconds,0.0,DURATION)
    var t := _time-HIT
    _head = pow(clampf(1.0+t/SWEEP,0.0,1.0),1.52)
    _tail = smoothstep(-0.012,0.26,t)
    _fade = smoothstep(0.0,0.12,_head)*(1.0-smoothstep(0.018,0.25,t))
    _arc.visible = _fade > 0.0
    if _arc.visible:
        _edge.set_shader_parameter("head",_head)
        _edge.set_shader_parameter("tail",_tail)
        _edge.set_shader_parameter("fade",_fade)
    queue_redraw()

func _process(delta: float) -> void:
    sample_at(_time+delta)
    if _time >= DURATION:
        set_process(false)
        finished.emit()
        queue_free()

func _light(pos: Vector2, width: float, color: Color, strength: float) -> void:
    draw_texture_rect(GLOW,Rect2(pos-Vector2.ONE*width*.5,Vector2.ONE*width),false,Color(color,strength))

func _ray(pos: Vector2, angle: float, length_px: float, thickness: float, color: Color) -> void:
    draw_set_transform(pos, angle)
    draw_texture_rect(SPARK, Rect2(-length_px*.5,-thickness*.5,length_px,thickness),false,color)
    draw_set_transform(Vector2.ZERO)

# Four pointed glints repeat the star in the axe, crown and belt.
func _glint(pos: Vector2, radius: float, angle: float, strength: float) -> void:
    if strength <= 0.005 or radius < 0.9: return
    _light(pos,radius*2.1,ICE,strength*.54)
    for i in 4:
        var point := Vector2.from_angle(angle+i*PI*.5)*radius
        var side := point.orthogonal()*.118
        var end := point*(0.80 if i%2 else 1.0)
        draw_colored_polygon(PackedVector2Array([pos-side,pos+end,pos+side]),Color(WHITE,strength))
    _light(pos,radius*.61,WHITE,strength*.82)

func _charge() -> void:
    var raised := _time >= RAISE
    var p := (_time-RAISE)/(HIT-RAISE) if raised else _time/RAISE
    var a := smoothstep(.02,.54,p)*(1.0-smoothstep(.70,1.0,p))
    var center := Vector2(126,-388) if raised else Vector2(77,-366)
    var focus := center+Vector2(24-48*p,13-12*sin(p*PI)) if raised else center+Vector2(-13+19*p,21-42*p)
    _light(center,110 if raised else 80,ICE,.10+.34*a)
    _glint(focus, (11+24*a) if raised else (6+13*a),-1.35+p*.47,a)
    if not raised: return
    for i in 10:
        var u := clampf((p-.025*i)*1.6,0.0,1.0)
        var v := Vector2.from_angle(i*2.4+u*.36)
        var at := center+v*lerpf(62+i%4*10,8,u)
        _ray(at,v.angle(),15,3,Color(ICE,sin(u*PI)*.87))

func _sweep() -> void:
    var lead := _path(_head)
    _light(lead,107,ICE,.54*_fade*(1.0-smoothstep(.86,1.0,_head)))
    _ray(lead,_tangent(_head).angle(),82,15,Color(WHITE,_fade))
    for i in 33:
        var u := (float(i)+.5)/33.0
        if u>_head or u<_tail: continue
        var tangent := _tangent(u)
        var side := tangent.orthogonal()
        var depth := _head-u
        var offset := sin(i*43.2)*(14.0+18.0*depth)
        var at := _path(u) + side*offset
        var strength := _fade*smoothstep(0.0,.2,u-_tail)
        if i%5==1:
            _glint(at,3.8+3.1*sin(i*2.22),-depth*.82,strength)
        else:
            _ray(at,tangent.angle(),9.0+(i%6)*3.0,2.4,Color(ICE if i%3 else WHITE,strength))

func _impact(t: float) -> void:
    var hit := 1.0-smoothstep(0.0,0.135,t)
    _light(CONTACT,159,ICE,hit*.57)
    _light(CONTACT,78,WHITE,hit*.75)
    _glint(CONTACT,61*hit,-1.23+t*1.7,hit)
    _ray(CONTACT,-.27,178,5.0,Color(WHITE,hit*.86))
    # Metal chips spread from the cutting edge, then fall under gravity.
    for i in 28:
        var life := .19+.26*fmod(i*.618034,1.0)
        var u := t/life
        if u>=1.0: continue
        var direction := Vector2.from_angle(i*2.39996+.1)
        var velocity := direction*(51.0+float((i*37)%85))+Vector2(-26,-15)
        var distance := 1.0-pow(1.0-u,2.6)
        var at := CONTACT + direction*(5.0+i%5) + velocity*distance + Vector2(0,42*u*u)
        var strength := 1.0-smoothstep(.22,1.0,u)
        var edge := velocity.normalized()
        var size_px := 2.0+float((i*23)%7)
        if strength*size_px < 0.95: continue
        var color := ICE if i%3 else WHITE
        _ray(at,velocity.angle(),size_px*9*strength,4.0,Color(color,strength))
        if i%4==0:
            _glint(at, size_px*1.34*strength, .65+u*1.52, strength)
        else:
            var point := edge*size_px*strength
            var side := point.orthogonal()*.27
            draw_colored_polygon(PackedVector2Array([at+point,at+side,at-point*1.9,at-side]),Color(color,strength))

func _draw() -> void:
    if _time<=0.0 or _time>=DURATION: return
    if _time < HIT: _charge()
    if _arc.visible: _sweep()
    if _time >= HIT: _impact(_time-HIT)
