class_name Mob extends Actor
# Creatures, townsfolk and companions. One brain with different jobs.
var id := ""
var d := {}
var home := Vector3.ZERO
var foe: Actor
var alert := 0.0
var sus := 0.0
var think := 0.0
var cds := {}
var busy := 0.0
var pend := {}
var goal := Vector3.INF
var wait := 0.0
var weapon := {}
var dmg := 8.0
var spd := 5.0
var side := 1.0
var stuck := 0.0
var dodge := Vector3.ZERO
var dodge_t := 0.0
var npc := {}
var ally := {}
var master: Actor
var ttl := -1.0
var phase := 0
var fly := 0.0
var air_t := 0.0
var loot: Array = []
var looted := false
var dt_t := 0.0
var gone := false
var quest := ""
var fled := false
var said := 0.0
var chief := false
var circ := 0.0
var frame := 0
var snd_t := 0.0
var acc := 0.0
var nid := 0  # online: the number every game knows this creature by
var area := ""  # online: which place it belongs to
var owner_pid := 0
var boss_pid := 0
var hitters := {}
var credit: Array = []
var sent := 0
var cdef := false
var to := Vector3.ZERO
var to_y := 0.0
var to_f := 0
var to_s := 0.0
var quiet_t := 0.0
static func make(i: String, l: int, p: Vector3, o := {}) -> Mob:
	var m := Mob.new()
	m.id = i
	m.lv = maxi(1, l)
	m.d = o.get("def", {}) if o.has("def") else Mobs.def(i)
	m.cdef = o.has("def")
	m.home = p
	m.position = p
	m.init(o)
	return m
func init(o: Dictionary) -> void:
	nm = o.get("name", d.n)
	team = d.team
	boss = id.substr(5) if id.begins_with("boss:") else ""
	chief = d.has("chief") or boss != ""
	var k := 1.0 + (lv - 1) * 0.105
	mhp = d.hp * (k if boss == "" else 1.0 + maxf(0, G.s.get("lv", 1) - 12) * 0.03)
	if boss == "webs" and G.game and G.game.count("qbrand") > 0:
		mhp *= 0.75
	hp = mhp
	dmg = d.d * (1.0 + (lv - 1) * 0.062) if boss == "" else float(d.d)
	spd = d.sp
	res = d.get("res", {}).duplicate()
	armor = d.get("armor", 0) + (lv * 0.8 if d.has("am") else 0.0)
	mp = 200
	mmp = 200
	sp = 100 + lv * 4
	msp = sp
	poise = 3.0 if chief else 1.0
	var r := RandomNumberGenerator.new()
	r.seed = o.get("seed", G.rng.randi())
	var lk: Dictionary = o.look if o.has("look") else Mobs.rand_look(r, d.look) if d.has("rand") else d.look.duplicate()
	if d.look.get("plan", "") == "beast" and not chief and not o.has("exact"):
		lk.s = lk.get("s", 1.0) * r.randf_range(0.92, 1.1)
	if o.has("skin"):
		lk.skin = o.skin
	var e := {}
	if d.has("am"):
		var a: String = G.pick(d.am, r)
		if a != "":
			for sl: String in ["chest", "legs", "feet", "hands"]:
				e[sl] = {"m": a, "tint": (d.tint as Color).lightened(r.randf_range(0, 0.12))} if d.has("tint") else {"m": a}
			if d.has("hood"):
				e.head = {"m": "Cloth", "tint": d.tint}
			elif d.has("helm") or (a in ["Iron", "Steel", "Silver"] and r.randf() < 0.6 and not lk.get("crown", false)):
				e.head = {"m": a}
	if d.has("wp"):
		var mats := ["Iron", "Steel", "Silver", "Leafsilver", "Cogwrought", "Obsidian", "Drakebone"]
		weapon = Items.weapon(G.pick(d.wp, r), mats[clampi(lv / 5 + (1 if chief else 0), 0, 6)], Items.roll_q(r, 0.6 if chief else 0.0), lv, r)
		e.weapon = weapon
		if d.has("shield") and Items.WT[weapon.t][4] == 0:
			e.shield = Items.armor("shield", "Steel")
	if d.has("cape"):
		e.cape = d.cape
	if o.has("eq"):
		e = o.eq
		weapon = e.get("weapon", {})
	rig = Rig.new()
	add_child(rig)
	rig.build(lk, e)
	var s: float = lk.get("s", 1.0)
	var plan: String = lk.get("plan", "man")
	setup_body({"man": 0.36 * lk.get("bulk", 1.0), "beast": lk.get("fat", 0.3) + lk.get("len", 1.0) * 0.14, "spider": 0.7, "snake": 0.45}[plan] * s, {"man": 1.8, "beast": lk.get("h", 0.8) + lk.get("fat", 0.3) + lk.get("neck", 0.0) * 0.5, "spider": 1.2, "snake": 1.6}[plan] * s)
	rotation.y = r.randf() * TAU
	think = r.randf() * 0.4
	side = 1.0 if r.randf() < 0.5 else -1.0
	cds = {}
	wait = r.randf() * 4
	for i in atks().size():
		cds[i] = r.randf_range(0.2, 1.0) + (2.0 if i > 0 else 0.0)
func atks() -> Array:
	return d.ph[phase] if d.has("ph") else d.get("atk", [])
func reach() -> float:
	return rad + 1.5 + (0.35 * tall if tall > 2.4 else 0.0) + (0.8 + rig.S * 1.2 if d.look.has("wings") else 0.0) + (0.7 if weapon.get("t", "") in ["spear", "scythe", "greatsword"] else 0.0)
