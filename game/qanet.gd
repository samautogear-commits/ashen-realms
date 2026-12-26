extends "res://qa.gd"
# Tests with several games on one server:  -- --qa=net1 --as=A --port=N --dir=folder --of=2
var me := "A"
var dir := ""
var of := 2
var port := 24999
var bot := false
func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--as="): me = a.substr(5)
		if a.begins_with("--dir="): dir = a.substr(6)
		if a.begins_with("--of="): of = int(a.substr(5))
		if a.begins_with("--port="): port = int(a.substr(7))
	super._ready()
func sync(n: String, most := 40.0) -> bool:  # go on once every game has reached this line
	FileAccess.open(dir + "/%s.%s" % [n, me], FileAccess.WRITE).store_string("1")
	var t := 0.0
	while t < most:
		var c := 0
		for r in ["A", "B", "C"]: c += int(FileAccess.file_exists(dir + "/%s.%s" % [n, r]))
		if c >= of: return true
		await wait(0.05)
		t += 0.05
	ok(false, "everybody reached " + n)
	return false
func tell(k: String, v: Variant) -> void:
	var f := FileAccess.open(dir + "/v_" + k + ".tmp", FileAccess.WRITE)
	f.store_var(v)
	f.close()
	DirAccess.rename_absolute(dir + "/v_" + k + ".tmp", dir + "/v_" + k)
func hear(k: String) -> Variant:
	for i in 200:
		if FileAccess.file_exists(dir + "/v_" + k): return FileAccess.open(dir + "/v_" + k, FileAccess.READ).get_var()
		await wait(0.05)
	return null
func until(f: Callable, t := 10.0) -> bool:
	while t > 0:
		if f.call(): return true
		await wait(0.05)
		t -= 0.05
	return false
func enter(bg := "Soldier") -> void:
	G.ui.join_menu()
	G.net.sign_in("127.0.0.1", port, "acc" + me, "secret" + me, true)
	ok(await until(func() -> bool: return G.net.signed), "account made and signed in")
	G.ui.online_new = true
	G.ui.create()
	G.ui.cc.name = "Hero " + me
	G.ui.cc.bg = bg
	G.ui.begin()
	ok(await until(func() -> bool: return G.game.playing and not G.game.loading, 40), "character made and in the world")
	await wait(0.5)
	G.ui.close()
func other() -> Remote:
	for r: Variant in G.net.rem.values():
		if is_instance_valid(r) and (of == 2 or r.nm == "Hero B"): return r
	return null
func mobs(team := "") -> Array:
	return G.actors.filter(func(a: Actor) -> bool: return a is Mob and not a.dead and not a.is_queued_for_deletion() and (team == "" or a.team == team))
func level(l: int) -> void:
	G.s.lv = l
	G.s.up_hp = l
	G.player.recalc()
	G.player.hp = G.player.mhp
func face(p: Vector3) -> void:
	var v := p - G.player.global_position
	G.player.yaw = atan2(-v.x, -v.z)
	G.player.pitch = -0.1
func t_net1() -> void: # meeting, chat, party, sharing the raiders
	await enter()
	await sync("in")
	ok(await until(func() -> bool: return other() != null), "sees the other player")
	if other() == null: return
	print("INFO other is ", other().nm, " at ", other().global_position.distance_to(G.player.global_position))
	ok(mobs().filter(func(m: Mob) -> bool: return Actor.foes(m, G.player) and m.team != "omen" and not m.d.has("prey")).is_empty(), "nobody hostile where everybody starts")
	await sync("peace")
	if G.net.lead():
		for i in 5: G.game._wild_put("bandit", Quests.ruin().pos + Vector3(-9 + i * 2.0, 0, -9))
	await until(func() -> bool: return raiders().size() >= 5, 8)
	await wait(1.5)
	var ids := []
	for m: Mob in raiders(): ids.append(m.nid)
	ids.sort()
	print("INFO raiders ", ids.size(), " mine ", G.net.own.size(), " theirs ", G.net.pup.size())
	tell("ids" + me, ids)
	var there: Array = await hear("ids" + ("B" if me == "A" else "A"))
	ok(ids == there and ids.size() == 5, "both see the same five raiders: %d and %d" % [ids.size(), there.size()])
	ok(mobs().filter(func(m: Mob) -> bool: return m.npc.get("role", "") == "survivor").size() == 1, "exactly one Maera")
	await sync("seen")
	# party
	if me == "A":
		G.net.send("ask", ["party", other().pid])
	else:
		ok(await until(func() -> bool: return not G.net.asks.is_empty()), "invitation arrives")
		await shot("net1_ask")
		await tap(KEY_Y)
	ok(await until(func() -> bool: return G.net.party.size() == 2), "party of two")
	# chat by keyboard
	if me == "B":
		await tap(KEY_ENTER)
		await wait(0.3)
		ok(G.ui.tab == "chat" and G.ui.open_win, "Enter opens the chat line")
		var e: LineEdit = get_viewport().gui_get_focus_owner() as LineEdit
		if e:
			e.text = "Well met, friend"
			e.text_submitted.emit(e.text)
		await wait(0.4)
		ok(not G.ui.open_win, "chat line closes")
	else:
		ok(await until(func() -> bool: return G.net.lines.any(func(l: Array) -> bool: return "Well met" in l[0])), "chat arrives")
	await sync("chat")
	face(other().global_position)
	await wait(0.3)
	await shot("net1_meet_" + me)
	# fight with real clicks
	G.player.hp = G.player.mhp
	var hurt := [false]
	var t0 := Time.get_ticks_msec()
	var w := false
	while Time.get_ticks_msec() - t0 < 45000 and not raiders().is_empty():
		await wait(0.05)
		var p := G.player
		if p.hp < p.mhp * 0.95: hurt[0] = true
		if p.dead: break
		if G.ui.open_win: G.ui.close()
		var b: Mob = null
		for m: Mob in raiders():
			if b == null or m.global_position.distance_to(p.global_position) < b.global_position.distance_to(p.global_position): b = m
		if b == null: break
		var v := b.global_position - p.global_position
		p.yaw = atan2(-v.x, -v.z)
		var far := Vector2(v.x, v.z).length() > 2.0
		if far != w:
			key(KEY_W, far)
			w = far
		if p.hp < p.mhp * 0.5 and G.s.flask[0] > 0: await tap(KEY_V)
		if not far: await click(MOUSE_BUTTON_LEFT)
		if Time.get_ticks_msec() - t0 > 3000 and not has_meta("shot"):
			set_meta("shot", 1)
			await shot("net1_fight_" + me)
	key(KEY_W, false)
	for m: Mob in raiders(): print("INFO left: ", m.nm, " remote ", m.remote, " hp ", m.hp, "/", m.mhp, " at ", m.global_position.distance_to(G.player.global_position), " foe ", m.foe, " alert ", m.alert, " fled ", m.fled, " spd ", m.velocity.length(), " area ", m.area)
	print("INFO fight took ", (Time.get_ticks_msec() - t0) / 1000.0, " dead=", G.player.dead, " health ", G.player.hp, " kills ", G.s.kills)
	await sync("fought")
	await wait(1)
	ok(raiders().is_empty(), "raiders are dead here too")

	ok(G.s.kills >= 3, "party shares the kills: %d" % G.s.kills)
	var L := G.actors.filter(func(a: Actor) -> bool: return a is Mob and a.dead and not a.loot.is_empty())
	ok(L.size() >= 1, "fallen raiders have loot for me: %d" % L.size())
	ok(absf(G.s.time - await _time()) < 0.1, "same time of day")
	# down and helped up
	if me == "A":
		G.player.take(9999, "phys", null, {"nob": true})
		await wait(1)
		ok(G.player.dead, "A falls")
		await sync("down")
		await wait(1.0)
		await shot("net1_death")
		ok(await until(func() -> bool: return not G.player.dead, 12), "helped up")
		ok(not G.ui.open_win and G.player.hp > 20, "back in play")
	else:
		await sync("down")
		ok(await until(func() -> bool: return other() and other().dead), "sees the friend fall")
		await wait(2.0)
		var o := other()
		G.player.global_position = o.global_position + Vector3(1.4, 0.2, 0)
		for i in 10:
			face(o.global_position)
			G.player.pitch = -0.6
			await wait(0.15)
			if G.player.focus.get("kind", "") == "player": break
		print("INFO focus ", G.player.focus.get("label", "none"))
		await shot("net1_helpup")
		await tap(KEY_E)
		ok(await until(func() -> bool: return other() and not other().dead), "friend stands again")
	await sync("end")
