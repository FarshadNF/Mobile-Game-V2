extends Node2D
## Opening: the INTRO comic (6 panels, with lines) then Grandpa's notebook,
## both through the data-driven CutscenePlayer. Shown once before level 1.

var next_scene := "res://scenes/flight.tscn"


func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.06, 0.05, 0.08)
	bg.size = get_viewport_rect().size
	add_child(bg)
	CutscenePlayer.play_once.call_deferred(self, "INTRO", func() -> void:
		CutscenePlayer.play_once(self, "NOTE", _finish, 1, true), 1, true)


func _finish() -> void:
	GameState.seen["intro"] = true
	GameState.save_game()
	get_tree().change_scene_to_file(next_scene)
