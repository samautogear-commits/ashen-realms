class_name Quests
# Quests are plain data in the save: {id, n, d, main, st, cnt, stages:[{t, txt, place|pos, ...}], gold, xp}.
const RULER := ["Jarl Hrodwyn Ice-Mantle", "Lady Sylmira of the Boughs", "Reeve Odrick Mire", "Queen Ysolde of Aldermere", "Forgemaster Kaelra", "Harbourmaster Brannoc", "Thane Durgrim Deepdelver", "Commander Ilse Varn", "Lord Aurelio Goldmantle", "Chief Skarra Stormborn"]
const FAC := ["Silver Vanguard", "Wildborn", "Crimson Court", "Royal Legion", "Dragonwardens", "Gilded Rats", "Arcane Covenant", "Brotherhood of Ash", "Free Companies", "Midnight Hand"]
const FTXT := {"Silver Vanguard": ["Warriors sworn to stand in front.", "+8% melee damage"], "Wildborn": ["We carry the wolf. It carries us.", "+8% speed"], "Crimson Court": ["Eternity has manners, and dues.", "+4 health stolen per hit"], "Royal Legion": ["The Queen's shield between farm and fire.", "+25 armour"], "Dragonwardens": ["Someone has to go up the mountain.", "+20% fire resistance"], "Gilded Rats": ["What is locked is merely waiting.", "15% harder to detect"], "Arcane Covenant": ["Knowledge, carefully labelled.", "+10% spell power"], "Brotherhood of Ash": ["The dead have so much to say.", "+40 mana"], "Free Companies": ["Paid in advance. Always in advance.", "+35 health"], "Midnight Hand": ["No one hears us arrive. No one hears you leave.", "+8% critical chance"]}
const RANK := ["Outsider", "Initiate", "Sworn", "Veteran", "Captain", "Champion"]
static func city(r: int) -> Dictionary:
	for p: Dictionary in G.world.places:
		if p.type == "city" and p.region == r:
			return p
	return {}
static func arena(b: String) -> Dictionary:
	for p: Dictionary in G.world.places:
		if p.type == "arena" and p.sub == b:
			return p
	return {}
static func ruin() -> Dictionary:
	for p: Dictionary in G.world.places:
		if p.type == "ruin":
			return p
	return {}
static func near(types: Array, at: Vector3, skip := 0, seed_ := 0) -> Dictionary:
	var a: Array = G.world.places.filter(func(p: Dictionary) -> bool: return p.type in types and p.sub != "under")
	a.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return x.pos.distance_squared_to(at) < y.pos.distance_squared_to(at))
	return a[mini(a.size() - 1, skip + (seed_ % 5 if seed_ else 0))]
static func boss_st(b: String, txt: String) -> Dictionary:
	return {"t": "boss", "b": b, "place": arena(b).id, "txt": txt}
static func ruler_st(r: int, txt: String, say: Array, opts := []) -> Dictionary:
	return {"t": "talk", "who": "ruler", "place": city(r).id, "txt": txt, "say": say, "opts": opts}
static func main(i: int) -> Dictionary:  # the campaign, The Walking Mountain
	var q := Camp.chapter(i)
	return q if not q.is_empty() else Saga.main(i)
static func start(q: Dictionary) -> void:
	if q.is_empty() or G.s.q.has(q.id):
		return
	G.s.q[q.id] = q
	if G.s.track == "" or q.main:
		G.s.track = q.id
	if q.main and Camp.ACT.has(q.i):
		G.ui.banner(Camp.ACT[q.i][0], Camp.ACT[q.i][1])
	if q.main and q.get("i", 0) not in [12, 23]: Orrun.soon(9.0)  # he is never far from the story
	G.ui.banner(q.n, "Quest started")
	enter(q)
	G.sfx("quest")
static func enter(q: Dictionary) -> void:  # a new stage begins
	var s := cur(q)
	if s.get("t", "") == "talk" and Camp.NAMED.has(s.who): G.game.cast(s)
	if s.get("t", "") == "clear" and G.s.cleared.has("p%d_d" % s.place):
		G.s.cleared.erase("p%d_d" % s.place)
	if s.get("t", "") == "clear":
		G.s.cleared.erase(str(s.place))
	if s.get("t", "") == "multi":
		for k: String in s.subs:
			var b := Saga.sub(k)
			b.parent = q.id
			G.s.q[b.id] = b
			enter(b)
			G.ui.toast("New task: " + b.n, Color(0.7, 0.88, 1))
		G.s.track = s.subs[0]
static func cur(q: Dictionary) -> Dictionary:
	return q.stages[q.st] if q.st < q.stages.size() else {}
static func at(s: Dictionary) -> Vector3:
	if s.get("t", "") == "talk":  # lead to the person, if they are out and about
		for a in G.actors:
			if a is Mob and not a.gone and a.npc.get("place", -1) == s.place and String(a.npc.role).trim_suffix("_in") == s.who and (not s.has("npc") or s.npc == a.npc.id) and (not s.has("k") or s.k == a.npc.get("k", -1)):
				return a.global_position
	if s.get("t", "") == "talk" and not G.inside:  # lead to the right door once the town is near
		var st: Site = G.world.sites.get(int(s.place))
		if st:
			for h: Dictionary in st.homes:
				if h.kind == Saga.HOUSE.get(s.who, "-"):
					return h.out
	return s.pos if s.has("pos") else G.world.places[int(s.place)].pos if s.has("place") else Vector3.INF
