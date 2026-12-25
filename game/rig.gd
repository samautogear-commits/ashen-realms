class_name Rig extends Node3D
# Skinned low-poly bodies with procedural animation. Plans: "man" (any two-legged thing), "beast" (four legs, optional wings), "spider", "snake".
var sk := Skeleton3D.new()
var mi := MeshInstance3D.new()
var plan := "man"
var look := {}
var eq := {}
var B := {}
var rest: Array[Vector3] = []
var par: Array[int] = []
var aw := 1.0
var cur: Array[Quaternion] = []
var tg: Array[Vector3] = []
var rhand := MeshInstance3D.new()
var lhand := MeshInstance3D.new()
var shield := MeshInstance3D.new()
var speed := 0.0
var phase := 0.0
var t := 0.0
var act := ""
var act_t := 0.0
var act_len := 1.0
var combat := false
var block := false
var sneak := false
var air := false
var swim := false
var soar := false
var soar_k := 0.0  # 0 hanging in the air, 1 stretched out at full speed
var ride := false
var sit := false
var kneel := 0.0  # 0 stands, 1 is down on one knee with both hands at a lock
var twist := 0.0
var lift := 0.0  # both arms push a lid up
var dead := false
var fly := false
var draw := 0.0
var aim := 0.0
var two := false
var arms := false
var hurt := 0.0
var bob := 0.0
var S := 1.0
var strafe := 0.0
var talk := false
var mouth := 0.0
var work := false
var wtype := ""
var bony := false
var fine := false  # the detailed head, for faces seen close up
var blink_t := 2.0
var gaze := 0.0
var job := -1
func bone(n: String, p: String, at: Vector3) -> int:
	var i := sk.add_bone(n)
	var pi := -1 if p == "" else int(B[p])
	B[n] = i
	sk.set_bone_parent(i, pi)
	rest.append(at)
	par.append(pi)
	sk.set_bone_rest(i, Transform3D(Basis.IDENTITY, at - (rest[pi] if pi >= 0 else Vector3.ZERO)))
	sk.set_bone_pose_position(i, at - (rest[pi] if pi >= 0 else Vector3.ZERO))
	cur.append(Quaternion.IDENTITY)
	tg.append(Vector3.ZERO)
	return i
func _attach(n: String, m: MeshInstance3D) -> void:
	var a := BoneAttachment3D.new()
	sk.add_child(a)
	a.bone_name = n
	a.add_child(m)
	m.material_override = G.world.m_in if arms else G.world.m_out
func build(l: Dictionary, e := {}, arms_only := false) -> void:
	look = l
	eq = e
	arms = arms_only
	plan = l.get("plan", "man")
	add_child(sk)
	sk.add_child(mi)
	mi.material_override = G.world.m_in if arms else G.world.m_out
	S = l.get("s", 1.0)
	sk.scale = Vector3.ONE * S
	bony = l.get("bony", false)
	aw = 1.0
	match plan:
		"man":
			for b: Array in [["hips", "", Vector3(0, 0.95, 0)], ["spine", "hips", Vector3(0, 1.06, 0)], ["chest", "spine", Vector3(0, 1.26, 0)], ["head", "chest", Vector3(0, 1.53, 0)], ["lua", "chest", Vector3(-0.21, 1.44, 0)], ["lfa", "lua", Vector3(-0.235, 1.17, 0)], ["lh", "lfa", Vector3(-0.245, 0.92, 0)], ["rua", "chest", Vector3(0.21, 1.44, 0)], ["rfa", "rua", Vector3(0.235, 1.17, 0)], ["rh", "rfa", Vector3(0.245, 0.92, 0)], ["lt", "hips", Vector3(-0.105, 0.93, 0)], ["ls", "lt", Vector3(-0.11, 0.5, 0)], ["lf", "ls", Vector3(-0.11, 0.08, 0)], ["rt", "hips", Vector3(0.105, 0.93, 0)], ["rs", "rt", Vector3(0.11, 0.5, 0)], ["rf", "rs", Vector3(0.11, 0.08, 0)], ["t1", "hips", Vector3(0, 0.95, 0.12)], ["t2", "t1", Vector3(0, 0.75, 0.35)], ["jaw", "head", Vector3(0, 1.58, -0.02)]]:
				var at: Vector3 = b[2]
				if not bony:
					var q := String(b[0]).substr(1)
					var side := -1.0 if String(b[0])[0] == "l" else 1.0
					if b[0] == "jaw": at = Human._H(Vector3(0, 1.625, 0.0), l.get("head", 1.0))  # it hinges below the ears
					elif q in ["ua", "fa", "h"]: at.x = side * ({"ua": 0.176, "fa": 0.204, "h": 0.2215}[q] + Human.wide(l) * 0.1)
					elif q in ["t", "s", "f"]: at.x = side * {"t": 0.088, "s": 0.1, "f": 0.106}[q]
				bone(b[0], b[1], at)
			if not bony:
				var hz: float = l.get("head", 1.0)
				var ex: float = 0.0315 + l.get("eyesp", 0.0) * 0.0054
				bone("lids", "head", Human._H(Vector3(0, Human.EYES_Y, Human.EYES_Z), hz))
				bone("el", "head", Human._H(Vector3(-ex, Human.EYES_Y, Human.EYES_Z), hz))
				bone("er", "head", Human._H(Vector3(ex, Human.EYES_Y, Human.EYES_Z), hz))
				rhand.position = Vector3(-0.0135, -0.093, 0)
				lhand.position = Vector3(0.0135, -0.093, 0)
				blink_t = randf_range(0.5, 5.0)
			_attach("rh", rhand)
			_attach("lh", lhand)
			_attach("lfa", shield)
		"beast":
			_beast_bones()
		"spider":
			bone("body", "", Vector3(0, 0.75, 0))
			bone("abd", "body", Vector3(0, 0.8, 0.35))
			bone("head", "body", Vector3(0, 0.72, -0.35))
			for i in 8:
				var s := -1.0 if i < 4 else 1.0
				var z := -0.3 + (i % 4) * 0.2
				bone("a%d" % i, "body", Vector3(s * 0.25, 0.72, z))
				bone("b%d" % i, "a%d" % i, Vector3(s * 0.85, 1.2, z * 2.4 - 0.05))
		"snake":
			for i in 10:
				bone("s%d" % i, "" if i == 0 else "s%d" % (i - 1), Vector3(0, [1.5, 1.35, 1.0, 0.5, 0.2, 0.16, 0.14, 0.12, 0.1, 0.08][i], [-0.35, -0.05, 0.1, 0.15, 0.4, 0.8, 1.2, 1.6, 2.0, 2.4][i]))
	dress(e)
func _t(g: Geo, r: Array, s := 8, cap := true) -> void:
	g.tube(r, s, cap)
func dress(e: Dictionary) -> void:
	if job >= 0:
		WorkerThreadPool.wait_for_task_completion(job)
		job = -1
	eq = e
	if plan == "man" and not bony and not arms and (not fine or mi.mesh != null) and DisplayServer.get_name() != "headless":  # a crowd is dressed in the background, so nothing stutters
		Human.data()
		if mi.mesh == null: sk.visible = false
		job = WorkerThreadPool.add_task(func() -> void: _fit.call_deferred(_geo()), false, "a person")
	else: _fit(_geo())
	if plan == "man": _gear(e)
func _notification(w: int) -> void:
	if w == NOTIFICATION_PREDELETE and job >= 0: WorkerThreadPool.wait_for_task_completion(job)
func _geo() -> Geo:
	var g := Geo.new()
	g.skinned = true
	g.solid = false
	match plan:
		"man":
			_man(g)
		"beast":
			_beast(g)
		"spider":
			_spider(g)
		"snake":
			_snake(g)
	return g
func refine() -> void:  # somebody is about to be looked in the eye
	if plan == "man" and not bony and not fine:
		fine = true
		dress(eq)
func _fit(g: Geo) -> void:
	if job >= 0:
		WorkerThreadPool.wait_for_task_completion(job)
		job = -1
	sk.visible = true
	mi.mesh = g.mesh()
	mi.skin = sk.create_skin_from_rest_transforms()
	mi.skeleton = NodePath("..")
	mi.custom_aabb = AABB(Vector3(-2.5, -1, -2.5), Vector3(5, 5, 5)) if plan != "beast" else AABB(Vector3(-7, -2, -7), Vector3(14, 9, 14))
	if plan == "man" and not bony and not arms: _hang(g)
var tail: Drape
var cape: Drape
var gown: Drape
var mane: Drape
func _hang(g: Geo) -> void:  # what dangles
	var sd: Dictionary = g.get_meta(&"skirt", {})
	if sd.is_empty():
		if gown:
			gown.queue_free()
			gown = null
	else:
		if gown == null:
			gown = Drape.new()
			sk.add_child(gown)
		elif gown.job >= 0:
			WorkerThreadPool.wait_for_task_completion(gown.job)
			gown.job = -1
		gown.rings = sd.rings
		gown.set_up(self, 3, sd.col, sd.layer, PackedFloat32Array())
		gown.material_override.set_shader_parameter("trim", Vector3(sd.trim.r, sd.trim.g, sd.trim.b))
	var hd: Dictionary = g.get_meta(&"locks", {})
	if mane and mane.job >= 0:
		WorkerThreadPool.wait_for_task_completion(mane.job)
		mane.job = -1
	if hd.is_empty():
		if mane:
			mane.queue_free()
			mane = null
	else:
		if mane == null:
			mane = Drape.new()
			sk.add_child(mane)
		mane.strands(hd)
		mane.set_up(self, 4, Color.WHITE, 37, g.get_meta(&"back", PackedFloat32Array()))
	for d: Drape in [tail, cape]:
		if d and d.job >= 0:
			WorkerThreadPool.wait_for_task_completion(d.job)
			d.job = -1
	var tb: PackedFloat32Array = g.get_meta(&"back", PackedFloat32Array())
	if tb.is_empty() or not eq.get("cape"):
		if cape:
			cape.queue_free()
			cape = null
	if tb.is_empty(): return
	if look.get("tail", false):
		if tail == null:
			tail = Drape.new()
			sk.add_child(tail)
		var L: int = look.get("layer", 36)
		tail.set_up(self, 2 if L == 37 else 1, look.get("skin", Color(0.85, 0.65, 0.52)), L, tb)
	if eq.get("cape"):
		if cape == null:
			cape = Drape.new()
			sk.add_child(cape)
		cape.set_up(self, 0, eq.cape, 45, tb)
func _gear(e: Dictionary) -> void:
	rhand.mesh = Gear.weapon(e.weapon) if e.get("weapon") else null
	lhand.mesh = Gear.weapon(e.off) if e.get("off") else null
	Slash.put(self, rhand, e.weapon if e.get("weapon") else {})
	Slash.put(self, lhand, e.off if e.get("off") else {})
	shield.mesh = Gear.shield(e.shield) if e.get("shield") else null
	two = e.get("weapon") != null and Items.WT[e.weapon.t][4] == 1
	wtype = e.weapon.t if e.get("weapon") else ""
	if wtype in ["bow", "crossbow"]:
		lhand.mesh = rhand.mesh if wtype == "bow" else null
		if wtype == "bow":
			rhand.mesh = null
	shield.position = Vector3(-0.03, -0.12, 0)
