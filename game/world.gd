class_name World extends Node3D
const W := 4352; const H := 4224; const OX := 8704.0; const OZ := 8448.0; const TC := 256.0; const PC := 128.0; const CW := 136; const CH := 132
var hs: PackedFloat32Array
var ground: PackedByteArray
var trees: PackedByteArray
var places: Array
var data: Dictionary
var tex: Texture2DArray
var nrm: Texture2DArray
var htex: ImageTexture
var gtex: ImageTexture
var map_tex: ImageTexture
var m_out: ShaderMaterial
var m_in: ShaderMaterial
var m_site: ShaderMaterial  # like m_out, but it has stood in the rain for a hundred years
var m_room: ShaderMaterial
var m_leaf: ShaderMaterial
var m_far: ShaderMaterial
var m_water: ShaderMaterial
var m_river: ShaderMaterial
var m_sky: ShaderMaterial
var lods: Array[ArrayMesh] = []
var chunks := {}
var tiles := {}  # a square kilometre each: one coarse mesh from afar, sixteen fine ones close by
var big: Array[ArrayMesh] = []
var tm: ShaderMaterial
var cols := {}
var props := {}
var fars := {}
var sites := {}
var done: Array = []
var mx := Mutex.new()
var busy := {}
var tasks: Array[int] = []
var kinds: Array[ArrayMesh] = []
var far_m: Array[ArrayMesh] = []
var rivers := {}
var decks: Array = []
var sun := DirectionalLight3D.new()
var env := Environment.new()
var sea: MeshInstance3D
var outdoor := Node3D.new()
var fall := {}
var weather := "clear"
var w_t := 1.0
var cover := 0.2
var wet := 0.0
var snowy := 0.0
var ash := 0.0
var fogx := 0.0
var wind := 1.0
var bolt := 0.0
var drift := 0.0
var region := 3
var last := Vector3.INF
var was := Vector3.INF
var hurry := false  # behind a loading picture everything may be built at once
var tmr := 0.0
var shp_tree := {}
var vis_far := 5200.0
var tree_near := 300.0
var sky_amb := Color.WHITE
var ph_t := 0.0
var cam_y := 0.0
var ink: MeshInstance3D = null
var fogc := Color.WHITE
var mist_box := FogVolume.new()
var m_mist: ShaderMaterial
var lowtex: ImageTexture
var noi: ImageTexture
var lawn := {}  # what grows and lies around the eye
var rings: Array[Vector4] = []
var ring_t := 0.0
var air: GPUParticles3D
var air_k := ""

static func bin(n: String) -> PackedByteArray:
	return FileAccess.get_file_as_bytes("res://baked/" + n)
static func unzip(n: String, size: int) -> PackedByteArray:
	return bin(n).decompress(size, FileAccess.COMPRESSION_GZIP)
static func surf(n: String) -> Texture2DArray:  # packed by tools/texpack.gd: 65 surfaces of 512 dots, with all their smaller sizes
	var f := FileAccess.open("res://baked/" + n, FileAccess.READ)
	var size := f.get_32()
	var by := f.get_buffer(f.get_length() - 4).decompress(size, FileAccess.COMPRESSION_ZSTD)
	var one := size / 65
	var a: Array[Image] = []
	for i in 65: a.append(Image.create_from_data(512, 512, true, Image.FORMAT_BPTC_RGBA, by.slice(i * one, i * one + one)))
	var r := Texture2DArray.new()
	r.create_from_images(a)
	return r
func _ready() -> void:
	G.world = self
	add_child(outdoor)
	data = JSON.parse_string(bin("world.json").get_string_from_utf8())
	places = data.places
	for p: Dictionary in places:  # the homes of the seven giants, and of the cold one
		if p.type == "arena": p.name = {"varkhul": "Cinder's Maw", "hollowking": "Hall of the Bone King", "webs": "Mother Bramble's Garden", "azareth": "The Healer's Hollow", "colossus": "The Iron Giant's Forge", "nythrax": "The Great Fire"}.get(p.get("sub", ""), p.name)
	var hb := PackedByteArray()
	var parts := [["height.bin", W * H * 4], ["ground.bin", W * H * 4], ["trees.bin", int(data.trees)]]
	var got := [hb, hb, hb]
	var job := WorkerThreadPool.add_group_task(func(i: int) -> void: got[i] = unzip(parts[i][0], parts[i][1]), 3)
	WorkerThreadPool.wait_for_group_task_completion(job)
	hb = got[0]
	hs = hb.to_float32_array()
	ground = got[1]
	trees = got[2]
	for p: Dictionary in places:
		p.id = int(p.id)
		p.lv = int(p.lv)
		p.region = int(p.region)
		p.pos = Vector3(p.x, p.y, p.z)
	if DisplayServer.get_name() != "headless":
		tex = surf("surf.bin")
		nrm = surf("surfn.bin")
	var ni := Image.new()
	ni.load_png_from_buffer(bin("noise.dat"))
	ni.generate_mipmaps()
	noi = ImageTexture.create_from_image(ni)
	var him := Image.create_from_data(W, H, false, Image.FORMAT_RF, hb)
	htex = ImageTexture.create_from_image(him)
	him.resize(136, 132, Image.INTERPOLATE_TRILINEAR)  # the broad lie of the land: where it is lower than this, mist gathers
	him.resize(68, 66, Image.INTERPOLATE_BILINEAR)
	lowtex = ImageTexture.create_from_image(him)
	gtex = ImageTexture.create_from_image(Image.create_from_data(W, H, false, Image.FORMAT_RGBA8, ground))
	var mi := Image.new()
	mi.load_png_from_buffer(bin("map.dat"))
	map_tex = ImageTexture.create_from_image(mi)
	m_out = mat("solid")
	m_site = mat("solid")
	m_site.set_shader_parameter("weather", 1.0)
	m_room = mat("solid")
	m_room.set_shader_parameter("weather", 0.75)
	m_room.set_shader_parameter("outdoor", 0.0)
	m_in = mat("solid")
	m_in.set_shader_parameter("outdoor", 0.0)
	m_leaf = mat("leaf")
	m_far = mat("leaf")
	m_water = mat("water")
	m_river = mat("water")
	m_river.set_shader_parameter("flow", 1.0)
	m_water.set_shader_parameter("htex", htex)
	tree_near = [140.0, 200.0, 280.0, 360.0, 420.0][G.cfg.get("quality", 2)]
	_lods()
	_sky()
	Flora.build(self)
	_rivers()
	_grass()
	_falls()
	for b: Array in data.bridges:
		_bridge(b)
	set_quality()
