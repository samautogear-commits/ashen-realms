class_name Plight
# People in trouble, standing in the open beside it.  Every town, castle road and shrine has some; when one has been helped, another turns up a day later.
# id, name of the work, who (cloth colour), what stands about, ask, ask 2, thanks, the task
const T := [
	["wagon", "The Burned Wagon", Color(0.5, 0.36, 0.22), "wagon", "You! With the legs! Come here and look at this. That was a wagon. This morning it had four wheels and a horse.", "They came down out of their camp, laughing. The laughing is what I mind. Go and see to the one who leads them.", "They ran? All of them? I am going to sleep tonight. Here. Take it, before I count it.", "camp"],
	["grave", "A Grave Too Early", Color(0.2, 0.2, 0.24), "grave", "Do not step there. That is my brother. He is not very deep, the ground is hard.", "He went down into the dark to earn a wedding ring. Something down there does not let people leave. I want it dead. I do not want to hear how.", "Then he can rest. So can I, perhaps. He would have liked you. He liked everybody. That was the trouble.", "dungeon"],
	["sheep", "Wolves at the Fold", Color(0.55, 0.48, 0.3), "sheep", "Look at them. Six ewes. I had names for them. I will not tell you the names.", "It is not the hunger I mind, it is the manners. Wolves. Close by, and getting bolder. Thin them out for me.", "Quiet all night! I heard a sheep cough. Best sound in the world. This is for you.", "wolf"],
	["cellar", "Eight Legs Each", Color(0.45, 0.3, 0.4), "webs", "Do you see the web? That was not there at breakfast. I am not going back in until somebody does something.", "Spiders. The size of a dog. A good dog, too. Kill some of them, and the rest may take the hint.", "I swept for three hours and only screamed twice. You are a treasure. Here.", "spider"],
	["sick", "The Fever Bed", Color(0.75, 0.72, 0.65), "cot", "Hush, please. He is asleep at last. He has been burning since yesterday.", "Moonpetal brings a fever down. It grows out in the meadows, pale, and it glows a little. I cannot leave him. Will you go?", "He opened his eyes, and asked for soup. Soup! You did that. Take this, I beg you.", "petal"],
	["forge", "A Cold Forge", Color(0.35, 0.28, 0.24), "forge", "Hear that? No. Nothing. That is a smith with no iron, my friend. It is a terrible sound.", "There is ore in the hills, in the grey rocks with the bright veins. Bring me some, before I start hammering the furniture.", "Look at that colour! She will be roaring by noon. Your pay, and my thanks.", "ore"],
	["tent", "Half a Tent", Color(0.55, 0.42, 0.26), "tent", "This is a tent. I know. It is mostly sky.", "I need hides. Bear, boar, anything with a thick coat and a bad temper. The rain is coming, and I am on the wrong side of it.", "Oh, that is a proper hide. I shall be dry and smell awful. Splendid. Here you are.", "hide"],
	["ankle", "The Late Letter", Color(0.24, 0.4, 0.5), "stone", "Ah! A person who can walk! I have turned my ankle, and I have a letter that should have been there two days ago.", "It has three seals on it. Nobody puts three seals on good news. Please. Take it the rest of the way.", "They sent word that it came. I still have my post, and my head. This is your share.", "letter"],
	["pilgrim", "Singing After Dark", Color(0.8, 0.76, 0.62), "candles", "Have you been to the shrine? No? Do not go after dark. There is singing. There is nobody there, and there is singing.", "If somebody were to light the altar again, I think they would come out and object. You look like a person who can deal with an objection.", "It was quiet when I went. Just the wind, and one owl. Bless you, traveller.", "shrine"],
	["heir", "Turned Out of Doors", Color(0.5, 0.16, 0.2), "bags", "You are looking at the rightful owner of that castle. These are my bags. That is my chair. It is raining on my chair, or it will be.", "A brute walked in, sat down at my table, and finished my supper. Throw them out. I would do it, but I have a bad back.", "My own bed! They had worn my slippers. I have burned the slippers. This is what I owe you, and more.", "castle"],
	["broth", "A Broth for the Little One", Color(0.6, 0.5, 0.42), "cauldron", "Smell that. It should smell of the forest floor. It smells of hot water and regret.", "It wants glowcaps. The blue ones, that grow in the shade of old trees. My little girl will not eat, and she always ate this.", "She had two bowls, and then she asked me why I was crying. Here. Go on, take it.", "glowcap"],
	["scholar", "Bones of Contention", Color(0.24, 0.22, 0.42), "books", "Mind the pages! They are in order. It is not an order you can see, but it is there.", "I am proving that the dead do not walk. It is going badly. I need dust from the bones of some that do.", "Remarkable. It is warm. That should not be warm. My whole third chapter is wrong! Thank you!", "bonedust"],
	["purple", "It Should Not Be Purple", Color(0.4, 0.26, 0.5), "purple", "Stand back. Further. It has only gone off twice today.", "It should be green. It wants spider venom to settle it. Fresh, if you can, and in whole glands. Do not squeeze.", "Green! Beautiful, sickly green! I could kiss you, but my lips are numb. Money, then.", "venom"],
	["bear", "The One That Got Up Again", Color(0.36, 0.42, 0.26), "trap", "See this trap? It held a bear. For about as long as it takes to say so.", "I am not a brave man any more, and I only have the one good arm. They are too close to the houses. Would you?", "Down? Truly down? Last time it got up again. Here, you have earned every coin.", "bear"],
	["deserter", "What Is Left of the Watch", Color(0.42, 0.42, 0.46), "shields", "There were nine of us at dawn. Sit with me a moment. No. There is no time to sit.", "Their camp is not far. We hurt them, but the chief got back on his feet. Finish it. For the other eight.", "Then it was not for nothing. I shall tell their families that. It helps. A little, it helps.", "camp"],
	["mine", "They Dug Too Politely", Color(0.4, 0.34, 0.3), "cart", "Hear that knocking? We thought it was the other shift. There is no other shift.", "We broke through into something old, and something came up to complain. I have men who will not go near a cellar. Kill whatever is in charge down there.", "No knocking! I put my ear to the rock for an hour. My wife thinks I have gone soft. Here is your pay.", "dungeon"],
	["stall", "Nothing Left to Sell", Color(0.6, 0.44, 0.2), "stall", "Fine cloth! Good knives! Honey! That is what I would be shouting, if I had any.", "Robbed. In daylight. They even took the sign. I know which camp they went to, I followed the honey.", "You got them! You are a little sticky. No matter. For you, my friend, a very special price. I pay you.", "camp"],
	["bard", "The Song Must Go On", Color(0.62, 0.28, 0.34), "lute", "Oh, woe. Oh, splinters. Do you know what this was? It was the finest lute in four valleys.", "I am expected tomorrow, and I cannot go like this. Carry my apology to them. Say it with feeling. Perhaps a small bow.", "They cried? They laughed? Both! You have a gift. Do not take my job. Here.", "letter"],
	["nets", "The Hole in the Net", Color(0.28, 0.42, 0.44), "nets", "That is not a net. That is a hole with some string round it.", "Spider silk is what I need. Stronger than rope, lighter than a promise. The spiders are not using all of it.", "Look at that stitch. A whale could not get out of that. Well. A small whale. Your money.", "silk"],
	["coffin", "An Empty Box", Color(0.16, 0.16, 0.18), "coffin", "Good day. I am looking for a client. He was in this box last night.", "He is not the only one up and about. Skeletons, on the road, bold as you like. Put them back down. I will do the paperwork.", "All present, all lying down. That is how I like them. A pleasure doing business.", "skeleton"],
	["boar", "Who Drank the Barrels", Color(0.6, 0.36, 0.24), "barrels", "Six barrels. Six! And not a man in this town was drunk. Do you know who was drunk? The boars.", "Now they come back every night, looking for more. They have tusks, and no manners at all. Get rid of a few.", "Peace, and dry straw, and nobody singing in the turnips. First cup is yours for ever. And this.", "boar"],
	["goblin", "Smoke in the Hay", Color(0.52, 0.5, 0.28), "burnthay", "That was my winter. All of it. It took a year to grow, and about as long as a song to burn.", "Goblins. Little green ones, with torches, giggling. If a few of them stopped giggling, I would sleep.", "Not a giggle all night. I shall plant again. I always do. Take this, and mind the ashes.", "goblin"],
	["lost", "Have You Seen This Man", Color(0.42, 0.34, 0.5), "table", "You have been on the road. Have you seen a tall man, with a red scarf, who whistles badly? Everybody says no. Nobody says it kindly.", "His sister lives in the next town. If he is anywhere, he is eating her food. Would you go and ask? I must stay here, in case he comes home.", "He was there! Asleep in her chair! I am going to marry that man, and then I am going to shout at him. Thank you.", "letter"],
	["monk", "The Light Went Out", Color(0.7, 0.6, 0.36), "brazier", "Forty years this flame has burned. I looked away to sneeze.", "It has to be lit from the altar at the shrine. But when the altar is lit, things come to look at it. I am seventy. I would like you to go.", "It is lit! It is lit, and nobody needs to know. You will not tell anybody? Bless your quiet mouth.", "shrine"],
	["archer", "Two Bad Shots", Color(0.32, 0.4, 0.28), "targets", "Do you see that target? I have shot at it all day. Do you see any holes? No. Neither do I.", "I told everyone I would bring down a troll. I have a very loud mouth. Do it for me, and we never speak of it.", "You did it. I mean, I did it. We did it! Here, half of the bounty. The bigger half.", "big"]]
