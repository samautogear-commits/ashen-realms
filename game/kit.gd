class_name Kit
# Furniture and small structures shared by towns and dungeons. b = placement basis, p = floor position.
static func at(g: Geo, p: Vector3, yaw: float) -> void:
	g.xf = Transform3D(Basis(Vector3.UP, yaw), p)
static func fire(g: Geo, p: Vector3, s: float) -> void:
	# the shader opens each point into a living flame that always faces the eye
	var k := g.xf.basis.y.length()
	for i in 2 if s > 0.5 else 1:
		var ph := G.h1(int((g.xf * p).x * 13.0) + i * 57, int((g.xf * p).z * 11.0))
		g.set_mat(53, Color(ph, 0, 0), s * k * (1.0 - i * 0.3))
		var n := g.v.size()
		var q := p + Vector3(s * 0.2 * i, 0, s * 0.14 * i)
		for c: Vector2 in [Vector2(0, 1), Vector2(0, 0), Vector2(1, 0), Vector2(1, 1)]: g._vert(q, Vector3.UP, c)
		var was := g.solid
		g.solid = false
		g._tri(n, n + 1, n + 2)
		g._tri(n, n + 2, n + 3)
		g.solid = was
	if s > 0.5:  # embers
		g.set_mat(7, Color(0.9, 0.8, 0.8), 0.9, 0.7)
		g.blob(p - Vector3(0, 0.02, 0) * s, Vector3(0.32, 0.1, 0.32) * s, 3)
static func logs(g: Geo, s := 1.0) -> void:
	g.set_mat(26, Color(0.6, 0.55, 0.5), 0, 0.8)
	for i in 5:
		var a := i * TAU / 5
		g.tube([[Vector3(cos(a) * 0.7, 0.08, sin(a) * 0.7) * s, 0.09 * s, 0.09 * s], [Vector3(0, 0.45 * s, 0), 0.07 * s, 0.07 * s]], 5)
static func campfire(g: Geo, s := 1.0) -> void:
	logs(g, s)
	fire(g, Vector3(0, 0.1, 0), s)
	g.set_mat(3, Color(0.8, 0.8, 0.8), 0, 1)
	for i in 9:
		g.box(Vector3(cos(i * 0.7), 0.05, sin(i * 0.7)) * s, Vector3(0.35, 0.3, 0.3) * s, Basis(Vector3.UP, i * 0.7))
static func leaf(g: Geo, W: float, H: float, t := Color(0.62, 0.46, 0.34), low := 0.0) -> void:  # a whole door of planks with iron bands, standing out from the wall
	var n := maxi(3, roundi(W / 0.28))
	var pw := W / n
	g.set_mat(17, t * 0.45, 0, 1.2)
	g.box(Vector3(0, low + H * 0.5, 0.02), Vector3(W, H, 0.05), Basis.IDENTITY, true)
	for i in n:
		g.set_mat(26, t * 1.5 * (0.86 + (i * 7 % 5) * 0.07), 0, 1.6)
		g.box(Vector3(-W * 0.5 + (i + 0.5) * pw, low + H * 0.5, 0.075 + (i % 2) * 0.012), Vector3(pw - 0.018, H - 0.02, 0.07), Basis.IDENTITY, true)
	g.set_mat(30, Color(0.34, 0.33, 0.35), 0, 0.6)
	for y: float in [0.16, 0.52, 0.86] if H > 2.8 else [0.18, 0.82]:
		g.box(Vector3(0, low + H * y, 0.135), Vector3(W * 0.97, 0.10 + H * 0.012, 0.035), Basis.IDENTITY, true)
		for i in n: g.ball(Vector3(-W * 0.5 + (i + 0.5) * pw, low + H * y, 0.155), Vector3(0.026, 0.026, 0.02), 6, 4)
	var two := W > 2.1
	if two: g.box(Vector3(0, low + H * 0.5, 0.125), Vector3(0.05, H * 0.98, 0.03), Basis.IDENTITY, true)
	for x: float in [-0.24, 0.24] if two else [W * 0.34]:
		g.set_mat(30, Color(0.30, 0.29, 0.30), 0, 0.5)
		g.box(Vector3(x, low + H * 0.45, 0.14), Vector3(0.12, 0.26, 0.04), Basis.IDENTITY, true)
		g.set_mat(31, Color(0.75, 0.62, 0.4), 0, 0.4)
		for i in 10:  # the ring
			var a := i * TAU / 10
			g.box(Vector3(x + sin(a) * 0.075, low + H * 0.45 - 0.08 + cos(a) * 0.075, 0.185), Vector3(0.056, 0.024, 0.024), Basis(Vector3.BACK, -a), true)
