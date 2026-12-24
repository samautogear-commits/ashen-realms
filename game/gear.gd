class_name Gear
# Weapon, shield and trinket models. Blades run along -Z from the grip so they point forward from a hanging arm.
static var cache := {}
static func weapon(it: Dictionary) -> ArrayMesh:
	var ck := "%s_%s_%d_%s" % [it.t, it.m, it.q, it.e.keys()]
	if cache.has(ck):
		return cache[ck]
	var g := Geo.new()
	var m: Array = Items.WM[it.m]
	var L: int = m[2]
	var T: Color = m[1]
	var q: int = it.q
	g.xf = Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3.ZERO)
	g.solid = false
	var trim := Color(0.8, 0.62, 0.3) if q >= 3 else Color(0.5, 0.45, 0.4)
	var gl := 0.0
	var gc := T
	for e: String in it.e:
		if e in ["fire", "frost", "shock", "poison", "leech", "holy"]:
			gl = 0.55
			gc = T.lerp({"fire": Color(1.6, 0.6, 0.2), "frost": Color(0.5, 0.9, 1.7), "shock": Color(0.9, 0.7, 1.7), "poison": Color(0.5, 1.5, 0.4), "leech": Color(1.6, 0.25, 0.3), "holy": Color(1.6, 1.4, 0.8)}[e], 0.6)
			break
	var grip := func(a: float, b: float, r := 0.022) -> void:
		g.set_mat(33, Color(0.35, 0.22, 0.15), 0, 0.3)
		g.cyl(Vector3(0, a, 0), r, r, b - a, 6)
	var blade := func(y: float, ln: float, w: float, th := 0.02) -> void:
		g.set_mat(L, gc, gl, 0.5)
		var ys: Array[float] = [y, y + ln * 0.8, y + ln]
		var ws: Array[float] = [w, w * 0.82, 0.004]
		for i in 2:
			for s: float in [-1.0, 1.0]:
				for f: float in [-1.0, 1.0]:
					var a := Vector3(0, ys[i], th * f)
					var b := Vector3(0, ys[i + 1], th * f * (1.0 if i == 0 else 0.2))
					var c := Vector3(s * ws[i], ys[i], 0)
					var d := Vector3(s * ws[i + 1], ys[i + 1], 0)
					if s * f > 0:
						g.tri(a, b, c)
						g.tri(b, d, c)
					else:
						g.tri(a, c, b)
						g.tri(b, c, d)
	match it.t:
		"sword":
			grip.call(-0.1, 0.1)
			g.set_mat(31, trim, 0, 0.5)
			g.box(Vector3(0, 0.11, 0), Vector3(0.24, 0.035, 0.05), Basis.IDENTITY, true)
			g.ball(Vector3(0, -0.12, 0), Vector3.ONE * 0.033, 6, 4)
			blade.call(0.12, 0.86, 0.034)
		"greatsword":
			grip.call(-0.2, 0.16, 0.025)
			g.set_mat(31, trim, 0, 0.5)
			g.box(Vector3(0, 0.18, 0), Vector3(0.38, 0.045, 0.06), Basis.IDENTITY, true)
			g.ball(Vector3(0, -0.23, 0), Vector3.ONE * 0.042, 6, 4)
			blade.call(0.2, 1.25, 0.055, 0.026)
		"dagger":
			grip.call(-0.07, 0.07)
			g.set_mat(31, trim, 0, 0.5)
			g.box(Vector3(0, 0.075, 0), Vector3(0.12, 0.025, 0.04), Basis.IDENTITY, true)
			blade.call(0.085, 0.36, 0.024, 0.014)
		"mace":
			grip.call(-0.12, 0.5)
			g.set_mat(L, gc, gl, 0.5)
			g.ball(Vector3(0, 0.6, 0), Vector3(0.1, 0.12, 0.1), 8, 5)
			for i in 6:
				var b := Basis(Vector3.UP, i * TAU / 6)
				g.box(b * Vector3(0.1, 0, 0) + Vector3(0, 0.6, 0), Vector3(0.09, 0.2, 0.022), b, true)
		"axe", "battleaxe":
			var big: bool = it.t == "battleaxe"
			var y := 1.0 if big else 0.55
			g.set_mat(26, Color(1, 0.9, 0.8), 0, 0.5)
			g.cyl(Vector3(0, -0.45 if big else -0.12, 0), 0.024, 0.022, y + (0.6 if big else 0.22), 6)
			g.set_mat(L, gc, gl, 0.5)
			for s: float in ([1.0, -1.0] if big else [1.0]):
				var w := 0.28 if big else 0.2
				for f: float in [-1.0, 1.0]:
					var o := Vector3(0, y, 0.022 * f)
					var a := Vector3(s * w, y + w * 0.75, 0)
					var b := Vector3(s * w * 1.12, y, 0)
					var c := Vector3(s * w, y - w * 0.75, 0)
					var u := Vector3(0, y + 0.07, 0.02 * f)
					var d := Vector3(0, y - 0.07, 0.02 * f)
					for t: Array in [[u, a, b], [u, b, d], [d, b, c]]:
						if s * f > 0:
							g.tri(t[0], t[1], t[2])
						else:
							g.tri(t[0], t[2], t[1])
		"warhammer":
			g.set_mat(26, Color(1, 0.9, 0.8), 0, 0.5)
			g.cyl(Vector3(0, -0.45, 0), 0.026, 0.026, 1.5, 6)
			g.set_mat(L, gc, gl, 0.6)
			g.box(Vector3(0, 1.05, 0), Vector3(0.46, 0.2, 0.2), Basis.IDENTITY, true)
			g.set_mat(31, trim, 0, 0.5)
			g.box(Vector3(0, 1.05, 0), Vector3(0.12, 0.24, 0.24), Basis.IDENTITY, true)
		"spear":
			g.set_mat(26, Color(1, 0.9, 0.8), 0, 0.5)
			g.cyl(Vector3(0, -0.8, 0), 0.02, 0.02, 2.2, 6)
			blade.call(1.38, 0.42, 0.055)
		"scythe":
			g.set_mat(26, Color(0.7, 0.6, 0.55), 0, 0.5)
			g.cyl(Vector3(0, -0.6, 0), 0.024, 0.024, 1.9, 6)
			g.set_mat(L, gc, gl, 0.5)
			var pr := Vector3(0, 1.26, 0)
			for i in 5:
				var a := (i + 1) * 0.3
				var p := Vector3(sin(a) * 0.85, 1.26 - (1 - cos(a)) * 0.75 + 0.05, 0)
				var w := 0.12 * (1 - i / 5.0)
				for f: float in [-1.0, 1.0]:
					var A := pr + Vector3(0, w, 0.008 * f)
					var B := p + Vector3(0, w * 0.7, 0.008 * f)
					g.tri(pr, A if f < 0 else B, B if f < 0 else A)
					g.tri(pr, B if f < 0 else p, p if f < 0 else B)
				pr = p
		"bow":
			g.xf = Transform3D.IDENTITY
			g.set_mat(26 if L == 30 and it.m in ["Iron", "Steel"] else L, gc if it.m not in ["Iron", "Steel"] else Color(1.1, 0.9, 0.7), gl, 0.5)
			for s: float in [-1.0, 1.0]:
				g.tube([[Vector3(0, -0.02, 0.0), 0.022, 0.022], [Vector3(0, -0.07, s * 0.32), 0.02, 0.02], [Vector3(0, 0.05, s * 0.62), 0.014, 0.014], [Vector3(0, 0.03, s * 0.7), 0.008, 0.008]], 5)
				g.set_mat(51, Color(0.85, 0.82, 0.75))
				g.tube([[Vector3(0, 0.04, s * 0.68), 0.004, 0.004], [Vector3(0, 0.05, 0), 0.004, 0.004]], 3)
				g.set_mat(26, Color(1.1, 0.9, 0.7), gl, 0.5)
		"crossbow":
			g.set_mat(26, Color(0.9, 0.75, 0.6), 0, 0.5)
			g.box(Vector3(0, 0.25, 0), Vector3(0.05, 0.8, 0.08), Basis.IDENTITY, true)
			g.set_mat(L, gc, gl, 0.5)
			for s: float in [-1.0, 1.0]:
				g.tube([[Vector3(0, 0.58, 0), 0.025, 0.025], [Vector3(s * 0.36, 0.45, 0), 0.012, 0.012]], 5)
		"staff":
			g.set_mat(26, Color(0.75, 0.65, 0.6), 0, 0.5)
			g.tube([[Vector3(0, -0.8, 0), 0.022, 0.022], [Vector3(0.02, 0.3, 0), 0.026, 0.026], [Vector3(0, 1.05, 0), 0.03, 0.03]], 6)
			g.set_mat(L, T, 0, 0.5)
			for i in 4:
				var a := i * PI / 2
				g.tube([[Vector3(0, 1.0, 0), 0.02, 0.02], [Vector3(cos(a) * 0.1, 1.14, sin(a) * 0.1), 0.015, 0.015], [Vector3(cos(a) * 0.05, 1.3, sin(a) * 0.05), 0.005, 0.005]], 4)
				g.set_mat(40, gc if gl > 0 else Color(0.5, 0.7, 1.3), 1.6, 0.3)
				g.ball(Vector3(0, 1.17, 0), Vector3(0.06, 0.08, 0.06), 6, 4)
		"wand":
			g.set_mat(L, T, 0, 0.3)
			g.cyl(Vector3(0, -0.06, 0), 0.016, 0.008, 0.4, 6)
			g.set_mat(40, gc if gl > 0 else Color(0.8, 0.6, 1.3), 1.8, 0.2)
			g.ball(Vector3(0, 0.36, 0), Vector3.ONE * 0.028, 6, 4)
		"knives":
			for i in 3:
				g.xf = Transform3D(Basis(Vector3.RIGHT, -PI / 2) * Basis(Vector3.BACK, (i - 1) * 0.3), Vector3.ZERO)
				blade.call(0.05, 0.22, 0.018, 0.008)
	var r := g.mesh()
	cache[ck] = r
	return r
