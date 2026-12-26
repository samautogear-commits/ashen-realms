class_name Create
# The character maker: everything that can be chosen, in one table, and the window that shows it.
const SKINS := [Color(0.95, 0.80, 0.70), Color(0.9, 0.72, 0.6), Color(0.88, 0.70, 0.56), Color(0.82, 0.62, 0.48), Color(0.78, 0.58, 0.42), Color(0.72, 0.52, 0.38), Color(0.67, 0.48, 0.34), Color(0.62, 0.44, 0.32), Color(0.55, 0.38, 0.27), Color(0.48, 0.33, 0.23), Color(0.42, 0.29, 0.21), Color(0.36, 0.24, 0.17), Color(0.3, 0.2, 0.15), Color(0.25, 0.17, 0.13), Color(0.92, 0.74, 0.68), Color(0.86, 0.72, 0.52), Color(0.80, 0.68, 0.60), Color(0.70, 0.66, 0.66), Color(0.55, 0.60, 0.70), Color(0.45, 0.55, 0.45), Color(0.62, 0.55, 0.72), Color(0.75, 0.45, 0.38), Color(0.95, 0.93, 0.92), Color(0.34, 0.33, 0.38)]
const SKINN := ["Porcelain", "Fair", "Rose", "Sand", "Honey", "Tan", "Olive", "Amber", "Bronze", "Chestnut", "Umber", "Walnut", "Ebony", "Midnight", "Blushed", "Golden", "Pale stone", "Ash", "River blue", "Moss", "Dusk violet", "Ember red", "Snow", "Charcoal"]
const HAIRS := [Color(0.12, 0.09, 0.07), Color(0.32, 0.2, 0.11), Color(0.6, 0.42, 0.2), Color(0.8, 0.68, 0.4), Color(0.5, 0.2, 0.08), Color(0.55, 0.53, 0.5), Color(0.9, 0.9, 0.92), Color(0.2, 0.25, 0.4), Color(0.05, 0.05, 0.06), Color(0.22, 0.14, 0.09), Color(0.42, 0.28, 0.16), Color(0.5, 0.33, 0.2), Color(0.72, 0.55, 0.3), Color(0.92, 0.82, 0.58), Color(0.62, 0.26, 0.1), Color(0.72, 0.36, 0.14), Color(0.4, 0.09, 0.08), Color(0.3, 0.3, 0.32), Color(0.65, 0.12, 0.14), Color(0.15, 0.38, 0.28), Color(0.12, 0.35, 0.5), Color(0.38, 0.2, 0.48), Color(0.75, 0.4, 0.55), Color(0.55, 0.65, 0.75), Color(0.45, 0.5, 0.2), Color(0.85, 0.5, 0.15)]
const HAIRN := ["Black", "Brown", "Dark gold", "Blond", "Auburn", "Grey", "White", "Blue black", "Raven", "Dark brown", "Oak", "Light brown", "Wheat", "Pale blond", "Copper", "Ginger", "Wine", "Iron", "Red", "Forest green", "Sea blue", "Violet", "Rose", "Frost", "Moss", "Flame"]
const EYES := [Color(0.3, 0.45, 0.6), Color(0.35, 0.25, 0.15), Color(0.3, 0.5, 0.3), Color(0.6, 0.45, 0.15), Color(0.6, 0.2, 0.2), Color(0.2, 0.14, 0.09), Color(0.45, 0.5, 0.55), Color(0.2, 0.35, 0.65), Color(0.45, 0.45, 0.25), Color(0.25, 0.55, 0.55), Color(0.5, 0.35, 0.65), Color(0.8, 0.65, 0.2), Color(0.75, 0.8, 0.85), Color(0.1, 0.1, 0.1), Color(0.75, 0.35, 0.1), Color(0.15, 0.4, 0.2)]
const EYEN := ["Blue", "Brown", "Green", "Amber", "Red", "Dark brown", "Grey", "Deep blue", "Hazel", "Teal", "Violet", "Gold", "Silver", "Black", "Orange", "Dark green"]
const PAINTC := [Color(0.1, 0.2, 0.4), Color(0.5, 0.07, 0.07), Color(0.05, 0.05, 0.05), Color(0.92, 0.92, 0.88), Color(0.1, 0.35, 0.18), Color(0.85, 0.6, 0.12), Color(0.35, 0.12, 0.42), Color(0.75, 0.32, 0.08), Color(0.1, 0.42, 0.48), Color(0.32, 0.2, 0.12), Color(0.8, 0.35, 0.5), Color(0.45, 0.45, 0.48)]
const PAINTN := ["Blue", "Blood red", "Black", "White", "Green", "Gold", "Purple", "Orange", "Teal", "Brown", "Pink", "Grey"]
const LIPS := [null, Color(0.62, 0.2, 0.2), Color(0.72, 0.3, 0.32), Color(0.5, 0.1, 0.16), Color(0.35, 0.12, 0.25), Color(0.75, 0.45, 0.4), Color(0.2, 0.08, 0.1), Color(0.3, 0.3, 0.45), Color(0.6, 0.42, 0.3), Color(0.8, 0.35, 0.45)]
const LIPN := ["Natural", "Red", "Rose", "Dark red", "Plum", "Peach", "Black", "Frost blue", "Bronze", "Pink"]
const SHADE := [null, Color(0.25, 0.2, 0.2), Color(0.45, 0.28, 0.2), Color(0.25, 0.3, 0.45), Color(0.4, 0.25, 0.42), Color(0.55, 0.42, 0.2), Color(0.25, 0.38, 0.28), Color(0.5, 0.18, 0.18)]
const SHADEN := ["None", "Smoke", "Copper", "Blue", "Violet", "Gold", "Green", "Red"]
const CLOTH := [Color(0.5, 0.36, 0.3), Color(0.55, 0.3, 0.25), Color(0.3, 0.42, 0.5), Color(0.4, 0.45, 0.28), Color(0.6, 0.5, 0.32), Color(0.45, 0.33, 0.45), Color(0.65, 0.6, 0.5), Color(0.6, 0.12, 0.12), Color(0.18, 0.28, 0.5), Color(0.15, 0.38, 0.25), Color(0.75, 0.55, 0.15), Color(0.3, 0.15, 0.4), Color(0.12, 0.12, 0.14), Color(0.85, 0.83, 0.78), Color(0.12, 0.42, 0.45), Color(0.7, 0.35, 0.12), Color(0.35, 0.35, 0.38), Color(0.65, 0.4, 0.45), Color(0.28, 0.2, 0.14), Color(0.42, 0.55, 0.65)]
const CLOTHN := ["Earth", "Brick", "Slate blue", "Moss", "Straw", "Heather", "Linen", "Crimson", "Royal blue", "Forest", "Gold", "Purple", "Black", "White", "Teal", "Rust", "Iron grey", "Rose", "Dark bark", "Sky"]
const CUTS := ["Tunic", "Long tunic", "Short sleeves", "Robe", "Short sleeves, long tunic", "Robe with short sleeves"]
const CAPES := [null, Color(0.5, 0.08, 0.1), Color(0.12, 0.2, 0.42), Color(0.12, 0.32, 0.2), Color(0.1, 0.1, 0.12), Color(0.75, 0.72, 0.66), Color(0.45, 0.3, 0.16), Color(0.32, 0.14, 0.4)]
const CAPEN := ["None", "Red", "Blue", "Green", "Black", "White", "Brown", "Purple"]
# tab -> rows. pick: label, key, names. col: label, key, names, colours. sl: label, key, least, most.
static var T := {
	"Body": [["pick", "Body", "fem", ["Masculine", "Feminine"]], ["sl", "Build", "bulk", 0.82, 1.28], ["sl", "Height", "s", 0.88, 1.12], ["sl", "Muscles", "muscle", -0.3, 1.4], ["sl", "Shoulders", "shoul", -1.0, 1.0], ["sl", "Chest", "chest", -1.0, 1.2], ["sl", "Waist", "waist", -0.9, 1.2], ["sl", "Belly", "belly", 0.0, 1.0], ["sl", "Hips", "hips", -1.0, 1.2], ["sl", "Arms", "arms", -0.7, 1.2], ["sl", "Legs", "legs", -0.7, 1.2], ["sl", "Neck", "neckw", -1.0, 1.2], ["sl", "Head size", "head", 0.93, 1.08]],
	"Face": [["col", "Skin", "skin", SKINN, SKINS], ["sl", "Age", "age", 0.0, 1.0], ["sl", "Freckles", "freckle", 0.0, 1.0], ["sl", "Jaw", "jaw", 0.78, 1.32], ["sl", "Chin length", "chinl", -1.0, 1.0], ["sl", "Chin forward", "chinf", -1.0, 1.0], ["sl", "Cheekbones", "cheekb", -1.0, 1.0], ["sl", "Cheeks", "cheekf", -1.0, 1.0], ["sl", "Forehead", "foreh", -1.0, 1.0], ["sl", "Head width", "headw", -1.0, 1.0], ["sl", "Nose", "nose", 0.6, 1.6], ["sl", "Nose width", "nosew", -0.8, 1.2], ["sl", "Nose tip", "nosed", -1.0, 1.0], ["sl", "Nose bridge", "bridge", -1.0, 1.2], ["sl", "Lips", "lips", -0.7, 1.2], ["sl", "Mouth width", "mouthw", -1.0, 1.0], ["sl", "Smile", "smile", -0.9, 1.1], ["sl", "Ear size", "earsz", -1.0, 1.4]],
	"Eyes": [["col", "Eye colour", "eyes", EYEN, EYES], ["col", "Left eye", "eye2", ["Same"] + EYEN, [null] + EYES], ["sl", "Eye size", "eyesz", -0.8, 1.0], ["sl", "Eyes apart", "eyesp", -1.0, 1.0], ["sl", "Eye slant", "eyet", -1.0, 1.0], ["sl", "Brow", "brow", -1.0, 1.2], ["pick", "Eyebrows", "browt", Human.BROW], ["col", "Eyebrow colour", "browc", ["As hair"] + HAIRN, [null] + HAIRS], ["col", "Eye shadow", "shadow", SHADEN, SHADE], ["pick", "Eye liner", "liner", ["None", "Black"]], ["col", "Lips", "lipc", LIPN, LIPS]],
	"Hair": [["pick", "Hair", "style", Human.HAIR], ["col", "Hair colour", "hair", HAIRN, HAIRS], ["col", "Hair tips", "hair2", ["As hair"] + HAIRN, [null] + HAIRS], ["pick", "Beard", "beard", Human.BEARD], ["col", "Beard colour", "beardc", ["As hair"] + HAIRN, [null] + HAIRS]],
	"Marks": [["pick", "Face paint", "tattoo", Human.PAINT], ["col", "Paint colour", "paintc", PAINTN, PAINTC], ["pick", "Scar", "scar", Human.SCAR], ["pick", "Jewellery", "jewel", Human.JEWEL]],
	"Clothes": [["pick", "Cut", "cut", CUTS], ["col", "Shirt", "c_chest", CLOTHN, CLOTH], ["col", "Trousers", "c_legs", CLOTHN, CLOTH], ["col", "Boots", "c_feet", CLOTHN, CLOTH], ["col", "Cape", "cape", CAPEN, CAPES]],
}
static func count() -> int:  # how many separate things there are to choose from
	var n := 0
	for t: String in T:
		for r: Array in T[t]: n += r[3].size() if r[0] != "sl" else 1
	return n
