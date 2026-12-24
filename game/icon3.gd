class_name Icon3
# A solid model for every item, used in the inventory, shops, chests and the hotbar.
static var cache := {}
static func key(i: Dictionary) -> String:
	return "s_" + i.id if i.has("id") else "%s_%s_%s_%d_%s" % [i.k, i.get("t", i.get("sp", i.n)), i.get("m", ""), i.q, str(i.get("e", {}).keys())]
static func mesh(i: Dictionary) -> ArrayMesh:
	var k := key(i)
	if not cache.has(k):
		cache[k] = _stack(i.id) if i.has("id") else _gear(i)
	return cache[k]
static func rest(i: Dictionary) -> Basis:  # how it stands on show
	if i.get("k", "") == "weapon":
		return Basis(Vector3.BACK, -0.62) * Basis(Vector3.RIGHT, PI / 2)
	if i.get("t", "") == "shield":
		return Basis(Vector3.UP, PI / 2)
	if i.get("id", "") == "arrow":
		return Basis(Vector3.BACK, -0.62) * Basis(Vector3.RIGHT, PI / 2)
	return Basis.IDENTITY
static func upright(i: Dictionary) -> bool:  # long things turn about their own length
	return i.get("k", "") == "weapon" or i.get("id", "") == "arrow"
static func _new() -> Geo:
	var g := Geo.new()
	g.solid = false
	return g
static func _gem(g: Geo, p: Vector3, r: float, h: float, c: Color, sides := 6) -> void:
	g.set_mat(51, c, 0.45, 0.6)
	g.tube([[p + Vector3(0, -h, 0), 0.005, 0.005], [p + Vector3(0, h * 0.25, 0), r, r], [p + Vector3(0, h * 0.55, 0), r * 0.62, r * 0.62]], sides)
static func _flask(g: Geo, c: Color, s := 1.0) -> void:
	g.set_mat(51, c, 0.7, 0.5)
	g.ball(Vector3(0, 0.2 * s, 0), Vector3(0.2, 0.2, 0.2) * s, 12, 8)
	g.set_mat(51, c.lerp(Color(0.85, 0.95, 0.95), 0.75), 0.15, 0.5)
	g.tube([[Vector3(0, 0.36, 0) * s, 0.075 * s, 0.075 * s], [Vector3(0, 0.54, 0) * s, 0.06 * s, 0.06 * s]], 9)
	g.set_mat(31, Color(1, 0.9, 0.7), 0, 0.5)
	g.tube([[Vector3(0, 0.5, 0) * s, 0.085 * s, 0.085 * s], [Vector3(0, 0.55, 0) * s, 0.085 * s, 0.085 * s]], 9)
	g.set_mat(26, Color(0.9, 0.7, 0.5), 0, 0.5)
	g.cyl(Vector3(0, 0.55, 0) * s, 0.05 * s, 0.06 * s, 0.08 * s, 8)
static func _roll(g: Geo, c: Color, seal: Color) -> void:
	var b := Basis(Vector3.BACK, PI / 2)
	g.xf = Transform3D(b, Vector3(0.3, 0, 0))
	g.set_mat(32, c, 0.05, 0.6)
	g.cyl(Vector3.ZERO, 0.1, 0.1, 0.6, 12)
	g.set_mat(17, Color(0.7, 0.5, 0.35), 0, 0.5)
	for y: float in [-0.06, 0.6]:
		g.cyl(Vector3(0, y, 0), 0.055, 0.055, 0.06, 8)
	g.set_mat(51, seal, 0.3, 0.5)
	g.cyl(Vector3(0, 0.26, 0), 0.108, 0.108, 0.08, 12)
	g.xf = Transform3D.IDENTITY
static func _book(g: Geo, c: Color, glow := 0.0) -> void:
	g.set_mat(33, c, glow, 0.7)
	g.box(Vector3(0, 0, 0.075), Vector3(0.46, 0.62, 0.03))
	g.box(Vector3(0, 0, -0.075), Vector3(0.46, 0.62, 0.03))
	g.box(Vector3(-0.225, 0, 0), Vector3(0.03, 0.62, 0.16))
	g.set_mat(32, Color(1, 0.95, 0.8), 0, 0.3)
	g.box(Vector3(0.0, 0, 0), Vector3(0.4, 0.57, 0.12))
	g.set_mat(31, Color(1.1, 0.95, 0.6), 0.1, 0.5)
	for x: float in [-1.0, 1.0]:
		for y: float in [-1.0, 1.0]:
			g.box(Vector3(x * 0.2, y * 0.28, 0), Vector3(0.08, 0.08, 0.2))
	g.ball(Vector3(0, 0, 0.09), Vector3(0.08, 0.08, 0.03), 8, 5)
	g.box(Vector3(0.23, 0, 0), Vector3(0.02, 0.1, 0.19))
static func _bar(g: Geo, l: int, c: Color) -> void:
	for q: Array in [[Vector3(-0.17, 0.08, 0), 0.0], [Vector3(0.17, 0.08, 0), 0.0], [Vector3(0, 0.26, 0), 0.0]]:
		g.set_mat(l, c, 0.03, 0.5)
		g.xf = Transform3D(Basis(Vector3.UP, 0.4), q[0])
		g.tube([[Vector3(0, -0.08, 0), 0.2, 0.2], [Vector3(0, 0.08, 0), 0.15, 0.15]], 4)
	g.xf = Transform3D.IDENTITY
