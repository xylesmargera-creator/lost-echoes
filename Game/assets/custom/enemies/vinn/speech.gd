extends Node2D
# Same regular typeface, white paper, dark outline and short face-side tail as the stage dialogue.
const WORDS="The weight of the truth can be hard to bear."
const PAPER=Color("fffefd")
const INK=Color("202033")
var regular=FontFile.new()
var box=StyleBoxFlat.new()
var large=false
var reply=false
var diamond=false
const DIAMOND="No! Not the one to use it on!"
const REPLY="Heh. Lucky."
var speaker=Vector2.ZERO
var left="The weight of the truth"
var right="can be hard to bear."

func prepare():
    assert(left+" "+right==WORDS)
    regular=load("res://fonts/jpn/NotoSansCJKjp-Regular.otf")
    box.bg_color=PAPER
    box.border_color=INK
    box.set_border_width_all(2)
    box.set_corner_radius_all(18)
    box.shadow_size=6
    box.shadow_color=Color(0,0,0,.45)
    box.shadow_offset=Vector2(0,3)

func pin(mouth:Vector2,detail:bool):
    reply=false
    diamond=false
    left="The weight of the truth"
    right="can be hard to bear."
    large=detail
    speaker=mouth.round()
    queue_redraw()

func pin_reply(mouth:Vector2):
    pin(mouth,false)
    reply=true
    hide()

func pin_diamond(mouth:Vector2):
    pin(mouth,false)
    diamond=true
    left="No! Not the one"
    right="to use it on!"
    assert(left+" "+right==DIAMOND)
    hide()

func tick(time:float):
    if diamond:
        visible=time>=.36 and time<2.49
        modulate.a=smoothstep(.36,.46,time)*(1.-smoothstep(2.33,2.49,time))
        return
    if reply:
        var f=time*60.+.0001
        visible=f>=18. and f<99.
        modulate.a=smoothstep(17.,23.,f)*(1.-smoothstep(91.,99.,f))
        return
    visible=time>=.12 and time<3.56
    if not visible:return
    var intensity=smoothstep(.12,.27,time)*(1.0-smoothstep(3.34,3.56,time))
    modulate=Color(1.,1.,1.,intensity)

func _draw():
    var size=35 if large else 28
    var w=ceil(max(regular.get_string_size(left,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x,regular.get_string_size(right,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x))+55.
    var height=130. if large else 104.
    if reply:
        size=31
        w=ceil(regular.get_string_size(REPLY,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x)+48.
        height=69.
    var pad=86. if large else 46.
    var x=maxf(20.,round(speaker.x-pad-w-42.))
    var y=maxf(24.,round(speaker.y-height-(18. if large else 12.)))
    var bounds=Rect2(x,y,w,height)
    var base=Vector2(x+w-4.,y+height*.65)
    var tip=Vector2(speaker.x-pad,speaker.y-6.)
    draw_style_box(box,bounds)
    var path=PackedVector2Array([base+Vector2(1,-10),tip,base+Vector2(0,10)])
    draw_colored_polygon(path,PAPER)
    path[0].x+=2
    path[2].x+=2
    draw_polyline(path,INK,2.,true)
    if reply:
        var baseline=round(y+(height-regular.get_height(size))*.5+regular.get_ascent(size))
        draw_string(regular,Vector2(x,baseline),REPLY,HORIZONTAL_ALIGNMENT_CENTER,w,size,Color.BLACK)
        return
    var line_h=regular.get_height(size)+1
    var top=round(y+height*.5-line_h+regular.get_ascent(size))
    draw_string(regular,Vector2(x,top),left,HORIZONTAL_ALIGNMENT_CENTER,w,size,Color.BLACK)
    draw_string(regular,Vector2(x,top+line_h),right,HORIZONTAL_ALIGNMENT_CENTER,w,size,Color.BLACK)
