class_name Sites
# Builds every surface location from its record in world.json. Runs on worker threads; Site.place_nodes finishes on the main thread.
const STY := {0: [16, 17, Color(0.95, 0.97, 1), Color(0.62, 0.55, 0.52)], 1: [17, 18, Color(0.85, 0.9, 0.7), Color(0.72, 0.9, 0.55)], 2: [17, 18, Color(0.62, 0.62, 0.52), Color(0.6, 0.62, 0.5)], 3: [20, 19, Color.WHITE, Color.WHITE], 4: [25, 17, Color(1.3, 1.2, 1.25), Color(0.4, 0.32, 0.32)], 5: [17, 18, Color(1.1, 1.08, 1.0), Color(1, 0.98, 0.9)], 6: [24, 17, Color.WHITE, Color(0.6, 0.65, 0.7)], 7: [24, 18, Color(0.85, 0.8, 0.75), Color(0.6, 0.52, 0.45)], 8: [23, 19, Color(1, 0.98, 0.92), Color(0.55, 0.72, 1.15)], 9: [16, 33, Color(0.9, 0.86, 0.82), Color(0.62, 0.42, 0.28)]}
const CREST := [Color(0.35, 0.5, 0.75), Color(0.3, 0.55, 0.3), Color(0.45, 0.42, 0.2), Color(0.65, 0.14, 0.14), Color(0.8, 0.3, 0.1), Color(0.1, 0.45, 0.55), Color(0.4, 0.3, 0.65), Color(0.35, 0.33, 0.3), Color(0.8, 0.62, 0.15), Color(0.5, 0.35, 0.55)]
static func build(p: Dictionary, w: World) -> Site:
	var s := Site.new()
	s.place = p
	s.pos = p.pos
	var r := RandomNumberGenerator.new()
	r.seed = 9000 + p.id * 77
	s.r = r
	s.gy = func(q: Vector3) -> float:
		return w.height(q.x, q.z)
	match p.type:
		"city":
			if p.sub == "under":
				entrance(s, "hollow")
			else:
				town(s, true)
		"town":
			town(s, false)
		"ruin":
			burnt(s)
		"castle":
			castle(s)
		"dungeon":
			entrance(s, p.sub)
		"camp":
			camp(s)
		"giantcamp":
			giants(s)
		"nest":
			nest(s)
		"arena":
			arena(s)
		"shrine":
			Kit.at(s.g, s.ground(p.pos), r.randf() * TAU)
			Kit.statue(s.g, 23, 1.2)
			s.g.xf = Transform3D.IDENTITY
			s.spots.append({"pos": s.ground(p.pos) + Vector3(0, 1, 0), "label": "Pray at " + p.name, "kind": "shrine", "id": p.id})
	s.g.xf = Transform3D.IDENTITY
	if p.type in ["city", "town", "castle", "dungeon", "arena", "shrine", "ruin"]:
		var o: float = p.rad * 0.22 if p.type in ["city", "town"] and p.sub != "under" else p.rad + 5.0
		var q := s.ground(p.pos + Vector3(o * 0.6 - 3.5, 0, o + 2.5))
		Kit.at(s.g, q, 0)
		Kit.memfire(s.g)
		s.g.xf = Transform3D.IDENTITY
		s.lights.append([q + Vector3(0, 1.5, 0), Color(1, 0.66, 0.34), 12.0, false])
		s.spots.append({"pos": q + Vector3(0, 0.9, 0), "label": "Rest at the memory fire", "kind": "fire", "name": p.name})
	return s