# ---------- perception ----------
func look_for() -> void:
	if npc.has("role") and npc.role not in ["guard"] and ally.is_empty():
		foe = null
		if npc.has("fix") or global_position.distance_to(home) > 45:  # those with a post keep to it, the rest never run far
			return
		for a in G.actors:
			if not a.dead and foes(self, a) and a.global_position.distance_to(global_position) < 11 and a.team != "beast":
				foe = a
		return
	if fx.has("calm"):
		foe = null
		alert = 0
		return
	if is_instance_valid(foe) and not foe.dead and foes(self, foe) and foe.global_position.distance_to(global_position) < (46.0 if boss == "" else 75.0) and not foe.fx.has("invis"):
		return
	foe = null
	var best := 9999.0
	var calm: bool = d.has("calm") and boss == "" and hp >= mhp
	for a in G.actors:
		if a == self or a.dead or not foes(self, a) or a.fx.has("invis") or (a is Mob and (a.gone or (a.npc.has("fix") and a.ally.is_empty()))):
			continue
		var v := a.global_position - global_position
		var ds := v.length()
		var R := 9.0 if calm else 38.0 if boss != "" else 26.0 if ally.is_empty() and master == null else 20.0
		if (a == G.player or a is Remote) and boss == "":
			var cone := (-global_basis.z).dot(v.normalized())
			var vis: float = (1.0 if cone > 0.1 else 0.35) * (G.player.noise() if a == G.player else (a as Remote).noise_v)
			R *= vis
			if ds < R:
				sus = minf(1.2, sus + 0.4 * (1.3 - ds / R) * 1.6)
			else:
				sus = maxf(0, sus - 0.06)
			if sus < 1.0:
				continue
			if ds > R * 1.4:
				continue
		elif d.has("prey") and ds > 14:
			continue
		if team == "beast" and a is Mob and a.d.has("prey") and G.rng.randf() < 0.9:
			continue
		if ds < R and ds < best and sees(a):
			best = ds
			foe = a
	if foe:
		rouse(foe)
	elif ally.is_empty() and master == null:
		alert = maxf(0, alert - 0.1)
func sees(a: Actor) -> bool:
	var q := PhysicsRayQueryParameters3D.create(global_position + Vector3(0, minf(tall * 0.8, 3), 0), a.mid(), 1)
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()
func rouse(f: Actor, spread := true) -> void:
	var was := alert
	foe = f
	alert = 8.0
	if npc.is_empty():
		sus = 1.2
	if was <= 0.0:
		if d.snd != "" and G.player and global_position.distance_to(G.player.global_position) < 45:
			G.sfx(d.snd, mid(), 0 if tall < 3 else 5, G.rng.randf_range(0.85, 1.15) / sqrt(maxf(rig.S, 0.7)) if d.snd not in ["fire", "frost"] else 1.0)
		if (boss != "" or has_meta("champ")) and f == G.player:
			G.ui.boss = self
			if d.has("say"):
				speak(d.say[0])
		if spread:
			for a in G.actors:
				if a is Mob and a.team == team and a != self and a.alert <= 0 and a.global_position.distance_to(global_position) < 17:
					a.rouse(f, false)
func hurt_by(f: Actor, _dm: float) -> void:
	if fx.has("calm"):
		fx.erase("calm")
	if has_meta("spar"): return
	if f and is_instance_valid(f) and f != self:
		if npc.has("role") and f == G.player and ally.is_empty():
			G.game.crime("assault", 40, self)
		if foes(self, f) or not npc.is_empty():
			if not is_instance_valid(foe) or G.rng.randf() < 0.4:
				rouse(f)
	if d.has("ph"):
		var np := mini(2, int((1.0 - hp / mhp) * 3.0))
		if np > phase:
			phase = np
			G.net.mev(self, "ph", [np])
			speak(d.say[phase])
			rig.play("roar", 1.6)
			busy = 1.6
			safe = 1.2
			G.sfx(d.snd, mid(), 6, 0.8)
			G.player.shake(0.6)
			Fx.ring(global_position, Color(1, 0.6, 0.3), 1, 14, 0.8)
			cds.clear()
			pend = {}
	if d.has("fly") and fly > 0 and hp < mhp * 0.8 and G.rng.randf() < 0.15:
		air_t = 0
func speak(t: String) -> void:
	G.ui.subtitle(nm, t)
	G.voice.say(self, t)
# ---------- death ----------
func die(from: Actor) -> void:
	if G.on and not remote:
		credit = G.net.credit(self, from if is_instance_valid(from) else null)
		G.net.mev(self, "dead", credit)
	dead = true
	hp = 0
	rig.dead = true
	rig.act = ""
	rig.act_t = 0
	collision_layer = 0
	pend = {}
	fly = 0.0
	dt_t = 0.0
	G.sfx("die" if d.snd == "grunt" else d.snd if d.snd != "" else "hit", mid(), 1, 0.8 / sqrt(maxf(rig.S, 0.7)) if d.snd != "roar" else 0.7)
	if not ally.is_empty():
		if not remote:
			G.game.ally_down(self)
		return
	if has_meta("summon"):
		Fx.burst(mid(), Color(0.6, 0.6, 1), 30, 3, 0.14)
		create_tween().tween_callback(remove).set_delay(0.6)
		return
	if boss != "":
		G.player.slow(0.25, 1.4)
		for i in 6:
			Fx.burst(global_position + Vector3(G.rng.randf_range(-3, 3), i * 0.7, G.rng.randf_range(-3, 3)), Color(1, 0.7, 0.3), 40, 8, 0.3, 1.4, 1)
	if G.on and G.net.id not in credit:
		return
	roll_loot()
	G.game.killed(self, from if is_instance_valid(from) else null)
func roll_loot() -> void:
	var r := G.rng
	if boss.begins_with("r_"):  # raid keepers: the great prize comes at the end, once a day
		loot = [Items.gear(lv + 2, r, 0.6), Items.stack("gold", 60 + lv * 8), Items.stack("crystal", 1)]
		return
	for l: String in d.get("loot", []):
		if r.randf() < 0.62:
			loot.append(Items.stack(l, r.randi_range(1, 2) if l not in ["dbone", "heart", "eye"] else 1))
	if not weapon.is_empty() and r.randf() < (0.4 if not chief else 1.0):
		loot.append(weapon)
	if weapon.get("t", "") == "bow":
		loot.append(Items.stack("arrow", r.randi_range(3, 9)))
	if rig.eq.get("chest") and npc.is_empty() and r.randf() < 0.3:
		loot.append(Items.armor(G.pick(["chest", "legs", "feet", "hands"], r), rig.eq.chest.m, Items.roll_q(r), lv, r))
	if d.look.get("plan", "man") == "man" and d.team not in ["fire", "ice", "guardian"]:
		loot.append(Items.stack("gold", r.randi_range(2, 8) + lv * 2 * (4 if chief else 1)))
		if r.randf() < 0.3:
			loot.append(Items.stack(G.pick(["hp1", "mp1", "bread", "ale", "pick", "cheese"], r)))
	if chief:
		loot.append(Items.gear(lv + 2, r, 0.5))
		loot.append(Items.stack("gold", 40 + lv * 12))
	if boss != "":
		loot = [Items.unique(boss), Items.stack("gold", 400 + lv * 40), Items.stack("seal"), Items.stack("crystal", 3), Items.gear(lv + 4, r, 1.0), Items.gear(lv + 4, r, 1.0), Items.tome(Magic.random_spell(lv, r))]
		if d.team == "dragon":
			loot.append(Items.stack("dbone", 3))
			loot.append(Items.stack("dscale", 4))
	elif quest != "":
		loot.append(Items.stack("relic"))