static func setup() -> Dictionary:
	if not G.s.has("pl"): G.s.pl = {}
	return G.s.pl
static func round_(p: int, k: int) -> int:  # how many have been helped on this spot; -1: nobody is here today
	var e: Array = setup().get("%d_%d" % [p, k], [0, -9])
	if G.on: return int(e[0])
	return int(e[0]) if G.day() > int(e[1]) or int(e[0]) == 0 else -1
const YARD := [3, 9, 4, 11, 5, 16, 8, 22, 12, 17, 23, 10, 18, 19]  # troubles that fit on a town square
const FIELD := [0, 13, 2, 21, 1, 24, 6, 15, 14, 20, 7]  # and those that belong outside the walls
static func which(p: int, k: int, n: int) -> int:
	var out: bool = k in [2, 3, 6] or G.world.places[p].type in ["castle", "shrine"]
	var L: Array = FIELD if out else YARD
	return L[(p * 5 + k * (1 if out else 3) + n * 4) % L.size()]
static func count(p: Dictionary) -> int:
	return {"city": 8, "town": 5, "castle": 2, "shrine": 1}.get(p.type, 0) if p.get("sub", "") != "under" else 0
static func where(st: Site, k: int) -> Array:  # [place, facing]
	var p := st.place
	var a: float = p.get("a", 0.0)
	var b := Burg.frame(p, 0)
	if p.type in ["city", "town"]:
		var q := Burg.half(p)
		var gx: float = p.rad + 16
		var L: Array = [Vector3(q * 0.24, 0, q * 0.66), Vector3(-q * 0.34, 0, -q * 0.05), Vector3(gx, 0, 7.5), Vector3(-gx, 0, -7.5), Vector3(q * 0.36, 0, -q * 0.10), Vector3(q * 0.60, 0, q * 0.62), Vector3(7.5, 0, gx), Vector3(-q * 0.24, 0, -q * 0.66)]
		var v: Vector3 = L[k]
		return [st.ground(b * v), a + atan2(-v.x, -v.z) if v.length() < p.rad else a + (PI if k == 2 else 0.0 if k == 3 else PI / 2)]
	if p.type == "castle":
		var v := Vector3([-15, 19][k], 0, p.rad + [26, 46][k])
		return [st.ground(b * v), a + [0.9, -0.9][k]]
	return [st.ground(b * Vector3(5.5, 0, 6)), a]
