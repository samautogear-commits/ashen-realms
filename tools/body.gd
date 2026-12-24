extends SceneTree
# Sculpts the people of Ashen Realms once, off-line: smooth body, head, ear and hand from blended shapes, cut into parts that clothes can cover, with a list of ways to reshape them.
# run: Godot --headless --path game --script ../tools/body.gd      writes game/baked/body.dat
const J := Vector3(0.176, 1.44, 0.0)     # shoulder joint
const TILT := 0.46                         # arms are held away from the body while it is sculpted
const ML := 1.5955                         # where the lips meet
static var FINE := true
static func cone(p: Vector3, a: Vector3, b: Vector3, r0: float, r1: float) -> float:
	var d := b - a
	var h := clampf((p - a).dot(d) / d.length_squared(), 0, 1)
	return (p - a - d * h).length() - lerpf(r0, r1, h)
static func ell(p: Vector3, c: Vector3, r: Vector3) -> float:
	var q := (p - c) / r
	var k := q.length()
	var k2 := (q / r).length()
	return k * (k - 1.0) / maxf(k2, 0.0001)
static func su(a: float, b: float, k: float) -> float:
	var h := maxf(k - absf(a - b), 0.0) / k
	return minf(a, b) - h * h * k * 0.25
static func ss(a: float, b: float, k: float) -> float:
	return -su(-a, b, k)
static func body(q: Vector3) -> float:
	var p := Vector3(absf(q.x), q.y, q.z)
	var t := 9.0
	if p.y > 0.7:
		t = ell(p, Vector3(0, 0.955, 0.006), Vector3(0.158, 0.13, 0.108))
		t = su(t, ell(p, Vector3(0, 1.10, 0.0), Vector3(0.128, 0.16, 0.09)), 0.05)
		t = su(t, ell(p, Vector3(0, 1.27, 0.004), Vector3(0.152, 0.205, 0.108)), 0.05)
		t = su(t, ell(p, Vector3(0.066, 1.345, -0.052), Vector3(0.086, 0.076, 0.042)), 0.045)
		t = su(t, ell(p, Vector3(0.078, 1.34, 0.052), Vector3(0.085, 0.125, 0.056)), 0.04)
		t = su(t, ell(p, Vector3(0.068, 0.925, 0.055), Vector3(0.08, 0.085, 0.068)), 0.035)
		t = su(t, cone(p, Vector3(0.02, 1.512, 0.022), Vector3(0.15, 1.448, 0.008), 0.04, 0.036), 0.045)
		t = su(t, cone(p, Vector3(0, 1.45, 0.014), Vector3(0, 1.60, 0.0), 0.058, 0.05), 0.035)
	if p.y < 1.1:
		var g := cone(p, Vector3(0.086, 0.90, 0.0), Vector3(0.1, 0.5, 0.0), 0.082, 0.05)
		g = su(g, ell(p, Vector3(0.096, 0.74, -0.022), Vector3(0.068, 0.17, 0.065)), 0.03)
		g = su(g, cone(p, Vector3(0.1, 0.5, 0.0), Vector3(0.105, 0.09, 0.008), 0.048, 0.034), 0.03)
		g = su(g, ell(p, Vector3(0.103, 0.36, 0.022), Vector3(0.049, 0.12, 0.05)), 0.03)
		g = su(g, ell(p, Vector3(0.1, 0.5, -0.026), Vector3(0.034, 0.04, 0.03)), 0.02)
		g = su(g, cone(p, Vector3(0.105, 0.05, 0.035), Vector3(0.112, 0.036, -0.13), 0.041, 0.033), 0.03)
		g = maxf(g, -p.y - 0.0)
		t = su(t, g, 0.035)
	if p.x > 0.08 and p.y > 0.8:
		var o := Basis(Vector3.BACK, -TILT) * (p - J) + J  # into the hanging pose
		var a := cone(o, Vector3(0.18, 1.42, 0.0), Vector3(0.204, 1.17, 0.0), 0.046, 0.037)
		a = su(a, ell(o, Vector3(0.182, 1.415, 0.0), Vector3(0.0455, 0.075, 0.053)), 0.03)
		a = su(a, ell(o, Vector3(0.19, 1.29, -0.012), Vector3(0.04, 0.085, 0.044)), 0.025)
		a = su(a, cone(o, Vector3(0.204, 1.17, 0.0), Vector3(0.221, 0.90, -0.005), 0.037, 0.0255), 0.02)
		a = su(a, ell(o, Vector3(0.208, 1.09, 0.0), Vector3(0.038, 0.08, 0.042)), 0.025)
		t = su(t, a, 0.045)
	return t
