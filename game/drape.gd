class_name Drape extends MeshInstance3D
# A cape or a tail that hangs like wet cloth: it swings, folds and lies on whatever is under it.
# Everything is worked out in the space of the standing body, where +z is the back. The body is known there as a
# surface seen from behind (Geo knows the clothes, capsules follow the legs and arms), so nothing can end up inside it.
const N := 6
const M := 9
const TN := 10
const SN := 10  # a skirt: ten strings round the hips, five knots long
const SM := 5
const WX := 9
const WY := 16
static var cape_mesh: ArrayMesh
static var tail_mesh: ArrayMesh
static var ring_mesh: ArrayMesh
static var fr := -1
static var busy := 0
static var off := false  # for measuring only
var R: Rig
var kind := 0  # 0 a cape, 1 a scaly tail, 2 a furry tail, 3 a skirt or the lower half of a robe
var p := PackedVector3Array()  # where the knots are, and where they were
var o := PackedVector3Array()
var loc := PackedVector3Array()
var pin := PackedVector3Array()
var back := PackedFloat32Array()
var wide := PackedFloat32Array()
var last := Transform3D.IDENTITY
var lh := 1.0 / 60
var seg := 0.158
var girth := 1.0
var skirt := 0.0
var tick_n := 0
var job := -1
var inp := {}
var seen := PackedVector3Array()  # the knots as last shown, for the cape that lies on top
var out_ := PackedVector3Array()
var rings: Array = []
var dirs := PackedVector3Array()
var rowl := PackedFloat32Array()
var rowr := PackedFloat32Array()
var home := PackedVector3Array()
var gn := 6  # long hair: how many strings, how long each piece, and the size of the head
var kl := PackedFloat32Array()
var hs := 1.0
func strands(d: Dictionary) -> void:
	var g: Geo = d.geo
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = g.v
	arr[Mesh.ARRAY_NORMAL] = g.n
	arr[Mesh.ARRAY_COLOR] = g.c
	arr[Mesh.ARRAY_TEX_UV] = g.uv
	arr[Mesh.ARRAY_TEX_UV2] = g.uv2
	arr[Mesh.ARRAY_CUSTOM0] = d.cu
	arr[Mesh.ARRAY_INDEX] = g.ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	mesh = m
	gn = d.gn
	hs = d.hs
	home = d.kn
	kl.clear()
	for i in home.size(): kl.append(0.0 if i < gn else home[i].distance_to(home[i - gn]))
	p.clear()
var flash_was := Color(0, 0, 0, 0)
var fade_was := 1.0
static func behind(g: Geo) -> PackedFloat32Array:  # how far the dressed body reaches back, on a grid of 6 by 10 cm
	var a := PackedFloat32Array()
	a.resize(WX * WY)
	a.fill(-9.0)
	for i in g.v.size():
		if g.bones[i * 4] > 2: continue
		var q := g.v[i]
		if q.y > 1.52 or q.y < 0.0 or absf(q.x) > 0.27: continue
		var k := roundi(q.y * 10.0) * WX + clampi(roundi(q.x / 0.06) + 4, 0, 8)
		if q.z > a[k]: a[k] = q.z
	var b := a.duplicate()
	for y in WY:
		for x in WX:
			for d: int in [-1, 1]:
				if x + d >= 0 and x + d < WX: b[y * WX + x] = maxf(b[y * WX + x], a[y * WX + x + d] - 0.012)
	for r: Array in g.get_meta(&"skirt", {}).get("rings", []):  # the skirt hangs apart from the body, but it counts
		for x in WX:
			var s := clampf((x - 4) * 0.06 / r[1], -1, 1)
			var k := roundi(r[0] * 10.0) * WX + x
			if absf((x - 4) * 0.06) <= r[1] + 0.03: b[k] = maxf(b[k], sqrt(1.0 - s * s) * r[2] + r[3])
	for x in WX:
		var up := -1
		for y in range(WY - 1, -1, -1):
			if b[y * WX + x] > -1.0:
				if up > y + 1:
					for e in range(y + 1, up): b[e * WX + x] = lerpf(b[y * WX + x], b[up * WX + x], float(e - y) / (up - y))
				up = y
	return b