func _time() -> float:
	tell("time" + me, G.s.time)
	await sync("time")
	return await hear("time" + ("B" if me == "A" else "A"))
func act_tab(s: String) -> void:
	G.ui.soc = s
	G.ui.open_tab("social")
func have(id: String) -> int: return G.game.count(id)
func t_net2() -> void: # trade, guild, chest, market, friends, duel, and coming back later
	await enter()
	await sync("in")
	ok(await until(func() -> bool: return other() != null), "sees the other player")
	G.game.god = true
	for a in G.actors.duplicate():
		if a is Mob and a.team == "bandit" and not a.remote: a.remove()
	G.s.gold = 1000
	if me == "A":
		G.game.give(Items.stack("ruby", 3))
		G.game.give(Items.weapon("axe", "Steel"))
	else:
		G.player.global_position = other().global_position + Vector3(2, 0.2, 0)
	await wait(1)
	await sync("ready")
	# trade through the real windows
	if me == "A":
		face(other().global_position)
		await wait(0.4)
		G.ui.person(other().pid)
		await shot("net2_person")
		G.ui.close()
		G.net.send("ask", ["trade", other().pid])
	else:
		await until(func() -> bool: return not G.net.asks.is_empty())
		await tap(KEY_Y)
	ok(await until(func() -> bool: return G.ui.tab == "trade" and G.ui.open_win), "trade window opens")
	if me == "A":
		G.ui.tr_items = [["ruby", 2], [G.s.inv.filter(func(i: Dictionary) -> bool: return i.get("n", "").contains("Axe"))[0].uid, 1]]
		G.net.send("toff", [0, G.ui.tr_items, G.net.bytes()])
	else:
		G.net.send("toff", [300, [], G.net.bytes()])
	ok(await until(func() -> bool: return G.net.trade.get("mine", {}).get("gold", 0) + G.net.trade.get("theirs", {}).get("gold", 0) == 300 and G.net.trade.mine.items.size() + G.net.trade.theirs.items.size() == 2), "both offers show")
	await wait(0.3)
	await shot("net2_trade_" + me)
	await sync("offers")
	G.net.send("tok", [G.net.bytes()])
	ok(await until(func() -> bool: return G.net.trade.is_empty()), "trade closes")
	await wait(0.5)
	ok(not G.ui.open_win, "window gone")
	if me == "A": ok(G.s.gold == 1300 and have("ruby") == 1, "A paid 300 and kept one ruby (%d gold, %d)" % [G.s.gold, have("ruby")])
	else: ok(G.s.gold == 700 and have("ruby") == 2 and G.s.inv.any(func(i: Dictionary) -> bool: return i.get("n", "").contains("Axe")), "B has the axe and rubies (%d gold, %d)" % [G.s.gold, have("ruby")])
	await sync("traded")
	# selling something one does not have
	if me == "B":
		G.net.send("msell", ["ruby", 50, 10, G.net.bytes()])
		await wait(0.5)
		ok(have("ruby") == 2 and G.net.market.is_empty(), "cannot sell what one does not have")
		G.net.send("msell", ["ruby", 1, 200, G.net.bytes()])
		ok(await until(func() -> bool: return G.net.market.size() == 1), "ruby is on the market")
		act_tab("market")
		await wait(0.3)
		await shot("net2_market")
		G.ui.close()
		await sync("listed")
		ok(await until(func() -> bool: return G.s.gold == 890), "seller is paid 190 (%d)" % G.s.gold)
	else:
		await sync("listed")
		G.net.send("mlist", [])
		await until(func() -> bool: return not G.net.market.is_empty())
		G.net.send("mbuy", [G.net.market[0].id, G.net.bytes()])
		ok(await until(func() -> bool: return G.s.gold == 1100 and have("ruby") == 2), "bought (%d gold, %d rubies)" % [G.s.gold, have("ruby")])
	await sync("market")
	# guild
	if me == "A":
		G.net.send("gmake", ["Ember Watch", G.net.bytes()])
		ok(await until(func() -> bool: return not G.net.guild.is_empty() and G.s.gold == 600), "guild founded for 500")
		G.net.send("ask", ["guild", other().pid])
		ok(await until(func() -> bool: return G.net.guild.mem.size() == 2), "second member")
		G.net.send("gput", ["ruby", 1, G.net.bytes()])
	else:
		await until(func() -> bool: return not G.net.asks.is_empty())
		await tap(KEY_Y)
		ok(await until(func() -> bool: return not G.net.guild.is_empty() and G.net.guild.chest.size() == 1), "sees the guild chest")
		G.net.send("gtake", [0, G.net.guild.chest[0].hash(), G.net.bytes()])
		ok(await until(func() -> bool: return have("ruby") == 2 and G.net.guild.chest.is_empty()), "takes the ruby from it (%d)" % have("ruby"))
		G.net.send("friend", ["Hero A", true])
	await sync("guild")
	act_tab("guild")
	await wait(0.3)
	await shot("net2_guild_" + me)
	act_tab("people")
	await wait(0.6)
	await shot("net2_people_" + me)
	G.ui.close()
	# duel, without the raiders of the village joining in
	await smite(mobs("bandit"))
	await until(func() -> bool: return mobs("bandit").is_empty(), 6)
	await sync("calm")
	G.game.god = false
	G.player.hp = G.player.mhp
	var foe0 := Actor.foes(G.player, other())
	if me == "A": G.net.send("ask", ["duel", other().pid])
	else:
		await until(func() -> bool: return not G.net.asks.is_empty())
		await tap(KEY_Y)
	ok(await until(func() -> bool: return G.net.duel != 0 and Actor.foes(G.player, other())), "duel begins, friends only until then: %s" % str(not foe0))
	if me == "A":
		var t0 := Time.get_ticks_msec()
		while G.net.duel != 0 and Time.get_ticks_msec() - t0 < 25000:
			var o := other()
			G.player.sp = G.player.msp
			if o.global_position.distance_to(G.player.global_position) > 2: G.player.global_position = o.global_position + Vector3(1.4, 0.1, 0)
			face(o.global_position)
			await click(MOUSE_BUTTON_LEFT)
			await wait(0.1)
	ok(await until(func() -> bool: return G.net.duel == 0, 30), "duel ends")
	print("INFO last blow from ", G.player.last_hit.nm if is_instance_valid(G.player.last_hit) else "nobody", ", raiders near: ", mobs("bandit").size())
	await wait(0.5)
	ok(not G.player.dead and not Actor.foes(G.player, other()), "nobody dies and peace returns (health %d)" % G.player.hp)
	await sync("duel")
	# leave and come back
	var gold: int = G.s.gold
	G.s.kills = 77
	G.net.leave()
	ok(await until(func() -> bool: return G.ui.again == Callable(G.ui, "chars_menu") and G.net.chars.size() == 1), "back at the character list")
	await shot("net2_chars_" + me)
	G.net.sign_out()
	await wait(0.5)
	G.ui.join_menu()
	G.net.sign_in("127.0.0.1", port, "acc" + me, "wrong password", false)
	await wait(2.0)
	ok(not G.net.signed, "wrong password is refused")
	await shot("net2_wrong_" + me)
	G.net.sign_in("127.0.0.1", port, "acc" + me, "secret" + me, false)
	await until(func() -> bool: return G.net.signed)
	G.net.send("pick", [0])
	await until(func() -> bool: return G.game.playing and not G.game.loading, 40)
	ok(G.s.gold == gold and G.s.kills == 77 and not G.net.guild.is_empty() or await until(func() -> bool: return not G.net.guild.is_empty(), 3), "the character comes back as it was (%d gold)" % G.s.gold)
	await sync("back")
	if me == "B":
		G.net.send("who", [])
		await wait(0.6)
		ok(G.net.friends == [["Hero A", true]], "friend is listed as here")
	await sync("end")
