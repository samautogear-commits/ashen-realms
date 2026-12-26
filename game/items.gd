class_name Items
# Item tables and the loot generator.
const RAR := ["Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Ancient"]
const RCOL := [Color(0.92, 0.9, 0.86), Color(0.42, 0.85, 0.38), Color(0.38, 0.6, 1.0), Color(0.75, 0.42, 1.0), Color(1.0, 0.6, 0.15), Color(1.0, 0.25, 0.2), Color(1.0, 0.85, 0.3)]
const RM := [1.0, 1.15, 1.32, 1.52, 1.78, 2.05, 2.4]
# type: name, damage, swing time, reach, two-handed, weight, skill
const WT := {"sword": ["Sword", 10, 0.52, 2.5, 0, 6, "onehand"], "dagger": ["Dagger", 6, 0.36, 2.0, 0, 2, "onehand"], "mace": ["Mace", 12, 0.62, 2.4, 0, 9, "onehand"], "axe": ["Axe", 11, 0.56, 2.4, 0, 8, "onehand"], "greatsword": ["Greatsword", 18, 0.8, 3.1, 1, 14, "twohand"], "battleaxe": ["Battleaxe", 20, 0.88, 3.0, 1, 17, "twohand"], "warhammer": ["Warhammer", 23, 1.0, 2.9, 1, 21, "twohand"], "spear": ["Spear", 14, 0.66, 3.7, 1, 9, "twohand"], "scythe": ["Scythe", 17, 0.82, 3.3, 1, 12, "twohand"], "bow": ["Bow", 13, 0.9, 60, 1, 5, "archery"], "crossbow": ["Crossbow", 19, 1.5, 70, 1, 11, "archery"], "staff": ["Staff", 9, 0.7, 2.8, 1, 6, "twohand"], "wand": ["Wand", 5, 0.4, 2.0, 0, 1, "onehand"], "knives": ["Throwing Knives", 8, 0.45, 35, 0, 3, "archery"]}
# material: multiplier, tint, texture layer, level, value
const WM := {"Iron": [1.0, Color(0.72, 0.7, 0.68), 30, 1, 1.0], "Steel": [1.3, Color(0.95, 0.97, 1.0), 30, 4, 2.0], "Silver": [1.45, Color(1.2, 1.2, 1.25), 30, 7, 3.4], "Leafsilver": [1.7, Color(1.1, 0.95, 0.55), 30, 11, 5.0], "Cogwrought": [1.95, Color(0.85, 0.68, 0.45), 31, 15, 7.0], "Obsidian": [2.3, Color(0.45, 0.35, 0.6), 25, 20, 10.0], "Drakebone": [2.8, Color(1.05, 1.0, 0.88), 34, 26, 15.0]}
# material: armour, tint, layer, level, value, heavy, trim layer
const AM := {"Cloth": [2, Color(0.5, 0.36, 0.3), 32, 1, 0.6, 0], "Leather": [5, Color(0.55, 0.38, 0.24), 33, 1, 1.0, 0], "Iron": [8, Color(0.6, 0.58, 0.56), 30, 2, 1.5, 1], "Steel": [11, Color(0.85, 0.88, 0.92), 30, 5, 2.6, 1], "Silver": [13, Color(1.15, 1.15, 1.2), 38, 8, 4.0, 1], "Leafsilver": [13, Color(0.62, 0.8, 0.5), 35, 11, 5.4, 0], "Cogwrought": [18, Color(0.85, 0.68, 0.45), 31, 15, 7.4, 1], "Obsidian": [22, Color(0.5, 0.4, 0.68), 25, 20, 10.5, 1], "Drakescale": [21, Color(0.7, 0.28, 0.2), 35, 24, 15.0, 0], "Drakebone": [27, Color(1.0, 0.94, 0.82), 34, 27, 17.0, 1]}
const SLOTS := {"head": ["Helm", "Hood", 0.8, 3], "chest": ["Breastplate", "Tunic", 2.0, 14], "hands": ["Gauntlets", "Gloves", 0.6, 3], "legs": ["Greaves", "Trousers", 1.2, 7], "feet": ["Boots", "Boots", 0.6, 4], "shield": ["Shield", "Shield", 1.3, 9]}
const WE := {"fire": ["of Embers", "fire damage", 5], "frost": ["of Rime", "frost damage", 5], "shock": ["of Storms", "shock damage", 5], "poison": ["of Venom", "poison damage", 5], "leech": ["of the Leech", "health stolen per hit", 3], "holy": ["of the Dawn", "holy damage", 5], "crit": ["of Precision", "% critical chance", 5]}
const AE := {"hp": ["of Vigour", "health", 12], "mp": ["of the Mind", "mana", 12], "sp": ["of Endurance", "stamina", 12], "hreg": ["of Mending", "health per 5 s", 2], "mreg": ["of Focus", "mana per 5 s", 4], "rfire": ["of Cinderward", "% fire resistance", 12], "rfrost": ["of Frostward", "% frost resistance", 12], "rshock": ["of Stormward", "% shock resistance", 12], "carry": ["of the Ox", "carrying capacity", 20], "spell": ["of Sorcery", "% spell power", 6], "melee": ["of Might", "% melee damage", 6], "stealth": ["of Shadows", "% harder to detect", 8], "crit": ["of the Hawk", "% critical chance", 4], "speed": ["of the Wind", "% movement speed", 4]}
# stackables: name, kind, weight, value, extra
const DT := {
	"hp1": ["Minor Healing Potion", "potion", 0.5, 18, {"hp": 45}], "hp2": ["Healing Potion", "potion", 0.5, 45, {"hp": 100}], "hp3": ["Greater Healing Potion", "potion", 0.5, 110, {"hp": 240}], "mp1": ["Minor Mana Potion", "potion", 0.5, 18, {"mp": 45}], "mp2": ["Mana Potion", "potion", 0.5, 48, {"mp": 120}], "sp1": ["Stamina Draught", "potion", 0.5, 16, {"sp": 80}], "might": ["Elixir of Might", "potion", 0.5, 70, {"buff": "might"}], "ward": ["Elixir of Stoneskin", "potion", 0.5, 70, {"buff": "stone"}], "swift": ["Elixir of Swiftness", "potion", 0.5, 65, {"buff": "swift"}], "unseen": ["Philtre of the Unseen", "potion", 0.5, 95, {"buff": "invis"}], "firep": ["Fireward Potion", "potion", 0.5, 55, {"buff": "fireward"}],
	"bread": ["Bread", "food", 0.3, 3, {"hp": 8, "food": 25}], "cheese": ["Round of Cheese", "food", 1, 8, {"hp": 14, "food": 30}], "apple": ["Apple", "food", 0.2, 2, {"hp": 5, "food": 12}], "ale": ["Ale", "food", 0.6, 4, {"sp": 25, "food": 8}], "mead": ["Honey Wine", "food", 0.6, 9, {"sp": 45, "food": 10}], "meat": ["Raw Meat", "food", 1, 4, {"hp": 3, "food": 12}], "steak": ["Seared Steak", "food", 0.8, 14, {"hp": 35, "food": 50}], "stew": ["Traveller's Stew", "food", 0.8, 22, {"hp": 60, "sp": 60, "food": 70}], "fish": ["Raw Fish", "food", 0.7, 5, {"hp": 4, "food": 12}], "gfish": ["Grilled Fish", "food", 0.6, 15, {"hp": 38, "food": 45}], "soup": ["Glowcap Soup", "food", 0.7, 26, {"mp": 70, "food": 50}], "wheat": ["Wheat", "ingr", 0.1, 1], "salt": ["Salt", "ingr", 0.1, 3],
	"petal": ["Moonpetal", "ingr", 0.1, 6], "glowcap": ["Glowcap", "ingr", 0.1, 9], "fang": ["Beast Fang", "ingr", 0.1, 7], "silk": ["Spider Silk", "ingr", 0.1, 9], "venom": ["Venom Gland", "ingr", 0.2, 14], "ecto": ["Ghost Dew", "ingr", 0.1, 16], "ember": ["Living Ember", "ingr", 0.2, 22], "rime": ["Everfrost Shard", "ingr", 0.2, 22], "bonedust": ["Bone Dust", "ingr", 0.1, 5], "blood": ["Nightkin Dust", "ingr", 0.1, 30], "heart": ["Troll Heart", "ingr", 0.6, 34], "eye": ["Giant's Eye", "ingr", 0.8, 60],
	"ore": ["Iron Ore", "mat", 1, 6], "sore": ["Silver Ore", "mat", 1, 16], "obs": ["Obsidian Chunk", "mat", 1.5, 40], "ingot": ["Iron Ingot", "mat", 1, 12], "steel": ["Steel Ingot", "mat", 1, 24], "silver": ["Silver Ingot", "mat", 1, 34], "gear": ["Old Cogwheel", "mat", 1, 30], "hide": ["Animal Hide", "mat", 1.5, 10], "leather": ["Leather", "mat", 0.6, 14], "cloth": ["Linen Roll", "mat", 0.4, 8], "wood": ["Firewood", "mat", 2, 4], "bone": ["Bone", "mat", 0.5, 2], "dbone": ["Drake Bone", "mat", 6, 320], "dscale": ["Drake Scale", "mat", 3, 240], "crystal": ["Echo Crystal", "mat", 0.3, 45],
	"ruby": ["Ruby", "gem", 0.1, 120], "sapphire": ["Sapphire", "gem", 0.1, 120], "emerald": ["Emerald", "gem", 0.1, 140], "diamond": ["Diamond", "gem", 0.1, 280], "amethyst": ["Amethyst", "gem", 0.1, 70],
	"arrow": ["Iron Arrow", "ammo", 0.05, 1], "pick": ["Lock Wire", "tool", 0.05, 6], "rod": ["Fishing Rod", "tool", 1.5, 25], "pickaxe": ["Pickaxe", "tool", 5, 25], "hatchet": ["Woodcutter's Hatchet", "tool", 3, 20], "tmap": ["Treasure Map", "map", 0.1, 60], "scroll": ["Scroll of the Blazing Orb", "scroll", 0.1, 45, {"sp": "Blazing Orb"}], "scroll2": ["Scroll of Mending", "scroll", 0.1, 40, {"sp": "Greater Heal"}], "scroll3": ["Scroll of Raise Fallen", "scroll", 0.1, 60, {"sp": "Raise Fallen"}],
	"plate": ["Clay Plate", "junk", 0.8, 1], "cup": ["Tin Cup", "junk", 0.4, 2], "mug": ["Ale Mug", "junk", 0.5, 2], "bottle": ["Empty Bottle", "junk", 0.4, 1], "bowl": ["Wooden Bowl", "junk", 0.5, 1], "candle": ["Candlestick", "junk", 0.7, 6], "goblet": ["Silver Goblet", "junk", 0.8, 38], "idol": ["Forgotten Idol", "junk", 2, 90], "skull": ["Old Skull", "junk", 1, 3], "crownb": ["Broken Crown", "junk", 1.5, 160],
	"seed": ["Memory Seed", "quest", 0, 0], "qfang": ["Pack Fang", "quest", 0, 0], "qiron": ["Cold Iron", "quest", 0, 0], "qbless": ["Blessed Cold Iron", "quest", 0, 0], "qlocket": ["Isolde's Locket", "quest", 0, 0], "qflame": ["Maera's Candle", "quest", 0, 0], "qlantern": ["Echo Lantern", "quest", 0, 0], "qheart": ["Beating Troll Heart", "quest", 0, 0], "qoil": ["Oil That Will Not Burn", "quest", 0, 0], "qpearl": ["Black Pearl", "quest", 0, 0], "qstar": ["Star Iron", "quest", 0, 0], "qash": ["Grave Ash", "quest", 0, 0], "qrune": ["The Written Name", "quest", 0, 0], "qcogr": ["Heart-Cog", "quest", 0, 0], "qcog": ["Marked Heart-Cog", "quest", 0, 0], "qshard": ["Ember of the Four", "quest", 0, 0], "qsilk": ["Silk Gland", "quest", 0, 0], "qbrand": ["Firebrand Oil", "quest", 0, 0],
	"seal": ["Hearth Ember", "quest", 0, 0], "letter": ["Closed Letter", "quest", 0, 0], "relic": ["Stolen Relic", "quest", 0, 0]}