func _skin(p: String) -> Array:  # which surface covers a body part
	var it: Variant = eq.get(p)
	if it:
		var a: Array = Items.AM[it.m]
		var tn: Color = it.get("tint", a[1])
		return [a[2], tn, a[5], it.m]
	if p in ["chest", "legs"] and look.get("layer", 36) == 36 and not look.get("bony", false) and look.get("s", 1.0) < 1.3 and not look.has("snout"):  # plain linen under everything
		return [32, Color(0.62, 0.56, 0.46) if p == "chest" else Color(0.4, 0.34, 0.28), 0, ""]
	return [look.get("layer", 36), look.get("skin", Color(0.85, 0.65, 0.52)), 0, ""]
func _man(g: Geo) -> void:
	if bony: _bones(g)
	else: Human.build(self, g)
func _bones(g: Geo) -> void:  # the walking dead, down to the frame
	var b := B
	var k: float = look.get("bulk", 1.0)
	var fem: bool = look.get("fem", false)
	var sx := k * (0.9 if fem else 1.0)
	var bony: bool = look.get("bony", false)
	if bony:
		k *= 0.62
		sx *= 0.8
	var L: int = look.get("layer", 36)
	var sc: Color = look.get("skin", Color(0.85, 0.65, 0.52))
	var gl: float = look.get("glow", 0.0)
	var c := _skin("chest")
	var l := _skin("legs")
	var h := _skin("hands")
	var f := _skin("feet")
	var hd := _skin("head")
	for side in 2:
		var s := -aw if side == 0 else aw
		var P := "l" if side == 0 else "r"
		var ua: int = b[P + "ua"]
		var fa: int = b[P + "fa"]
		var ha: int = b[P + "h"]
		var ak := k * (1.12 if c[2] else 1.0)
		g.set_mat(c[0], c[1], gl, 0.6)
		_t(g, [[Vector3(s * 0.17, 1.47, 0), 0.075 * ak, 0.08 * ak, b.chest, ua, 0.6], [Vector3(s * 0.225, 1.4, 0), 0.07 * ak, 0.075 * ak, ua], [Vector3(s * 0.235, 1.24, 0), 0.055 * ak, 0.06 * ak, ua], [Vector3(s * 0.237, 1.17, 0), 0.05 * ak, 0.052 * ak, ua, fa, 0.5], [Vector3(s * 0.24, 1.08, -0.005), 0.052 * ak, 0.054 * ak, fa], [Vector3(s * 0.245, 0.95, -0.005), 0.038 * ak, 0.042 * ak, fa]])
		g.bone = b.chest
		g.ball(Vector3(s * 0.16, 1.425, 0), Vector3(0.085, 0.08, 0.085) * ak, 8, 6)
		g.bone = ua
		g.ball(Vector3(s * 0.21, 1.43, 0), Vector3(0.084, 0.086, 0.086) * ak, 9, 6)
		g.bone = fa
		g.ball(Vector3(s * 0.235, 1.17, 0), Vector3(0.054, 0.056, 0.057) * ak, 8, 5)
		if h[3] != "":
			g.set_mat(h[0], h[1], 0, 0.5)
			_t(g, [[Vector3(s * 0.24, 1.09, -0.005), 0.064 * k, 0.066 * k, fa], [Vector3(s * 0.245, 0.95, -0.005), 0.048 * k, 0.052 * k, fa, ha, 0.3]])
		else:
			g.set_mat(L, sc, gl, 0.6)
		g.bone = ha
		g.ball(Vector3(s * 0.245, 0.925, -0.005), Vector3(0.036, 0.038, 0.042) * k, 7, 4)
		_t(g, [[Vector3(s * 0.245, 0.945, -0.005), 0.034 * k, 0.04 * k, fa, ha, 0.7], [Vector3(s * 0.245, 0.88, -0.01), 0.032 * k, 0.05 * k, ha], [Vector3(s * 0.243, 0.81, -0.02), 0.024 * k, 0.038 * k, ha]], 6)
		_t(g, [[Vector3(s * 0.235, 0.91, -0.05 * k), 0.013, 0.013, ha], [Vector3(s * 0.22, 0.85, -0.075 * k), 0.01, 0.01, ha]], 4)
		if look.get("claws", false):
			g.set_mat(34, Color(0.6, 0.55, 0.45), 0, 0.3)
			for i in 3:
				_t(g, [[Vector3(s * 0.243, 0.82, -0.04 + i * 0.025), 0.01, 0.01, ha], [Vector3(s * 0.243, 0.72, -0.06 + i * 0.03), 0.002, 0.002, ha]], 4)
		if c[2]:
			g.set_mat(c[0], c[1] * 1.08, 0, 0.6)
			g.bone = ua
			g.ball(Vector3(s * 0.23, 1.46, 0), Vector3(0.115, 0.09, 0.115) * k, 8, 5)
			g.ball(Vector3(s * 0.245, 1.4, 0), Vector3(0.1, 0.07, 0.105) * k, 8, 4)
			if c[3] in ["Obsidian", "Dragonbone"]:
				_t(g, [[Vector3(s * 0.25, 1.5, 0), 0.035, 0.035, ua], [Vector3(s * 0.37, 1.63, 0), 0.002, 0.002, ua]], 5)
		if arms:
			continue
		s = signf(s)
		var th: int = b[P + "t"]
		var sh: int = b[P + "s"]
		var ft: int = b[P + "f"]
		g.set_mat(l[0], l[1], gl, 0.7)
		_t(g, [[Vector3(s * 0.09, 0.98, 0), 0.09 * k, 0.11 * k, b.hips, th, 0.5], [Vector3(s * 0.105, 0.86, 0), 0.088 * k, 0.1 * k, th], [Vector3(s * 0.11, 0.6, 0), 0.062 * k, 0.07 * k, th], [Vector3(s * 0.11, 0.5, -0.005), 0.055 * k, 0.062 * k, th, sh, 0.5], [Vector3(s * 0.11, 0.36, 0.01), 0.056 * k, 0.066 * k, sh], [Vector3(s * 0.11, 0.1, 0.0), 0.038 * k, 0.045 * k, sh, ft, 0.3]])
		g.bone = th
		g.ball(Vector3(s * 0.105, 0.93, 0), Vector3(0.09, 0.09, 0.105) * k, 8, 6)
		g.bone = sh
		g.ball(Vector3(s * 0.11, 0.5, -0.003), Vector3(0.058, 0.06, 0.064) * k, 8, 5)
		g.set_mat(f[0], f[1], 0 if f[3] != "" else gl, 0.5)
		if f[3] != "":
			_t(g, [[Vector3(s * 0.11, 0.38, 0.008), 0.066 * k, 0.076 * k, sh], [Vector3(s * 0.11, 0.1, 0), 0.052 * k, 0.06 * k, sh, ft, 0.4]])
		_t(g, [[Vector3(s * 0.11, 0.05, 0.07), 0.04, 0.045, ft], [Vector3(s * 0.11, 0.055, -0.03), 0.05, 0.05, ft], [Vector3(s * 0.112, 0.035, -0.17), 0.045, 0.03, ft]], 7)
		if l[2]:
			g.bone = sh
			g.set_mat(l[0], l[1] * 1.08, 0, 0.5)
			g.ball(Vector3(s * 0.11, 0.51, -0.05), Vector3(0.06, 0.075, 0.05) * k, 7, 4)
	if arms:
		return
	g.set_mat(c[0], c[1], gl, 0.8)
	var bw := 0.155 * sx
	var cw := (0.185 if not fem else 0.165) * sx
	if bony:
		g.set_mat(L, sc, gl, 0.6)
		_t(g, [[Vector3(0, 0.95, 0.02), 0.035, 0.035, b.hips], [Vector3(0, 1.2, 0.03), 0.03, 0.03, b.spine, b.chest, 0.5], [Vector3(0, 1.52, 0.02), 0.028, 0.028, b.chest]], 6)
		_t(g, [[Vector3(0, 0.9, 0), 0.12, 0.07, b.hips], [Vector3(0, 1.0, 0), 0.14, 0.08, b.hips]], 7)
		for i in 5:
			_t(g, [[Vector3(0, 1.18 + i * 0.065, 0), 0.105 + sin(i * 0.7) * 0.045, 0.09, b.chest], [Vector3(0, 1.205 + i * 0.065, 0), 0.105 + sin(i * 0.7) * 0.045, 0.09, b.chest]], 9, false)
		if c[3] != "":
			g.set_mat(c[0], c[1].darkened(0.2), 0, 0.8)
	if not bony or c[3] != "":
		_t(g, [[Vector3(0, 0.9, 0), bw * 0.96, 0.115 * k, b.hips], [Vector3(0, 1.0, 0), bw, 0.115 * k, b.hips], [Vector3(0, 1.1, 0), bw * (0.86 if fem else 0.93), 0.1 * k, b.hips, b.spine, 0.7], [Vector3(0, 1.24, -0.005), cw * 0.96, 0.118 * k, b.spine, b.chest, 0.6], [Vector3(0, 1.37, -0.01), cw * 1.03, (0.14 if fem else 0.128) * k, b.chest], [Vector3(0, 1.47, 0), cw * 0.86, 0.09 * k, b.chest], [Vector3(0, 1.52, 0.005), 0.062, 0.062, b.chest]], 10)
	if c[3] != "":
		g.set_mat(33, Color(0.3, 0.2, 0.14), 0, 0.5)
		_t(g, [[Vector3(0, 0.98, 0), bw * 1.07, 0.124 * k, b.hips], [Vector3(0, 1.03, 0), bw * 1.05, 0.122 * k, b.hips]], 10, false)
		g.set_mat(31, Color.WHITE, 0, 0.3)
		g.bone = b.hips
		g.box(Vector3(0, 1.005, -0.125 * k), Vector3(0.06, 0.055, 0.015), Basis.IDENTITY, true)
		var rb: bool = c[3] == "Cloth" and look.get("robe", false)
		g.set_mat(c[0], c[1] * 0.92, 0, 0.8)
		_t(g, [[Vector3(0, 0.12 if rb else 0.72, 0.01), 0.26 if rb else bw * 1.28, 0.24 if rb else 0.16 * k, b.hips], [Vector3(0, 0.98, 0), bw * 1.04, 0.122 * k, b.hips]], 10, false)
		g.set_mat(c[0], c[1] * 0.5, 0, 0.8)
		_t(g, [[Vector3(0, 0.975, 0), bw * 1.02, 0.12 * k, b.hips], [Vector3(0, 0.951, 0), bw, 0.12 * k, b.hips]], 10, true)
		if c[2]:
			g.set_mat(c[0], c[1] * 1.1, 0, 0.6)
			g.bone = b.chest
			g.ball(Vector3(0, 1.35, -0.045 * k), Vector3(cw * 0.92, 0.14, 0.105 * k), 10, 5)
	if eq.get("cape"):
		g.set_mat(45, eq.cape, 0, 0.9)
		g.bone = b.chest
		var tp := Vector3(-0.17 * sx, 1.48, 0.1 * k)
		for i in 2:
			var fl := i == 1
			for j in 3:
				var y0 := 1.48 - j * 0.42
				var y1 := y0 - 0.42
				var w0 := 0.17 * sx + j * 0.035
				var w1 := w0 + 0.035
				var z0 := 0.1 * k + j * 0.05
				var bn0: int = [b.chest, b.t1, b.t2][j]
				var bn1: int = [b.t1, b.t2, b.t2][j]
				var o := g.v.size()
				var nn := Vector3(0, 0.1, 1 if not fl else -1)
				g._vert(Vector3(-w1, y1, z0 + 0.05), nn, Vector2(0, j + 1), bn1)
				g._vert(Vector3(-w0, y0, z0), nn, Vector2(0, j), bn0)
				g._vert(Vector3(w0, y0, z0), nn, Vector2(1, j), bn0)
				g._vert(Vector3(w1, y1, z0 + 0.05), nn, Vector2(1, j + 1), bn1)
				for q: Array in ([[0, 1, 2], [0, 2, 3]] if fl else [[0, 2, 1], [0, 3, 2]]):
					g._tri(o + q[0], o + q[1], o + q[2])
	# head
	g.bone = b.head
	var hs: float = look.get("head", 1.0)
	var H := func(x: float, y: float, z: float) -> Vector3:
		return Vector3(x * hs, 1.53 + (y - 1.53) * hs, z * hs)
	g.set_mat(L, sc, gl, 0.6)
	_t(g, [[Vector3(0, 1.49, 0.01), 0.056 * k, 0.058 * k, b.chest], [H.call(0, 1.58, 0), 0.052, 0.056, b.head]], 8, false)
	var jw: float = look.get("jaw", 1.0)
	_t(g, [[H.call(0, 1.548, -0.045), 0.03 * hs * jw, 0.03 * hs, b.head], [H.call(0, 1.575, -0.03), 0.055 * hs * jw, 0.072 * hs, b.head], [H.call(0, 1.63, -0.012), 0.073 * hs, 0.092 * hs, b.head], [H.call(0, 1.69, -0.002), 0.079 * hs, 0.1 * hs, b.head], [H.call(0, 1.745, 0.006), 0.07 * hs, 0.09 * hs, b.head], [H.call(0, 1.785, 0.01), 0.035 * hs, 0.05 * hs, b.head]], 10)
	if look.get("snout", 0.0) > 0.0:
		var sn: float = look.snout
		_t(g, [[H.call(0, 1.62, -0.06), 0.052 * hs, 0.05 * hs, b.head], [H.call(0, 1.61, -0.1 - sn * 0.6), 0.036 * hs, 0.032 * hs, b.head], [H.call(0, 1.605, -0.1 - sn), 0.024 * hs, 0.02 * hs, b.head]], 7)
		g.set_mat(51, Color(0.05, 0.04, 0.04))
		g.ball(H.call(0, 1.615, -0.105 - sn), Vector3.ONE * 0.014 * hs, 5, 3)
	elif not bony:
		var nz: float = look.get("nose", 1.0)
		g.tri(H.call(-0.014 * nz, 1.622, -0.098), H.call(0, 1.625, -0.098 - 0.034 * nz), H.call(0, 1.672, -0.1))
		g.tri(H.call(0, 1.672, -0.1), H.call(0, 1.625, -0.098 - 0.034 * nz), H.call(0.014 * nz, 1.622, -0.098))
		g.tri(H.call(-0.014 * nz, 1.622, -0.09), H.call(0.014 * nz, 1.622, -0.09), H.call(0, 1.625, -0.098 - 0.034 * nz))
		g.set_mat(L, sc * Color(0.78, 0.5, 0.5), gl, 0.6)
		g.box(H.call(0, 1.597, -0.0965), Vector3(0.042, 0.007, 0.012) * hs, Basis.IDENTITY, true)
		g.bone = b.jaw
		g.box(H.call(0, 1.5885, -0.0962), Vector3(0.038, 0.003, 0.0122) * hs, Basis.IDENTITY, true)
		g.set_mat(51, Color(0.1, 0.02, 0.02))
		g.box(H.call(0, 1.592, -0.0961), Vector3(0.034, 0.007, 0.0118) * hs, Basis.IDENTITY, true)
		g.bone = b.head
	var ec: Color = look.get("eyes", Color(0.3, 0.45, 0.6))
	var eg: float = look.get("eyeglow", 0.0)
	for s: float in [-1.0, 1.0]:
		if bony or eg > 0.0:
			g.set_mat(51, Color(0.03, 0.03, 0.03))
			g.ball(H.call(s * 0.03, 1.665, -0.088), Vector3(0.019, 0.017, 0.013) * hs, 6, 4)
			g.set_mat(51, ec, maxf(eg, 1.5) if eg > 0 or bony else 0.0)
			g.ball(H.call(s * 0.03, 1.665, -0.097), Vector3.ONE * 0.009 * hs, 5, 3)
		else:
			g.set_mat(51, Color(0.9, 0.88, 0.85))
			g.box(H.call(s * 0.031, 1.665, -0.0935), Vector3(0.027, 0.013, 0.01) * hs, Basis.IDENTITY, true)
			g.set_mat(51, ec)
			g.box(H.call(s * 0.03, 1.665, -0.0955), Vector3(0.011, 0.013, 0.009) * hs, Basis.IDENTITY, true)
			g.set_mat(37, look.get("hair", Color(0.3, 0.2, 0.12)) * 0.8, 0, 0.3)
			g.box(H.call(s * 0.032, 1.684, -0.0955), Vector3(0.036, 0.008, 0.013) * hs, Basis(Vector3.BACK, s * -0.12), true)
		var el: float = look.get("ears", 0.0)
		g.set_mat(L, sc, gl, 0.6)
		if el >= 0:
			_t(g, [[H.call(s * 0.074, 1.65, 0.0), 0.012 * hs, 0.02 * hs, b.head], [H.call(s * 0.085, 1.68, 0.012), 0.008 * hs, 0.022 * hs, b.head], [H.call(s * (0.086 + el * 0.5), 1.695 + el, 0.03 + el * 0.3), 0.002, 0.004, b.head]], 5)
		if look.get("tusks", 0.0) > 0:
			g.set_mat(34, Color.WHITE, 0, 0.3)
			_t(g, [[H.call(s * 0.026, 1.585, -0.09), 0.008 * hs, 0.008 * hs, b.head], [H.call(s * 0.03, 1.585 + look.tusks, -0.105), 0.001, 0.001, b.head]], 4)
		if look.get("horns", 0.0) > 0:
			var hn: float = look.horns
			g.set_mat(34, look.get("hornc", Color(0.4, 0.36, 0.33)), 0, 0.3)
			_t(g, [[H.call(s * 0.045, 1.74, -0.03), 0.02 * hs, 0.02 * hs, b.head], [H.call(s * (0.07 + hn * 0.4), 1.76 + hn * 0.5, 0.02), 0.014 * hs, 0.014 * hs, b.head], [H.call(s * (0.05 + hn * 0.4), 1.76 + hn, 0.05 + hn * 0.4), 0.002, 0.002, b.head]], 5)
	if look.get("tattoo", 0) > 0:
		g.set_mat(51, [Color(0.1, 0.2, 0.35), Color(0.45, 0.08, 0.08), Color(0.08, 0.08, 0.08)][look.tattoo % 3])
		for s: float in [-1.0, 1.0]:
			g.box(H.call(s * 0.052, 1.63, -0.079), Vector3(0.008, 0.05, 0.012) * hs, Basis(Vector3.UP, s * -0.6) * Basis(Vector3.BACK, s * 0.3))
			g.box(H.call(s * 0.06, 1.625, -0.07), Vector3(0.007, 0.036, 0.012) * hs, Basis(Vector3.UP, s * -0.7) * Basis(Vector3.BACK, s * 0.3))
	if look.get("scar", 0) > 0:
		g.set_mat(51, sc * Color(0.95, 0.6, 0.58))
		g.box(H.call(0.034, 1.655, -0.0975), Vector3(0.005, 0.085, 0.006) * hs, Basis(Vector3.BACK, 0.25))
	var hc: Color = look.get("hair", Color(0.3, 0.2, 0.12))
	var st: int = look.get("style", 1)
	var full: bool = hd[3] != "" and hd[2] == 1
	if st > 0 and hd[3] == "":
		g.set_mat(37, hc, 0, 0.4)
		_t(g, [[H.call(0, 1.66, 0.03), 0.08 * hs, 0.088 * hs, b.head], [H.call(0, 1.71, 0.016), 0.088 * hs, 0.106 * hs, b.head], [H.call(0, 1.76, 0.012), 0.078 * hs, 0.096 * hs, b.head], [H.call(0, 1.803, 0.012), 0.036 * hs, 0.05 * hs, b.head]], 10)
		g.box(H.call(0, 1.745, -0.075), Vector3(0.125, 0.03, 0.04) * hs, Basis(Vector3.RIGHT, 0.4), true)
		if st in [2, 4]:
			_t(g, [[H.call(0, 1.4, 0.085), 0.075, 0.03, b.head, b.chest, 0.6], [H.call(0, 1.55, 0.06), 0.09 * hs, 0.045 * hs, b.head], [H.call(0, 1.7, 0.04), 0.088 * hs, 0.07 * hs, b.head]], 8)
		if st == 3:
			for i in 6:
				_t(g, [[H.call(0, 1.79 - i * 0.012, -0.06 + i * 0.03), 0.014, 0.022, b.head], [H.call(0, 1.88 - i * 0.02, -0.05 + i * 0.036), 0.003, 0.006, b.head]], 4)
		if st == 4:
			for s: float in [-1.0, 1.0]:
				_t(g, [[H.call(s * 0.075, 1.7, 0), 0.02, 0.03, b.head], [H.call(s * 0.09, 1.55, -0.01), 0.022, 0.024, b.head], [H.call(s * 0.09, 1.38, -0.05), 0.01, 0.01, b.chest]], 5)
		if st == 5:
			g.ball(H.call(0, 1.79, 0.075), Vector3.ONE * 0.045 * hs, 7, 5)
	var bd: int = look.get("beard", 0)
	if bd > 0 and not (full and bd < 2):
		g.set_mat(37, hc * 0.95, 0, 0.3)
		var bl: float = [0.0, 0.035, 0.09, 0.2][bd]
		_t(g, [[H.call(0, 1.548 - bl, -0.075), 0.012 + bl * 0.08, 0.012, b.head], [H.call(0, 1.565 - bl * 0.3, -0.062), 0.045 * hs, 0.034 * hs, b.head], [H.call(0, 1.6, -0.045), 0.068 * hs, 0.06 * hs, b.head]], 8)
		g.box(H.call(0, 1.605, -0.1), Vector3(0.05, 0.011, 0.014) * hs, Basis.IDENTITY, true)
	if hd[3] != "":
		g.set_mat(hd[0], hd[1], 0, 0.5)
		if hd[2]:
			_t(g, [[H.call(0, 1.6, 0.01), 0.093 * hs, 0.108 * hs, b.head], [H.call(0, 1.7, 0.008), 0.095 * hs, 0.113 * hs, b.head], [H.call(0, 1.77, 0.01), 0.075 * hs, 0.092 * hs, b.head], [H.call(0, 1.83, 0.012), 0.02 * hs, 0.025 * hs, b.head]], 10, false)
			g.set_mat(51, Color(0.02, 0.02, 0.02))
			g.box(H.call(0, 1.665, -0.103), Vector3(0.1, 0.02, 0.01) * hs, Basis.IDENTITY, true)
			g.box(H.call(0, 1.61, -0.101), Vector3(0.012, 0.09, 0.012) * hs, Basis.IDENTITY, true)
			g.set_mat(31, Color(0.9, 0.85, 0.7), 0, 0.3)
			_t(g, [[H.call(0, 1.7, 0.008), 0.098 * hs, 0.116 * hs, b.head], [H.call(0, 1.715, 0.008), 0.097 * hs, 0.115 * hs, b.head]], 10, false)
		else:
			_t(g, [[H.call(0, 1.5, 0.03), 0.11, 0.1, b.chest, b.head, 0.5], [H.call(0, 1.6, 0.03), 0.093 * hs, 0.09 * hs, b.head], [H.call(0, 1.7, 0.02), 0.096 * hs, 0.108 * hs, b.head], [H.call(0, 1.77, 0.02), 0.075 * hs, 0.092 * hs, b.head], [H.call(0, 1.82, 0.05), 0.015 * hs, 0.02 * hs, b.head]], 10, false)
		if hd[2] and hd[3] in ["Dwarven", "Obsidian", "Dragonbone", "Dragonscale"]:
			g.set_mat(34, Color(0.8, 0.75, 0.65), 0, 0.3)
			for s: float in [-1.0, 1.0]:
				_t(g, [[H.call(s * 0.08, 1.75, 0), 0.022, 0.022, b.head], [H.call(s * 0.15, 1.82, -0.01), 0.015, 0.015, b.head], [H.call(s * 0.16, 1.93, -0.04), 0.002, 0.002, b.head]], 5)
	if look.get("crown", false):
		g.set_mat(31, Color.WHITE, 0.2, 0.3)
		_t(g, [[H.call(0, 1.75, 0.008), 0.094 * hs, 0.112 * hs, b.head], [H.call(0, 1.79, 0.008), 0.098 * hs, 0.116 * hs, b.head]], 10, false)
		for i in 8:
			var a := i * TAU / 8
			_t(g, [[H.call(cos(a) * 0.096, 1.78, sin(a) * 0.114), 0.014, 0.014, b.head], [H.call(cos(a) * 0.104, 1.86, sin(a) * 0.122), 0.001, 0.001, b.head]], 4)
	if look.get("tail", false):
		g.set_mat(L, sc, gl, 0.6)
		_t(g, [[Vector3(0, 0.96, 0.08), 0.055, 0.05, b.hips, b.t1, 0.5], [Vector3(0, 0.8, 0.3), 0.045, 0.04, b.t1], [Vector3(0, 0.62, 0.55), 0.03, 0.03, b.t2], [Vector3(0, 0.55, 0.85), 0.006, 0.006, b.t2]], 6)
	if look.get("rocks", 0) > 0:
		for i in 14:
			var a := i * 2.4
			g.bone = [b.chest, b.lua, b.rua, b.head, b.lfa, b.rfa, b.spine][i % 7]
			g.set_mat(look.rocks, Color(1, 1, 1), gl, 0.8)
			g.box(rest[g.bone] + Vector3(cos(a) * 0.08, -0.04, sin(a) * 0.08), Vector3(0.18, 0.16, 0.17) * k, Basis(Vector3(cos(a), 1, 0).normalized(), i))
