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
static func house(s: Site, c: Vector3, yaw: float, w: float, d: float, st: int, o: Dictionary, kind: String, nm: String) -> void:
	var g := s.g
	var y := s.gy.call(c) as float
	for q: Vector2 in [Vector2(w, d), Vector2(-w, d), Vector2(w, -d), Vector2(-w, -d)]:
		y = maxf(y, s.gy.call(c + Vector3(q.x, 0, q.y).rotated(Vector3.UP, yaw) * 0.5))
	var up: float = o.stilt
	var hut: bool = s.r.randf() < o.round and kind not in ["hall", "chapel", "tavern", "guild"]
	if hut: d = w
	Kit.at(g, Vector3(c.x, y + up, c.z), yaw)
	var h := 3.1 * st + 0.3
	var wt: Color = o.wt * s.r.randf_range(0.88, 1.06)
	var rt: Color = o.rt * s.r.randf_range(0.88, 1.08)
	var dz := d / 2 + 0.02
	var drop := 0.0
	if up > 0.1:  # on legs, with steps up to the door
		g.set_mat(26, Color(0.9, 0.85, 0.8))
		for x: float in [-0.42, 0.0, 0.42]:
			for z: float in [-0.42, 0.42]: g.box(Vector3(x * w, -up / 2 - 0.8, z * d), Vector3(0.4, up + 2.2, 0.4))
		g.set_mat(17)
		g.box(Vector3(0, 0.12, 0.5), Vector3(w + 0.8, 0.3, d + 2.6))
		var run := up * 1.6 + 1.2  # a ramp that anybody can walk up
		var ang := atan2(1.0, 1.6)
		var half := run / 2
		g.box(Vector3(0, 0.12 - half / 1.6, d / 2 + 1.75 + half), Vector3(2.4, 0.3, run / cos(ang)), Basis(Vector3.RIGHT, ang))
		g.set_mat(26)
		g.solid = false
		for i in int(run / 0.5): g.box(Vector3(0, 0.29 - (i + 0.5) * 0.5 / 1.6, d / 2 + 1.8 + (i + 0.5) * 0.5), Vector3(2.2, 0.06, 0.1), Basis(Vector3.RIGHT, ang), true)
		g.solid = true
	else:
		g.set_mat(o.base, Color(0.8, 0.78, 0.76))
		if hut: g.cyl(Vector3(0, -1.5, 0), w * 0.53, w * 0.53, 1.8, 10)
		else: g.box(Vector3(0, -0.6, 0), Vector3(w + 0.3, 1.8, d + 0.3))
	g.set_mat(o.w, wt, 0, 3.1 if o.w == 20 else 2.0)
	if hut:
		g.cyl(Vector3(0, 0.2, 0), w * 0.5, w * 0.47, h, 10, false)
		g.box(Vector3(0, 1.55, d / 2 - 0.9), Vector3(2.4, 2.9, 1.8))
		g.set_mat(o.r, rt)
		var rh: float = w * (0.45 + o.pitch * 0.45)
		g.tube([[Vector3(0, h - 0.1, 0), w * 0.64, w * 0.64], [Vector3(0, h + rh * 0.55, 0), w * 0.33, w * 0.33], [Vector3(0, h + rh, 0), 0.06, 0.06]], 10)
		s.smoke.append(g.xf * Vector3(0, h + rh, 0))
	else:
		g.box(Vector3(0, h / 2 + 0.2, 0), Vector3(w, h, d))
		var j: float = o.jut if st > 1 else 0.0
		if j > 0: g.box(Vector3(0, h - 1.35, 0), Vector3(w + j * 2, 3.1, d + j * 2), Basis.IDENTITY, true)
		if o.stripe != null:
			g.set_mat(o.base, o.stripe)
			g.box(Vector3(0, h - 0.1, 0), Vector3(w + 0.14, 0.4, d + 0.14), Basis.IDENTITY, true)
		if o.beam:
			g.set_mat(17, Color(0.42, 0.34, 0.3))
			for x: float in [-1.0, 1.0]:
				for z: float in [-1.0, 1.0]:
					g.box(Vector3(x * w / 2, h / 2 + 0.2, z * d / 2), Vector3(0.28, h, 0.28))
			for k in st:
				var e: float = 0.16 + (j * 2 if k > 0 else 0.0)
				g.box(Vector3(0, 3.1 * (k + 1) + 0.2, 0), Vector3(w + e, 0.24, d + e), Basis.IDENTITY, true)
		g.set_mat(o.r, rt)
		g.gable(Vector3(0, h + 0.3, 0), w + j * 2, d + j * 2, w * o.pitch, 0.6, o.w, wt)
		if o.horn:
			g.set_mat(26)
			for z: float in [-1.0, 1.0]:
				for x: float in [-1.0, 1.0]: g.box(Vector3(x * 0.5, h + 0.6 + w * o.pitch, z * (d / 2 + 0.6)), Vector3(0.16, 2.0, 0.16), Basis(Vector3.BACK, x * -0.62), true)
		g.set_mat(16, Color(0.75, 0.72, 0.7))
		g.box(Vector3(w * 0.28, h + w * o.pitch * 0.62, -d * 0.22), Vector3(0.8, w * 0.55, 0.8))
		s.smoke.append(g.xf * Vector3(w * 0.28, h + w * (o.pitch * 0.62 + 0.3), -d * 0.22))
	g.set_mat(22, o.door)
	g.quad(Vector3(-0.6, 0.3, dz + 0.05), Vector3(1.2, 0, 0), Vector3(0, 2.2, 0), true)
	g.set_mat(17, Color(0.4, 0.32, 0.28))
	for x: float in [-0.7, 0.7]:
		g.box(Vector3(x, 1.4, dz + 0.04), Vector3(0.2, 2.4, 0.2))
	g.box(Vector3(0, 2.6, dz + 0.04), Vector3(1.6, 0.2, 0.22), Basis.IDENTITY, true)
	if up <= 0.1:
		g.set_mat(o.base, Color(0.8, 0.8, 0.8))
		g.box(Vector3(0, 0.1, dz + 0.5), Vector3(1.8, 0.36, 1.0))
		drop = y + 0.28 - minf(s.gy.call(g.xf * Vector3(0, 0, dz + 2.0)), s.gy.call(g.xf * Vector3(0, 0, dz + 4.5)))
		if drop > 0.9:  # the house stands on a slope: a landing and a ramp down
			var run := drop * 1.6 + 1.0
			var ang := atan2(1.0, 1.6)
			g.box(Vector3(0, -0.72, dz + 1.05), Vector3(2.4, 2.0, 2.1))
			g.box(Vector3(0, 0.13 - run / 3.2, dz + 2.05 + run / 2), Vector3(2.4, 0.3, run / cos(ang)), Basis(Vector3.RIGHT, ang), true)
		else: drop = 0.0
	if o.porch and not hut:
		g.set_mat(26)
		for x: float in [-1.0, 1.0]: g.box(Vector3(x * w * 0.46, 1.5, dz + 1.5), Vector3(0.18, 2.9, 0.18))
		g.set_mat(o.r, rt)
		g.box(Vector3(0, 3.0, dz + 0.85), Vector3(w + 0.5, 0.14, 2.1), Basis(Vector3.RIGHT, 0.2), true)
	if not hut:
		for k in st:
			var wy := 1.3 + 3.1 * k
			var e: float = o.jut if k > 0 and st > 1 else 0.0
			for x: float in [-w * 0.32, w * 0.32]:
				window(g, Vector3(x, wy, dz + e), 0.0, o.shut)
				window(g, Vector3(x, wy, -dz - e), PI, o.shut)
			for sd: float in [-1.0, 1.0]:
				window(g, Vector3(sd * (w / 2 + 0.02 + e), wy, 0), sd * PI / 2, o.shut)
	g.set_mat(30, Color(0.3, 0.3, 0.3))
	g.box(Vector3(1.05, 2.25, dz + 0.2), Vector3(0.08, 0.08, 0.4))
	g.set_mat(42, Color(1, 0.85, 0.6), -2.6, 0.4)
	g.box(Vector3(1.05, 2.0, dz + 0.36), Vector3(0.18, 0.28, 0.18))
	if kind != "home" or s.homes.size() % 3 == 0: s.lights.append([g.xf * Vector3(1.05, 2.0, dz + 0.7), Color(1, 0.68, 0.34), 9.0, true])
	if kind != "home":
		g.set_mat(17, Color(0.65, 0.5, 0.4))
		g.box(Vector3(-1.5, 2.9, dz + 0.7), Vector3(0.08, 0.08, 1.4))
		g.set_mat(45, {"tavern": Color(0.8, 0.5, 0.15), "smith": Color(0.4, 0.4, 0.45), "shop": Color(0.25, 0.5, 0.3), "chapel": Color(0.9, 0.9, 0.8), "alchemist": Color(0.5, 0.25, 0.6), "guild": Color(0.6, 0.15, 0.15), "hall": Color(0.8, 0.62, 0.15), "forsale": Color(0.3, 0.6, 0.8)}.get(kind, Color.WHITE), 0, 0.9)
		g.box(Vector3(-1.5, 2.4, dz + 0.9), Vector3(0.06, 0.8, 0.8), Basis.IDENTITY, true)
	var dp := g.xf * Vector3(0, 1.3, dz)
	var key := "p%d_%d" % [s.place.id, s.spots.size()]
	var outp := g.xf * Vector3(0, 0.4, dz + 1.5)
	var foot := outp if up <= 0.1 else g.xf * Vector3(0, 0.4 - up, d / 2 + 1.8 + up * 1.6 + 1.6)
	if drop > 0: foot = g.xf * Vector3(0, 0.5 - drop, dz + 3.2 + drop * 1.6)
	g.xf.origin.y -= up
	s.spots.append({"pos": dp, "label": nm, "kind": "door", "itype": kind, "key": key, "name": nm, "lv": s.place.lv, "out": outp, "yaw": yaw, "region": s.place.region})
	s.homes.append({"kind": kind, "out": foot, "key": key, "name": nm})
	if kind == "smith":
		Kit.at(g, g.xf * Vector3(w / 2 + 2.0, 0.0, 0), yaw)
		Kit.forge(g)
		s.spots.append({"pos": g.xf * Vector3(0, 1, 0.6), "label": "Use forge", "kind": "station", "st": "forge"})
		s.lights.append([g.xf * Vector3(0, 1.6, 1.2), Color(1, 0.45, 0.15), 8.0, false])
		Kit.at(g, g.xf * Vector3(0.2, 0, 2.1), yaw)
		Kit.anvil(g)
		s.homes[-1].work = g.xf * Vector3(0, 0, 0.9)
	g.xf = Transform3D.IDENTITY