const BOOKS := [["The First Fire", "Before there were people there were giants, and before the giants there was the cold. They lit one fire and called it the Hearthstone, and it was big enough for all of them. When it broke, seven of them carried the pieces away, each in a different direction. Nobody has written down who broke it."], ["The Walking Mountain", "Orrun is not a hill, though a good many hills are said to be Orrun. He is the last of the great ones who still walks. He has never been seen to stop, to sit, or to open his left hand."], ["On the Memory of Beasts", "Every creature that falls leaves an echo. Most fade by morning. A rare few people can hold an echo, and wear it, and give it orders. The Covenant calls them Rememberers. The Vanguard calls them dangerous."], ["A Traveller's Ten Regions", "Sleep in Ironvale. Trade in Goldenreach. Do not drink in Blackmarsh, do not whistle in Eldergrove, do not look down in Galefang, and do not go to the Withered Lands at all."], ["Giants and Their Fires", "A giant does not want your cattle. A giant wants to be left beside its fire. The herdsmen who forget this are the reason I have been able to write so short a book."], ["The Iron Giant", "The dwarves of Deepholm say that he asked for the armour himself, and that it locks from the outside."], ["Songs of the Sunken Coast", "They say Hollin the giant carried ships over the rocks on his back, and never asked for a coin. On still nights his bell rings from under the water."], ["Skarn: A Warning", "He was a healer. Remember that. He began by trying to save someone."], ["Recipes of the Weary Wanderer", "Meat, salt, a little wheat for body. Never glowcap after dark, unless you mean to stay awake. One moonpetal in the pot heals more than the priest will admit."]]
static var D := {}
static func setup() -> void:
	for k: String in DT:
		var a: Array = DT[k]
		D[k] = {"n": a[0], "k": a[1], "w": float(a[2]), "v": a[3], "x": a[4] if a.size() > 4 else {}}
