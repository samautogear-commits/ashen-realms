class_name Player extends Actor
var cam := Camera3D.new()
var yaw := 0.0
var pitch := 0.0
var third := true
var dist := 4.2
var arms: Rig
var hold := 0.0
var holding := false
var combo := 0
var combo_t := 0.0
var busy := 0.0
var pend := {}
var draw := 0.0
var ready_t := 0.0
var sneak := false
var shk := 0.0
var bob := 0.0
var step := 0.0
var air := false
var fall_v := 0.0
var swim := false
var mount: Rig
var cart: Buggy  # sitting on a hired wagon
var mkind := ""
var fov := 75.0
var st := {}
var regen_t := 0.0
var beast := 0.0
var fish := 0.0
var fish_bite := 0.0
var focus := {}
var focus_t := 0.0
var vy := 0.0
var slow_t := 0.0
var seen := 0.0
var rolls := Vector3.ZERO
var roll_t := 0.0
var cast_n := ""
var cast_t := 0.0
var scan_pitch := 0.0
var fly := false
var cur_look := {}
var lamp := OmniLight3D.new()
var lock: Mob = null
static var RACES := {"Human": ["Adaptable people of Ironvale. Learn every skill 10% faster.", {"xp": 10}, {}], "High Elf": ["Long-lived scholars. +50 mana, but frail against shock.", {"mp": 50, "hp": -10, "rshock": -15}, {"s": 1.06, "ears": 0.1, "skin": Color(0.94, 0.86, 0.68), "bulk": 0.92}], "Forest Elf": ["Hunters of Eldergrove. Bows hit 15% harder, 15% harder to detect.", {"bow": 15, "stealth": 15, "hp": -5}, {"s": 0.97, "ears": 0.09, "skin": Color(0.78, 0.66, 0.48), "bulk": 0.9}], "Dark Elf": ["Exiles of the ash. 30% fire resistance, +10% spell power.", {"rfire": 30, "spell": 10, "sp": -10}, {"ears": 0.09, "skin": Color(0.42, 0.45, 0.55), "eyes": Color(0.9, 0.2, 0.15), "bulk": 0.93}], "Orc": ["Built for war. +30 health, +10% melee damage, weaker magic.", {"hp": 30, "melee": 10, "spell": -10}, {"s": 1.08, "skin": Color(0.42, 0.52, 0.36), "tusks": 0.04, "jaw": 1.2, "bulk": 1.22, "ears": 0.03}], "Dwarf": ["Stout delvers of Hollowdeep. +40 carrying capacity, +20 armour, short stride.", {"carry": 40, "arm": 20, "speed": -5}, {"s": 0.8, "bulk": 1.3, "head": 1.12, "beard": 3}], "Beastfolk": ["Swift and sharp-eared. +8% speed, +8% critical chance.", {"speed": 8, "crit": 8, "mp": -10}, {"layer": 37, "skin": Color(0.62, 0.45, 0.3), "ears": 0.07, "snout": 0.05, "tail": true, "style": 0}], "Saurian": ["Reptilian marsh people. Immune to most poison, heal steadily.", {"rpoison": 80, "hreg": 4, "rfrost": -20}, {"layer": 35, "skin": Color(0.4, 0.58, 0.38), "snout": 0.09, "ears": -1, "tail": true, "style": 0, "horns": 0.05}], "Undead": ["Returned from a grave. Immune to poison, 30% frost resistance, burned by fire.", {"rpoison": 100, "rfrost": 30, "rfire": -25, "leech": 2}, {"skin": Color(0.66, 0.7, 0.6), "eyes": Color(0.5, 1, 0.8), "eyeglow": 1.5, "bulk": 0.86}], "Dragonkin": ["Blood of the old kings. 40% fire resistance, +15 health, +15 mana.", {"rfire": 40, "hp": 15, "mp": 15, "speed": -3}, {"s": 1.08, "layer": 35, "skin": Color(0.62, 0.26, 0.2), "snout": 0.07, "ears": -1, "tail": true, "horns": 0.16, "style": 0, "bulk": 1.1}]}
const BG := {"Wanderer": ["A little of everything.", ["sword", "hp1", "bread"], {}], "Soldier": ["Steel, a shield and a sore back.", ["sword", "shield"], {"onehand": 5, "block": 5, "heavy": 3}], "Berserker": ["One very large axe.", ["battleaxe"], {"twohand": 8, "light": 3}], "Hunter": ["A bow and forty arrows.", ["bow", "arrow"], {"archery": 8, "stealth": 4}], "Thief": ["Two daggers and a set of picks.", ["dagger", "dagger", "pick"], {"stealth": 6, "lockpick": 6, "pickpocket": 4}], "Apprentice": ["A staff and two spells.", ["staff", "Firebolt", "Ice Lance"], {"Fire": 5, "Frost": 5}], "Acolyte": ["Light, mending and a mace.", ["mace", "Dawnlight", "Mend"], {"Healing": 8, "onehand": 3}], "Gravedigger": ["You know what is under the ground.", ["scythe", "Raise Fallen"], {"Necromancy": 8, "twohand": 3}]}
func setup() -> void:
	G.player = self
	lamp.light_color = Color(1, 0.86, 0.66)
	lamp.omni_range = 9.0
	lamp.light_energy = 0.7
	lamp.position = Vector3(0, 2.2, 0)
	add_child(lamp)
	team = "player"
	setup_body(0.36, 1.8)
	motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
	floor_max_angle = deg_to_rad(52)
	floor_snap_length = 0.5
	collision_mask = 1
	rebuild()
	cam.fov = G.cfg.get("fov", 75)
	cam.near = 0.06
	cam.far = 7000
	G.game.add_child(cam)
	cam.current = true
	third = G.cfg.get("third", true)
	cast_n = G.s.get("spell", "")