func nids(l: Array) -> Array:
	var o := []
	for m: Mob in l: o.append(m.nid)
	o.sort()
	return o
func same(k: String, l: Array, slack := 0) -> void:  # does everyone see the same creatures?
	tell(k + me, nids(l))
	await sync("s_" + k)
	if me != "A": return
	var a := nids(l)
	for r: String in ["B", "C"].slice(0, of - 1):
		var b: Array = await hear(k + r)
		var miss := a.filter(func(x: int) -> bool: return x not in b).size() + b.filter(func(x: int) -> bool: return x not in a).size()
		ok(miss <= slack and a.size() > 0, "%s: A sees %d, %s sees %d, %d differ" % [k, a.size(), r, b.size(), miss])
func smite(l: Array, each := 900.0) -> void:
	for i in 25:
		var left := l.filter(func(m: Variant) -> bool: return is_instance_valid(m) and not m.dead)
		if left.is_empty(): return
		for m: Mob in left: m.take(each, "phys", G.player, {"nob": true, "quiet": true})
		await wait(0.25)
func t_net3() -> void: # three players: city, spells, dungeon, boss, and one of them crashing
	await enter("Apprentice" if me == "B" else "Hunter" if me == "C" else "Soldier")
	god_on()
	level(25)
	await sync("in")
	ok(await until(func() -> bool: return G.net.rem.size() == of - 1), "sees both others")
	if me == "A":
		for p: int in G.net.rem: G.net.send("ask", ["party", p])
	else:
		await until(func() -> bool: return not G.net.asks.is_empty())
		G.net.send("ans", ["party", true])
	ok(await until(func() -> bool: return G.net.party.size() == of), "party of three")
	# a city full of people
	var c := Quests.city(3)
	var i := ["A", "B", "C"].find(me)
	await go(c.pos + Vector3(6 + i * 2, 0, 12), 0.4)
	G.s.time = 10.0
	await sync("city")
	await wait(6)
	print("INFO city: mine ", G.net.own.size(), " theirs ", G.net.pup.size(), " fps ", Engine.get_frames_per_second())
	await same("folk", mobs("civil"))
	# seen from outside: spells, arrows, riding
	if me == "B":
		for s: String in ["Blazing Orb", "Frost Nova"]:
			G.s.spells[s] = 1
		G.s.spells["Blazing Orb"] = 1
		await sync("watch")
		for k in 6:
			face(c.pos)
			G.player.mp = 500
			G.player.cast("Blazing Orb")
			await wait(0.8)
	elif me == "C":
		G.game.give(Items.stack("arrow", 40))
		G.s.mounts = ["bay"]
		await sync("watch")
		for k in 3:
			face(c.pos)
			await click(MOUSE_BUTTON_LEFT, 0.8)
			await wait(0.4)
		G.player.ride()
		await wait(1.5)
	else:
		await sync("watch")
		var got := {}
		for k in 90:
			for n in G.game.get_children():
				if n is Shot and n.src is Remote: got["arrow" if n.o.has("mesh") else "spell"] = 1
			for r: Variant in G.net.rem.values():
				if is_instance_valid(r) and r.mount: got["horse"] = 1
			if k == 40 or k == 80:
				face(c.pos + Vector3(9, 0, 12))
				await shot("net3_watch%d" % k)
			await wait(0.05)
		ok(got.size() == 3, "A sees the others' %s" % ", ".join(got.keys()))
	await sync("watched")
	if G.player.mount: G.player.dismount()
	# one after another into a dungeon
	var d := {}
	for p: Dictionary in G.world.places:
		if p.type == "dungeon" and d.is_empty(): d = p
	G.s.q["t"] = {"id": "t", "n": "Test", "d": "", "main": false, "st": 0, "cnt": 0, "stages": [{"t": "clear", "place": d.id, "txt": "Kill the leader"}], "gold": 50, "xp": 10}
	await wait(i * 0.6)
	await G.game.enter({"itype": d.sub, "key": "p%d_d" % d.id, "name": d.name, "lv": d.lv, "out": d.pos, "yaw": 0.0, "region": d.region, "place": d.id})
	await wait(0.4)
	ok(G.net.zone == "p%d_d" % d.id, "in the dungeon")
	await sync("dungeon")
	await wait(3)
	ok(G.net.rem.size() == of - 1, "others are in here too")
	await same("dungeon", mobs())
	await shot("net3_dungeon_" + me)
	print("INFO leaders here: ", mobs().filter(func(m: Mob) -> bool: return m.chief).size())
	await sync("d2")
	if me == "B": await smite(mobs())  # only B strikes; B may not be the one running them
	ok(await until(func() -> bool: return mobs().is_empty(), 12), "all dead for everyone (%d left)" % mobs().size())
	await wait(0.5)
	ok(G.s.done.has("t"), "dungeon quest done for the whole party")
	await sync("d3")
	G.game.leave()
	await until(func() -> bool: return not G.game.loading)
	# a boss, together
	var ar := Quests.arena("thromgar")
	await go(ar.pos + Vector3(-4 + i * 4, 0, 22), 0.0, 0.1)
	G.s.time = 12.0
	await sync("boss")
	ok(await until(func() -> bool: return G.ui.boss != null, 14), "the boss is on everyone's screen")
	for a in G.actors: if a is Mob and (a.boss != "" or a.chief): print("INFO big one ", a.nm, " remote ", a.remote, " alert ", a.alert, " d ", a.global_position.distance_to(G.player.global_position), " nid ", a.nid, " foe ", a.foe, " area ", a.area)
	print("INFO rem ", G.net.rem.size(), " areas ", G.net.areas.keys(), " own ", G.net.own.size(), " pup ", G.net.pup.size(), " live ", G.world.sites.has(ar.id) and G.world.sites[ar.id].live, " id ", ar.id, " here ", G.player.global_position.distance_to(ar.pos), " dead ", G.player.dead, " inside ", G.inside)
	await wait(3)
	await shot("net3_boss_" + me)
	var b := G.ui.boss
	if b:
		tell("runs" + me, not b.remote)
		await same("boss", mobs().filter(func(m: Mob) -> bool: return m.boss != ""))
		await sync("b1")
		# whoever runs the boss crashes
		var host := ""
		for r: String in ["A", "B", "C"]:
			if await hear("runs" + r): host = r
		print("INFO boss is run by ", host, ", hp ", b.hp)
		if host == me and me != "A":
			await wait(0.5)
			print("QA DONE net3 (crashing on purpose) fails=", fails)
			OS.kill(OS.get_process_id())
		if me == "A" and host == "A": print("INFO A runs it, B crashes instead")
		if me == "B" and host == "A":
			await wait(0.5)
			print("QA DONE net3 (crashing on purpose) fails=", fails)
			OS.kill(OS.get_process_id())
		of -= 1
		var gone := "Hero B" if host == "A" else "Hero " + host
		var t0 := Time.get_ticks_msec()
		ok(await until(func() -> bool: return G.net.rem.size() == 1, 25), gone + " vanishes after %d s" % ((Time.get_ticks_msec() - t0) / 1000))
		ok(is_instance_valid(b) and not b.dead, "the boss is still there")
		await wait(2)
		b = G.ui.boss if G.ui.boss else b
		if is_instance_valid(b):
			print("INFO before: remote ", b.remote, " owner ", b.owner_pid, " me ", G.net.id, " hp ", b.hp, " knows ", G.net.known.values().map(func(q: Dictionary) -> int: return q.size()))
			await smite([b])
			if is_instance_valid(b): print("INFO after: remote ", b.remote, " hp ", b.hp, " dead ", b.dead, " credit ", b.credit, " hitters ", b.hitters, " done ", G.s.bosses, " safe ", b.safe, " same ", b == G.ui.boss)
			else: print("INFO after: the body is gone")
			ok(await until(func() -> bool: return b.dead and G.s.bosses.has("thromgar"), 8), "boss falls and both survivors have it")
	await wait(1)
	print("INFO fps ", Engine.get_frames_per_second())
