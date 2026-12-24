class_name Wayside
# What stands between the towns: farms, folds, clearings, camps, pedlars and watch posts, with their people.  And those who are simply on their way.
const SAY := {
	"farm": ["Good soil, this. Under the stones.", "The hens lay when they like. I have stopped asking.", "Mind the furrows, friend.", "Rain by evening. My knee says so.", "We sell what we do not eat. We eat most of it."],
	"flock": ["Forty sheep, and one of them hates me.", "Keep your voice low. They panic in rows.", "Wolves come down when the wind turns.", "I count them every night. I am asleep by nine."],
	"wood": ["Mind your head. That one is leaning.", "A good axe is worth two good brothers.", "This will be somebody's roof by winter.", "The old trees groan before they fall. So do I."],
	"camp": ["Sit, warm your hands.", "The road is shorter with company.", "We leave at first light. Or second.", "There is stew. Do not ask what is in it.", "Far to go yet, but not today."],
	"pedlar": ["Rare goods, honest dirt!", "Needles, rope, a slightly used helmet!", "I walked all the way here so that you need not.", "Look, touch, buy. In that order."],
	"watch": ["All quiet. That is what worries me.", "Keep to the road after dark.", "We saw smoke in the hills last night.", "Move along, and safe travels."],
	"walk": ["Good roads to you.", "How far is it to the next town?", "My boots were new when I set out.", "Safe journey, friend.", "Have you seen a grey mule?", "The air is better out here."]}