func rebuild() -> void:
	if rig:
		rig.queue_free()
	if arms:
		arms.queue_free()
	var l: Dictionary = G.s.look.duplicate()
	var e := {}
	if beast > 0:
		l = Mobs.def("werewolf").look.duplicate()
	else:
		for sl: String in ["head", "chest", "hands", "legs", "feet", "shield", "weapon", "off"]:
			var it: Dictionary = eq(sl)
			if not it.is_empty():
				e[sl] = it
		if G.s.get("cape", false):
			e.cape = Color(0.35, 0.12, 0.12)
		elif G.s.has("wear") and G.s.wear.get("cape") != null: e.cape = G.s.wear.cape
	cur_look = l
	if G.on:
		G.net.look.call_deferred()
	rig = Rig.new()
	rig.fine = true
	add_child(rig)
	rig.build(l, e)
	arms = Rig.new()
	cam.add_child(arms)
	var la := l.duplicate()
	la.s = 1.0
	arms.build(la, e, true)
	arms.position = Vector3(0, -1.60, 0.10)
	arms.mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tall = 1.8 * l.get("s", 1.0)
	recalc()
func eq(sl: String) -> Dictionary:
	var u: int = G.s.equip.get(sl, -1)
	if u < 0:
		return {}
	for i: Dictionary in G.s.inv:
		if i.get("uid", -2) == u:
			return i
	return {}
func recalc() -> void:
	var s: Dictionary = G.s
	st = {"hp": 0, "mp": 0, "sp": 0, "hreg": 0, "mreg": 0, "rfire": 0, "rfrost": 0, "rshock": 0, "rpoison": 0, "carry": 0, "spell": 0, "melee": 0, "stealth": 0, "crit": 0, "speed": 0, "arm": 0, "bow": 0, "xp": 0, "leech": 0}
	for k: String in RACES[s.race][1]:
		st[k] += RACES[s.race][1][k]
	var a := 0.0
	var hv := 0
	var lt := 0
	for sl: String in ["head", "chest", "hands", "legs", "feet", "shield", "ring", "amulet"]:
		var it := eq(sl)
		if it.is_empty():
			continue
		a += Items.arm(it) * (1.0 + (sk("heavy") * 0.006 + pk("hv") if it.hv else sk("light") * 0.006 + pk("lt")))
		if it.hv:
			hv += 1
		elif it.a > 0:
			lt += 1
		for e: String in it.e:
			st[e] = st.get(e, 0) + it.e[e]
		if it.has("curse"):
			st.hreg -= 3
	if s.fac.get("Silver Vanguard", 0) >= 3:
		st.melee += 8
	if s.fac.get("Arcane Covenant", 0) >= 3:
		st.spell += 10
	if s.fac.get("Midnight Hand", 0) >= 3:
		st.crit += 8
	if s.fac.get("Gilded Rats", 0) >= 3:
		st.stealth += 15
	if s.fac.get("Dragonwardens", 0) >= 3:
		st.rfire += 20
	if s.fac.get("Crimson Court", 0) >= 3:
		st.leech += 4
	if s.fac.get("Wildborn", 0) >= 3:
		st.speed += 8
	if s.fac.get("Brotherhood of Ash", 0) >= 3:
		st.mp += 40
	if s.fac.get("Royal Legion", 0) >= 3:
		st.arm += 25
	if s.fac.get("Free Companies", 0) >= 3:
		st.hp += 35
	armor = a + st.arm
	lv = s.lv
	mhp = 100 + (s.lv - 1) * 6 + s.up_hp * 12 + st.hp
	mmp = 80 + s.up_mp * 12 + st.mp
	msp = 100 + s.up_sp * 12 + st.sp
	hp = minf(hp, mhp)
	mp = minf(mp, mmp)
	st.wmul = (1.0 - 0.012 * hv * (1 - pk("hvw")))
	res = {"fire": st.rfire * 0.01, "frost": st.rfrost * 0.01, "shock": st.rshock * 0.01, "poison": st.rpoison * 0.01}
func sk(n: String) -> int:
	return G.s.skills.get(n, [1, 0])[0]
func pk(k: String) -> float:
	return G.s.get("pkv", {}).get(k, 0.0)
func carry_max() -> float:
	return 200 + G.s.up_sp * 5 + st.carry + pk("carry")
func gain(n: String, x: float) -> void:
	var a: Array = G.s.skills.get(n, [1, 0.0])
	a[1] += x * (1.0 + st.get("xp", 0) * 0.01) * (1.15 if G.s.get("rested", 0.0) > G.s.time else 1.0)
	var need = 30.0 + a[0] * 14.0
	while a[1] >= need and a[0] < 100:
		a[1] -= need
		a[0] += 1
		need = 30.0 + a[0] * 14.0
		G.say("%s increased to %d" % [Skills.title(n), a[0]], Color(0.7, 0.9, 0.6))
		xp(12 + a[0] * 3)
	G.s.skills[n] = a
func xp(v: float) -> void:
	G.s.xp += v
	while G.s.xp >= need_xp():
		G.s.xp -= need_xp()
		G.s.lv += 1
		G.s.perk += 1
		G.s.stat += 1
		hp = mhp
		mp = mmp
		sp = msp
		G.sfx("level")
		G.ui.banner("LEVEL %d" % G.s.lv, "Choose an attribute and a perk in the Skills menu")
		Fx.burst(mid(), Color(1, 0.85, 0.4), 70, 5, 0.12, 1.4, 1)
		recalc()
static func need_xp() -> float:
	return 90.0 + G.s.lv * 62.0
func noise() -> float:  # how visible the player is, 0..1.6
	var v := 1.0
	if sneak:
		v = 0.42 * (1.0 - minf(0.55, sk("stealth") * 0.005 + st.stealth * 0.01 + pk("stl")))
	if Vector2(velocity.x, velocity.z).length() > 4:
		v *= 1.35
	if (G.is_night() and not G.inside) or (G.inside and G.inside.dungeon):
		v *= 0.75
	return 0.0 if fx.has("invis") else v
func swinging() -> bool:
	return busy > 0.1 and not pend.is_empty()
func shake(a: float) -> void:
	shk = minf(1.0, maxf(shk, a)) * G.cfg.get("shake", 1.0)
func slow(sc: float, t: float) -> void:
	if G.on:  # time belongs to everyone
		return
	Engine.time_scale = sc
	slow_t = t