# --- four-legged bodies ---
func _beast_bones() -> void:
	var L: float = look.get("len", 1.3)
	var h: float = look.get("h", 0.75)
	var n: float = look.get("neck", 0.3)
	var nu: float = look.get("nu", 1.0)
	var nf: float = look.get("nf", 1.0)
	var w: float = look.get("w", 0.2)
	var hl: float = L * 0.5
	bone("body", "", Vector3(0, h, hl * 0.7))
	bone("chest", "body", Vector3(0, h, -hl * 0.3))
	bone("n1", "chest", Vector3(0, h + 0.08, -hl * 0.8))
	bone("n2", "n1", Vector3(0, h + n * 0.5 * nu, -hl * 0.9 - n * 0.35 * nf))
	bone("head", "n2", Vector3(0, h + n * 0.95 * nu, -hl - n * 0.7 * nf))
	bone("jaw", "head", Vector3(0, h + n * 0.95 * nu - n * 0.03, -hl - n * 0.7 * nf - n * 0.05))
	for q: Array in [["fl", -1.0, -hl * 0.62, "chest"], ["fr", 1.0, -hl * 0.62, "chest"], ["bl", -1.0, hl * 0.72, "body"], ["br", 1.0, hl * 0.72, "body"]]:
		bone(q[0] + "1", q[3], Vector3(q[1] * w, h - 0.05, q[2]))
		bone(q[0] + "2", q[0] + "1", Vector3(q[1] * w, h * 0.48, q[2] + (0.04 if q[0][0] == "b" else 0.0) * h))
		bone(q[0] + "3", q[0] + "2", Vector3(q[1] * w, h * 0.09, q[2]))
	var tl: float = look.get("tlen", 0.5)
	bone("t1", "body", Vector3(0, h + 0.05, hl * 0.95))
	bone("t2", "t1", Vector3(0, h * 0.95, hl * 0.95 + tl * 0.33))
	bone("t3", "t2", Vector3(0, h * 0.85, hl * 0.95 + tl * 0.66))
	if look.get("wings", 0.0) > 0:
		var ws: float = look.wings
		for s: float in [-1.0, 1.0]:
			var p := "wl" if s < 0 else "wr"
			bone(p + "1", "chest", Vector3(s * w * 0.8, h + 0.2, -hl * 0.45))
			bone(p + "2", p + "1", Vector3(s * (w + ws * 0.38), h + 0.35, -hl * 0.55))
			bone(p + "3", p + "2", Vector3(s * (w + ws * 0.72), h + 0.3, -hl * 0.35))
