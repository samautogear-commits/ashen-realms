extends Node
# Test driver, only used with:  AshenRealms.exe -- --qa=<name>
var out := ""
var fails := 0
func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	out = ProjectSettings.globalize_path("res://") + "../shots/"
	DirAccess.make_dir_recursive_absolute(out)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)  # tests must not catch the keys of whoever sits at this computer
	Learn.skip = true
	var n: String = OS.get_cmdline_user_args()[0].get_slice("=", 1)
	await wait(1.0)
	await call("t_" + n)
	print("QA DONE ", n, " fails=", fails)
	get_tree().quit()
func wait(t: float) -> void: await get_tree().create_timer(t, true, false, true).timeout
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(out + n + ".jpg", 0.85)
	print("SHOT ", n, " fps=", Engine.get_frames_per_second())
func ok(c: bool, t: String) -> void:
	if not c: fails += 1
	print("PASS " if c else "FAIL ", t)
func start(race := "Human", bg := "Soldier", lv := 1) -> void:
	await G.game.new_game({"name": "Tester", "race": race, "bg": bg})
	G.ui.close()
	G.s.lv = lv
	G.player.recalc()
	G.player.hp = G.player.mhp
func go(p: Vector3, yaw := 0.0, pitch := -0.1) -> void:
	p.y = G.world.height(p.x, p.z) + 0.3
	G.player.global_position = p
	await G.world.settle(p)
	G.player.velocity = Vector3.ZERO
	G.player.yaw = yaw
	G.player.pitch = pitch
	await wait(1.2)
func find(type: String, reg := -1, sub := "") -> Dictionary:
	for p: Dictionary in G.world.places:
		if p.type == type and (reg < 0 or p.region == reg) and (sub == "" or p.sub == sub): return p
	return {}
func t_lock() -> void:  # kneel at a chest, pick the lock, open it; then talk and read a story
	await start("Human", "Soldier", 12)
	god_on()
	G.s.time = 11.0
	await go(find("town", 3).pos + Vector3(6, 0, 10))
	var at := G.player.global_position + Vector3(0, 0, -3)
	at.y = G.floor_y(at)
	var c := Chest.make(G.game, at, 0.0, "qa_chest", 8, true)
	await wait(0.3)
	await shot("lock_0")
	G.ui.lockpick(2, c.to_global(Vector3(0, 0.44, 0.335)), c.global_basis.z)
	await wait(1.2)
	await shot("lock_1")
	for i in 3:
		G.ui.lp.a = asin(G.ui.lp.at / 1.3)
		G.ui.lp.ang = G.ui.lp.at
		if i == 1: await shot("lock_2")
		G.ui._lock_hit()
		await wait(0.25)
	ok(G.ui.lp.is_empty() and not G.ui.open_win, "the lock gives way")
	var L := [Items.weapon("sword", "Steel", 2), Items.armor("head", "Steel"), Items.stack("hp1", 2), Items.stack("gold", 84)]
	G.ui.unchest(c, L)
	for i in 4:
		await wait(0.5)
		await shot("lock_open%d" % i)
	G.ui.loot("Chest", L, func() -> void: pass)
	await wait(0.8)
	await shot("lock_loot")
	G.ui.close()
	await wait(0.5)
	ok(not G.player.kneel, "up again")
	await shot("lock_after")
	G.ui.story_text("HARROW'S REST", ["You wake to heat on your face and the sound of wings going away.", "The inn is gone."])
	await wait(1.0)
	await shot("say_story")
	G.ui.close()
	for m in G.actors:
		if m is Mob and not m.npc.is_empty() and not m.dead:
			G.player.global_position = m.global_position + Vector3(1.6, 0.1, 0)
			G.ui.talk(m)
			break
	await wait(1.2)
	await shot("say_talk")
	G.ui.close()
	await wait(0.4)
	await shot("bars")
func t_ruin() -> void:  # the burnt village, and doors of every kind from the inside
	await start("Human", "Soldier", 12)
	god_on()
	G.ui.hud.visible = false
	G.s.time = 11.0
	var c := Quests.ruin().pos as Vector3
	await go(c + Vector3(0, 0, 6))
	await wait(1.0)
	var cam := Camera3D.new()
	G.game.add_child(cam)
	cam.fov = 60
	cam.current = true
	var gy := G.world.height(c.x, c.z)
	for i in 5:
		var a := i * TAU / 5 + 0.2
		var d := Vector3(cos(a), 0, sin(a))
		cam.global_position = Vector3(c.x, gy, c.z) + d * (9.0 if i < 4 else 48.0) + Vector3(0, 2.6 if i < 4 else 22.0, 0)
		cam.look_at(Vector3(c.x, gy + 1.8, c.z) + d * (26.0 if i < 4 else 0.0))
		await wait(0.35)
		await shot("ruin_%d" % i)
	G.player.cam.make_current()
	cam.queue_free()
	G.player.third = false
	var n := 0
	for t: String in ["home", "tavern", "hall", "crypt", "cave", "fort"]:
		await G.game.enter({"itype": t, "key": "qa_" + t, "name": t, "lv": 5, "region": 3, "out": c, "yaw": 0.0})
		await wait(0.5)
		G.player.yaw = PI + 0.0
		G.player.pitch = 0.0
		if G.inside:
			var bad := 0
			for q: Array in G.inside.chests: bad += 0 if G.inside.clear_(q[0], 0.5) else 1
			ok(bad == 0, t + ": no chest in a hallway")
		await wait(0.5)
		await shot("door_%d" % n)
		n += 1
func t_folk() -> void:  # people of every kind, from the front, the side and the back, standing and running  (env SET=name)
	await start("Human", "Soldier", 12)
	god_on()
	G.ui.hud.visible = false
	G.s.time = 11.0
	var pre := OS.get_environment("SET")
	await go(find("town", 3).pos + Vector3(6, 0, 10))
	var at := G.player.global_position + Vector3(0, 0, 14)
	var L: Array = []
	var W := [["Human", {"fem": true, "style": 5}, {"cape": Color(0.5, 0.1, 0.1)}], ["Saurian", {}, {"cape": Color(0.15, 0.25, 0.45), "chest": Items.armor("chest", "Cloth"), "legs": Items.armor("legs", "Cloth"), "feet": Items.armor("feet", "Leather")}], ["Furfolk", {}, {"chest": Items.armor("chest", "Leather"), "legs": Items.armor("legs", "Leather"), "feet": Items.armor("feet", "Leather"), "hands": Items.armor("hands", "Leather")}], ["Drakekin", {}, {"cape": Color(0.2, 0.2, 0.22), "chest": Items.armor("chest", "Steel"), "legs": Items.armor("legs", "Steel"), "feet": Items.armor("feet", "Steel")}], ["Human", {"robe": true}, {"chest": Items.armor("chest", "Cloth"), "feet": Items.armor("feet", "Cloth")}]]
	for i in W.size():
		var l: Dictionary = Player.RACES[W[i][0]][2].duplicate(true)
		l.merge(W[i][1], true)
		var r := Rig.new()
		G.game.add_child(r)
		r.fine = true
		r.build(l, W[i][2])
		r.global_position = at + Vector3((i - 2) * 1.15, 0, 0)
		r.global_position.y = G.floor_y(r.global_position)
		L.append(r)
	var cam := Camera3D.new()
	G.game.add_child(cam)
	cam.fov = 38
	cam.current = true
	for q: Array in [["front", 0.0, 0.0], ["back", PI, 0.0], ["side", PI * 0.5, 0.0], ["run", PI * 0.72, 5.5]]:
		for i in 110:
			for r: Rig in L:
				r.rotation.y = q[1]
				r.speed = q[2]
				r.tick(1.0 / 60)
			cam.global_position = at + Vector3(0, G.floor_y(at) - at.y + 1.15, -5.6)
			cam.look_at(cam.global_position + Vector3(0, -0.04, 1))
			await get_tree().process_frame
		await shot("folk%s_%s" % [pre, q[0]])
	for i in L.size():
		for r: Rig in L: r.rotation.y = 0.45
		var h: Vector3 = (L[i] as Rig).global_position + Vector3(0, 1.6 * (L[i] as Rig).S, 0)
		cam.fov = 24
		cam.global_position = h + Vector3(0, 0.02, -1.5)
		cam.look_at(h)
		await wait(0.3)
		await shot("folk%s_face%d" % [pre, i])
	for r: Rig in L: r.rotation.y = PI
	for i in 40:
		for r: Rig in L: r.tick(1.0 / 60)
		await get_tree().process_frame
	cam.fov = 40
	for i: int in [1, 3]:
		cam.global_position = L[i].global_position + Vector3(0.4, 1.3, -2.4)
		cam.look_at(L[i].global_position + Vector3(0, 0.95, 0))
		await wait(0.2)
		await shot("folk%s_cape%d" % [pre, i])
	for r: Rig in L: r.rotation.y = 0.45
	cam.fov = 24
	cam.global_position = L[1].global_position + Vector3(0.5, 0.45, -1.7)
	cam.look_at(L[1].global_position + Vector3(0, 0.25, 0))
	await wait(0.3)
	await shot("folk%s_feet" % pre)
func t_menu() -> void:
	await wait(2)
	await shot("menu")
	G.ui.create()
	await wait(0.8)
	await shot("create")
func t_begin() -> void:
	await start()
	await wait(2)
	await shot("begin1")
	G.player.yaw += PI
	await wait(1)
	await shot("begin2")
	G.player.third = false
	await wait(0.7)
	await shot("begin_fp")
func t_town() -> void:
	await start()
	G.s.time = 10.0
	var c := Quests.city(3)
	await go(c.pos + Vector3(8, 0, 14), 0.4)
	await wait(2)
	await shot("town1")
	await go(c.pos + Vector3(c.rad + 70, 0, 40), 1.2, 0.0)
	await shot("town2")
	G.s.time = 21.5
	await go(c.pos + Vector3(-12, 0, 20), -0.6)
	await shot("town_night")
func pose(m: Mob) -> void:
	m.set_physics_process(false)
	var r := m.rig
	for i in 60: r.tick(0.03)
func t_fight() -> void:
	await start("Human", "Soldier", 8)
	G.s.up_hp = 7
	G.game.give(Items.weapon("sword", "Steel"))
	G.game.equip(G.s.inv[-1])
	G.player.hp = G.player.mhp
	G.s.time = 11.0
	var p := G.player
	await go(find("town", 3).pos + Vector3(75, 0, 30), 0.0)
	p.ready_t = 99
	await wait(0.5)
	await shot("f_ready")
	var m := G.game._wild_put_("orc", p.global_position + Vector3(0.3, 0, -2.6)) as Mob
	m.foe = p
	await wait(0.3)
	Input.action_press("attack")
	await wait(0.1)
	Input.action_release("attack")
	await wait(0.22)
	await shot("f_slash")
	await wait(0.6)
	p.third = false
	await wait(0.4)
	Input.action_press("attack")
	await wait(0.1)
	Input.action_release("attack")
	await wait(0.16)
	await shot("f_fpslash")
	Input.action_press("block")
	await wait(0.5)
	await shot("f_block")
	Input.action_release("block")
	p.mp = 200
	G.s.spells["Blazing Orb"] = 1
	p.cast("Blazing Orb")
	await wait(0.45)
	await shot("f_cast")
	var h := m.hp
	print("INFO orc hp ", h, "/", m.mhp, " me ", p.hp)
	ok(m.hp < m.mhp, "melee and magic hurt the orc")
	p.third = true
	for i in 40:
		if not is_instance_valid(m) or m.dead: break
		var v := m.global_position - p.global_position
		p.yaw = atan2(-v.x, -v.z)
		Input.action_press("attack")
		await wait(0.06)
		Input.action_release("attack")
		await wait(0.5)
	ok(m.dead, "orc can be killed")
	ok(p.hp < p.mhp, "orc fights back")
	await wait(1.5)
	p.pitch = -0.4
	await wait(0.3)
	await shot("f_dead")
	G.game.echo()
	ok(G.s.echo == 1, "echo taken")
	G.game.use({"kind": "corpse", "mob": m, "label": ""})
	await wait(0.4)
	await shot("f_loot")
func t_zoo() -> void:
	await start("Human", "Soldier", 30)
	god_on()
	G.s.time = 12.0
	await go(Quests.arena("thromgar").pos + Vector3(0, 0, 14), 0.0, -0.05)
	G.ui.hud.visible = false
	var ids: Array = Mobs.M.keys()
	var i := 0
	var page := 0
	cam_at(G.player.global_position + Vector3(0, 2.0, -2.4), G.player.global_position + Vector3(0, 0.9, -8.5))
	while i < ids.size():
		var ms: Array = []
		var x := -7.0
		while i < ids.size() and x < 7.5:
			var d: Dictionary = Mobs.def(ids[i])
			var big: float = d.look.get("s", 1.0)
			if big > 2.5 or d.has("boss"):
				i += 1
				continue
			var m := Mob.make(ids[i], 5, G.player.global_position + Vector3(x, 0, -8.5), {})
			G.game.add_child(m)
			m.global_position.y = G.floor_y(m.global_position)
			m.rotation.y = PI + 0.35
			pose(m)
			ms.append(m)
			m.rig.combat = true
			x += 1.9 + big * 0.3
			i += 1
		G.player.visible = false
		await wait(0.7)
		await shot("zoo%d" % page)
		page += 1
		for m: Mob in ms: m.remove()
		await wait(0.1)
func god_on() -> void: G.game.god = true
func t_inside() -> void:
	await start("Human", "Soldier", 10)
	god_on()
	G.s.time = 12.0
	var c := Quests.city(3)
	await go(c.pos + Vector3(4, 0, 9))
	var seen := {}
	for sp: Dictionary in G.world.sites[c.id].spots:
		if sp.kind != "door" or seen.has(sp.itype): continue
		seen[sp.itype] = 1
		await G.game.enter(sp)
		await wait(0.7)
		await shot("in_" + sp.itype)
		G.game.leave()
		await wait(0.1)
		while G.game.loading: await wait(0.1)
	ok(G.inside == null, "left every building")
	print("INFO kinds ", seen.keys())
func t_dungeon() -> void:
	await start("Human", "Soldier", 12)
	god_on()
	var seen := {}
	for p: Dictionary in G.world.places:
		if p.type != "dungeon" or seen.has(p.sub) or seen.size() > 7: continue
		seen[p.sub] = 1
		var sp := {"itype": p.sub, "key": "p%d_d" % p.id, "name": p.name, "lv": p.lv, "out": p.pos, "yaw": 0.0, "region": p.region, "place": p.id}
		await G.game.enter(sp)
		await wait(0.5)
		print("INFO ", p.sub, " rooms ", G.inside.rooms.size(), " mobs ", G.inside.actors.size(), " chests ", G.inside.chests.size())
		await shot("dg_%s_a" % p.sub)
		var r: Vector3 = G.inside.rc(G.inside.rooms[2])
		G.player.global_position = r + Vector3(0, 0.2, 0)
		await wait(0.6)
		await shot("dg_%s_b" % p.sub)
		G.game.leave()
		await wait(0.1)
		while G.game.loading: await wait(0.1)
func cam_at(p: Vector3, look: Vector3) -> void:
	var c := G.game.menu_cam as Camera3D
	c.global_position = p
	c.look_at(look)
	c.current = true
func t_magic() -> void:
	await start("Silver Elf", "Apprentice", 30)
	god_on()
	await go(Quests.arena("thromgar").pos + Vector3(0, 0, 20), 0.0, -0.05)
	for a in G.actors.duplicate():
		if a is Mob: a.remove()
	var bad := []
	var i := 0
	for n: String in Magic.S:
		G.s.spells[n] = 1
		var tg := Mob.make("bandit", 60, G.player.global_position + Vector3(0, 0.2, -7), {})
		G.game.add_child(tg)
		tg.mhp = 9999
		tg.hp = 9999
		pose(tg)
		G.player.mp = 500
		G.player.busy = 0
		G.player.hp = G.player.mhp * 0.5
		G.player.cast(n)
		await wait(0.62)
		if G.player.mp >= 499 and Magic.S[n].c > 0: bad.append(n)
		if i in [0, 2, 4, 9, 14, 20, 28, 40]: await shot("m%d" % [0, 2, 4, 9, 14, 20, 28, 40].find(i))
		tg.remove()
		i += 1
		for a in G.actors.duplicate():
			if a is Mob and a.has_meta("summon"): a.remove()
	G.player.beast = 0.01
	print("INFO spells ", Magic.S.size(), " did nothing: ", bad)
	ok(bad.size() < 6, "spells cast")
func t_bossa() -> void: await bosses(["thromgar", "varkhul"])
func t_bossb() -> void: await bosses(["colossus", "hollowking"])
func t_bossc() -> void: await bosses(["webs", "drowned"])
func t_bossd() -> void: await bosses(["azareth", "nythrax"])
func bosses(l: Array) -> void:
	await start("Human", "Soldier", 25)
	god_on()
	for b: String in l:
		if b == "nythrax": Quests.start(Quests.main(12))
		var ar := Quests.arena(b)
		G.s.time = 12.0
		await go(ar.pos + Vector3(0, 0, 16), 0.0, 0.15)
		await wait(6.0)
		await shot("boss_%s1" % b)
		ok(G.ui.boss != null, b + " noticed the player")
		await wait(4.0)
		await shot("boss_%s2" % b)
		if G.ui.boss:
			var m := G.ui.boss
			m.hp = m.mhp * 0.3
			await wait(2.0)
			if m.safe > 0: print("INFO ", b, " cannot be hurt for ", m.safe)
			for i in 40:  # nobody can be struck while they roar
				if m.safe <= 0: break
				await wait(0.1)
			m.take(999999, "phys", G.player, {"nob": true})
			await wait(0.4)
			ok(m.dead and G.s.bosses.has(b), b + " dies and is recorded")
			ok(not m.loot.is_empty(), b + " has loot")
var way := 0  # which answers are given: 0 always the first, 1 the second, 2 the last, 3 any
func t_quest1() -> void:
	way = 1
	await t_quest()
func t_quest2() -> void:
	way = 2
	await t_quest()
func t_quest3() -> void:
	way = 3
	await t_quest()
func answer() -> void:
	var bs := G.ui.win.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text.substr(0, 1).is_valid_int() and not b.disabled)
	if bs.is_empty():
		ok(false, "there is an answer to give")
		return
	if bs.size() > 1: print("SAID ", bs[[0, mini(1, bs.size() - 1), bs.size() - 1, G.rng.randi() % bs.size()][way]].text)
	bs[[0, mini(1, bs.size() - 1), bs.size() - 1, G.rng.randi() % bs.size()][way]].pressed.emit()