static func build(s: Site) -> void:
	var p := s.place
	var r := s.r
	s.use(p.pos)
	var c := s.ground(p.pos)
	var base := Transform3D(Basis(Vector3.UP, p.a), c)
	s.base = Transform3D.IDENTITY
	var g := s.g
	var P := func(x: float, z: float) -> Vector3: return s.ground(base * Vector3(x, 0, z))
	var put := func(q: Geo, x: float, z: float, a := 0.0) -> void: Kit.at(q, P.call(x, z), p.a + a)
	var one := func(role: String, x: float, z: float, act := "", look := Vector3.INF, o := {}) -> void:
		var at: Vector3 = P.call(x, z)
		var to: Vector3 = c if look == Vector3.INF else P.call(look.x, look.z)
		var e := {"role": role, "i": s.folk.size(), "at": at, "act": act, "yaw": atan2(-(to.x - at.x), -(to.z - at.z)), "way": p.sub}
		e.merge(o, true)
		s.folk.append(e)
	var fire := func(x: float, z: float) -> void:
		put.call(g, x, z)
		Kit.campfire(g, 1.0)
		s.lights.append([P.call(x, z) + Vector3(0, 1.4, 0), Color(1, 0.58, 0.25), 12.0, false])
		s.smoke.append(P.call(x, z) + Vector3(0, 1.2, 0))
	var seat := func(x: float, z: float, a: float) -> void:  # a log to sit on
		put.call(g, x, z, a)
		g.set_mat(26, Color(0.85, 0.75, 0.65), 0, 1.2)
		g.tube([[Vector3(-0.8, 0.2, 0), 0.22, 0.22], [Vector3(0.8, 0.22, 0), 0.2, 0.2]], 8)
	var cloth := Color.from_hsv(r.randf(), 0.35, 0.62)
	match p.sub:
		"farm":
			var sty := Towns.style(p, r)
			sty.merge({"porch": true, "jut": 0.0, "horn": false}, true)
			var kd: String = "home"
			Sites.house(s, P.call(-6.5, -6.0), p.a + 0.15, 7.5, 6.5, 1, sty, kd, p.name)
			s.use(p.pos)
			g = s.g
			put.call(g, 9.0, -9.0, -0.4)  # an open barn
			g.set_mat(26, Color(0.9, 0.82, 0.75))
			for x: float in [-2.8, 0.0, 2.8]:
				for z: float in [-2.0, 2.0]: g.box(Vector3(x, 1.4, z), Vector3(0.24, 3.0, 0.24))
			g.set_mat(17, Color(0.8, 0.7, 0.6), 0, 1.6)
			g.box(Vector3(0, 1.1, -2.1), Vector3(5.8, 2.2, 0.12))
			g.set_mat(18, Color(0.95, 0.88, 0.75))
			g.gable(Vector3(0, 2.85, 0), 6.4, 4.8, 1.7, 0.4, 17, Color(0.7, 0.6, 0.52))
			for i in 3:
				put.call(s.d, 7.4 + i * 1.5, -9.4 + (i % 2) * 0.9, i * 0.7)
				Burg.hay(s.d)
			for f in 2:  # tilled ground in rows, with something green coming up
				var fx := 4.0 + f * 8.0
				for i in 6:
					put.call(s.d, fx - 3.2 + i * 1.25, 6.5)
					s.d.set_mat(14, Color(0.7, 0.62, 0.55), 0, 2.0)
					s.d.tube([[Vector3(0, -0.02, -4.6), 0.34, 0.2], [Vector3(0, 0.02, 0), 0.42, 0.24], [Vector3(0, -0.02, 4.6), 0.34, 0.2]], 7)
					for j in 7:
						s.d.set_mat(0, [Color(0.9, 1.35, 0.6), Color(1.4, 1.2, 0.5)][f] * r.randf_range(0.85, 1.1))
						s.d.blob(Vector3(r.randf_range(-0.08, 0.08), 0.32, j * 1.35 - 4.1), Vector3(0.2, 0.26 + f * 0.16, 0.2), i * 9 + j, 0.32, 5, 4)
			g.xf = Transform3D.IDENTITY
			for e: Array in [[-0.6, 1.0, 16.6, 1.0], [16.6, 1.0, 16.6, 12.2], [16.6, 12.2, 5.6, 12.2], [3.0, 12.2, -0.6, 12.2], [-0.6, 12.2, -0.6, 1.0]]: Kit.fence(g, P.call(e[0], e[1]), P.call(e[2], e[3]))
			put.call(g, -10.5, 3.0)
			Kit.well(g)
			put.call(s.d, 2.0, -7.0, 0.6)
			Kit.barrel(s.d)
			put.call(g, 7.9, 6.5)  # a scarecrow in the middle of it
			g.set_mat(26)
			g.box(Vector3(0, 1.0, 0), Vector3(0.12, 2.3, 0.12))
			g.box(Vector3(0, 1.5, 0), Vector3(1.5, 0.1, 0.1))
			g.set_mat(33, cloth, 0, 1.0)
			g.tube([[Vector3(0, 0.75, 0), 0.34, 0.24], [Vector3(0, 1.62, 0), 0.24, 0.16]], 8)
			g.set_mat(29, Color.WHITE, 0, 0.8)
			g.ball(Vector3(0, 1.98, 0), Vector3(0.2, 0.24, 0.2), 8, 5)
			g.tube([[Vector3(0, 2.1, 0), 0.42, 0.42], [Vector3(0, 2.16, 0), 0.2, 0.2], [Vector3(0, 2.5, 0), 0.05, 0.05]], 8)
			one.call("farmer", 6.0, 3.4, "work", Vector3(6, 0, 9))
			one.call("farmer", 12.4, 8.8, "work", Vector3(12, 0, 4))
			one.call("citizen", -4.0, 2.0)
			for i in 6: s.beasts.append(["hen", P.call(-3.0 + r.randf_range(-3, 3), 4.0 + r.randf_range(-3, 3))])
			s.beasts.append(["cow", P.call(12.0, -3.5)])
		"flock":
			put.call(g, -10.0, -8.0, 0.5)
			Kit.tent(g, Color(0.7, 0.62, 0.48))
			fire.call(-7.0, -3.5)
			g.xf = Transform3D.IDENTITY
			var L: Array = []
			for i in 11: L.append(P.call(5.0 + cos(i * TAU / 11) * 9.0, 2.0 + sin(i * TAU / 11) * 9.0))
			for i in 10: Kit.fence(g, L[i], L[i + 1 if i < 10 else 0])
			for i in 9: s.beasts.append(["sheep", P.call(5.0 + r.randf_range(-6, 6), 2.0 + r.randf_range(-6, 6))])
			for i in 3: s.beasts.append(["sheep", P.call(-4.0 + r.randf_range(-4, 4), 10.0 + r.randf_range(-3, 3))])
			put.call(s.d, 5.0, -4.5)
			Burg.hay(s.d)
			one.call("shepherd", -4.8, 5.0, "", Vector3(5, 0, 2))
			seat.call(-7.0, -1.6, 0.0)
			one.call("shepherd", -7.0, -1.55, "sit", Vector3(-7, 0, -3.5))
		"wood":
			for i in 9:  # stumps
				var a := i * 2.4
				put.call(g, cos(a) * (6 + i * 0.9), sin(a) * (6 + i * 0.9))
				g.set_mat(26, Color(0.9, 0.8, 0.7), 0, 1.0)
				g.tube([[Vector3(0, -0.2, 0), 0.5, 0.5], [Vector3(0, 0.12, 0), 0.36, 0.36], [Vector3(0, 0.5, 0), 0.32, 0.32]], 9, false)
				g.set_mat(54, Color(1.5, 1.35, 1.1), 0, 0.8)
				g.tube([[Vector3(0, 0.42, 0), 0.31, 0.31], [Vector3(0, 0.51, 0), 0.3, 0.3]], 9)
			for q: Array in [[7.0, -3.0, 0.3], [-7.5, 4.0, 1.4]]:  # logs, stacked
				put.call(g, q[0], q[1], q[2])
				var k := 0
				for row in 3:
					for i in 4 - row:
						g.set_mat(26, Color(0.9, 0.8, 0.7) * r.randf_range(0.85, 1.1), 0, 1.2)
						var y := 0.24 + row * 0.42
						var x := (i - (3 - row) / 2.0) * 0.5
						g.tube([[Vector3(x, y, -1.9), 0.24, 0.24], [Vector3(x, y, 1.9), 0.23, 0.23]], 8)
						k += 1
			put.call(g, 1.8, 2.6, 0.5)  # a chopping block with a split log, and a saw horse
			g.set_mat(26, Color(0.8, 0.7, 0.6), 0, 1.0)
			g.cyl(Vector3.ZERO, 0.42, 0.38, 0.55, 9)
			put.call(g, -3.0, 3.8, 0.9)
			for z: float in [-0.7, 0.7]:
				for t: float in [-0.5, 0.5]: g.box(Vector3(0, 0.5, z), Vector3(0.1, 1.3, 0.1), Basis(Vector3.BACK, t))
			g.tube([[Vector3(0, 0.95, -1.4), 0.17, 0.17], [Vector3(0, 0.95, 1.4), 0.16, 0.16]], 8)
			put.call(g, -6.0, -6.5, 0.7)
			Kit.tent(g, cloth)
			fire.call(-2.0, -3.0)
			one.call("woodcutter", 1.6, 1.2, "work", Vector3(1.8, 0, 2.6))
			one.call("woodcutter", -3.9, 3.0, "work", Vector3(-3.0, 0, 3.8))
			one.call("woodcutter", 5.0, -5.6)
		"camp":
			fire.call(0, 0)
			var n := r.randi_range(2, 3)
			for i in n:
				var a := i * TAU / n + 0.6
				put.call(g, cos(a) * 7.6, sin(a) * 7.6, -a - PI / 2)
				Kit.tent(g, Color.from_hsv(r.randf(), 0.35, 0.62))
			var m := r.randi_range(3, 5)
			for i in m:
				var a := i * TAU / m + 0.2
				if i < 3:
					seat.call(cos(a) * 2.5, sin(a) * 2.5, -a - PI / 2)
					one.call("traveller" if i > 0 else "adventurer", cos(a) * 2.45, sin(a) * 2.45, "sit")
				else: one.call("traveller", cos(a) * 3.4, sin(a) * 3.4, "talk")
			for i in 4:
				put.call(s.d, r.randf_range(-6, 6), r.randf_range(4, 7) * (1 if i % 2 == 0 else -1), i)
				if i % 2 == 0: Kit.crate(s.d, 0.7)
				else: Kit.barrel(s.d)
			if r.randf() < 0.6: s.beasts.append(["mule", P.call(5.5, 8.0)])
		"pedlar":
			put.call(g, 0, 0)
			_cart(g, cloth)
			put.call(g, 4.2, 1.6, -0.3)
			Kit.stall(g, cloth)
			s.beasts.append(["mule", P.call(-4.6, 2.5)])
			put.call(s.d, 2.4, -1.8, 0.4)
			Kit.crate(s.d, 0.9)
			put.call(s.d, -1.8, 3.2, 0.2)
			Kit.rug(s.d, 2.2, 1.5, cloth.lightened(0.2))
			_lamp(s, P.call(2.4, 3.8))
			one.call("trader", 4.0, 0.2, "talk", Vector3(4.6, 0, 5))
			one.call("traveller", 5.0, 4.6, "talk", Vector3(4, 0, 0))
			if r.randf() < 0.5: one.call("traveller", 3.2, 4.9, "talk", Vector3(4, 0, 0))
		"watch":
			put.call(g, 0, -4.0)  # a platform on legs, with a roof and a real ladder stair
			g.set_mat(26, Color(0.88, 0.8, 0.72))
			for x: float in [-1.6, 1.6]:
				for z: float in [-1.6, 1.6]: g.box(Vector3(x, 3.4, z), Vector3(0.3, 7.4, 0.3))
			for y: float in [1.6, 3.4]:
				for a in 4:
					var b := Basis(Vector3.UP, a * PI / 2)
					g.box(b * Vector3(0, y, 1.6), Vector3(3.8, 0.16, 0.16), b * Basis(Vector3.BACK, 0.42 if a % 2 == 0 else -0.42), true)
			g.set_mat(17, Color(0.8, 0.7, 0.62), 0, 1.6)
			g.box(Vector3(0, 4.6, 0), Vector3(4.2, 0.24, 4.2), Basis.IDENTITY, true)
			for a in 4:
				var b := Basis(Vector3.UP, a * PI / 2)
				if a != 0: g.box(b * Vector3(0, 5.2, 2.0), Vector3(4.1, 0.9, 0.12), b)
			g.set_mat(18, Color(0.85, 0.8, 0.7))
			g.tube([[Vector3(0, 6.9, 0), 3.3, 3.3], [Vector3(0, 8.8, 0), 0.05, 0.05]], 4, true, 0.5)
			g.set_mat(17, Color(0.85, 0.75, 0.65), 0, 1.4)  # boards that anybody can walk up
			var ang := atan2(4.6, 7.4)
			g.box(Vector3(0, 2.3, 5.75), Vector3(1.5, 0.16, 8.8), Basis(Vector3.RIGHT, ang), true)
			g.solid = false
			for i in 17: g.box(Vector3(0, 4.6 - (i + 0.5) * 0.27, 2.1 + (i + 0.5) * 0.435), Vector3(1.6, 0.1, 0.36), Basis.IDENTITY, true)
			g.set_mat(26)
			for x: float in [-0.8, 0.8]:
				g.box(Vector3(x, 3.35, 5.75), Vector3(0.1, 0.1, 8.8), Basis(Vector3.RIGHT, ang))
				for i in 6: g.box(Vector3(x, 4.95 - i * 0.92, 2.3 + i * 1.48), Vector3(0.1, 1.1, 0.1))
			g.solid = true
			put.call(g, 3.0, -1.6)
			g.set_mat(26)
			g.box(Vector3(0, 2.0, 0), Vector3(0.14, 4.2, 0.14))
			g.xf = g.xf * Transform3D(Basis.IDENTITY, Vector3(0, 4.0, 0.1))
			Kit.banner(g, Sites.CREST[p.region], 2.2)
			fire.call(5.0, 4.0)
			put.call(g, -5.0, 3.0, 0.9)
			Kit.tent(g, Sites.CREST[p.region].lightened(0.3))
			one.call("guard", 3.6, 1.0, "", Vector3(3.6, 0, 20))
			one.call("guard", -2.6, 5.0, "", Vector3(-10, 0, 20))
			one.call("guard", 5.0, 5.8, "talk", Vector3(5, 0, 4))
	g.xf = Transform3D.IDENTITY
	s.d.xf = Transform3D.IDENTITY
	if s.homes.is_empty(): s.homes.append({"kind": "home", "out": {"wood": P.call(-4.0, -4.2), "flock": P.call(-8.5, -5.4), "pedlar": P.call(-2.6, -3.0), "watch": P.call(-2.6, 5.0)}.get(p.sub, P.call(cos(0.6) * 4.8, sin(0.6) * 4.8)), "key": "w%d" % p.id, "name": p.name})
	for i in 14:  # stones, tufts and clods all round, so that nothing ends in a line
		var a := r.randf() * TAU
		var q: Vector3 = P.call(cos(a) * r.randf_range(9, 17), sin(a) * r.randf_range(9, 17))
		Kit.at(s.d, q, a)
		var z := r.randf_range(0.14, 0.45)
		s.d.set_mat(3, Color(0.95, 0.92, 0.88) * r.randf_range(0.8, 1.1), 0, 1.2)
		s.d.blob(Vector3(0, z * 0.2, 0), Vector3(z * 1.3, z * 0.8, z), i + p.id, 0.22, 7, 5)
	s.d.xf = Transform3D.IDENTITY
