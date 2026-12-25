class_name Orrun extends Node3D
# The Walking Mountain. Scenery as tall as a hill: he can not be reached, hit or stopped. He is always going away.
const BIG := 190.0  # how many times a person
static var one: Orrun = null
static var quick := false  # made at once, while the screen is still dark
var rig: Rig
var kid: Rig
var way := Vector3.FORWARD
var speed := 46.0
var mode := "walk"  # walk, kneel
var foot := 0
var age := 0.0
var y := -1e9
var look_t := 14.0
var neck := 0.0
var tree: Array[MultiMeshInstance3D] = []
var hide_: ShaderMaterial
static func bring(at: Vector3, to: Vector3, m := "walk") -> Orrun:
	send_off()
	one = Orrun.new()
	one.mode = m
	one.way = Vector3(to.x - at.x, 0, to.z - at.z).normalized()
	G.game.add_child(one)
	one.global_position = at
	one.set_y(1.0)
	one.turn()
	return one
static func send_off() -> void:
	if is_instance_valid(one): one.queue_free()
	one = null
static func here() -> bool: return is_instance_valid(one)
static func pass_by(far := 1300.0, side := 0.45) -> Orrun:  # in front of the traveller, far off, going away
	var p := G.player
	var b := -p.cam.global_basis.z
	b.y = 0
	b = b.normalized().rotated(Vector3.UP, side)
	var best := b
	var top := -1e9
	for i in 9:  # where he is seen best: no hill in between, and he stays on the map
		var d := b.rotated(Vector3.UP, (i - 4) * 0.16)
		var at := p.global_position + d * far
		var sc := -absf(i - 4) * 6.0
		for j in range(1, 10):
			var q := p.global_position.lerp(at, j / 10.0)
			sc -= maxf(0.0, G.world.height(q.x, q.z) - p.global_position.y - far * 0.1 * j / 10.0)
		if not on_map(at + d * 1500.0): sc -= 200
		if sc > top:
			top = sc
			best = d
	var at := p.global_position + best * far
	return bring(at, at + best.rotated(Vector3.UP, -signf(side) * 0.55) * 1000.0)
