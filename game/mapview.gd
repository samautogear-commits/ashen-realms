class_name MapView extends Control
# The map page: moves the camera over the carved table map and writes the names on it.
var ui: UI
var moved := 0.0
var down := false
var turning := false
var m3 := Map3.new()
var ov := Control.new()
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	if ui.map_z == 0.0:
		ui.map_z = maxf(0.036, (get_viewport_rect().size.y - 260.0) / (World.OZ * 2.0))  # the whole world first
	var p := here()
	ui.map_c = Vector2(p.x, p.z) if ui.map_at == Vector2.INF else ui.map_at
	if ui.map_z < 0.06 and ui.map_at == Vector2.INF: ui.map_c = Vector2(0, 600)
	ui.map_at = Vector2.INF
	for c: Control in [m3, ov]:
		c.set_anchors_preset(Control.PRESET_FULL_RECT)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(c)
	m3.turn = ui.map_turn
	ov.draw.connect(_paint)
	for q: Dictionary in G.world.places:
		if known(q):
			m3.pin(q)
	m3.me.position = Map3.p3(p.x, p.z)
	m3.me.rotation.y = G.player.yaw
func here() -> Vector3:
	return G.game.stack[0].out if not G.game.stack.is_empty() else G.player.global_position
func to_s(p: Vector2) -> Vector2:
	return m3.to_s(p)
func known(p: Dictionary) -> bool:
	return p.type != "rest" and G.s.disc.has(str(p.id)) or p.type in ["city", "town", "castle"] and p.sub != "under"
func _process(dt: float) -> void:
	if size.y < 10:
		return
	var hv := _hit(get_local_mouse_position())
	for k: String in m3.pins:
		m3.pins[k].set_meta("hot", not hv.is_empty() and k == str(hv.id))
	m3.look(ui.map_c, ui.map_z, size, minf(dt, 0.05))
	var h := here()
	m3.me.position.y = Map3.p3(h.x, h.z).y + m3.me.scale.x * (0.75 + sin(m3.t * 4) * 0.2)
	ov.queue_redraw()
func _hit(at: Vector2) -> Dictionary:
	var b := {}
	var bd := 26.0
	for p: Dictionary in G.world.places:
		if not known(p):
			continue
		var d := to_s(Vector2(p.pos.x, p.pos.z)).distance_to(at)
		if d < bd:
			bd = d
			b = p
	return b
func _gui_input(e: InputEvent) -> void:
	var y := Map3.p3(ui.map_c.x, ui.map_c.y).y
	if e is InputEventMouseMotion:
		if turning:
			m3.turn -= e.relative.x * 0.006
			m3.tilt = clampf(m3.tilt + e.relative.y * 0.004, 0.45, 1.45)
			ui.map_turn = m3.turn
		elif down:
			var a := m3.from_s(e.position - e.relative, y)
			var b := m3.from_s(e.position, y)
			if a != Vector2.INF and b != Vector2.INF:
				ui.map_c += (a - b).limit_length(1500)
			moved += e.relative.length()
	elif e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed:
				moved = 0.0
			down = e.pressed
			if not e.pressed and moved < 6:
				var p := _hit(e.position)
				if not p.is_empty():
					ui.place_menu(p)
		elif e.button_index == MOUSE_BUTTON_RIGHT:
			turning = e.pressed
		elif e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			var old := ui.map_z
			ui.map_z = clampf(old * (1.2 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1 / 1.2), 0.034, 1.4)
			var w := m3.from_s(e.position, y)
			if w != Vector2.INF:
				ui.map_c += (w - ui.map_c).limit_length(9000) * (1.0 - old / ui.map_z)
	ui.map_c = ui.map_c.clamp(Vector2(-World.OX, -World.OZ) * 0.95, Vector2(World.OX, World.OZ) * 0.95)
