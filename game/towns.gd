class_name Towns
# What makes every town, city and castle its own: the plan of the streets, how the houses are built, the monument in the middle and the keep.
const PLAN := ["rings", "grid", "streets", "scatter", "crescent", "spiral", "yards"]
const CITY := {0: ["streets", 7], 1: ["scatter", 3], 2: ["yards", 4], 3: ["rings", 0], 4: ["grid", 6], 5: ["crescent", 8], 7: ["streets", 9], 8: ["grid", 5], 9: ["yards", 2]}  # plan, kind of keep
const MON := ["well", "statue", "fountain", "obelisk", "bonfire", "clock", "cross", "stones", "bell"]
static func style(p: Dictionary, r: RandomNumberGenerator) -> Dictionary:
	var rg: int = p.region
	var b: Array = Sites.STY[rg]
	var o := {"w": b[0], "r": b[1], "wt": b[2], "rt": b[3], "pitch": 0.62 if b[1] == 18 else 0.5, "beam": true, "jut": 0.0, "round": 0.0, "porch": false, "stilt": 0.0, "horn": false, "shut": null, "door": Color.WHITE, "base": 16, "stripe": null}
	var k: int = p.id % 6 if p.type == "town" else -1
	# each land has its own ways, each town picks its own from them
	match rg if k >= 0 else -1:
		0: o.merge([{"pitch": 1.0, "horn": true}, {"w": 17, "wt": Color(0.75, 0.7, 0.68), "pitch": 1.15, "horn": true}, {"round": 0.5, "r": 33, "rt": Color(0.6, 0.5, 0.45)}, {"pitch": 0.8, "rt": Color(0.9, 0.95, 1.05), "r": 4}, {"w": 26, "wt": Color(1.2, 1.1, 1.05), "pitch": 0.9, "porch": true}, {"pitch": 0.7, "shut": Color(0.3, 0.45, 0.7)}][k], true)
		1: o.merge([{"round": 1.0}, {"pitch": 1.1, "rt": Color(0.45, 0.8, 0.4)}, {"stilt": 1.2, "porch": true}, {"w": 26, "wt": Color(1.3, 1.25, 1.0), "pitch": 1.3, "horn": true}, {"round": 0.4, "rt": Color(0.95, 0.75, 0.35)}, {"w": 20, "wt": Color(0.85, 1.0, 0.8), "pitch": 0.9, "porch": true}][k], true)
		2: o.merge([{"stilt": 1.6, "porch": true}, {"round": 1.0, "stilt": 0.6}, {"stilt": 1.0, "w": 26, "wt": Color(1.1, 1.05, 0.85)}, {"round": 0.6, "rt": Color(0.5, 0.65, 0.4)}, {"stilt": 1.3, "pitch": 0.95}, {"w": 33, "wt": Color(0.62, 0.55, 0.42), "r": 18, "stilt": 0.7}][k], true)
		3: o.merge([{"jut": 0.35}, {"rt": Color(0.75, 0.85, 1.25), "shut": Color(0.2, 0.4, 0.6)}, {"r": 18, "rt": Color(1.1, 1.0, 0.8), "pitch": 0.75}, {"w": 16, "wt": Color(1.1, 1.05, 0.95), "beam": false}, {"wt": Color(1.12, 0.92, 0.75), "jut": 0.5}, {"w": 17, "wt": Color(1.2, 1.05, 0.9), "rt": Color(0.6, 1.0, 0.7), "porch": true}][k], true)
		4: o.merge([{"beam": false, "pitch": 0.2}, {"round": 0.7, "r": 25, "rt": Color(0.9, 0.6, 0.5)}, {"pitch": 0.9, "rt": Color(0.7, 0.25, 0.2), "r": 19}, {"beam": false, "pitch": 0.3, "stripe": Color(0.8, 0.3, 0.1)}, {"w": 16, "wt": Color(0.55, 0.45, 0.45)}, {"pitch": 1.2, "horn": true}][k], true)
		5: o.merge([{"wt": Color(0.75, 0.95, 1.15)}, {"wt": Color(1.25, 0.8, 0.7), "stilt": 0.8}, {"w": 23, "wt": Color(1.1, 1.1, 1.1), "r": 19, "rt": Color(0.55, 0.85, 1.35), "beam": false}, {"wt": Color(1.2, 1.15, 0.7), "porch": true}, {"stilt": 1.4, "porch": true, "wt": Color(0.8, 1.1, 0.95)}, {"round": 0.4, "w": 23, "beam": false}][k], true)
		7: o.merge([{"pitch": 1.0}, {"w": 20, "wt": Color(0.7, 0.66, 0.62)}, {"w": 26, "wt": Color(0.85, 0.8, 0.8), "pitch": 1.2}, {"round": 0.5}, {"w": 16, "wt": Color(0.75, 0.72, 0.72), "beam": false, "pitch": 0.35}, {"r": 19, "rt": Color(0.6, 0.55, 0.65), "jut": 0.4}][k], true)
		8: o.merge([{"rt": Color(1.2, 0.95, 0.4)}, {"w": 20, "wt": Color(1.1, 1.0, 0.75), "r": 18, "rt": Color(1.2, 1.05, 0.7)}, {"beam": false, "stripe": Color(0.8, 0.62, 0.15)}, {"round": 0.5, "rt": Color(0.9, 0.5, 0.35)}, {"w": 16, "wt": Color(1.3, 1.15, 0.9), "rt": Color(1.1, 0.6, 0.45)}, {"jut": 0.45, "rt": Color(0.5, 0.9, 0.75)}][k], true)
		9: o.merge([{"round": 1.0}, {"pitch": 0.9, "horn": true}, {"w": 33, "wt": Color(0.75, 0.6, 0.5), "r": 33}, {"w": 26, "wt": Color(1, 0.9, 0.85), "pitch": 1.1, "horn": true, "porch": true}, {"round": 0.6, "rt": Color(0.45, 0.5, 0.65)}, {"r": 18, "pitch": 0.8}][k], true)
	if k < 0:  # the great cities
		o.merge({0: {"pitch": 1.0, "horn": true}, 1: {"w": 26, "wt": Color(1.4, 1.35, 1.1), "pitch": 1.25, "round": 0.25, "horn": true}, 2: {"stilt": 1.2, "porch": true, "round": 0.3}, 3: {"jut": 0.4, "shut": Color(0.6, 0.16, 0.14)}, 4: {"beam": false, "pitch": 0.35, "stripe": Color(0.9, 0.35, 0.1)}, 5: {"wt": Color(0.85, 1.05, 1.2), "porch": true, "shut": Color(0.15, 0.4, 0.55)}, 7: {"pitch": 0.9, "beam": false}, 8: {"beam": false, "stripe": Color(0.85, 0.65, 0.2), "rt": Color(0.55, 0.72, 1.15)}, 9: {"round": 0.35, "horn": true, "pitch": 0.9}}.get(rg, {}), true)
	o.door = G.pick([Color.WHITE, Color(0.7, 0.9, 1.3), Color(1.3, 0.7, 0.6), Color(0.7, 1.2, 0.75), Color(1.3, 1.1, 0.6)], r)
	if o.shut == null and r.randf() < 0.5: o.shut = G.pick([Color(0.25, 0.45, 0.3), Color(0.5, 0.2, 0.18), Color(0.25, 0.35, 0.55), Color(0.6, 0.5, 0.25)], r)
	return o