static func scene(st: Site) -> void:  # what stands about: everybody sees it
	for k in count(st.place):
		var n: int = round_(st.place.id, k)
		var w := where(st, k)
		if n < 0 or G.world.water_y(w[0]) > w[0].y: continue
		var g := Geo.new()
		g.xf = Transform3D(Basis(Vector3.UP, float(w[1])), w[0])
		prop(g, T[which(st.place.id, k, n)][3], st.place.region)
		var mi := MeshInstance3D.new()
		mi.mesh = g.mesh()
		mi.material_override = G.world.m_out
		mi.visibility_range_end = 240
		st.node.add_child(mi)
		if g.faces.size() > 2:
			var b := StaticBody3D.new()
			var c := CollisionShape3D.new()
			var s := ConcavePolygonShape3D.new()
			s.set_faces(g.faces)
			c.shape = s
			b.add_child(c)
			st.node.add_child(b)
static func put(st: Site) -> void:  # and the people themselves
	for k in count(st.place):
		var n: int = round_(st.place.id, k)
		var w := where(st, k)
		if n < 0 or G.world.water_y(w[0]) > w[0].y: continue
		var i: int = which(st.place.id, k, n)
		var id := "pl%d_%d_%d" % [st.place.id, k, n]
		var fem: bool = (st.place.id + k * 3 + n) % 2 == 0
		var sd := i * 2 + int(fem)
		var m: Mob = G.game.person("needy", 9000000 + st.place.id * 10 + k, st.place, w[0], {"id": "needy%d" % sd, "job": id, "k": k, "i": i, "post": w[0], "yaw": w[1], "fem": fem, "tint": T[i][2], "name": Names.full(_rng(id))})
		m.rotation.y = w[1]
		m.home = w[0]
		G.game.add_child(m)
		st.actors.append(m)
static func key(d: Dictionary) -> String: return "%d_%d" % [d.place, d.k]
static func qid(d: Dictionary) -> String: return d.job if not G.on else "%s_%d" % [d.job, int(setup().get(key(d), [0, 0])[0])]
static func open(d: Dictionary) -> bool:  # still waiting for somebody
	if not d.has("job"): return false
	var e: Array = setup().get(key(d), [0, -9])
	return not G.s.q.has(qid(d)) and not G.s.done.has(qid(d)) and (int(e[0]) == 0 or G.day() > int(e[1]))
