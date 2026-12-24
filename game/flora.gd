class_name Flora
# Trees, rocks and gatherable plants. Kinds match tools/World.cs.
const RAD := {0: 0.35, 1: 0.35, 2: 0.5, 3: 1.7, 4: 0.3, 5: 0.5, 6: 0.25, 7: 0.3, 8: 0.25, 9: 0.6, 10: 2.1, 12: 0.8, 15: 0.5, 16: 0.45, 17: 0.35, 18: 0.25, 19: 0.15, 20: 0.4, 21: 0.28, 24: 0.45, 25: 0.28, 27: 0.3}
const CONE := [0, 1, 18, 19, 20]
const ROUND := [2, 3, 5, 8, 16, 17, 21, 25, 27]
static func _puff(g: Geo, p: Vector3, r: float, t: Color, ctr: Vector3) -> void:  # a bough of leaves: five sheets at all angles, lit as one round crown
	var s := g.v.size()
	var a0 := p.x * 1.7 + p.z * 2.3
	for i in 5:
		var a := a0 + i * 2.39996
		var tilt := [0.15, -0.35, 0.5, -0.1, 1.35][i] as float
		var b := Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, tilt)
		var k := r * (1.12 - 0.05 * i)
		g.set_mat(27, t * (0.9 + 0.05 * i))
		g.quad(p - b.x * k - b.y * k, b.x * 2 * k, b.y * 2 * k, true)
	for i in range(s, g.v.size()):
		g.n[i] = ((g.v[i] - ctr) + Vector3(0, 0.9, 0)).normalized()
		var c: Color = g.c[i]  # darker inside and underneath, as under a real crown
		var sh := clampf(0.72 + (g.v[i].y - ctr.y) * 0.07 + (g.v[i] - ctr).length() * 0.05, 0.55, 1.12)
		g.c[i] = Color(c.r * sh, c.g * sh, c.b * sh)
# a broad tree.  th: height of the trunk, tr: how thick, sp: how far the boughs reach, n: how many, pr: size of each bough
static func _broad(g: Geo, r: RandomNumberGenerator, th: float, tr: float, sp: float, n: int, pr: float, leaf: Color, bark: Color, high := 2.2, bend := 0.2) -> void:
	g.set_mat(54, bark, 0, 1.5)
	var top := Vector3(bend, th, bend * 0.5)
	g.tube([[Vector3(0, -0.5, 0), tr * 1.75, tr * 1.75], [Vector3(0, 0.35, 0), tr * 1.15, tr * 1.15], [Vector3(bend * 0.3, th * 0.5, 0), tr * 0.88, tr * 0.88], [top, tr * 0.62, tr * 0.62], [top + Vector3(-bend, high * 0.8, 0), tr * 0.18, tr * 0.18]], 7, false)
	for i in 4:  # roots
		var a := i * TAU / 4 + r.randf()
		_limb(g, Vector3(cos(a) * tr * 0.7, 0.35, sin(a) * tr * 0.7), Vector3(cos(a) * tr * 3.1, -0.25, sin(a) * tr * 3.1), tr * 0.45, tr * 0.12, 4)
	var c := top + Vector3(0, high * 0.45, 0)
	for i in n:
		var a := i * 2.39996 + r.randf() * 0.5
		var u := (i + 0.5) / n
		var d := top + Vector3(cos(a) * sp * sqrt(1.05 - u * 0.85), -0.35 + u * high * 1.25, sin(a) * sp * sqrt(1.05 - u * 0.85))
		g.set_mat(54, bark, 0, 1.2)
		var fork := top.lerp(Vector3(0, th * 0.62, 0), (1.0 - u) * 0.8)
		var mid := fork.lerp(d, 0.55) + Vector3(0, 0.35, 0)
		_limb(g, fork, mid, tr * 0.34, tr * 0.2, 4)
		_limb(g, mid, d, tr * 0.2, tr * 0.07, 3)
		_puff(g, d, pr * r.randf_range(0.85, 1.12), leaf * r.randf_range(0.93, 1.07), c)
	_puff(g, c + Vector3(0, high * 0.75, 0), pr * 1.05, leaf * 1.06, c)