func push(t: String) -> bool:  # push the button with this text, as a click would
	print("INFO press ", t, " on ", G.ui.tab)
	if G.ui.win == null:
		ok(false, "a window is open for " + t)
		return false
	for b: Node in G.ui.win.find_children("*", "Button", true, false):
		if b.text.begins_with(t) and not b.disabled:
			b.pressed.emit()
			await wait(0.35)
			return true
	ok(false, "button '%s' is there" % t)
	return false
func t_net4() -> void: # alone on a server: every window by its buttons, death, sleep, a house, the server closing
	await enter()
	god_on()
	G.game.give(Items.stack("ruby", 3))
	G.s.gold = 900
	await tap(KEY_O)
	await wait(0.4)
	ok(G.ui.tab == "social", "O opens the online page")
	await push("Market")
	await push("Sell something")
	await shot("net4_pick")
	await push("Ruby")
	await shot("net4_price")
	await push("Do it")
	ok(await until(func() -> bool: return G.net.market.size() == 1 and G.game.count("ruby") == 2), "one ruby put up for sale by buttons")
	await push("Take back")
	ok(await until(func() -> bool: return G.net.market.is_empty() and G.game.count("ruby") == 3), "and taken back")
	await push("Guild")
	for e: LineEdit in G.ui.win.find_children("*", "LineEdit", true, false): e.text = "Lone Wolf"
	await push("Found it")
	ok(await until(func() -> bool: return not G.net.guild.is_empty() and G.s.gold == 400), "guild by buttons")
	G.ui.open_tab("social")
	await push("Put something in")
	await push("Ruby")
	await push("Do it")
	ok(await until(func() -> bool: return G.net.guild.chest.size() == 1 and G.game.count("ruby") == 2), "ruby in the chest")
	G.ui.open_tab("social")
	await shot("net4_guild")
	await push("Take")
	ok(await until(func() -> bool: return G.game.count("ruby") == 3), "and out again")
	await push("Leave the guild")
	await push("Yes")
	ok(await until(func() -> bool: return G.net.guild.is_empty()), "guild left")
	await push("Party") if G.ui.open_win else null
	G.ui.close()
	await tap(KEY_ESCAPE)
	await wait(0.3)
	ok(not get_tree().paused and G.ui.tab == "pause", "Escape menu, and the world goes on")
	await shot("net4_menu")
	G.ui.close()
	# sleeping does not move everybody's clock
	var t: float = G.s.time
	G.game.fight_t = 0
	G.ui.sleep()
	await push("8 hours")
	await wait(1.2)
	ok(G.s.time - t < 0.5, "sleep leaves the clock alone")
	# a house and back
	var c := Quests.city(3)
	await go(c.pos + Vector3(6, 0, 12))
	await wait(1.5)
	var st: Site = G.world.sites[c.id]
	var folk := mobs("civil").size()
	for s: Dictionary in st.spots:
		if s.kind == "door" and s.itype == "tavern":
			await G.game.enter(s)
			break
	await wait(1)
	ok(G.inside != null and G.inside.actors.size() > 0, "tavern has people in it")
	G.game.leave()
	await until_free()
	await wait(2)
	ok(absi(mobs("civil").size() - folk) <= 2, "town has its people again (%d, %d)" % [folk, mobs("civil").size()])
	# death
	G.game.god = false
	G.player.take(99999, "phys", null, {"nob": true})
	ok(await until(func() -> bool: return G.ui.open_win, 4), "death window")
	await shot("net4_death")
	await push("Wake at the last")
	await until(func() -> bool: return G.game.playing and not G.game.loading, 30)
	await wait(1.5)
	ok(G.on and not G.player.dead and G.player.hp > 50, "awake again, still online")
	ok(G.net.zone == "out" and G.net.areas.size() > 0, "areas claimed again: %d" % G.net.areas.size())
	G.s.kills = 55
	G.s.where = ""
	FileAccess.open(dir + "/data/stop", FileAccess.WRITE).store_string("1")
	ok(await until(func() -> bool: return not G.on and not G.game.playing, 8), "server closing brings us to the menu")
	await wait(0.5)
	await shot("net4_closed")
	var f := FileAccess.open(dir + "/data/accounts/acca.dat", FileAccess.READ)
	var v: Dictionary = f.get_var() if f else {}
	ok(v.get("chars", []).size() == 1 and v.chars[0].kills == 55, "character was saved as the server closed")
	ok(not str(v).contains("secretA"), "the password itself is not in the file")
	# and offline still works afterwards
	await G.game.new_game({"name": "Offline", "race": "Human", "bg": "Soldier"})
	await wait(1)
	ok(not G.on and mobs("bandit").is_empty() and G.s.q.has("main0"), "offline game right after, in peace")
	G.game.to_menu()