static func fresh() -> Dictionary:
	var c := {"name": "", "race": "Human", "bg": "Wanderer", "voice": 0}
	for t: String in T:
		for r: Array in T[t]:
			c[r[2]] = 0 if r[0] != "sl" else 1.0 if r[2] in ["bulk", "s", "jaw", "nose", "head"] else 0.3 if r[2] == "smile" else 0.0
	c.merge({"skin": 1, "hair": 1, "style": 1, "c_legs": 18, "c_feet": 18, "c_chest": 2}, true)
	return c
static func random(keep: Dictionary) -> Dictionary:
	var c := fresh()
	c.name = keep.name
	c.race = G.pick(Player.RACES.keys())
	c.bg = G.pick(Player.BG.keys())
	for t: String in T:
		for r: Array in T[t]:
			if r[0] == "sl":
				var mid: float = c[r[2]]
				c[r[2]] = clampf(mid + (r[4] - r[3]) * 0.3 * pow(G.rng.randf(), 1.6) * (1 if G.rng.randf() < 0.5 else -1), r[3], r[4])
			else: c[r[2]] = G.rng.randi() % r[3].size()
	c.skin = G.rng.randi() % 16  # the stranger colours only when somebody asks for them
	c.hair = G.rng.randi() % 18
	for k: Array in [["eye2", 0.1], ["browc", 0.0], ["beardc", 0.1], ["hair2", 0.2], ["shadow", 0.25], ["liner", 0.4], ["lipc", 0.4], ["tattoo", 0.3], ["scar", 0.25], ["jewel", 0.4], ["cape", 0.3]]:
		if G.rng.randf() > k[1]: c[k[0]] = 0
	c.age *= 0.5
	c.belly *= 0.5
	return c
