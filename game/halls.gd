class_name Halls
# The insides of keeps: the great hall of each city and town, and the rooms of the wild castles.  Shape, stone, light and furniture come from the name of the place.
const ROOMS := ["armoury", "library", "kitchen", "dormitory", "chapel", "store", "study", "prison", "garden", "trophies", "workshop", "bath", "feast"]
const WALLS := [[16, Color(0.95, 0.92, 0.88)], [20, Color(1, 0.96, 0.9)], [23, Color(0.95, 0.95, 1)], [24, Color(0.9, 0.95, 0.9)], [25, Color(1.2, 1.1, 1.2)], [17, Color(0.85, 0.75, 0.68)], [26, Color(1.2, 1.1, 1)], [16, Color(1.1, 0.95, 0.75)], [23, Color(1.05, 0.9, 0.8)]]
const LIGHT := [Color(1, 0.66, 0.34), Color(1, 0.8, 0.5), Color(0.6, 0.85, 1), Color(0.7, 1, 0.7), Color(0.9, 0.6, 1), Color(1, 0.5, 0.3)]
static func mix(s: String) -> int:  # names that differ by one letter should still give very different places
	var r := RandomNumberGenerator.new()
	r.seed = hash(s)
	r.randi()
	return r.randi() & 0x7fffffff
static func robe(n: Interior) -> void:  # a castle's own stone and light
	var h := mix(n.key + "stone")
	var w: Array = WALLS[h % WALLS.size()]
	n.theme.w = w[0]
	n.theme.t = w[1]
	n.theme.f = [17, 9, 16, 23, 9][h / 11 % 5]
	n.theme.c = [17, 16, 26][h / 57 % 3]
	n.theme.l = LIGHT[h / 173 % LIGHT.size()]
static func at(n: Interior, p: Vector3, yaw := 0.0) -> void:
	Kit.at(n.g, p, yaw)
	n.dodge(p)