# the head, slice by slice, from average measurements of grown people: height, half width, where it is widest, front, back
const SL := [[1.5508, 0.004, -0.062, -0.066, -0.058], [1.5535, 0.019, -0.055, -0.0795, -0.040], [1.559, 0.029, -0.044, -0.0865, -0.018], [1.567, 0.0375, -0.032, -0.0888, 0.002], [1.578, 0.0445, -0.020, -0.0868, 0.022], [1.590, 0.0495, -0.010, -0.0868, 0.044], [1.604, 0.0535, -0.004, -0.0878, 0.062], [1.620, 0.0580, -0.006, -0.0880, 0.078], [1.636, 0.0632, -0.010, -0.0872, 0.090], [1.650, 0.0675, -0.012, -0.0855, 0.098], [1.665, 0.0692, -0.008, -0.0838, 0.103], [1.681, 0.0695, 0.0, -0.0872, 0.106], [1.697, 0.0712, 0.008, -0.0872, 0.107], [1.716, 0.0735, 0.014, -0.0842, 0.105], [1.735, 0.0728, 0.018, -0.0760, 0.099], [1.752, 0.0665, 0.020, -0.0610, 0.087], [1.766, 0.0545, 0.021, -0.0405, 0.070], [1.7755, 0.0385, 0.021, -0.0190, 0.052], [1.7805, 0.0200, 0.020, 0.0030, 0.034], [1.7820, 0.0040, 0.019, 0.0150, 0.023]]
static func skull(p: Vector3) -> float:
	var y := clampf(p.y, SL[0][0], SL[-1][0])
	var i := 0
	while i < SL.size() - 2 and SL[i + 1][0] < y: i += 1
	var a: Array = SL[maxi(i - 1, 0)]
	var b: Array = SL[i]
	var c: Array = SL[i + 1]
	var d: Array = SL[mini(i + 2, SL.size() - 1)]
	var u: float = (y - b[0]) / (c[0] - b[0])
	var q := []
	for k in range(1, 5): q.append(cubic_interpolate_in_time(b[k], c[k], a[k], d[k], u, c[0] - b[0], a[0] - b[0] - (0.001 if i == 0 else 0.0), d[0] - b[0] + (0.001 if i + 2 >= SL.size() else 0.0)))
	var w: float = maxf(q[0], 0.002)
	var z: float = p.z - q[1]
	var dz: float = maxf(q[1] - q[2] if z < 0 else q[3] - q[1], 0.002)
	var n := 2.12 if z < 0 else 2.0
	var r := pow(pow(absf(p.x) / w, n) + pow(absf(z) / dz, n), 1.0 / n)
	var l := Vector2(p.x, z).length()
	var e := l - l / maxf(r, 0.02)
	if p.y > SL[-1][0]: e = maxf(e, 0.0) + p.y - SL[-1][0]
	elif p.y < SL[0][0]: e = maxf(e, 0.0) + SL[0][0] - p.y
	return e
static func head(q: Vector3) -> float:
	var p := Vector3(absf(q.x), q.y, q.z)
	var t := skull(p)
	t = su(t, cone(p, Vector3(0.047, 1.600, 0.0), Vector3(0.024, 1.563, -0.062), 0.0085, 0.0085), 0.016)  # jawbone
	t = su(t, ell(p, Vector3(0, 1.5635, -0.0785), Vector3(0.0165, 0.0105, 0.0125)), 0.012)  # chin
	t = su(t, ell(p, Vector3(0, 1.6005, -0.0715), Vector3(0.0295, 0.021, 0.0215)), 0.020)
	t = su(t, ell(p, Vector3(0.0365, 1.6195, -0.0435), Vector3(0.0205, 0.0300, 0.0300)), 0.034)  # the soft of the cheek
	t = su(t, ell(p, Vector3(0.0440, 1.6420, -0.0490), Vector3(0.0165, 0.0115, 0.0180)), 0.030)  # cheekbone
	t = su(t, cone(p, Vector3(0.011, 1.6835, -0.0830), Vector3(0.045, 1.6835, -0.0635), 0.0056, 0.0050), 0.013)
	t = ss(t, (p - Vector3(0.0315, 1.6650, -0.0895)).length() - 0.0168, 0.016)
	# nose
	t = su(t, ell(p, Vector3(0, 1.640, -0.0855), Vector3(0.0125, 0.021, 0.0125)), 0.010)
	t = su(t, cone(p, Vector3(0, 1.6745, -0.0838), Vector3(0, 1.6310, -0.1030), 0.0058, 0.0076), 0.0085)
	t = su(t, ell(p, Vector3(0.0118, 1.6262, -0.0935), Vector3(0.0062, 0.0062, 0.0090)), 0.0050)
	if FINE: t = ss(t, ell(p, Vector3(0.0066, 1.6196, -0.0965), Vector3(0.0032, 0.0030, 0.0046)), 0.0022)
	# eyelids: a ball round the eye with an almond cut in it
	var ec := Vector3(0.0315, 1.6645, -0.0640)
	var lid := (p - ec).length() - 0.0150
	var ax := (p.x - ec.x) / 0.0148
	var open := 0.0050 * pow(maxf(0.0, 1.0 - ax * ax), 0.62)
	var slit := maxf(absf(p.y - ec.y + 0.0004 - ax * 0.0009) - open, p.z - ec.z + 0.002)
	t = su(t, lid, 0.0048)
	if absf(p.x - ec.x) < 0.0148: t = maxf(t, -maxf(slit, 0.0118 - (p - ec).length()))
	t = su(t, cone(p, Vector3(0.0200, 1.6735, -0.0735), Vector3(0.0420, 1.6740, -0.0690), 0.0030, 0.0030), 0.007)  # the fold above the eye
	# lips
	t = su(t, ell(p, Vector3(0.0095, 1.6004, -0.0890), Vector3(0.0170, 0.0045, 0.0068)), 0.0045)
	t = su(t, ell(p, Vector3(0.0, 1.5893, -0.0872), Vector3(0.0205, 0.0056, 0.0078)), 0.0050)
	t = ss(t, ell(p, Vector3(0, 1.6100, -0.0975), Vector3(0.0030, 0.0065, 0.0030)), 0.004)
	if FINE and p.x < 0.0265 and p.z < -0.07: t = ss(t, absf(p.y - ML) - 0.0006, 0.0032)
	return t