func mat(n: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/%s.gdshader" % n)
	m.set_shader_parameter("tex", tex)
	m.set_shader_parameter("nrm", nrm)
	m.set_shader_parameter("noi", noi)
	return m
func set_quality() -> void:
	tree_near = [140.0, 200.0, 280.0, 360.0, 420.0][G.cfg.get("quality", 2)]
	m_leaf.set_shader_parameter("near_lod", tree_near)
	m_far.set_shader_parameter("near_lod", -tree_near)
	var inky := bool(G.cfg.get("ink", false))
	RenderingServer.global_shader_parameter_set("w_ink", 1.0 if inky else 0.0)
	if ink == null and inky:
		ink = MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(2, 2)
		ink.mesh = qm
		var im := mat("ink")
		im.render_priority = 100
		ink.material_override = im
		ink.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ink.custom_aabb = AABB(Vector3.ONE * -20000, Vector3.ONE * 40000)
		add_child(ink)
	if ink: ink.visible = inky
	Look.set_up(self)

# ---- height queries ----
func hv(i: int, j: int) -> float:
	return hs[clampi(j, 0, H - 1) * W + clampi(i, 0, W - 1)]
func height(x: float, z: float) -> float:
	var fx := (x + OX) * 0.25
	var fz := (z + OZ) * 0.25
	var i := floori(fx)
	var j := floori(fz)
	fx -= i
	fz -= j
	if i < 0 or j < 0 or i >= W - 1 or j >= H - 1:
		return -30.0
	var k := j * W + i
	var b := hs[k + 1]
	var c := hs[k + W]
	if fx + fz <= 1.0:
		var a := hs[k]
		return a + fx * (b - a) + fz * (c - a)
	var d := hs[k + W + 1]
	return d + (1.0 - fx) * (c - d) + (1.0 - fz) * (b - d)
func gcell(x: float, z: float) -> int:
	return (clampi(roundi((z + OZ) * 0.25), 0, H - 1) * W + clampi(roundi((x + OX) * 0.25), 0, W - 1)) * 4
func layer_at(p: Vector3) -> int:
	return ground[gcell(p.x, p.z)]
func region_at(p: Vector3) -> int:
	return ground[gcell(p.x, p.z) + 2]
func slope(x: float, z: float) -> float:
	return Vector2(height(x + 2, z) - height(x - 2, z), height(x, z + 2) - height(x, z - 2)).length() * 0.25
func water_y(p: Vector3) -> float:  # water surface here, or -1000
	var best := -1000.0
	if height(p.x, p.z) < 0.0:
		best = 0.0
	for r: Vector4 in rivers.get(Vector2i(floori(p.x / 32), floori(p.z / 32)), []):
		if Vector2(p.x - r.x, p.z - r.z).length_squared() < r.w * r.w:
			best = maxf(best, r.y)
	return best
func deck_y(p: Vector3) -> float:
	for d: Array in decks:
		var a: Vector3 = d[0]
		var b: Vector3 = d[1]
		var ab := b - a
		ab.y = 0
		var t := clampf((Vector3(p.x, 0, p.z) - Vector3(a.x, 0, a.z)).dot(ab) / ab.length_squared(), 0, 1)
		var q := a.lerp(b, t)
		if Vector2(p.x - q.x, p.z - q.z).length() < 2.4 and p.y > q.y - 1.5:
			return q.y + sin(t * PI) * d[2]
	return -1000.0

# ---- terrain ----
static func grid(n: int, size: float) -> ArrayMesh:  # a flat square with a skirt; the shader lifts it onto the land
	var st := size / n
	var v := PackedVector3Array()
	var ix := PackedInt32Array()
	var N := n + 1
	for j in N:
		for i in N:
			v.append(Vector3(i * st, 0, j * st))
	for j in n:
		for i in n:
			var a := j * N + i
			ix.append_array([a, a + 1, a + N, a + 1, a + N + 1, a + N])
	var edge: Array[int] = []
	for i in n: edge.append(i)
	for j in n: edge.append(j * N + n)
	for i in n: edge.append(n * N + n - i)
	for j in n: edge.append((n - j) * N)
	var b := v.size()
	for e in edge: v.append(v[e] + Vector3(0, -st * 1.5 - 1.0, 0))
	var m := edge.size()
	for e in m:
		var f := (e + 1) % m
		ix.append_array([edge[e], b + e, edge[f], edge[f], b + e, b + f, edge[e], edge[f], b + e, edge[f], b + f, b + e])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_INDEX] = ix
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return am
func _piece(i0: int, j0: int, n: int, step: int, mesh: ArrayMesh) -> MeshInstance3D:
	var lo := 1e9
	var hi := -1e9
	for j in range(0, n + 1, step):
		for i in range(0, n + 1, step):
			var y := hv(i0 + i, j0 + j)
			lo = minf(lo, y)
			hi = maxf(hi, y)
	if hi < -6.0: return null
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = tm
	m.position = Vector3(i0 * 4.0 - OX, 0, j0 * 4.0 - OZ)
	m.custom_aabb = AABB(Vector3(0, lo - 60, 0), Vector3(n * 4.0, hi - lo + 120, n * 4.0))
	outdoor.add_child(m)
	return m
func _lods() -> void:
	for n: int in [64, 32, 16, 8, 4]: lods.append(grid(n, TC))
	big = [grid(32, TC * 4), grid(16, TC * 4)]
	tm = mat("terrain")
	tm.set_shader_parameter("hmap", htex)
	tm.set_shader_parameter("gmap", gtex)
	for cz in ceili(H / 256.0):
		for cx in ceili(W / 256.0):
			var m := _piece(cx * 256, cz * 256, 256, 12, big[1])
			if m:
				m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				tiles[Vector2i(cx, cz)] = {"m": m, "near": false, "kids": []}
func _retile(p: Vector3) -> void:
	var half := TC * 2
	for k: Vector2i in tiles:
		var t: Dictionary = tiles[k]
		var c: Vector3 = t.m.position + Vector3(half, 0, half)
		var d := maxf(absf(c.x - p.x), absf(c.z - p.z)) - half
		var near: bool = d < (900 if t.near else 700)
		if near and t.kids.is_empty():
			for j in 4:
				for i in 4:
					var m := _piece(k.x * 256 + i * 64, k.y * 256 + j * 64, 64, 8, lods[4])
					if m:
						t.kids.append(m)
						chunks[Vector2i(k.x * 4 + i, k.y * 4 + j)] = m
		if near != t.near:
			t.near = near
			t.m.visible = not near
			for m: MeshInstance3D in t.kids: m.visible = near
		if not near:
			var b := big[0] if d < 3600 else big[1]
			if t.m.mesh != b: t.m.mesh = b
			if d > 3000 and not t.kids.is_empty():
				for j in 4:
					for i in 4: chunks.erase(Vector2i(k.x * 4 + i, k.y * 4 + j))
				for m: MeshInstance3D in t.kids: m.queue_free()
				t.kids = []
			continue
		for m: MeshInstance3D in t.kids:
			c = m.position + Vector3(TC / 2, 0, TC / 2)
			d = maxf(absf(c.x - p.x), absf(c.z - p.z)) - TC / 2
			var l := 0 if d < 190 else 1 if d < 520 else 2 if d < 1100 else 3
			if m.mesh != lods[l]:
				m.mesh = lods[l]
				m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if l == 0 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func _collide