func _beast(g: Geo) -> void:
	var L: float = look.get("len", 1.3)
	var h: float = look.get("h", 0.75)
	var n: float = look.get("neck", 0.3)
	var nt: float = look.get("nt", 1.0)
	var w: float = look.get("w", 0.2)
	var hl := L * 0.5
	var fat: float = look.get("fat", 0.2)
	var la: int = look.get("layer", 37)
	var c: Color = look.get("skin", Color(0.4, 0.38, 0.36))
	var hs: float = look.get("head", 0.13)
	var lt: float = look.get("leg", 0.06)
	var b := B
	var ts := maxf(0.5, L * 0.35)
	var gl: float = look.get("glow", 0.0)
	var sn: float = look.get("snout", 0.2)
	var nod: float = look.get("nod", 0.0)
	g.set_mat(la, c, gl, ts)
	_t(g, [[Vector3(0, h + 0.02, hl), fat * 0.5, fat * 0.55, b.body], [Vector3(0, h, hl * 0.72), fat * 0.9, fat * 1.0, b.body], [Vector3(0, h - 0.01, hl * 0.2), fat * 0.88, fat * 0.92, b.body, b.chest, 0.5], [Vector3(0, h - 0.02, -hl * 0.35), fat * 1.05, fat * 1.2, b.chest], [Vector3(0, h + 0.03, -hl * 0.75), fat * 0.8, fat * 0.95, b.chest, b.n1, 0.5], [rest[b.n1] + Vector3(0, 0.02, -0.03), fat * 0.62 * nt, fat * 0.7 * nt, b.n1], [rest[b.n2], fat * 0.45 * nt, fat * 0.5 * nt, b.n1, b.n2, 0.6], [rest[b.head] + Vector3(0, 0, 0.02), hs * 0.75 * nt, hs * 0.75 * nt, b.n2, b.head, 0.6]], 9)
	var hp := rest[b.head]
	_t(g, [[hp + Vector3(0, 0.02, 0.05) * 1.0, hs * 0.7, hs * 0.7, b.head], [hp + Vector3(0, hs * 0.2, -hs * 0.7), hs * 0.95, hs * 0.85, b.head], [hp + Vector3(0, hs * 0.05 - nod * hs * 0.9, -hs * 1.6), hs * 0.6, hs * 0.5, b.head], [hp + Vector3(0, -hs * 0.05 - nod * (hs * 0.8 + sn), -hs * 1.5 - sn), hs * 0.4, hs * 0.3, b.head]], 8)
	g.set_mat(la, c * 0.8, gl, ts)
	_t(g, [[hp + Vector3(0, -hs * 0.5, -hs * 0.5), hs * 0.5, hs * 0.25, b.jaw], [hp + Vector3(0, -hs * 0.45 - nod * (hs * 0.75 + sn * 0.85), -hs * 1.4 - sn * 0.85), hs * 0.32, hs * 0.14, b.jaw]], 6)
	g.set_mat(34, Color.WHITE, 0, 0.3)
	if look.get("teeth", true):
		for i in 4:
			for s: float in [-1.0, 1.0]:
				_t(g, [[hp + Vector3(s * hs * 0.36, -hs * 0.2, -hs * 1.3 - sn * i * 0.28), hs * 0.07, hs * 0.07, b.head], [hp + Vector3(s * hs * 0.34, -hs * 0.48, -hs * 1.35 - sn * i * 0.28), 0.001, 0.001, b.head]], 3, false)
	for s: float in [-1.0, 1.0]:
		g.set_mat(51, look.get("eyes", Color(0.9, 0.7, 0.2)), look.get("eyeglow", 0.4))
		g.bone = b.head
		g.ball(hp + Vector3(s * hs * 0.72, hs * 0.42, -hs * 1.05), Vector3.ONE * hs * 0.16, 5, 3)
		g.set_mat(la, c * 0.9, gl, ts)
		var er: float = look.get("ears", 0.1)
		if er > 0:
			_t(g, [[hp + Vector3(s * hs * 0.5, hs * 0.8, -hs * 0.3), hs * 0.25, hs * 0.14, b.head], [hp + Vector3(s * hs * 0.65, hs * 0.9 + er, -hs * 0.2), 0.004, 0.004, b.head]], 4)
		var hn: float = look.get("horns", 0.0)
		if hn > 0:
			g.set_mat(34, look.get("hornc", Color(0.5, 0.45, 0.4)), 0, 0.5)
			_t(g, [[hp + Vector3(s * hs * 0.5, hs * 0.8, 0), hs * 0.22, hs * 0.22, b.head], [hp + Vector3(s * (hs * 0.8 + hn * 0.3), hs + hn * 0.35, hn * 0.5), hs * 0.14, hs * 0.14, b.head], [hp + Vector3(s * (hs * 0.6 + hn * 0.3), hs + hn * 0.55, hn * 1.1), 0.003, 0.003, b.head]], 5)
	for q: String in ["fl", "fr", "bl", "br"]:
		var a: int = b[q + "1"]
		var d: int = b[q + "2"]
		var e: int = b[q + "3"]
		var bk := 1.35 if q[0] == "b" else 1.15
		g.set_mat(la, c, gl, ts)
		_t(g, [[rest[a] + Vector3(0, h * 0.12, 0), lt * 1.2 * bk, lt * 1.8 * bk, b.chest if q[0] == "f" else b.body, a, 0.6], [rest[a] - Vector3(0, h * 0.12, 0), lt * 1.25 * bk, lt * 1.6 * bk, a], [rest[d], lt * 0.8, lt * 0.95, a, d, 0.5], [rest[e] + Vector3(0, h * 0.08, 0), lt * 0.6, lt * 0.65, d, e, 0.3]], 7)
		g.set_mat(la if not look.get("hoof", false) else 34, c * 0.75 if not look.get("hoof", false) else Color(0.25, 0.22, 0.2), gl, ts)
		_t(g, [[rest[e] + Vector3(0, h * 0.08, 0.01), lt * 0.7, lt * 0.7, e], [Vector3(rest[e].x, 0.0, rest[e].z - lt * 0.5), lt * 0.95, lt * 1.4, e]], 7)
		if look.get("claws", false):
			g.set_mat(34, Color(0.35, 0.3, 0.28), 0, 0.4)
			for i in 3:
				_t(g, [[Vector3(rest[e].x + (i - 1) * lt * 0.7, lt * 0.4, rest[e].z - lt * 1.6), lt * 0.25, lt * 0.25, e], [Vector3(rest[e].x + (i - 1) * lt * 0.8, 0, rest[e].z - lt * 2.8), 0.003, 0.003, e]], 4)
	var tl: float = look.get("tlen", 0.5)
	var tw: float = look.get("tw", 0.05)
	g.set_mat(la if not look.get("hoof", false) else 37, c if not look.get("hoof", false) else c * 0.4, gl, ts)
	_t(g, [[rest[b.t1] - Vector3(0, 0, 0.1), tw * 1.3, tw * 1.3, b.body, b.t1, 0.5], [rest[b.t2], tw * 0.95, tw * 0.95, b.t1, b.t2, 0.5], [rest[b.t3], tw * 0.65, tw * 0.65, b.t2, b.t3, 0.5], [rest[b.t3] + Vector3(0, -0.05, tl * 0.4), tw * 0.12, tw * 0.12, b.t3]], 7)
	if look.get("mane", 0.0) > 0:
		g.set_mat(37, c * (0.4 if nod > 0 else 0.55), 0, 0.5)
		var mn := 13 if nod > 0 else 7
		for i in mn:
			var u := i / float(mn - 1)
			var p := rest[b.n1].lerp(hp, u) + Vector3(0, fat * 0.55 * (1 - u * 0.35), 0.04)
			_t(g, [[p, 0.03, 0.08, b.n1 if u < 0.4 else b.n2], [p + Vector3(0, look.mane, 0.05), 0.006, 0.03, b.n1 if u < 0.4 else b.n2]], 4)
	if look.get("spines", 0.0) > 0:
		g.set_mat(34, look.get("hornc", Color(0.4, 0.36, 0.33)), 0, 0.5)
		for i in 13:
			var u := i / 12.0
			var bn: int = b.n2 if u < 0.15 else b.n1 if u < 0.3 else b.chest if u < 0.5 else b.body if u < 0.7 else b.t1 if u < 0.85 else b.t2
			var p: Vector3
			if u < 0.3:
				p = hp.lerp(rest[b.n1], u / 0.3) + Vector3(0, fat * 0.45, 0)
			elif u < 0.7:
				p = Vector3(0, h + fat, lerpf(-hl * 0.7, hl * 0.85, (u - 0.3) / 0.4))
			else:
				p = rest[b.t1].lerp(rest[b.t3], (u - 0.7) / 0.3) + Vector3(0, tw, 0)
			_t(g, [[p - Vector3(0, 0.05, 0), 0.03 * L * 0.4, 0.09 * L * 0.4, bn], [p + Vector3(0, look.spines, look.spines * 0.6), 0.003, 0.003, bn]], 4)
	if look.get("wings", 0.0) > 0:
		var ws: float = look.wings
		var mc: Color = look.get("memb", c * 0.7)
		for s: float in [-1.0, 1.0]:
			var p := "wl" if s < 0 else "wr"
			var i1: int = b[p + "1"]
			var i2: int = b[p + "2"]
			var i3: int = b[p + "3"]
			var A := rest[i1]
			var Bp := rest[i2]
			var Cp := rest[i3]
			var tip := Vector3(s * (w + ws), h + 0.1, -hl * 0.05)
			g.set_mat(la, c, 0, ts)
			_t(g, [[A, 0.05 * L * 0.5, 0.05 * L * 0.5, i1], [Bp, 0.032 * L * 0.5, 0.032 * L * 0.5, i1, i2, 0.5], [Cp, 0.022 * L * 0.5, 0.022 * L * 0.5, i2, i3, 0.5], [tip, 0.004, 0.004, i3]], 5)
			g.set_mat(33, mc, look.get("mglow", 0.0), ts)
			var root := Vector3(s * w * 0.7, h, hl * 0.55)
			var f1 := Bp + Vector3(s * 0.05 * ws, -0.1, ws * 0.62)
			var f2 := Cp + Vector3(s * 0.04 * ws, -0.12, ws * 0.55)
			var P := [[A, i1], [Bp, i2], [Cp, i3], [tip, i3], [f2, i3], [f1, i2], [root, b.body]]
			for q: Array in [[0, 1, 6], [1, 5, 6], [1, 2, 5], [2, 4, 5], [2, 3, 4]]:
				for fl in 2:
					var nn := Vector3(0, 1 if fl == 0 else -1, 0)
					var o := g.v.size()
					for j: int in q:
						g._vert(P[j][0], nn, Vector2(P[j][0].x, P[j][0].z) / ts, P[j][1])
					if (s > 0) == (fl == 0):
						g._tri(o, o + 1, o + 2)
					else:
						g._tri(o, o + 2, o + 1)
			for q: Array in [[Bp, f1, i2], [Cp, f2, i3]]:
				g.set_mat(la, c * 0.9, 0, ts)
				_t(g, [[q[0], 0.02 * L * 0.5, 0.02 * L * 0.5, q[2]], [q[1], 0.003, 0.003, q[2]]], 4)
	if look.get("saddle", false):
		g.set_mat(33, Color(0.45, 0.25, 0.15), 0, 0.5)
		_t(g, [[Vector3(0, h, 0.25), fat * 1.05, fat * 1.12, b.body], [Vector3(0, h, -0.15), fat * 1.08, fat * 1.15, b.chest, b.body, 0.5]], 9, false)
		g.bone = b.body
		g.box(Vector3(0, h + fat * 1.12, 0.26), Vector3(0.3, 0.12, 0.06))
		g.box(Vector3(0, h + fat * 1.12, -0.12), Vector3(0.2, 0.12, 0.06))
