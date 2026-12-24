class_name Map3 extends SubViewportContainer
# The whole realm as a carved table map: real mountains, moving sea and clouds, and a small model for every place found.
const K := 0.01  # one unit on the table is 100 m
const UPK := 0.021  # heights are drawn at double size so that hills can be seen
static var land: Mesh = null
static var kits := {}
static var woods: MultiMesh = null
var vp := SubViewport.new()
var cam := Camera3D.new()
var turn := 0.0
var tilt := 0.98
var pins := {}  # place id -> node
var clouds: Array = []
var me := Node3D.new()
var drake: Rig = null
var t := 0.0
var sea: ShaderMaterial
func _init() -> void:
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vp)
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.gui_disable_input = true
	vp.add_child(cam)
static func p3(x: float, z: float) -> Vector3:
	return Vector3(x * K, maxf(G.world.height(x, z), 0.0) * UPK, z * K)
func _ready() -> void:
	var w := G.world
	var en := Environment.new()
	en.background_mode = Environment.BG_COLOR
	en.background_color = Color(0.075, 0.055, 0.04)
	en.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	en.ambient_light_color = Color(0.7, 0.72, 0.8)
	en.ambient_light_energy = 0.55
	en.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	cam.environment = en
	cam.fov = 40
	cam.far = 400
	cam.near = 0.2
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, 38, 0)
	sun.light_color = Color(1, 0.9, 0.74)
	sun.light_energy = 1.5
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 130
	vp.add_child(sun)
	var W := World.W * 4.0 * K
	var H := World.H * 4.0 * K
	if land == null:
		var pm := PlaneMesh.new()
		pm.size = Vector2(W, H)
		pm.subdivide_width = 479
		pm.subdivide_depth = 463
		pm.custom_aabb = AABB(Vector3(-W / 2, -2, -H / 2), Vector3(W, 20, H))
		land = pm
	var sm := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = """shader_type spatial; uniform sampler2D h:filter_linear,repeat_disable; uniform sampler2D m:source_color,filter_linear_mipmap_anisotropic,repeat_disable; uniform vec2 px; uniform float up;
	float hh(vec2 u){ return max(texture(h,u).r,-6.0)*up; }
	varying vec3 nn; varying float hy;
	void vertex(){ float a=hh(UV); VERTEX.y=a; hy=a; float dx=hh(UV+vec2(px.x,0.0))-hh(UV-vec2(px.x,0.0)); float dz=hh(UV+vec2(0.0,px.y))-hh(UV-vec2(0.0,px.y)); NORMAL=normalize(vec3(-dx,0.08*2.0,-dz)); }
	void fragment(){ vec3 c=texture(m,UV).rgb; float g=fract(sin(dot(floor(UV*vec2(4352.0,4224.0)),vec2(12.9,78.2)))*43758.5); ALBEDO=c*c*(1.25+0.2*g); ROUGHNESS=0.95; SPECULAR=0.1; }"""
	sm.shader = sh
	sm.set_shader_parameter("h", w.htex)
	sm.set_shader_parameter("m", w.map_tex)
	sm.set_shader_parameter("px", Vector2(2.0 / World.W, 2.0 / World.H))
	sm.set_shader_parameter("up", UPK)
	var lm := MeshInstance3D.new()
	lm.mesh = land
	lm.material_override = sm
	vp.add_child(lm)
	# the sea
	sea = ShaderMaterial.new()
	var ss := Shader.new()
	ss.code = """shader_type spatial; render_mode cull_disabled; uniform float t; varying vec3 q;
	float hs(vec2 p){ return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
	float vn(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(hs(i),hs(i+vec2(1,0)),f.x),mix(hs(i+vec2(0,1)),hs(i+vec2(1,1)),f.x),f.y); }
	float wv(vec2 p){ return vn(p*1.3+t*0.35)+0.5*vn(p*3.1-t*0.5); }
	void vertex(){ q=VERTEX; }
	void fragment(){ float a=wv(q.xz); vec2 g=vec2(wv(q.xz+vec2(0.1,0.0))-a,wv(q.xz+vec2(0.0,0.1))-a)*2.2; NORMAL=normalize((VIEW_MATRIX*vec4(normalize(vec3(-g.x,1.0,-g.y)),0.0)).xyz); ALBEDO=mix(vec3(0.02,0.09,0.15),vec3(0.10,0.27,0.33),smoothstep(0.7,1.35,a)); ROUGHNESS=0.16; SPECULAR=0.7; ALPHA=0.86; }"""
	sea.shader = ss
	var sq := MeshInstance3D.new()
	var spm := PlaneMesh.new()
	spm.size = Vector2(W, H)
	sq.mesh = spm
	sq.position.y = 0.012
	sq.material_override = sea
	vp.add_child(sq)
	# the table it stands on
	var g := Geo.new()
	g.solid = false
	g.set_mat(17, Color(0.42, 0.29, 0.2), 0, 7.0)
	g.box(Vector3(0, -1.6, 0), Vector3(W + 60, 1.0, H + 60))
	for s: float in [-1.0, 1.0]:
		g.set_mat(17, Color(0.7, 0.48, 0.32), 0, 3.0)
		g.box(Vector3(s * (W + 2.4) / 2, -0.3, 0), Vector3(2.4, 2.4, H + 4.8))
		g.box(Vector3(0, -0.3, s * (H + 2.4) / 2), Vector3(W + 4.8, 2.4, 2.4))
		g.set_mat(31, Color(1.2, 0.95, 0.5), 0.05, 2.0)
		g.box(Vector3(s * (W + 0.3) / 2, 0.92, 0), Vector3(0.35, 0.25, H + 0.6))
		g.box(Vector3(0, 0.92, s * (H + 0.3) / 2), Vector3(W + 0.6, 0.25, 0.35))
	mi(g.mesh(), vp)
	_woods()
	_routes()
	for i in 9:
		var c := Node3D.new()
		vp.add_child(c)
		for k in 7:
			var q := MeshInstance3D.new()
			q.mesh = Fx.puff_mesh()
			var mt := (Fx.puff_mesh().material as StandardMaterial3D).duplicate() as StandardMaterial3D
			mt.albedo_color = Color(1, 1, 1, 0.3)
			mt.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
			mt.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
			mt.vertex_color_use_as_albedo = false
			q.material_override = mt
			q.position = Vector3(G.h1(i, k) * 7 - 3.5, G.h1(k, i + 40) * 0.6, G.h1(i + 9, k) * 3 - 1.5)
			q.scale = Vector3.ONE * (2.5 + G.h1(k, i) * 2.2)
			q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			c.add_child(q)
		c.position = Vector3(G.h1(i, 77) * W - W / 2, 9.5, G.h1(i, 78) * H - H / 2)
		clouds.append(c)
	var a := Geo.new()
	a.solid = false
	a.set_mat(51, Color(1, 0.22, 0.1), 0.8)
	a.tri(Vector3(0, 0, -1), Vector3(-0.6, 0, 0.7), Vector3(0, 0.35, 0.3))
	a.tri(Vector3(0, 0, -1), Vector3(0, 0.35, 0.3), Vector3(0.6, 0, 0.7))
	a.tri(Vector3(-0.6, 0, 0.7), Vector3(0.6, 0, 0.7), Vector3(0, 0.35, 0.3))
	mi(a.mesh(), me)
	vp.add_child(me)
	drake = Rig.new()
	vp.add_child(drake)
	drake.build(Mobs.def("dragon").look)
	drake.fly = true
