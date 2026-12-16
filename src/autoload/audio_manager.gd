extends Node
## Centralized AudioManager for NEURAL COLLAPSE.
## Routes all sound through Master / Music / SFX / UI buses, synthesizes
## zero-dependency retro-cyberpunk SFX and regional dark-synth loops at boot,
## handles smooth A/B music crossfades, and ducks Music on heavy impacts.

const SAMPLE_RATE := 22050
const BUS_MASTER := &"Master"
const BUS_MUSIC := &"Music"
const BUS_SFX := &"SFX"
const BUS_UI := &"UI"

var _sfx_streams: Dictionary = {}
var _music_streams: Dictionary = {}
var _sfx_player: AudioStreamPlayer
var _ui_player: AudioStreamPlayer
var _music_a: AudioStreamPlayer
var _music_b: AudioStreamPlayer
var _current_track: StringName = &""
var _last_region_track: StringName = &"forgotten_district"
var _duck_tween: Tween
var _music_base_db: float = -4.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_players()
	_synthesize_sfx_bank()
	_synthesize_music_bank()
	_connect_events()


func _build_players() -> void:
	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.name = "SfxPlayer"
	_sfx_player.bus = BUS_SFX
	_sfx_player.max_polyphony = 6
	add_child(_sfx_player)

	_ui_player = AudioStreamPlayer.new()
	_ui_player.name = "UiPlayer"
	_ui_player.bus = BUS_UI
	_ui_player.max_polyphony = 4
	add_child(_ui_player)

	_music_a = AudioStreamPlayer.new()
	_music_a.name = "MusicA"
	_music_a.bus = BUS_MUSIC
	add_child(_music_a)

	_music_b = AudioStreamPlayer.new()
	_music_b.name = "MusicB"
	_music_b.bus = BUS_MUSIC
	add_child(_music_b)


func _connect_events() -> void:
	EventBus.sfx_requested.connect(play_sfx)
	EventBus.room_entered.connect(_on_room_entered)
	EventBus.boss_hp_changed.connect(_on_boss_hp_changed)
	EventBus.ability_unlocked.connect(func(_ab: StringName) -> void:
		play_sfx(&"pickup", 0.0)
		duck_music(-5.0, 0.25, 0.5)
	)
	EventBus.checkpoint_saved.connect(func(_rid: StringName) -> void:
		play_sfx(&"checkpoint", 0.0)
	)
	EventBus.player_died.connect(func() -> void:
		play_sfx(&"player_die", 0.0)
		duck_music(-10.0, 0.4, 0.8)
	)
	EventBus.ending_triggered.connect(func() -> void:
		play_music(&"neural_nexus", 1.8)
	)


# ------------------------------------------------------------------ public API
func play_sfx(id: StringName, pitch_jitter: float = 0.06) -> void:
	if not _sfx_streams.has(id):
		return
	var stream: AudioStream = _sfx_streams[id]
	var is_ui := id in [&"ui_move", &"ui_confirm", &"checkpoint", &"pickup"]
	var player := _ui_player if is_ui else _sfx_player
	player.stream = stream
	player.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter) if pitch_jitter > 0.0 else 1.0
	player.play()


func play_music(track_id: StringName, fade_sec: float = 1.2) -> void:
	if track_id == _current_track or not _music_streams.has(track_id):
		return
	_current_track = track_id
	var stream: AudioStream = _music_streams[track_id]
	_music_b.stream = stream
	_music_b.volume_db = -40.0
	_music_b.play()
	var tw := create_tween().set_parallel(true)
	tw.set_ignore_time_scale(true)
	tw.tween_property(_music_a, "volume_db", -40.0, fade_sec)
	tw.tween_property(_music_b, "volume_db", 0.0, fade_sec)
	var old_a := _music_a
	tw.chain().tween_callback(old_a.stop)
	_music_a = _music_b
	_music_b = old_a


func duck_music(db_drop: float = -6.0, hold: float = 0.2, release: float = 0.45) -> void:
	var idx := AudioServer.get_bus_index(BUS_MUSIC)
	if idx == -1:
		return
	if _duck_tween != null and _duck_tween.is_valid():
		_duck_tween.kill()
	_duck_tween = create_tween()
	_duck_tween.set_ignore_time_scale(true)
	_duck_tween.tween_method(
		func(v: float) -> void: AudioServer.set_bus_volume_db(idx, v),
		AudioServer.get_bus_volume_db(idx),
		_music_base_db + db_drop,
		0.04
	)
	_duck_tween.tween_interval(hold)
	_duck_tween.tween_method(
		func(v: float) -> void: AudioServer.set_bus_volume_db(idx, v),
		_music_base_db + db_drop,
		_music_base_db,
		release
	)


