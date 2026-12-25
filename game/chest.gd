class_name Chest extends Node3D
static var ms: Array[ArrayMesh] = []
var spot: Dictionary
var lid: MeshInstance3D
var id: String
var lv := 1
var rich := false
var lock := 0
static func make(par: Node3D, p: Vector3, yaw: float, i: String, l: int, rc: bool) -> Chest:
	if ms.is_empty():
		ms = Kit.chest_mesh()
	var c := Chest.new()
	c.id = i
	c.lv = l
	c.rich = rc
	c.position = p
	c.rotation.y = yaw
	par.add_child(c)
	var m := MeshInstance3D.new()
	m.mesh = ms[0]
	m.material_override = G.world.m_in if G.inside or p.y < -900 else G.world.m_out
	c.add_child(m)
	c.lid = MeshInstance3D.new()
	c.lid.mesh = ms[1]
	c.lid.material_override = m.material_override
	c.lid.position = Vector3(0, 0.54, -0.31)
	c.add_child(c.lid)
	var b := StaticBody3D.new()
	var q := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = Vector3(1, 0.8, 0.6)
	q.shape = s
	q.position.y = 0.4
	b.add_child(q)
	c.add_child(b)
	var h := G.h1(hash(i))
	c.lock = 0 if h < 0.5 else 1 + int(h * 3.99) - 1 if rc or h > 0.7 else 0
	if G.s.looted.has(i):
		c.lid.rotation.x = -1.7
	c.spot = {"pos": p + Vector3(0, 0.6, 0), "label": "Open chest", "kind": "chest", "chest": c, "id": i}
	return c
func open() -> void:
	G.sfx("door", global_position, -3, 0.75)
	var tw := create_tween()
	tw.tween_property(lid, "rotation:x", -0.12, 0.25).set_trans(Tween.TRANS_SINE)  # it sticks for a moment
	tw.tween_property(lid, "rotation:x", -1.85, 0.85).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(lid, "rotation:x", -1.7, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var l := OmniLight3D.new()  # gold shines back at whoever opens it
	l.light_color = Color(1.0, 0.74, 0.32)
	l.light_energy = 0.0
	l.omni_range = 2.4
	l.position = Vector3(0, 0.34, 0)
	add_child(l)
	var t2 := l.create_tween()
	t2.tween_interval(0.25)
	t2.tween_property(l, "light_energy", 2.6, 0.8)
	t2.tween_interval(6.0)
	t2.tween_property(l, "light_energy", 0.0, 2.0)
	t2.tween_callback(l.queue_free)