func aim_dir() -> Vector3:
	return -cam.global_basis.z
# ---------- frame ----------
func _process(dt: float) -> void:
	if slow_t > 0:
		slow_t -= dt / maxf(Engine.time_scale, 0.05)
		if slow_t <= 0:
			Engine.time_scale = 1.0
	shk = move_toward(shk, 0, dt * 2.2)
	if is_instance_valid(lock) and not lock.dead and not lock.gone and not dead and lock.global_position.distance_to(global_position) < 45:
		if not G.ui.open_win:
			var lv_ := lock.mid() - (global_position + Vector3(0, tall * 0.9, 0))
			yaw = lerp_angle(yaw, atan2(-lv_.x, -lv_.z), 1.0 - exp(-dt * 11))
			pitch = lerpf(pitch, clampf(atan2(lv_.y, Vector2(lv_.x, lv_.z).length()) - (0.12 if third else 0.0), -1.2, 1.2), 1.0 - exp(-dt * 9))
	else:
		lock = null
	var h := tall * 0.9 - (0.55 if sneak else 0.0) + (0.9 if mount else 0.0) - (0.3 if swim else 0.0)
	var o := global_position + Vector3(0, h, 0)
	var b := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch)
	var sh := Vector3(G.rng.randf_range(-1, 1), G.rng.randf_range(-1, 1), 0) * shk * 0.12
	lamp.visible = G.inside != null and G.inside.dungeon
	rig.visible = true
	var fp := not third and not mount and beast <= 0
	arms.visible = fp and not swim
	var sm := GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if fp else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for m: MeshInstance3D in [rig.mi, rig.rhand, rig.lhand, rig.shield]:
		m.cast_shadow = sm
	if fp:
		var bb := sin(bob) * 0.025
		cam.global_transform = Transform3D(b, o + Vector3(0, bb, 0) + b * (sh * 0.5))
	else:
		var ds := dist + (2.2 if mount or cart else 0.0) + (12.0 if fly else 0.0) + (minf(velocity.length() * 0.012, 5.0) if soar else 0.0) + (3.5 if G.ui.boss and is_instance_valid(G.ui.boss) and G.ui.boss.tall > 3.2 else 0.0)
		var side := 0.55 if not mount else 0.0
		if draw > 0:
			ds = 2.2
			side = 0.7
		var t := o + b.x * side
		if soar:
			t -= Vector3(0, 0.3, 0)
		var q := PhysicsRayQueryParameters3D.create(o, t, 1)
		var r := get_world_3d().direct_space_state.intersect_ray(q)
		if r:
			t = o
		q = PhysicsRayQueryParameters3D.create(t, t + b.z * ds, 1)
		r = get_world_3d().direct_space_state.intersect_ray(q)
		var e: Vector3 = r.position - b.z * 0.2 + r.normal * 0.08 if r else t + b.z * ds
		if not G.inside:
			e.y = maxf(e.y, G.world.height(e.x, e.z) + 0.25)
		cam.global_transform = Transform3D(b, e + b * sh)
	var fv: float = G.cfg.get("fov", 75) - draw * 16 + (6 if Input.is_action_pressed("sprint") and velocity.length() > 6 else 0)
	cam.fov = lerpf(cam.fov, fv, 1.0 - exp(-dt * 8))
	for r: Rig in [rig, arms]:
		r.combat = ready_t > 0
		r.block = blocking
		r.draw = draw
		r.aim = rad_to_deg(pitch) if third else 0.0
		r.sneak = sneak and r == rig
		r.air = air and r == rig
		r.swim = swim
		r.soar = soar
		r.ride = mount != null and r == rig
		r.sit = cart != null and r == rig
		r.speed = Vector2(velocity.x, velocity.z).length() if not mount else 0.0
	if mount:
		rig.position.y = lerpf(rig.position.y, 1.05 if mkind != "wing" else 2.5, 0.3)
		mount.speed = Vector2(velocity.x, velocity.z).length()
		mount.fly = fly
		mount.tick(dt)
	else:
		rig.position.y = 0.0
	var side_ := velocity.dot(Basis(Vector3.UP, yaw).x) if soar else 0.0
	lean = lerpf(lean, clampf(side_ * 0.03, -0.45, 0.45), 1.0 - exp(-dt * 4))
	rig.rotation.z = -lean
	rig.tick(dt)
	if fp:
		arms.tick(dt)
		arms.shield.visible = arms.act not in ["drink", "cast", "channel"]
func _unhandled_input(e: InputEvent) -> void:
	if G.ui.open_win or dead:
		return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var s: float = 0.0022 * G.cfg.get("sens", 1.0) * (0.55 if draw > 0 else 1.0)
		yaw -= e.relative.x * s
		pitch = clampf(pitch - e.relative.y * s, -1.45, 1.4)
	elif soar and e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		var h := maxf(0, soar_y - maxf(G.floor_y(global_position), 0))  # small steps near the ground, big ones high up
		soar_y += (1.0 if e.button_index == MOUSE_BUTTON_WHEEL_UP else -1.0) * maxf(2.5, h * 0.16)
	elif e is InputEventMouseButton and e.pressed and third and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		dist = clampf(dist + (-0.5 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 0.5), 1.8, 9)