static func _lamp(s: Site, q: Vector3) -> void:
	Kit.at(s.g, q, 0)
	s.g.set_mat(26)
	s.g.box(Vector3(0, 1.2, 0), Vector3(0.12, 2.6, 0.12))
	s.g.box(Vector3(0.25, 2.4, 0), Vector3(0.6, 0.1, 0.1))
	s.g.set_mat(42, Color(1, 0.85, 0.6), -2.8, 0.4)
	s.g.box(Vector3(0.48, 2.15, 0), Vector3(0.22, 0.32, 0.22), Basis.IDENTITY, true)
	s.lights.append([q + Vector3(0.48, 2.1, 0), Color(1, 0.7, 0.38), 11.0, true])
static func _cart(g: Geo, t: Color) -> void:  # a covered cart, standing on its shafts
	g.set_mat(17, Color(0.7, 0.5, 0.4), 0, 1.4)
	g.box(Vector3(0, 0.95, 0), Vector3(1.7, 0.14, 3.2), Basis.IDENTITY, true)
	for x: float in [-0.84, 0.84]: g.box(Vector3(x, 1.25, 0), Vector3(0.1, 0.5, 3.2), Basis.IDENTITY, true)
	for z: float in [-1.0, 1.0]:
		for x: float in [-1.0, 1.0]: Buggy.wheel(g, Vector3(x, 0.55, z), 0.55, Basis(Vector3.UP, PI / 2))
	g.set_mat(26)
	for x: float in [-0.5, 0.5]: g.box(Vector3(x, 0.6, 2.7), Vector3(0.1, 0.1, 2.4), Basis(Vector3.RIGHT, 0.3), true)
	g.set_mat(33, t.lightened(0.35), 0, 1.6)
	for i in 7:
		var a := PI * i / 7
		var b := PI * (i + 1) / 7
		var u := Vector3(cos(a) * 0.95, 1.45 + sin(a) * 1.0, 1.6)
		var v := Vector3(cos(b) * 0.95, 1.45 + sin(b) * 1.0, 1.6)
		g.quad(u, Vector3(0, 0, -3.2), v - u)
		g.quad(v * Vector3(0.97, 0.985, 1), Vector3(0, 0, -3.2), (u - v) * 0.97)