static func house(s: Site, c: Vector3, yaw: float, w: float, d: float, st: int, sty: Array, kind: String, nm: String) -> void:
	var g := s.g
	var y := s.gy.call(c) as float
	for q: Vector2 in [Vector2(w, d), Vector2(-w, d), Vector2(w, -d), Vector2(-w, -d)]:
		y = maxf(y, s.gy.call(c + Vector3(q.x, 0, q.y).rotated(Vector3.UP, yaw) * 0.5))
	Kit.at(g, Vector3(c.x, y, c.z), yaw)
	var h := 3.1 * st + 0.3
	var sl: int = sty[0]
	var wt: Color = sty[2] * s.r.randf_range(0.9, 1.05)
	g.set_mat(16, Color(0.8, 0.78, 0.76))
	g.box(Vector3(0, -0.6, 0), Vector3(w + 0.3, 1.8, d + 0.3))
	g.set_mat(sl, wt, 0, 3.1 if sl == 20 else 2.0)
	g.box(Vector3(0, h / 2 + 0.2, 0), Vector3(w, h, d))
	g.set_mat(17, Color(0.42, 0.34, 0.3))
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			g.box(Vector3(x * w / 2, h / 2 + 0.2, z * d / 2), Vector3(0.28, h, 0.28))
	for k in st:
		g.box(Vector3(0, 3.1 * (k + 1) + 0.2, 0), Vector3(w + 0.16, 0.24, d + 0.16), Basis.IDENTITY, true)
	g.set_mat(sty[1], sty[3])
	g.gable(Vector3(0, h + 0.3, 0), w, d, w * (0.5 if sty[1] != 18 else 0.62), 0.6, sl, wt)
	g.set_mat(16, Color(0.75, 0.72, 0.7))
	g.box(Vector3(w * 0.28, h + w * 0.32, -d * 0.22), Vector3(0.8, w * 0.55, 0.8))
	s.smoke.append(g.xf * Vector3(w * 0.28, h + w * 0.62, -d * 0.22))
	var dz := d / 2 + 0.02
	g.set_mat(22, Color.WHITE)
	g.quad(Vector3(-0.6, 0.3, dz + 0.05), Vector3(1.2, 0, 0), Vector3(0, 2.2, 0), true)
	g.set_mat(17, Color(0.4, 0.32, 0.28))
	for x: float in [-0.7, 0.7]:
		g.box(Vector3(x, 1.4, dz + 0.04), Vector3(0.2, 2.4, 0.2))
	g.box(Vector3(0, 2.6, dz + 0.04), Vector3(1.6, 0.2, 0.22), Basis.IDENTITY, true)
	g.set_mat(16, Color(0.8, 0.8, 0.8))
	g.box(Vector3(0, 0.1, dz + 0.5), Vector3(1.8, 0.36, 1.0))
	for k in st:
		var wy := 1.3 + 3.1 * k
		for x: float in [-w * 0.32, w * 0.32]:
			window(g, Vector3(x, wy, dz), 0.0)
			window(g, Vector3(x, wy, -dz), PI)
		for sd: float in [-1.0, 1.0]:
			window(g, Vector3(sd * (w / 2 + 0.02), wy, 0), sd * PI / 2)
	g.set_mat(30, Color(0.3, 0.3, 0.3))
	g.box(Vector3(1.05, 2.25, dz + 0.2), Vector3(0.08, 0.08, 0.4))
	g.set_mat(42, Color(1, 0.85, 0.6), -2.6, 0.4)
	g.box(Vector3(1.05, 2.0, dz + 0.36), Vector3(0.18, 0.28, 0.18))
	s.lights.append([g.xf * Vector3(1.05, 2.0, dz + 0.7), Color(1, 0.68, 0.34), 9.0, true])
	if kind != "home":
		g.set_mat(17, Color(0.65, 0.5, 0.4))
		g.box(Vector3(-1.5, 2.9, dz + 0.7), Vector3(0.08, 0.08, 1.4))
		g.set_mat(45, {"tavern": Color(0.8, 0.5, 0.15), "smith": Color(0.4, 0.4, 0.45), "shop": Color(0.25, 0.5, 0.3), "chapel": Color(0.9, 0.9, 0.8), "alchemist": Color(0.5, 0.25, 0.6), "guild": Color(0.6, 0.15, 0.15), "hall": Color(0.8, 0.62, 0.15), "forsale": Color(0.3, 0.6, 0.8)}.get(kind, Color.WHITE), 0, 0.9)
		g.box(Vector3(-1.5, 2.4, dz + 0.9), Vector3(0.06, 0.8, 0.8), Basis.IDENTITY, true)
	var dp := g.xf * Vector3(0, 1.3, dz)
	var key := "p%d_%d" % [s.place.id, s.spots.size()]
	var outp := g.xf * Vector3(0, 0.4, dz + 1.5)
	s.spots.append({"pos": dp, "label": nm, "kind": "door", "itype": kind, "key": key, "name": nm, "lv": s.place.lv, "out": outp, "yaw": yaw, "region": s.place.region})
	s.homes.append({"kind": kind, "out": outp, "key": key, "name": nm})
	if kind == "smith":
		Kit.at(g, g.xf * Vector3(w / 2 + 2.0, 0.0, 0), yaw)
		Kit.forge(g)
		s.spots.append({"pos": g.xf * Vector3(0, 1, 0.6), "label": "Use forge", "kind": "station", "st": "forge"})
		s.lights.append([g.xf * Vector3(0, 1.6, 1.2), Color(1, 0.45, 0.15), 8.0, false])
		Kit.at(g, g.xf * Vector3(0.2, 0, 2.1), yaw)
		Kit.anvil(g)
		s.homes[-1].work = g.xf * Vector3(0, 0, 0.9)
	g.xf = Transform3D.IDENTITY
static func window(g: Geo, p: Vector3, a: float) -> void:
	var b := Basis(Vector3.UP, a)
	g.set_mat(21, Color.WHITE, -1.5)
	g.quad(p + b * Vector3(-0.45, 0, 0.03), b.x * 0.9, Vector3(0, 1.1, 0), true)
	g.set_mat(17, Color(0.42, 0.34, 0.3))
	g.box(p + b * Vector3(0, -0.06, 0.08), Vector3(1.15, 0.12, 0.22), b)
	for x: float in [-0.62, 0.62]:
		g.box(p + b * Vector3(x, 0.55, 0.05), Vector3(0.26, 1.1, 0.06), b)
