class_name Stage extends SubViewportContainer
# The solid world behind the menus: carved boards, hanging signs, torches and turning items.
# 100 pixels = 1 unit. Whatever lies at depth 0 stays exactly under its button however the camera sways.
const D := 13.0
var vp := SubViewport.new()
var cam := Camera3D.new()
var sun := DirectionalLight3D.new()
var fires: Array = []  # [light, base energy]
var board := Node3D.new()
var board_key := ""
var pics: Array = []  # {c: Control, n: Node3D, m: MeshInstance3D, side, sz, spin, clip}
var signs: Array = []  # {b: Button, n: Node3D, t: MeshInstance3D, s: String, v}
var rig: Rig = null
var rig_c: Control = null
var sway := Vector2.ZERO
var t := 0.0
var rise := 1.0
var still := false  # hotbar: no swaying
var wake := 6  # a still stage is only drawn again when something on it has moved
var nap := 0.0
var beat := randi() % 3
var swing := true  # signs swing in one by one
var zoom := 1.0  # how big the notebook is held
var sketch := 0.0  # how strongly the pencil drawings show
var last_r := Rect2()
func loc(p: Vector2) -> Vector2:  # a place on the screen, on the page as it was laid out
	return size * 0.5 + (p - global_position - size * 0.5) / zoom
static var letters := {}
static var fmat := {}
func _init() -> void:
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(vp)
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.positional_shadow_atlas_size = 1024
	vp.gui_disable_input = true
	var en := Environment.new()
	en.background_mode = Environment.BG_COLOR
	en.background_color = Color(0, 0, 0, 0)
	en.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	en.ambient_light_color = Color(0.72, 0.68, 0.7)
	en.ambient_light_energy = 0.75
	en.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	cam.environment = en
	cam.current = true
	vp.add_child(cam)
	sun.rotation_degrees = Vector3(-38, 28, 0)
	sun.light_color = Color(1, 0.9, 0.76)
	sun.light_energy = 1.5
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 40
	vp.add_child(sun)
	vp.add_child(board)
	vp.add_child(room)
func at(p: Vector2, z := 0.0) -> Vector3:
	return Vector3((p.x - size.x * 0.5) * 0.01, (size.y * 0.5 - p.y) * 0.01, z)
func on(yes: bool) -> void:
	visible = yes
	set_process(yes)
	vp.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE if yes else SubViewport.UPDATE_DISABLED
func clear() -> void:
	for q: Dictionary in pics + signs:
		q.n.queue_free()
	pics.clear()
	signs.clear()
	for q: Rig in fight: q.queue_free()
	fight.clear()
	if is_instance_valid(bolt): bolt.queue_free()
	bolt = null
	fight_c = null
	if is_instance_valid(rig):
		rig.queue_free()
	rig = null
	rig_c = null
# ---------- what stands on it ----------
func pic(c: Control, i: Dictionary, sz := 0.0, side := "mid", orb := Color.TRANSPARENT) -> void:
	var n := Node3D.new()
	var m := MeshInstance3D.new()
	m.mesh = Icon3.orb(orb) if orb.a > 0 else Icon3.mesh(i)
	m.material_override = G.world.m_in
	var b := Icon3.rest(i) if orb.a <= 0 else Basis.IDENTITY
	var bx := Transform3D(b, Vector3.ZERO) * m.mesh.get_aabb()
	var k := 1.0 / maxf(0.01, maxf(bx.size.x, bx.size.y))
	m.transform = Transform3D(b.scaled(Vector3.ONE * k), -bx.get_center() * k)
	n.add_child(m)
	vp.add_child(n)
	n.visible = false
	var cl: Node = c.get_parent()
	while cl and not cl is ScrollContainer:
		cl = cl.get_parent()
	pics.append({"c": c, "n": n, "side": side, "sz": sz, "a": G.h1(pics.size(), 5) * TAU, "clip": cl, "up": Icon3.upright(i), "h": 0.0})
func sign_(b: Button) -> void:  # a wooden plank that swings out when the mouse is over it
	var cl: Node = b.get_parent()
	while cl and not cl is ScrollContainer:
		cl = cl.get_parent()
	var n := Node3D.new()
	vp.add_child(n)
	n.visible = false
	signs.append({"b": b, "n": n, "s": "", "sz": Vector2.ZERO, "h": 0.0, "v": 0.0, "r": 0.0, "born": t + minf(signs.size() * 0.02, 0.3) if not cover and swing else -9.0, "t": null, "clip": cl})  # in the book they are simply on the page
func hero(c: Control, look: Dictionary, eq: Dictionary) -> void:
	if is_instance_valid(rig):
		rig.queue_free()
	rig = Rig.new()
	vp.add_child(rig)
	rig.build(look, eq)
	rig_c = c
static func text(s: String, sz: int, gold := true, bold := true, wide := 0.0, left := false) -> TextMesh:
	if letters.size() > 900: letters.clear()
	var k := "%s|%d|%s|%.2f|%s" % [s, sz, bold, wide, left]
	if not letters.has(k):
		var m := TextMesh.new()
		m.font = UI.font(bold)
		m.font_size = sz * 2
		m.pixel_size = 0.005
		m.depth = clampf(sz * 0.0022, 0.03, 0.22)
		m.curve_step = 1.0
		if wide > 0:  # long answers go on to the next line
			m.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			m.width = wide / 0.005
		if left: m.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		m.text = s
		letters[k] = m
	return letters[k]
static func paint(c: Color) -> StandardMaterial3D:
	var k := c.to_html()
	if not fmat.has(k):
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.metallic = 0.35
		m.metallic_specular = 0.7
		m.roughness = 0.32
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = 0.1
		fmat[k] = m
	return fmat[k]
func _mi(g: Geo, par: Node3D) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = g.mesh()
	m.material_override = G.world.m_in
	par.add_child(m)
	return m
static func _chain(g: Geo, a: Vector3, h: float) -> void:
	g.set_mat(30, Color(0.5, 0.48, 0.46), 0, 0.3)
	for i in int(h / 0.15):
		var p := a + Vector3(0, 0.075 + i * 0.15, 0)
		if i % 2:
			g.box(p, Vector3(0.03, 0.2, 0.09))
		else:
			g.box(p + Vector3(0.04, 0, 0), Vector3(0.028, 0.2, 0.03))
			g.box(p - Vector3(0.04, 0, 0), Vector3(0.028, 0.2, 0.03))
