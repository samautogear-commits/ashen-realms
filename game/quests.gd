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
static func main(i: int) -> Dictionary:  # the campaign, The Awakening of the Ashen Crown
	var a := []
	var n := ""
	var d := ""
	var gold := 100 + i * 90
	var x := 120 + i * 170
	match i:
		0:
			n = "Ashes at Harrow's Rest"
			d = "A dragon has burned the border settlement where you were sleeping. Raiders are picking through what is left."
			a = [{"t": "kill", "n": 3, "place": ruin().id, "team": "bandit", "txt": "Drive off the raiders in the ruins"}, {"t": "talk", "who": "survivor", "place": ruin().id, "txt": "Speak with the survivor by the well", "say": ["You are alive. I counted, and I had counted you among the dead.", "That dragon was no wild beast. It circled the old shrine three times and spoke a name. I heard it. So did you, I think. You went white as milk.", "When those raiders fell, I saw something rise from them, like breath in winter, and it went into you. My grandmother had a word for that. A Rememberer. One who holds the memory of what has died.", "Stand near the fallen and call to them (press Z). Their echoes will answer. And take this. It was the priest's, and he has no more use for it.", "Go to Aldermere. The Queen must hear that Harrow's Rest is gone. The road runs west. Do not sleep near it."]}]
		1:
			n = "A Road to Aldermere"
			d = "Carry word of the dragon to Queen Ysolde."
			a = [ruler_st(3, "Speak with Queen Ysolde in the Great Hall of Aldermere", ["Harrow's Rest. Sixty-one people. I knew the miller.", "You are not the first with such news. Giants are leaving their fires. The dead in the east have begun to march in step. My scholars say one word over and over: seals.", "Seven dragon kings, chained under the mountains by people whose name we have lost. The chain was called the Ashen Crown, and each of its seals has a keeper. If the keepers have gone mad, the seals are already failing.", "A giant called Thromgar has broken the Highland road. He carries a shard of something that burns. Bring it to me, Rememberer. Yes, I know what you are. My chancellor has read about your kind, and does not like what he read."])]
		2:
			n = "The Breaker's Table"
			d = "Thromgar the Mountain Breaker carries a shard of the first seal."
			a = [boss_st("thromgar", "Defeat Thromgar the Mountain Breaker"), ruler_st(3, "Return to Queen Ysolde", ["So it is true. This shard is warm. It is almost breathing.", "Did you hear him, at the end? The echo? Tell me what he remembered.", "...He was guarding it. All these years. Then he was not a monster until something made him one. We should hold on to that."])]
		3:
			n = "The Silent Boughs"
			d = "Eldergrove has stopped sending messengers."
			a = [ruler_st(1, "Speak with Lady Sylmira in Sylthariel", ["You walked in by the road? Then you are lucky or she was not hungry.", "The Mother of Webs kept the second seal and never troubled us. In spring she began taking children. Ours, and then her own.", "End it. Do it quickly. She sang to me once, when I was small and lost."]), Saga.say("apothecary", city(1).id, "Ask the apothecary of Sylthariel how to hurt her", ["She hates fire, everyone will tell you that. What they do not tell you is that she is too wet to burn.", "Bring me three silk glands from her daughters. What makes the silk will carry the flame."]), Saga.fetch(["spider"], "qsilk", 3, "Hunt giant spiders and take their silk glands"), Saga.say("apothecary", city(1).id, "Bring the glands to the apothecary", ["Good. Do not breathe in.", "Firebrand oil. It will find her when you do. She will be weaker before you have even drawn your blade."], {"qsilk": 3}, {"qbrand": 1}), boss_st("webs", "Defeat the Mother of Webs")]
		4:
			n = "Crown or Coin"
			d = "Goldenreach refuses to send soldiers to Aldermere. The realm is close to civil war."
			a = [ruler_st(8, "Hear Lord Goldmantle in Goldenreach", ["The Queen wants my soldiers, my grain, and my signature. In that order, I expect.", "The Free Cities paid for her walls. When Goldenreach burned in my father's day, no banner came south. So tell me, traveller who eats dragons' memories: why should I kneel?"], [["The Queen is right. Stand together under one crown.", "crown", "One crown. Hm. You say it as if it weighs nothing. Very well. My companies march, and I shall remember who asked."], ["You owe her nothing. Stand together as equals.", "free", "Equals! Finally, a person of business. My companies march beside hers, not behind. She will hate it. So will her chancellor."]])]
		5:
			n = "Bells Under Water"
			d = "Ships are lost off the Shattered Coast, and bells ring where there is no tower."
			a = [ruler_st(5, "Speak with Harbourmaster Brannoc in Port Saltspire", ["Three ships since the new moon. The crews came back. That is the trouble. They walked back.", "The old lord of this port bargained with the sea and drowned for it. He keeps the third seal down on the stair. Mind the lightning if you have any. He hates it."]), boss_st("drowned", "Defeat the Drowned Lord on the Drowned Stair")]
		6:
			n = "The Physician of Blackmarsh"
			d = "Azareth the Bloodbound was once a healer. Now he keeps the fourth seal, and a very long list of patients."
			a = [ruler_st(2, "Speak with Reeve Odrick in Mirefen", ["He cured the grey fever. My great-grandmother was in that ward. He cured it by feeding it to himself.", "Folk here still leave him offerings. I will not tell you he does not deserve what you bring. I only ask that you know who it is."]), boss_st("azareth", "Defeat Azareth the Bloodbound"), {"t": "choice", "txt": "Decide what becomes of Azareth's notes", "say": ["Azareth's echo comes to you quietly. A room. Forty beds. A man writing by candlelight with a hand that will not stop shaking.", "His notes are under your fingers. They could cure the grey fever for good. They could also make another Azareth."], "opts": [["Keep the notes and give them to the healers.", "notes", "You fold the pages away. Somewhere, in a memory that is now yours, a tired man puts down his pen."], ["Burn them. Let it end with him.", "burned", "The pages catch at once. The shaking stops. The candle goes out."]]}]
		7:
			n = "It Is Still Holding"
			d = "Deep under Ironvale the dwarves of Hollowdeep built a machine to hold a seal shut with its hands."
			a = [ruler_st(6, "Descend to Deepholm and speak with Thane Durgrim", ["You want to break the Colossus. Sit. Drink. Now say that again, slowly, to the man whose forefather built it.", "...Aye. I have heard it too, at night, through the rock. HOLDING, it says. It was never meant to know it was tired.", "It walked out to the Goldenreach forge when the seal cracked, looking for repair. There is no one left who knows how. Be kind to it, if you can manage that with a weapon."]), boss_st("colossus", "Stop the Iron Colossus")]
		8:
			n = "The Court Is in Session"
			d = "The dead of the Withered Lands march under a king's banner."
			a = [ruler_st(7, "Report to Commander Ilse Varn at Vigil's End", ["Forty-one days without relief, and the reserves I was promised never left the capital. Somebody signed that order. Not the Queen. I know her hand.", "Beyond the wall there is a throne. Every soldier I lose gets up again and kneels to it. End the king and perhaps mine will lie down."]), boss_st("hollowking", "Defeat the Hollow King")]
		9:
			var f := near(["castle"], city(3).pos, 1)
			n = "The Chancellor's Hand"
			d = "Chancellor Orrin Vale held back the reserves and fled the capital with the seal shards."
			a = [ruler_st(3, "Bring Commander Varn's suspicion to Queen Ysolde", ["Orrin. He taught me to read.", "He is gone, and four shards with him. He has taken " + f.name + " with hired swords. He believes the dragons cannot be beaten, only bargained with. He means to give them back their brothers.", "I cannot march on my own chancellor without starting the war he wants. You can."]), {"t": "keep", "place": f.id, "who": "Chancellor Orrin Vale", "txt": "Storm " + f.name + " and stop Chancellor Vale"}]
		10:
			n = "Up the Mountain"
			d = "Varkhul, the Ancient Flame, is awake in the great volcano. It was Varkhul who burned Harrow's Rest."
			a = [ruler_st(4, "Speak with Forgemaster Kaelra in Cinderhold", ["You are the one from the burned village. Good. Then I need not explain what you are for.", "Fire will only make it comfortable. Bring frost, or a great deal of patience. When it flies, get behind the pillars. When it lands, do not be in front.", "The Dragonwardens will light the beacons if you win. If you lose, they will light them anyway."]), boss_st("varkhul", "Slay Varkhul in the Maw")]
		11:
			n = "The Last Council"
			d = "One seal remains. The rulers of the realm have gathered in Stormhall."
			a = [ruler_st(9, "Speak with Chief Skarra at Stormhall", ["All of them under my roof, and only two knives drawn. A good council.", "Nythrax is the eldest. The other six were his chain. We have been cutting his chain, one link at a time. Did you know? I think the chancellor did.", "Perhaps there was no other way. The links were rotten. Now there is no chain, only you, and six kings' memories in your chest. He will want them back."])]
		12:
			n = "Emperor of Ash"
			d = "Nythrax waits at the Ashen Crown, high in Frosthelm."
			a = [boss_st("nythrax", "Defeat Nythrax, Emperor of Ash"), {"t": "choice", "txt": "Decide the fate of the Ashen Crown", "say": ["The snow is very quiet. Seven kings are in you now, and each of them remembers the sky before there was anyone under it.", "The Crown lies in the ash. It is only a circle of dark metal. It would fit."], "opts": [["Take the Crown. Hold the seven yourself, for as long as you last.", "end_keeper", "You put it on. It is heavy, and then it is not. You will not sleep again, and neither will they, and far below you the farms light their lamps one by one, not knowing. THE KEEPER'S ENDING"], ["Break the Crown and let the memories go free.", "end_free", "It breaks like old bread. They leave you all at once, a rush of wings with nothing under them, and for one breath every person in the realm remembers flying. THE OPEN SKY ENDING"], ["Wear the Crown, and rule.", "end_emperor", "The realm wanted one crown. Here it is. In Aldermere the bells begin to ring, then stop, as if someone had thought better of it. You smile. You remember how to smile with a great many teeth. THE ASHEN EMPEROR ENDING"]]}]
		_:
			return Saga.main(i)
	return {"id": "main%d" % i, "n": n, "d": d, "main": true, "st": 0, "cnt": 0, "stages": a, "gold": gold, "xp": x, "i": i}