static func shield(it: Dictionary) -> ArrayMesh:  # faces -X
	var ck := "sh_%s_%d" % [it.m, it.q]
	if cache.has(ck):
		return cache[ck]
	var g := Geo.new()
	g.solid = false
	var m: Array = Items.AM[it.m]
	g.xf = Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(-0.07, 0, 0))
	g.set_mat(m[2] if it.m not in ["Cloth", "Leather"] else 17, m[1], 0, 0.7)
	g.tube([[Vector3(0, 0, 0), 0.36, 0.36], [Vector3(0, 0.03, 0), 0.36, 0.36], [Vector3(0, 0.075, 0), 0.12, 0.12]], 12)
	g.set_mat(31 if it.q > 1 else 30, Color(0.8, 0.75, 0.7), 0, 0.5)
	g.tube([[Vector3(0, -0.005, 0), 0.385, 0.385], [Vector3(0, 0.045, 0), 0.385, 0.385], [Vector3(0, 0.05, 0), 0.34, 0.34]], 12, false)
	g.ball(Vector3(0, 0.08, 0), Vector3(0.08, 0.06, 0.08), 8, 4)
	var r := g.mesh()
	cache[ck] = r
	return r
static func arrow() -> ArrayMesh:
	if cache.has("arrow"):
		return cache.arrow
	var g := Geo.new()
	g.solid = false
	g.xf = Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3.ZERO)
	g.set_mat(26, Color(1.4, 1.2, 1), 0, 0.5)
	g.cyl(Vector3(0, -0.4, 0), 0.01, 0.01, 0.75, 4)
	g.set_mat(30)
	g.tube([[Vector3(0, 0.34, 0), 0.028, 0.028], [Vector3(0, 0.44, 0), 0.001, 0.001]], 4)
	g.set_mat(32, Color(0.9, 0.85, 0.8))
	for i in 3:
		var b := Basis(Vector3.UP, i * TAU / 3)
		g.box(b * Vector3(0.03, 0, 0) + Vector3(0, -0.32, 0), Vector3(0.05, 0.14, 0.004), b)
	var r := g.mesh()
	cache["arrow"] = r
	return r
