class_name Buggy extends Node3D
# A horse and wagon.  It waits on the square with its driver; hire it, and it rolls out along the highway with you on the bench.
var horse: Rig
var wheels: Array[MeshInstance3D] = []
var driver: Rig
var line: PackedVector3Array = []
var along := 0.0
var v := 0.0
var going := false
var gone := Callable()
var t := 0.0
static func wheel(g: Geo, p: Vector3, r: float, b: Basis) -> void:  # b.z is the axle
	g.set_mat(26, Color(0.95, 0.85, 0.75), 0, 0.8)
	for i in 14:
		var a := (i + 0.5) * TAU / 14
		g.box(p + b * Vector3(cos(a) * r * 0.93, sin(a) * r * 0.93, 0), Vector3(r * 0.14, TAU * r / 14 + 0.02, 0.09), b * Basis(Vector3.BACK, a), true)
	for i in 5: g.box(p, Vector3(r * 1.8, 0.05, 0.05), b * Basis(Vector3.BACK, i * PI / 5), true)
	g.set_mat(30, Color(0.4, 0.4, 0.42))
	g.box(p, Vector3(0.16, 0.16, 0.18), b, true)
func _ready() -> void:
	var g := Geo.new()
	g.solid = false
	g.set_mat(17, Color(0.75, 0.55, 0.42), 0, 1.4)
	g.box(Vector3(0, 0.95, 0.6), Vector3(1.6, 0.12, 3.0), Basis.IDENTITY, true)
	for s: float in [-1.0, 1.0]:
		g.set_mat(17, Color(0.62, 0.25, 0.2), 0, 1.4)
		g.box(Vector3(s * 0.8, 1.22, 0.75), Vector3(0.09, 0.5, 2.7), Basis.IDENTITY, true)
		g.set_mat(31, Color.WHITE, 0, 0.8)
		g.box(Vector3(s * 0.86, 1.44, 0.75), Vector3(0.03, 0.05, 2.7), Basis.IDENTITY, true)
		g.set_mat(26, Color(0.95, 0.85, 0.75))
		g.box(Vector3(s * 0.42, 0.9, -2.0), Vector3(0.09, 0.09, 2.6), Basis(Vector3.RIGHT, 0.03), true)
		g.box(Vector3(s * 0.72, 0.65, 1.5), Vector3(0.1, 0.5, 0.1))
		g.box(Vector3(s * 0.72, 0.65, -0.3), Vector3(0.1, 0.5, 0.1))
	g.set_mat(17, Color(0.62, 0.25, 0.2), 0, 1.4)
	g.box(Vector3(0, 1.22, 2.1), Vector3(1.6, 0.5, 0.09), Basis.IDENTITY, true)
	for z: float in [-0.45, 0.95]:  # two benches with cushions
		g.set_mat(17, Color(0.7, 0.55, 0.45), 0, 1.2)
		g.box(Vector3(0, 1.35, z), Vector3(1.5, 0.1, 0.45), Basis.IDENTITY, true)
		g.box(Vector3(0, 1.65, z + 0.24), Vector3(1.5, 0.5, 0.07), Basis.IDENTITY, true)
		g.set_mat(45, Color(0.45, 0.1, 0.12), 0, 0.8)
		g.box(Vector3(0, 1.43, z - 0.02), Vector3(1.3, 0.08, 0.36), Basis.IDENTITY, true)
	g.set_mat(26, Color(0.9, 0.8, 0.7))
	for x: float in [-0.74, 0.74]:
		for z: float in [0.2, 2.0]: g.box(Vector3(x, 2.1, z), Vector3(0.06, 1.7, 0.06))
	g.set_mat(32, Color(0.92, 0.86, 0.72), 0, 1.6)
	for i in 6:  # a hooped cloth roof
		var a0 := PI * i / 6
		var a1 := PI * (i + 1) / 6
		var p0 := Vector3(cos(a0) * 0.85, 2.85 + sin(a0) * 0.4, 2.15)
		var p1 := Vector3(cos(a1) * 0.85, 2.85 + sin(a1) * 0.4, 2.15)
		g.quad(p0, Vector3(0, 0, -2.15), p1 - p0)
		g.quad(p1, Vector3(0, 0, -2.15), p0 - p1)
	g.set_mat(42, Color(1, 0.85, 0.6), -2.6, 0.4)
	for s: float in [-0.78, 0.78]: g.box(Vector3(s, 1.75, -0.75), Vector3(0.14, 0.22, 0.14))
	_m(g, self)
	for q: Array in [[Vector3(-0.92, 0.55, 1.5), 0.55], [Vector3(0.92, 0.55, 1.5), 0.55], [Vector3(-0.92, 0.45, -0.3), 0.45], [Vector3(0.92, 0.45, -0.3), 0.45]]:
		var wg := Geo.new()
		wg.solid = false
		wheel(wg, Vector3.ZERO, q[1], Basis(Vector3.UP, PI / 2))
		var w := _m(wg, self)
		w.position = q[0]
		w.set_meta("r", q[1])
		wheels.append(w)
	horse = Rig.new()
	add_child(horse)
	var l: Dictionary = G.game.mount_look(["bay", "grey", "black", "gold"][absi(int(global_position.x)) % 4]).duplicate()
	l.saddle = false
	horse.build(l)
	horse.position = Vector3(0, 0, -2.5)
func _m(g: Geo, par: Node3D) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = g.mesh()
	m.material_override = G.world.m_out
	par.add_child(m)
	return m