# where houses may stand: [offset from the middle, facing], the best places first
static func slots(plan: String, R: float, a0: float, gates: Array[float], keep: Vector3, kr: float, inner: float, r: RandomNumberGenerator) -> Array:
	var c: Array = []
	var put := func(p: Vector3, f: Vector3) -> void: c.append([p, atan2(f.x, f.z)])
	var ring := func(rr: float, gap: float, from := 0.0, to := TAU) -> void:
		var n := int((to - from) * rr / gap)
		for i in n:
			var a := a0 + from + (i + 0.5) * (to - from) / n
			var d := Vector3(cos(a), 0, sin(a))
			put.call(d * rr, -d)
	match plan:
		"rings":
			var rr := inner + 4
			while rr < R:
				ring.call(rr, 14.0)
				rr += 21.0
		"grid":
			var n := int(R / 14) + 1
			for j in range(-n, n + 1):
				for i in range(-n, n + 1):
					var z := j * 13.0 + (3.0 if posmod(j, 2) == 0 else -3.0)
					put.call(Vector3(i * 14.0 + 7, 0, z).rotated(Vector3.UP, -a0), Vector3(0, 0, -1 if posmod(j, 2) == 0 else 1).rotated(Vector3.UP, -a0))
		"streets":
			for ga in gates + ([a0 + PI / 3, a0 + PI] if gates.size() == 3 else [a0 + PI / 2, a0 - PI / 2]):
				var d := Vector3(cos(ga), 0, sin(ga))
				var s := Vector3(-d.z, 0, d.x)
				var t := inner + 2
				while t < R:
					for sd: float in [-1.0, 1.0]: put.call(d * t + s * sd * 11.5, -s * sd)
					t += 12.5
			ring.call(R * 0.66, 15.0)
			ring.call(R * 0.93, 15.0)
		"scatter":
			for i in 700:
				var a := r.randf() * TAU
				var q := Vector3(cos(a), 0, sin(a)) * sqrt(r.randf()) * R
				put.call(q, (-q.normalized()).rotated(Vector3.UP, r.randf_range(-0.9, 0.9)))
		"crescent":
			var rr := inner + 3
			while rr < R:
				ring.call(rr, 13.0, -0.4, PI + 0.4)
				rr += 17.0
			ring.call(R * 0.9, 24.0, PI + 0.5, TAU - 0.5)
		"spiral":
			var a := 0.0
			var rr := inner + 2
			while rr < R:
				var d := Vector3(cos(a0 + a), 0, sin(a0 + a))
				put.call(d * rr, -d)
				a += 13.5 / rr
				rr += 13.5 / rr * 3.1
		"yards":
			for i in 26:
				var a := a0 + i * 2.39996
				var m := Vector3(cos(a), 0, sin(a)) * (inner + 14 + (R - inner - 14) * sqrt(i / 26.0))
				var n := r.randi_range(4, 6)
				var t0 := r.randf() * TAU
				for k in n:
					var d := Vector3(cos(t0 + k * TAU / n), 0, sin(t0 + k * TAU / n))
					put.call(m + d * 11.5, -d)
	var o: Array = []
	if plan not in ["scatter", "yards"]: c.sort_custom(func(x: Array, y: Array) -> bool: return x[0].length_squared() < y[0].length_squared())
	for q: Array in c:
		var p: Vector3 = q[0]
		var l := p.length()
		if l < inner or l > R or p.distance_to(keep) < kr: continue
		var ok := true
		for ga in gates:
			var d := Vector3(cos(ga), 0, sin(ga))
			if p.dot(d) > 0 and absf(p.x * d.z - p.z * d.x) < 9.0: ok = false
		if keep != Vector3.ZERO and p.dot(keep) > 0 and l < keep.length() and absf(p.x * keep.z - p.z * keep.x) / keep.length() < 8.0: ok = false  # the way to the keep
		for e: Array in o:
			if e[0].distance_to(p) < 11.6: ok = false
			# and nobody builds right in front of another's door
			if ok and (e[0] + Vector3(sin(e[1]), 0, cos(e[1])) * 8.0).distance_to(p) < 7.5: ok = false
			if ok and (p + Vector3(sin(q[1]), 0, cos(q[1])) * 8.0).distance_to(e[0]) < 7.5: ok = false
		if ok: o.append(q)
	return o
