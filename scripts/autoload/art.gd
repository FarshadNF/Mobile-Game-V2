extends Node
## Hand-made art, layered over the code-drawn placeholders.
##
## Drop a PNG into res://assets/art/ with the right name (see
## docs/11_Art_Bible_FA.md) and the game uses it automatically the next time
## Godot imports the folder. Anything without a PNG keeps its code-drawn look,
## so the game is never broken while art arrives piece by piece.
##
##   if Art.has("plane_03"): Art.draw_centered(self, "plane_03", pos, 84.0)

const DIR := "res://assets/art/"

var _cache := {}
var enabled := true


func has(key: String) -> bool:
	return tex(key) != null


func tex(key: String) -> Texture2D:
	if not enabled:
		return null
	if _cache.has(key):
		return _cache[key]
	var t: Texture2D = null
	for ext in [".png", ".jpg"]:
		var path: String = DIR + key + ext
		if ResourceLoader.exists(path):
			t = load(path)
			break
	_cache[key] = t
	return t


## Draw a texture centred on `pos`, scaled so it is `width` px wide (aspect kept).
## sx squashes horizontally (wing flaps), rot rotates, tint multiplies colour.
func draw_centered(ci: CanvasItem, key: String, pos: Vector2, width: float,
		rot: float = 0.0, tint: Color = Color.WHITE, sx: float = 1.0) -> void:
	var t := tex(key)
	if t == null:
		return
	var sz := t.get_size()
	var h := width * sz.y / maxf(sz.x, 1.0)
	ci.draw_set_transform(pos, rot, Vector2(sx, 1.0))
	ci.draw_texture_rect(t, Rect2(Vector2(-width * 0.5, -h * 0.5), Vector2(width, h)), false, tint)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Draw a texture centred on the origin of transform `xf` (e.g. a part of a
## transformed composite), `width` px wide. sx = -1 mirrors it.
func draw_xf(ci: CanvasItem, key: String, xf: Transform2D, width: float,
		tint: Color = Color.WHITE, sx: float = 1.0) -> void:
	var t := tex(key)
	if t == null:
		return
	var sz := t.get_size()
	var h := width * sz.y / maxf(sz.x, 1.0)
	ci.draw_set_transform_matrix(xf * Transform2D(0.0, Vector2(sx, 1.0), 0.0, Vector2.ZERO))
	ci.draw_texture_rect(t, Rect2(Vector2(-width * 0.5, -h * 0.5), Vector2(width, h)), false, tint)


## 9-slice style box from a neutral (white/grey) UI texture, tinted to `col`.
func stylebox(key: String, col: Color, margin: float, pressed: bool = false, margin_v: float = -1.0) -> StyleBoxTexture:
	var t := tex(key)
	if t == null:
		return null
	var mv := margin if margin_v < 0.0 else margin_v
	var s := StyleBoxTexture.new()
	s.texture = t
	s.texture_margin_left = margin
	s.texture_margin_right = margin
	s.texture_margin_top = mv
	s.texture_margin_bottom = mv
	s.modulate_color = col.darkened(0.15) if pressed else col
	s.content_margin_left = 22.0
	s.content_margin_right = 22.0
	s.content_margin_top = 14.0 if pressed else 8.0
	s.content_margin_bottom = 12.0
	return s


func clear_cache() -> void:
	_cache.clear()