func seat() -> Transform3D:
	return global_transform * Transform3D(Basis.IDENTITY, Vector3(0, 0.95, 0.95))
func _process(dt: float) -> void:
	t += dt
	var far := G.player and is_instance_valid(G.player) and global_position.distance_to(G.player.global_position) > 90
	if not going:
		if not far:
			horse.speed = 0.0
			horse.tick(dt)
		return
	v = minf(v + dt * 2.5, 9.0)
	along += v * dt
	var a := _at(along)
	var b := _at(along + 3.4)
	global_position = a
	var d := b - a
	if d.length() > 0.2: global_basis = global_basis.slerp(Basis.looking_at(d.normalized()), 1.0 - exp(-dt * 3.0)).orthonormalized()
	horse.speed = v
	horse.tick(dt)
	for w in wheels: w.rotate_object_local(Vector3.RIGHT, -v * dt / float(w.get_meta("r")))
	if driver:
		driver.sit = true
		driver.tick(dt)
	if (along > length() - 5 or t > 16.0) and gone.is_valid():
		var f := gone
		gone = Callable()
		f.call()
func length() -> float:
	var s := 0.0
	for i in line.size() - 1: s += line[i].distance_to(line[i + 1])
	return s
func _at(q: float) -> Vector3:
	for i in line.size() - 1:
		var l := line[i].distance_to(line[i + 1])
		if q <= l:
			var p := line[i].lerp(line[i + 1], q / maxf(l, 0.01))
			p.y = G.world.height(p.x, p.z) + 0.05
			return p
		q -= l
	return line[-1]
static func road(st: Site, from: Vector3, to: Vector3) -> PackedVector3Array:  # through the streets, out by the gate nearest to where we are going, and some way along
	var p := st.place
	var b := Burg.frame(p, 0)
	var best := Vector3(0, 0, 1)
	var far := INF
	for d: Vector3 in ([Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1)] if p.type == "city" else [Vector3(1, 0, 0), Vector3(-1, 0, 0)] if p.type == "town" else [Vector3(0, 0, 1)]):
		var e: Vector3 = b * (d * (p.rad + 9))
		if e.distance_to(to) < far:
			far = e.distance_to(to)
			best = d
	var o := PackedVector3Array([from])
	var end: Vector3 = b * (best * (p.rad + 9))
	if p.type != "castle":
		for v: Vector3 in st.route(from, b * (best * (p.rad - 6))): if v.distance_to(from) > 3: o.append(v)
	o.append(end)
	for i in 14: o.append(end + (b.basis * best) * (i + 1) * 9.0)
	return o
class Grazer extends Node3D:  # a horse that only stands there and looks good
	var rig := Rig.new()
	var kind := "bay"
	func _ready() -> void:
		add_child(rig)
		rig.build(G.game.mount_look(kind))
	func _process(dt: float) -> void:
		if G.player and is_instance_valid(G.player) and global_position.distance_to(G.player.global_position) < 70: rig.tick(dt)
# ---------- the people who sell horses and drive wagons, in every town and at every castle ----------
static func spot(st: Site) -> Transform3D:
	if not st.buggy.is_empty(): return st.buggy[0]
	var b := Burg.frame(st.place, 0)
	return b * Transform3D(Basis(Vector3.UP, PI), Vector3(11, 0, st.place.rad + 16))
static func has_them(p: Dictionary) -> bool: return p.type in ["city", "town", "castle"] and p.get("sub", "") != "under"
static func scene(st: Site) -> void:
	if not has_them(st.place): return
	var w := Buggy.new()
	var t := spot(st)
	t.origin = st.ground(t.origin) + Vector3(0, 0.05, 0)
	w.transform = t
	st.node.add_child(w)
	st.node.set_meta("buggy", w)
	var kinds := ["bay", "grey", "black", "gold", "bay", "elk"]
	var L: Array = []
	if st.horses != Transform3D.IDENTITY:
		for x: float in [-1.8, 1.8]: L.append(st.horses * Transform3D(Basis(Vector3.UP, PI), Vector3(x, 0, -0.2)))
		L.append(st.horses * Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-1.4, 0, 3.4)))
	for v: Variant in st.herd:
		if v is Vector3:
			for i in 3: L.append(Transform3D(Basis(Vector3.UP, i * 2.1), (v as Vector3) + Vector3(cos(i * 2.1), 0, sin(i * 2.1)) * 3.5))
	for i in mini(L.size(), 9):
		var h := Grazer.new()
		h.kind = kinds[(i + st.place.id) % 6]
		var q: Transform3D = L[i]
		q.origin = st.ground(q.origin)
		h.transform = Transform3D(q.basis.orthonormalized(), q.origin)
		st.node.add_child(h)
static func put(st: Site) -> void:
	if not has_them(st.place): return
	var p := st.place
	var t := spot(st)
	var a := t * Vector3(-2.0, 0, -1.2)
	var L: Array = [["driver", a, t.basis.get_euler().y + PI * 0.5, Color(0.36, 0.2, 0.16)]]
	if st.horses != Transform3D.IDENTITY: L.append(["ostler", st.horses * Vector3(1.4, 0, 3.6), st.horses.basis.get_euler().y + PI, Color(0.42, 0.38, 0.22)])
	for i in L.size():
		var q: Array = L[i]
		var at := st.ground(q[1])
		var m: Mob = G.game.person(q[0], p.id * 10 + 7000000 + i, p, at, {"post": at, "yaw": q[2], "tint": q[3]})
		m.rotation.y = q[2]
		m.home = at
		G.game.add_child(m)
		st.actors.append(m)