func t_quest() -> void: # walks the whole campaign with instant travel and kills
	await start("Human", "Soldier", 25)
	god_on()
	var g := G.game
	var guard := 0
	while guard < 190:
		guard += 1
		var q := {}
		for x: Dictionary in G.s.q.values():
			if x.main and q.is_empty(): q = x
			if x.has("parent"): q = x
		if q.is_empty(): break
		var s := Quests.cur(q)
		var before := "%s_%d" % [q.id, q.st]
		match s.t:
			"kill":
				for i in s.n:
					var m := Mob.make(s.team, 1, Quests.at(s), {})
					g.add_child(m)
					m.take(9999, "phys", G.player, {"nob": true})
			"talk":
				for k: String in s.get("take", {}): ok(g.count(k) >= s.take[k], before + " has " + k)
				var who := s.who as String
				var p: Dictionary = G.world.places[int(s.place)]
				G.player.global_position = p.pos
				var n: Mob = g.person(who, 5, p, p.pos)
				g.add_child(n)
				ok(not Quests.talk_stage(n.npc).is_empty(), before + " can be spoken")
				G.ui.talk(n)
				for i in 40:
					if not G.ui.open_win: break
					answer()
					await wait(0.03)
				n.remove()
			"goto":
				G.player.global_position = Quests.at(s)
				Quests.on("reach", null)
			"fetch":
				for i in s.n:
					var m := Mob.make(s.mobs[0], 1, G.player.global_position + Vector3(0, 0, -4), {})
					g.add_child(m)
					m.take(99999, "phys", G.player, {"nob": true})
			"clear":
				G.player.global_position = Quests.at(s)
				var m := Mob.make("banchief", 1, Quests.at(s), {})
				g.add_child(m)
				m.take(99999, "phys", G.player, {"nob": true})
			"place":
				G.player.global_position = g.altar_pos(s)
				if s.has("take"):
					for k: String in s.take: ok(g.count(k) >= s.take[k], before + " has " + k)
				g.use({"kind": "qplace", "q": q.id})
			"guard":
				G.player.global_position = g.altar_pos(s)
				g.guards(q, s)
				for a in G.actors.duplicate():
					if a is Mob and a.get_meta("quest", "") == q.id: a.take(99999, "phys", G.player, {"nob": true})
			"boss":
				var m := Mob.make("boss:" + s.b, 20, Quests.at(s), {})
				g.add_child(m)
				m.take(9999999, "phys", G.player, {"nob": true})
			"keep":
				var p: Dictionary = G.world.places[int(s.place)]
				await g.enter({"itype": "fort", "key": "p%d_k" % p.id, "name": p.name, "lv": p.lv, "out": p.pos, "yaw": 0.0, "region": p.region, "place": p.id, "who": p.sub})
				await wait(0.3)
				for a: Variant in G.inside.actors.duplicate():
					if a.nm == s.who: a.take(9999999, "phys", G.player, {"nob": true})
				await wait(0.1)
				g.leave()
				await wait(0.2)
				while g.loading: await wait(0.1)
			"choice":
				G.ui.story(q)
				for i in 40:
					if not G.ui.open_win: break
					answer()
					await wait(0.03)
		await wait(0.1)
		var after := before
		if not G.s.q.has(q.id): after = "finished"
		else: after = "%s_%d" % [q.id, q.st]
		ok(after != before, "%s (%s) done" % [before, s.t])
		if after == before: break
	print("INFO flags ", G.s.flags.keys(), " done ", G.s.done.size())
	ok(G.s.done.has("main23"), "campaign can be finished")
	ok(Camp.ending() != "", "ending " + Camp.ending())
	ok(G.s.done.size() >= 19, "%d quests done, %d friends" % [G.s.done.size(), Camp.unity()])
	ok("elk" in G.s.mounts, "great elk earned")
	if G.ui.open_win: await shot("ending")
func press(i: int) -> void:
	var bs := G.ui.win.find_children("*", "Button", true, false)
	if bs.size() > i: bs[i].pressed.emit()
func t_save() -> void:
	await start("Tuskfolk", "Hunter", 5)
	var p := G.player
	G.s.gold = 777
	G.game.give(Items.gear(9, G.rng, 1.0))
	var n: int = G.s.inv.size()
	await go(find("town", 8).pos + Vector3(9, 0, 9))
	var pos := p.global_position
	ok(G.game.save("qatest"), "save written")
	G.s.gold = 1
	await G.game.load_game("qatest")
	await wait(0.5)
	ok(G.s.gold == 777 and G.s.inv.size() == n and G.s.race == "Tuskfolk", "save restored")
	ok(G.player.global_position.distance_to(pos) < 3, "position restored %s" % G.player.global_position.distance_to(pos))
	ok(not G.player.eq("weapon").is_empty(), "equipment restored")
	G.s.allies.append(G.game._advent(5, G.rng))
	G.game.spawn_ally(G.s.allies[0])
	await wait(1.0)
	await shot("ally")
	G.ui.sleep()
	press(2)
	await wait(1.2)
	ok(G.player != null and not G.ui.open_win, "sleep works")
	G.s.mounts = ["bay", "wing"]
	G.s.mount = "bay"
	p = G.player
	await go(find("town", 8).pos + Vector3(95, 0, 40))
	p.ride()
	Input.action_press("fwd")
	var a := p.global_position
	await wait(2.0)
	print("INFO horse speed ", a.distance_to(p.global_position) / 2.0)
	await shot("horse")
	Input.action_release("fwd")
	p.dismount()
	G.s.mount = "wing"
	p.ride()
	await wait(0.3)
	Input.action_press("jump")
	await wait(3.0)
	Input.action_release("jump")
	Input.action_press("fwd")
	Input.action_press("sprint")
	await wait(3.0)
	await shot("flight")
	ok(p.fly and p.global_position.y > G.floor_y(p.global_position) + 10, "dragon flight")
	Input.action_release("fwd")
	Input.action_release("sprint")
	for e in [".sav", ".bak"]: DirAccess.remove_absolute(ProjectSettings.globalize_path("user://qatest" + e))
func t_ui() -> void:
	await start("Human", "Apprentice", 12)
	G.s.perk = 4
	G.s.stat = 3
	G.s.gold = 5000
	for i in 14: G.game.give(Items.gear(14, G.rng, 0.4), true)
	for k in ["ore", "wood", "ingot", "steel", "leather", "crystal", "ruby", "petal", "glowcap", "meat", "salt"]: G.game.give(Items.stack(k, 6), true)
	for i in 8: G.game.learn(Magic.random_spell(20, G.rng), true)
	Quests.start(Quests.side(G.player.global_position, G.rng))
	for t in ["inv", "magic", "skills", "map", "journal", "char"]:
		if t == "inv": G.ui.sel = G.s.inv[6]
		G.ui.open_tab(t)
		await wait(2.2 if t == "inv" else 1.1)
		await shot("ui_" + t)
	G.ui.close()
	var p := Quests.city(3)
	var m: Mob = G.game.person("merchant", 9, p, G.player.global_position)
	G.game.add_child(m)
	G.ui.talk(m)
	await wait(1.1)
	await shot("ui_talk")
	G.ui.close()
	G.ui.pause_menu()
	for i in 8:
		await wait(0.04)
		await shot("ui_pull%d" % i)
	await wait(1.0)
	G.ui.settings(G.ui.pause_menu)
	await wait(1.0)
	await shot("ui_set")
	G.ui.graphics(G.ui.pause_menu)
	await wait(1.0)
	await shot("ui_gfx")
	G.ui.audio(G.ui.pause_menu)
	await wait(1.0)
	await shot("ui_audio")
	G.ui.help(G.ui.pause_menu)
	await wait(1.0)
	await shot("ui_help")
	G.ui.slots(true, G.ui.pause_menu)
	for q: float in [0.02, 0.2, 0.42, 0.62, 0.95]:
		await wait(0.1)
		G.ui.turn_tw.pause()
		G.ui.turn_to(q)
		await wait(0.05)
		await shot("ui_flip%d" % (q * 10))
	G.ui.turn_tw.play()
	await wait(1.0)
	await shot("ui_slots")
	G.ui.pause_menu()
	await wait(0.1)
	G.ui.turn_tw.pause()
	G.ui.turn_to(0.35)
	await wait(0.05)
	await shot("ui_flipback")
	G.ui.turn_tw.play()
	G.ui.book_size(-2)
	await wait(0.8)
	await shot("ui_small")
	G.ui.book_size(2)
	await wait(0.6)
	await shot("ui_pause")
	G.ui.talk(m)
	G.ui.shop(m, "merchant")
	await wait(1.1)
	await shot("ui_shop")
	G.ui.close()
	for st in ["forge", "alchemy", "cook", "enchant"]:
		G.ui.craft(st)
		await wait(0.2)
	G.ui.craft("forge", "weapon")
	await wait(1.1)
	await shot("ui_forge")
	G.ui.close()
	G.ui.board(p.id)
	await wait(1.1)
	await shot("ui_board")
	G.ui.close()
	G.ui.carriage()
	await wait(0.2)
	G.ui.horses()
	await wait(0.2)
	G.ui.settings(G.ui.pause_menu)
	await wait(0.2)
	G.ui.help(G.ui.pause_menu)
	await wait(0.2)
	G.ui.close()
	var had: int = G.game.count("pick")
	G.game.give(Items.stack("pick", 5))
	ok(G.game.count("pick") == had + 5, "stackable pickups are kept")
	G.ui.lockpick(2)
	await wait(1.6)
	ok(G.player.kneel, "you kneel at a lock")
	await shot("ui_lock")
	G.ui.close()
	ok(not G.ui.open_win, "menus close")
func t_regions() -> void:
	await start("Human", "Soldier", 20)
	god_on()
	G.ui.hud.visible = false
	for r in 10:
		G.s.time = [11.0, 9.0, 17.6, 15.0, 20.5, 10.0, 12.0, 18.0, 16.0, 13.0][r]
		var c := find("castle" if r % 2 else "town", r)
		if c.is_empty(): c = find("city", r)
		if c.is_empty(): continue
		await go(c.pos + Vector3(c.rad + 22, 0, 26), 0.95, 0.02)
		await shot("reg%d" % r)
func t_faces() -> void: # portraits, very near
	await start("Human", "Soldier", 10)
	god_on()
	G.s.time = 11.0
	await go(Quests.arena("thromgar").pos + Vector3(0, 0, 40), 0.0, 0.0)
	G.player.visible = false
	G.ui.hud.visible = false
	var o := G.player.global_position + Vector3(0, 0, -6)
	o.y = G.floor_y(o)
	var ls := [{"fine": 1}, {"fem": true, "style": 9, "hair": Color(0.5, 0.2, 0.08), "eyes": Color(0.3, 0.5, 0.3)}, {"beard": 2, "skin": Color(0.62, 0.44, 0.32), "eyes": Color(0.35, 0.25, 0.15)}, {"fem": true, "style": 17, "skin": Color(0.42, 0.29, 0.21), "hair": Color(0.12, 0.09, 0.07), "eyes": Color(0.35, 0.25, 0.15)}]
	for sh: Array in [["fc0", 0.0, 0.0, true], ["fc1", 0.7, 0.0, true], ["fc2", 0.25, 1.0, true], ["fc3", 0.25, 0.0, false]]:
		var rs := []
		for i in 4:
			var r := Rig.new()
			r.fine = sh[3]
			G.game.add_child(r)
			r.build(ls[i], {"chest": {"m": "Cloth", "tint": [Color(0.3, 0.35, 0.45), Color(0.35, 0.42, 0.3), Color(0.5, 0.3, 0.2), Color(0.5, 0.42, 0.25)][i]}})
			r.global_position = o + Vector3((i - 1.5) * 0.27, 0, 0)
			r.rotation.y = PI + sh[1]
			r.blink_t = 9
			for k in 6:
				r.mouth = sh[2]
				r.tick(0.035)
			r.blink_t = 9
			r.set_process(false)
			rs.append(r)
		cam_at(o + Vector3(0, 1.66, 1.15), o + Vector3(0, 1.645, 0))
		get_viewport().get_camera_3d().fov = 31
		await wait(0.2)
		await shot(sh[0])
		for r: Rig in rs: r.queue_free()
func t_people() -> void: # every hair, beard, paint, scar, jewel and outfit, close up
	await start("Human", "Soldier", 10)
	god_on()
	G.s.time = 11.0
	await go(Quests.arena("thromgar").pos + Vector3(0, 0, 40), 0.0, 0.0)
	G.player.visible = false
	G.ui.hud.visible = false
	var o := G.player.global_position + Vector3(0, 0, -6)
	o.y = G.floor_y(o)
	var row := func(nm: String, ls: Array, eqs: Array, gap: float, a: Vector3, b: Vector3, turn: float, fine: bool) -> void:
		var rs := []
		for i in ls.size():
			var r := Rig.new()
			r.fine = fine
			G.game.add_child(r)
			r.build(ls[i], eqs[i % eqs.size()])
			r.global_position = o + Vector3((i - (ls.size() - 1) * 0.5) * gap, 0, 0)
			r.rotation.y = PI + turn
			r.blink_t = 9
			for k in 6: r.tick(0.035)
			r.blink_t = 9
			rs.append(r)
		cam_at(o + a, o + b)
		await wait(0.15)
		await shot(nm)
		for r: Rig in rs: r.queue_free()
	var sk := [Color(0.9, 0.72, 0.6), Color(0.82, 0.62, 0.48), Color(0.62, 0.44, 0.32), Color(0.42, 0.29, 0.21)]
	var hc := [Color(0.12, 0.09, 0.07), Color(0.32, 0.2, 0.11), Color(0.6, 0.42, 0.2), Color(0.5, 0.2, 0.08), Color(0.55, 0.53, 0.5)]
	var r0 := Rig.new()
	G.game.add_child(r0)
	r0.build({"beard": 2}, {"chest": {"m": "Leather"}, "legs": {"m": "Leather"}, "feet": {"m": "Leather"}})
	var t0 := Time.get_ticks_usec()
	for i in 10: r0._geo()
	print("INFO one person takes %.1f ms" % ((Time.get_ticks_usec() - t0) / 10000.0))
	await row.call("ppl0", [{}, {"fem": true, "style": 2}, {"bulk": 1.2, "beard": 3, "style": 4}, {"fem": true, "style": 14, "skin": sk[3]}, {"belly": 0.8, "bulk": 1.1, "beard": 5, "style": 30}], [{"chest": {"m": "Cloth"}, "legs": {"m": "Cloth"}, "feet": {"m": "Cloth"}}, {"chest": {"m": "Leather"}, "legs": {"m": "Leather"}, "feet": {"m": "Leather"}, "hands": {"m": "Leather"}}, {"chest": {"m": "Steel"}, "legs": {"m": "Steel"}, "hands": {"m": "Steel"}, "feet": {"m": "Steel"}, "cape": Color(0.5, 0.1, 0.1)}, {}, {"chest": {"m": "Cloth", "tint": Color(0.3, 0.4, 0.55)}, "legs": {"m": "Cloth"}, "feet": {"m": "Leather"}}], 0.95, Vector3(0, 1.2, 4.0), Vector3(0, 0.95, 0), 0.0, true)
	await row.call("ppl1", [{}, {"fem": true, "style": 2}, {"bulk": 1.2, "beard": 3, "style": 4}, {"fem": true, "style": 14, "skin": sk[3], "robe": true}, {"skin": Color(0.4, 0.5, 0.33), "bulk": 1.3, "tusks": 0.045, "jaw": 1.25, "style": 3, "ears": 0.03}], [{"chest": {"m": "Cloth"}, "legs": {"m": "Cloth"}, "feet": {"m": "Cloth"}, "head": {"m": "Cloth"}}, {"chest": {"m": "Leather"}, "legs": {"m": "Leather"}, "feet": {"m": "Leather"}, "hands": {"m": "Leather"}}, {"chest": {"m": "Steel"}, "legs": {"m": "Steel"}, "hands": {"m": "Steel"}, "feet": {"m": "Steel"}, "head": {"m": "Steel"}, "cape": Color(0.5, 0.1, 0.1)}, {"chest": {"m": "Cloth"}, "feet": {"m": "Cloth"}}, {"chest": {"m": "Iron"}, "legs": {"m": "Iron"}, "feet": {"m": "Iron"}}], 0.95, Vector3(0, 1.2, 4.0), Vector3(0, 0.95, 0), 2.4, true)
	await row.call("face0", [{}, {"fem": true, "style": 2, "lipc": Color(0.6, 0.15, 0.15)}, {"beard": 2, "skin": sk[2], "eyes": Color(0.35, 0.25, 0.15)}], [{"chest": {"m": "Cloth"}}], 0.3, Vector3(0, 1.66, 0.95), Vector3(0, 1.63, 0), 0.0, true)
	await row.call("face1", [{}, {"fem": true, "style": 2}, {"beard": 2, "skin": sk[2]}], [{"chest": {"m": "Cloth"}}], 0.3, Vector3(0, 1.66, 0.95), Vector3(0, 1.63, 0), 0.8, true)
	await row.call("face2", [{}, {"fem": true, "style": 2}, {"beard": 2, "skin": sk[2]}], [{"chest": {"m": "Cloth"}}], 0.3, Vector3(0, 1.66, 0.95), Vector3(0, 1.63, 0), 0.35, false)
	for p in 5:
		var ls := []
		for i in 7: ls.append({"style": (p * 7 + i) % Human.HAIR.size(), "hair": hc[(p + i) % 5], "fem": (p + i) % 2 == 0, "skin": sk[i % 4]})
		await row.call("hair%d" % p, ls, [{"chest": {"m": "Cloth", "tint": Color(0.3, 0.35, 0.45)}}], 0.36, Vector3(0, 1.66, 2.0), Vector3(0, 1.58, 0), 0.6 if p % 2 == 0 else 0.6, true)
	await row.call("hairb", [{"style": 2}, {"style": 10}, {"style": 17}, {"style": 14}, {"style": 25}, {"style": 5}, {"style": 9}], [{"chest": {"m": "Cloth", "tint": Color(0.3, 0.35, 0.45)}}], 0.36, Vector3(0, 1.6, 2.0), Vector3(0, 1.45, 0), PI, true)
	for p in 2:
		var ls := []
		for i in 8: ls.append({"beard": 1 + p * 8 + i, "hair": hc[i % 5], "skin": sk[i % 4]})
		await row.call("beard%d" % p, ls, [{"chest": {"m": "Cloth"}}], 0.28, Vector3(0, 1.62, 1.75), Vector3(0, 1.57, 0), 0.3, true)
	for p in 2:
		var ls := []
		for i in 10: ls.append({"tattoo": 1 + p * 10 + i if p * 10 + i < 19 else 0, "scar": i % 9 if p else 0, "style": 6, "jewel": i + 1 if p == 0 else (i + 11 if i < 5 else 0), "paintc": [Color(0.1, 0.2, 0.35), Color(0.5, 0.07, 0.07), Color(0.9, 0.9, 0.85), Color(0.06, 0.06, 0.06)][i % 4]})
		await row.call("paint%d" % p, ls, [{"chest": {"m": "Cloth"}}], 0.24, Vector3(0, 1.62, 1.85), Vector3(0, 1.59, 0), 0.0, true)
func t_arms() -> void: # limbs at every extreme, close up
	await start("Human", "Soldier", 10)
	god_on()
	G.s.time = 11.0
	await go(Quests.arena("thromgar").pos + Vector3(0, 0, 14), 0.0, 0.0)
	for a in G.actors.duplicate():
		if a is Mob: a.remove()
	G.ui.hud.visible = false
	G.player.visible = false
	var o := G.player.global_position + Vector3(0, 0, -6)
	o.y = G.floor_y(o)
	cam_at(o + Vector3(0, 1.5, 4.2), o + Vector3(0, 1.05, 0))
	var sets := [{"look": {}, "eq": {"chest": {"m": "Cloth"}, "legs": {"m": "Cloth"}}}, {"look": {"bulk": 1.35, "skin": Color(0.4, 0.5, 0.33)}, "eq": {"chest": {"m": "Leather"}, "legs": {"m": "Leather"}, "feet": {"m": "Leather"}, "hands": {"m": "Leather"}}}, {"look": {}, "eq": {"chest": {"m": "Steel"}, "legs": {"m": "Steel"}, "hands": {"m": "Steel"}, "feet": {"m": "Steel"}, "head": {"m": "Steel"}}}, {"look": {"fem": true, "bulk": 0.95, "style": 2}, "eq": {}}]
	var n := 0
	for act: String in ["", "over", "slash1", "roar", "cast", "drink", "off", "bash"]:
		var rs := []
		for i in 4:
			var r := Rig.new()
			G.game.add_child(r)
			r.build(sets[i].look, sets[i].eq)
			r.global_position = o + Vector3(-2.1 + i * 1.4, 0, 0)
			r.rotation.y = PI + (0.0 if n % 2 == 0 else 0.9)
			r.combat = act != ""
			if act != "": r.play(act, 1.0)
			for k in (13 if act != "" else 20): r.tick(0.035)
			rs.append(r)
		await wait(0.6)
		await shot("arm%d" % n)
		for r: Rig in rs: r.queue_free()
		n += 1