func mi(m: Mesh, par: Node) -> MeshInstance3D:
	var r := MeshInstance3D.new()
	r.mesh = m
	r.material_override = G.world.m_in
	par.add_child(r)
	return r
func _woods() -> void:
	if woods == null:
		var g := Geo.new()
		g.solid = false
		g.set_mat(26, Color(0.7, 0.55, 0.4))
		g.cyl(Vector3.ZERO, 0.02, 0.02, 0.08, 4)
		g.set_mat(51, Color.WHITE)
		g.tube([[Vector3(0, 0.06, 0), 0.1, 0.1], [Vector3(0, 0.34, 0), 0.004, 0.004]], 5)
		var im := G.world.map_tex.get_image()
		var L: Array = []
		for i in 26000:
			var x := (G.h1(i, 201) - 0.5) * World.OX * 1.98
			var z := (G.h1(i, 202) - 0.5) * World.OZ * 1.98
			var h := G.world.height(x, z)
			var c := im.get_pixel(int((x / World.OX * 0.5 + 0.5) * (im.get_width() - 1)), int((z / World.OZ * 0.5 + 0.5) * (im.get_height() - 1)))
			if h < 2 or c.g < c.r * 1.06 or c.v > 0.5 or G.world.slope(x, z) > 0.8:
				continue
			L.append([Transform3D(Basis(Vector3.UP, i).scaled(Vector3.ONE * (0.8 + G.h1(i, 5) * 0.9)), p3(x, z)), Color(c.r, c.g, c.b).lightened(0.12)])
		woods = MultiMesh.new()
		woods.transform_format = MultiMesh.TRANSFORM_3D
		woods.use_colors = true
		woods.mesh = g.mesh()
		woods.instance_count = L.size()
		for i in L.size():
			woods.set_instance_transform(i, L[i][0])
			woods.set_instance_color(i, L[i][1])
	var m := MultiMeshInstance3D.new()
	m.multimesh = woods
	m.material_override = G.world.m_in
	vp.add_child(m)
