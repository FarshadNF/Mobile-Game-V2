extends Node2D
## The world map (concept A, "road-trip diorama"): every world is a tall
## painted page set (6 pages of 720x1080, art "mapw_<world>_<page>") with a
## dotted flight trail winding between signpost stops. The journey goes UP,
## like the flight itself. Done stops are gold, the current one has a flag
## and the brothers' plane parked next to it, what lies ahead is under fog.
## Lieutenants and the world boss stand on red signposts with a crown.
## When the player comes back after a win, the plane flies along the trail
## to the new stop.
##
## Without the painted pages the in-flight ground tiles of each world are
## used (map_<biome>_NN, 720x1080, one per page), or a plain ground colour.

const PAGE := Vector2(720, 1080)
const PAGES := 6                  # pages per world
const STOPS_PER_PAGE := 4         # every page ends with a lieutenant / boss lair
const BIOMES := ["meadow", "desert", "sea", "snow", "city", "space"]
const GROUND := [Color(0.47, 0.6, 0.29), Color(0.85, 0.7, 0.45), Color(0.25, 0.55, 0.75),
	Color(0.85, 0.9, 0.95), Color(0.5, 0.5, 0.55), Color(0.12, 0.1, 0.25)]
## Stop positions on the 3 page layouts (page space, y grows down; stop 1 of
## a page is at the bottom, stop 4 is the lair at the top). The trail enters
## every page at the bottom middle and leaves at the top middle, so pages
## join up. The same numbers are drawn into assets/art_inbox/map_guide_1..3.png.
const LAYOUT := [
	[Vector2(360, 950), Vector2(175, 735), Vector2(475, 530), Vector2(330, 270)],
	[Vector2(430, 950), Vector2(565, 720), Vector2(260, 520), Vector2(400, 270)],
	[Vector2(290, 950), Vector2(150, 715), Vector2(440, 510), Vector2(545, 280)],
]
const INK := Color(0.106, 0.149, 0.286)
const CFG := "user://map.cfg"
## Centre of the round face on each signpost picture (fraction of its height, from the top).
const FACE_Y := {"stop_normal": 0.355, "stop_done": 0.355, "stop_locked": 0.35, "stop_chest": 0.36,
	"stop_current": 0.475, "stop_boss": 0.52}

var view := Vector2(720, 1280)
var sc := 1.0                     # map width 720 -> screen width
var total_h := 0.0                # map height in map space
var cam := 0.0                    # map-space y of the top of the screen
var vel := 0.0
var ui: Control
var map: Node2D
var plane: HeroPlane
var frontier := 1
var _samples: PackedVector2Array = PackedVector2Array()
var _sample_stop: PackedFloat32Array = PackedFloat32Array()   # stop index (float) of each sample
var _press := Vector2.ZERO
var _press_t := 0.0
var _dragging := false
var _moved := 0.0
var _fly := -1.0                  # >= 0 while the plane flies to the new stop
var _fly_from := 0.0
var _t := 0.0


func _ready() -> void:
	view = get_viewport_rect().size
	sc = view.x / PAGE.x
	total_h = float(FlightCfg.WORLDS * PAGES) * PAGE.y
	frontier = clampi(GameState.level, 1, FlightCfg.WORLDS * FlightCfg.LEVELS_PER_WORLD)
	_build_trail()

	map = Node2D.new()
	map.scale = Vector2(sc, sc)
	add_child(map)
	map.draw.connect(_draw_map)
	plane = HeroPlane.new()
	plane.setup(GameState.parts)
	plane.plane_scale = 0.6
	plane.z_index = 5
	map.add_child(plane)

	_build_ui()
	var last := _last_seen()
	if last >= 1 and last < frontier:
		_fly_from = float(last - 1)
		_fly = 0.0
		_place_plane(_fly_from)
		cam = _cam_for(stop_pos(last).y)
	else:
		_place_plane(float(frontier - 1))
		cam = _cam_for(stop_pos(frontier).y)
	_save_seen(frontier)
	Audio.play_music("menu")


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	ui = Control.new()
	ui.theme = UIKit.theme()
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(ui)
	UIKit.fill_parent(ui)
	var back := UIKit.icon_button("", "back", UIKit.PANEL_HI, 84, 30)
	UIKit.corner(back, "tl", 84, 84, 18, 16)
	back.pressed.connect(_back)
	ui.add_child(back)
	var title := UIKit.title(Loc.t("rally_map"), 46)
	UIKit.span_top(title, 22, 70, 120)
	ui.add_child(title)
	var cp: Array = UIKit.coin_pill(30)
	UIKit.corner(cp[0], "tr", 200, 60, 18, 28)
	ui.add_child(cp[0])
	(cp[1] as Label).text = Loc.digits(str(GameState.coins))