(k: Vector2i) -> void:  # 64 m of ground as exact triangles
	var f := PackedVector3Array()
	f.resize(16 * 16 * 6)
	var n := 0
	var i0 := k.x * 16
	var j0 := k.y * 16
	for j in 16:
		for i in 16:
			var x := (i0 + i) * 4.0 - OX
			var z := (j0 + j) * 4.0 - OZ
			var a := Vector3(x, hv(i0 + i, j0 + j), z)
			var b := Vector3(x + 4, hv(i0 + i + 1, j0 + j), z)
			var c := Vector3(x, hv(i0 + i, j0 + j + 1), z + 4)
			var d := Vector3(x + 4, hv(i0 + i + 1, j0 + j + 1), z + 4)
			f[n] = a
			f[n + 1] = b
			f[n + 2] = c
			f[n + 3] = b
			f[n + 4] = d
			f[n + 5] = c
			n += 6
	cols[k] = static_body(f, outdoor)
static func static_body(f: PackedVector3Array, parent: Node) -> StaticBody3D:
	var s := ConcavePolygonShape3D.new()
	s.backface_collision = true
	s.set_faces(f)
	var b := StaticBody3D.new()
	var c := CollisionShape3D.new()
	c.shape = s
	b.add_child(c)
	parent.add_child(b)
	return b

# ---- water, bridges, grass ----
func _rivers() -> void:
	sea = MeshInstance3D.new()
	# rings around the eye: fine enough for real waves nearby, wide enough to reach the horizon
	var sv := PackedVector3Array([Vector3.ZERO])
	var si := PackedInt32Array()
	var seg := 128
	var rr := 1.5
	var rn := 0
	while rr < 9000:
		for j in seg:
			sv.append(Vector3(cos(j * TAU / seg) * rr, 0, sin(j * TAU / seg) * rr))
		for j in seg:
			var k := (j + 1) % seg
			var o := 1 + rn * seg
			if rn == 0:
				si.append_array([0, o + j, o + k])
			else:
				si.append_array([o - seg + j, o + j, o + k, o - seg + j, o + k, o - seg + k])
		rn += 1
		rr = maxf(rr + 1.5, rr * 1.045)
	var sa := []
	sa.resize(Mesh.ARRAY_MAX)
	sa[Mesh.ARRAY_VERTEX] = sv
	sa[Mesh.ARRAY_INDEX] = si
	var sn := PackedVector3Array()
	sn.resize(sv.size())
	sn.fill(Vector3.UP)
	sa[Mesh.ARRAY_NORMAL] = sn
	var pm := ArrayMesh.new()
	pm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, sa)
	pm.custom_aabb = AABB(Vector3(-9000, -3, -9000), Vector3(18000, 6, 18000))
	sea.mesh = pm
	sea.material_override = m_water
	sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	outdoor.add_child(sea)
	for rv: Array in data.rivers:
		var all := rv.size() / 4
		var from := 0
		while from < all - 2:
			_reach(rv.slice(maxi(0, from - 3) * 4, mini(all, from + 90) * 4), mini(from, 3), rv.size() - from * 4 > 360, from * 9.0)
			from += 90 - 1
func _reach(r: Array, lead: int, more: bool, L0: float) -> void:  # one stretch of a river
	if true:
		var n := r.size() / 4
		var v := PackedVector3Array()
		var nn := PackedVector3Array()
		var uv := PackedVector2Array()
		var uw := PackedVector2Array()
		var ix := PackedInt32Array()
		var L := L0
		var sm := 0.0
		var mist := -100.0
		for i in n:
			var p := Vector3(r[i * 4], r[i * 4 + 1], r[i * 4 + 2])
			var w: float = r[i * 4 + 3] + 1.6
			var a := maxi(i - 2, 0)
			var b := mini(i + 2, n - 1)
			var d := Vector3(r[b * 4] - r[a * 4], r[b * 4 + 1] - r[a * 4 + 1], r[b * 4 + 2] - r[a * 4 + 2]).normalized()
			var s := Vector3(-d.z, 0, d.x).normalized()
			if i > 0:
				L += p.distance_to(Vector3(r[i * 4 - 4], r[i * 4 - 3], r[i * 4 - 2]))
			var q := s.cross(d).normalized()
			q = q if q.y > 0 else -q
			sm = lerpf(sm, clampf(-d.y / maxf(Vector2(d.x, d.z).length(), 0.05), 0, 1.6), 0.5)
			for c in 7:
				var u := (c - 3) / 3.0
				v.append(p + s * w * u)
				nn.append(q)
				uv.append(Vector2(u * w, L))
				uw.append(Vector2(sm, absf(u)))
			if i > lead:
				for c in 6:
					var k := i * 7 + c
					ix.append_array([k - 7, k - 6, k, k - 6, k + 1, k])
			if sm > 0.55 and L - mist > 14:
				mist = L
				_mist(p, w)
			var ck := Vector2i(floori(p.x / 32), floori(p.z / 32))
			for dz in range(-1, 2):
				for dx in range(-1, 2):
					var c := ck + Vector2i(dx, dz)
					if absf(p.x - (c.x + 0.5) * 32) < 16 + w and absf(p.z - (c.y + 0.5) * 32) < 16 + w:
						if not rivers.has(c):
							rivers[c] = []
						rivers[c].append(Vector4(p.x, p.y, p.z, w))
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = v
		a[Mesh.ARRAY_NORMAL] = nn
		a[Mesh.ARRAY_TEX_UV] = uv
		a[Mesh.ARRAY_TEX_UV2] = uw
		a[Mesh.ARRAY_INDEX] = ix
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		var mi := MeshInstance3D.new()
		mi.mesh = am
		mi.material_override = m_river
		mi.visibility_range_end = 5200
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		outdoor.add_child(mi)
func _mist(p: Vector3, w: float) -> void:  # spray over falls and rapids
	var g := GPUParticles3D.new()
	g.amount = 14
	g.lifetime = 2.2
	g.preprocess = 2.0
	var m := ParticleProcessMaterial.new()
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	m.emission_box_extents = Vector3(w * 0.7, 0.3, w * 0.7)
	m.direction = Vector3.UP
	m.spread = 40
	m.initial_velocity_min = 0.8
	m.initial_velocity_max = 2.2
	m.gravity = Vector3(0, -0.7, 0)
	m.scale_min = 1.6
	m.scale_max = 3.6
	m.color = Color(2.4, 2.5, 2.6, 0.5)
	g.process_material = m
	g.draw_pass_1 = Fx.puff_mesh()
	g.visibility_range_end = 170
	g.visibility_aabb = AABB(Vector3(-w, -2, -w) * 1.5, Vector3(w * 3, 9, w * 3))
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.position = p + Vector3(0, 0.6, 0)
	outdoor.add_child(g)
func stream_at(p: Vector3) -> float:  # how loud running water is here, 0 to 1
	var ck := Vector2i(floori(p.x / 32), floori(p.z / 32))
	var b := 60.0
	for dz in range(-1, 2):
		for dx in range(-1, 2):
			for r: Vector4 in rivers.get(ck + Vector2i(dx, dz), []):
				b = minf(b, maxf(Vector3(r.x, r.y, r.z).distance_to(p) - r.w, 0))
	return clampf(1.0 - b / 38.0, 0, 1)
