extends Control

signal exit_requested
signal show_completed(rank: int)
signal watch_completed

var spectator := false
const VIP_REVEAL_SECONDS := 0.4
const VIP_LISTEN_SECONDS := 5.0
const VIP_FADE_SECONDS := 1.0
var watch_start := 0.0
var curtain: ColorRect

const ART := "res://assets/custom/events/last_encore/"
# Keep each recording and its authored difficulty charts together.
# An empty slot is excluded from that Peril's normal random selection.
# The developer picker, performances and VIP draws share this roster.
# Match -7.4 LUFS before common output headroom.
# VIP offsets are in source seconds, including the sung pickups before the downbeat.
const SONGS := [
    {"title":"Higher and Higher", "file":"higher_and_higher.mp3", "chorus":75.26, "gain_db":4.8, "charts":["higher_easy.json","higher_medium.json","higher_hard.json"]},
    {"title":"Thunder in your veins", "file":"thunder_in_your_veins.mp3", "chorus":130.30, "gain_db":5.8, "charts":["thunder_easy.json","thunder_medium.json","thunder_hard.json"]},
    {"title":"I", "file":"i.mp3", "chorus":83.86, "gain_db":5.4, "charts":["i_easy.json","i_medium.json","i_hard.json"]}
]
const JUDGE = preload("judgement.gd")
const HIGHWAY = preload("highway.gd")
const DIALOG_LIFT := HIGHWAY.SURFACE.DIALOG_LIFT
const FIXTURE = preload("fixture.gdshader")
const BEAMS = preload("beams.gdshader")
const KEYS := [KEY_Q, KEY_W, KEY_E, KEY_R, KEY_T]
const SIZE := Vector2(1920,1080)
const OPENING_GAP := 1.0
const KICK_RELEASE := .215
var kick_times := PackedFloat64Array()
var kick_strengths := PackedFloat32Array()
var song_index := -1
var available_songs: Array[int] = []
var song_buttons: Array[Button] = []
var preferred_difficulty := 0
var shake_strength := 1.0
# Set by the host from the selected Echo before the scene enters the tree.
var peril := 1
var grace_note := false
var difficulty := 0
var allow_difficulty_selection := false
var difficulty_buttons: Array[Button] = []
enum Mode { READY, COUNT, LIVE, PAUSED, RESULTS, UNAVAILABLE }

var canvas := Control.new()
var scenery := Control.new()
var audience := preload("crowd.gd").new()
var sparks := preload("rail_sparks.gd").new()
var stage_art: TextureRect
var stage_light := ShaderMaterial.new()
var view := HIGHWAY.new()
var track := AudioStreamPlayer.new()
var count_cue := AudioStreamPlayer.new()
var sounded_digit := 0
# Pivot, fixture width and mounting angle. The hardware continues outside the frame.
const MOUNTS := [
    Vector4(196,1061,314,0), Vector4(1724,1061,314,0),
    Vector4(-12,336,242,PI/2), Vector4(1932,336,242,-PI/2)
]
var lamps: Array[ShaderMaterial] = []
var lights := ShaderMaterial.new()
var primary: Button
var leave: Button
var pause_button: Button
var chart: Dictionary
var run: JUDGE
var mode := Mode.READY
var count_until_us := 0
var ambient := 0.0
var resuming := false
var latency := 0.0
var started := false
var completed := false