static func ear(p: Vector3) -> float:
	var q := Basis(Vector3.RIGHT, 0.18) * Basis(Vector3.UP, 0.42) * (p - Vector3(0.0745, 1.654, 0.01))
	var t := ell(q, Vector3.ZERO, Vector3(0.0065, 0.031, 0.0175))
	t = su(t, ell(q, Vector3(-0.004, -0.024, -0.005), Vector3(0.006, 0.01, 0.008)), 0.006)
	return ss(t, ell(q, Vector3(0.008, 0.002, -0.002), Vector3(0.0065, 0.02, 0.0105)), 0.004)
static func hand(p: Vector3) -> float:  # right hand, loosely closed round whatever it holds
	var t := cone(p, Vector3(0.2215, 0.925, -0.005), Vector3(0.223, 0.895, -0.004), 0.0245, 0.025)
	t = su(t, ell(p, Vector3(0.226, 0.868, -0.004), Vector3(0.0165, 0.042, 0.037)), 0.02)
	for i in 4:
		var z := -0.031 + i * 0.0185
		var l: float = [0.0, 0.004, 0.002, -0.006][i]
		var a := Vector3(0.2275, 0.842, z)
		var b := Vector3(0.2215, 0.806 - l, z * 1.02)
		var c := Vector3(0.1975, 0.799 - l, z * 1.02)
		var d := Vector3(0.1875, 0.819 - l, z)
		var f := minf(cone(p, a, b, 0.0098, 0.0092), minf(cone(p, b, c, 0.0092, 0.0086), cone(p, c, d, 0.0086, 0.0074)))
		t = su(t, f, 0.0055)
	var th := minf(cone(p, Vector3(0.219, 0.893, -0.029), Vector3(0.203, 0.855, -0.05), 0.0135, 0.0108), cone(p, Vector3(0.203, 0.855, -0.05), Vector3(0.188, 0.829, -0.044), 0.0105, 0.0085))
	return su(t, th, 0.012)
static func steps(a: Array) -> PackedFloat32Array:  # [from, step, to, step, to ...]
	var o := PackedFloat32Array([a[0]])
	var i := 1
	while i < a.size():
		var n := maxi(1, roundi((a[i + 1] - o[-1]) / a[i]))
		var s: float = o[-1]
		for k in n: o.append(s + (a[i + 1] - s) * (k + 1) / n)
		i += 2
	return o
static func both(a: PackedFloat32Array) -> PackedFloat32Array:
	var o := PackedFloat32Array()
	for i in range(a.size() - 1, 0, -1): o.append(-a[i])
	o.append_array(a)
	return o