func _bridge(b: Array) -> void:
	var a := Vector3(b[0], 0, b[1])
	var e := Vector3(b[2], 0, b[3])
	var d := (e - a).normalized()
	a -= d * 5
	e += d * 5
	a.y = maxf(height(a.x, a.z), 0.8) + 0.05
	e.y = maxf(height(e.x, e.z), 0.8) + 0.05
	var n := maxi(4, int(a.distance_to(e) / 3))
	var g := Geo.new()
	var s := Vector3(-d.z, 0, d.x)
	var arch := 1.4
	for i in n:
		var t0 := float(i) / n
		var t1 := float(i + 1) / n
		var p := a.lerp(e, t0) + Vector3(0, sin(t0 * PI) * arch, 0)
		var q := a.lerp(e, t1) + Vector3(0, sin(t1 * PI) * arch, 0)
		g.set_mat(9)
		g.quad(p + s * 2.4, -s * 4.8, q - p)
		g.set_mat(16)
		var m := (p + q) * 0.5
		var bz := Basis.looking_at((q - p).normalized())
		for sd: float in [-1.0, 1.0]:
			g.box(m + s * sd * 2.3 + Vector3(0, 0.3, 0), Vector3(0.4, 1.0, p.distance_to(q) + 0.1), bz)
		g.box(m - Vector3(0, 0.35, 0), Vector3(4.6, 0.6, p.distance_to(q) + 0.1), bz, true)
		if i % 3 == 1:
			var gy := height(m.x, m.z) - 1
			g.box(Vector3(m.x, (gy + m.y - 0.4) / 2, m.z), Vector3(4.2, m.y - 0.4 - gy, 1.2), bz)
	var mi := MeshInstance3D.new()
	mi.mesh = g.mesh()
	mi.material_override = m_site
	outdoor.add_child(mi)
	static_body(g.faces, outdoor)
	decks.append([a, e, arch])
func _grass() -> void:
	var g := Geo.new()
	g.set_mat(46)
	for i in 3: g.card(Vector3.ZERO, 1.15, 0.85, i * PI / 3)
	var tuft := g.mesh()
	_lawn("Grass", tuft, "grass", 160, 0.7, {"tall": 0.95})
	_lawn("Near", tuft, "grass", 150, 0.32, {"tall": 0.62})
	_lawn("Lush", tuft, "grass", 200, 0.62, {"tall": 0.8})
	g = Geo.new()
	g.set_mat(3, Color.WHITE, 0, 0.8)
	g.blob(Vector3(0, 0.05, 0), Vector3(0.24, 0.15, 0.19), 7)
	g.blob(Vector3(0.27, 0.02, 0.1), Vector3(0.10, 0.07, 0.09), 9)
	_lawn("Stones", g.mesh(), "litter", 60, 1.5, {"want": 0.0})
	g = Geo.new()
	g.set_mat(54, Color(0.9, 0.84, 0.76), 0, 0.6)
	g.tube([[Vector3(-0.55, 0.03, 0), 0.022, 0.022], [Vector3(0, 0.05, 0.07), 0.018, 0.018], [Vector3(0.5, 0.03, -0.04), 0.008, 0.008]], 5, false)
	g.tube([[Vector3(0.05, 0.05, 0.06), 0.012, 0.012], [Vector3(0.3, 0.1, 0.3), 0.005, 0.005]], 4, false)
	g.tube([[Vector3(-0.3, 0.02, 0.35), 0.015, 0.015], [Vector3(0.12, 0.03, 0.5), 0.007, 0.007]], 4, false)
	_lawn("Sticks", g.mesh(), "litter", 50, 1.3, {"want": 1.0})
	g = Geo.new()
	g.set_mat(62, Color(0.95, 1, 0.85))
	for i in 3: g.card(Vector3(0, -0.03, 0), 0.85, 0.6, i * PI / 3)
	_lawn("Ferns", g.mesh(), "litter", 56, 1.25, {"want": 2.0})
func _lawn(nm: String, mesh: Mesh, sh: String, n: int, st: float, p: Dictionary) -> void:
	var m := mat(sh)
	m.set_shader_parameter("hmap", htex)
	m.set_shader_parameter("gmap", gtex)
	m.set_shader_parameter("range", n * st)
	m.set_shader_parameter("cell", st)
	for k: String in p: m.set_shader_parameter(k, p[k])
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = n * n
	var bf := PackedFloat32Array()
	bf.resize(n * n * 12)
	var k := 0
	for j in n:
		for i in n:
			bf[k] = 1
			bf[k + 5] = 1
			bf[k + 10] = 1
			bf[k + 3] = i * st
			bf[k + 11] = j * st
			k += 12
	mm.buffer = bf
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3(-9000, -200, -9000), Vector3(18000, 1200, 18000))
	mi.name = nm
	lawn[nm] = mi
	outdoor.add_child(mi)

# ---- sky and weather ----
func _sky() -> void:
	m_sky = ShaderMaterial.new()
	m_sky.shader = load("res://shaders/sky.gdshader")
	m_sky.set_shader_parameter("noi", noi)
	var sk := Sky.new()
	sk.sky_material = m_sky
	sk.radiance_size = Sky.RADIANCE_SIZE_128
	sk.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	env.background_mode = Environment.BG_SKY
	env.sky = sk
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_white = 6.0
	env.tonemap_exposure = 0.95
	env.fog_enabled = true
	env.fog_aerial_perspective = 0.5
	env.adjustment_enabled = true

	var we := WorldEnvironment.new()
	we.environment = env
	Look.make(we)
	m_mist = ShaderMaterial.new()
	m_mist.shader = load("res://shaders/mist.gdshader")
	for a: Array in [["noi", noi], ["hmap", htex], ["lowmap", lowtex]]: m_mist.set_shader_parameter(a[0], a[1])
	mist_box.shape = RenderingServer.FOG_VOLUME_SHAPE_WORLD
	mist_box.material = m_mist
	add_child(mist_box)
	add_child(we)
	sun.shadow_enabled = true
	sun.shadow_bias = 0.06
	sun.shadow_normal_bias = 1.6
	sun.light_angular_distance = 0.5
	sun.light_volumetric_fog_energy = 1.0
	add_child(sun)
func _falls() -> void:
	for k: Array in [["rain", 3200, 0.9, Vector3(0.006, 0.62, 0.006), Color(0.62, 0.68, 0.76, 0.20), 26.0], ["snow", 1500, 6.0, Vector3(0.05, 0.05, 0.05), Color(1, 1, 1, 0.95), 2.4], ["ash", 700, 8.0, Vector3(0.045, 0.045, 0.045), Color(0.25, 0.22, 0.21, 0.9), 1.4]]:
		var p := GPUParticles3D.new()
		p.amount = k[1]
		p.lifetime = k[2]
		p.preprocess = k[2]
		var pm := ParticleProcessMaterial.new()
		pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		pm.emission_box_extents = Vector3(22, 1, 22)
		pm.direction = Vector3(0.12, -1, 0.05)
		pm.spread = 3.0 if k[0] == "rain" else 25.0
		pm.initial_velocity_min = k[5] * 0.8
		pm.initial_velocity_max = k[5] * 1.2
		pm.gravity = Vector3.ZERO
		if k[0] != "rain":
			pm.turbulence_enabled = true
			pm.turbulence_noise_strength = 0.6
			pm.turbulence_influence_max = 0.12
		p.process_material = pm
		var b := BoxMesh.new()
		b.size = k[3]
		var m := StandardMaterial3D.new()
		m.albedo_color = k[4]
		m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL if k[0] != "rain" else BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		b.material = m
		p.draw_pass_1 = b
		p.emitting = false
		p.visibility_aabb = AABB(Vector3(-30, -30, -30), Vector3(60, 60, 60))
		p.local_coords = false
		p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(p)
		fall[k[0]] = p
	_air()