func _physics_process(dt: float) -> void:
	if dead:
		rig.speed = 0
		velocity = Vector3(0, velocity.y - 20 * dt, 0)
		move_and_slide()
		return
	tick_fx(dt)
	if dead:
		return
	if cart:
		if not is_instance_valid(cart): cart = null
		else:
			var t := cart.seat()
			global_position = t.origin
			velocity = Vector3.ZERO
			safe = 1.0
			yaw += wrapf(cart.global_rotation.y - rotation.y, -PI, PI) if cart.t > 0.1 else 0.0
			rotation.y = cart.global_rotation.y
			if Input.is_action_just_pressed("interact") and cart.t > 0.5: cart.t = 99.0
			if Input.is_action_just_pressed("view"): third = not third
			return
	var ui: bool = G.ui.open_win or G.game.cut > 0
	var iv := Vector2.ZERO if ui else Input.get_vector("left", "right", "fwd", "back")
	if not ui:
		var lk := Input.get_vector("look_l", "look_r", "look_u", "look_d")
		yaw -= lk.x * dt * 3.0
		pitch = clampf(pitch - lk.y * dt * 2.2, -1.45, 1.4)
	var wd := Basis(Vector3.UP, yaw) * Vector3(iv.x, 0, iv.y)
	busy = maxf(0, busy - dt)
	combo_t -= dt
	ready_t = maxf(0, ready_t - dt)
	regen_t -= dt
	seen = 0.0
	if beast > 0:
		beast -= dt
		if beast <= 0:
			Fx.burst(mid(), Color(0.5, 0.4, 0.3), 40, 4, 0.2, 0.8, 0, false)
			rebuild()
	if fx.has("cloak"):
		fx.cloak.acc = fx.cloak.get("acc", 0.0) - dt
		if fx.cloak.acc < 0:
			fx.cloak.acc = 0.8
			for a in Magic.near(global_position, 3.6, self):
				Magic.strike(a, fx.cloak.v, fx.cloak.el, self, {"quiet": true})
				Fx.burst(mid(), fx.cloak.c, 8, 4, 0.12)
	# water
	var wy := -1e6 if G.inside else G.world.water_y(global_position)
	var was := swim
	swim = wy > global_position.y + 1.15 and not fly and not soar
	if swim and not was:
		G.sfx("splash", global_position)
		if mount:
			dismount()
	# regeneration
	hp = minf(mhp, hp + (st.hreg * 0.2 + (0.5 if ready_t <= 0 else 0.0) * (1 + mhp * 0.004)) * dt)
	mp = minf(mmp, mp + (mmp * 0.03 + st.mreg * 0.2) * (1.0 + pk("mreg")) * dt)
	if regen_t <= 0 and not blocking:
		sp = minf(msp, sp + msp * 0.17 * dt)
	if hp <= 0:
		die(null)
		return
	var over: bool = G.game.weight() > carry_max()
	var spr := Input.is_action_pressed("sprint") and iv.y < 0.1 and iv.length() > 0.3 and not sneak and not over and (sp > 1 or mount != null) and not blocking and draw <= 0
	var sp_ = (6.6 if spr else 2.2 if sneak else 1.9 if blocking or draw > 0 else 2.6 if over else 4.3) * (1.0 + st.speed * 0.01) * speed_mul() * st.wmul * (1.35 if beast > 0 else 1.0)
	if swim:
		sp_ = 3.4 if spr else 2.3
	if mount:
		sp_ = (15.0 if spr else 8.0) if mkind != "wing" else (30.0 if spr else 17.0) if fly else 7.0
	elif spr and iv.length() > 0.3:
		sp -= dt * 13 * (1.0 - pk("run"))
		regen_t = 0.8
		if ready_t <= 0:
			gain("light", dt * 0.12)
	if soar:
		sp_ = 447.0 if Input.is_action_pressed("sprint") else 60.0  # 447 m/s is 1,000 miles an hour
		if spr:
			sp += dt * 13 * (1.0 - pk("run"))
	if stag > 0 or fx.has("frozen"):
		wd = Vector3.ZERO
		pend = {}
		draw = 0
	if roll_t > 0:
		roll_t -= dt
		wd = rolls
		sp_ = 8.4
	elif busy > 0 and not mount:
		sp_ *= 0.45
	var tv = wd * sp_ + knock + (pend.get("lunge", Vector3.ZERO) if not pend.is_empty() else Vector3.ZERO)
	var ac := (1.6 if tv.length() > hsp() else 3.5) if soar else 11.0 if is_on_floor() or swim or fly else 2.5
	if mount and not fly:
		ac = 3.5
	velocity.x = lerpf(velocity.x, tv.x, 1.0 - exp(-dt * ac))
	velocity.z = lerpf(velocity.z, tv.z, 1.0 - exp(-dt * ac))
	if fly:
		var up := 0.0 if ui else Input.get_action_strength("jump") - Input.get_action_strength("sneak")
		velocity.y = lerpf(velocity.y, up * 12 + (-aim_dir().y * iv.y * sp_ if iv.length() > 0.1 else 0.0), 1.0 - exp(-dt * 3))
		if global_position.y < G.floor_y(global_position) + 0.8 and velocity.y <= 0.5:
			fly = false
		global_position.y = clampf(global_position.y, maxf(G.floor_y(global_position), 0.5), 900)
	elif soar:
		_soar(dt, ui)
	elif swim:
		velocity.y = lerpf(velocity.y, clampf((wy - 1.35 - global_position.y) * 3, -2, 2.5) + (2.0 if not ui and Input.is_action_pressed("jump") else -2.5 if not ui and Input.is_action_pressed("sneak") else 0.0), 1.0 - exp(-dt * 5))
	else:
		velocity.y -= (22.0 if not fx.has("feather") else 7.0 if velocity.y > 0 else 3.0) * dt
	var fv := velocity.y
	move_and_slide()
	var on := is_on_floor()
	if soar and on and soar_t > 0.6 and soar_y < G.floor_y(global_position) + 1.0:
		land()
	if not G.inside and not fly:
		var gy := G.world.height(global_position.x, global_position.z)
		if global_position.y < gy - 0.6 and global_position.y > -100:
			global_position.y = gy + 0.05
			velocity.y = 0
			on = true
	if on and air:
		G.sfx("step_" + surf(), global_position, 2)
		if fv < -13.5 and not mount and not fx.has("feather") and not soft:
			take((-fv - 12.5) * 7.0, "phys", null, {"nob": true})
			shake(0.4)
	if on or swim:
		soft = false
	air = not on and not swim and not fly and not soar and (velocity.y > 1 or global_position.y > G.floor_y(global_position) + 0.7)
	var hs := Vector2(velocity.x, velocity.z).length()
	bob += dt * hs * 1.6
	if on and hs > 0.8:
		step -= hs * dt
		if step <= 0:
			step = (1.5 if not spr else 2.1) if not mount else 1.9
			G.sfx("step_" + surf(), global_position, (-14 if sneak else -5) + (6 if mount else 0), 0.7 if mount else 1.0)
	if swim and hs > 1:
		step -= hs * dt
		if step <= 0:
			step = 3.0
			G.sfx("splash", global_position, -10, 1.3)
	# facing
	if third and not (ready_t > 0 or draw > 0 or blocking) or mount:
		if wd.length() > 0.1:
			rotation.y = lerp_angle(rotation.y, atan2(-wd.x, -wd.z), 1.0 - exp(-dt * (12 if not mount else 4)))
	else:
		rotation.y = lerp_angle(rotation.y, yaw, 1.0 - exp(-dt * 22))
	if not ui:
		_actions(dt, wd, on)
	else:
		blocking = false
	if not pend.is_empty():
		pend.t -= dt
		if pend.t <= 0:
			var p := pend
			pend = {}
			_land(p)
	if sneak and not ui:
		for a in G.actors:
			if a is Mob and not a.dead and foes(a, self):
				var c := a.global_position.distance_to(global_position)
				if c < 26:
					seen = maxf(seen, minf(1, a.sus))
					if a.sus > 0.05 and a.sus < 1 and hs > 0.5:
						gain("stealth", dt * 1.2)
	focus_t -= dt
	if focus_t <= 0:
		focus_t = 0.1
		focus = G.game.find_focus()
	if fish > 0:
		_fish(dt)
	safe_floor()