func _ready() -> void:
    var backdrop := ColorRect.new()
    backdrop.color = Color("05040e")
    add_child(backdrop)
    backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    canvas.name = "Stage"
    canvas.size = SIZE
    canvas.clip_contents = true
    add_child(canvas)
    resized.connect(_fit)
    _fit()
    # Move the stage and the light rig together. The highway, keys, HUD
    # and click targets have their own fixed projection.
    scenery.name = "Scenery"
    scenery.size = SIZE
    scenery.pivot_offset = SIZE*.5
    scenery.mouse_filter = MOUSE_FILTER_IGNORE
    canvas.add_child(scenery)
    stage_art = _texture("Alexis", preload("res://assets/custom/events/last_encore/alexis.png"), Vector2.ZERO, SIZE)
    stage_art.pivot_offset = Vector2(SIZE.x*.5,SIZE.y)
    stage_light.shader = preload("stage_pulse.gdshader")
    stage_art.material = stage_light
    for i in MOUNTS.size():
        lamps.append(_lamp(["LowerLeft","LowerRight","WingLeft","WingRight"][i],MOUNTS[i]))
    var light := ColorRect.new()
    light.name = "Light"
    light.size = SIZE
    lights.shader = BEAMS
    light.material = lights
    scenery.add_child(light)
    sparks.board = view
    canvas.add_child(audience)
    canvas.add_child(sparks)
    view.name = "Highway"
    view.size = SIZE
    view.mouse_filter = MOUSE_FILTER_IGNORE
    canvas.add_child(view)
    canvas.add_child(audience.front)
    primary = _button("Primary", "Start show", 310, 72, _confirm)
    leave = _button("Leave", "Back", 190, 62, _leave)
    pause_button = _button("Pause", "Pause", 150, 58, suspend)
    track.name = "Song"
    track.bus = &"Music"
    track.finished.connect(_finish)
    add_child(track)
    count_cue.name = "CountCue"
    count_cue.bus = &"SFX"
    count_cue.stream = preload("res://assets/custom/audio/events/last_encore_count.wav")
    add_child(count_cue)
    if allow_difficulty_selection:
        view.dialog.preview_default = difficulty
        var group := ButtonGroup.new()
        for i in JUDGE.LEVELS.size():
            var label: String = JUDGE.LEVELS[i]
            var choice := _button("Difficulty"+label,label,196,56,_choose_difficulty.bind(i))
            choice.position = Vector2(862+(i-1)*216,467-DIALOG_LIFT)
            choice.toggle_mode = true
            choice.button_group = group
            difficulty_buttons.append(choice)
        for step in [-1,1]:
            var prev: bool = step < 0
            var arrow := _button("PreviousSong" if prev else "NextSong","<" if prev else ">",86,50,_step_song.bind(step))
            arrow.position = Vector2(570 if prev else 1264,400-DIALOG_LIFT)
            arrow.tooltip_text = "Previous song" if prev else "Next song"
            song_buttons.append(arrow)
    preferred_difficulty = difficulty
    available_songs = _pool(-1 if allow_difficulty_selection else difficulty)
    # A local draw must not advance any expedition or encounter random stream.
    if not allow_difficulty_selection and available_songs.size() > 1:
        var rng := RandomNumberGenerator.new()
        rng.randomize()
        var pick := available_songs[rng.randi_range(0,available_songs.size()-1)]
        available_songs.erase(pick)
        available_songs.push_front(pick)
    for index in available_songs:
        if _load_song(index):
            _mode(Mode.READY)
            return
    # Leave the unavailable screen and Back button functional without audio.
    _load_chart(0,difficulty)
    _mode(Mode.UNAVAILABLE)

func _has_chart(index: int, band: int) -> bool:
    var file: String = SONGS[index].charts[band]
    return not file.is_empty() and FileAccess.file_exists(ART+file)

func _pool(band: int) -> Array[int]:
    var result: Array[int] = []
    for i in SONGS.size():
        if not FileAccess.file_exists(ART+"local_track/"+SONGS[i].file):
            continue
        for k in JUDGE.LEVELS.size():
            if (band < 0 or band == k) and _has_chart(i,k):
                result.append(i)
                break
    return result

func _step_song(step: int) -> void:
    if not allow_difficulty_selection or mode != Mode.READY or available_songs.size()<2:
        return
    var pos := available_songs.find(song_index)
    for distance in range(1,available_songs.size()):
        var i := available_songs[posmod(pos+step*distance,available_songs.size())]
        if _load_song(i):
            return