static func monument(g: Geo, k: String, cr: Color, wl: int, s: Site) -> void:
	match k:
		"well": Kit.well(g)
		"statue": Kit.statue(g, wl, 1.3)
		"fountain":
			g.set_mat(wl, Color.WHITE, 0, 1.6)
			g.cyl(Vector3.ZERO, 2.1, 2.1, 0.7, 10)
			g.set_mat(12, Color(0.5, 0.75, 0.95), 0.15)
			g.cyl(Vector3(0, 0.62, 0), 1.85, 1.85, 0.12, 10)
			g.set_mat(wl)
			g.tube([[Vector3(0, 0.6, 0), 0.4, 0.4], [Vector3(0, 1.9, 0), 0.25, 0.25], [Vector3(0, 2.1, 0), 1.0, 1.0], [Vector3(0, 2.3, 0), 1.0, 1.0]], 8)
		"obelisk":
			g.set_mat(wl)
			g.box(Vector3(0, 0.4, 0), Vector3(2.6, 0.8, 2.6))
			g.tube([[Vector3(0, 0.8, 0), 0.95, 0.95], [Vector3(0, 7.4, 0), 0.55, 0.55], [Vector3(0, 8.4, 0), 0.02, 0.02]], 4)
			g.set_mat(31, Color.WHITE, 0.2)
			g.box(Vector3(0, 5.6, 0), Vector3(1.3, 0.25, 1.3), Basis(Vector3.UP, PI / 4))
		"bonfire":
			Kit.campfire(g, 2.0)
			s.lights.append([g.xf * Vector3(0, 2, 0), Color(1, 0.55, 0.22), 18.0, false])
		"clock":
			g.set_mat(wl, Color.WHITE, 0, 2.4)
			g.box(Vector3(0, 4.5, 0), Vector3(2.4, 9, 2.4))
			for i in 4:
				var b := Basis(Vector3.UP, i * PI / 2)
				g.set_mat(39, Color.WHITE, -0.6)
				g.box(b * Vector3(0, 7.6, 1.22), Vector3(1.5, 1.5, 0.08), b)
				g.set_mat(26)
				g.box(b * Vector3(0, 7.9, 1.3), Vector3(0.1, 0.7, 0.05), b)
				g.box(b * Vector3(0.22, 7.6, 1.3), Vector3(0.5, 0.1, 0.05), b)
			g.set_mat(19, cr.lightened(0.3))
			g.tube([[Vector3(0, 9, 0), 2.1, 2.1], [Vector3(0, 12.4, 0), 0.03, 0.03]], 4, true, 0.5)
		"cross":
			g.set_mat(wl)
			for i in 3: g.box(Vector3(0, 0.2 + i * 0.35, 0), Vector3(3.4 - i * 0.9, 0.4, 3.4 - i * 0.9))
			g.cyl(Vector3(0, 1.0, 0), 0.25, 0.2, 3.6, 6)
			g.box(Vector3(0, 3.9, 0), Vector3(1.5, 0.28, 0.28), Basis.IDENTITY, true)
		"stones":
			g.set_mat(3, Color.WHITE, 0, 2)
			for i in 6:
				var a := i * TAU / 6
				g.box(Vector3(cos(a) * 1.9, 1.3, sin(a) * 1.9), Vector3(0.7, 2.6 + (i % 3) * 0.5, 0.5), Basis(Vector3.UP, -a) * Basis(Vector3.BACK, 0.08))
		"bell":
			g.set_mat(26)
			for x: float in [-1.4, 1.4]: g.box(Vector3(x, 2, 0), Vector3(0.3, 4.2, 0.3))
			g.box(Vector3(0, 4.0, 0), Vector3(3.4, 0.3, 0.35), Basis.IDENTITY, true)
			g.set_mat(31)
			g.tube([[Vector3(0, 2.3, 0), 0.85, 0.85], [Vector3(0, 2.7, 0), 0.6, 0.6], [Vector3(0, 3.6, 0), 0.4, 0.4], [Vector3(0, 3.8, 0), 0.05, 0.05]], 9)