# ---------- flying: Space twice, the wheel for height, Shift for speed ----------
var soar := false
var soar_y := 0.0  # the height we are heading for
var soar_t := 0.0
var chop := 0.0
var lean := 0.0  # how far we bank into a turn
var tap_t := 0.0
var soft := false  # come down from flying without breaking a leg
func hsp() -> float:
	return Vector2(velocity.x, velocity.z).length()
func take_off() -> void:
	if G.inside:
		G.say("There is no room to fly in here.")
		return
	soar = true
	soar_t = 0.0
	soar_y = global_position.y + 5
	sneak = false
	swim = false
	roll_t = 0
	G.sfx("wind_up", mid(), -4)
	Fx.burst(global_position, Color(0.85, 0.9, 1), 20, 3, 0.2, 0.7, 0, false)
	if G.s.flags.get("flew", 0) == 0:
		G.s.flags.flew = 1
		G.say("You fly like a helicopter. Hold Space to rise, Ctrl to sink. The wheel works too. Shift for full speed, Space twice to stop.", Color(0.75, 0.9, 1))
func land() -> void:
	soar = false
	soft = true
	velocity = velocity.limit_length(12)
func _soar(dt: float, ui: bool) -> void:
	soar_t += dt
	if not ui:
		var k := Input.get_action_strength("jump") - Input.get_action_strength("sneak")
		if k != 0 and soar_t > 0.4:
			soar_y += k * dt * maxf(12, (soar_y - G.floor_y(global_position)) * 0.5)
	var lo := -1e6
	for i in 5:  # look where we are going, so that no mountain comes as a surprise
		var q := global_position + Vector3(velocity.x, 0, velocity.z) * i * 0.3
		lo = maxf(lo, maxf(G.world.height(q.x, q.z), 0.0) + (minf(hsp() * 0.09, 25) if i > 0 else 0.0))
	soar_y = clampf(soar_y, G.world.height(global_position.x, global_position.z) - 1, 1500)
	var want := maxf(soar_y, lo) + sin(soar_t * 1.7) * 0.22 * clampf(1.0 - hsp() / 20.0, 0, 1)  # never quite still
	chop -= dt
	if chop <= 0:  # the beat of the blades, and the wind they push to the ground
		chop = 0.13
		G.sfx("blades", mid() + Vector3(0, 1.4, 0), -17)
		var fl := G.floor_y(global_position)
		if global_position.y - fl < 9 and int(soar_t * 7.7) % 2 == 0: Fx.burst(Vector3(global_position.x, fl + 0.1, global_position.z), Color(0.75, 0.72, 0.64), 5, 5, 0.22, 0.7, 0.5, false)
	velocity.y = lerpf(velocity.y, clampf((want - global_position.y) * 3.0, -160, 260), 1.0 - exp(-dt * 6))
	var e := 60.0  # the edge of the world
	global_position.x = clampf(global_position.x, -World.OX + e, World.OX - e)
	global_position.z = clampf(global_position.z, -World.OZ + e, World.OZ - e)
func safe_floor() -> void:
	if G.inside and global_position.y < Interior.Y - 4:
		global_position = G.inside.entry
func surf() -> String:
	if G.inside:
		return "stone" if G.inside.theme.f in [9, 23, 16] else "snow" if G.inside.theme.f == 4 else "wood" if G.inside.theme.f == 17 else "grass"
	var l := G.world.layer_at(global_position)
	return "snow" if l == 4 or G.world.snowy > 0.6 else "stone" if l in [3, 9, 12, 15, 7] else "grass"
