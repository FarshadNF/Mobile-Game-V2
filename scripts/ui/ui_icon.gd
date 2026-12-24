class_name UIIcon
extends Control
## Vector icons drawn in code (no image assets): coin, plane, gear, trophy,
## play, back, lock, star, ad, check, pause, hangar, missions, gift, sound, globe.

var kind := "coin"
var _t := 0.0
var spin := false

const INK := Color(0.106, 0.149, 0.286)


## Painted icons (assets/art/icon_*.png) replace the code drawings when present.
const ART_ICONS := {
	"coin": "icon_bolt_m", "star": "icon_star_m", "pause": "icon_pause", "back": "icon_back",
	"gear": "icon_settings", "hangar": "icon_workshop", "gift": "icon_gift", "ad": "icon_ad",
	"trophy": "icon_trophy", "missions": "icon_missions", "chest": "icon_chest_closed",
	"chest_open": "icon_chest_open", "vip": "icon_vip", "map": "icon_map",
	"medal_finish": "icon_medal_finish", "medal_bolts": "icon_medal_bolts", "medal_intact": "icon_medal_intact",
	"spin": "icon_spin", "shop": "icon_shop", "event": "icon_event",
	"pickup_gun": "pickup_weapon_darts", "gear_coin": "icon_gear_coin", "home": "icon_home", "blueprint": "icon_blueprint", "offer": "icon_offer",
}


static func make(p_kind: String, size: float = 40.0) -> UIIcon:
	var i := UIIcon.new()
	i.kind = p_kind
	i.custom_minimum_size = Vector2(size, size)
	i.size = Vector2(size, size)
	i.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return i


func _process(delta: float) -> void:
	if spin:
		_t += delta
		queue_redraw()