func _load_song(index: int) -> bool:
    var band := preferred_difficulty
    if not _has_chart(index,band):
        if not allow_difficulty_selection:
            return false
        for k in JUDGE.LEVELS.size():
            if _has_chart(index,k):
                band = k
                break
    var path: String = ART+"local_track/"+SONGS[index].file
    if not FileAccess.file_exists(path) or not _has_chart(index,band):
        return false
    var stream := AudioStreamMP3.load_from_buffer(FileAccess.get_file_as_bytes(path))
    if stream == null or not _load_chart(index,band,stream):
        return false
    stream.loop = false
    track.stream = stream
    _load_kicks(SONGS[index].file)
    _apply_song_gain()
    return true

func _apply_song_gain(envelope: float = 1.0) -> void:
    # Thunder reaches +3.8 dBTP after matching. Taper the top 5.5 dB
    # equally for all songs to leave 4.125 dB of headroom at full volume.
    var output_db := AudioServer.get_bus_volume_db(0)
    var music := AudioServer.get_bus_index(track.bus)
    if music > 0:
        output_db += AudioServer.get_bus_volume_db(music)
    var trim_db := 0.75 * maxf(0.0, output_db + 5.5)
    var level_db: float = SONGS[song_index].gain_db - trim_db + linear_to_db(maxf(envelope,0.0001))
    if not is_equal_approx(track.volume_db, level_db):
        track.volume_db = level_db

func _load_chart(index: int, band: int, stream: AudioStreamMP3 = null) -> bool:
    var path: String = ART+SONGS[index].charts[band]
    var data = JSON.parse_string(FileAccess.get_file_as_string(path))
    if not (data is Dictionary) or not data.has("notes") or data.notes.is_empty():
        return false
    if stream != null and absf(stream.get_length()-data.duration) > .15:
        return false
    song_index = index
    difficulty = band
    chart = data
    chart.title = SONGS[index].title
    chart.peril = peril
    chart.difficulty = band
    run = JUDGE.new(chart, grace_note)
    if not difficulty_buttons.is_empty():
        for i in difficulty_buttons.size():
            var enabled := _has_chart(index,i)
            difficulty_buttons[i].disabled = not enabled
            difficulty_buttons[i].tooltip_text = "" if enabled else "No "+JUDGE.LEVELS[i]+" chart for "+run.title
        difficulty_buttons[band].button_pressed = true
    return true

func _choose_difficulty(index: int) -> void:
    if not allow_difficulty_selection or mode != Mode.READY or index == difficulty:
        return
    if _has_chart(song_index,index) and _load_chart(song_index,index,track.stream as AudioStreamMP3):
        preferred_difficulty = index

func _fit() -> void:
    var ratio := minf(size.x / SIZE.x, size.y / SIZE.y)
    canvas.scale = Vector2.ONE * ratio
    canvas.position = (size - SIZE * ratio) * 0.5

func _texture(label: String, image: Texture2D, pos: Vector2, dimensions: Vector2) -> TextureRect:
    var art := TextureRect.new()
    art.name = label
    art.texture = image
    art.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
    art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    art.position = pos
    art.size = dimensions
    art.mouse_filter = MOUSE_FILTER_IGNORE
    scenery.add_child(art)
    return art

func _lamp(label: String, mount: Vector4) -> ShaderMaterial:
    var half_size := Vector2.ONE * mount.z * .5
    var art := _texture(label, preload("res://assets/custom/events/last_encore/reflector.png"),
            Vector2(mount.x,mount.y)-half_size, 2.0*half_size)
    art.pivot_offset = half_size
    art.rotation = mount.w
    var mat := ShaderMaterial.new()
    mat.shader = FIXTURE
    art.material = mat
    return mat

