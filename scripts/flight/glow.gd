class_name Glow
## Soft light and ground shadows that make things readable on the painted
## maps: a halo behind what you can catch, a glowing core on every bullet and
## a blurred shadow under everything that flies.
##
##   Glow.halo(ci, pos, radius, color)          # soft light (use on an ADD layer)
##   Glow.shadow(ci, pos, width, height, alpha)  # blurred dark ellipse
##   Glow.add_layer(parent, draw_fn)             # child drawn BEHIND, additive

static var _tex: ImageTexture


## 64x64 radial falloff, white to transparent (made once).
static func tex() -> ImageTexture:
	if _tex == null:
		var n := 64
		var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
		for y in n:
			for x in n:
				var d := Vector2(x + 0.5 - n * 0.5, y + 0.5 - n * 0.5).length() / (n * 0.5)
				var a := clampf(1.0 - d, 0.0, 1.0)
				img.set_pixel(x, y, Color(1, 1, 1, a * a * (3.0 - 2.0 * a)))
		_tex = ImageTexture.create_from_image(img)
	return _tex


static func halo(ci: CanvasItem, p: Vector2, r: float, col: Color) -> void:
	ci.draw_texture_rect(tex(), Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), false, col)


static func shadow(ci: CanvasItem, p: Vector2, w: float, h: float, alpha := 0.32) -> void:
	ci.draw_texture_rect(tex(), Rect2(p - Vector2(w, h) * 0.5, Vector2(w, h)), false, Color(0.04, 0.03, 0.08, alpha))


## A child that draws `fn(layer)` with additive blending, behind its parent.
static func add_layer(parent: Node2D, fn: Callable) -> Node2D:
	var l := GlowLayer.new()
	l.fn = fn
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	l.material = m
	l.show_behind_parent = true
	parent.add_child(l)
	return l


class GlowLayer extends Node2D:
	var fn: Callable

	func _process(_d: float) -> void:
		queue_redraw()

	func _draw() -> void:
		if fn.is_valid():
			fn.call(self)