static func town(s: Site, city: bool) -> void:
	var p := s.place
	var g := s.g
	var c: Vector3 = p.pos
	var sty: Array = STY[p.region]
	var gates: Array[float] = []
	var a0 := s.r.randf() * TAU
	for i in 3 if city else 2:
		gates.append(a0 + i * TAU / (3 if city else 2))
	var roles: Array = ["hall", "tavern", "smith", "shop", "chapel", "alchemist", "guild", "forsale", "shop", "tavern"] if city else ["tavern", "smith", "shop", "chapel", "forsale"]
	var nms := {"tavern": ["The Prancing Boar", "The Drowsy Drake", "The Cracked Flagon", "The Laughing Giant", "The Ember & Ale", "The Silver Stag", "The Weary Wanderer"], "smith": ["Ironsong Smithy", "Hammerfall Forge", "The Red Anvil", "Blackcoal Smithy"], "shop": ["General Goods", "The Pedlar's Rest", "Curios & Wares", "Threadbare Trading"], "chapel": ["Temple of the First Light", "Chapel of the Dawn"], "alchemist": ["The Bubbling Retort", "Moonpetal Apothecary"], "guild": ["Guildhall"], "hall": ["Great Hall"], "forsale": ["Vacant House"]}
	var ri := 0
	for ring: Array in ([[36.0, 9], [60.0, 16], [86.0, 23]] if city else [[25.0, 7], [43.0, 10]]):
		for i in ring[1]:
			var a: float = a0 + (i + 0.5) * TAU / ring[1]
			var skip := false
			for ga in gates:
				if absf(angle_difference(a, ga)) * ring[0] < 8.5:
					skip = true
			if skip or (ri >= roles.size() and s.r.randf() < (0.14 if city else 0.35)):
				continue
			var kind: String = roles[ri] if ri < roles.size() else "home"
			ri += 1
			var q = c + Vector3(cos(a), 0, sin(a)) * ring[0]
			var big := kind in ["hall", "chapel", "tavern", "guild"]
			house(s, q, -a - PI / 2, s.r.randf_range(9.5, 11) if big else s.r.randf_range(6.5, 8.5), s.r.randf_range(9, 11) if big else s.r.randf_range(6.5, 8), 2 if big or (city and s.r.randf() < 0.55) else 1, sty, kind, G.pick(nms[kind], s.r) if nms.has(kind) else "House of " + Names.surname(s.r))
	Kit.at(g, s.ground(c), a0)
	Kit.well(g)
	Kit.at(g, s.ground(c + Vector3(4.5, 0, 2)), 0.6)
	g.set_mat(17, Color(0.6, 0.5, 0.42))
	g.box(Vector3(0, 1.4, 0), Vector3(1.7, 1.2, 0.1))
	for x: float in [-0.8, 0.8]:
		g.box(Vector3(x, 1, 0), Vector3(0.12, 2.1, 0.12))
	g.set_mat(39)
	for i in 4:
		g.box(Vector3(-0.55 + i * 0.36, 1.4 + (i % 2) * 0.12, 0.07), Vector3(0.28, 0.4, 0.02))
	s.spots.append({"pos": g.xf * Vector3(0, 1.4, 0), "label": "Read notice board", "kind": "board", "id": p.id})
	Kit.at(g, s.ground(c + Vector3(-9, 0, -7)), 1.0)
	g.set_mat(17, Color(0.7, 0.55, 0.45))
	g.box(Vector3(0, 0.9, 0), Vector3(1.7, 0.7, 3))
	g.set_mat(26)
	for x: float in [-0.95, 0.95]:
		for z: float in [-1.0, 1.0]:
			g.tube([[Vector3(x - 0.06, 0.55, z), 0.55, 0.55], [Vector3(x + 0.06, 0.55, z), 0.55, 0.55]], 8)
	s.spots.append({"pos": g.xf * Vector3(0, 1.2, 0), "label": "Hire carriage", "kind": "carriage"})
	s.spots.append({"pos": s.ground(c + Vector3(-13, 0, -7)) + Vector3(0, 1, 0), "label": "Buy a horse", "kind": "horse"})
	for i in (7 if city else 3):
		var a := a0 + 0.5 + i * TAU / (7 if city else 3)
		var rr := 15.0 if city else 12.0
		Kit.at(g, s.ground(c + Vector3(cos(a), 0, sin(a)) * rr), -a - PI / 2)
		Kit.stall(g, G.pick([Color(0.75, 0.2, 0.15), Color(0.2, 0.4, 0.65), Color(0.25, 0.5, 0.25), Color(0.8, 0.6, 0.15)], s.r))
		s.stalls.append(g.xf * Vector3(0, 0, -1.0))
	for i in Feats.PLOTS:
		var a := a0 + 0.95 + i * TAU / Feats.PLOTS
		var rr := 25.0 if city else 17.6
		var q := Vector3.ZERO
		for t in 40:
			q = Vector3(cos(a), 0, sin(a)) * rr
			var ok := q.distance_to(Vector3(-9, 0, -7)) > 5.5 and q.distance_to(Vector3(-13, 0, -7)) > 5.0
			for ga in gates:
				ok = ok and absf(angle_difference(a, ga)) * rr > 6.5
			for o: Array in s.plots:
				ok = ok and (o[0] as Vector3).distance_to(s.ground(c + q)) > 8.0
			for o: Vector3 in s.stalls:
				ok = ok and Vector2(o.x - c.x - q.x, o.z - c.z - q.z).length() > 5.6
			if ok:
				break
			a += 0.12
		s.plots.append([s.ground(c + q), -a - PI / 2])
	for i in (26 if city else 10):
		var a := s.r.randf() * TAU
		var rr = s.r.randf_range(17, 23) if s.r.randf() < 0.5 else p.rad * s.r.randf_range(0.6, 0.9)
		var yw := s.r.randf() * TAU
		var at_ := s.ground(c + Vector3(cos(a), 0, sin(a)) * rr)
		if s.plots.any(func(o: Array) -> bool: return (o[0] as Vector3).distance_to(at_) < 4.2):
			continue
		if s.homes.any(func(h: Dictionary) -> bool: return Vector2(h.out.x - at_.x, h.out.z - at_.z).length() < 2.6):  # nothing in front of a door
			continue
		Kit.at(g, at_, yw)
		if i % 3 == 0:
			Kit.crate(g)
		else:
			Kit.barrel(g)
	for i in (12 if city else 5):
		var a := a0 + 0.26 + i * TAU / (12 if city else 5)
		var q := s.ground(c + Vector3(cos(a), 0, sin(a)) * (47.0 if city else 34.0))
		Kit.at(g, q, 0)
		g.set_mat(30, Color(0.3, 0.3, 0.32))
		g.box(Vector3(0, 1.5, 0), Vector3(0.12, 3, 0.12))
		g.set_mat(42, Color(1, 0.85, 0.6), -2.8, 0.4)
		g.box(Vector3(0, 3.1, 0), Vector3(0.3, 0.4, 0.3))
		s.lights.append([q + Vector3(0, 3.1, 0), Color(1, 0.7, 0.38), 13.0, true])
	g.xf = Transform3D.IDENTITY
	if city:
		wall_ring(s, c, p.rad - 4.0, 18, gates, 7.5, CREST[p.region])
	elif p.region == 5:
		dock(s)
	var n := 16 if city else 7
	for i in n:
		s.folk.append({"role": "guard" if i < (6 if city else 2) else "farmer" if i % 3 == 0 and not city else "citizen", "i": i})
	for h: Dictionary in s.homes:
		if h.kind in ["smith"]:
			s.folk.append({"role": h.kind, "i": 50 + s.folk.size(), "home": h})
	for i in s.stalls.size():
		s.folk.append({"role": "merchant", "i": 80 + i, "at": s.stalls[i]})
