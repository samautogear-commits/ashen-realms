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
				Burg.town(s, true)
		"town":
			Burg.town(s, false)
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
		"rest":
			Wayside.build(s)
		"shrine":
			Kit.at(s.g, s.ground(p.pos), r.randf() * TAU)
			Kit.statue(s.g, 23, 1.2)
			s.g.xf = Transform3D.IDENTITY
			s.spots.append({"pos": s.ground(p.pos) + Vector3(0, 1, 0), "label": "Pray at " + p.name, "kind": "shrine", "id": p.id})
	s.g.xf = Transform3D.IDENTITY
	if p.type in ["city", "town", "castle", "dungeon", "arena", "shrine", "ruin"]:
		var q := s.ground(Burg.fire_at(p))
		s.use(q)
		Kit.at(s.g, q, 0)
		Kit.memfire(s.g)
		s.g.xf = Transform3D.IDENTITY
		s.lights.append([q + Vector3(0, 1.5, 0), Color(1, 0.66, 0.34), 12.0, false])
		s.spots.append({"pos": q + Vector3(0, 0.9, 0), "label": "Rest at the memory fire", "kind": "fire", "name": p.name})
	return s
static func house(s: Site, c: Vector3, yaw: float, w: float, d: float, st: int, o: Dictionary, kind: String, nm: String) -> void:
	var g := s.g
	var f := s.d  # everything small: only drawn close by
	var r := s.r
	var y := s.gy.call(c) as float
	for q: Vector2 in [Vector2(w, d), Vector2(-w, d), Vector2(w, -d), Vector2(-w, -d)]:
		y = maxf(y, s.gy.call(c + Vector3(q.x, 0, q.y).rotated(Vector3.UP, yaw) * 0.5))
	var up: float = o.stilt
	var hut: bool = r.randf() < o.round and kind not in ["hall", "chapel", "tavern", "guild"] and minf(w, d) > 6.5
	if hut:
		w = minf(w, d)
		d = w
		st = 1
	Kit.at(g, Vector3(c.x, y + up, c.z), yaw)
	f.xf = g.xf
	var h := 3.1 * st + 0.3
	var wt: Color = o.wt * r.randf_range(0.84, 1.08)
	if o.w == 20: wt = wt * [Color(1, 1, 1), Color(1.06, 0.95, 0.8), Color(0.88, 0.95, 1.0), Color(1.04, 0.86, 0.76), Color(0.93, 1.0, 0.86)][r.randi() % 5]
	var rt: Color = o.rt * r.randf_range(0.82, 1.1)
	var wood := Color(0.44, 0.35, 0.3) * r.randf_range(0.75, 1.25)
	var trim: Color = Color(1.05, 1.02, 0.98) if o.w in [16, 24, 23, 25] else Color(0.95, 0.92, 0.88)
	var wl: int = {20: 52, 16: 55}.get(o.w, o.w)
	var dz := d / 2 + 0.02
	var drop := 0.0
	var ts := {52: 3.1, 55: 2.4}.get(wl, 2.0) as float
	if up > 0.1:  # on legs, with steps up to the door
		g.set_mat(26, Color(0.9, 0.85, 0.8))
		for x: float in [-0.42, 0.0, 0.42]:
			for z: float in [-0.42, 0.42]: g.box(Vector3(x * w, -up / 2 - 0.8, z * d), Vector3(0.4, up + 2.2, 0.4))
		for z: float in [-0.42, 0.42]:
			f.set_mat(26, Color(0.8, 0.75, 0.7))
			f.box(Vector3(0, -up / 2, z * d), Vector3(w * 0.86, 0.14, 0.14), Basis(Vector3.BACK, 0.16), true)
		g.set_mat(17)
		g.box(Vector3(0, 0.12, 0.5), Vector3(w + 0.8, 0.3, d + 2.6), Basis.IDENTITY, true)
		var run := up * 1.6 + 1.2  # a ramp that anybody can walk up
		var ang := atan2(1.0, 1.6)
		var half := run / 2
		g.box(Vector3(0, 0.12 - half / 1.6, d / 2 + 1.75 + half), Vector3(2.4, 0.3, run / cos(ang)), Basis(Vector3.RIGHT, ang))
		g.set_mat(26)
		g.solid = false
		for i in int(run / 0.5): g.box(Vector3(0, 0.36 - (i + 0.5) * 0.5 / 1.6, d / 2 + 1.8 + (i + 0.5) * 0.5), Vector3(2.5, 0.12, 0.5), Basis.IDENTITY, true)  # broad level boards
		for sx: float in [-1.22, 1.22]:  # a rail on both sides, on turned posts
			var np := maxi(1, int(run / 1.3))
			for i in np + 1:
				var u := run * i / np
				g.box(Vector3(sx, 0.72 - u / 1.6, d / 2 + 1.75 + u), Vector3(0.13, 1.1, 0.13))
			g.box(Vector3(sx, 1.27 - half / 1.6, d / 2 + 1.75 + half), Vector3(0.14, 0.12, run / cos(ang) + 0.2), Basis(Vector3.RIGHT, ang), true)
			g.box(Vector3(sx, 0.82 - half / 1.6, d / 2 + 1.75 + half), Vector3(0.09, 0.09, run / cos(ang)), Basis(Vector3.RIGHT, ang))
		g.solid = true
		f.set_mat(17, Color(0.6, 0.52, 0.46))
		for x: float in [-1.0, 1.0]:  # a rail along the landing
			f.box(Vector3(x * (w / 2 + 1.5) / 2 * 1.0, 1.15, d / 2 + 1.7), Vector3(w / 2 - 1.2, 0.1, 0.1), Basis.IDENTITY, true)
			for k in 3: f.box(Vector3(x * lerpf(1.35, w / 2 + 0.25, k / 2.0), 0.7, d / 2 + 1.7), Vector3(0.1, 0.95, 0.1))
	else:
		g.set_mat(64, trim * 0.92, 0, 2.2)
		if hut: g.cyl(Vector3(0, -1.5, 0), w * 0.53, w * 0.53, 2.35, 12)
		else: g.box(Vector3(0, -0.35, 0), Vector3(w + 0.3, 2.3, d + 0.3))
	g.set_mat(wl, wt, 0, ts)
	var turn: bool = not hut and st < 3 and kind != "chapel" and o.pitch < 1.05 and r.randf() < 0.45  # the ridge runs along the street
	var ph := 0.0
	if hut:
		g.cyl(Vector3(0, 0.2, 0), w * 0.5, w * 0.47, h, 14, false)
		g.box(Vector3(0, 1.55, d / 2 - 0.9), Vector3(2.4, 2.9, 1.8))
		g.set_mat(o.r, rt)
		var rh: float = w * (0.45 + o.pitch * 0.45)
		g.tube([[Vector3(0, h - 0.15, 0), w * 0.64, w * 0.64], [Vector3(0, h + rh * 0.3, 0), w * 0.47, w * 0.47], [Vector3(0, h + rh * 0.65, 0), w * 0.27, w * 0.27], [Vector3(0, h + rh, 0), 0.12, 0.12], [Vector3(0, h + rh + 0.35, 0), 0.2, 0.2]], 14)
		f.set_mat(26, wood * 1.4)
		for i in 10:
			var a := (i + 0.5) * TAU / 10
			if absf(angle_difference(a, 0.0)) > 0.4: f.box(Vector3(sin(a), 0, cos(a)) * w * 0.49 + Vector3(0, h / 2, 0), Vector3(0.24, h, 0.2), Basis(Vector3.UP, a))
		for i in 4:
			var a := 0.95 + i * 1.46
			window(f, Vector3(sin(a), 0, cos(a)) * w * 0.485 + Vector3(0, 1.4, 0), a, o.shut)
		s.smoke.append(g.xf * Vector3(0, h + rh, 0))
	else:
		g.box(Vector3(0, h / 2 + 0.2, 0), Vector3(w, h, d))
		var j: float = maxf(o.jut, 0.28 if wl == 52 and s.place.type == "city" else 0.0) if st > 1 else 0.0
		for k in range(1, st): if j > 0: g.box(Vector3(0, 3.1 * k + 1.85, 0), Vector3(w + j * 2 * (0.0 if s.place.type == "city" else 1.0), 3.1, d + j * 2), Basis.IDENTITY, true)
		var jw := j * (0.0 if s.place.type == "city" else 1.0)
		if o.stripe != null:
			g.set_mat(55, o.stripe)
			g.box(Vector3(0, h - 0.1, 0), Vector3(w + 0.14 + jw * 2, 0.4, d + 0.14 + j * 2), Basis.IDENTITY, true)
		var framed: bool = o.beam and wl in [52, 17, 26, 33]
		if framed:
			g.set_mat(17, wood)
			for x: float in [-1.0, 1.0]:
				for z: float in [-1.0, 1.0]:
					g.box(Vector3(x * w / 2, 1.8, z * d / 2), Vector3(0.28, 3.4, 0.28))
					if st > 1: g.box(Vector3(x * (w / 2 + jw), h / 2 + 1.8, z * (d / 2 + j)), Vector3(0.28, h - 3.2, 0.28))
			for k in st: g.box(Vector3(0, 3.1 * (k + 1) + 0.2, 0), Vector3(w + 0.16 + (jw * 2 if k > 0 or j > 0 else 0.0), 0.26, d + 0.16 + (j * 2 if k > 0 or j > 0 else 0.0)), Basis.IDENTITY, true)
			if wl == 52: _timber(f, w, d, st, j, jw, wood, r)
		else:  # dressed corner stones and a course between the floors
			f.set_mat(55, trim * 1.08, 0, 1.6)
			for x: float in [-1.0, 1.0]:
				for z: float in [-1.0, 1.0]:
					for k in int(h / 0.62):
						var q := k % 2 == 0
						f.box(Vector3(x * (w / 2 - (0.24 if q else 0.1)), 0.95 + k * 0.62, z * (d / 2 - (0.1 if q else 0.24))), Vector3(0.62 if q else 0.34, 0.42, 0.34 if q else 0.62))
			for k in range(1, st): f.box(Vector3(0, 3.1 * k + 0.25, 0), Vector3(w + 0.2, 0.22, d + 0.2), Basis.IDENTITY, true)
			f.box(Vector3(0, h + 0.1, 0), Vector3(w + 0.26, 0.24, d + 0.26), Basis.IDENTITY, true)
		if j > 0:
			f.set_mat(17, wood)
			for k in 5:
				for z: float in [-1.0, 1.0]: f.box(Vector3((k - 2) * w * 0.22, 3.1, z * (d / 2 + j / 2)), Vector3(0.2, 0.26, j + 0.34), Basis.IDENTITY, true)
		var rw := d + j * 2 if turn else w + jw * 2
		var rd := w + jw * 2 if turn else d + j * 2
		ph = rw * o.pitch
		var was := g.xf
		if turn: g.xf = was * Transform3D(Basis(Vector3.UP, PI / 2), Vector3.ZERO)
		g.set_mat(o.r, rt, 0, 2.4)
		g.gable(Vector3(0, h + 0.3, 0), rw, rd, ph, 0.6 if o.r != 18 else 0.75, wl, wt)
		f.xf = g.xf
		var sl: float = o.pitch * 2.0
		var an := atan(sl)
		var len := (rw / 2 + 0.6) / cos(an)
		f.set_mat(17, wood * 1.1)
		for z: float in [-1.0, 1.0]:  # barge boards and the ridge
			for x: float in [-1.0, 1.0]: f.box(Vector3(x * (rw / 4 + 0.3), h + 0.3 + ph / 2 - 0.3 * sl - 0.06, z * (rd / 2 + 0.66)), Vector3(len, 0.3, 0.1), Basis(Vector3.BACK, -x * an), true)
			if wl == 52 or wl in [17, 26, 33]:  # the frame in the gable
				f.box(Vector3(0, h + 0.3 + ph * 0.46, z * (rd / 2 + 0.03)), Vector3(0.2, ph * 0.9, 0.12))
				f.box(Vector3(0, h + 0.3 + ph * 0.42, z * (rd / 2 + 0.03)), Vector3(rw * 0.55, 0.18, 0.12), Basis.IDENTITY, true)
			for x: float in [-1.0, 1.0]:
				for k in int(rd / 0.95): f.box(Vector3(x * (rw / 2 + 0.3), h + 0.02 - 0.3 * sl + 0.12, -rd / 2 + 0.45 + k * 0.95), Vector3(0.62, 0.12, 0.1), Basis(Vector3.BACK, -x * an), true)
		if o.r == 18:
			f.set_mat(18, rt * 0.8, 0, 1.0)
			f.box(Vector3(0, h + 0.36 + ph, 0), Vector3(0.62, 0.3, rd + 1.3), Basis(Vector3.BACK, PI / 4), true)
		else:
			f.set_mat(o.r, rt * 0.8, 0, 1.0)
			for k in int(rd / 0.6) + 1: f.box(Vector3(0, h + 0.36 + ph, -rd / 2 - 0.4 + k * 0.6), Vector3(0.36, 0.2, 0.5), Basis(Vector3.BACK, PI / 4))
		if ph > 2.2:
			for z: float in [-1.0, 1.0]: window(f, Vector3(0, h + 0.75, z * (rd / 2 + 0.05)), 0.0 if z > 0 else PI, null, 0.75)
		if ph > 2.6 and r.randf() < 0.55:  # a dormer looks out of the roof
			var side := 1.0 if turn and true else (1.0 if r.randf() < 0.5 else -1.0)
			if turn: side = -1.0
			g.xf = g.xf * Transform3D(Basis(Vector3.UP, side * PI / 2), Vector3(side * rw * 0.27, h + 0.3 + ph * 0.46, 0))
			g.set_mat(wl, wt, 0, ts)
			g.box(Vector3(0, 0.1, -0.5), Vector3(1.6, 1.7, 2.4))
			g.set_mat(o.r, rt, 0, 2.4)
			g.gable(Vector3(0, 0.95, -0.7), 1.6, 2.6, 0.95, 0.25, wl, wt)
			f.xf = g.xf
			window(f, Vector3(0, -0.35, 0.72), 0.0)
		g.xf = was
		f.xf = was
		if o.horn and not turn:
			g.set_mat(26)
			for z: float in [-1.0, 1.0]:
				for x: float in [-1.0, 1.0]: g.box(Vector3(x * 0.5, h + 0.6 + ph, z * (rd / 2 + 0.6)), Vector3(0.16, 2.0, 0.16), Basis(Vector3.BACK, x * -0.62), true)
		# a stack of stone up the back wall
		var cx := w * (0.24 if r.randf() < 0.5 else -0.24)
		var ct := h + ph + 0.9
		g.set_mat(64, trim * 0.88, 0, 1.9)
		g.box(Vector3(cx, h * 0.3 - 0.5, -d / 2 - 0.35), Vector3(1.7, h * 0.6 + 1.4, 0.95))
		g.box(Vector3(cx, ct / 2, -d / 2 - 0.3 - j), Vector3(0.95, ct, 0.8))
		f.set_mat(55, trim, 0, 1.4)
		f.box(Vector3(cx, ct, -d / 2 - 0.3 - j), Vector3(1.2, 0.22, 1.05), Basis.IDENTITY, true)
		f.set_mat(33, Color(0.9, 0.5, 0.36), 0, 0.8)
		for q: float in [-0.22, 0.22]: f.tube([[Vector3(cx + q, ct + 0.1, -d / 2 - 0.3 - j), 0.15, 0.15], [Vector3(cx + q, ct + 0.62, -d / 2 - 0.3 - j), 0.12, 0.12]], 7)
		if s.smoke.size() < 26: s.smoke.append(g.xf * Vector3(cx, ct + 0.6, -d / 2 - 0.3 - j))
	g.set_mat(22, o.door)
	g.quad(Vector3(-0.6, 0.3, dz + 0.02), Vector3(1.2, 0, 0), Vector3(0, 2.2, 0), true)
	var dx := f.xf
	f.xf = g.xf * Transform3D(Basis.IDENTITY, Vector3(0, 0, dz))
	Kit.leaf(f, 1.2, 2.2, Color(0.62, 0.46, 0.34) * o.door, 0.3)
	f.xf = dx
	if wl in [55, 24, 23, 25]:
		f.set_mat(55, trim * 1.05, 0, 1.4)
		for x: float in [-0.78, 0.78]:
			for k in 4: f.box(Vector3(x, 0.6 + k * 0.58, dz + 0.06), Vector3(0.44 if k % 2 else 0.3, 0.55, 0.3))
		f.box(Vector3(0, 2.72, dz + 0.08), Vector3(2.0, 0.42, 0.34), Basis.IDENTITY, true)
	else:
		f.set_mat(17, wood)
		for x: float in [-0.72, 0.72]: f.box(Vector3(x, 1.4, dz + 0.06), Vector3(0.22, 2.4, 0.26))
		f.box(Vector3(0, 2.62, dz + 0.06), Vector3(1.75, 0.24, 0.3), Basis.IDENTITY, true)
	if not o.porch and r.randf() < 0.55:  # a little roof over the door
		f.set_mat(o.r, rt, 0, 1.6)
		f.box(Vector3(0, 3.0, dz + 0.45), Vector3(2.1, 0.12, 1.15), Basis(Vector3.RIGHT, 0.45), true)
		f.set_mat(17, wood)
		for x: float in [-0.85, 0.85]: f.box(Vector3(x, 2.62, dz + 0.32), Vector3(0.1, 0.1, 0.95), Basis(Vector3.RIGHT, -0.75), true)
	if up <= 0.1:
		g.set_mat(58, trim * 0.95, 0, 1.6)
		g.box(Vector3(0, 0.1, dz + 0.42), Vector3(1.8, 0.36, 0.8))
		f.set_mat(58, trim * 0.9, 0, 1.6)
		f.box(Vector3(0, 0.02, dz + 0.92), Vector3(2.1, 0.22, 0.4))
		drop = y + 0.28 - minf(s.gy.call(g.xf * Vector3(0, 0, dz + 2.0)), s.gy.call(g.xf * Vector3(0, 0, dz + 4.5)))
		if drop > 0.9:  # the house stands on a slope: a landing and a ramp down
			var run := drop * 1.6 + 1.0
			var ang := atan2(1.0, 1.6)
			g.set_mat(64, trim * 0.92)
			g.box(Vector3(0, -0.72, dz + 1.05), Vector3(2.4, 2.0, 2.1))
			g.box(Vector3(0, 0.13 - run / 3.2, dz + 2.05 + run / 2), Vector3(2.4, 0.3, run / cos(ang)), Basis(Vector3.RIGHT, ang), true)
		else: drop = 0.0
	if o.porch and not hut:
		g.set_mat(26)
		var pd := 1.05 if s.place.type == "city" else 1.5
		for x: float in [-1.0, 1.0]: g.box(Vector3(x * w * 0.46, 1.5, dz + pd), Vector3(0.18, 2.9, 0.18))
		g.set_mat(o.r, rt)
		g.box(Vector3(0, 3.0, dz + pd * 0.55), Vector3(w + 0.5, 0.14, pd + 0.6), Basis(Vector3.RIGHT, 0.2), true)
	if not hut:
		var box := r.randf() < 0.5
		for k in st:
			var wy := 1.3 + 3.1 * k
			var e: float = maxf(o.jut, 0.28 if wl == 52 and s.place.type == "city" else 0.0) if k > 0 and st > 1 else 0.0
			var ew: float = 0.0 if s.place.type == "city" else e
			for x: float in [-w * 0.32, w * 0.32]:
				window(f, Vector3(x, wy, dz + e), 0.0, o.shut)
				window(f, Vector3(x, wy, -dz - e), PI, o.shut)
				if box: _flowers(f, Vector3(x, wy - 0.16, dz + e + 0.22), r)
			if k > 0: window(f, Vector3(0, wy, dz + e), 0.0, o.shut)
			for sd: float in [-1.0, 1.0]:
				window(f, Vector3(sd * (w / 2 + 0.02 + ew), wy, 0), sd * PI / 2, o.shut)
		# the glow of the windows far away, one plain sheet each
		g.solid = false
		g.set_mat(21, Color.WHITE, -1.5)
		for k in st:
			var e: float = maxf(o.jut, 0.28 if wl == 52 and s.place.type == "city" else 0.0) if k > 0 and st > 1 else 0.0
			for x: float in [-w * 0.32, w * 0.32]:
				g.quad(Vector3(x - 0.45, 1.3 + 3.1 * k, dz + e + 0.02), Vector3(0.9, 0, 0), Vector3(0, 1.1, 0), true)
				g.quad(Vector3(x + 0.45, 1.3 + 3.1 * k, -dz - e - 0.02), Vector3(-0.9, 0, 0), Vector3(0, 1.1, 0), true)
		g.solid = true
		# what stands about by the wall
		if up <= 0.1:
			var qx := (w / 2 - 0.55) * (1.0 if r.randf() < 0.5 else -1.0)
			f.xf = g.xf * Transform3D(Basis(Vector3.UP, r.randf() * 0.5), Vector3(qx, 0, dz + 0.55))
			match r.randi() % 6:
				0: Kit.barrel(f)
				1: Kit.crate(f, 0.7)
				2:
					for i in 9:
						f.set_mat(26, Color(1.1, 1.0, 0.9), 0, 0.8)
						f.tube([[Vector3(-0.5, 0.14 + (i / 3) * 0.22, -0.2 + (i % 3) * 0.23), 0.11, 0.11], [Vector3(0.5, 0.14 + (i / 3) * 0.22, -0.2 + (i % 3) * 0.23), 0.11, 0.11]], 6)
				3:
					f.set_mat(33, Color(0.9, 0.55, 0.4), 0, 0.8)
					f.tube([[Vector3.ZERO, 0.22, 0.22], [Vector3(0, 0.45, 0), 0.33, 0.33]], 8)
					f.set_mat(0, Color(0.8, 1.15, 0.6))
					f.blob(Vector3(0, 0.72, 0), Vector3(0.4, 0.4, 0.4), int(c.x))
				4:
					f.set_mat(33, Color(0.8, 0.68, 0.5), 0, 0.9)
					for i in 3: f.blob(Vector3(-0.3 + i * 0.32, 0.26, (i % 2) * 0.12), Vector3(0.24, 0.34, 0.22), i, 0.12)
			f.xf = g.xf
	f.set_mat(30, Color(0.3, 0.3, 0.3))
	f.box(Vector3(1.05, 2.25, dz + 0.2), Vector3(0.08, 0.08, 0.4))
	g.solid = false
	g.set_mat(42, Color(1, 0.85, 0.6), -2.6, 0.4)
	g.box(Vector3(1.05, 2.0, dz + 0.36), Vector3(0.18, 0.28, 0.18))
	g.solid = true
	if kind != "home" or s.homes.size() % 5 == 0: s.lights.append([g.xf * Vector3(1.05, 2.0, dz + 0.7), Color(1, 0.68, 0.34), 9.0, true])
	if kind != "home":
		f.set_mat(17, Color(0.65, 0.5, 0.4))
		f.box(Vector3(-1.5, 2.95, dz + 0.7), Vector3(0.08, 0.08, 1.4))
		f.set_mat(30, Color(0.3, 0.3, 0.32))
		for z: float in [0.65, 1.15]: f.box(Vector3(-1.5, 2.85, dz + z), Vector3(0.03, 0.2, 0.03))
		g.solid = false
		g.set_mat(45, {"tavern": Color(0.8, 0.5, 0.15), "smith": Color(0.4, 0.4, 0.45), "shop": Color(0.25, 0.5, 0.3), "chapel": Color(0.9, 0.9, 0.8), "alchemist": Color(0.5, 0.25, 0.6), "guild": Color(0.6, 0.15, 0.15), "hall": Color(0.8, 0.62, 0.15), "forsale": Color(0.3, 0.6, 0.8)}.get(kind, Color.WHITE), 0, 0.9)
		g.box(Vector3(-1.5, 2.36, dz + 0.9), Vector3(0.07, 0.8, 0.8), Basis.IDENTITY, true)
		g.solid = true
		_emblem(f, Vector3(-1.5, 2.36, dz + 0.9), kind)
		if kind == "shop" and not hut and up <= 0.1:  # goods laid out under an awning
			g.set_mat(45, Color.from_hsv(r.randf(), 0.55, 0.6), 0, 1.0)
			g.box(Vector3(w * 0.32, 2.75, dz + 0.55), Vector3(2.0, 0.08, 1.3), Basis(Vector3.RIGHT, 0.4), true)
	var dp := g.xf * Vector3(0, 1.3, dz)
	var key := "p%d_%d" % [s.place.id, s.spots.size()]
	var outp := g.xf * Vector3(0, 0.4, dz + 1.5)
	var foot := outp if up <= 0.1 else g.xf * Vector3(0, 0.4 - up, d / 2 + 1.8 + up * 1.6 + 1.6)
	if drop > 0: foot = g.xf * Vector3(0, 0.5 - drop, dz + 3.2 + drop * 1.6)
	g.xf.origin.y -= up
	s.spots.append({"pos": dp, "label": nm, "kind": "door", "itype": kind, "key": key, "name": nm, "lv": s.place.lv, "out": outp, "yaw": yaw, "region": s.place.region})
	s.homes.append({"kind": kind, "out": foot, "key": key, "name": nm})
	if kind == "smith":
		var fx := g.xf  # the forge works in the open, at the front corner
		var fo := minf(-w / 2 + 2.3, -1.75)  # never in front of the door
		Kit.at(g, fx * Vector3(fo - 1.2, 0.0, dz + 1.0), yaw)
		Kit.anvil(g)
		s.spots.append({"pos": g.xf * Vector3(0, 1, 0.2), "label": "Use forge", "kind": "station", "st": "forge"})
		g.xf = fx * Transform3D(Basis.IDENTITY, Vector3(fo, 0.0, dz + 0.55))
		g.set_mat(64, trim * 0.8, 0, 1.6)
		g.box(Vector3(0, 0.4, 0), Vector3(0.95, 0.8, 0.8))
		g.set_mat(7, Color.WHITE, 2.4, 1.2)
		g.box(Vector3(0, 0.82, 0), Vector3(0.7, 0.08, 0.55))
		Kit.fire(g, Vector3(0, 0.85, 0), 0.5)
		s.lights.append([g.xf * Vector3(0, 1.5, 0.6), Color(1, 0.45, 0.15), 8.0, false])
		s.homes[-1].work = fx * Vector3(fo - 1.2, 0, dz + 1.9)
	g.xf = Transform3D.IDENTITY
	f.xf = Transform3D.IDENTITY
