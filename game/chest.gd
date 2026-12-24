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
	G.sfx("door", global_position, -6, 1.5)
	create_tween().tween_property(lid, "rotation:x", -1.7, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
