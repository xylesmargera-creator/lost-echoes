extends Control

# Native 1920 x 1080 drawing space. All keys, notes and tails use the same
# projection. The colored leading edge and the release cap both cross STRIKE at zero.
const TITLE := preload("res://fonts/kreon_bold.ttf")
const TEXT := preload("res://fonts/jpn/NotoSansCJKjp-Medium.otf")
const BOLD := preload("res://fonts/jpn/NotoSansCJKjp-Bold.otf")
const JUDGE = preload("judgement.gd")
const WHITE := Color("fbf6ff")
const LILAC := Color("c9bcf3")
const PINK := Color("ff80da")
const INK := Color("09081a")
const PALETTE := [Color("46efc3"), Color("ff5487"), Color("ffcd56"), Color("54beff"), Color("bb79ff")]
const TOP := 389.0
const FADE := 193.0
const HIT := 952.0 # key center
const STRIKE := HIT-54.0 # contact plane at the upper illuminated edge
const FRONT := 26.0 # leading rim of the unscaled fret (y=1 + height/2)
const SLOPE := .207
const DEPTH := 1.90
const FAR_SCALE := .40

const SURFACE = preload("concert_panel.gd")
var dialog: SURFACE
var score: SURFACE
var song: SURFACE
var run: JUDGE
var mode: String
var count: int
var digit_age: float
var pulse: float
var resume: bool

func update_frame(state: JUDGE, page: String, seconds_left: float, kick: float, returning: bool) -> void:
    run = state
    mode = page
    # Both countdowns use wall time, even while the song clock is paused.
    count = ceili(seconds_left)
    digit_age = count - seconds_left
    pulse = kick
    resume = returning
    dialog.display(page,state)
    score.display("Score" if page == "LIVE" else "",state)
    song.display("Song" if page == "LIVE" else "",state)
    queue_redraw()
    bloom.queue_redraw()
    legends.queue_redraw()

func _label(text: String, x: float, y: float, size_px: int, color := WHITE, face: Font = TEXT) -> void:
    var span := face.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px)
    var pos := Vector2(roundf(x-span.x*.5),roundf(y + (face.get_ascent(size_px)-face.get_descent(size_px))*.5))
    draw_string_outline(face,pos,text,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px,4,Color(.02,.01,.07,.8*color.a))
    draw_string(face,pos,text,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px,color)

func _shape(x: float, y: float, w: float, h: float, cut: float) -> PackedVector2Array:
    var l := x - w*.5
    var r := x + w*.5
    var t := y - h*.5
    var b := y + h*.5
    if cut >= w*.5:
        return PackedVector2Array([Vector2(l,y),Vector2(x,t),Vector2(r,y),Vector2(x,b)])
    return PackedVector2Array([Vector2(l,y),Vector2(l+cut,t),Vector2(r-cut,t),Vector2(r,y),
            Vector2(r-cut,b),Vector2(l+cut,b),Vector2(l,y)])

func _point(lane: float, y: float) -> Vector2:
    return Vector2(960 + (lane-2) * (55 + (y-TOP)*SLOPE), y)

func _depth(seconds: float) -> float:
    # Match scroll speed to the fret scale so equal time gaps keep the
    # same separation in note heights. Zero seconds lands exactly on STRIKE.
    var remaining := clampf(seconds / DEPTH, -.3, 1.0)
    var scale_at_time := pow(FAR_SCALE, remaining)
    return STRIKE - (STRIKE - TOP) * (1.0 - scale_at_time) / (1.0 - FAR_SCALE)

func fret_scale(contact: float) -> float:
    return FAR_SCALE + (1.0 - FAR_SCALE) * (contact - TOP) / (STRIKE - TOP)

func fret_center(contact: float) -> float:
    return contact-FRONT*fret_scale(contact)

func _strip(start: float, end: float, y1: float, y2: float, color: Color) -> void:
    if y2-y1 < .1:
        return
    # Interpolate vertex opacity along the projected deck. Trims and lanes
    # use the same fade, so no horizontal cut remains in front of the singer.
    if y1 < TOP+FADE:
        var cut := minf(y2,TOP+FADE)
        var a := _fade(color,y1)
        var b := _fade(color,cut)
        draw_polygon(PackedVector2Array([_point(start,y1),_point(end,y1),_point(end,cut),_point(start,cut)]),
                PackedColorArray([a,a,b,b]))
        y1 = cut
    if y2-y1 > .1:
        draw_colored_polygon(PackedVector2Array([_point(start,y1),_point(end,y1),_point(end,y2),_point(start,y2)]),color)