func revive(m: Actor) -> void:
	dead = false
	hp = mhp * 0.6
	rig.dead = false
	rig.act = ""
	collision_layer = 2
	master = m
	team = m.team
	ttl = 90
	set_meta("summon", true)
	npc = {}
	foe = null
	alert = 0
	looted = true
	fled = false
	rig.mi.set_instance_shader_parameter("fade", 0.7)
	rig.look.fade = 0.75
	Fx.burst(mid(), Color(0.4, 1, 0.6), 50, 3, 0.14, 1.2, 1)
	G.sfx("dark", mid())
# ---------- main loop ----------
func _physics_process(dt: float) -> void:
	frame += 1
	if not is_instance_valid(G.player):
		return
	var pd := G.near_d(global_position)
	if remote and not dead:
		_puppet(dt)
		return
	acc += dt
	if boss == "" and not dead:  # who is far off, or behind the eye and at peace, thinks a little less often
		var every := 4 if pd > 70 else 1
		if every == 1 and foe == null and knock.length_squared() < 0.1 and pd > 12:
			var cm := G.player.cam
			var seen := (global_position - cm.global_position).dot(-cm.global_basis.z) > 0
			every = (3 if pd > 45 else 2 if pd > 28 else 1) if seen else 4
		if every > 1 and (frame + uid) % every != 0: return
	dt = acc
	acc = 0.0
	if gone:
		_schedule(dt)
		return
	if dead:
		dt_t += dt
		rig.tick(dt) if dt_t < 2.5 else null
		global_position.y = move_toward(global_position.y, G.floor_y(global_position), dt * 12)
		if dt_t > 150 and pd > 25:
			remove()
		return
	tick_fx(dt)
	if dead:
		return
	if ttl > 0:
		ttl -= dt
		if ttl <= 0:
			die(null)
			return
	if d.has("regen") and not fx.has("burn"):
		hp = minf(mhp, hp + d.regen * dt)
	for k: Variant in cds:
		cds[k] -= dt
	busy = maxf(0, busy - dt)
	think -= dt
	said -= dt
	if think <= 0:
		think = 0.35
		look_for()
	if fx.has("cloak"):
		_cloak(dt)
	var want := Vector3.ZERO
	rig.combat = foe != null
	rig.block = false
	blocking = false
	rig.sit = false
	rig.talk = false
	rig.work = false
	if stag > 0 or fx.has("frozen"):
		pend = {}
		busy = maxf(busy, 0.1)
	else:
		if not pend.is_empty():
			_pending(dt)
		if fx.has("fear") and is_instance_valid(G.player):
			want = _away(foe if foe else G.player) * spd
		elif is_instance_valid(foe) and not foe.dead:
			want = _fight(dt)
		elif not ally.is_empty() or master != null:
			want = _follow(dt)
		elif not npc.is_empty():
			want = _npc(dt)
		else:
			want = _roam(dt)
	_move(want, dt)
	rig.tick(dt) if pd < 90 or frame % 3 == 0 else null
func _cloak(dt: float) -> void:
	fx.cloak.acc = fx.cloak.get("acc", 0.0) - dt
	if fx.cloak.acc < 0:
		fx.cloak.acc = 0.8
		for a in Magic.near(global_position, 3.4, self):
			Magic.strike(a, fx.cloak.v, fx.cloak.el, self, {"quiet": true})
func _errand() -> Vector3:  # somewhere not too far away
	var L: Array = npc.get("pts", [global_position])
	var best: Vector3 = G.pick(L)
	for i in 3:
		var q: Vector3 = G.pick(L)
		if q.distance_squared_to(global_position) < best.distance_squared_to(global_position): best = q
	return best + Vector3(G.rng.randf_range(-1, 1), 0, G.rng.randf_range(-1, 1))
var way: Array = []
var way_to := Vector3.INF
func _street(to: Vector3) -> Vector3:  # round the houses, along the streets
	if G.inside or global_position.distance_to(to) < 4.0: return _dir(to)
	if way_to.distance_to(to) > 1.0:
		way_to = to
		var st: Site = G.world.sites.get(int(npc.get("place", -1)))
		way = st.route(global_position, to) if st else [to]
	while way.size() > 1 and Vector2(way[0].x - global_position.x, way[0].z - global_position.z).length() < 0.9: way.pop_front()
	return _dir(way[0] if way.size() > 0 else to)
func _dir(to: Vector3) -> Vector3:
	var q := to
	if G.inside:
		q = G.inside.path(global_position, to)
	var v := q - global_position
	v.y = 0
	return v.normalized() if v.length() > 0.05 else Vector3.ZERO
func _away(a: Actor) -> Vector3:
	var v := global_position - a.global_position
	v.y = 0
	return v.normalized()
func face(v: Vector3, dt: float, r := 7.0) -> void:
	if v.length() > 0.05:
		rotation.y = lerp_angle(rotation.y, atan2(-v.x, -v.z), 1.0 - exp(-dt * r / maxf(1.0, tall * 0.4)))
