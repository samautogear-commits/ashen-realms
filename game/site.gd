class_name Site extends RefCounted
var place: Dictionary
var pos: Vector3
var g := Geo.new()  # the great shapes, seen from afar
var d := Geo.new()  # small things, drawn only close by
var cells := {}  # both, cut into squares so that only what is in view gets drawn
var plan: Burg.Plan
var base := Transform3D.IDENTITY
var buggy: Array = []
var horses := Transform3D.IDENTITY
var walks: Array = []
var herd: Array = []
var beasts: Array = []  # sheep, cows, hens: [kind, where]
var drill: Array = []
var towers: Array = []
var trees := {}
var sails: Array = []
var bodies: Array = []
var r: RandomNumberGenerator
var gy: Callable
var node: Node3D
var spots: Array = []
var lights: Array = []
var smoke: Array = []
var homes: Array = []
var folk: Array = []
var stalls: Array = []
var plots: Array = []  # where players may open a business: [place, facing]
var gates: Array = []
var spawns: Array = []
var chests: Array = []
var breaks: Array = []
var live := false
var mine := false  # online: this game runs the creatures here
var actors: Array = []
var lamp: Array[OmniLight3D] = []
var body: StaticBody3D
var parent_w: World
func _init() -> void:
	d.solid = false
	cells[Vector2i(9999, 0)] = [g, d]
func use(p: Vector3) -> void:
	var k := Vector2i(floori(p.x / 72.0), floori(p.z / 72.0))
	if not cells.has(k):
		var e := Geo.new()
		e.solid = false
		cells[k] = [Geo.new(), e]
	g = cells[k][0]
	d = cells[k][1]
func tree(kind: int, p: Vector3, sc := 1.0) -> void:
	if not trees.has(kind): trees[kind] = []
	trees[kind].append(Transform3D(Basis(Vector3.UP, p.x * 3.1 + p.z).scaled(Vector3.ONE * sc), p - Vector3(0, 0.05, 0)))
	var f := g if g.solid else d
	for i in 4:  # a trunk to walk round
		var b := Basis(Vector3.UP, i * PI / 2)
		var o := p + b * Vector3(-0.3, 0, 0.3) * sc
		var u := b.x * 0.6 * sc
		f.faces.append_array([o, o + Vector3(0, 3, 0), o + u + Vector3(0, 3, 0), o, o + u + Vector3(0, 3, 0), o + u])
func route(a: Vector3, b: Vector3) -> Array:  # the way through the streets
	if plan == null: return [b]
	var inv := base.affine_inverse()
	var u := inv * a
	var v := inv * b
	var n := plan.nav
	var i := _open(Vector2i(floori(u.x / 2), floori(u.z / 2)))
	var j := _open(Vector2i(floori(v.x / 2), floori(v.z / 2)))
	if i.x > 9000 or j.x > 9000: return [b]
	var L: Array = []
	var ps := n.get_point_path(i, j, true)
	for k in range(1, ps.size()):
		if k + 1 < ps.size() and (ps[k] - ps[k - 1]).is_equal_approx(ps[k + 1] - ps[k]): continue
		L.append(ground(base * Vector3(ps[k].x, 0, ps[k].y)))
	if L.is_empty(): return [b]
	L[-1] = b
	return L
func _open(q: Vector2i) -> Vector2i:
	for rr in 4:
		for y in range(-rr, rr + 1):
			for x in range(-rr, rr + 1):
				var k := q + Vector2i(x, y)
				if maxi(absi(x), absi(y)) == rr and plan.nav.is_in_boundsv(k) and not plan.nav.is_point_solid(k): return k
	return Vector2i(9999, 9999)
func bake() -> void:  # the slow part, still on the worker
	for k: Vector2i in cells:
		var c: Array = cells[k]
		bodies.append([c[0].arrays() if c[0].v.size() > 0 else [], c[1].arrays() if c[1].v.size() > 0 else [], c[0].faces, c[0].lods(), c[1].lods()])
	cells.clear()
	g = null
	d = null
func _piece(b: Array, w: World) -> void:
	for i in 2:
		if b[i].is_empty(): continue
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b[i], [], b[3 + i])
		var mi := MeshInstance3D.new()
		mi.mesh = m
		mi.material_override = w.m_site
		if i == 1:
			mi.visibility_range_end = 100
			mi.visibility_range_end_margin = 12
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.add_child(mi)
	if b[2].size() > 0: World.static_body(b[2], node)
func more(all := false) -> bool:  # one square at a time, so that the game never stops to breathe
	while bodies.size() > 0 and is_instance_valid(node):
		_piece(bodies.pop_back(), parent_w)
		if not all: return true
	return bodies.size() > 0