static func talk(m: Mob) -> void:
	var d := m.npc
	var t: Array = T[d.i]
	if G.s.q.has(qid(d)):
		G.ui.say_win(m, WAIT[absi(hash(d.job)) % 4], [["I am on it.", G.ui.close]])
		return
	if not open(d):
		G.ui.say_win(m, OVER[absi(hash(d.job)) % 4], [["Farewell.", G.ui.close]])
		return
	var q := job(d)
	G.ui.say_win(m, t[4], [["What happened? How can I help?", func() -> void:
		G.ui.say_win(m, t[5], [["I will do it.   (%d gold)" % q.gold, func() -> void:
			G.ui.close()
			Quests.start(q)
			G.s.track = q.id], ["Not now.", G.ui.close]])], ["I cannot stop now.", G.ui.close]])
const WAIT := ["Is it done? No. I can see that it is not done. I will wait.", "I am still here. Where else would I be?", "Any news? No? Go carefully, then.", "I keep looking down the road for you. Do not hurry. Well. Hurry a little."]
const OVER := ["You again! Things are better now. That was you.", "I have told everybody about you. Some of them believe me.", "Sit down, if you like. For you there is always room.", "All is well here. It is a strange feeling. I like it."]
const CALL := ["You there! Over here!", "Please! Somebody!", "Traveller! A moment!", "Can you help me?", "Hello! Yes, you!"]
static func book() -> Array:  # every fixed line, for the ready made voices: [voice, words]
	var o: Array = []
	for i in T.size():
		for f in 2:
			for k: int in [4, 5, 6]: o.append([Voice._tone("needy%d" % (i * 2 + f), f == 1), T[i][k]])
	return o
static func _rng(s: String) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = hash(s)
	return r
static func job(d: Dictionary) -> Dictionary:  # the work itself
	var t: Array = T[d.i]
	var p: Dictionary = G.world.places[d.place]
	var r := _rng(d.job)
	var at: Vector3 = p.pos
	var q := {"id": qid(d), "n": t[1], "d": t[4] + " " + t[5], "main": false, "st": 0, "cnt": 0, "gold": 45 + G.s.lv * 15 + r.randi() % 40, "xp": 70 + G.s.lv * 26, "plight": [d.place, d.k]}
	var st: Array = []
	var owe := {}
	var hunt := func(mob: String, n: int) -> void: st.append({"t": "kill", "mob": mob, "n": n, "txt": "Kill %ss" % Mobs.def(mob).n})
	var bring := func(it: String, n: int) -> void:
		st.append({"t": "have", "item": it, "n": n, "txt": "Gather %d %s" % [n, Items.D[it].n]})
		owe[it] = n
	var take := func(ms: Array, it: String, n: int) -> void:
		st.append({"t": "fetch", "mobs": ms, "item": it, "n": n, "txt": "Hunt for %s" % Items.D[it].n})
		owe[it] = n
	match String(t[7]):
		"camp":
			var x := Quests.near(["camp"], at, 0, r.randi())
			st.append({"t": "clear", "place": x.id, "txt": "Kill the leader of " + x.name})
		"dungeon":
			var x := Quests.near(["dungeon"], at, 0, r.randi())
			st.append({"t": "clear", "place": x.id, "txt": "Destroy whatever rules the " + x.name})
		"castle":
			var x := Quests.near(["castle"], at, 0, 0 if p.type == "castle" else r.randi())
			var lord := Names.full(r)
			st.append({"t": "keep", "place": x.id, "who": lord, "txt": "Storm %s and defeat %s" % [x.name, lord]})
			q.gold = int(q.gold * 1.7)
		"shrine":
			var x: Dictionary = p if p.type == "shrine" else Quests.near(["shrine"], at, 0, r.randi())
			st.append({"t": "place", "place": x.id, "item": "", "txt": "Light the altar at the " + x.name})
			st.append({"t": "guard", "place": x.id, "foe": G.pick(["ghost", "skeleton", "cultist"], r), "n": 2 + r.randi() % 3, "txt": "Fight off what answers"})
		"letter":
			var x := Quests.near(["town", "city"], at, 1, r.randi())
			st.append({"t": "goto", "place": x.id, "r": 40.0, "txt": "Go to " + x.name})
		"wolf": hunt.call("wolf" if G.s.lv < 10 else "dire", 3 + r.randi() % 3)
		"spider": hunt.call("spider", 3 + r.randi() % 3)
		"bear": hunt.call("bear", 2 + r.randi() % 2)
		"boar": hunt.call("boar", 3 + r.randi() % 3)
		"skeleton": hunt.call("skeleton", 3 + r.randi() % 3)
		"goblin": hunt.call("goblin", 3 + r.randi() % 3)
		"big": hunt.call("troll" if G.s.lv >= 8 else "bear", 1)
		"petal": bring.call("petal", 3 + r.randi() % 3)
		"ore": bring.call("ore", 3 + r.randi() % 3)
		"glowcap": bring.call("glowcap", 3 + r.randi() % 3)
		"silk": take.call(["spider"], "silk", 3 + r.randi() % 2)
		"hide": take.call(["bear", "boar", "wolf"], "hide", 3 + r.randi() % 2)
		"venom": take.call(["spider"], "venom", 3 + r.randi() % 2)
		"bonedust": take.call(["skeleton", "skelarch"], "bonedust", 3 + r.randi() % 2)
	st.append({"t": "talk", "who": "needy", "npc": d.id, "k": d.k, "place": d.place, "pos": d.post, "txt": "Go back and tell them in " + p.name, "say": [t[6]], "take": owe})
	q.stages = st
	return q