func _move(w: Vector3, dt: float) -> void:
	w *= speed_mul()
	if dodge_t > 0:
		dodge_t -= dt
		if w.length() > 0.2:
			w = (w.normalized() * 0.3 + dodge).normalized() * w.length()
	var v := w + knock
	velocity = velocity.lerp(Vector3(v.x, 0, v.z), 1.0 - exp(-dt * 9))
	velocity.y = 0
	if knock.length() > 1:
		velocity.x = v.x
		velocity.z = v.z
	var b := global_position
	if velocity.length() > 0.03 and dt > 0:
		var tv := velocity
		velocity *= dt / get_physics_process_delta_time()
		move_and_slide()
		velocity = tv
	var mv := Vector2(global_position.x - b.x, global_position.z - b.z).length() / maxf(dt, 0.001)
	if w.length() > 1 and mv < w.length() * 0.3:
		stuck += dt
	else:
		stuck = maxf(0, stuck - dt)
	if stuck > 0.5:
		stuck = 0
		side = -side
		dodge = Vector3(w.z, 0, -w.x).normalized() * side
		dodge_t = 1.0
		if goal != Vector3.INF and G.rng.randf() < 0.4:
			goal = Vector3.INF
	var fy := G.floor_y(global_position)
	if not G.inside:
		var wy := G.world.water_y(global_position)
		var dk := G.world.deck_y(global_position)
		if dk > -500:
			fy = dk
		elif wy > fy + tall * 0.6:
			fy = wy - tall * 0.6
	global_position.y = lerpf(global_position.y, fy + fly, 1.0 - exp(-dt * (14 if fly <= 0 else 3)))
	rig.speed = mv if stag <= 0 else 0.0
	rig.fly = fly > 1.5
	if rig.speed > 0.6 and fly <= 0:
		snd_t -= dt * rig.speed
		if snd_t < 0:
			snd_t = 2.3 * maxf(rig.S, 0.8)
			if G.player and tall > 2.4 and global_position.distance_to(G.player.global_position) < 40:
				G.sfx("hit", global_position, 0 if tall > 4 else -8, 0.45)
				G.player.shake(clampf(0.25 - global_position.distance_to(G.player.global_position) / 120, 0, 1) * tall / 5)
func _roam(dt: float) -> Vector3:
	if d.has("fly") and boss == "" and not G.inside and G.h1(uid, G.day()) < 0.5:
		fly = move_toward(fly, 26, dt * 5)
		circ += dt * 0.25
		var q := home + Vector3(cos(circ), 0, sin(circ)) * 60
		var v := q - global_position
		v.y = 0
		face(v, dt, 3)
		return v.limit_length(1) * 11
	fly = move_toward(fly, 0, dt * 6)
	wait -= dt
	var human: bool = d.look.get("plan", "man") == "man" and d.has("rand")
	if human and G.is_night() and int(home.x) % 2 == 0:
		rig.sit = true
		sus = maxf(0, sus - dt * 0.1)
		return Vector3.ZERO
	if wait <= 0:
		wait = G.rng.randf_range(3, 9)
		goal = home + Vector3(G.rng.randf_range(-7, 7), 0, G.rng.randf_range(-7, 7)) * (2.2 if team == "beast" and not G.inside else 1.0) if G.rng.randf() < 0.7 else Vector3.INF
	if goal == Vector3.INF:
		return Vector3.ZERO
	var v := goal - global_position
	v.y = 0
	if v.length() < 0.8:
		goal = Vector3.INF
		return Vector3.ZERO
	var dr := _dir(goal)
	face(dr, dt, 4)
	return dr * minf(1.7, spd * 0.4) * maxf(1, rig.S * 0.8)
# ---------- combat ----------
func _fight(dt: float) -> Vector3:
	var v := foe.global_position - global_position
	v.y = 0
	var ds := v.length() - foe.rad
	var dr := v.normalized()
	alert = 8
	var at := atks()
	rig.aim = clampf(rad_to_deg(atan2(foe.mid().y - mid().y, maxf(v.length(), 1))), -60, 60)
	if d.has("prey") or (npc.has("role") and npc.role != "guard" and ally.is_empty()):
		if ds > 30:
			foe = null
		face(-dr, dt)
		return -dr * spd
	if d.has("coward") and hp < mhp * 0.22 and not fled and not chief:
		fled = true
		G.game.shout(self)
	if fled and ds < 16 and hp < mhp * 0.4:
		face(-dr, dt)
		return -dr * spd
	if busy <= 0 or pend.get("track", false):
		face(v, dt, 9 if busy <= 0 else 3)
	if ds > 60 and boss == "":
		foe = null
		return Vector3.ZERO
	# dragons take to the air
	if d.has("fly"):
		air_t -= dt
		if air_t < -G.rng.randf_range(16, 26) and hp > mhp * 0.15:
			air_t = 13.0
		if air_t > 0:
			fly = move_toward(fly, 11.0 + rig.S * 2, dt * 8)
			circ += dt * 0.45 * side
			var q := foe.global_position + Vector3(cos(circ), 0, sin(circ)) * (20 + rig.S * 3)
			var w := q - global_position
			w.y = 0
			if cds.get("air", 0.0) <= 0 and ds < 42 and fly > 6:
				cds.air = 3.6
				rig.play("breath", 1.3)
				var e: String = d.get("el", "fire")
				var c := _elc(e)
				G.sfx("roar", mid(), -3)
				face(v, 1)
				G.net.mev(self, "air", [G.net.ref(foe)])
				for i in 4:
					get_tree().create_timer(0.25 + i * 0.22).timeout.connect(func() -> void: if is_instance_valid(self) and not dead and is_instance_valid(foe): var h := global_position + Vector3(0, tall * 0.8, 0) - global_basis.z * rad * 2; Magic.shoot(self, h, (foe.mid() + foe.velocity * 0.4 + Vector3(G.rng.randf_range(-2, 2), 0, G.rng.randf_range(-2, 2)) - h).normalized() * 30, {"d": dmg * 0.6, "el": e, "c": c, "r": 3.2, "sz": 0.6}))
			face(v if rig.act == "breath" else w, dt, 5)
			return w.limit_length(1) * 13
		fly = move_toward(fly, 0, dt * 9)
		if fly > 1:
			return dr * 6
	if busy > 0:
		return dr * pend.get("lunge", 0.0) if not pend.is_empty() else Vector3.ZERO
	var ranged := false
	for i in at.size():
		var a: Array = at[i]
		if a[0] in ["bow", "bolt"]:
			ranged = true
		if cds.get(i, 0.0) > 0:
			continue
		var r := {"melee": reach(), "heavy": reach() + 0.4, "slam": reach() + 1.0, "leap": 8.0, "bow": 32.0, "bolt": 26.0, "breath": 13.0 + rad * 2, "web": 18.0, "summon": 28.0, "tail": reach() + 2, "nova": 8.0, "quake": 13.0, "charge": 26.0, "rock": 34.0, "meteor": 40.0, "storm": 34.0, "wave": 24.0, "beam": 30.0, "blink": 30.0, "leapslam": 22.0}.get(a[0], 3.0) as float
		var lo := {"leap": 3.5, "charge": 8.0, "rock": 7.0, "web": 4.0, "blink": 7.0, "leapslam": 7.0}.get(a[0], 0.0) as float
		if ds > r or ds < lo or (a[0] in ["bow", "bolt", "rock", "web", "beam"] and not sees(foe)):
			continue
		cds[i] = a[2] * G.rng.randf_range(0.85, 1.35) + 0.5
		_begin(a, ds)
		return Vector3.ZERO
	if ranged and at[0][0] in ["bow", "bolt"]:
		var str := Vector3(dr.z, 0, -dr.x) * side * 0.6
		if ds < 9:
			return (-dr + str).normalized() * spd * 0.75
		elif ds < 20 and sees(foe):
			return str * spd * 0.55
	elif ds < reach() * 0.92:
		if d.get("blk", 0.0) > 0 and (foe is Player and foe.swinging() or foe is Remote and foe.swing > 0):
			blocking = G.h1(frame / 40, uid) < d.blk
			rig.block = blocking
		if cds.get(0, 0.0) > 0.35:
			return Vector3(dr.z, 0, -dr.x) * side * spd * 0.28 - dr * (0.9 if ds < reach() * 0.55 else 0.0)
		return Vector3.ZERO
	return _dir(foe.global_position) * spd * (1.0 if ds > 3 else 0.8)
