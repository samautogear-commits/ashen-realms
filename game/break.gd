class_name Break extends StaticBody3D
# A pillar that bosses and heavy magic can shatter.
static var all: Array[Break] = []
var layer := 16
var h := 9.0
var gone := false
static func make(par: Node3D, p: Vector3, l: int, hh: float) -> void:
	var b := Break.new()
	b.layer = l
	b.h = hh
	b.position = p
	par.add_child(b)
	var g := Geo.new()
	Kit.pillar(g, hh, 0.95, l)
	var m := MeshInstance3D.new()
	m.mesh = g.mesh()
	m.material_override = G.world.m_out
	b.add_child(m)
	var c := CollisionShape3D.new()
	var s := CylinderShape3D.new()
	s.radius = 1.0
	s.height = hh
	c.shape = s
	c.position.y = hh / 2
	b.add_child(c)
func _enter_tree() -> void:
	all.append(self)
func _exit_tree() -> void:
	all.erase(self)
static func smash(p: Vector3, r: float) -> void:
	for b: Break in all.duplicate():
		if not b.gone and Vector2(b.global_position.x - p.x, b.global_position.z - p.z).length() < r + 1:
			b.shatter()
func shatter() -> void:
	gone = true
	G.sfx("boom", global_position, -3, 1.2)
	Fx.burst(global_position + Vector3(0, 2, 0), Color(0.6, 0.57, 0.53), 34, 7, 0.6, 1.6, -3, false)
	Fx.burst(global_position + Vector3(0, 2, 0), Color(0.4, 0.38, 0.35), 40, 8, 0.12, 1.2, -13, false)
	for i in 9:
		var r := RigidBody3D.new()
		var g := Geo.new()
		g.set_mat(layer, Color(0.9, 0.9, 0.9), 0, 1.6)
		var s := Vector3(G.rng.randf_range(0.5, 1.3), G.rng.randf_range(0.5, 1.5), G.rng.randf_range(0.5, 1.2))
		g.box(Vector3.ZERO, s, Basis.IDENTITY, true)
		var m := MeshInstance3D.new()
		m.mesh = g.mesh()
		m.material_override = G.world.m_out
		r.add_child(m)
		var c := CollisionShape3D.new()
		var b := BoxShape3D.new()
		b.size = s
		c.shape = b
		r.add_child(c)
		r.collision_layer = 0
		r.position = global_position + Vector3(G.rng.randf_range(-0.6, 0.6), i * h / 9 + 0.5, G.rng.randf_range(-0.6, 0.6))
		G.game.add_child(r)
		r.linear_velocity = Vector3(G.rng.randf_range(-5, 5), G.rng.randf_range(1, 5), G.rng.randf_range(-5, 5))
		r.angular_velocity = Vector3(G.rng.randf_range(-5, 5), 0, G.rng.randf_range(-5, 5))
		G.game.get_tree().create_timer(9 + i * 0.3).timeout.connect(r.queue_free)
	queue_free()