static func start(q: Dictionary) -> void:
	if q.is_empty() or G.s.q.has(q.id):
		return
	G.s.q[q.id] = q
	if G.s.track == "" or q.main:
		G.s.track = q.id
	if q.main and Saga.ACT.has(q.i):
		G.ui.banner(Saga.ACT[q.i][0], Saga.ACT[q.i][1])
	G.ui.banner(q.n, "Quest started")
	enter(q)
	G.sfx("quest")
static func enter(q: Dictionary) -> void:  # a new stage begins
	var s := cur(q)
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
			if a is Mob and not a.gone and a.npc.get("place", -1) == s.place and String(a.npc.role).trim_suffix("_in") == s.who and (not s.has("npc") or s.npc == a.npc.id):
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
		if q.i == 10 and "wing" not in G.s.mounts:
			G.s.mounts.append("wing")
			G.ui.toast("A young ash dragon has followed you down the mountain. Press H to ride it.", Color(1, 0.86, 0.5))
			G.s.mount = "wing"
		if Saga.NEXT.has(q.i):
			start(main(Saga.NEXT[q.i]))
		elif q.i == 23:
			for e: String in ["end_keeper", "end_free", "end_emperor"]:
				if G.s.flags.has(e):
					G.game.get_tree().create_timer(3.0).timeout.connect(func() -> void: G.ui.credits(e))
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
		if s.get("t", "") == "talk" and s.place == n.get("place", -1) and s.who == String(n.role).trim_suffix("_in") and (not s.has("npc") or s.npc == n.id):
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