static func _timber(f: Geo, w: float, d: float, st: int, j: float, jw: float, wood: Color, r: RandomNumberGenerator) -> void:
	var x_ := r.randf() < 0.5
	for k in st:
		var e := j if k > 0 else 0.0
		var ew := jw if k > 0 else 0.0
		var y := 3.1 * k + 0.3
		for i in 4:
			var b := Basis(Vector3.UP, i * PI / 2)
			var L := (w + ew * 2) if i % 2 == 0 else (d + e * 2)
			var D := ((d / 2 + e) if i % 2 == 0 else (w / 2 + ew)) + 0.03
			f.set_mat(17, wood * r.randf_range(0.92, 1.08), 0, 1.8)
			var bay: float = w * 0.32 if i % 2 == 0 else 0.0
			for x: float in [-1.0, 1.0]:
				f.box(b * Vector3(x * 1.08, y + 1.45, D), Vector3(0.18, 2.9, 0.12), b)
				var out := L / 2 - 0.14
				var a := 1.17 if i % 2 == 0 else 1.17
				# a slanting brace beside the windows, and crossed ones beneath
				if i % 2 == 1 and out - a > 0.9:
					var ln := Vector2(out - a, 2.6).length()
					f.box(b * Vector3(x * (a + out) / 2, y + 1.4, D - 0.01), Vector3(0.16, ln, 0.1), b * Basis(Vector3.BACK, x * atan2(out - a, 2.6) * (1 if x_ else -1)))
				elif i % 2 == 0 and out - a > 0.9:
					for q: float in ([-1.0, 1.0] if x_ else [x]):
						f.box(b * Vector3(x * (a + out) / 2, y + 0.45, D - 0.01), Vector3(0.12, Vector2(out - a, 0.85).length(), 0.1), b * Basis(Vector3.BACK, q * atan2(out - a, 0.85)))
			if i == 0 and k == 0:
				for x: float in [-1.0, 1.0]: f.box(Vector3(x * (L / 2 + 1.0) / 2, y + 0.92, D), Vector3(L / 2 - 1.0, 0.16, 0.12), Basis.IDENTITY, true)
			else: f.box(b * Vector3(0, y + 0.92, D), Vector3(L, 0.16, 0.12), b, true)
			f.box(b * Vector3(0, y + 2.2, D - 0.02), Vector3(L, 0.12, 0.1), b, true) if not (i == 0 and k == 0) else null