func _spider(g: Geo) -> void:
	var c: Color = look.get("skin", Color(0.2, 0.17, 0.16))
	var b := B
	g.set_mat(37, c, 0, 0.5)
	g.bone = b.body
	g.ball(Vector3(0, 0.75, 0), Vector3(0.3, 0.2, 0.36), 8, 5)
	g.bone = b.abd
	g.ball(Vector3(0, 0.92, 0.78), Vector3(0.46, 0.4, 0.56), 9, 6)
	g.set_mat(51, look.get("mark", Color(0.7, 0.1, 0.1)), 0.3)
	g.ball(Vector3(0, 1.29, 0.8), Vector3(0.12, 0.05, 0.24), 6, 3)
	g.set_mat(37, c * 0.9, 0, 0.5)
	g.bone = b.head
	g.ball(Vector3(0, 0.74, -0.42), Vector3(0.19, 0.16, 0.18), 7, 5)
	g.set_mat(51, look.get("eyes", Color(0.9, 0.2, 0.15)), 1.6)
	for i in 6:
		g.ball(Vector3(-0.1 + (i % 3) * 0.1, 0.79 + (i / 3) * 0.06, -0.57 + (i / 3) * 0.05), Vector3.ONE * 0.024, 5, 3)
	g.set_mat(34, Color(0.25, 0.2, 0.18), 0, 0.3)
	for s: float in [-1.0, 1.0]:
		_t(g, [[Vector3(s * 0.07, 0.68, -0.56), 0.035, 0.035, b.head], [Vector3(s * 0.06, 0.5, -0.66), 0.003, 0.003, b.head]], 5)
	for i in 8:
		var s := -1.0 if i < 4 else 1.0
		var a: int = b["a%d" % i]
		var d: int = b["b%d" % i]
		var k := rest[d]
		g.set_mat(37, c * (1.1 if i % 2 else 0.9), 0, 0.4)
		_t(g, [[rest[a], 0.05, 0.05, a], [k, 0.04, 0.04, a, d, 0.5], [Vector3(k.x + s * 0.55, 0.0, k.z * 1.25), 0.008, 0.008, d]], 5)
func _snake(g: Geo) -> void:
	var c: Color = look.get("skin", Color(0.35, 0.45, 0.25))
	g.set_mat(35, c, look.get("glow", 0.0), 0.5)
	var r: Array = []
	for i in 10:
		r.append([rest[i], [0.1, 0.13, 0.17, 0.2, 0.2, 0.19, 0.16, 0.12, 0.08, 0.03][i], [0.1, 0.13, 0.17, 0.2, 0.2, 0.19, 0.16, 0.12, 0.08, 0.03][i], i])
	_t(g, r, 8)
	_t(g, [[rest[0] + Vector3(0, 0.02, 0.08), 0.12, 0.1, 0], [rest[0] + Vector3(0, 0.04, -0.1), 0.17, 0.11, 0], [rest[0] + Vector3(0, 0, -0.34), 0.08, 0.06, 0]], 8)
	g.set_mat(51, Color(1, 0.8, 0.2), 1.2)
	g.bone = 0
	for s: float in [-1.0, 1.0]:
		g.ball(rest[0] + Vector3(s * 0.12, 0.09, -0.18), Vector3.ONE * 0.025, 5, 3)
	g.set_mat(34, Color.WHITE, 0, 0.3)
	for s: float in [-1.0, 1.0]:
		_t(g, [[rest[0] + Vector3(s * 0.05, -0.03, -0.3), 0.014, 0.014, 0], [rest[0] + Vector3(s * 0.05, -0.16, -0.31), 0.001, 0.001, 0]], 4)