static func door(g: Geo, W: float, H: float, wl := 16, t := Color.WHITE, lit := true) -> void:  # a doorway of dressed stone, the door in it, a torch on each side
	g.solid = false
	g.set_mat(wl, t * 0.92, 0, 1.4)
	for x: float in [-1.0, 1.0]:
		var n := maxi(3, roundi(H / 0.55))
		for i in n:
			var b := 0.52 if i % 2 else 0.40
			g.box(Vector3(x * (W * 0.5 + b * 0.5), (i + 0.5) * H / n, 0.10), Vector3(b, H / n - 0.02, 0.56), Basis.IDENTITY, true)
	for i in 5: g.box(Vector3((i - 2) * (W + 0.9) / 5.0, H + 0.24 + (0.06 if i == 2 else 0.0), 0.12), Vector3((W + 0.9) / 5.0 - 0.02, 0.50 + (0.12 if i == 2 else 0.0), 0.60), Basis.IDENTITY, true)
	g.box(Vector3(0, 0.02, 0.22), Vector3(W + 0.5, 0.06, 0.66), Basis.IDENTITY, true)
	leaf(g, W, H)
	if lit:
		var o := g.xf
		for x: float in [-1.0, 1.0]:
			g.xf = o * Transform3D(Basis.IDENTITY, Vector3(x * (W * 0.5 + 0.98), minf(2.1, H * 0.72), 0.12))
			torch(g)
		g.xf = o
	g.solid = true
static func torch(g: Geo) -> void:
	g.set_mat(26, Color(0.7, 0.6, 0.5), 0, 0.5)
	g.box(Vector3(0, 0, 0.14), Vector3(0.09, 0.6, 0.09), Basis(Vector3.RIGHT, 0.35))
	g.set_mat(30, Color(0.4, 0.4, 0.42))
	g.box(Vector3(0, -0.12, 0.05), Vector3(0.2, 0.1, 0.12))
	fire(g, Vector3(0, 0.26, 0.24), 0.36)
static func barrel(g: Geo) -> void:
	g.set_mat(17, Color(0.9, 0.85, 0.8), 0, 1.0)
	g.tube([[Vector3.ZERO, 0.33, 0.33], [Vector3(0, 0.5, 0), 0.42, 0.42], [Vector3(0, 1.0, 0), 0.33, 0.33]], 8)
	g.set_mat(30, Color(0.35, 0.35, 0.37))
	g.cyl(Vector3(0, 0.22, 0), 0.4, 0.41, 0.07, 8, false)
	g.cyl(Vector3(0, 0.7, 0), 0.41, 0.4, 0.07, 8, false)
static func crate(g: Geo, s := 0.9) -> void:
	g.set_mat(17, Color(1, 0.95, 0.85), 0, 1.4)
	g.box(Vector3(0, s / 2, 0), Vector3.ONE * s)
	g.set_mat(17, Color(0.6, 0.55, 0.5), 0, 1.4)
	for y: float in [0.06, s - 0.06]:
		g.box(Vector3(0, y, 0), Vector3(s * 1.06, 0.12, s * 1.06))
static func table(g: Geo, w := 1.8, d := 0.95) -> void:
	g.set_mat(17, Color(0.85, 0.75, 0.65), 0, 1.5)
	g.box(Vector3(0, 0.8, 0), Vector3(w, 0.09, d), Basis.IDENTITY, true)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			g.box(Vector3(x * (w / 2 - 0.1), 0.38, z * (d / 2 - 0.1)), Vector3(0.1, 0.76, 0.1))
static func chair(g: Geo) -> void:
	g.set_mat(17, Color(0.75, 0.65, 0.55), 0, 1.2)
	g.box(Vector3(0, 0.46, 0), Vector3(0.45, 0.07, 0.45), Basis.IDENTITY, true)
	g.box(Vector3(0, 0.85, 0.2), Vector3(0.45, 0.75, 0.06))
	for x: float in [-0.18, 0.18]:
		for z: float in [-0.18, 0.18]:
			g.box(Vector3(x, 0.22, z), Vector3(0.06, 0.44, 0.06))