func _elc(e: String) -> Color:
	return {"fire": Color(1, 0.45, 0.12), "frost": Color(0.5, 0.82, 1), "shock": Color(0.75, 0.7, 1), "poison": Color(0.5, 0.95, 0.3), "dark": Color(0.6, 0.55, 0.7), "blood": Color(0.95, 0.1, 0.15)}.get(e, Color(1, 0.8, 0.5))
func _begin(a: Array, ds: float) -> void:
	var big := clampf(sqrt(rig.S), 0.9, 1.8)
	var k: String = a[0]
	var el: String = a[3] if a.size() > 3 and k in ["melee", "nova"] else "phys"
	var an := "slash1"
	var wind := 0.5 * big
	var tot := 1.0 * big
	var o := {"k": k, "m": a[1], "el": el, "x": a[3] if a.size() > 3 else ""}
	match k:
		"melee":
			an = G.pick(["slash1", "slash2", "over"]) if d.look.get("plan", "man") == "man" else "bite" if G.rng.randf() < 0.6 or d.look.get("plan") != "beast" else "claw"
			o.track = true
			if weapon.get("t", "") in ["spear", "dagger"]:
				an = "thrust"
		"heavy":
			an = "over"
			wind = 0.85 * big
			tot = 1.4 * big
			o.heavy = true
			glow_t = 0.35
			glow_c = Color(1, 0.3, 0.2, 0.5)
		"slam":
			an = "slam"
			wind = 0.95 * big
			tot = 1.7 * big
			Fx.ring(global_position - global_basis.z * reach() * 0.7, Color(1, 0.35, 0.15), 3.2 + rad, 3.4 + rad, wind)
		"leap":
			an = "bite" if d.look.get("plan", "man") != "man" else "over"
			wind = 0.45
			tot = 0.8
			o.lunge = clampf(ds * 2.4, 6, 17)
			o.track = true
		"bow":
			an = "shoot"
			wind = 0.95
			tot = 1.3
			rig.draw = 1.0
			o.track = true
		"bolt":
			an = "cast"
			wind = 0.55
			tot = 1.0
			o.track = true
		"web":
			an = "breath"
			wind = 0.6
			tot = 1.0
			o.track = true
		"breath":
			an = "breath"
			wind = 0.55
			tot = 2.2
			o.track = true
		"tail":
			an = "tail"
			wind = 0.45
			tot = 1.0
		"summon":
			an = "roar"
			wind = 0.9
			tot = 1.5
		"nova", "quake":
			an = "slam"
			wind = 1.15
			tot = 1.9
			var r := 8.0 + rad if k == "nova" else 12.0 + rad
			Fx.ring(global_position, _elc(el) if k == "nova" else Color(1, 0.35, 0.15), r, r, wind)
		"charge":
			an = "roar"
			wind = 0.9
			tot = 2.3
			Fx.ring(global_position, Color(1, 0.3, 0.1), 2, rad * 2, 0.9)
		"rock":
			an = "over"
			wind = 0.9
			tot = 1.5
			o.track = true
		"meteor", "storm":
			an = "roar"
			wind = 0.9
			tot = 1.6
		"wave", "beam":
			an = "cast" if d.look.get("plan", "man") == "man" else "breath"
			wind = 0.9
			tot = 1.6
			o.track = true
		"blink":
			an = ""
			wind = 0.05
			tot = 0.4
		"leapslam":
			an = "roar"
			wind = 0.6
			tot = 1.7
			o.track = true
	if an != "":
		rig.play(an, tot)
	busy = tot
	o.t = wind
	o.tot = tot
	pend = o
	G.net.mev(self, "begin", [o, an, tot, G.net.ref(foe)])
	if k in ["melee", "heavy", "leap"] and tall > 1.0:
		get_tree().create_timer(maxf(0, wind - 0.12)).timeout.connect(func() -> void: if is_instance_valid(self) and not dead: G.sfx("swing", mid(), -4 if tall < 3 else 2, 1.0 / big))
func _hits(r: float, arc: float, m: float, el: String, o := {}) -> void:
	var n := 0
	for a in G.actors:
		if a.dead or not foes(self, a) or (a is Mob and a.gone):
			continue
		var v := a.global_position - global_position
		if absf(v.y) > tall + 1.2:
			continue
		v.y = 0
		if v.length() - a.rad > r or (-global_basis.z).dot(v.normalized()) < arc:
			continue
		n += 1
		var dl := a.take(dmg * m * (1 + weapon.get("d", 0.0) * 0.006), "phys", self, o)
		if dl > 0:
			G.sfx("hit", a.mid(), 0, 1.0 / sqrt(maxf(rig.S, 0.8)))
			if el != "phys":
				Magic.strike(a, dmg * m * 0.35, el, self, {"quiet": true})
			if a == G.player:
				G.player.shake(0.2 + 0.1 * minf(tall, 5))
