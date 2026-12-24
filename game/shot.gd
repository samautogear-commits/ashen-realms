class_name Shot extends Node3D
# Arrows, bolts and thrown things. Gravity applies to physical shots.
var src: Actor
var vel: Vector3
var o: Dictionary
var life := 5.0
var stuck := false
func _ready() -> void:
	life = o.get("life", 5.0)
	var c: Color = o.get("c", Color.WHITE)
	if o.has("mesh"):
		var m := MeshInstance3D.new()
		m.mesh = o.mesh
		m.material_override = G.world.m_out
		m.scale = Vector3.ONE * o.get("sc", 1.0)
		add_child(m)
	else:
		var m := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2.ONE * o.get("sz", 0.2) * 2.6
		m.mesh = q
		var mt := Fx.pmat(c, true)
		mt.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		mt.albedo_texture = dot()
		m.material_override = mt
		add_child(m)
		if not o.get("ghost", false):
			Fx.trail(self, c, o.get("sz", 0.2))
			var l := OmniLight3D.new()
			l.light_color = c
			l.omni_range = 6
			l.light_energy = 2
			add_child(l)
	if o.has("el2"):
		Fx.trail(self, o.el2, 0.1, 14)
	_face()
static var _dot: GradientTexture2D
static func dot() -> Texture2D:
	if not _dot:
		_dot = GradientTexture2D.new()
		_dot.width = 12
		_dot.height = 12
		_dot.fill = GradientTexture2D.FILL_RADIAL
		_dot.fill_from = Vector2(0.5, 0.5)
		_dot.fill_to = Vector2(0.95, 0.5)
		var g := Gradient.new()
		g.set_color(0, Color.WHITE)
		g.set_color(1, Color(1, 1, 1, 0))
		_dot.gradient = g
	return _dot
func _face() -> void:
	if vel.length() > 0.1:
		look_at(global_position + vel, Vector3.UP if absf(vel.normalized().y) < 0.98 else Vector3.RIGHT)
func _physics_process(dt: float) -> void:
	life -= dt
	if life <= 0:
		queue_free()
		return
	if stuck:
		return
	if not is_instance_valid(src):
		src = null
	vel.y -= o.get("g", 0.0) * dt
	var a := global_position
	var b := a + vel * dt
	var best := 2.0
	var hit: Actor
	if o.get("ghost", false):
		global_position = b
		return
	for t in G.actors:
		if t == src or t.dead or (src and not Actor.foes(src, t)):
			continue
		var c := t.global_position
		var h := Geometry3D.get_closest_points_between_segments(a, b, c + Vector3(0, minf(0.2, t.tall * 0.3), 0), c + Vector3(0, t.tall * 0.95, 0))
		var r = t.rad + o.get("sz", 0.12)
		if h[0].distance_to(h[1]) < r:
			var u := a.distance_to(h[0]) / maxf(a.distance_to(b), 0.001)
			if u < best:
				best = u
				hit = t
	var q := PhysicsRayQueryParameters3D.create(a, b, 1)
	var w := get_world_3d().direct_space_state.intersect_ray(q)
	if w and (not hit or a.distance_to(w.position) < a.distance_to(hit.global_position) - hit.rad):
		global_position = w.position
		_end(null)
		return
	if hit:
		global_position = a.lerp(b, minf(best, 1))
		_end(hit)
		return
	global_position = b
	_face()
func _end(t: Actor) -> void:
	if o.has("r"):
		if src:
			Magic.blast(src, global_position, o.r, o.d, o.el, o.get("c", Color.WHITE))
		queue_free()
		return
	if t:
		var d: float = o.d
		var cr: bool = o.get("crit", false)
		if o.has("mesh") and global_position.y > t.global_position.y + t.tall * 0.82 and t.tall < 3:
			d *= 1.6
			cr = true
			if src == G.player:
				G.say("Headshot!", Color(1, 0.85, 0.5))
		if o.el == "phys":
			t.take(d, "phys", src, {"crit": cr, "proj": true, "knock": 2.0})
			G.sfx("arrow", global_position)
			if o.has("ench") and src:
				for e: Array in o.ench:
					Magic.strike(t, e[1], e[0], src)
		else:
			Magic.strike(t, d, o.el, src, {"knock": 2.0})
			Fx.burst(global_position, o.get("c", Color.WHITE), 18, 5, 0.12)
		if o.has("web") and not (src and src.remote):
			t.status("root", 3.0)
		queue_free()
	elif o.has("mesh") and not o.has("rock"):
		stuck = true
		life = 12
		G.sfx("arrow", global_position, -6)
	else:
		Fx.burst(global_position, o.get("c", Color.WHITE), 12, 4, 0.1)
		queue_free()