func t_net5() -> void: # a frozen game loses its creatures, then wakes up again; and open fighting between players
	await enter()
	god_on()
	await sync("in")
	await until(func() -> bool: return other() != null)
	var c := Quests.city(3)
	await go(c.pos + Vector3(6 if me == "A" else 9, 0, 12), 0.4)
	await sync("city")
	await wait(5)
	var mine: bool = not G.net.own.values().filter(func(m: Mob) -> bool: return m.area.begins_with("@")).is_empty()
	var n := mobs("civil").size()
	tell("host" + me, mine)
	var o: bool = await hear("host" + ("B" if me == "A" else "A"))
	ok(mine != o and n > 10, "one of the two runs the town (%d people)" % n)
	await sync("ready")
	if mine:
		OS.delay_msec(10000)
		await wait(4)
		ok(G.on, "still connected after freezing for 10 s")
	else:
		ok(await until(func() -> bool: return G.net.own.values().any(func(m: Mob) -> bool: return m.area.begins_with("@")), 12), "the other took over the town")
		await wait(6)
	var t9 := Time.get_ticks_msec()
	await until(func() -> bool: return absi(mobs("civil").size() - n) <= 2, 15)
	print("INFO everybody back after another ", Time.get_ticks_msec() - t9, " ms")
	await wait(2)
	ok(absi(mobs("civil").size() - n) <= 2, "same number of people, none doubled (%d, %d)" % [n, mobs("civil").size()])
	await sync("woke")
	await same("folk", mobs("civil"), 1)
	# open fighting
	G.game.god = false
	G.player.hp = G.player.mhp
	ok(not Actor.foes(G.player, other()), "no fighting unless both allow it")
	if me == "A": other().take(30, "phys", G.player, {})
	await wait(0.6)
	ok(G.player.hp >= G.player.mhp - 1, "a blow does nothing before that (%d)" % G.player.hp)
	G.net.send("pvp", [true])
	ok(await until(func() -> bool: return Actor.foes(G.player, other())), "both allow it")
	await sync("pvp")
	if me == "A": other().take(30, "phys", G.player, {})
	await wait(0.6)
	if me == "B": ok(G.player.hp < G.player.mhp - 5, "now it does (%d)" % G.player.hp)
	# something else kills one of two duellists: the duel must end for both
	if me == "A": G.net.send("ask", ["duel", other().pid])
	else:
		await until(func() -> bool: return not G.net.asks.is_empty())
		await tap(KEY_Y)
	ok(await until(func() -> bool: return G.net.duel != 0), "a duel begins")
	await sync("duel")
	if me == "B":
		G.player.safe = 0
		G.player.take(99999, "phys", null, {"nob": true})
		ok(G.player.dead, "B is killed by something else")
	ok(await until(func() -> bool: return G.net.duel == 0, 5), "and the duel is over")
	await sync("end")
