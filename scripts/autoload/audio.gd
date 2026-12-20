extends Node
## Sound: a pool of voices for SFX plus one looping music channel.
## All clips are synthesized by tools/gen_sfx.py (no samples, no licences).
##
##   Audio.play("moo")          Audio.play("splat", 1.2, -6.0)
##   Audio.play_music("game")   Audio.play_music("menu")

const VOICES := 14
const SFX := ["click", "coin", "pie", "splat", "coo", "gate_good", "gate_bad", "pop", "moo",
	"thwack", "whistle", "boss", "win", "lose", "land", "upgrade", "boing", "zap"]
const MUSIC := {"game": "res://assets/audio/music_game.wav", "menu": "res://assets/audio/music_menu.wav"}
## Produced tracks (first existing one wins): flight = soft swing loop; menu,
## garage and map use the signature theme once it arrives.
const MUSIC_OGG := {
	# gameplay: rotates through the list by level. A world list ("game_w2")
	# wins when it exists; otherwise "game". Index 1 = the calm track, used on
	# boss levels so the boss music is a real change.
	"game": ["music_boss_swing", "music_soft_swing"],
	"menu": ["music_theme", "music_soft_swing"],
	# bosses: "boss_<kind>" (e.g. boss_mama) wins, else "boss"
	"boss": ["music_boss", "music_boss_swing", "music_soft_swing"],
	"garage": ["music_garage", "music_theme", "music_soft_swing"],
	"story": ["music_story", "music_theme", "music_soft_swing"],
}


## Tracks that exist for `name` ("game_w3" falls back to "game", "boss_king" to "boss").
func _music_pool(name: String) -> Array[String]:
	var key := name
	while key != "" and not MUSIC_OGG.has(key):
		key = key.substr(0, key.rfind("_")) if key.contains("_") else ""
	var out: Array[String] = []
	for cand: String in MUSIC_OGG.get(key, []):
		if ResourceLoader.exists("res://assets/audio/%s.ogg" % cand):
			out.append("res://assets/audio/%s.ogg" % cand)
	return out

var clips := {}
var _voices: Array[AudioStreamPlayer] = []
var _next := 0
var _music: AudioStreamPlayer
var _music_name := ""


## New produced sounds (assets/audio/sfx_*.ogg, ui_*.ogg) are found
## automatically. Until a sound exists, its event falls back to an old
## placeholder clip, so the game is never silent.
const ALIAS := {
	"sfx_nailgun_shot": "", "sfx_pigeon_pop": "pop", "sfx_part_fall_off": "thwack",
	"sfx_slipper_whoosh": "whistle", "sfx_part_catch": "land", "sfx_plate_break": "thwack",
	"sfx_crash": "splat", "sfx_power_up": "upgrade", "sfx_new_weapon": "gate_good",
	"sfx_bomb_popcorn": "pop", "sfx_repair_wrench": "land", "sfx_enemy_shot": "",
	"sfx_pigeon_dive": "whistle", "sfx_crow_caw": "", "sfx_balloon_pop": "pop",
	"sfx_explosion_small": "pop", "sfx_explosion_big": "boss", "sfx_cow_moo": "moo",
	"sfx_chest_open": "gate_good", "sfx_coin": "coin", "sfx_king_coo": "coo",
	"sfx_king_angry": "coo", "sfx_mom_throw": "whistle", "sfx_slipper_hit": "thwack",
	"sfx_boss_alarm": "boss", "sfx_boss_defeat": "win", "sfx_baron_flyby": "whistle",
	"ui_click": "click", "ui_back": "click", "ui_upgrade": "upgrade", "ui_new_look": "win",
	"ui_reward": "gate_good", "ui_medal": "coin", "ui_dialog_blip": "", "ui_win_sting": "win",
	"ui_lose_sting": "lose",
}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for n in SFX:
		var path := "res://assets/audio/%s.wav" % n
		if ResourceLoader.exists(path):
			clips[n] = load(path)
	# every produced .ogg in assets/audio (exported builds list them as .ogg.import)
	var d := DirAccess.open("res://assets/audio")
	if d != null:
		for f in d.get_files():
			var fn := f.trim_suffix(".import")
			if fn.ends_with(".ogg"):
				var n := fn.get_basename()
				if not clips.has(n) or not n.begins_with("music_"):
					clips[n] = load("res://assets/audio/" + fn)
	for i in VOICES:
		var p := AudioStreamPlayer.new()
		p.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(p)
		_voices.append(p)
	_music = AudioStreamPlayer.new()
	_music.process_mode = Node.PROCESS_MODE_ALWAYS
	_music.volume_db = -9.0
	add_child(_music)
	GameState.settings_changed.connect(_apply_settings)