func t_fp() -> void:
	await start("Human", "Soldier", 10)
	god_on()
	G.s.time = 11.0
	await go(Quests.arena("thromgar").pos + Vector3(0, 0, 25), 0.0, 0.0)
	G.player.third = false
	G.player.ready_t = 99
	await wait(0.6)
	await shot("fp0")
	var i := 1
	for a: String in ["slash1", "slash2", "over", "cast", "drink"]:
		G.player._anim(a, 1.2)
		await wait(0.55)
		await shot("fp%d" % i)
		await wait(0.8)
		i += 1
	Input.action_press("block")
	await wait(0.5)
	await shot("fp6")
	Input.action_release("block")
	G.game.give(Items.weapon("bow", "Steel"))
	G.game.equip(G.s.inv[-1])
	await wait(0.3)
	G.player.draw = 0.7
	await shot("fp7")
func t_recover() -> void:
	await start("Human", "Soldier", 5)
	var p := G.player
	await go(find("town", 3).pos + Vector3(60, 0, 40))
	p.hp = 20
	p.mp = 0
	p.sp = 5
	p.sip(0)
	await wait(1.2)
	ok(p.hp > 60 and G.s.flask[0] == 2, "ember flask heals (%d)" % p.hp)
	p.sip(1)
	await wait(1.2)
	ok(p.mp > 30 and p.sp > 90 and G.s.flask[1] == 1, "star flask restores (%d, %d)" % [p.mp, p.sp])
	p.hp = 30
	var h := p.hp
	G.game._gift(5)
	await wait(2.5)
	ok(p.hp > h + 5 or p.mp > 60, "wisps restore")
	var pl := find("town", 3)
	var f := {}
	await go(G.game.gate(pl))
	for id: int in G.world.sites:
		for s: Dictionary in G.world.sites[id].spots:
			if s.kind == "fire" and s.pos.distance_to(p.global_position) < 12: f = s
	ok(not f.is_empty(), "a memory fire stands in town")
	G.s.time = 12.0
	await shot("fire0")
	G.game.fight_t = 0
	G.game.use(f)
	await wait(0.4)
	ok(p.hp == p.mhp and G.s.flask == G.s.flaskm, "resting restores everything")
	await shot("fire1")
	G.ui.close()
	G.game.give(Items.stack("seed"))
	G.ui.rest_menu()
	press(0)
	await wait(0.1)
	ok(G.s.flaskm[0] == 4 and G.game.count("seed") == 0, "flask deepened")
	G.ui.close()
	await go(find("town", 3).pos + Vector3(300, 0, 0))
	p.take(99999, "phys", null, {"nob": true})
	await wait(2.0)
	G.ui.close()
	await G.game.revive()
	await wait(0.3)
	ok(G.player.global_position.distance_to(G.s.fire.pos) < 6, "wakes at the fire")
	var y0 := G.player.global_position.y
	for i in 2:
		Input.action_press("jump")
		await wait(0.05)
		Input.action_release("jump")
		await wait(0.08)
	await wait(1.5)
	ok(G.player.soar, "double space takes off")
	G.player.land()
	G.player.global_position.y = y0
	var m := Mob.make("orc", 5, G.player.global_position + Vector3(1, 0, -7), {})
	G.game.add_child(m)
	G.player.yaw = 0.0
	await wait(0.2)
	G.player.lock = G.player._pick_lock()
	ok(G.player.lock == m, "lock-on finds the orc")
	await wait(0.5)
	await shot("lock")
	G.s.done["main0"] = 1
	var sh := Saga.shrine(3)
	await go(sh.pos + Vector3(0, 0, 9))
	var c: Mob = null
	for a in G.actors:
		if a.has_meta("champ"): c = a
	ok(c != null, "a champion guards the shrine")
	if c:
		god_on()
		G.player.global_position = c.global_position + Vector3(0, 0.5, 9)
		G.player.yaw = 0
		await wait(1.5)
		await shot("champ")
		c.take(999999, "phys", G.player, {"nob": true})
		await wait(0.3)
		ok(G.s.flags.has("champ%d" % sh.id), "champion falls once")
func eye(tag: String, p: Vector3, h: float, look: Vector3, tm := 11.0, wx := "clear") -> void:
	G.player.visible = false
	G.player.arms.visible = false
	G.s.time = float(int(G.s.time / 24.0) * 24) + tm
	G.world.weather = wx
	G.world.w_t = 99
	var o := p
	o.y = G.world.height(p.x, p.z)
	G.player.global_position = o + Vector3(0, h, 0)
	await G.world.settle(o)
	if wx != "clear":
		for i in 40: G.world.sky_tick(1.0, G.player.global_position)
	else:
		G.world.cover = 0.18
		G.world.fogx = 0.0
		G.world.wet = 0.0
		G.world.snowy = 0.0
	look.y = G.world.height(look.x, look.z) + 3.0
	cam_at(o + Vector3(0, h, 0), look)
	await wait(0.9)
	await shot(tag)
func sweep_on() -> void:
	await start("Human", "Soldier", 20)
	god_on()
	G.player.third = true
	G.ui.hud.visible = false
func t_sweepa() -> void:
	await sweep_on()
	for r in 10:
		var c := Quests.city(r)
		if c.is_empty(): continue
		await eye("a%d" % r, c.pos + Vector3(c.rad + 60, 0, c.rad * 0.6), 34.0, c.pos + Vector3(0, 4, 0), [10.0, 12.0, 9.0, 15.0, 17.2, 13.0, 11.0, 16.0, 14.0, 10.0][r])
func t_sweepb() -> void:
	await sweep_on()
	var i := 0
	for t: Array in [["town", 3, 11.0, "clear"], ["town", 8, 18.0, "clear"], ["town", 0, 14.0, "snow"], ["town", 1, 12.0, "rain"], ["town", 9, 22.5, "clear"], ["camp", 3, 20.0, "clear"], ["castle", 3, 12.0, "clear"], ["dungeon", 3, 13.0, "clear"], ["shrine", 1, 6.6, "clear"], ["giantcamp", -1, 15.0, "clear"], ["nest", -1, 12.0, "clear"], ["dungeon", 2, 12.0, "fog"]]:
		var c := find(t[0], t[1])
		if c.is_empty(): c = find(t[0])
		var o: float = maxf(c.rad * 0.5, 12.0)
		await eye("b%d" % i, G.game.gate(c) + Vector3(0, 0, 3), 2.2, c.pos + Vector3(0, 2.0, 0), t[2], t[3])
		i += 1
func t_sweepc() -> void:
	await sweep_on()
	var i := 0
	for b: String in ["varkhul", "webs", "drowned", "azareth", "colossus", "hollowking", "nythrax"]:
		var c := Quests.arena(b)
		await eye("c%d" % i, c.pos + Vector3(4, 0, 24), 4.0, c.pos + Vector3(0, 3.5, -8), 13.0)
		i += 1
	for q: Vector3 in [Vector3(0, 0, 0), Vector3(-1500, 0, 900), Vector3(1700, 0, 1300)]:
		await eye("c%d" % i, q, 140.0, q + Vector3(700, 0, -700), 12.0)
		i += 1
func t_walk() -> void: # indoor places as the player sees them
	await start("Human", "Soldier", 20)
	god_on()
	G.ui.hud.visible = false
	var i := 0
	for sb in ["cave", "crypt", "ice", "mine", "ruin", "lava", "temple"]:
		var d := find("dungeon", -1, sb)
		if d.is_empty(): continue
		await G.game.enter({"itype": sb, "key": "p%d_d" % d.id, "name": d.name, "lv": d.lv, "out": d.pos, "yaw": 0.0, "region": d.region, "place": d.id})
		await wait(0.5)
		await shot("w%d" % i)
		var q: Rect2i = G.inside.rooms[-1]
		G.player.global_position = G.inside.rc(q) + Vector3(0, 0.2, q.size.y * 2 - 1.5)
		G.player.yaw = 0
		await wait(0.7)
		await shot("x%d" % i)
		G.game.leave()
		await wait(0.2)
		while G.game.loading: await wait(0.1)
		i += 1
func t_pose() -> void:
	await start("Human", "Soldier", 20)
	god_on()
	var d := find("dungeon", -1, "crypt")
	await G.game.enter({"itype": "crypt", "key": "p%d_d" % d.id, "name": d.name, "lv": d.lv, "out": d.pos, "yaw": 0.0, "region": d.region, "place": d.id})
	for i in 4:
		await wait(0.5)
		var r := G.player.rig
		print("INFO act=", r.act, " t=", r.act_t, " air=", r.air, " swim=", r.swim, " block=", r.block, " combat=", r.combat, " w=", r.wtype, " draw=", r.draw, " floor=", G.player.is_on_floor(), " y=", G.player.global_position.y, " speed=", r.speed, " dead=", r.dead, " lua=", r.sk.get_bone_pose_rotation(r.sk.find_bone("lua")).get_euler() * 57.3)
func meas(tag: String) -> void: # steady speed, vsync off
	await wait(2.5)
	var a := Engine.get_frames_drawn()
	var t0 := Time.get_ticks_usec()
	var worst := 0.0
	var l := t0
	while Time.get_ticks_usec() - t0 < 4000000:
		await get_tree().process_frame
		var n := Time.get_ticks_usec()
		worst = maxf(worst, (n - l) / 1000.0)
		l = n
	print("INFO window ", get_viewport().get_texture().get_size())
	print("INFO ", tag, " avg fps ", snappedf((Engine.get_frames_drawn() - a) * 1e6 / (Time.get_ticks_usec() - t0), 0.1), " worst frame ms ", snappedf(worst, 0.1), " cpu ms ", snappedf(Performance.get_monitor(Performance.TIME_PROCESS) * 1000, 0.1), "/", snappedf(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000, 0.1), " draws ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
func t_perf() -> void:
	await start("Human", "Soldier", 20)
	god_on()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	G.s.time = 11.0
	for t: Array in [["town", 3], ["city", 8], ["town", 1], ["dungeon", 2]]:
		var c := find(t[0], t[1])
		await go(G.game.gate(c) + Vector3(0, 0, 4))
		await meas("%s %d" % t)
	for sb: String in ["crypt", "cave"]:
		var d := find("dungeon", -1, sb)
		await G.game.enter({"itype": sb, "key": "p%d_d" % d.id, "name": d.name, "lv": d.lv, "out": d.pos, "yaw": 0.0, "region": d.region, "place": d.id})
		await meas(sb)
		G.game.leave()
		await wait(0.2)
		while G.game.loading: await wait(0.1)
func t_hoard() -> void:  # the room under the map
	await start("Human", "Soldier", 12)
	god_on()
	G.s.time = 11.0
	await go(find("town", 3).pos + Vector3(6, 0, 10))
	for flying: bool in [false, true]:
		if flying:
			G.player.global_position.y += 60
			G.player.soar = true
			G.player.soar_y = G.player.global_position.y
			await wait(0.3)
		G.player.yaw = 1.1
		var at := G.player.global_position
		await Hoard.go()
		await wait(0.8)
		ok(G.inside != null and G.inside.itype == "hoard", "in the room")
		if not flying:
			G.player.yaw = 0.0
			await wait(3.0)
			await shot("hoard_0")
			var seen := {}
			var n := 0
			for s: Dictionary in G.inside.spots:
				if s.kind != "chest": continue
				for i: Dictionary in Hoard.stock(s.id.substr(6)):
					n += 1
					if i.has("id"): seen[i.id] = 1
			var miss := []
			for id: String in Items.D: if not seen.has(id): miss.append(id)
			ok(miss.is_empty(), "every kind of thing is there, missing %s" % [miss])
			print("INFO things in the room: ", n, " chests ", G.inside.spots.size() - 1)
			for w: int in [0, 16]:
				var sp: Dictionary = G.inside.spots.filter(func(s: Dictionary) -> bool: return s.kind == "chest")[w]
				G.game.use(sp) if G.game.has_method("use") else Hoard.open(sp.chest)
				await wait(4.0)
				ok(G.ui.open_win, "chest %s opens" % sp.sign)
				await shot("hoard_%d" % (w + 1))
				var had: int = G.s.inv.size()
				G.game.give(Hoard.stock(sp.id.substr(6))[3])
				ok(G.s.inv.size() == had + 1, "a thing can be taken")
				G.ui.close()
				await wait(0.8)
				ok(sp.chest.lid.rotation.x > -0.1, "the lid falls shut")
		await Hoard.go()
		while G.game.loading: await wait(0.1)
		await wait(0.2)
		ok(G.inside == null and G.player.global_position.distance_to(at) < 3.0 and absf(wrapf(G.player.yaw - 1.1, -PI, PI)) < 0.05 and G.player.soar == flying, "back in the same spot, flying %s, off by %.1f" % [flying, G.player.global_position.distance_to(at)])
	G.player.soar = false
	var d := find("dungeon", -1, "crypt")
	await G.game.enter({"itype": "crypt", "key": "p%d_d" % d.id, "name": d.name, "lv": d.lv, "out": d.pos, "yaw": 0.0, "region": d.region, "place": d.id})
	await wait(0.5)
	var foes := G.inside.actors.filter(func(a: Variant) -> bool: return is_instance_valid(a) and a.has_meta(&"sn"))
	foes[0].queue_free()
	await wait(0.2)
	var at2 := G.player.global_position
	await Hoard.go()
	await wait(0.4)
	await Hoard.go()
	while G.game.loading: await wait(0.1)
	await wait(0.3)
	var now := G.inside.actors.filter(func(a: Variant) -> bool: return is_instance_valid(a) and a.has_meta(&"sn"))
	ok(G.inside.itype == "crypt" and G.player.global_position.distance_to(at2) < 3.0 and now.size() == foes.size() - 1, "back in the crypt, the beaten stay beaten: %d then %d" % [foes.size(), now.size()])
	await shot("hoard_crypt")
func t_bars() -> void:  # the bars must follow, although they are only drawn when something moves
	await start("Human", "Soldier", 12)
	G.s.time = 11.0
	await go(find("town", 3).pos + Vector3(6, 0, 10))
	await wait(1.5)
	await shot("bars_a")
	G.player.hp = G.player.mhp * 0.35
	G.player.mp = 5
	G.player.yaw += 1.2
	G.s.hot[2] = "sp:Ember Dart"
	await wait(2.5)
	await shot("bars_b")
	G.ui.pause_menu()
	await wait(1.2)
	G.player.hp = G.player.mhp
	G.ui.close()
	await wait(1.0)
	await shot("bars_c")
func t_slow() -> void:  # turn parts off one by one and see what each costs, in the open before a city gate
	await start("Human", "Soldier", 20)
	god_on()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	G.s.time = 11.0
	await go(G.game.gate(find("dungeon", 2)) + Vector3(0, 0, 4))
	await wait(4.0)
	var few := func(tag: String) -> void:
		await wait(0.4)
		var a := Engine.get_frames_drawn()
		var t0 := Time.get_ticks_usec()
		var sc := 0.0
		var ph := 0.0
		while Time.get_ticks_usec() - t0 < 2000000:
			await get_tree().process_frame
			sc += Performance.get_monitor(Performance.TIME_PROCESS)
			ph += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)
		var n := Engine.get_frames_drawn() - a
		print("INFO part ", tag, " ms ", snappedf((Time.get_ticks_usec() - t0) / 1000.0 / n, 0.1), " physics ", snappedf(ph * 1000 / n, 0.1), " render cpu ", snappedf(RenderingServer.viewport_get_measured_render_time_cpu(get_viewport().get_viewport_rid()), 0.1), " gpu ", snappedf(RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid()), 0.1), " draws ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	for k in 2:
		await few.call("all")
		G.ui.hud.visible = false
		await few.call("no hud")
		G.ui.hud.visible = true
		G.ui.visible = false
		await few.call("no ui")
		G.ui.visible = true
		G.player.visible = false
		await few.call("no player")
		G.player.visible = true
		G.world.m_out.set_shader_parameter("nothing", 0)
		for m in G.actors: if m is Mob: m.set_physics_process(false)
		for m in G.actors: if m is Mob: m.set_process(false)
		for m in G.actors: if m is Mob: m.visible = false
		await few.call("no people")
		for m in G.actors: if m is Mob: m.set_physics_process(true)
		for m in G.actors: if m is Mob: m.set_process(true)
		for m in G.actors: if m is Mob: m.visible = true
func t_hair() -> void:  # long hair must hang and swing like a tail
	await start("Human", "Soldier", 12)
	god_on()
	G.ui.hud.visible = false
	G.s.time = 11.0
	await go(find("town", 3).pos + Vector3(6, 0, 10))
	var at := G.player.global_position + Vector3(0, 0, 14)
	var L: Array = []
	var ST := [25, 10, 14, 15, 17, 16, 18]
	for i in ST.size():
		var l: Dictionary = Player.RACES["Human"][2].duplicate(true)
		l.merge({"style": ST[i], "hair": [Color(0.06, 0.05, 0.05), Color(0.5, 0.3, 0.12)][i % 2], "fem": i % 2 == 1}, true)
		var r := Rig.new()
		G.game.add_child(r)
		r.fine = true
		r.build(l, {"chest": Items.armor("chest", ["Leather", "Cloth", "Steel"][i % 3]), "legs": Items.armor("legs", "Leather"), "feet": Items.armor("feet", "Leather")})
		L.append(r)
	var cam := Camera3D.new()
	G.game.add_child(cam)
	cam.fov = 38
	cam.current = true
	var worst := 0.0
	for q: Array in [["front", 0.0, 0.0, 0.0], ["back", PI, 0.0, 0.0], ["run", PI * 0.5, 5.5, 0.0], ["stop", PI * 0.5, 0.0, 0.0], ["spin", 0.0, 0.0, 6.0]]:
		for i in 100:
			for n in L.size():
				var r: Rig = L[n]
				r.rotation.y = q[1] + q[3] * i / 60.0
				r.speed = q[2]
				var o: Vector3 = at + Vector3((n - 3) * 0.95, 0, 0) - r.basis.z * q[2] * (i - 100) / 60.0
				r.global_position = Vector3(o.x, G.floor_y(at), o.z)
				r.tick(1.0 / 60)
				if r.mane:
					for v in r.mane.out_: worst = maxf(worst, v.length() if v.is_finite() else 99.0)
			cam.global_position = at + Vector3(0, G.floor_y(at) - at.y + 1.35, -5.4)
			cam.look_at(cam.global_position + Vector3(0, -0.02, 1))
			await get_tree().process_frame
		await shot("hair_" + q[0])
	ok(L.all(func(r: Rig) -> bool: return r.mane != null), "all of them have loose hair")
	ok(worst > 0.05 and worst < 1.2, "it swings, and stays on the head: %.2f m" % worst)
	for i in 3:
		var h: Vector3 = (L[i] as Rig).global_position + Vector3(0, 1.5, 0)
		for r: Rig in L: r.rotation.y = PI * 0.75
		for f in 40:
			for r: Rig in L: r.tick(1.0 / 60)
			await get_tree().process_frame
		cam.fov = 30
		cam.global_position = h + Vector3(0, 0.02, -1.9)
		cam.look_at(h)
		await shot("hair_near%d" % i)