func _button(label: String, title: String, w: int, h: int, action: Callable) -> Button:
    var b := Button.new()
    b.name = label
    b.text = title
    b.size = Vector2(w,h)
    b.focus_mode = FOCUS_NONE
    b.pressed.connect(action)
    canvas.add_child(b)
    return b

func _mode(next: int) -> void:
    if mode == Mode.COUNT:
        count_cue.stop()
    sounded_digit = 0
    stage_light.set_shader_parameter("lift",0.0)
    mode = next
    view.visible = not spectator or mode == Mode.PAUSED
    if spectator:
        curtain.visible = mode == Mode.LIVE
    if mode != Mode.LIVE:
        scenery.position = Vector2.ZERO
        scenery.scale = Vector2.ONE
        sparks.follow(false,0.0,0.0)
        if mode in [Mode.READY,Mode.RESULTS,Mode.UNAVAILABLE]:
            audience.follow(false,1.0,0.0)
    # Keep the singer above the centered results without moving the board during play.
    stage_art.scale = Vector2.ONE * (1.058 if mode == Mode.RESULTS else 1.0)
    for choice in difficulty_buttons:
        choice.visible = mode == Mode.READY
    for arrow in song_buttons:
        arrow.visible = mode == Mode.READY and available_songs.size()>1
    primary.visible = mode in [Mode.READY, Mode.PAUSED]
    leave.visible = mode in [Mode.READY, Mode.PAUSED, Mode.RESULTS, Mode.UNAVAILABLE]
    pause_button.visible = mode in [Mode.COUNT, Mode.LIVE]
    # Keep Pause steady from the countdown through play. VIP has no song panel.
    var song_bounds: Rect2 = HIGHWAY.SURFACE.BOUNDS["Song"]
    pause_button.position = Vector2(song_bounds.end.x - pause_button.size.x,
        42.0 if spectator else song_bounds.end.y + 16.0)
    primary.text = "Resume" if mode == Mode.PAUSED else "Start show"
    primary.position = Vector2(698,676-DIALOG_LIFT) if mode == Mode.PAUSED else Vector2(805,750-DIALOG_LIFT)
    leave.text = "Leave show" if mode == Mode.PAUSED else ("Continue" if mode == Mode.RESULTS else "Back")
    leave.position = Vector2(1032,681-DIALOG_LIFT) if mode == Mode.PAUSED else (Vector2(865,719) if mode == Mode.RESULTS else Vector2(40,42))

func watch() -> void:
    if mode != Mode.READY or spectator:
        return
    spectator = true
    view.dialog.spectator = true
    # Cover the full stage, including the additive beams and rotating fixtures.
    curtain = ColorRect.new()
    curtain.name = "Curtain"
    curtain.color = Color.BLACK
    curtain.mouse_filter = MOUSE_FILTER_IGNORE
    add_child(curtain)
    curtain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    latency = AudioServer.get_output_latency()
    _apply_song_gain()
    watch_start = SONGS[song_index].chorus
    run.time = watch_start
    track.play(watch_start)
    started = true
    _mode(Mode.LIVE)

func _confirm() -> void:
    if mode == Mode.PAUSED:
        if spectator:
            track.stream_paused = false
            _mode(Mode.LIVE)
        else:
            _count_in()
    elif mode == Mode.READY:
        begin()
    elif mode == Mode.RESULTS:
        _leave()

func begin() -> void:
    # Each instance owns exactly one performance. Resume never seeks to zero.
    if mode != Mode.READY:
        return
    run.down.fill(false)
    _count_in()

func _count_in() -> void:
    # Each start or resume gives three full wall-clock seconds, including
    # when the player paused during a previous countdown.
    resuming = started
    count_until_us = Time.get_ticks_usec() + 3_000_000
    _mode(Mode.COUNT)

func stop_track() -> void:
    count_cue.stop()
    track.stop()
    track.stream_paused = false
    started = false