func _fade(c: Color, y: float) -> Color:
    return Color(c,c.a * clampf((y-TOP)/FADE,0.0,1.0))

func _rail(n: float, width_px: float, color: Color) -> void:
    var half_width := width_px*.5
    var a := _point(n,TOP)
    var b := _point(n,TOP+FADE)
    var side := Vector2(half_width,0)
    var clear := Color(color,0)
    draw_polygon(PackedVector2Array([a-side,a+side,b+side,b-side]),PackedColorArray([clear,clear,color,color]))
    draw_line(b,_point(n,1090),color,width_px,true)

var aura: GradientTexture2D
var bloom := preload("bloom.gd").new()
var legends := Control.new()
const RATING := preload("res://fonts/rus/FiraSansExtraCondensed-Bold.ttf")

func _ready() -> void:
    aura = GradientTexture2D.new()
    aura.width = 256
    aura.height = 128
    aura.fill = GradientTexture2D.FILL_RADIAL
    aura.fill_from = Vector2(.5,.5)
    aura.fill_to = Vector2(1,.5)
    var g := Gradient.new()
    g.offsets = PackedFloat32Array([0,.26,.56,1])
    g.colors = PackedColorArray([Color.WHITE,Color(1,1,1,.62),Color(1,1,1,.19),Color(1,1,1,0)])
    aura.gradient = g
    bloom.name = "FretLights"
    add_child(bloom)
    bloom.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    legends.name = "KeyLetters"
    legends.mouse_filter = MOUSE_FILTER_IGNORE
    add_child(legends)
    legends.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    legends.draw.connect(_letters)
    dialog = SURFACE.new("Dialog",aura)
    score = SURFACE.new("Score",aura)
    song = SURFACE.new("Song",aura)
    add_child(dialog)
    add_child(score)
    add_child(song)

func _glow(p: Vector2, width_px: float, height_px: float, c: Color) -> void:
    var dim := Vector2(width_px,height_px)
    draw_texture_rect(aura,Rect2(p-dim*.5,dim),false,c)

func _star(p: Vector2, radius: float, c: Color) -> void:
    var vertices := PackedVector2Array()
    for i in 8:
        var v := Vector2.from_angle(PI*i*.25)
        vertices.append(p + v*Vector2(.74,1)*radius*(1.0 if i%2==0 else .22))
    draw_colored_polygon(vertices,c)

func _board() -> void:
    # One dark gutter per lane boundary. No center strings or crossbars.
    _strip(-.69,4.69,TOP,1090,Color("020209fd"))
    for i in 5:
        var c: Color = PALETTE[i]
        var base := Color("080813").lerp(c,.046)
        _strip(i-.463,i+.463,TOP,1090,base)
        var a := TOP + FADE
        var strength := .26 if run.down[i] else .024
        var clear := Color(c,0)
        var lit := Color(c,strength)
        draw_polygon(PackedVector2Array([_point(i-.46,a),_point(i+.46,a),_point(i+.46,HIT),_point(i-.46,HIT)]),
                PackedColorArray([clear,clear,lit,lit]))
        if i < 4:
            _strip(i+.46,i+.54,TOP,1090,Color("030313"))
            _rail(i+.5,2.4,Color("756c8a"))
    for side in [-1,1]:
        var edge: float = 2+side*2.50
        for line in [[0,3,Color("635794")],[.04,5,Color("8779a7")],[.095,7,Color("403260")],[.14,2,Color("69598c")]]:
            _rail(edge+side*line[0],line[1],line[2])
        for k in 13:
            var y := TOP+16+pow(k,1.28)*24
            var point := _point(edge+side*.095,y)
            draw_colored_polygon(_shape(point.x,y,7+(y-TOP)*.02,13+(y-TOP)*.028,4+(y-TOP)*.009),_fade(Color("705994"),y))
    _strip(-.5,4.5,HIT-22,HIT+22,Color("030310c7"))
    for i in 5:
        _key(i)
        var c: Color = PALETTE[i]
        draw_line(_point(i-.39,STRIKE),_point(i+.39,STRIKE),c.lightened(.36+.24*pulse),4,true)