static func _grid(tail: bool, ring := false) -> ArrayMesh:
	var nu := 12 if tail else 60 if ring else 30
	var nv := 24 if ring else 40
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var cu := PackedFloat32Array()
	var ix := PackedInt32Array()
	for side in (1 if tail else 2):
		var base := v.size()
		for j in nv + 1:
			for i in nu + 1:
				var a := Vector2(float(i) / nu, float(j) / nv)
				v.append(Vector3(a.x, a.y, 0))
				n.append(Vector3(0, 0, 1))
				uv.append(Vector2(a.x * 0.35, a.y * 1.1) if tail else Vector2(a.x * 2.4, a.y * 1.1) if ring else Vector2(a.x * 0.62, a.y * 1.4))
				uv2.append(Vector2(45, 0))
				cu.append_array([a.x, a.y, -1.0 if side else 1.0, 15.0 if tail else 16.0 if ring else 17.0])
		for j in nv:
			for i in nu:
				var q := base + j * (nu + 1) + i
				var d := q + nu + 1
				for x: int in ([q, q + 1, d, q + 1, d + 1, d] if side == 0 else [q, d, q + 1, q + 1, d, d + 1]): ix.append(x)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_TEX_UV2] = uv2
	arr[Mesh.ARRAY_CUSTOM0] = cu
	arr[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	return m
func set_up(r: Rig, k: int, col: Color, layer: int, table: PackedFloat32Array) -> void:
	R = r
	kind = k
	back = table
	if cape_mesh == null:
		cape_mesh = _grid(false)
		tail_mesh = _grid(true)
		ring_mesh = _grid(false, true)
	if material_override == null:
		if k < 4: mesh = [cape_mesh, tail_mesh, tail_mesh, ring_mesh][k]
		var m: ShaderMaterial = r.mi.material_override.duplicate()
		m.shader = load("res://shaders/drape.gdshader")
		material_override = m
		custom_aabb = AABB(Vector3(-3, -2, -3), Vector3(6, 5, 6))
	var am := Human.want(r.look)
	girth = 1.0 + am.get("bulk", 0.0) * 0.1 if am is Dictionary else 1.0
	material_override.set_shader_parameter("dye", Vector3(col.r, col.g, col.b) * (0.86 if k in [1, 2] else 1.0))
	material_override.set_shader_parameter("kind", k)
	material_override.set_shader_parameter("surface", float(layer))
	skirt = maxf(0.0, _tab(0.0, 0.55) - 0.10) * 0.8
	var wd: float = Human.wide(r.look) * 0.1
	pin.clear()
	if k == 4:
		for i in gn: pin.append(home[i])
	elif k == 3:
		_ring()
		if p.size() != SN * SM: p.clear()
	elif k:
		seg = 0.104
		pin.append(Vector3(0, 0.97, 0.06))
		pin.append(Vector3(0, 0.915, maxf(0.13, _tab(0.0, 0.92) + 0.045)))
	else:
		wide.clear()
		for i in N:
			var a := (i / float(N - 1) - 0.5) * 2.0
			var x := a * (0.158 + wd)
			pin.append(Vector3(x, 1.487 - a * a * 0.022, maxf(0.05, _tab(x, 1.44) + 0.014) - a * a * 0.012))
		for j in M: wide.append((2.0 * (0.158 + wd) + 0.27 * j / (M - 1.0)) / (N - 1))
	if p.is_empty(): reset()
func reset() -> void:
	p.clear()
	last = _frame()
	if kind == 4:
		var w := R.sk.global_transform * R.sk.get_bone_global_pose(3) * Transform3D(Basis.IDENTITY, -R.rest[3])
		for q in home: p.append(w * q)
		o = p.duplicate()
		var z := PackedVector3Array()
		z.resize(54)
		material_override.set_shader_parameter("pts", z)
		material_override.set_shader_parameter("skull", R.sk.get_bone_global_pose(3) * Transform3D(Basis.IDENTITY, -R.rest[3]))
		return
	if kind == 3:
		for q in home: p.append(last * q)
	elif kind:
		for i in TN: p.append(last * (pin[i] if i < 2 else pin[1] + Vector3(0.004 * i, -seg * (i - 1) * 0.98, 0.012 * i)))
	else:
		for j in M:
			for i in N:
				var x := pin[i].x * (1.0 + 0.7 * j / (M - 1.0))
				p.append(last * Vector3(x, pin[i].y - j * seg, maxf(pin[i].z, _tab(x, pin[i].y - j * seg) + 0.03) + j * 0.004))
	o = p.duplicate()
	_show(last.affine_inverse() * p, last)
func _frame() -> Transform3D:
	return R.sk.global_transform * R.sk.get_bone_global_pose(0) * Transform3D(Basis.IDENTITY, -R.rest[0])
func _tab(x: float, y: float) -> float:
	if back.is_empty() or y > 1.5 or y < 0.0 or absf(x) > 0.26: return -9.0
	var fx := x / 0.06 + 4.0
	var fy := y * 10.0
	var i := clampi(int(fx), 0, WX - 2)
	var j := clampi(int(fy), 0, WY - 2)
	var k := j * WX + i
	fx = clampf(fx - i, 0, 1)
	fy -= j
	var a := back[k]
	var b := back[k + 1]
	var c := back[k + WX]
	var d := back[k + WX + 1]
	if minf(minf(a, b), minf(c, d)) < -1.0: return maxf(maxf(a, b), maxf(c, d)) if fx > 0.1 and fx < 0.9 and fy > 0.1 and fy < 0.9 else back[k + (1 if fx > 0.5 else 0) + (WX if fy > 0.5 else 0)]
	return lerpf(lerpf(a, b, fx), lerpf(c, d, fx), fy)
func _show(a: PackedVector3Array, w: Transform3D) -> void:
	material_override.set_shader_parameter("pts", (R.sk.global_transform.affine_inverse() * w) * a)
func _ring() -> void:  # the cut of the skirt, from the rings [y, width, depth, z] it used to be made of
	home.clear()
	dirs.clear()
	rowl.clear()
	rowr.clear()
	var y0: float = rings[0][0]
	var y1: float = rings[-1][0]
	for j in SM:
		var y := lerpf(y0, y1, j / (SM - 1.0))
		var k := 0
		while k < rings.size() - 2 and rings[k + 1][0] > y: k += 1
		var u := clampf((rings[k][0] - y) / maxf(rings[k][0] - rings[k + 1][0], 0.001), 0, 1)
		var rx := lerpf(rings[k][1], rings[k + 1][1], u)
		var rz := lerpf(rings[k][2], rings[k + 1][2], u)
		var z := lerpf(rings[k][3], rings[k + 1][3], u)
		for i in SN:
			var a := TAU * i / SN
			home.append(Vector3(sin(a) * rx, y, cos(a) * rz + z))
			if j == 0:
				pin.append(home[i])
				dirs.append(Vector3(sin(a), 0, cos(a)))
	for j in SM:
		var s := 0.0
		var d := 0.0
		for i in SN:
			s += home[j * SN + i].distance_to(home[j * SN + (i + 1) % SN])
			if j: d += home[j * SN + i].distance_to(home[j * SN - SN + i])
		rowr.append(s / SN * 1.03)
		rowl.append(d / SN)
	material_override.set_shader_parameter("ys", Vector2(y0, y1))
func _notification(w: int) -> void:
	if w == NOTIFICATION_PREDELETE and job >= 0: WorkerThreadPool.wait_for_task_completion(job)
func tick(dt: float) -> void:  # the outside: takes what has been worked out, and hands over the next step to another core
	if off: return
	if dt <= 0.0 or not is_inside_tree(): return
	if job >= 0:
		if not WorkerThreadPool.is_task_completed(job): return
		WorkerThreadPool.wait_for_task_completion(job)
		job = -1
		seen = out_
		if kind == 4:
			material_override.set_shader_parameter("pts", Transform3D((inp.sk as Transform3D).basis, Vector3.ZERO) * out_)
			material_override.set_shader_parameter("skull", (inp.sk as Transform3D) * (inp.H as Transform3D))
		else: material_override.set_shader_parameter("pts", (inp.sk as Transform3D) * out_)
	var cam := get_viewport().get_camera_3d()
	if cam == null or not R.sk.is_visible_in_tree(): return
	if R.mi.visible != visible: visible = R.mi.visible

	var fl: Variant = R.mi.get_instance_shader_parameter("flash")
	if fl != null and fl != flash_was:
		flash_was = fl
		set_instance_shader_parameter("flash", fl)
	var fa: Variant = R.mi.get_instance_shader_parameter("fade")
	if fa != null and fa != fade_was:
		fade_was = fa
		set_instance_shader_parameter("fade", fa)
	tick_n += 1
	if Engine.get_process_frames() != fr:
		fr = Engine.get_process_frames()
		busy = 0
	var far := cam.global_position.distance_to(R.global_position)
	var sh := R.mi.cast_shadow if far < 20.0 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if sh != cast_shadow: cast_shadow = sh
	if far > 45.0: return
	if (far > 16.0 or busy >= 14) and (tick_n + get_instance_id()) % 4 != 0: return
	busy += 1
	var hp := R.sk.get_bone_global_pose(0) * Transform3D(Basis.IDENTITY, -R.rest[0])
	var w := R.sk.global_transform * hp
	var bn := hp.affine_inverse()
	var J := {}
	for q: int in ([10, 11, 12, 13, 14, 15] if kind else [4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15]): J[q] = (bn * R.sk.get_bone_global_pose(q)).origin
	var W := G.world
	inp = {"w": w, "sk": hp, "dt": dt, "J": J, "C": bn * R.sk.get_bone_global_pose(2) * Transform3D(Basis.IDENTITY, -R.rest[2]), "S": R.S, "far": far, "ground": R.global_position, "ride": R.ride, "t": R.t,
		"wind": float(W.wind) if W and R.mi.material_override == W.m_out else 0.0,
		"tail": R.tail.seen if kind == 0 and R.tail else PackedVector3Array(), "ring": R.gown.seen if kind != 3 and R.gown else PackedVector3Array()}
	if kind == 4: inp.H = bn * R.sk.get_bone_global_pose(3) * Transform3D(Basis.IDENTITY, -R.rest[3])
	job = WorkerThreadPool.add_task(_step, true, "cloth")
func _step() -> void:  # the inside: runs beside the game and touches nothing of it
	var w: Transform3D = inp.w
	var inv := w.affine_inverse()
	var moved := w.origin - last.origin
	var from := inv
	if moved.length() > 4.0:  # carried off by a door or a carriage: the cloth comes along
		from = last.affine_inverse()
		moved = Vector3.ZERO
	var a: PackedVector3Array = from * p
	var b: PackedVector3Array = from * o
	last = w
	var h := clampf(inp.dt, 1.0 / 144, 1.0 / 30)
	var ratio := h / lh
	lh = h
	var T: float = inp.t
	var up := (inv.basis * Vector3.UP).normalized()
	var gust: float = inp.wind * (0.55 + 0.45 * sin(T * 1.9 + w.origin.x)) * 2.2
	var f := up * (-9.8 / float(inp.S)) + inv.basis * (Vector3(0.8, 0.0, 0.6) * gust)
	var u := inv.basis * moved
	var damp := pow(0.984 if kind < 3 else 0.972, h * 60.0) * ratio
	var np := pin.size()
	var P0: PackedVector3Array = pin.duplicate()
	var C: Transform3D = inp.C
	if kind == 0: P0 = C * P0
	elif kind == 4: P0 = (inp.H as Transform3D) * P0
	var top := 0.10 * h * 60.0
	for i in a.size():
		if i < np:
			a[i] = P0[i]
			b[i] = P0[i]
			continue
		var v := (a[i] - b[i]) * damp
		var rel := v - u
		var ln := rel.length()
		if ln > top: v = u + rel * (top / ln)
		b[i] = a[i]
		var ff := f
		if kind == 1 or kind == 2: ff.x += sin(T * 1.7 - i * 0.55) * 2.6 * (i / 9.0)
		a[i] += v + ff * h * h
	var J: Dictionary = inp.J
	var gd: float = up.dot(inv * (inp.ground as Vector3)) + 0.014
	if kind == 4:
		_mane_step(a, b, inp.H, C, up, gd, u, h)
		p = w * a
		o = w * b
		return
	if kind == 3: _skirt_step(a, b, J, up, gd, u)
	else: _hang_step(a, b, J, C, up, gd if not inp.ride else up.dot(Vector3(0, 0.90, 0)), u, np)
	out_ = a
	p = w * a
	o = w * b
const HOLD := [1.0, 0.45, 0.10, 0.03, 0.016, 0.010]  # near the roots it keeps its cut, further down it hangs as it likes
func _mane_step(a: PackedVector3Array, b: PackedVector3Array, H: Transform3D, C: Transform3D, up: Vector3, gd: float, u: Vector3, h: float) -> void:
	var Hi := H.affine_inverse()
	var Ci := C.affine_inverse()
	var er := Vector3(0.085, 0.112, 0.103) * hs
	var ec := Vector3(0, 1.53 + (1.655 - 1.53) * hs, 0.010)
	var over := 0.030 if R.cape else 0.012
	for k in range(gn, a.size()):
		var y := home[k].y
		a[k] = a[k].lerp((H * home[k]).lerp(C * home[k], smoothstep(1.60, 1.43, y) * 0.9), 1.0 - pow(1.0 - HOLD[k / gn], h * 60.0))
	for it in 3:
		for k in range(gn, a.size()):
			var d := a[k] - a[k - gn]
			var l := maxf(d.length(), 0.0001)
			var want := kl[k]
			if l > want or l < want * 0.6:
				d *= (l - (want if l > want else want * 0.6)) / l
				if k < gn * 2: a[k] -= d
				else:
					a[k] -= d * 0.65
					a[k - gn] += d * 0.35
		if it == 1: continue
		for k in range(gn, a.size()):
			var q := a[k]
			var hit := false
			var e := (Hi * q - ec) / er
			var el := e.length()
			if el < 1.0 and el > 0.001:
				q = H * (ec + e / el * er)
				hit = true
			var c := Ci * q
			if c.y < 1.53 and c.y > 0.75:
				var f := Human.fall(c.y) - Vector2(0.006, 0.006)
				var s := Vector2(c.x / f.x, (c.z - 0.008) / f.y)
				var sl := s.length()
				if sl < 1.0 and sl > 0.001:
					s /= sl
					c = Vector3(s.x * f.x, c.y, s.y * f.y + 0.008)
					hit = true
				if c.z > 0.0:
					var z := _tab(c.x, c.y)
					if z > -1.0 and c.z < z + over:
						c.z = z + over
						hit = true
				if hit: q = C * c
			if hit: b[k] = b[k].lerp(q - u, 0.2)
			var dg := up.dot(q) - gd - 0.01
			if dg < 0.0:
				q -= up * dg
				b[k] = b[k].lerp(q, 0.5)
			a[k] = q
	var r := PackedVector3Array()  # how far every knot is from where the head alone would carry it
	r.resize(54)
	for j in 6:
		for i in 6:
			var k := j * gn + i * gn / 6
			r[j * 6 + i] = a[k] - H * home[k]
	out_ = r
func _skirt_step(a: PackedVector3Array, b: PackedVector3Array, J: Dictionary, up: Vector3, gd: float, u: Vector3) -> void:
	var pad := 0.004 + 0.062 * clampf((home[0].y - home[-1].y - 0.25) * 1.5, 0, 1)  # long robes have knots far apart
	var caps := []  # the legs, turned so that every string sees them as lying behind it
	for i in SN:
		var e := dirs[i]
		var x := Vector3(e.z, 0, -e.x)
		var l: Array[PackedFloat32Array] = []
		var B := Basis(Vector3(x.x, 0, e.x), Vector3.UP, Vector3(x.z, 0, e.z))
		for q: Array in [[10, 11, 0.094, 0.070], [11, 12, 0.070, 0.058], [13, 14, 0.094, 0.070], [14, 15, 0.070, 0.058]]: _cap(l, B * J[q[0]], B * J[q[1]], q[2] * girth + pad, q[3] * girth + pad)
		caps.append(l)
	for it in 3:
		for j in range(1, SM):
			var rl := rowl[j]
			var rw := rowr[j]
			for i in SN:
				var k := j * SN + i
				var d := a[k] - a[k - SN]
				var l := maxf(d.length(), 0.0001)
				if l > rl or l < rl * 0.7:
					d *= (l - (rl if l > rl else rl * 0.7)) / l
					if j == 1: a[k] -= d
					else:
						a[k] -= d * 0.65
						a[k - SN] += d * 0.35
				var n := j * SN + (i + 1) % SN
				d = a[n] - a[k]
				l = maxf(d.length(), 0.0001)
				d *= (l - rw) / l * (0.5 if l > rw else 0.16)
				a[k] += d
				a[n] -= d
		if it == 1: continue
		for i in SN:
			var e := dirs[i]
			var xv := Vector3(e.z, 0, -e.x)
			var l: Array[PackedFloat32Array] = caps[i]
			for j in range(1, SM):
				var k := j * SN + i
				var q := a[k]
				var hq := home[k]
				var r := maxf(q.dot(e), hq.dot(e) * [1.0, 0.94, 0.70, 0.50, 0.42][j])
				var qx := q.dot(xv)
				for c in l: r = maxf(r, _over(c, qx, q.y, 0.020) + 0.0)
				var d := r - q.dot(e)
				if d > 0.0001:
					q += e * d
					b[k] = b[k].lerp(q - u, 0.25)
				var dg := up.dot(q) - gd
				if dg < 0.0: q -= up * dg
				a[k] = q
static func _over(c: PackedFloat32Array, x: float, y: float, mg: float) -> float:  # how far a limb reaches out at this spot
	if x < c[8] - mg or x > c[9] + mg or y < c[10] - mg or y > c[11] + mg: return -9.0
	var ex := c[3] - c[0]
	var ey := c[4] - c[1]
	var e2 := ex * ex + ey * ey
	var t := clampf(((x - c[0]) * ex + (y - c[1]) * ey) / e2, 0, 1) if e2 > 0.0004 else (1.0 if c[5] > c[2] else 0.0)
	var r := lerpf(c[6], c[7], t) + mg
	var dx := x - c[0] - ex * t
	var dy := y - c[1] - ey * t
	var d2 := r * r - dx * dx - dy * dy
	return lerpf(c[2], c[5], t) + sqrt(d2) if d2 > 0.0 else -9.0
func _hang_step(a: PackedVector3Array, b: PackedVector3Array, J: Dictionary, C: Transform3D, up: Vector3, gd: float, u: Vector3, np: int) -> void:
	# the limbs, as capsules seen from behind: x0 y0 z0, x1 y1 z1, thickness
	var caps: Array[PackedFloat32Array] = []
	for q: Array in [[10, 11, 0.092 + skirt, 0.066 + skirt], [11, 12, 0.068 + skirt * 0.6, 0.058], [13, 14, 0.092 + skirt, 0.066 + skirt], [14, 15, 0.068 + skirt * 0.6, 0.058], [4, 5, 0.066, 0.052], [5, 6, 0.056, 0.044], [7, 8, 0.066, 0.052], [8, 9, 0.056, 0.044]]:
		if kind and q[0] < 10: continue
		_cap(caps, J[q[0]], J[q[1]], q[2] * girth, q[3] * girth)
	for q: int in [12, 15]: _cap(caps, J[q], J[q] + Vector3(0, -0.04, 0.03), 0.055, 0.045)  # heels
	var step := 2 if inp.far > 6.0 else 1
	var rg: PackedVector3Array = inp.ring  # the skirt under it
	if rg.size() == SN * SM:
		for i: int in [8, 9, 0, 1, 2]:
			for j in range(0, SM - 1, step): _cap(caps, rg[j * SN + i], rg[mini(j + step, SM - 1) * SN + i], 0.048, 0.052)
	if kind == 0:
		for q: int in [6, 9]: _cap(caps, J[q], J[q] + (J[q] - J[q - 1]).normalized() * 0.13, 0.044, 0.04)
		_cap(caps, C * Vector3(0, 1.56, 0.012), C * Vector3(0, 1.74, 0.012), 0.10, 0.10)
		var tl: PackedVector3Array = inp.tail
		if not tl.is_empty():
			for i in range(0, TN - 1, step):
				var e := mini(i + step, TN - 1)
				_cap(caps, tl[i], tl[e], R.tail._thick(i) + 0.012, R.tail._thick(e) + 0.012)
	# how the upper body leans away from the hips
	var lean := PackedFloat32Array()
	for j in WY:
		var y := j * 0.1
		lean.append(((C * Vector3(0, y, 0.1)).z - 0.1) * clampf((y - 1.02) / 0.22, 0, 1))
	var twist := C.basis.x.z
	for it in 3:
		if kind:
			for i in range(2, TN):
				var d := a[i] - a[i - 1]
				var l := maxf(d.length(), 0.0001)
				var c := d * ((l - seg) / l)
				if i == 2: a[i] -= c
				else:
					a[i] -= c * 0.62
					a[i - 1] += c * 0.38
				d = a[i] - a[i - 2]
				l = maxf(d.length(), 0.0001)
				if l < seg * 1.72: a[i] += d * ((seg * 1.72 - l) / l) * 0.5
		else:
			for j in range(1, M):
				var rw := wide[j]
				for i in N:
					var k := j * N + i
					var d := a[k] - a[k - N]
					var l := d.length()
					if l > seg:
						d *= (l - seg) / l
						if j == 1: a[k] -= d
						else:
							a[k] -= d * 0.65
							a[k - N] += d * 0.35
					elif l < seg * 0.55 and l > 0.0001: a[k] += d * ((seg * 0.55 - l) / l) * 0.5
					if i > 0:
						d = a[k] - a[k - 1]
						l = maxf(d.length(), 0.0001)
						d *= (l - rw) / l * (0.5 if l > rw else 0.30)
						a[k] -= d
						a[k - 1] += d
		if it == 1: continue
		for i in range(np, a.size()):
			var q := a[i]
			if kind == 0:  # never longer than it was cut
				var t0 := a[i % N]
				var d := q - t0
				var m := seg * 1.03 * (i / N) + 0.03
				if d.length_squared() > m * m: q = t0 + d.normalized() * m
			var mg := (0.016 if q.y > 1.3 else 0.024) if kind == 0 else _thick(i) + 0.012
			var z := _tab(q.x, q.y)
			if z > -1.0: z += lean[clampi(roundi(q.y * 10.0), 0, WY - 1)] + (twist * q.x if q.y > 1.1 else 0.0)
			for c in caps: z = maxf(z, _over(c, q.x, q.y, mg) - mg)
			if z > -1.0 and q.z < z + mg:
				q.z = z + mg
				b[i] = b[i].lerp(q - u, 0.25)  # it drags a little over the body
			var dg := up.dot(q) - gd - (_thick(i) if kind else 0.0)
			if dg < 0.0:
				q -= up * dg
				b[i] = b[i].lerp(q, 0.5)
			a[i] = q
func _thick(i: int) -> float:
	var v := i / 9.0
	return lerpf(0.056, 0.008, pow(v, 0.8)) if kind < 2 else lerpf(0.040, 0.012, v) + 0.026 * exp(-pow((v - 0.72) / 0.2, 2.0))
static func _cap(l: Array[PackedFloat32Array], a: Vector3, b: Vector3, ra: float, rb: float) -> void:
	var r := maxf(ra, rb)
	l.append(PackedFloat32Array([a.x, a.y, a.z, b.x, b.y, b.z, ra, rb, minf(a.x, b.x) - r, maxf(a.x, b.x) + r, minf(a.y, b.y) - r, maxf(a.y, b.y) + r]))
