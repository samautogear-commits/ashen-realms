class_name Fx
# Short-lived visual effects.
static var _q: QuadMesh
static var _puff: QuadMesh
static var _rp: GradientTexture1D
static var _marks: Array = []
static var _mt := {}
static func quad() -> QuadMesh:
	if not _q:
		_q = QuadMesh.new()
		_q.size = Vector2.ONE
	return _q
static func ramp() -> GradientTexture1D:  # bright, then gone
	if not _rp:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
		g.colors = PackedColorArray([Color.WHITE, Color(0.9, 0.9, 0.9, 0.8), Color(0.4, 0.4, 0.4, 0)])
		_rp = GradientTexture1D.new()
		_rp.gradient = g
	return _rp
static func mat(c: Color, shape: int) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/fx.gdshader")
	m.set_shader_parameter("tint", c)
	m.set_shader_parameter("shape", shape)
	m.set_shader_parameter("seed", G.rng.randf() * 9.0 if shape == 1 else 0.0)
	if G.world: m.set_shader_parameter("noi", G.world.noi)
	return m
static func puff(c: Color, heat: float, a := 0.5, lit := 0.0) -> ShaderMaterial:  # smoke; with heat it burns in the colour c
	var k := "%s %s %s %s" % [c, heat, a, lit]
	if _mt.has(k): return _mt[k]
	if _mt.size() > 160: _mt.clear()
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/smoke.gdshader")
	m.set_shader_parameter("noi", G.world.noi if G.world else null)
	m.set_shader_parameter("heat", heat)
	m.set_shader_parameter("self_lit", lit)
	var s := Color(0.16, 0.14, 0.13) if heat > 0 else c
	m.set_shader_parameter("col", Vector4(s.r, s.g, s.b, a))
	m.set_shader_parameter("hotc", Vector3(c.r, c.g * 0.85, c.b * 0.8))
	_mt[k] = m
	return m
static func spark_mat(c: Color, e: float) -> StandardMaterial3D:
	var k := "s%s %s" % [c, e]
	if _mt.has(k): return _mt[k]
	var m := pmat(Color(c.r * e, c.g * e, c.b * e), true)
	_mt[k] = m
	return m
static func pmat(c: Color, glow: bool) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = Shot.dot()
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	if glow:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	return m
static func puff_mesh() -> QuadMesh:
	if not _puff:
		_puff = QuadMesh.new()
		_puff.size = Vector2(1.5, 1.5)
		_puff.material = puff(Color(0.42, 0.42, 0.44), 0.0, 0.4)
	return _puff
static func root() -> Node3D:
	return G.game
static func spray(p: Vector3, mesh: Mesh, n: int, spd: float, life: float, grav: float, o := {}) -> GPUParticles3D:  # one throw of many small things
	var q := GPUParticles3D.new()
	q.amount = maxi(n, 1)
	q.lifetime = life
	q.one_shot = true
	q.explosiveness = o.get("ex", 0.95)
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ParticleProcessMaterial.new()
	m.direction = o.get("dir", Vector3.UP)
	m.spread = o.get("spread", 180.0)
	m.initial_velocity_min = spd * 0.3
	m.initial_velocity_max = spd
	m.gravity = Vector3(0, grav, 0)
	m.scale_min = 0.5
	m.scale_max = 1.4
	m.damping_min = o.get("damp", 0.0)
	m.damping_max = o.get("damp", 0.0) * 1.5
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	m.emission_sphere_radius = o.get("from", 0.15)
	m.lifetime_randomness = 0.4
	m.color_ramp = ramp()
	m.particle_flag_align_y = o.get("along", false)
	m.angle_min = -180.0
	m.angle_max = 180.0
	if o.has("curl"):
		m.turbulence_enabled = true
		m.turbulence_noise_strength = o.curl
		m.turbulence_noise_scale = 2.0
		m.turbulence_influence_max = 0.2
	q.process_material = m
	q.draw_pass_1 = mesh
	q.position = p
	root().add_child(q)
	q.emitting = true
	root().get_tree().create_timer(life * 1.1 + 0.3).timeout.connect(q.queue_free)
	return q