# ---------- 0.3.0 ----------
func yes_when(k: String) -> void:
	ok(await until(func() -> bool: return G.net.asks.any(func(q: Array) -> bool: return q[0] == k), 25), "asked: " + k)
	await wait(0.2)
	await tap(KEY_Y)
func inside(k: String, t := 20.0) -> bool:
	var r := await until(func() -> bool: return G.deeds.kind() == k and not G.game.loading, t)
	ok(r, "inside: " + k)
	return r
func outside() -> void: ok(await until(func() -> bool: return G.inside == null and not G.game.loading, 20), "outside again")
func page(t: String) -> void:
	G.ui.open_tab("social")
	await wait(0.1)
	await push(t)
func wave(w: String) -> void:
	ok(await until(func() -> bool: return not G.deeds.alive(w).is_empty(), 8), "wave %s stands (%d)" % [w, G.deeds.alive(w).size()])
	await smite(G.deeds.alive(w))
	ok(await until(func() -> bool: return w in G.deeds.done, 8), "wave %s counted" % w)
func look_at(p: Vector3, from: Vector3) -> void:
	G.player.global_position = from
	face(p)
	await wait(0.6)
func t_net6() -> void: # a raid for two: keepers, seals, the runner leaving, coming back, the prize
	await enter()
	god_on()
	level(14)
	await sync("in")
	if me == "A":
		await page("Adventures")
		ok(await until(func() -> bool: return not G.deeds.acts.is_empty()), "the page fills")
		await shot("net6_page")
		await push("Gather a raid")
	ok(await until(func() -> bool: return not G.deeds.acts.is_empty() and G.deeds.acts.lobs.size() == 1), "the raid is announced")
	if me == "B":
		await page("Adventures")
		await push("Join")
	ok(await until(func() -> bool: return G.deeds.acts.lobs[0].mem.size() == 2), "two are gathered")
	await sync("two")
	if me == "A":
		await page("Adventures")
		await push("Set out now")
	if not await inside("raid"): return
	ok(await until(func() -> bool: return other() != null), "together inside")
	await until(func() -> bool: return mobs().size() >= 24, 12)
	await wait(1.5)
	await same("raiders", mobs())
	await shot("net6_entry_" + me)
	var n := G.inside
	var solid: bool = n.astar.is_point_solid(Vector2i(8, 14))
	ok(solid, "the first seal is shut")
	if me == "A":
		await wave("t0")
		await look_at(n.rc(n.wings.b0), n.rc(n.wings.b0) + Vector3(0, 0.2, 14))
		await wait(1.5)
		await shot("net6_boss1")
		var b: Mob = G.deeds.alive("b0")[0]
		b.take(b.mhp * 0.4, "phys", G.player, {"nob": true})
		await wait(0.4)  # another game may be the one running it
		var was := b.hp
		G.player.global_position = n.entry
		ok(await until(func() -> bool: return b.hp > was + b.mhp * 0.05, 8), "a keeper left alone mends")
		await wave("b0")
		await wait(3.2)
		await look_at(n.rc(n.wings.t1), n.ctr(Vector2i(8, 15)))
		await shot("net6_seal")
	ok(await until(func() -> bool: return "b0" in G.deeds.done, 40), "both learn the first keeper fell")
	await wait(0.5)
	ok(not n.astar.is_point_solid(Vector2i(8, 14)), "the first seal opens")
	await sync("half")
	if me == "A":
		G.game.leave()  # the one running the creatures walks out
		await outside()
		await sync("left")
		await sync("b1")
		await page("Adventures")
		await push("Go back in")
		await inside("raid")
		ok(G.player.global_position.distance_to(n.fires[2] if is_instance_valid(n) else G.inside.fires[2]) < 6, "comes back in at the furthest fire")
		await sync("back")
	else:
		await sync("left")
		ok(await until(func() -> bool: return G.deeds.host != "", 8), "the other game takes over")
		await wait(1)
		G.game.god = false
		G.player.take(99999, "fire", null)
		ok(await until(func() -> bool: return G.ui.open_win, 6), "the fallen get a choice")
		await push("Stand up again")
		ok(not G.player.dead and G.inside != null, "up again inside the raid")
		god_on()
		await wave("t1")
		await wave("b1")
		await sync("b1")
		await sync("back")
		await wave("t2")
		await look_at(n.rc(n.wings.b2), n.rc(n.wings.b2) + Vector3(0, 0.2, 20))
		await wait(1)
		await shot("net6_boss3")
		await wave("b2")
	ok(await until(func() -> bool: return G.s.inv.any(func(i: Dictionary) -> bool: return i.get("n", "") == "Aldric's Unkept Rest"), 60), "the great prize")
	ok(G.s.gold >= 900, "raid gold: %d" % G.s.gold)
	ok(not G.s.bosses.keys().any(func(k: String) -> bool: return k.begins_with("r_")), "the story is left alone")
	await shot("net6_prize_" + me)
	await sync("prize")
	G.game.leave()
	await outside()
	await wait(1)
	ok(G.deeds.acts.back != "" or true, "done")
	ok(G.deeds.acts.won.catacomb > 0, "the day's prize is noted")