static func furnish(n: Interior, k: String, q: Rect2i) -> void:
	var g := n.g
	var m := n.rc(q)
	var W := q.size.x * 2.0
	var D := q.size.y * 2.0
	var cr: Color = Sites.CREST[n.region]
	var stn := func(p: Vector3, t: String, l: String) -> void: n.spots.append({"pos": p + Vector3(0, 1, 0), "label": l, "kind": "station", "st": t})
	match k:
		"armoury":
			for i in int(W):
				at(n, m + Vector3(-W + 1.2 + i * 2.0, 0, -D + 0.35))
				g.set_mat(17)
				g.box(Vector3(0, 1.2, 0), Vector3(1.7, 0.14, 0.2))
				g.set_mat(30)
				for x: float in [-0.5, 0.0, 0.5]: g.box(Vector3(x, 1.5, 0.14), Vector3(0.1, 2.1, 0.05))
			for x: float in [-W + 1.4, W - 1.4]:
				at(n, m + Vector3(x, 0, D * 0.3))
				g.set_mat(26)
				g.box(Vector3(0, 0.8, 0), Vector3(0.12, 1.6, 0.12))
				g.set_mat(30)
				g.tube([[Vector3(0, 1.0, 0), 0.3, 0.22], [Vector3(0, 1.55, 0), 0.42, 0.26], [Vector3(0, 1.75, 0), 0.14, 0.14]], 8)
				g.ball(Vector3(0, 1.95, 0), Vector3(0.17, 0.21, 0.18))
		"library", "study":
			for i in int(W * 0.8):
				at(n, m + Vector3(-W + 1.2 + i * 2.2, 0, -D + 0.35))
				Kit.shelf(g)
			for z in int(D * 0.6):
				at(n, m + Vector3(-W + 0.35, 0, -D + 2.2 + z * 2.2), PI / 2)
				Kit.shelf(g)
			at(n, m + Vector3(1.0, 0, 0.8))
			Kit.rug(g, 3, 2.4, cr)
			Kit.table(g, 1.8)
			at(n, m + Vector3(1.0, 0, 1.8), PI)
			Kit.chair(g)
			if k == "study":
				at(n, m + Vector3(W - 1.6, 0, 0.5))
				g.set_mat(31)
				g.cyl(Vector3.ZERO, 0.35, 0.1, 1.0, 6)
				g.set_mat(8, Color(0.6, 0.9, 1.4))
				g.ball(Vector3(0, 1.5, 0), Vector3(0.5, 0.5, 0.5), 10, 7)
		"kitchen":
			at(n, m + Vector3(-W + 0.5, 0, 0), PI / 2)
			Kit.hearth(g)
			n.lights.append([m + Vector3(-W + 1.8, 1, 0), Color(1, 0.6, 0.3), 9.0, 1.8])
			stn.call(m + Vector3(-W + 1.6, 0, 0), "cook", "Cook at the hearth")
			at(n, m + Vector3(0.6, 0, -0.4))
			Kit.table(g, 2.4)
			for i in 3:
				at(n, m + Vector3(W - 0.8, 0, -D + 1.2 + i * 1.3))
				if i % 2: Kit.crate(g)
				else: Kit.barrel(g)
			n._loose("bowl", m + Vector3(0.4, 0.9, -0.4))
			n._loose("plate", m + Vector3(1.1, 0.9, -0.4))
		"dormitory":
			for i in maxi(2, int(W * 0.7)):
				at(n, m + Vector3(-W + 1.3 + i * 2.8, 0, -D + 1.5))
				Kit.bed(g, cr.lightened(0.1 * (i % 3)))
		"chapel":
			at(n, m + Vector3(0, 0, -D + 1.3))
			Kit.statue(g, 23, 0.9)
			for i in maxi(1, int(D * 0.45)):
				at(n, m + Vector3(0, 0, -D * 0.2 + i * 1.8))
				Kit.bench(g, W * 0.9)
			n.lights.append([m + Vector3(0, 2.6, -D + 2.4), Color(1, 0.9, 0.7), 9.0, 1.4])
		"store":
			for i in 9:
				at(n, m + Vector3(-W + 1 + (i % 5) * 1.1, 0, -D + 0.9 + (i / 5) * 1.1), i * 0.2)
				if i % 3 == 0: Kit.crate(g)
				else: Kit.barrel(g)
		"prison":
			g.xf = Transform3D.IDENTITY
			g.set_mat(30, Color(0.35, 0.35, 0.38))
			for i in int(W * 4):
				var x := -W + 0.3 + i * 0.5
				if absf(x) > 0.9: g.box(m + Vector3(x, 1.6, -D * 0.25), Vector3(0.07, 3.2, 0.07))
			g.box(m + Vector3(0, 3.2, -D * 0.25), Vector3(W * 2, 0.12, 0.12), Basis.IDENTITY, true)
			at(n, m + Vector3(-W + 1.2, 0, -D + 1))
			g.set_mat(29)
			g.box(Vector3(0, 0.12, 0), Vector3(1.6, 0.24, 1.0))
		"garden":
			g.xf = Transform3D.IDENTITY
			g.set_mat(0)
			g.box(m + Vector3(0, 0.05, 0), Vector3(W * 1.4, 0.16, D * 1.4))
			for i in 7:
				var a := i * TAU / 7
				at(n, m + Vector3(cos(a) * W * 0.5, 0, sin(a) * D * 0.5))
				g.set_mat(1, Color(0.7, 1.3, 0.6))
				g.solid = false
				g.blob(Vector3(0, 0.6, 0), Vector3(0.7, 0.7, 0.7), i)
				g.set_mat(45, [Color(1, 0.4, 0.5), Color(1, 0.85, 0.4), Color(0.6, 0.5, 1)][i % 3], 0.2)
				g.ball(Vector3(0.2, 1.2, 0.2), Vector3(0.16, 0.16, 0.16), 6, 4)
				g.solid = true
			n.lights.append([m + Vector3(0, 3.0, 0), Color(0.8, 1, 0.7), 10.0, 1.6])
		"trophies":
			for i in maxi(2, int(W * 0.6)):
				at(n, m + Vector3(-W + 1.6 + i * 3.0, 2.0, -D + 0.12))
				g.set_mat(17)
				g.box(Vector3.ZERO, Vector3(1.0, 1.2, 0.12))
				g.set_mat(34)
				g.ball(Vector3(0, 0.1, 0.3), Vector3(0.25, 0.32, 0.36), 7, 5)
				for x: float in [-1.0, 1.0]: g.tube([[Vector3(x * 0.2, 0.3, 0.2), 0.07, 0.07], [Vector3(x * 0.6, 0.7, 0.2), 0.05, 0.05], [Vector3(x * 0.55, 1.2, 0.3), 0.01, 0.01]], 5)
			at(n, m)
			Kit.rug(g, 3.4, 2.6, Color(0.5, 0.38, 0.26))
		"workshop":
			at(n, m + Vector3(-W * 0.4, 0, -D + 1.6))
			Kit.forge(g)
			n.lights.append([m + Vector3(-W * 0.4, 1.6, -D + 2.6), Color(1, 0.45, 0.15), 8.0, 1.8])
			at(n, m + Vector3(0.9, 0, -0.2))
			Kit.anvil(g)
			stn.call(m + Vector3(0.9, 0, -0.2), "forge", "Use anvil")
		"bath":
			at(n, m)
			g.set_mat(23)
			g.cyl(Vector3.ZERO, 2.0, 2.0, 0.6, 12)
			g.set_mat(12, Color(0.5, 0.8, 0.9), 0.15)
			g.cyl(Vector3(0, 0.55, 0), 1.75, 1.75, 0.1, 12)
		"feast":
			for i in maxi(1, q.size.x / 3):
				var x := (i - (maxi(1, q.size.x / 3) - 1) * 0.5) * 4.6
				at(n, m + Vector3(x, 0, 0), PI / 2)
				Kit.table(g, D * 1.0)
				for z: float in [-0.95, 0.95]:
					at(n, m + Vector3(x + z, 0, 0), PI / 2)
					Kit.bench(g, D * 0.9)
				n._loose("mug", m + Vector3(x, 0.88, 0.6))
				n._loose("plate", m + Vector3(x, 0.88, -0.7))
		"throne": seat(n, m + Vector3(0, 0, -D + 3.4), mix(n.key + "seat") % 5, cr)
	g.xf = Transform3D.IDENTITY