static func dock(s: Site) -> void:
	for i in 24:
		var a := i * TAU / 24
		var q: Vector3 = s.place.pos + Vector3(cos(a), 0, sin(a)) * (s.place.rad + 24)
		if s.gy.call(q) < -0.5:
			Kit.at(s.g, Vector3(q.x, 0.9, q.z), -a + PI / 2)
			s.g.set_mat(17)
			s.g.box(Vector3(0, 0, -8), Vector3(3, 0.25, 26), Basis.IDENTITY, true)
			s.spots.append({"pos": Vector3(q.x, 2, q.z), "label": "Take a boat", "kind": "carriage"})
			s.g.xf = Transform3D.IDENTITY
			return
static func wall_ring(s: Site, c: Vector3, rad: float, n: int, gates: Array[float], h: float, crest: Color) -> void:
	var g := s.g
	var wl := 25 if s.place.region == 4 else 24 if s.place.region in [1, 2, 6, 7] else 23 if s.place.region == 8 else 16
	for ga in gates:
		var o := s.ground(c + Vector3(cos(ga), 0, sin(ga)) * rad)
		var yaw := -ga + PI / 2
		for sd: float in [-1.0, 1.0]:
			Kit.at(g, o, yaw)
			g.xf = g.xf * Transform3D(Basis.IDENTITY, Vector3(sd * 5.6, 0, 0))
			tower(g, 2.6, h + 3.5, wl)
			g.xf = g.xf * Transform3D(Basis.IDENTITY, Vector3(0, h, 2.7))
			Kit.banner(g, crest, 3.4)
			s.lights.append([g.xf * Vector3(-sd * 2, -3.5, 0.6), Color(1, 0.6, 0.3), 13.0, true])
		Kit.at(g, o, yaw)
		g.set_mat(wl)
		g.box(Vector3(0, h - 0.2, 0), Vector3(7, 2.4, 2.2), Basis.IDENTITY, true)
		s.gates.append(o)
	var m := n * 2
	for i in m:
		var a := gates[0] + (i + 0.5) * TAU / m
		var a1 := a - PI / m
		var a2 := a + PI / m
		var A := c + Vector3(cos(a1), 0, sin(a1)) * rad
		var B := c + Vector3(cos(a2), 0, sin(a2)) * rad
		for ga in gates:
			if absf(angle_difference(a1, ga)) * rad < 6:
				A = A.lerp(B, clampf(6.0 / A.distance_to(B), 0, 0.95))
			if absf(angle_difference(a2, ga)) * rad < 6:
				B = B.lerp(A, clampf(6.0 / A.distance_to(B), 0, 0.95))
		wall(g, s.ground(A), s.ground(B), h, wl)
		if i % 4 == 2:
			Kit.at(g, s.ground(A), -a1)
			tower(g, 2.4, h + 2.5, wl)
			g.xf = Transform3D.IDENTITY
static func wall(g: Geo, a: Vector3, b: Vector3, h: float, l: int) -> void:
	g.xf = Transform3D.IDENTITY
	var L := Vector2(a.x - b.x, a.z - b.z).length()
	if L < 0.5:
		return
	var y := minf(a.y, b.y) - 2
	var top := maxf(a.y, b.y) + h
	var m := (a + b) / 2
	m.y = (y + top) / 2
	var bz := Basis.looking_at(Vector3(b.x - a.x, 0, b.z - a.z).normalized())
	g.set_mat(l, Color(0.95, 0.94, 0.93), 0, 2.4)
	g.box(m, Vector3(1.8, top - y, L + 0.6), bz)
	var n := int(L / 1.8)
	for i in n:
		g.box(Vector3(m.x, top + 0.4, m.z) + bz.z * ((i + 0.5) / n - 0.5) * L + bz.x * 0.65, Vector3(0.5, 0.9, 0.9), bz)