func _back() -> void:
	if _sheet != null:
		_close_sheet()
		return
	Audio.play("ui_click")
	get_tree().change_scene_to_file("res://scenes/menu.tscn")


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_back()


# ================================================================ geometry ==

static func world_of_stop(lv: int) -> int:
	return (lv - 1) / FlightCfg.LEVELS_PER_WORLD + 1


func page_top(w: int, p: int) -> float:
	return total_h - float((w - 1) * PAGES + p + 1) * PAGE.y


## Map-space position of level lv's stop.
func stop_pos(lv: int) -> Vector2:
	var k := (lv - 1) % FlightCfg.LEVELS_PER_WORLD
	var w := world_of_stop(lv)
	var p := k / STOPS_PER_PAGE
	var lp: Vector2 = LAYOUT[p % LAYOUT.size()][k % STOPS_PER_PAGE]
	return Vector2(lp.x, page_top(w, p) + lp.y)


## One Catmull-Rom trail through every stop, with a joint at each page edge.
func _build_trail() -> void:
	var pts: Array = [Vector2(360, total_h + 40.0)]
	var idx: Array = [-1.0]
	for w in range(1, FlightCfg.WORLDS + 1):
		for p in PAGES:
			for j in STOPS_PER_PAGE:
				var lv := (w - 1) * FlightCfg.LEVELS_PER_WORLD + p * STOPS_PER_PAGE + j + 1
				pts.append(stop_pos(lv))
				idx.append(float(lv - 1))
			pts.append(Vector2(360, page_top(w, p)))
			idx.append(float((w - 1) * FlightCfg.LEVELS_PER_WORLD + p * STOPS_PER_PAGE + STOPS_PER_PAGE - 1) + 0.5)
	for i in range(pts.size() - 1):
		var p0: Vector2 = pts[maxi(i - 1, 0)]
		var p1: Vector2 = pts[i]
		var p2: Vector2 = pts[i + 1]
		var p3: Vector2 = pts[mini(i + 2, pts.size() - 1)]
		var n := maxi(6, int(p1.distance_to(p2) / 14.0))
		for s in n:
			var u := float(s) / float(n)
			_samples.append(_cr(p0, p1, p2, p3, u))
			_sample_stop.append(lerpf(float(idx[i]), float(idx[i + 1]), u))
	_samples.append(pts[-1])
	_sample_stop.append(float(idx[-1]))


static func _cr(p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2, u: float) -> Vector2:
	var u2 := u * u
	var u3 := u2 * u
	return 0.5 * ((2.0 * p1) + (-p0 + p2) * u + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * u2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * u3)


## Point on the trail at a (fractional) stop index (0 = level 1).
func _trail_at(si: float) -> Vector2:
	var lo := 0
	var hi := _sample_stop.size() - 1
	while hi - lo > 1:
		var mid := (lo + hi) / 2
		if _sample_stop[mid] <= si:
			lo = mid
		else:
			hi = mid
	var a := _sample_stop[lo]
	var b := _sample_stop[hi]
	var u := 0.0 if b <= a else clampf((si - a) / (b - a), 0.0, 1.0)
	return _samples[lo].lerp(_samples[hi], u)


func _cam_for(map_y: float) -> float:
	return clampf(map_y - view.y / sc * 0.58, 0.0, total_h - view.y / sc)