static func bench(g: Geo, w := 1.6) -> void:
	g.set_mat(17, Color(0.75, 0.65, 0.55), 0, 1.2)
	g.box(Vector3(0, 0.45, 0), Vector3(w, 0.08, 0.35), Basis.IDENTITY, true)
	for x: float in [-1.0, 1.0]:
		g.box(Vector3(x * (w / 2 - 0.15), 0.2, 0), Vector3(0.1, 0.42, 0.3))
static func bed(g: Geo, t := Color(0.6, 0.2, 0.18)) -> void:
	g.set_mat(17, Color(0.7, 0.6, 0.5), 0, 1.5)
	g.box(Vector3(0, 0.25, 0), Vector3(1.2, 0.3, 2.2))
	g.box(Vector3(0, 0.6, 1.1), Vector3(1.25, 1.0, 0.1))
	g.set_mat(32, Color(0.95, 0.92, 0.85))
	g.box(Vector3(0, 0.46, 0.05), Vector3(1.1, 0.16, 2.0))
	g.box(Vector3(0, 0.58, 0.8), Vector3(0.8, 0.14, 0.4))
	g.set_mat(32, t)
	g.box(Vector3(0, 0.5, -0.3), Vector3(1.16, 0.18, 1.4))
static func shelf(g: Geo, w := 2.0) -> void:
	g.set_mat(17, Color(0.6, 0.5, 0.42), 0, 1.6)
	g.box(Vector3(0, 1.1, 0), Vector3(w, 2.2, 0.45))
	g.set_mat(43, Color.WHITE, 0, 1.35)
	g.quad(Vector3(-w / 2 + 0.06, 0.1, 0.235), Vector3(w - 0.12, 0, 0), Vector3(0, 2.0, 0))
static func counter(g: Geo, w := 3.0) -> void:
	g.set_mat(17, Color(0.8, 0.68, 0.55), 0, 1.6)
	g.box(Vector3(0, 0.5, 0), Vector3(w, 1.0, 0.7))
	g.set_mat(17, Color(0.55, 0.42, 0.35), 0, 1.6)
	g.box(Vector3(0, 1.03, 0), Vector3(w + 0.15, 0.08, 0.85))
static func hearth(g: Geo) -> void:
	g.set_mat(16, Color(0.85, 0.82, 0.8), 0, 2)
	g.box(Vector3(-0.95, 0.8, 0), Vector3(0.4, 1.6, 0.9))
	g.box(Vector3(0.95, 0.8, 0), Vector3(0.4, 1.6, 0.9))
	g.box(Vector3(0, 1.75, 0), Vector3(2.5, 0.4, 1.0), Basis.IDENTITY, true)
	g.box(Vector3(0, 2.9, -0.1), Vector3(1.5, 2.0, 0.7))
	g.set_mat(25, Color(0.6, 0.6, 0.6))
	g.box(Vector3(0, 0.8, -0.38), Vector3(1.6, 1.6, 0.12))
	logs(g, 0.6)
	fire(g, Vector3(0, 0.1, 0), 0.75)
static func anvil(g: Geo) -> void:
	g.set_mat(26, Color(0.8, 0.7, 0.6), 0, 1)
	g.cyl(Vector3.ZERO, 0.35, 0.35, 0.55, 8)
	g.set_mat(30, Color(0.35, 0.36, 0.4), 0, 1)
	g.box(Vector3(0, 0.63, 0), Vector3(0.3, 0.16, 0.24))
	g.box(Vector3(0, 0.8, 0), Vector3(0.75, 0.2, 0.3))
	g.tube([[Vector3(0.36, 0.82, 0), 0.12, 0.08], [Vector3(0.75, 0.86, 0), 0.02, 0.02]], 5)
static func forge(g: Geo) -> void:
	g.set_mat(16, Color(0.7, 0.66, 0.64), 0, 2)
	g.box(Vector3(0, 0.45, 0), Vector3(2.2, 0.9, 1.4))
	g.box(Vector3(0, 1.7, -0.5), Vector3(2.2, 1.8, 0.4))
	g.box(Vector3(0, 3.1, -0.4), Vector3(1.1, 1.6, 0.8))
	g.set_mat(7, Color.WHITE, 2.4, 1.2)
	g.box(Vector3(0, 0.9, 0.15), Vector3(1.6, 0.1, 0.8))