static func on_map(p: Vector3) -> bool: return absf(p.x) < 8200 and absf(p.z) < 8000
func _ready() -> void:
	rig = Rig.new()
	rig.fine = quick
	quick = false
	add_child(rig)
	rig.build({"s": 1.0, "bulk": 1.55, "head": 0.8, "belly": 0.5, "shoul": 0.5, "jaw": 1.25, "nose": 1.4, "skin": Color(0.5, 0.49, 0.46), "layer": 2, "beard": 2, "style": 1, "hair": Color(0.2, 0.26, 0.15), "browt": 3, "brow": 0.5, "age": 0.8, "eyes": Color(1, 0.85, 0.5), "eyeglow": 1.2}, {"legs": {"m": "Leather", "tint": Color(0.3, 0.27, 0.22)}, "feet": {"m": "Leather", "tint": Color(0.24, 0.22, 0.2)}})
	rig.scale = Vector3.ONE * BIG
	kid = Rig.new()  # what he carries
	rig.lhand.get_parent().add_child(kid)
	kid.build({"s": 0.07, "fem": true, "skin": Color(0.62, 0.58, 0.54), "head": 1.35, "style": 2, "hair": Color(0.55, 0.3, 0.12)}, {"chest": {"m": "Cloth", "tint": Color(0.5, 0.42, 0.3)}, "legs": {"m": "Cloth", "tint": Color(0.5, 0.42, 0.3)}})
	hide_ = G.world.mat("orrun")
	hide_.set_shader_parameter("outdoor", 1.0)
	kid.sit = true
	kid.position = Vector3(0.02, -0.1, -0.03)
	kid.rotation = Vector3(PI * 0.5, 0, 0)
	for r: Rig in [rig, kid]:
		for n: Node in r.find_children("*", "GeometryInstance3D", true, false):
			(n as GeometryInstance3D).extra_cull_margin = 2000.0 if r == rig else 1.0
			(n as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func _wood() -> void:  # moss, snow and whole trees where he is flat enough for them to have grown
	var A := rig.mi.mesh.surface_get_arrays(0)
	var V: PackedVector3Array = A[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = A[Mesh.ARRAY_NORMAL]
	var bn: PackedInt32Array = A[Mesh.ARRAY_BONES]
	var wt: PackedFloat32Array = A[Mesh.ARRAY_WEIGHTS]
	if V.is_empty() or bn.is_empty(): return
	var per := bn.size() / V.size()
	var put := {}
	var r := RandomNumberGenerator.new()
	r.seed = 7
	for i in V.size():
		var top := V[i].y > 1.70
		if V[i].y < 1.36 or N[i].y < 0.35 or not top and (V[i].y > 1.60 or absf(V[i].x) < 0.05): continue
		for k in 2 if top else 5:
			if r.randf() > 0.55: continue
			var b := 0
			var bw := -1.0
			for j in per:
				if wt[i * per + j] > bw:
					bw = wt[i * per + j]
					b = bn[i * per + j]
			if not put.has(b): put[b] = []
			if put[b].size() < 260: put[b].append(V[i] + Vector3(r.randfn(0, 0.012), -0.004, r.randfn(0, 0.012)))
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = 0.0105
	cone.height = 0.055
	cone.radial_segments = 6
	cone.rings = 1
	for b: int in put:
		var at := BoneAttachment3D.new()
		at.bone_idx = b
		rig.sk.add_child(at)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = cone
		mm.instance_count = put[b].size()
		for i: int in put[b].size():
			var s := r.randf_range(0.3, 0.72)
			mm.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(r.randfn(0, 0.08), r.randf() * TAU, r.randfn(0, 0.08))).scaled(Vector3(s, s * r.randf_range(0.8, 1.3), s)), put[b][i] - rig.rest[b] + Vector3(0, 0.022 * s, 0)))
			mm.set_instance_color(i, Color(0.85, 0.9, 0.95) if r.randf() < 0.3 else Color(0.1, 0.17, 0.09).lerp(Color(0.2, 0.24, 0.12), r.randf()))
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.roughness = 1.0
		mi.material_override = m
		mi.extra_cull_margin = 400.0
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		at.add_child(mi)
		tree.append(mi)
func turn() -> void: rotation.y = atan2(-way.x, -way.z)
func set_y(k: float) -> void:  # his feet are in the valleys, not on the tops
	var lo := 1e9
	for d: Vector3 in [Vector3.ZERO, Vector3(60, 0, 0), Vector3(-60, 0, 0), Vector3(0, 0, 60), Vector3(0, 0, -60)]:
		lo = minf(lo, G.world.height(global_position.x + d.x, global_position.z + d.z))
	lo = maxf(lo, -30.0) - 3.0
	y = lo if y < -1e8 else lerpf(y, lo, k)
	global_position.y = y
func _process(dt: float) -> void: step(dt)
func step(dt: float) -> void:
	age += dt
	var eye := get_viewport().get_camera_3d()
	var e := eye.global_position if eye else global_position
	var off := Vector3(global_position.x - e.x, 0, global_position.z - e.z)
	var far := off.length()
	if mode == "walk":
		if far < 620.0 and G.game.playing: way = way.lerp(off.normalized(), clampf(dt * 0.8, 0, 1)).normalized()
		global_position += way * speed * dt
		rotation.y = lerp_angle(rotation.y, atan2(-way.x, -way.z), clampf(dt * 0.4, 0, 1))
		set_y(1.0 - exp(-dt * 0.5))
	rig.speed = 3.4 if mode == "walk" else 0.0

	rig.kneel = move_toward(rig.kneel, 1.0 if mode == "kneel" else 0.0, dt * 0.12)
	rig.tick(dt * 0.105)
	# one hand is held up against his chest, closed around her; now and then he looks back
	look_t -= dt
	if look_t < -7.0: look_t = 16.0
	neck = move_toward(neck, 1.0 if look_t < 0.0 and mode == "walk" else 0.0, dt * 0.3)
	var nk := smoothstep(0.0, 1.0, neck)
	pose("lua", Vector3(34, 0, 14))
	pose("lfa", Vector3(98, -20, 0))
	if nk > 0.001:
		rig.sk.set_bone_pose_rotation(rig.B.head, Quaternion(Vector3.UP, nk * 1.15) * Quaternion(Vector3.RIGHT, -0.18 * nk))
		rig.sk.set_bone_pose_rotation(rig.B.chest, rig.sk.get_bone_pose_rotation(rig.B.chest) * Quaternion(Vector3.UP, nk * 0.35))
	kid.tick(dt * 0.5)
	if tree.is_empty() and rig.mi.mesh:
		_wood()
		for r: Rig in [rig, kid]:
			for n: Node in r.find_children("*", "MeshInstance3D", true, false): (n as MeshInstance3D).material_override = hide_
	var v := G.world.env
	hide_.set_shader_parameter("haze", v.fog_light_color.srgb_to_linear() * v.fog_light_energy)
	hide_.set_shader_parameter("thick", v.fog_density * 0.42)
	hide_.set_shader_parameter("floor_y", global_position.y)
	if not rig.mi.mesh: return  # he takes his first step when he can be seen
	if mode == "walk":
		var f := int(rig.phase / PI)
		if f != foot:
			foot = f
			if G.snd and G.game.playing and not G.inside:
				var n := clampf(1.0 - far / 4500.0, 0.0, 1.0)
				G.sfx("boom", e + off.normalized() * 30.0, lerpf(-22.0, 2.0, n), 0.42)
				if G.player: G.player.shake(0.5 * n * n)
	if G.game.playing and age > 20.0 and mode == "walk" and (far > 5200.0 or not on_map(global_position) or age > 260.0) and (one == self): send_off()
