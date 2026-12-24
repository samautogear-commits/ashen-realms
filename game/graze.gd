class_name Graze extends Node3D
# Sheep, cows, hens and mules: they wander a few steps, stop, and put their heads down.
static var made := {}
var kind := "sheep"
var home := Vector3.ZERO
var goal := Vector3.ZERO
var wait := 0.0
var body: MeshInstance3D
var head: MeshInstance3D
var legs: Array[MeshInstance3D] = []
var ph := 0.0
var z := 1.0
var reach := 5.0
static func put(par: Node3D, k: String, at: Vector3) -> void:
	var n := Graze.new()
	n.kind = k
	n.home = at
	n.position = at
	n.goal = at
	n.rotation.y = at.x * 3.7
	n.wait = fmod(absf(at.z), 6.0)
	par.add_child(n)
static func shapes(k: String) -> Array:  # [body, head, leg, places of the legs, place of the neck]
	if made.has(k): return made[k]
	var b := Geo.new()
	var h := Geo.new()
	var l := Geo.new()
	for g: Geo in [b, h, l]: g.solid = false
	var lp: Array
	var np: Vector3
	match k:
		"hen":
			b.set_mat(33, Color(0.85, 0.5, 0.3), 0, 0.5)
			b.ball(Vector3(0, 0.27, 0), Vector3(0.12, 0.13, 0.19), 8, 6)
			b.tube([[Vector3(0, 0.3, 0.12), 0.07, 0.09], [Vector3(0, 0.46, 0.25), 0.02, 0.08]], 6)
			h.set_mat(33, Color(0.85, 0.5, 0.3), 0, 0.5)
			h.tube([[Vector3(0, -0.05, 0.03), 0.07, 0.07], [Vector3(0, 0.12, -0.04), 0.045, 0.045]], 7)
			h.ball(Vector3(0, 0.15, -0.05), Vector3(0.05, 0.055, 0.06), 7, 5)
			h.set_mat(29, Color(1.1, 0.8, 0.3))
			h.tube([[Vector3(0, 0.14, -0.1), 0.02, 0.02], [Vector3(0, 0.13, -0.16), 0.004, 0.004]], 5)
			h.set_mat(50, Color(1.2, 0.5, 0.4))
			h.ball(Vector3(0, 0.215, -0.05), Vector3(0.012, 0.035, 0.04), 6, 4)
			l.set_mat(29, Color(0.9, 0.7, 0.3))
			l.tube([[Vector3(0, 0, 0), 0.012, 0.012], [Vector3(0, -0.17, 0), 0.012, 0.012], [Vector3(0, -0.175, -0.05), 0.016, 0.005]], 5)
			lp = [Vector3(-0.05, 0.18, 0), Vector3(0.05, 0.18, 0)]
			np = Vector3(0, 0.33, -0.13)
		"sheep":
			b.set_mat(36, Color(1.0, 0.97, 0.9), 0, 0.5)
			b.blob(Vector3(0, 0.62, 0), Vector3(0.3, 0.29, 0.48), 3, 0.07, 12, 8)
			b.ball(Vector3(0, 0.66, 0.47), Vector3(0.07, 0.1, 0.07), 6, 5)
			h.set_mat(33, Color(0.3, 0.26, 0.24), 0, 0.6)
			h.tube([[Vector3(0, -0.02, 0.08), 0.1, 0.12], [Vector3(0, 0.06, -0.1), 0.09, 0.1], [Vector3(0, 0.0, -0.26), 0.055, 0.06]], 9)
			for s: float in [-1.0, 1.0]: h.tube([[Vector3(0.07 * s, 0.1, -0.05), 0.03, 0.03], [Vector3(0.2 * s, 0.07, -0.03), 0.01, 0.02]], 6)
			h.set_mat(36, Color(1.0, 0.97, 0.9), 0, 0.5)
			h.ball(Vector3(0, 0.14, -0.03), Vector3(0.09, 0.06, 0.09), 8, 5)
			l.set_mat(33, Color(0.3, 0.26, 0.24), 0, 0.6)
			l.tube([[Vector3(0, 0.05, 0), 0.06, 0.07], [Vector3(0, -0.2, 0), 0.035, 0.035], [Vector3(0, -0.42, 0), 0.04, 0.045]], 7)
			lp = [Vector3(-0.15, 0.42, -0.28), Vector3(0.15, 0.42, -0.28), Vector3(-0.15, 0.42, 0.28), Vector3(0.15, 0.42, 0.28)]
			np = Vector3(0, 0.74, -0.46)
		_:
			var cow := k == "cow"
			var t := Color(0.6, 0.4, 0.28) if cow else Color(0.52, 0.47, 0.42)
			b.set_mat(33, t, 0, 1.0)
			b.tube([[Vector3(0, 0.98, 0.78), 0.1, 0.16], [Vector3(0, 1.0, 0.66), 0.27, 0.3], [Vector3(0, 0.95, 0.15), 0.34 if cow else 0.29, 0.38 if cow else 0.31], [Vector3(0, 0.97, -0.5), 0.27, 0.34], [Vector3(0, 1.06, -0.72), 0.14, 0.2]], 12)
			b.tube([[Vector3(0, 1.12, 0.78), 0.03, 0.03], [Vector3(0, 0.55, 0.9), 0.02, 0.02], [Vector3(0, 0.42, 0.9), 0.05, 0.05]], 6)
			if cow:
				b.set_mat(33, Color(0.95, 0.75, 0.7), 0, 0.6)
				b.ball(Vector3(0, 0.62, 0.42), Vector3(0.13, 0.12, 0.15), 8, 5)
			h.set_mat(33, t * (1.0 if cow else 0.9), 0, 0.8)
			h.tube([[Vector3(0, -0.12, 0.12), 0.14, 0.2], [Vector3(0, 0.12, -0.2), 0.11, 0.15], [Vector3(0, 0.2, -0.32), 0.12, 0.13], [Vector3(0, 0.06, -0.62), 0.08, 0.09]], 10)
			for s: float in [-1.0, 1.0]:
				if cow:
					h.tube([[Vector3(0.1 * s, 0.24, -0.27), 0.03, 0.03], [Vector3(0.24 * s, 0.16, -0.24), 0.05, 0.02]], 6)
					h.set_mat(34, Color.WHITE, 0, 0.5)
					h.tube([[Vector3(0.08 * s, 0.3, -0.29), 0.028, 0.028], [Vector3(0.2 * s, 0.36, -0.3), 0.022, 0.022], [Vector3(0.24 * s, 0.48, -0.3), 0.005, 0.005]], 6)
					h.set_mat(33, t, 0, 0.8)
				else: h.tube([[Vector3(0.06 * s, 0.28, -0.28), 0.035, 0.03], [Vector3(0.1 * s, 0.58, -0.24), 0.01, 0.01]], 6)
			h.set_mat(33, Color(0.85, 0.72, 0.66) if cow else Color(0.8, 0.76, 0.7), 0, 0.6)
			h.ball(Vector3(0, 0.05, -0.6), Vector3(0.09, 0.085, 0.09), 8, 5)
			l.set_mat(33, t * 0.85, 0, 0.8)
			l.tube([[Vector3(0, 0.12, 0), 0.12, 0.14], [Vector3(0, -0.28, 0), 0.06, 0.07], [Vector3(0, -0.66, 0), 0.05, 0.055], [Vector3(0, -0.72, 0), 0.065, 0.075], [Vector3(0, -0.78, 0), 0.07, 0.08]], 8)
			lp = [Vector3(-0.17, 0.78, -0.52), Vector3(0.17, 0.78, -0.52), Vector3(-0.17, 0.78, 0.56), Vector3(0.17, 0.78, 0.56)]
			np = Vector3(0, 1.14, -0.72)
	made[k] = [b.mesh(), h.mesh(), l.mesh(), lp, np]
	return made[k]