static func _lump(g: Geo, l: int, c: Color, sp: Color, n := 3) -> void:
	for i in n:
		g.set_mat(l, c, 0, 0.7)
		g.blob(Vector3(cos(i * 2.1) * 0.16, 0.13 + (0.16 if i == 2 else 0.0), sin(i * 2.1) * 0.13), Vector3(0.2, 0.17, 0.18), i * 7 + 3)
		g.set_mat(51, sp, 0.35, 0.5)
		for k in 3:
			g.ball(Vector3(cos(i * 2.1 + k * 0.5) * 0.31, 0.14 + k * 0.05, sin(i * 2.1 + k * 0.5) * 0.27), Vector3.ONE * 0.035, 5, 3)
static func _mug(g: Geo, c: Color) -> void:
	g.set_mat(17, Color(1, 0.85, 0.65), 0, 0.5)
	g.tube([[Vector3.ZERO, 0.2, 0.2], [Vector3(0, 0.4, 0), 0.17, 0.17]], 12)
	g.set_mat(31, Color.WHITE, 0, 0.5)
	for y: float in [0.05, 0.3]:
		g.tube([[Vector3(0, y, 0), 0.205, 0.205], [Vector3(0, y + 0.04, 0), 0.2, 0.2]], 12)
	g.box(Vector3(0.27, 0.32, 0), Vector3(0.14, 0.04, 0.05))
	g.box(Vector3(0.27, 0.1, 0), Vector3(0.14, 0.04, 0.05))
	g.box(Vector3(0.33, 0.21, 0), Vector3(0.04, 0.26, 0.05))
	g.set_mat(51, c, 0.2, 0.5)
	for i in 7:
		g.ball(Vector3(cos(i * 0.9) * 0.1, 0.41, sin(i * 0.9) * 0.1), Vector3(0.075, 0.05, 0.075), 6, 4)
static func _bowl(g: Geo, c: Color) -> void:
	g.set_mat(17, Color(0.9, 0.7, 0.5), 0, 0.5)
	g.tube([[Vector3.ZERO, 0.13, 0.13], [Vector3(0, 0.05, 0), 0.24, 0.24], [Vector3(0, 0.2, 0), 0.32, 0.32]], 12)
	g.set_mat(51, c, 0.1, 0.5)
	g.cyl(Vector3(0, 0.17, 0), 0.28, 0.28, 0.035, 12)
	for i in 5:
		g.set_mat(51, [Color(0.9, 0.5, 0.2), Color(0.5, 0.7, 0.3), Color(0.6, 0.35, 0.2)][i % 3], 0.05)
		g.ball(Vector3(cos(i * 1.3) * 0.15, 0.21, sin(i * 1.3) * 0.15), Vector3(0.06, 0.04, 0.05), 6, 4)
static func _fish(g: Geo, c: Color) -> void:
	g.set_mat(35, c, 0.03, 0.4)
	g.ball(Vector3.ZERO, Vector3(0.36, 0.15, 0.08), 10, 8)
	g.tri(Vector3(0.3, 0, 0.01), Vector3(0.5, 0.16, 0.01), Vector3(0.5, -0.16, 0.01))
	g.tri(Vector3(0.3, 0, -0.01), Vector3(0.5, -0.16, -0.01), Vector3(0.5, 0.16, -0.01))
	g.tri(Vector3(-0.1, 0.12, 0), Vector3(0.16, 0.12, 0), Vector3(0.1, 0.24, 0))
	g.tri(Vector3(0.16, 0.12, 0), Vector3(-0.1, 0.12, 0), Vector3(0.1, 0.24, 0))
	g.set_mat(51, Color(0.05, 0.05, 0.05))
	for z: float in [-0.055, 0.055]:
		g.ball(Vector3(-0.25, 0.04, z), Vector3.ONE * 0.022, 5, 3)
