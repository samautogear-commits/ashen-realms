class_name Slash extends MeshInstance3D
# The bright ribbon that a blade leaves in the air, and what an enchanted weapon gives off.
var rig: Rig
var hand: MeshInstance3D
var im := ImmediateMesh.new()
var pts: Array = []  # [age, near the grip, the point]
var tip := Vector3.ZERO
var mid_ := Vector3.ZERO
var col := Color(0.8, 0.86, 1.0, 0.34)
const LIFE := 0.11
const EC := {"fire": Color(1, 0.42, 0.1), "frost": Color(0.45, 0.8, 1), "shock": Color(0.72, 0.62, 1), "poison": Color(0.45, 0.95, 0.25), "leech": Color(1, 0.1, 0.15), "holy": Color(1, 0.86, 0.42)}
static func put(r: Rig, h: MeshInstance3D, it: Dictionary) -> void:
	for c in h.get_children(): c.queue_free()
	if h.mesh == null or DisplayServer.get_name() == "headless" or it.get("t", "") in ["bow", "crossbow"]: return
	var s := Slash.new()
	s.rig = r
	s.hand = h
	var bb := h.mesh.get_aabb()
	s.tip = Vector3(0, 0, bb.position.z)
	s.mid_ = Vector3(0, 0, bb.position.z * 0.5)
	var el := ""
	for e: String in it.get("e", {}):
		if EC.has(e):
			el = e
			break
	if el != "": s.col = Color(EC[el], 0.42)
	s.mesh = s.im
	s.material_override = Fx.mat(s.col, 2)
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.top_level = true
	h.add_child(s)
	if el != "": s._aura(el, bb)
func _aura(el: String, bb: AABB) -> void:
	var q := GPUParticles3D.new()
	q.amount = 16 if el != "fire" else 22
	q.lifetime = 0.7
	q.local_coords = false
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(0.02, 0.02, absf(bb.position.z) * 0.36)
	pm.spread = 180
	pm.initial_velocity_max = 0.22
	pm.gravity = Vector3(0, {"fire": 1.3, "frost": -0.5, "poison": -0.9, "leech": -0.7}.get(el, 0.3), 0)
	pm.scale_min = 0.4
	pm.scale_max = 1.2
	pm.color_ramp = Fx.ramp()
	q.process_material = pm
	var b := QuadMesh.new()
	b.size = Vector2.ONE * (0.2 if el in ["fire", "frost"] else 0.05)
	b.material = Fx.puff(EC[el], 0.9, 0.55) if el == "fire" else Fx.puff(Color(0.75, 0.9, 1), 0.0, 0.16) if el == "frost" else Fx.spark_mat(EC[el], 3.0)
	q.draw_pass_1 = b
	q.position = Vector3(0, 0, bb.position.z * 0.6)
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	q.visibility_range_end = 40
	hand.add_child(q)
	if rig.get_parent() == G.player:
		var o := OmniLight3D.new()
		o.light_color = EC[el]
		o.omni_range = 3.6
		o.light_energy = 0.55
		o.position = q.position
		hand.add_child(o)
func _process(dt: float) -> void:
	for p: Array in pts: p[0] += dt
	while pts.size() > 0 and pts[0][0] > LIFE: pts.pop_front()
	var u := rig.act_t / rig.act_len if rig.act in ["slash1", "slash2", "over", "slam", "off", "thrust"] else 0.0
	var on := u > 0.26 and u < 0.68 and (rig.act == "off") == (hand == rig.lhand) and hand.is_visible_in_tree() and hand.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	for c in hand.get_children():
		if c is GPUParticles3D: c.visible = hand.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	if on: pts.append([0.0, hand.to_global(mid_), hand.to_global(tip)])
	im.clear_surfaces()
	if pts.size() < 3: return
	global_transform = Transform3D.IDENTITY
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var n := pts.size() - 1
	for i in n:
		var a: Array = pts[maxi(i - 1, 0)]
		var b: Array = pts[i]
		var c: Array = pts[i + 1]
		var d: Array = pts[mini(i + 2, n)]
		for k in 4:  # a curve through the places where the blade was
			var w := k / 4.0
			var x := 1.0 - clampf(lerpf(b[0], c[0], w) / LIFE, 0, 1)
			im.surface_set_uv(Vector2(x, 0.02))
			im.surface_add_vertex((b[1] as Vector3).cubic_interpolate(c[1], a[1], d[1], w))
			im.surface_set_uv(Vector2(x, 0.98))
			im.surface_add_vertex((b[2] as Vector3).cubic_interpolate(c[2], a[2], d[2], w))
	im.surface_end()