static func alch(g: Geo) -> void:
	table(g, 1.8, 0.9)
	for i in 5:
		var q := Vector3(-0.7 + i * 0.35, 0.85, sin(i * 2.0) * 0.2)
		g.set_mat(40, [Color(1, 0.3, 0.3), Color(0.3, 1, 0.4), Color(0.4, 0.5, 1), Color(1, 0.9, 0.3), Color(0.9, 0.4, 1)][i], 0.5, 0.6)
		g.tube([[q, 0.09, 0.09], [q + Vector3(0, 0.16, 0), 0.07, 0.07], [q + Vector3(0, 0.3, 0), 0.025, 0.025]], 6)
static func enchant(g: Geo) -> void:
	g.set_mat(25, Color.WHITE, 0, 1.4)
	g.tube([[Vector3.ZERO, 0.7, 0.7], [Vector3(0, 0.3, 0), 0.4, 0.4], [Vector3(0, 0.9, 0), 0.75, 0.75]], 6)
	g.set_mat(40, Color(0.6, 0.4, 1.3), 1.4, 0.7)
	g.tube([[Vector3(0, 1.2, 0), 0.02, 0.02], [Vector3(0, 1.45, 0), 0.2, 0.2], [Vector3(0, 1.8, 0), 0.01, 0.01]], 5)
static func cauldron(g: Geo) -> void:
	logs(g, 0.7)
	fire(g, Vector3.ZERO, 0.5)
	g.set_mat(30, Color(0.22, 0.22, 0.24), 0, 1)
	g.tube([[Vector3(0, 0.45, 0), 0.25, 0.25], [Vector3(0, 0.7, 0), 0.5, 0.5], [Vector3(0, 1.05, 0), 0.42, 0.42]], 8, false)
	g.set_mat(8, Color(1.4, 1.1, 0.6))
	g.cyl(Vector3(0, 0.98, 0), 0.42, 0.42, 0.02, 8)
static func pillar(g: Geo, h: float, r := 0.6, l := 16) -> void:
	if l in [20, 52, 53]: l = 55  # beams painted on a wall do not go round a column
	g.set_mat(l, Color.WHITE, 0, 2)
	g.box(Vector3(0, 0.25, 0), Vector3(r * 2.6, 0.5, r * 2.6))
	g.cyl(Vector3(0, 0.5, 0), r, r * 0.85, h - 1.0, 8, false)
	g.box(Vector3(0, h - 0.25, 0), Vector3(r * 2.6, 0.5, r * 2.6), Basis.IDENTITY, true)
static func coffin(g: Geo, open := false) -> void:
	g.set_mat(16, Color(0.8, 0.8, 0.85), 0, 1.5)
	g.box(Vector3(0, 0.4, 0), Vector3(1.1, 0.8, 2.4))
	g.set_mat(23, Color(0.7, 0.7, 0.72), 0, 1.5)
	g.box(Vector3(0.5 if open else 0.0, 0.9, 0), Vector3(1.25, 0.2, 2.55), Basis(Vector3.BACK, -0.5 if open else 0.0))
static func spike(g: Geo, h: float, r: float, l := 3, up := true) -> void:
	g.set_mat(l, Color.WHITE, 0, 1.6)
	var s := 1.0 if up else -1.0
	if up:
		g.tube([[Vector3.ZERO, r, r], [Vector3(0, h * 0.5, 0), r * 0.5, r * 0.5], [Vector3(0, h, 0), 0.02, 0.02]], 6, false)
	else:
		g.tube([[Vector3(0, -h, 0), 0.02, 0.02], [Vector3(0, -h * 0.5, 0), r * 0.5, r * 0.5], [Vector3.ZERO, r, r]], 6, false)
static func banner(g: Geo, t: Color, h := 2.6) -> void:
	g.set_mat(26)
	g.box(Vector3(0, 0, 0.06), Vector3(1.1, 0.08, 0.08))
	g.set_mat(45, t, 0, 1.2)
	g.quad(Vector3(-0.45, -h, 0.08), Vector3(0.9, 0, 0), Vector3(0, h, 0))
	g.set_mat(31)
	g.box(Vector3(0, -h * 0.4, 0.09), Vector3(0.35, 0.35, 0.02), Basis(Vector3.BACK, PI / 4))
static func rug(g: Geo, w: float, d: float, t: Color) -> void:
	g.set_mat(44, t, 0, 1.6)
	g.quad(Vector3(-w / 2, 0.02, d / 2), Vector3(w, 0, 0), Vector3(0, 0, -d))