static func stack(id: String, n := 1) -> Dictionary:
	return {"id": id, "c": n}
static func is_stack(i: Dictionary) -> bool:
	return i.has("id")
static func name(i: Dictionary) -> String:
	if i.has("id"):
		return D[i.id].n + (" (%d)" % i.c if i.c > 1 else "")
	return i.n + (" +%d" % i.up if i.get("up", 0) > 0 else "")
static func kind(i: Dictionary) -> String:
	return D[i.id].k if i.has("id") else i.k
static func col(i: Dictionary) -> Color:
	return Color(0.9, 0.87, 0.8) if i.has("id") else RCOL[i.q]
static func weight(i: Dictionary) -> float:
	return D[i.id].w * i.c if i.has("id") else float(i.w)
static func value(i: Dictionary) -> int:
	return D[i.id].v if i.has("id") else i.v
static func dmg(i: Dictionary) -> float:
	return i.d * (1.0 + 0.12 * i.get("up", 0))
static func arm(i: Dictionary) -> float:
	return i.a * (1.0 + 0.12 * i.get("up", 0))
static func roll_q(r: RandomNumberGenerator, bonus := 0.0) -> int:
	var x := r.randf() * (1.0 - bonus * 0.6)
	return 6 if x < 0.0015 + bonus * 0.01 else 5 if x < 0.006 + bonus * 0.02 else 4 if x < 0.022 + bonus * 0.05 else 3 if x < 0.075 else 2 if x < 0.2 else 1 if x < 0.45 else 0