static func look(c: Dictionary) -> Dictionary:
	var l := {}
	for t: String in T:
		for r: Array in T[t]:
			var k: String = r[2]
			if k.begins_with("c_") or k in ["cut", "cape"]: continue
			if r[0] == "col":
				if r[4][c[k]] != null: l[k] = r[4][c[k]]
			elif r[0] == "sl":
				if absf(c[k]) > 0.005: l[k] = snappedf(c[k], 0.01)
			elif int(c[k]) != 0 or k == "style": l[k] = int(c[k])
	l.fem = c.fem == 1
	if c.liner == 1: l.liner = Color(0.03, 0.02, 0.03)
	else: l.erase("liner")
	if l.fem: l.erase("beard")
	if c.cut in [2, 4, 5]: l.sleeve = 1
	if c.cut in [3, 5]: l.gown = true
	if c.cut in [1, 4]: l.tunic = 1.0
	var r: Dictionary = Player.RACES[c.race][2]
	for k: String in r:
		if k in ["s", "bulk", "jaw"]: l[k] = l.get(k, 1.0) * r[k]
		elif k == "skin": l.skin = Color(r.skin).lerp(l.skin, 0.3 if c.skin < 16 else 0.75)
		elif k == "eyes" and int(c.eyes) != 0: pass
		else: l[k] = r[k]
	return l