func t_cloth() -> void:  # what costs how much in the big city
	await start("Human", "Soldier", 20)
	god_on()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	G.s.time = 11.0
	await go(G.game.gate(find("city", 8)) + Vector3(0, 0, 4))
	await wait(3.0)
	await meas("all")
	Drape.off = true
	await meas("cloth still")
	for m in G.actors: if m is Mob: m.visible = false
	await meas("no people")
	Drape.off = false
	for m in G.actors: if m is Mob: m.visible = true
	await meas("all again")
	var vp := get_viewport()
	var was := vp.scaling_3d_scale
	vp.scaling_3d_scale = was * 0.5
	await meas("half the pixels")
	vp.scaling_3d_scale = was
	print("INFO people ", G.actors.size(), " prims ", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
func key(k: int, down: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = k as Key
	e.keycode = k as Key
	e.pressed = down
	Input.parse_input_event(e)
func tap(k: int) -> void:
	key(k, true)
	await wait(0.07)
	key(k, false)
func click(b: int, t := 0.07) -> void:
	for d in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = b as MouseButton
		e.pressed = d
		e.position = Vector2(640, 360)
		Input.parse_input_event(e)
		if d: await wait(t)
func t_play() -> void: # a fresh level 1 game played only with key presses and clicks
	await G.game.new_game({"name": "Tester", "race": "Human", "bg": "Soldier"})
	var t0 := Time.get_ticks_msec()
	var deaths := 0
	var told := 0
	var low := 1.0
	var w := false
	var n := 0
	while Time.get_ticks_msec() - t0 < 150000:
		await wait(0.05)
		var p := G.player
		if p.dead:
			deaths += 1
			break
		low = minf(low, p.hp / p.mhp)
		if G.ui.open_win:
			if w:
				key(KEY_W, false)
				w = false
			await shot("play_win%d" % n)
			n += 1
			if n > 40: break
			await tap(KEY_1)
			await wait(0.3)
			continue
		if G.s.done.has("main0"): break
		var foe: Mob = null
		for a in G.actors:
			if a is Mob and not a.dead and ((a.foe == p and not a.fled and a.global_position.distance_to(p.global_position) < 12) or (a.team == "bandit" and G.s.q.has("main0") and G.s.q.main0.st == 0)) and (foe == null or a.global_position.distance_to(p.global_position) < foe.global_position.distance_to(p.global_position)): foe = a
		var q: Dictionary = {}
		for x: Dictionary in G.s.q.values():
			if x.main: q = x
		var goal := foe.global_position if foe else Quests.at(Quests.cur(q))
		if foe == null:
			for a in G.actors:
				if a is Mob and a.npc.get("role", "") == Quests.cur(q).get("who", "-"): goal = a.global_position
		var v := goal - p.global_position
		p.yaw = lerp_angle(p.yaw, atan2(-v.x, -v.z), 0.4)
		var far := Vector2(v.x, v.z).length() > (2.0 if foe else 1.8)
		if foe == null and Quests.cur(q).get("t", "") == "talk" and "Talk to" in str(G.game.find_focus().get("label", "")) and v.length() < 3.5: far = false
		if Time.get_ticks_msec() - t0 > 35000 and Time.get_ticks_msec() > told:
			told = Time.get_ticks_msec() + 3000
			print("INFO stuck: st ", G.s.q.main0.st if G.s.q.has("main0") else -1, " me ", p.global_position, " vel ", p.velocity, " hp ", p.hp, " goal ", goal, " far ", far, " w ", w, " foe ", [foe.nm, foe.hp, foe.global_position, foe.foe == p, foe.safe] if foe else [], " focus ", G.game.find_focus().get("label", "none"), " cnt ", G.s.q.main0.cnt if G.s.q.has("main0") else -1)
			for a in G.actors:
				if a is Mob and a.global_position.distance_to(p.global_position) < 25: print("INFO   near ", a.nm, " team ", a.team, " hp ", a.hp, " at ", a.global_position, " foe ", a.foe.nm if is_instance_valid(a.foe) else "-", " dead ", a.dead)
			if told - t0 < 45000: await shot("stuck%d" % OS.get_process_id())
		if far != w:
			key(KEY_W, far)
			w = far
		if p.hp < p.mhp * 0.4 and G.s.flask[0] > 0: await tap(KEY_V)
		if foe and not far: await click(MOUSE_BUTTON_LEFT)
		elif not foe and not far: await tap(KEY_E)
	if w: key(KEY_W, false)
	await shot("play_end")
	ok(low > 0.99, "nobody attacks at the start (lowest health %d%%)" % (low * 100))
	print("INFO seconds ", (Time.get_ticks_msec() - t0) / 1000, " deaths ", deaths, " lowest health ", snappedf(low, 0.01), " quests ", G.s.q.keys(), " done ", G.s.done.keys(), " flask ", G.s.flask)
	for x: Dictionary in G.s.q.values(): print("INFO ", x.id, " stage ", x.st, " ", Quests.cur(x))
	ok(G.s.done.has("main0"), "first quest finished by keyboard and mouse")
func t_raid() -> void:
	await G.game.new_game({"name": "Tester", "race": "Human", "bg": "Soldier"})
	for i in 9:
		await wait(3.0)
		if G.ui.open_win: G.ui.close()
		print("INFO t=", i * 3, " kills ", G.s.q.main0.get("c", G.s.q.main0))
		for a in G.actors:
			if a is Mob: print("INFO   ", a.d.n, " team ", a.team, " hp ", a.hp, " dead ", a.dead, " foe ", a.foe, " at ", a.global_position.distance_to(G.player.global_position))
func t_maera() -> void: # just the talk after the raiders
	await G.game.new_game({"name": "Tester", "race": "Human", "bg": "Soldier"})
	await wait(1.0)
	while G.ui.open_win:
		await tap(KEY_1)
		await wait(0.3)
	for a in G.actors.duplicate():
		if a is Mob and a.team == "bandit": a.take(9999, "phys", G.player, {"nob": true})
	await wait(1.0)
	var m: Mob = null
	for a in G.actors:
		if a is Mob and a.npc.get("role", "") == "survivor": m = a
	print("INFO survivor ", m, " stage ", G.s.q.main0.st)
	for i in 60:
		var p := G.player
		var v := m.global_position - p.global_position
		p.yaw = atan2(-v.x, -v.z)
		var far := Vector2(v.x, v.z).length() > 1.8
		key(KEY_W, far)
		await wait(0.2)
		if i % 6 == 0: print("INFO d=", v.length(), " pos ", p.global_position, " maera ", m.global_position, " home ", m.home, " foe ", m.foe, " focus ", G.game.find_focus().get("kind", "none"))
		if not far:
			await tap(KEY_E)
			await wait(0.4)
			if G.ui.open_win:
				print("INFO window opened")
				await shot("maera")
				for k in 14:
					await tap(KEY_1)
					await wait(0.25)
				break
	key(KEY_W, false)
	await wait(0.5)
	ok(G.s.done.has("main0") or G.s.q.main0.st == 1, "the first talk is done and the quest goes on to the bell tower")
	ok(not G.ui.open_win, "the talk has closed")
	print("INFO ", G.s.q.keys())
func look_at_spot(s: Dictionary) -> Dictionary: # stand in front of it on foot, look, and ask what E would do
	var p := G.player
	var best := {}
	for i in 8:
		var o := Vector3(cos(i * TAU / 8), 0, sin(i * TAU / 8)) * 1.8
		p.global_position = Vector3(s.pos.x + o.x, G.floor_y(s.pos + o) + 0.05, s.pos.z + o.z)
		if not G.inside and s.pos.y - G.floor_y(s.pos + o) > 4.0:  # up in a tower
			p.global_position.y = s.pos.y - 0.4
			for k in 3: await get_tree().physics_frame
		p.velocity = Vector3.ZERO
		var v: Vector3 = s.pos - (p.global_position + Vector3(0, p.tall * 0.9, 0))
		p.yaw = atan2(-v.x, -v.z)
		p.pitch = atan2(v.y, Vector2(v.x, v.z).length())
		await get_tree().process_frame
		await get_tree().process_frame
		best = G.game.find_focus()
		if best.get("kind", "") == s.kind: break
	return best
func t_use() -> void:
	await start("Human", "Soldier", 20)
	god_on()
	G.s.time = 11.0
	G.player.third = false
	var tot := {}
	var good := {}
	for pl: Array in [["town", 3], ["city", 3], ["ruin", -1], ["shrine", 3], ["castle", 3], ["dungeon", 3], ["camp", 3]]:
		var c := find(pl[0], pl[1])
		if c.is_empty(): c = find(pl[0])
		if c.is_empty(): continue
		await go(G.game.gate(c))
		var seen := {}
		for id: int in G.world.sites:
			if not G.world.sites[id].live: continue
			for s: Dictionary in G.world.sites[id].spots.duplicate():
				if seen.get(s.kind, 0) >= 3: continue
				seen[s.kind] = seen.get(s.kind, 0) + 1
				tot[s.kind] = tot.get(s.kind, 0) + 1
				var f := await look_at_spot(s)
				if f.get("kind", "") == s.kind: good[s.kind] = good.get(s.kind, 0) + 1
				else: print("INFO missed ", s.kind, " at ", G.world.sites[id].place.type, " ", s.pos - c.pos, " above ground ", s.pos.y - G.world.height(s.pos.x, s.pos.z), " got ", f.get("kind", "-"))
	var d := find("dungeon", -1, "crypt")
	await G.game.enter({"itype": "crypt", "key": "p%d_d" % d.id, "name": d.name, "lv": d.lv, "out": d.pos, "yaw": 0.0, "region": d.region, "place": d.id})
	for s: Dictionary in G.inside.spots.duplicate():
		var k: String = s.kind
		tot["in " + k] = tot.get("in " + k, 0) + 1
		var f := await look_at_spot(s)
		if f.get("kind", "") == k: good["in " + k] = good.get("in " + k, 0) + 1
	for k: String in tot: ok(good.get(k, 0) >= ceili(tot[k] * 0.6), "%s can be used (%d of %d)" % [k, good.get(k, 0), tot[k]])
func t_leaders() -> void: # every lair, camp and cave must hold a leader, or its quest could never end
	await start("Human", "Soldier", 12)
	god_on()
	var kinds := {}
	for p: Dictionary in G.world.places:
		if p.type != "dungeon" or kinds.has(p.sub): continue
		kinds[p.sub] = 1
		await G.game.enter({"itype": p.sub, "key": "p%d_d" % p.id, "name": p.name, "lv": p.lv, "out": p.pos, "yaw": 0.0, "region": p.region, "place": p.id})
		G.s.q["t"] = {"id": "t", "n": "Test", "d": "", "main": false, "st": 0, "cnt": 0, "stages": [{"t": "clear", "place": p.id, "txt": "x"}], "gold": 1, "xp": 1}
		G.s.done.erase("t")
		var c := G.inside.actors.filter(func(m: Mob) -> bool: return m.chief)
		var who := ""
		for m: Mob in c:
			who = m.nm
			m.take(999999, "phys", G.player, {"nob": true})
		await wait(0.2)
		ok(G.s.done.has("t"), "%s has a leader (%s) and its quest ends" % [p.sub, who])
		G.game.leave()
		await until_free()
	kinds.clear()
	for p: Dictionary in G.world.places:
		if p.type != "camp" or kinds.has(p.region) or kinds.size() > 5: continue
		kinds[p.region] = 1
		await go(p.pos + Vector3(p.rad + 12, 0, 0))
		var c := G.actors.filter(func(m: Actor) -> bool: return m is Mob and m.chief and m.get_meta("site", -1) == p.id)
		ok(c.size() > 0, "camp in region %d has a leader" % p.region)
func until_free() -> void:
	await wait(0.1)
	while G.game.loading: await wait(0.1)
func t_shots() -> void: # the pictures behind the title, two of every kind
	var f: Trailer = G.game.film
	for k: String in ["swoop", "ridge", "coast", "rise"] if "a" == "a" and not OS.has_environment("HALF") else ["orrun", "great", "stride", "wander"]:
		for i in 2:
			f.force = k
			f.next()
			var t0 := Time.get_ticks_msec()
			while not f.up and Time.get_ticks_msec() - t0 < 6000: await get_tree().process_frame
			await wait(2.2 if i != 2 else 4.8)
			await shot("title_%s%d" % [k, i])
			ok(G.ui.shade.color.a < 0.05, "%s %s is seen, black for %d ms" % [f.s.key, f.s.w, f.dark * 1000])
func t_look() -> void: # every new window in its solid form
	await start("Human", "Soldier", 12)
	G.s.gold = 5000
	for i in 10: G.game.give(Items.gear(14, G.rng, 0.4), true)
	for k in ["hp2", "mp1", "bread", "apple", "cheese", "fish", "ore", "ingot", "leather", "crystal", "ruby", "petal", "glowcap", "meat", "salt", "skull", "crownb", "idol", "gear", "wood", "tmap", "scroll"]: G.game.give(Items.stack(k, 6), true)
	for i in 3: G.game.learn(Magic.random_spell(20, G.rng), true)
	G.ui.pause_menu()
	await wait(1.2)
	await shot("lk_pause")
	G.ui.close()
	await wait(0.3)
	await shot("lk_hud")
	G.ui.sel = G.s.inv[3]
	G.ui.open_tab("inv")
	await wait(1.2)
	await shot("lk_inv")
	G.ui.open_tab("map")
	await wait(2.5)
	await shot("lk_map1")
	G.ui.map_z = 0.09
	await wait(1.0)
	await shot("lk_map2")
	G.ui.map_z = 0.8
	await wait(1.0)
	await shot("lk_map3")
	for t in ["journal", "skills", "magic", "char"]:
		G.ui.open_tab(t)
		await wait(0.6)
		await shot("lk_" + t)
	G.ui.close()
	var p := Quests.city(3)
	var m: Mob = G.game.person("merchant", 9, p, G.player.global_position)
	G.game.add_child(m)
	G.ui.talk(m)
	await wait(1.0)
	await shot("lk_talk")
	G.ui.shop(m, "merchant")
	await wait(1.0)
	await shot("lk_shop")
	G.ui.close()
	G.ui.board(p.id)
	await wait(1.0)
	await shot("lk_board")
	G.ui.close()
func tapa(a: String, t := 0.05) -> void:
	Input.action_press(a)
	await wait(t)
	Input.action_release(a)
	await wait(0.06)
func t_fly() -> void: # Space twice, the wheel, and 1,000 miles an hour across the whole realm
	await start("Human", "Soldier", 12)
	G.game.god = true
	var p := G.player
	await wait(1)
	await tapa("jump")
	await tapa("jump")
	ok(p.soar, "Space twice takes off")
	var y0 := p.global_position.y
	for i in 12:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_WHEEL_UP
		e.pressed = true
		p._unhandled_input(e)
	await wait(3)
	ok(p.global_position.y > y0 + 25, "wheel up climbs (%.0f m)" % (p.global_position.y - y0))
	await shot("fly_hang")
	var y1 := p.global_position.y
	for i in 5:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_WHEEL_DOWN
		e.pressed = true
		p._unhandled_input(e)
	await wait(2)
	ok(p.global_position.y < y1 - 10, "wheel down sinks")
	p.soar_y = G.floor_y(p.global_position) + 130
	p.yaw = PI / 2 if p.global_position.x > 0 else -PI / 2
	Input.action_press("fwd")
	await wait(2)
	await shot("fly_slow")
	Input.action_press("sprint")
	var top := 0.0
	var worst := 0.0
	var tm := Time.get_ticks_msec()
	var a := p.global_position
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	while Time.get_ticks_msec() - tm < 12000:
		var f := Time.get_ticks_usec()
		var bz := G.world.busy.keys().filter(func(k: Variant) -> bool: return k is int).map(func(k: int) -> String: return G.world.places[k].name + "/" + G.world.places[k].type)
		await get_tree().process_frame
		worst = maxf(worst, (Time.get_ticks_usec() - f) / 1000.0)
		if Time.get_ticks_usec() - f > 60000: print("INFO busy %s card %.0f drawing %.0f setup %.0f" % [bz, RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid()), RenderingServer.viewport_get_measured_render_time_cpu(get_viewport().get_viewport_rid()), RenderingServer.get_frame_setup_time_cpu()])
		if Time.get_ticks_usec() - f > 60000: print("INFO stop %d ms at %d, pipelines %d %d %d, moves %.0f scripts %.0f" % [(Time.get_ticks_usec() - f) / 1000, Time.get_ticks_msec(), Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_MESH), Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SURFACE), Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_DRAW), Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000, Performance.get_monitor(Performance.TIME_PROCESS) * 1000])
		top = maxf(top, p.hsp())
		if Time.get_ticks_msec() - tm > 6000 and a != Vector3.ZERO:
			a = Vector3.ZERO
			await shot("fly_fast")
	ok(top > 425, "top speed %.0f m/s, %.0f miles an hour" % [top, top * 2.237])
	print("INFO worst frame while flying: %.0f ms, fps %d" % [worst, Engine.get_frames_per_second()])
	Input.action_release("fwd")
	Input.action_release("sprint")
	await wait(2.5)
	ok(p.soar and not p.dead, "still flying, unharmed")
	await tapa("jump")
	await tapa("jump")
	ok(not p.soar, "Space twice lets go")
	var hp := p.hp
	await wait(9)
	ok(p.hp >= hp - 1 and not p.dead and p.global_position.y < G.floor_y(p.global_position) + 3 or p.swim, "comes down without harm")
	await shot("fly_down")
func t_water() -> void: # streams, rapids, lake and sea, by day
	await start("Human", "Soldier", 12)
	G.game.god = true
	G.s.time = 11.0
	G.world.w_t = 99
	var W := G.world
	var picks: Array = []
	for ri in [0, 5, 6]:
		var r: Array = W.data.rivers[ri]
		var best := 0
		var bv := -1.0
		for i in range(30, r.size() / 4 - 30):
			var s := absf(r[i * 4 + 1] - r[i * 4 + 5])
			var v := s if ri == 0 else 1.0 - s
			if v > bv and r[i * 4 + 1] > 2:
				bv = v
				best = i
		picks.append([r, best])
	for k in picks.size():
		var r: Array = picks[k][0]
		var i: int = picks[k][1]
		var a := Vector3(r[i * 4], r[i * 4 + 1], r[i * 4 + 2])
		var b := Vector3(r[(i + 12) * 4], r[(i + 12) * 4 + 1], r[(i + 12) * 4 + 2])
		var d := (b - a) * Vector3(1, 0, 1)
		d = d.normalized()
		await go(b + d * 9, atan2(d.x, d.z))
		G.player.set_physics_process(false)
		G.player.visible = false
		var c := Camera3D.new()
		G.game.add_child(c)
		c.far = 6000
		c.global_position = b + d * 7 + Vector3(-d.z, 0, d.x) * 3 + Vector3(0, 3.2, 0)
		c.global_position.y = maxf(c.global_position.y, W.height(c.global_position.x, c.global_position.z) + 1.4)
		c.look_at(a + Vector3(0, 0.3, 0))
		c.current = true
		await wait(1.5)
		await shot("water_%da" % k)
		await wait(0.5)
		await shot("water_%db" % k)
		c.queue_free()
		G.player.cam.make_current()
		G.player.set_physics_process(true)
	print("INFO fps by a stream %d" % Engine.get_frames_per_second())
	G.player.visible = true
	# a shore: walk from a coastal town toward the sea
	var t := find("town", 5)
	var best := Vector3.INF
	for i in 9000:
		var q: Vector3 = t.pos + Vector3(cos(i * 0.1), 0, sin(i * 0.1)) * (30 + i * 0.15)
		var h := W.height(q.x, q.z)
		if h > 0.5 and h < 1.8 and W.height(q.x + cos(i * 0.1) * 24, q.z + sin(i * 0.1) * 24) < -0.8:
			best = q
			G.player.yaw = atan2(-cos(i * 0.1), -sin(i * 0.1))
			break
	var y := G.player.yaw
	var sea := Vector2.ZERO
	for i in 32000: # a beach: low land with open water in front of it
		var q := Vector2(-3600 + (i % 180) * 40, -3500 + (i / 180) * 40)
		if W.height(q.x, q.y) > 0.6 and W.height(q.x, q.y) < 2.5:
			for j in 8:
				var d := Vector2(cos(j * PI / 4), sin(j * PI / 4))
				if sea == Vector2.ZERO and W.height(q.x + d.x * 25, q.y + d.y * 25) < -0.8 and W.height(q.x + d.x * 160, q.y + d.y * 160) < -2:
					sea = q
					y = atan2(-d.x, -d.y)
	await go(Vector3(sea.x, 0, sea.y), y, -0.12)
	await wait(1)
	await shot("water_sea")
	G.s.time = 17.4
	await wait(1)
	await shot("water_sunset")
	print("INFO fps by the sea %d" % Engine.get_frames_per_second())