# ---------- the big board ----------
var room := Node3D.new()  # the hall behind the board
func hall() -> void:  # a great hall of stone: windows, columns, banners, torches
	var W := size.x * 0.01
	var H := size.y * 0.01
	var fl := -H * 0.5 - 0.5
	var g := Geo.new()
	g.solid = false
	g.set_mat(16, Color(0.5, 0.47, 0.45), 0, 2.2)
	g.box(Vector3(0, 0, -8.2), Vector3(W * 1.9, H * 2.0, 0.4))
	for s: float in [-1.0, 1.0]: g.box(Vector3(s * (W * 0.5 + 1.7), 0, -4), Vector3(0.4, H * 2.0, 9))
	g.set_mat(9, Color(0.5, 0.47, 0.45), 0, 2.4)
	g.box(Vector3(0, fl - 0.1, -4), Vector3(W * 1.9, 0.2, 9))
	g.set_mat(44, Color(0.55, 0.1, 0.09), 0, 1.6)
	g.quad(Vector3(-1.6, fl + 0.02, 0), Vector3(3.2, 0, 0), Vector3(0, 0, -8))
	g.set_mat(26, Color(0.55, 0.45, 0.38), 0, 1.4)
	for i in 4: g.box(Vector3(0, H * 0.5 + 0.55, -1.0 - i * 2.1), Vector3(W * 1.9, 0.45, 0.4), Basis.IDENTITY, true)
	for s: float in [-1.0, 1.0]:
		for i in 3:
			var x := s * (W * 0.5 + 0.35)
			g.xf = Transform3D(Basis.IDENTITY, Vector3(x, fl, -1.6 - i * 2.6))
			Kit.pillar(g, H + 1.3, 0.34, 16)
		for i in 2:  # tall windows with the evening behind them
			var x := s * (W * (0.24 + i * 0.3))
			g.xf = Transform3D(Basis.IDENTITY, Vector3(x, -0.4, -7.96))
			g.set_mat(16, Color(0.75, 0.72, 0.68), 0, 1.2)
			g.box(Vector3(0, 0, 0), Vector3(1.9, H * 0.8, 0.12))
			g.set_mat(21, Color(0.55, 0.72, 1.1), -1.3, 1.3)
			g.quad(Vector3(-0.7, -H * 0.36, 0.08), Vector3(1.4, 0, 0), Vector3(0, H * 0.62, 0))
			g.tri(Vector3(-0.7, H * 0.26, 0.08), Vector3(0, H * 0.37, 0.08), Vector3(0.7, H * 0.26, 0.08))
			g.set_mat(16, Color(0.6, 0.57, 0.54), 0, 1.0)
			g.box(Vector3(0, -H * 0.02, 0.12), Vector3(0.1, H * 0.72, 0.1))
		g.xf = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 1.5), Vector3(s * W * 0.39, H * 0.42, -7.7))
		Kit.banner(g, Color(0.55, 0.09, 0.08), 2.8)
	g.xf = Transform3D.IDENTITY
	_mi(g, room)
	for s: float in [-1.0, 1.0]:
		var tg := Geo.new()
		tg.solid = false
		Kit.torch(tg)
		var tm := _mi(tg, room)
		tm.position = Vector3(s * (W * 0.5 + 0.2), 0.8, -1.2)
		tm.scale = Vector3.ONE * 1.7
		_glow(tm.position + Vector3(-s * 0.5, 0.6, 0.9), 3.0, room)
		_glow(Vector3(s * W * 0.32, 0.5, -5.6), 3.4, room)
static var paper_shader: Shader = null
var leaves: Array = []  # the sheets of the page that is up

func _leaf(ctr: Vector3, w: float, h: float, seed_: float, age := 0.0, ink := 1.0) -> MeshInstance3D:
	if paper_shader == null: paper_shader = load("res://shaders/paper.gdshader")
	var m := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.orientation = PlaneMesh.FACE_Z
	pm.size = Vector2(w, h)
	pm.subdivide_width = 40
	pm.subdivide_depth = 31
	m.mesh = pm
	var sm := ShaderMaterial.new()
	sm.shader = paper_shader
	for a: Array in [["half_size", Vector2(w, h) * 0.5], ["seed", seed_], ["age", age], ["ink", ink], ["sketch", sketch * ink]]: sm.set_shader_parameter(a[0], a[1])
	m.material_override = sm
	m.position = ctr
	m.extra_cull_margin = 8.0
	board.add_child(m)
	return m
func _limb(g: Geo, a: Vector3, b: Vector3, r0: float, r1: float) -> void:  # a rounded piece of an arm or a finger
	var y := (b - a).normalized()
	var x := y.cross(Vector3.BACK).normalized()
	g.xf = Transform3D(Basis(x, y, x.cross(y)), a)
	g.cyl(Vector3.ZERO, r0, r1, a.distance_to(b), 12, false)
	g.xf = Transform3D.IDENTITY
	g.ball(a, Vector3.ONE * r0, 12, 8)
	g.ball(b, Vector3.ONE * r1, 12, 8)
