extends Node
# Films the trailer, picture by picture:  FILM=<scene> godot --path game --fixed-fps 60 -- --qa=film.  STEP=30 keeps only every 30th picture, to look at.
var q: Node  # the test driver, for its helpers
var dir := ""
var n := 0
var f0 := 0
var step := 1
var secs := 0.0
func run(t: Node) -> void:
	q = t
	q.add_child(self)
	var s := OS.get_environment("FILM")
	step = maxi(1, int(OS.get_environment("STEP")))
	dir = ProjectSettings.globalize_path("res://") + "../shots/film/" + s + "/"
	DirAccess.make_dir_recursive_absolute(dir)
	for f in DirAccess.get_files_at(dir): DirAccess.remove_absolute(dir + f)
	DisplayServer.window_set_size(Vector2i(1920, 1080))
	seed(7)
	G.rng.seed = 7
	await hero()
	await call("s_" + s)
	print("INFO film ", s, " ", n, " pictures")
func hero() -> void:
	await G.game.new_game({"name": "Ash", "race": "Human", "bg": "Soldier"})
	G.ui.close()
	G.s.lv = 30
	G.s.cape = false
	G.s.wear = {"cape": Color(0.75, 0.07, 0.05)}
	G.s.look.style = 3
	G.game.give(Items.weapon("sword", "Steel"))
	G.game.equip(G.s.inv[-1])
	for sl: String in ["chest", "hands", "legs", "feet", "shield"]:
		G.game.give(Items.armor(sl, "Steel"))
		G.game.equip(G.s.inv[-1])
	G.player.recalc()
	G.player.hp = G.player.mhp
	G.player.rebuild()
	G.game.god = true
	G.cfg.numbers = false
	G.cfg.shake = 0.4
	G.s.time = 10.0
	wea = "clear"
	hide_ui()
var wea := "clear"
func hide_ui() -> void:
	G.world.weather = wea
	G.ui.hud.visible = false
	G.ui.visible = false
func roll(t: float, cb: Callable) -> void:  # film t seconds; cb(seconds, 0..1) moves the camera
	var N := int(round(t * 60))
	G.snd.heard = []
	var a := Engine.get_process_frames()
	for i in N:
		await get_tree().process_frame
		cb.call(i / 60.0, float(i) / N)
		hide_ui()
		await RenderingServer.frame_post_draw
		if i % step == 0: get_viewport().get_texture().get_image().save_jpg(dir + "%05d.jpg" % n, 0.93)
		n += 1
	var f := FileAccess.open(dir + "sound.txt", FileAccess.READ_WRITE if FileAccess.file_exists(dir + "sound.txt") else FileAccess.WRITE)
	f.seek_end()
	var c: Vector3 = G.game.menu_cam.global_position if G.game.menu_cam.current else G.player.cam.global_position
	for h: Array in G.snd.heard:
		var g := db_to_linear(h[2])
		if h[1] != Vector3.INF: g *= clampf(9.0 / maxf((h[1] as Vector3).distance_to(c), 1.0), 0, 1.3)
		if g > 0.03: f.store_line("%s\t%.3f\t%.3f\t%.3f" % [h[0], secs + (h[4] - a) / 60.0, g, h[3]])
	secs += t
	G.snd.heard = null
func _process(_dt: float) -> void:
	if G.world == null: return
	G.world.weather = wea
	if wea in ["clear", "ash", "fog"]: G.world.wet = 0.0
func hill(c: Vector3, r: float) -> Vector3:  # a dry spot above the place, with nothing in the way
	var best := c + Vector3(0, 0, r + 150)
	var top := -1e9
	for i in 64:
		for k in 6:
			var a := i * TAU / 64
			var p := gy(c + Vector3(cos(a), 0, sin(a)) * (r + 90 + k * 35))
			if G.world.water_y(p) > p.y - 1.5: continue
			var up := p.y - c.y
			if up < 3 or up > 70: continue
			var bad := 0.0
			for j in range(1, 20):
				var m := (p + Vector3(0, 2.5, 0)).lerp(c + Vector3(0, 14, 0), j / 20.0)
				bad = maxf(bad, G.world.height(m.x, m.z) - m.y)
			var steep := absf(G.world.height(p.x + 4, p.z) - G.world.height(p.x - 4, p.z)) + absf(G.world.height(p.x, p.z + 4) - G.world.height(p.x, p.z - 4))
			var sc := minf(up, 34) - bad * 6 - steep * 3 - k
			if sc > top:
				top = sc
				best = p
	return best