static func _quad(s: float, m: Material) -> QuadMesh:
	var b := QuadMesh.new()
	b.size = Vector2(s, s)
	b.material = m
	return b
static func burst(p: Vector3, c: Color, n := 16, spd := 4.0, sz := 0.09, life := 0.6, grav := -9.0, glow := true) -> void:
	if glow: spray(p, _quad(sz * 0.8, spark_mat(c, 2.4)), n, spd, life, grav)
	elif sz >= 0.18: spray(p, _quad(sz * 3.4, puff(c, 0.0, 0.42)), n, spd * 0.7, life * 1.5, grav * 0.12, {"damp": spd * 0.5})
	else: spray(p, _quad(sz * 0.8, pmat(c, false)), n, spd, life, grav)
static func sparks(p: Vector3, c: Color, n := 14, spd := 7.0, dir := Vector3.UP, spread := 80.0) -> void:  # hot splinters that fly in long streaks
	var b := BoxMesh.new()
	b.size = Vector3(0.011, 0.16, 0.011)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(c.r * 6.0, c.g * 6.0, c.b * 6.0)
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	b.material = m
	spray(p, b, n, spd, 0.5, -11.0, {"along": true, "dir": dir, "spread": spread, "from": 0.04})
static func embers(p: Vector3, c: Color, n: int, r: float) -> void:
	spray(p, _quad(0.05, spark_mat(c, 5.0)), n, r * 0.9, 2.2, 0.9, {"from": r * 0.35, "damp": r * 0.5, "curl": 1.2})
static func flame(p: Vector3, c: Color, r: float) -> void:  # a ball of fire that rolls over itself and turns to smoke
	spray(p, _quad(r * 0.85, puff(c, 1.0, 0.85)), 12 + int(r * 3), r * 1.9, 0.75, 1.5, {"from": r * 0.22, "damp": r * 2.2})
	spray(p + Vector3(0, r * 0.25, 0), _quad(r * 0.95, puff(Color(0.13, 0.12, 0.115), 0.0, 0.34)), 10, r * 0.6, 2.8, 0.6, {"from": r * 0.35, "damp": r * 0.2, "ex": 0.7})
static var _shard: ArrayMesh
static func _ready_shard() -> void:
	if not _shard:
		var g := Geo.new()
		g.set_mat(12, Color(0.8, 0.95, 1.1), 0.35, 0.5)
		g.tube([[Vector3(0, -0.11, 0), 0.004, 0.004], [Vector3(0, -0.02, 0), 0.032, 0.024], [Vector3(0, 0.14, 0), 0.003, 0.003]], 5)
		_shard = g.mesh()
static func shards(p: Vector3, n: int, spd: float) -> void:
	_ready_shard()
	var q := spray(p, _shard, n, spd, 0.9, -12.0, {"along": true})
	q.material_override = G.world.m_in
static var _dtex := {}
static func _stain(kind: String) -> Array:
	if _dtex.has(kind): return _dtex[kind]
	var a := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	var e := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	var f := FastNoiseLite.new()
	f.frequency = 0.045
	f.fractal_octaves = 4
	for y in 128:
		for x in 128:
			var d := Vector2(x - 63.5, y - 63.5) / 63.5
			var n := f.get_noise_2d(x, y)
			var ray := f.get_noise_2d(atan2(d.y, d.x) * 26.0, d.length() * 9.0 + 300.0)
			var k := clampf((1.0 - d.length() + n * 0.5 + ray * 0.45 * d.length()) * 2.0 - 0.25, 0, 1) * smoothstep(1.0, 0.8, d.length())
			var c := {"burn": Color(0.02, 0.017, 0.015, k * 0.92), "ice": Color(0.72, 0.86, 0.95, k * (0.6 + 0.35 * absf(n) * 2.0)), "blood": Color(0.16, 0.008, 0.008, clampf(k * 2.4 - 0.7, 0, 1) * 0.9), "goo": Color(0.15, 0.24, 0.05, clampf(k * 2.0 - 0.5, 0, 1) * 0.8)}[kind] as Color
			a.set_pixel(x, y, c)
			var h := pow(clampf(1.0 - absf(n) * 9.0, 0, 1), 2.0) * k if kind == "burn" else 0.0
			e.set_pixel(x, y, Color(h, h * 0.28, h * 0.04, 1))
	a.generate_mipmaps()
	e.generate_mipmaps()
	_dtex[kind] = [ImageTexture.create_from_image(a), ImageTexture.create_from_image(e) if kind == "burn" else null]
	return _dtex[kind]