func _pad(width_px: float, y: float, height_px: float, cut: float, top: Color, bottom: Color, flare := 0.0) -> void:
    # Back and front edges have different projected widths.
    var a := width_px*.5 - flare
    var b := width_px*.5 + flare
    var t := y-height_px*.5
    var e := y+height_px*.5
    var poly := PackedVector2Array([
            Vector2(-a+cut,t), Vector2(a-cut,t), Vector2(a,t+cut), Vector2(b,e-cut),
            Vector2(b-cut,e), Vector2(-b+cut,e), Vector2(-b,e-cut), Vector2(-a,t+cut)])
    draw_polygon(poly,PackedColorArray([top,top,top,bottom,bottom,bottom,bottom,top]))

func _angle(lane: int, p: Vector2, s := 1.0) -> void:
    draw_set_transform_matrix(Transform2D(Vector2(s,0),Vector2((lane-2)*SLOPE*s,s),p))

func _key(i: int) -> void:
    var c: Color = PALETTE[i]
    var center := _point(i,HIT)
    var down: bool = run.down[i]
    var hit := clampf(1-(run.time-run.flashes[i])/.24,0,1)
    var offset := 8.0 if down else hit*4.0
    var light := maxf(hit, .65 if down else 0.0)
    _angle(i,center)
    _glow(Vector2(0,5),229,174,Color(c,.27+.33*light))
    _pad(162,5,129,12,Color("020209"),Color("010107"),9)
    _pad(155,4,120,11,Color("555366"),Color("181528"),9)
    _pad(151,6,114,10,Color("0c0b15"),Color("060511"),9)
    _pad(141,6,100,10,c.darkened(.29),c.darkened(.68),8)
    _pad(141,offset-6,96,10,c.lightened(.20),c.darkened(.25),8)
    _pad(135,offset-6,90,8,Color("11111e"),Color("040408"),8)
    _pad(130,offset-6,85,7,Color("181826").lerp(c,.16+light*.32),Color("090914").lerp(c,.04+light*.18),8)
    # A narrow illuminated lip marks the front of the physical key.
    _pad(113,offset+37,5,2,c.lightened(.25),c)
    _glow(Vector2(0,offset+41),150,31,Color(c,.26+.36*light))
    draw_set_transform(Vector2.ZERO)

func _letters() -> void:
    # Draw last so the passing note can never cover the engraved key legend.
    if run == null or mode == "RESULTS":
        return
    for i in 5:
        var hit := clampf(1-(run.time-run.flashes[i])/.24,0,1)
        var offset := 8.0 if run.down[i] else hit*4.0
        var transform_key := Transform2D(Vector2.RIGHT, Vector2((i-2)*SLOPE,1), _point(i,HIT))
        legends.draw_set_transform_matrix(transform_key)
        var label := "QWERT"[i]
        var text_width := BOLD.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,54).x
        var pos := Vector2(-text_width*.5,offset-9+(BOLD.get_ascent(54)-BOLD.get_descent(54))*.5)
        legends.draw_string_outline(BOLD,pos,label,HORIZONTAL_ALIGNMENT_LEFT,-1,54,7,Color("060615dc"))
        legends.draw_string(BOLD,pos,label,HORIZONTAL_ALIGNMENT_LEFT,-1,54,WHITE)
        legends.draw_set_transform(Vector2.ZERO)
    if mode == "COUNT" and count > 0:
        _countdown()

