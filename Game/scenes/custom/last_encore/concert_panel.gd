extends Panel

# Square-cornered shared Deep Void glass is attached by NLastEncoreTest.
# Only the concert's lettering and the fine inner rules are painted here.
const TITLE := preload("res://fonts/kreon_bold.ttf")
const TEXT := preload("res://fonts/jpn/NotoSansCJKjp-Medium.otf")
const BOLD := preload("res://fonts/jpn/NotoSansCJKjp-Bold.otf")
const JUDGE = preload("judgement.gd")
const PEARL := Color("f5f2ff")
const BODY := Color("e3e3f5")
const MUTED := Color("b4bad8")
const ROSE := Color("f5a6de")
const RULE := Color("9ba5d14c")
const GRADES := [Color("ffdb91"), Color("85e4ff"), Color("cab1ff"), Color("ff8c9f")]
const RANK_INK := [Color("cdbaff"), Color("82e3ff"), Color("99f1d0"), Color("ffabe4"), Color("ffe09c")]
# Keep the dialogue surfaces and their sibling buttons aligned above the lanes.
const DIALOG_LIFT := 90.0
const BOUNDS := {
    "READY": Rect2(528,405-DIALOG_LIFT,864,450),
    "PAUSED": Rect2(555,408-DIALOG_LIFT,810,390),
    "RESULTS": Rect2(420,270,1080,540),
    "UNAVAILABLE": Rect2(564,546,792,192),
    "Score": Rect2(39,36,279,117),
    "Song": Rect2(1461,36,420,117)
}

# Only the developer host opts in. Keep the assigned band to distinguish a preview override.
var preview_default := -1
var spectator := false
const PICKER_HEIGHT := 76.0
var state: JUDGE
var page := ""
var wash: Texture2D

func _init(id: String, gradient: Texture2D) -> void:
    name = "ConcertGlass" + id
    mouse_filter = MOUSE_FILTER_IGNORE
    wash = gradient
    hide()

func display(next: String, run: JUDGE) -> void:
    var changed := next != page or state != run
    page = next
    state = run
    if changed:
        visible = BOUNDS.has(page)
        if visible:
            var bounds: Rect2 = BOUNDS[page]
            if page == "READY" and preview_default >= 0:
                bounds = bounds.grow_side(SIDE_TOP,PICKER_HEIGHT)
            position = bounds.position
            size = bounds.size
    if visible and (changed or page == "Score" or page == "Song"):
        queue_redraw()

func _text(s: String, x: float, y: float, px: int, color := BODY, face: Font = TEXT) -> void:
    var w := face.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
    var base := (face.get_ascent(px)-face.get_descent(px))*.5
    draw_string(face,Vector2(roundf(x-w*.5),roundf(y+base)),s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,color)

func _gem(p: Vector2, r: float, ink: Color) -> void:
    var v := Vector2(0,r*1.35)
    var h := Vector2(r,0)
    draw_colored_polygon(PackedVector2Array([p-v,p+h,p+v,p-h]),ink)
    draw_colored_polygon(PackedVector2Array([p-v,p+h,p+v]),ink.darkened(.32))

func _title(s: String, y: float, px := 54) -> void:
    var x := size.x*.5
    if page=="READY" and preview_default>=0:
        while px>36 and TITLE.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>404:
            px-=1
    var inset := TITLE.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x*.5+36
    _text(s,x,y,px,PEARL,TITLE)
    for side in [-1,1]:
        var start := Vector2(x+side*inset,y+2)
        var end := Vector2(x+side*minf(inset+145,x-(150 if page=="READY" and preview_default>=0 else 65)),y+2)
        draw_line(start,end,Color("c5b7df88"),1.4,true)
        _gem(start,5,Color("d9c6f5"))
        _gem(end-Vector2(side*10,0),3,Color("a58ebf"))

func _divider(y: float) -> void:
    draw_line(Vector2(66,y),Vector2(size.x-66,y),RULE,1.3,true)

func _tiers(y: float) -> void:
    var mid := size.x*.5
    for i in 3:
        var x := mid+(i-1)*222
        _text("%d hits" % (10*(i+1)),x-34,y,24,BODY)
        _text("%dx" % (i+2),x+46,y-2,36,ROSE,TITLE)
        if i < 2:
            draw_line(Vector2(x+111,y-14),Vector2(x+111,y+14),RULE,1.5,true)

func _clock(seconds: float) -> String:
    return "%d:%02d" % [floori(seconds/60),int(seconds)%60]

func _points(value: int) -> String:
    if value < 1000:
        return str(value)
    return "%d,%03d" % [floori(value/1000.0),value%1000]

func _level() -> String:
    var override_active := preview_default >= 0 and state.difficulty != preview_default
    var suffix := " (Dev)" if override_active else ""
    return "Peril %d   /   %s%s" % [state.peril,JUDGE.LEVELS[state.difficulty],suffix]

func _accuracy_label() -> String:
    var value: float = state.accuracy()
    # Long charts can round a single Good or Great up to a perfect display.
    if value >= 99.95 and value < 100.0:
        return "%.2f%%" % minf(99.99,value)
    return "%.1f%%" % value