func ground(
p: Vector3) -> Vector3:
	return Vector3(p.x, gy.call(p), p.z)
func place_nodes(w: World, par: Node3D = null) -> void:
	parent_w = w
	node = Node3D.new()
	(par if par else w.outdoor).add_child(node)
	if bodies.is_empty(): bake()
	if par: more(true)
	else: more()
	for kd: int in trees:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = w.kinds[kd]
		mm.instance_count = trees[kd].size()
		for i in trees[kd].size(): mm.set_instance_transform(i, trees[kd][i])
		var ti := MultiMeshInstance3D.new()
		ti.multimesh = mm
		ti.material_override = w.m_leaf
		node.add_child(ti)
	for a: Array in sails: _sail(w, a[0], a[1])
	for a: Array in beasts: Graze.put(node, a[0], a[1])
	for b: Array in breaks:
		Break.make(node, b[0], b[1], b[2])
	for i in chests.size():
		var c := Chest.make(node, chests[i][0], chests[i][1], "s%d_%d" % [place.id, i], place.lv, place.type in ["nest", "giantcamp"])
		spots.append(c.spot)
	for s in smoke:
		_smoke(s)
func _smoke(p: Vector3) -> void:
	var q := GPUParticles3D.new()
	q.amount = 10
	q.lifetime = 6
	q.preprocess = 6
	var m := ParticleProcessMaterial.new()
	m.direction = Vector3(0.3, 1, 0.1)
	m.spread = 8
	m.initial_velocity_min = 0.7
	m.initial_velocity_max = 1.1
	m.gravity = Vector3(0.15, 0.05, 0)
	m.scale_min = 0.6
	m.scale_max = 1.6
	q.process_material = m
	q.draw_pass_1 = Fx.puff_mesh()
	q.position = p
	q.visibility_range_end = 220
	q.visibility_aabb = AABB(Vector3(-6, -1, -6), Vector3(12, 14, 12))
	node.add_child(q)
func _sail(w: World, x: Transform3D, t: Color) -> void:  # the wings of a mill, turning in the wind
	var q := Geo.new()
	for i in 4:
		var b := Basis(Vector3.BACK, i * PI / 2)
		q.set_mat(26, Color(0.9, 0.82, 0.75))
		q.box(b * Vector3(0, 3.3, 0), Vector3(0.2, 6.6, 0.16), b, true)
		for k in 9: q.box(b * Vector3(0.62, 1.1 + k * 0.66, 0), Vector3(1.3, 0.07, 0.07), b, true)
		for e: float in [0.62, 1.24]: q.box(b * Vector3(e, 3.75, 0), Vector3(0.06, 5.4, 0.06), b, true)
		q.set_mat(32, t)
		q.box(b * Vector3(0.65, 3.8, -0.06), Vector3(1.15, 5.0, 0.03), b, true)
	q.set_mat(26)
	q.tube([[Vector3(0, 0, -1.6), 0.24, 0.24], [Vector3(0, 0, 0.3), 0.3, 0.3], [Vector3(0, 0, 0.45), 0.08, 0.08]], 8)
	var hub := Node3D.new()
	hub.transform = x
	node.add_child(hub)
	var mi := MeshInstance3D.new()
	mi.mesh = q.mesh()
	mi.material_override = w.m_site
	hub.add_child(mi)
	var tw := mi.create_tween().set_loops()
	tw.tween_property(mi, "rotation:z", TAU, 11.0).as_relative()
func lamps(
on: bool) -> void:
	if on and lamp.is_empty():
		for l: Array in lights:
			var o := OmniLight3D.new()
			o.light_color = l[1]
			o.omni_range = l[2]
			o.light_energy = 1.5
			o.position = l[0]
			o.distance_fade_enabled = true
			o.distance_fade_begin = 70
			o.distance_fade_length = 25
			o.set_meta("n", l[3])
			node.add_child(o)
			lamp.append(o)
			G.world.flame(o)
	elif not on:
		for o in lamp:
			o.queue_free()
	if not on:
		lamp.clear()
	var nt := G.is_night()
	for o in lamp:
		o.visible = nt or not o.get_meta("n")
func tick(d: float) -> void:
	lamps(d < place.rad + 130)
	if d < place.rad + 130 and not live and bodies.is_empty():
		live = true
		G.game.populate(self)
	elif d > place.rad + 230 and live:
		live = false
		clear()
	if d < place.rad + 25 and place.type != "rest" and not G.s.disc.has(str(place.id)):
		G.game.discover(place)
func clear() -> void:
	for a: Variant in actors:
		if is_instance_valid(a) and not a.keep:
			a.remove()
	actors.clear()
	mine = false
	if G.on:
		G.net.release("@%d" % place.id)
func drop() -> void:
	clear()
	if node:
		node.queue_free()