static func landmark(g: Geo, rg: int, wl: int, cr: Color, s: Site) -> void:  # something tall to know a town by from far away
	match rg:
		3, 8:  # windmill
			g.set_mat(wl if rg == 8 else 20, Color.WHITE, 0, 2.6)
			g.cyl(Vector3(0, -1, 0), 3.4, 2.3, 10, 8, false)
			g.set_mat(18)
			g.tube([[Vector3(0, 8.8, 0), 2.9, 2.9], [Vector3(0, 11.8, 0), 0.05, 0.05]], 8)
			for i in 3: Sites.window(g, Basis(Vector3.UP, i * 2.0 + 0.9) * Vector3(0, 3.6 + i * 1.6, 2.86 - i * 0.18), i * 2.0 + 0.9)
			g.set_mat(22)
			g.quad(Vector3(-0.6, 0.1, 3.42), Vector3(1.2, 0, 0), Vector3(0, 2.3, -0.24), true)
			g.set_mat(55, Color(0.95, 0.93, 0.9), 0, 1.4)
			for x: float in [-0.8, 0.8]: g.box(Vector3(x, 1.2, 3.36), Vector3(0.34, 2.5, 0.4))
			g.box(Vector3(0, 2.55, 3.3), Vector3(2.0, 0.36, 0.45), Basis.IDENTITY, true)
			s.sails.append([g.xf * Transform3D(Basis.IDENTITY, Vector3(0, 8.6, 3.5)), Color(0.95, 0.92, 0.85)])
		5:  # lighthouse
			for i in 4:
				g.set_mat(23, Color.WHITE if i % 2 == 0 else Color(0.85, 0.25, 0.2))
				g.cyl(Vector3(0, i * 4.0 - (1 if i == 0 else 0), 0), 2.6 - i * 0.3, 2.3 - i * 0.3, 4.0 + (1 if i == 0 else 0), 9, false)
			g.set_mat(42, Color(1, 0.9, 0.6), -3.0)
			g.cyl(Vector3(0, 16, 0), 1.1, 1.1, 1.5, 8)
			g.set_mat(19, cr)
			g.tube([[Vector3(0, 17.5, 0), 1.8, 1.8], [Vector3(0, 19.5, 0), 0.05, 0.05]], 8)
			s.lights.append([g.xf * Vector3(0, 17, 0), Color(1, 0.85, 0.5), 40.0, true])
		1:  # a great old tree with lamps
			g.set_mat(1, Color(1.3, 1.1, 0.9))
			g.tube([[Vector3(0, -1, 0), 2.4, 2.4], [Vector3(0, 2, 0), 1.4, 1.4], [Vector3(0.5, 9, 0), 1.0, 1.0], [Vector3(0.2, 13, 0), 0.4, 0.4]], 8)
			g.set_mat(0, Color(0.8, 1.15, 0.7))
			for i in 6:
				var a := i * TAU / 6
				g.blob(Vector3(cos(a) * 4, 11.5 + (i % 3), sin(a) * 4), Vector3(3.8, 2.4, 3.8), i)
				s.lights.append([g.xf * (Vector3(cos(a) * 3, 8, sin(a) * 3)), Color(0.6, 1, 0.6), 12.0, true])
			g.blob(Vector3(0, 14, 0), Vector3(4.6, 3, 4.6), 7)
		2, 7:  # a crooked watchtower on legs
			g.set_mat(26)
			for x: float in [-1.5, 1.5]:
				for z: float in [-1.5, 1.5]: g.box(Vector3(x, 4.5, z), Vector3(0.35, 11, 0.35), Basis(Vector3.BACK, x * -0.03))
			g.set_mat(17)
			g.box(Vector3(0, 9.4, 0), Vector3(4.4, 0.3, 4.4), Basis.IDENTITY, true)
			for i in 4:
				var b := Basis(Vector3.UP, i * PI / 2)
				g.box(b * Vector3(0, 10, 2.1), Vector3(4.4, 1.0, 0.15), b, true)
			g.set_mat(18)
			g.tube([[Vector3(0, 12.2, 0), 3.4, 3.4], [Vector3(0, 14.4, 0), 0.05, 0.05]], 4, true, 0.5)
		4:  # great smelter
			g.set_mat(25, Color(1.2, 1.1, 1.1))
			g.cyl(Vector3(0, -1, 0), 3.2, 1.6, 13, 8, false)
			g.set_mat(7, Color.WHITE, 1.0)
			g.box(Vector3(0, 1.1, 2.9), Vector3(1.8, 1.8, 0.7))
			s.smoke.append(g.xf * Vector3(0, 12.5, 0))
			s.lights.append([g.xf * Vector3(0, 2, 4.4), Color(1, 0.4, 0.12), 16.0, false])
		_:  # carved poles in a ring
			for i in 5:
				var a := i * TAU / 5
				var q := Vector3(cos(a), 0, sin(a)) * 3.0
				g.set_mat(26, Color(1.2, 1.1, 1.0))
				g.cyl(q, 0.42, 0.3, 6.0 + (i % 2) * 2.0, 6)
				g.set_mat(45, cr.lightened(0.15 * (i % 3)))
				g.box(q + Vector3(0, 4.4, 0), Vector3(1.8, 0.35, 0.35), Basis(Vector3.UP, -a), true)
				g.set_mat(34)
				g.ball(q + Vector3(0, 6.3 + (i % 2) * 2.0, 0), Vector3(0.45, 0.5, 0.45), 6, 4)
static func _door(g: Geo, z: float, w: float, cr: Color, wl: int, bh := 6.6) -> void:
	g.set_mat(22)
	g.quad(Vector3(-1.6, 0, z + 0.07), Vector3(3.2, 0, 0), Vector3(0, 4.2, 0), true)
	var o0 := g.xf
	g.solid = false
	g.xf = o0 * Transform3D(Basis.IDENTITY, Vector3(0, 0, z + 0.07))
	Kit.leaf(g, 3.2, 4.3)
	for x: float in [-1.0, 1.0]:
		g.xf = o0 * Transform3D(Basis.IDENTITY, Vector3(x * 2.0, 2.6, z + 0.72))
		Kit.torch(g)
	g.xf = o0
	g.solid = true
	g.set_mat(wl, Color(0.7, 0.7, 0.7))
	for x: float in [-2.0, 2.0]: g.box(Vector3(x, 2.4, z + 0.3), Vector3(0.8, 4.8, 0.8))
	g.box(Vector3(0, 4.9, z + 0.3), Vector3(4.8, 0.8, 0.9), Basis.IDENTITY, true)
	var o := g.xf
	for x: float in [-w, w]:
		g.xf = o * Transform3D(Basis.IDENTITY, Vector3(x, bh, z + 0.05))
		Kit.banner(g, cr, 4)
	g.xf = o