func _air() -> void:  # what floats: seeds by day, fireflies by night, embers in the burnt land, dust under the earth
	air = GPUParticles3D.new()
	air.amount = 260
	air.lifetime = 9.0
	air.preprocess = 9.0
	air.visibility_aabb = AABB(Vector3(-30, -30, -30), Vector3(60, 60, 60))
	air.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(17, 5, 17)
	pm.spread = 180
	pm.initial_velocity_min = 0.05
	pm.initial_velocity_max = 0.4
	pm.gravity = Vector3.ZERO
	pm.scale_min = 0.4
	pm.scale_max = 1.3
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.7
	pm.turbulence_noise_scale = 3.0
	pm.turbulence_influence_max = 0.1
	var gr := Gradient.new()
	gr.offsets = PackedFloat32Array([0.0, 0.2, 0.5, 0.8, 1.0])
	gr.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 0.5), Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	var gt := GradientTexture1D.new()
	gt.gradient = gr
	pm.color_ramp = gt
	air.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.035, 0.035)
	q.material = Fx.pmat(Color.WHITE, true)
	air.draw_pass_1 = q
	add_child(air)
func _floats(cam: Vector3, day: float) -> void:
	var k := "dust" if G.inside else "ember" if region == 4 else "" if wet > 0.3 or season() == 3 or region == 0 else "seed" if day > 0.35 else "fly" if day < 0.1 and region in [1, 2, 3, 6, 8] else ""
	air.position = cam + Vector3(0, 1.0, 0)
	if k == air_k: return
	air_k = k
	air.emitting = k != ""
	var o: Array = {"dust": [Color(0.75, 0.62, 0.45, 0.35), 0.03, 140, 0.0], "ember": [Color(3.2, 1.0, 0.25, 1), 0.05, 260, 0.35], "seed": [Color(1.0, 0.93, 0.72, 0.5), 0.032, 130, 0.0], "fly": [Color(1.5, 2.4, 0.5, 1), 0.06, 90, 0.0]}.get(k, [])
	if o.is_empty(): return
	((air.draw_pass_1 as QuadMesh).material as StandardMaterial3D).albedo_color = o[0]
	(air.draw_pass_1 as QuadMesh).size = Vector2.ONE * o[1]
	air.amount = o[2]
	(air.process_material as ParticleProcessMaterial).gravity = Vector3(0.05, o[3] * 0.4, 0)
var flames: Array = []  # [lamp, how bright, a number of its own]
var fl_t := 0.0
func flame(o: OmniLight3D, inside := false) -> void:  # a lamp that burns: it flickers as fire does
	if o.light_color.r > o.light_color.b * 1.15: flames.append([o, o.light_energy, G.rng.randf() * 50.0, inside and o.omni_range >= 9.0])
func _flicker(dt: float, cam: Vector3) -> void:
	var t := Time.get_ticks_msec() * 0.001
	fl_t -= dt
	if fl_t <= 0:
		fl_t = 0.4
		flames = flames.filter(func(f: Array) -> bool: return is_instance_valid(f[0]) and not f[0].is_queued_for_deletion())
		var near: Array = []
		var top_: int = [0, 1, 3, 5][Look.v("shad")]
		for f: Array in flames:
			if f[3] and f[0].is_inside_tree(): near.append([f[0].global_position.distance_squared_to(cam) * (0.7 if f[0].shadow_enabled else 1.0), f[0]])
		near.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		for i in near.size(): near[i][1].shadow_enabled = i < top_ and near[i][0] < 700.0
	for f: Array in flames:
		if not is_instance_valid(f[0]) or not f[0].visible or f[0].global_position.distance_squared_to(cam) > 2500: continue
		var s: float = t + f[2]
		f[0].light_energy = f[1] * (0.90 + 0.07 * sin(s * 9.0 + sin(s * 5.3) * 2.0) + 0.06 * sin(s * 23.0 + sin(s * 11.0)) + 0.04 * sin(s * 3.1))
func ripple(p: Vector3, s: float) -> void:  # a ring runs over the water
	if rings.size() >= 8: rings.pop_front()
	rings.append(Vector4(p.x, p.z, 0.0, s))
func _ripples(dt: float, cam: Vector3) -> void:
	for i in rings.size(): rings[i].z += dt
	while rings.size() > 0 and rings[0].z > 4.0: rings.pop_front()
	ring_t -= dt
	if ring_t <= 0:
		ring_t = 0.32
		for a: Variant in G.actors:
			if not is_instance_valid(a) or a.global_position.distance_squared_to(cam) > 900: continue
			var p: Vector3 = a.global_position
			var y := water_y(p)
			if y > -900 and y > p.y - 0.05 and y < p.y + a.tall + 0.4:
				var sp: float = Vector2(a.velocity.x, a.velocity.z).length()
				if sp > 0.6 or G.rng.randf() < 0.12: ripple(p, clampf(0.25 + sp * 0.16, 0.2, 1.0))
	var o := PackedVector4Array(rings)
	o.resize(8)
	for m: ShaderMaterial in [m_water, m_river]: m.set_shader_parameter("rings", o)
func next_weather() -> void:  # rain and snow come to every land, each in its season
	var y := season()
	var t: Array = [["clear", "clear", "cloud", "rain", "rain", "storm", "fog"], ["clear", "clear", "clear", "cloud", "rain", "storm"], ["clear", "cloud", "cloud", "rain", "rain", "fog", "storm"], ["snow", "snow", "snow", "cloud", "blizzard", "clear"]][y].duplicate()
	match region:
		0:
			if y in [0, 2]: t += ["snow", "snow"]
		2: t += ["fog", "fog"] if y != 3 else ["fog"]
		4: t += ["ash", "ash"]
		7: t += ["cloud", "fog"]
		9: t += ["storm"] if y != 3 else ["blizzard"]
	weather = G.pick(t) if not G.on else t[int(G.h1(int(G.s.time / 2.0), region) * 997) % t.size()]  # online the sky is the same for everyone in a region
	if y == 3 and last_y != 3 and last_y >= 0: weather = "snow"  # winter announces itself
	last_y = y
	w_t = G.rng.randf_range(1.0, 2.8) if not G.on else 2.0 - fposmod(G.s.time, 2.0) + 0.01
var last_y := -1
const YEAR := 10.0  # a season lasts ten minutes, which is ten hours of the clock
func season() -> int:  # spring, summer, autumn, winter
	return int(G.s.get("time", 0.0) / YEAR) % 4
func season_mix() -> float:  # 0 all through a season, rising to 1 in its last minute and a half
	return smoothstep(0.85, 1.0, fposmod(G.s.get("time", 0.0) / YEAR, 1.0))