func t_talesa() -> void: await tales(0)
func t_talesb() -> void: await tales(1)
func tales(half: int) -> void: # every hand-written side story, from the first word to the reward
	await start("Human", "Soldier", 25)
	god_on()
	var g := G.game
	Tales.setup()
	ok(Tales.all > 125, "%d side stories" % Tales.all)
	var ids := {}
	var n := 0
	for p: int in Tales.by:
		if p % 2 != half: continue
		var pl: Dictionary = G.world.places[p]
		for t: Dictionary in Tales.by[p]:
			n += 1
			ok(not ids.has(t.id), t.id + " has its own name")
			ids[t.id] = 1
			var i: int = Tales.POST[pl.type].get(t.who, 0) + t.j
			if p == 6 and t.who == "citizen": i = 4
			var folk: Mob = g.person(t.who, p * 1000 + i, pl, G.player.global_position + Vector3(0, 0, -2))
			g.add_child(folk)
			if Tales.offer(folk.npc).get("id", "") != t.id:
				ok(false, t.id + " is offered")
				folk.remove()
				continue
			var q: Dictionary = Tales.build(t, folk.npc.id)
			if n % 9 == 0: # some through the real windows
				G.ui.talk(folk)
				for k in 8:
					if G.s.q.has(t.id) or not G.ui.open_win: break
					press(0)
					await wait(0.02)
				ok(G.s.q.has(t.id), t.id + " can be accepted")
			if not G.s.q.has(t.id): Quests.start(q)
			q = G.s.q[t.id]
			var guard := 0
			while G.s.q.has(t.id) and guard < 9:
				guard += 1
				var s := Quests.cur(q)
				var was: int = q.st
				if "{" in s.txt or "{" in str(s.get("say", "")): ok(false, t.id + " has a gap in its text")
				match s.t:
					"kill", "fetch":
						for k in s.n:
							var m := Mob.make(s.mob if s.t == "kill" else s.mobs[0], 1, G.player.global_position + Vector3(0, 0, -4), {})
							g.add_child(m)
							m.take(99999, "phys", G.player, {"nob": true})
					"clear":
						G.player.global_position = Quests.at(s)
						var m := Mob.make("banchief", 1, Quests.at(s), {})
						g.add_child(m)
						m.take(99999, "phys", G.player, {"nob": true})
					"have":
						g.give(Items.stack(s.item, s.n), true)
						Quests.on("have", 0)
					"place":
						G.player.global_position = g.altar_pos(s)
						g.use({"kind": "qplace", "q": q.id})
					"guard":
						G.player.global_position = g.altar_pos(s)
						g.guards(q, s)
						for a in G.actors.duplicate():
							if a is Mob and a.get_meta("quest", "") == q.id: a.take(99999, "phys", G.player, {"nob": true})
					"talk":
						for k: String in s.get("take", {}):
							if g.count(k) < s.take[k]: ok(false, "%s still has %s" % [t.id, k])
						var o: Mob = folk if s.has("npc") else g.person(s.who, int(s.place) * 1000 + 5, G.world.places[int(s.place)], G.player.global_position)
						if o != folk: g.add_child(o)
						if Quests.talk_stage(o.npc).get("id", "") != t.id: ok(false, "%s: %s can hear it" % [t.id, s.who])
						G.ui.talk(o)
						for k in 10:
							if not G.ui.open_win: break
							press(0)
							await wait(0.02)
						if o != folk: o.remove()
				await wait(0.03)
				if G.s.q.has(t.id) and q.st == was:
					ok(false, "%s stage %d (%s) can be done" % [t.id, was, s.t])
					G.s.q.erase(t.id)
			ok(G.s.done.has(t.id), t.id + " finished")
			for a in G.actors.duplicate():
				if a is Mob and a.dead: a.remove()
			if is_instance_valid(folk): folk.remove()
	print("INFO stories walked ", n)
func t_sea() -> void:
	await start("Human", "Soldier", 12)
	G.s.time = 11.0
	G.world.w_t = 99
	var W := G.world
	for i in 32000:
		var q := Vector2(3600 - (i % 180) * 40, -3500 + (i / 180) * 40)
		if W.height(q.x, q.y) > 0.8 and W.height(q.x, q.y) < 1.8 and W.height(q.x + 25, q.y) < -0.8 and W.height(q.x + 160, q.y) < -2:
			await go(Vector3(q.x, 0, q.y), -PI / 2, -0.16)
			break
	await shot("sea_a")
	var p := G.player
	await go(p.global_position + Vector3(24, 0, 0), -PI / 2, -0.12)
	p.global_position.y = -1.3
	await wait(1.5)
	print("INFO bed ", W.height(p.global_position.x, p.global_position.z), " me ", p.global_position.y, " cam ", p.cam.global_position.y, " swim ", p.swim)
	await shot("sea_b")
	p.global_position.y = -6
	await wait(0.4)
	await shot("sea_u")
	p.global_position.y = -1.3
	await wait(1)
	G.s.time = 17.6
	await wait(1)
	await shot("sea_c")
func t_voice() -> void: # people speak, each in their own way, with moving mouths
	await start("Human", "Soldier", 5)
	god_on()
	G.s.time = 11.0
	var g := G.game
	var pl := find("town", 3)
	await go(pl.pos + Vector3(4, 0, 6))
	var tones := {}
	var n := 0
	for i in 60:
		var m: Mob = g.person(G.pick(["citizen", "farmer", "guard", "merchant"]), 11000 + i, pl, G.player.global_position)
		g.add_child(m)
		tones[str(Voice.tone(m))] = 1
		n += 1
		m.free()
	ok(tones.size() >= n - 3, "%d people, %d different voices" % [n, tones.size()])
	var slow := 0
	var roles := ["innkeeper", "ruler", "survivor", "smith", "priest", "citizen"]
	for i in roles.size():
		var p := G.player
		var f := Basis(Vector3.UP, p.yaw) * Vector3(0, 0, -2.0)
		var m: Mob = g.person(roles[i], 500 + i * 7, pl, p.global_position + f, {"fix": true})
		g.add_child(m)
		await wait(0.2)
		m.rotation.y = p.yaw + PI
		G.ui.talk(m)
		var t := 0
		while not G.voice.near_.playing and t < 100:
			t += 1
			await wait(0.05)
		ok(G.voice.busy(), "%s speaks after %d ms" % [roles[i], G.voice.t0])
		slow = maxi(slow, G.voice.t0)
		var top := 0.0
		var low := 1.0
		for k in 30:
			await wait(0.03)
			top = maxf(top, m.rig.mouth)
			low = minf(low, m.rig.mouth)
			if i < 3 and top == m.rig.mouth and top > 0.75 and k > 6:
				await shot("voice_%d" % i)
				break
		ok(top > 0.3, "%s moves the mouth (%.2f to %.2f)" % [roles[i], low, top])
		G.ui.close()
		await wait(0.05)
		ok(not G.voice.busy() and m.rig.mouth == 0.0, roles[i] + " stops when you leave")
		m.remove()
	print("INFO slowest first word ", slow, " ms")
	var m2: Mob = g.person("citizen", 77, pl, G.player.global_position + Vector3(0, 0, -4))
	g.add_child(m2)
	G.voice.hush()
	G.ui.bark(m2, "Good roads to you.")
	for k in 100:
		if G.voice.busy(): break
		await wait(0.05)
	print("INFO a passer-by after ", G.voice.t0, " ms")
	ok(G.voice.t0 > 0 and G.voice.who == m2, "a passer-by speaks")
func t_world0() -> void: await tour(0)
func t_world1() -> void: await tour(1)
func t_world2() -> void: await tour(2)
func t_world3() -> void: await tour(3)
func tour(part: int) -> void: # every place in the realm, one after the other
	await start("Human", "Soldier", 25)
	god_on()
	G.s.done["main0"] = 1
	G.s.time = 11.0
	G.world.w_t = 9999
	G.ui.hud.visible = false
	var W := G.world
	var n := 0
	var bad := 0
	var doors := 0
	var folk := 0
	var cap := CapsuleShape3D.new()
	cap.radius = 0.32
	cap.height = 1.5
	var road := W.places.filter(func(x: Dictionary) -> bool: return x.type in ["town", "city"] or not OS.has_environment("TOWNS"))  # neighbours one after the other, so that the land need not be built again and again
	if part >= 10:
		road.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return [int(a.pos.x / 1500.0), a.pos.z * (1 if absi(int(a.pos.x / 1500.0)) % 2 == 0 else -1)] < [int(b.pos.x / 1500.0), b.pos.z * (1 if absi(int(b.pos.x / 1500.0)) % 2 == 0 else -1)])
		road = road.slice(road.size() * (part - 10) / 16, road.size() * (part - 9) / 16)
	var last := Time.get_ticks_msec()
	for p: Dictionary in road:
		if (p.id not in [23, 95, 49, 193, 253, 289, 14, 18, 20, 172] if part == 4 else p.id % 4 != part and part < 10) or p.sub == "under": continue
		n += 1
		if n % 10 == 0:
			print("INFO at ", n, " of ", road.size(), " ms ", Time.get_ticks_msec() - last)
			last = Time.get_ticks_msec()
		var g: Vector3 = G.game.gate(p) if p.type in ["city", "town", "castle"] else p.pos + Vector3(0, 0, minf(p.rad * 0.7, 26))
		g.y = W.height(g.x, g.z) + 0.3
		G.player.global_position = g
		G.player.velocity = Vector3.ZERO
		var d: Vector3 = p.pos - g
		G.player.yaw = atan2(-d.x, -d.z)
		G.player.pitch = -0.1
		await W.settle(g)
		await wait(0.45)
		for k in 40: # a slow computer may need a moment longer
			if W.sites.has(p.id): break
			await wait(0.1)
			if k == 39: print("INFO waited in vain at ", p.id, " me ", G.player.global_position, " place ", p.pos, " loading ", G.game.loading)
		var nm := "%s %s (%d, %s)" % [p.type, p.name, p.id, G.REG[p.region]]
		var why := ""
		var st: Site = W.sites.get(p.id)
		if st == null: why += " not built;"
		elif p.type in ["city", "town", "camp", "giantcamp", "nest"]:  # people come a moment after the walls
			for k in 40:
				if st.live and not st.actors.is_empty(): break
				await wait(0.1)
		var me := G.player.global_position
		if me.y < W.height(me.x, me.z) - 0.8: why += " fell under the ground;"
		if me.distance_to(g) > 12: why += " thrown %d m away;" % me.distance_to(g)
		if W.water_y(p.pos) > p.pos.y + 0.4 and p.region != 5: why += " centre under water;"
		if st:
			var sp := G.player.get_world_3d().direct_space_state
			for h: Dictionary in st.homes:
				doors += 1
				var q := PhysicsShapeQueryParameters3D.new()
				q.shape = cap
				q.collision_mask = 1
				q.transform.origin = Vector3(h.out.x, G.floor_y(h.out) + 1.15, h.out.z)
				if not sp.intersect_shape(q, 1).is_empty(): why += " door of %s blocked;" % h.name
				if absf(h.out.y - G.floor_y(h.out)) > 1.6: why += " door of %s %.1f m off the ground;" % [h.name, h.out.y - G.floor_y(h.out)]
				if W.water_y(h.out) > h.out.y + 0.2: why += " door of %s under water;" % h.name
			for h: Dictionary in st.spots:  # and where you come out again
				if h.get("kind", "") != "door" or not h.has("out"): continue
				var q := PhysicsShapeQueryParameters3D.new()
				q.shape = cap
				q.collision_mask = 1
				var dn := sp.intersect_ray(PhysicsRayQueryParameters3D.create(h.out + Vector3(0, 1.0, 0), h.out - Vector3(0, 5, 0), 1))
				var fl: float = dn.position.y if not dn.is_empty() else W.height(h.out.x, h.out.z)
				q.transform.origin = Vector3(h.out.x, maxf(fl, h.out.y - 0.4) + 1.15, h.out.z)
				if not sp.intersect_shape(q, 1).is_empty(): why += " you come out of %s inside something;" % h.get("name", "a door")
				if h.out.y - fl > 1.6: why += " you fall when you leave %s;" % h.get("name", "a door")
			for a: Variant in st.actors:
				if not is_instance_valid(a) or a.dead or a.gone or a.d.has("fly"): continue
				folk += 1
				var f := G.floor_y(a.global_position)
				if a.global_position.y < f - 1.0: why += " %s under the ground;" % a.nm
				elif a.global_position.y > f + 7.0: why += " %s %.0f m in the air;" % [a.nm, a.global_position.y - f]
			if p.type in ["city", "town"] and st.actors.size() < 5: why += " only %d people;" % st.actors.size()
			if p.type in ["camp", "giantcamp", "nest"] and st.actors.is_empty(): why += " nobody there (live %s, %d to come, cleared %s, calm %s);" % [st.live, st.spawns.size(), G.s.cleared.get(str(p.id), "-"), G.game.calm(p.pos)]
		if why != "":
			bad += 1
			print("FAIL ", nm, ":", why.left(260))
			fails += 1
		if n % 7 == 0: await shot("wt%d_%d" % [part, n / 7])
	print("INFO places ", n, " doors ", doors, " people and beasts ", folk, " with problems ", bad)
func t_world4() -> void: await tour(4)
func t_part() -> void: await tour(10 + int(OS.get_environment("PART")))
func t_remenu() -> void: # in and out of a game, again and again
	for i in 14:
		await G.game.new_game({"name": "Again", "race": "Human", "bg": "Soldier"})
		await wait(0.3 + 0.1 * (i % 5))
		G.game.to_menu()
		await wait(0.1 + 0.25 * (i % 4))
		print("INFO round ", i)
	ok(true, "fourteen times back to the menu")
func t_book_list() -> void: # writes down every line of the campaign for the voices to say
	while G.world == null or G.world.places.is_empty(): await wait(0.1)
	var d := ProjectSettings.globalize_path("res://") + "../dl/book/"
	var f := [FileAccess.open(d + "jobs0.txt", FileAccess.WRITE), FileAccess.open(d + "jobs1.txt", FileAccess.WRITE)]
	var n := 0
	var L := Camp.book()
	for x: Array in L:
		var k := Voice.key(x[0], x[1])
		var p := d + Voice.tag(k) + ".ima"
		if not FileAccess.file_exists(p):
			f[n % 2].store_line(p.replace("/", "\\") + "\t" + k)
			n += 1
	print("BOOK %d lines, %d to say" % [L.size(), n])
func t_book_pack() -> void:
	while G.world == null or G.world.places.is_empty(): await wait(0.1)
	var d := ProjectSettings.globalize_path("res://") + "../dl/book/"
	var idx := {}
	var all := PackedByteArray()
	var miss := 0
	for x: Array in Camp.book():
		var id := Voice.tag(Voice.key(x[0], x[1]))
		var b := FileAccess.get_file_as_bytes(d + id + ".ima")
		if b.size() < 200:
			miss += 1
			print("PACK missing: ", x[1])
			continue
		var e := b.decode_s32(b.size() - 4)
		idx[id] = [all.size(), b.size() - 4 - e, e]
		all.append_array(b.slice(0, -4))
	# the index says itself where the sounds begin
	idx["at"] = 0
	idx["at"] = var_to_bytes(idx).size() + 4
	var f := FileAccess.open(d + "../../tools/voice/out/story.bin", FileAccess.WRITE)
	f.store_var(idx)
	ok(f.get_position() == idx["at"], "the index is where it says")
	f.store_buffer(all)
	print("PACK %d lines, %d missing, %d MB" % [idx.size() - 1, miss, all.size() / 1048576])
func t_maker() -> void: # the character maker: every tab, and that choices change the person
	while G.ui == null or G.world.places.is_empty(): await wait(0.2)
	await wait(1.0)
	print("INFO things to choose from: ", Create.count())
	for t: String in ["People", "Body", "Face", "Eyes", "Hair", "Marks", "Clothes", "Name"]:
		Create.tab = t
		if t in ["Body", "Hair", "Clothes"]: G.ui.cc = Create.random({"name": "Test"})
		G.ui.create()
		await wait(1.6)
		await shot("mk_" + t)
	for i in 25:
		G.ui.cc = Create.random({"name": "Test"})
		var l := Create.look(G.ui.cc)
		var r := Rig.new()
		r.fine = true
		G.ui.cc_vp.add_child(r)
		r.build(l, Create.gear(G.ui.cc))
		await wait(0.12)
		r.queue_free()
	ok(Create.count() >= 100, "more than a hundred")
	G.ui.cc = Create.random({"name": "Test"})
	G.ui.begin()
	var t := 0
	while (not G.game.playing or G.game.loading) and t < 200:
		t += 1
		await wait(0.1)
	ok(G.game.playing, "the game begins")
	await wait(2.0)
	await shot("mk_start")
	var foes := 0
	for i in 20:
		await wait(0.5)
		if i % 6 == 0 and G.ui.open_win: G.ui.close()
	for a in G.actors:
		if a is Mob and a.team not in ["civil", "player", "omen"] and not a.d.has("prey") and a.name != "Omen": 
			foes += 1
			print("INFO near the start: ", a.nm, " ", a.team, " ", a.global_position.distance_to(G.player.global_position))
	ok(foes == 0, "nobody at the start wants to hurt you")
	await shot("mk_start2")
func _view(at: Vector3, look: Vector3) -> void:
	cam_at(at, look)
	G.player.visible = false
	G.ui.hud.visible = false
func _places(kind: String, from: int, n: int, step := 1) -> void: # pictures of places from above and of their keeps from the front
	await start("Human", "Soldier", 30)
	god_on()
	G.s.time = 11.0
	var L: Array = G.world.places.filter(func(p: Dictionary) -> bool: return p.type == kind and p.sub != "under")
	for i in n:
		var p: Dictionary = L[(from + i * step) % L.size()]
		await go(p.pos + Vector3(3, 0, p.rad * 0.2))
		G.player.set_physics_process(false)
		var t := 0
		while not G.world.sites.has(p.id) and t < 60:
			t += 1
			await wait(0.1)
		var s: Site = G.world.sites[p.id]
		_view(p.pos + Vector3(0, p.rad * 0.75, p.rad * 1.25), p.pos + Vector3(0, 0, p.rad * 0.1))
		G.world.weather = "clear"
		await wait(0.7)
		await shot("%s_a%d" % [kind, i])
		print("INFO ", p.name, " homes ", s.homes.size(), " people ", s.actors.size(), " fps ", Engine.get_frames_per_second())
		for d: Dictionary in s.spots:
			if d.get("itype", "") in ["hall", "manor", "fort"]:
				var f: Vector3 = d.out - d.pos
				f = (f * Vector3(1, 0, 1)).normalized()
				_view(d.out + f * 19 + Vector3(f.z, 0, -f.x) * 9 + Vector3(0, 5, 0), d.pos + Vector3(0, 6, 0))
				await wait(0.5)
				await shot("%s_k%d" % [kind, i])
				var space := G.world.get_viewport().world_3d.direct_space_state
				var a: Vector3 = d.out + Vector3(0, 1.0, 0)
				var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(a + f * 6 + Vector3(0, 0.6, 0), a, 1))
				ok(hit.is_empty(), "%s: the way to the keep door is free" % p.name)
		if kind != "castle":
			ok(s.homes.any(func(h: Dictionary) -> bool: return h.kind in ["hall", "manor"]), p.name + " has a keep")
			for k: String in (["tavern", "smith", "shop", "chapel", "alchemist", "guild", "forsale"] if kind == "city" else ["tavern", "smith", "shop", "chapel", "forsale"]): ok(s.homes.any(func(h: Dictionary) -> bool: return h.kind == k), p.name + " has a " + k)
		G.player.set_physics_process(true)