static func wear(c: Dictionary) -> Dictionary:  # the colours of the first set of clothes
	return {"chest": CLOTH[c.c_chest], "legs": CLOTH[c.c_legs], "feet": CLOTH[c.c_feet], "cape": CAPES[c.cape]}
static func gear(c: Dictionary) -> Dictionary:
	var e := {}
	var m := "Leather" if c.bg in ["Soldier", "Battle-Mad", "Hunter", "Thief"] else "Cloth"
	var w := wear(c)
	for s: String in ["chest", "legs", "feet"]:
		e[s] = Items.armor(s, m)
		e[s].tint = w[s]
	if w.cape != null: e.cape = w.cape
	if c.get("guard", false): return guard()
	for k: String in Player.BG[c.bg][1]:
		if Items.WT.has(k) and not e.has("weapon"): e.weapon = Items.weapon(k, "Iron")
		elif k == "shield": e.shield = Items.armor("shield", "Iron")
	return e
static func guard() -> Dictionary:  # what the watch of the keep wears
	var e := {"cape": Sites.CREST[3], "weapon": Items.weapon("sword", "Steel")}
	for s: String in ["chest", "legs", "feet", "head", "hands", "shield"]: e[s] = Items.armor(s, "Steel")
	return e
static var tab := "People"
static var turn := 0.25
static func open(u: UI) -> void:
	u.tab = ""
	if u.cc.is_empty():
		u.cc = fresh()
		G.cfg.erase("surprised")  # every new character has one lucky press
	var c: Dictionary = u.cc
	var v := u.window(Vector2(1260, 790), "Who were you, before the fire?", false, "leather", false)
	var tabs := u.hbox(5)
	v.add_child(tabs)
	var h := u.hbox(16)
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(h)
	var left := u.vbox(6)
	left.custom_minimum_size.x = 520
	left.size_flags_vertical = Control.SIZE_EXPAND_FILL
	h.add_child(left)
	for t: String in ["People", "Body", "Face", "Eyes", "Hair", "Marks", "Clothes", "Name"]:
		var b := u.btn(t, func() -> void:
			tab = t
			_page(u, left, tabs))
		b.toggle_mode = true

		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tabs.add_child(b)
	_stand(u, h)
	var row := u.hbox()
	v.add_child(row)
	for q: Array in [["Back", u.chars_menu if u.online_new else u.main_menu], ["Surprise me", func() -> void:
		var first: bool = not G.cfg.get("surprised", false)  # the very first time, and never again
		u.cc = random(u.cc)
		if first:
			u.cc.guard = true
			G.cfg.surprised = true
			G.game.apply_cfg()
		open(u)
		if first: u.toast("Lucky you! The armour of the keep guard. This happens only on the first press.", Color(1, 0.86, 0.5))], ["Begin", u.begin]]:
		var b := u.btn(q[0], q[1])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(b)
	_page(u, left, tabs)