static func pick_mat(tb: Dictionary, lv: int, r: RandomNumberGenerator) -> String:
	var a: Array = []
	for k: String in tb:
		if tb[k][3] <= lv + 1:
			a.append(k)
	return a[maxi(0, a.size() - 1 - int(absf(r.randfn(0, 1.3))))]
static func enchant(i: Dictionary, n: int, lv: int, r: RandomNumberGenerator) -> void:
	var tb := WE if i.k == "weapon" else AE
	for k in n:
		var e: String = G.pick(tb.keys(), r)
		i.e[e] = i.e.get(e, 0) + maxi(1, int(tb[e][2] * (0.7 + lv * 0.045) * r.randf_range(0.8, 1.25)))
	if i.e.size() > 0:
		i.n += " " + tb[i.e.keys()[0]][0]
	i.v = int(i.v * (1 + n * 0.6))
static func weapon(t: String, m: String, q := 0, lv := 1, r: RandomNumberGenerator = null) -> Dictionary:
	var a: Array = WT[t]
	var b: Array = WM[m]
	var i := {"k": "weapon", "t": t, "m": m, "q": q, "n": m + " " + a[0], "d": snappedf(a[1] * b[0] * RM[q], 0.1), "w": a[5], "v": int((12 + a[1]) * b[4] * RM[q] * RM[q]), "e": {}}
	if q > 0:
		enchant(i, [0, 1, 1, 2, 2, 3, 3][q], lv, r if r else G.rng)
	return i
static func armor(sl: String, m: String, q := 0, lv := 1, r: RandomNumberGenerator = null) -> Dictionary:
	var a: Array = SLOTS[sl]
	var b: Array = AM[m]
	var i := {"k": "armor", "t": sl, "m": m, "q": q, "n": m + " " + a[0 if b[5] else 1], "a": snappedf(b[0] * a[2] * RM[q], 0.1), "w": a[3] * (1.0 if b[5] else 0.45), "v": int(a[2] * 14 * b[4] * RM[q] * RM[q]), "e": {}, "hv": b[5]}
	if q > 0:
		enchant(i, [0, 1, 1, 2, 2, 3, 3][q], lv, r if r else G.rng)
	return i
static func jewel(q: int, lv: int, r: RandomNumberGenerator) -> Dictionary:
	var t: String = G.pick(["ring", "amulet"], r)
	var i := {"k": "armor", "t": t, "m": "Gold", "q": q, "n": G.pick(["Gold", "Silver", "Ruby", "Sapphire", "Emerald"], r) + " " + t.capitalize(), "a": 0.0, "w": 0.2, "v": int(60 * RM[q] * RM[q]), "e": {}, "hv": 0}
	enchant(i, maxi(1, q / 2 + 1), lv, r)
	return i