static func tower(g: Geo, r: float, h: float, l: int, roof := true) -> void:
	g.set_mat(l, Color(0.92, 0.9, 0.9), 0, 2.4)
	g.cyl(Vector3(0, -2, 0), r * 1.12, r, h + 2, 8, false)
	g.tube([[Vector3(0, h, 0), r, r], [Vector3(0, h + 0.5, 0), r * 1.25, r * 1.25], [Vector3(0, h + 1.2, 0), r * 1.25, r * 1.25]], 8)
	for i in 8:
		var a := (i + 0.5) * TAU / 8
		g.box(Vector3(cos(a), 0, sin(a)) * r * 1.13 + Vector3(0, h + 1.6, 0), Vector3(0.4, 0.8, 0.8), Basis(Vector3.UP, -a))
	if roof:
		g.set_mat(19, Color(0.7, 0.75, 0.9))
		g.tube([[Vector3(0, h + 2.6, 0), r * 1.35, r * 1.35], [Vector3(0, h + 2.6 + r * 2.1, 0), 0.05, 0.05]], 8)
		g.set_mat(26)
		for i in 4:
			var a := i * PI / 2
			g.box(Vector3(cos(a) * r * 0.8, h + 1.9, sin(a) * r * 0.8), Vector3(0.2, 1.8, 0.2))
	g.set_mat(21, Color.WHITE, -1.4)
	for i in 3:
		var a := i * 2.1
		var b := Basis(Vector3.UP, a)
		g.quad(b * Vector3(-0.3, h * 0.62, r * 1.03), b.x * 0.6, Vector3(0, 1.3, 0), true)
static func burnt(s: Site) -> void:
	var g := s.g
	var c: Vector3 = s.place.pos
	for i in 9:
		var a := i * TAU / 9
		var q := s.ground(c + Vector3(cos(a), 0, sin(a)) * s.r.randf_range(17, 32))
		Kit.at(g, q, -a - PI / 2)
		g.set_mat(16, Color(0.4, 0.38, 0.38))
		g.box(Vector3(0, 0.2, 0), Vector3(7, 0.8, 7))
		g.set_mat(20, Color(0.4, 0.35, 0.33), 0, 3)
		for w: Array in [[Vector3(-3.4, 0, 0), Vector3(0.3, s.r.randf_range(1.2, 3.4), 6.8)], [Vector3(0, 0, -3.4), Vector3(6.8, s.r.randf_range(0.8, 3.4), 0.3)], [Vector3(3.4, 0, -1.6), Vector3(0.3, s.r.randf_range(0.6, 2.8), 3.5)]]:
			g.box(w[0] + Vector3(0, w[1].y / 2 + 0.4, 0), w[1])
		g.set_mat(26, Color(0.25, 0.22, 0.22))
		for k in 4:
			g.box(Vector3(s.r.randf_range(-3, 3), 1.2, s.r.randf_range(-3, 2)), Vector3(0.3, 4.4, 0.3), Basis(Vector3(s.r.randf(), 0, s.r.randf()).normalized(), s.r.randf_range(0.5, 1.4)))
		if i % 2 == 0:
			g.set_mat(42)
			Kit.fire(g, Vector3(0, 0.6, 0), 2.4)
			s.lights.append([g.xf * Vector3(0, 2.6, 0), Color(1, 0.45, 0.15), 17.0, false])
			s.smoke.append(g.xf * Vector3(0, 3, 0))
	g.xf = Transform3D.IDENTITY
	Kit.at(g, s.ground(c), 0.4)
	Kit.well(g)
	g.xf = Transform3D.IDENTITY
	s.spawns = []