func _actions(dt: float, wd: Vector3, on: bool) -> void:
	var I := func(a: String) -> bool:
		return Input.is_action_just_pressed(a)
	if I.call("flask1"):
		sip(0)
	if I.call("flask2"):
		sip(1)
	if I.call("lock"):
		lock = null if is_instance_valid(lock) else _pick_lock()
	tap_t -= dt
	if I.call("jump"):
		if tap_t > 0 and not mount:
			tap_t = 0.0
			if soar:
				land()
			else:
				take_off()
		else:
			tap_t = 0.32
	if I.call("jump") and not soar:
		if on and not fly and roll_t <= 0:
			if mkind == "wing" and mount:
				fly = true
				velocity.y = 9
				global_position.y += 1
				G.sfx("roar", global_position, -8, 1.4)
			else:
				velocity.y = 7.6 if not fx.has("feather") else 10.0
				sp -= 6
	if I.call("sneak") and not mount and not swim and not soar:
		sneak = not sneak
	if I.call("view"):
		third = not third
		G.cfg.third = third
	if I.call("mount"):
		dismount() if mount else ride()
	if I.call("sheathe"):
		ready_t = 0.0 if ready_t > 0 else 30.0
	if I.call("interact"):
		G.game.use(focus)
	if I.call("echo"):
		G.game.echo()
	for i in 8:
		if I.call("hot%d" % (i + 1)):
			G.game.hot(i)
	if mount:
		return
	if I.call("dodge") and on and sp >= 16 and roll_t <= 0 and busy < 0.35:
		sp -= 18 * (1 - pk("roll"))
		regen_t = 0.7
		roll_t = 0.5
		safe = 0.36
		rolls = wd.normalized() if wd.length() > 0.1 else global_basis.z * 0.8
		busy = 0.5
		rig.play("roll", 0.52)
		G.net.ev("act", ["roll", 0.52])
		draw = 0
		pend = {}
		G.sfx("swing", global_position, -6, 0.7)
		if third:
			rotation.y = atan2(-rolls.x, -rolls.z)
		return
	if I.call("cast"):
		cast(cast_n)
	if swim or stag > 0:
		blocking = false
		return
	var w := eq("weapon")
	var off := eq("off")
	var wt: String = w.get("t", "") if beast <= 0 else ""
	var bow := wt in ["bow", "crossbow", "knives"]
	if bow:
		if Input.is_action_pressed("attack") and busy <= 0:
			if wt == "bow" and G.game.count("arrow") <= 0:
				if I.call("attack"):
					G.say("You have no arrows.")
			else:
				ready_t = 8
				draw = minf(1, draw + dt / (0.75 if wt == "bow" else 1.1 if wt == "crossbow" else 0.35) * (1.0 + pk("draw")))
				sneak = sneak
		elif draw > 0:
			if draw > 0.3:
				_loose(w, wt)
			draw = 0
		if I.call("block"):
			draw = 0
		return
	if Input.is_action_pressed("block") and off.is_empty() and busy <= 0.1 and beast <= 0:
		if not blocking:
			parry = 0.2 + pk("parry")
		blocking = true
		ready_t = 8
		if I.call("attack") and sp > 14:
			busy = 0.6
			sp -= 15
			regen_t = 1
			pend = {"t": 0.26, "bash": true}
			_anim("bash", 0.6)
			blocking = false
		return
	blocking = false
	if I.call("block") and not off.is_empty() and busy <= 0.05:
		_swing(off, false, true)
		return
	if I.call("attack"):
		holding = true
		hold = 0.0
	if holding:
		hold += dt
		if hold > 0.27:
			if busy <= 0:
				holding = false
				_swing(w, true)
		elif not Input.is_action_pressed("attack") and busy <= 0.12:
			holding = false
			_swing(w, false)
func _anim(a: String, t: float) -> void:
	rig.play(a, t)
	arms.play(a, t)
	G.net.ev("act", [a, t])
func _swing(w: Dictionary, heavy: bool, off := false) -> void:
	ready_t = 8
	if fx.has("invis"):
		fx.erase("invis")
		fx["amb"] = {"t": 1.0, "v": 0.0, "tick": 1.0, "from": null}
	var t: String = w.get("t", "fist")
	var a: Array = Items.WT.get(t, ["Fists", 4, 0.42, 1.9, 0, 0, "onehand"])
	var cost = (8.0 + a[5] * 0.5) * (2.0 if heavy else 1.0) * (1.0 - pk("cost_" + a[6]))
	if sp < cost * 0.5:
		G.ui.flash_sp = 0.5
		return
	sp = maxf(0, sp - cost)
	regen_t = 0.9
	if combo_t < 0:
		combo = 0
	var ln: float = a[2] * (1.55 if heavy else 1.0) * (0.8 if beast > 0 else 1.0) / (1.0 + pk("spd_" + a[6]))
	var an = "over" if heavy else "off" if off else "thrust" if t in ["spear"] or (t == "dagger" and combo == 2) else ["slash1", "slash2", "over"][combo % 3]
	combo += 1
	combo_t = ln + 0.5
	busy = ln
	_anim(an, ln * 1.12)
	pend = {"t": ln * (0.5 if heavy else 0.44), "w": w, "heavy": heavy, "a": a, "third": combo % 3 == 0, "lunge": -Basis(Vector3.UP, yaw).z * (3.6 if heavy else 1.9)}
	if third:
		rotation.y = yaw
	get_tree().create_timer(ln * 0.32).timeout.connect(func() -> void: G.sfx("swing", mid(), -3, 0.75 if a[4] else 1.1))
	if t in ["staff", "wand"] and not heavy and mp >= 3:
		mp -= 3
		pend.bolt = true