# a needle tree: rings of drooping branches, each a flat fan
static func _pine(g: Geo, r: RandomNumberGenerator, h: float, tr: float, first: float, w: float, tiers: int, t: Color) -> void:
	g.set_mat(54, Color(0.85, 0.72, 0.62), 0, 1.2)
	g.tube([[Vector3(0, -0.5, 0), tr * 1.4, tr * 1.4], [Vector3(0, 0.4, 0), tr, tr], [Vector3(0, h * 0.93, 0), tr * 0.12, tr * 0.12]], 6, false)
	for i in tiers:
		var u := i / float(tiers)
		var y := lerpf(first, h * 0.93, pow(u, 0.92))
		var L := w * pow(1.0 - u, 0.75) + 0.5
		var n := 7 if u < 0.5 else 5
		for k in n:
			var a := k * TAU / n + i * 1.1 + r.randf() * 0.25
			var l := L * r.randf_range(0.86, 1.12)
			var out := Vector3(cos(a), 0, sin(a))
			var side := Vector3(-out.z, 0, out.x)
			var dn := out * l + Vector3(0, -l * (0.42 - u * 0.5), 0)
			var s := g.v.size()
			g.set_mat(56, t * r.randf_range(0.85, 1.1))
			g.quad(Vector3(0, y, 0) - side * l * 0.46, side * l * 0.92, dn, true)
			for j in range(s, g.v.size()): g.n[j] = (out * 0.5 + Vector3(0, 0.85, 0)).normalized()
	for k in 2:
		g.set_mat(56, t * 1.05)
		g.card(Vector3(0, h * 0.93 - 0.75, 0), 1.0, 1.7, k * PI / 2)
static func _limb(g: Geo, a: Vector3, b: Vector3, r0: float, r1: float, s := 5) -> void:
	g.tube([[a, r0, r0], [b, r1, r1]], s, false)