static func gear(lv: int, r: RandomNumberGenerator, bonus := 0.0) -> Dictionary:
	var q := roll_q(r, bonus)
	var x := r.randf()
	var i: Dictionary = weapon(G.pick(WT.keys(), r), pick_mat(WM, lv, r), q, lv, r) if x < 0.45 else armor(G.pick(SLOTS.keys(), r), pick_mat(AM, lv, r), q, lv, r) if x < 0.88 else jewel(q, lv, r)
	if q >= 2 and r.randf() < 0.1:
		i.n = "Cursed " + i.n
		i.curse = 1
		i.d = i.get("d", 0.0) * 1.35
		i.a = i.get("a", 0.0) * 1.35
	return i
static func book(r: RandomNumberGenerator) -> Dictionary:
	var b: Array = G.pick(BOOKS, r)
	return {"k": "book", "q": 0, "n": b[0], "tx": b[1], "w": 0.8, "v": 12, "e": {}}
static func tome(sp: String) -> Dictionary:
	var q: int = Magic.S[sp].t
	return {"k": "tome", "q": q, "n": "Spell Tome: " + sp, "sp": sp, "w": 1, "v": 60 + q * 130, "e": {}}
static func loot(lv: int, r: RandomNumberGenerator, rich := false) -> Array:
	var o: Array = [stack("gold", 0)]
	o.clear()
	var n := r.randi_range(2, 4) + (2 if rich else 0)
	for i in n:
		var x := r.randf()
		if x < 0.24 or (rich and i < 2):
			o.append(gear(lv + (3 if rich else 0), r, 0.55 if rich else 0.0))
		elif x < 0.44:
			o.append(stack(G.pick(["hp1", "hp1", "mp1", "sp1"] if lv < 9 else ["hp2", "mp2", "sp1", "might", "ward", "swift", "unseen", "firep"] if lv < 20 else ["hp3", "hp2", "mp2", "might", "ward"], r), r.randi_range(1, 2)))
		elif x < 0.54:
			o.append(stack(G.pick(["ruby", "sapphire", "emerald", "amethyst", "diamond", "goblet", "idol", "crownb"], r)))
		elif x < 0.62:
			o.append(tome(Magic.random_spell(lv, r)))
		elif x < 0.66:
			o.append(book(r))
		elif x < 0.74:
			o.append(stack(G.pick(["scroll", "scroll2", "scroll3", "tmap", "crystal"], r)))
		elif x < 0.86:
			o.append(stack(G.pick(["ingot", "steel", "leather", "cloth", "silver", "gear", "crystal"], r), r.randi_range(1, 3)))
		else:
			o.append(stack(G.pick(["pick", "arrow", "arrow"], r), r.randi_range(3, 12)))
	if rich and r.randf() < 0.3:
		o.append(stack("seed"))
	return o
const UNIQ := {"keyblade": ["sword", "Drakebone", 5, "Key-Sword of Four Peoples", {"frost": 24, "holy": 12, "crit": 6}], "varkhul": ["greatsword", "Obsidian", 5, "Flamewake, Cinder's Poker", {"fire": 26, "crit": 8}], "thromgar": ["warhammer", "Steel", 4, "The Mountain's Knuckle", {"shock": 10, "crit": 6}], "hollowking": ["scythe", "Silver", 5, "Reaper of the Bone King", {"leech": 9, "frost": 14}], "webs": ["dagger", "Leafsilver", 4, "Mother Bramble's Thorn", {"poison": 16, "crit": 12}], "drowned": ["spear", "Silver", 4, "Hollin's Boathook", {"frost": 14, "shock": 10}], "azareth": ["sword", "Obsidian", 5, "Skarn's Little Knife", {"leech": 13, "crit": 7}], "colossus": ["mace", "Cogwrought", 5, "The Iron Giant's Fist", {"shock": 20, "crit": 5}], "nythrax": ["greatsword", "Drakebone", 6, "Morrun's Icicle", {"fire": 28, "holy": 24, "leech": 10}]}
static func unique(b: String) -> Dictionary:
	var u: Array = UNIQ[b] if UNIQ.has(b) else Feats.UNIQ[b]
	var i := weapon(u[0], u[1], 0)
	i.q = u[2]
	i.d = snappedf(i.d * RM[u[2]], 0.1)
	i.n = u[3]
	i.e = u[4].duplicate()
	i.v *= 12
	i.u = 1
	return i