func _hand(at_: Vector3, s: float) -> MeshInstance3D:  # your own hand, holding the page at its edge: the thumb in front, the fingers behind. s = 1 right, -1 left
	var skin: Array = [36, Color(0.85, 0.65, 0.52), 0, ""]
	var cloth: Array = [32, Color(0.62, 0.56, 0.46), 0, ""]
	if G.player and is_instance_valid(G.player.rig):
		skin = G.player.rig._skin("hands")
		cloth = G.player.rig._skin("chest")
	if cloth[0] == skin[0]: cloth = [32, Color(0.36, 0.25, 0.17), 0, ""]
	var g := Geo.new()
	g.solid = false
	# the very hand the body has: the palm towards you, the fingers behind the book, the thumb on the page
	Human.data()
	var H: Dictionary = Human.D.hand
	var K := 7.6
	var F := Vector3(-0.76, 0.65, 0.0).normalized()
	var B := Basis(Vector3(0, 0, -1), -F, Vector3(0, 0, -1).cross(-F))  # where outwards, up and back of the hanging hand go
	var c := Vector3(0.2215, 0.865, -0.008)
	var M := Transform3D(B.scaled(Vector3.ONE * K), Vector3.ZERO) * Transform3D(Basis.IDENTITY, -c)
	var side := func(q: Vector3) -> Vector3: return Vector3(q.x * s, q.y, q.z)
	g.rest = M.affine_inverse() * Transform3D(Basis.from_scale(Vector3(s, 1, 1)), Vector3.ZERO)
	g.worn(5)
	g.set_mat(skin[0], skin[1], 0, 0.6)
	var P: PackedVector3Array = H.P
	var N: PackedVector3Array = H.N
	for i in P.size():
		var q := P[i]
		var n := N[i]
		q.z = maxf(q.z, -0.036 + (q.z + 0.036) * 0.3)  # the thumb is made new below, bent round to the front
		q.x = lerpf(q.x, 0.236 + (q.x - 0.21) * 0.35, smoothstep(0.875, 0.80, P[i].y))  # the fingers lie flat behind the back cover
		g._vert(side.call(M * q), side.call(B * n), Vector2(P[i].z, -P[i].y) / 0.6)
	var ht: PackedInt32Array = H.T
	for i in range(0, ht.size(), 3): g._tri(ht[i], ht[i + (1 if s > 0 else 2)], ht[i + (2 if s > 0 else 1)])
	var th := [M * Vector3(0.216, 0.893, -0.018), Vector3(-0.02, 0.17, 0.24), Vector3(-0.21, 0.29, 0.30), Vector3(-0.40, 0.34, 0.27)]
	for i in 3: _limb(g, side.call(th[i]), side.call(th[i + 1]), [0.155, 0.112, 0.092][i], [0.112, 0.092, 0.074][i])
	g.ball(side.call(th[2] + Vector3(0.02, 0.0, 0.03)), Vector3(0.098, 0.092, 0.075), 12, 8)  # its joint
	g.set_mat(skin[0], (skin[1] as Color).lerp(Color(1.0, 0.86, 0.80), 0.4), 0.05, 0.6)
	g.xf = Transform3D(Basis(Vector3.BACK, s * 1.32), side.call(th[3] + Vector3(-0.005, 0.012, 0.058)))
	g.ball(Vector3.ZERO, Vector3(0.046, 0.066, 0.022), 12, 6)  # and its nail
	g.xf = Transform3D.IDENTITY
	g.worn(1)
	g.set_mat(cloth[0], cloth[1], 0, 0.7)
	var a0: Vector3 = side.call(M * Vector3(0.2215, 0.946, -0.004))
	var a1: Vector3 = side.call(M * Vector3(0.2215, 0.946, -0.004) - F * 6.0 + Vector3(0, -2.4, 0.2))
	for i in 14:  # a sleeve in folds
		var u := i / 14.0
		_limb(g, a0.lerp(a1, u), a0.lerp(a1, u + 0.075), 0.255 + u * 0.36 + (0.022 if i % 2 else 0.0), 0.262 + u * 0.36 + (0.0 if i % 2 else 0.026))
	g.worn(8)
	var ad := (a1 - a0).normalized()
	g.set_mat(33, Color(0.34, 0.19, 0.10), 0, 0.35)  # a bracer: leather, two straps with brass buckles, a trim of thread
	_limb(g, a0 + ad * 0.12, a0 + ad * 1.25, 0.300, 0.375)
	for i in 3:
		var u: float = [0.16, 0.62, 1.12][i]
		var r: float = 0.300 + u * 0.066
		g.set_mat(33, Color(0.16, 0.085, 0.045), 0, 0.3)
		g.xf = Transform3D(Basis(Quaternion(Vector3.UP, ad)), a0 + ad * u)
		g.tube([[Vector3(0, -0.055, 0), r + 0.02, r + 0.02], [Vector3(0, 0.055, 0), r + 0.026, r + 0.026]], 22, false)
		g.set_mat(31, Color(1.0, 0.78, 0.42), 0.02, 0.4)
		for e: float in [-1.0, 1.0]:
			g.box(Vector3(e * 0.06, 0, r + 0.03), Vector3(0.022, 0.15, 0.03))
			g.box(Vector3(0, e * 0.066, r + 0.03), Vector3(0.14, 0.022, 0.03))
		g.box(Vector3(0.015, 0, r + 0.04), Vector3(0.10, 0.016, 0.02))
	g.set_mat(32, Color(0.85, 0.74, 0.52), 0, 0.3)
	for k in 9:
		g.xf = Transform3D(Basis(Quaternion(Vector3.UP, ad)), a0 + ad * (0.27 + (k % 9) * 0.095))
		var r: float = 0.300 + (0.27 + k * 0.095) * 0.066
		for e: float in [-0.5, 0.5]: g.box(Vector3(sin(e) * r, 0, cos(e) * r), Vector3(0.018, 0.055, 0.018), Basis(Vector3.UP, e))
	g.xf = Transform3D.IDENTITY
	var m := _mi(g, board)
	m.position = at_
	return m