func suspend() -> void:
    if mode in [Mode.COUNT, Mode.LIVE]:
        if mode == Mode.LIVE:
            _sync()
            track.stream_paused = true
        run.down.fill(false)
        _mode(Mode.PAUSED)

func _notification(what: int) -> void:
    if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready():
        suspend()

func _leave() -> void:
    if completed:
        return
    stop_track()
    if mode == Mode.RESULTS:
        completed = true
        leave.disabled = true
        show_completed.emit(run.result_rank())
    else:
        exit_requested.emit()

func _input(event: InputEvent) -> void:
    if not is_visible_in_tree() or not (event is InputEventKey):
        return
    var key: Key = event.keycode
    if key not in KEYS and key not in [KEY_ESCAPE,KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]:
        key = event.physical_keycode
    var lane := KEYS.find(key)
    if lane < 0 and key not in [KEY_ESCAPE,KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]:
        return
    get_viewport().set_input_as_handled()
    if event.echo or (spectator and lane >= 0):
        return
    if lane >= 0:
        if mode == Mode.READY:
            # Let the player test the five keys before committing to a take.
            run.down[lane] = event.pressed
        elif mode == Mode.LIVE:
            _sync()
            run.press(lane, event.pressed)
        elif mode == Mode.COUNT and resuming and run.active[lane] >= 0:
            run.down[lane] = event.pressed
    elif event.pressed:
        if key == KEY_ESCAPE:
            if mode in [Mode.LIVE,Mode.COUNT]:
                suspend()
            elif mode == Mode.PAUSED:
                _confirm()
            else:
                _leave()
        else:
            _confirm()

func _sync() -> void:
    # Interpolate between audio mixes at input time as well as each drawn frame.
    if track.playing:
        var audible := track.get_playback_position() + AudioServer.get_time_since_last_mix() - latency
        if spectator:
            run.time = clampf(audible,run.time,run.duration)
        else:
            run.advance(minf(audible, run.duration))

func _watch_frame() -> void:
    # Drive both fades from the audible position. Pausing freezes the excerpt.
    var elapsed := run.time - watch_start
    var end_time := VIP_LISTEN_SECONDS + VIP_FADE_SECONDS
    var fade := smoothstep(VIP_LISTEN_SECONDS,end_time,elapsed)
    # Reveal the stage from the invitation blackout on the first beat.
    # Only the closing fade changes the song's gain.
    curtain.color.a = maxf(1.0-smoothstep(0.0,VIP_REVEAL_SECONDS,elapsed),fade)
    _apply_song_gain(1.0-fade)
    if elapsed >= end_time:
        track.stop()
        _finish()

func _finish() -> void:
    if started and spectator and not completed:
        completed = true
        started = false
        watch_completed.emit()
    elif started:
        run.advance(run.duration)
        started = false
        _mode(Mode.RESULTS)

func _load_kicks(recording: String) -> void:
    # Each row is [drum attack in source seconds, measured strength].
    # These belong to the recording, independent of playable note density.
    kick_times.clear()
    kick_strengths.clear()
    var path := ART + "kick_hits.json"
    if FileAccess.file_exists(path):
        var maps = JSON.parse_string(FileAccess.get_file_as_string(path))
        if maps is Dictionary and maps.get(recording) is Array:
            for hit in maps[recording]:
                kick_times.append(hit[0])
                kick_strengths.append(hit[1])
    if kick_times.is_empty():
        push_warning("No drum lighting map for " + recording)

func _kick_pulse(seconds: float) -> float:
    # Sample the audible clock, including after pauses and skipped frames.
    # Close doubles overlap softly. Longer rests return to complete stillness.
    var i := kick_times.bsearch(seconds, false) - 1
    var lift := 0.0
    while i >= 0:
        var age := seconds - kick_times[i]
        if age >= KICK_RELEASE:
            break
        var energy := kick_strengths[i] * (1.0 - smoothstep(.028, KICK_RELEASE, age))
        lift += (1.0 - lift) * energy
        i -= 1
    return lift