func _apply_settings() -> void:
	if GameState.get_setting("music"):
		if _music_name != "" and not _music.playing:
			_music.play()
	else:
		_music.stop()


var _last := {}          # name -> last play time (s), for play_gap
var _loops := {}         # name -> AudioStreamPlayer


## Play unless the same sound played less than `gap` seconds ago (busy events:
## coins, enemy shots, dives) so the mix never turns into a machine gun.
func play_gap(name: String, gap: float, pitch: float = 1.0, volume_db: float = 0.0) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if now - float(_last.get(name, -99.0)) < gap:
		return
	_last[name] = now
	play(name, pitch, volume_db)


## A looping sound (engine hum, washing machine). Safe to call repeatedly.
func start_loop(name: String, volume_db: float = -12.0, pitch: float = 1.0) -> void:
	if not GameState.get_setting("sfx") or not clips.has(name):
		return
	var p: AudioStreamPlayer = _loops.get(name)
	if p == null:
		p = AudioStreamPlayer.new()
		p.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(p)
		var st: AudioStream = clips[name].duplicate()
		if st is AudioStreamOggVorbis:
			(st as AudioStreamOggVorbis).loop = true
		p.stream = st
		_loops[name] = p
	p.volume_db = volume_db
	p.pitch_scale = pitch
	if not p.playing:
		p.play()


func set_loop(name: String, volume_db: float, pitch: float) -> void:
	var p: AudioStreamPlayer = _loops.get(name)
	if p != null and p.playing:
		p.volume_db = volume_db
		p.pitch_scale = clampf(pitch, 0.5, 2.0)


func stop_loop(name: String) -> void:
	var p: AudioStreamPlayer = _loops.get(name)
	if p != null:
		p.stop()


func stop_all_loops() -> void:
	for n: String in _loops:
		(_loops[n] as AudioStreamPlayer).stop()


func play(name: String, pitch: float = 1.0, volume_db: float = 0.0) -> void:
	if not GameState.get_setting("sfx"):
		return
	if not clips.has(name):
		name = str(ALIAS.get(name, ""))
		if name == "" or not clips.has(name):
			return
	var p := _voices[_next]
	_next = (_next + 1) % _voices.size()
	p.stream = clips[name]
	p.pitch_scale = clampf(pitch, 0.5, 2.5)
	p.volume_db = volume_db
	p.play()


## `pick` chooses inside the pool (e.g. the level number for rotation); -1 = first.
func play_music(name: String, pick: int = -1) -> void:
	var tag := "%s#%d" % [name, pick]
	if tag == _music_name and _music.playing:
		return
	_music_name = tag
	var path: String = MUSIC.get(name.get_slice("_", 0), "")
	# produced music wins over the old placeholder loops
	var pool := _music_pool(name)
	if not pool.is_empty():
		path = pool[maxi(pick, 0) % pool.size()]
	if path == "" or not ResourceLoader.exists(path):
		return
	if _music.playing and _music.stream != null and _music.get_meta("path", "") == path:
		return                          # same track already playing: don't restart it
	_music.set_meta("path", path)
	var stream: AudioStream = load(path)
	if stream is AudioStreamOggVorbis:
		stream = stream.duplicate()
		(stream as AudioStreamOggVorbis).loop = true
	if stream is AudioStreamWAV:
		var wav := stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = wav.data.size() / 2
	_music.stream = stream
	if GameState.get_setting("music"):
		_music.play()


func set_music_enabled(on: bool) -> void:
	if on and _music_name != "" and not _music.playing:
		_music.play()
	elif not on:
		_music.stop()