var cover: Node3D = null
var mine: MeshInstance3D = null
var mine_at := Vector3.ZERO
var other: MeshInstance3D = null  # the left hand, which comes to take the cover as it falls open
func page(r: Rect2) -> void:  # your own old notebook: Escape and the pack open it, and nothing else does
	var c := at(r.get_center())
	var ex := clampf(minf(r.position.x, size.x - r.end.x) * 0.01 + 0.02, 0.12, 0.42)
	var ey := clampf(minf(r.position.y, size.y - r.end.y) * 0.01 + 0.02, 0.12, 0.36)
	var w := r.size.x * 0.01 + ex * 2.0
	var h := r.size.y * 0.01 + ey * 2.0
	spread = w * 0.5
	var pw := w * 0.5  # one page; the book lies open with the fold in the middle
	var rc := Vector3(c.x + pw * 0.5, c.y, 0)
	var L := c.x
	var T := c.y + h * 0.5
	leaves.clear()
	var sd := fposmod(r.size.x * 0.013 + r.size.y * 0.007, 9.0)
	for i in 3:  # the pages under it stick out a little
		var q := _leaf(Vector3(rc.x + [0.0, 0.05, 0.02][i], c.y + [0.0, -0.05, 0.03][i], -0.15 - i * 0.05), pw, h, sd + i * 2.3, i * 0.45, 1.0 if i == 0 else 0.0)
		q.rotation.z = [0.0, -0.008, 0.009][i]
		(q.material_override as ShaderMaterial).set_shader_parameter("gutter", 1.0)
		leaves.append(q)
	var g := Geo.new()
	g.solid = false
	g.set_mat(33, Color(0.27, 0.15, 0.08), 0, 0.8)  # the leather back
	g.box(Vector3(L, c.y, -0.42), Vector3(0.62, h * 1.02, 0.16))
	g.set_mat(32, Color(0.86, 0.78, 0.6), 0, 0.4)  # the thread the pages are sewn with, deep in the fold
	for i in 7:
		var y := c.y + (i - 3) * h * 0.13
		_limb(g, Vector3(L, y - 0.19, -0.232), Vector3(L, y + 0.19, -0.232), 0.012, 0.012)
	g.set_mat(44, Color(0.55, 0.07, 0.06), 0, 0.8)  # a ribbon to keep the place
	var rx := c.x + w * 0.36
	g.box(Vector3(rx, T + 0.02, -0.10), Vector3(0.17, 0.34, 0.02))
	g.box(Vector3(rx + 0.02, c.y - h * 0.5 - 0.12, -0.33), Vector3(0.17, 0.5, 0.02), Basis(Vector3.BACK, 0.08))
	if ex > 0.2:  # red wax with a crown pressed into it
		var s := Vector3(c.x + w * 0.5 - 0.20, T - 0.20, -0.08)
		g.set_mat(30, Color(0.62, 0.05, 0.04), 0.12, 0.8)
		g.ball(s, Vector3(0.215, 0.205, 0.05), 18, 6)
		for i in 7: g.ball(s + Vector3(cos(i * 0.9), sin(i * 0.9), 0) * (0.17 + G.h1(i, 3) * 0.05), Vector3(0.07, 0.06, 0.045), 9, 5)
		g.set_mat(30, Color(0.40, 0.025, 0.02), 0.12, 0.8)
		g.cyl(s + Vector3(0, -0.055, 0.045), 0.0, 0.0, 0.01, 6)
		g.box(s + Vector3(0, -0.055, 0.05), Vector3(0.17, 0.035, 0.03))
		for x: float in [-0.065, 0.0, 0.065]: g.box(s + Vector3(x, 0.012, 0.05), Vector3(0.028, 0.10 + (0.03 if x == 0.0 else 0.0), 0.03))
	_mi(g, board)
	cover = Node3D.new()  # the leather cover, hinged on the left
	cover.position = Vector3(L, c.y, -0.12)
	board.add_child(cover)
	w = pw
	var cg := Geo.new()
	cg.solid = false
	cg.set_mat(33, Color(0.30, 0.125, 0.05), 0, 2.6)
	cg.box(Vector3(w * 0.5, 0, 0.17), Vector3(w + 0.06, h + 0.06, 0.07))
	cg.set_mat(31, Color(1.0, 0.76, 0.38), 0.03, 0.6)
	for s: float in [-1.0, 1.0]:
		cg.box(Vector3(w * 0.5, s * (h * 0.5 - 0.22), 0.212), Vector3(w - 0.4, 0.035, 0.02))
		cg.box(Vector3(w * 0.5 + s * (w * 0.5 - 0.22), 0, 0.212), Vector3(0.035, h - 0.4, 0.02))
		for x: float in [0.10, w - 0.10]: cg.box(Vector3(x, s * (h * 0.5 - 0.10), 0.19), Vector3(0.34, 0.34, 0.07))
	cg.box(Vector3(w * 0.5, 0, 0.212), Vector3(1.0, 1.0, 0.02), Basis(Vector3.BACK, PI / 4))
	cg.set_mat(44, Color(0.5, 0.06, 0.05), 0, 0.8)
	cg.box(Vector3(w * 0.5, 0, 0.224), Vector3(0.78, 0.78, 0.02), Basis(Vector3.BACK, PI / 4))
	_mi(cg, cover)
	var lining := _leaf(Vector3.ZERO, w - 0.08, h - 0.08, sd + 5.1, 0.55)
	(lining.material_override as ShaderMaterial).set_shader_parameter("gutter", -1.0)
	leaves.append(lining)
	lining.get_parent().remove_child(lining)
	cover.add_child(lining)
	lining.position = Vector3(w * 0.5, 0, 0.05)
	lining.rotation.y = PI
	var y := c.y - h * 0.5 + 2.1
	mine_at = Vector3(c.x + pw + 0.02, y, -0.20)
	mine = _hand(mine_at, 1.0)
	other_at = Vector3(c.x - pw - 0.02, y - 0.15, -0.24)
	other = _hand(other_at, -1.0)
	_trim(rc, pw, h)
	for s: float in [-1.0, 1.0]: _glow(Vector3(c.x + s * (pw - 0.3), c.y + h * 0.40, 2.6), 0.7)