static func make(k: int) -> ArrayMesh:
	var g := Geo.new()
	var r := RandomNumberGenerator.new()
	r.seed = 40 + k
	var bark := Color(1, 1, 1)
	match k:
		0: _pine(g, r, 10.5, 0.27, 1.5, 2.9, 11, Color(1, 1.02, 0.95))
		1: _pine(g, r, 9.4, 0.25, 0.8, 2.6, 11, Color(0.85, 1.0, 1.12))
		19: _pine(g, r, 4.0, 0.1, 0.35, 1.45, 7, Color(1.1, 1.12, 0.9))
		20: _pine(g, r, 16.5, 0.4, 6.0, 3.1, 12, Color(0.9, 0.98, 0.9))
		18:  # cypress: a dark green flame
			g.set_mat(54, Color(0.9, 0.8, 0.7), 0, 1.0)
			g.tube([[Vector3(0, -0.4, 0), 0.24, 0.24], [Vector3(0, 7.5, 0), 0.05, 0.05]], 5, false)
			for i in 9:
				var y := 0.8 + i * 0.86
				var w := 0.95 * sin(PI * clampf((i + 1.6) / 11.0, 0, 1)) + 0.16
				for kk in 5:
					var a := kk * TAU / 5 + i * 0.7
					var out := Vector3(cos(a), 0, sin(a))
					var side := Vector3(-out.z, 0, out.x)
					var s := g.v.size()
					g.set_mat(56, Color(0.8, 0.95, 0.7) * r.randf_range(0.85, 1.12))
					g.quad(Vector3(0, y, 0) + out * 0.08 - side * w * 0.55, side * w * 1.1, out * w * 0.75 + Vector3(0, 1.7, 0), true)
					for j in range(s, g.v.size()): g.n[j] = (out + Vector3(0, 0.35, 0)).normalized()
		2: _broad(g, r, 3.5, 0.42, 2.7, 9, 1.75, Color(0.92, 0.9, 0.84), Color(1, 0.95, 0.9), 2.4, 0.3)
		8: _broad(g, r, 4.7, 0.19, 1.45, 7, 1.15, Color(1.35, 1.25, 0.72), Color(2.4, 2.4, 2.3), 2.9, 0.15)
		16: _broad(g, r, 5.8, 0.4, 2.5, 10, 1.75, Color(0.84, 0.94, 0.72), Color(1.45, 1.4, 1.35), 3.4, 0.1)
		17: _broad(g, r, 3.4, 0.3, 2.1, 8, 1.5, Color(1.9, 0.82, 0.42), Color(1.05, 0.95, 0.9), 2.3, 0.2)
		21:
			_broad(g, r, 2.1, 0.2, 1.55, 7, 1.05, Color(1.1, 1.12, 0.8), Color(1.05, 0.98, 0.92), 1.3, 0.15)
			for i in 12:
				var a := i * 2.4
				g.set_mat(50, Color(1.7, 1.2, 0.9), 0, 0.5)
				g.ball(Vector3(cos(a) * (1.2 + (i % 3) * 0.45), 1.9 + (i % 5) * 0.35, sin(a) * (1.2 + (i % 3) * 0.45)), Vector3(0.09, 0.09, 0.09), 5, 3)
		25: _broad(g, r, 2.5, 0.22, 1.9, 8, 1.2, Color(2.3, 1.0, 1.55), Color(0.95, 0.75, 0.7), 1.5, 0.45)
		27:  # poplar: tall and slim
			g.set_mat(54, Color(1.3, 1.25, 1.15), 0, 1.2)
			g.tube([[Vector3(0, -0.4, 0), 0.38, 0.38], [Vector3(0, 0.5, 0), 0.24, 0.24], [Vector3(0, 11, 0), 0.05, 0.05]], 6, false)
			for i in 11:
				var a := i * 2.4
				var w := 0.95 * sin(PI * clampf((i + 2.2) / 13.5, 0, 1))
				_puff(g, Vector3(cos(a) * w * 0.5, 2.0 + i * 0.86, sin(a) * w * 0.5), w + 0.3, Color(1.08, 1.12, 0.75), Vector3(0, 1.5 + i * 0.86, 0))
		22:
			for i in 3:
				g.set_mat(62, Color(1, 1.05, 0.9) * (0.9 + i * 0.1))
				g.card(Vector3(0, -0.05, 0), 1.5, 1.05, i * PI / 3)
		26:
			for i in 3:
				g.set_mat(63, Color(1, 1, 0.95))
				g.card(Vector3(cos(i * 2.1) * 0.35, -0.1, sin(i * 2.1) * 0.35), 1.6, 1.9, i * PI / 3)
		23:  # a fallen trunk with moss and a broken end
			g.set_mat(54, Color(0.85, 0.82, 0.75), 0, 1.3)
			g.tube([[Vector3(-2.6, 0.32, 0), 0.4, 0.4], [Vector3(0, 0.3, 0.15), 0.36, 0.36], [Vector3(2.7, 0.24, -0.1), 0.26, 0.26]], 8)
			_limb(g, Vector3(0.6, 0.45, 0), Vector3(1.2, 1.3, 0.6), 0.12, 0.03, 4)
			_limb(g, Vector3(-1, 0.45, 0), Vector3(-0.7, 1.0, -0.8), 0.1, 0.03, 4)
			g.set_mat(0, Color(0.75, 0.95, 0.6), 0, 1.0)
			g.blob(Vector3(-1.2, 0.62, 0.05), Vector3(0.75, 0.14, 0.32), 4)
			g.blob(Vector3(0.9, 0.55, 0.05), Vector3(0.5, 0.12, 0.27), 6)
		24:
			g.set_mat(54, Color(0.95, 0.88, 0.8), 0, 1.0)
			g.tube([[Vector3(0, -0.4, 0), 0.72, 0.72], [Vector3(0, 0.15, 0), 0.47, 0.47], [Vector3(0, 0.62, 0), 0.42, 0.42]], 8, false)
			g.set_mat(29, Color(0.95, 0.8, 0.62), 0, 0.8)
			g.cyl(Vector3(0, 0.6, 0), 0.41, 0.41, 0.03, 8)
			for i in 4:
				var a := i * 1.7
				g.set_mat(54, Color(0.95, 0.88, 0.8), 0, 1.0)
				_limb(g, Vector3(cos(a) * 0.35, 0.2, sin(a) * 0.35), Vector3(cos(a) * 1.15, -0.2, sin(a) * 1.15), 0.18, 0.05, 4)
		3:
			g.set_mat(54, Color(0.95, 1, 0.92), 0, 2.4)
			g.tube([[Vector3(0, -1, 0), 2.7, 2.7], [Vector3(0, 1.6, 0), 1.6, 1.6], [Vector3(0.3, 11, 0), 1.2, 1.2], [Vector3(-0.2, 19, 0.3), 0.7, 0.7]], 9, false)
			for i in 7:
				var a := i * TAU / 7
				_limb(g, Vector3(cos(a), 1.3, sin(a)), Vector3(cos(a) * 4.6, -0.7, sin(a) * 4.6), 0.6, 0.2)
			var c := Vector3(0, 19, 0)
			for i in 12:
				var a := i * 2.4
				var d := Vector3(cos(a) * r.randf_range(4, 7.5), 14 + i * 0.75, sin(a) * r.randf_range(4, 7.5))
				g.set_mat(54, bark, 0, 2.4)
				_limb(g, Vector3(0, 11.5 + i * 0.5, 0), d, 0.5, 0.12)
				_puff(g, d, 3.5, Color(0.85, 1.05, 0.9), c)
			for i in 6:
				var a := i * 1.7
				g.set_mat(48, Color(0.7, 1, 0.9), 1.6, 1.0)
				g.tube([[Vector3(cos(a) * 1.5, 1.6 + i * 1.1, sin(a) * 1.5), 0.55, 0.4], [Vector3(cos(a) * 1.5, 1.8 + i * 1.1, sin(a) * 1.5), 0.1, 0.1]], 6)
		4, 7:
			g.set_mat(54, Color(0.75, 0.7, 0.68) if k == 4 else Color(0.3, 0.27, 0.27), 0, 1.0)
			g.tube([[Vector3(0, -0.4, 0), 0.42, 0.42], [Vector3(0.2, 2.6, 0), 0.24, 0.24], [Vector3(-0.1, 5.6, 0.2), 0.08, 0.08]], 5, false)
			for i in 7:
				var a := i * 2.3
				var y := 2.0 + i * 0.45
				var d := Vector3(cos(a), 0.8, sin(a)) * (1.7 - i * 0.12)
				_limb(g, Vector3(0.1, y, 0), Vector3(0, y, 0) + d, 0.1, 0.03, 4)
				_limb(g, Vector3(0, y, 0) + d * 0.7, Vector3(0, y + 0.8, 0) + d * 1.2, 0.05, 0.015, 3)
			if k == 7:
				g.set_mat(7, Color.WHITE, 1.2, 1.5)
				g.tube([[Vector3(0, -0.2, 0), 0.44, 0.44], [Vector3(0.03, 0.5, 0), 0.41, 0.41]], 5, false)
		5:
			g.set_mat(54, Color(0.85, 0.9, 0.75), 0, 1.4)
			g.tube([[Vector3(0, -0.6, 0), 0.95, 0.95], [Vector3(0.15, 0.8, 0), 0.48, 0.48], [Vector3(-0.2, 4.4, 0.2), 0.3, 0.3]], 7, false)
			var c := Vector3(0, 5.2, 0)
			_puff(g, c + Vector3(0, 0.9, 0), 1.9, Color(0.95, 1.02, 0.72), c)
			for i in 7:
				var a := i * TAU / 7 + 0.4
				var out := Vector3(cos(a), 0, sin(a))
				var d := out * 2.1 + Vector3(0, 4.9 + (i % 2) * 0.6, 0)
				g.set_mat(54, Color(0.85, 0.9, 0.75), 0, 1.2)
				_limb(g, Vector3(-0.15, 3.6, 0.1), d, 0.15, 0.05, 4)
				_puff(g, d, 1.25, Color(0.88, 0.96, 0.66), c)
				for kk in 2:  # curtains of hanging leaves
					var side := Vector3(-out.z, 0, out.x).rotated(Vector3.UP, (kk - 0.5) * 1.0)
					var q := d + out * (0.35 + kk * 0.4)
					var s := g.v.size()
					g.set_mat(63, Color(0.95, 1.12, 0.62) * (0.9 + kk * 0.12))
					g.quad(q + side * 0.95 + Vector3(0, 0.3, 0), -side * 1.9, Vector3(0, -3.0 + 0.5 * (i % 3), 0) + out * 0.2, true)
					for j in range(s, g.v.size()): g.n[j] = (out + Vector3(0, 0.5, 0)).normalized()
		6:
			g.set_mat(54, Color(1.4, 1.25, 1), 0, 0.8)
			g.tube([[Vector3(0, -0.4, 0), 0.26, 0.26], [Vector3(0.5, 3, 0), 0.18, 0.18], [Vector3(1.4, 6.4, 0), 0.14, 0.14]], 6, false)
			for i in 8:
				var a := i * TAU / 8
				var d := Vector3(cos(a), 0, sin(a))
				var o := Vector3(1.4, 6.4, 0)
				var sd := Vector3(-d.z, 0, d.x)
				g.set_mat(28, Color(1.5, 1.6, 0.9))
				g.quad(o - sd * 0.55, sd * 1.1, d * 1.6 + Vector3(0, 0.5, 0), true)
				g.quad(o - sd * 0.55 + d * 1.6 + Vector3(0, 0.5, 0), sd * 1.1, d * 1.5 + Vector3(0, -1.4, 0), true)
		9, 10, 12:
			var s := 0.55 if k == 9 else 2.3 if k == 10 else 0.95
			g.set_mat(3, Color(1, 1, 1) if k != 12 else Color(0.8, 0.75, 0.75), 0, 1.6 if k != 10 else 3.0)
			g.blob(Vector3(0, s * 0.3, 0), Vector3(s, s * 0.8, s * 0.9), k)
			if k == 10:
				g.blob(Vector3(1.8, 0.3, 0.8), Vector3(1.3, 1.1, 1.2), 3)
			if k == 12:
				for i in 8:
					var a := i * 0.9
					g.set_mat(30, Color(1.0, 0.62, 0.4), 0.12, 0.5)
					g.box(Vector3(cos(a) * 0.72, 0.3 + (i % 4) * 0.17, sin(a) * 0.66), Vector3.ONE * 0.22, Basis(Vector3(1, 1, 0).normalized(), i))
		11:
			for i in 3:
				_puff(g, Vector3(cos(i * 2.1) * 0.5, 0.5, sin(i * 2.1) * 0.5), 0.75, Color(0.9, 1, 0.85), Vector3.ZERO)
		13:
			for i in 3:
				g.set_mat(47)
				g.card(Vector3(0, -0.02, 0), 0.8, 0.75, i * PI / 3)
			g.set_mat(27, Color(0.8, 1.1, 0.8))
			g.quad(Vector3(-0.35, 0.06, 0.35), Vector3(0.7, 0, 0), Vector3(0, 0, -0.7), true)
		14:
			for i in 5:
				var a := i * 1.4
				var q := Vector3(cos(a), 0, sin(a)) * (0.1 + i * 0.07)
				var hh := 0.35 - i * 0.045
				g.set_mat(34, Color(1, 0.95, 0.9))
				g.cyl(q, 0.04, 0.03, hh, 5)
				g.set_mat(48, Color(0.8, 1, 1), 1.1, 0.5)
				g.tube([[q + Vector3(0, hh - 0.03, 0), 0.15, 0.15], [q + Vector3(0, hh + 0.09, 0), 0.02, 0.02]], 6)
		15:
			for i in 6:
				var a := i * 1.1
				var d := Vector3(cos(a) * 0.35, 1, sin(a) * 0.35).normalized()
				var q := Vector3(cos(a), 0, sin(a)) * 0.3
				g.set_mat(40, Color(0.6, 0.75, 1.15), 0.7, 0.8)
				g.tube([[q - d * 0.2, 0.14, 0.14], [q + d * (0.7 + 0.12 * i), 0.17, 0.17], [q + d * (1.0 + 0.12 * i), 0.01, 0.01]], 5)
	return g.mesh()
