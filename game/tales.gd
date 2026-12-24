class_name Tales
# The side stories of the towns, read from tales.txt: one line each, written by hand. See the first line there for the order of the fields.
# Tasks: D dungeon, C camp, K kill, F take from bodies, H bring, S lay down at a shrine, G stand guard there, T talk to somebody.
const POST := {"city": {"citizen": 6, "guard": 0, "merchant": 80}, "town": {"citizen": 2, "guard": 0, "merchant": 80, "farmer": 3}}
static var by := {}  # place id -> [tale]
static var all := 0
static func setup() -> void:
	if all > 0:
		return
	for l: String in FileAccess.get_file_as_string("res://tales.txt").split("\n"):
		l = l.strip_edges()
		if l == "" or l.begins_with("#"):
			continue
		var a := l.split("|")
		var p := int(a[0])
		if not by.has(p):
			by[p] = []
		var j := 0
		for t: Dictionary in by[p]:
			if t.who == a[1]:
				j += 1
		by[p].append({"id": "tale_" + a[2].to_snake_case(), "p": p, "who": a[1], "j": j, "n": a[2], "d": a[3], "ask": a[4], "st": a[5], "end": a[6], "rw": a[7] if a.size() > 7 else "", "ch": a[8] if a.size() > 8 else ""})
		all += 1
static func names(t: String, p: Dictionary) -> String:
	for k: String in ["d", "c", "s"]:
		for i in 3:
			var h := "{%s%d}" % [k, i]
			if h in t:
				t = t.replace(h, spot(k, i, p).name)
	return t
static func spot(k: String, i: int, p: Dictionary) -> Dictionary:
	return Quests.near([{"d": "dungeon", "c": "camp", "s": "shrine"}[k]], p.pos, i)
static func offer(n: Dictionary) -> Dictionary:  # the story this person has to tell, if it has not been told yet
	setup()
	var L: Array = by.get(int(n.get("place", -1)), [])
	var r := String(n.get("role", "")).trim_suffix("_in")
	for t: Dictionary in L:
		if t.who != r or G.s.done.has(t.id) or G.s.q.has(t.id):
			continue
		var type: String = G.world.places[t.p].type
		if POST[type].has(r) and int(n.seed) % 1000 != (4 if t.p == 6 and r == "citizen" else POST[type][r]) + t.j * (2 if type == "town" else 1):
			continue
		return t
	return {}
static func open_at(p: int) -> Array:
	setup()
	return by.get(p, []).filter(func(t: Dictionary) -> bool: return not G.s.done.has(t.id) and not G.s.q.has(t.id))
static func told() -> int:
	var n := 0
	for k: String in G.s.done:
		if k.begins_with("tale_"):
			n += 1
	return n
static func level(t: Dictionary) -> int:
	var l: int = G.world.places[t.p].lv
	for s: String in String(t.st).split(";"):
		var a := s.split(":")
		if a[0] in ["D", "C"]:
			l = maxi(l, spot(a[0].to_lower(), int(a[1]), G.world.places[t.p]).lv)
	return G.game.scaled(l)
static func build(t: Dictionary, npc := "") -> Dictionary:
	var p: Dictionary = G.world.places[t.p]
	var st: Array = []
	var owe := {}
	for s: String in String(t.st).split(";"):
		var a := s.split(":")
		var tx := names(a[-1], p)
		match a[0]:
			"D", "C":
				st.append({"t": "clear", "place": spot(a[0].to_lower(), int(a[1]), p).id, "txt": tx})
			"K":
				st.append({"t": "kill", "mob": a[1], "n": int(a[2]), "txt": tx})
			"F":
				st.append({"t": "fetch", "mobs": Array(a[1].split(",")), "item": a[2], "n": int(a[3]), "txt": tx})
				owe[a[2]] = int(a[3])
			"H":
				st.append({"t": "have", "item": a[1], "n": int(a[2]), "txt": tx})
				owe[a[1]] = int(a[2])
			"S":
				var x := {"t": "place", "place": spot("s", int(a[1]), p).id, "item": "", "txt": tx}
				if a[2] != "":
					var b := a[2].split("*")
					x.item = b[0]
					x.take = {b[0]: int(b[1])}
					owe.erase(b[0])
				st.append(x)
			"G":
				st.append({"t": "guard", "place": spot("s", int(a[1]), p).id, "foe": a[2], "n": int(a[3]), "txt": tx})
			"T":
				var to := int(a[1]) if a[1] != "" else int(t.p)
				st.append({"t": "talk", "who": a[2], "place": to, "txt": a[3], "say": Array(names(a[4], p).split("~"))})
	var e := {"t": "talk", "who": t.who, "place": t.p, "txt": "Return to the %s in %s" % [ROLE.get(t.who, t.who), p.name], "say": Array(names(t.end, p).split("~")), "take": owe, "give": {}}
	if npc != "" and POST[p.type].has(t.who):
		e.npc = npc
	var lv := maxi(G.s.lv, level(t))
	var gold := 50 + lv * 16 + st.size() * 20
	if t.rw == "gold":
		gold *= 2
	elif t.rw != "":
		var b: PackedStringArray = t.rw.split("*")
		e.give[b[0]] = int(b[1]) if b.size() > 1 else 1
	if t.ch != "":
		e.opts = []
		for o: String in t.ch.split("^"):
			e.opts.append(Array(o.split("=")))
	st.append(e)
	return {"id": t.id, "n": t.n, "d": names(t.d, p), "main": false, "st": 0, "cnt": 0, "stages": st, "gold": gold, "xp": 60 + lv * 26 + st.size() * 30, "tale": true}
const ROLE := {"apothecary": "apothecary", "trader": "shopkeeper", "guildmaster": "guildmaster", "mage": "scholar"}