func _routes() -> void:  # the rivers, running down to the sea
	for r: Array in G.world.data.rivers:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		var n := r.size() / 4
		for i in range(0, n, 2):
			var j := mini(i + 2, n - 1)
			var k := maxi(i - 2, 0)
			var d := Vector2(r[j * 4] - r[k * 4], r[j * 4 + 2] - r[k * 4 + 2]).normalized()
			var w: float = maxf(r[i * 4 + 3] * 1.3, 11.0) * K
			var p := Vector3(r[i * 4] * K, 0, r[i * 4 + 2] * K)
			for s: float in [-1.0, 1.0]:
				var q := p + Vector3(-d.y, 0, d.x) * w * s
				q.y = maxf(p3(q.x / K, q.z / K).y, r[i * 4 + 1] * UPK) + 0.045
				st.set_normal(Vector3.UP)
				st.add_vertex(q)
		var m := MeshInstance3D.new()
		m.mesh = st.commit()
		m.material_override = sea
		vp.add_child(m)
static func kit(k: String) -> ArrayMesh:
	if kits.has(k):
		return kits[k]
	var g := Geo.new()
	g.solid = false
	var house := func(p: Vector3, s: float, yaw: float, c: Color) -> void:
		g.xf = Transform3D(Basis(Vector3.UP, yaw), p)
		g.set_mat(51, Color(0.85, 0.78, 0.64))
		g.box(Vector3(0, 0.09, 0) * s, Vector3(0.24, 0.18, 0.32) * s)
		g.set_mat(51, c)
		for q: float in [-1.0, 1.0]:
			g.box(Vector3(q * 0.075, 0.23, 0) * s, Vector3(0.2, 0.025, 0.38) * s, Basis(Vector3.BACK, -q * 0.75))
		g.xf = Transform3D.IDENTITY
	var tower := func(p: Vector3, r: float, h: float, c: Color, roof := true) -> void:
		g.set_mat(51, Color(0.62, 0.6, 0.58))
		g.cyl(p, r, r * 0.92, h, 8)
		g.set_mat(51, c)
		if roof:
			g.tube([[p + Vector3(0, h, 0), r * 1.3, r * 1.3], [p + Vector3(0, h + r * 2.6, 0), 0.003, 0.003]], 8)
	var red := Color(0.6, 0.16, 0.1)
	var blue := Color(0.14, 0.26, 0.5)
	match k:
		"city":
			for i in 8:
				var a := i * TAU / 8
				tower.call(Vector3(cos(a), 0, sin(a)) * 0.85, 0.1, 0.42, red)
				g.set_mat(51, Color(0.55, 0.53, 0.52))
				var b := Basis(Vector3.UP, -a - PI / 8 + PI / 2)
				g.box(Vector3(cos(a + PI / 8), 0.24, sin(a + PI / 8)) * Vector3(0.79, 0.5, 0.79), Vector3(0.62, 0.24, 0.07), b)
			for i in 11:
				house.call(Vector3(cos(i * 2.4), 0, sin(i * 2.4)) * (0.28 + i * 0.03), 0.8, i * 1.1, [red, Color(0.45, 0.25, 0.12)][i % 2])
			tower.call(Vector3.ZERO, 0.2, 0.75, blue)
			tower.call(Vector3(0.2, 0, 0.12), 0.09, 1.0, blue)
		"town":
			for i in 6:
				house.call(Vector3(cos(i * 1.2), 0, sin(i * 1.2)) * (0.42 if i else 0.0), 1.15, i * 0.9, [red, Color(0.5, 0.3, 0.14)][i % 2])
		"castle":
			for i in 4:
				var a := i * PI / 2 + PI / 4
				tower.call(Vector3(cos(a), 0, sin(a)) * 0.5, 0.12, 0.6, blue)
				g.set_mat(51, Color(0.52, 0.5, 0.5))
				g.box(Vector3(cos(a + PI / 4) * 0.35, 0.17, sin(a + PI / 4) * 0.35), Vector3(0.6, 0.34, 0.08), Basis(Vector3.UP, -a - PI / 4 + PI / 2))
			tower.call(Vector3.ZERO, 0.18, 0.85, blue)
		"arena":
			g.set_mat(51, Color(0.75, 0.62, 0.45))
			g.tube([[Vector3.ZERO, 0.55, 0.55], [Vector3(0, 0.35, 0), 0.6, 0.6], [Vector3(0, 0.35, 0), 0.45, 0.45], [Vector3(0, 0.05, 0), 0.3, 0.3]], 16)
			g.set_mat(51, Color(0.9, 0.35, 0.15), 0.3)
			g.cyl(Vector3.ZERO, 0.3, 0.3, 0.06, 12)
		"dungeon", "nest":
			g.set_mat(51, Color(0.4, 0.37, 0.36))
			g.blob(Vector3(0, 0.1, 0), Vector3(0.42, 0.34, 0.36), 4, 0.25, 9, 6)
			g.set_mat(51, Color(0.01, 0.01, 0.01))
			g.ball(Vector3(0, 0.09, 0.28), Vector3(0.15, 0.2, 0.12), 8, 6)
			if k == "nest":
				g.set_mat(51, Color(1, 0.4, 0.1), 0.8)
				for i in 3:
					g.ball(Vector3(i * 0.1 - 0.1, 0.45, 0), Vector3(0.05, 0.075, 0.05), 7, 5)
		"camp", "giant":
			for i in 3:
				var a := i * TAU / 3
				g.set_mat(51, Color(0.7, 0.52, 0.32))
				g.tube([[Vector3(cos(a), 0, sin(a)) * 0.32, 0.17, 0.17], [Vector3(cos(a) * 0.32, 0.3, sin(a) * 0.32), 0.01, 0.01]], 6)
			Kit.fire(g, Vector3.ZERO, 0.2)
		"ruin":
			for i in 6:
				var a := i * TAU / 6
				g.set_mat(51, Color(0.62, 0.62, 0.58))
				g.cyl(Vector3(cos(a), 0, sin(a)) * 0.34, 0.06, 0.055, 0.14 + G.h1(i, 6) * 0.36, 7)
			g.box(Vector3(0, 0.02, 0), Vector3(0.8, 0.05, 0.8))
		_:
			g.set_mat(51, Color(0.72, 0.72, 0.68))
			g.box(Vector3(0, 0.2, 0), Vector3(0.13, 0.4, 0.1))
			g.set_mat(51, Color(0.4, 0.8, 1), 0.9)
			g.ball(Vector3(0, 0.48, 0), Vector3.ONE * 0.07, 7, 5)
	kits[k] = g.mesh()
	return kits[k]
