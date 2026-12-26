class_name Hoard
# The room under the map: one chest for every kind of thing, and in them everything there is. Backspace goes in and out.

static func kinds() -> Array:  # [what the sign says, which list]
	var a := [["Helmets", "a:head"], ["Shirts", "a:chest"], ["Trousers", "a:legs"], ["Shoes", "a:feet"], ["Gloves", "a:hands"], ["Shields", "a:shield"], ["Rings", "j:ring"], ["Amulets", "j:amulet"]]
	for t: String in Items.WT: a.append([{"knives": "Throwing Knives", "staff": "Staffs"}.get(t, Items.WT[t][0] + "s"), "w:" + t])
	a.append_array([["Famous Weapons", "u"], ["Potions", "s:potion"], ["Food", "s:food"], ["Herbs and Parts", "s:ingr"], ["Ore and Leather", "s:mat"], ["Gems", "s:gem"], ["Arrows and Tools", "s:ammo,tool"], ["Scrolls and Maps", "s:scroll,map"], ["Books", "b"], ["Spell Books", "t"], ["Odds and Ends", "s:junk"], ["Story Things", "s:quest"], ["Gold", "g"]])
	return a
static func stock(k: String) -> Array:
	var r := RandomNumberGenerator.new()
	r.seed = hash(k)
	var L := []
	var w := k.substr(2)
	match k.left(1):
		"a":
			for m: String in Items.AM: for q in Items.RAR.size(): L.append(Items.armor(w, m, q, Items.AM[m][3], r))
		"w":
			for m: String in Items.WM: for q in Items.RAR.size(): L.append(Items.weapon(w, m, q, Items.WM[m][3], r))
		"j":
			for m: String in ["Gold", "Silver", "Ruby", "Sapphire", "Emerald"]:
				for q in Items.RAR.size():
					var i := {"k": "armor", "t": w, "m": "Gold", "q": q, "n": m + " " + w.capitalize(), "a": 0.0, "w": 0.2, "v": int(60 * Items.RM[q] * Items.RM[q]), "e": {}, "hv": 0}
					Items.enchant(i, maxi(1, q / 2 + 1), 20, r)
					L.append(i)
		"u":
			for b: String in Items.UNIQ.keys() + Feats.UNIQ.keys(): L.append(Items.unique(b))
		"s":
			for id: String in Items.D: if Items.D[id].k in w.split(","): L.append(Items.stack(id, 1 if Items.D[id].k == "quest" else 100 if id == "arrow" else 10))
		"b":
			for b: Array in Items.BOOKS: L.append({"k": "book", "q": 0, "n": b[0], "tx": b[1], "w": 0.8, "v": 12, "e": {}})
		"t":
			for s: String in Magic.S: L.append(Items.tome(s))
		"g": L.append(Items.stack("gold", 10000))
	if k.left(1) in "awj": L.reverse()  # the best on top
	return L
static func room(n: Interior) -> void:
	n.theme = n.theme.duplicate()
	n.theme.w = 16
	n.theme.f = 9
	var q := Rect2i(20, 20, 7, 7)
	n.rooms.append(q)
	n._carve(q, 4.6)
	var m := n.rc(q)
	n.entry = m + Vector3(0, 0.1, 8.5)
	for x: float in [-9.0, 0.0, 9.0]:
		for z: float in [-9.0, 0.0, 9.0]: n.lights.append([m + Vector3(x, 3.5, z), Color(1, 0.88, 0.7), 11.0, 1.5])
	Kit.at(n.g, m + Vector3(0, 0, 13.98), PI)
	Kit.door(n.g, 1.3, 2.5, 55, Color(0.8, 0.78, 0.74))
	n.g.xf = Transform3D.IDENTITY
	n.spots.append({"pos": m + Vector3(0, 1.3, 14), "label": "Leave", "kind": "exit"})
static func fill(n: Interior) -> void:
	var m := n.rc(n.rooms[0])
	var K := kinds()
	for i in K.size():
		var yaw: float = [PI / 2, 0.0, -PI / 2, PI][i / 9]  # nine along each wall, and the door in the middle of the last
		var b := Basis(Vector3.UP, yaw)
		var x := i % 9 - 4
		if i >= 27 and x >= 0: x += 1
		var at := m + b * Vector3(x * 2.75, 0, -13.1)
		var c := Chest.make(n, at, yaw, "hoard_" + K[i][1], 1, false)
		c.lock = 0
		c.spot.label = "Open: " + K[i][0]
		c.spot.sign = K[i][0]
		n.spots.append(c.spot)
		var t := Deeds.plate(n, at + b * Vector3(0, 2.25, -0.82), String(K[i][0]).replace(" and ", "\nand ").replace(" Weapons", "\nWeapons").replace(" Knives", "\nKnives"), 96 if K[i][0].length() < 9 else 66, Color(1, 0.86, 0.5), false, yaw, 60)
		t.outline_size = 14
static func open(c: Chest) -> void:
	var L := stock(c.id.substr(6))
	if c.lid.rotation.x > -1.0: await G.ui.unchest(c, L)
	G.ui.loot(c.spot.sign, L, func() -> void: if is_instance_valid(c): c.create_tween().tween_property(c.lid, "rotation:x", 0.0, 0.5))
static func go() -> void:  # the key
	var p := G.player
	if G.game.loading or p.dead: return
	if G.on:
		G.say("The secret room is only there when you play alone.")
		return
	if G.inside and G.inside.itype == "hoard":
		G.game.leave()
		return
	p.cart = null
	var sp := {"itype": "hoard", "key": "h0_hoard", "name": "The Room Under the World", "lv": 1, "out": p.global_position, "yaw": p.yaw - PI, "pitch": p.pitch, "soar": p.soar, "region": 3}
	if G.inside:  # who was still standing in here
		var left := []
		for a: Variant in G.inside.actors:
			if is_instance_valid(a) and not a.dead and a.has_meta(&"sn"): left.append(a.get_meta(&"sn"))
		G.game.stack[-1].left = left
	await G.game.enter(sp)
	G.say("Backspace takes you back to where you were.")
