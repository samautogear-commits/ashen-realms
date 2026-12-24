class_name Fx
# Short-lived visual effects.
static var _q: QuadMesh
static var _puff: QuadMesh
static var _gm: StandardMaterial3D
static func quad() -> QuadMesh:
	if not _q:
		_q = QuadMesh.new()
		_q.size = Vector2.ONE
	return _q
static func mat(c: Color, shape: int) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/fx.gdshader")
	m.set_shader_parameter("tint", c)
	m.set_shader_parameter("shape", shape)
	return m
static func pmat(c: Color, glow: bool) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if glow:
		m.albedo_texture = Shot.dot()
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	return m
static func puff_mesh() -> QuadMesh:
	if not _puff:
		_puff = QuadMesh.new()
		_puff.size = Vector2(1.1, 1.1)
		var m := pmat(Color(0.35, 0.35, 0.36, 0.34), false)
		var im := Image.create(16, 16, false, Image.FORMAT_RGBA8)
		for y in 16:
			for x in 16:
				var d := Vector2(x - 7.5, y - 7.5).length() / 7.5
				im.set_pixel(x, y, Color(1, 1, 1, clampf(1.05 - d, 0, 1) * (0.55 + 0.45 * G.h1(x, y))))
		m.albedo_texture = ImageTexture.create_from_image(im)
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_puff.material = m
	return _puff
static func root() -> Node3D:
	return G.game
static func burst(p: Vector3, c: Color, n := 16, spd := 4.0, sz := 0.09, life := 0.6, grav := -9.0, glow := true) -> void:
	var q := GPUParticles3D.new()
	q.amount = n
	q.lifetime = life
	q.one_shot = true
	q.explosiveness = 0.95
	var m := ParticleProcessMaterial.new()
	m.direction = Vector3.UP
	m.spread = 180
	m.initial_velocity_min = spd * 0.3
	m.initial_velocity_max = spd
	m.gravity = Vector3(0, grav, 0)
	m.scale_min = 0.5
	m.scale_max = 1.4
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	m.emission_sphere_radius = 0.15
	var g := Gradient.new()
	g.set_color(0, Color.WHITE)
	g.set_color(1, Color(1, 1, 1, 0))
	var gt := GradientTexture1D.new()
	gt.gradient = g
	m.color_ramp = gt
	q.process_material = m
	var b := QuadMesh.new()
	b.size = Vector2(sz, sz)
	b.material = pmat(c, glow)
	q.draw_pass_1 = b
	q.position = p
	root().add_child(q)
	q.emitting = true
	root().get_tree().create_timer(life + 0.3).timeout.connect(q.queue_free)
static func trail(par: Node3D, c: Color, sz := 0.22, n := 26) -> GPUParticles3D:
	var q := GPUParticles3D.new()
	q.amount = n
	q.lifetime = 0.5
	var m := ParticleProcessMaterial.new()
	m.spread = 180
	m.initial_velocity_max = 0.8
	m.gravity = Vector3(0, 0.6, 0)
	m.scale_min = 0.4
	var g := Gradient.new()
	g.set_color(0, Color.WHITE)
	g.set_color(1, Color(1, 1, 1, 0))
	var gt := GradientTexture1D.new()
	gt.gradient = g
	m.color_ramp = gt
	q.process_material = m
	var b := QuadMesh.new()
	b.size = Vector2(sz, sz)
	b.material = pmat(c, true)
	q.draw_pass_1 = b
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
static func ring(p: Vector3, c: Color, r0: float, r1: float, life: float) -> MeshInstance3D:  # flat ground circle, used for telegraphs and shockwaves
	var m := MeshInstance3D.new()
	m.mesh = quad()
	var mt := mat(c, 1)
	m.material_override = mt
	m.rotation.x = -PI / 2
	m.position = p + Vector3(0, 0.15, 0)
	m.scale = Vector3(r0, r0, 1) * 2
	root().add_child(m)
	var t := m.create_tween()
	t.tween_property(m, "scale", Vector3(r1, r1, 1) * 2, life)
	t.parallel().tween_method(func(v: float) -> void: mt.set_shader_parameter("prog", v), 0.0, 0.8, life)
	t.tween_callback(m.queue_free)
	return m
static func bolt(a: Vector3, b: Vector3, c: Color, w := 0.16) -> void:
	var g := Geo.new()
	g.set_mat(51, c, 3.0)
	var n := maxi(3, int(a.distance_to(b) / 1.3))
	var pr := a
	for i in n:
		var q := a.lerp(b, float(i + 1) / n)
		if i < n - 1:
			q += Vector3(G.rng.randf_range(-0.5, 0.5), G.rng.randf_range(-0.5, 0.5), G.rng.randf_range(-0.5, 0.5))
		g.tube([[pr, w * 0.5, w * 0.5], [q, w * 0.5, w * 0.5]], 4, false)
		pr = q
	var m := MeshInstance3D.new()
	m.mesh = g.mesh()
	m.material_override = G.world.m_in
	root().add_child(m)
	light(b, c, 9, 0.25)
	root().get_tree().create_timer(0.13).timeout.connect(m.queue_free)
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