var other_at := Vector3.ZERO
var page_zoom := 1.0
func _trim(c: Vector3, w: float, h: float) -> void:  # the back cover, the thick block of pages, brass corners, a strap and a quill
	var g := Geo.new()
	g.solid = false
	var R := c.x + w * 0.5
	var T := c.y + h * 0.5
	var B := c.y - h * 0.5
	for i in 5:
		g.set_mat(32, Color(0.80, 0.70, 0.50) * (0.95 - 0.13 * (i % 2)), 0, 0.9)
		g.box(Vector3(c.x + 0.03 + i * 0.006, c.y - 0.03 - i * 0.004, -0.31 - i * 0.022), Vector3(w + 0.03, h + 0.02, 0.018))
	g.set_mat(33, Color(0.30, 0.125, 0.05), 0, 2.2)
	g.box(Vector3(c.x + 0.05, c.y - 0.02, -0.47), Vector3(w + 0.30, h + 0.24, 0.07))
	g.set_mat(32, Color(0.80, 0.62, 0.34), 0, 0.3)  # stitched all round
	for i in int(h / 0.16): g.box(Vector3(R + 0.145, B - 0.05 + i * 0.16, -0.425), Vector3(0.018, 0.09, 0.02))
	for i in int(w / 0.16):
		for y: float in [T + 0.068, B - 0.105]: g.box(Vector3(c.x - w * 0.5 + i * 0.16, y, -0.425), Vector3(0.09, 0.018, 0.02))
	g.set_mat(31, Color(1.0, 0.76, 0.38), 0.03, 0.5)
	for s: float in [-1.0, 1.0]:
		var y := (T + 0.03 if s > 0 else B - 0.07)
		g.box(Vector3(R + 0.10, y - s * 0.10, -0.43), Vector3(0.24, 0.36, 0.08), Basis.IDENTITY, true)
		g.box(Vector3(R - 0.02, y, -0.43), Vector3(0.44, 0.18, 0.08), Basis.IDENTITY, true)
		g.ball(Vector3(R + 0.10, y, -0.38), Vector3(0.05, 0.05, 0.035), 10, 6)
	_mi(g, board)
	var q := Geo.new()  # a quill, stuck between the pages
	q.solid = false
	var a := Vector3(R - 1.5, T - 0.22, -0.02)
	var b := Vector3(R - 0.42, T + 0.42, 0.10)
	q.set_mat(34, Color(0.95, 0.9, 0.8), 0, 0.4)
	_limb(q, a, b, 0.016, 0.010)
	var d := (b - a).normalized()
	var n := Vector3(-d.y, d.x, 0)
	for i in 34:
		var u := 0.24 + i / 34.0 * 0.76
		var l := 0.17 * sin(pow((u - 0.24) / 0.76, 0.6) * PI * 0.86 + 0.25) * (0.86 + 0.2 * G.h1(i, 7))
		for s: float in [-1.0, 1.0]:
			q.set_mat(32, Color(0.82, 0.80, 0.76) * (0.82 + 0.18 * G.h1(i, int(s) + 3)) if u < 0.8 else Color(0.35, 0.30, 0.30), 0, 0.5)
			_limb(q, a.lerp(b, u), a.lerp(b, u) + (n * s * l + d * l * 0.95), 0.011, 0.003)
	_mi(q, board)
var spread := 6.0  # how wide one page is
func edge() -> float:  # while the book falls open, only what lies right of this line can be seen
	if not is_instance_valid(cover) or rise >= 1.0: return -INF
	if rise < 0.5: return INF
	var a := smoothstep(0.5, 1.0, rise) * PI
	return size.x * 0.5 + cos(a) * spread * 100.0 * D / (D - sin(a) * spread)
var fight: Array = []  # a knight and a wizard, small as chessmen, who settle it on the page
var fight_c: Control = null
var bolt: MeshInstance3D = null
func duel(c: Control) -> void:
	fight_c = c
	for i in 2:
		var r := Rig.new()
		vp.add_child(r)
		if i == 0: r.build({"bulk": 1.1}, {"chest": Items.armor("chest", "Steel"), "legs": Items.armor("legs", "Steel"), "feet": Items.armor("feet", "Steel"), "hands": Items.armor("hands", "Steel"), "head": Items.armor("head", "Steel"), "weapon": Items.weapon("sword", "Steel"), "shield": {"m": "Steel", "q": 2}, "cape": Color(0.55, 0.06, 0.06)})
		else: r.build({"robe": true, "beard": 14, "hair": Color(0.85, 0.85, 0.88), "bulk": 0.92, "style": 5}, {"chest": Items.armor("chest", "Cloth"), "feet": Items.armor("feet", "Cloth"), "weapon": Items.weapon("staff", "Iron") if "staff" in Items.WT else null, "cape": Color(0.16, 0.12, 0.42)})
		r.combat = true
		fight.append(r)
	bolt = MeshInstance3D.new()
	bolt.mesh = Icon3.orb(Color(0.35, 0.6, 1.0))
	bolt.material_override = G.world.m_in
	vp.add_child(bolt)
	var l := OmniLight3D.new()
	l.light_color = Color(0.4, 0.65, 1.0)
	l.omni_range = 2.6
	l.light_energy = 2.5
	bolt.add_child(l)
func _duel(dt: float) -> void:
	var on_ := is_instance_valid(fight_c) and fight_c.is_visible_in_tree()
	var r := Rect2(loc(fight_c.global_position), fight_c.size) if on_ else Rect2()
	if on_ and r.position.x < edge(): on_ = false
	for q: Rig in fight: q.visible = on_
	bolt.visible = false
	if not on_: return
	var k := minf(r.size.y * 0.01 / 2.5, 1.35)
	var u := fposmod(t, 6.4)
	var was := fposmod(t - dt, 6.4)
	var hit := func(x: float) -> bool: return was < x and u >= x
	var kn: Rig = fight[0]
	var wz: Rig = fight[1]
	var gap := 1.55 - 0.62 * smoothstep(2.2, 3.2, u) + 0.62 * smoothstep(4.9, 6.0, u)
	var mid := at(Vector2(r.get_center().x, r.end.y), 0.75)
	kn.position = mid + Vector3(-gap, 0, 0)
	wz.position = mid + Vector3(1.35 + 0.25 * smoothstep(4.0, 4.4, u) * smoothstep(6.0, 5.2, u), 0, 0)
	kn.rotation.y = -PI * 0.5 - 0.35
	wz.rotation.y = PI * 0.5 + 0.35
	kn.speed = 1.6 if (u > 2.2 and u < 3.2) or u > 4.9 and u < 6.0 else 0.0
	if hit.call(0.5) or hit.call(1.6): wz.play("cast", 0.7)
	kn.block = u > 0.6 and u < 2.3
	if hit.call(3.2): kn.play("slash1", 0.6)
	if hit.call(3.9): kn.play("slash2", 0.6)
	if hit.call(3.5) or hit.call(4.2): wz.play("stagger", 0.5)
	if hit.call(4.8): wz.play("cast", 0.7)
	if hit.call(5.35): kn.play("stagger", 0.6)
	for s: float in [0.8, 1.9, 5.1]:
		var f := (u - s) / 0.32
		if f > 0 and f < 1:
			bolt.visible = true
			bolt.position = (wz.position + Vector3(-0.35, 1.3, 0.1) * k).lerp(kn.position + Vector3(0.25, 1.25, 0.1) * k, f)
			bolt.scale = Vector3.ONE * (0.22 + 0.05 * sin(t * 60)) * k
	for q: Rig in fight:
		q.scale = Vector3.ONE * k
		q.tick(dt)