# ---------------- animation ----------------
func play(a: String, ln: float) -> void:
	act = a
	act_t = 0.0
	act_len = maxf(ln, 0.05)
func st(n: String, v: Vector3) -> void:
	tg[B[n]] = v
func ad(n: String, v: Vector3) -> void:
	tg[B[n]] += v
static func key(u: float, k: Array) -> Vector3:  # k: [time, value] pairs with smooth easing
	for i in range(1, k.size()):
		if u <= k[i][0]:
			return (k[i - 1][1] as Vector3).lerp(k[i][1], smoothstep(k[i - 1][0], k[i][0], u))
	return k[-1][1]
var reach: Array = []  # where in the world the left and the right wrist should be
func _reach(a: String, b: String, c: String, goal: Vector3, side: float) -> void:  # bend shoulder and elbow so that the wrist gets there
	var k := smoothstep(0.35, 1.0, kneel)
	var g := sk.global_transform.affine_inverse() * goal
	var ta := sk.get_bone_global_pose(B[a])
	var pb := sk.get_bone_global_pose(B[b]).origin
	var pc := sk.get_bone_global_pose(B[c]).origin
	g = pc.lerp(g, k)
	var l1 := ta.origin.distance_to(pb)
	var l2 := pb.distance_to(pc)
	var v := g - ta.origin
	var d := clampf(v.length(), 0.08, (l1 + l2) * 0.995)
	v = v.normalized()
	var x := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
	var pole := Vector3(side * 0.7, -1.0, 0.2)
	pole = (pole - v * pole.dot(v)).normalized()
	var el := ta.origin + v * x + pole * sqrt(maxf(0.0, l1 * l1 - x * x))
	var q := Quaternion((pb - ta.origin).normalized(), (el - ta.origin).normalized())
	sk.set_bone_global_pose(B[a], Transform3D(Basis(q) * ta.basis, ta.origin))
	var tb := sk.get_bone_global_pose(B[b])
	var pc2 := sk.get_bone_global_pose(B[c]).origin
	q = Quaternion((pc2 - tb.origin).normalized(), (ta.origin + v * d - tb.origin).normalized())
	sk.set_bone_global_pose(B[b], Transform3D(Basis(q) * tb.basis, tb.origin))
func tick(dt: float) -> void:
	t += dt
	act_t += dt
	if act != "" and act_t >= act_len and not dead:
		act = ""
	hurt = maxf(0, hurt - dt * 3.5)
	tg.fill(Vector3.ZERO)
	var rate := 13.0
	bob = 0.0
	match plan:
		"man":
			phase += dt * (3.2 + speed * 1.45) / maxf(S, 0.4) * (1.0 if speed > 0.2 else 0.0)
			_a_man()
			rate = 26.0 if act != "" else 12.0
		"beast":
			phase += dt * (2.0 + speed * 1.1 / maxf(look.get("h", 0.75), 0.4) * 1.0) / sqrt(maxf(S, 0.4))
			_a_beast()
		"spider":
			phase += dt * speed * 3.4 / S
			_a_spider()
			rate = 25
		"snake":
			phase += dt * (1.2 + speed)
			for i in 10:
				tg[i] = Vector3(0, sin(phase * 2.0 - i * 0.7) * (8 if i > 3 else 3) , 0)
				if act == "bite" or act == "slash":
					var u := act_t / act_len
					tg[3].x = -45 * sin(clampf(u * 1.6, 0, 1) * PI)
					tg[0].x = 40 * sin(clampf(u * 1.6, 0, 1) * PI)
	if plan == "snake" and dead:
		for i in 5:
			tg[i].x = -30 if i == 3 else 0.0
	var a := 1.0 - exp(-dt * rate)
	for i in cur.size():
		cur[i] = cur[i].slerp(Quaternion.from_euler(tg[i] * (PI / 180.0)), a)
		sk.set_bone_pose_rotation(i, cur[i])
	if plan == "man":
		if kneel > 0.0 and not reach.is_empty():
			_reach("lua", "lfa", "lh", reach[0], -1.0)
			_reach("rua", "rfa", "rh", reach[1], 1.0)
		if not bony:
			sk.set_bone_pose_rotation(B.jaw, Quaternion(Vector3.RIGHT, -0.115 * mouth))
			blink_t -= dt
			var bl := 1.0 if dead else clampf(1.0 - absf(blink_t) / 0.08, 0, 1)
			if blink_t < -0.09:
				blink_t = randf_range(1.6, 6.0)
				gaze = randf_range(-0.16, 0.16) if randf() < 0.6 else 0.0
			sk.set_bone_pose_rotation(B.lids, Quaternion(Vector3.RIGHT, -0.93 * bl))
			for e: String in ["el", "er"]: sk.set_bone_pose_rotation(B[e], Quaternion(Vector3.UP, gaze))
	elif mouth > 0.01 and B.has("jaw"):
		sk.set_bone_pose_rotation(B.jaw, Quaternion(Vector3.RIGHT, -0.4 * mouth))
	sk.position.y = lerpf(sk.position.y, bob * S, a)
	if gown: gown.tick(dt)
	if tail: tail.tick(dt)
	if cape: cape.tick(dt)
	if mane: mane.tick(dt)