func t_pcity() -> void: await _places("city", 0, 5)
func t_pcity2() -> void: await _places("city", 5, 4)
func t_ptown() -> void: await _places("town", 0, 9, 4)
func t_pcast() -> void: await _places("castle", 0, 9, 4)
func t_halls() -> void: # the insides
	await start("Human", "Soldier", 30)
	god_on()
	var L: Array = G.world.places.filter(func(p: Dictionary) -> bool: return p.type in ["city", "town", "castle"] and p.sub != "under")
	for i in 12:
		var p: Dictionary = L[[0, 1, 2, 3, 4, 6, 12, 17, 23, 50, 55, 61][i]]
		var ty := "hall" if p.type == "city" else "manor" if p.type == "town" else "fort"
		await G.game.enter({"itype": ty, "key": "p%d_%s" % [p.id, "k" if ty == "fort" else "h"], "name": p.name, "lv": p.lv, "out": p.pos, "yaw": 0.0, "region": p.region, "place": p.id, "who": p.sub})
		await wait(0.4)
		var n: Interior = G.inside
		var r: Rect2i = n.rooms[0] if ty != "fort" else n.rooms[4]
		var e := n.rc(r)
		_view(e + Vector3(r.size.x * 1.2, 4.0, r.size.y * 2.0 - 1.2), e + Vector3(-1, 1.4, -r.size.y))
		await wait(0.4)
		await shot("in%d" % i)
		print("INFO ", p.name, " rooms ", n.rooms.size(), " people ", n.actors.size())
		G.player.visible = true
		G.game.leave()
		await wait(0.2)
		while G.game.loading: await wait(0.1)
func t_street() -> void: # walking height in five cities and a town
	await start("Human", "Soldier", 30)
	god_on()
	G.s.time = 11.0
	for i in 6:
		var p: Dictionary = Quests.city(i) if i < 5 else find("town")
		await go(p.pos + Vector3(10, 0, 16), 0.5, 0.0)
		G.world.weather = "clear"
		await wait(1.5)
		G.ui.hud.visible = false
		await shot("st%d" % i)
		print("INFO ", p.name, " fps ", Engine.get_frames_per_second())
func t_old() -> void: # characters made with older versions
	if FileAccess.file_exists("user://auto.sav"):
		var b: Dictionary = G.game.peek("auto")
		print("INFO old save of version ", b.get("v", "?"), " level ", b.lv, " quests ", b.q.keys())
		await G.game.load_game("auto")
		await wait(1.5)
		print("INFO now playing ", G.game.playing, " level ", G.s.lv, "/", b.lv, " gold ", G.s.gold, "/", b.gold, " v ", G.s.v)
		ok(G.game.playing and G.player != null and G.s.lv == b.lv and G.s.gold == b.gold and G.s.v == G.game.VERSION, "the old save opens")
		await shot("old_save")
	await start("Tuskfolk", "Hunter", 5)
	var c := Quests.city(3)
	await go(c.pos + Vector3(60, 0, 20))
	G.game.save("qaold")
	var s: Dictionary = G.game.peek("qaold")
	s.v = "0.2.0"
	s.done = {}
	s.q = {"main0": {"id": "main0", "i": 0, "main": true, "n": "Ashes", "d": "", "st": 0, "cnt": 2, "gold": 1, "xp": 1, "stages": [{"t": "kill", "g": "bandit", "n": 5, "place": 10, "txt": "Defeat the raiders"}]}}
	var f := FileAccess.open("user://qaold.sav", FileAccess.WRITE)
	f.store_var(s)
	f.close()
	await G.game.load_game("qaold")
	await wait(1.0)
	ok(Quests.cur(G.s.q.main0).t == "talk", "an old first quest becomes the new one")
	ok(G.player.global_position.distance_to(c.pos) < c.rad * 0.4, "stands on the square, not in a wall")
	for f_: String in DirAccess.get_files_at("user://"):  # real saves of the version before, put here by the test script
		if not f_.begins_with("v4_"): continue
		var o: Dictionary = G.game.peek(f_.get_basename())
		await G.game.load_game(f_.get_basename())
		await wait(1.5)
		var h := G.world.height(G.player.global_position.x, G.player.global_position.z)
		print("INFO ", f_, " v", o.get("v"), " level ", o.lv, " quests ", o.q.keys())
		ok(G.s.v == G.game.VERSION and G.s.lv == o.lv and G.s.gold >= o.gold and absf(G.player.global_position.y - h) < 2.0 and not G.player.dead, "a 0.4.0 save opens on solid ground")
		for q: Dictionary in G.s.q.values(): ok(not Quests.cur(q).is_empty() and (not Quests.cur(q).has("place") or Quests.at(Quests.cur(q)) != Vector3.INF), "quest goes on: " + q.n)
func t_stilt() -> void: # in and out of a house on legs, and up its ramp on foot
	await start("Human", "Soldier", 25)
	god_on()
	for id: int in [2, 20, 22, 34, 37]:
		var p: Dictionary = G.world.places[id]
		await go(p.pos + Vector3(0, 0, p.rad * 0.2))
		var s: Site = G.world.sites[id]
		var h: Dictionary = s.spots.filter(func(x: Dictionary) -> bool: return x.kind == "door" and x.itype == "tavern")[0]
		await G.game.enter(h)
		await wait(0.5)
		G.game.leave()
		await wait(1.2)
		var g := G.player
		ok(g.is_on_floor() and absf(g.global_position.y - h.out.y) < 0.9 and Vector2(g.global_position.x - h.out.x, g.global_position.z - h.out.z).length() < 1.5, "%s: back on the doorstep (%.1f m from it)" % [p.name, g.global_position.distance_to(h.out)])
		var hm: Dictionary = s.homes.filter(func(x: Dictionary) -> bool: return x.key == h.key)[0]
		var from: Vector3 = hm.out
		g.global_position = Vector3(from.x, G.world.height(from.x, from.z) + 0.3, from.z)
		var v: Vector3 = h.pos - g.global_position
		g.yaw = atan2(-v.x, -v.z)
		key(KEY_W, true)
		for k in 60:
			await wait(0.05)
			v = h.pos - g.global_position
			if Vector2(v.x, v.z).length() < 1.6: break
		key(KEY_W, false)
		ok(Vector2(v.x, v.z).length() < 2.0 and absf(v.y) < 2.4, "%s: walks up to the door (%.1f m left, %.1f up)" % [p.name, Vector2(v.x, v.z).length(), v.y])
		if id == 22: 
			G.world.weather = "clear"
			cam_at(h.out + (h.out - h.pos) * Vector3(1, 0, 1) * 5 + Vector3(4, 2.5, 0), h.pos)
			await wait(0.4)
			await shot("stilt")
	print("INFO done")
func t_slope() -> void: # houses on a slope: what is under the doorstep?
	await start("Human", "Soldier", 25)
	god_on()
	for id: int in [0, 7]:
		var p: Dictionary = G.world.places[id]
		await go(p.pos + Vector3(0, 0, p.rad * 0.2))
		await wait(1)
		var sp := G.player.get_world_3d().direct_space_state
		var n := 0
		for h: Dictionary in G.world.sites[id].spots:
			if h.get("kind", "") != "door": continue
			var dn := sp.intersect_ray(PhysicsRayQueryParameters3D.create(h.out + Vector3(0, 1, 0), h.out - Vector3(0, 9, 0), 1))
			var fl: float = dn.position.y if not dn.is_empty() else G.world.height(h.out.x, h.out.z)
			if h.out.y - fl > 1.0:
				n += 1
				print("INFO ", h.name, " kind ", h.itype, " out ", h.out, " floor ", fl, " ground ", G.world.height(h.out.x, h.out.z), " from centre ", h.out.distance_to(p.pos), " of ", p.rad)
				if n == 1:
					var f: Vector3 = (h.out - h.pos) * Vector3(1, 0, 1)
					cam_at(h.out + f * 5 + Vector3(f.z, 0, -f.x) * 3 + Vector3(0, 4, 0), h.pos)
					G.world.weather = "clear"
					await wait(0.5)
					await shot("slope%d" % id)
func _look_at(at: Vector3, from: Vector3, n: String, w := 0.6) -> void:  # stand there, let the land load, take a picture
	G.player.global_position = Vector3(from.x, maxf(G.world.height(from.x, from.z), 0) + 0.5, from.z)
	await G.world.settle(from)
	cam_at(from, at)
	await wait(w)
	await shot(n)
func t_flora() -> void:  # every kind of tree in a row, then again in autumn, winter
	await start("Human", "Soldier", 10)
	god_on()
	G.s.time = 11.0
	G.ui.hud.visible = false
	G.player.visible = false
	var c: Vector3 = G.world.places[3].pos
	await _look_at(c, c + Vector3(0, 60, 0), "fl_0", 0.1)
	var y := 150.0
	c.y += y
	var row := [[2, 16, 8, 17, 21, 25, 27, 5], [0, 1, 20, 19, 18, 6, 3, 4], [22, 26, 23, 24, 11, 13, 14, 7]]
	for i in 3:
		for j in 8:
			var m := MeshInstance3D.new()
			m.mesh = G.world.kinds[row[i][j]]
			var mt: ShaderMaterial = G.world.m_leaf.duplicate()
			mt.set_shader_parameter("near_lod", 9000.0)
			m.material_override = mt
			add_child(m)
			m.global_position = c + Vector3((j - 3.5) * [8.5, 8.5, 3.6][i], 0, i * 400)
	for s in 3:
		G.s.time = [11.0, 20.5, 30.5][s]
		G.world.snowy = [0.0, 0.0, 1.0][s]
		for i in 3:
			if s > 0 and i == 2: continue
			cam_at(c + Vector3(0, [5.0, 6.0, 2.4][i], i * 400 + [36.0, 40.0, 15.0][i]), c + Vector3(0, [4.6, 6.5, 0.8][i], i * 400))
			await wait(0.4)
			await shot("fl_%d_%d" % [s, i])