static func _page(u: UI, left: VBoxContainer, tabs: Control) -> void:
	for x in left.get_children(): x.queue_free()
	for b: Button in tabs.get_children(): b.set_pressed_no_signal(b.text == tab)
	var c: Dictionary = u.cc
	var g := u.vbox(7)
	left.add_child(u.scroll(g))
	match tab:
		"People":
			for q: Array in [["People", "race", Player.RACES], ["Past", "bg", Player.BG]]:
				g.add_child(u.label(q[0], 24, u.GOLD, true))
				var gr := GridContainer.new()
				gr.columns = 3
				g.add_child(gr)
				var info := u.label(q[2][c[q[1]]][0], 18, u.DIM, false, false, true)
				info.custom_minimum_size = Vector2(470, 56)
				g.add_child(info)
				for r: String in q[2]:
					var b := u.btn(r, func() -> void:
						c[q[1]] = r
						info.text = q[2][r][0]
						for o: Button in gr.get_children(): o.set_pressed_no_signal(o.text == r)
						u.cc_dirty = true)
					b.toggle_mode = true
					b.button_pressed = c[q[1]] == r
					b.custom_minimum_size.x = 160
					gr.add_child(b)
		"Name":
			g.add_child(u.label("Your name", 24, u.GOLD, true))
			var le := LineEdit.new()
			le.text = c.name
			le.placeholder_text = "Traveller"
			le.max_length = 22
			le.add_theme_font_size_override("font_size", 26)
			le.text_changed.connect(func(t: String) -> void: c.name = t)
			g.add_child(le)
			g.add_child(u.btn("A name for me", func() -> void:
				c.name = Names.full(G.rng)
				le.text = c.name))
			g.add_child(u.label("Your voice", 24, u.GOLD, true))
			var fs: bool = c.fem == 1
			var gr := GridContainer.new()
			gr.columns = 4
			g.add_child(gr)
			for i in 16:
				var b := u.btn("Voice %d" % (i + 1), func() -> void:
					c.voice = i
					for o: Button in gr.get_children(): o.set_pressed_no_signal(o.text == "Voice %d" % (i + 1))
					G.voice.hero(G.pick(["I remember fire. And then I remember walking.", "I will find who did this.", "All right. Which way is the road?"]), i, fs))
				b.toggle_mode = true
				b.button_pressed = int(c.voice) == i
				b.custom_minimum_size.x = 118
				gr.add_child(b)
			if u.online_new and u.err != "": g.add_child(u.label(u.err, 18, Color(1, 0.5, 0.4), false, false, true))
		_:
			for r: Array in T[tab]:
				var row := u.hbox(6)
				g.add_child(row)
				var l := u.label(r[1], 20)
				l.custom_minimum_size.x = 150
				row.add_child(l)
				if r[0] == "sl":
					var s := HSlider.new()
					s.min_value = r[3]
					s.max_value = r[4]
					s.step = 0.01
					s.value = c[r[2]]
					s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					s.custom_minimum_size.y = 28
					s.value_changed.connect(func(x: float) -> void:
						c[r[2]] = x
						u.cc_dirty = true)
					row.add_child(s)
					continue
				var nm := u.label("", 20, u.CREAM, false, true)
				nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				var chip := ColorRect.new()
				chip.custom_minimum_size = Vector2(30, 26)
				chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				var show := func() -> void:
					nm.text = r[3][c[r[2]]]
					if r[0] == "col":
						chip.color = r[4][c[r[2]]] if r[4][c[r[2]]] != null else Color(0, 0, 0, 0)
				for d: int in [-1, 1]:
					var b := u.btn("<" if d < 0 else ">", func() -> void:
						c[r[2]] = posmod(int(c[r[2]]) + d, r[3].size())
						show.call()
						u.cc_dirty = true)
					b.custom_minimum_size.x = 46
					row.add_child(b)
					if d < 0:
						if r[0] == "col": row.add_child(chip)
						row.add_child(nm)
				show.call()