func eye(p: Vector3, l: Vector3, fov := 55.0) -> void:
	q.cam_at(p, l)
	G.game.menu_cam.fov = fov
func gy(p: Vector3, up := 0.0) -> Vector3: return Vector3(p.x, G.world.height(p.x, p.z) + up, p.z)
func clear() -> void:
	for a in G.actors.duplicate():
		if a is Mob: a.remove()
func put(id: String, at: Vector3, lv := 20, facing := Vector3.INF) -> Mob:
	var m := Mob.make(id, lv, gy(at, 0.1), {})
	G.game.add_child(m)
	if facing != Vector3.INF: m.rotation.y = atan2(m.global_position.x - facing.x, m.global_position.z - facing.z)
	return m
func look_to(p: Vector3) -> void:
	var v := p - G.player.global_position
	G.player.yaw = atan2(-v.x, -v.z)
	G.player.rotation.y = G.player.yaw
func strike() -> void:
	Input.action_press("attack")
	get_tree().create_timer(0.08).timeout.connect(func() -> void: Input.action_release("attack"))
func land(p: Dictionary) -> void:
	await q.go(p.pos + Vector3(20, 0, 20))
	wea = "clear"
	await q.wait(1.5)
# ---- the quiet part ----
func s_dawn() -> void:  # 8 s: mist and mountains, then the hero comes over the hill and sees the city
	var c: Dictionary = Quests.city(3)
	G.s.time = 7.4
	var a := hill(c.pos, c.rad)
	await q.go(a)
	clear()
	wea = "clear"
	await q.wait(2)
	var d := (c.pos - G.player.global_position) as Vector3
	d.y = 0
	d = d.normalized()
	var s := d.cross(Vector3.UP)
	G.player.global_position = gy(G.player.global_position - d * 7, 0.3)
	look_to(c.pos)
	Input.action_press("fwd")
	await q.wait(0.3)
	var o: Vector3 = G.player.global_position
	await roll(8.0, func(t: float, u: float) -> void:
		look_to(c.pos)
		var p := G.player.global_position
		if t > 4.2: Input.action_release("fwd")
		var e := p - d * lerpf(5.5, 3.6, smoothstep(0, 1, u)) + s * lerpf(-2.6, 1.3, smoothstep(0, 1, u))
		eye(gy(e, lerpf(0.9, 7.0, smoothstep(0.35, 1, u))), p + d * 30 + Vector3(0, lerpf(6, -1.5, smoothstep(0, 1, u)), 0), lerpf(50, 58, u)))
func s_river() -> void:  # 3.2 s along the water
	G.s.time = 9.0
	var r: Array = G.world.data.rivers[83]
	var i := mini(60, r.size() / 4 - 10)
	var p := Vector3(r[i * 4], r[i * 4 + 1], r[i * 4 + 2])
	var b := i + 6
	var d := Vector3(r[b * 4] - p.x, 0, r[b * 4 + 2] - p.z).normalized()
	await q.go(p + Vector3(-d.z, 0, d.x) * 30)
	clear()
	await q.wait(2)
	await roll(3.2, func(_t: float, u: float) -> void:
		var e := p + d * lerpf(26, 18, u)
		e.y = maxf(G.world.height(e.x, e.z), p.y) + 1.7
		eye(e, p + Vector3(0, 1.0, 0), 60))