func nets(f: Callable, X: PackedFloat32Array, Y: PackedFloat32Array, Z: PackedFloat32Array) -> Dictionary:
	var nx := X.size()
	var ny := Y.size()
	var nz := Z.size()
	var d := PackedFloat32Array()
	d.resize(nx * ny * nz)
	for k in nz: for j in ny: for i in nx: d[i + nx * (j + ny * k)] = f.call(Vector3(X[i], Y[j], Z[k]))
	var id := PackedInt32Array()
	id.resize(d.size())
	id.fill(-1)
	var P := PackedVector3Array()
	var N := PackedVector3Array()
	for k in nz - 1: for j in ny - 1: for i in nx - 1:
		var c := Vector3.ZERO
		var n := 0
		var o := i + nx * (j + ny * k)
		for e: Array in E:
			var a: int = o + e[0].x + nx * (e[0].y + ny * e[0].z)
			var b: int = o + e[1].x + nx * (e[1].y + ny * e[1].z)
			if (d[a] < 0) != (d[b] < 0):
				var t := d[a] / (d[a] - d[b])
				var pa := Vector3(X[i + e[0].x], Y[j + e[0].y], Z[k + e[0].z])
				c += pa.lerp(Vector3(X[i + e[1].x], Y[j + e[1].y], Z[k + e[1].z]), t)
				n += 1
		if n:
			id[o] = P.size()
			P.append(c / n)
	for i in P.size():
		var p := P[i]
		var g := Vector3.UP
		for r in 3:
			var h := 0.0006
			g = Vector3(f.call(p + Vector3(h, 0, 0)) - f.call(p - Vector3(h, 0, 0)), f.call(p + Vector3(0, h, 0)) - f.call(p - Vector3(0, h, 0)), f.call(p + Vector3(0, 0, h)) - f.call(p - Vector3(0, 0, h))).normalized()
			if r < 2: p -= g * clampf(f.call(p), -0.006, 0.006) * 0.8
		P[i] = p
		N.append(g)
	var T := PackedInt32Array()
	for k in range(1, nz - 1): for j in range(1, ny - 1): for i in range(1, nx - 1):
		var o := i + nx * (j + ny * k)
		for ax in 3:
			var st: int = [1, nx, nx * ny][ax]
			if (d[o] < 0) == (d[o + st] < 0): continue
			var u: int = [nx, nx * ny, 1][ax]
			var w: int = [nx * ny, 1, nx][ax]
			var q := [id[o], id[o - u], id[o - u - w], id[o - w]]
			if q.has(-1): continue
			if d[o] < 0: q.reverse()
			if P[q[0]].distance_squared_to(P[q[2]]) < P[q[1]].distance_squared_to(P[q[3]]): T.append_array([q[0], q[1], q[2], q[0], q[2], q[3]])
			else: T.append_array([q[1], q[2], q[3], q[1], q[3], q[0]])
	# Godot wants clockwise fronts
	var fl := 0
	for i in range(0, T.size(), 3):
		var fn := (P[T[i + 2]] - P[T[i]]).cross(P[T[i + 1]] - P[T[i]])
		if fn.dot(N[T[i]] + N[T[i + 1]] + N[T[i + 2]]) < 0: fl += 1
	if fl * 2 > T.size() / 3:
		for i in range(0, T.size(), 3):
			var x := T[i]
			T[i] = T[i + 1]
			T[i + 1] = x
	return {"P": P, "N": N, "T": T}
var E := []
static func g3(p: Vector3, c: Vector3, r: float) -> float:
	return exp(-(p - c).length_squared() / (r * r))
func _init() -> void:
	for a in 8: for b in 3:
		if not a & (1 << b): E.append([Vector3i(a & 1, a >> 1 & 1, a >> 2 & 1), Vector3i((a | 1 << b) & 1, (a | 1 << b) >> 1 & 1, (a | 1 << b) >> 2 & 1)])
	var t0 := Time.get_ticks_msec()
	var out := {}
	for lod in 2:
		body_(lod, out)
	var m: Dictionary
	# ---- head ----
	t0 = Time.get_ticks_msec()
	for lod in 2:
		head_(lod, out)
	m = nets(ear, steps([0.055, 0.0042, 0.1]), steps([1.612, 0.0055, 1.695]), steps([-0.022, 0.0048, 0.045]))
	out.ear = {"P": m.P, "N": m.N, "T": m.T}
	m = nets(hand, steps([0.168, 0.0085, 0.258]), steps([0.77, 0.0085, 0.965]), steps([-0.075, 0.0075, 0.045]))
	out.hand = {"P": m.P, "N": m.N, "T": m.T}
	print("hand ", m.P.size(), " points ", m.T.size() / 3)
	var f := FileAccess.open("res://baked/body.dat", FileAccess.WRITE)
	f.store_var(out)
	f.close()
	print("saved ", FileAccess.open("res://baked/body.dat", FileAccess.READ).get_length())
	quit()