static func mark(p: Vector3, r: float, kind: String, life := 14.0) -> void:  # what stays on the ground: soot with glowing cracks, frost, blood
	_marks = _marks.filter(func(q: Variant) -> bool: return is_instance_valid(q))
	while _marks.size() > 22: (_marks.pop_front() as Node).queue_free()
	var q := PhysicsRayQueryParameters3D.create(p + Vector3(0, 0.5, 0), p - Vector3(0, 3.0, 0), 1)
	var h := root().get_world_3d().direct_space_state.intersect_ray(q)
	if not h: return
	var d := Decal.new()
	var t := _stain(kind)
	d.texture_albedo = t[0]
	d.size = Vector3(r * 2, 1.6, r * 2)
	d.upper_fade = 0.1
	d.lower_fade = 0.1
	d.normal_fade = 0.3
	d.position = h.position
	d.rotation.y = G.rng.randf() * TAU
	d.distance_fade_enabled = true
	d.distance_fade_begin = 50
	root().add_child(d)
	_marks.append(d)
	var tw := d.create_tween()
	if t[1]:
		d.texture_emission = t[1]
		d.emission_energy = 5.0
		tw.tween_property(d, "emission_energy", 0.0, 4.0)
		tw.tween_interval(maxf(life - 4.0, 0.1))
	else: tw.tween_interval(life)
	tw.tween_property(d, "modulate:a", 0.0, 3.0)
	tw.tween_callback(d.queue_free)
static func impact(p: Vector3, el: String, c: Color, r: float) -> void:  # where a spell ends; every element in its own way
	var big := r > 1.5
	match el:
		"fire":
			flame(p, c, r)
			sparks(p, c, 10 + int(r * 6), r * 3.5 + 2, Vector3.UP, 95)
			embers(p, c, 8 + int(r * 8), r)
			Look.hot(p + Vector3(0, r * 0.4, 0), r * 1.1, 0.9, 1.6)
			mark(p, r * 0.75, "burn")
		"frost":
			shards(p, 8 + int(r * 6), r * 1.6 + 2.5)
			spray(p, _quad(r * 0.9, puff(Color(0.75, 0.87, 0.95), 0.0, 0.3, 0.3)), 9, r * 1.1, 1.5, -0.2, {"from": r * 0.3, "damp": r})
			burst(p, c, 10 + int(r * 5), r * 1.5, 0.05, 1.1, -1.0)
			mark(p, r * 0.85, "ice", 9.0)
		"shock":
			sparks(p, c.lerp(Color.WHITE, 0.4), 16 + int(r * 8), r * 3 + 4, Vector3.UP, 150)
			for i in (3 if big else 1): bolt(p, p + Vector3(G.rng.randf_range(-1, 1), G.rng.randf_range(-0.2, 1), G.rng.randf_range(-1, 1)) * r, c, 0.04, false)
			if big: mark(p, r * 0.5, "burn", 8.0)
		"poison":
			spray(p, _quad(r * 0.8, puff(c * 0.55, 0.0, 0.36, 0.35)), 10, r * 0.9, 2.0, 0.1, {"from": r * 0.3, "damp": r * 0.7})
			burst(p, c, 14, r * 2 + 1, 0.07, 0.7, -8)
			mark(p, r * 0.6, "goo", 8.0)
		"holy":
			embers(p, c, 14 + int(r * 8), r)
			burst(p, c, 18, r * 2 + 1.5, 0.08, 0.7, 0.5)
		"blood":
			burst(p, Color(0.45, 0.01, 0.02), 24, r * 1.6 + 2, 0.08, 0.7, -9, false)
			mark(p, r * 0.6, "blood", 10.0)
		_:
			spray(p, _quad(r * 0.7, puff(c, 0.8, 0.6)), 10, r * 1.5, 0.8, 0.4, {"from": r * 0.3, "damp": r * 1.5})
			embers(p, c, 10 + int(r * 5), r)
	if big: Look.hot(p, r * 1.7, -0.8, 0.45)
	if G.world and not G.inside:
		var y := G.world.water_y(p)
		if y > -900 and absf(p.y - y) < r + 0.6: G.world.ripple(p, minf(0.4 + r * 0.2, 1.0))
