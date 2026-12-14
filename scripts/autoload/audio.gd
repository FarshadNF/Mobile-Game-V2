extends Node
## Sound: a small pool of AudioStreamPlayer voices for SFX plus one looping
## music channel. All clips are generated WAVs bundled with the game, so there
## is no network or plugin dependency.
##
## Usage: Audio.play("coin") / Audio.play("crash", 0.9)

const VOICES := 10

const CLIPS := {
	"coin": preload("res://assets/audio/coin.wav"),
	"coin2": preload("res://assets/audio/coin2.wav"),
	"crash": preload("res://assets/audio/crash.wav"),
	"launch": preload("res://assets/audio/launch.wav"),
	"land": preload("res://assets/audio/land.wav"),
	"click": preload("res://assets/audio/click.wav"),
	"upgrade": preload("res://assets/audio/upgrade.wav"),
	"powerup": preload("res://assets/audio/powerup.wav"),
	"nearmiss": preload("res://assets/audio/nearmiss.wav"),
	"combo": preload("res://assets/audio/combo.wav"),
}

const MUSIC_PATH := "res://assets/audio/music.wav"

var _voices: Array[AudioStreamPlayer] = []
var _next := 0
var _music: AudioStreamPlayer
var _music_wanted := true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in VOICES:
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		p.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(p)
		_voices.append(p)

	_music = AudioStreamPlayer.new()
	_music.bus = "Master"
	_music.process_mode = Node.PROCESS_MODE_ALWAYS
	_music.volume_db = -14.0
	add_child(_music)

	var stream: AudioStream = load(MUSIC_PATH)
	if stream is AudioStreamWAV:
		var wav := stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = wav.data.size() / 2  # 16-bit mono -> frames
	_music.stream = stream

	_apply_settings()
	GameState.settings_changed.connect(_apply_settings)


func _apply_settings() -> void:
	_music_wanted = GameState.get_setting("music")
	if _music_wanted:
		if not _music.playing:
			_music.play()
	else:
		_music.stop()


func play(name: String, pitch: float = 1.0, volume_db: float = 0.0) -> void:
	if not GameState.get_setting("sfx"):
		return
	if not CLIPS.has(name):
		push_warning("Unknown sfx: " + name)
		return
	var p := _voices[_next]
	_next = (_next + 1) % _voices.size()
	p.stream = CLIPS[name]
	p.pitch_scale = clampf(pitch, 0.5, 2.5)
	p.volume_db = volume_db
	p.play()


## Coins in a streak rise slightly in pitch for a satisfying ladder.
func play_coin(streak: int) -> void:
	var step := mini(streak, 12)
	play("coin" if step % 2 == 0 else "coin2", 1.0 + 0.045 * float(step), -2.0)


func set_music_enabled(on: bool) -> void:
	_music_wanted = on
	if on and not _music.playing:
		_music.play()
	elif not on:
		_music.stop()