static func _flowers(f: Geo, p: Vector3, r: RandomNumberGenerator) -> void:
	f.set_mat(17, Color(0.6, 0.48, 0.4), 0, 1.0)
	f.box(p, Vector3(1.05, 0.2, 0.24), Basis.IDENTITY, true)
	f.set_mat(0, Color(0.8, 1.2, 0.6), 0, 1.0)
	f.blob(p + Vector3(0, 0.14, 0), Vector3(0.52, 0.14, 0.15), 3, 0.25, 6, 3)
	var t := Color.from_hsv(G.pick([0.0, 0.93, 0.13, 0.6, 0.78], r), 0.75, 1.0)
	f.set_mat(45, t, 0, 1.0)
	for i in 5: f.box(p + Vector3(-0.4 + i * 0.2, 0.24 + (i % 2) * 0.06, 0.05), Vector3(0.11, 0.1, 0.11), Basis(Vector3.UP, i))
static func _emblem(f: Geo, p: Vector3, kind: String) -> void:  # what is sold here, for those who cannot read
	f.set_mat(31, Color.WHITE, 0, 0.8)
	for sd: float in [-1.0, 1.0]:
		var o := p + Vector3(sd * 0.05, 0, 0)
		match kind:
			"tavern":
				f.box(o + Vector3(0, -0.03, 0.04), Vector3(0.05, 0.36, 0.28))
				f.box(o + Vector3(0, 0, -0.18), Vector3(0.05, 0.22, 0.07))
			"smith":
				f.box(o + Vector3(0, 0.12, 0), Vector3(0.05, 0.16, 0.4))
				f.box(o + Vector3(0, -0.1, 0), Vector3(0.05, 0.4, 0.09))
			"chapel":
				f.box(o, Vector3(0.05, 0.55, 0.1))
				f.box(o + Vector3(0, 0.1, 0), Vector3(0.05, 0.1, 0.36))
			"alchemist":
				f.box(o + Vector3(0, -0.1, 0), Vector3(0.05, 0.28, 0.3))
				f.box(o + Vector3(0, 0.14, 0), Vector3(0.05, 0.22, 0.1))
			"forsale": f.box(o, Vector3(0.05, 0.12, 0.5), Basis(Vector3.RIGHT, 0.6))
			_:
				for k in 3: f.box(o + Vector3(0, -0.14 + k * 0.15, 0), Vector3(0.05, 0.1, 0.42 - k * 0.12))