# ---------- those who are on their way ----------
static func walkers() -> void:
	var c := G.player.global_position
	var n := 0
	for m: Variant in G.game.wilds:
		if is_instance_valid(m) and m.npc.has("go"): n += 1
	if n >= 5 or G.game.in_city: return
	var a := G.player.yaw + PI + G.rng.randf_range(-1.9, 1.9)
	var q := c + Vector3(-sin(a), 0, -cos(a)) * G.rng.randf_range(60, 95)
	q.y = G.world.height(q.x, q.z)
	if not open_land(q): return
	var near := Quests.near(["town", "city", "castle"], q, 0, 0)
	if near.is_empty(): return
	var h := G.rng.randf() * TAU
	if G.rng.randf() < 0.6: h = atan2(near.pos.x - q.x, near.pos.z - q.z) + (PI if G.rng.randf() < 0.5 else 0.0)
	var night := G.is_night()
	var kind: String = "guard" if night or G.rng.randf() < 0.25 else "adventurer" if G.rng.randf() < 0.2 else "traveller"
	var k := G.rng.randi_range(2, 3) if kind == "guard" else G.rng.randi_range(1, 3)
	var sd := G.rng.randi() % 100000 + 5000000
	for i in k:
		var at := q + Vector3(cos(h), 0, -sin(h)) * (i % 2 * 1.5) - Vector3(sin(h), 0, cos(h)) * (i / 2 * 1.8 + i * 0.4)
		at.y = G.world.height(at.x, at.z)
		var m: Mob = G.game.person(kind, sd + i, near, at, {"go": h, "way": "walk", "door": near.pos, "pts": [at]})
		m.rotation.y = h + PI
		G.game.add_child(m)
		G.game.wilds.append(m)