func _a_man() -> void:
	var w := clampf(speed / 1.6, 0, 1)
	var run := clampf((speed - 2.6) / 3.0, 0, 1)
	var s := sin(phase)
	var c := cos(phase)
	var br := sin(t * 1.7) * 1.4
	if dead:
		var u := clampf(act_t / 0.7, 0, 1)
		bob = -0.82 * u * u
		st("hips", Vector3(85 * u, 8, 0))
		st("lua", Vector3(20, 0, -55))
		st("rua", Vector3(-10, 0, 60))
		st("lfa", Vector3(30, 0, 0))
		st("lt", Vector3(12, 0, -10))
		st("rt", Vector3(25, 0, 12))
		st("rs", Vector3(-40, 0, 0))
		st("head", Vector3(0, 30, 0))
		return
	if ride:
		st("lt", Vector3(72, 0, -32))
		st("rt", Vector3(72, 0, 32))
		st("ls", Vector3(-80, 0, 0))
		st("rs", Vector3(-80, 0, 0))
		st("spine", Vector3(-6 + s * 2, 0, 0))
		st("lua", Vector3(35, 0, -5))
		st("rua", Vector3(35, 0, 5))
		st("lfa", Vector3(45, 0, 0))
		st("rfa", Vector3(45, 0, 0))
	elif sit:
		bob = -0.45
		st("lt", Vector3(88, 0, -5))
		st("rt", Vector3(88, 0, 5))
		st("ls", Vector3(-88, 0, 0))
		st("rs", Vector3(-88, 0, 0))
		st("lua", Vector3(30, 0, 0))
		st("rua", Vector3(30 + sin(t * 0.7) * 12, 0, 0))
		st("lfa", Vector3(60, 0, 0))
		st("rfa", Vector3(60 + maxf(0, sin(t * 0.7)) * 50, 0, 0))
		st("chest", Vector3(br - 5, 0, 0))
	elif soar:
		soar_k = lerpf(soar_k, clampf(speed / 40.0, 0, 1), 0.08)
		var q := soar_k
		var fl := sin(t * lerpf(1.6, 9.0, q))
		st("hips", Vector3(-72 * q, 0, sin(t * 0.8) * 4))
		st("lt", Vector3(lerpf(18, -4, q) + fl * 3, 0, -3))
		st("rt", Vector3(lerpf(-6, -8, q) - fl * 3, 0, 3))
		st("ls", Vector3(lerpf(-40, -6, q), 0, 0))
		st("rs", Vector3(lerpf(-26, -10, q), 0, 0))
		st("lf", Vector3(-45, 0, 0))
		st("rf", Vector3(-45, 0, 0))
		st("lua", Vector3(lerpf(12, -18, q), 0, lerpf(-38, -14, q) + fl * 3))
		st("rua", Vector3(lerpf(12, 165, q), 0, lerpf(38, 6, q)))
		st("lfa", Vector3(lerpf(22, 6, q), 0, 0))
		st("rfa", Vector3(lerpf(22, 4, q), 0, 0))
		st("head", Vector3(52 * q, 0, 0))
	elif swim:
		st("hips", Vector3(-65 * w - 10, 0, 0))
		st("lt", Vector3(s * 28, 0, 0))
		st("rt", Vector3(-s * 28, 0, 0))
		st("lua", Vector3(lerpf(35, 110, w) + s * 60 * w, 0, -28 - c * 30 * w + sin(t * 2.0) * 9 * (1 - w)))
		st("rua", Vector3(lerpf(35, 110, w) + s * 60 * w, 0, 28 + c * 30 * w - sin(t * 2.0) * 9 * (1 - w)))
		st("head", Vector3(45 * w, 0, 0))
	elif air:
		st("lt", Vector3(35, 0, 0))
		st("ls", Vector3(-55, 0, 0))
		st("rt", Vector3(-8, 0, 0))
		st("rs", Vector3(-30, 0, 0))
		st("lua", Vector3(15, 0, -40))
		st("rua", Vector3(15, 0, 40))
		st("lfa", Vector3(30, 0, 0))
		st("rfa", Vector3(30, 0, 0))
	else:
		var st_l := lerpf(27, 46, run) * w
		var kn := lerpf(38, 82, run) * w
		st("lt", Vector3(s * st_l + run * 8, 0, -2))
		st("rt", Vector3(-s * st_l + run * 8, 0, 2))
		st("ls", Vector3(-maxf(0, c) * kn - 4, 0, 0))
		st("rs", Vector3(-maxf(0, -c) * kn - 4, 0, 0))
		st("lf", Vector3(-s * 12 * w, 0, 0))
		st("rf", Vector3(s * 12 * w, 0, 0))
		bob = -absf(s) * 0.035 * w * (1 + run) + (0.02 * w)
		st("lua", Vector3(-s * lerpf(20, 46, run) * w + 3, 0, -7))
		st("rua", Vector3(s * lerpf(20, 46, run) * w + 3, 0, 7))
		st("lfa", Vector3(10 + run * 75, 0, 0))
		st("rfa", Vector3(10 + run * 75, 0, 0))
		st("spine", Vector3(-3 - run * 9 + br * 0.4, s * 6 * w, 0))
		st("chest", Vector3(br, -s * 9 * w, 0))
		st("head", Vector3(run * 6, s * 3 * w, 0))
		st("t1", Vector3(-15 * w - run * 26 + sin(t * 1.3) * 4, 0, 0))
		st("t2", Vector3(-8 * w - run * 14 + sin(t * 1.3 - 1) * 5, 0, 0))
		if look.get("tail", false):
			st("t1", Vector3(0, sin(t * 1.6) * 14 + s * 10 * w, 0))
			st("t2", Vector3(0, sin(t * 1.6 - 0.8) * 18, 0))
	if sneak and not ride and not swim:
		bob -= 0.27
		ad("spine", Vector3(-26, 0, 0))
		ad("lt", Vector3(52, 0, 0))
		ad("rt", Vector3(44, 0, 0))
		ad("ls", Vector3(-66, 0, 0))
		ad("rs", Vector3(-66, 0, 0))
		ad("head", Vector3(20, 0, 0))
	if kneel > 0.0:
		var kk := smoothstep(0.0, 1.0, kneel)
		var kd := func(n: String, v: Vector3) -> void: st(n, (tg[B[n]] as Vector3).lerp(v, kk))
		bob = lerpf(bob, -0.47, kk)
		kd.call("lt", Vector3(84, 0, -8))
		kd.call("ls", Vector3(-86, 0, 0))
		kd.call("rt", Vector3(2, 0, 6))
		kd.call("rs", Vector3(-92, 0, 0))
		kd.call("rf", Vector3(-40, 0, 0))
		kd.call("spine", Vector3(-16, 0, 0))
		kd.call("chest", Vector3(-8 + br * 0.5, 0, 0))
		kd.call("head", Vector3(-12, 0, twist * 3))
		kd.call("lua", Vector3(34, 26, 0))
		kd.call("rua", Vector3(38 + cos(twist) * 5, -26 - twist * 6, 0))
		kd.call("lfa", Vector3(58, 0, 0))
		kd.call("rfa", Vector3(60 + cos(twist) * 5, 0, 0))
		if lift > 0.0:
			var lk := sin(lift * PI * 0.5)
			kd.call("spine", Vector3(-24 + 14 * lk, 0, 0))
			for q: Array in [["lua", "lfa", 1.0], ["rua", "rfa", -1.0]]:
				kd.call(q[0], Vector3(lerpf(36, 104, lk), 4 * q[2], 0))
				kd.call(q[1], Vector3(lerpf(58, 22, lk), 0, 0))
			twist = 0.0
		kd.call("lh", Vector3(0, 0, 0))
		kd.call("rh", Vector3(0, 0, twist * 18))
	if look.get("hunch", 0.0) > 0:
		var hu: float = look.hunch
		ad("spine", Vector3(-hu * 0.6, 0, 0))
		ad("chest", Vector3(-hu * 0.5, 0, 0))
		ad("head", Vector3(hu, 0, 0))
		if w > 0 or not combat:
			ad("lua", Vector3(hu, 0, 0))
			ad("rua", Vector3(hu, 0, 0))
	if look.get("shamble", false) and act == "":
		st("lua", Vector3(70 + sin(t * 2) * 6, 0, -6))
		st("rua", Vector3(60 + cos(t * 1.7) * 6, 0, 6))
		st("lfa", Vector3(15, 0, 0))
		ad("spine", Vector3(0, 0, sin(phase) * 6))
	if combat and act == "" and not air and not swim and not soar:
		if wtype == "bow":
			st("lua", Vector3(38, 0, -8))
			st("lfa", Vector3(40, 0, 0))
			st("rua", Vector3(25, 0, 10))
			st("rfa", Vector3(55, 0, 0))
		elif two:
			st("rua", Vector3(34 + br, 18, 8))
			st("rfa", Vector3(62, 0, 0))
			st("lua", Vector3(48 + br, -34, -4))
			st("lfa", Vector3(50, 0, 0))
			st("rh", Vector3(-14, 0, 0))
		elif not arms or eq.get("weapon"):
			st("rua", Vector3(26 + br, 4, 14))
			st("rfa", Vector3(70, 0, 0))
			st("rh", Vector3(-24, 0, 0))
			st("lua", Vector3(30 + br, 0, -12))
			st("lfa", Vector3(76, 0, 0))
	if block:
		if eq.get("shield"):
			st("lua", Vector3(58, -38, -10))
			st("lfa", Vector3(42, -84, 0))
			ad("spine", Vector3(-6, 0, 0))
		elif two:
			st("rua", Vector3(74, 30, 0))
			st("rfa", Vector3(62, 0, 0))
			st("rh", Vector3(0, 70, 0))
			st("lua", Vector3(74, -30, 0))
			st("lfa", Vector3(60, 0, 0))
		else:
			st("rua", Vector3(70, 34, 0))
			st("rfa", Vector3(64, 0, 0))
			st("rh", Vector3(0, 62, 0))
			st("lua", Vector3(45, 0, -10))
			st("lfa", Vector3(80, 0, 0))
	if draw > 0.0 or act == "shoot":
		var d := draw if act != "shoot" else 0.3
		st("lua", Vector3(88 + aim, -8, 0))
		st("lfa", Vector3(2, 0, 0))
		st("lh", Vector3.ZERO)
		st("rua", Vector3(86 + aim, 30 - d * 68, 0))
		st("rfa", Vector3(20 + d * 115, 0, 0))
		st("chest", Vector3(0, -d * 14, 0))
	if work:
		var q := fmod(t * 0.9, 1.0)
		st("rua", key(q, [[0.0, Vector3(150, 0, 0)], [0.3, Vector3(45, 10, 0)], [1.0, Vector3(150, 0, 0)]]))
		st("rfa", key(q, [[0.0, Vector3(70, 0, 0)], [0.3, Vector3(15, 0, 0)], [1.0, Vector3(70, 0, 0)]]))
		st("spine", key(q, [[0.0, Vector3(0, 0, 0)], [0.3, Vector3(-22, 0, 0)], [1.0, Vector3(0, 0, 0)]]))
	if talk and act == "":
		st("rua", Vector3(28 + sin(t * 2.3) * 12, 0, 12))
		st("rfa", Vector3(70 + sin(t * 3.1) * 18, 0, 0))
		ad("head", Vector3(sin(t * 2.7) * 4, sin(t * 1.1) * 6, 0))
	if act != "":
		var u := clampf(act_t / act_len, 0, 1)
		var Z := Vector3.ZERO
		match act:
			"slash1":
				st("rua", key(u, [[0.0, Vector3(40, 0, 14)], [0.3, Vector3(104, -92, 10)], [0.55, Vector3(62, 62, 0)], [1.0, Vector3(30, 10, 10)]]))
				st("rfa", key(u, [[0.0, Vector3(70, 0, 0)], [0.3, Vector3(66, 0, 0)], [0.55, Vector3(8, 0, 0)], [1.0, Vector3(65, 0, 0)]]))
				st("rh", key(u, [[0.0, Z], [0.3, Vector3(-20, 0, 0)], [0.5, Vector3(-78, 0, 0)], [1.0, Vector3(-20, 0, 0)]]))
				st("spine", key(u, [[0.0, Z], [0.3, Vector3(4, -26, 0)], [0.55, Vector3(-12, 34, 0)], [1.0, Z]]))
			"slash2":
				st("rua", key(u, [[0.0, Vector3(50, 30, 0)], [0.28, Vector3(88, 82, 0)], [0.55, Vector3(74, -72, 0)], [1.0, Vector3(30, 0, 12)]]))
				st("rfa", key(u, [[0.0, Vector3(60, 0, 0)], [0.28, Vector3(80, 0, 0)], [0.55, Vector3(8, 0, 0)], [1.0, Vector3(65, 0, 0)]]))
				st("rh", key(u, [[0.0, Z], [0.28, Vector3(-30, 0, 0)], [0.5, Vector3(-78, 0, 0)], [1.0, Vector3(-20, 0, 0)]]))
				st("spine", key(u, [[0.0, Z], [0.28, Vector3(0, 32, 0)], [0.55, Vector3(-8, -30, 0)], [1.0, Z]]))
			"thrust":
				st("rua", key(u, [[0.0, Vector3(30, 0, 8)], [0.32, Vector3(8, -14, 10)], [0.52, Vector3(92, 6, 0)], [1.0, Vector3(30, 0, 12)]]))
				st("rfa", key(u, [[0.0, Vector3(70, 0, 0)], [0.32, Vector3(112, 0, 0)], [0.52, Vector3(2, 0, 0)], [1.0, Vector3(66, 0, 0)]]))
				st("rh", key(u, [[0.0, Z], [0.32, Vector3(-30, 0, 0)], [0.52, Vector3(-88, 0, 0)], [1.0, Vector3(-20, 0, 0)]]))
				st("spine", key(u, [[0.0, Z], [0.32, Vector3(2, -22, 0)], [0.52, Vector3(-16, 24, 0)], [1.0, Z]]))
			"over", "slam":
				st("rua", key(u, [[0.0, Vector3(50, 0, 10)], [0.42, Vector3(176, -8, 0)], [0.6, Vector3(38, 8, 0)], [0.8, Vector3(36, 8, 0)], [1.0, Vector3(30, 0, 12)]]))
				st("rfa", key(u, [[0.0, Vector3(60, 0, 0)], [0.42, Vector3(66, 0, 0)], [0.6, Vector3(4, 0, 0)], [1.0, Vector3(65, 0, 0)]]))
				st("rh", key(u, [[0.0, Z], [0.42, Z], [0.58, Vector3(-60, 0, 0)], [1.0, Vector3(-20, 0, 0)]]))
				st("spine", key(u, [[0.0, Z], [0.42, Vector3(16, -8, 0)], [0.6, Vector3(-38, 6, 0)], [0.8, Vector3(-34, 0, 0)], [1.0, Z]]))
				if act == "slam" and not eq.get("weapon"):
					st("lua", tg[B.rua])
					st("lfa", tg[B.rfa])
			"off":
				st("lua", key(u, [[0.0, Vector3(40, 0, -14)], [0.3, Vector3(104, 92, -10)], [0.55, Vector3(62, -62, 0)], [1.0, Vector3(30, 0, -10)]]))
				st("lfa", key(u, [[0.0, Vector3(70, 0, 0)], [0.3, Vector3(66, 0, 0)], [0.55, Vector3(8, 0, 0)], [1.0, Vector3(70, 0, 0)]]))
				st("lh", key(u, [[0.0, Z], [0.5, Vector3(-78, 0, 0)], [1.0, Vector3(-20, 0, 0)]]))
				st("spine", key(u, [[0.0, Z], [0.3, Vector3(4, 26, 0)], [0.55, Vector3(-12, -34, 0)], [1.0, Z]]))
			"bash":
				st("lua", key(u, [[0.0, Vector3(50, -40, 0)], [0.3, Vector3(30, -20, -10)], [0.5, Vector3(92, -30, 0)], [1.0, Vector3(50, -30, 0)]]))
				st("lfa", key(u, [[0.0, Vector3(50, -84, 0)], [0.5, Vector3(12, -84, 0)], [1.0, Vector3(50, -80, 0)]]))
				st("spine", key(u, [[0.0, Z], [0.5, Vector3(-14, -22, 0)], [1.0, Z]]))
			"cast":
				st("lua", key(u, [[0.0, Vector3(30, 0, -10)], [0.35, Vector3(60, 30, -20)], [0.55, Vector3(94 + aim, -4, 0)], [1.0, Vector3(40, 0, -10)]]))
				st("lfa", key(u, [[0.0, Vector3(70, 0, 0)], [0.35, Vector3(96, 0, 0)], [0.55, Vector3(4, 0, 0)], [1.0, Vector3(70, 0, 0)]]))
				st("lh", key(u, [[0.0, Z], [0.55, Vector3(60, 0, 0)], [1.0, Z]]))
				ad("spine", key(u, [[0.0, Z], [0.35, Vector3(6, 14, 0)], [0.55, Vector3(-8, -14, 0)], [1.0, Z]]))
			"drink":
				if arms:
					st("lua", key(u, [[0.0, Vector3(20, 0, -10)], [0.35, Vector3(52, -8, 0)], [0.75, Vector3(56, -8, 0)], [1.0, Vector3(20, 0, -10)]]))
					st("lfa", key(u, [[0.0, Vector3(50, 0, 0)], [0.35, Vector3(78, -20, 0)], [0.75, Vector3(84, -20, 0)], [1.0, Vector3(50, 0, 0)]]))
					return
				st("lua", key(u, [[0.0, Vector3(30, 0, -10)], [0.35, Vector3(74, -30, 0)], [0.75, Vector3(80, -30, 0)], [1.0, Vector3(30, 0, -10)]]))
				st("lfa", key(u, [[0.0, Vector3(70, 0, 0)], [0.35, Vector3(118, 0, 0)], [0.75, Vector3(124, 0, 0)], [1.0, Vector3(70, 0, 0)]]))
				ad("head", key(u, [[0.0, Z], [0.4, Vector3(16, 0, 0)], [0.75, Vector3(22, 0, 0)], [1.0, Z]]))
			"channel":
				st("lua", Vector3(92 + aim, -6, 0))
				st("lfa", Vector3(6 + sin(t * 30) * 2, 0, 0))
				st("lh", Vector3(60, 0, 0))
			"roar", "breath":
				st("lua", Vector3(20, 0, -62))
				st("rua", Vector3(20, 0, 62))
				st("lfa", Vector3(50, 0, 0))
				st("rfa", Vector3(50, 0, 0))
				st("chest", Vector3(16, 0, 0))
				st("head", Vector3(22, sin(t * 25) * 3, 0))
			"stagger":
				var q := sin(u * PI)
				ad("spine", Vector3(24 * q, 12 * q, 0))
				ad("head", Vector3(18 * q, 0, 0))
				ad("lua", Vector3(-20 * q, 0, -30 * q))
				ad("rua", Vector3(-20 * q, 0, 30 * q))
				bob -= 0.06 * q
			"roll":
				bob = -0.45
				st("hips", Vector3(-360 * u, 0, 0))
				st("lt", Vector3(110, 0, 0))
				st("rt", Vector3(110, 0, 0))
				st("ls", Vector3(-120, 0, 0))
				st("rs", Vector3(-120, 0, 0))
				st("head", Vector3(-40, 0, 0))
				st("lua", Vector3(70, 0, 0))
				st("rua", Vector3(70, 0, 0))
				cur[B.hips] = Quaternion.from_euler(Vector3(-TAU * u, 0, 0))
			"pick":
				st("spine", Vector3(-46 * sin(u * PI), 0, 0))
				st("rua", Vector3(70 * sin(u * PI), 0, 0))
				bob -= 0.22 * sin(u * PI)
		if two and act in ["slash1", "slash2", "over", "slam", "thrust"] and wtype != "":
			st("lua", tg[B.rua] * Vector3(1, 0.7, 1) + Vector3(4, -34, 0))
			st("lfa", tg[B.rfa] + Vector3(14, 0, 0))
	if hurt > 0:
		ad("chest", Vector3(14 * hurt, 10 * hurt, 0))
		ad("head", Vector3(10 * hurt, -8 * hurt, 0))
	if not arms:
		ad("head", Vector3(clampf(aim, -40, 40) * 0.5, 0, 0))