static func _stack(id: String) -> ArrayMesh:
	var g := _new()
	match id:
		"hp1", "hp2", "hp3": _flask(g, Color(1, 0.12, 0.08), {"hp1": 0.8, "hp2": 1.0, "hp3": 1.2}[id])
		"mp1", "mp2": _flask(g, Color(0.15, 0.35, 1), 0.8 if id == "mp1" else 1.0)
		"sp1": _flask(g, Color(0.25, 0.9, 0.2), 0.9)
		"might": _flask(g, Color(1, 0.5, 0.08))
		"ward": _flask(g, Color(0.6, 0.6, 0.65))
		"swift": _flask(g, Color(0.95, 0.95, 0.3))
		"unseen": _flask(g, Color(0.55, 0.3, 0.9))
		"firep": _flask(g, Color(1, 0.3, 0.02))
		"qoil", "qbrand": _flask(g, Color(0.25, 0.18, 0.05) if id == "qoil" else Color(1, 0.4, 0.05))
		"bottle": _flask(g, Color(0.4, 0.75, 0.5), 0.9)
		"bread":
			g.set_mat(29, Color(1.0, 0.7, 0.42), 0, 0.5)
			g.ball(Vector3.ZERO, Vector3(0.38, 0.17, 0.19), 12, 8)
			g.set_mat(29, Color(1.2, 1.0, 0.75), 0, 0.5)
			for i in 4:
				g.box(Vector3(-0.21 + i * 0.14, 0.15, 0), Vector3(0.03, 0.03, 0.2), Basis(Vector3.UP, 0.4))
		"cheese":
			g.set_mat(51, Color(0.95, 0.72, 0.2), 0.05)
			g.tube([[Vector3(0, 0, 0), 0.32, 0.32], [Vector3(0, 0.2, 0), 0.32, 0.32]], 16)
			g.set_mat(51, Color(0.75, 0.2, 0.1))
			g.tube([[Vector3(0, 0.02, 0), 0.33, 0.33], [Vector3(0, 0.12, 0), 0.33, 0.33]], 16)
			g.set_mat(51, Color(0.75, 0.52, 0.12))
			for i in 5:
				g.ball(Vector3(cos(i * 1.3) * 0.2, 0.2, sin(i * 1.3) * 0.2), Vector3(0.035, 0.012, 0.035), 6, 3)
		"apple":
			g.set_mat(51, Color(0.85, 0.1, 0.07), 0.08)
			g.ball(Vector3.ZERO, Vector3(0.27, 0.25, 0.27), 12, 8)
			g.set_mat(26, Color(0.6, 0.45, 0.3))
			g.box(Vector3(0, 0.29, 0), Vector3(0.03, 0.14, 0.03), Basis(Vector3.BACK, 0.2))
			g.set_mat(51, Color(0.3, 0.6, 0.15))
			g.ball(Vector3(0.09, 0.31, 0), Vector3(0.09, 0.015, 0.045), 6, 4)
		"ale", "mug": _mug(g, Color(1, 0.95, 0.85))
		"mead": _mug(g, Color(1, 0.75, 0.25))
		"meat", "steak":
			g.set_mat(51, Color(0.75, 0.16, 0.14) if id == "meat" else Color(0.42, 0.2, 0.1), 0.03)
			g.blob(Vector3(-0.08, 0, 0), Vector3(0.28, 0.2, 0.17), 5, 0.12, 10, 7)
			g.set_mat(34, Color(1.1, 1.05, 0.95))
			g.xf = Transform3D(Basis(Vector3.BACK, -PI / 2 + 0.25), Vector3(0.12, 0.02, 0))
			g.cyl(Vector3.ZERO, 0.04, 0.035, 0.3, 7)
			g.ball(Vector3(0.03, 0.31, 0), Vector3.ONE * 0.05, 6, 4)
			g.ball(Vector3(-0.03, 0.31, 0), Vector3.ONE * 0.05, 6, 4)
		"stew": _bowl(g, Color(0.6, 0.3, 0.12))
		"soup": _bowl(g, Color(0.35, 0.75, 0.65))
		"bowl": _bowl(g, Color(0.35, 0.24, 0.15))
		"fish": _fish(g, Color(0.6, 0.8, 1.0))
		"gfish": _fish(g, Color(0.75, 0.45, 0.2))
		"wheat":
			for i in 7:
				g.xf = Transform3D(Basis(Vector3.UP, i * 0.9) * Basis(Vector3.BACK, 0.2 if i else 0.0), Vector3.ZERO)
				g.set_mat(29, Color(1.1, 0.9, 0.45))
				g.cyl(Vector3.ZERO, 0.012, 0.012, 0.5, 4)
				g.ball(Vector3(0, 0.58, 0), Vector3(0.035, 0.12, 0.035), 5, 5)
			g.xf = Transform3D.IDENTITY
			g.set_mat(33, Color(0.7, 0.3, 0.2))
			g.cyl(Vector3(0, 0.2, 0), 0.08, 0.08, 0.06, 8)
		"salt", "bonedust", "blood", "qash":
			g.set_mat(33, Color(0.8, 0.6, 0.42), 0, 0.5)
			g.tube([[Vector3.ZERO, 0.2, 0.2], [Vector3(0, 0.12, 0), 0.26, 0.26], [Vector3(0, 0.26, 0), 0.17, 0.17], [Vector3(0, 0.32, 0), 0.21, 0.21]], 10)
			g.set_mat(51, {"salt": Color(1, 1, 1), "bonedust": Color(0.85, 0.8, 0.7), "blood": Color(0.6, 0.03, 0.08), "qash": Color(0.3, 0.3, 0.33)}[id], 0.15)
			g.tube([[Vector3(0, 0.3, 0), 0.18, 0.18], [Vector3(0, 0.42, 0), 0.01, 0.01]], 10)
		"petal":
			g.set_mat(26, Color(0.5, 0.8, 0.4))
			g.cyl(Vector3(0, -0.35, 0), 0.015, 0.02, 0.35, 5)
			for i in 6:
				g.xf = Transform3D(Basis(Vector3.UP, i * TAU / 6) * Basis(Vector3.BACK, 0.5), Vector3.ZERO)
				g.set_mat(51, Color(0.6, 0.7, 1.0), 0.5)
				g.ball(Vector3(0.17, 0, 0), Vector3(0.17, 0.02, 0.085), 7, 5)
			g.xf = Transform3D.IDENTITY
			g.set_mat(51, Color(1, 0.95, 0.6), 1.0)
			g.ball(Vector3(0, 0.03, 0), Vector3.ONE * 0.06, 7, 5)
		"glowcap":
			for q: Array in [[Vector3.ZERO, 1.0], [Vector3(0.2, 0, 0.08), 0.6], [Vector3(-0.17, 0, 0.1), 0.5]]:
				g.set_mat(51, Color(0.85, 0.9, 0.85), 0.15)
				g.cyl(q[0], 0.05 * q[1], 0.04 * q[1], 0.3 * q[1], 8)
				g.set_mat(51, Color(0.15, 0.85, 0.8), 1.0)
				g.tube([[q[0] + Vector3(0, 0.27, 0) * q[1], 0.2 * q[1], 0.2 * q[1]], [q[0] + Vector3(0, 0.38, 0) * q[1], 0.14 * q[1], 0.14 * q[1]], [q[0] + Vector3(0, 0.44, 0) * q[1], 0.02, 0.02]], 10)
		"fang", "qfang", "bone", "dbone":
			if "fang" in id:
				g.set_mat(34, Color(1.15, 1.1, 0.95), 0.04)
				g.tube([[Vector3(-0.12, -0.35, 0), 0.02, 0.02], [Vector3(0.0, -0.12, 0), 0.07, 0.07], [Vector3(0.05, 0.1, 0), 0.1, 0.1], [Vector3(0.03, 0.26, 0), 0.115, 0.115]], 9)
				g.set_mat(51, Color(0.6, 0.15, 0.12))
				g.ball(Vector3(0.03, 0.28, 0), Vector3(0.11, 0.05, 0.11), 8, 4)
			else:
				g.set_mat(34, Color(1.1, 1.05, 0.95) if id == "bone" else Color(1.1, 0.75, 0.5), 0.0 if id == "bone" else 0.25)
				g.xf = Transform3D(Basis(Vector3.BACK, 0.7), Vector3.ZERO)
				g.cyl(Vector3(0, -0.3, 0), 0.06, 0.06, 0.6, 8)
				for y: float in [-0.32, 0.32]:
					for x: float in [-0.06, 0.06]:
						g.ball(Vector3(x, y, 0), Vector3.ONE * 0.09, 8, 5)
		"silk", "qsilk", "cloth", "leather", "hide":
			var c: Color = {"silk": Color(0.95, 0.95, 1), "qsilk": Color(0.7, 1, 0.75), "cloth": Color(0.85, 0.8, 0.65), "leather": Color(0.75, 0.45, 0.25), "hide": Color(0.6, 0.42, 0.28)}[id]
			g.xf = Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(0.3, 0, 0))
			for q: Array in [[Vector3.ZERO, 0.15], [Vector3(-0.02, 0, 0.28), 0.13], [Vector3(0.24, 0, 0.13), 0.13]]:
				g.set_mat(32 if id in ["silk", "qsilk", "cloth"] else 33, c, 0.08 if "silk" in id else 0.0, 0.5)
				g.cyl(q[0], q[1], q[1], 0.6, 12)
			g.set_mat(26, Color(0.8, 0.65, 0.45))
			g.box(Vector3(0.1, 0.3, 0.13), Vector3(0.46, 0.04, 0.5))
		"venom", "ecto", "heart", "qheart", "eye":
			if id == "eye":
				g.set_mat(51, Color(0.95, 0.92, 0.85), 0.1)
				g.ball(Vector3.ZERO, Vector3.ONE * 0.28, 14, 10)
				g.set_mat(51, Color(0.85, 0.5, 0.05), 0.5)
				g.ball(Vector3(0, 0, 0.17), Vector3(0.15, 0.15, 0.125), 10, 7)
				g.set_mat(51, Color(0.02, 0.02, 0.02))
				g.ball(Vector3(0, 0, 0.235), Vector3(0.07, 0.1, 0.07), 8, 6)
			else:
				var c: Color = {"venom": Color(0.4, 0.85, 0.12), "ecto": Color(0.6, 0.95, 1), "heart": Color(0.6, 0.06, 0.08), "qheart": Color(0.9, 0.08, 0.1)}[id]
				g.set_mat(51, c, 0.7 if id != "heart" else 0.15)
				g.blob(Vector3.ZERO, Vector3(0.24, 0.28, 0.2), 4, 0.2, 10, 8)
				g.ball(Vector3(-0.1, 0.18, 0), Vector3.ONE * 0.13, 8, 6)
				g.ball(Vector3(0.12, 0.17, 0), Vector3.ONE * 0.12, 8, 6)
				g.cyl(Vector3(0.04, 0.24, 0), 0.05, 0.035, 0.16, 7)
		"ember", "rime", "crystal", "seed", "qshard", "seal", "qstar":
			var c: Color = {"ember": Color(1, 0.35, 0.05), "rime": Color(0.55, 0.85, 1), "crystal": Color(0.7, 0.35, 1), "seed": Color(1, 0.8, 0.35), "qshard": Color(1, 0.55, 0.2), "seal": Color(1, 0.55, 0.2), "qstar": Color(0.75, 0.85, 1)}[id]
			for i in 5:
				g.xf = Transform3D(Basis(Vector3.UP, i * 1.35) * Basis(Vector3.BACK, 0.45 if i else 0.0), Vector3(0, 0, 0))
				g.set_mat(51, c, 0.9)
				var h := 0.55 if i == 0 else 0.3 + i * 0.03
				g.tube([[Vector3.ZERO, 0.05, 0.05], [Vector3(0, h * 0.65, 0), 0.09, 0.09], [Vector3(0, h, 0), 0.005, 0.005]], 6)
		"ore": _lump(g, 3, Color(0.75, 0.68, 0.65), Color(0.85, 0.5, 0.3))
		"sore": _lump(g, 3, Color(0.8, 0.8, 0.85), Color(0.95, 0.97, 1))
		"obs": _lump(g, 25, Color(0.6, 0.45, 0.85), Color(0.6, 0.2, 0.9))
		"ingot": _bar(g, 30, Color(0.65, 0.62, 0.6))
		"steel": _bar(g, 30, Color(1.0, 1.05, 1.15))
		"silver": _bar(g, 38, Color(1.3, 1.3, 1.35))
		"qiron", "qbless": _bar(g, 30, Color(0.55, 0.65, 0.8) if id == "qiron" else Color(1.3, 1.25, 0.9))
		"gear", "qcog", "qcogr":
			g.set_mat(31, Color(1, 0.8, 0.5) if id == "gear" else Color(1.2, 0.55, 0.4), 0.05, 0.5)
			g.xf = Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3.ZERO)
			g.cyl(Vector3(0, -0.06, 0), 0.25, 0.25, 0.12, 14)
			for i in 9:
				var b := Basis(Vector3.UP, i * TAU / 9)
				g.box(b * Vector3(0.29, 0, 0), Vector3(0.12, 0.11, 0.09), b)
			g.set_mat(51, Color(1, 0.5, 0.15), 0.9)
			g.cyl(Vector3(0, -0.075, 0), 0.09, 0.09, 0.15, 8)
		"wood":
			g.xf = Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(0.32, 0, 0))
			for q: Vector3 in [Vector3(0, 0, -0.13), Vector3(0, 0, 0.13), Vector3(0.22, 0, 0)]:
				g.set_mat(26, Color(0.8, 0.65, 0.5), 0, 0.5)
				g.cyl(q, 0.125, 0.12, 0.64, 9)
				g.set_mat(29, Color(1.1, 0.9, 0.65))
				g.cyl(q + Vector3(0, -0.006, 0), 0.1, 0.1, 0.652, 9)
		"dscale":
			for i in 3:
				g.set_mat(35, Color(0.8, 0.25, 0.15), 0.15, 0.4)
				g.xf = Transform3D(Basis(Vector3.BACK, (i - 1) * 0.55), Vector3((i - 1) * -0.14, 0, i * 0.03))
				g.ball(Vector3(0, 0.1, 0), Vector3(0.16, 0.3, 0.035), 8, 7)
		"ruby": _gem(g, Vector3.ZERO, 0.3, 0.35, Color(1, 0.04, 0.1), 8)
		"sapphire": _gem(g, Vector3.ZERO, 0.3, 0.35, Color(0.08, 0.25, 1), 6)
		"emerald": _gem(g, Vector3.ZERO, 0.28, 0.4, Color(0.05, 0.85, 0.25), 4)
		"diamond": _gem(g, Vector3.ZERO, 0.34, 0.36, Color(0.85, 0.95, 1), 10)
		"amethyst": _gem(g, Vector3.ZERO, 0.28, 0.38, Color(0.65, 0.2, 0.95), 5)
		"gold":
			for i in 16:
				g.set_mat(31, Color(1.35, 1.05, 0.45), 0.12, 0.4)
				var b := Basis(Vector3(G.h1(i, 2) - 0.5, 0, G.h1(i, 3) - 0.5).normalized(), 0.35 if i < 12 else 1.0)
				var q := Vector3(cos(i * 2.4) * 0.28 * (1 - i * 0.05), i * 0.028, sin(i * 2.4) * 0.28 * (1 - i * 0.05))
				g.xf = Transform3D(b, q)
				g.tube([[Vector3(0, -0.02, 0), 0.12, 0.12], [Vector3(0, 0.02, 0), 0.12, 0.12]], 12)
		"arrow": return Gear.arrow()
		"pick":
			g.xf = Transform3D(Basis(Vector3.BACK, 0.7), Vector3.ZERO)
			g.set_mat(30, Color(1, 1, 1), 0, 0.4)
			g.box(Vector3.ZERO, Vector3(0.035, 0.7, 0.025))
			g.box(Vector3(0.05, 0.33, 0), Vector3(0.1, 0.035, 0.025))
			g.box(Vector3(0.035, 0.25, 0), Vector3(0.07, 0.03, 0.025))
			g.set_mat(31, Color.WHITE, 0, 0.4)
			g.xf = Transform3D(Basis(Vector3.BACK, 0.7) * Basis(Vector3.RIGHT, PI / 2), Vector3(0.28, -0.3, 0))
			g.tube([[Vector3(0, -0.02, 0), 0.11, 0.11], [Vector3(0, 0.02, 0), 0.11, 0.11]], 10)
		"rod":
			g.xf = Transform3D(Basis(Vector3.BACK, -0.6), Vector3.ZERO)
			g.set_mat(26, Color(1.1, 0.85, 0.6))
			g.tube([[Vector3(0, -0.5, 0), 0.03, 0.03], [Vector3(0, 0.55, 0), 0.008, 0.008]], 6)
			g.set_mat(31)
			g.cyl(Vector3(0.05, -0.3, 0), 0.06, 0.06, 0.05, 8)
			g.xf = Transform3D.IDENTITY
			g.set_mat(51, Color(0.95, 0.95, 0.95), 0.2)
			g.box(Vector3(0.31, 0.17, 0), Vector3(0.008, 0.56, 0.008))
			g.set_mat(51, Color(0.95, 0.15, 0.1), 0.2)
			g.ball(Vector3(0.31, -0.13, 0), Vector3.ONE * 0.04, 7, 5)
		"pickaxe", "hatchet":
			g.xf = Transform3D(Basis(Vector3.BACK, -0.6), Vector3.ZERO)
			g.set_mat(26, Color(1, 0.8, 0.6))
			g.cyl(Vector3(0, -0.45, 0), 0.03, 0.03, 0.85, 7)
			g.set_mat(30, Color(0.85, 0.87, 0.9), 0, 0.4)
			if id == "pickaxe":
				g.box(Vector3(0, 0.36, 0), Vector3(0.12, 0.1, 0.09))
				for s: float in [-1.0, 1.0]:
					g.box(Vector3(s * 0.16, 0.35, 0), Vector3(0.24, 0.07, 0.06), Basis(Vector3.BACK, -s * 0.25))
					g.box(Vector3(s * 0.31, 0.28, 0), Vector3(0.14, 0.045, 0.045), Basis(Vector3.BACK, -s * 0.55))
			else:
				g.box(Vector3(0.05, 0.32, 0), Vector3(0.2, 0.13, 0.05))
				g.box(Vector3(0.17, 0.31, 0), Vector3(0.07, 0.24, 0.025))
		"tmap": _roll(g, Color(0.95, 0.78, 0.5), Color(0.8, 0.12, 0.08))
		"scroll": _roll(g, Color(1, 0.92, 0.75), Color(1, 0.4, 0.05))
		"scroll2": _roll(g, Color(1, 0.92, 0.75), Color(1, 0.9, 0.35))
		"scroll3": _roll(g, Color(0.8, 0.85, 0.75), Color(0.35, 0.8, 0.4))
		"letter", "qrune":
			g.set_mat(32, Color(1, 0.93, 0.78), 0.05, 0.6)
			g.box(Vector3.ZERO, Vector3(0.6, 0.4, 0.03))
			g.set_mat(32, Color(0.85, 0.76, 0.6), 0, 0.6)
			for s: float in [-1.0, 1.0]:
				g.box(Vector3(s * 0.14, 0.08, 0.02), Vector3(0.34, 0.015, 0.01), Basis(Vector3.BACK, s * 0.55))
			g.set_mat(51, Color(0.75, 0.08, 0.06) if id == "letter" else Color(0.4, 0.8, 1), 0.3)
			g.ball(Vector3(0, -0.01, 0.025), Vector3(0.07, 0.07, 0.02), 9, 5)
		"plate":
			g.set_mat(23, Color(1, 0.8, 0.6), 0, 0.5)
			g.xf = Transform3D(Basis(Vector3.RIGHT, 1.1), Vector3.ZERO)
			g.tube([[Vector3.ZERO, 0.16, 0.16], [Vector3(0, 0.05, 0), 0.32, 0.32]], 14)
		"cup", "goblet", "relic":
			g.set_mat(38 if id == "goblet" else 31 if id == "relic" else 30, Color(1.2, 1.1, 0.9), 0.05, 0.5)
			g.tube([[Vector3.ZERO, 0.17, 0.17], [Vector3(0, 0.03, 0), 0.15, 0.15], [Vector3(0, 0.06, 0), 0.035, 0.035], [Vector3(0, 0.25, 0), 0.035, 0.035], [Vector3(0, 0.32, 0), 0.15, 0.15], [Vector3(0, 0.55, 0), 0.18, 0.18]], 12)
			if id != "cup":
				for i in 5:
					g.set_mat(51, Color(1, 0.1, 0.1) if i % 2 else Color(0.1, 0.4, 1), 0.5)
					g.ball(Vector3(cos(i * TAU / 5) * 0.17, 0.43, sin(i * TAU / 5) * 0.17), Vector3.ONE * 0.03, 6, 4)
		"candle", "qflame", "qlantern": 
			g.set_mat(31, Color.WHITE, 0, 0.5)
			g.tube([[Vector3.ZERO, 0.2, 0.2], [Vector3(0, 0.04, 0), 0.06, 0.06], [Vector3(0, 0.2, 0), 0.05, 0.05], [Vector3(0, 0.24, 0), 0.1, 0.1]], 10)
			g.set_mat(51, Color(0.98, 0.94, 0.84), 0.15)
			g.cyl(Vector3(0, 0.24, 0), 0.055, 0.055, 0.24, 9)
			Kit.fire(g, Vector3(0, 0.48, 0), 0.17)
			if id == "qlantern":
				g.set_mat(30, Color(0.4, 0.4, 0.45), 0, 0.4)
				for i in 4:
					g.box(Vector3(cos(i * PI / 2 + 0.78) * 0.2, 0.36, sin(i * PI / 2 + 0.78) * 0.2), Vector3(0.025, 0.72, 0.025))
				g.tube([[Vector3(0, 0.7, 0), 0.25, 0.25], [Vector3(0, 0.86, 0), 0.03, 0.03]], 4)
		"idol":
			g.set_mat(23, Color(0.75, 0.8, 0.6), 0, 0.5)
			g.tube([[Vector3.ZERO, 0.17, 0.17], [Vector3(0, 0.08, 0), 0.17, 0.17], [Vector3(0, 0.1, 0), 0.11, 0.11], [Vector3(0, 0.34, 0), 0.14, 0.14], [Vector3(0, 0.38, 0), 0.07, 0.07]], 9)
			g.ball(Vector3(0, 0.49, 0), Vector3(0.13, 0.13, 0.12), 9, 6)
			g.set_mat(51, Color(0.2, 1, 0.5), 1.0)
			for x: float in [-0.05, 0.05]:
				g.ball(Vector3(x, 0.5, 0.11), Vector3.ONE * 0.025, 5, 4)
		"skull":
			g.set_mat(34, Color(1.1, 1.05, 0.95), 0, 0.5)
			g.ball(Vector3(0, 0.12, -0.02), Vector3(0.21, 0.2, 0.23), 12, 8)
			g.box(Vector3(0, -0.1, 0.09), Vector3(0.2, 0.14, 0.16))
			g.set_mat(51, Color(0.03, 0.02, 0.02))
			for x: float in [-0.085, 0.085]:
				g.ball(Vector3(x, 0.08, 0.175), Vector3(0.055, 0.055, 0.045), 7, 5)
			for i in 5:
				g.box(Vector3(-0.07 + i * 0.035, -0.13, 0.172), Vector3(0.007, 0.07, 0.005))
		"crownb":
			g.set_mat(31, Color(1.3, 1.05, 0.5), 0.1, 0.5)
			g.tube([[Vector3.ZERO, 0.27, 0.27], [Vector3(0, 0.12, 0), 0.29, 0.29]], 14, false)
			g.tube([[Vector3(0, 0.12, 0), 0.26, 0.26], [Vector3.ZERO, 0.24, 0.24]], 14, false)
			for i in 6:
				var a := i * TAU / 7
				g.tube([[Vector3(cos(a) * 0.28, 0.1, sin(a) * 0.28), 0.055, 0.055], [Vector3(cos(a) * 0.31, 0.32, sin(a) * 0.31), 0.004, 0.004]], 4)
		"qlocket":
			g.set_mat(31, Color(1.3, 1.1, 0.6), 0.1, 0.5)
			g.ball(Vector3.ZERO, Vector3(0.18, 0.22, 0.06), 10, 7)
			for i in 14:
				var a := i * PI / 13
				g.ball(Vector3(cos(a) * 0.25, 0.2 + sin(a) * 0.32, 0), Vector3.ONE * 0.022, 5, 3)
		"qpearl":
			g.set_mat(51, Color(0.1, 0.09, 0.14), 0.4)
			g.ball(Vector3.ZERO, Vector3.ONE * 0.28, 16, 12)
			g.set_mat(51, Color(0.8, 0.75, 1), 0.8)
			g.ball(Vector3(-0.1, 0.13, 0.2), Vector3.ONE * 0.05, 7, 5)
		_:
			g.set_mat(33, Color(0.8, 0.6, 0.4))
			g.blob(Vector3.ZERO, Vector3(0.25, 0.22, 0.25), 3, 0.15, 9, 7)
	return g.mesh()