static func tent(g: Geo, t: Color) -> void:
	g.set_mat(33, t, 0, 1.6)
	for s: float in [-1.0, 1.0]:
		g.quad(Vector3(1.7 * s, 0, 2 * s), Vector3(0, 0, -4 * s), Vector3(-1.7 * s, 2.4, 0))
		g.quad(Vector3(-1.66 * s, 0, 2 * s), Vector3(0, 0, -4 * s), Vector3(1.66 * s, 2.36, 0))
	g.tri(Vector3(1.7, 0, -1.9), Vector3(0, 2.4, -1.9), Vector3(-1.7, 0, -1.9))
	g.tri(Vector3(-1.7, 0, -1.9), Vector3(0, 2.4, -1.9), Vector3(1.7, 0, -1.9))
	g.set_mat(26)
	g.box(Vector3(0, 1.25, 1.9), Vector3(0.1, 2.6, 0.1))
	rug(g, 1.2, 2.4, Color(0.6, 0.45, 0.3))
static func well(g: Geo) -> void:
	g.set_mat(16, Color.WHITE, 0, 1.5)
	for i in 8:
		var a := i * TAU / 8
		g.box(Vector3(cos(a) * 1.1, 0.4, sin(a) * 1.1), Vector3(0.35, 0.9, 0.95), Basis(Vector3.UP, -a))
	g.set_mat(12, Color(0.3, 0.45, 0.5))
	g.cyl(Vector3(0, 0.3, 0), 1.0, 1.0, 0.02, 8)
	g.set_mat(26)
	for x: float in [-1.15, 1.15]:
		g.box(Vector3(x, 1.4, 0), Vector3(0.16, 2.6, 0.16))
	g.set_mat(18, Color(0.9, 0.85, 0.8))
	g.gable(Vector3(0, 2.5, 0), 2.2, 1.8, 0.9, 0.25, 17, Color(0.7, 0.6, 0.5))
static func stall(g: Geo, t: Color) -> void:
	counter(g, 2.6)
	g.set_mat(26)
	for x: float in [-1.3, 1.3]:
		for z: float in [-1.4, 0.4]:
			g.box(Vector3(x, 1.3, z), Vector3(0.1, 2.6, 0.1))
	for i in 6:
		g.set_mat(32, t if i % 2 == 0 else Color(0.95, 0.9, 0.8))
		g.box(Vector3(-1.25 + i * 0.5, 2.65 , -0.4), Vector3(0.5, 0.06, 2.5), Basis(Vector3.RIGHT, 0.25), true)
	for i in 7:
		g.set_mat([5, 29, 27, 50, 14, 19, 0][i], Color(1.2, 1.2, 1.1), 0, 0.6)
		g.box(Vector3(-1.1 + i * 0.36, 1.13, 0), Vector3(0.26, 0.16, 0.42))
static func fence(g: Geo, a: Vector3, b: Vector3) -> void:
	var n := maxi(1, int(a.distance_to(b) / 2))
	g.set_mat(17, Color(0.7, 0.62, 0.55), 0, 1.4)
	for i in n + 1:
		g.box(a.lerp(b, float(i) / n) + Vector3(0, 0.5, 0), Vector3(0.14, 1.3, 0.14))
	var bz := Basis.looking_at((b - a).normalized())
	for y: float in [0.45, 0.9]:
		g.box((a + b) / 2 + Vector3(0, y, 0), Vector3(0.07, 0.13, a.distance_to(b)), bz)
static func statue(g: Geo, l := 23, s := 1.0) -> void:
	g.set_mat(l, Color.WHITE, 0, 1.5)
	g.box(Vector3(0, 0.6, 0) * s, Vector3(1.8, 1.2, 1.8) * s)
	g.tube([[Vector3(0, 1.2, 0) * s, 0.65 * s, 0.6 * s], [Vector3(0, 2.6, 0) * s, 0.35 * s, 0.3 * s], [Vector3(0, 3.3, 0) * s, 0.5 * s, 0.3 * s], [Vector3(0, 3.6, 0) * s, 0.14 * s, 0.14 * s]], 7)
	g.ball(Vector3(0, 3.85, 0) * s, Vector3(0.24, 0.3, 0.26) * s)
	g.box(Vector3(0, 2.4, 0.5) * s, Vector3(0.12, 2.4, 0.05) * s)
	g.box(Vector3(0, 3.1, 0.5) * s, Vector3(0.6, 0.1, 0.1) * s)