static func ended(q: Dictionary) -> void:
	if not q.has("plight"): return
	var k := "%d_%d" % [q.plight[0], q.plight[1]]
	var e: Array = setup().get(k, [0, -9])
	G.s.pl[k] = [int(e[0]) + 1, G.day()]
static func helped() -> int:
	var n := 0
	for k: String in setup(): n += int(G.s.pl[k][0])
	return n

# ---------- what stands about ----------
static func prop(g: Geo, k: String, rg: int) -> void:  # +z is behind the person
	var o := g.xf
	var at := func(x: float, z: float, a := 0.0, y := 0.0) -> void: g.xf = o * Transform3D(Basis(Vector3.UP, a), Vector3(x, y, z))
	var wheel := func(p: Vector3, r: float, b: Basis) -> void: Buggy.wheel(g, p, r, b)
	match k:
		"wagon":
			at.call(2.2, 0.8, 0.5)
			g.set_mat(17, Color(0.32, 0.26, 0.24))
			g.box(Vector3(0, 0.55, 0), Vector3(1.7, 0.14, 3.0), Basis(Vector3.BACK, 0.28))
			for s: float in [-1.0, 1.0]: g.box(Vector3(s * 0.8, 0.85 - s * 0.24, 0), Vector3(0.1, 0.5, 3.0), Basis(Vector3.BACK, 0.28))
			wheel.call(Vector3(-0.95, 0.5, 1.0), 0.5, Basis(Vector3.UP, PI / 2))
			wheel.call(Vector3(1.9, 0.08, -0.6), 0.5, Basis(Vector3.RIGHT, PI / 2))
			for i in 3: g.box(Vector3(-0.5 + i * 0.5, 1.2, 0.8), Vector3(0.06, 1.2, 0.06), Basis(Vector3.BACK, 0.5 - i * 0.4))
			Kit.fire(g, Vector3(0.2, 0.65, -0.7), 0.7)
			at.call(-1.4, 1.4, 0.8)
			Kit.crate(g, 0.7)
		"grave", "coffin":
			at.call(1.5, 0.3)
			g.set_mat(2, Color(0.75, 0.62, 0.5))
			g.blob(Vector3(0, 0.05, 0), Vector3(0.75, 0.3, 1.3), 5, 0.2)
			g.set_mat(26)
			if k == "grave":
				g.box(Vector3(0, 0.6, 1.25), Vector3(0.12, 1.3, 0.1))
				g.box(Vector3(0, 0.85, 1.25), Vector3(0.7, 0.12, 0.1), Basis.IDENTITY, true)
				g.box(Vector3(-1.1, 0.75, 0.4), Vector3(0.07, 1.4, 0.07), Basis(Vector3.BACK, 0.2))
				g.set_mat(30)
				g.box(Vector3(-0.98, 0.12, 0.4), Vector3(0.3, 0.4, 0.05), Basis(Vector3.BACK, 0.2))
			else:
				at.call(-1.7, 0.4, 0.3)
				Kit.coffin(g, true)
		"sheep":
			for i in 4:
				at.call([1.4, 2.4, -1.5, 1.9][i], [0.4, 1.3, 1.2, -0.7][i], i * 1.3)
				g.set_mat(34, Color(1.0, 0.98, 0.92), 0, 0.7)
				g.blob(Vector3(0, 0.24, 0), Vector3(0.32, 0.27, 0.5), i, 0.12, 8, 5)
				g.set_mat(26, Color(0.4, 0.36, 0.34))
				g.ball(Vector3(0, 0.16, -0.58), Vector3(0.11, 0.12, 0.18), 7, 4)
				for s: float in [-0.12, 0.12]: g.box(Vector3(0.42, 0.12, s * 2), Vector3(0.45, 0.07, 0.07))
		"webs":
			at.call(1.8, 0.6, -0.4)
			Kit.barrel(g)
			at.call(2.7, 0.9, 0.2)
			Kit.crate(g, 1.0)
			g.set_mat(49, Color(1.2, 1.2, 1.2), 0.1)
			for i in 3: g.card(Vector3(-0.4, 0, -0.55 + i * 0.4), 2.6, 2.0, i * 0.5)
		"cot":
			at.call(1.7, 0.2, 0.2)
			Kit.bed(g, Color(0.7, 0.66, 0.55))
			g.set_mat(35, Color(0.8, 0.62, 0.5), 0, 0.6)
			g.ball(Vector3(0, 0.78, 0.8), Vector3(0.14, 0.17, 0.16), 8, 6)
			g.set_mat(32, Color(0.6, 0.55, 0.42))
			g.blob(Vector3(0, 0.62, -0.1), Vector3(0.36, 0.2, 0.85), 2, 0.05)
			at.call(0.55, 1.2)
			g.set_mat(17)
			g.box(Vector3(0, 0.3, 0), Vector3(0.5, 0.6, 0.5))
			g.set_mat(40, Color(0.5, 0.7, 1), 0.2)
			g.cyl(Vector3(0, 0.6, 0), 0.08, 0.05, 0.25, 7)
		"forge":
			at.call(1.9, 0.8, -0.4)
			g.set_mat(64, Color(0.8, 0.78, 0.76))
			g.box(Vector3(0, 0.45, 0), Vector3(1.7, 0.9, 1.2))
			g.set_mat(25, Color(0.6, 0.6, 0.62))
			g.box(Vector3(0, 0.92, 0), Vector3(1.2, 0.08, 0.8))
			at.call(-1.3, 0.2, 0.5)
			Kit.anvil(g)
		"tent":
			at.call(2.4, 1.4, 0.4)
			g.set_mat(26)
			for s: float in [-1.0, 1.0]:
				g.box(Vector3(0.45, 0.9, s * 1.1), Vector3(0.09, 2.2, 0.09), Basis(Vector3.BACK, 0.5))
				g.box(Vector3(-0.45, 0.9, s * 1.1), Vector3(0.09, 2.2, 0.09), Basis(Vector3.BACK, -0.5))
			g.box(Vector3(0, 1.85, 0), Vector3(0.09, 0.09, 2.5), Basis.IDENTITY, true)
			g.set_mat(33, Color(0.75, 0.55, 0.38))
			g.quad(Vector3(-1.0, 0, 1.1), Vector3(0, 0, -1.3), Vector3(1.0, 1.85, 0), true)
			g.quad(Vector3(-1.0, 0, -0.2), Vector3(0, 0, 1.3), Vector3(1.0, 1.85, 0), true)
			at.call(-1.4, 1.0)
			Kit.campfire(g, 0.7)
		"stone":
			at.call(0.9, 0.3)
			g.set_mat(55, Color(0.95, 0.95, 0.92), 0, 1.2)
			g.box(Vector3(0, 0.45, 0), Vector3(0.5, 1.0, 0.3))
			g.cyl(Vector3(0, 0.95, -0.15), 0.01, 0.01, 0.01, 4)
			at.call(-0.9, 0.4, 0.6)
			g.set_mat(33, Color(0.6, 0.42, 0.28), 0, 0.8)
			g.blob(Vector3(0, 0.25, 0), Vector3(0.36, 0.3, 0.24), 3, 0.08)
			g.set_mat(39)
			for i in 4: g.box(Vector3(-0.5 + i * 0.22, 0.04 + i * 0.01, 0.5), Vector3(0.22, 0.02, 0.15), Basis(Vector3.UP, i * 0.7), true)
		"candles", "brazier":
			at.call(1.4, 0.4)
			if k == "brazier":
				g.set_mat(30, Color(0.4, 0.38, 0.4))
				g.tube([[Vector3.ZERO, 0.45, 0.45], [Vector3(0, 0.6, 0), 0.15, 0.15], [Vector3(0, 1.1, 0), 0.6, 0.6], [Vector3(0, 1.3, 0), 0.62, 0.62]], 8)
				g.set_mat(25, Color(0.5, 0.5, 0.5))
				for i in 5: g.blob(Vector3(cos(i * 1.3) * 0.25, 1.32, sin(i * 1.3) * 0.25), Vector3(0.14, 0.1, 0.14), i)
			else:
				Kit.statue(g, 23, 0.6)
			for i in 7:
				at.call(1.4 + cos(i * 0.9) * 0.95, 0.4 + sin(i * 0.9) * 0.95)
				g.set_mat(34, Color(1, 0.95, 0.85))
				var h := 0.12 + (i % 3) * 0.07
				g.cyl(Vector3.ZERO, 0.045, 0.04, h, 6)
				if k == "candles": Kit.fire(g, Vector3(0, h, 0), 0.09)
		"bags":
			at.call(1.5, 0.4, -0.5)
			Kit.chair(g)
			at.call(-1.3, 0.6, 0.3)
			g.set_mat(33, Color(0.6, 0.32, 0.22), 0, 1)
			g.box(Vector3(0, 0.3, 0), Vector3(1.1, 0.55, 0.6))
			g.box(Vector3(0.1, 0.75, 0), Vector3(0.8, 0.34, 0.5), Basis(Vector3.UP, 0.2))
			g.set_mat(31)
			for s: float in [-0.3, 0.3]: g.box(Vector3(s, 0.3, -0.31), Vector3(0.08, 0.14, 0.04))
			at.call(2.3, 1.2)
			Kit.crate(g, 0.8)
		"cauldron", "purple":
			at.call(1.4, 0.4)
			Kit.logs(g, 0.7)
			Kit.fire(g, Vector3(0, 0.05, 0), 0.6)
			g.set_mat(30, Color(0.24, 0.24, 0.26))
			g.tube([[Vector3(0, 0.45, 0), 0.25, 0.25], [Vector3(0, 0.65, 0), 0.5, 0.5], [Vector3(0, 0.95, 0), 0.55, 0.55], [Vector3(0, 1.1, 0), 0.46, 0.46]], 10)
			g.set_mat(12, Color(0.75, 0.25, 1.0) if k == "purple" else Color(0.75, 0.68, 0.5), 0.7 if k == "purple" else 0.05)
			g.cyl(Vector3(0, 1.0, 0), 0.47, 0.47, 0.06, 10)
			g.set_mat(26)
			for i in 3: g.box(Vector3(cos(i * 2.1) * 0.55, 0.9, sin(i * 2.1) * 0.55), Vector3(0.05, 1.9, 0.05), Basis(Vector3(sin(i * 2.1), 0, -cos(i * 2.1)), -0.3))
			if k == "purple":
				at.call(-1.5, 0.6, 0.3)
				Kit.alch(g)
		"books":
			at.call(1.5, 0.5, -0.3)
			Kit.table(g, 1.5, 0.8)
			for i in 14:
				at.call(1.5 + sin(i * 2.4) * (0.4 + i * 0.11) - (1.6 if i > 8 else 0.0), 0.5 + cos(i * 2.4) * (0.3 + i * 0.08), i * 0.8)
				g.set_mat(39 if i % 3 else 33, Color.WHITE if i % 3 else Color(0.55, 0.2, 0.2), 0, 0.8)
				g.box(Vector3(0, 0.05 if i > 4 else 0.9 + (i % 2) * 0.09, 0), Vector3(0.3, 0.08, 0.22))
		"trap":
			at.call(1.3, 0.0, 0.3)
			g.set_mat(30, Color(0.5, 0.46, 0.44))
			for s: float in [-1.0, 1.0]:
				g.box(Vector3(s * 0.4, 0.1, 0), Vector3(0.07, 0.07, 0.9))
				for i in 6: g.tube([[Vector3(s * 0.4, 0.12, -0.4 + i * 0.16), 0.045, 0.045], [Vector3(s * 0.3, 0.3, -0.4 + i * 0.16), 0.005, 0.005]], 4, false)
			g.cyl(Vector3(0, 0.02, 0), 0.2, 0.2, 0.05, 8)
			for i in 5: g.box(Vector3(0.2 + i * 0.17, 0.05, 0.6 + i * 0.05), Vector3(0.14, 0.05, 0.07))
			at.call(-1.4, 0.8)
			Kit.campfire(g, 0.7)
		"shields":
			for i in 5:
				at.call([1.2, 1.9, -1.2, -1.9, 2.6][i], [0.9, 0.2, 0.8, 0.1, 0.9][i], i * 0.8)
				g.set_mat(30, Color(0.7, 0.7, 0.74))
				g.box(Vector3(0, 0.55, 0), Vector3(0.07, 1.1, 0.03), Basis(Vector3.BACK, 0.12 * (i - 2)))
				g.box(Vector3(0, 0.9, 0), Vector3(0.3, 0.05, 0.05), Basis(Vector3.BACK, 0.12 * (i - 2)))
				if i % 2 == 0:
					g.set_mat(45, Sites.CREST[rg])
					g.tube([[Vector3(0.4, 0.35, 0.1), 0.34, 0.34], [Vector3(0.42, 0.36, 0.16), 0.3, 0.3]], 10)
		"cart":
			at.call(1.8, 0.6, 0.6)
			g.set_mat(30, Color(0.5, 0.45, 0.42))
			g.box(Vector3(0, 0.75, 0), Vector3(1.0, 0.75, 1.5))
			for s: float in [-0.5, 0.5]:
				for z: float in [-0.5, 0.5]: wheel.call(Vector3(s, 0.25, z), 0.25, Basis(Vector3.UP, PI / 2))
			g.set_mat(3, Color(0.8, 0.78, 0.8), 0, 1)
			for i in 6: g.blob(Vector3(cos(i * 1.1) * 0.3, 1.18, sin(i * 1.1) * 0.5), Vector3(0.24, 0.2, 0.24), i)
			at.call(-1.4, 0.8, 0.4)
			g.set_mat(26)
			g.box(Vector3(0, 0.6, 0), Vector3(0.08, 1.2, 0.08), Basis(Vector3.BACK, 0.3))
			g.set_mat(30)
			g.box(Vector3(-0.17, 1.15, 0), Vector3(0.8, 0.09, 0.09), Basis(Vector3.BACK, 0.35), true)
		"stall":
			at.call(0, 1.2)
			Kit.stall(g, Color(0.5, 0.42, 0.34))
			at.call(1.9, -0.2, 0.5)
			g.set_mat(17)
			for i in 4: g.box(Vector3(i * 0.22, 0.06, i * 0.13), Vector3(0.7, 0.07, 0.12), Basis(Vector3.UP, i * 0.9), true)
		"lute":
			at.call(1.2, 0.2, 0.7)
			g.set_mat(17, Color(1.2, 0.8, 0.5), 0, 0.7)
			g.ball(Vector3(0, 0.12, 0), Vector3(0.22, 0.1, 0.3), 9, 5)
			g.box(Vector3(0.2, 0.1, -0.5), Vector3(0.07, 0.05, 0.5), Basis(Vector3.UP, 0.7))
			at.call(-1.1, 0.6, 0.3)
			Kit.bench(g)
			g.set_mat(45, Color(0.6, 0.2, 0.4), 0, 0.8)
			g.tube([[Vector3(0.3, 0.5, 0), 0.24, 0.24], [Vector3(0.3, 0.54, 0), 0.13, 0.13], [Vector3(0.3, 0.7, 0), 0.1, 0.1]], 9)
		"nets":
			at.call(1.7, 0.6, 0.2)
			g.set_mat(26)
			for s: float in [-1.2, 1.2]: g.box(Vector3(s, 0.9, 0), Vector3(0.1, 1.9, 0.1))
			g.box(Vector3(0, 1.75, 0), Vector3(2.6, 0.09, 0.09), Basis.IDENTITY, true)
			g.set_mat(49, Color(0.75, 0.68, 0.5))
			g.card(Vector3(-0.35, 0.1, 0.05), 1.7, 1.6, 0.0)
			at.call(-1.3, 0.5)
			Kit.barrel(g)
		"barrels":
			for i in 5:
				at.call([1.3, 2.1, -1.3, 1.8, -2.0][i], [0.8, 0.1, 0.6, 1.5, 1.2][i], i * 1.1)
				if i % 2: Kit.barrel(g)
				else:
					g.xf = g.xf * Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 0.38, -0.5))
					Kit.barrel(g)
			at.call(0.3, -0.7)
			g.set_mat(12, Color(0.8, 0.6, 0.25), 0.0)
			g.cyl(Vector3(0, 0.01, 0), 1.0, 0.9, 0.03, 9)
		"burnthay":
			at.call(1.9, 0.7)
			g.set_mat(18, Color(0.24, 0.2, 0.18))
			g.blob(Vector3(0, 0.35, 0), Vector3(1.3, 0.8, 1.2), 4, 0.25)
			for i in 3: Kit.fire(g, Vector3(cos(i * 2.0) * 0.8, 0.3, sin(i * 2.0) * 0.7), 0.45 + i * 0.2)
			at.call(-1.7, 1.0)
			Burg.hay(g)
		"table":
			at.call(1.3, 0.5, 0.2)
			Kit.table(g, 1.4, 0.8)
			g.set_mat(39)
			for i in 5: g.box(Vector3(-0.5 + i * 0.25, 0.86, sin(i * 2.0) * 0.2), Vector3(0.24, 0.02, 0.32), Basis(Vector3.UP, i * 0.6), true)
			g.set_mat(45, Color(0.75, 0.1, 0.1), 0, 0.8)
			g.box(Vector3(0.2, 0.9, 0.25), Vector3(0.7, 0.05, 0.18), Basis(Vector3.UP, 0.4), true)
		"targets":
			at.call(1.6, 2.2)
			Burg.target(g)
			at.call(-1.5, 2.0)
			Burg.target(g)
			at.call(0.9, 0.4)
			g.set_mat(26)
			for i in 6: g.box(Vector3(i * 0.2 - 0.4, 0.05, (i % 3) * 0.4), Vector3(0.6, 0.03, 0.03), Basis(Vector3.UP, i * 0.9), true)
	g.xf = o