func panel(r: Rect2, style: String, deep := false, book := false) -> void:
	last_r = r
	var k := "%s%s%s%s%s%.2f%.2f" % [r, style, size, deep, book, sketch if book else 0.0, zoom]
	if k == board_key and board.get_child_count() > 0:
		return
	var fresh := board_key == "" or not visible
	board_key = k
	if not fresh and book and is_instance_valid(cover) and leaves.size() == 4 and is_instance_valid(leaves[0]) and zoom == page_zoom:  # the same book: only what is drawn on the pages changes
		for i: int in [0, 3]: (leaves[i].material_override as ShaderMaterial).set_shader_parameter("sketch", sketch)
		return
	page_zoom = zoom
	for c in board.get_children() + room.get_children():
		c.queue_free()
	fires.clear()
	leaves.clear()
	cover = null
	other = null
	if style == "none":
		return
	if book:
		page(r)
		if fresh: rise = 0.0
		return
	var c := at(r.get_center())
	var w := r.size.x * 0.01
	var h := r.size.y * 0.01
	var g := Geo.new()
	g.solid = false
	var L := c.x - w * 0.5
	var B := c.y - h * 0.5
	var rows := maxi(3, int(h / 0.62)) if not deep and style != "leather" else 0  # the big pages are dark glass, with the world behind them
	for j in rows:
		var n := maxi(2, int(w / 1.3))
		var off := 0.5 if j % 2 else 0.0
		for i in range(0 if off == 0 else -1, n):
			var x0 := maxf(L, L + (i + off) * w / n)
			var x1 := minf(L + w, L + (i + off + 1) * w / n)
			if x1 - x0 < 0.05: continue
			var q := G.h1(i * 31 + j, 31)
			g.set_mat(16, Color(0.165, 0.155, 0.16) * (0.82 + q * 0.36), 0, 3.4)
			g.box(Vector3((x0 + x1) * 0.5, B + (j + 0.5) * h / rows, -0.22 - q * 0.05), Vector3(x1 - x0 - 0.03, h / rows - 0.03, 0.14))
	if style == "paper":
		g.set_mat(32, Color(1.15, 0.98, 0.74), 0.04, 2.5)
		g.box(Vector3(c.x, c.y, -0.09), Vector3(w - 0.06, h - 0.06, 0.02))
	# two columns carry a lintel with battlements
	var T := 0.26
	var stone := Color(0.72, 0.68, 0.64)
	for s: float in [-1.0, 1.0]:
		var x := c.x + s * (w + T) * 0.5
		g.set_mat(16, stone, 0, 1.3)
		g.cyl(Vector3(x, B - T * 0.4, 0), T * 0.62, T * 0.55, h + T * 0.8, 10, false)
		for y: float in [B - T * 0.5, c.y + h * 0.5 + T * 0.5]:
			g.box(Vector3(x, y, 0), Vector3(T * 2.0, T * 1.1, 0.56), Basis.IDENTITY, true)
			g.set_mat(31, Color(1.15, 0.92, 0.5), 0.05, 0.6)
			g.box(Vector3(x, y - signf(y - c.y) * T * 0.62, 0), Vector3(T * 1.75, 0.045, 0.46), Basis.IDENTITY, true)
			g.set_mat(16, stone, 0, 1.3)
		g.box(Vector3(c.x, c.y + s * (h + T) * 0.5, 0.0), Vector3(w, T, 0.4), Basis.IDENTITY, true)
		g.set_mat(31, Color(1.15, 0.92, 0.5), 0.05, 0.6)
		g.box(Vector3(c.x + s * w * 0.5, c.y, 0.05), Vector3(0.03, h, 0.08))
		g.box(Vector3(c.x, c.y + s * h * 0.5, 0.05), Vector3(w, 0.03, 0.08), Basis.IDENTITY, true)
		var p := Vector3(x, c.y + s * 0.0, 0)
		for y: float in [B - T * 0.5, c.y + h * 0.5 + T * 0.5]:  # a boss of gold on every capital
			g.ball(Vector3(p.x, y, 0.3), Vector3(0.09, 0.09, 0.05), 10, 6)
	var top := c.y + h * 0.5 + T
	var ceil_y := size.y * 0.005
	if ceil_y - top > 0.02 and style != "paper":
		g.set_mat(16, stone * 0.92, 0, 1.0)
		var m := int(w / 0.62)
		for i in m:
			if absf(i - (m - 1) * 0.5) * w / m < 1.0: continue
			g.box(Vector3(L + (i + 0.5) * w / m, top + 0.11, 0), Vector3(w / m * 0.55, 0.26, 0.38), Basis.IDENTITY, true)
	_mi(g, board)
	if ceil_y - top > 0.28 and w > 5 and style != "paper":
		var sh := MeshInstance3D.new()
		sh.mesh = Gear.shield({"m": "Steel", "q": 3})
		sh.material_override = G.world.m_in
		sh.position = Vector3(c.x, top + 0.02, 0.36)
		sh.rotation.y = PI / 2
		sh.scale = Vector3.ONE * 1.15
		board.add_child(sh)
		for s: float in [-1.0, 1.0]:
			var sw := MeshInstance3D.new()
			sw.mesh = Gear.weapon({"t": "greatsword", "m": "Steel", "q": 3, "e": {}})
			sw.material_override = G.world.m_in
			sw.basis = (Basis(Vector3.BACK, s * 1.28) * Basis(Vector3.RIGHT, PI / 2)).scaled(Vector3.ONE * 1.05)
			sw.position = Vector3(c.x + s * 0.62, top - 0.17, 0.3)
			board.add_child(sw)
	var side := minf(r.position.x, size.x - r.end.x) * 0.01
	for s: float in [-1.0, 1.0]:
		if side > 0.95:  # a long banner hangs beside it
			var bg := Geo.new()
			bg.solid = false
			Kit.banner(bg, Color(0.6, 0.1, 0.09), minf(h * 0.6, 4.2))
			var bm := _mi(bg, board)
			bm.position = Vector3(c.x + s * (w * 0.5 + 0.82), c.y + h * 0.36, 0.02)
			bm.scale = Vector3(0.72, 1, 1)
		_glow(Vector3(c.x + s * (w * 0.5 - 0.5), c.y + h * 0.36, 1.9), 2.6)
	if fresh:
		rise = 0.0