func _land(p: Dictionary) -> void:
	var f := -Basis(Vector3.UP, yaw).z
	if p.has("bash"):
		for a in Magic.near(global_position, 2.4, self):
			if f.dot((a.global_position - global_position).normalized()) > 0.4:
				a.take(6 + sk("block") * 0.4, "phys", self, {"knock": 8.0, "nob": true})
				a.stagger(1.1)
				G.sfx("block", a.mid())
				gain("block", 7)
		return
	var w: Dictionary = p.w
	var a: Array = p.a
	var base = (Items.dmg(w) if not w.is_empty() else 5.0 + sk("onehand") * 0.12) if beast <= 0 else 20.0 + G.s.lv * 1.6
	var m: float = (1.25 + (G.s.lv - 1) * 0.02 + sk(a[6]) * 0.008 + pk("dmg_" + a[6]) + st.melee * 0.01) * (1.9 if p.heavy else 1.0) * (1.2 if p.third else 1.0) * (1.3 if fx.has("might") else 1.0)
	if p.has("bolt"):
		var e: String = "arcane"
		for q: String in w.e:
			if q in ["fire", "frost", "shock", "poison", "holy"]:
				e = q
		var c: Color = {"fire": Magic.COL.Fire, "frost": Magic.COL.Frost, "shock": Magic.COL.Lightning, "poison": Magic.COL.Nature, "holy": Magic.COL.Healing}.get(e, Color(0.6, 0.6, 1))
		Magic.shoot(self, _hand(), aim_dir() * 34, {"d": base * m * (1 + st.spell * 0.01), "el": e, "c": c})
		G.net.ev("shot", [_hand(), aim_dir() * 34, e, c, false])
		G.sfx("shock", mid(), -10, 1.6)
		gain("twohand" if w.t == "staff" else "onehand", 2)
		return
	var n := 0
	var r: float = a[3] + (0.8 if beast > 0 else 0.0)
	for t in Magic.near(global_position, r, self):
		var v := t.global_position - global_position
		if absf(v.y) > 2.2 + t.tall:
			continue
		v.y = 0
		if v.length() > t.rad + 0.5 and f.dot(v.normalized()) < (0.45 if not p.heavy else 0.55):
			continue
		n += 1
		if n > (4 if a[4] else 2):
			break
		var cr = G.rng.randf() * 100 < 5 + st.crit + pk("crit") * 100 + w.get("e", {}).get("crit", 0)
		var d = base * m * G.rng.randf_range(0.93, 1.08) * (1.75 if cr else 1.0)
		var o := {"crit": cr, "heavy": p.heavy, "knock": 6.0 if p.heavy else 2.0, "pierce": w.get("t", "") in ["mace", "warhammer"]}
		if (sneak or fx.has("amb")) and t is Mob and t.alert <= 0 and t.boss == "":
			var sm := (6.0 if w.get("t", "") == "dagger" else 3.0) + pk("sneak")
			d *= sm
			o.crit = true
			G.say("Assassination!" if d >= t.hp else "Sneak attack x%d" % int(sm), Color(1, 0.8, 0.45))
			gain("stealth", 22)
		var kill = d >= t.hp and t.boss == ""
		if kill and (p.heavy or o.crit) and Magic.near(global_position, 12, self).size() <= 1 and G.cfg.get("finish", true):
			slow(0.22, 0.75)
			fov = 60
			shake(0.5)
			Fx.burst(t.mid(), t.look_blood(), 50, 6, 0.09, 1.0, -9, false)
		var got := t.take(d, "phys", self, o)
		G.sfx("hit" if t.look_blood().r < 0.6 else "clash", t.mid(), 0, 0.85 if p.heavy else 1.0)
		if got <= 0:
			continue
		gain(a[6], 4 + minf(got, 60) * 0.12)
		shake(0.24 if p.heavy else 0.12)
		if not kill and Engine.time_scale == 1.0:
			slow(0.12, 0.05 if not p.heavy else 0.09)
		var lc: float = st.leech + w.get("e", {}).get("leech", 0)
		if lc > 0:
			hp = minf(mhp, hp + lc)
		for e: String in w.get("e", {}):
			if e in ["fire", "frost", "shock", "poison", "holy"] and not t.dead:
				Magic.strike(t, w.e[e] * (1 + sk("enchanting") * 0.006), e, self, {"quiet": true})
	if n == 0:
		var q := PhysicsRayQueryParameters3D.create(cam.global_position, cam.global_position + aim_dir() * (r + (dist if third else 0.0)), 1)
		var h := get_world_3d().direct_space_state.intersect_ray(q)
		if h and h.position.distance_to(mid()) < r + 0.4:
			G.sfx("clash", h.position, -9, 1.3)
			Fx.burst(h.position, Color(1, 0.8, 0.5), 8, 4, 0.05)
			if p.heavy:
				Break.smash(h.position, 0.6)
func _hand() -> Vector3:
	return cam.global_position + aim_dir() * (dist + 0.5 if third else 0.6) + (Vector3(0, -0.12, 0) if not third else Vector3.ZERO) if not third else global_position + Vector3(0, tall * 0.8, 0) + Basis(Vector3.UP, yaw) * Vector3(0.25, 0, -0.5)
func _shot_dir(h: Vector3) -> Vector3:  # converge on what the crosshair covers
	var a := cam.global_position + aim_dir() * (dist if third else 0.5)
	var q := PhysicsRayQueryParameters3D.create(a, a + aim_dir() * 90, 3)
	q.exclude = [get_rid()]
	var r := get_world_3d().direct_space_state.intersect_ray(q)
	return ((r.position if r else a + aim_dir() * 90) - h).normalized()
func _loose(w: Dictionary, t: String) -> void:
	busy = 0.35 if t != "crossbow" else 0.7
	_anim("shoot", 0.4)
	var h := _hand()
	var cr = G.rng.randf() * 100 < 5 + st.crit + w.e.get("crit", 0)
	var d = Items.dmg(w) * (1.0 + sk("archery") * 0.008 + pk("dmg_archery") + st.bow * 0.01) * (0.45 + 0.55 * draw) * (1.75 if cr else 1.0)
	if t == "bow":
		G.game.take_item("arrow", 1)
	if sneak or fx.has("invis"):
		var f := Magic.target(self, aim_dir(), 60)
		if f is Mob and f.alert <= 0 and f.boss == "":
			d *= 2.5 + pk("sneak") * 0.5
			cr = true
			G.say("Sneak attack", Color(1, 0.8, 0.45))
			gain("stealth", 14)
	fx.erase("invis")
	var en: Array = []
	for e: String in w.e:
		if e in ["fire", "frost", "shock", "poison", "holy"]:
			en.append([e, float(w.e[e])])
	var o := {"d": d, "el": "phys", "mesh": Gear.arrow(), "g": 9.8, "crit": cr, "ench": en}
	if en.size() > 0:
		o.el2 = {"fire": Magic.COL.Fire, "frost": Magic.COL.Frost, "shock": Magic.COL.Lightning, "poison": Magic.COL.Nature, "holy": Magic.COL.Healing}[en[0][0]]
	var vel_ := _shot_dir(h) * (30 + 26 * draw) * (1.25 if t == "crossbow" else 0.7 if t == "knives" else 1.0)
	Magic.shoot(self, h, vel_, o)
	G.net.ev("shot", [h, vel_, "phys", Color.WHITE, true])
	if pk("multi") > 0 and G.rng.randf() < pk("multi"):
		Magic.shoot(self, h, _shot_dir(h).rotated(Vector3.UP, 0.05) * 50, o)
	G.sfx("bow", mid())
	gain("archery", 4)