func look(c: Vector2, z: float, view: Vector2, dt: float) -> void:
	t += dt
	sea.set_shader_parameter("t", t)
	var f := p3(c.x, c.y)
	var d := view.y / z * K / (2.0 * tan(deg_to_rad(cam.fov * 0.5)))
	var b := Basis(Vector3.UP, turn) * Basis(Vector3.RIGHT, -tilt)
	cam.position = f + b.z * d
	cam.basis = b
	var gy := p3(cam.position.x / K, cam.position.z / K).y + 0.6
	cam.position.y = maxf(cam.position.y, gy)
	for i in clouds.size():
		var q: Node3D = clouds[i]
		q.position.x += dt * (0.35 + i * 0.05)
		if q.position.x > 44:
			q.position.x = -44
		q.visible = d > 16
	var s := clampf(d * 0.022, 0.12, 1.1)
	for id: String in pins:
		var n: Node3D = pins[id]
		n.scale = n.scale.lerp(Vector3.ONE * s * (1.7 if n.get_meta("hot", false) else 1.0) * n.get_meta("big", 1.0), 1.0 - exp(-dt * 9))
		n.rotation.y = sin(t * 0.6 + n.position.x) * 0.12 if not n.get_meta("hot", false) else n.rotation.y + dt * 1.6
	me.scale = Vector3.ONE * s * 0.85
	var a := t * 0.16
	var dc := Vector3(cos(a) * 9, 5.4 + sin(t * 0.4) * 0.4, sin(a) * 7) + f * 0.8
	dc.y = maxf(dc.y, p3(dc.x / K, dc.z / K).y + 1.6)
	drake.position = dc
	drake.rotation.y = -a + PI
	drake.scale = Vector3.ONE * clampf(d * 0.007, 0.05, 0.3)
	drake.visible = d > 7
	drake.speed = 8
	drake.tick(dt)
func pin(p: Dictionary) -> void:
	var id := str(p.id)
	var n := Node3D.new()
	var m := mi(kit(p.type), n)
	m.scale = Vector3.ONE * (1.6 if p.type in ["city", "arena"] else 1.25)
	n.position = p3(p.pos.x, p.pos.z)
	n.scale = Vector3.ONE * 0.01
	n.set_meta("big", 1.25 if p.type == "city" else 0.95)
	vp.add_child(n)
	pins[id] = n
func to_s(p: Vector2) -> Vector2:
	var q := p3(p.x, p.y)
	return cam.unproject_position(q) if not cam.is_position_behind(q) else Vector2(-999, -999)
func from_s(s: Vector2, y: float) -> Vector2:  # the spot on the table under the mouse
	var o := cam.project_ray_origin(s)
	var d := cam.project_ray_normal(s)
	if d.y > -0.02:
		return Vector2.INF
	var q := o + d * ((o.y - y) / -d.y)
	return Vector2(q.x, q.z) / K