func _pending(dt: float) -> void:
	pend.t -= dt
	if pend.has("run"):  # charging or leaping after the wind-up
		pend.run -= dt
		if pend.run <= 0:
			if pend.k == "leapslam":
				Magic.quake(self, global_position, 6 + rad, dmg * pend.m, "phys")
			pend = {}
			return
		knock = -global_basis.z * pend.v
		if pend.k == "charge" and not pend.has("done"):
			Break.smash(global_position - global_basis.z * rad, rad)
			for a in Magic.near(global_position - global_basis.z * rad, 1.2 + rad * 0.5, self):
				a.take(dmg * pend.m, "phys", self, {"heavy": true, "knock": 14.0})
				pend.done = true
		return
	if pend.t > 0 or pend.has("hit"):
		if pend.k == "breath" and pend.has("hit"):
			_breath(dt)
		if busy <= 0:
			pend = {}
		return
	pend.hit = true
	pend.track = pend.k == "breath"
	pend.erase("lunge")
	var m: float = pend.m
	var f := -global_basis.z
	var tg: Vector3 = foe.mid() if is_instance_valid(foe) else mid() + f * 10
	match pend.k:
		"melee", "leap":
			_hits(reach() + 0.35, 0.35, m, pend.el, {"knock": 1.5 * tall})
		"heavy":
			_hits(reach() + 0.8, 0.45, m, "phys", {"heavy": true, "knock": 5.0})
		"slam":
			var p := global_position + f * reach() * 0.7
			Magic.quake(self, p, 3.4 + rad, dmg * m, "phys")
		"bow":
			rig.draw = 0.0
			var h := mid() + Vector3(0, tall * 0.25, 0) + f * (rad + 0.2)
			var tt := h.distance_to(tg) / 38.0
			var aim := tg + (foe.velocity * tt * 0.75 if is_instance_valid(foe) else Vector3.ZERO) + Vector3(0, 0.5 * 9.8 * tt * tt, 0)
			var sp2 := 0.03 * h.distance_to(tg)
			Magic.shoot(self, h, (aim + Vector3(G.rng.randf_range(-sp2, sp2), G.rng.randf_range(-sp2, sp2), G.rng.randf_range(-sp2, sp2)) - h).normalized() * 38, {"d": dmg * m, "el": "phys", "mesh": Gear.arrow(), "g": 9.8})
			G.sfx("bow", h)
		"bolt":
			var h := global_position + Vector3(0, tall * 0.78, 0)
			Magic.cast(self, pend.x, (tg - h).normalized(), dmg * m / maxf(Magic.S[pend.x].p, 1) * 0.95, true)
		"web":
			var h := mid() + f * rad
			Magic.shoot(self, h, (tg - h).normalized() * 22, {"d": dmg * m, "el": "poison", "c": Color(0.35, 0.6, 0.2) if team == "giant" else Color(0.9, 0.95, 0.9), "web": true, "sz": 0.4})
		"breath":
			G.sfx("fire", mid(), 4, 0.7)
			G.sfx("roar", mid(), -4, 1.3)
		"tail":
			for a in Magic.near(global_position, reach() + 3, self):
				if global_basis.z.dot((a.global_position - global_position).normalized()) > -0.4:
					a.take(dmg * m, "phys", self, {"heavy": true, "knock": 12.0})
			Break.smash(global_position + global_basis.z * reach(), 3)
		"summon":
			var n := 0 if not remote else 9
			for a in G.actors:
				if a is Mob and a.master == self and not a.dead:
					n += 1
			if n < 4:
				for i in (2 if chief else 1):
					G.game.summon(self, pend.x, 1.0, i)
		"nova":
			var c := _elc(pend.el)
			Magic.nova_fx(global_position, mid(), pend.el, c, 8 + rad)
			G.sfx("boom", mid())
			for a in Magic.near(global_position, 8 + rad, self):
				Magic.strike(a, dmg * m, pend.el, self, {"knock": 8.0})
		"quake":
			Magic.quake(self, global_position, 12 + rad, dmg * m, "phys")
		"charge":
			pend.run = 1.1
			pend.v = 17.0
		"leapslam":
			pend.run = 0.6
			pend.v = clampf(global_position.distance_to(tg) / 0.6, 5, 32)
		"rock":
			var g := Geo.new()
			g.set_mat(3, Color.WHITE, 0, 1.5)
			g.blob(Vector3.ZERO, Vector3.ONE * 0.9, frame)
			var h := global_position + Vector3(0, tall * 0.95, 0) + f * rad
			var tt := h.distance_to(tg) / 24.0
			Magic.shoot(self, h, (tg + Vector3(0, 4.9 * tt * tt, 0) - h).normalized() * 25, {"d": dmg * m, "el": "phys", "mesh": g.mesh(), "g": 9.8, "r": 4.0, "rock": true, "sz": 0.8, "c": Color(0.6, 0.55, 0.5)})
		"meteor":
			Magic.cast(self, "Meteor Shower", (tg - mid()).normalized(), dmg * m / 52.0, true)
		"storm":
			Magic.cast(self, "Thousand Bolts", (tg - mid()).normalized(), dmg * m / 44.0, true)
		"wave":
			for i in 5:
				var dv := (tg - global_position)
				dv.y = 0
				Magic.shoot(self, global_position + Vector3(0, 1, 0) + f * rad, dv.normalized().rotated(Vector3.UP, (i - 2) * 0.2) * 15, {"d": dmg * m * 0.7, "el": "frost", "c": Color(0.3, 0.75, 0.95), "sz": 0.8, "life": 2.2})
			G.sfx("splash", mid(), 4, 0.6)
		"beam":
			var h := global_position + Vector3(0, tall * 0.88, 0) + f * rad
			Fx.bolt(h, tg, Color(0.4, 0.95, 1), 0.7)
			G.sfx("shock", h, 4, 0.7)
			if is_instance_valid(foe) and sees(foe):
				Magic.strike(foe, dmg * m, "shock", self, {"knock": 6.0})
			Break.smash(tg, 1.5)
		"blink":
			if is_instance_valid(foe):
				Fx.burst(mid(), _elc("blood"), 40, 4, 0.18)
				var b := foe.global_position + foe.global_basis.z * (reach() * 0.8)
				global_position = Vector3(b.x, G.floor_y(b), b.z)
				Fx.burst(mid(), _elc("blood"), 40, 4, 0.18)
				G.sfx("blink", mid())
				face(foe.global_position - global_position, 1, 99)
				cds[0] = 0.3
	if pend.has("run"):
		busy = pend.run + 0.4