func s_fire() -> void:  # 3.2 s: travellers by a fire at night
	var L: Array = G.world.places.filter(func(p: Dictionary) -> bool: return p.type == "rest" and p.sub == "camp" and p.region == 3)
	var p: Dictionary = L[int(OS.get_environment("PICK")) % L.size()]
	G.s.time = 20.4
	await land(p)
	var c := gy(p.pos, 0.9)
	await roll(3.2, func(_t: float, u: float) -> void:
		var a := lerpf(0.9, 1.35, u)
		var e := c + Vector3(cos(a), 0, sin(a)) * lerpf(4.7, 4.0, u)
		G.player.visible = false
		eye(gy(e, 1.5), c, 52))
func s_eye() -> void:  # 1.6 s: something opens its eyes in the dark
	await arena("varkhul")
	G.s.time = 20.8
	var m := put("dragon", G.player.global_position + Vector3(0, 0, -16), 20, G.player.global_position)
	q.pose(m)
	G.player.visible = false
	await q.wait(0.5)
	await roll(1.6, func(_t: float, u: float) -> void:
		m.rig.tick(1 / 60.0)
		var h := m.global_position + Vector3(0, m.tall * 0.8, 0) - m.global_basis.z * 4
		eye(h - m.global_basis.z * lerpf(5.2, 3.6, u) + m.global_basis.x * 1.8, h, 45))
func arena(b: String) -> void:
	var ar := Quests.arena(b)
	await q.go(ar.pos + Vector3(0, 0, 14), 0.0, 0.0)
	wea = "clear"
	await q.wait(1.0)
	clear()
	await q.wait(0.3)
# ---- the loud part ----
func boss(b: String, t: float, back: float, atk: Array, hr: float, at: float, side := 5.0, cam := 8.0) -> void:
	var ar := Quests.arena(b)
	await q.go(ar.pos + Vector3(0, 0, 14), 0.0, 0.0)
	wea = "clear"
	G.s.time = hr
	clear()
	await q.wait(0.6)
	var p := G.player
	var m := put("boss:" + b, p.global_position + Vector3(0, 0, -back), 20, p.global_position)
	m.hp = m.mhp
	await q.wait(1.0)
	m.global_position = gy(p.global_position + Vector3(0, 0, -back), 0.1)
	m.foe = p
	p.ready_t = 99
	var o := p.global_position
	var did := [false]
	m.busy = 0
	m.safe = 0
	await roll(t, func(s: float, u: float) -> void:
		p.ready_t = 99
		look_to(m.global_position)
		if s >= at and not did[0]:
			did[0] = true
			m.foe = p
			m._begin(atk, back)
		eye(gy(o + Vector3(lerpf(side, side * 0.55, u), 0, lerpf(cam, cam * 0.8, u)), 1.3), o + Vector3(0, m.tall * 0.42, -back * 0.6), 58))
func s_varkhul() -> void: await boss("varkhul", 3.2, 13, ["breath", 1.0, 3, "fire"], 16.8, 0.1, 3.6, 4.5)
func s_thromgar() -> void: await boss("thromgar", 3.2, 9, ["slam", 1.4, 5], 11.0, 0.5, 5.0, 7.0)
func s_webs() -> void: await boss("webs", 1.6, 9, ["leap", 1.0, 3], 17.5, 0.0, 3.0, 5.0)
func s_hollow() -> void: await boss("hollowking", 1.6, 6, ["melee", 1.0, 1.4], 17.6, 0.1, 2.4, 3.6)
func s_colossus() -> void: await boss("colossus", 3.2, 9, ["slam", 1.4, 5], 12.0, 0.4, -5.0, 7.0)
func s_nythrax() -> void: await boss("nythrax", 3.2, 15, ["breath", 1.0, 3, "fire"], 16.8, 0.1, -3.8, 5.0)
func s_city() -> void:  # 3.2 s down a busy street
	var p: Dictionary = Quests.city(3)
	var b := Burg.frame(p, G.world.height(p.pos.x, p.pos.z))
	await q.go(Burg.arrive(p))
	G.s.time = 11.0
	await q.wait(2.5)
	G.player.visible = false
	var h := Burg.half(p)
	await roll(3.2, func(_t: float, u: float) -> void:
		var e := b * Vector3(lerpf(-h * 0.18, h * 0.12, u), 0, h * 0.34)
		eye(gy(e, 2.1), b * Vector3(h * 0.02, 5.5, -h * 0.4), 62))