static func tail(par: Node3D, el: String, c: Color, sz: float) -> void:  # what a flying spell drags behind it
	match el:
		"fire": _tail(par, _quad(sz * 3.0, puff(c, 1.0, 0.7)), 26, 0.45, 0.8, sz * 0.4)
		"frost": _tail(par, _quad(sz * 2.8, puff(Color(0.75, 0.88, 0.96), 0.0, 0.2, 0.4)), 18, 0.6, -0.3, sz * 0.4)
		"poison": _tail(par, _quad(sz * 2.6, puff(c * 0.6, 0.0, 0.3, 0.4)), 18, 0.7, -0.5, sz * 0.4)
		"dark", "arcane": _tail(par, _quad(sz * 2.8, puff(c, 0.75, 0.5)), 20, 0.5, 0.0, sz * 0.4)
	trail(par, c, minf(sz * 0.4, 0.16))
static func _tail(par: Node3D, mesh: Mesh, n: int, life: float, grav: float, from: float) -> void:
	var q := GPUParticles3D.new()
	q.amount = n
	q.lifetime = life
	q.local_coords = false
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ParticleProcessMaterial.new()
	m.spread = 180
	m.initial_velocity_max = 0.5
	m.gravity = Vector3(0, grav, 0)
	m.scale_min = 0.5
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	m.emission_sphere_radius = from
	m.angle_max = 360
	m.color_ramp = ramp()
	q.process_material = m
	q.draw_pass_1 = mesh
	par.add_child(q)
static func trail(par: Node3D, c: Color, sz := 0.22, n := 26) -> GPUParticles3D:
	var q := GPUParticles3D.new()
	q.amount = n
	q.lifetime = 0.5
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ParticleProcessMaterial.new()
	m.spread = 180
	m.initial_velocity_max = 0.8
	m.gravity = Vector3(0, 0.6, 0)
	m.scale_min = 0.4
	m.color_ramp = ramp()
	q.process_material = m
	q.draw_pass_1 = _quad(sz, spark_mat(c, 2.4))
	par.add_child(q)
	return q
static func light(p: Vector3, c: Color, r: float, life: float, e := 3.0) -> void:
	var o := OmniLight3D.new()
	o.light_color = c
	o.omni_range = r
	o.light_energy = e
	o.position = p
	root().add_child(o)
	var t := o.create_tween()
	t.tween_property(o, "light_energy", 0.0, life)
	t.tween_callback(o.queue_free)
static func ring(p: Vector3, c: Color, r0: float, r1: float, life: float, shape := 1) -> MeshInstance3D:  # flat circle on the ground: runes that warn (1), or a wave that runs outward (4)
	var m := MeshInstance3D.new()
	m.mesh = quad()
	var mt := mat(c, shape)
	m.material_override = mt
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.rotation.x = -PI / 2
	m.position = p + Vector3(0, 0.15, 0)
	m.scale = Vector3(r0, r0, 1) * 2
	root().add_child(m)
	var t := m.create_tween()
	t.tween_property(m, "scale", Vector3(r1, r1, 1) * 2, life)
	t.parallel().tween_method(func(v: float) -> void: mt.set_shader_parameter("prog", v), 0.0, 0.8 if shape == 1 else 1.0, life)
	t.tween_callback(m.queue_free)
	return m
static func wave(p: Vector3, c: Color, r: float, life: float) -> void:
	ring(p, c, 0.5, r, life, 4)
	Look.hot(p + Vector3(0, 0.8, 0), r * 0.8, -0.7, life)