func _place_plane(si: float) -> void:
	var at := _trail_at(si)
	var ahead := _trail_at(si + 0.15)
	plane.position = at + Vector2(-92, -10)
	plane.rotation = clampf((ahead - at).angle() + PI * 0.5, -0.6, 0.6) if ahead.distance_to(at) > 1.0 else 0.0


# ================================================================== update ==

func _process(delta: float) -> void:
	_t += delta
	if _fly >= 0.0:
		_fly += delta / 1.8
		var u := clampf(_fly, 0.0, 1.0)
		var e := u * u * (3.0 - 2.0 * u)
		var si := lerpf(_fly_from, float(frontier - 1), e)
		_place_plane(si)
		cam = lerpf(cam, _cam_for(_trail_at(si).y), clampf(delta * 4.0, 0.0, 1.0))
		if _fly >= 1.0:
			_fly = -1.0
			Audio.play("ui_win_sting", 1.3, -10.0)
			Juice.burst((stop_pos(frontier) - Vector2(0, cam)) * sc, UIKit.GOLD, 18, 260.0)
	else:
		plane.position.y += sin(_t * 2.2) * 0.12
		if not _dragging:
			cam += vel * delta
			vel *= pow(0.04, delta)
			if absf(vel) < 4.0:
				vel = 0.0
	cam = clampf(cam, 0.0, total_h - view.y / sc)
	map.position = Vector2(0, -cam * sc)
	map.queue_redraw()


func _unhandled_input(ev: InputEvent) -> void:
	var pressed := false
	var released := false
	var pos := Vector2.ZERO
	if ev is InputEventScreenTouch:
		pos = (ev as InputEventScreenTouch).position
		pressed = (ev as InputEventScreenTouch).pressed
		released = not pressed
	elif ev is InputEventMouseButton and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		pos = (ev as InputEventMouseButton).position
		pressed = (ev as InputEventMouseButton).pressed
		released = not pressed
	elif ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed:
		var mb := ev as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			cam -= 90.0
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			cam += 90.0
		return
	elif ev is InputEventScreenDrag or (ev is InputEventMouseMotion and _dragging):
		var rel: Vector2 = ev.relative
		cam -= rel.y / sc
		_moved += absf(rel.y)
		var dt := maxf(Time.get_ticks_msec() / 1000.0 - _press_t, 0.016)
		vel = lerpf(vel, -rel.y / sc / dt, 0.35)
		_press_t = Time.get_ticks_msec() / 1000.0
		_fly = -1.0 if _fly >= 0.0 and _moved > 30.0 else _fly
		return
	if pressed:
		_dragging = true
		_moved = 0.0
		_press = pos
		_press_t = Time.get_ticks_msec() / 1000.0
		vel = 0.0
	elif released and _dragging:
		_dragging = false
		if _moved < 14.0:
			vel = 0.0
			_tap(pos)


func _tap(screen: Vector2) -> void:
	var mp := screen / sc + Vector2(0, cam)
	var best := -1
	var bd := 80.0
	var first := 1                       # every finished level can be replayed
	var last := mini(FlightCfg.WORLDS * FlightCfg.LEVELS_PER_WORLD, frontier + 2)
	for lv in range(first, last + 1):
		var d := (stop_pos(lv) + Vector2(0, -46)).distance_to(mp)
		if d < bd:
			bd = d
			best = lv
	if best < 0:
		return
	if best > frontier:
		Audio.play("ui_click", 0.7, -6.0)
		Juice.haptic(12)
		return
	Audio.play("click", 1.0, 0.0)
	_open_sheet(best)


func _start(lv: int, hard: bool) -> void:
	GameState.play_level = lv if lv < GameState.level else -1
	GameState.play_hard = hard
	get_tree().change_scene_to_file("res://scenes/flight.tscn" if GameState.seen.has("intro") else "res://scenes/intro.tscn")


# ============================================================ level sheet ==

var _sheet: Control
var _sheet_hard := false