func head_(lod: int, out: Dictionary) -> void:
	FINE = lod == 1
	var m: Dictionary
	if lod == 1: m = nets(head, both(steps([0.0, 0.0052, 0.0148, 0.0032, 0.0482, 0.01, 0.095])), steps([1.53, 0.008, 1.583, 0.0025, 1.603, 0.0048, 1.6525, 0.0028, 1.677, 0.005, 1.695, 0.0145, 1.815]), steps([-0.128, 0.0052, -0.064, 0.0105, -0.035, 0.0165, 0.125]))
	else: m = nets(head, both(steps([0.0, 0.0085, 0.017, 0.0058, 0.046, 0.0165, 0.095])), steps([1.53, 0.0135, 1.5835, 0.0048, 1.6027, 0.0095, 1.6525, 0.005, 1.6775, 0.012, 1.69, 0.022, 1.815]), steps([-0.128, 0.0085, -0.06, 0.02, 0.125]))
	var P: PackedVector3Array = m.P
	var N: PackedVector3Array = m.N
	var T: PackedInt32Array = m.T
	var cut := {}
	for i in P.size():
		if absf(P[i].y - ML) < (0.00125 if lod == 1 else 0.0) and absf(P[i].x) < 0.0238 and P[i].z < -0.065:
			P[i].y = ML
			cut[i] = -1
	var low := {}
	for i: int in cut:
		low[i] = P.size()
		P.append(P[i] + Vector3(0, -0.0002, 0))
		N.append(N[i])
	for i in range(0, T.size(), 3):
		if (P[T[i]].y + P[T[i + 1]].y + P[T[i + 2]].y) / 3 < ML:
			for k in 3: if low.has(T[i + k]): T[i + k] = low[T[i + k]]
	var U := PackedVector2Array()
	for p in P: U.append(Vector2(atan2(p.x, -p.z) * 0.09, -p.y))
	var jaw := PackedFloat32Array()
	var isl := {}
	for i: int in low.values(): isl[i] = 1
	for i in P.size():
		var p := P[i]
		var line := lerpf(1.632, ML, smoothstep(0.0, -0.085, p.z))
		var w := smoothstep(line + 0.012, line - 0.012, p.y) * smoothstep(0.03, -0.01, p.z)
		if absf(p.x) < 0.0238 and p.z < -0.065:
			var mid := smoothstep(0.0265, 0.018, absf(p.x))
			w = lerpf(w, 1.0 if p.y < ML - 0.0001 or isl.has(i) else 0.0, mid)
		jaw.append(w)
	var mo := {}
	var add := func(nm: String, f: Callable) -> void:
		var ix := PackedInt32Array()
		var dv := PackedVector3Array()
		for i in P.size():
			var q: Vector3 = f.call(P[i], -1.0 if P[i].x < 0 else 1.0, N[i])
			if q.length_squared() > 1e-8:
				ix.append(i)
				dv.append(q)
		mo[nm] = [ix, dv]
	var NT := Vector3(0, 1.637, -0.104)
	var nose := func(p: Vector3) -> float: return exp(-pow(p.x / 0.017, 2) - pow((p.y - 1.642) / 0.024, 2)) * smoothstep(-0.076, -0.094, p.z)
	add.call("nosel", func(p: Vector3, _s: float, _n: Vector3) -> Vector3: return Vector3(0, 0, -0.022) * nose.call(p) * smoothstep(1.685, 1.635, p.y))
	add.call("nosew", func(p: Vector3, _s: float, _n: Vector3) -> Vector3: return Vector3(p.x * 0.75, 0, 0) * g3(p, Vector3(0, 1.633, -0.1), 0.02))
	add.call("nosed", func(p: Vector3, _s: float, _n: Vector3) -> Vector3: return Vector3(0, -0.011, 0) * g3(p, NT, 0.017))
	add.call("bridge", func(p: Vector3, _s: float, _n: Vector3) -> Vector3: return Vector3(0, 0, -0.012) * g3(p, Vector3(0, 1.664, -0.092), 0.013))
	add.call("jaww", func(p: Vector3, s: float, _n: Vector3) -> Vector3: return Vector3(s * 0.019, 0, 0) * exp(-pow((p.y - 1.588) / 0.03, 2)) * smoothstep(0.008, 0.045, absf(p.x)))
	add.call("chinl", func(p: Vector3, _s: float, _n: Vector3) -> Vector3: return Vector3(0, -0.02, 0) * smoothstep(1.587, 1.55, p.y) * smoothstep(-0.02, -0.06, p.z))
	add.call("chinf", func(p: Vector3, _s: float, _n: Vector3) -> Vector3: return Vector3(0, 0, -0.018) * g3(p, Vector3(0, 1.555, -0.085), 0.022))
	add.call("cheekb", func(p: Vector3, s: float, n: Vector3) -> Vector3: return (n * 0.5 + Vector3(s * 0.5, 0, -0.4)) * 0.013 * g3(p, Vector3(s * 0.05, 1.646, -0.065), 0.019))
	add.call("cheekf", func(p: Vector3, s: float, n: Vector3) -> Vector3: return n * 0.015 * g3(p, Vector3(s * 0.045, 1.608, -0.058), 0.03))
	add.call("brow", func(p: Vector3, s: float, _n: Vector3) -> Vector3: return Vector3(0, -0.001, -0.009) * g3(Vector3(p.x, p.y, 0), Vector3(s * 0.027, 1.687, 0), 0.017) * smoothstep(-0.05, -0.075, p.z))
	add.call("lips", func(p: Vector3, _s: float, _n: Vector3) -> Vector3: return Vector3(0, (p.y - ML) * 0.75, -0.005) * exp(-pow(p.x / 0.018, 2) - pow((p.y - ML) / 0.008, 2)) * smoothstep(-0.078, -0.088, p.z))
	add.call("mouthw", func(p: Vector3, _s: float, _n: Vector3) -> Vector3: return Vector3(p.x * 0.4, 0, 0.0) * g3(Vector3(p.x, p.y, p.z), Vector3(0, ML, -0.09), 0.026))
	add.call("smile", func(p: Vector3, s: float, _n: Vector3) -> Vector3: return Vector3(s * 0.002, 0.0075, 0.001) * g3(p, Vector3(s * 0.0255, ML, -0.080), 0.012))
	add.call("foreh", func(p: Vector3, _s: float, _n: Vector3) -> Vector3: return Vector3(0, 0.022, 0) * smoothstep(1.69, 1.78, p.y))
	add.call("headw", func(p: Vector3, _s: float, _n: Vector3) -> Vector3: return Vector3(p.x * 0.3, 0, 0) * smoothstep(1.62, 1.68, p.y))
	add.call("eyesz", func(p: Vector3, s: float, _n: Vector3) -> Vector3: return Vector3(p.x - s * 0.0315, p.y - 1.6645, 0) * 0.5 * g3(p, Vector3(s * 0.0315, 1.6645, -0.082), 0.0185))
	add.call("eyesp", func(p: Vector3, s: float, _n: Vector3) -> Vector3: return Vector3(s * 0.009, 0, 0) * g3(p, Vector3(s * 0.0315, 1.6645, -0.082), 0.0185) * smoothstep(0.004, 0.016, absf(p.x)))
	add.call("eyet", func(p: Vector3, s: float, _n: Vector3) -> Vector3: return Vector3(0, (absf(p.x) - 0.0315) * 0.4, 0) * g3(p, Vector3(s * 0.0315, 1.6645, -0.082), 0.017))
	add.call("gaunt", func(p: Vector3, s: float, n: Vector3) -> Vector3: return n * -0.009 * (g3(p, Vector3(s * 0.046, 1.614, -0.05), 0.019) + 0.6 * g3(p, Vector3(s * 0.066, 1.69, -0.04), 0.02)))
	out["head%d" % lod] = {"P": P, "N": N, "T": T, "jaw": jaw, "morph": mo, "U": U}
	print("head ", P.size(), " points ", T.size() / 3, " faces, mouth ", cut.size(), "")