func _draw() -> void:
	var s := minf(size.x, size.y)
	var c := size * 0.5
	var r := s * 0.5
	var akey: String = ART_ICONS.get(kind, "")
	if akey != "" and Art.has(akey):
		var tx := Art.tex(akey)
		var ts := tx.get_size()
		var fs := s / maxf(ts.x, ts.y)
		var dsz := ts * fs
		var sq := (0.75 + 0.25 * absf(cos(_t * 3.0))) if spin and kind == "coin" else 1.0
		draw_texture_rect(tx, Rect2(c - Vector2(dsz.x * sq, dsz.y) * 0.5, Vector2(dsz.x * sq, dsz.y)), false)
		return
	match kind:
		"coin":
			var sq := 0.6 + 0.4 * absf(cos(_t * 3.0)) if spin else 1.0
			draw_set_transform(c, 0.0, Vector2(sq, 1.0))
			draw_circle(Vector2.ZERO, r * 0.92, INK)
			draw_circle(Vector2.ZERO, r * 0.80, Color(1.0, 0.76, 0.16))
			draw_circle(Vector2.ZERO, r * 0.58, Color(1.0, 0.86, 0.32))
			draw_rect(Rect2(-r * 0.10, -r * 0.36, r * 0.2, r * 0.72), Color(0.86, 0.56, 0.06))
			draw_circle(Vector2(-r * 0.32, -r * 0.34), r * 0.12, Color(1, 1, 1, 0.8))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"plane", "home":
			_plane(c, r, Color(1, 1, 1))
		"gear_coin":
			for i in 8:
				var a := TAU * float(i) / 8.0 + 0.2
				draw_line(c + Vector2(cos(a), sin(a)) * r * 0.5, c + Vector2(cos(a), sin(a)) * r * 0.94, INK, r * 0.42)
				draw_line(c + Vector2(cos(a), sin(a)) * r * 0.5, c + Vector2(cos(a), sin(a)) * r * 0.86, Color(0.45, 0.65, 0.85), r * 0.26)
			draw_circle(c, r * 0.68, INK)
			draw_circle(c, r * 0.58, Color(0.45, 0.65, 0.85))
			draw_circle(c + Vector2(-r * 0.2, -r * 0.22), r * 0.16, Color(1, 1, 1, 0.6))
			draw_circle(c, r * 0.22, INK)
		"gear":
			for i in 8:
				var a := TAU * float(i) / 8.0
				draw_line(c + Vector2(cos(a), sin(a)) * r * 0.5, c + Vector2(cos(a), sin(a)) * r * 0.92, INK, r * 0.38)
				draw_line(c + Vector2(cos(a), sin(a)) * r * 0.5, c + Vector2(cos(a), sin(a)) * r * 0.86, Color(1, 1, 1), r * 0.24)
			draw_circle(c, r * 0.66, INK)
			draw_circle(c, r * 0.56, Color(1, 1, 1))
			draw_circle(c, r * 0.24, INK)
		"trophy", "missions":
			var cup := PackedVector2Array([c + Vector2(-r * 0.6, -r * 0.7), c + Vector2(r * 0.6, -r * 0.7),
				c + Vector2(r * 0.42, r * 0.05), c + Vector2(-r * 0.42, r * 0.05)])
			draw_arc(c + Vector2(-r * 0.6, -r * 0.35), r * 0.28, PI * 0.5, PI * 1.5, 10, INK, r * 0.16)
			draw_arc(c + Vector2(r * 0.6, -r * 0.35), r * 0.28, -PI * 0.5, PI * 0.5, 10, INK, r * 0.16)
			draw_colored_polygon(cup, Color(1.0, 0.80, 0.2))
			draw_polyline(_closed(cup), INK, r * 0.12, true)
			draw_rect(Rect2(c.x - r * 0.12, c.y + r * 0.05, r * 0.24, r * 0.4), Color(1.0, 0.7, 0.15))
			draw_rect(Rect2(c.x - r * 0.48, c.y + r * 0.45, r * 0.96, r * 0.32), INK)
		"play":
			var tri := PackedVector2Array([c + Vector2(-r * 0.45, -r * 0.62), c + Vector2(r * 0.68, 0), c + Vector2(-r * 0.45, r * 0.62)])
			draw_colored_polygon(tri, Color(1, 1, 1))
			draw_polyline(_closed(tri), INK, r * 0.14, true)
		"back", "fwd":
			var fx := -1.0 if kind == "fwd" else 1.0
			var pts := PackedVector2Array([c + Vector2(r * 0.35 * fx, -r * 0.6), c + Vector2(-r * 0.3 * fx, 0), c + Vector2(r * 0.35 * fx, r * 0.6)])
			draw_polyline(pts, INK, r * 0.42, true)
			draw_polyline(pts, Color(1, 1, 1), r * 0.24, true)
		"lock":
			draw_arc(c + Vector2(0, -r * 0.15), r * 0.38, PI, TAU, 12, INK, r * 0.2)
			draw_rect(Rect2(c.x - r * 0.6, c.y - r * 0.15, r * 1.2, r * 0.85), INK)
			draw_rect(Rect2(c.x - r * 0.5, c.y - r * 0.05, r * 1.0, r * 0.65), Color(1.0, 0.8, 0.25))
		"star":
			_star(c, r * 0.95, Color(1.0, 0.82, 0.2))
		"ad":
			# little TV with a play triangle = "watch an ad (optional)"
			var body := Rect2(c.x - r * 0.85, c.y - r * 0.55, r * 1.7, r * 1.25)
			draw_rect(body.grow(r * 0.08), INK)
			draw_rect(body, Color(1.0, 0.39, 0.55))
			draw_line(c + Vector2(-r * 0.35, -r * 0.6), c + Vector2(-r * 0.05, -r * 0.92), INK, r * 0.12)
			draw_line(c + Vector2(r * 0.35, -r * 0.6), c + Vector2(r * 0.05, -r * 0.92), INK, r * 0.12)
			var tri2 := PackedVector2Array([c + Vector2(-r * 0.22, -r * 0.3), c + Vector2(r * 0.34, r * 0.07), c + Vector2(-r * 0.22, r * 0.44)])
			draw_colored_polygon(tri2, Color(1, 1, 1))
		"check":
			var p2 := PackedVector2Array([c + Vector2(-r * 0.55, 0), c + Vector2(-r * 0.15, r * 0.42), c + Vector2(r * 0.6, -r * 0.45)])
			draw_polyline(p2, INK, r * 0.42, true)
			draw_polyline(p2, Color(0.4, 1.0, 0.5), r * 0.24, true)
		"pause":
			for x: float in [-0.3, 0.3]:
				var rr := Rect2(c.x + r * x - r * 0.16, c.y - r * 0.55, r * 0.32, r * 1.1)
				draw_rect(rr.grow(r * 0.07), INK)
				draw_rect(rr, Color(1, 1, 1))
		"hangar":
			var roof := PackedVector2Array([c + Vector2(-r * 0.9, -r * 0.05), c + Vector2(0, -r * 0.8), c + Vector2(r * 0.9, -r * 0.05)])
			draw_rect(Rect2(c.x - r * 0.75, c.y - r * 0.1, r * 1.5, r * 0.85), INK)
			draw_rect(Rect2(c.x - r * 0.65, c.y - r * 0.02, r * 1.3, r * 0.7), Color(1.0, 0.6, 0.2))
			draw_colored_polygon(roof, Color(0.9, 0.3, 0.3))
			draw_polyline(roof, INK, r * 0.14, true)
			draw_rect(Rect2(c.x - r * 0.3, c.y + r * 0.2, r * 0.6, r * 0.48), INK)
		"gift":
			draw_rect(Rect2(c.x - r * 0.75, c.y - r * 0.25, r * 1.5, r * 1.0), INK)
			draw_rect(Rect2(c.x - r * 0.65, c.y - r * 0.15, r * 1.3, r * 0.8), Color(1.0, 0.39, 0.55))
			draw_rect(Rect2(c.x - r * 0.85, c.y - r * 0.5, r * 1.7, r * 0.35), INK)
			draw_rect(Rect2(c.x - r * 0.78, c.y - r * 0.44, r * 1.56, r * 0.24), Color(1.0, 0.5, 0.65))
			draw_rect(Rect2(c.x - r * 0.12, c.y - r * 0.48, r * 0.24, r * 1.12), Color(1.0, 0.85, 0.3))
			draw_circle(c + Vector2(-r * 0.25, -r * 0.62), r * 0.2, Color(1.0, 0.85, 0.3))
			draw_circle(c + Vector2(r * 0.25, -r * 0.62), r * 0.2, Color(1.0, 0.85, 0.3))
		"sound":
			var spk := PackedVector2Array([c + Vector2(-r * 0.7, -r * 0.25), c + Vector2(-r * 0.35, -r * 0.25),
				c + Vector2(r * 0.05, -r * 0.65), c + Vector2(r * 0.05, r * 0.65), c + Vector2(-r * 0.35, r * 0.25),
				c + Vector2(-r * 0.7, r * 0.25)])
			draw_colored_polygon(spk, Color(1, 1, 1))
			draw_polyline(_closed(spk), INK, r * 0.12, true)
			draw_arc(c + Vector2(r * 0.1, 0), r * 0.4, -0.8, 0.8, 8, Color(1, 1, 1), r * 0.12)
			draw_arc(c + Vector2(r * 0.1, 0), r * 0.7, -0.8, 0.8, 8, Color(1, 1, 1), r * 0.12)
		"globe":
			draw_circle(c, r * 0.9, INK)
			draw_circle(c, r * 0.78, Color(0.35, 0.75, 1.0))
			draw_arc(c, r * 0.78, 0, TAU, 24, Color(1, 1, 1, 0.8), r * 0.08)
			draw_line(c + Vector2(-r * 0.78, 0), c + Vector2(r * 0.78, 0), Color(1, 1, 1, 0.8), r * 0.08)
			draw_set_transform(c, 0.0, Vector2(0.45, 1.0))
			draw_arc(Vector2.ZERO, r * 0.78, 0, TAU, 24, Color(1, 1, 1, 0.8), r * 0.12)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"skull":
			draw_circle(c, r * 0.8, Color(1, 1, 1))
			draw_circle(c + Vector2(-r * 0.3, -r * 0.05), r * 0.2, INK)
			draw_circle(c + Vector2(r * 0.3, -r * 0.05), r * 0.2, INK)
		"pigeon":
			draw_circle(c, r * 0.72, INK)
			draw_circle(c, r * 0.62, Color(0.72, 0.76, 0.86))
			draw_circle(c + Vector2(r * 0.2, -r * 0.18), r * 0.14, INK)
			draw_colored_polygon(PackedVector2Array([c + Vector2(r * 0.55, -r * 0.05), c + Vector2(r * 0.95, r * 0.08),
				c + Vector2(r * 0.55, r * 0.22)]), Color(1.0, 0.65, 0.2))
		_:
			draw_circle(c, r * 0.8, Color(1, 1, 1))