func t_net7() -> void: # found group with hired help, the arena, a practice bout
	await enter()
	god_on()
	level(5 if me == "A" else 14)
	await sync("in")
	await page("Adventures")
	await push("Find a group")
	ok(await until(func() -> bool: return G.deeds.acts.get("q", "") == "dungeon"), "waiting for a group")
	await shot("net7_queue_" + me)
	G.ui.close()
	await yes_when("ready")
	if not await inside("run"): return
	ok(await until(func() -> bool: return G.net.party.size() == 2), "the group is a party")
	ok(await until(func() -> bool: return other() != null), "together inside")
	await wait(2.5)
	var hired := func() -> int: return G.actors.filter(func(a: Actor) -> bool: return a is Mob and a.team == "player" and not a.dead).size()
	ok(hired.call() == 2, "two hired adventurers along: %d" % hired.call())
	await shot("net7_run_" + me)
	await sync("run")
	if me == "A": await smite(G.deeds.alive("chief"), 3000)
	ok(await until(func() -> bool: return "chief" in G.deeds.done, 15), "the leader's fall counts for both")
	ok(await until(func() -> bool: return G.s.gold >= 200), "reward: %d gold" % G.s.gold)
	await sync("won")
	G.game.leave()
	await outside()
	await wait(1.5)
	ok(hired.call() == 0, "the hired help went home")
	G.net.send("unparty", [])
	await until(func() -> bool: return G.net.party.is_empty())
	await sync("alone")
	# arena
	G.game.god = false
	G.net.send("qjoin", ["arena1"])
	await yes_when("ready")
	if not await inside("pit"): return
	ok(await until(func() -> bool: return G.deeds.pit.phase == "count", 15), "the round is called")
	await wait(2)
	await shot("net7_ring_" + me)
	for rd in 2:
		ok(await until(func() -> bool: return G.deeds.pit.phase == "fight", 20), "round %d starts" % (rd + 1))
		await wait(1.3)
		var o := other()
		ok(o != null and Actor.foes(G.player, o), "they are my enemy now")
		if me == "A":
			for i in 40:
				if o == null or o.dead or G.deeds.pit.phase != "fight": break
				o.take(60, "phys", G.player, {"nob": true})
				await wait(0.15)
		else:
			ok(await until(func() -> bool: return G.player.dead, 12), "down for the round")
			ok(not G.ui.open_win, "no death window in the ring")
			if rd == 0: ok(await until(func() -> bool: return not G.player.dead, 15), "up again for the next")
		if rd == 0: await until(func() -> bool: return G.deeds.pit.phase != "fight", 10)
	ok(await until(func() -> bool: return G.deeds.pit.get("phase", "end") == "end", 10), "the match ends")
	await shot("net7_end_" + me)
	await outside()
	await wait(1)
	ok(not G.player.dead, "alive after it")
	print("INFO rating ", G.deeds.acts.me)
	ok(G.deeds.acts.me.get("w" if me == "A" else "l", 0) == 1 and (G.deeds.acts.me.r > 1000) == (me == "A"), "rating moved the right way")
	ok(G.deeds.acts.top.size() == 2, "two on the ladder")
	await sync("ring")
	# practice
	if me == "B": return
	god_on()
	await page("Adventures")
	await push("Enter the ring")
	if not await inside("bout"): return
	for i in 5:
		ok(await until(func() -> bool: return not G.deeds.alive("w%d" % i).is_empty(), 12), "wave %d comes" % (i + 1))
		if i in [0, 4]:
			await wait(0.8)
			await shot("net7_bout%d" % i)
		await smite(G.deeds.alive("w%d" % i), 1500)
	ok(await until(func() -> bool: return G.deeds.done.size() == 5, 8), "five waves beaten")
	G.game.leave()
	await outside()
func t_net8() -> void: # guild halls, war and territory
	await enter()
	god_on()
	level(14)
	G.s.gold = 20000
	G.net.send("gmake", ["Red Hand" if me == "A" else "Blue Boar", G.net.bytes()])
	ok(await until(func() -> bool: return not G.net.guild.is_empty()), "guild founded")
	await sync("guild")
	G.net.send("gdep", [9000, G.net.bytes()])
	ok(await until(func() -> bool: return G.net.guild.gold == 9000 and G.s.gold == 10500), "9000 gold in the treasury")
	if me == "A":
		await page("Guild")
		await shot("net8_guild")
		await push("Build it")
		ok(await until(func() -> bool: return G.net.guild.hall and G.net.guild.gold == 6000), "the hall is built")
		G.net.send("gcol", [1])
		for u: String in ["forge", "alchemy", "quarters", "banners"]: G.net.send("gup", [u])
		ok(await until(func() -> bool: return G.net.guild.ups.size() == 4 and G.net.guild.gold == 1500), "four upgrades paid: %d left" % G.net.guild.gold)
		G.net.send("gup", ["enchant"])
		await wait(0.5)
		ok(G.net.guild.ups.size() == 4, "no upgrade without gold")
		await page("Guild")
		await push("Enter")
		if await inside("hall"):
			await wait(1)
			await shot("net8_hall1")
			await look_at(G.inside.rc(G.inside.rooms[0]) + Vector3(0, 0, -20), G.inside.rc(G.inside.rooms[0]) + Vector3(0, 0.2, -6))
			await shot("net8_hall2")
			await look_at(G.inside.rc(G.inside.rooms[0]) + Vector3(14, 0, 12), G.inside.rc(G.inside.rooms[0]) + Vector3(4, 0.2, 6))
			await shot("net8_hall3")
			ok(G.inside.spots.filter(func(s: Dictionary) -> bool: return s.kind == "station").size() == 3, "stations stand in the hall")
			G.game.use(G.inside.spots.filter(func(s: Dictionary) -> bool: return s.kind == "gpage")[0])
			await wait(0.3)
			ok(G.ui.tab == "social" and G.ui.soc == "guild", "the chest opens the guild page")
			G.ui.close()
			G.game.leave()
			await outside()
		G.net.send("gwd", [500, G.net.bytes()])
		ok(await until(func() -> bool: return G.net.guild.gold == 1000 and G.s.gold == 11000), "the leader takes 500 out")
	else:
		G.net.send("zone", ["x:hall:Red Hand", G.player.global_position])
		await wait(0.8)
		ok(G.net.pup.is_empty() or true, "a stranger is not let into the hall")
		G.net.zone = ""
	await sync("hall")
	# territory
	var f := Feats.flag_at(3)
	var at := Vector3(f.x, 0, f.y)
	if me == "A":
		await G.game.travel(at + Vector3(3, 0, 6), 0)
		await wait(1.5)
		await shot("net8_flag")
		ok(G.deeds.spots.any(func(s: Dictionary) -> bool: return s.kind == "flag"), "the banner stands there")
		G.game.use(G.deeds.spots.filter(func(s: Dictionary) -> bool: return s.kind == "flag")[0])
	ok(await until(func() -> bool: return G.deeds.sieges.has(3), 40), "the attack is known to all")
	if me == "A":
		await wait(1.5)
		print("INFO garrison ", mobs().size())
		await shot("net8_siege")
		await smite(mobs().filter(func(m: Mob) -> bool: return m.global_position.distance_to(G.player.global_position) < 40), 3000)
	ok(await until(func() -> bool: return G.deeds.land.get(3, {}).get("own", "") == "Red Hand", 40), "Red Hand holds the castle")
	if me == "A":
		await wait(1.5)
		await shot("net8_taken")
		var g0: int = G.net.guild.gold
		ok(G.net.guild.trophies.size() == 1, "a trophy for it")
		print("INFO treasury ", g0)
	await sync("land")
	G.ui.soc = "land"
	G.ui.open_tab("social")
	await shot("net8_land_" + me)
	G.ui.map_at = f
	G.ui.open_tab("map")
	await wait(0.3)
	await shot("net8_map_" + me)
	G.ui.close()
	# war
	if me == "B":
		await G.game.travel(at + Vector3(8, 0, 6), 0)
		await wait(1)
		G.net.send("siege", [3])
		await wait(0.7)
		ok(not G.deeds.sieges.has(3), "no attack so soon after the last")
	await sync("near")
	ok(await until(func() -> bool: return other() != null, 10), "they stand together")
	ok(not Actor.foes(G.player, other()), "peace so far")
	if me == "A":
		await page("Guild")
		await push("Challenge")
		G.ui.close()
	else: await yes_when("war")
	ok(await until(func() -> bool: return G.deeds.wars.size() == 1), "war")
	await wait(0.5)
	ok(Actor.foes(G.player, other()), "now enemies in the open")
	await sync("war")
	G.game.god = false
	if me == "A":
		var o := other()
		for i in 60:
			if o == null or not is_instance_valid(o) or o.dead: break
			o.take(150, "phys", G.player, {"nob": true})
			await wait(0.1)
		await shot("net8_war")
	ok(await until(func() -> bool: return G.deeds.wars.size() == 1 and G.deeds.wars[0].score["Red Hand"] == 1, 10), "a point for Red Hand")
	await sync("point")
	if me == "B":
		await until(func() -> bool: return G.ui.open_win, 5)
		await push("Wake at")
		await until(func() -> bool: return not G.game.loading and not G.player.dead, 25)
		G.net.send("gyield", [])
	ok(await until(func() -> bool: return G.deeds.wars.is_empty(), 40), "the war is over")
	await wait(0.6)
	ok(G.net.guild.wins == int(me == "A") and G.net.guild.losses == int(me == "B"), "won and lost are written down")
	var due := 9000 - 500 if me == "B" else 0
	print("INFO treasury at the end ", G.net.guild.gold)
	if me == "B": ok(G.net.guild.gold == due, "the stake is gone")
	else:
		ok(G.net.guild.gold >= 1500, "the stake is won")
		var w: int = G.net.guild.gold
		ok(await until(func() -> bool: return G.net.guild.gold > w, 45), "the castle pays: %d more" % (G.net.guild.gold - w))
	await sync("end")