static func window(g: Geo, p: Vector3, a: float, shut = null) -> void:
	var b := Basis(Vector3.UP, a)
	g.set_mat(21, Color.WHITE, -1.5)
	g.quad(p + b * Vector3(-0.45, 0, 0.03), b.x * 0.9, Vector3(0, 1.1, 0), true)
	g.set_mat(17, Color(0.42, 0.34, 0.3))
	g.box(p + b * Vector3(0, -0.06, 0.08), Vector3(1.15, 0.12, 0.22), b)
	if shut != null: g.set_mat(17, shut * 1.6)
	for x: float in [-0.62, 0.62]:
		g.box(p + b * Vector3(x, 0.55, 0.05), Vector3(0.26, 1.1, 0.06), b)
static func town(s: Site, city: bool) -> void:
	var p := s.place
	var g := s.g
	var c: Vector3 = p.pos
	var sty := Towns.style(p, s.r)
	var R: float = p.rad
	var pk: Array = Towns.CITY.get(p.region, ["rings", 0]) if city else [Towns.PLAN[(p.id * 5 + 2) % 7], [0, 2, 3, 6, 4, 9, 1, 5, 7, 8][(p.id * 3 + p.region) % 10]]
	var gates: Array[float] = []
	var a0 := s.r.randf() * TAU
	for i in 3 if city else 2:
		gates.append(a0 + i * TAU / (3 if city else 2))
	var roles: Array = ["tavern", "smith", "shop", "chapel", "alchemist", "guild", "forsale", "shop", "tavern", "forsale", "shop"] if city else ["tavern", "smith", "shop", "chapel", "forsale", "alchemist"]
	var nms := {"tavern": ["The Prancing Boar", "The Drowsy Drake", "The Cracked Flagon", "The Laughing Giant", "The Ember & Ale", "The Silver Stag", "The Weary Wanderer"], "smith": ["Ironsong Smithy", "Hammerfall Forge", "The Red Anvil", "Blackcoal Smithy"], "shop": ["General Goods", "The Pedlar's Rest", "Curios & Wares", "Threadbare Trading"], "chapel": ["Temple of the First Light", "Chapel of the Dawn"], "alchemist": ["The Bubbling Retort", "Moonpetal Apothecary"], "guild": ["Guildhall"], "hall": ["Great Hall"], "forsale": ["Vacant House"]}
	# the keep of the town stands between two gates, and looks at the square
	var ka := a0 + (PI / 3 if city else PI / 2)
	var ko := Vector3(cos(ka), 0, sin(ka)) * (R * 0.56 if city else R - 21.0)
	var kq := s.ground(c + ko)
	for i in 8: kq.y = maxf(kq.y, s.ground(c + ko + Vector3(cos(i * PI / 4), 0, sin(i * PI / 4)) * 9).y)
	var kb := Transform3D(Basis(Vector3.UP, atan2(-ko.x, -ko.z)), kq)
	var kwl: int = [16, 17, 24, 16, 25, 23, 24, 24, 23, 16][p.region] if city else [sty.w if sty.w not in [20, 33] else 16, 16, 24][p.id % 3]
	var F := Towns.keep(s, kb, pk[1], s.r, kwl, Color(0.95, 0.93, 0.9) * s.r.randf_range(0.85, 1.05), sty.r, sty.rt, CREST[p.region].lerp(Color.from_hsv(s.r.randf(), 0.6, 0.6), 0.0 if city else 0.6), 1.15 if city else 0.62)
	var kn: String = "Great Hall" if city else p.name + " Keep"
	var kk := "p%d_h" % p.id
	s.spots.append({"pos": kb * Vector3(0, 1.6, F + 0.2), "label": "Enter the " + kn, "kind": "door", "itype": "hall" if city else "manor", "key": kk, "name": kn, "lv": p.lv, "out": kb * Vector3(0, 0.4, F + 2.6), "yaw": atan2(-ko.x, -ko.z), "region": p.region})
	s.homes.append({"kind": "hall" if city else "manor", "out": kb * Vector3(0, 0.4, F + 2.6), "key": kk, "name": kn})
	var sl := Towns.slots(pk[0], R - (16.0 if city else 8.0), a0, gates, ko, 26.0 if city else 19.0, 34.0 if city else 26.5, s.r)
	var most := 96 if city else 30
	if sl.size() > most:  # the first ones round the square, the others spread over the whole town
		var few: Array = sl.slice(0, roles.size())
		for i in most - roles.size(): few.append(sl[roles.size() + i * (sl.size() - roles.size()) / (most - roles.size())])
		sl = few
	var lm := s.r.randi_range(roles.size(), maxi(roles.size(), mini(most, sl.size()) - 1))
	for i in mini(most, sl.size()):
		var q: Vector3 = c + sl[i][0]
		var yw: float = sl[i][1]
		if i == lm or (city and i == mini(most, sl.size()) - 1):
			Kit.at(g, s.ground(q), yw)
			Towns.landmark(g, p.region, 23 if p.region == 8 else 16, CREST[p.region], s)
			g.xf = Transform3D.IDENTITY
			continue
		var kind: String = roles[i] if i < roles.size() else "home"
		var big := kind in ["chapel", "tavern", "guild"]
		house(s, q, yw, s.r.randf_range(8.6, 9.6) if big else s.r.randf_range(6.3, 8.2), s.r.randf_range(8.6, 9.6) if big else s.r.randf_range(6.3, 7.8), 2 if big or s.r.randf() < (0.5 if city else 0.22) else 1, sty, kind, G.pick(nms[kind], s.r) if nms.has(kind) else "House of " + Names.surname(s.r))
	Kit.at(g, s.ground(c), a0)
	Towns.monument(g, Towns.MON[(p.id * 4 + p.region) % 9] if not city else ["obelisk", "stones", "bonfire", "fountain", "obelisk", "bell", "well", "cross", "statue", "bonfire"][p.region], CREST[p.region], 23 if p.region in [5, 8] else 16, s)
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
	for i in (40 if city else 18):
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
		wall_ring(s, c, R - 4.0, 24, gates, [7.5, 5.0, 5.0, 8.5, 9.5, 6.5, 8.0, 11.0, 8.0, 6.0][p.region], CREST[p.region])
	elif p.region == 5:
		dock(s)
	var n := 42 if city else 16
	for i in n:
		s.folk.append({"role": "guard" if i < (8 if city else 3) else "farmer" if i % 3 == 0 and not city else "citizen", "i": i})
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
	# the wall has a different shape each time: how many corners, how high, what sort of towers
	R = clampf(s.place.rad - 8.0, 31.0, 48.0)
	wl = [16, 24, 25, 23, 16, 24][(s.place.id * 5 + s.place.region) % 6]
	var wh := s.r.randf_range(6.5, 12.0)
	var n: int = [4, 6, 8, 5, 4, 7][s.place.id % 6]
	var q: Array[Vector3] = []
	var rr := R / cos(PI / n)
	for i in n:
		var a := PI / 2 + (i + 0.5) * TAU / n
		q.append(Vector3(cos(a) * rr, 0, sin(a) * rr) if n != 4 or s.place.id % 12 < 6 else Vector3(signf(cos(a)) * R, 0, signf(sin(a)) * R))
	for i in n - 1:
		wall(g, base * q[i], base * q[i + 1], wh, wl)
	wall(g, base * q[n - 1], base * Vector3(5, 0, q[n - 1].z), wh, wl)
	wall(g, base * Vector3(-5, 0, q[0].z), base * q[0], wh, wl)
	var gz := q[0].z
	var trf := s.r.randf() < 0.55
	for i in n:
		g.xf = base * Transform3D(Basis.IDENTITY, q[i])
		tower(g, s.r.randf_range(2.8, 4.4), wh + s.r.randf_range(2.5, 9.0), wl, trf)
	for sd: float in [-1.0, 1.0]:
		g.xf = base * Transform3D(Basis.IDENTITY, Vector3(sd * 5.4, 0, gz))
		tower(g, 2.4, wh + 2.5, wl, not trf)
		g.xf = g.xf * Transform3D(Basis.IDENTITY, Vector3(0, wh - 0.5, 2.6))
		Kit.banner(g, cr, 4.0)
	g.xf = base
	g.set_mat(wl)
	g.box(Vector3(0, wh - 0.5, gz), Vector3(8, 3, 2.4), Basis.IDENTITY, true)
	var kind: int = (s.place.id * 7 + s.place.region * 3) % 10
	var roof: Array = [[19, Color(0.65, 0.7, 0.85)], [19, Color(1.1, 0.7, 0.6)], [18, Color(0.8, 0.7, 0.6)], [17, Color(0.5, 0.45, 0.45)], [19, Color(0.6, 0.85, 0.65)]][s.r.randi() % 5]
	var kb := base * Transform3D(Basis.IDENTITY, Vector3(0, 0, -11))
	var F := Towns.keep(s, kb, kind, s.r, [wl, 16, 24][s.r.randi() % 3], Color(0.9, 0.88, 0.87), roof[0], roof[1], cr)
	var dz := F - 11.0
	for i in 4:
		g.xf = base * Transform3D(Basis(Vector3.UP, i * 1.6), Vector3([-21, 21, -23, 22][i], 0, [14, 12, 2, 4][i]))
		if i < 2:
			Kit.tent(g, cr.lightened(0.35))
		else:
			Kit.crate(g, 1.3)
			g.xf = g.xf * Transform3D(Basis.IDENTITY, Vector3(1.6, 0, 0.3))
			Kit.barrel(g)
	g.xf = base * Transform3D(Basis.IDENTITY, Vector3(0, 0, dz + 11))
	Kit.campfire(g, 1.5)
	s.lights.append([base * Vector3(0, 1.8, dz + 11), Color(1, 0.55, 0.22), 17.0, false])
	g.xf = Transform3D.IDENTITY
	s.spots.append({"pos": base * Vector3(0, 1.6, dz + 0.2), "label": "Enter the keep", "kind": "door", "itype": "fort", "key": "p%d_k" % s.place.id, "name": s.place.name, "lv": s.place.lv, "out": base * Vector3(0, 0.3, dz + 3.0), "yaw": yaw, "region": s.place.region, "who": s.place.sub})
	s.chests.append([base * Vector3(-16, 0, 20), yaw + PI])
	var grp: String = {"undead": "undead", "pirate": "pirate", "legion": "legion"}.get(s.place.sub, "bandit")
	for i in 9:
		var a := i * TAU / 9
		s.spawns.append([grp, base * Vector3(cos(a) * 17, 0, dz + 11 + sin(a) * 8)])
	s.spawns.append([grp + "_chief", base * Vector3(0, 0, dz + 5)])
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
	s.spots.append({"pos": b * Vector3(0, 1.4, dz + 0.1), "label": ("Descend to " if hollow else "Enter ") + p.name, "kind": "door", "itype": "hollowcity" if hollow else sub, "key": "p%d_d" % p.id, "name": p.name, "lv": p.lv, "out": b * Vector3(0, 0.3, dz + 4.2), "yaw": yaw, "region": p.region, "place": p.id})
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