static func castle(s: Site) -> void:
	var g := s.g
	var c: Vector3 = s.place.pos
	var y := s.ground(c).y
	var yaw := s.r.randf() * TAU
	var base := Transform3D(Basis(Vector3.UP, yaw), Vector3(c.x, y, c.z))
	var R := 31.0
	var wl := 25 if s.place.region == 4 else 24 if s.place.sub in ["undead"] or s.place.region in [1, 2] else 16
	var cr: Color = {"undead": Color(0.3, 0.5, 0.3), "pirate": Color(0.1, 0.1, 0.12), "legion": Color(0.7, 0.12, 0.12)}.get(s.place.sub, Color(0.45, 0.25, 0.15))
	var q: Array[Vector3] = [Vector3(-R, 0, R), Vector3(-R, 0, -R), Vector3(R, 0, -R), Vector3(R, 0, R)]
	for i in 3:
		wall(g, base * q[i], base * q[i + 1], 8.5, wl)
	wall(g, base * q[0], base * Vector3(-5, 0, R), 8.5, wl)
	wall(g, base * Vector3(5, 0, R), base * q[3], 8.5, wl)
	for v in q:
		g.xf = base * Transform3D(Basis.IDENTITY, v)
		tower(g, 3.6, 13, wl)
	for sd: float in [-1.0, 1.0]:
		g.xf = base * Transform3D(Basis.IDENTITY, Vector3(sd * 5.4, 0, R))
		tower(g, 2.4, 11, wl, false)
		g.xf = g.xf * Transform3D(Basis.IDENTITY, Vector3(0, 8, 2.6))
		Kit.banner(g, cr, 4.0)
	g.xf = base
	g.set_mat(wl)
	g.box(Vector3(0, 8, R), Vector3(8, 3, 2.4), Basis.IDENTITY, true)
	g.set_mat(wl, Color(0.88, 0.86, 0.86), 0, 2.6)
	g.box(Vector3(0, 7, -10), Vector3(22, 18, 18))
	g.box(Vector3(0, 18, -10), Vector3(14, 8, 12))
	g.set_mat(19, Color(0.65, 0.7, 0.85))
	g.gable(Vector3(0, 22, -10), 14, 12, 7, 0.8, wl, Color(0.88, 0.86, 0.86))
	for x: float in [-11.0, 11.0]:
		for z: float in [-19.0, -1.0]:
			g.xf = base * Transform3D(Basis.IDENTITY, Vector3(x, 0, z))
			tower(g, 2.6, 19, wl)
	g.xf = base
	for i in 8:
		var x := -8.4 + (i % 4) * 5.6
		window(g, Vector3(x, 6.5 + (i / 4) * 5.0, -1), 0)
	g.set_mat(22)
	g.quad(Vector3(-1.6, 0, -0.93), Vector3(3.2, 0, 0), Vector3(0, 4.2, 0), true)
	g.set_mat(wl, Color(0.7, 0.7, 0.7))
	for x: float in [-2.0, 2.0]:
		g.box(Vector3(x, 2.4, -0.7), Vector3(0.8, 4.8, 0.8))
	g.box(Vector3(0, 4.9, -0.7), Vector3(4.8, 0.8, 0.9), Basis.IDENTITY, true)
	for x: float in [-5.0, 5.0]:
		g.xf = base * Transform3D(Basis.IDENTITY, Vector3(x, 8.5, -0.95))
		Kit.banner(g, cr, 5)
	for i in 4:
		g.xf = base * Transform3D(Basis(Vector3.UP, i * 1.6), Vector3([-19, 19, -20, 18][i], 0, [14, 12, -6, -4][i]))
		if i < 2:
			Kit.tent(g, cr.lightened(0.35))
		else:
			Kit.crate(g, 1.3)
			g.xf = g.xf * Transform3D(Basis.IDENTITY, Vector3(1.6, 0, 0.3))
			Kit.barrel(g)
	g.xf = base * Transform3D(Basis.IDENTITY, Vector3(0, 0, 12))
	Kit.campfire(g, 1.5)
	s.lights.append([base * Vector3(0, 1.8, 12), Color(1, 0.55, 0.22), 17.0, false])
	g.xf = Transform3D.IDENTITY
	s.spots.append({"pos": base * Vector3(0, 1.6, -0.8), "label": "Enter the keep", "kind": "door", "itype": "fort", "key": "p%d_k" % s.place.id, "name": s.place.name, "lv": s.place.lv, "out": base * Vector3(0, 0.3, 2.2), "yaw": yaw, "region": s.place.region, "who": s.place.sub})
	s.chests.append([base * Vector3(-16, 0, 20), yaw + PI])
	var grp: String = {"undead": "undead", "pirate": "pirate", "legion": "legion"}.get(s.place.sub, "bandit")
	for i in 9:
		var a := i * TAU / 9
		s.spawns.append([grp, base * Vector3(cos(a) * 17, 0, 10 + sin(a) * 9)])
	s.spawns.append([grp + "_chief", base * Vector3(0, 0, 4)])