func _name(f: Font, s: Vector2, t: String, c: Color, sz := 17) -> void:
	var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
	ov.draw_string_outline(f, s + Vector2(-w / 2, 0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, 7, Color(0.08, 0.05, 0.03))
	ov.draw_string(f, s + Vector2(-w / 2, 0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, c)
func _paint() -> void:
	var f := UI.font(true)
	var hv := _hit(get_local_mouse_position())
	var sc := Rect2(Vector2(-20, -20), size + Vector2(40, 40))
	var taken: Array[Rect2] = []  # names never lie on top of each other; cities come first
	var L: Array = G.world.places.filter(func(q: Dictionary) -> bool: return known(q) and (ui.map_z > 0.12 or q.type in ["city", "arena"] or q == hv))
	L.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return (4 if a == hv else 3 if a.type == "city" else 2 if a.type == "town" else 1) > (4 if b == hv else 3 if b.type == "city" else 2 if b.type == "town" else 1))
	for p: Dictionary in L:
		var s := to_s(Vector2(p.pos.x, p.pos.z))
		if not sc.has_point(s):
			continue
		var c := Color(1, 0.92, 0.7) if G.s.disc.get(str(p.id), 0) == 1 else Color(0.78, 0.74, 0.66)
		if G.s.cleared.has(str(p.id)):
			c = Color(0.6, 0.85, 0.55)
		var big: bool = p.type in ["city", "arena"]
		if big or (p.type == "town" and ui.map_z > 0.12) or p == hv or ui.map_z > 0.5:
			var w := f.get_string_size(p.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x + 8
			var r := Rect2(s.x - w / 2, s.y + 12, w, 20)
			if p != hv and taken.any(func(o: Rect2) -> bool: return o.intersects(r)): continue
			taken.append(r)
			_name(f, s + Vector2(0, 27), p.name, c, 20 if p == hv else 17)
	if G.s.get("wp") != null:  # the place you chose to go to
		var s := to_s(Vector2(G.s.wp.x, G.s.wp.z))
		var up := sin(m3.t * 4) * 3
		ov.draw_line(s, s + Vector2(0, -34 + up), Color(0.03, 0.08, 0.14), 5)
		ov.draw_colored_polygon(PackedVector2Array([s + Vector2(0, -38 + up), s + Vector2(26, -29 + up), s + Vector2(0, -18 + up)]), Color(0.03, 0.08, 0.14))
		ov.draw_colored_polygon(PackedVector2Array([s + Vector2(1, -35 + up), s + Vector2(21, -29 + up), s + Vector2(1, -21 + up)]), Color(0.35, 0.8, 1))
	if G.on:
		for r in Feats.LAND.size():
			var s := to_s(Feats.flag_at(r)) + Vector2(14, -8)
			var o: Dictionary = G.deeds.land.get(r, {"own": "", "col": 0})
			var c: Color = Feats.COLS[o.col] if o.own != "" else Color(0.7, 0.68, 0.64)
			var wv := sin(m3.t * 4 + r) * 2.5
			ov.draw_line(s, s + Vector2(0, -26), Color(0.08, 0.05, 0.03), 4)
			ov.draw_colored_polygon(PackedVector2Array([s + Vector2(0, -27), s + Vector2(20, -20 + wv), s + Vector2(0, -12)]), Color(0.08, 0.05, 0.03))
			ov.draw_colored_polygon(PackedVector2Array([s + Vector2(1, -25), s + Vector2(17, -20 + wv), s + Vector2(1, -14)]), c.lightened(0.15))
			if G.deeds.sieges.has(r):
				ov.draw_arc(s + Vector2(6, -16), 17 + sin(m3.t * 8) * 3, 0, TAU, 24, Color(1, 0.4, 0.25), 3)
			if o.own != "" and ui.map_z > 0.12:
				ov.draw_string(f, s + Vector2(22, -14), o.own, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, c.lightened(0.5))
	for d: Dictionary in G.s.digs:
		var s := to_s(Vector2(d.pos.x, d.pos.z))
		ov.draw_line(s - Vector2(7, 7), s + Vector2(7, 7), Color(0.85, 0.15, 0.1), 4)
		ov.draw_line(s - Vector2(7, -7), s + Vector2(7, -7), Color(0.85, 0.15, 0.1), 4)
	for q: Dictionary in G.s.q.values():
		var at := Quests.at(Quests.cur(q))
		if at == Vector3.INF:
			continue
		var s := to_s(Vector2(at.x, at.z))
		var c := UI.GOLD if q.main else Color(0.55, 0.8, 1)
		var on: bool = G.s.track == q.id
		ov.draw_arc(s, 15 + sin(m3.t * 5) * 2.5, 0, TAU, 28, c, 3.5 if on else 1.5)
		if on:
			_name(f, s + Vector2(0, -26 + sin(m3.t * 3) * 3), q.n, c, 16)