static func window(g: Geo, p: Vector3, a: float, shut = null, k := 1.0) -> void:  # set in a deep frame, with bars, a sill and a beam above
	var b := Basis(Vector3.UP, a)
	g.set_mat(21, Color.WHITE, -1.5)
	g.quad(p + b * Vector3(-0.45 * k, 0, 0.03), b.x * 0.9 * k, Vector3(0, 1.1 * k, 0), true)
	g.set_mat(17, Color(0.42, 0.34, 0.3), 0, 1.4)
	for x: float in [-0.48, 0.48]: g.box(p + b * Vector3(x * k, 0.55 * k, 0.08), Vector3(0.1, 1.2 * k, 0.18), b)
	g.box(p + b * Vector3(0, 1.14 * k, 0.09), Vector3(1.16 * k, 0.14, 0.22), b, true)
	g.box(p + b * Vector3(0, -0.06, 0.12), Vector3(1.24 * k, 0.12, 0.3), b, true)
	g.box(p + b * Vector3(0, 0.55 * k, 0.05), Vector3(0.05, 1.1 * k, 0.06), b)
	g.box(p + b * Vector3(0, 0.62 * k, 0.05), Vector3(0.9 * k, 0.05, 0.06), b, true)
	if shut != null:
		g.set_mat(17, shut * 1.6, 0, 1.2)
		for x: float in [-0.76, 0.76]:
			g.box(p + b * Vector3(x * k, 0.55 * k, 0.05), Vector3(0.42 * k, 1.12 * k, 0.07), b)
			for y: float in [0.25, 0.85]: g.box(p + b * Vector3(x * k, y * k, 0.09), Vector3(0.4 * k, 0.08, 0.05), b, true)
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
static func tower(g: Geo, r: float, h: float, l: int, roof := true) -> void:
	if l == 16: l = 55
	g.set_mat(64, Color(0.85, 0.83, 0.82), 0, 2.0)
	g.cyl(Vector3(0, -2, 0), r * 1.2, r * 1.06, 3.6, 12, false)
	g.set_mat(l, Color(0.92, 0.9, 0.9), 0, 2.4)
	g.cyl(Vector3(0, 1.4, 0), r * 1.03, r, h - 1.4, 12, false)
	g.tube([[Vector3(0, h, 0), r, r], [Vector3(0, h + 0.5, 0), r * 1.22, r * 1.22], [Vector3(0, h + 1.2, 0), r * 1.22, r * 1.22]], 12)
	for y: float in [h * 0.36, h * 0.7]: g.tube([[Vector3(0, y, 0), r * 1.0, r * 1.0], [Vector3(0, y + 0.08, 0), r * 1.09, r * 1.09], [Vector3(0, y + 0.3, 0), r * 1.09, r * 1.09], [Vector3(0, y + 0.38, 0), r, r]], 12, false)
	for i in 10:
		var a := (i + 0.5) * TAU / 10
		g.box(Vector3(cos(a), 0, sin(a)) * r * 1.1 + Vector3(0, h + 1.6, 0), Vector3(0.4, 0.8, r * 0.36), Basis(Vector3.UP, -a))
		g.box(Vector3(cos(a), 0, sin(a)) * r * 1.1 + Vector3(0, h + 0.1, 0), Vector3(0.5, 0.5, 0.3), Basis(Vector3.UP, -a), true)
	if roof:
		g.set_mat(19, Color(0.7, 0.75, 0.9), 0, 2.2)
		g.tube([[Vector3(0, h + 2.6, 0), r * 1.38, r * 1.38], [Vector3(0, h + 2.6 + r * 0.7, 0), r * 0.85, r * 0.85], [Vector3(0, h + 2.6 + r * 2.2, 0), 0.05, 0.05]], 12)
		g.set_mat(31)
		g.ball(Vector3(0, h + 2.7 + r * 2.2, 0), Vector3(0.16, 0.24, 0.16), 6, 4)
		g.set_mat(26)
		for i in 5:
			var a := i * TAU / 5
			g.box(Vector3(cos(a) * r * 0.85, h + 1.9, sin(a) * r * 0.85), Vector3(0.2, 1.8, 0.2))
	for i in 4:
		var a := i * PI / 2 + 0.4
		window(g, Basis(Vector3.UP, a) * Vector3(0, h * 0.52, r * 1.0), a, null, 0.9)