func _glow(p: Vector3, e: float, par: Node3D = null) -> void:
	var l := OmniLight3D.new()
	l.position = p
	l.light_color = Color(1, 0.6, 0.26)
	l.omni_range = 7
	l.omni_attenuation = 1.2
	(par if par else board).add_child(l)
	fires.append([l, e])
func title(p: Vector2, s := 1.0) -> void:  # the name of the game, in gilded letters between two chains
	for q: Array in [["DRAKVARN", 150, 0.85]]:
		var m := MeshInstance3D.new()
		m.mesh = text(q[0], q[1])
		m.material_override = paint(Color(0.95, 0.62, 0.2))
		m.position = at(p, 0.1) + Vector3(0, -q[2] * s, 0)
		m.scale = Vector3.ONE * s
		board.add_child(m)
	_glow(at(p, 2.2) + Vector3(-1.8, 0.9, 0), 2.2)
	_glow(at(p, 2.0) + Vector3(2.0, -1.8, 0), 1.6)
# ---------- every frame ----------
func _process(dt: float) -> void:
	if still:
		nap += dt
		beat = (beat + 1) % 3
		if not is_visible_in_tree(): return
		if wake <= 0 and rise >= 1.0 and (beat > 0 or pics.is_empty()):
			if vp.render_target_update_mode != SubViewport.UPDATE_ONCE: vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
			return
		wake -= 1
		dt = nap
		nap = 0.0
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	dt = minf(dt, 0.1 if still else 0.05)
	t += dt
	var H := size.y * 0.01
	if H <= 0.1:
		return
	var mo := size * 0.5 + (get_local_mouse_position() - size * 0.5) / zoom
	var want := Vector2.ZERO if still else Vector2(clampf(mo.x / size.x - 0.5, -0.5, 0.5) * 3.4 + sin(t * 0.5) * 0.18, clampf(0.5 - mo.y / size.y, -0.5, 0.5) * 2.0 + cos(t * 0.37) * 0.12)
	sway = sway.lerp(want, 1.0 - exp(-dt * 4))
	cam.position = Vector3(sway.x, sway.y, D)
	cam.set_frustum(H / D / zoom, -sway / D, 1.0, 40.0)
	for i in fires.size():
		var f: Array = fires[i]
		if is_instance_valid(f[0]):
			f[0].light_energy = f[1] * (0.85 + 0.15 * sin(t * 11 + i * 2) * sin(t * 7.3 + i) + 0.08 * sin(t * 23 + i))
	if is_instance_valid(cover):  # the closed book comes in from the right, then falls open
		rise = minf(1.0, rise + dt * 1.15)
		var u := 1.0 - smoothstep(0.0, 0.5, rise)
		board.position = Vector3(u * size.x * 0.0125, -u * 1.6, u * 0.6)
		board.rotation = Vector3(0, -u * 0.5, -u * 0.35)
		cover.rotation.y = -smoothstep(0.5, 1.0, rise) * PI
		if is_instance_valid(other): other.position = other_at + Vector3(-1.0, -1.6, 0) * 2.6 * (1.0 - smoothstep(0.55, 1.0, rise))
	else:
		rise = minf(1.0, rise + dt * 3.2)
		var u := 1.0 - rise
		board.position = Vector3(0, u * u * 1.4, -u * 2.5)
		board.rotation = Vector3(-u * u * 0.5, 0, 0)
	if not fight.is_empty(): _duel(dt)
	for q: Dictionary in pics:
		_pic(q, dt, mo)
	for q: Dictionary in signs:
		_sign(q, dt, mo)
	if is_instance_valid(rig): rig.visible = is_instance_valid(rig_c) and loc(rig_c.global_position).x > edge()
	if is_instance_valid(rig) and is_instance_valid(rig_c) and rig_c.is_inside_tree():
		var r := Rect2(loc(rig_c.global_position), rig_c.size)
		var k := r.size.y * 0.01 / 2.05
		rig.scale = Vector3.ONE * k
		rig.position = at(Vector2(r.get_center().x, r.end.y), 0.55) + Vector3(0, 0.05, 0)
		rig.rotation.y = PI + sin(t * 0.45) * 0.75 - sway.x * 0.15
		rig.speed = 0
		rig.tick(dt)
func _pic(q: Dictionary, dt: float, mo: Vector2) -> void:
	var c: Control = q.c if is_instance_valid(q.c) else null
	if c == null or not c.is_visible_in_tree():
		q.n.visible = false
		return
	var r := Rect2(loc(c.global_position), c.size)
	var p := r.get_center()
	var sz: float = q.sz if q.sz > 0 else minf(r.size.x, r.size.y) * 0.74
	if q.side == "left":
		p.x = r.position.x + r.size.y * 0.62
	elif q.side == "top":
		p.y -= r.size.y * 0.09
	var k := 1.0
	if is_instance_valid(q.clip):
		var cr := Rect2(loc((q.clip as Control).global_position), (q.clip as Control).size)
		k = clampf(minf(p.y - cr.position.y, cr.end.y - p.y) / (sz * 0.5), 0, 1)
	if r.position.x < edge(): k = 0.0
	q.n.visible = k > 0.05
	if k <= 0.05:
		return
	var hot := r.has_point(mo) and not still
	q.h = lerpf(q.h, 1.0 if hot else 0.0, 1.0 - exp(-dt * 10))
	q.a += dt * (0.7 + q.h * 2.6)
	var big: float = sz * 0.01 * k * (1.0 + q.h * 0.28)
	var n: Node3D = q.n
	n.position = at(p, 0.5 + q.h * 0.7) + Vector3(0, sin(t * 1.7 + q.a * 0.2) * 0.02, 0)
	n.basis = Basis.IDENTITY
	n.rotation = Vector3(0.22, sin(q.a) * 0.9 if q.up else q.a, 0)
	n.scale = Vector3.ONE * big