## Tapping a stop opens its sheet: the level, who waits there, the medals
## won so far, and NORMAL / HARD (hard opens once the level is finished).
func _open_sheet(lv: int) -> void:
	_close_sheet()
	vel = 0.0
	var done := lv < frontier
	if not done:
		_sheet_hard = false
	_sheet = Control.new()
	_sheet.mouse_filter = Control.MOUSE_FILTER_STOP
	ui.add_child(_sheet)
	UIKit.fill_parent(_sheet)
	var dim := UIKit.dim(0.5)
	_sheet.add_child(dim)
	var cc := CenterContainer.new()
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sheet.add_child(cc)
	UIKit.fill_parent(cc)
	var card := UIKit.card(30)
	card.custom_minimum_size = Vector2(560, 0)
	cc.add_child(card)
	var vb := UIKit.vbox(16)
	card.add_child(vb)
	var w := world_of_stop(lv)
	var k := (lv - 1) % FlightCfg.LEVELS_PER_WORLD + 1
	vb.add_child(UIKit.title(Loc.f("level_n", [k]), 48, UIKit.GOLD))
	var meta := FlightLevels.make(lv)
	var sub := Loc.t("world_%d" % w)
	if str(meta.get("boss", "")) != "":
		sub = Loc.t("boss_" + str(meta["boss"]))
	var sl := UIKit.label(sub, 26, Color(1, 0.75, 0.6) if str(meta.get("boss", "")) != "" else Color(0.85, 0.9, 1.0))
	sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(sl)
	var row := UIKit.hbox(26)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_child(row)
	var mask := GameState.medal_mask(lv, _sheet_hard)
	for i in 3:
		var key: String = ["medal_finish", "medal_bolts", "medal_intact"][i]
		var col := UIKit.vbox(2)
		row.add_child(col)
		var ic := UIIcon.make(key, 84.0)
		if (mask & (1 << i)) == 0:
			ic.modulate = Color(0.25, 0.3, 0.45, 0.9)
		col.add_child(ic)
		var ml := UIKit.small(Loc.t(key + ("_hard" if _sheet_hard else "")), 18)
		ml.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ml.custom_minimum_size.x = 130
		col.add_child(ml)
	var modes := UIKit.hbox(14)
	modes.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_child(modes)
	for h: bool in [false, true]:
		var on := h == _sheet_hard
		var mb := UIKit.button(Loc.t("hard_mode" if h else "normal_mode"), 72, 26, (UIKit.CORAL if h else UIKit.PANEL_HI))
		mb.custom_minimum_size = Vector2(220, 72)
		mb.disabled = h and not done
		mb.modulate = Color.WHITE if on else Color(0.62, 0.62, 0.7)
		mb.pressed.connect(func() -> void:
			_sheet_hard = h
			_open_sheet(lv))
		modes.add_child(mb)
	var note := UIKit.small(Loc.t("hard_note") if _sheet_hard else (Loc.t("hard_locked") if not done else ""), 20, Color(1, 0.88, 0.65))
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size = Vector2(480, 30)
	vb.add_child(note)
	var pb := UIKit.primary_button(Loc.t("play"), 100, 40)
	pb.pressed.connect(func() -> void: _start(lv, _sheet_hard))
	vb.add_child(pb)
	var cb := UIKit.button(Loc.t("close"), 70, 26)
	cb.pressed.connect(func() -> void:
		Audio.play("ui_back")
		_close_sheet())
	vb.add_child(cb)


func _close_sheet() -> void:
	if _sheet != null:
		_sheet.queue_free()
		_sheet = null


# ==================================================================== draw ==

func _draw_map() -> void:
	var top := cam - 40.0
	var bot := cam + view.y / sc + 40.0
	# ground pages
	for w in range(1, FlightCfg.WORLDS + 1):
		for p in PAGES:
			var y0 := page_top(w, p)
			if y0 > bot or y0 + PAGE.y < top:
				continue
			_draw_page(w, p, y0)
	_draw_page_joins(top, bot)
	_draw_trail(top, bot)
	# world borders: a cloud bank and the world's name
	for w in range(1, FlightCfg.WORLDS + 1):
		var yb := page_top(w, 0) + PAGE.y       # bottom edge of world w
		if yb > top - 300.0 and yb < bot + 300.0:
			_draw_border(w, yb)
	_draw_fog(top, bot)
	# stops, back to front (higher on screen first)
	var lv_hi := mini(FlightCfg.WORLDS * FlightCfg.LEVELS_PER_WORLD, frontier + 2)
	for lv in range(lv_hi, 0, -1):
		var sp := stop_pos(lv)
		if sp.y < top - 120.0 or sp.y > bot + 160.0:
			continue
		_draw_stop(lv, sp)