func _part(m: Mesh, at: Vector3) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = m
	n.material_override = G.world.m_out
	n.position = at
	n.visibility_range_end = 130
	add_child(n)
	return n
func _ready() -> void:
	var q := shapes(kind)
	body = _part(q[0], Vector3.ZERO)
	head = _part(q[1], q[4])
	for p: Vector3 in q[3]: legs.append(_part(q[2], p))
	z = 0.9 + fmod(absf(position.x * 7.3), 0.25)
	scale = Vector3.ONE * z
	reach = {"hen": 3.5, "sheep": 3.0, "cow": 3.0, "mule": 1.0}.get(kind, 3.0)
func _process(dt: float) -> void:
	if G.player == null or not is_inside_tree(): return
	var v := G.player.global_position - global_position
	var far := v.length()
	if far > 90: return
	wait -= dt
	if kind != "mule" and far < (3.2 if kind == "hen" else 2.2) and wait > 0:  # out of the way
		goal = home + (global_position - G.player.global_position).normalized() * reach
		wait = 0
	var w := goal - position
	w.y = 0
	var go := w.length() > 0.25 and wait <= 0
	if go:
		rotation.y = lerp_angle(rotation.y, atan2(-w.x, -w.z), 1.0 - exp(-dt * 4))
		position += -transform.basis.z.normalized() * dt * (0.55 if far > 4 else 1.7)
		position.y = G.world.height(position.x, position.z)
		ph += dt * (7.0 if far > 4 else 14.0) * (2.0 if kind == "hen" else 1.0)
	elif wait <= 0:
		wait = randf_range(3, 11)
		goal = home + Vector3(randf_range(-reach, reach), 0, randf_range(-reach, reach))
	for i in legs.size(): legs[i].rotation.x = lerpf(legs[i].rotation.x, sin(ph + (PI if i in [1, 2] else 0.0)) * 0.45 if go else 0.0, 0.3)
	var t := Time.get_ticks_msec() * 0.001 + home.x
	var eat := 0.0 if go or fmod(t, 13.0) < 4.0 else (1.15 + sin(t * 6.0) * 0.07) if kind != "hen" else 1.3 * maxf(0.0, sin(t * 5.0))
	head.rotation.x = lerpf(head.rotation.x, -eat, 1.0 - exp(-dt * (4.0 if kind != "hen" else 16.0)))
	head.rotation.y = lerpf(head.rotation.y, sin(t * 0.7) * 0.35 if eat == 0.0 else 0.0, dt * 3)