static func _wins(g: Geo, z: float, w: float, h: float, n: int, rows: int) -> void:
	for j in rows:
		for i in n:
			var x := (i - (n - 1) * 0.5) * w / maxf(1, n - 1)
			if j == 0 and absf(x) < 3.0: continue
			Sites.window(g, Vector3(x, h + j * 4.6, z + 0.02), 0)
# ten kinds of keep, and no two of a kind alike.  The middle of the keep is at the middle, the door looks along +z.  Gives back where the door is.
static func keep(s: Site, base: Transform3D, kind: int, r: RandomNumberGenerator, wl: int, wt: Color, rl: int, rt: Color, cr: Color, k := 1.0) -> float:
	var g := s.g
	if wl == 16: wl = 55
	var w := r.randf_range(19, 25) * k
	var d := r.randf_range(16, 20) * k
	var h := r.randf_range(12, 18) * k
	var F := d / 2
	var T := func(x: float, z: float, y := 0.0) -> void: g.xf = base * Transform3D(Basis.IDENTITY, Vector3(x, y, z))
	g.xf = base
	g.set_mat(wl, wt, 0, 2.6)
	match kind:
		0:  # a square block with four towers
			g.box(Vector3(0, h / 2 - 1, 0), Vector3(w, h + 2, d))
			g.box(Vector3(0, h + 3, 0), Vector3(w * 0.64, 8, d * 0.66))
			g.set_mat(rl, rt)
			g.gable(Vector3(0, h + 7, 0), w * 0.64, d * 0.66, 6 * k, 0.8, wl, wt)
			var tr := r.randf_range(2.2, 3.2)
			for x: float in [-1.0, 1.0]:
				for z: float in [-1.0, 1.0]:
					T.call(x * w / 2, z * d / 2)
					Sites.tower(g, tr, h + r.randf_range(1, 5), wl)
			F += 0.6
			_wins_at(g, base, d / 2, w * 0.72, 6.5, 4, int(h / 5))
		1:  # one enormous round tower with ribs
			var R := w * 0.52
			g.cyl(Vector3(0, -2, 0), R * 1.06, R, h * 1.15 + 2, 16, false)
			g.tube([[Vector3(0, h * 1.15, 0), R, R], [Vector3(0, h * 1.15 + 1, 0), R * 1.12, R * 1.12], [Vector3(0, h * 1.15 + 2, 0), R * 1.12, R * 1.12]], 16)
			g.cyl(Vector3(0, h * 1.15 + 2, 0), R * 0.7, R * 0.66, h * 0.4, 12, false)
			var ribs := r.randi_range(5, 8)
			for i in ribs:
				var a := (i + 0.5) * TAU / ribs + PI / 2
				g.box(Vector3(cos(a), 0, sin(a)) * R + Vector3(0, h * 0.4, 0), Vector3(2.4, h * 0.85, 1.4), Basis(Vector3.UP, -a))
			g.set_mat(rl, rt)
			g.tube([[Vector3(0, h * 1.55 + 2, 0), R * 0.85, R * 0.85], [Vector3(0, h * 1.55 + 2 + R * 1.1, 0), 0.05, 0.05]], 12)
			F = R + 1.0
			g.set_mat(wl, wt)
			g.box(Vector3(0, 3, R - 0.7), Vector3(8, 8, 3.2))
		2:  # a mead hall: three long roofs, one over the other
			w *= 0.8
			d *= 1.45
			F = d / 2
			g.box(Vector3(0, 3, 0), Vector3(w, 8, d))
			g.set_mat(rl, rt)
			g.gable(Vector3(0, 7, 0), w, d, w * 0.55, 1.4, wl, wt)
			for i in 2:
				g.set_mat(wl, wt)
				var q := 0.62 - i * 0.25
				g.box(Vector3(0, 9.5 + i * 4.4, 0), Vector3(w * q, 5, d * (0.7 - i * 0.22)))
				g.set_mat(rl, rt)
				g.gable(Vector3(0, 12 + i * 4.4, 0), w * q, d * (0.7 - i * 0.22), w * 0.38, 1.1, wl, wt)
			g.set_mat(26)
			for z: float in [-1.0, 1.0]:
				for x: float in [-1.0, 1.0]: g.box(Vector3(x * 1.6, 7 + w * 0.6, z * (F + 1.4)), Vector3(0.35, 5.5, 0.35), Basis(Vector3.BACK, x * -0.7), true)
			for i in 5:
				for x: float in [-1.0, 1.0]: g.box(Vector3(x * (w / 2 + 1.2), 3, (i - 2) * d * 0.21), Vector3(0.5, 7, 0.5), Basis(Vector3.BACK, x * 0.25))
		3:  # a living tower: tall, thin, with rooms growing out of the sides
			var R := w * 0.32
			g.tube([[Vector3(0, -2, 0), R * 1.5, R * 1.5], [Vector3(0, 5, 0), R, R], [Vector3(0, h * 1.3, 0), R * 0.9, R * 0.9], [Vector3(0, h * 1.9, 0), R * 0.6, R * 0.6]], 10)
			for i in 6:
				var a := i * 1.9 + 0.6
				var y := 6.0 + i * h * 0.24
				var q := Vector3(cos(a), 0, sin(a)) * (R + 1.4)
				g.set_mat(wl, wt, 0, 2.6)
				g.cyl(q + Vector3(0, y, 0), 1.4, 2.6, 4.5, 8)
				g.set_mat(rl, rt)
				g.tube([[q + Vector3(0, y + 4.5, 0), 3.3, 3.3], [q + Vector3(0, y + 8.5, 0), 0.05, 0.05]], 8)
				g.set_mat(21, Color.WHITE, -1.5)
				for j in 3:
					var b := Basis(Vector3.UP, -a + PI / 2 + (j - 1) * 0.8)
					g.quad(q + Vector3(0, y + 1.6, 0) + b * Vector3(-0.4, 0, 2.35), b.x * 0.8, Vector3(0, 1.4, 0), true)
			g.set_mat(rl, rt)
			g.tube([[Vector3(0, h * 1.9, 0), R * 1.1, R * 1.1], [Vector3(0, h * 1.9 + 9, 0), 0.05, 0.05]], 10)
			g.set_mat(wl, wt)
			F = R * 1.5 + 2.2
			g.box(Vector3(0, 2.6, F - 2.4), Vector3(8, 7.5, 4.8))
		4:  # steps, one on top of the other
			var n := r.randi_range(4, 6)
			for i in n: g.box(Vector3(0, i * 3.6 + 1, -i * 0.4), Vector3(w * 1.25 * (1 - i * 0.15), 5.2, d * 1.25 * (1 - i * 0.15)))
			F = d * 1.25 / 2
			var y := n * 3.6
			for x: float in [-1.0, 1.0]:
				T.call(x * w * 0.18, -1.5, y)
				Kit.pillar(g, 6, 0.6, wl)
			T.call(0, -n * 0.4 - 0.5, y)
			g.set_mat(rl, rt)
			g.tube([[Vector3(0, 6, 0), w * 0.42, w * 0.42], [Vector3(0, 10, 0), 0.05, 0.05]], 4, true, 0.5)
			Kit.fire(g, Vector3(0, 0.4, 0), 2.6)
			s.lights.append([g.xf * Vector3(0, 3, 0), Color(1, 0.6, 0.3), 26.0, true])
			for i in 4:
				T.call([-1, 1, -1, 1][i] * w * 0.55, F - 1.2 - (i / 2) * d, 3.4)
				Kit.spike(g, 5, 0.8, wl)
			T.call(0, 0)
			g.set_mat(wl, wt)
		5:  # a palace: columns and a dome
			g.box(Vector3(0, -0.8, 0), Vector3(w * 1.3, 2.0, d * 1.3))
			g.box(Vector3(0, h * 0.35, -1), Vector3(w, h * 0.7 + 1, d))
			F = d / 2 - 1 + 0.02
			for i in 6:
				var x: float = (-1.0 if i < 3 else 1.0) * (2.7 + [2, 1, 0, 0, 1, 2][i] * maxf(1.6, (w * 0.56 - 2.7) / 2))
				T.call(x, d * 0.62, 0.2)
				Kit.pillar(g, h * 0.7, 0.7, wl)
			T.call(0, 0)
			g.set_mat(wl, wt)
			g.box(Vector3(0, h * 0.7 + 1.1, d * 0.05), Vector3(w * 1.16, 1.4, d * 1.24), Basis.IDENTITY, true)
			g.cyl(Vector3(0, h * 0.7 + 1.8, 0), w * 0.3, w * 0.3, 3.5, 14, false)
			g.set_mat(31 if r.randf() < 0.6 else rl, Color.WHITE if r.randf() < 0.6 else rt)
			var D := w * 0.33
			g.tube([[Vector3(0, h * 0.7 + 5.3, 0), D, D], [Vector3(0, h * 0.7 + 5.3 + D * 0.5, 0), D * 0.87, D * 0.87], [Vector3(0, h * 0.7 + 5.3 + D * 0.87, 0), D * 0.5, D * 0.5], [Vector3(0, h * 0.7 + 5.3 + D, 0), 0.15, 0.15], [Vector3(0, h * 0.7 + 8.5 + D, 0), 0.04, 0.04]], 14)
			for x: float in [-1.0, 1.0]:
				T.call(x * w * 0.5, -d * 0.4)
				Sites.tower(g, 2.2, h * 1.15, wl)
		6:  # two towers and a bridge between them
			var x0 := w * 0.36
			for x: float in [-1.0, 1.0]:
				T.call(x * x0, 0)
				g.set_mat(wl, wt, 0, 2.6)
				g.tube([[Vector3(0, -2, 0), 6.4 * k, 6.4 * k], [Vector3(0, h * (1.5 if x > 0 else 1.2), 0), 4.6 * k, 4.6 * k], [Vector3(0, h * (1.5 if x > 0 else 1.2) + 1.6, 0), 5.8 * k, 5.8 * k]], 4 if r.randf() < 0.5 else 6, true, 0.5)
				g.set_mat(rl, rt)
				g.tube([[Vector3(0, h * (1.5 if x > 0 else 1.2) + 1.6, 0), 4.2 * k, 4.2 * k], [Vector3(0, h * (1.5 if x > 0 else 1.2) + 10, 0), 0.05, 0.05]], 4, true, 0.5)
				for i in 4:
					g.set_mat(42, Color(1, 0.5, 0.2), -1.6)
					g.box(Vector3(0, 6 + i * 3.4, 5.2 * k), Vector3(0.7, 1.7, 1.2))
			T.call(0, 0)
			g.set_mat(wl, wt, 0, 2.6)
			g.box(Vector3(0, 4, 0), Vector3(w * 0.7, 10, d * 0.6))
			g.box(Vector3(0, h * 0.95, 0), Vector3(w * 0.7, 3.4, 4), Basis.IDENTITY, true)
			F = d * 0.3
		7:  # a ship turned over: ribs and a long curved roof, for the north
			d *= 1.35
			F = d / 2
			g.box(Vector3(0, 2.4, 0), Vector3(w * 0.8, 7, d))
			g.set_mat(rl, rt)
			for i in 9:
				var z0 := -F - 2 + i * (d + 4) / 9
				var z1 := z0 + (d + 4) / 9
				var y0 := 5.6 + pow(absf(i - 4.5) / 4.5, 2.0) * 3.6
				var y1 := 5.6 + pow(absf(i + 1 - 4.5) / 4.5, 2.0) * 3.6
				for x: float in [-1.0, 1.0]:
					for l: Array in [[0.5, 0.0, 0.42, 5.0], [0.42, 5.0, 0.0, 9.0]]:
						var a := Vector3(x * w * l[0], y0 + l[1], z0)
						var b := Vector3(x * w * l[0], y1 + l[1], z1)
						var c := Vector3(x * w * l[2], y0 + l[3], z0)
						var e := Vector3(x * w * l[2], y1 + l[3], z1)
						if x > 0:
							g.tri(a, c, b)
							g.tri(b, c, e)
						else:
							g.tri(a, b, c)
							g.tri(b, e, c)
			g.set_mat(wl, wt)
			for z: float in [-1.0, 1.0]:
				g.box(Vector3(0, 9, z * (F - 0.3)), Vector3(w * 0.76, 8, 0.5))
				g.box(Vector3(0, 14, z * (F - 0.3)), Vector3(w * 0.4, 4, 0.5))
			g.set_mat(26)
			for z: float in [-1.0, 1.0]: g.tube([[Vector3(0, 15, z * F), 0.5, 0.5], [Vector3(0, 19, z * (F + 3)), 0.4, 0.4], [Vector3(0, 22, z * (F + 2.4)), 0.5, 0.6], [Vector3(0, 22.4, z * (F + 4.4)), 0.15, 0.15]], 6)
		8:  # a sea fort: a star with a tall light
			for i in 5:
				var a := PI / 2 + PI / 5 + i * TAU / 5
				T.call(cos(a) * w * 0.4, sin(a) * w * 0.4)
				g.set_mat(wl, wt, 0, 2.6)
				g.cyl(Vector3(0, -2, 0), 5.2 * k, 4.2 * k, h * 0.7 + 2, 6)
				g.cyl(Vector3(0, h * 0.7, 0), 4.8 * k, 4.8 * k, 1.2, 6)
			T.call(0, 0)
			g.set_mat(wl, wt, 0, 2.6)
			g.cyl(Vector3(0, -2, 0), w * 0.42, w * 0.4, h * 0.85 + 2, 10)
			g.cyl(Vector3(0, h * 0.85, 0), 3.4 * k, 2.5 * k, h * 0.9, 10, false)
			g.set_mat(42, Color(1, 0.9, 0.6), -2.4)
			g.cyl(Vector3(0, h * 1.75, 0), 2, 2, 2, 8)
			g.set_mat(rl, rt)
			g.tube([[Vector3(0, h * 1.75 + 2, 0), 3.2, 3.2], [Vector3(0, h * 1.75 + 5.5, 0), 0.05, 0.05]], 10)
			s.lights.append([base * Vector3(0, h * 1.75 + 2, 0), Color(1, 0.85, 0.5), 45.0, true])
			F = w * 0.42 + 1.4
			g.set_mat(wl, wt)
			g.box(Vector3(0, 2.6, F - 2), Vector3(7.5, 7.6, 4))
		_:  # half of it has fallen, and they live in the other half
			g.box(Vector3(-w * 0.1, h * 0.5 - 1, 0), Vector3(w * 0.8, h + 2, d))
			var n := 7
			for i in n: g.box(Vector3(w * 0.32 + i * w * 0.05, h * 0.4 - i * h * 0.05, (i % 3 - 1) * d * 0.3), Vector3(w * 0.14, h * (0.85 - i * 0.1), d * 0.38))
			for i in 6: g.blob(Vector3(w * 0.55 + (i % 3) * 2.2, 0.4, (i - 2.5) * 3), Vector3(1.9, 1.3, 1.7), i)
			T.call(-w * 0.42, -d * 0.4)
			Sites.tower(g, 3.4, h * 1.5, wl)
			T.call(-w * 0.42, d * 0.4)
			Sites.tower(g, 2.4, h * 0.95, wl, false)
			T.call(0, 0)
			g.set_mat(26)
			for i in 5: g.box(Vector3(-w * 0.1 + (i - 2) * w * 0.14, h + 1.6, 0), Vector3(0.3, 0.3, d * 0.96), Basis(Vector3.RIGHT, r.randf_range(-0.08, 0.08)), true)
			g.set_mat(33, Color(0.55, 0.42, 0.32))
			g.quad(Vector3(-w * 0.45, h + 1.9, d * 0.2), Vector3(w * 0.6, 0, 0), Vector3(0, 1.4, -d * 0.6))
	T.call(0, 0)
	_dress(s, base, kind, w, d, h, wl, wt)
	_door(g, F, 4.4 if kind not in [3, 1] else 3.1, cr, wl)
	g.xf = base * Transform3D(Basis.IDENTITY, Vector3(0, 0, 0))
	if kind in [2, 9]: _wins(g, d / 2, w * 0.6, 4.6 if kind == 2 else 7.0, 4, 1 if kind == 2 else 2)
	for x: float in [-2.9, 2.9]:
		g.xf = base * Transform3D(Basis.IDENTITY, Vector3(x, 2.5, F + 0.3))
		Kit.torch(g)
	s.lights.append([base * Vector3(0, 3.4, F + 2.2), Color(1, 0.62, 0.3), 14.0, false])
	g.xf = Transform3D.IDENTITY
	return F