func body_(lod: int, out: Dictionary) -> void:
	var m: Dictionary
	if lod == 1: m = nets(body, both(steps([0.0, 0.021, 0.52])), steps([-0.02, 0.0165, 0.12, 0.026, 0.44, 0.022, 0.56, 0.026, 0.86, 0.020, 1.62]), steps([-0.2, 0.019, 0.16]))
	else: m = nets(body, both(steps([0.0, 0.032, 0.52])), steps([-0.02, 0.024, 0.10, 0.042, 0.44, 0.032, 0.56, 0.042, 0.86, 0.031, 1.62]), steps([-0.2, 0.029, 0.16]))
	var P: PackedVector3Array = m.P
	var N: PackedVector3Array = m.N
	var W := []
	var names := ["hips", "spine", "chest", "head", "lua", "lfa", "lh", "rua", "rfa", "rh", "lt", "ls", "lf", "rt", "rs", "rf"]
	var ax := PackedVector3Array()  # the line each part is thick around
	var arm := PackedFloat32Array()
	for p in P:
		var s := -1.0 if p.x < 0 else 1.0
		var j := Vector3(J.x * s, J.y, 0)
		var dir := Vector3(sin(TILT) * s, -cos(TILT), 0)
		var d := (p - j).dot(dir)
		arm.append(1.0 if absf(p.x) > 0.115 and p.y > 0.95 and d > -0.012 and (p - j - dir * d).length() < 0.064 + 0.10 * maxf(0.0, d - 0.1) else 0.0)
	var nb := []
	for i in P.size(): nb.append({})
	for i in range(0, m.T.size(), 3):
		for k in 3:
			nb[m.T[i + k]][m.T[i + (k + 1) % 3]] = 1
			nb[m.T[i + (k + 1) % 3]][m.T[i + k]] = 1
	for it in (9 if lod else 5):
		var q := arm.duplicate()
		for i in P.size():
			var t := 0.0
			for x: int in nb[i]: t += arm[x]
			q[i] = (arm[i] + t) / (1.0 + nb[i].size())
		arm = q
	for i in arm.size(): arm[i] = 0.0 if arm[i] < 0.02 else 1.0 if arm[i] > 0.98 else arm[i]
	for i in P.size():
		var p := P[i]
		var s := -1.0 if p.x < 0 else 1.0
		var j := Vector3(J.x * s, J.y, 0)
		var dir := Vector3(sin(TILT) * s, -cos(TILT), 0)
		var d := (p - j).dot(dir)
		var wa := arm[i]
		var B := Basis(Vector3.BACK, -TILT * s * wa)
		p = B * (p - j) + j if wa > 0 else p
		P[i] = p
		N[i] = (B * N[i]).normalized()
		var L := "l" if s < 0 else "r"
		var w: Array
		if wa >= 1.0 or (wa > 0 and p.y < 1.36):
			if p.y > 1.03:
				w = [names.find(L + "ua"), names.find(L + "fa"), smoothstep(1.215, 1.125, p.y)]
			else:
				w = [names.find(L + "fa"), names.find(L + "h"), smoothstep(0.955, 0.905, p.y) * 0.6]
			ax.append(Vector3(s * (lerpf(0.204, 0.18, clampf((p.y - 1.17) / 0.25, 0, 1)) if p.y > 1.17 else lerpf(0.221, 0.204, clampf((p.y - 0.92) / 0.25, 0, 1))), p.y, 0))
		elif wa > 0:
			w = [2, names.find(L + "ua"), wa]
			ax.append(Vector3(s * lerpf(0.09, 0.18, wa), p.y - 0.03 * (1 - wa), 0))
		elif p.y > 1.45 and absf(p.x) < 0.09:
			w = [2, 3, smoothstep(1.49, 1.575, p.y)]
			ax.append(Vector3(0, p.y, 0.008))
		elif p.y > 1.12:
			w = [1, 2, smoothstep(1.13, 1.27, p.y)]
			ax.append(Vector3(0, minf(p.y, 1.42), 0))
		elif p.y > 0.985:
			w = [0, 1, smoothstep(0.99, 1.12, p.y)]
			ax.append(Vector3(0, p.y, 0))
		elif p.y > 0.56:
			var side := smoothstep(0.0, 0.035, absf(p.x)) 
			w = [0, names.find(L + "t"), smoothstep(0.985, 0.85, p.y) * lerpf(0.5, 1.0, side)]
			ax.append(Vector3(s * lerpf(0.0, 0.09, smoothstep(0.98, 0.84, p.y)), p.y, 0))
		elif p.y > 0.3:
			w = [names.find(L + "t"), names.find(L + "s"), smoothstep(0.555, 0.45, p.y)]
			ax.append(Vector3(s * 0.1, p.y, 0.002))
		else:
			w = [names.find(L + "s"), names.find(L + "f"), smoothstep(0.125, 0.065, p.y)]
			ax.append(Vector3(s * 0.106, p.y, 0.006 if p.y > 0.1 else -0.04))
		if w[2] <= 0.001: w = [w[0], w[0], 0.0]
		elif w[2] >= 0.999: w = [w[1], w[1], 0.0]
		W.append(w)
	# iron out the crease under the arm
	for it in (14 if lod else 7):
		var q := P.duplicate()
		for i in P.size():
			if arm[i] <= 0.0 or arm[i] >= 1.0: continue
			var t := Vector3.ZERO
			for x: int in nb[i]: t += P[x]
			q[i] = P[i].lerp(t / nb[i].size(), 0.5 * smoothstep(0.0, 0.25, minf(arm[i], 1.0 - arm[i])))
		P = q
	var nn := PackedVector3Array()
	nn.resize(P.size())
	for i in range(0, m.T.size(), 3):
		var f := (P[m.T[i + 2]] - P[m.T[i]]).cross(P[m.T[i + 1]] - P[m.T[i]])
		for k in 3: nn[m.T[i + k]] += f
	for i in P.size():
		if arm[i] > 0.0 and arm[i] < 1.0: N[i] = nn[i].normalized()
	var parts := {}
	var reg := func(a: int, b: int, c: int) -> String:
		var p := (P[a] + P[b] + P[c]) / 3.0
		var wa := (arm[a] + arm[b] + arm[c]) / 3.0
		if wa > 0.45:
			return "delt" if p.y > 1.335 else "uarm" if p.y > 1.17 else "farm"
		if p.y > 1.512 and Vector2(p.x, p.z - 0.01).length() < 0.075: return "neck"
		if p.y > 1.012: return "torso"
		if p.y > 0.86: return "hips"
		if p.y > 0.5: return "thigh"
		if p.y > 0.30: return "shin"
		return "ankle" if p.y > 0.105 else "foot"
	parts = split(P, ax, m.T, reg)
	var mo := {}
	var add := func(nm: String, f: Callable) -> void:
		var ix := PackedInt32Array()
		var dv := PackedVector3Array()
		for i in P.size():
			var q: Vector3 = f.call(i, P[i], -1.0 if P[i].x < 0 else 1.0)
			if q.length_squared() > 4e-8:
				ix.append(i)
				dv.append(q)
		mo[nm] = [ix, dv]
	var rad := func(i: int) -> Vector3: return (P[i] - ax[i]) * Vector3(1, 0, 1)
	var ctr := func(i: int) -> Vector3: return P[i] * Vector3(1, 0, 1)
	add.call("thick", func(i: int, p: Vector3, _s: float) -> Vector3: return rad.call(i) if p.y > 0.1 else Vector3.ZERO)
	add.call("arms", func(i: int, _p: Vector3, _s: float) -> Vector3: return rad.call(i) * smoothstep(0.5, 1.0, arm[i]))
	add.call("legs", func(i: int, p: Vector3, _s: float) -> Vector3: return rad.call(i) * smoothstep(0.98, 0.84, p.y) * smoothstep(0.05, 0.14, p.y) if arm[i] == 0 else Vector3.ZERO)
	add.call("chest", func(i: int, p: Vector3, _s: float) -> Vector3: return ctr.call(i) * (1 - arm[i]) * exp(-pow((p.y - 1.33) / 0.12, 2)) if p.y > 1.0 else Vector3.ZERO)
	add.call("waist", func(i: int, p: Vector3, _s: float) -> Vector3: return ctr.call(i) * (1 - arm[i]) * exp(-pow((p.y - 1.10) / 0.10, 2)) if arm[i] < 1 else Vector3.ZERO)
	add.call("hips", func(i: int, p: Vector3, _s: float) -> Vector3: return ctr.call(i) * exp(-pow((p.y - 0.92) / 0.11, 2)) if arm[i] == 0 else Vector3.ZERO)
	add.call("belly", func(i: int, p: Vector3, _s: float) -> Vector3: return Vector3(p.x * 0.55, 0, -0.13 * smoothstep(0.05, -0.09, p.z)) * exp(-pow((p.y - 1.08) / 0.11, 2)) if arm[i] < 0.1 else Vector3.ZERO)
	add.call("bust", func(i: int, p: Vector3, s: float) -> Vector3: return Vector3(s * 0.005, -0.004, -0.042) * exp(-pow((p.x - s * 0.068) / 0.05, 2) - pow((p.y - 1.312) / 0.052, 2)) * smoothstep(0.0, -0.06, p.z) if arm[i] < 0.6 else Vector3.ZERO)
	add.call("neck", func(i: int, p: Vector3, _s: float) -> Vector3: return Vector3(p.x, 0, p.z - 0.008) * smoothstep(1.47, 1.51, p.y) if arm[i] == 0 else Vector3.ZERO)
	add.call("muscle", func(i: int, p: Vector3, s: float) -> Vector3: return N[i] * 0.022 * (0.35 * g3(p, Vector3(s * 0.07, 1.36, -0.09), 0.07) + g3(p, Vector3(s * 0.2, 1.40, 0), 0.07) + g3(p, Vector3(s * 0.19, 1.29, -0.03), 0.06) + g3(p, Vector3(s * 0.1, 1.38, 0.09), 0.08) + 0.7 * g3(p, Vector3(s * 0.1, 0.72, -0.06), 0.11) + 0.7 * g3(p, Vector3(s * 0.1, 0.37, 0.06), 0.08) + 0.6 * g3(p, Vector3(s * 0.21, 1.1, 0), 0.06)))
	add.call("width", func(i: int, p: Vector3, s: float) -> Vector3: return Vector3(s * 0.1, 0, 0) * maxf(arm[i], smoothstep(0.02, 0.17, absf(p.x)) * smoothstep(1.24, 1.42, p.y)) if p.y > 0.8 else Vector3.ZERO)
	out["body%d" % lod] = {"P": P, "N": N, "W": W, "parts": parts, "morph": mo, "bones": names}
	print("body ", P.size(), " points ", m.T.size() / 3, " faces, ", parts.keys(), "")

func split(P: PackedVector3Array, ax: PackedVector3Array, T: PackedInt32Array, reg: Callable) -> Dictionary:
	var o := {}
	for i in range(0, T.size(), 3):
		var r: String = reg.call(T[i], T[i + 1], T[i + 2])
		if not o.has(r): o[r] = {"v": PackedInt32Array(), "t": PackedInt32Array(), "u": PackedVector2Array(), "m": {}}
		var an := []
		for k in 3:
			var q := P[T[i + k]] - ax[T[i + k]]
			an.append(atan2(q.x, -q.z))
		var hi: float = maxf(an[0], maxf(an[1], an[2]))
		for k in 3:
			var x := T[i + k]
			var far: bool = hi - an[k] > PI
			var key := x + (1000000 if far else 0)
			if not o[r].m.has(key):
				o[r].m[key] = o[r].v.size()
				o[r].v.append(x)
				o[r].u.append(Vector2((an[k] + (TAU if far else 0.0)) * (0.14 if r in ["torso", "hips", "head"] else 0.05), -P[x].y))
			o[r].t.append(o[r].m[key])
	for r: String in o: o[r].erase("m")
	return o