func _draw_page(w: int, p: int, y0: float) -> void:
	var key := "mapw_%d_%d" % [w, p + 1]
	if Art.has(key):
		map.draw_texture_rect(Art.tex(key), Rect2(0, y0, PAGE.x, PAGE.y), false)
		return
	var biome: String = BIOMES[(w - 1) % BIOMES.size()]
	var tk := "map_%s_%02d" % [biome, p + 1]
	var r := Rect2(0, y0, PAGE.x, PAGE.y)
	if Art.has(tk):
		map.draw_texture_rect(Art.tex(tk), r, false)
	else:
		map.draw_rect(r, GROUND[(w - 1) % GROUND.size()])


## Until the painted map pages arrive the level tiles stand in; their plain
## top/bottom bands meet at every page edge. A connector strip (hedge, river,
## railway…) with soft edges covers each join.
func _draw_page_joins(top: float, bot: float) -> void:
	for w in range(1, FlightCfg.WORLDS + 1):
		if Art.has("mapw_%d_1" % w):
			continue
		var biome: String = BIOMES[(w - 1) % BIOMES.size()]
		for p in PAGES:
			var y := page_top(w, p)
			if p == PAGES - 1 or y < top - 240.0 or y > bot + 240.0:
				continue
			var key := "conn_%s_%02d" % [biome, p % 6 + 1]
			if not Art.has(key):
				continue
			var h := PAGE.x * Art.tex(key).get_size().y / Art.tex(key).get_size().x
			var y0 := y - h * 0.5
			var f := 0.28
			for band in [[0.0, f, 0.0, 1.0], [f, 1.0 - f, 1.0, 1.0], [1.0 - f, 1.0, 1.0, 0.0]]:
				var a: float = band[0]
				var b: float = band[1]
				map.draw_polygon(PackedVector2Array([Vector2(0, y0 + a * h), Vector2(PAGE.x, y0 + a * h), Vector2(PAGE.x, y0 + b * h), Vector2(0, y0 + b * h)]),
					PackedColorArray([Color(1, 1, 1, band[2]), Color(1, 1, 1, band[2]), Color(1, 1, 1, band[3]), Color(1, 1, 1, band[3])]),
					PackedVector2Array([Vector2(0, a), Vector2(1, a), Vector2(1, b), Vector2(0, b)]), Art.tex(key))


func _draw_trail(top: float, bot: float) -> void:
	var done_to := float(frontier - 1)
	var acc := 0.0
	for i in range(1, _samples.size()):
		var a := _samples[i - 1]
		var b := _samples[i]
		var seg := a.distance_to(b)
		acc += seg
		if maxf(a.y, b.y) < top or minf(a.y, b.y) > bot:
			continue
		if fmod(acc, 34.0) > 20.0:
			continue
		var reached := _sample_stop[i] <= done_to
		map.draw_line(a, b, Color(0, 0, 0, 0.25), 13.0, true)
		map.draw_line(a, b, INK, 11.0, true)
		map.draw_line(a, b, UIKit.GOLD if reached else Color(1, 1, 1, 0.85), 7.0, true)