func set_bus_volume(bus_name: StringName, value_0_to_1: float) -> void:
	var bus := AudioServer.get_bus_index(bus_name)
	if bus == -1:
		push_error("AudioManager: no audio bus named %s" % bus_name)
		return
	var clamped := clampf(value_0_to_1, 0.0, 1.0)
	AudioServer.set_bus_mute(bus, clamped <= 0.0)
	if clamped > 0.0:
		AudioServer.set_bus_volume_linear(bus, clamped)
		if bus_name == BUS_MUSIC:
			_music_base_db = AudioServer.get_bus_volume_db(bus)


func get_bus_volume(bus_name: StringName) -> float:
	var bus := AudioServer.get_bus_index(bus_name)
	if bus == -1 or AudioServer.is_bus_mute(bus):
		return 0.0
	return AudioServer.get_bus_volume_linear(bus)


func has_sfx(id: StringName) -> bool:
	return _sfx_streams.has(id)


func has_track(id: StringName) -> bool:
	return _music_streams.has(id)


# --------------------------------------------------------------- event routing
func _on_room_entered(room_id: StringName) -> void:
	var rid := String(room_id)
	var track := &"forgotten_district"
	if rid.begins_with("industrial"):
		track = &"industrial_core"
	elif rid.begins_with("research"):
		track = &"research_facility"
	elif rid.begins_with("submerged"):
		track = &"submerged_network"
	elif rid.begins_with("warzone"):
		track = &"autonomous_warzone"
	elif rid.begins_with("nexus"):
		track = &"neural_nexus"
	_last_region_track = track
	if not rid.ends_with("_boss"):
		play_music(track, 1.2)


func _on_boss_hp_changed(boss_name: String, current: int, _maximum: int) -> void:
	if boss_name != "" and current > 0:
		play_music(&"boss_theme", 0.6)
	elif boss_name == "" and _current_track == &"boss_theme":
		play_music(_last_region_track, 1.4)


# ------------------------------------------------------------ synth generators
func _make_wav(samples: PackedFloat32Array, loop: bool = false) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in range(samples.size()):
		var v := clampi(int(round(samples[i] * 32767.0)), -32768, 32767)
		bytes.encode_s16(i * 2, v)
	wav.data = bytes
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = samples.size()
	return wav