func pose(b: String, v: Vector3) -> void: rig.sk.set_bone_pose_rotation(rig.B[b], Quaternion.from_euler(v * (PI / 180.0)))
# ---------- when he is seen ----------
static var next := 240.0
static var rest_t := 0.0
static func tick(dt: float) -> void:
	if G.inside or not G.player:
		if here(): one.visible = false
		return
	if here(): one.visible = true
	if G.s.flags.has("anew") and not G.ui.open_win:
		G.s.flags.erase("anew")
		G.ui.story_text("A NEW STORY", ["Last night something as tall as a mountain walked over Harrow's Rest. The dragon kings are a tale nobody tells any more.", "You keep everything you own and everything you have learned. The story begins again. Go to the well at Harrow's Rest."])
		pass_by(900.0, 0.3)
	rest_t -= dt
	if rest_t < 0.0:
		rest_t = 2.0
		rest()
	if not here():
		next -= dt
		if next <= 0.0:
			next = randf_range(420.0, 900.0)
			if gone(): return
			pass_by(randf_range(1100.0, 1900.0), 0.5 if randf() < 0.5 else -0.5)
static func rest() -> void:  # after the end of the story he is where the story left him, by the great fire
	if G.inside or not G.player: return
	var f: Dictionary = G.s.flags
	var last: bool = G.s.q.has("main12") and G.s.q.main12.st > 0
	if not last and not (f.has("end_free") or f.has("end_keeper") or f.has("end_many") and not G.s.done.has("main23")): return
	var c: Vector3 = Quests.arena("nythrax").pos
	if Vector2(G.player.global_position.x - c.x, G.player.global_position.z - c.z).length() > 4200.0:
		if here() and one.mode != "walk": send_off()
		return
	var m := "kneel"
	if here() and one.mode == m: return
	var best := c + Vector3(0, 0, -480)
	var top := -1e9
	for i in 16:
		var at := c + Vector3(cos(i * TAU / 16), 0, sin(i * TAU / 16)) * 430.0
		var sc := -absf(G.world.height(at.x, at.z) - c.y)
		for j in range(2, 9): sc -= maxf(0.0, G.world.height(lerpf(c.x, at.x, j / 9.0), lerpf(c.z, at.z, j / 9.0)) - c.y - 12.0) * 2.0
		if sc > top:
			top = sc
			best = at
	bring(best, c, m)

	if m == "kneel": one.rig.kneel = 0.0 if last else 1.0
static func gone() -> bool:  # he does not walk any more, or only as he is told
	return G.s.flags.has("end_free") or G.s.flags.has("end_keeper") or (G.s.q.has("main12") and G.s.q.main12.st > 0)
static func soon(t := 6.0) -> void: next = minf(next, t)