func cast(n: String) -> void:
	if n == "" or not G.s.spells.has(n) or busy > 0.1 or beast > 0:
		return
	var s: Dictionary = Magic.S[n]
	var c: float = s.c * (1.0 - minf(0.6, sk(s.s) * 0.004 + pk("cost_" + s.s)))
	if mp < c:
		G.ui.flash_mp = 0.5
		G.sfx("click", Vector3.INF, -6, 0.6)
		return
	ready_t = 8
	busy = 0.62
	_anim("cast", 0.7)
	var hide: bool = s.f in ["invis", "heal", "regen", "ward", "stone", "cloak", "feather", "recall", "blink"]
	get_tree().create_timer(0.3).timeout.connect(func() -> void:
		if dead:
			return
		var rank: int = G.s.spells[n]
		var m = (1.0 + sk(s.s) * 0.009 + pk("dmg_" + s.s) + st.spell * 0.01) * (1.0 + 0.2 * (rank - 1))
		if not hide:
			fx.erase("invis")
		var h := _hand()
		var dr_ := _shot_dir(h) if s.f in ["bolt", "ball"] else aim_dir()
		if Magic.cast(self, n, dr_, m):
			G.net.ev("cast", [n, dr_])
			if G.rng.randf() >= pk("free_" + s.s):
				mp -= c
			gain(s.s, 5 + s.c * 0.35))
func transform_beast(t: float) -> void:
	beast = t
	G.sfx("howl", mid(), 4)
	Fx.burst(mid(), Color(0.4, 0.3, 0.2), 60, 5, 0.25, 0.9, 0, false)
	hp = minf(mhp, hp + 60)
	rebuild()
func ride() -> void:
	if G.inside or swim or air:
		G.say("You cannot call a mount here.")
		return
	if G.s.mounts.is_empty():
		G.say("You do not own a mount. The horse dealer stands by the stable in every town.")
		return
	mkind = G.s.mount if G.s.mount in G.s.mounts else G.s.mounts[0]
	mount = Rig.new()
	add_child(mount)
	mount.build(G.game.mount_look(mkind))
	G.net.look()
	sneak = false
	G.sfx("growl" if mkind == "wing" else "step_grass", global_position, 0, 1.3)
func dismount() -> void:
	if not mount:
		return
	if fly and global_position.y > G.floor_y(global_position) + 6:
		G.say("Land first.")
		return
	fly = false
	mount.queue_free()
	mount = null
	mkind = ""
	G.net.look()
func start_fish() -> void:
	if fish <= 0:
		fish = 14
		fish_bite = G.rng.randf_range(2.5, 7)
		G.say("You cast your line. Press E when it bites.")
		G.sfx("splash", mid(), -10, 1.6)
func _fish(dt: float) -> void:
	fish -= dt
	fish_bite -= dt
	if velocity.length() > 1.5:
		fish = 0
		G.say("You reel in the line.")
		return
	if fish_bite <= 0 and fish_bite + dt > 0:
		G.say("A bite!", Color(0.6, 0.9, 1))
		G.sfx("splash", mid(), -4, 1.4)
	if fish_bite < -1.1:
		fish = 0
		G.say("It got away.")
func hook() -> void:
	if fish_bite <= 0:
		var x := G.rng.randf()
		G.game.give(Items.stack("fish", 1 + int(x < 0.1 + sk("fishing") * 0.006)) if x < 0.86 else Items.stack(G.pick(["bottle", "goblet", "ruby", "pick", "tmap"])))
		gain("fishing", 22)
	else:
		G.say("Too early. The line goes slack.")
	fish = 0
func hurt_by(f: Actor, d: float) -> void:
	ready_t = 8
	shake(clampf(d / mhp * 1.6, 0.05, 0.6))
	G.ui.hurt = minf(1, d / mhp * 3)
	gain("heavy" if eq("chest").get("hv", 0) else "light", minf(d, 40) * 0.12)
	fish = 0
	if mount and d > mhp * 0.18:
		dismount()
	if G.rng.randf() < 0.5:
		G.sfx("grunt", mid(), -2)
func die(from: Actor) -> void:
	if dead:
		return
	dead = true
	hp = 0
	rig.dead = true
	rig.act_t = 0
	third = true
	slow(0.3, 1.5)
	G.sfx("die", mid())
	if G.on and G.net.duel != 0:  # killed by something else in the middle of a duel: that ends it too
		G.net.duel = 0
		G.net.send("dlose", [])
	if G.on and G.deeds.died():
		return
	G.game.player_died(from)
# ---------- flasks and lock-on ----------
func sip(i: int) -> void:  # 0 mends health, 1 restores magicka and stamina
	if busy > 0 or roll_t > 0 or swim or dead or stag > 0:
		return
	if G.deeds.kind() == "pit":
		G.say("No flasks or potions in the ring.")
		return
	if G.s.flask[i] <= 0:
		G.say("The flask is empty. Rest at a memory fire to fill it.", Color(1, 0.7, 0.5))
		return
	G.s.flask[i] -= 1
	busy = 0.95
	_anim("drink", 0.95)
	G.sfx("drink", mid(), -4)
	await get_tree().create_timer(0.5).timeout
	if dead or not is_inside_tree():
		return
	if i == 0:
		heal(mhp * 0.5)
	else:
		mp = minf(mmp, mp + mmp * 0.6)
		sp = msp
	G.sfx("heal", mid(), -8, 1.3)
	Fx.burst(mid(), Mote.COL[i], 26, 2.2, 0.12, 0.9, 1.5)
func _pick_lock() -> Mob:
	var best: Mob = null
	var bs := 0.35
	for a in G.actors:
		if a is Mob and not a.dead and not a.gone and foes(self, a):
			var v := a.mid() - cam.global_position
			var s := aim_dir().dot(v.normalized()) - v.length() * 0.012
			if v.length() < 36 and s > bs:
				bs = s
				best = a
	return best
