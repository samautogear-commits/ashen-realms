class_name Flora
# Trees, rocks and gatherable plants. Kinds match tools/World.cs.
const RAD := {0: 0.35, 1: 0.35, 2: 0.45, 3: 1.7, 4: 0.3, 5: 0.5, 6: 0.25, 7: 0.3, 8: 0.25, 9: 0.6, 10: 2.1, 12: 0.8, 15: 0.5}
static func _puff(g: Geo, p: Vector3, r: float, t: Color, ctr: Vector3) -> void:
	var s := g.v.size()
	g.set_mat(27, t)
	for i in 3:
		g.card(p - Vector3(0, r, 0).rotated(Vector3.RIGHT, 0), r * 2.1, r * 2.1, i * PI / 3 + p.x)
	g.quad(p + Vector3(-r, 0, r), Vector3(2 * r, 0, 0), Vector3(0, 0, -2 * r), true)
	for i in range(s, g.v.size()):
		g.n[i] = ((g.v[i] - ctr) + Vector3(0, 0.8, 0)).normalized()
static func _limb(g: Geo, a: Vector3, b: Vector3, r0: float, r1: float, s := 5) -> void:
	g.tube([[a, r0, r0], [b, r1, r1]], s, false)
static func make(k: int) -> ArrayMesh:
	var g := Geo.new()
	var r := RandomNumberGenerator.new()
	r.seed = 40 + k
	var bark := Color(1, 1, 1)
	match k:
		0, 1:
			g.set_mat(26, bark, 0, 1.0)
			g.tube([[Vector3(0, -0.4, 0), 0.34, 0.34], [Vector3(0, 7, 0), 0.1, 0.1]], 5, false)
			for i in 6:
				var y := 1.5 + i * 1.35
				var rr := 2.5 - i * 0.37
				g.set_mat(28, Color(1, 1, 1), 0, 2.4)
				g.tube([[Vector3(0, y, 0), rr, rr], [Vector3(0, y + 2.4 - i * 0.12, 0), 0.05, 0.05]], 7, false, i * 0.5)
				if k == 1:
					g.set_mat(4, Color(0.95, 0.97, 1))
					g.tube([[Vector3(0, y + 0.55, 0), rr * 0.74, rr * 0.74], [Vector3(0, y + 2.5 - i * 0.12, 0), 0.04, 0.04]], 7, false, i * 0.5)
		2, 8:
			var o := k == 2
			g.set_mat(26, Color(1, 1, 1) if o else Color(2.1, 2.05, 1.9), 0, 1.2)
			var th := 3.4 if o else 4.6
			g.tube([[Vector3(0, -0.4, 0), 0.6 if o else 0.28, 0.6 if o else 0.28], [Vector3(0, 0.6, 0), 0.4 if o else 0.22, 0.4 if o else 0.22], [Vector3(0.15, th, 0), 0.26 if o else 0.15, 0.26 if o else 0.15]], 6, false)
			var c := Vector3(0, th + 1.6, 0)
			for i in 6:
				var a := i * TAU / 6 + r.randf()
				var d := Vector3(cos(a) * (2.2 if o else 1.3), th + r.randf_range(0.4, 2.0 if o else 2.8), sin(a) * (2.2 if o else 1.3))
				g.set_mat(26, bark, 0, 1.2)
				_limb(g, Vector3(0.1, th - 0.5, 0), d, 0.15, 0.05, 4)
				_puff(g, d, 1.75 if o else 1.25, Color(1, 1, 1) if o else Color(1.5, 1.22, 0.62), c)
			_puff(g, Vector3(0, th + (3.1 if o else 3.9), 0), 1.9 if o else 1.4, Color(1.08, 1.08, 1) if o else Color(1.6, 1.3, 0.62), c)
			_puff(g, c, 1.9, Color(0.75, 0.8, 0.75) if o else Color(1.3, 1.0, 0.5), c)
		3:
			g.set_mat(26, Color(0.95, 1, 0.92), 0, 2.4)
			g.tube([[Vector3(0, -1, 0), 2.7, 2.7], [Vector3(0, 1.6, 0), 1.6, 1.6], [Vector3(0.3, 11, 0), 1.2, 1.2], [Vector3(-0.2, 19, 0.3), 0.7, 0.7]], 9, false)
			for i in 7:
				var a := i * TAU / 7
				_limb(g, Vector3(cos(a), 1.3, sin(a)), Vector3(cos(a) * 4.6, -0.7, sin(a) * 4.6), 0.6, 0.2)
			var c := Vector3(0, 19, 0)
			for i in 12:
				var a := i * 2.4
				var d := Vector3(cos(a) * r.randf_range(4, 7.5), 14 + i * 0.75, sin(a) * r.randf_range(4, 7.5))
				g.set_mat(26, bark, 0, 2.4)
				_limb(g, Vector3(0, 11.5 + i * 0.5, 0), d, 0.5, 0.12)
				_puff(g, d, 3.5, Color(0.85, 1.05, 0.9), c)
			for i in 6:
				var a := i * 1.7
				g.set_mat(48, Color(0.7, 1, 0.9), 1.6, 1.0)
				g.tube([[Vector3(cos(a) * 1.5, 1.6 + i * 1.1, sin(a) * 1.5), 0.55, 0.4], [Vector3(cos(a) * 1.5, 1.8 + i * 1.1, sin(a) * 1.5), 0.1, 0.1]], 6)
		4, 7:
			g.set_mat(26, Color(0.75, 0.7, 0.68) if k == 4 else Color(0.3, 0.27, 0.27), 0, 1.0)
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
			g.set_mat(26, Color(0.8, 0.85, 0.7), 0, 1.2)
			g.tube([[Vector3(0, -0.6, 0), 0.9, 0.9], [Vector3(0.2, 1.2, 0), 0.45, 0.45], [Vector3(-0.2, 4.6, 0.2), 0.3, 0.3]], 6, false)
			var c := Vector3(0, 5.2, 0)
			_puff(g, c + Vector3(0, 1.0, 0), 1.9, Color(0.78, 0.86, 0.64), c)
			for i in 5:
				var a := i * TAU / 5 + 0.4
				var d := Vector3(cos(a) * 2.1, 4.7 + (i % 2) * 0.7, sin(a) * 2.1)
				g.set_mat(26, Color(0.8, 0.85, 0.7), 0, 1.2)
				_limb(g, Vector3(-0.15, 3.6, 0.1), d, 0.15, 0.05, 4)
				_puff(g, d, 1.45, Color(0.72, 0.8, 0.6), c)
				_puff(g, d + Vector3(cos(a) * 0.5, -1.1, sin(a) * 0.5), 0.8, Color(0.62, 0.72, 0.5), c)
		6:
			g.set_mat(26, Color(1.4, 1.25, 1), 0, 0.8)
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
	for k in 16:
		w.kinds.append(make(k))
	var a := Geo.new()
	a.set_mat(28, Color(0.8, 0.85, 0.8), 0, 9.7)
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
		var sc := w.trees[o + 5] * 0.01
		if kd == 3:
			sc = 0.7 + sc * 0.4
		var y := w.height(x, z)
		o += 6
		if not out.has(kd):
			out[kd] = PackedFloat32Array()
		var id := "%d_%d_%d" % [k.x, k.y, i]
		if kd >= 12 and hd.has(id):
			if int(hd[id]) + 4 > G.day():
				continue
		if kd < 12 and w.water_y(Vector3(x, 0, z)) > y + (0.1 if y > 0.3 else 0.9):  # no trees in the stream
			continue
		var a := G.h1(i, k.x * 71 + k.y) * TAU
		var c := cos(a) * sc
		var s := sin(a) * sc
		pts.append([kd, Vector3(x, y, z), sc, out[kd].size() / 12, id])
		out[kd].append_array(PackedFloat32Array([c, 0, s, x, 0, sc, 0, y - 0.05, -s, 0, c, z]))
	return {"buf": out, "pts": pts, "mm": {}, "body": RID()}