static func _gear(i: Dictionary) -> ArrayMesh:
	if i.k == "weapon":
		return Gear.weapon(i)
	var g := _new()
	if i.k == "book":
		_book(g, Color.from_hsv(G.h1(hash(i.n) % 9999, 3), 0.55, 0.6))
		return g.mesh()
	if i.k == "tome":
		_book(g, Magic.col(i.sp).lerp(Color(0.4, 0.3, 0.3), 0.35), 0.35)
		return g.mesh()
	if i.t == "shield":
		return Gear.shield(i)
	if i.t in ["ring", "amulet"]:
		var c := Color(1.3, 1.05, 0.5) if not i.n.begins_with("Silver") else Color(1.2, 1.2, 1.3)
		var gem: Color = {"Ruby": Color(1, 0.05, 0.1), "Sapphire": Color(0.1, 0.3, 1), "Emerald": Color(0.05, 0.9, 0.3)}.get(String(i.n).get_slice(" ", 0), Items.RCOL[i.q])
		g.set_mat(31 if c.b < 1 else 38, c, 0.08, 0.4)
		var R := 0.24 if i.t == "ring" else 0.36
		for k in 28:
			var a := k * TAU / 28
			if i.t == "ring":
				g.box(Vector3(cos(a) * R, sin(a) * R, 0), Vector3(0.05, 0.062, 0.09), Basis(Vector3.BACK, a))
			else:
				g.ball(Vector3(cos(a) * R * 0.8, sin(a) * R + 0.12, 0), Vector3.ONE * 0.026, 5, 3)
		if i.t == "ring":
			_gem(g, Vector3(0, 0.33, 0), 0.1, 0.1, gem, 6)
		else:
			g.ball(Vector3(0, -0.33, 0), Vector3(0.13, 0.13, 0.03), 10, 6)
			g.set_mat(51, gem, 0.8)
			g.ball(Vector3(0, -0.33, 0.03), Vector3(0.08, 0.08, 0.04), 8, 5)
		return g.mesh()
	var A: Array = Items.AM[i.m]
	var T: Color = A[1]
	if i.has("tint"):
		T = i.tint
	var tr := Color(1.2, 0.95, 0.5) if i.q >= 3 else Color(0.8, 0.75, 0.7)
	var gl := 0.0 if i.q < 4 else 0.12
	var hv: bool = A[5] == 1
	var m := func(k := 1.0) -> void: g.set_mat(A[2], Color(T.r * k, T.g * k, T.b * k), gl, 0.5)
	var trim := func() -> void: g.set_mat(31 if i.q >= 3 else 33, tr if i.q >= 3 else Color(0.45, 0.3, 0.2), 0, 0.5)
	match i.t:
		"head":
			m.call()
			if hv:
				g.tube([[Vector3(0, 0, 0), 0.23, 0.25], [Vector3(0, 0.2, 0), 0.23, 0.26], [Vector3(0, 0.36, 0), 0.17, 0.19], [Vector3(0, 0.43, 0), 0.03, 0.04]], 12)
				g.set_mat(51, Color(0.02, 0.02, 0.02))
				g.box(Vector3(0, 0.17, 0.215), Vector3(0.3, 0.05, 0.1))
				g.box(Vector3(0, 0.07, 0.215), Vector3(0.035, 0.18, 0.09))
				trim.call()
				g.box(Vector3(0, 0.4, 0), Vector3(0.035, 0.12, 0.42))
				g.tube([[Vector3(0, -0.01, 0), 0.24, 0.265], [Vector3(0, 0.03, 0), 0.24, 0.265]], 12)
				g.box(Vector3(0, 0.215, 0.24), Vector3(0.32, 0.03, 0.06))
			else:
				g.tube([[Vector3(0, -0.12, -0.03), 0.3, 0.26], [Vector3(0, 0.02, -0.02), 0.22, 0.22], [Vector3(0, 0.24, -0.02), 0.22, 0.24], [Vector3(0, 0.38, -0.06), 0.13, 0.15], [Vector3(0, 0.42, -0.14), 0.03, 0.03]], 12)
				g.set_mat(51, Color(0.03, 0.02, 0.02))
				g.ball(Vector3(0, 0.15, 0.13), Vector3(0.14, 0.17, 0.1), 10, 7)
		"chest":
			m.call()
			g.tube([[Vector3(0, -0.3, 0), 0.27, 0.17], [Vector3(0, -0.1, 0), 0.22, 0.145], [Vector3(0, 0.16, 0), 0.3, 0.19], [Vector3(0, 0.3, 0), 0.22, 0.14], [Vector3(0, 0.34, 0), 0.1, 0.09]], 14)
			m.call(0.85)
			for s: float in [-1.0, 1.0]:
				g.ball(Vector3(s * 0.32, 0.22, 0), Vector3(0.15, 0.12, 0.15) if hv else Vector3(0.11, 0.1, 0.11), 10, 6)
				g.tube([[Vector3(s * 0.34, 0.18, 0), 0.085, 0.085], [Vector3(s * 0.39, -0.03, 0), 0.075, 0.075]], 8)
			trim.call()
			g.tube([[Vector3(0, -0.15, 0), 0.245, 0.16], [Vector3(0, -0.09, 0), 0.235, 0.155]], 14)
			g.box(Vector3(0, -0.12, 0.16), Vector3(0.09, 0.08, 0.03))
			if hv:
				g.box(Vector3(0, 0.13, 0.185), Vector3(0.03, 0.3, 0.03))
		"hands":
			for s: float in [-1.0, 1.0]:
				g.xf = Transform3D(Basis(Vector3.BACK, s * 0.2), Vector3(s * 0.2, 0, 0))
				m.call()
				g.tube([[Vector3(0, -0.3, 0), 0.12, 0.12], [Vector3(0, 0.0, 0), 0.08, 0.075]], 10)
				g.box(Vector3(0, 0.09, 0), Vector3(0.17, 0.18, 0.08))
				for k in 4:
					g.box(Vector3(-0.063 + k * 0.042, 0.24, 0), Vector3(0.034, 0.16 - absf(k - 1.4) * 0.02, 0.055))
				g.box(Vector3(-s * 0.115, 0.1, 0.01), Vector3(0.045, 0.14, 0.05), Basis(Vector3.BACK, s * 0.5))
				trim.call()
				g.tube([[Vector3(0, -0.31, 0), 0.128, 0.128], [Vector3(0, -0.26, 0), 0.122, 0.122]], 10)
		"legs":
			m.call()
			g.tube([[Vector3(0, 0.2, 0), 0.2, 0.14], [Vector3(0, 0.36, 0), 0.19, 0.13]], 12)
			for s: float in [-1.0, 1.0]:
				m.call(0.9)
				g.tube([[Vector3(s * 0.13, -0.4, 0), 0.075, 0.08], [Vector3(s * 0.12, -0.12, 0), 0.1, 0.105], [Vector3(s * 0.1, 0.22, 0), 0.115, 0.125]], 10)
				if hv:
					m.call(1.1)
					g.ball(Vector3(s * 0.12, -0.1, 0.075), Vector3(0.085, 0.085, 0.06), 8, 6)
			trim.call()
			g.tube([[Vector3(0, 0.31, 0), 0.205, 0.145], [Vector3(0, 0.37, 0), 0.205, 0.145]], 12)
			g.box(Vector3(0, 0.34, 0.145), Vector3(0.08, 0.07, 0.03))
		_:
			for s: float in [-1.0, 1.0]:
				g.xf = Transform3D(Basis(Vector3.UP, s * 0.15), Vector3(s * 0.15, 0, 0))
				m.call()
				g.tube([[Vector3(0, 0, -0.06), 0.095, 0.1], [Vector3(0, 0.36, -0.06), 0.115, 0.115]], 10)
				g.ball(Vector3(0, 0.05, 0.08), Vector3(0.1, 0.075, 0.2), 10, 6)
				g.set_mat(33, Color(0.25, 0.17, 0.12))
				g.box(Vector3(0, -0.015, 0.05), Vector3(0.19, 0.04, 0.42))
				trim.call()
				g.tube([[Vector3(0, 0.31, -0.06), 0.122, 0.122], [Vector3(0, 0.37, -0.06), 0.124, 0.124]], 10)
	return g.mesh()
static func orb(c: Color) -> ArrayMesh:  # a spell, as a little burning star
	var k := "orb" + c.to_html()
	if not cache.has(k):
		var g := _new()
		g.set_mat(51, c, 0.9)
		g.ball(Vector3.ZERO, Vector3.ONE * 0.17, 9, 7)
		for i in 9:
			g.xf = Transform3D(Basis(Vector3.UP, i * 2.4) * Basis(Vector3.BACK, i * 0.7), Vector3.ZERO)
			g.set_mat(51, c.darkened(0.15), 0.7)
			g.tube([[Vector3(0, 0.12, 0), 0.07, 0.07], [Vector3(0, 0.38, 0), 0.003, 0.003]], 4)
		cache[k] = g.mesh()
	return cache[k]