func _milestones(y: float, left: float, right: float, px: int) -> void:
    var rank := state.result_rank()
    var start := Vector2(left,y)
    var end := Vector2(right,y)
    var tip := start.lerp(end,clampf(float(state.score)/state.perfect_score,0.,1.))
    var ink: Color = RANK_INK[rank]
    draw_line(start,end,Color("4c5476"),5)
    if state.score > 0:
        draw_line(start,tip,ink,5)
        draw_line(start-Vector2(0,1),tip-Vector2(0,1),Color(PEARL,.65),1)
    for i in JUDGE.MARKS.size():
        var pos := start.lerp(end,JUDGE.MARKS[i]*.01)
        var reached := rank > i
        var selected := rank == i+1
        var color: Color = RANK_INK[i+1] if reached else MUTED
        var height := 14 if selected else 10
        draw_line(pos-Vector2(0,height),pos+Vector2(0,height),color,3,true)
        if reached:
            _gem(pos,10 if selected else 7,color)
            _gem(pos,4 if selected else 2,PEARL)
        _text(JUDGE.RANKS[i+1],pos.x,y-29,px,color,TITLE)
    _gem(tip,6,PEARL)

func _results() -> void:
    var x := size.x*.5
    var rank := state.result_rank()
    var ink: Color = RANK_INK[rank]
    var left := 267.0
    var right := 759.0
    _title("Show complete",55,50)
    _text(state.title+"    /    "+_level(),x,106,23,MUTED)
    _divider(138)
    draw_texture_rect(wash,Rect2(28,140,478,173),false,Color(ink,.115))
    _text(JUDGE.RANKS[rank],left,177,38,ink,TITLE)
    _text(_points(state.score),left,238,77,PEARL,TITLE)
    _text("Score",left,291,22,MUTED)
    draw_line(Vector2(478,162),Vector2(478,293),RULE,1.5,true)
    var stats := [_accuracy_label(),str(state.best),"%d / %d" % [state.held,state.total_holds]]
    for i in 3:
        var col := right+(i-1)*174
        _text(["Accuracy","Best combo","Holds"][i],col,171,22,MUTED)
        _text(stats[i],col,206,34,PEARL,TITLE)
    for i in 4:
        var col := right+(i-1.5)*133
        _text(JUDGE.GRADES[i],col,254,21,GRADES[i],BOLD)
        _text(str(state.counts[i]),col,286,29,PEARL)
    _divider(321)
    _milestones(398.,83.,965.,25)

func _draw() -> void:
    if state == null or page.is_empty():
        return
    var x := size.x*.5
    var compact := size.y < 140
    draw_texture_rect(wash,Rect2(0,0,size.x,125 if compact else 214),false,Color("9878c121"))
    draw_rect(Rect2(Vector2(7,7),size-Vector2(14,14)),Color("a3b6ea38"),false,1.15)
    match page:
        "READY":
            _text("LAST ENCORE    /    "+_level(),x,43,21,ROSE,BOLD)
            _title(state.title,96)
            if preview_default >= 0:
                draw_set_transform(Vector2(0,PICKER_HEIGHT))
            _text("Press Q W E R T when notes reach the lit edges.",x,163,27)
            var tip := "One key at a time. Hold until the trail ends." if state.difficulty==0 else "Play pairs together. Hold until the trail ends."
            _text(tip,x,203,26)
            _divider(240)
            _tiers(274)
            var rule := "Grace Note protects your multiplier until your second mistake." if state.grace_note else "A miss resets your multiplier to 1x."
            _text(rule,x,314,22,MUTED)
            draw_set_transform(Vector2.ZERO)
        "PAUSED":
            _title("Paused",66)
            if spectator:
                _text(state.title,x,155,37,ROSE,TITLE)
                _text("VIP front row",x,213,26,MUTED)
                return
            for i in 3:
                var col := x+(i-1)*218
                _text(JUDGE.GRADES[i],col-30,133,26,GRADES[i],BOLD)
                _text(str(JUDGE.POINTS[i]),col+58,133,28,PEARL,TITLE)
            _text("Each half-beat you hold adds 25 points.",x,178,24,MUTED)
            _divider(209)
            _tiers(243)
        "RESULTS":
            _results()
        "UNAVAILABLE":
            _title("Track unavailable",63,45)
            _text("Restore the local song files to play.",x,136,26,MUTED)
        "Score":
            _text("S C O R E",x,32,19,MUTED,BOLD)
            _text("%06d" % state.score,x,74,50,PEARL,TITLE)
        "Song":
            # Leave a gap before the live timer, including on longer titles.
            var title_px := 29
            while title_px>17 and TITLE.get_string_size(state.title,HORIZONTAL_ALIGNMENT_LEFT,-1,title_px).x>204:
                title_px-=1
            _text(state.title,120,43,title_px,PEARL,TITLE)
            _text(_clock(state.time)+" / "+_clock(state.duration),320,44,21,MUTED)
            var left := Vector2(36,81)
            var right := Vector2(size.x-36,81)
            var tip := left.lerp(right,clampf(state.time/state.duration,0,1))
            draw_line(left,right,Color("404461"),5)
            draw_line(left,tip,ROSE,5)
            _gem(tip,6,PEARL)