func snow_goal() -> float:
	var a: float = [0.0, 0.0, 0.0, 1.0][season()]
	if region == 0: a = [0.55, 0.0, 0.4, 1.0][season()]
	return a
func sky_tick
(dt: float, cam: Vector3) -> void:
	var hr := G.hour()
	var a := (hr - 6.0) / 12.0 * PI
	var sd := Vector3(cos(a), sin(a) * 0.86, 0.42).normalized()
	var e := sd.y
	var day := smoothstep(-0.08, 0.22, e)
	var night := smoothstep(0.02, -0.16, e)
	var dusk := smoothstep(-0.2, 0.04, e) * smoothstep(0.42, 0.06, e)
	w_t -= dt / 60.0 * G.cfg.get("timescale", 1.0)
	if w_t <= 0 or (last_y >= 0 and season() != last_y and G.game.playing):
		next_weather()
	var tg: Dictionary = {"clear": [0.18, 0, 0, 0, 0.0, 0.8], "cloud": [0.62, 0, 0, 0, 0.1, 1.2], "rain": [0.9, 1, 0, 0, 0.35, 1.5], "storm": [1.0, 1, 0, 0, 0.45, 2.6], "snow": [0.8, 0, 1, 0, 0.45, 1.0], "blizzard": [1.0, 0, 1, 0, 1.6, 3.0], "ash": [0.7, 0, 0, 1, 0.6, 1.0], "fog": [0.7, 0, 0, 0, 1.7, 0.4]}
	var q: Array = tg[weather]
	var r := 1.0 - exp(-dt * 0.12)
	cover = lerpf(cover, q[0], r)
	wet = lerpf(wet, q[1], r)
	if G.game.playing: snowy = move_toward(snowy, snow_goal(), dt / (70.0 if snow_goal() > snowy else 55.0) * G.cfg.get("timescale", 1.0))  # it settles in a minute or so, and melts as slowly
	ash = lerpf(ash, q[3], r)
	fogx = lerpf(fogx, q[4], r)
	wind = lerpf(wind, q[5], r)
	drift += dt * 0.006 * wind
	bolt = maxf(0, bolt - dt * 4.0)
	if weather == "storm" and G.rng.randf() < dt * 0.11:
		bolt = 1.0
		m_sky.set_shader_parameter("strike", Vector2(G.rng.randf_range(-PI, PI), G.rng.randf()))
		get_tree().create_timer(G.rng.randf_range(0.4, 2.5)).timeout.connect(func() -> void: G.sfx("thunder", Vector3.INF, -4 if not G.inside else -16, G.rng.randf_range(0.8, 1.1)))
	var gl := cover * 0.75
	var top := Color(0.030, 0.044, 0.085).lerp(Color(0.17, 0.36, 0.66), day).lerp(Color(0.19, 0.25, 0.46), dusk * 0.8)
	var hor := Color(0.075, 0.095, 0.145).lerp(Color(0.66, 0.76, 0.85), day).lerp(Color(0.98, 0.62, 0.38), dusk * 0.85)
	var gray := Color(0.03, 0.035, 0.05).lerp(Color(0.5, 0.54, 0.58), day)
	if region == 4:
		gray = gray.lerp(Color(0.3, 0.14, 0.09), 0.5)
		hor = hor.lerp(Color(0.5, 0.2, 0.1) * maxf(day, 0.2), 0.45)
	if region == 7:
		gray = gray.lerp(Color(0.32, 0.33, 0.24) * maxf(day, 0.1), 0.5)
		hor = hor.lerp(gray, 0.4)
	top = top.lerp(gray * 0.7, gl)
	hor = hor.lerp(gray, gl)
	var sc := Color(1, 0.95, 0.84).lerp(Color(1, 0.5, 0.2), dusk)
	var up := e > -0.03
	var ld := sd if up else -sd
	if ld.y < 0.06:
		ld.y = 0.06
	sun.basis = Basis.looking_at(-ld.normalized(), Vector3(0, 0, 1) if absf(ld.y) > 0.9 else Vector3.UP)
	sun.light_color = sc if up else Color(0.66, 0.76, 1.0)
	sun.light_energy = (smoothstep(-0.03, 0.15, e) * 1.8 if up else smoothstep(-0.03, -0.18, e) * 0.62) * (1.0 - cover * 0.70) + bolt * 1.2
	var amb := Color(0.30, 0.35, 0.50).lerp(Color(0.56, 0.62, 0.74), day).lerp(Color(0.62, 0.52, 0.56), dusk * 0.7)
	sky_amb = amb
	var ins := G.inside != null
	RenderingServer.global_shader_parameter_set(&"w_sun", ld.normalized())
	var cl := Vector4(drift * 0.8, drift * 0.3, cover, (1.0 - smoothstep(0.75, 1.0, cover)) * 0.72 * smoothstep(0.02, 0.2, absf(e)))
	RenderingServer.global_shader_parameter_set(&"w_cloud", cl)
	_floats(cam, day)
	_flicker(dt, cam)
	if not ins: _ripples(dt, cam)
	Look.tick(dt, self)
	if Look.post:
		Look.post.sun_v = Vector4(ld.normalized().x, ld.normalized().y, ld.normalized().z, 0.0 if ins else clampf(sun.light_energy * 0.6, 0, 1) * (1.0 - cover * 0.8))
		Look.post.sun_c = sun.light_color.srgb_to_linear() * (1.0 if up else 0.35)
		Look.post.under = 1.0 if not ins and cam.y < water_y(cam) else 0.0
		Look.post.grade = Vector4(0.10, 0.8, 0.55, 1.0) if not ins else Vector4(0.05, 0.35, 0.8, 1.0)
	outdoor.visible = not ins
	sun.visible = not ins
	for k: String in fall:
		var p: GPUParticles3D = fall[k]
		var am: float = {"rain": q[1], "snow": q[2], "ash": q[3]}[k]
		p.emitting = am > 0.5 and not ins
		p.visible = not ins
		p.position = cam + Vector3(0, 11, 0)
	RenderingServer.global_shader_parameter_set(&"w_night", night)
	RenderingServer.global_shader_parameter_set(&"w_wet", wet)
	RenderingServer.global_shader_parameter_set(&"w_snow", clampf(snowy, 0, 1))
	RenderingServer.global_shader_parameter_set(&"w_wind", wind)
	RenderingServer.global_shader_parameter_set(&"w_eye", cam)
	var tints := [Vector3(0.98, 1.08, 0.9), Vector3(1, 1, 1), Vector3(1.38, 0.86, 0.5), Vector3(0.9, 0.84, 0.76)]
	var ss: Vector3 = (tints[season()] as Vector3).lerp(tints[(season() + 1) % 4], season_mix())
	RenderingServer.global_shader_parameter_set(&"w_bare", lerpf([0.12, 0.0, 0.25, 0.92][season()], [0.0, 0.25, 0.92, 0.12][season()], season_mix()))
	RenderingServer.global_shader_parameter_set(&"w_season", ss)
	if ins:
		var th := G.inside.theme
		env.background_mode = Environment.BG_COLOR
		env.background_color = th.fog
		env.ambient_light_color = th.amb
		env.ambient_light_energy = th.get("ae", 3.4 if G.inside.dungeon else 1.75)
		env.fog_light_color = th.fog
		env.fog_density = th.get("fd", 0.012)
		env.fog_sky_affect = 1.0
		env.fog_height_density = 0.0
		var am: Color = env.ambient_light_color.srgb_to_linear() * env.ambient_light_energy
		var dk := 0.62 if G.inside.dungeon else 0.85
		_hemi(am * 0.80 * dk, am * 0.42 * dk, Color.BLACK)
		m_mist.set_shader_parameter("inside", 1.0)
		m_mist.set_shader_parameter("haze", 0.020 if G.inside.dungeon else 0.010)
		m_mist.set_shader_parameter("tint", (th.fog as Color).lerp(Color(0.8, 0.78, 0.74), 0.55))
		return
	env.background_mode = Environment.BG_SKY
	env.ambient_light_color = amb
	env.ambient_light_energy = lerpf(1.15, 0.68, day) + bolt
	var li := amb.srgb_to_linear() * env.ambient_light_energy * lerpf(1.0, 0.82, cover * day)
	var sl := sun.light_color.srgb_to_linear() * sun.light_energy
	var lc := fogc.srgb_to_linear()
	_hemi(li.lerp(top.srgb_to_linear() * 1.5, 0.25 * day) * 1.12, li * 0.30 + Color(0.21, 0.17, 0.10) * sl * clampf(ld.y, 0.1, 1.0) * 0.30, lc * dusk * 0.55 + sl * 0.03)
	var under: bool = cam.y < water_y(cam)
	fogc = hor.lerp(top, 0.25)
	if region == 2:
		fogc = fogc.lerp(Color(0.34, 0.40, 0.42) * maxf(day, 0.18), 0.55)
	m_sky.set_shader_parameter("sunk", 1.0 if under else 0.0)
	m_sky.set_shader_parameter("murk", Color(0.34, 0.45, 0.54) * maxf(day, 0.15))
	env.fog_light_color = Color(0.03, 0.12, 0.15) * maxf(day, 0.15) if under else fogc
	env.fog_density = 0.12 if under else 0.00019 + fogx * 0.0034 + (0.0012 if region == 2 else 0.0004 if region in [4, 7] else 0.0)
	if not under: env.fog_density *= lerpf(1.0, 0.5, smoothstep(40.0, 220.0, cam.y - height(cam.x, cam.z)))  # from high up one sees far
	env.fog_sky_affect = 1.0 if under else clampf(fogx * 0.6, 0.0, 0.85)
	env.fog_height = 14.0
	env.fog_height_density = (0.02 if m_volume() else 0.045) if region == 2 and not under else 0.0
	env.fog_sun_scatter = 0.22 * (1.0 - cover)
	var early := smoothstep(4.0, 6.0, hr) * smoothstep(10.5, 7.5, hr) + night * 0.55 + dusk * 0.35  # mist rises at night and burns off in the morning
	m_mist.set_shader_parameter("inside", 0.0)
	m_mist.set_shader_parameter("haze", 0.0 if under else 0.0012 + 0.0014 * dusk + fogx * 0.011)
	m_mist.set_shader_parameter("mist", 0.0 if under else (0.006 + 0.034 * early + fogx * 0.05 + wet * 0.010 + (0.05 if region == 2 else 0.0)) * (1.0 - 0.3 * clampf(wind - 1.0, 0.0, 1.0)))
	m_mist.set_shader_parameter("tint", Color(0.92, 0.95, 1.0).lerp(Color(0.62, 0.68, 0.55), 0.6 if region == 2 else 0.0))
	m_mist.set_shader_parameter("cloud", cl)
	m_mist.set_shader_parameter("sun", ld.normalized())
	m_mist.set_shader_parameter("beam", day)
	env.volumetric_fog_ambient_inject = 0.0
	env.volumetric_fog_emission = Color.BLACK
	env.volumetric_fog_sky_affect = 0.35
	for d: Array in [["top", top], ["hor", hor], ["sun_c", sc], ["sun_d", sd], ["night", night], ["cover", cover], ["drift", drift], ["bolt", bolt], ["ember", 1.0 if region == 4 else 0.0], ["cloud", cl]]:
		m_sky.set_shader_parameter(d[0], d[1])
	for m: ShaderMaterial in [m_water, m_river]:
		m.set_shader_parameter("sky_col", hor.lerp(top, 0.55))
		for d: Array in [["top", top], ["hor", hor], ["sun_c", sun.light_color * (1.0 if up else 0.35)], ["sun_d", ld.normalized()], ["cover", cover]]: m.set_shader_parameter(d[0], d[1])
		m.set_shader_parameter("deep", (Color(0.10, 0.10, 0.05) if region == 2 else Color(0.03, 0.12, 0.17)) * (0.1 + 0.9 * sqrt(clampf(day, 0, 1))))
		m.set_shader_parameter("shallow", (Color(0.2, 0.2, 0.09) if region == 2 else Color(0.13, 0.36, 0.36)) * (0.1 + 0.9 * sqrt(clampf(day, 0, 1))))
	sea.position = Vector3(snappedf(cam.x, 3), 0, snappedf(cam.z, 3))