static func build(w: World) -> void:
	for k in 28:
		w.kinds.append(make(k))
	var a := Geo.new()
	a.set_mat(28, Color(0.95, 1.0, 0.9), 0, 9.7)
	a.tube([[Vector3(0, 0.6, 0), 2.2, 2.2], [Vector3(0, 9.6, 0), 0.05, 0.05]], 5, false)
	w.far_m.append(a.mesh())
	var b := Geo.new()
	b.set_mat(0, Color(0.62, 0.7, 0.55), 0, 3.0)
	b.ball(Vector3(0, 4.6, 0), Vector3(3.3, 3.2, 3.3), 6, 3)
	w.far_m.append(b.mesh())
static func recs(w: World, k: Vector2i) -> Vector2i:
	var o := (k.y * World.CW + k.x) * 8
	return Vector2i(w.trees.decode_s32(o) * 6 + World.CW * World.CH * 8, w.trees.decode_s32(o + 4))
static func chunk(w: World, k: Vector2i) -> Dictionary:
	var rc := recs(w, k)
	var o := rc.x
	var bx := k.x * 128.0 - World.OX
	var bz := k.y * 128.0 - World.OZ
	var out := {}
	var pts: Array = []
	var hd: Dictionary = G.s.get("harvest", {})
	for i in rc.y:
		var kd := w.trees[o + 4]
		var x := bx + w.trees.decode_u16(o) / 511.0
		var z := bz + w.trees.decode_u16(o + 2) / 511.0
		if w.trees[o + 5] == 0:  # taken away, somebody lives here
			o += 6
			continue
		var sc := w.trees[o + 5] * 0.01
		if kd == 3:
			sc = 0.7 + sc * 0.4
		var y := w.height(x, z)
		o += 6
		if not out.has(kd):
			out[kd] = PackedFloat32Array()
		var id := "%d_%d_%d" % [k.x, k.y, i]
		if kd >= 12 and kd < 16 and hd.has(id):
			if int(hd[id]) + 4 > G.day():
				continue
		if (kd < 12 or kd > 15) and kd != 26 and w.water_y(Vector3(x, 0, z)) > y + (0.1 if y > 0.3 else 0.9):  # no trees in the stream
			continue
		var a := G.h1(i, k.x * 71 + k.y) * TAU
		var c := cos(a) * sc
		var s := sin(a) * sc
		pts.append([kd, Vector3(x, y, z), sc, out[kd].size() / 12, id])
		out[kd].append_array(PackedFloat32Array([c, 0, s, x, 0, sc, 0, y - 0.05, -s, 0, c, z]))
	return {"buf": out, "pts": pts, "mm": {}, "body": RID()}
