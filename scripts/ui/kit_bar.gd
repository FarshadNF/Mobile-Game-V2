class_name KitBar
extends Control
## A painted progress bar (UI kit, GPT pack 29) drawn whole at its own
## proportions: the frame, then the glossy fill inside the measured groove.
##   "level" - the slim level-progress bar
##   "boss"  - the boss bar with a round socket for the boss's face at the left

const ART := {
	"level": {"frame": "kit_bar", "fill": "kit_fill_gold", "groove": Rect2(0.082, 0.27, 0.836, 0.45)},
	"boss": {"frame": "kit_bar_boss", "fill": "kit_fill_red", "groove": Rect2(0.132, 0.345, 0.80, 0.30)},
}
const FACES := {"coo": "lt_coo_head_angry", "scarecrow": "lt_scare_face", "hotair": "lt_hot_head", "lid": "lt_lid_panic",
	"gnome": "lt_gnome_general", "king": "por_king_angry", "mama": "por_mom_angry", "storm": "por_storm_flat", "mother": "por_ufo_calm"}

var mode := "level"
var ratio := 0.0:
	set(v):
		ratio = clampf(v, 0.0, 1.0)
		queue_redraw()
var face := ""
var _ghost := 1.0                 # the part just lost lingers a moment (boss)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Height that keeps the art's proportions at width w.
static func height_for(p_mode: String, w: float) -> float:
	var k := str(ART[p_mode]["frame"])
	if not Art.has(k):
		return w * 0.12
	var s := Art.tex(k).get_size()
	return w * s.y / s.x


func groove() -> Rect2:
	var g: Rect2 = ART[mode]["groove"]
	return Rect2(g.position * size, g.size * size)


func _process(delta: float) -> void:
	if mode == "boss" and _ghost != ratio:
		_ghost = maxf(ratio, _ghost - delta * 0.35) if _ghost > ratio else ratio
		queue_redraw()


func _draw() -> void:
	var a: Dictionary = ART[mode]
	var g := groove()
	if Art.has(a["frame"]):
		draw_texture_rect(Art.tex(a["frame"]), Rect2(Vector2.ZERO, size), false)
	else:
		draw_rect(g.grow(3.0), Color(0.1, 0.12, 0.25))
	var inner := g.grow_individual(-3.0, -2.0, -3.0, -2.0)
	if mode == "boss" and _ghost > ratio:
		draw_rect(Rect2(inner.position, Vector2(inner.size.x * _ghost, inner.size.y)), Color(1, 0.95, 0.8, 0.75))
	var w := inner.size.x * ratio
	if w > 1.0:
		if Art.has(a["fill"]):
			# keep the fill's round left end true: show a slice of the full-length strip
			var ft := Art.tex(a["fill"])
			var fs := ft.get_size()
			draw_texture_rect_region(ft, Rect2(inner.position, Vector2(w, inner.size.y)), Rect2(0, 0, fs.x * ratio, fs.y))
		else:
			draw_rect(Rect2(inner.position, Vector2(w, inner.size.y)), UIKit.GOLD if mode == "level" else UIKit.CORAL)
	if mode == "boss" and Art.has(str(FACES.get(face, ""))):
		var ft2 := Art.tex(FACES[face])
		var c := Vector2(size.x * 0.0565, size.y * 0.5)
		var k := size.y * 0.74 / maxf(ft2.get_size().x, ft2.get_size().y)
		draw_texture_rect(ft2, Rect2(c - ft2.get_size() * k * 0.5, ft2.get_size() * k), false)
