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
	for n: String in ALIAS:
		var op := "res://assets/audio/%s.ogg" % n
		if ResourceLoader.exists(op):
			clips[n] = load(op)
	for i in VOICES:
		var p := AudioStreamPlayer.new()
		p.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(p)
		_voices.append(p)
	_music = AudioStreamPlayer.new()
	_music.process_mode = Node.PROCESS_MODE_ALWAYS
	_music.volume_db = -12.0
	add_child(_music)
	GameState.settings_changed.connect(_apply_settings)


func _apply_settings() -> void:
	if GameState.get_setting("music"):
		if _music_name != "" and not _music.playing:
			_music.play()
	else:
		_music.stop()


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


func play_music(name: String) -> void:
	if name == _music_name and _music.playing:
		return
	_music_name = name
	var path: String = MUSIC.get(name, "")
	if path == "" or not ResourceLoader.exists(path):
		return
	var stream: AudioStream = load(path)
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