func _breath(dt: float) -> void:
	if busy < 0.4:
		return
	var e: String = d.get("el", "fire")
	var c := _elc(e)
	var f := -global_basis.z
	var h := rig.sk.global_transform * rig.sk.get_bone_global_pose(rig.B.get("head", 0)).origin
	var tg := foe.mid() if is_instance_valid(foe) else h + f * 10
	var dv := (f * 0.6 + (tg - h).normalized()).normalized()
	for i in 2:
		Magic.shoot(self, h + f * rad * 0.6, (dv + Vector3(G.rng.randf_range(-0.13, 0.13), G.rng.randf_range(-0.09, 0.09), G.rng.randf_range(-0.13, 0.13))) * G.rng.randf_range(17, 24), {"d": 0.0, "el": e, "c": c, "life": 0.7, "sz": 0.55, "ghost": true})
	pend.bt = pend.get("bt", 0.0) - dt
	if pend.bt <= 0:
		pend.bt = 0.3
		Fx.light(h + dv * 5.0, c, 13, 0.45, 5)
		if e == "fire":
			Look.hot(h + dv * 6.0, 3.0, 0.8, 0.6)
			if G.rng.randf() < 0.5: Fx.mark(h + dv * G.rng.randf_range(6, 11), 1.6, "burn", 6.0)
		for a in Magic.near(global_position, 13 + rad * 2, self):
			if (a.mid() - h).normalized().dot(dv) > 0.84:
				Magic.strike(a, dmg * pend.m * 0.34, e, self, {"quiet": true})
				if a == G.player:
					G.player.shake(0.12)
# ---------- companions and summons ----------
func _follow(dt: float) -> Vector3:
	var m: Actor = master if master else G.player
	if not is_instance_valid(m):
		return Vector3.ZERO
	if ally.get("stay", false):
		return Vector3.ZERO
	var v := m.global_position - global_position
	v.y = 0
	var ds := v.length()
	hp = minf(mhp, hp + mhp * 0.015 * dt)
	if ds > 42 and m == G.player:
		global_position = m.global_position + m.global_basis.z * 3
		return Vector3.ZERO
	if ally.get("cls", "") == "mage" and cds.get("heal", 0.0) <= 0 and G.player.hp < G.player.mhp * 0.55 and ds < 14:
		cds.heal = 14.0
		rig.play("cast", 0.9)
		G.player.heal(25 + lv * 5)
		G.sfx("heal", mid())
		speak("Hold still. There.")
	var gap := 3.0 + (uid % 4) * 0.8
	if ds < gap:
		if ds < 3.4:
			face(v, dt, 3)
		return Vector3.ZERO
	var dr := _dir(m.global_position + Vector3(sin(uid * 2.4), 0, cos(uid * 2.4)) * 1.8)
	face(dr, dt)
	return dr * clampf(ds * 1.2, 1.5, maxf(spd, 6.6 if ds > 9 else 5))
# ---------- townsfolk ----------
func _schedule(_dt: float) -> void:  # indoors for the night; reappears at the door in the morning
	if not G.is_night():
		gone = false
		visible = true
		collision_layer = 2
func _npc(dt: float) -> Vector3:
	var pl := G.player
	var v := pl.global_position - global_position
	v.y = 0
	if G.ui.talking == self:
		face(v, dt)
		rig.talk = true
		return Vector3.ZERO
	if npc.role == "guard" and G.s.bounty > 0 and v.length() < 13 and not pl.fx.has("invis") and G.game.arrest_cd <= 0 and not G.ui.open_win:
		if v.length() < 3.2:
			G.game.arrest(self)
			return Vector3.ZERO
		face(v, dt)
		return _dir(pl.global_position) * 4.6
	if npc.role in ["needy", "driver", "ostler"]:  # out in the open, looking about for somebody
		var w := (npc.post as Vector3) - global_position
		w.y = 0
		if w.length() > 1.2:
			face(w, dt, 4)
			return w.normalized() * 1.5
		var open_: bool = npc.role != "needy" or get_meta("mk", 0) > 0
		if v.length() < (16.0 if open_ else 5.0):
			face(v, dt, 4)
			rig.talk = open_ and npc.role == "needy" and v.length() > 3.4
			if open_ and v.length() > 3.4 and v.length() < 15 and said <= 0:
				said = G.rng.randf_range(14, 24)
				G.ui.bark(self, G.pick(Plight.CALL) if npc.role == "needy" else "Wagon! Dry seats, honest prices!" if npc.role == "driver" else "Horses! Good legs, all four of them!")
		else:
			var u := float(npc.get("yaw", 0.0)) + sin(Time.get_ticks_msec() * 0.0006 + uid) * 1.1
			rotation.y = lerp_angle(rotation.y, u, minf(1.0, dt * 2.5))
			rig.talk = open_ and npc.role == "needy" and fmod(Time.get_ticks_msec() * 0.001 + uid * 1.7, 9.0) < 3.0
		return Vector3.ZERO
	if npc.has("way") and v.length() < 7 and said <= 0:
		said = G.rng.randf_range(16, 30)
		G.ui.bark(self, G.pick(Wayside.SAY[npc.way]))
	if npc.has("go"):  # on the way to somewhere
		var f := Wayside.step(self, dt)
		if v.length() < 2.6:
			face(v, dt, 4)
			return Vector3.ZERO
		face(f, dt, 3)
		return f * 1.55
	if npc.has("act"):  # a place by the fire, a block to chop on, somebody to talk to
		var w := (npc.post as Vector3) - global_position
		w.y = 0
		var bed: bool = G.is_night() and npc.way not in ["camp", "watch"]
		if not bed:
			if w.length() > (0.9 if npc.act != "sit" else 0.45):
				rig.sit = false
				var dr := _dir(npc.post)
				face(dr, dt, 4)
				return dr * 1.4
			rig.sit = npc.act == "sit"
			rig.work = npc.act == "work"
			if v.length() < 4 and npc.act not in ["sit", "work"]: face(v, dt, 3)
			else: rotation.y = lerp_angle(rotation.y, float(npc.yaw), minf(1.0, dt * 4))
			rig.talk = npc.act in ["talk", "sit"] and fmod(Time.get_ticks_msec() * 0.001 + uid * 2.3, 9.0) < 2.6
			return Vector3.ZERO
		rig.sit = false
	if npc.has("fix"):  # inside, at a counter or a table
		rig.sit = npc.role == "patron"
		if v.length() < 4 and not rig.sit:
			face(v, dt, 3)
		elif rig.sit:
			rotation.y = npc.get("yaw", rotation.y)
		return Vector3.ZERO
	if G.is_night() and npc.role != "guard":
		goal = npc.door
		if global_position.distance_to(goal) < 2.0:
			gone = true
			visible = false
			collision_layer = 0
			return Vector3.ZERO
	elif npc.has("post"):
		goal = npc.post
		if global_position.distance_to(goal) < 1.1:
			if npc.role == "smith" and v.length() > 3.5:
				rig.work = true
				if npc.has("yaw"):
					rotation.y = lerp_angle(rotation.y, npc.yaw, dt * 4)
					if frame % 65 == 0 and v.length() < 35:
						G.sfx("anvil", mid(), -8)
			elif v.length() < 6:
				face(v, dt, 3)
			return Vector3.ZERO
	else:
		wait -= dt
		if goal == Vector3.INF or wait <= 0:
			wait = G.rng.randf_range(12, 32)
			goal = _errand()
		if global_position.distance_to(goal) < 1.6:
			if npc.role == "farmer":
				rig.work = true
			if v.length() < 3 and said <= 0:
				said = 25
				G.ui.bark(self, G.game.bark(self))
			return Vector3.ZERO
	var w := goal - global_position
	w.y = 0
	var dr := _street(goal)
	face(dr, dt, 4)
	return dr * (1.5 if npc.role != "guard" else 1.7)