func m_volume() -> bool: return env.volumetric_fog_enabled
func _hemi(a: Color, b: Color, c: Color) -> void:  # light from above, light thrown back by the ground, glow of the low sun
	for k: Array in [[&"w_sky", a], [&"w_gnd", b], [&"w_low", c]]: RenderingServer.global_shader_parameter_set(k[0], Vector3(k[1].r, k[1].g, k[1].b))

# ---- streaming ----
func _task(key: Variant, f: Callable) -> void:
	if busy.has(key):
		return
	busy[key] = true
	tasks.append(WorkerThreadPool.add_task(func() -> void: var r: Variant = f.call(); mx.lock(); done.append([key, r]); mx.unlock()))
func tick(dt: float, cam: Vector3) -> void:
	for id: int in sites:
		if sites[id].bodies.size() > 0:
			var t3 := Time.get_ticks_usec()
			sites[id].more()
			if G.testing() and Time.get_ticks_usec() - t3 > 25000: print("INFO slow square %s %d ms at %d" % [sites[id].place.name, (Time.get_ticks_usec() - t3) / 1000, Time.get_ticks_msec()])
			break
	sky_tick(dt, cam)
	if tasks.size() > 40:
		_reap()
	var t0 := Time.get_ticks_usec()
	while done.size() > 0 and Time.get_ticks_usec() - t0 < 3000:
		mx.lock()
		var r: Array = done.pop_front()
		mx.unlock()
		busy.erase(r[0])
		var t1 := Time.get_ticks_usec()
		_finish(r[0], r[1])
		if G.testing() and Time.get_ticks_usec() - t1 > 25000: print("INFO slow piece %s %d ms at %d" % [r[0], (Time.get_ticks_usec() - t1) / 1000, Time.get_ticks_msec()])
	if G.inside:
		return
	tmr -= dt
	if tmr > 0:
		return
	tmr = 0.2
	var t2 := Time.get_ticks_usec()
	stream(cam)
	if G.testing() and Time.get_ticks_usec() - t2 > 25000: print("INFO slow stream %d ms at %d" % [(Time.get_ticks_usec() - t2) / 1000, Time.get_ticks_msec()])