func s_ride() -> void:  # 3.2 s on horseback
	G.s.mounts = ["bay"]
	G.s.time = 16.6
	await q.go(q.find("town", 8).pos + Vector3(150, 0, 60), 0.4)
	clear()
	wea = "clear"
	G.player.ride()
	Input.action_press("fwd")
	Input.action_press("sprint")
	await q.wait(1.2)
	await roll(3.2, func(_t: float, u: float) -> void:
		G.player.yaw = 0.4
		var p := G.player.global_position
		var f := Vector3(-sin(0.4), 0, -cos(0.4))
		var s := f.cross(Vector3.UP)
		eye(gy(p + f * lerpf(7.0, 2.0, u) + s * 6.0, 1.2), p + Vector3(0, 1.7, 0) + f * 1.5, 60))
func s_orc() -> void:  # 3.2 s: a sword fight
	await q.go(q.find("town", 3).pos + Vector3(95, 0, 40))
	clear()
	G.s.time = 10.0
	var p := G.player
	await q.wait(0.5)
	var o := p.global_position
	var m := put("orc", o + Vector3(0, 0, -2.4), 8, o)
	var m2 := put("orc", o + Vector3(2.6, 0, -5), 8, o)
	m.hp = 60
	m.foe = p
	m2.foe = p
	p.ready_t = 99
	look_to(m.global_position)
	await q.wait(0.25)
	var hits := [0.0, 0.65, 1.3, 1.95, 2.5]
	await roll(3.2, func(t: float, u: float) -> void:
		var g: Mob = m if is_instance_valid(m) and not m.dead else m2
		if is_instance_valid(g): look_to(g.global_position)
		p.sp = 200
		if not hits.is_empty() and t >= hits[0]:
			hits.pop_front()
			strike()
		var a := lerpf(0.75, 1.5, u)
		eye(gy(p.global_position + Vector3(sin(a), 0, cos(a)) * 4.4, 1.3), p.global_position + Vector3(0, 1.15, -1.2), 55))
func s_magic() -> void:  # 3.2 s: fire, then lightning, at a pack
	await q.go(Quests.arena("thromgar").pos + Vector3(0, 0, 20))
	clear()
	G.s.time = 17.5
	var p := G.player
	var o := p.global_position
	var L: Array = []
	for i in 4: L.append(put("skeleton", o + Vector3(-2.4 + i * 1.6, 0, -5.6 - (i % 2) * 1.2), 14, o))
	for s: String in Magic.S: G.s.spells[s] = 1
	var A: Array = Magic.S.keys().filter(func(k: String) -> bool: return Magic.S[k].f == "ball")
	var B: Array = Magic.S.keys().filter(func(k: String) -> bool: return Magic.S[k].f in ["chain", "storm", "nova"])
	print("INFO balls ", A, " wide ", B)
	await q.wait(0.4)
	var did := [0]
	await roll(3.2, func(t: float, u: float) -> void:
		p.mp = 500
		look_to(o + Vector3(0, 0, -10))
		p.pitch = -0.03
		if did[0] == 0:
			did[0] = 1
			p.cast(A[0])
		elif did[0] == 1 and t > 1.5:
			did[0] = 2
			p.busy = 0
			p.cast("Chain Lightning")
		eye(gy(o + Vector3(lerpf(-2.8, 2.4, smoothstep(0, 1, u)), 0, 2.6), 1.5), o + Vector3(0, 1.2, -4.5), 58))