static func advance(q: Dictionary) -> void:
	var was := cur(q)
	for k: String in was.get("take", {}):
		G.game.take_item(k, was.take[k])
	for k: String in was.get("give", {}):
		G.game.give(Items.unique(k) if k == "keyblade" else Items.stack(k, was.give[k]))
	q.st += 1
	q.cnt = 0
	while q.st < q.stages.size() and q.stages[q.st].has("if") and not Camp.holds(q.stages[q.st]["if"]): q.st += 1  # a road that was not taken
	if q.st >= q.stages.size():
		finish(q)
	else:
		enter(q)
		G.ui.toast("New objective: " + cur(q).txt, Color(1, 0.86, 0.5))
		G.sfx("quest", Vector3.INF, -8, 1.4)
		if cur(q).t == "choice":
			G.game.get_tree().create_timer(2.5).timeout.connect(func() -> void: G.ui.story(q))
static func finish(q: Dictionary) -> void:
	G.s.q.erase(q.id)
	G.s.done[q.id] = G.day()
	if q.has("take"):
		G.game.take_item(q.take[0], q.take[1])
	G.s.gold += q.gold
	G.player.xp(q.xp)
	G.ui.banner(q.n, "Quest complete   +%d gold" % q.gold)
	G.sfx("level", Vector3.INF, -3, 0.8)
	if G.s.track == q.id:
		G.s.track = ""
	Plight.ended(q)
	Learn.done(q)
	for a: Dictionary in G.s.allies:
		a.like = a.get("like", 0) + 4
	if q.has("fac"):
		var r: int = G.s.fac.get(q.fac, 1)
		if r < 5:
			G.s.fac[q.fac] = r + 1
			G.ui.toast("%s: you are now %s" % [q.fac, RANK[r + 1]], Color(1, 0.86, 0.5))
			G.game.give(Items.gear(G.s.lv + r * 2, G.rng, 0.5 + r * 0.12))
			G.player.recalc()
			if r + 1 == 3:
				G.ui.toast("Faction gift: " + FTXT[q.fac][1], Color(0.7, 0.9, 0.6))
	if q.has("npc"):
		G.game.remember(q.npc, 25)
	if q.main:
		if q.i == 0:
			G.game.learn("Raise Fallen")
			G.game.give(Items.stack("hp1", 3))
		if q.i == 10 and "elk" not in G.s.mounts:
			G.s.mounts.append("elk")
			G.ui.toast("The great elk has followed you down the mountain. Press H to ride it.", Color(1, 0.86, 0.5))
			G.s.mount = "elk"
		if Camp.NEXT.has(q.i):
			start(main(Camp.NEXT[q.i]))
		elif q.i == 23:
			if Camp.ending() != "": G.game.get_tree().create_timer(3.0).timeout.connect(func() -> void: G.ui.credits(Camp.ending()))
	if q.has("parent") and G.s.q.has(q.parent):
		var up: Dictionary = G.s.q[q.parent]
		up.cnt += 1
		G.ui.toast("%s  %d / %d" % [cur(up).txt, up.cnt, cur(up).n], Color(1, 0.86, 0.5))
		if up.cnt >= cur(up).n:
			G.s.track = up.id
			advance(up)
		else:
			for o: Dictionary in G.s.q.values():
				if o.get("parent", "") == q.parent:
					G.s.track = o.id
					break
	for k: String in G.s.q:
		if G.s.track == "":
			G.s.track = k
static func on(ev: String, x: Variant) -> void:
	for q: Dictionary in G.s.q.values():
		var s := cur(q)
		if s.is_empty():
			continue
		match [ev, s.t]:
			["kill", "kill"]:
				var m: Mob = x
				if (s.has("team") and m.team == s.team or s.has("mob") and m.id == s.mob) and (not s.has("place") or m.global_position.distance_to(at(s)) < 130 or G.inside):
					q.cnt += 1
					G.ui.toast("%s  %d / %d" % [s.txt, q.cnt, s.n])
					if q.cnt >= s.n:
						advance(q)
			["kill", "fetch"]:
				if x.id in s.mobs:
					q.cnt += 1
					G.game.give(Items.stack(s.item), true)
					G.ui.toast("You take a %s from the body  %d / %d" % [Items.D[s.item].n, q.cnt, s.n], Color(0.75, 0.88, 1))
					if q.cnt >= s.n:
						advance(q)
			["kill", "guard"]:
				if x.get_meta("quest", "") == q.id:
					q.cnt += 1
					G.ui.toast("%s  %d / %d" % [s.txt, q.cnt, s.n])
					if q.cnt >= s.n:
						advance(q)
			["reach", "guard"]:
				G.game.guards(q, s)
			["kill", "boss"]:
				if x.boss == s.b:
					advance(q)
			["kill", "keep"]:
				if x.chief and G.inside and G.inside.key == "p%d_k" % s.place:
					advance(q)
			["kill", "clear"]:
				if x.chief and (G.inside and G.inside.key.begins_with("p%d_" % s.place) or not G.inside and x.global_position.distance_to(at(s)) < 60):
					advance(q)
			["reach", "goto"]:
				if not G.inside and G.player.global_position.distance_to(at(s)) < s.get("r", 25.0):
					advance(q)
			["reach", "boss"]:
				if G.s.bosses.has(s.b):
					advance(q)
			["have", "have"]:
				if G.game.count(s.item) >= s.n:
					q.cnt = s.n
					advance(q)