static func far(w: World, k: Vector3i) -> Array:
	var r := [PackedFloat32Array(), PackedFloat32Array()]
	var thin := k.z == 2  # far off, one tree in four stands for its neighbours
	for cz in 4:
		for cx in 4:
			var c := Vector2i(k.x * 4 + cx, k.y * 4 + cz)
			if c.x >= World.CW or c.y >= World.CH:
				continue
			var rc := recs(w, c)
			var o := rc.x
			var bx := c.x * 128.0 - World.OX
			var bz := c.y * 128.0 - World.OZ
			for i in rc.y:
				var kd := w.trees[o + 4]
				var cone := kd in CONE
				if (not thin or i % 4 == 0 or kd == 3) and (cone or kd in ROUND):
					var x := bx + w.trees.decode_u16(o) / 511.0
					var z := bz + w.trees.decode_u16(o + 2) / 511.0
					var sc := w.trees[o + 5] * (0.024 if kd == 3 else 0.01)
					var sy := sc * float({19: 0.4, 20: 1.55, 18: 0.8, 27: 1.6, 16: 1.35, 21: 0.6, 25: 0.7}.get(kd, 1.0))
					if kd in [18, 19, 27]: sc *= 0.5
					if thin and kd != 3:
						sc *= 1.75
						sy *= 1.12
					if w.water_y(Vector3(x, 0, z)) > w.height(x, z) + 0.1 and w.height(x, z) > 0.3:
						sc = 0.0
					r[0 if cone else 1].append_array(PackedFloat32Array([sc, 0, 0, x, 0, sy, 0, w.height(x, z), 0, 0, sc, z]))
				o += 6
	return r