static func bolt(a: Vector3, b: Vector3, c: Color, w := 0.16, lit := true) -> void:  # lightning: a white core, a coloured glow and side branches; it jumps once before it dies
	var len_ := a.distance_to(b)
	for go in 2:
		var im := ImmediateMesh.new()
		var P: Array[Vector3] = [a, b]
		var amp := len_ * 0.11
		while P.size() < 34 and len_ / P.size() > 0.22:
			var o: Array[Vector3] = [P[0]]
			for i in range(1, P.size()):
				o.append((P[i - 1] + P[i]) * 0.5 + Vector3(G.rng.randf_range(-1, 1), G.rng.randf_range(-1, 1), G.rng.randf_range(-1, 1)) * amp)
				o.append(P[i])
			P = o
			amp *= 0.52
		var L: Array = [[P, 1.0]]
		for i in mini(4, P.size() / 6):
			var k := G.rng.randi_range(1, P.size() - 2)
			var q: Array[Vector3] = [P[k]]
			var dv := ((b - a).normalized() + Vector3(G.rng.randf_range(-1, 1), G.rng.randf_range(-1, 1), G.rng.randf_range(-1, 1))) * minf(len_ * 0.06, 0.8)
			for j in 5: q.append(q[-1] + dv + Vector3(G.rng.randf_range(-1, 1), G.rng.randf_range(-1, 1), G.rng.randf_range(-1, 1)) * dv.length() * 0.5)
			L.append([q, 0.45])
		var eye := root().get_viewport().get_camera_3d().global_position if root().get_viewport().get_camera_3d() else a + Vector3.BACK
		for lay: Array in [[w * 2.2 + 0.05, 0.9], [w * 0.38 + 0.012, 7.0]]:
			im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
			var cc := (c if lay[1] < 2 else c.lerp(Color.WHITE, 0.7)) * float(lay[1])
			for s: Array in L:
				var Q: Array[Vector3] = s[0]
				for i in range(1, Q.size()):
					var side := (Q[i] - Q[i - 1]).cross(eye - Q[i]).normalized() * float(lay[0]) * float(s[1])
					var v := [[Q[i - 1] - side, 0.0], [Q[i - 1] + side, 1.0], [Q[i] - side, 0.0], [Q[i] - side, 0.0], [Q[i - 1] + side, 1.0], [Q[i] + side, 1.0]]
					for x: Array in v:
						im.surface_set_color(cc)
						im.surface_set_uv(Vector2(x[1], 0.5))
						im.surface_add_vertex(x[0])
			im.surface_end()
		var m := MeshInstance3D.new()
		m.mesh = im
		var mt := StandardMaterial3D.new()
		mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mt.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mt.cull_mode = BaseMaterial3D.CULL_DISABLED
		mt.vertex_color_use_as_albedo = true
		mt.albedo_texture = Shot.dot()
		m.material_override = mt
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root().add_child(m)
		if go == 0: root().get_tree().create_timer(0.08).timeout.connect(m.queue_free)
		else:
			m.visible = false
			var tw := m.create_tween()
			tw.tween_interval(0.08)
			tw.tween_callback(m.show)
			tw.tween_property(mt, "albedo_color:a", 0.0, 0.16)
			tw.tween_callback(m.queue_free)
	if lit:
		light(b, c, 9, 0.25)
		sparks(b, c.lerp(Color.WHITE, 0.4), 8, 5, Vector3.UP, 120)
static func number(p: Vector3, t: String, c: Color, big := false) -> void:
	if not G.cfg.get("numbers", true):
		return
	var l := Label3D.new()
	l.text = t
	l.modulate = c
	l.font = UI.font(true)
	l.font_size = 72 if big else 48
	l.outline_size = 14
	l.pixel_size = 0.006
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.position = p + Vector3(G.rng.randf_range(-0.3, 0.3), 0, G.rng.randf_range(-0.3, 0.3))
	root().add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "position:y", p.y + 1.1, 0.8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.3).set_delay(0.55)
	tw.tween_callback(l.queue_free)