static func talk_stage(n: Dictionary) -> Dictionary:  # quest waiting on this person
	for q: Dictionary in G.s.q.values():
		var s := cur(q)
		if s.get("t", "") == "talk" and s.place == n.get("place", -1) and s.who == String(n.role).trim_suffix("_in") and (not s.has("npc") or s.npc == n.id) and (not s.has("k") or s.k == n.get("k", -1)):
			return q
	return {}
static func side(at_: Vector3, r: RandomNumberGenerator, o := {}) -> Dictionary:  # one generated job
	var k := r.randi() % (9 if G.s.lv >= 6 else 8)
	var id := "s%d_%d" % [int(G.s.time * 100), r.randi() % 99999]
	var q := {"id": id, "main": false, "st": 0, "cnt": 0, "gold": 40 + G.s.lv * 14 + r.randi() % 40, "xp": 60 + G.s.lv * 24}
	var who := Names.full(r)
	match k:
		0:
			var p := near(["camp"], at_, 0, r.randi())
			q.n = "Bounty: " + p.name
			q.d = "%s's wagons were burned from %s. The town will pay to see its leader dead." % [who, p.name]
			q.stages = [{"t": "clear", "place": p.id, "txt": "Kill the leader of " + p.name}]
		1, 2:
			var p := near(["dungeon"], at_, 0, r.randi())
			q.n = "The " + p.name.get_slice(" of the ", 1) + " Below"
			q.d = "Something has settled in the %s and comes out at night. %s has already lost a brother to it." % [p.name, who]
			q.stages = [{"t": "clear", "place": p.id, "txt": "Destroy whatever rules the " + p.name}]
		3:
			var m: String = G.pick(["wolf", "spider", "boar", "bear"] if G.s.lv < 9 else ["dire", "bear", "troll", "skeleton"], r)
			q.n = "Cull: " + Mobs.def(m).n
			q.d = "They have grown bold near the road. Bring the number down."
			q.stages = [{"t": "kill", "mob": m, "n": 3 + r.randi() % 3, "txt": "Kill %ss" % Mobs.def(m).n}]
		4:
			var it: String = G.pick(["petal", "hide", "silk", "ore", "glowcap"], r)
			var n := 3 + r.randi() % 3
			q.n = "Wanted: " + Items.D[it].n
			q.d = "%s needs %d and has no wish to go and find them." % [who, n]
			q.stages = [{"t": "have", "item": it, "n": n, "txt": "Gather %d %s" % [n, Items.D[it].n]}]
			q.take = [it, n]
		5:
			var p := near(["town", "city"], at_, 1, r.randi())
			q.n = "A Letter to " + p.name
			q.d = "Sealed, urgent, and already late. Deliver it to %s." % p.name
			q.stages = [{"t": "goto", "place": p.id, "r": 30.0, "txt": "Deliver the letter to " + p.name}]
		6:
			var p := near(["shrine"], at_, 0, r.randi())
			var f: String = G.pick(["ghost", "skeleton", "cultist"], r)
			q.n = "Unquiet: " + p.name
			q.d = "There is singing at the %s after dark, and nobody goes there. %s will pay to have it stopped." % [p.name, who]
			q.stages = [{"t": "place", "place": p.id, "item": "", "txt": "Light the altar at the " + p.name}, {"t": "guard", "place": p.id, "foe": f, "n": 2 + r.randi() % 3, "txt": "Fight off what answers"}]
		7:
			var c: Array = G.pick([[["wolf", "dire"], "fang", "Beast Fangs"], [["spider"], "venom", "Venom Glands"], [["skeleton", "skelarch"], "bonedust", "Bone Dust"], [["bear", "boar"], "hide", "Hides"]], r)
			var n := 3 + r.randi() % 3
			q.n = "Trophies: " + c[2]
			q.d = "%s collects them, and pays well, and does not say what for." % who
			q.stages = [{"t": "fetch", "mobs": c[0], "item": c[1], "n": n, "txt": "Hunt for " + c[2]}]
			q.take = [c[1], n]
		8:
			var p := near(["castle"], at_, 0, r.randi())
			var lord := Names.full(r)
			q.n = "The Usurper of " + p.name
			q.d = "%s has taken %s and is taxing the road. The rightful owners are too few, and too polite." % [lord, p.name]
			q.stages = [{"t": "keep", "place": p.id, "who": lord, "txt": "Storm %s and defeat %s" % [p.name, lord]}]
			q.gold = int(q.gold * 1.6)
	q.merge(o, true)
	return q