func set_script_fly() -> void:  # the dragon seen leaving Harrow's Rest: scenery, not a fight
	team = "omen"
	d = d.duplicate(true)
	d.atk = []
	keep = false
	fly = 34.0
	collision_layer = 0
	set_physics_process(false)
	ready.connect(func() -> void: var t := create_tween(); rig.fly = true; look_at(Vector3(global_position.x - 400, global_position.y, global_position.z - 700)); G.sfx("roar", global_position, 10); t.tween_property(self, "global_position", global_position + Vector3(-400, 90, -700), 26); t.tween_callback(remove))
	set_process(true)
func _process(dt: float) -> void:
	if team == "omen" and rig:
		rig.tick(dt)
# ---------- online: a creature that another player's game is running ----------
func told(q: Array) -> void:
	to = q[1]
	to_y = q[2]
	to_s = q[3]
	to_f = q[4]
	hp = q[5]
	quiet_t = 0.0
	foe = G.net.act(q[6])
	alert = 8.0 if to_f & 256 else 0.0
	sus = 1.2 if foe == G.player and foe else 0.0
	rig.aim = q[7]
	if gone != (to_f & 64 != 0):
		gone = not gone
		visible = not gone
		collision_layer = 0 if gone else 2
	if to_f & 128:
		fx["frozen"] = {"t": 1.0, "v": 0.0, "tick": 1.0, "from": null}
	else:
		fx.erase("frozen")
	if (boss != "" or has_meta("champ")) and alert > 0 and global_position.distance_to(G.player.global_position) < 60:
		G.ui.boss = self
func event(k: String, a: Array) -> void:
	match k:
		"begin":
			pend = a[0]
			busy = a[2]
			foe = G.net.act(a[3])
			if a[1] != "":
				rig.play(a[1], a[2])
			var k2: String = pend.k
			match k2:
				"slam":
					Fx.ring(global_position - global_basis.z * reach() * 0.7, Color(1, 0.35, 0.15), 3.2 + rad, 3.4 + rad, pend.t)
				"nova", "quake":
					var r := 8.0 + rad if k2 == "nova" else 12.0 + rad
					Fx.ring(global_position, _elc(pend.el) if k2 == "nova" else Color(1, 0.35, 0.15), r, r, pend.t)
				"charge":
					Fx.ring(global_position, Color(1, 0.3, 0.1), 2, rad * 2, 0.9)
				"bow":
					rig.draw = 1.0
				"heavy":
					glow_t = 0.35
					glow_c = Color(1, 0.3, 0.2, 0.5)
				"melee", "leap":
					G.sfx("swing", mid(), -4 if tall < 3 else 2)
		"pl":
			rig.play(a[0], a[1])
			pend = {}
		"ph":
			phase = a[0]
			if d.has("say"):
				speak(d.say[phase])
			rig.play("roar", 1.6)
			G.sfx(d.snd, mid(), 6, 0.8)
			G.player.shake(0.6)
			Fx.ring(global_position, Color(1, 0.6, 0.3), 1, 14, 0.8)
			pend = {}
		"air":
			rig.play("breath", 1.3)
			G.sfx("roar", mid(), -3)
			var t := G.net.act(a[0])
			var c := _elc(d.get("el", "fire"))
			for i in 4:
				await get_tree().create_timer(0.23).timeout
				if dead or not is_instance_valid(t):
					return
				var h := global_position + Vector3(0, tall * 0.8, 0) - global_basis.z * rad * 2
				Magic.shoot(self, h, (t.mid() - h).normalized() * 30, {"d": 0.0, "el": d.get("el", "fire"), "c": c, "r": 3.5, "sz": 0.5})
		"dead":
			if not dead:
				credit = a
				hp = 0
				die(G.player if G.net.id in a else null)
func _puppet(dt: float) -> void:
	quiet_t += dt
	if quiet_t > 30.0:  # whoever ran it is no longer telling us about it
		remove()
		return
	if gone:
		return
	if global_position.distance_to(to) > 9:
		global_position = to
	else:
		global_position = global_position.lerp(to, 1.0 - exp(-dt * 11))
	velocity = Vector3(-sin(to_y), 0, -cos(to_y)) * to_s
	rotation.y = lerp_angle(rotation.y, to_y, 1.0 - exp(-dt * 11))
	rig.speed = to_s
	rig.combat = to_f & 1 != 0
	rig.block = to_f & 2 != 0
	rig.sit = to_f & 4 != 0
	rig.talk = to_f & 8 != 0
	rig.work = to_f & 16 != 0
	rig.fly = to_f & 32 != 0
	busy = maxf(0, busy - dt)
	stag = maxf(0, stag - dt)
	glow_t -= dt
	if not pend.is_empty():
		_pending(dt)
	if npc.get("role", "") == "guard" and G.s.bounty > 0 and G.game.arrest_cd <= 0 and not G.ui.open_win and global_position.distance_to(G.player.global_position) < 3.2:
		G.game.arrest(self)
	tint()
	rig.tick(dt)