func _draw_border(w: int, yb: float) -> void:
	for i in 9:
		var ck := "fog_%d" % (i % 5 + 1) if Art.has("fog_1") else "cloud_%02d" % (i % 3 + 1)
		var x := -60.0 + float(i) * 105.0
		var y := yb - 30.0 + sin(float(i) * 1.7) * 26.0
		if Art.has(ck):
			Art.draw_centered(map, ck, Vector2(x, y), 300.0, 0.0, Color(1, 1, 1, 0.95))
		else:
			map.draw_circle(Vector2(x, y), 90.0, Color(1, 1, 1, 0.9))
	# the world's name on a ribbon
	var txt := Loc.f("world_n", [w]) + " · " + Loc.t("world_%d" % w)
	var f := UIKit.font()
	var fs := 30
	var tw := f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var r := Rect2(360.0 - tw * 0.5 - 30.0, yb - 54.0, tw + 60.0, 62.0)
	var bk := "map_banner_w%d" % w
	if Art.has(bk):
		# the world's own cloth ribbon (GPT pack 35), the name on its middle
		var bw := maxf(tw + 200.0, 460.0)
		Art.draw_centered(map, bk, Vector2(360.0, yb - 24.0), bw)
	else:
		map.draw_rect(r.grow(4.0), INK)
		map.draw_rect(r, UIKit.CORAL)
		map.draw_rect(Rect2(r.position + Vector2(0, r.size.y - 10.0), Vector2(r.size.x, 10.0)), Color(0, 0, 0, 0.18))
	# the name sits in the middle of the ribbon's flat band
	var cy := yb - 24.0 - 4.0 if Art.has(bk) else r.get_center().y
	var bl := Vector2(360.0 - tw * 0.5, cy + (f.get_ascent(fs) - f.get_descent(fs)) * 0.5)
	map.draw_string_outline(f, bl, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 6, INK)
	map.draw_string(f, bl, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)


## Everything beyond the next two stops is under fog: a soft edge of
## clouds, then a solid haze.
func _draw_fog(top: float, bot: float) -> void:
	var last := FlightCfg.WORLDS * FlightCfg.LEVELS_PER_WORLD
	if frontier + 2 > last:
		return
	var edge := stop_pos(frontier + 2).y - 150.0
	if edge < top:
		return
	map.draw_rect(Rect2(0, top, PAGE.x, edge - top), Color(0.86, 0.9, 0.97, 0.82))
	for i in 8:
		var x := -40.0 + float(i) * 115.0
		var y := edge + 10.0 + sin(float(i) * 2.3 + _t * 0.4) * 18.0
		var ck := "fog_%d" % (i % 5 + 1) if Art.has("fog_1") else "cloud_%02d" % (i % 3 + 1)
		if Art.has(ck):
			Art.draw_centered(map, ck, Vector2(x, y), 280.0, 0.0, Color(0.95, 0.97, 1.0, 0.97))
		else:
			map.draw_circle(Vector2(x, y), 80.0, Color(0.86, 0.9, 0.97, 0.9))