func _a_beast() -> void:
	var w := clampf(speed / 1.5, 0, 1)
	var run := clampf((speed - 4) / 4.0, 0, 1)
	var br := sin(t * 1.5) * 1.5
	if dead:
		var u := clampf(act_t / 0.8, 0, 1)
		bob = -(look.get("h", 0.75) - look.get("fat", 0.2)) * u
		st("body", Vector3(0, 0, 78 * u if look.get("wings", 0.0) == 0 else 12 * u))
		st("n1", Vector3(-25 * u, 20 * u, 0))
		st("head", Vector3(-20 * u, 0, 0))
		st("jaw", Vector3(-16, 0, 0))
		for q: String in ["fl", "fr", "bl", "br"]:
			st(q + "1", Vector3(35 if q[0] == "f" else -30, 0, 0) * u)
			st(q + "2", Vector3(-40 * u, 0, 0))
		if look.get("wings", 0.0) > 0:
			st("wl1", Vector3(0, 20, 14))
			st("wr1", Vector3(0, -20, -14))
			st("wl2", Vector3(0, 40, 10))
			st("wr2", Vector3(0, -40, -10))
		return
	var p := phase * 1.6
	var off := {"fl": 0.0, "br": lerpf(0.3, 2.6, run), "fr": lerpf(PI, 0.5, run), "bl": lerpf(PI + 0.3, 3.2, run)}
	for q: String in off:
		var a := sin(p + off[q])
		var c := cos(p + off[q])
		var bk := q[0] == "b"
		if fly:
			st(q + "1", Vector3(-48 if bk else 38, 0, 0))
			st(q + "2", Vector3(-30 if bk else -70, 0, 0))
			continue
		st(q + "1", Vector3(a * lerpf(22, 44, run) * w + (6 if bk else 0), 0, 0))
		st(q + "2", Vector3((-maxf(0, c) * lerpf(36, 62, run)) * w - (10 if bk else 4), 0, 0))
		st(q + "3", Vector3(maxf(0, c) * 24 * w + 4, 0, 0))
	st("body", Vector3(sin(p * 1.0) * 5 * run, 0, 0))
	st("chest", Vector3(-sin(p) * 4 * run + br * 0.3, 0, 0))
	bob = -absf(sin(p)) * 0.03 * w
	st("n1", Vector3(br - 8 * run, sin(t * 0.6) * 9 * (1 - w), 0))
	st("n2", Vector3(br, sin(t * 0.6) * 8 * (1 - w), 0))
	st("head", Vector3(8 * run + clampf(aim, -45, 45) * 0.6, sin(t * 0.6) * 8 * (1 - w), 0))
	st("t1", Vector3(8, sin(t * 1.4) * 10, 0))
	st("t2", Vector3(5, sin(t * 1.4 - 0.7) * 14, 0))
	st("t3", Vector3(0, sin(t * 1.4 - 1.4) * 18, 0))
	if look.get("wings", 0.0) > 0:
		if fly:
			var f := sin(t * 4.6 / sqrt(S))
			st("wl1", Vector3(0, 0, f * 34 - 6))
			st("wr1", Vector3(0, 0, -f * 34 + 6))
			var f2 := sin(t * 4.6 / sqrt(S) - 0.9)
			st("wl2", Vector3(0, 0, f2 * 26))
			st("wr2", Vector3(0, 0, -f2 * 26))
			st("wl3", Vector3(0, 0, f2 * 16))
			st("wr3", Vector3(0, 0, -f2 * 16))
			bob = -f * 0.12
		else:
			st("wl1", Vector3(0, 34, -44))
			st("wr1", Vector3(0, -34, 44))
			st("wl2", Vector3(0, 84, 34))
			st("wr2", Vector3(0, -84, -34))
			st("wl3", Vector3(0, 34, 0))
			st("wr3", Vector3(0, -34, 0))
	if act != "":
		var u := clampf(act_t / act_len, 0, 1)
		var Z := Vector3.ZERO
		match act:
			"bite", "slash1", "slash2", "thrust":
				ad("n1", key(u, [[0.0, Z], [0.35, Vector3(24, 0, 0)], [0.55, Vector3(-30, 0, 0)], [1.0, Z]]))
				ad("n2", key(u, [[0.0, Z], [0.35, Vector3(16, 0, 0)], [0.55, Vector3(-14, 0, 0)], [1.0, Z]]))
				st("jaw", key(u, [[0.0, Z], [0.35, Vector3(-34, 0, 0)], [0.55, Vector3(-34, 0, 0)], [0.65, Z]]))
			"claw", "over", "slam":
				st("fr1", key(u, [[0.0, Z], [0.4, Vector3(95, 0, 20)], [0.58, Vector3(-12, 0, -10)], [1.0, Z]]))
				ad("body", key(u, [[0.0, Z], [0.4, Vector3(16, 0, 0)], [0.58, Vector3(-4, 0, 0)], [1.0, Z]]))
			"roar", "breath":
				ad("n1", Vector3(16 if act == "roar" else -10, 0, 0))
				ad("head", Vector3(14 if act == "roar" else 0, sin(t * 3) * (0 if act == "roar" else 16), 0))
				st("jaw", Vector3(-36, 0, 0))
				if act == "roar" and look.get("wings", 0.0) > 0:
					st("wl1", Vector3(0, 0, -24))
					st("wr1", Vector3(0, 0, 24))
					st("wl2", Z)
					st("wr2", Z)
			"stagger":
				ad("n1", Vector3(0, 30 * sin(u * PI), 0))
				ad("body", Vector3(0, 0, 8 * sin(u * PI)))
			"tail":
				var q := sin(u * TAU)
				st("body", Vector3(0, 0, 0))
				st("t1", Vector3(0, 60 * q, 0))
				st("t2", Vector3(0, 50 * q, 0))
	if hurt > 0:
		ad("n1", Vector3(10 * hurt, 14 * hurt, 0))
func _a_spider() -> void:
	if dead:
		bob = -0.55
		for i in 8:
			var s := -1.0 if i < 4 else 1.0
			st("a%d" % i, Vector3(0, 0, -s * 62))
			st("b%d" % i, Vector3(0, 0, s * 88))
		return
	var w := clampf(speed / 1.0, 0, 1)
	for i in 8:
		var s := -1.0 if i < 4 else 1.0
		var q := phase * 1.4 + (PI if (i + (1 if i >= 4 else 0)) % 2 == 0 else 0.0)
		st("a%d" % i, Vector3(0, -s * sin(q) * 18 * w, s * maxf(0, cos(q)) * 22 * w + sin(t * 1.5 + i) * 1.5))
		st("b%d" % i, Vector3(0, 0, -s * maxf(0, cos(q)) * 14 * w))
	bob = sin(t * 2) * 0.02
	st("abd", Vector3(sin(t * 1.5) * 3, 0, 0))
	if act != "":
		var u := clampf(act_t / act_len, 0, 1)
		var q := sin(clampf(u * 1.5, 0, 1) * PI)
		st("body", Vector3(22 * q, 0, 0))
		st("a0", Vector3(0, -40 * q, -50 * q))
		st("a4", Vector3(0, 40 * q, 50 * q))
		if act == "breath":
			st("abd", Vector3(50 * q, 0, 0))