static func entrance(s: Site, sub: String) -> void:
	var g := s.g
	var p := s.place
	var yaw := s.r.randf() * TAU
	var b := Transform3D(Basis(Vector3.UP, yaw), s.ground(p.pos))
	g.xf = b
	var dz := 0.0
	var dl := 22
	match sub:
		"crypt":
			g.set_mat(24)
			g.box(Vector3(0, 2, -2), Vector3(7, 4.6, 7))
			g.set_mat(19, Color(0.5, 0.55, 0.6))
			g.gable(Vector3(0, 4.3, -2), 7, 7, 2.6, 0.5, 24, Color.WHITE)
			dz = 1.55
			for x: float in [-3.0, 3.0]:
				g.xf = b * Transform3D(Basis.IDENTITY, Vector3(x, 0, 2.6))
				Kit.pillar(g, 4.4, 0.35, 24)
			for i in 8:
				g.xf = b * Transform3D(Basis(Vector3.UP, s.r.randf_range(-0.2, 0.2)), Vector3(-7 + (i % 4) * 4.5, 0, 6 + (i / 4) * 3.5))
				g.set_mat(16, Color(0.7, 0.72, 0.7), 0, 1.2)
				g.box(Vector3(0, 0.5, 0), Vector3(0.8, 1.2, 0.2), Basis(Vector3.RIGHT, s.r.randf_range(-0.2, 0.2)))
		"mine":
			g.set_mat(3, Color(0.9, 0.86, 0.82), 0, 3)
			g.blob(Vector3(0, 1.5, -4), Vector3(8, 6, 5.4), p.id)
			g.set_mat(26, Color(1.2, 1.1, 1))
			for x: float in [-1.5, 1.5]:
				g.box(Vector3(x, 1.6, 1.4), Vector3(0.45, 3.4, 0.45))
				g.box(Vector3(x, 1.5, 0.2), Vector3(0.4, 3.2, 2.4))
			g.box(Vector3(0, 3.3, 1.4), Vector3(4.2, 0.45, 0.5), Basis.IDENTITY, true)
			g.box(Vector3(0, 3.2, 0.2), Vector3(3, 0.3, 2.4), Basis.IDENTITY, true)
			dz = 1.0
			g.xf = b * Transform3D(Basis.IDENTITY, Vector3(4, 0, 4))
			Kit.crate(g)
			g.xf = b * Transform3D(Basis.IDENTITY, Vector3(4.2, 0, 5.4))
			Kit.barrel(g)
		"ruin", "temple":
			var l := 24 if sub == "ruin" else 23
			g.set_mat(l)
			g.box(Vector3(0, -0.2, 0), Vector3(16, 1.0, 14))
			g.box(Vector3(0, 2.4, -3), Vector3(6, 4.4, 5))
			dz = -0.45
			b.origin.y += 0.3
			for i in 10:
				var bh := 5.5 if sub == "temple" or i % 3 == 0 else s.r.randf_range(1.6, 4.5)
				g.xf = b * Transform3D(Basis.IDENTITY, Vector3(-7 if i < 5 else 7, 0, -6 + (i % 5) * 3))
				Kit.pillar(g, bh, 0.5, l)
			if sub == "temple":
				g.xf = b
				g.set_mat(l)
				g.box(Vector3(0, 5.9, 0), Vector3(16, 0.8, 14), Basis.IDENTITY, true)
				g.set_mat(19, Color(0.6, 0.7, 0.8))
				g.gable(Vector3(0, 6.3, 0), 16, 14, 3.4, 0.5, l, Color.WHITE)
		_:
			var l: int = {"ice": 12, "lava": 15}.get(sub, 3)
			g.set_mat(l, Color(0.95, 0.93, 0.9), 0, 3)
			for i in 5:
				var a := PI * i / 4
				g.blob(Vector3(cos(a) * 3.6, sin(a) * 3.2 + 0.4, 0), Vector3(2.4, 2.2, 3), p.id + i)
				g.blob(Vector3(cos(a) * 3.0, sin(a) * 2.4, -4), Vector3(4, 3.8, 3.5), p.id + 9 + i)
			dz = -0.6
			dl = 25 if sub != "hollow" else 41
	g.xf = b
	g.set_mat(dl, Color(0.12, 0.12, 0.14) if dl == 25 else Color.WHITE)
	g.box(Vector3(0, 1.45, dz), Vector3(2.4, 2.9, 0.1))
	g.xf = b
	for x: float in [-1.7, 1.7]:
		g.xf = b * Transform3D(Basis.IDENTITY, Vector3(x, 2.2, dz + (0.6 if sub == "mine" else 0.1)))
		Kit.torch(g)
	s.lights.append([b * Vector3(0, 2.6, dz + 1.6), Color(1, 0.6, 0.28), 11.0, false])
	g.xf = Transform3D.IDENTITY
	var hollow := sub == "hollow"
	s.spots.append({"pos": b * Vector3(0, 1.4, dz + 0.1), "label": ("Descend to " if hollow else "Enter ") + p.name, "kind": "door", "itype": "hollowcity" if hollow else sub, "key": "p%d_d" % p.id, "name": p.name, "lv": p.lv, "out": b * Vector3(0, 0.3, dz + 2.6), "yaw": yaw, "region": p.region, "place": p.id})
	if not hollow and s.r.randf() < 0.5:
		for i in 2:
			s.spawns.append([{"crypt": "undead", "ruin": "undead", "temple": "cult", "mine": "goblin", "lava": "fire", "ice": "ice"}.get(sub, "beast"), b * Vector3(-4 + i * 8, 0, 8)])
static func camp(s: Site) -> void:
	var g := s.g
	var c: Vector3 = s.place.pos
	Kit.at(g, s.ground(c), 0)
	Kit.campfire(g, 1.3)
	s.lights.append([s.ground(c) + Vector3(0, 1.6, 0), Color(1, 0.55, 0.22), 15.0, false])
	var grp: String = s.place.sub
	var tc := {"goblin": Color(0.5, 0.55, 0.3), "necro": Color(0.3, 0.25, 0.35), "pirate": Color(0.3, 0.4, 0.5)}
	for i in 4:
		var a := i * TAU / 4 + 0.4
		Kit.at(g, s.ground(c + Vector3(cos(a), 0, sin(a)) * 7.5), -a - PI / 2)
		Kit.tent(g, tc.get(grp, Color(0.75, 0.55, 0.38)))
	for i in 18:
		var a := i * TAU / 18
		if i % 9 != 0:
			Kit.at(g, s.ground(c + Vector3(cos(a), 0, sin(a)) * 14), -a)
			g.set_mat(26, Color(0.9, 0.85, 0.8), 0, 1)
			for k in 3:
				g.tube([[Vector3(0, -0.3, -1.3 + k * 1.2), 0.2, 0.2], [Vector3(0, 2.0 + (k % 2) * 0.3, -1.3 + k * 1.2), 0.18, 0.18], [Vector3(0, 2.6 + (k % 2) * 0.3, -1.3 + k * 1.2), 0.01, 0.01]], 5, false)
	g.xf = Transform3D.IDENTITY
	s.chests.append([s.ground(c + Vector3(3.5, 0, 9)), 0.3 + PI])
	for i in 5:
		s.spawns.append([grp, s.ground(c + Vector3(cos(i * 1.3) * 5, 0, sin(i * 1.3) * 5))])
	s.spawns.append([grp + "_chief", s.ground(c + Vector3(0, 0, -4))])