func _countdown() -> void:
    # The upper drawing layer keeps the outline in front of paused trails.
    const PX := 252
    var word := str(count)
    var width := TITLE.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,PX).x
    # Spring up, overshoot, then settle for the rest of each second.
    var rise := smoothstep(0.0,0.11,digit_age)
    var settle := smoothstep(0.11,0.30,digit_age)
    var rebound := smoothstep(0.30,0.42,digit_age)
    var pop := rise - settle
    var zoom := 0.72 + 0.28*rise + 0.23*pop - 0.04*(settle-rebound)
    var pivot := Vector2(960,535 + 22*(1.0-rise) - 13*pop)
    var origin := Vector2(-width*.5,(TITLE.get_ascent(PX)-TITLE.get_descent(PX))*.5)
    legends.draw_texture_rect(aura,Rect2(700,300,520,470),false,Color("090417e8"))
    legends.draw_set_transform(pivot,0.0,Vector2.ONE*zoom)
    legends.draw_texture_rect(aura,Rect2(-210,-185,420,370),false,Color(1.0,0.05,0.2,0.5*pop))
    legends.draw_string_outline(TITLE,origin+Vector2(0,6),word,HORIZONTAL_ALIGNMENT_LEFT,-1,PX,27,Color("180318"))
    legends.draw_string_outline(TITLE,origin,word,HORIZONTAL_ALIGNMENT_LEFT,-1,PX,19,Color("fc233d"))
    legends.draw_string(TITLE,origin,word,HORIZONTAL_ALIGNMENT_LEFT,-1,PX,Color.WHITE)
    legends.draw_set_transform(Vector2.ZERO)
    if resume and run.active.max() >= 0:
        var prompt := "Press and hold the active keys again"
        var center := Vector2(960-TEXT.get_string_size(prompt,HORIZONTAL_ALIGNMENT_LEFT,-1,30).x*.5,735)
        legends.draw_string_outline(TEXT,center,prompt,HORIZONTAL_ALIGNMENT_LEFT,-1,30,9,INK)
        legends.draw_string(TEXT,center,prompt,HORIZONTAL_ALIGNMENT_LEFT,-1,30,WHITE)

func _fret(lane: int, p: Vector2, s: float) -> void:
    var fade := smoothstep(TOP, TOP+64, p.y) * smoothstep(0.0,.11,run.time)
    if fade < .005:
        return
    _angle(lane,p,s)
    var c := Color(PALETTE[lane],fade)
    _glow(Vector2.ZERO,210,106,Color(c,.56*fade))
    _pad(147,5,55,9,Color(Color("080914"),fade),Color(Color("010108"),fade),4)
    _pad(142,1,50,8,c.lightened(.18),c.darkened(.6),4)
    _pad(138,-3,40,7,c.lightened(.50),c.darkened(.24),3)
    _pad(132,-3,34,6,c.lightened(.14),c,3)
    _pad(118,-16,4,2,c.lightened(.85),c.lightened(.4))
    _pad(124,14,4,2,c.darkened(.38),c.darkened(.16))
    draw_set_transform(Vector2.ZERO)

func _note(i: int, holding: bool) -> void:
    var n: Array = run.notes[i]
    var t: float = n[0]-run.time
    if t >= DEPTH:
        return
    var lane := int(n[1])
    var c := Color(PALETTE[lane],smoothstep(0.0,.11,run.time))
    var contact := STRIKE if holding else _depth(t)
    var y := STRIKE if holding else fret_center(contact)
    var p := _point(lane,y)
    if n[2] > 0:
        var tail := _depth(n[3]-run.time)
        _strip(lane-.19,lane+.19,tail,y,c.darkened(.56))
        _strip(lane-.14,lane+.14,tail,y,c)
        _strip(lane-.055,lane+.055,tail,y,WHITE if holding else c.lightened(.5))
        draw_line(_point(lane-.20,tail),_point(lane+.20,tail),Color(WHITE,smoothstep(TOP,TOP+64,tail)),5,true)
    if not holding:
        _fret(lane,p,fret_scale(contact))

func shows_notes() -> bool:
    return mode == "LIVE" or (mode == "COUNT" and resume)

func _traffic() -> void:
    var end := run.cursor
    while end < run.notes.size() and run.notes[end][0]-run.time < DEPTH:
        end += 1
    for i in range(end-1,run.cursor-1,-1):
        if run.status[i] == 0:
            _note(i,false)
    for i in 5:
        if run.active[i] >= 0:
            _note(run.active[i], true)
        var age: float = (run.time-run.flashes[i])/.31
        if age >= 1.0:
            continue
        var p := _point(i,STRIKE)
        var c: Color = PALETTE[i]
        _glow(p,220,165,Color(c,(1-age)*.55))
        for k in 9:
            var spark := p+Vector2((k-4)*21*age,-(90+58*sin(k*7.0))*age + age*age*42)
            _star(spark,9,Color(c.lightened(.53),1-age))