static func _stand(u: UI, h: Control) -> void:
	var sv := SubViewportContainer.new()
	sv.stretch = true
	sv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sv.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sv.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseMotion and e.button_mask & 3: turn += e.relative.x * 0.012)
	h.add_child(sv)
	u.cc_vp = SubViewport.new()
	u.cc_vp.own_world_3d = true
	u.cc_vp.msaa_3d = Viewport.MSAA_4X
	sv.add_child(u.cc_vp)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 1.0, -3.6)
	cam.rotation.y = PI
	cam.fov = 36
	var en := Environment.new()
	en.background_mode = Environment.BG_COLOR
	en.background_color = Color(0.09, 0.07, 0.06)
	var hg := Geo.new()  # they stand in a hall of the castle
	hg.solid = false
	hg.set_mat(16, Color(0.6, 0.57, 0.55), 0, 1.6)
	hg.box(Vector3(0, 2, 3.2), Vector3(12, 8, 0.4))
	hg.set_mat(9, Color(0.6, 0.57, 0.55), 0, 1.8)
	hg.box(Vector3(0, -0.1, 1), Vector3(12, 0.2, 8))
	for s: float in [-1.0, 1.0]:
		hg.xf = Transform3D(Basis.IDENTITY, Vector3(s * 1.75, 0, 2.5))
		Kit.pillar(hg, 4.5, 0.3, 16)
		hg.xf = Transform3D(Basis(Vector3.UP, PI), Vector3(s * 0.95, 2.6, 2.98))
		Kit.banner(hg, Color(0.55, 0.09, 0.08), 1.9)
	var hm := MeshInstance3D.new()
	hm.mesh = hg.mesh()
	hm.material_override = G.world.m_in
	u.cc_vp.add_child(hm)
	en.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	en.ambient_light_color = Color(0.75, 0.7, 0.65)
	en.ambient_light_energy = 0.6
	cam.environment = en
	u.cc_vp.add_child(cam)
	for q: Array in [[Vector3(-35, 150, 0), Color(1, 0.88, 0.72), 1.15], [Vector3(-15, -40, 0), Color(0.5, 0.6, 1.0), 0.6]]:
		var l := DirectionalLight3D.new()
		l.rotation_degrees = q[0]
		l.light_color = q[1]
		l.light_energy = q[2]
		u.cc_vp.add_child(l)
	u.cc_dirty = true
	var vp := u.cc_vp
	var go := func() -> void:
		var last := 0
		while is_instance_valid(vp) and vp.is_inside_tree():
			if u.cc_dirty and Time.get_ticks_msec() - last > 90:
				u.cc_dirty = false
				last = Time.get_ticks_msec()
				var o := u.cc_rig
				u.cc_rig = Rig.new()
				u.cc_rig.fine = true
				vp.add_child(u.cc_rig)
				u.cc_rig.build(look(u.cc), gear(u.cc))
				if is_instance_valid(o): o.queue_free()
			var dt := u.get_process_delta_time()
			var near := tab in ["Face", "Eyes", "Hair", "Marks", "Name"]
			var hy: float = 1.605 * u.cc_rig.S if is_instance_valid(u.cc_rig) else 1.64
			cam.position = cam.position.lerp(Vector3(0, hy if near else 0.98, -1.05 if near else -3.7), 1.0 - exp(-dt * 6))
			if is_instance_valid(u.cc_rig):
				u.cc_rig.tick(dt)
				u.cc_rig.rotation.y = turn
			await u.get_tree().process_frame
	go.call()
