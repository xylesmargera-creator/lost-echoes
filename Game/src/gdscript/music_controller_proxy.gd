
class_name MusicControllerProxy extends Node

var _musicEv: FmodEvent
var _currentTrack

var _ambienceEv: FmodEvent
var _currentAmbience

var _bank_loader: FmodBankLoader
var _treasure_silent: bool = false
var _echo_victory_paused: bool = false
var _echo_defeat_paused: bool = false
var _echo_rest_paused: bool = false
var _echo_event_silent: bool = false
var _custom_combat_active: bool = false
var _nexus_intro_silent: bool = false

func set_nexus_intro_silent(silent: bool):
	var was_silent = _nexus_intro_silent
	_nexus_intro_silent = silent
	if silent:
		stop_music(true)
	elif was_silent and not _treasure_silent and _currentTrack != null:
		update_music(_currentTrack)

func set_custom_combat_active(active: bool):
	_custom_combat_active = active
	if _musicEv != null:
		_musicEv.set_paused(_echo_victory_paused or _echo_defeat_paused or _echo_rest_paused or _custom_combat_active or _echo_event_silent)

func set_echo_event_silent(silent: bool):
	_echo_event_silent = silent
	if _musicEv != null:
		_musicEv.set_paused(_echo_victory_paused or _echo_defeat_paused or _echo_rest_paused or _custom_combat_active or _echo_event_silent)
	if _ambienceEv != null:
		_ambienceEv.set_paused(_echo_event_silent)

func set_echo_rest_paused(paused: bool):
	_echo_rest_paused = paused
	if _musicEv != null:
		_musicEv.set_paused(_echo_victory_paused or _echo_defeat_paused or _echo_rest_paused or _custom_combat_active or _echo_event_silent)

func set_echo_defeat_paused(paused: bool):
	_echo_defeat_paused = paused
	if _musicEv != null:
		_musicEv.set_paused(_echo_victory_paused or _echo_defeat_paused or _echo_rest_paused or _custom_combat_active or _echo_event_silent)

func set_echo_victory_paused(paused: bool):
	_echo_victory_paused = paused
	if _musicEv != null:
		_musicEv.set_paused(_echo_victory_paused or _echo_defeat_paused or _echo_rest_paused or _custom_combat_active or _echo_event_silent)

func set_treasure_silent(silent: bool, resume: bool):
	var was_silent = _treasure_silent
	_treasure_silent = silent
	if silent:
		stop_music(true)
	elif was_silent and resume and _currentTrack != null:
		update_music(_currentTrack)

func update_music(track):
	_currentTrack = track
	stop_music()
	if _treasure_silent or _nexus_intro_silent:
		return

	if !FmodServer.check_event_path(_currentTrack):
		printerr("cannot find music path: " + _currentTrack)
		return

	_musicEv = FmodServer.create_event_instance(_currentTrack)
	_musicEv.set_paused(_echo_victory_paused or _echo_defeat_paused or _echo_rest_paused or _custom_combat_active or _echo_event_silent)
	_musicEv.start()

func update_music_parameter(label, labelIndex):
	if _musicEv == null:
		printerr("missing music track: " + _currentTrack)
		return

	_musicEv.set_parameter_by_name(label, labelIndex)

func update_global_parameter(label, labelIndex):
	FmodServer.set_global_parameter_by_name(label, labelIndex)

func stop_music(immediate: bool = false):
	if _musicEv != null:
		_musicEv.stop(FmodServer.FMOD_STUDIO_STOP_IMMEDIATE if immediate else FmodServer.FMOD_STUDIO_STOP_ALLOWFADEOUT)
		_musicEv.release()
		_musicEv = null

func update_ambience(track):
	_currentAmbience = track
	stop_ambience()

	if !FmodServer.check_event_path(_currentAmbience):
		printerr("cannot find ambience path: " + _currentAmbience)
		return

	_ambienceEv = FmodServer.create_event_instance(_currentAmbience)
	_ambienceEv.set_paused(_echo_event_silent)
	_ambienceEv.start()

func update_campfire_ambience(trackIndex):
	if !FmodServer.check_event_path(_currentAmbience):
		printerr("cannot find ambience path: " + _currentAmbience)
		return

	_ambienceEv.set_parameter_by_name("Campfire", trackIndex)

func stop_ambience():
	if _ambienceEv != null:
		_ambienceEv.stop(0)
		_ambienceEv.release()
		_ambienceEv = null

func load_act_banks(bank_paths: Array):
	if _bank_loader and _bank_loader.bank_paths == bank_paths:
		return
	unload_act_banks()
	for path in bank_paths:
		if not FileAccess.file_exists(path):
			printerr("music bank not found: " + path)
			return
	_bank_loader = FmodBankLoader.new()
	_bank_loader.bank_paths = bank_paths
	add_child(_bank_loader)

func unload_act_banks():
	if _bank_loader:
		remove_child(_bank_loader)








		_bank_loader.free()
		_bank_loader = null