static func far(w: World, k: Vector3i) -> Array:
	var r := [PackedFloat32Array(), PackedFloat32Array()]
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
				if kd in [0, 1, 2, 3, 5, 8]:
					var x := bx + w.trees.decode_u16(o) / 511.0
					var z := bz + w.trees.decode_u16(o + 2) / 511.0
					var sc := w.trees[o + 5] * (0.024 if kd == 3 else 0.01)
					if w.water_y(Vector3(x, 0, z)) > w.height(x, z) + 0.1 and w.height(x, z) > 0.3:
						sc = 0.0
					r[0 if kd < 2 else 1].append_array(PackedFloat32Array([sc, 0, 0, x, 0, sc, 0, w.height(x, z), 0, 0, sc, z]))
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
		var hh := 6.0 if q[0] < 9 else r * 1.7
		if q[0] == 15:
			hh = 1.4
		if not w.shp_tree.has([r, hh]):
			var c := PhysicsServer3D.cylinder_shape_create()
			PhysicsServer3D.shape_set_data(c, {"radius": maxf(r, 0.1), "height": hh})
			w.shp_tree[[r, hh]] = c
		PhysicsServer3D.body_add_shape(b, w.shp_tree[[r, hh]], Transform3D(Basis.IDENTITY, q[1] + Vector3(0, hh * 0.5 - (0.4 if q[0] < 9 else hh * 0.3), 0)))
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