static func chest_mesh() -> Array[ArrayMesh]:
	var g := Geo.new()
	g.set_mat(17, Color(0.8, 0.6, 0.45), 0, 1.2)
	for s: float in [-1.0, 1.0]:  # four walls and a floor: it is hollow
		g.box(Vector3(0, 0.27, s * 0.28), Vector3(1.0, 0.54, 0.06))
		g.box(Vector3(s * 0.47, 0.27, 0), Vector3(0.06, 0.54, 0.50))
	g.set_mat(44, Color(0.42, 0.08, 0.07), 0, 0.6)  # lined with red cloth
	g.box(Vector3(0, 0.07, 0), Vector3(0.90, 0.12, 0.52))
	g.set_mat(31, Color(0.8, 0.8, 0.8), 0, 1)
	for x: float in [-0.42, 0.42]:
		for s: float in [-1.0, 1.0]: g.box(Vector3(x, 0.27, s * 0.315), Vector3(0.09, 0.57, 0.03))
		for y: float in [0.10, 0.27, 0.44]: g.ball(Vector3(x, y, 0.332), Vector3(0.018, 0.018, 0.012), 8, 4)
	g.box(Vector3(0, 0.44, 0.315), Vector3(0.20, 0.18, 0.03))
	g.set_mat(51, Color(0.02, 0.02, 0.02), 0, 0.5)
	g.box(Vector3(0, 0.43, 0.332), Vector3(0.022, 0.06, 0.004))
	var h := Geo.new()
	h.set_mat(17, Color(0.7, 0.5, 0.38), 0, 1.2)
	for i in 7:  # a round lid made of staves
		var a := (i + 0.5) / 7.0 * PI
		h.box(Vector3(0, sin(a) * 0.235 + 0.02, 0.31 - cos(a) * 0.295), Vector3(1.0, 0.045, 0.145), Basis(Vector3.RIGHT, a - PI / 2), true)
	for s: float in [-1.0, 1.0]:
		for i in 4: h.box(Vector3(s * 0.47, 0.03 + i * 0.052, 0.31), Vector3(0.05, 0.056, 0.58 - [0.0, 0.04, 0.12, 0.26][i]))
	h.set_mat(31, Color(0.8, 0.8, 0.8), 0, 1)
	for x: float in [-0.42, 0.42]:
		for i in 7:
			var a := (i + 0.5) / 7.0 * PI
			h.box(Vector3(x, sin(a) * 0.255 + 0.025, 0.31 - cos(a) * 0.315), Vector3(0.09, 0.03, 0.155), Basis(Vector3.RIGHT, a - PI / 2), true)
	h.box(Vector3(0, 0.02, 0.63), Vector3(0.12, 0.10, 0.03))
	return [g.mesh(), h.mesh()]
static func memfire(g: Geo) -> void:  # a resting fire: ring of stones, low flame, an old blade standing in it
	campfire(g, 0.95)
	g.set_mat(16, Color(0.62, 0.6, 0.62), 0, 1)
	for i in 6:
		var a := i * TAU / 6 + 0.3
		g.box(Vector3(cos(a) * 1.75, 0.3, sin(a) * 1.75), Vector3(0.5, 0.9 + (i % 3) * 0.35, 0.32), Basis(Vector3.UP, -a + PI / 2))
	g.set_mat(30, Color(0.75, 0.7, 0.66), 0.25, 0.5)
	g.box(Vector3(0, 1.0, 0), Vector3(0.1, 1.7, 0.03), Basis(Vector3.BACK, 0.12))
	g.box(Vector3(-0.09, 1.72, 0), Vector3(0.44, 0.08, 0.09), Basis(Vector3.BACK, 0.12))
	g.set_mat(33, Color(0.35, 0.22, 0.16), 0, 0.5)
	g.box(Vector3(-0.12, 1.95, 0), Vector3(0.07, 0.42, 0.07), Basis(Vector3.BACK, 0.12))
static func crystals(g: Geo, r: RandomNumberGenerator, c: Color) -> void:
	g.solid = false
	g.set_mat(12, c, 1.3, 0.7)
	for i in 5:
		var a := i * 1.3
		var h := r.randf_range(0.35, 1.3)
		var o := Vector3(cos(a), 0, sin(a)) * 0.3
		g.tube([[o, 0.13, 0.13], [o * 1.9 + Vector3(0, h * 0.75, 0), 0.11, 0.11], [o * 2.2 + Vector3(0, h, 0), 0.005, 0.005]], 5)
	g.solid = true