static func _charred(s: Site, no: int) -> void:  # a timber house after the fire: some walls stand, some have fallen, the chimney always stays
	var g := s.g
	var f := s.d
	f.xf = g.xf
	var r := RandomNumberGenerator.new()
	r.seed = 4100 + no * 31
	var w := 7.0
	var d := 7.0
	var y0 := 0.42
	var stone := Color(0.80, 0.77, 0.74)
	var coal := Color(0.15, 0.13, 0.13)
	var plaster: Color = [Color(0.92, 0.84, 0.70), Color(0.86, 0.80, 0.72), Color(0.90, 0.74, 0.58)][no % 3]
	g.set_mat(64, stone * 0.85, 0, 2.2)
	g.box(Vector3(0, -0.55, 0), Vector3(w + 0.3, 1.9, d + 0.3))
	g.set_mat(26, Color(0.34, 0.27, 0.23), 0, 1.4)  # the floor boards, scorched in the middle
	for i in 12:
		g.set_mat(26, Color(0.42, 0.33, 0.27) * (0.45 + absf(i - 5.5) * 0.10), 0, 1.4)
		g.box(Vector3(0, y0, -d * 0.5 + (i + 0.5) * d / 12), Vector3(w - 0.5, 0.06, d / 12 - 0.02), Basis.IDENTITY, true)
	# four walls, each a row of narrow pieces with its own height
	var full := 3.1
	var post := {}
	for side in 4:
		var yaw := side * PI / 2  # 0 looks to +z: the front
		var L := w
		var n := 9
		var t := L / n
		var hs: Array[float] = []
		var low: int = [r.randi_range(5, 9), r.randi_range(0, 3), -9, r.randi_range(4, 8)][side]  # where this wall has fallen in; the back stands
		for i in n:
			var a := absf(i - low)
			hs.append(clampf(0.5 + a * 0.75 + r.randf_range(-0.25, 0.35), 0.35, full) if low >= 0 else full)
		if side == 0:
			hs[3] = full
			hs[4] = full
			hs[5] = full
		var o := g.xf
		g.xf = o * Transform3D(Basis(Vector3.UP, yaw), Vector3.ZERO)
		f.xf = g.xf
		for i in n:
			var x := -L * 0.5 + (i + 0.5) * t
			var h := hs[i]
			var gap := Vector2.ZERO  # from, to: a door or a window
			if side == 0 and i in [4]: gap = Vector2(0.0, 2.25)
			elif i in [1, 7] or side != 0 and i == 4 and side != 2: gap = Vector2(0.95, 2.05)
			for q: Vector2 in [Vector2(0, h)] if gap == Vector2.ZERO else [Vector2(0, minf(gap.x, h)), Vector2(gap.y, h)]:
				if q.y - q.x < 0.08: continue
				var cut := lerpf(q.x, q.y, 0.45)
				for k in 2:  # below the paint is still there, above it is black
					var u := Vector2(q.x, cut) if k == 0 else Vector2(cut, q.y)
					var mid := (u.x + u.y) * 0.5 / full
					var soot := clampf(1.05 - mid * 0.95 - r.randf() * 0.10 - (0.25 if gap.y > 0 and q.x > 1 else 0.0), 0.16, 1.0)
					g.set_mat(52, plaster * soot, 0, 3.1)
					g.box(Vector3(x, y0 + (u.x + u.y) * 0.5, d * 0.5 - 0.10), Vector3(t + 0.004, u.y - u.x + 0.01, 0.19), Basis.IDENTITY, true)
			if h < full - 0.1:  # a broken top: splinters and torn laths
				f.set_mat(26, coal * 1.4, 0, 0.8)
				for k in 3: f.box(Vector3(x + (k - 1) * t * 0.3, y0 + h + 0.10, d * 0.5 - 0.12), Vector3(0.07, r.randf_range(0.3, 0.75), 0.07), Basis(Vector3.BACK, r.randf_range(-0.3, 0.3)))
			# the timber frame
			f.set_mat(17, Color(0.32, 0.24, 0.20) * (0.45 if h < full else 0.75), 0, 1.0)
			if i % 2 == 0 and i > 0 and not (side == 0 and i == 4): f.box(Vector3(x - t * 0.5, y0 + h * 0.5, d * 0.5 + 0.03), Vector3(0.17, h, 0.10), Basis.IDENTITY, true)
			if h > 1.0 and not (side == 0 and i == 4): f.box(Vector3(x, y0 + 0.88, d * 0.5 + 0.03), Vector3(t, 0.14, 0.10), Basis.IDENTITY, true)
			if h >= full - 0.01:
				g.set_mat(17, coal * 1.7, 0, 1.0)
				g.box(Vector3(x, y0 + full + 0.08, d * 0.5 - 0.10), Vector3(t + 0.01, 0.24, 0.30), Basis.IDENTITY, true)
			if gap.x > 0 and h > 2.3:  # a window without glass, one shutter hanging
				f.set_mat(17, coal * 1.8, 0, 1.0)
				for e: float in [-1.0, 1.0]: f.box(Vector3(x + e * t * 0.5, y0 + 1.5, d * 0.5 + 0.05), Vector3(0.10, 1.2, 0.14), Basis.IDENTITY, true)
				f.box(Vector3(x, y0 + 2.08, d * 0.5 + 0.05), Vector3(t + 0.2, 0.12, 0.16), Basis.IDENTITY, true)
				f.box(Vector3(x - t * 0.95, y0 + 1.42, d * 0.5 + 0.10), Vector3(t * 0.8, 1.05, 0.06), Basis(Vector3.BACK, r.randf_range(-0.28, 0.12)), true)
		if side == 0:  # the doorway is whole, the door hangs open and is burnt at the top
			g.set_mat(17, Color(0.30, 0.22, 0.18), 0, 1.0)
			for e: float in [-1.0, 1.0]: g.box(Vector3(e * (t * 0.5 + 0.09), y0 + 1.12, d * 0.5 + 0.0), Vector3(0.2, 2.25, 0.36), Basis.IDENTITY, true)
			g.box(Vector3(0, y0 + 2.32, d * 0.5), Vector3(t + 0.6, 0.22, 0.40), Basis.IDENTITY, true)
			g.set_mat(64, stone, 0, 1.6)
			g.box(Vector3(0, 0.05, d * 0.5 + 0.55), Vector3(1.7, 0.5, 0.9))
			f.xf = g.xf * Transform3D(Basis(Vector3.UP, -1.9), Vector3(-t * 0.5, 0, d * 0.5 + 0.1)) * Transform3D(Basis.IDENTITY, Vector3(-t * 0.5, 0, 0))
			Kit.leaf(f, t, 2.05, Color(0.34, 0.25, 0.19), y0 + 0.03)
			f.xf = g.xf
		# corner post
		g.set_mat(17, coal * 1.8, 0, 1.0)
		var ch := maxf(hs[0], hs[1]) + r.randf_range(0.2, 0.9)
		g.box(Vector3(-L * 0.5 + 0.1, y0 + ch * 0.5, d * 0.5 - 0.08), Vector3(0.30, ch, 0.30))
		g.xf = o
	f.xf = g.xf
	# what is left of the roof over the back wall: rafters, a ridge, one piece of thatch or tile
	var ry := y0 + full + 0.2
	var pitch := 0.85
	g.set_mat(17, coal * 1.5, 0, 1.0)
	for i in 6:
		if i in [r.randi_range(1, 5), 4 if no % 2 else 9]: continue
		var x := -w * 0.5 + 0.35 + i * (w - 0.7) / 5.0
		var ln: float = [4.6, 3.0, 4.6, 2.2, 3.6, 4.2][(i + no) % 6]
		g.box(Vector3(x, ry + sin(pitch) * ln * 0.5, -d * 0.5 - 0.15 + cos(pitch) * ln * 0.5), Vector3(0.18, 0.20, ln), Basis(Vector3.RIGHT, -pitch), true)
	var rl: int = [19, 18, 19][no % 3]
	var pw := w * (0.42 if no % 2 else 0.55)
	var sx := -1.0 if no % 2 else 1.0
	for i in 5:  # it ends in ragged strips
		var ln := r.randf_range(1.5, 3.4)
		g.set_mat(rl, Color(0.42, 0.36, 0.33) * (0.55 + r.randf() * 0.35), 0, 2.0)
		g.box(Vector3(sx * (w * 0.5 + 0.2 - (i + 0.5) * pw / 5), ry + 0.18 + sin(pitch) * ln * 0.5, -d * 0.5 - 0.35 + cos(pitch) * ln * 0.5), Vector3(pw / 5 + 0.01, 0.16, ln), Basis(Vector3.RIGHT, -pitch), true)
	# the chimney
	var cx := -sx * w * 0.22
	g.set_mat(64, stone * 0.72, 0, 1.9)
	g.box(Vector3(cx, 1.4, -d * 0.5 - 0.35), Vector3(1.8, 3.6, 1.0))
	g.box(Vector3(cx, 4.4, -d * 0.5 - 0.35), Vector3(1.0, 3.4, 0.85))
	f.set_mat(55, stone * 0.6, 0, 1.4)
	f.box(Vector3(cx, 6.1, -d * 0.5 - 0.35), Vector3(1.25, 0.24, 1.1), Basis.IDENTITY, true)
	f.set_mat(51, Color(0.02, 0.018, 0.016), 0, 1.0)
	f.box(Vector3(cx, y0 + 0.55, -d * 0.5 + 0.10), Vector3(1.0, 1.0, 0.16), Basis.IDENTITY, true)
	f.set_mat(64, stone * 0.6, 0, 1.2)
	f.box(Vector3(cx, y0 + 1.16, -d * 0.5 + 0.20), Vector3(1.6, 0.18, 0.40), Basis.IDENTITY, true)
	# fallen beams, ashes and what was once a home
	g.set_mat(26, coal * 1.5, 0, 0.9)
	g.box(Vector3(sx * 1.4, y0 + 0.9, 0.2), Vector3(0.22, 0.22, 4.6), Basis(Vector3.UP, 0.5 * sx) * Basis(Vector3.RIGHT, 0.38), true)
	g.box(Vector3(-sx * 1.8, y0 + 0.25, 1.2), Vector3(3.2, 0.2, 0.22), Basis(Vector3.UP, 0.7), true)
	f.set_mat(2, Color(0.20, 0.19, 0.19), 0, 1.2)
	for i in 6: f.blob(Vector3(r.randf_range(-2.6, 2.6), y0 + 0.03, r.randf_range(-2.4, 1.6)), Vector3(r.randf_range(0.5, 1.1), r.randf_range(0.12, 0.3), r.randf_range(0.5, 1.0)), i + no * 7, 0.2)

	f.set_mat(7, Color(1.0, 0.55, 0.3), 1.6, 0.8)
	for i in 14: f.box(Vector3(r.randf_range(-2.4, 2.4), y0 + 0.10, r.randf_range(-2.2, 1.6)), Vector3(0.10, 0.05, 0.07), Basis(Vector3.UP, r.randf() * 3.0), true)
	f.set_mat(26, Color(0.26, 0.20, 0.17), 0, 0.8)
	f.box(Vector3(sx * 2.2, y0 + 0.62, 2.0), Vector3(1.3, 0.09, 0.8), Basis(Vector3.BACK, 0.22), true)  # a table with two legs left
	for e: float in [-0.5, 0.5]: f.box(Vector3(sx * 2.2 + 0.5, y0 + 0.36, 2.0 + e * 0.6), Vector3(0.09, 0.7, 0.09))
	f.box(Vector3(-sx * 2.4, y0 + 0.3, -2.2), Vector3(1.0, 0.28, 1.9), Basis.IDENTITY, true)  # a bed
	f.box(Vector3(-sx * 2.4, y0 + 0.65, -3.1), Vector3(1.0, 0.9, 0.09), Basis(Vector3.RIGHT, -0.12), true)
	f.set_mat(32, Color(0.34, 0.24, 0.20), 0, 0.8)
	f.box(Vector3(-sx * 2.4, y0 + 0.50, -2.0), Vector3(0.94, 0.12, 1.3), Basis(Vector3.BACK, 0.05), true)
	f.xf = Transform3D(g.xf.basis, g.xf * Vector3(-sx * 4.2, 0, 2.6))
	Kit.barrel(f)
	f.xf = Transform3D(g.xf.basis.rotated(Vector3.UP, 0.5), g.xf * Vector3(sx * 4.3, 0, 1.0))
	Kit.crate(f, 0.75)
	f.xf = Transform3D.IDENTITY