func _stage_beat(lift: float) -> void:
    stage_light.set_shader_parameter("lift",lift)
    stage_art.scale = Vector2.ONE * (1.0 + .009*lift*clampf(shake_strength,0.0,1.0))

func _cheer(delta: float, beats: float, pulse: float) -> void:
    # Pausing and the resume count freeze the crowd on the same music frame.
    var full := spectator or run.multiplier() == 4
    audience.follow(full,delta,beats)
    sparks.follow(full and not spectator,beats,run.beat,pulse)
    if not full or shake_strength <= 0.0:
        scenery.position = Vector2.ZERO
        scenery.scale = Vector2.ONE
        return
    var strength := minf(1.65,shake_strength) * smoothstep(.0,.54,audience.lift)
    # Continuous small tremor and a vertical accent on each drum strike.
    var phase := run.time * TAU
    var x := 1.65*sin(phase*7.3)+.8*cos(phase*11.7)
    var y := 1.52*cos(phase*8.6)+.73*sin(phase*4.4)+2.25*pulse
    scenery.position = Vector2(x,y)*strength
    scenery.scale = Vector2.ONE * (1.0+.0095*strength)

func _process(delta: float) -> void:
    ambient += delta
    var remaining := 0.0
    var lead_in := 0.0 if resuming else OPENING_GAP
    if not spectator and mode in [Mode.COUNT, Mode.LIVE]:
        _apply_song_gain()
    if mode == Mode.COUNT:
        remaining = (count_until_us - Time.get_ticks_usec()) / 1_000_000.0
        # The opening gap belongs to the stage, outside the audio timeline.
        # Resume has no extra gap and leaves the paused notes in view.
        if remaining + lead_in <= 0.0:
            latency = AudioServer.get_output_latency()
            if resuming:
                track.stream_paused = false
            else:
                track.play()
            started = true
            _mode(Mode.LIVE)
    if mode == Mode.LIVE:
        _sync()
    var playing := mode in [Mode.COUNT,Mode.LIVE]
    var t := (run.time if mode != Mode.COUNT or resuming else -remaining - lead_in) if playing else ambient
    var beats := (t - run.first) / run.beat
    # Tempo still steers the moving fixtures and crowd choreography.
    # Only the drum recording drives the synchronized lighting and zoom.
    var pulse := _kick_pulse(run.time) if mode == Mode.LIVE else 0.18
    if mode == Mode.LIVE:
        _stage_beat(pulse)
        _cheer(delta,beats,pulse)
    var phase := beats * TAU / 16.0
    var angles := Vector4(
            .50 + .31 * sin(phase),
            -.50 - .31 * sin(phase + 1.3),
            .40 + .33 * sin(phase*1.5 + .55),
            -.40 - .33 * sin(phase*1.5 + 2.0))
    for i in lamps.size():
        var m: Vector4 = MOUNTS[i]
        lamps[i].set_shader_parameter("angle", angles[i])
        lights.set_shader_parameter("lamp%d" % i, Vector4(m.x,m.y,m.z,m.w+angles[i]))
    lights.set_shader_parameter("phase",t)
    lights.set_shader_parameter("pulse",pulse)
    lights.set_shader_parameter("variation",.5+.5*sin(beats * TAU / 32.0))
    if spectator and mode == Mode.LIVE:
        _watch_frame()
        return
    view.update_frame(run, Mode.keys()[mode], maxf(0.0, remaining), pulse, resuming)
    # Share the exact digit edge with the pop. The blank opening second is silent.
    if mode == Mode.COUNT and view.count > 0 and view.count != sounded_digit:
        sounded_digit = view.count
        count_cue.volume_db = -5.0 + (3-sounded_digit)*0.75
        count_cue.pitch_scale = 1.08 if sounded_digit == 1 else 1.0
        count_cue.play()
