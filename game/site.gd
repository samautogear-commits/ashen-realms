class_name Site extends RefCounted
var place: Dictionary
var pos: Vector3
var g := Geo.new()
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
func ground(p: Vector3) -> Vector3:
	return Vector3(p.x, gy.call(p), p.z)
func place_nodes(w: World, par: Node3D = null) -> void:
	parent_w = w
	node = Node3D.new()
	(par if par else w.outdoor).add_child(node)
	var mi := MeshInstance3D.new()
	mi.mesh = g.mesh()
	mi.material_override = w.m_out
	node.add_child(mi)
	if g.faces.size() > 0:
		body = World.static_body(g.faces, node)
	g = null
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
func lamps(on: bool) -> void:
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
	if d < place.rad + 130 and not live:
		live = true
		G.game.populate(self)
	elif d > place.rad + 230 and live:
		live = false
		clear()
	if d < place.rad + 25 and not G.s.disc.has(str(place.id)):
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
