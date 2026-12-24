class_name Mote extends MeshInstance3D
# A wisp of a fallen foe: red mends health, blue restores magicka, green restores stamina.
var k := 0
var t := 0.0
var v := Vector3.ZERO
const COL := [Color(1, 0.22, 0.16), Color(0.3, 0.5, 1), Color(0.4, 1, 0.35)]
static func drop(p: Vector3, n: int) -> void:
	var pl := G.player
	for i in n:
		var w := [1.15 - pl.hp / pl.mhp, 1.1 - pl.mp / pl.mmp, 0.9 - pl.sp / pl.msp]
		var x: float = G.rng.randf() * (maxf(w[0], 0) + maxf(w[1], 0) + maxf(w[2], 0))
		var m := Mote.new()
		m.k = 0 if x < maxf(w[0], 0) else 1 if x < maxf(w[0], 0) + maxf(w[1], 0) else 2
		m.mesh = Fx.quad()
		var mt := Fx.pmat(COL[m.k], true)
		mt.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		m.material_override = mt
		m.scale = Vector3.ONE * 0.42
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.v = Vector3(G.rng.randf_range(-2, 2), G.rng.randf_range(2.5, 4), G.rng.randf_range(-2, 2))
		G.game.add_child(m)
		m.global_position = p
func _process(dt: float) -> void:
	t += dt
	var p := G.player
	if not is_instance_valid(p) or t > 25 or p.dead:
		queue_free()
		return
	var d := p.mid() - global_position
	if t > 0.6 and d.length() < 9.0:
		v = v.lerp(d.normalized() * (7.0 + t * 4.0), 1.0 - exp(-dt * 8))
		if d.length() < 0.7:
			match k:
				0: p.hp = minf(p.mhp, p.hp + p.mhp * 0.06)
				1: p.mp = minf(p.mmp, p.mp + p.mmp * 0.09)
				2: p.sp = minf(p.msp, p.sp + p.msp * 0.3)
			G.sfx("pickup", p.mid(), -14, 1.5 + k * 0.2)
			queue_free()
			return
	else:
		v = v.lerp(Vector3(0, sin(t * 2.5) * 0.25, 0), 1.0 - exp(-dt * 3))
	global_position += v * dt
	if global_position.y < G.floor_y(global_position) + 0.5:
		global_position.y = G.floor_y(global_position) + 0.5