static func junk_mesh(id: String) -> ArrayMesh:
	if cache.has(id):
		return cache[id]
	var g := Geo.new()
	g.solid = false
	match id:
		"plate", "bowl":
			g.set_mat(23, Color(0.8, 0.65, 0.5), 0, 0.4)
			g.tube([[Vector3.ZERO, 0.06, 0.06], [Vector3(0, 0.03 if id == "plate" else 0.08, 0), 0.14, 0.14]], 9)
		"bread":
			g.set_mat(29, Color(0.9, 0.65, 0.4), 0, 0.4)
			g.ball(Vector3(0, 0.06, 0), Vector3(0.17, 0.08, 0.09), 8, 5)
		"bottle":
			g.set_mat(40, Color(0.35, 0.6, 0.4), 0.1, 0.4)
			g.tube([[Vector3.ZERO, 0.05, 0.05], [Vector3(0, 0.16, 0), 0.05, 0.05], [Vector3(0, 0.2, 0), 0.018, 0.018], [Vector3(0, 0.28, 0), 0.018, 0.018]], 7)
		"candle":
			g.set_mat(31, Color.WHITE, 0, 0.4)
			g.tube([[Vector3.ZERO, 0.07, 0.07], [Vector3(0, 0.02, 0), 0.02, 0.02], [Vector3(0, 0.12, 0), 0.03, 0.03]], 7)
			g.set_mat(51, Color(0.95, 0.9, 0.8))
			g.cyl(Vector3(0, 0.12, 0), 0.02, 0.02, 0.1, 6)
			Kit.fire(g, Vector3(0, 0.22, 0), 0.06)
		_:
			g.set_mat(30 if id != "mug" else 17, Color(0.8, 0.78, 0.75), 0, 0.4)
			g.cyl(Vector3.ZERO, 0.05, 0.055, 0.13, 8)
			g.box(Vector3(0.075, 0.065, 0), Vector3(0.03, 0.08, 0.02))
	var r := g.mesh()
	cache[id] = r
	return r