static func body_on(w: World, k: Vector2i) -> void:
	var p: Dictionary = w.props[k]
	if p.body.is_valid():
		return
	var b := PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_mode(b, PhysicsServer3D.BODY_MODE_STATIC)
	PhysicsServer3D.body_set_space(b, w.get_world_3d().space)
	PhysicsServer3D.body_set_collision_layer(b, 1)
	p.body = b
	for q: Array in p.pts:
		if not RAD.has(q[0]):
			continue
		var r: float = snappedf(RAD[q[0]] * q[2], 0.1)
		var rock: bool = q[0] in [9, 10, 12, 15]
		var hh := 0.9 if q[0] == 24 else 6.0 if not rock else r * 1.7
		if q[0] == 15:
			hh = 1.4
		if not w.shp_tree.has([r, hh]):
			var c := PhysicsServer3D.cylinder_shape_create()
			PhysicsServer3D.shape_set_data(c, {"radius": maxf(r, 0.1), "height": hh})
			w.shp_tree[[r, hh]] = c
		PhysicsServer3D.body_add_shape(b, w.shp_tree[[r, hh]], Transform3D(Basis.IDENTITY, q[1] + Vector3(0, hh * 0.5 - (0.4 if not rock else hh * 0.3), 0)))
static func body_off(w: World, k: Vector2i) -> void:
	var p: Dictionary = w.props[k]
	if p.body.is_valid():
		PhysicsServer3D.free_rid(p.body)
		p.body = RID()
static func near(w: World, at: Vector3, r: float) -> Array:  # gatherables within reach
	var out: Array = []
	var c := Vector2i(floori((at.x + World.OX) / 128), floori((at.z + World.OZ) / 128))
	for dz in range(-1, 2):
		for dx in range(-1, 2):
			if w.props.has(c + Vector2i(dx, dz)):
				for q: Array in w.props[c + Vector2i(dx, dz)].pts:
					if absf(q[1].x - at.x) < r and absf(q[1].z - at.z) < r and q[2] > 0:
						out.append([q, w.props[c + Vector2i(dx, dz)]])
	return out
static func harvest(q: Array, p: Dictionary) -> void:
	q[2] = -1.0
	if not G.s.has("harvest"):
		G.s.harvest = {}
	G.s.harvest[q[4]] = G.day()
	if p.mm.has(q[0]):
		p.mm[q[0]].set_instance_transform(q[3], Transform3D(Basis.from_scale(Vector3.ONE * 0.001), q[1] - Vector3(0, 5, 0)))