func stream(cam: Vector3) -> void:
	region = region_at(cam)
	var T := [Time.get_ticks_usec()]
	if last.distance_to(cam) > 24:
		last = cam
		_retile(cam)
	T.append(Time.get_ticks_usec())
	var c := Vector2i(floori((cam.x + OX) / 64), floori((cam.z + OZ) / 64))
	var near := 1 if cam.distance_to(was) > 22.0 and was != Vector3.INF and not hurry else 2  # in fast flight only the ground right below needs to be solid
	was = cam
	var fast := near == 1
	var left := 5 if fast else 9999  # so much may be cleared away or begun in one go
	for dz in range(-near, near + 1):
		for dx in range(-near, near + 1):
			var k := c + Vector2i(dx, dz)
			if not cols.has(k) and k.x >= 0 and k.y >= 0:
				_collide(k)
	for k: Vector2i in cols.keys():
		if maxi(absi(k.x - c.x), absi(k.y - c.y)) > 4:
			cols[k].queue_free()
			cols.erase(k)
	T.append(Time.get_ticks_usec())
	var pc := Vector2i(floori((cam.x + OX) / PC), floori((cam.z + OZ) / PC))
	var R := ceili(tree_near / PC)
	for dz in range(-R, R + 1):
		for dx in range(-R, R + 1):
			var k := pc + Vector2i(dx, dz)
			if k.x < 0 or k.y < 0 or k.x >= CW or k.y >= CH or props.has(k):
				continue
			_task(k, Flora.chunk.bind(self, k))
	for k: Vector2i in props.keys():
		var m := maxi(absi(k.x - pc.x), absi(k.y - pc.y))
		if m > R + 1:
			if left <= 0: continue
			left -= 1
			_drop_prop(k)
		elif m <= 1:
			if not fast: Flora.body_on(self, k)
		elif m > 2:
			Flora.body_off(self, k)
	var fc := Vector2i(floori((cam.x + OX) / 512), floori((cam.z + OZ) / 512))
	for dz in range(-6, 7):
		for dx in range(-6, 7):
			var k := Vector3i(fc.x + dx, fc.y + dz, 1 if maxi(absi(dx), absi(dz)) <= 2 else 2)
			if k.x < 0 or k.y < 0 or k.x >= 34 or k.y >= 33 or fars.has(k):
				continue
			_task(k, Flora.far.bind(self, k))
	for k: Vector3i in fars.keys():
		var m := maxi(absi(k.x - fc.x), absi(k.y - fc.y))
		if fast and left <= 0: break
		if m > 7 or ((k.z == 1) != (m <= 2) and fars.has(Vector3i(k.x, k.y, 3 - k.z))):
			left -= 1
			_drop_far(k)
	T.append(Time.get_ticks_usec())
	var due: Array = []
	left = 1 if fast else 9999
	for p: Dictionary in places:
		if absf(p.x - cam.x) > 1700 or absf(p.z - cam.z) > 1700:
			if left > 0 and sites.has(p.id):
				left -= 1
				sites[p.id].drop()
				sites.erase(p.id)
			continue
		var d := Vector2(p.x - cam.x, p.z - cam.z).length()
		var lim: float = {"city": 1500.0, "castle": 1200.0, "town": 900.0, "arena": 1000.0, "ruin": 900.0, "rest": 330.0}.get(p.type, 480.0)
		if d < lim and not sites.has(p.id):
			if not busy.has(p.id): due.append([d - p.rad, p])
		elif sites.has(p.id):
			if d > lim + 200:
				if left <= 0: continue
				left -= 1
				sites[p.id].drop()
				sites.erase(p.id)
			else:
				sites[p.id].tick(d)
	due.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var going := 0  # what is being built right now; a city keeps the processor as busy as three hamlets
	for k: Variant in busy:
		if k is int: going += 3 if places[k].type == "city" else 1
	for a: Array in due:
		var one := 3 if a[1].type == "city" else 1
		if going > 0 and going + one > 4 and a[0] > 160.0 and not hurry: break
		going += one
		_task(a[1].id, _raise.bind(a[1]))
	T.append(Time.get_ticks_usec())
	if G.testing() and T[4] - T[0] > 25000: print("INFO stream parts: land %d solid %d trees %d places %d" % [(T[1] - T[0]) / 1000, (T[2] - T[1]) / 1000, (T[3] - T[2]) / 1000, (T[4] - T[3]) / 1000])
func _raise(p: Dictionary) -> Site:
	var s := Sites.build(p, self)
	s.bake()
	return s
func _drop_prop(k: Vector2i) -> void:
	Flora.body_off(self, k)
	for n: Node in props[k].nodes:
		n.queue_free()
	props.erase(k)
func _finish(key: Variant, r: Variant) -> void:
	if key is Vector2i:
		var nodes: Array = []
		for kd: int in r.buf:
			var mi := _multi(kinds[kd], r.buf[kd], m_leaf)
			if kd in [9, 11, 13, 14, 22, 23, 24, 26]:
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			nodes.append(mi)
			r.mm[kd] = mi.multimesh
		r.nodes = nodes
		props[key] = r
	elif key is Vector3i:
		var nodes: Array = []
		for i in 2:
			if r[i].size() > 0:
				var mi := _multi(far_m[i], r[i], m_far)
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				nodes.append(mi)
		if nodes.is_empty():
			nodes.append(Node3D.new())
			outdoor.add_child(nodes[0])
		fars[key] = nodes
	elif key is int:
		var st: Site = r
		st.place_nodes(self)
		sites[key] = st
func _multi(m: ArrayMesh, b: PackedFloat32Array, mt: Material) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = m
	mm.instance_count = b.size() / 12
	mm.buffer = b
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mt
	outdoor.add_child(mi)
	return mi
func settle(cam: Vector3) -> void:  # finish loading everything close by, used on new game, load and fast travel
	last = Vector3.INF
	hurry = true
	stream(cam)
	var t := Time.get_ticks_msec()
	var waits := func() -> bool:  # what lies far off may come later
		for k: Variant in busy:
			if not k is int or Vector2(places[k].x - cam.x, places[k].z - cam.z).length() < 420: return true
		return false
	while waits.call() and Time.get_ticks_msec() - t < 12000:
		while done.size() > 0:
			mx.lock()
			var r: Array = done.pop_front()
			mx.unlock()
			busy.erase(r[0])
			_finish(r[0], r[1])
		await get_tree().process_frame
	for id: int in sites:
		if sites[id].bodies.size() > 0 and Vector2(places[id].x - cam.x, places[id].z - cam.z).length() < 500: sites[id].more(true)
	stream(cam)
	hurry = false
func _exit_tree() -> void:
	for t in tasks:
		WorkerThreadPool.wait_for_task_completion(t)
func _drop_far(k: Vector3i) -> void:
	for n: Node in fars[k]:
		n.queue_free()
	fars.erase(k)
func _reap() -> void:
	var keep: Array[int] = []
	for t in tasks:
		if WorkerThreadPool.is_task_completed(t):
			WorkerThreadPool.wait_for_task_completion(t)
		else:
			keep.append(t)
	tasks = keep