func _sign(q: Dictionary, dt: float, mo: Vector2) -> void:
	var b: Button = q.b if is_instance_valid(q.b) else null
	if b == null or not b.is_visible_in_tree():
		q.n.visible = false
		return
	var n: Node3D = q.n
	var z := b.size
	var r0 := Rect2(loc(b.global_position), z)
	var see := r0
	if is_instance_valid(q.clip):  # half a sign at the edge of a list is squeezed into the part that shows
		see = r0.intersection(Rect2(loc((q.clip as Control).global_position), (q.clip as Control).size))
	if see.size.y < 3 or see.size.x < 3:
		n.visible = false
		return
	var cut := see.size.y / maxf(z.y, 1)
	var lit := b.toggle_mode and b.button_pressed
	var col: Color = b.get_meta("col", UI.CREAM)
	var s := "%s|%s|%s|%s" % [b.text, col.to_html(), b.disabled, lit]
	if q.s != s or q.sz != z:
		q.s = s
		q.sz = z
		for c in n.get_children():
			c.queue_free()
		var g := Geo.new()
		g.solid = false
		var w := z.x * 0.01
		var h := z.y * 0.01
		var sh := 0.8 + G.h1(int(z.x) + b.text.length() * 7, 9) * 0.35
		if b.has_meta("rim"):  # a hollow in the wall
			var rc: Color = b.get_meta("rim")
			g.set_mat(16, Color(0.13, 0.12, 0.12) + rc * 0.07, 0, 1.4)
			g.box(Vector3(0, 0, -0.16), Vector3(w, h, 0.08))
			for e: float in [-1.0, 1.0]:
				g.set_mat(16, Color(0.62, 0.58, 0.55), 0, 0.9)
				g.box(Vector3(e * (w * 0.5 - 0.035), 0, -0.03), Vector3(0.07, h, 0.2))
				g.box(Vector3(0, e * (h * 0.5 - 0.035), -0.03), Vector3(w, 0.07, 0.2), Basis.IDENTITY, true)
				g.set_mat(31, rc * 1.2, 0.12, 0.6)
				g.box(Vector3(e * (w * 0.5 - 0.085), 0, 0.03), Vector3(0.03, h - 0.14, 0.05))
				g.box(Vector3(0, e * (h * 0.5 - 0.085), 0.03), Vector3(w - 0.14, 0.03, 0.05), Basis.IDENTITY, true)
			_mi(g, n)
			return
		if lit: sh *= 1.6
		var dim_ := 1.0 if not b.disabled else 0.5
		g.set_mat(16, Color(0.30, 0.42, 0.62) * sh * dim_, 0.02, 1.6)  # a block of stone
		g.box(Vector3(0, 0, -0.12), Vector3(w - 0.02, h - 0.01, 0.26))
		g.set_mat(51, Color(0.035, 0.075, 0.17) * (sh * 1.1 if not lit else 2.4) * dim_, 0.03 if not lit else 0.12, 0.6)  # a smooth dark plate for the words
		g.box(Vector3(0, 0, -0.02), Vector3(w - 0.12, h - 0.11, 0.08))
		g.set_mat(31, (Color(0.95, 0.78, 0.42) if not lit else Color(1.25, 1.0, 0.5)) * dim_, 0.02 if not lit else 0.1, 0.8)
		var e := minf(0.16, w * 0.12)
		for y: float in [-1.0, 1.0]:  # round golden rods along the edges
			g.xf = Transform3D(Basis(Vector3.BACK, -PI / 2), Vector3(-w * 0.5 + e * 0.5, y * (h * 0.5 - 0.032), 0.045))
			g.cyl(Vector3.ZERO, 0.030, 0.030, w - e, 10)
		g.xf = Transform3D.IDENTITY
		for x: float in [-1.0, 1.0]:  # an iron clasp with a golden stud at each end
			g.set_mat(30, Color(0.36, 0.37, 0.42), 0, 0.5)
			g.box(Vector3(x * (w * 0.5 - e * 0.5), 0, -0.04), Vector3(e, h + 0.03, 0.24))
			g.box(Vector3(x * (w * 0.5 - e * 0.5), 0, 0.06), Vector3(e * 0.6, h - 0.05, 0.08))
			g.set_mat(31, Color(1.2, 1, 0.6), 0.05, 0.4)
			g.ball(Vector3(x * (w * 0.5 - e * 0.5), 0, 0.115), Vector3(0.05, 0.05, 0.04), 10, 6)
		_mi(g, n)
		var m := MeshInstance3D.new()
		var fs := b.get_theme_font_size("font_size")
		var left := b.alignment == HORIZONTAL_ALIGNMENT_LEFT
		var pad := e * 1.5 + (0.44 if b.icon else 0.0)
		var wrap_ := b.autowrap_mode != TextServer.AUTOWRAP_OFF
		m.mesh = text(b.text, fs, true, true, w - pad - e * 1.5 if wrap_ else 0.0, left)
		var bx := m.mesh.get_aabb()
		var fit := minf(1.0, (w - pad - e * 1.5) / maxf(bx.size.x, 0.01))
		m.scale = Vector3.ONE * fit
		m.material_override = paint(col if not b.disabled else Color(0.55, 0.52, 0.48))
		m.position = Vector3(-w * 0.5 + pad - bx.position.x * fit if left else (pad - e * 1.5) * 0.5 - bx.get_center().x * fit, -bx.get_center().y * fit if wrap_ else 0.0, 0.04)
		n.add_child(m)
	var r := Rect2(loc(b.global_position), z)
	var hot := r.has_point(mo) and not b.disabled or b.has_focus()
	var down := b.button_pressed
	var tz := (0.42 if hot else 0.0) + (-0.1 if down else 0.0)
	q.v += ((tz - q.h) * 190.0 - q.v * 14.0) * dt  # a springy board
	q.h += q.v * dt
	var bo := clampf((t - q.born) * 3.5, 0, 1)
	n.visible = see.position.x >= edge() - 4.0
	n.position = at(see.get_center(), 0.1 + q.h) + Vector3(0, (1 - bo) * (1 - bo) * 0.6, 0)
	n.rotation = Vector3((1 - bo) * -1.2 + q.v * 0.03, (mo.x - r.get_center().x) / maxf(z.x, 1) * 0.22 * clampf(q.h * 2.4, 0, 1), sin(t * 1.3 + r.position.y) * 0.004)
	var on_ := b.toggle_mode and down
	n.scale = Vector3(1, cut, 1) * (1.0 + (0.03 if hot or on_ else 0.0))