func wide(ty: String, rg: int, hr: float, w := "clear") -> void:
	var p: Dictionary = Quests.city(rg) if ty == "city" else q.find(ty, rg)
	var r: float = p.rad + 42
	await q.go(p.pos + Vector3(0.7, 0, 0.7) * r)
	G.s.time = hr
	wea = w
	G.world.weather = w
	await q.wait(2.5)
	G.player.visible = false
	var c: Vector3 = p.pos
	await roll(1.6, func(_t: float, u: float) -> void:
		var a := PI / 4 + lerpf(-0.05, 0.05, u)
		var e := c + Vector3(cos(a), 0, sin(a)) * r
		eye(gy(e, 4.0), Vector3(c.x, G.world.height(c.x, c.z) + 9, c.z), 58))
func s_snow() -> void: await glide(Quests.city(0), Vector3(-150, 52, 200), Vector3(-120, 46, 170), Vector3(0, 8, 0), 1.6, 10.0)
func s_marsh() -> void: await wide("town", 2, 7.0, "fog")
func s_gold() -> void: await glide(q.find("castle", 8), Vector3(-110, 26, 120), Vector3(-92, 23, 118), Vector3(0, 12, 0), 1.6, 17.0)
func s_ash() -> void: await glide(q.find("castle", 4), Vector3(120, 34, 110), Vector3(100, 30, 112), Vector3(0, 10, 0), 1.6, 13.0)
func s_elf() -> void: await glide(Quests.city(1), Vector3(140, 50, 170), Vector3(120, 44, 150), Vector3(0, 8, 0), 1.6, 9.0)
func s_crypt() -> void:  # 3.2 s: down in the dark
	await G.game.enter({"itype": "crypt", "key": "film", "name": "", "lv": 12, "out": G.player.global_position, "yaw": 0.0, "region": 3, "who": "undead"})
	await q.wait(1.2)
	var p := G.player
	p.third = true
	p.yaw = 0.0
	var d := -Basis(Vector3.UP, p.rotation.y).z
	var m := put_in("skeleton", p.global_position + d * 6)
	Input.action_press("fwd")
	Input.action_press("block")
	await roll(3.2, func(t: float, _u: float) -> void:
		if t > 0.7: Input.action_release("fwd")
		if t > 1.1:
			Input.action_release("block")
			p.sp = 200
			if int(t * 60) % 38 == 0: strike()
		if is_instance_valid(m) and not m.dead:
			m.foe = p
			look_to(m.global_position)
		p.cam.current = true)
func put_in(id: String, at: Vector3) -> Mob:
	var m := Mob.make(id, 8, at + Vector3(0, 0.2, 0), {})
	G.game.add_child(m)
	m.foe = G.player
	return m
func s_title() -> void:  # 6.4 s behind the name of the game: the hero before the burning sky
	G.s.time = 17.3
	var c: Dictionary = q.find("castle", 9)
	var a := hill(c.pos, c.rad)
	await q.go(a)
	clear()
	wea = "clear"
	await q.wait(2.5)
	look_to(c.pos)
	var d := (c.pos - G.player.global_position) as Vector3
	d.y = 0
	d = d.normalized()
	await roll(6.4, func(_t: float, u: float) -> void:
		var p := G.player.global_position
		eye(gy(p - d * lerpf(4.0, 9.0, u) + d.cross(Vector3.UP) * 1.2, 1.5), p + d * 20 + Vector3(0, 5.0, 0), 58))
func glide(p: Dictionary, from: Vector3, to: Vector3, at: Vector3, t: float, hr: float) -> void:  # only the camera flies, nobody is seen flying
	var c: Vector3 = p.pos
	await q.go(c + Vector3(20, 0, 20))
	G.s.time = hr
	wea = "clear"
	await q.wait(2.0)
	G.player.visible = false
	await roll(t, func(_t: float, u: float) -> void:
		eye(c + from.lerp(to, u), c + at, 60))
func s_over() -> void: await glide(Quests.city(3), Vector3(150, 62, 190), Vector3(90, 40, 120), Vector3(0, 6, 0), 3.2, 9.5)
func s_castle() -> void: await glide(q.find("castle", 0), Vector3(-130, 30, 120), Vector3(-90, 22, 125), Vector3(0, 14, 0), 1.6, 10.0)