static func _dress(s: Site, base: Transform3D, kind: int, w: float, d: float, h: float, wl: int, wt: Color) -> void:  # depth: a battered foot, buttresses, courses, corner stones, windows on every side
	var g := s.g
	var f := s.d
	g.xf = base
	f.xf = base
	if kind in [0, 5, 9]:
		var W := w if kind != 9 else w * 0.8
		var o := Vector3(0, 0, -1) if kind == 5 else Vector3(-w * 0.1, 0, 0) if kind == 9 else Vector3.ZERO
		var H := h if kind != 5 else h * 0.7 + 1
		g.set_mat(64, wt * 0.88, 0, 2.2)
		g.box(o + Vector3(0, 0, 0), Vector3(W + 0.9, 3.0, d + 0.9))
		g.set_mat(wl, wt * 1.04, 0, 2.4)
		for sd: float in [-1.0, 1.0]:
			for i in 3:
				var z := (i - 1) * d * 0.3
				g.box(o + Vector3(sd * (W / 2 + 0.5), H * 0.36, z), Vector3(1.2, H * 0.72, 1.3))
				g.box(o + Vector3(sd * (W / 2 + 0.3), H * 0.76, z), Vector3(0.7, H * 0.16, 1.1), Basis(Vector3.BACK, sd * 0.3))
				var x := (i - 1) * W * 0.3
				g.box(o + Vector3(x, H * 0.36, -d / 2 - 0.5), Vector3(1.3, H * 0.72, 1.2))
			for i in 2:
				for j in maxi(1, int(H / 5.0)):
					Sites.window(f, o + Vector3(sd * (W / 2 + 0.03), 4.4 + j * 4.4, (i - 0.5) * d * 0.3), sd * PI / 2, null, 1.4)
					Sites.window(f, o + Vector3((i - 0.5) * W * 0.3, 4.4 + j * 4.4, -d / 2 - 0.03), PI, null, 1.4)
			f.set_mat(wl, wt * 1.12, 0, 1.8)
			for z: float in [-1.0, 1.0]:
				for k in int(H / 0.9):
					var q := k % 2 == 0
					f.box(o + Vector3(sd * (W / 2 - (0.4 if q else 0.18)), 1.9 + k * 0.9, z * (d / 2 - (0.18 if q else 0.4))), Vector3(1.0 if q else 0.56, 0.62, 0.56 if q else 1.0))
		f.set_mat(wl, wt * 1.1, 0, 2.0)
		for y: float in [H * 0.42, H * 0.8]: f.box(o + Vector3(0, y, 0), Vector3(W + 0.36, 0.34, d + 0.36), Basis.IDENTITY, true)
		if kind == 0:
			g.set_mat(wl, wt, 0, 2.4)
			for i in int(W / 1.9):
				for z: float in [-1.0, 1.0]: g.box(Vector3((i + 0.5) * 1.9 - W / 2, h + 1.7, z * (d / 2 - 0.2)), Vector3(1.0, 1.5, 0.5))
			for i in int(d / 1.9):
				for x: float in [-1.0, 1.0]: g.box(Vector3(x * (W / 2 - 0.2), h + 1.7, (i + 0.5) * 1.9 - d / 2), Vector3(0.5, 1.5, 1.0))
			f.set_mat(wl, wt * 1.1, 0, 1.6)
			for i in int(W / 1.2):
				for z: float in [-1.0, 1.0]: f.box(Vector3((i + 0.5) * 1.2 - W / 2, h + 0.6, z * (d / 2 + 0.16)), Vector3(0.4, 0.5, 0.45), Basis.IDENTITY, true)
	elif kind == 1 or kind == 8:
		var R := w * 0.52 if kind == 1 else w * 0.41
		f.set_mat(wl, wt * 1.1, 0, 2.0)
		for y: float in [h * 0.3, h * 0.62]:
			for i in 24:
				var a := (i + 0.5) * TAU / 24
				f.box(Vector3(sin(a), 0, cos(a)) * (R + 0.12) + Vector3(0, y, 0), Vector3(TAU * R / 24 + 0.1, 0.36, 0.4), Basis(Vector3.UP, a), true)
		for i in 7:
			var a := i * TAU / 7 + 0.45
			for y: float in [h * 0.38, h * 0.72]: Sites.window(f, Vector3(sin(a), 0, cos(a)) * (R + 0.06) + Vector3(0, y, 0), a, null, 1.4)
		g.set_mat(64, wt * 0.88, 0, 2.2)
		g.cyl(Vector3(0, -1, 0), R * 1.09, R * 1.05, 2.8, 16, false)
	elif kind in [2, 7]:
		g.set_mat(64, wt * 0.88, 0, 2.2)
		g.box(Vector3(0, 0, 0), Vector3(w + 0.7 if kind == 2 else w * 0.8 + 0.7, 2.6, d + 0.7))
		for sd: float in [-1.0, 1.0]:
			for i in 5: Sites.window(f, Vector3(sd * (w / 2 if kind == 2 else w * 0.4), 2.6, (i - 2) * d * 0.16), sd * PI / 2, null, 1.2)
		f.set_mat(26, Color(0.85, 0.75, 0.68))
		for sd: float in [-1.0, 1.0]:
			for i in 7: f.box(Vector3(sd * (w / 2 if kind == 2 else w * 0.4), 3.6, (i - 3) * d * 0.155), Vector3(0.36, 5.2, 0.34))
	elif kind == 6:
		for sd: float in [-1.0, 1.0]:
			for j in 2: Sites.window(f, Vector3(sd * w * 0.1, 5.2 + j * 2.4, d * 0.3 + 0.03), 0, null, 1.2)
	f.xf = Transform3D.IDENTITY
static func _wins_at(
g: Geo, base: Transform3D, z: float, w: float, h: float, n: int, rows: int) -> void:
	g.xf = base
	_wins(g, z, w, h, n, maxi(1, rows))
