extends RefCounted

# Chart rows are [onset seconds, lane, score ticks, measured end seconds].
const WINDOW := 0.140
const RELEASE_GRACE := 0.075
const GRADES := ["Perfect", "Great", "Good", "Miss"]
const POINTS := [100, 70, 40]
const LEVELS := ["Easy", "Medium", "Hard"]
const RANKS := ["Unranked", "Opening Act", "Headliner", "Showstopper", "Perfect Encore"]
const MARKS := [30, 50, 80, 100]
var title: String
var peril: int
var difficulty: int
var perfect_score := 0
var thresholds: Array[int] = []
var total_holds := 0
var parts: Array
var notes: Array
var beat: float
var first: float
var duration: float
var sections: Array
var status: PackedByteArray
var down := [false, false, false, false, false]
var active := [-1, -1, -1, -1, -1]
var paid := [0, 0, 0, 0, 0]
var factor := [1, 1, 1, 1, 1]
var flashes := [-10.0, -10.0, -10.0, -10.0, -10.0]
var counts := [0, 0, 0, 0]
var cursor := 0
var time := 0.0
var score := 0
var combo := 0
var grace_note: bool
var grace_used := false
var best := 0
var extra := 0
var held := 0
var dropped := 0
# Off-beat presses are scored separately. Grace Note only protects the combo.
var clean_finish := true
var ticks := 0
var earned := 0
var possible := 0
var feedback := ""
var feedback_time := -10.0
var grade := 0
var bonus := 0
var last_hit_time := -1.0
var last_hit_points := 0
var last_hit_grade := 0

func _init(chart: Dictionary, has_grace_note := false) -> void:
    grace_note = has_grace_note
    beat = 60.0 / chart.bpm
    first = chart.first
    duration = chart.duration
    sections = chart.sections
    parts = chart.parts
    notes = chart.notes
    status.resize(notes.size())
    title = chart.title
    peril = chart.peril
    difficulty = chart.difficulty
    # Hold ticks inherit the multiplier at the attack. Recompute the maximum
    # from the loaded rows so it always reflects the chosen arrangement.
    for i in notes.size():
        var count := int(notes[i][2])
        if count > 0:
            total_holds += 1
        perfect_score += (POINTS[0]+25*count)*_factor(i+1)
    # Round up fractional points so a score just below a mark never qualifies.
    for mark in MARKS:
        thresholds.append(ceili(perfect_score * mark / 100.0))

func result_rank() -> int:
    return thresholds.bsearch(score, false)

static func _factor(streak: int) -> int:
    return mini(4, 1 + floori(streak / 10.0))

func accuracy() -> float:
    return 100.0 * earned / max(1, possible + extra * 100)

func multiplier() -> int:
    return _factor(combo)

func _mark(text: String, rank: int, amount := 0) -> void:
    bonus = amount
    feedback = text
    feedback_time = time
    grade = rank
    # Misses, off-beat taps and dropped holds still count against accuracy.
    # Only a live combo can spend its grace. Hits never refill it mid-combo.
    if rank == 3 and combo > 0:
        if grace_note and not grace_used:
            grace_used = true
        else:
            combo = 0
            grace_used = false

func _sustain(lane: int, release: bool) -> void:
    var i: int = active[lane]
    if i < 0:
        return
    var total := int(notes[i][2])
    var due := floori((time - notes[i][0] + 0.00001) / (beat * 0.5))
    # The audio release is independent of the number of complete half-beats.
    var complete := time + (RELEASE_GRACE if release else 0.0) >= float(notes[i][3])
    if complete:
        due = total
    var gain := maxi(0, mini(total, due) - paid[lane])
    ticks += gain
    paid[lane] += gain
    earned += gain * 25
    score += gain * 25 * factor[lane]
    if complete:
        active[lane] = -1
        held += 1
        flashes[lane] = time
        _mark("Held", 0, 25 * gain * factor[lane])
    elif release:
        active[lane] = -1
        if time >= duration - 20.0:
            clean_finish = false
        dropped += 1
        _mark("Dropped", 3)

func _miss(index: int) -> void:
    # Use the chart onset, not the later frame when the timing window closes.
    if notes[index][0] >= duration - 20.0:
        clean_finish = false
    status[index] = 2
    counts[3] += 1
    possible += 100 + 25 * int(notes[index][2])
    _mark("Miss", 3)

func advance(seconds: float) -> void:
    time = maxf(time, seconds)
    for lane in 5:
        if active[lane] >= 0:
            _sustain(lane, not down[lane])
    while cursor < notes.size():
        if status[cursor] == 0:
            if notes[cursor][0] >= time - WINDOW:
                break
            _miss(cursor)
        cursor += 1

func press(lane: int, pressed: bool) -> void:
    if down[lane] == pressed:
        return
    down[lane] = pressed
    if not pressed:
        _sustain(lane, true)
        return
    # Fast repeated syllables and arpeggios can share part of their timing
    # windows. A press nearer the next attack must not rescue the older one.
    var closest := -1
    var distance := INF
    for j in range(cursor, notes.size()):
        var candidate: Array = notes[j]
        if candidate[0] > time + WINDOW:
            break
        if status[j] != 0 or candidate[1] != lane:
            continue
        var delta := absf(candidate[0] - time)
        if delta < distance:
            if closest >= 0:
                _miss(closest)
            closest = j
            distance = delta
    if closest >= 0:
        var i := closest
        var note: Array = notes[i]
        var rank := 0 if distance <= 0.050 else (1 if distance <= 0.095 else 2)
        status[i] = 1
        counts[rank] += 1
        combo += 1
        best = maxi(best, combo)
        possible += 100 + int(note[2]) * 25
        earned += POINTS[rank]
        var points: int = POINTS[rank] * multiplier()
        score += points
        flashes[lane] = time
        # Chord heads are graded independently. Show their combined award.
        if last_hit_time == note[0]:
            last_hit_points += points
            last_hit_grade = maxi(last_hit_grade,rank)
        else:
            last_hit_time = note[0]
            last_hit_points = points
            last_hit_grade = rank
        _mark(GRADES[last_hit_grade], last_hit_grade, last_hit_points)
        if note[2] > 0:
            active[lane] = i
            paid[lane] = 0
            factor[lane] = multiplier()
        return
    extra += 1
    _mark("Off beat", 3)