static func giants(s: Site) -> void:
	var g := s.g
	var c: Vector3 = s.place.pos
	Kit.at(g, s.ground(c), 0)
	Kit.campfire(g, 3.2)
	s.lights.append([s.ground(c) + Vector3(0, 3.5, 0), Color(1, 0.55, 0.22), 26.0, false])
	for i in 7:
		var a := i * TAU / 7 + 0.3
		Kit.at(g, s.ground(c + Vector3(cos(a), 0, sin(a)) * 19), a)
		g.set_mat(3, Color.WHITE, 0, 3)
		g.box(Vector3(0, 2.2, 0), Vector3(2, 5.4, 1.4), Basis(Vector3.BACK, s.r.randf_range(-0.12, 0.12)))
	for i in 5:
		Kit.at(g, s.ground(c + Vector3(9, 0, -4 + i * 1.6)), 0)
		g.set_mat(34, Color.WHITE, 0, 1.5)
		for sd: float in [-1.0, 1.0]:
			g.tube([[Vector3(sd * 0.4, 0, 0), 0.16, 0.16], [Vector3(sd * 1.7, 1.4, 0), 0.13, 0.13], [Vector3(sd * 0.9, 2.7, 0), 0.05, 0.05]], 5)
	g.xf = Transform3D.IDENTITY
	s.chests.append([s.ground(c + Vector3(-9, 0, 6)), 1.0])
	for i in 2:
		s.spawns.append(["giant", s.ground(c + Vector3(-6 + i * 12, 0, 6))])
static func nest(s: Site) -> void:
	var g := s.g
	var c: Vector3 = s.place.pos
	for i in 14:
		var a := i * TAU / 14
		Kit.at(g, s.ground(c + Vector3(cos(a), 0, sin(a)) * s.r.randf_range(12, 19)), a)
		g.set_mat(15 if i % 2 else 3, Color.WHITE, 0, 2.5)
		g.blob(Vector3(0, 0.6, 0), Vector3(2.4, s.r.randf_range(1.4, 4), 2.2), i)
	for i in 26:
		Kit.at(g, s.ground(c + Vector3(s.r.randf_range(-9, 9), 0, s.r.randf_range(-9, 9))), s.r.randf() * TAU)
		g.set_mat(34, Color.WHITE, 0, 1)
		g.tube([[Vector3(-0.6, 0.1, 0), 0.12, 0.12], [Vector3(0, 0.12, 0), 0.06, 0.06], [Vector3(0.6, 0.1, 0), 0.12, 0.12]], 5)
		if i % 6 == 0:
			g.set_mat(31, Color.WHITE, 0.1, 0.8)
			g.tube([[Vector3.ZERO, 1.2, 1.2], [Vector3(0, 0.5, 0), 0.02, 0.02]], 7)
	for i in 3:
		Kit.at(g, s.ground(c + Vector3(-4 + i, 0, -5 + (i % 2))), 0)
		g.set_mat(35, Color(0.7, 0.35, 0.25), 0.15, 0.6)
		g.ball(Vector3(0, 0.6, 0), Vector3(0.45, 0.7, 0.45))
	g.xf = Transform3D.IDENTITY
	s.chests.append([s.ground(c + Vector3(4, 0, -5)), PI])
	s.spawns.append(["dragon", s.ground(c)])
static func arena(s: Site) -> void:
	var g := s.g
	var c: Vector3 = s.place.pos
	var l: int = {"varkhul": 25, "thromgar": 16, "hollowking": 24, "webs": 24, "drowned": 24, "azareth": 25, "colossus": 41, "nythrax": 25}[s.place.sub]
	Kit.at(g, s.ground(c), 0)
	g.set_mat(l, Color(0.8, 0.8, 0.8), 0, 3)
	for i in 24:
		var a := i * TAU / 24
		if i % 6 != 0:
			g.box(Vector3(cos(a) * 39, 0.6, sin(a) * 39), Vector3(1.4, 2.2 + (i % 3), 6), Basis(Vector3.UP, -a))
	g.xf = Transform3D.IDENTITY
	for i in 8:
		var a := i * TAU / 8 + 0.2
		s.breaks.append([s.ground(c + Vector3(cos(a), 0, sin(a)) * 24), l, 9.0])
		s.lights.append([s.ground(c + Vector3(cos(a), 0, sin(a)) * 31) + Vector3(0, 2.4, 0), {"webs": Color(0.4, 1, 0.6), "drowned": Color(0.3, 0.8, 1), "hollowking": Color(0.5, 1, 0.6), "azareth": Color(1, 0.2, 0.25)}.get(s.place.sub, Color(1, 0.5, 0.2)), 18.0, false])
		Kit.at(g, s.ground(c + Vector3(cos(a), 0, sin(a)) * 31), 0)
		g.set_mat(30, Color(0.3, 0.3, 0.32))
		g.tube([[Vector3.ZERO, 0.5, 0.5], [Vector3(0, 0.7, 0), 0.2, 0.2], [Vector3(0, 1.3, 0), 0.8, 0.8]], 6)
		Kit.fire(g, Vector3(0, 1.3, 0), 1.3)
	Kit.at(g, s.ground(c + Vector3(0, 0, -30)), 0)
	g.set_mat(l)
	for i in 3:
		g.box(Vector3(0, 0.3 + i * 0.5, -i * 1.0), Vector3(14 - i * 2, 0.6, 6 - i))
	Kit.at(g, g.xf * Vector3(0, 1.4, -2), 0)
	Kit.statue(g, l, 2.2)
	g.xf = Transform3D.IDENTITY
	if s.place.sub == "webs":
		for i in 12:
			var a := i * TAU / 12
			g.set_mat(49, Color(1, 1, 1), 0.1)
			g.solid = false
			g.card(s.ground(c + Vector3(cos(a), 0, sin(a)) * 30), 9, 8, -a + PI / 2)
			g.card(s.ground(c + Vector3(cos(a), 0, sin(a)) * 30), 9, 8, -a - PI / 2)
			g.solid = true
	s.spawns.append(["boss:" + s.place.sub, s.ground(c + Vector3(0, 0, -8))])