func t_wild() -> void:  # borders between lands, meeting streams, mountains, seasons
	await start("Human", "Soldier", 10)
	god_on()
	G.s.time = 11.0
	G.ui.hud.visible = false
	G.player.visible = false
	print("INFO load ", Time.get_ticks_msec(), " ms, mem ", OS.get_static_memory_usage() / 1048576, " MB, video ", Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576)
	var W := G.world
	var ends: Array = []
	for r: Array in W.data.rivers:  # where a stream ends in another
		var p := Vector3(r[-4], r[-3], r[-2])
		if p.y > 2.0 and ends.size() < 40: ends.append([p, r])
	print("INFO joins ", ends.size())
	for i in 3:
		var q: Array = ends[i * 9 + 1]
		var p: Vector3 = q[0]
		await _look_at(p, p + Vector3(26, 22, 26), "w_join%d" % i)
	var b := Vector3.ZERO  # a border between two lands
	var n := 0
	for i in range(-1800, 1800, 40):
		for z: float in [-300.0, 2600.0]:
			var a := W.region_at(Vector3(i * 4, 0, z))
			var e := W.region_at(Vector3(i * 4 + 160, 0, z))
			if a != e and n < 3 and W.height(i * 4, z) > 4:
				b = Vector3(i * 4 + 80, W.height(i * 4 + 80, z), z)
				await _look_at(b, b + Vector3(0, 95, 190), "w_border%d" % n)
				print("INFO border ", a, " ", e, " fps ", Engine.get_frames_per_second(), " draws ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), " tris ", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
				n += 1
	for i in 3:
		var pl: Dictionary = Quests.city([0, 9, 4][i])
		var from: Vector3 = pl.pos + Vector3(900, 0, 900).rotated(Vector3.UP, i)
		from.y = W.height(from.x, from.z) + 60
		await _look_at(pl.pos + Vector3(0, 100, 0), from, "w_mount%d" % i)
	for s in 4:
		G.s.time = [2.0 + 8, 12.0, 25.0 + 8 - 24 * 0, 34.0][s]
		G.s.time = [9.0, 12.0, 28.0 + 0.5, 39.0 - 5.5][s]
		W.snowy = 1.0 if s == 3 else 0.0
		await _look_at(b, b + Vector3(30, 12, 40), "w_season%d" % s)
func t_burg() -> void:  # the new towns from above and from the street, and the climb up a tower
	await start("Human", "Soldier", 30)
	god_on()
	G.s.time = 11.0
	G.ui.hud.visible = false
	var L: Array = [Quests.city(int(OS.get_environment("REG")) if OS.has_environment("REG") else 3), find("town", int(OS.get_environment("REG")) if OS.has_environment("REG") else 3), find("castle", int(OS.get_environment("REG")) if OS.has_environment("REG") else 3)]
	for i in 3:
		var p: Dictionary = L[i]
		var t := Time.get_ticks_msec()
		var b := Burg.frame(p, G.world.height(p.pos.x, p.pos.z))
		G.world.weather = "clear"
		G.player.visible = false
		await _look_at(b * Vector3(0, 0, 0), b * Vector3(p.rad * 0.2, p.rad * 0.75, p.rad * 1.15), "b%d_air" % i, 1.0)
		var st: Site = G.world.sites[p.id]
		print("INFO ", p.name, " ms ", Time.get_ticks_msec() - t, " homes ", st.homes.size(), " lights ", st.lights.size(), " fps ", Engine.get_frames_per_second(), " tris ", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME), " draws ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		var q := Burg.half(p)
		var gz := Burg._cut(st.plan.poly, Vector2(0, 1)) if st.plan else 50.0
		var V: Array = [[Vector3(q * 0.7, 2.0, q * 0.9), Vector3(-q * 0.3, 3.5, -q)], [Vector3(0.5, 2.0, q + 45), Vector3(0, 2.5, q)], [Vector3(q + 30, 2.0, 1.5), Vector3(q + 60, 2.6, -1)], [Vector3(q + 3.6, 1.9, q + 6), Vector3(q + 1, 2.2, q + 40)], [Vector3(4, 2.5, gz + 26), Vector3(0, 4, gz)], [Vector3(-3, 2.2, -q - 6), Vector3(0, 9, -q - 40)]]
		if i == 2: V = [[Vector3(6, 2.5, p.rad + 14), Vector3(0, 5, 0)], [Vector3(14, 2.2, 32), Vector3(-6, 6, -10)]]
		for k in V.size():
			G.player.global_position = b * V[k][0]
			cam_at(b * V[k][0], b * V[k][1])
			await wait(0.7)
			await shot("b%d_%d" % [i, k])
			if k < 3: print("INFO view fps ", Engine.get_frames_per_second(), " draws ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), " tris ", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
func t_climb() -> void:  # walk up the winding stair of towers in a city, a town and a castle, then out along the wall
	await start("Human", "Soldier", 30)
	god_on()
	G.s.time = 11.0
	for i in 3:
		var p: Dictionary = [Quests.city(3), find("town", 3), find("castle", 1)][i]
		await go(p.pos + Vector3(0, 0, 6))
		await wait(0.5)
		var st: Site = G.world.sites[p.id]
		print("INFO ", p.name, " towers ", st.towers.size())
		for a: Mob in G.actors.filter(func(m: Variant) -> bool: return m is Mob and m.npc.is_empty()): a.remove()
		for k in mini(3, st.towers.size()):
			var t: Array = st.towers[k]
			var x: Transform3D = t[2]
			G.player.global_position = t[0] + Vector3(0, 0.5, 0)
			G.player.velocity = Vector3.ZERO
			G.player.fly = false if "fly" in G.player else false
			await wait(0.3)
			var pts: Array = [x.origin.lerp(t[0], 0.4), t[1]]
			var n := int((t[6] - t[5]) / 0.35)
			for j in range(1, n + 2):
				var a: float = lerpf(t[5], t[6] + 0.5, j / float(n + 1))
				pts.append(x * (Vector3(sin(a), 0, cos(a)) * t[4] * 0.62))
			var stuck := 0
			for q: Vector3 in pts:
				var w := 0.0
				while Vector2(q.x - G.player.global_position.x, q.z - G.player.global_position.z).length() > 0.45 and w < 1.5:
					var v := q - G.player.global_position
					G.player.yaw = atan2(-v.x, -v.z)
					Input.action_press("fwd") if InputMap.has_action("fwd") else Input.action_press("forward")
					await get_tree().physics_frame
					w += 1.0 / 60
				if w >= 1.5: stuck += 1
			Input.action_release("fwd") if InputMap.has_action("fwd") else Input.action_release("forward")
			var up: float = G.player.global_position.y - x.origin.y
			ok(up > t[3] - 0.6, "tower %d of %s climbed: %.1f of %.1f, stuck %d" % [k, p.name, up, t[3], stuck])
			await shot("cl_%d_%d" % [i, k])
func pick_(t: String) -> bool:  # press the answer that begins like this
	if not G.ui.win: return false
	for b: Button in G.ui.win.find_children("*", "Button", true, false):
		if b.text.begins_with(t) or b.text.get_slice(".  ", 1).begins_with(t):
			b.pressed.emit()
			return true
	return false
func answers() -> Array:
	var o: Array = []
	if G.ui.win:
		for b: Button in G.ui.win.find_children("*", "Button", true, false): o.append(b.text)
	return o
func mobs(role: String, pl := -1) -> Array:
	return G.actors.filter(func(a: Variant) -> bool: return a is Mob and a.npc.get("role", "") == role and (pl < 0 or a.npc.place == pl))
func t_needy() -> void:  # people in trouble stand in the open; help one from the first word to the thanks
	await start("Human", "Soldier", 12)
	god_on()
	G.s.time = 10.0
	var rg := int(OS.get_environment("REG")) if OS.has_environment("REG") else 3
	var total := 0
	for p: Dictionary in G.world.places: total += Plight.count(p)
	print("INFO people in trouble in the whole world: ", total, "  kinds ", Plight.T.size())
	ok(total > 700, "very many people need help")
	var seen := 0
	for ty: String in ["town", "city", "castle"]:
		var p: Dictionary = Quests.city(rg) if ty == "city" else find(ty, rg)
		await go(Burg.arrive(p))
		await wait(1.5)
		var L := mobs("needy", p.id)
		ok(L.size() >= Plight.count(p) - 1, "%s: %d people ask for help" % [p.name, L.size()])
		for m: Mob in L:
			var f := -m.global_basis.z
			G.player.global_position = m.home + f * 6.0 + Vector3(0, 0.3, 0)
			G.ui.hud.visible = false
			cam_at(m.home + f * 5.4 + Vector3(0, 2.1, 0) + f.cross(Vector3.UP) * 1.2, m.home + Vector3(0, 0.9, 0))
			await wait(0.5)
			ok(m.global_position.distance_to(m.home) < 2.5 and absf(m.global_position.y - G.world.height(m.home.x, m.home.z)) < 1.5, "%s stands there (%s)" % [m.nm, Plight.T[m.npc.i][1]])
			if seen < 15:
				await shot("needy%d" % seen)
				seen += 1
		if ty == "town":
			G.ui.hud.visible = true
			G.player.cam.current = true
			var m: Mob = L[0]
			G.player.global_position = m.home - m.global_basis.z * 20.0 + Vector3(0, 0.5, 0)
			var v := m.home - G.player.global_position
			G.player.yaw = atan2(-v.x, -v.z)
			await wait(1.5)
			await shot("needy_mark")
			for a: Mob in L:
				if String(Plight.T[a.npc.i][7]) in ["letter", "ore", "petal", "hide", "glowcap", "venom", "silk", "bonedust", "wolf", "spider", "bear", "boar", "skeleton", "goblin"]: m = a
			G.ui.talk(m)
			await wait(0.4)
			await shot("needy_talk")
			ok(pick_("What happened"), "ask what happened")
			await wait(0.2)
			ok(pick_("I will do it"), "take the work")
			await wait(0.2)
			var id: String = m.npc.job
			ok(G.s.q.has(id), "the work is in the journal: " + str(G.s.q.get(id, {}).get("n")))
			var n := 0
			while G.s.q.has(id) and Quests.cur(G.s.q[id]).t != "talk" and n < 5:
				n += 1
				var s := Quests.cur(G.s.q[id])
				if s.t in ["have"]: G.game.give(Items.stack(s.item, s.n), true)
				elif s.t == "goto": Quests.advance(G.s.q[id])
				elif s.t in ["kill", "fetch"]:
					for i in int(s.n):
						if G.s.q.has(id) and Quests.cur(G.s.q[id]) == s:
							var w := Mob.make(s.mob if s.has("mob") else s.mobs[0], 1, G.player.global_position + Vector3(3, 0.3, 0))
							G.game.add_child(w)
							await wait(0.05)
							w.take(9999, "phys", G.player, {"nob": true})
				await wait(0.8)
			ok(G.s.q.has(id) and Quests.cur(G.s.q[id]).t == "talk", "done, now go back and tell them")
			var gold: int = G.s.gold
			G.ui.talk(m)
			await wait(0.3)
			await shot("needy_thanks")
			for i in 4:
				if not G.s.q.has(id): break
				if not pick_("I understand"): pick_("Continue")
				await wait(0.2)
			ok(G.s.done.has(id) and G.s.gold > gold, "thanked and paid %d" % (G.s.gold - gold))
			G.ui.talk(m)
			await wait(0.2)
			ok(not pick_("What happened"), "and they do not ask twice")
			G.ui.close()
			ok(Plight.round_(p.id, m.npc.k) == -1, "nobody new today")
			G.s.time += 26.0
			ok(Plight.round_(p.id, m.npc.k) == 1, "tomorrow somebody else")
			G.s.time -= 26.0
func t_spar() -> void:  # ask a guard for a friendly fight: win one, lose one, nobody dies, no crime
	await start("Human", "Soldier", 8)
	G.s.time = 11.0
	var p: Dictionary = Quests.city(3)
	await go(Burg.arrive(p))
	await wait(1.0)
	var L := mobs("guard", p.id)
	ok(L.size() > 0, "guards: %d" % L.size())
	var m: Mob = L[0]
	for i in 2:
		m = L[i]
		G.player.global_position = m.global_position - m.global_basis.z * 2.5 + Vector3(0, 0.4, 0)
		await wait(0.4)
		G.ui.talk(m)
		await wait(0.4)
		if i == 0: await shot("spar_talk")
		ok(pick_("Fancy a friendly"), "ask for a friendly fight")
		await wait(0.3)
		if i == 0: await shot("spar_ask")
		ok(pick_("A fair fight"), "a fair fight")
		var was := G.player.hp
		await wait(3.4)
		ok(G.game.rival == m and m.foe == G.player, "the guard comes for you")
		if i == 0:
			G.player.hp = G.player.mhp
			for k in 60:
				if G.game.rival == null: break
				var v := m.global_position - G.player.global_position
				G.player.yaw = atan2(-v.x, -v.z)
				if v.length() > 2.0: G.player.global_position += v.normalized() * (v.length() - 1.8)
				if G.player.hp < G.player.mhp * 0.4: G.player.hp = G.player.mhp
				await tapa("attack", 0.08)
				await wait(0.35)
				if k == 3: await shot("spar_fight")
			ok(G.game.rival == null and not m.dead, "you win, the guard lives")
			ok(G.s.flags.has("spar%s_1" % m.npc.id), "and there is a prize")
		else:
			for k in 160:
				if G.game.rival == null: break
				G.player.hp = minf(G.player.hp, G.player.mhp * 0.5)
				await wait(0.25)
			ok(G.game.rival == null and not G.player.dead and G.player.hp > was * 0.3, "you lose, and live")
			await shot("spar_lost")
		await wait(1.0)
		ok(G.s.bounty == 0, "no crime")
		ok(m.foe == null and not m.has_meta("spar") and m.hp > 0, "friends again")
func t_cart() -> void:  # horses to buy, wagons to ride
	await start("Human", "Soldier", 8)
	god_on()
	G.s.time = 11.0
	G.s.gold = 2000
	for ty: String in ["town", "city", "castle"]:
		var p: Dictionary = Quests.city(3) if ty == "city" else find(ty, 3)
		await go(Burg.arrive(p))
		await wait(1.5)
		var D := mobs("driver", p.id)
		var O := mobs("ostler", p.id)
		ok(D.size() == 1 and O.size() == 1, "%s has a driver and a horse dealer (%d %d)" % [p.name, D.size(), O.size()])
		if D.is_empty() or O.is_empty(): continue
		var d: Mob = D[0]
		var h: Mob = O[0]
		G.ui.hud.visible = false
		for q: Array in [[h, "horse"], [d, "wagon"]]:
			var a: Mob = q[0]
			G.player.global_position = a.global_position - a.global_basis.z * 3 + Vector3(0, 0.3, 0)
			cam_at(a.home - a.global_basis.z * 7.5 + Vector3(0, 2.6, 0) + a.global_basis.x * 2, a.home + Vector3(0, 1.0, 0))
			await wait(0.7)
			await shot("cart_%s_%s" % [ty, q[1]])
		G.ui.hud.visible = true
		G.player.cam.current = true
		if ty == "town":
			G.ui.talk(h)
			await wait(0.3)
			ok(pick_("Show me your horses"), "see the horses")
			await wait(0.3)
			await shot("cart_shop")
			ok(pick_("Bay horse") and "bay" in G.s.mounts, "buy one")
			G.ui.close()
			G.player.global_position = d.global_position + Vector3(4, 0.5, 6)
			await wait(0.3)
			G.player.ride()
			await wait(0.6)
			ok(G.player.mount != null, "ride it")
			await shot("cart_ride")
		var from := G.player.global_position
		G.ui.talk(d)
		await wait(0.3)
		ok(pick_("Take me somewhere"), "ask for a ride")
		await wait(0.3)
		if ty == "town": await shot("cart_list")
		var A := answers()
		var to := ""
		for t: String in A:
			if t.ends_with("gold"):
				to = t
				break
		ok(to != "" and pick_(to), "choose " + to)
		await wait(4.0)
		ok(G.player.cart != null, "sitting on the wagon")
		print("INFO rolled ", from.distance_to(G.player.global_position), " fps ", Engine.get_frames_per_second())
		await shot("cart_go_" + ty)
		if ty != "town":
			await wait(4.0)
			await shot("cart_go2_" + ty)
			await tapa("interact")
		var n := 0
		while (G.player.cart != null or G.game.loading) and n < 160:
			n += 1
			await wait(0.2)
		ok(G.player.cart == null and not G.player.rig.sit, "arrived")
		var near := 1e9
		for q: Dictionary in G.world.places:
			if to.begins_with(q.name): near = minf(near, q.pos.distance_to(G.player.global_position) - q.rad)
		ok(near < 40, "at the right place, %d m from it" % near)
func t_learn() -> void:  # the first level, played with the keys like a new player would
	Learn.skip = false
	await start("Human", "Soldier", 1)
	var p := G.player
	await wait(1.0)
	ok(G.s.q.has("learn") and not G.s.q.has("main0"), "the first level begins")
	ok(is_instance_valid(Learn.bram), "Bram is there")
	await shot("learn_0")
	G.ui.talk(Learn.bram)
	await wait(0.4)
	await shot("learn_talk")
	ok(pick_("Who are you"), "who are you")
	await wait(0.2)
	ok(pick_("Yes. Show me"), "teach me")
	for k: String in Learn.ORDER:
		var n := 0
		await wait(0.5)
		if not Learn.now() == k:
			ok(false, "expected %s, is at %s" % [k, Learn.now()])
			break
		if k in ["look", "walk", "dog", "hit", "block", "foe"]:
			if k in ["hit", "foe", "dog"]:
				var v := Learn.up(Learn.AT.straw if k == "hit" else Learn.AT[k]) - p.global_position
				p.yaw = atan2(-v.x, -v.z)
				await wait(0.3)
			await shot("learn_" + k)
		if k in ["foe"] and OS.has_environment("SLOW"): await wait(3)
		while Learn.now() == k and n < 60:
			n += 1
			match k:
				"look": p.yaw += 0.35
				"walk", "run":
					Input.action_press("fwd")
					if k == "run": Input.action_press("sprint")
				"jump": await tapa("jump")
				"view":
					await tapa("view")
					await wait(0.3)
				"dog":
					var to := Learn.up(Learn.AT.dog)
					var v := to - p.global_position
					p.yaw = atan2(-v.x, -v.z)
					if v.length() > 2.6: Input.action_press("fwd")
					else:
						Input.action_release("fwd")
						p.pitch = -0.5
						await wait(0.4)
						if n > 3: await shot("learn_dog2")
						await tapa("interact")
				"hit", "heavy":
					var to := Learn.up(Learn.AT.straw)
					var v := to - p.global_position
					p.yaw = atan2(-v.x, -v.z)
					p.pitch = -0.1
					if v.length() > 2.2:
						Input.action_press("fwd")
					else:
						Input.action_release("fwd")
						await tapa("attack", 0.08 if k == "hit" else 0.8)
						await wait(0.5)
				"block": Input.action_press("block")
				"dodge": await tapa("dodge")
				"cast": await tapa("cast")
				"foe":
					for a in G.actors:
						if a is Mob and a.has_meta("looter") and not a.dead:
							var v: Vector3 = a.global_position - p.global_position
							p.yaw = atan2(-v.x, -v.z)
							await tapa("attack", 0.07)
							await wait(0.3)
				"flask": await tapa("flask1")
				"inv": await tap(KEY_I)
				"map": await tap(KEY_M)
			await wait(0.2)
		for a: String in ["fwd", "sprint", "block"]: if k != "walk" or a != "fwd": Input.action_release(a)
		if Learn.now() == k: print("INFO stuck at ", p.global_position - Learn.home(), " a ", Learn.a, " b ", Learn.b, " straw ", p.global_position.distance_to(Learn.up(Learn.AT.straw)), " open ", G.ui.open_win, " foe ", G.game.fight_t)
		ok(Learn.now() != k, "learned: " + k)
		if G.ui.open_win:
			await shot("learn_" + k)
			G.ui.close()
	await wait(0.6)
	G.player.global_position = Learn.bram.global_position + Vector3(1.5, 0.3, 1.5)
	await wait(0.5)
	await shot("learn_end")
	G.ui.talk(Learn.bram)
	for i in 5:
		await wait(0.3)
		if not G.s.q.has("learn"): break
		if not pick_("Continue"): pick_("I understand")
	ok(G.s.done.has("learn") and G.s.q.has("main0"), "the lesson is over, the story begins")
	await wait(1.0)
	await shot("learn_story")
func t_luck() -> void:  # the first Surprise me gives the armour of a guard, once
	while G.ui == null or G.world.places.is_empty(): await wait(0.2)
	await wait(1.0)
	G.cfg.erase("surprised")
	G.ui.cc = {}
	Create.open(G.ui)
	await wait(0.5)
	ok(pick_("Surprise me"), "press it")
	await wait(0.8)
	ok(G.ui.cc.get("guard", false), "guard armour")
	await shot("luck1")
	var c: Dictionary = G.ui.cc.duplicate(true)
	pick_("Surprise me")
	await wait(0.5)
	ok(not G.ui.cc.get("guard", false), "never again")
	await shot("luck2")
	for i in 5: pick_("Surprise me")
	ok(not G.ui.cc.get("guard", false), "really never again")
	G.ui.cc = c
	G.ui.begin()
	var t := 0
	while (not G.game.playing or G.game.loading) and t < 200:
		t += 1
		await wait(0.1)
	await wait(1.0)
	var on: Array = G.s.equip.keys()
	print("INFO wears ", on, " armour ", G.player.armor)
	ok(on.has("head") and on.has("chest") and on.has("shield") and on.has("weapon"), "dressed like a guard in the game")
	ok(not on.has("off"), "one sword, one shield")
	G.ui.close()
	G.player.yaw += PI
	await wait(1.0)
	await shot("luck3")
func t_lands() -> void:  # one land: its city, a town, a castle and the people of each, seen from the street
	await start("Human", "Soldier", 30)
	god_on()
	G.s.time = 11.0
	G.ui.hud.visible = false
	var rg := int(OS.get_environment("REG"))
	var L: Array = [Quests.city(rg), find("town", rg), find("castle", rg)]
	for i in 3:
		var p: Dictionary = L[i]
		if p.is_empty() or p.region != rg:
			print("INFO none of kind ", i, " in ", rg)
			continue
		if p.sub == "under":
			print("INFO city below ground ", p.name)
			continue
		var b := Burg.frame(p, G.world.height(p.pos.x, p.pos.z))
		G.world.weather = "clear"
		await _look_at(b * Vector3.ZERO, b * Vector3(p.rad * 0.2, p.rad * 0.7, p.rad * 1.1), "r%d_%d_air" % [rg, i], 1.0)
		var q := Burg.half(p)
		var V: Array = [Vector3(q * 0.7, 2.0, q * 0.9), Vector3(-q * 0.3, 3.5, -q)] if i < 2 else [Vector3(6, 2.5, p.rad + 14), Vector3(0, 5, 0)]
		G.player.global_position = b * V[0]
		cam_at(b * V[0], b * V[1])
		await wait(0.9)
		await shot("r%d_%d" % [rg, i])
		var nd := mobs("needy", p.id)
		print("INFO ", p.name, " needy ", nd.size(), " driver ", mobs("driver", p.id).size(), " ostler ", mobs("ostler", p.id).size(), " homes ", G.world.sites[p.id].homes.size(), " fps ", Engine.get_frames_per_second())
		if not nd.is_empty():
			var m: Mob = nd[(rg + i) % nd.size()]
			var f := -m.global_basis.z
			cam_at(m.home + f * 6 + Vector3(0, 2.0, 0), m.home + Vector3(0, 1.0, 0))
			await wait(0.5)
			await shot("r%d_%d_n" % [rg, i])
func t_mill() -> void:  # the mills turn, and winter comes to every land
	await start("Human", "Soldier", 30)
	god_on()
	G.ui.hud.visible = false
	G.s.time = 11.0
	var done_ := false
	for p: Dictionary in G.world.places:
		if p.type not in ["town", "city"] or p.sub == "under" or done_: continue
		await go(Burg.arrive(p))
		var st: Site = G.world.sites[p.id]
		if st.sails.is_empty(): continue
		done_ = true
		var x: Transform3D = st.sails[0][0]
		var c := x.origin
		cam_at(c + x.basis.z.normalized() * 20 + Vector3(4, -2, 0), c - Vector3(0, 2, 0))
		await wait(1.0)
		await shot("mill0")
		var im := get_viewport().get_texture().get_image()
		await wait(1.3)
		await shot("mill1")
		var im2 := get_viewport().get_texture().get_image()
		var df := 0
		for i in 40:
			for j in 40:
				var q := Vector2i(440 + i * 10, 80 + j * 10)
				if absf(im.get_pixelv(q).get_luminance() - im2.get_pixelv(q).get_luminance()) > 0.15: df += 1
		print("INFO points of the picture that moved: ", df)
		ok(df > 20, "the mill of %s turns" % p.name)
	ok(done_, "a mill was found")
	for rg in ([] if OS.has_environment("MILL") else [0, 1, 2, 3, 4, 5, 7, 8, 9]):
		var p := find("town", rg)
		G.s.time = 35.0  # the middle of winter
		await go(p.pos + Vector3(p.rad + 26, 0, 14), -PI / 2)
		await wait(5.0)
		var w: float = G.world.get("snow") if G.world.get("snow") != null else -1.0
		G.player.cam.current = true
		print("INFO winter in ", G.REG[rg], " snow ", w, " weather ", G.world.weather)
		await shot("winter%d" % rg)
func t_foot() -> void:  # what stands at the foot of the ramps
	await start("Human", "Soldier", 30)
	god_on()
	G.s.time = 11.0
	G.ui.hud.visible = false
	var p: Dictionary = G.world.places[int(OS.get_environment("ID"))]
	await go(Burg.arrive(p))
	await wait(2)
	var st: Site = G.world.sites[p.id]
	var sp := G.player.get_world_3d().direct_space_state
	var k := 0
	for h: Dictionary in st.homes + st.spots.filter(func(x: Dictionary) -> bool: return x.get("kind", "") == "door" and x.has("out")):
		var q := PhysicsShapeQueryParameters3D.new()
		var cap := CapsuleShape3D.new()
		cap.radius = 0.32
		cap.height = 1.5
		q.shape = cap
		q.collision_mask = 1
		var dn := sp.intersect_ray(PhysicsRayQueryParameters3D.create(h.out + Vector3(0, 1.0, 0), h.out - Vector3(0, 5, 0), 1))
		q.transform.origin = Vector3(h.out.x, maxf(dn.position.y if dn else -99.0, h.out.y - 0.4) + 1.15, h.out.z)
		var hit := sp.intersect_shape(q, 4)
		if hit.is_empty(): continue
		var r := sp.intersect_ray(PhysicsRayQueryParameters3D.create(h.out + Vector3(0, 6, 0), h.out - Vector3(0, 4, 0), 1))
		print("INFO ", h.name, " out ", h.out - p.pos, " ground ", G.world.height(h.out.x, h.out.z) - p.pos.y, " first solid from above ", r.position.y - p.pos.y if r else -99.0, " hits ", hit.map(func(x: Dictionary) -> String: return str(x.collider)))
		if k < 6:
			var d: Vector3 = (p.pos - h.out).normalized()
			cam_at(h.out + d * 5 + Vector3(0, 9, 0), h.out)
			await wait(0.5)
			await shot("foot%d" % k)
			k += 1
func t_v6() -> void:  # audio page, new keys, waypoints, flying up and down
	await wait(1.5)
	for i in 4:
		await shot("title%d" % i)
		await wait(2.4)
	G.ui.settings(G.ui.main_menu)
	await wait(0.8)
	await shot("set")
	G.ui.audio(G.ui.main_menu)
	await wait(0.8)
	await shot("audio")
	for a: Array in Snd.MIX:
		if a.size() < 2: continue
		if a[3] != "": ok(G.snd.st.has(a[3]) or G.snd.st.has(a[3] + "0") or a[3] == "blades", "a sound to try for " + a[0])
	var left: Array = G.snd.st.keys().filter(func(n: String) -> bool: return not n.begins_with("mus_") and not G.snd.amb.has(n) and not Snd.KIND.values().any(func(l: Array) -> bool: return l.any(func(s: String) -> bool: return n.begins_with(s))))
	print("INFO sounds without a slider of their own ", left)
	ok(G.snd.amb.keys().all(func(n: String) -> bool: return Snd.AMB.has(n)), "every nature sound has a slider")
	var old: float = G.cfg.get("a_step", 1.0)
	G.cfg.a_step = 0.0
	var i0: int = G.snd.i2
	G.sfx("step_stone")
	ok(G.snd.i2 == i0, "a muted kind stays silent")
	G.cfg.a_step = old
	await start("Human", "Soldier", 20)
	god_on()
	G.s.time = 11.0
	var p := G.player
	p.hp = p.mhp * 0.4
	var f0: int = G.s.flask[0]
	await tap(KEY_V)
	await wait(1.5)
	ok(G.s.flask[0] == f0 - 1, "V drinks the red flask")
	p.mp = 1
	var f1: int = G.s.flask[1]
	await tap(KEY_B)
	await wait(1.5)
	ok(G.s.flask[1] == f1 - 1, "B drinks the blue flask")
	G.ui.open_tab("map")
	await wait(1.2)
	await shot("map_all")
	var c: Dictionary = G.world.places.filter(func(q: Dictionary) -> bool: return q.type == "town" and q.sub != "under")[4]
	G.ui.place_menu(c)
	await wait(0.6)
	await shot("place_new")
	G.s.disc[str(c.id)] = 1
	G.ui.place_menu(c)
	await wait(0.6)
	await shot("place_been")
	ok(push("Set a waypoint"), "the button is there")
	ok(G.s.get("wp") != null, "the waypoint is set")
	await wait(0.6)
	p.yaw = atan2(-(G.s.wp.x - p.global_position.x), -(G.s.wp.z - p.global_position.z))
	await wait(0.6)
	await shot("way")
	G.ui.open_tab("map")
	await wait(1.0)
	await shot("map_way")
	G.ui.place_menu(c)
	await wait(0.4)
	ok(push("Travel there now"), "the travel button is there")
	await wait(4)
	ok(p.global_position.distance_to(c.pos) < c.rad + 120, "we travelled there")
	ok(G.s.get("wp") == null, "the waypoint is gone on arrival")
	await tapa("jump")
	await tapa("jump")
	await wait(1.0)
	await shot("soar0")
	var y := p.global_position.y
	Input.action_press("jump")
	await wait(1.5)
	Input.action_release("jump")
	ok(p.global_position.y > y + 6, "Space rises")
	Input.action_press("fwd")
	Input.action_press("right")
	await wait(1.2)
	await shot("soar1")
	Input.action_release("fwd")
	Input.action_release("right")
	y = p.global_position.y
	Input.action_press("sneak")
	await wait(0.8)
	Input.action_release("sneak")
	ok(p.global_position.y < y - 3, "Ctrl sinks")
func push(t: String) -> bool:
	for b: Button in G.ui.win.find_children("*", "Button", true, false):
		if b.text == t:
			b.pressed.emit()
			return true
	return false
func t_river() -> void:  # does every river run downhill, in its bed, to a place where water belongs?
	while G.world == null or not G.world.is_node_ready(): await wait(0.1)
	var W := G.world
	var R: Array = W.data.rivers
	var up := 0
	var dry := 0
	var fly := 0
	var n_ := 0
	var bad_end := []
	var bad_top := 0
	for k in R.size():
		var r: Array = R[k]
		var n := r.size() / 4
		var worst := Vector3.ZERO
		var wv := 0.0
		for i in n:
			var p := Vector3(r[i * 4], r[i * 4 + 1], r[i * 4 + 2])
			var w: float = r[i * 4 + 3]
			n_ += 1
			if i > 0 and p.y > r[i * 4 - 3] + 0.02: up += 1
			if W.height(p.x, p.z) > p.y - 0.05: dry += 1
			var a := maxi(i - 1, 0)
			var b := mini(i + 1, n - 1)
			var d := Vector2(r[b * 4] - r[a * 4], r[b * 4 + 2] - r[a * 4 + 2]).normalized()
			for s: float in [-1.0, 1.0]:  # the edge of the water must touch ground
				var q := Vector2(p.x, p.z) + Vector2(-d.y, d.x) * (w + 1.6) * s
				var gap := p.y - W.height(q.x, q.y)
				if gap > 0.15 and p.y > 0.5: fly += 1
				if gap > wv:
					wv = gap
					worst = p
		var e := Vector3(r[n * 4 - 4], r[n * 4 - 3], r[n * 4 - 2])
		var fine := e.y <= 0.6
		for j in R.size():
			if j == k or fine: continue
			var o: Array = R[j]
			for i in o.size() / 4:
				if Vector2(o[i * 4] - e.x, o[i * 4 + 2] - e.z).length() < o[i * 4 + 3] + 9 and absf(o[i * 4 + 1] - e.y) < 1.5:
					fine = true
					break
		if not fine: bad_end.append([k, e])
		if wv > 3.0: print("INFO river %d points %d top %.1f end %.1f widest gap %.1f at %s" % [k, n, r[1], e.y, wv, worst])
	print("INFO rivers ", R.size(), " points ", n_, " uphill ", up, " dry ", dry, " edges in the air ", fly, " bad ends ", bad_end)
func t_wet() -> void:
	await start("Human", "Soldier", 20)
	god_on()
	G.s.time = 11.0
	G.ui.hud.visible = false
	var R: Array = G.world.data.rivers
	var L: Array = [[28, 780, 26], [83, 60, 24], [20, 500, 16], [1, 300, 14], [33, 566, 22], [34, 40, 22], [50, 200, 12], [63, 100, 12], [57, 340, 30], [46, 30, 24], [3, 200, 14], [72, 100, 20]]
	for k in L.size():
		var r: Array = R[L[k][0]]
		var i := mini(L[k][1], r.size() / 4 - 4)
		var p := Vector3(r[i * 4], r[i * 4 + 1], r[i * 4 + 2])
		var b := mini(i + 3, r.size() / 4 - 1)
		var d := Vector3(r[b * 4] - p.x, 0, r[b * 4 + 2] - p.z).normalized()
		await go(p + Vector3(-d.z, 0, d.x) * (r[i * 4 + 3] + 8))
		var f: float = L[k][2]
		var c := p + d * f + Vector3(-d.z, 0, d.x) * f * 0.45
		c.y = maxf(G.world.height(c.x, c.z), p.y - 6) + f * 0.4
		cam_at(c, p)
		await wait(0.9)
		await shot("wa%d" % k)
func t_inky() -> void:  # the same places plain, with ink, with traced light, and with both
	await start("Human", "Soldier", 20)
	god_on()
	G.s.time = 10.0
	G.ui.hud.visible = false
	var P: Array = []
	for t in ["town", "city", "castle", "camp"]:
		for q: Dictionary in G.world.places:
			if q.type == t:
				P.append(Vector3(q.x, 0, q.z))
				break
	P = P.slice(0, 3)
	for k in P.size():
		var p: Vector3 = P[k]
		p.y = G.world.height(p.x, p.z)
		await go(p + Vector3(14, 1, 14))
		var c := p + Vector3(34, 9, 34)
		c.y = maxf(c.y, G.world.height(c.x, c.z) + 5)
		if k == 0:
			c = G.player.global_position + Vector3(2.2, 2.1, 2.6)
			p = G.player.global_position - Vector3(0, 2.8, 0)
		cam_at(c, p + Vector3(0, 4, 0))
		await wait(3)
		for m in 4:
			G.cfg.ink = m % 2 == 1
			G.cfg.rays = m >= 2
			G.world.set_quality()
			await wait(4.0 if m >= 2 else 1.5)
			await shot("lk%d_%d" % [k, m])
func t_deep() -> void:  # stairs, walls, paving, yards and rooms from close by
	await start("Human", "Soldier", 20)
	god_on()
	G.s.time = 10.0
	G.ui.hud.visible = false
	var n := 0
	for t in ["city", "castle", "town"]:
		for q: Dictionary in G.world.places:
			if q.type == t and q.region != 0:
				Burg.seen.clear()
				var p := Vector3(q.x, 0, q.z) if q.has("x") else q.pos as Vector3
				p.y = G.world.height(p.x, p.z)
				await go(p + Vector3(14, 1, 14))
				await wait(4)
				if Burg.seen.size() > 0:
					var e: Array = Burg.seen[0]
					for z: Array in Burg.seen:
						if z[0].distance_to(G.player.global_position) < e[0].distance_to(G.player.global_position): e = z
					cam_at(e[0] + e[2] * 5 + (e[0] - e[1]).normalized() * 3 + Vector3(0, 2.2, 0), e[1])
					await wait(1)
					await shot("dp%d_stair" % n)
				cam_at(G.player.global_position + Vector3(5, 1.7, 5), G.player.global_position + Vector3(-6, 1.0, -8))
				await wait(1)
				await shot("dp%d_low" % n)
				var c := p + Vector3(30, 14, 34)
				cam_at(c, p)
				await wait(1)
				await shot("dp%d_top" % n)
				if t == "town":
					for k: String in ["home", "smith"]:
						for sp: Dictionary in G.world.sites[q.id].spots if G.world.get("sites") is Dictionary and G.world.sites.has(q.id) else []:
							if sp.get("kind", "") == "door" and sp.get("itype", "") == k:
								var a: Vector3 = sp.pos
								var o: Vector3 = sp.out
								cam_at(o + (o - a).normalized() * 3 + Vector3(1.5, 0.5, 0), a)
								await wait(0.8)
								await shot("dp_" + k)
								break
				n += 1
				break
func t_ways() -> void:  # one of every kind of place between the towns, the giants, and people on the move
	await start("Human", "Soldier", 20)
	god_on()
	G.s.time = 10.0
	G.ui.hud.visible = false
	for k: String in ["farm", "flock", "wood", "camp", "pedlar", "watch", "giantcamp"]:
		var L: Array = G.world.places.filter(func(q: Dictionary) -> bool: return (q.sub == k and q.type == "rest" or q.type == k and k == "giantcamp") and q.region in [3, 5, 8])
		var p: Dictionary = L[3 % L.size()]
		await go(p.pos + Vector3(24, 2, 24))
		await wait(2.5)
		var b := Transform3D(Basis(Vector3.UP, p.a), p.pos)
		var st: Site = G.world.sites.get(p.id)
		ok(st != null and st.actors.size() > 0, "%s: %s has people (%d) and beasts (%d)" % [k, p.name, st.actors.size() if st else -1, st.beasts.size() if st else -1])
		var c := b * Vector3(8, 5.5, 17)
		c.y = maxf(c.y, G.world.height(c.x, c.z) + 2.0)
		cam_at(c, b * Vector3(0, 1.4, 0))
		await wait(1.2)
		await shot("wy_" + k)
	for i in 14: Wayside.walkers()
	await wait(2)
	var n := 0
	for m: Variant in G.game.wilds:
		if is_instance_valid(m) and m.npc.has("go"):
			n += 1
			var a: Vector3 = m.global_position
			if n == 1:
				cam_at(a + Vector3(sin(m.npc.go), 0.35, cos(m.npc.go)) * 6.5 + Vector3(1.5, 0, 0), a + Vector3(0, 1.1, 0))
				await wait(0.4)
				await shot("wy_walk")
			await wait(2)
			ok(is_instance_valid(m) and m.global_position.distance_to(a) > 1.2, "%s walks on" % m.nm)
	ok(n > 0, "%d people on the road" % n)
func t_rooms() -> void:  # how the insides look with the ink, the worn walls and the new depth
	await start("Human", "Soldier", 20)
	god_on()
	G.ui.hud.visible = false
	var i := 0
	for e: Array in [["home", 3], ["tavern", 3], ["smith", 3], ["crypt", 4], ["ice", 0], ["fort", 3]]:
		await G.game.enter({"itype": e[0], "key": "qa_%d" % i, "name": "Test", "lv": 5, "out": G.player.global_position, "yaw": 0.0, "region": e[1], "who": "bandit"})
		await wait(1.2)
		await shot("rm%d" % i)
		await G.game.leave()
		await wait(0.6)
		i += 1
func t_pace() -> void:  # how long a picture takes in the busiest places
	await start("Human", "Soldier", 20)
	god_on()
	G.s.time = 11.0
	var vp := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	var L: Array = []
	for t in [["city", 3], ["city", 1], ["city", 6], ["town", 3], ["castle", 4], ["rest", 3]]:
		for q: Dictionary in G.world.places:
			if q.type == t[0] and q.region == t[1] and q.sub != "under":
				L.append(q)
				break
	for q: Dictionary in L:
		await go(q.pos + Vector3(6, 1, 10))
		await wait(4)
		for m in 2:
			G.cfg.ink = m == 0
			G.world.set_quality()
			await wait(1)
			var g := 0.0
			var c := 0.0
			var f := Engine.get_frames_drawn()
			var t0 := Time.get_ticks_msec()
			var worst := 0
			for i in 90:
				var a := Time.get_ticks_msec()
				G.player.yaw += 0.07
				await get_tree().process_frame
				worst = maxi(worst, Time.get_ticks_msec() - a)
				g += RenderingServer.viewport_get_measured_render_time_gpu(vp)
				c += RenderingServer.viewport_get_measured_render_time_cpu(vp)
			print("INFO %s %s  %.0f fps  gpu %.1f ms  cpu %.1f ms  worst %d ms  tris %d" % [q.name, "ink" if m == 0 else "plain", (Engine.get_frames_drawn() - f) * 1000.0 / (Time.get_ticks_msec() - t0), g / 90, c / 90, worst, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
func t_mouth() -> void:  # the doors into the deep, from close by
	await start("Human", "Soldier", 20)
	god_on()
	G.s.time = 11.0
	G.ui.hud.visible = false
	var seen_ := {}
	for p: Dictionary in G.world.places:
		if p.type != "dungeon" and p.type != "cave": continue
		if seen_.has(p.sub): continue
		seen_[p.sub] = 1
		await go(p.pos + Vector3(18, 2, 18))
		await wait(1.6)
		var st: Site = G.world.sites.get(p.id)
		if st == null or st.spots.is_empty(): continue
		var h: Dictionary = st.spots[0]
		for x: Dictionary in st.spots: if x.get("kind", "") == "door": h = x
		var o: Vector3 = h.out
		var d := (o - h.pos as Vector3) * Vector3(1, 0, 1)
		cam_at(h.pos + d.normalized() * 15 + d.normalized().cross(Vector3.UP) * 8 + Vector3(0, 4.5, 0), h.pos + Vector3(0, 1.5, 0))
		await wait(0.5)
		await shot("mo_" + str(p.sub))
		print("INFO mouth ", p.sub, " ", p.name)
func t_film() -> void: await load("res://film.gd").new().run(self)  # the trailer
func t_looks() -> void: await load("res://looks.gd").new().run(self)  # before and after
func t_sets() -> void:  # every graphics set in a busy square, in a wood and in a fight; and the settings page
	await start("Human", "Soldier", 20)
	god_on()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	G.s.time = 10.0
	var L: Array = []
	for t in [["city", 3], ["wood", 1], ["rest", 3]]:
		for q: Dictionary in G.world.places:
			if (q.type == t[0] or q.sub == t[0]) and q.region == t[1] and q.sub != "under":
				L.append(q)
				break
	var only := OS.get_environment("PICK").split(",", false)
	for i in L.size():
		await go(L[i].pos + Vector3(6, 1, 10))
		await wait(3)
		for n in 5:
			if not only.is_empty() and not str(n) in only: continue
			Look.preset(n)
			G.cfg.dyn = 0
			G.world.set_quality()
			await wait(1.2)
			if i == 2:
				for k in 3: Magic.blast(G.player, G.player.global_position + Vector3(k * 3 - 3, 0.6, -5), 3.0, 1.0, ["fire", "frost", "shock"][k], Color(1, 0.5, 0.2))
			var t0 := Time.get_ticks_usec()
			var worst := 0
			var a := t0
			for k in 60:
				await get_tree().process_frame
				var b := Time.get_ticks_usec()
				worst = maxi(worst, b - a)
				a = b
			print("INFO %s %s: %d pictures a second, slowest %d ms" % [L[i].type, Look.SETS[n], 60e6 / (Time.get_ticks_usec() - t0), worst / 1000])
			if i < 2 and n in [0, 2, 4]: await shot("set_%d_%d" % [i, n])
	Look.preset(2)
	G.world.set_quality()
	G.ui.graphics(func() -> void: G.ui.close())
	await wait(0.6)
	await shot("set_page")
func t_cost() -> void:  # what every switch costs, in milliseconds of the graphics card and of the processor
	await start("Human", "Soldier", 20)
	god_on()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	G.s.time = 11.0
	var vp := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	for t in [["city", 3], ["rest", 1]]:
		for q: Dictionary in G.world.places:
			if q.type == t[0] and q.region == t[1] and q.sub != "under":
				await go(q.pos + Vector3(6, 1, 10))
				break
		await wait(5)
		for k in ["", "shad", "people", ""]:
			Look.preset(2)
			G.cfg.dyn = 0
			if Look.KEYS.has(k): G.cfg[k] = 0
			G.world.set_quality()
			if k == "hide": for n: String in G.world.lawn: G.world.lawn[n].visible = false
			if k == "people": get_tree().paused = true
			process_mode = Node.PROCESS_MODE_ALWAYS
			await wait(0.35)
			var g := 0.0
			var c := 0.0
			var t0 := Time.get_ticks_usec()
			for i in 40:
				await get_tree().process_frame
				g += RenderingServer.viewport_get_measured_render_time_gpu(vp)
				c += RenderingServer.viewport_get_measured_render_time_cpu(vp) + RenderingServer.get_frame_setup_time_cpu()
			print("INFO %s without %-7s picture %.1f ms, card %.1f, drawing %.1f, scripts %.1f, moves %.1f, things %d, tris %d" % [t[0], k, (Time.get_ticks_usec() - t0) / 40000.0, g / 40, c / 40, Performance.get_monitor(Performance.TIME_PROCESS) * 1000, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
			get_tree().paused = false
func t_orrun() -> void:  # the Walking Mountain, seen from the ground
	await start("Human", "Soldier", 12)
	god_on()
	G.ui.hud.visible = false
	var n := 0
	for a: Array in [[Quests.ruin().pos + Vector3(20, 0, 0), 800.0, 17.0], [find("town", 3).pos + Vector3(190, 0, 190), 1300.0, 11.0], [Quests.city(0).pos + Vector3(320, 0, 260), 1500.0, 9.0]]:
		G.s.time = a[2]
		G.world.weather = "clear"
		G.world.w_t = 99.0
		await go(a[0], 1.0, 0.1)
		G.player.visible = false
		var o := Orrun.pass_by(a[1])
		await wait(2.5)
		cam_at(G.player.global_position + Vector3(0, 9, 0), o.global_position + Vector3(0, 130, 0))
		await shot("orrun%d" % n)
		n += 1
	var o := Orrun.one
	G.s.time = 10.0
	o.set_process(false)
	o.look_t = -1.0
	for i in 40: o.step(0.1)
	var h := o.global_position + Vector3(0, 300, 0)
	cam_at(h + o.global_basis * Vector3(-190, 10, -330), h + Vector3(0, -60, 0))
	await wait(1.0)
	await shot("orrun_face")
	cam_at(h + o.global_basis * Vector3(160, 90, 300), h + Vector3(0, -60, 0))
	await wait(0.5)
	await shot("orrun_back")
	cam_at(h + o.global_basis * Vector3(-130, 40, -160), o.kid.global_position)
	await wait(0.5)
	await shot("orrun_kid")
func t_big() -> void:  # every great giant, alone, from head to toe
	await start("Human", "Soldier", 30)
	god_on()
	G.s.time = 11.0
	G.world.weather = "clear"
	G.world.w_t = 99.0
	await go(Quests.arena("thromgar").pos + Vector3(0, 0, 14), 0.0, 0.12)
	G.ui.hud.visible = false
	for a in G.actors.duplicate():
		if a is Mob: a.remove()
	await wait(0.3)
	var o := G.player.global_position + Vector3(0, 0, -17)
	for id: String in ["boss:thromgar", "boss:varkhul", "boss:webs", "boss:drowned", "boss:azareth", "boss:colossus", "boss:hollowking", "boss:nythrax", "giant"]:
		var m := Mob.make(id, 20, o, {})
		G.game.add_child(m)
		m.global_position.y = G.floor_y(m.global_position)
		m.set_physics_process(false)
		m.rotation.y = PI + 0.4
		pose(m)
		var k: float = m.tall
		cam_at(o + Vector3(k * 0.5, k * 0.45, k * 1.35), o + Vector3(0, k * 0.5, 0))
		await wait(0.9)
		await shot("big_" + id.replace("boss:", ""))
		m.remove()
		await wait(0.1)

func t_ending() -> void:  # the first morning, and where he is when it is over
	await start("Human", "Soldier", 25)
	god_on()
	G.ui.close()
	G.ui.hud.visible = false
	ok(Orrun.here(), "he is seen on the first morning")
	await wait(1.5)
	if Orrun.here(): cam_at(G.player.global_position + Vector3(0, 2.2, 0), Orrun.one.global_position + Vector3(0, 130, 0))
	if Orrun.here(): print("INFO he: ", Orrun.one.global_position, " me ", G.player.global_position, " mesh ", Orrun.one.rig.mi.mesh, " seen ", Orrun.one.is_visible_in_tree(), " sk ", Orrun.one.rig.sk.visible, " age ", Orrun.one.age)
	await shot("end_first")
	G.s.time = 9.5
	G.world.weather = "clear"
	G.world.w_t = 99.0
	var c: Vector3 = Quests.arena("nythrax").pos
	for m: String in ["end_free", "last"]:
		if m == "last":
			var q := Quests.main(12)
			G.s.q[q.id] = q
			q.st = 1
		else:
			G.s.q.erase("main12")
			G.s.flags.erase("end_free")
			G.s.flags[m] = 1
		await go(c + Vector3(0, 0, 22), 0.0, 0.1)
		G.ui.close()
		await wait(4.0 if m != "last" else 9.0)
		ok(Orrun.here() and Orrun.one.mode == "kneel", m + ": he is by the great fire")
		if Orrun.here():
			var o := Orrun.one.global_position
			var d := (c - o).normalized()
			cam_at(c + d * 25.0 + Vector3(0, 9, 0), o + Vector3(0, 90, 0))
			await wait(0.4)
			await shot("end_" + m)