func _draw_stop(lv: int, sp: Vector2) -> void:
	var k := (lv - 1) % FlightCfg.LEVELS_PER_WORLD + 1
	var role: String = FlightLevels.BOSS_SLOTS.get(k, "")
	var locked := lv > frontier
	var key := "stop_locked" if locked else ("stop_current" if lv == frontier else "stop_done")
	if role != "":
		key = "stop_boss"
	# every world has its own signposts (GPT pack 35): stop_<state>_w<N>
	var wk := "%s_w%d" % [key, world_of_stop(lv)]
	if Art.has(wk):
		key = wk
	var w := 150.0 if role == "world" else (128.0 if role != "" else 112.0)
	var pulse := 1.0 + (0.05 * sin(_t * 5.0) if lv == frontier else 0.0)
	var tint := Color(0.62, 0.6, 0.66) if locked and role != "" else Color.WHITE
	# the post stands on the trail; the board is above it
	map.draw_set_transform(sp + Vector2(10, 4), 0.0, Vector2(1.0, 0.35))
	map.draw_circle(Vector2.ZERO, w * 0.36, Color(0, 0, 0, 0.22))
	map.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var face := sp + Vector2(0, -w * 0.62)
	var top := sp.y - w * 1.1
	var face_w := w * 0.55
	if Art.has(key):
		var tx := Art.tex(key)
		var h := w * pulse * tx.get_size().y / tx.get_size().x
		top = sp.y + 8.0 - h
		map.draw_texture_rect(tx, Rect2(sp.x - w * pulse * 0.5, top, w * pulse, h), false, tint)
		# centre of the round sign face, measured on the art (fraction of its height from the top)
		var base := key.get_slice("_w", 0)
		var fy: float = FACE_Y.get(base, 0.355)
		if base == "stop_current" and not key.contains("_w"):
			fy = 0.43
		face = Vector2(sp.x, top + h * fy)
		face_w = w * pulse * 0.52
	else:
		map.draw_circle(face, w * 0.34, INK)
		map.draw_circle(face, w * 0.3, Color(0.75, 0.55, 0.32))
	var f := UIKit.font()
	var txt := Loc.digits(str(k))
	var fs := int(round(w * (0.27 if role == "" else 0.24)))
	while fs > 14 and f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > face_w * 0.8:
		fs -= 1
	var tw := f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	if locked:
		face.y -= w * 0.03                 # the padlock hangs on the face's lower edge
	# baseline so the digits sit in the exact middle of the face
	var base_y := face.y + (f.get_ascent(fs) - f.get_descent(fs)) * 0.5
	var at := Vector2(face.x - tw * 0.5, base_y)
	if locked:
		# still readable on the greyed boss signs, but quieter than the open stops
		map.draw_string_outline(f, at, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 6, Color(0.1, 0.12, 0.2, 0.8))
		map.draw_string(f, at, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.92, 0.9, 0.86))
	else:
		map.draw_string_outline(f, at, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 8, INK)
		map.draw_string(f, at, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)
	if not locked:
		var mask := GameState.medal_mask(lv)
		var hmask := GameState.medal_mask(lv, true)
		for m in 3:
			var p := sp + Vector2(-22.0 + float(m) * 22.0, 22.0)
			map.draw_circle(p, 8.0, INK)
			map.draw_circle(p, 6.0, UIKit.GOLD if (mask & (1 << m)) != 0 else Color(1, 1, 1, 0.25))
			if (hmask & (1 << m)) != 0:
				map.draw_circle(p, 6.0, Color(0.95, 0.3, 0.25))
				map.draw_circle(p, 3.0, UIKit.GOLD)
	if role != "" and lv >= frontier and lv <= frontier + 2:
		# recommended gun level, on the kit's gold tag above the sign
		var rec := FlightCfg.recommended_gun(lv)
		var ok := GameState.part_level("gun") >= rec
		var rt := Loc.t("rec_power") % Loc.digits(str(rec))
		var rfs := 20
		var rtw := f.get_string_size(rt, HORIZONTAL_ALIGNMENT_LEFT, -1, rfs).x
		var tag_w := rtw + 64.0
		var tag_h := 40.0
		var tc := Vector2(sp.x, top - tag_h * 0.5 - 2.0)
		if Art.has("kit_tag"):
			var tt := Art.tex("kit_tag")
			tag_h = tag_w * tt.get_size().y / tt.get_size().x
			tc = Vector2(sp.x, top - tag_h * 0.5 - 2.0)
			map.draw_texture_rect(tt, Rect2(tc - Vector2(tag_w, tag_h) * 0.5, Vector2(tag_w, tag_h)), false,
				Color(0.75, 1.0, 0.75) if ok else Color.WHITE)
		else:
			var rr := Rect2(tc - Vector2(tag_w, tag_h) * 0.5, Vector2(tag_w, tag_h))
			map.draw_rect(rr.grow(3.0), INK)
			map.draw_rect(rr, Color(0.35, 0.75, 0.35) if ok else Color(0.95, 0.55, 0.2))
		var rb := tc.y + (f.get_ascent(rfs) - f.get_descent(rfs)) * 0.5
		map.draw_string(f, Vector2(tc.x - rtw * 0.5, rb), rt, HORIZONTAL_ALIGNMENT_LEFT, -1, rfs, INK)


# ============================================================ remembering ==

static func _last_seen() -> int:
	var c := ConfigFile.new()
	if c.load(CFG) != OK:
		return -1
	return int(c.get_value("map", "shown", -1))


static func _save_seen(lv: int) -> void:
	var c := ConfigFile.new()
	c.load(CFG)
	c.set_value("map", "shown", lv)
	c.save(CFG)