static func seat(n: Interior, p: Vector3, k: int, cr: Color) -> void:  # five sorts of throne
	var g := n.g
	at(n, p)
	g.set_mat([16, 23, 17, 25, 24][k])
	for i in 2 + k % 2: g.box(Vector3(0, 0.1 + i * 0.2, 0), Vector3(6 - i * 1.2, 0.2, 3.6 - i * 0.8))
	var y := 0.4 + (k % 2) * 0.2
	match k:
		0, 3:
			g.set_mat(17 if k == 0 else 25, Color(0.6, 0.4, 0.3) if k == 0 else Color.WHITE)
			g.box(Vector3(0, y + 0.45, 0), Vector3(1.3, 0.9, 1))
			g.box(Vector3(0, y + 1.7, -0.45), Vector3(1.4, 3.0, 0.2))
			g.set_mat(31)
			g.box(Vector3(0, y + 3.2, -0.45), Vector3(1.5, 0.15, 0.25))
		1:
			g.set_mat(23)
			g.box(Vector3(0, y + 0.4, 0), Vector3(1.5, 0.8, 1.1))
			g.set_mat(31)
			for i in 9: g.box(Vector3(0, y + 1.6, -0.5) + Basis(Vector3.BACK, (i - 4) * 0.36) * Vector3(0, 1.0, 0), Vector3(0.12, 1.8, 0.1), Basis(Vector3.BACK, (i - 4) * 0.36), true)
		2:
			g.set_mat(26, Color(1.2, 1.05, 0.9))
			g.tube([[Vector3(0, y, 0), 0.9, 0.8], [Vector3(0, y + 0.9, 0), 0.7, 0.6]], 8)
			for x: float in [-1.0, 1.0]: g.tube([[Vector3(x * 0.6, y + 0.4, -0.3), 0.2, 0.2], [Vector3(x * 0.9, y + 1.8, -0.5), 0.14, 0.14], [Vector3(x * 0.5, y + 3.2, -0.4), 0.05, 0.05]], 6)
		4:
			g.set_mat(34)
			g.box(Vector3(0, y + 0.45, 0), Vector3(1.4, 0.9, 1))
			for i in 7: g.tube([[Vector3((i - 3) * 0.24, y + 0.8, -0.45), 0.1, 0.1], [Vector3((i - 3) * 0.42, y + 2.2 + (3 - absi(i - 3)) * 0.35, -0.6), 0.02, 0.02]], 5)
	g.set_mat(45, cr)
	g.box(Vector3(0, y + 0.94, 0.05), Vector3(1.0, 0.12, 0.8))