func _synth_sweep(dur: float, f0: float, f1: float, wave: String, gain: float = 0.35, noise_mix: float = 0.0) -> AudioStreamWAV:
	var n := int(dur * SAMPLE_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var phase := 0.0
	for i in range(n):
		var u := float(i) / float(maxi(1, n))
		var freq := lerpf(f0, f1, u)
		phase += TAU * freq / float(SAMPLE_RATE)
		var env := (1.0 - u) * minf(1.0, u * 25.0)
		var s := 0.0
		match wave:
			"square":
				s = 1.0 if sin(phase) >= 0.0 else -1.0
			"saw":
				s = 2.0 * fmod(phase / TAU, 1.0) - 1.0
			"tri":
				s = asin(sin(phase)) * (2.0 / PI)
			_:
				s = sin(phase)
		if noise_mix > 0.0:
			s = lerpf(s, randf_range(-1.0, 1.0), noise_mix)
		buf[i] = s * env * gain
	return _make_wav(buf, false)


func _synth_arpeggio(notes: Array[float], note_dur: float, wave: String, gain: float = 0.28) -> AudioStreamWAV:
	var per := int(note_dur * SAMPLE_RATE)
	var total := per * notes.size()
	var buf := PackedFloat32Array()
	buf.resize(total)
	for idx in range(notes.size()):
		var freq: float = notes[idx]
		var phase := 0.0
		for j in range(per):
			var u := float(j) / float(maxi(1, per))
			phase += TAU * freq / float(SAMPLE_RATE)
			var env := (1.0 - u * 0.75) * minf(1.0, u * 30.0)
			var s := sin(phase) if wave == "sine" else (1.0 if sin(phase) >= 0.0 else -1.0)
			buf[idx * per + j] = s * env * gain
	return _make_wav(buf, false)


func _synth_loop(root_hz: float, pattern: Array[float], tempo_bpm: float, pulse_depth: float) -> AudioStreamWAV:
	var beat_sec := 60.0 / tempo_bpm
	var step_sec := beat_sec * 0.5
	var total_sec := step_sec * float(pattern.size())
	var n := int(total_sec * SAMPLE_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var p_bass := 0.0
	var p_pad := 0.0
	var p_arp := 0.0
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var step := int(t / step_sec) % pattern.size()
		var local_u := fmod(t, step_sec) / step_sec
		var mult: float = pattern[step]
		p_bass += TAU * (root_hz * 0.5) / float(SAMPLE_RATE)
		p_pad += TAU * (root_hz * 1.5) / float(SAMPLE_RATE)
		p_arp += TAU * (root_hz * mult) / float(SAMPLE_RATE)
		var arp_env := exp(-local_u * 4.5) * pulse_depth
		var bass := sin(p_bass) * 0.16 + sin(p_bass * 2.0) * 0.04
		var pad := sin(p_pad) * 0.06
		var arp := (asin(sin(p_arp)) * (2.0 / PI)) * arp_env
		buf[i] = clampf(bass + pad + arp, -0.8, 0.8)
	return _make_wav(buf, true)


func _synthesize_sfx_bank() -> void:
	_sfx_streams[&"melee_swing"] = _synth_sweep(0.11, 520.0, 140.0, "saw", 0.24, 0.35)
	_sfx_streams[&"hit_impact"] = _synth_sweep(0.10, 240.0, 55.0, "square", 0.36, 0.40)
	_sfx_streams[&"pulse_shot"] = _synth_sweep(0.13, 980.0, 260.0, "square", 0.24, 0.10)
	_sfx_streams[&"jump"] = _synth_sweep(0.12, 220.0, 520.0, "tri", 0.24, 0.0)
	_sfx_streams[&"double_jump"] = _synth_sweep(0.14, 340.0, 760.0, "sine", 0.26, 0.08)
	_sfx_streams[&"land"] = _synth_sweep(0.07, 130.0, 48.0, "sine", 0.22, 0.45)
	_sfx_streams[&"dash"] = _synth_sweep(0.16, 680.0, 180.0, "saw", 0.26, 0.45)
	_sfx_streams[&"emp_blast"] = _synth_sweep(0.36, 420.0, 42.0, "saw", 0.42, 0.30)
	_sfx_streams[&"hack_tick"] = _synth_sweep(0.04, 1100.0, 1320.0, "sine", 0.14, 0.0)
	_sfx_streams[&"hack_complete"] = _synth_arpeggio([523.25, 659.25, 783.99, 1046.5], 0.06, "sine", 0.26)
	_sfx_streams[&"player_hurt"] = _synth_sweep(0.20, 260.0, 70.0, "square", 0.38, 0.35)
	_sfx_streams[&"player_die"] = _synth_sweep(0.55, 320.0, 38.0, "saw", 0.38, 0.25)
	_sfx_streams[&"pickup"] = _synth_arpeggio([440.0, 554.37, 659.25, 880.0], 0.075, "sine", 0.28)
	_sfx_streams[&"checkpoint"] = _synth_arpeggio([392.0, 523.25, 659.25], 0.08, "sine", 0.24)
	_sfx_streams[&"boss_phase"] = _synth_sweep(0.42, 180.0, 60.0, "saw", 0.40, 0.20)
	_sfx_streams[&"ui_move"] = _synth_sweep(0.035, 680.0, 740.0, "sine", 0.16, 0.0)
	_sfx_streams[&"ui_confirm"] = _synth_arpeggio([587.33, 880.0], 0.055, "sine", 0.22)


func _synthesize_music_bank() -> void:
	# 6 distinct regional dark-synth ambient loops + high-tempo boss theme
	_music_streams[&"forgotten_district"] = _synth_loop(110.0, [1.0, 1.5, 1.2, 1.5, 1.0, 1.33, 1.2, 1.0], 84.0, 0.09)
	_music_streams[&"industrial_core"] = _synth_loop(92.5, [1.0, 1.0, 1.33, 1.0, 1.5, 1.33, 1.0, 1.12], 96.0, 0.11)
	_music_streams[&"research_facility"] = _synth_loop(130.81, [1.0, 1.5, 1.875, 1.5, 1.25, 1.5, 1.875, 2.0], 90.0, 0.08)
	_music_streams[&"submerged_network"] = _synth_loop(82.41, [1.0, 1.2, 1.5, 1.2, 1.0, 1.5, 1.8, 1.5], 72.0, 0.07)
	_music_streams[&"autonomous_warzone"] = _synth_loop(98.0, [1.0, 1.12, 1.5, 1.0, 1.33, 1.5, 1.12, 1.0], 112.0, 0.12)
	_music_streams[&"neural_nexus"] = _synth_loop(123.47, [1.0, 1.5, 2.0, 1.5, 1.2, 1.8, 1.5, 1.2], 100.0, 0.10)
	_music_streams[&"boss_theme"] = _synth_loop(110.0, [1.0, 1.5, 1.12, 1.5, 1.33, 1.5, 1.8, 1.5], 136.0, 0.15)