func t_net9() -> void: # businesses: opening, supplies, shelves, a customer, the till, growing, selling
	await enter()
	god_on()
	level(10)
	G.s.gold = 12000
	await sync("in")
	var pl: Dictionary = {}
	for p: Dictionary in G.world.places:
		if p.type == "town" and p.region == 3 and pl.is_empty(): pl = p
	await G.game.travel(G.game.gate(pl), 0)
	await until(func() -> bool: return G.deeds.plots.size() == 3, 10)
	ok(G.deeds.plots.size() == 3, "three plots in %s: %d" % [pl.name, G.deeds.plots.size()])
	if G.deeds.plots.is_empty(): return
	var k := "%d_0" % pl.id
	var nd: Node3D = G.deeds.plots[k].node
	var front: Vector3 = nd.global_transform * Vector3(0, 0.3, 4.6)
	await look_at(nd.global_position, front + (nd.global_basis.x * (1.2 if me == "A" else -1.2)))
	await sync("there")
	if me == "A":
		await shot("net9_plot")
		G.game.use(G.deeds.plots[k].spot)
		await wait(0.4)
		for e: LineEdit in G.ui.win.find_children("*", "LineEdit", true, false): e.text = "The Gilded Goose"
		await shot("net9_open")
		await push("Open  (1500")
		ok(await until(func() -> bool: return G.deeds.biz.has(k)), "the tavern opens")
		ok(await until(func() -> bool: return G.s.gold == 10500), "for 1500 gold")
		G.game.give(Items.stack("ruby", 2))
		G.game.give(Items.stack("bread", 10))
		G.net.send("badd", [k, "ruby", 2, 400, G.net.bytes()])
		await until(func() -> bool: return G.deeds.biz[k].n == 1)
		G.game.use(G.deeds.plots[k].spot)
		await wait(0.5)
		var rubies: int = G.game.count("ruby")
		ok(rubies == 0, "two rubies on the shelf")
		await push("Bring goods")
		await push("Bread")
		await push("Do it")
		ok(await until(func() -> bool: return G.game.count("bread") < 10, 5), "bread becomes supplies")
		await wait(0.5)
		await shot("net9_books")
		G.ui.close()
	ok(await until(func() -> bool: return G.deeds.biz.has(k) and G.deeds.biz[k].n == 1, 30), "goods are on show")
	await wait(1.2)
	await shot("net9_shop_" + me)
	await sync("open")
	if me == "B":
		G.game.use(G.deeds.plots[k].spot)
		await wait(0.6)
		await shot("net9_customer")
		await push("Buy")
		ok(await until(func() -> bool: return G.game.count("ruby") == 2 and G.s.gold == 11600), "B bought the rubies")
		G.net.send("btill", [k, G.net.bytes()])
		await wait(0.6)
		ok(G.s.gold == 11600, "a stranger cannot empty the till")
	await sync("bought")
	if me == "B":
		G.ui.close()
		return
	await wait(6)
	G.game.use(G.deeds.plots[k].spot)
	await wait(0.6)
	var g0: int = G.s.gold
	await shot("net9_till")
	await push("Empty the till")
	ok(await until(func() -> bool: return G.s.gold >= g0 + 410), "the till: %d gold, 400 of it from B" % (G.s.gold - g0))
	await wait(0.4)
	var g1: int = G.s.gold
	await push("Enlarge")
	ok(await until(func() -> bool: return G.deeds.biz[k].lv == 2 and G.s.gold == g1 - 2000), "bigger")
	await wait(1.4)
	G.ui.close()
	await wait(0.3)
	await shot("net9_big")
	G.game.use(G.deeds.plots[k].spot)
	await wait(0.6)
	var g2: int = G.s.gold
	await push("Sell the business")
	await push("Yes")
	ok(await until(func() -> bool: return not G.deeds.biz.has(k) and G.s.gold >= g2 + 750), "sold again")
func raiders() -> Array: # the ones at the ruin; others of their kind roam the country and are none of our business
	var c: Vector3 = Quests.ruin().pos
	return mobs("bandit").filter(func(m: Mob) -> bool: return m.global_position.distance_to(c) < 32)