static func court(n: Interior) -> void:
	var g := n.g
	var city := n.itype == "hall"
	var h := mix(n.key + "court")
	var plan: int = [2, 3, 5, 0, 4, 1, 0, 5, 1, 2][n.region] if city else h % 6
	var w: Array = WALLS[[0, 6, 3, 1, 4, 2, 0, 3, 8, 5][n.region] if city else h / 7 % WALLS.size()]
	n.theme = n.theme.duplicate()
	n.theme.w = w[0]
	n.theme.t = w[1]
	n.theme.f = [9, 17, 23, 16, 9][h / 61 % 5]
	n.theme.c = [17, 26, 16][h / 301 % 3]
	n.theme.l = LIGHT[h / 911 % LIGHT.size()]
	var cr: Color = Sites.CREST[n.region] if city else Sites.CREST[n.region].lerp(Color.from_hsv((h % 100) / 100.0, 0.6, 0.6), 0.6)
	var sx := 7 if city else 5
	var sy := (11 if city else 8) + h / 5 % 3
	var H := (8.5 if city else 6.0) + h / 13 % 3
	var q := Rect2i(19, 14, sx, sy)
	n.rooms.append(q)
	n._carve(q, H)
	var side: Array = []  # doors to the rooms beside the hall: [cell, room]
	match plan:
		1:  # a cross
			var y := q.position.y + 3
			n._carve(Rect2i(q.position.x - 3, y, 3, 3), H - 1.5)
			n._carve(Rect2i(q.end.x, y, 3, 3), H - 1.5)
		2:  # the corners cut away, almost round
			for c: Vector2i in [Vector2i(q.position.x, q.position.y), Vector2i(q.end.x - 1, q.position.y), Vector2i(q.position.x, q.end.y - 1), Vector2i(q.end.x - 1, q.end.y - 1)]: n.cells.erase(c)
		3:  # low aisles along both sides
			n._carve(Rect2i(q.position.x - 1, q.position.y + 1, 1, sy - 2), 3.4)
			n._carve(Rect2i(q.end.x, q.position.y + 1, 1, sy - 2), 3.4)
		4:  # narrow at the door, wider and higher towards the seat
			for y in range(q.end.y - 4, q.end.y):
				n.cells.erase(Vector2i(q.position.x, y))
				n.cells.erase(Vector2i(q.end.x - 1, y))
			n._carve(Rect2i(q.position.x - 1, q.position.y, sx + 2, 4), H + 2)
		5:  # a gate room first
			for x in range(q.position.x, q.end.x):
				if absi(x - (q.position.x + sx / 2)) > 0: n.cells.erase(Vector2i(x, q.end.y - 4))
	var m := n.rc(q)
	var W := sx * 2.0
	var D := sy * 2.0
	n.entry = m + Vector3(0, 0.1, D - 1.8)
	g.xf = Transform3D.IDENTITY
	Kit.at(g, m + Vector3(0, 0, D - 0.04), PI)
	Kit.door(g, 2.2, 3.0, n.theme.w if n.theme.w != 20 else 55, n.theme.t)
	g.xf = Transform3D.IDENTITY
	n.lights.append([m + Vector3(0, 2.6, D - 1.0), n.theme.l, 8.0, 1.2])
	n.spots.append({"pos": m + Vector3(0, 1.3, D), "label": "Leave", "kind": "exit"})
	n.lights.append([m + Vector3(0, 1.4, D - 1.6), Color(0.8, 0.85, 1), 5.0, 0.6])
	for i in 3: n.lights.append([m + Vector3(0, H - 2.2, -D * 0.66 + i * D * 0.66), n.theme.l.lerp(Color.WHITE, 0.5), 17.0, 1.9])
	# rooms behind the walls
	var kinds := ROOMS.duplicate()
	for i in 4 if city else 3:
		var left := i % 2 == 0
		var reach: int = 3 if plan == 1 else 1 if plan in [3, 4] else 0
		var y := q.position.y + (1 if i < 2 else sy - 6) + (4 if plan == 1 and i < 2 else 0)
		if plan == 4 and i >= 2: y = q.position.y + 4
		var a := Rect2i(q.position.x - 6 - reach, y, 4, 3) if left else Rect2i(q.end.x + 2 + reach, y, 4, 3)
		var cx := a.end.x if left else a.position.x - 1
		var free := true
		for yy in range(a.position.y - 1, a.end.y + 1):
			for xx in range(a.position.x - 1, a.end.x + 1):
				if n.cells.has(Vector2i(xx, yy)) and not Vector2i(xx, yy) == Vector2i(cx, a.position.y + 1): free = false
		if not free: continue
		n._carve(a, 3.8)
		n.rooms.append(a)
		var c := Vector2i(cx, a.position.y + 1)
		for step in 6:
			if n.cells.has(c) and step > 0: break
			n.cells[c] = maxf(3.0, n.cells.get(c, 0.0))
			c.x += 1 if left else -1
		var k: String = kinds.pop_at((h / (17 + i * 31)) % kinds.size())
		furnish(n, k, a)
		n.lights.append([n.rc(a) + Vector3(0, 2.8, 0), n.theme.l.lerp(Color.WHITE, 0.4), 10.0, 1.5])
		if k in ["study", "library", "kitchen", "workshop"] and city: n.folk.append({"role": {"study": "mage", "library": "mage", "kitchen": "innkeeper", "workshop": "smith_in"}[k], "at": n.rc(a) + Vector3(1.2, 0, 2.6)})
		if k in ["store", "trophies", "prison"]: n.chests.append([n.rc(a) + Vector3(2.0 if left else -2.0, 0, -4.8), 0.0])
	# the hall itself
	var way := h / 77 % 3
	if plan != 5 or way != 2:
		for x: float in [-W * 0.62, W * 0.62]:
			for i in (4 if city else 3):
				var p := m + Vector3(x, 0, -D * 0.62 + i * D * (0.42 if city else 0.55))
				if not n.cells.has(n.cell(p)): continue
				at(n, p)
				if way == 0: Kit.pillar(g, H, 0.55, 16 if n.theme.w in [17, 20, 26] else n.theme.w)
				elif way == 1:
					g.set_mat(26, Color(1.1, 1, 0.9))
					g.box(Vector3(0, H / 2, 0), Vector3(0.6, H, 0.6))
					g.box(Vector3(-signf(x) * 0.9, H - 1.1, 0), Vector3(2.4, 0.35, 0.35), Basis(Vector3.BACK, signf(x) * -0.7), true)
				else:
					g.set_mat(n.theme.w, n.theme.t)
					g.cyl(Vector3.ZERO, 0.9, 0.6, 1.0, 8)
					Kit.fire(g, Vector3(0, 1.0, 0), 1.0)
	at(n, m)
	Kit.rug(g, 2.4 + h % 2, D * 1.7, cr.darkened(0.15))
	g.xf = Transform3D.IDENTITY
	g.set_mat(26, Color(0.8, 0.7, 0.62))
	for i in sy / 2: g.box(m + Vector3(0, H - 0.2, -D + 3 + i * 8.0), Vector3(W * 2, 0.4, 0.4), Basis.IDENTITY, true)
	var tz := -D + 3.0
	seat(n, m + Vector3(0, 0, tz), [2, 2, 4, 0, 3, 1, 0, 4, 1, 2][n.region] if city else h / 23 % 5, cr)
	n.folk.append({"role": "ruler" if city else "lord", "at": m + Vector3(0, 0, tz + 3.0)})
	for x: float in [-3.4, 3.4]:
		n.folk.append({"role": "guard", "at": m + Vector3(x, 0, tz + 2.4)})
		at(n, m + Vector3(x, H - 1.6, -D + 0.1))
		Kit.banner(g, cr, 3.8)
	for i in (4 if city else 2): n.folk.append({"role": "citizen", "at": m + Vector3([-3.2, 3.4, -2.8, 3.0][i], 0, D * [0.1, 0.0, 0.42, 0.38][i])})
	match h / 41 % 4:  # what the people of the house do in it
		0:
			for x: float in [-1.0, 1.0]:
				at(n, m + Vector3(x * W * 0.42, 0, D * 0.12), PI / 2)
				Kit.table(g, D * 0.7)
		1:
			at(n, m + Vector3(0, 0, D * 0.18))
			Kit.campfire(g, 1.4)
			n.lights.append([m + Vector3(0, 1.8, D * 0.18), Color(1, 0.6, 0.3), 14.0, 2.2])
		2:
			for x: float in [-1.0, 1.0]:
				at(n, m + Vector3(x * W * 0.42, 0, D * 0.2))
				Kit.statue(g, n.theme.w, 1.1)
		3:
			for i in 4:
				at(n, m + Vector3((-1 if i % 2 else 1) * W * 0.4, 0, D * (0.02 + 0.2 * (i / 2))))
				Kit.bench(g, 2.6)
	for x: float in [-1.0, 1.0]:  # things along the walls
		for y in range(q.position.y + 1, q.end.y - 1):
			var c := Vector2i(q.position.x if x < 0 else q.end.x - 1, y)
			if not n.cells.has(c) or n.cells.has(c + Vector2i(int(x), 0)): continue
			var p := n.ctr(c) + Vector3(x * 1.55, 0, 0)
			at(n, p, -x * PI / 2)
			match (h / 3 + y * 5 + int(x) * 2 + h % 7 * y) % 8:
				0: Kit.shelf(g)
				1:
					at(n, p + Vector3(x * 0.4, H * 0.62, 0), -x * PI / 2)
					Kit.banner(g, cr, 2.8)
				2: Kit.bench(g, 2.0)
				3:
					Kit.barrel(g)
					at(n, p + Vector3(0, 0, 1.1))
					Kit.crate(g)
				4: Kit.statue(g, 23 if n.theme.w != 23 else 16, 0.75)
				5: Kit.table(g, 1.8)
				6:
					Kit.hearth(g)
					if n.lights.size() < 16: n.lights.append([p + Vector3(-x * 1.4, 1.0, 0), Color(1, 0.6, 0.3), 8.0, 1.6])
	g.xf = Transform3D.IDENTITY
	for x: float in [-1.0, 1.0]:
		for i in 3:
			var c := Vector2i(q.position.x if x < 0 else q.end.x - 1, q.position.y + 2 + i * 3)
			if n.cells.has(c): n._torch(c, 3.0)