func _closed(p: PackedVector2Array) -> PackedVector2Array:
	var q := p.duplicate()
	q.append(p[0])
	return q


func _star(c: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI * 0.5 + TAU * float(i) / 10.0
		pts.append(c + Vector2(cos(a), sin(a)) * (r if i % 2 == 0 else r * 0.45))
	draw_colored_polygon(pts, col)
	draw_polyline(_closed(pts), INK, r * 0.14, true)


func _plane(c: Vector2, r: float, col: Color) -> void:
	var body := PackedVector2Array([c + Vector2(0, -r * 0.9), c + Vector2(r * 0.14, -r * 0.6),
		c + Vector2(r * 0.14, r * 0.7), c + Vector2(0, r * 0.85), c + Vector2(-r * 0.14, r * 0.7),
		c + Vector2(-r * 0.14, -r * 0.6)])
	var wing := PackedVector2Array([c + Vector2(-r * 0.9, r * 0.05), c + Vector2(0, -r * 0.25),
		c + Vector2(r * 0.9, r * 0.05), c + Vector2(r * 0.9, r * 0.22), c + Vector2(-r * 0.9, r * 0.22)])
	draw_colored_polygon(wing, col)
	draw_polyline(_closed(wing), INK, r * 0.1, true)
	draw_colored_polygon(body, col)
	draw_polyline(_closed(body), INK, r * 0.1, true)