func _hud() -> void:
    # Floating streak type sits directly over the stage, outside the fretboard.
    var mult := run.multiplier()
    var progress := run.combo%10
    var age := maxf(0,run.time-run.feedback_time)
    var bump := .14*sin(23*age)*exp(-age*9) if run.feedback!="" else 0.0
    var ink: Color = [LILAC,Color("84dcff"),PINK,Color("ffce66")][mult-1]
    var origin := Vector2(429,654)
    _glow(origin,395,247,Color(INK,.84))
    draw_set_transform(origin,-.045,Vector2.ONE*(1+bump))
    var value := "%dx" % mult
    _label(value,1,-17,103,Color("281432"),RATING)
    _label(value,0,-23,103,ink,RATING)
    draw_set_transform(Vector2.ZERO)
    _label("%d hit%s" % [run.combo,"" if run.combo==1 else "s"],429,699,35,WHITE,TITLE)
    var next := "%d more for %dx" % [10-progress,mult+1]
    _label("Max multiplier" if mult==4 else next,429,741,23,ink,BOLD)
    if run.grace_note:
        var status := "Next mistake resets" if run.grace_used else "Grace Note ready"
        _label(status,429,779,22,PINK if run.grace_used else Color("ffdb83"),BOLD)
    _rating()

func _rating() -> void:
    var age := run.time - run.feedback_time
    if age < 0 or age > .58:
        return
    var c: Color = [Color("ffcd57"),Color("59edff"),Color("ca9bff"),Color("ff637c")][run.grade]
    var fade := 1.0-smoothstep(.35,.58,age)
    var pop := 1.0+.21*sin(age*30.0)*exp(-age*11.0)
    var x := 1496.0
    var y := 656.0 - 41.0*age + 14.0*exp(-age*27)
    var word := run.feedback.to_upper()
    draw_set_transform(Vector2(x,y),-.065,Vector2.ONE*pop)
    var w := RATING.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,69).x
    _glow(Vector2.ZERO,w+213,176,Color(INK,.98*fade))
    _glow(Vector2.ZERO,w+113,119,Color(c,.33*fade))
    for side in [-1,1]:
        var tip: float = side*(w*.5+16)
        var v := Vector2(tip,3)
        var fly := 1.0-exp(-age*18.0)
        var tip2 := v+Vector2(side*(23+fly*61),-6)
        draw_colored_polygon(PackedVector2Array([v+Vector2(0,-4),v+Vector2(0,5),tip2]),Color(c,fade))
        _star(v,12,Color(WHITE,fade))
        for k in 4:
            var offset := Vector2(side*(10+k*16)*fly, (28+k*11)*(-1 if k%2 else 1)*fly)
            _star(v+offset, (10-k)*maxf(0,1.0-age*2.7)+.3,Color(c.lightened(.43),fade))
    var pos := Vector2(-w*.5, (RATING.get_ascent(69)-RATING.get_descent(69))*.5)
    draw_string_outline(RATING,pos+Vector2(0,6),word,HORIZONTAL_ALIGNMENT_LEFT,-1,69,11,Color(INK,fade))
    draw_string_outline(RATING,pos+Vector2(0,3),word,HORIZONTAL_ALIGNMENT_LEFT,-1,69,7,Color(c.darkened(.56),fade))
    draw_string_outline(RATING,pos,word,HORIZONTAL_ALIGNMENT_LEFT,-1,69,4,Color(c,fade))
    draw_string(RATING,pos,word,HORIZONTAL_ALIGNMENT_LEFT,-1,69,Color(WHITE,fade))
    if run.bonus>0:
        _label("+%d" % run.bonus,0,66,35,Color(c.lightened(.45),fade),BOLD)
    draw_set_transform(Vector2.ZERO)

func _draw() -> void:
    if run == null:
        return
    if mode != "RESULTS":
        _board()
    match mode:
        "LIVE", "COUNT":
            if shows_notes():
                _traffic()
            if mode == "LIVE":
                _hud()