static func burnt(s: Site) -> void:
	s.use(s.place.pos)
	var g := s.g
	var c: Vector3 = s.place.pos
	for i in 9:
		var a := i * TAU / 9
		var q := s.ground(c + Vector3(cos(a), 0, sin(a)) * s.r.randf_range(17, 32))
		for k in 23: s.r.randf()  # everything that follows stays where it was
		Kit.at(g, q, -a - PI / 2)
		_charred(s, i)
		if i % 2 == 0:
			g.set_mat(42)
			Kit.fire(g, Vector3(0.6, 0.55, -0.8), 1.9)
			Kit.fire(g, Vector3(-1.6, 0.55, 0.4), 1.0)
			s.lights.append([g.xf * Vector3(0, 2.6, 0), Color(1, 0.45, 0.15), 17.0, false])
			s.smoke.append(g.xf * Vector3(0, 3, 0))
	g.xf = Transform3D.IDENTITY
	Kit.at(g, s.ground(c), 0.4)
	Kit.well(g)
	g.xf = Transform3D.IDENTITY
	s.spawns = []
static func castle(s: Site) -> void:
	s.use(s.place.pos)
	var g := s.g
	var c: Vector3 = s.place.pos
	var y := s.ground(c).y
	var yaw: float = s.place.get("a", 0.0)
	var base := Transform3D(Basis(Vector3.UP, yaw), Vector3(c.x, y, c.z))
	var R := 31.0
	var wl := 55
	var cr: Color = {"undead": Color(0.3, 0.5, 0.3), "pirate": Color(0.1, 0.1, 0.12), "legion": Color(0.7, 0.12, 0.12)}.get(s.place.sub, Color(0.45, 0.25, 0.15))
	# the wall has a different shape each time: how many corners, how high, what sort of towers
	R = clampf(s.place.rad - 14.0, 40.0, 62.0)
	var ws := Burg.stone(s.place.region)
	if s.place.id % 4 == 1: ws = [24, Color(0.95, 0.95, 0.9)]
	wl = ws[0]
	var wh := s.r.randf_range(7.5, 11.5)
	var n: int = [4, 6, 8, 5, 4, 7][s.place.id % 6]
	var q: Array[Vector3] = []
	var rr := minf(R / cos(PI / n), s.place.rad - 6.0)
	for i in n:
		var a := PI / 2 + (i + 0.5) * TAU / n
		q.append(Vector3(cos(a) * rr, 0, sin(a) * rr) if n != 4 or s.place.id % 12 < 6 else Vector3(signf(cos(a)) * R, 0, signf(sin(a)) * R))
	var poly := PackedVector2Array()
	for v: Vector3 in q: poly.append(Vector2(v.x, v.z))
	Burg.walls(s, base, poly, [Vector2(0, 1)], wh, ws, cr, true, s.r)
	var gz := Burg._cut(poly, Vector2(0, 1))
	Burg._way(s, base, Vector2(0, 1), 6.0, s.place.rad + 9.0, 6.0)
	s.gates.append(base * Vector3(0, 0, gz - 6))
	s.use(c)
	g = s.g
	var kind: int = (s.place.id * 7 + s.place.region * 3) % 10
	if kind == 7 and s.place.region != 0: kind = 0
	var roof: Array = [[19, Color(0.65, 0.7, 0.85)], [19, Color(1.1, 0.7, 0.6)], [18, Color(0.8, 0.7, 0.6)], [17, Color(0.5, 0.45, 0.45)], [19, Color(0.6, 0.85, 0.65)]][s.r.randi() % 5]
	var kb := base * Transform3D(Basis.IDENTITY, Vector3(0, 0, -11))
	var F := Towns.keep(s, kb, kind, s.r, wl, ws[1] * 0.96, roof[0], roof[1], cr)
	var dz := F - 11.0
	for i in 4:
		g.xf = base * Transform3D(Basis(Vector3.UP, i * 1.6), Vector3([-0.52, 0.52, -0.6, 0.58][i] * R, 0, [0.42, 0.38, 0.05, 0.1][i] * R))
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
	s.chests.append([base * Vector3(-R * 0.4, 0, R * 0.5), yaw + PI])
	s.horses = base * Transform3D(Basis(Vector3.UP, PI / 2), Vector3(-R * 0.66, 0, R * 0.22))
	Burg._stable(s, s.horses, s.r)
	for i in 3:
		Kit.at(g, base * Vector3(R * 0.55, 0, R * (0.12 + i * 0.09)), yaw - PI / 2)
		if i % 2 == 0: Burg.target(g)
		else: Burg.dummy(g)
	Kit.at(g, base * Vector3(R * 0.3, 0, R * 0.62), yaw)
	Kit.well(g)
	g.xf = Transform3D.IDENTITY
	Burg._paved(s, base, Rect2(-R * 0.42, dz + 1.0, R * 0.84, minf(gz - 6 - dz, R * 0.62)), 2, 0.05, Color(0.74, 0.76, 0.68), true)
	# the buildings of the garrison, and the work that goes on between them
	var hs := {"w": 16, "r": roof[0], "wt": ws[1], "rt": roof[1], "pitch": 0.55, "beam": false, "jut": 0.0, "round": 0.0, "porch": false, "stilt": 0.0, "horn": false, "shut": null, "door": Color.WHITE, "base": 16, "stripe": null}
	for h: Array in [[Vector3(-R * 0.62, 0, -R * 0.12), PI / 2, 9.0, 8.0, "Barracks"], [Vector3(R * 0.62, 0, -R * 0.16), -PI / 2, 8.5, 7.5, "Storehouse"], [Vector3(-R * 0.44, 0, -R * 0.6), PI / 5, 7.5, 7.5, "Bakehouse"], [Vector3(R * 0.44, 0, -R * 0.62), -PI / 5, 8.0, 8.0, "Captain's Quarters"]]:
		if not Burg.inside(poly, Vector2(h[0].x, h[0].z), 8.5): continue
		var ho: Dictionary = hs.duplicate()
		if s.r.randf() < 0.5: ho.merge({"w": 20, "wt": Color(0.95, 0.92, 0.86), "beam": true}, true)
		house(s, base * h[0], yaw + h[1], h[2], h[3], 1 + s.r.randi() % 2, ho, "home", h[4])
	for i in 6:
		Kit.at(s.d, base * Vector3([-0.3, -0.36, 0.42, 0.36, -0.2, 0.24][i] * R, 0, [0.3, 0.27, 0.34, 0.3, -0.45, -0.42][i] * R), yaw + i)
		if i % 2 == 0: Kit.crate(s.d)
		else: Kit.barrel(s.d)
	for sd: float in [-1.0, 1.0]:
		s.use(c)
		Kit.at(g, base * Vector3(sd * 4.2, 0, gz - 14), yaw)
		g.set_mat(26)
		g.box(Vector3(0, 2.4, 0), Vector3(0.16, 5.0, 0.16))
		g.xf = g.xf * Transform3D(Basis.IDENTITY, Vector3(0, 4.8, 0.1))
		Kit.banner(g, cr, 3.0)
	g.xf = Transform3D.IDENTITY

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
			g.blob(Vector3(0, 1.2, -4.4), Vector3(8, 6, 4.9), p.id, 0.07, 18, 10)
			for i in 9:  # loose rock at its foot, so the hill does not just stop
				var a := PI * (0.02 + i * 0.245)
				var z := s.r.randf_range(0.7, 1.5)
				if absf(cos(a) * 8.2) < 2.8 and sin(a) < 0: continue
				g.blob(Vector3(cos(a) * 8.2, 0.2, -4.4 + sin(a) * -5.8), Vector3(z * 1.3, z, z * 1.1), p.id + i, 0.16, 9, 6)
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
				g.blob(Vector3(cos(a) * 3.6, sin(a) * 3.2 + 0.4, 0), Vector3(2.4, 2.2, 3), p.id + i, 0.1, 13, 8)
				g.blob(Vector3(cos(a) * 3.0, sin(a) * 2.4, -4), Vector3(4, 3.8, 3.5), p.id + 9 + i, 0.09, 15, 8)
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
	s.use(s.place.pos)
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
	s.use(s.place.pos)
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
	s.use(s.place.pos)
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
	s.use(s.place.pos)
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