static func close(q: Vector3) -> bool:
	for id: int in G.world.sites:
		var pl: Dictionary = G.world.places[id]
		if pl.type == "rest" and Vector2(pl.pos.x - q.x, pl.pos.z - q.z).length() < 75: return true
	return false
static func open_land(q: Vector3) -> bool:  # dry, not too steep, nothing built there
	if q.y < 0.7 or G.world.water_y(q) > q.y - 0.1: return false
	if absf(G.world.height(q.x + 4, q.z) - G.world.height(q.x - 4, q.z)) + absf(G.world.height(q.x, q.z + 4) - G.world.height(q.x, q.z - 4)) > 5.5: return false
	for id: int in G.world.sites:
		var pl: Dictionary = G.world.places[id]
		if Vector2(pl.pos.x - q.x, pl.pos.z - q.z).length() < pl.rad + 6: return false
	return true
static func step(m: Mob, dt: float) -> Vector3:  # walk on; turn aside from water, cliffs and walls
	var f := Vector3(sin(m.npc.go), 0, cos(m.npc.go))
	m.wait -= dt
	if m.wait <= 0:
		m.wait = 0.8
		var ok := false
		for t: float in [0.0, 0.35, -0.35, 0.8, -0.8, 1.4, -1.4, 2.2, -2.2, PI]:
			var d := f.rotated(Vector3.UP, t)
			if open_land(m.global_position + d * 7) and open_land(m.global_position + d * 14):
				m.npc.go = atan2(d.x, d.z)
				f = d
				ok = true
				break
		if not ok: m.npc.go = float(m.npc.go) + 0.5
	return f
