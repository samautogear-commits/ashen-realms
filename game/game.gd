extends Node3D
const VERSION := "0.8.0"
var playing := false
var god := false
var in_city := false
var arrest_cd := 0.0
var cut := 0.0
var wild_t := 4.0
var ev_t := 90.0
var auto_t := 300.0
var menu_t := 0.0
var menu_y := 0.0
var menu_cam := Camera3D.new()
var wilds: Array = []
var stack: Array = []
var loading := false
var qt := 0.0
var fight_t := 0.0
var lens := 0.0
var hello := 0.0
const ACTS := {"fwd": [KEY_W, KEY_UP], "back": [KEY_S, KEY_DOWN], "left": [KEY_A, KEY_LEFT], "right": [KEY_D, KEY_RIGHT], "jump": [KEY_SPACE], "sprint": [KEY_SHIFT], "sneak": [KEY_CTRL], "dodge": [KEY_ALT], "interact": [KEY_E], "cast": [KEY_Q], "flask1": [KEY_V], "flask2": [KEY_B], "lock": [KEY_G], "view": [KEY_F], "mount": [KEY_H], "sheathe": [KEY_R], "echo": [KEY_Z], "inv": [KEY_I, KEY_TAB], "magic": [KEY_P], "skills": [KEY_K], "map": [KEY_M], "journal": [KEY_J], "party": [KEY_C], "wait": [KEY_T], "hoard": [KEY_BACKSPACE], "pause": [KEY_ESCAPE], "qsave": [KEY_F5], "chat": [KEY_ENTER, KEY_KP_ENTER], "social": [KEY_O], "yes": [KEY_Y], "no": [KEY_N], "qload": [KEY_F9], "look_l": [], "look_r": [], "look_u": [], "look_d": [], "attack": [], "block": []}
const PAD := {"jump": JOY_BUTTON_Y, "interact": JOY_BUTTON_A, "dodge": JOY_BUTTON_B, "echo": JOY_BUTTON_X, "sprint": JOY_BUTTON_LEFT_STICK, "sneak": JOY_BUTTON_RIGHT_STICK, "cast": JOY_BUTTON_RIGHT_SHOULDER, "lock": JOY_BUTTON_LEFT_SHOULDER, "inv": JOY_BUTTON_BACK, "pause": JOY_BUTTON_START, "flask1": JOY_BUTTON_DPAD_UP, "hot1": JOY_BUTTON_DPAD_RIGHT, "flask2": JOY_BUTTON_DPAD_DOWN, "hot2": JOY_BUTTON_DPAD_LEFT}
const AXIS := {"left": [JOY_AXIS_LEFT_X, -1], "right": [JOY_AXIS_LEFT_X, 1], "fwd": [JOY_AXIS_LEFT_Y, -1], "back": [JOY_AXIS_LEFT_Y, 1], "look_l": [JOY_AXIS_RIGHT_X, -1], "look_r": [JOY_AXIS_RIGHT_X, 1], "look_u": [JOY_AXIS_RIGHT_Y, -1], "look_d": [JOY_AXIS_RIGHT_Y, 1], "attack": [JOY_AXIS_TRIGGER_RIGHT, 1], "block": [JOY_AXIS_TRIGGER_LEFT, 1]}
func _ready() -> void:
	if G.testing(): DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	G.game = self
	G.rng.randomize()
	G.cfg = {"quality": 2, "pixel": 0, "vol": 0.8, "music": 0.0, "sfx": 0.9, "amb": 0.7, "sens": 1.0, "fov": 75, "numbers": true, "shake": 1.0, "finish": true, "diff": 1, "third": true, "vsync": true, "survival": false, "timescale": 1.0, "mine": true, "ink": false}
	var f := FileAccess.open("user://settings.dat", FileAccess.READ)
	if f:
		G.cfg.merge(f.get_var(), true)
	if not G.cfg.has("hush"):  # the music is off until the player turns it up under Audio (0.8.0)
		G.cfg.hush = true
		G.cfg.music = 0.0
	Look.fresh()
	add_child(Net.new())
	add_child(Deeds.new())
	Items.setup()
	Magic.setup()
	_inputs()
	G.s = fresh()
	G.s.time = 18.2
	var qa := OS.get_cmdline_user_args()
	G.cfg.erase("full")  # always a window with its title bar and its X, never the whole screen
	apply_cfg()
	if qa.is_empty():
		_fit_window()
	var ui := UI.new()
	add_child(ui)
	G.ui = ui
	ui.loading(true, "Waking the realm")
	await get_tree().process_frame
	await get_tree().process_frame
	add_child(Snd.new())
	add_child(Voice.new())
	var w := World.new()
	w.process_mode = PROCESS_MODE_PAUSABLE
	add_child(w)
	add_child(menu_cam)
	var em := Fx.trail(menu_cam, Color(1, 0.55, 0.18), 0.035, 150)  # embers drift past while the title stands
	em.position = Vector3(0, -2.4, -5)
	em.lifetime = 5.0
	em.preprocess = 5.0
	em.local_coords = true
	var pm := em.process_material as ParticleProcessMaterial
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(6, 1.6, 2.2)
	pm.direction = Vector3(0.4, 1, 0)
	pm.spread = 25
	pm.initial_velocity_min = 0.4
	pm.initial_velocity_max = 1.2
	pm.gravity = Vector3(0.12, 0.1, 0)
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.8
	pm.turbulence_noise_scale = 2.0
	menu_cam.far = 7000
	menu_cam.fov = 60
	menu_cam.current = true
	_menu_pos(0)
	_shot(0)
	await w.settle(menu_cam.global_position)
	ui.loading(false)
	G.snd.music("menu")
	ui.main_menu()
	if not qa.is_empty() and qa[0].begins_with("--qa"):
		var t: Node = load("res://qanet.gd" if "=net" in qa[0] else "res://qa.gd").new()
		add_child(t)
func _inputs() -> void:
	for i in 8:
		ACTS_ADD("hot%d" % (i + 1), [KEY_1 + i])
	for a: String in ACTS:
		ACTS_ADD(a, ACTS[a])
	for b: Array in [["attack", MOUSE_BUTTON_LEFT], ["block", MOUSE_BUTTON_RIGHT], ["lock", MOUSE_BUTTON_MIDDLE]]:
		var e := InputEventMouseButton.new()
		e.button_index = b[1]
		InputMap.action_add_event(b[0], e)
	for a: String in PAD:
		var e := InputEventJoypadButton.new()
		e.button_index = PAD[a]
		InputMap.action_add_event(a, e)
	for a: String in AXIS:
		var e := InputEventJoypadMotion.new()
		e.axis = AXIS[a][0]
		e.axis_value = AXIS[a][1]
		InputMap.action_add_event(a, e)
func ACTS_ADD(a: String, ks: Array) -> void:
	InputMap.add_action(a, 0.25)
	for k: int in ks:
		var e := InputEventKey.new()
		e.physical_keycode = k as Key
		InputMap.action_add_event(a, e)
func _fit_window() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
	var r := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
	var bar := DisplayServer.window_get_size_with_decorations() - DisplayServer.window_get_size()
	var room := Vector2(r.size - bar) * 0.94
	var k := minf(room.x / 1600.0, room.y / 900.0)
	var s := Vector2i(Vector2(1600, 900) * minf(k, 1.6))
	DisplayServer.window_set_size(s)
	DisplayServer.window_set_position(r.position + (r.size - s - bar) / 2 + Vector2i(bar.x / 2, bar.y - bar.x / 2))
func apply_cfg() -> void:

	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if G.cfg.vsync else DisplayServer.VSYNC_DISABLED)
	if G.world:
		G.world.set_quality()
	if G.snd:
		G.snd.apply()
	var f := FileAccess.open("user://settings.dat", FileAccess.WRITE)
	if f:
		f.store_var(G.cfg)
func fresh() -> Dictionary:
	return {"v": VERSION, "name": "Traveller", "race": "Human", "bg": "Wanderer", "look": Mobs.rand_look(G.rng), "lv": 1, "xp": 0.0, "perk": 0, "stat": 0, "flask": [3, 2], "flaskm": [3, 2], "fire": {}, "up_hp": 0, "up_mp": 0, "up_sp": 0, "skills": {}, "perks": {}, "pkv": {}, "gold": 25, "inv": [], "uid": 1, "equip": {}, "spells": {}, "spell": "", "hot": ["", "", "", "", "", "", "", ""], "q": {}, "done": {}, "track": "", "disc": {}, "cleared": {}, "looted": {}, "bosses": {}, "time": 8.0, "bounty": 0, "fac": {}, "mem": {}, "allies": [], "mounts": [], "mount": "", "houses": {}, "stash": [], "flags": {}, "echo": 0, "harvest": {}, "food": 100.0, "stock": {}, "kills": 0, "pos": Vector3.ZERO, "yaw": 0.0, "last_town": -1, "digs": []}
# ---------- start, save, load ----------
func new_game(o: Dictionary) -> void:
	make_hero(o)
	await _enter_world()
	opening()
func make_hero(o: Dictionary) -> void:
	var s := fresh()
	s.merge(o, true)
	G.s = s
	var b: Array = Player.BG[s.bg]
	for sl: String in ["chest", "legs", "feet"]:
		var a := Items.armor(sl, "Leather" if s.bg in ["Soldier", "Berserker", "Hunter", "Thief"] else "Cloth")
		if s.has("wear"): a.tint = s.wear[sl]
		give(a, true)
	for k: String in b[1]:
		if Items.WT.has(k):
			give(Items.weapon(k, "Iron"), true)
		elif k == "shield":
			give(Items.armor("shield", "Iron"), true)
		elif Magic.S.has(k):
			learn(k, true)
		else:
			give(Items.stack(k, {"arrow": 40, "pick": 8, "hp1": 3, "bread": 3}.get(k, 1)), true)
	if s.has("luck"):  # the first surprise: dressed like the guards of the keep
		s.erase("luck")
		s.inv = s.inv.filter(func(i: Dictionary) -> bool: return i.get("k", "") not in ["armor", "weapon"] or i.get("t", "") in ["bow", "staff"])
		s.equip = {}
		var e := Create.guard()
		s.wear = {"cape": e.cape}
		for sl: String in ["weapon", "shield", "chest", "legs", "feet", "head", "hands"]: give(e[sl], true)
		for i: Dictionary in s.inv:
			if i.get("k", "") == "armor" or i.get("t", "") == "sword": _auto(i)
	else:
		for i: Dictionary in s.inv: _auto(i)
	for k: String in b[2]:
		s.skills[k] = [1 + b[2][k], 0.0]
	if s.spells.is_empty():
		learn("Mend", true)
	give(Items.stack("hp1", 2), true)
	var r := Quests.ruin()
	s.time = 6.4
	s.pos = r.pos + Vector3(6, 0.5, 9)
	s.yaw = 0.5
	s.disc[str(r.id)] = 1
	s.last_town = r.id
func opening() -> void:
	var s := G.s
	Quests.start(Quests.main(0) if Learn.skip else Learn.quest())
	G.ui.story_text("HARROW'S REST", ["You wake to heat on your face and the sound of wings going away.", "The inn is gone. Most of the village is gone. It is very quiet. An old man with a sword is looking down at you."])
	var dr := Mob.make("dragon", 20, s.pos + Vector3(30, 34, -60), {})
	dr.set_script_fly()
	add_child(dr)
	dr.name = "Omen"
func _auto(i: Dictionary) -> void:
	if not i.has("k"):
		return
	var sl := "" if i.k not in ["weapon", "armor"] else "weapon" if i.k == "weapon" else String(i.t)
	if sl == "weapon" and G.s.equip.has("weapon"):
		sl = "off"
	if sl != "" and not G.s.equip.has(sl):
		G.s.equip[sl] = i.uid
func _enter_world() -> void:
	loading = true
	G.ui.close()
	_menu_off()
	G.ui.loading(true, G.pick(["Hold the attack button for a heavy blow.", "Raise your guard just as a blow lands to parry it.", "Frozen enemies shatter under heavy attacks.", "Giants leave you alone if you leave them alone.", "Three lit braziers open a hidden vault.", "Press Z beside the fallen to take their echoes.", "Lightning strikes harder in the rain."]))
	_clean()
	await get_tree().process_frame
	var p := Player.new()
	p.position = G.s.pos
	p.yaw = G.s.yaw
	add_child(p)
	p.setup()
	p.set_physics_process(false)
	G.world.weather = "clear"
	await G.world.settle(G.s.pos)
	p.global_position.y = G.floor_y(p.global_position) + 0.3
	p.hp = G.s.get("hp", 9999.0)
	p.mp = G.s.get("mp", 9999.0)
	p.sp = p.msp
	p.hp = minf(p.hp, p.mhp)
	p.mp = minf(p.mp, p.mmp)
	for a: Dictionary in G.s.allies:
		spawn_ally(a)
	await get_tree().physics_frame
	await get_tree().physics_frame
	p.set_physics_process(true)
	playing = true
	loading = false
	G.ui.loading(false)
	G.ui.hud.visible = true
	G.hold_mouse(true)
	auto_t = 300
func _clean() -> void:
	playing = false
	Engine.time_scale = 1
	if G.inside:
		G.inside.queue_free()
		G.inside = null
	stack.clear()
	G.ui.boss = null
	G.deeds._unsee()
	if G.on:
		G.net.reset()
	for a in G.actors.duplicate():
		a.queue_free()
	for k: int in G.world.sites:
		G.world.sites[k].live = false
		G.world.sites[k].actors.clear()
	wilds.clear()
	if G.player:
		G.player.cam.queue_free()
		G.player = null
func save(slot: String) -> bool:
	if not playing or G.player.dead:
		return false
	stamp()
	if G.on:  # the server keeps it
		G.net.send("save", [Wire.pack(G.s)])
		return true
	return _save_file(slot)
func stamp() -> void:
	if not playing or not is_instance_valid(G.player):
		return
	var p := G.player
	G.s.hp = p.hp if not p.dead else p.mhp * 0.3
	G.s.mp = p.mp
	G.s.pos = stack[0].out if not stack.is_empty() else p.global_position + Vector3(0, 0.2, 0)
	G.s.yaw = p.yaw
	G.s.where = G.inside.title if G.inside else G.REG[G.world.region]
	G.s.stamp = Time.get_datetime_string_from_system(false, true)
func _save_file(slot: String) -> bool:
	var f := FileAccess.open("user://%s.tmp" % slot, FileAccess.WRITE)
	if not f:
		G.say("Saving failed: the save folder is not writable.", Color(1, 0.5, 0.4))
		return false
	f.store_var(G.s)
	f.close()
	var d := DirAccess.open("user://")
	if d.file_exists(slot + ".sav"):
		d.rename(slot + ".sav", slot + ".bak")
	return d.rename(slot + ".tmp", slot + ".sav") == OK
static func peek(slot: String) -> Dictionary:
	for e: String in [".sav", ".bak"]:
		if not FileAccess.file_exists("user://" + slot + e):
			continue
		var f := FileAccess.open("user://" + slot + e, FileAccess.READ)
		if not f:
			continue
		var v: Variant = f.get_var()
		if v is Dictionary and v.has("lv"):
			return v
	return {}
func older(s: Dictionary) -> void:  # a character from before the towns grew and the story was written anew
	if String(s.v).naturalnocasecmp_to("0.6.0") >= 0: return
	if s.q.has("main0") and String(s.v).naturalnocasecmp_to("0.4.0") < 0: s.q.main0 = Quests.main(0)  # its raiders are gone
	s.v = VERSION
	# the world has grown five times larger: everybody wakes up in the last town they knew, and is paid back for houses that stood elsewhere
	Tales.setup()
	for k: String in s.q.keys():
		var q: Dictionary = s.q[k]
		if q.get("main", false) and q.has("i"):
			var n := Quests.main(q.i)
			if not n.is_empty():
				n.st = mini(q.st, n.stages.size() - 1)
				n.cnt = q.cnt
				s.q[k] = n
			continue
		for L: Array in Tales.by.values():
			for t: Dictionary in L:
				if t.id == k:
					var n := Tales.build(t, q.get("npc", ""))
					n.st = mini(q.st, n.stages.size() - 1)
					n.cnt = q.cnt
					s.q[k] = n
					q = {}
		if q.is_empty(): continue
		for x: Dictionary in q.stages:
			if x.has("pos") and x.has("place"): x.erase("pos")
	if not s.houses.is_empty():
		s.gold += 1200 * s.houses.size()
		s.houses = {}
	s.harvest = {}
	s.digs = []
	for L: Array in [s.inv, s.stash]:  # things that no longer exist
		for i: Dictionary in L.duplicate():
			if i.has("id") and not Items.D.has(i.id): L.erase(i)
	var last: Dictionary = G.world.places[clampi(int(s.last_town), 0, G.world.places.size() - 1)]
	s.pos = gate(last)
	s.pos.y = G.world.height(s.pos.x, s.pos.z) + 0.4
	for p: Dictionary in G.world.places:  # a house may stand there now
		if p.type in ["city", "town", "castle"] and p.sub != "under" and s.pos is Vector3 and Vector2(s.pos.x - p.pos.x, s.pos.z - p.pos.z).length() < p.rad + 8:
			s.pos = gate(p)
			s.pos.y = G.world.height(s.pos.x, s.pos.z) + 0.4
func load_game(slot: String) -> void:
	var v := peek(slot)
	if v.is_empty():
		G.say("There is no saved game there.")
		return
	var s := fresh()
	s.merge(v, true)
	G.s = s
	older(s)
	get_tree().paused = false
	await _enter_world()
func to_menu() -> void:
	_clean()
	get_tree().paused = false
	G.s = fresh()
	G.s.time = 18.2
	menu_cam.current = true
	G.ui.hud.visible = false
	G.snd.music("menu")
	G.ui.shade.color.a = 1.0
	_shot(0)
	G.ui.main_menu()
# ---------- the pictures behind the title: one slow camera move after another, each fading into the next ----------
var shots: Array = []
var shot_i := 0
var shot_t := 0.0
var shot_n: Node3D = null
const SHOT := 11.0
func _shots() -> void:
	var W := G.world
	var one := func(type: String, reg: int) -> Dictionary:
		for p: Dictionary in W.places:
			if p.type == type and p.region == reg and p.get("sub", "") != "under":
				return p
		return W.places[3]
	var P: Array = [
		[W.places[3], 235.0, 42.0, 2.2, 0.030, 17.3, "clear", "dragon"],
		[one.call("castle", 4), 150.0, 30.0, 0.6, 0.035, 15.5, "ash", "dragon"],
		[one.call("city", 0), 210.0, 46.0, 4.0, 0.030, 8.0, "snow", ""],
		[one.call("town", 5), 150.0, 38.0, 1.2, 0.035, 17.6, "clear", ""],
		[one.call("castle", 9), 170.0, 40.0, 5.2, 0.030, 10.0, "storm", "dragon"],
		[one.call("city", 1), 200.0, 36.0, 3.0, 0.030, 7.2, "clear", ""],
		[one.call("ruin", 7), 90.0, 14.0, 2.0, 0.040, 8.4, "fog", ""],
		[one.call("city", 8), 230.0, 50.0, 1.0, 0.030, 12.0, "clear", ""],
		[one.call("castle", 3), 140.0, 22.0, 2.6, 0.035, 6.4, "clear", "dragon"]]
	for q: Array in P:
		shots.append({"c": q[0].pos, "r": maxf(q[1], q[0].rad * 1.15), "h": q[2], "a": q[3], "v": q[4], "time": q[5], "w": q[6], "d": q[7]})
func _menu_pos(dt: float) -> void:
	if shots.is_empty():
		_shots()
	var s: Dictionary = shots[shot_i]
	shot_t += dt
	var way := 1.0 if shot_i % 2 == 0 else -1.0
	var u := clampf(shot_t / (SHOT + 1.0), 0, 1)
	var sweep: float = u * u * (3 - 2 * u) * 0.95 + shot_t * s.v * 0.6  # one long swoop: high and wide first, then low and close
	var a: float = s.a + sweep * way
	var far: float = s.r * lerpf(1.28, 0.74, smoothstep(0.0, 1.0, u))
	var p: Vector3 = s.c + Vector3(cos(a) * far, 0, sin(a) * far)
	var land_ := maxf(maxf(G.world.height(p.x, p.z), s.c.y), 1.0)
	menu_y = land_ if shot_t <= dt * 1.5 else lerpf(menu_y, land_, 1.0 - exp(-dt * 1.2))
	p.y = maxf(menu_y + s.h * lerpf(2.1, 0.62, smoothstep(0.0, 0.9, u)), land_ + 5)
	menu_cam.global_position = p
	menu_cam.look_at(s.c + Vector3(0, 10 + u * 9, 0))
	menu_cam.rotate_object_local(Vector3.UP, 0.16)  # the place stands right of the menu
	menu_cam.rotate_object_local(Vector3.BACK, sin(u * PI) * 0.045 * way + sin(menu_t * 0.6) * 0.006)
	menu_cam.fov = lerpf(66, 54, u)
	G.s.time = s.time
	G.world.weather = s.w
	G.world.w_t = 9.0
	if shot_n:
		var b: float = shot_t * 0.22 + s.a + 1.0
		var n := -menu_cam.global_basis.z * 72 + menu_cam.global_basis.x * 14  # it wheels between us and the place
		shot_n.global_position = menu_cam.global_position + n + Vector3(cos(b * 1.6) * 26, 3 + sin(shot_t * 0.6) * 5, sin(b * 1.6) * 26)
		shot_n.rotation.y = -b * 1.6 + PI
		(shot_n as Rig).tick(dt)
	if G.ui:
		var out := shot_t > SHOT
		G.ui.shade.color.a = move_toward(G.ui.shade.color.a, 1.0 if out else 0.0, dt * 0.9 if out or shot_t > 0.9 else 0.0)
		if out and G.ui.shade.color.a >= 1.0:
			_shot((shot_i + 1) % shots.size())
func _shot(i: int) -> void:
	shot_i = i
	shot_t = 0.0
	if shot_n:
		shot_n.queue_free()
		shot_n = null
	var s: Dictionary = shots[i]
	if s.d == "dragon":
		var r := Rig.new()
		add_child(r)
		r.build(Mobs.def("dragon").look)
		r.fly = true
		r.speed = 9
		shot_n = r
	# straight to this place's own sky instead of drifting there
	var q: Array = {"clear": [0.18, 0, 0, 0, 0.0, 0.8], "rain": [0.9, 1, 0, 0, 0.35, 1.5], "storm": [0.85, 1, 0, 0, 0.3, 2.6], "snow": [0.6, 0, 1, 0, 0.3, 1.0], "ash": [0.6, 0, 0, 1, 0.4, 1.0], "fog": [0.6, 0, 0, 0, 1.1, 0.4]}[s.w]
	G.world.cover = q[0]
	G.world.wet = q[1]
	G.world.snowy = q[2]
	G.world.ash = q[3]
	G.world.fogx = q[4]
	G.world.wind = q[5]
func _menu_off() -> void:
	if shot_n:
		shot_n.queue_free()
		shot_n = null
	G.ui.shade.color.a = 0
	G.world.w_t = 0.0
var beam: MeshInstance3D = null
func _waymark() -> void:  # a pillar of blue light over the place chosen on the map
	var w: Variant = s_wp()
	if w != null and Vector2(w.x - G.player.global_position.x, w.z - G.player.global_position.z).length() < 22:
		G.s.wp = null
		w = null
		G.say("You are there.", Color(0.55, 0.88, 1))
	if beam == null:
		if w == null: return
		beam = MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = 1.6
		c.bottom_radius = 1.6
		c.height = 700
		c.cap_top = false
		c.cap_bottom = false
		beam.mesh = c
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.albedo_color = Color(0.2, 0.65, 1, 0.35)
		m.disable_fog = true
		beam.material_override = m
		beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(beam)
	beam.visible = w != null and G.inside == null
	if w == null: return
	var far := Vector2(w.x - G.player.global_position.x, w.z - G.player.global_position.z).length()
	beam.global_position = Vector3(w.x, w.y + 340, w.z)
	beam.scale = Vector3(1, 1, 1) * Vector3(clampf(far / 260.0, 0.5, 14), 1, clampf(far / 260.0, 0.5, 14))
func s_wp() -> Variant: return G.s.get("wp")
# ---------- frame ----------
func _process(dt: float) -> void:
	if not G.world or not G.world.is_node_ready() or loading:
		return
	if not playing:
		menu_t += dt
		_menu_pos(minf(dt, 0.05))
		G.world.tick(dt, menu_cam.global_position)
		return
	if get_tree().paused:
		return
	var p := G.player
	G.s.time += dt / 60.0 * (G.cfg.timescale if not G.on else 1.0)
	cut = maxf(0, cut - dt)
	arrest_cd -= dt
	G.world.tick(dt, p.global_position if not p.cam.is_inside_tree() else p.cam.global_position)
	if p.dead:
		return
	Learn.tick(dt)
	_waymark()
	_spar(dt)
	qt -= dt
	if qt <= 0:
		qt = 0.5
		Quests.on("reach", null)
		Quests.on("have", null)
		_altars()
		_mood()
		_hunger()
	auto_t -= dt
	if auto_t <= 0:
		auto_t = 300 if not G.on else 45
		if G.on:
			save("auto")
		elif not in_fight():
			if save("auto"):
				G.say("Autosaved")
	if not G.inside:
		wild_t -= dt
		if wild_t <= 0:
			wild_t = 5.0
			_wild()
			if G.rng.randf() < 0.75 and (not G.on or G.net.lead()): Wayside.walkers()
		if G.on and not G.net.lead():
			return
		ev_t -= dt
		if ev_t <= 0:
			ev_t = G.rng.randf_range(140, 260)
			_event()
func in_fight() -> bool:
	return fight_t > 0
func _mood() -> void:
	fight_t -= 0.5
	for a in G.actors:
		if a is Mob and not a.dead and a.foe == G.player and a.global_position.distance_to(G.player.global_position) < 40:
			fight_t = 5.0
		if G.on and G.ui.boss == null and a is Mob and not a.dead and a.alert > 0 and (a.boss != "" or a.has_meta("champ")) and a.global_position.distance_to(G.player.global_position) < 60:
			G.ui.boss = a  # it may be after someone else
	in_city = false
	var here := {}
	if not G.inside:
		for id: int in G.world.sites:
			var pl: Dictionary = G.world.sites[id].place
			if pl.type in ["city", "town"] and pl.pos.distance_to(G.player.global_position) < pl.rad + 12:
				in_city = true
				here = pl
				G.s.last_town = pl.id
	var b := G.ui.boss
	if b and (not is_instance_valid(b) or b.dead or b.global_position.distance_to(G.player.global_position) > 95):
		G.ui.boss = null
	G.snd.music("boss" if G.ui.boss else "battle" if in_fight() else "dungeon" if G.inside and G.inside.dungeon else "town" if in_city or (G.inside and not G.inside.dungeon) else "night" if G.is_night() else "explore" if G.world.region in [1, 3, 8, 5] else "explore2")
func _hunger() -> void:
	if not G.cfg.survival:
		return
	G.s.food = maxf(0, G.s.food - 0.035)
	if G.s.food <= 0:
		G.player.sp = minf(G.player.sp, G.player.msp * 0.5)
		G.player.hp = maxf(1, G.player.hp - 0.4)
# ---------- population ----------
func scaled(l: int) -> int:
	return clampi(G.s.lv, l, l + 7)
func populate(st: Site) -> void:
	if not playing and not loading:
		return
	if st.node and not st.node.has_meta("scene"):
		st.node.set_meta("scene", true)
		Plight.scene(st)
		Buggy.scene(st)
	if G.on and not st.mine:  # ask first: someone else may already be running this place
		G.net.claim("@%d" % st.place.id)
		return
	var p := st.place
	var night := G.is_night()
	if st.spawns.size() > 0 and not calm(p.pos) and int(G.s.cleared.get(str(p.id), -99)) + 5 <= G.day():
		for sp: Array in st.spawns:
			var g: String = sp[0]
			var id := g if g.begins_with("boss:") else String(G.pick(Mobs.GR[g]))
			if g.begins_with("boss:"):
				if G.s.bosses.has(g.substr(5)) or (g == "boss:nythrax" and not G.s.q.has("main12")):
					continue
			_put(st, id, scaled(p.lv) if not g.begins_with("boss:") else p.lv, sp[1], _leader(g, id))
	if p.type == "shrine" and not G.s.flags.has("champ%d" % p.id) and G.s.done.has("main0"):
		_champion(st)
	if p.type == "ruin":

		var n := person("survivor", 777, p, st.ground(p.pos + Vector3(2.2, 0, 1.6)), {"fix": true, "name": "Maera Thornfield"})
		add_child(n)
		st.actors.append(n)
	Plight.put(st)
	Buggy.put(st)
	for q: Dictionary in G.s.q.values():
		var s := Quests.cur(q)
		if s.get("t", "") == "talk" and Camp.NAMED.has(s.who) and int(s.place) == p.id: cast.call_deferred(s)
		if s.get("t", "") == "boss" and s.get("b", "") == "nythrax" and int(s.place) == p.id: helpers.call_deferred(s)
	var pts: Array = []
	for h: Dictionary in st.homes:
		pts.append(h.out)
	for q: Vector3 in st.stalls:
		pts.append(q + Vector3(0, 0, 3))
	pts.append(p.pos + Vector3(4, 0, 0))
	pts.append(p.pos + Vector3(-4, 0, 3))
	pts.append_array(st.walks)
	var core := pts.filter(func(q: Vector3) -> bool: return Vector2(q.x - p.pos.x, q.z - p.pos.z).length() < 75) if p.type == "city" else pts
	for f: Dictionary in st.folk:
		var h: Dictionary = f.get("home", G.pick(st.homes))
		var L: Array = core if f.get("core", false) and core.size() > 4 else pts
		var o := {"pts": L, "door": h.out}
		var at: Vector3 = G.pick(L) if not night or f.role == "guard" else h.out
		if f.role == "guard" and f.i < st.gates.size():
			o.post = st.gates[f.i] + (p.pos - st.gates[f.i]).normalized().rotated(Vector3.UP, 1.2) * 3.4
			at = o.post
		if f.has("at"):
			o.post = f.at
			for k: String in ["act", "yaw", "way"]:
				if f.has(k): o[k] = f[k]
			at = f.at if not night or f.get("way", "") in ["camp", "watch"] else h.out
		if f.role == "smith":
			o.post = h.get("work", h.out)
			at = o.post if not night else h.out
		var n := person(f.role, p.id * 1000 + f.i, p, st.ground(at), o)
		add_child(n)
		st.actors.append(n)
		if night and f.role != "guard" and f.get("way", "") != "camp":
			n.gone = true
			n.visible = false
			n.collision_layer = 0
func cast(s: Dictionary) -> void:  # the people of the story stand where the story needs them
	var st: Site = G.world.sites.get(int(s.place))
	if st == null or not st.live: return
	for a in G.actors:
		if a is Mob and not a.gone and a.npc.get("role", "") == s.who and a.npc.get("place", -1) == s.place: return
	var k: int = Camp.NAMED.keys().find(s.who)
	var n := person(s.who, 9100 + k, st.place, st.ground(st.place.pos + [Vector3(2.6, 0, -2.2), Vector3(-2.4, 0, 3.0), Vector3(-3.2, 0, -2.4)][k]), {"fix": true, "name": Camp.NAMED[s.who]})
	n.set_meta("story", true)
	add_child(n)
	st.actors.append(n)
func helpers(s: Dictionary) -> void:  # everybody who was won over comes to the last mountain
	var p: Dictionary = G.world.places[int(s.place)]
	for a in G.actors:
		if a.has_meta("helper"): return
	var L: Array = []
	var f: Dictionary = G.s.flags
	for i in 2 + (2 if f.has("a_queen") else 0) + (2 if f.has("a_gold") else 0) + (1 if f.has("a_wall") else 0): L.append("guard")
	if f.has("a_tamsin"): L.append("tamsin")
	if f.has("a_corin"): L.append("corin")
	for i in L.size():
		var a := PI * (0.2 + 0.6 * i / maxf(1, L.size() - 1))
		var at: Vector3 = p.pos + Vector3(cos(a), 0, sin(a)) * 27
		at.y = G.world.height(at.x, at.z)
		var n := person(L[i], 9100 + Camp.NAMED.keys().find(L[i]) if L[i] != "guard" else 9200 + i, p, at, {"name": Camp.NAMED.get(L[i], ["Soldier of the Legion", "Free Company soldier", "Soldier of the Wall"][i % 3]), "post": at})
		n.set_meta("helper", true)
		n.mhp *= 6
		n.hp = n.mhp
		add_child(n)
		wilds.append(n)
	if f.has("a_giants") or f.has("col_wake"):
		var at: Vector3 = p.pos + Vector3(0, 0, 32)
		at.y = G.world.height(at.x, at.z)
		var d := Mobs.def("giant")
		d.team = "civil"
		d.n = "Giant of the Ridge" if f.has("a_giants") else "Iron Watcher"
		var n := Mob.make("giant", p.lv, at, {"def": d})
		n.set_meta("helper", true)
		add_child(n)
		wilds.append(n)
	if L.size() > 2: G.ui.banner("You are not alone", "They came")
func _leader(g: String, id: String) -> Dictionary:  # whoever leads a place counts as its leader, also where that is only the biggest beast
	var d := Mobs.def(id)
	if not g.ends_with("_chief") or d.has("chief"):
		return {}
	d.look = d.look.duplicate(true)
	d.look.s = d.look.get("s", 1.0) * 1.15
	d.hp *= 1.7
	d.xp *= 2.0
	d.chief = 1
	d.n = "Elder " + d.n
	return {"def": d}
func _put(st: Variant, id: String, l: int, at: Vector3, o := {}) -> Mob:
	var m := Mob.make(id, l, at + Vector3(0, 0.1, 0), o)
	add_child(m)
	m.set_meta("site", st.place.id if st is Site else -1)
	st.actors.append(m)
	return m
func person(role: String, sd: int, p: Dictionary, at: Vector3, o := {}) -> Mob:
	var r := RandomNumberGenerator.new()
	r.seed = sd
	var lk := Mobs.rand_look(r)
	var e := {}
	var cl := func(m: String, t: Color) -> void:
		for s: String in ["chest", "legs", "feet"]:
			e[s] = {"m": m, "tint": t.darkened(0.25 if s != "chest" else 0.0)} if m in ["Cloth", "Leather"] else {"m": m}
	var tc: Color = G.pick([Color(0.55, 0.3, 0.25), Color(0.3, 0.42, 0.5), Color(0.4, 0.45, 0.28), Color(0.6, 0.5, 0.32), Color(0.45, 0.33, 0.45), Color(0.65, 0.6, 0.5)], r)
	cl.call("Cloth", tc)
	var rg: int = p.region
	if rg == 1:
		lk.ears = 0.09
	elif rg == 6:
		lk.s = 0.8
		lk.bulk = 1.3
		lk.beard = 3 if not lk.fem else 0
	elif rg == 4 and r.randf() < 0.5:
		lk.skin = Color(0.42, 0.45, 0.55)
		lk.ears = 0.09
	elif rg == 2 and r.randf() < 0.4:
		lk.merge({"layer": 35, "skin": Color(0.4, 0.58, 0.38), "snout": 0.09, "ears": -1, "tail": true, "style": 0, "beard": 0}, true)
	elif rg == 9 and r.randf() < 0.4:
		lk.merge({"skin": Color(0.42, 0.52, 0.36), "tusks": 0.04, "bulk": 1.2}, true)
	if role == "survivor": lk = {"fem": true, "skin": Color(0.84, 0.66, 0.54), "hair": Color(0.5, 0.47, 0.44), "style": 17, "eyes": Color(0.35, 0.45, 0.5), "age": 0.6, "freckle": 0.4}
	if role in ["ruler", "survivor"]:  # these are known by name
		lk.fem = role == "survivor" or Voice.RFEM[rg]
		if lk.fem:
			lk.beard = 0
	if role in ["priest", "smith", "apothecary"] and p.type == "city": lk.fem = Voice.fem_of(role, rg)
	if o.has("fem"): lk.fem = o.fem
	if lk.fem: lk.beard = 0
	if o.has("tint"): cl.call("Cloth", o.tint)
	match role:
		"veteran":
			lk = {"fem": false, "skin": Color(0.76, 0.58, 0.46), "hair": Color(0.66, 0.65, 0.63), "style": 3, "beard": 3, "eyes": Color(0.4, 0.5, 0.55), "age": 0.8, "scar": 1, "bulk": 1.12}
			cl.call("Leather", Color(0.4, 0.3, 0.2))
			e.weapon = Items.weapon("sword", "Iron")
			e.cape = Color(0.24, 0.3, 0.2)
		"driver":
			lk.hat = true
		"ostler":
			e.hands = {"m": "Leather"}
		"tamsin":
			lk = {"fem": true, "skin": Color(0.82, 0.62, 0.48), "hair": Color(0.42, 0.28, 0.16), "style": 9, "eyes": Color(0.45, 0.45, 0.25), "freckle": 1.0, "smile": 0.5, "nose": 0.95, "muscle": 0.4}
			cl.call("Leather", Color(0.6, 0.2, 0.16))
			e.weapon = Items.weapon("sword", "Steel")
			e.cape = Color(0.5, 0.1, 0.12)
		"corin":
			lk = {"fem": false, "skin": Color(0.62, 0.44, 0.32), "hair": Color(0.08, 0.07, 0.07), "style": 7, "beard": 4, "eyes": Color(0.6, 0.45, 0.15), "smile": 0.9, "bulk": 0.92, "scar": 2, "jewel": 2}
			cl.call("Leather", Color(0.22, 0.24, 0.3))
			e.weapon = Items.weapon("dagger", "Steel")
		"vale":
			lk = {"fem": false, "skin": Color(0.86, 0.7, 0.6), "hair": Color(0.62, 0.61, 0.6), "style": 8, "beard": 2, "eyes": Color(0.45, 0.5, 0.55), "age": 0.75, "bulk": 0.88, "s": 1.05, "cheekf": -0.6, "robe": true}
			cl.call("Cloth", Color(0.16, 0.15, 0.2))
			e.cape = Color(0.1, 0.1, 0.14)
		"guard":
			cl.call("Steel" if p.type == "city" else "Iron", tc)
			e.head = {"m": "Steel"}
			e.hands = {"m": "Steel"}
			e.weapon = Items.weapon(G.pick(["sword", "spear"], r), "Steel")
			e.cape = Sites.CREST[rg]
			if e.weapon.t == "sword":
				e.shield = Items.armor("shield", "Steel")
		"ruler":
			cl.call("Cloth", Sites.CREST[rg])
			e.cape = Sites.CREST[rg].darkened(0.4)
			lk.crown = true
			lk.robe = true
		"lord":
			cl.call("Cloth", Sites.CREST[rg].lerp(Color.from_hsv(r.randf(), 0.6, 0.55), 0.5))
			e.cape = Color.from_hsv(r.randf(), 0.5, 0.35)
			lk.jewel = 15
			lk.robe = r.randf() < 0.6
		"priest":
			cl.call("Cloth", Color(0.85, 0.82, 0.72))
			lk.robe = true
		"mage", "guildmaster":
			cl.call("Cloth", Color(0.25, 0.2, 0.45))
			lk.robe = true
			e.cape = Color(0.2, 0.15, 0.3)
		"smith", "smith_in":
			e.hands = {"m": "Leather"}
			lk.bulk = lk.bulk * 1.15
	var ad := {}
	if role == "adventurer":
		ad = _advent(sd, r)
		e = ally_eq(ad)
		lk = ad.look
	var d := {"n": Names.full(r), "team": "civil", "hp": 70 if role != "guard" else 160, "d": 7 if role != "guard" else 15, "sp": 4.6, "look": lk, "snd": "grunt", "atk": [["melee", 1, 1.2]], "xp": 10, "blk": 0.4 if role == "guard" else 0.0}
	var m := Mob.make("person", maxi(p.lv, 3) + (6 if role == "guard" else 0), at + Vector3(0, 0.1, 0), {"def": d, "look": lk, "eq": e, "seed": sd})
	m.npc = {"role": role, "id": "%s%d" % [role, sd], "place": p.id, "region": rg, "seed": sd, "ad": ad}
	m.npc.merge(o, true)
	m.nm = o.get("name", Quests.RULER[rg] if role == "ruler" else ad.name if not ad.is_empty() else d.n)
	return m
func refill(pl: Dictionary, s: Dictionary) -> void:  # online: a quest needs someone here whom other players have already dealt with
	if G.inside:
		_spawns(G.inside)
		return
	var st: Site = G.world.sites[pl.id]
	var was := st.actors.size()
	if s.t == "kill":
		if pl.type == "ruin":
			for i in 5:
				_put(st, "bandit" if i < 4 else "banarch", 1, st.ground(pl.pos + Vector3(-10 + i * 5, 0, -11 - (i % 2) * 6)))
	else:
		for sp: Array in st.spawns:
			var g: String = sp[0]
			var b := g.begins_with("boss:")
			if b == (s.t == "boss") and (not b or g == "boss:" + s.b):
				var id := g if b else String(G.pick(Mobs.GR[g]))
				_put(st, id, pl.lv if b else scaled(pl.lv), sp[1], _leader(g, id))
	while st.actors.size() > was:
		wilds.append(st.actors.pop_back())
func calm(q: Vector3) -> bool:  # nothing hunts near the place where everybody starts; while you find your feet, not for a good way round it
	var d := q.distance_to(Quests.ruin().pos)
	return d < 330 or (d < 700 and not G.s.done.has("main0"))
func _wild() -> void:
	wilds = wilds.filter(func(m: Variant) -> bool: return is_instance_valid(m) and not m.is_queued_for_deletion())
	var c := G.player.global_position
	var n := 0
	for m: Mob in wilds:
		if m.global_position.distance_to(c) > (150 if not m.has_meta("site") else 260):
			if not G.on or not G.net.give_away(m):
				m.remove()
		elif not m.dead:
			n += 1
	if n >= 7 or in_city or (G.on and not G.net.lead()):
		return
	var a := G.player.yaw + PI + G.rng.randf_range(-2.2, 2.2)
	var q := c + Vector3(-sin(a), 0, -cos(a)) * G.rng.randf_range(55, 85)
	q.y = G.world.height(q.x, q.z)
	if q.y < 0.4 and G.world.region != 2:
		return
	for id: int in G.world.sites:
		var pl: Dictionary = G.world.sites[id].place
		if pl.pos.distance_to(q) < pl.rad + 30:
			return
	var rg := G.world.region_at(q)
	var id: String = G.pick(Mobs.WILD.get(rg, ["deer"]))
	if calm(q): id = G.pick(["deer", "deer", "fox"]) if Mobs.M.has("fox") else "deer"
	elif G.is_night() and G.rng.randf() < 0.3:
		id = G.pick(["werewolf", "ghost", "vampire", "skeleton"]) if G.s.lv > 8 else G.pick(["skeleton", "ghost", "wolf"])
	if id != "deer" and Wayside.close(q): return  # wild things keep away from the fires
	var base: int = World_LV[rg]
	var k := 1
	if id in ["wolf", "deer", "skeleton", "bandit", "zombie", "pirate"]:
		k = G.rng.randi_range(1, 3)
	for i in k:
		var m := Mob.make(id, scaled(base), q + Vector3(i * 2.2, 0, i % 2 * 2))
		add_child(m)
		wilds.append(m)
const World_LV := [20, 6, 11, 1, 25, 8, 16, 18, 4, 14]
func _event() -> void:  # things that happen whether or not you were looking for them
	var c := G.player.global_position
	if calm(c): return
	var x := G.rng.randf()
	var rg := G.world.region
	var near_town: Dictionary = {}
	for id: int in G.world.sites:
		var pl: Dictionary = G.world.sites[id].place
		if pl.type in ["city", "town"] and pl.pos.distance_to(c) < pl.rad + 40:
			near_town = pl
	var a := G.rng.randf() * TAU
	var q := c + Vector3(cos(a), 0, sin(a)) * 60
	if G.world.height(q.x, q.z) < 0.6:
		return
	if not near_town.is_empty():
		if G.s.lv < 3 or x > 0.55:
			return
		var t: String = G.pick(["goblin", "undead", "bandit"])
		G.ui.banner("%s is under attack" % near_town.name, "Defend the people")
		G.sfx("bell")
		var o: Vector3 = near_town.pos + (c - near_town.pos).normalized().rotated(Vector3.UP, 0.8) * (near_town.rad * 0.7)
		if G.s.lv >= 12 and x < 0.12:
			_wild_put("dragon", o)
		else:
			for i in 6:
				_wild_put(G.pick(Mobs.GR[t]), o + Vector3(i * 2, 0, i % 3 * 2))
		return
	if x < 0.3:
		for i in 3:
			_wild_put("legion", q + Vector3(i * 2, 0, 0))
		for i in 4:
			_wild_put(G.pick(Mobs.GR["undead" if rg in [7, 2, 0] else "goblin"]), q + Vector3(i * 2, 0, 14))
	elif x < 0.55:
		var pl: Dictionary = G.world.places[maxi(0, int(G.s.last_town))]
		var m := person("pedlar", G.rng.randi(), {"id": -5, "region": rg, "lv": 5, "type": "town"}, Vector3(q.x, G.world.height(q.x, q.z), q.z), {"pts": [c, pl.pos], "door": pl.pos})
		m.goal = c
		add_child(m)
		wilds.append(m)
	elif x < 0.7 and G.s.lv >= 10:
		_wild_put("dragon", q)
		G.sfx("roar", q, 8)
	elif x < 0.85:
		for i in 3:
			_wild_put("bandit" if i else "banarch", q + Vector3(i * 2, 0, 0))
func _wild_put(id: String, at: Vector3) -> void:
	_wild_put_(id, at)
func _wild_put_(id: String, at: Vector3) -> Mob:
	var m := Mob.make(id, scaled(World_LV[G.world.region]), Vector3(at.x, G.world.height(at.x, at.z), at.z))
	add_child(m)
	m.goal = G.player.global_position
	m.wait = 20
	wilds.append(m)
	return m
func discover(p: Dictionary) -> void:
	if not playing or G.player == null:
		return
	G.s.disc[str(p.id)] = 1
	G.ui.banner(p.name, {"city": "City of ", "town": "Settlement in ", "castle": "Stronghold in ", "dungeon": "Discovered in ", "arena": "A seal of the Ashen Crown, "}.get(p.type, "Discovered in ") + G.REG[p.region])
	G.sfx("quest", Vector3.INF, -6, 1.2)
	G.player.xp(12 + p.lv * 2)
# ---------- deaths ----------
func killed(m: Mob, from: Actor) -> void:
	var mine = from != null and (from == G.player or from.keep or (from is Mob and from.master == G.player)) or m.global_position.distance_to(G.player.global_position) < 25 and m.last_hit == G.player
	if G.on:
		mine = G.net.id in m.credit
	if m.npc.has("role"):
		if mine:
			crime("murder", 400, m)
			remember(m.npc.id, -200)
		return
	if mine:
		G.s.kills += 1
		G.player.xp(m.d.xp * (1.0 + (m.lv - 1) * 0.09) * (0.8 if m.credit.size() > 1 else 1.0))
		Quests.on("kill", m)
		if not m.has_meta("summon"):
			_gift(12 if m.boss != "" else 6 if m.chief else G.rng.randi_range(1, 3))
	if G.on and not mine:
		return
	if m.has_meta("champ"):
		G.s.flags["champ%d" % m.get_meta("champ")] = 1
		m.loot.append(Items.stack("seed"))
		m.loot.append(Items.gear(m.lv + 3, G.rng, 0.8))
		G.ui.banner(m.nm, "Champion felled")
		G.sfx("level", Vector3.INF, -2, 0.7)
	if m.boss.begins_with("r_"):
		G.ui.banner(m.nm, "A keeper of this place has fallen")
		G.sfx("level", Vector3.INF, 0, 0.6)
		G.s.echo += 2
	elif m.boss != "":
		m.loot.append(Items.stack("seed"))
		G.s.bosses[m.boss] = G.day()
		G.ui.banner(m.nm + " has fallen", "The echo of a keeper settles into you")
		G.sfx("level", Vector3.INF, 0, 0.6)
		G.s.echo += 6
	var sid: int = m.get_meta("site", -1)
	if sid >= 0:
		var left := false
		for a in G.actors:
			if a is Mob and not a.dead and a.get_meta("site", -2) == sid:
				left = true
		if not left:
			G.s.cleared[str(sid)] = G.day()
			if not G.inside:
				G.say(G.world.places[sid].name + " is cleared.", Color(0.7, 0.9, 0.6))
	if G.inside and m.chief and not G.inside.key.begins_with("x:"):
		G.s.cleared[G.inside.key] = G.day()
		G.say(G.inside.title + " is cleared.", Color(0.7, 0.9, 0.6))
func _gift(n: int) -> void:  # what the wisps used to carry now simply arrives: strength from a fallen foe
	var p := G.player
	for i in n:
		var w := [maxf(1.15 - p.hp / p.mhp, 0), maxf(1.1 - p.mp / p.mmp, 0), maxf(0.9 - p.sp / p.msp, 0)]
		var x: float = G.rng.randf() * (w[0] + w[1] + w[2])
		if x < w[0]:
			p.hp = minf(p.mhp, p.hp + p.mhp * 0.06)
		elif x < w[0] + w[1]:
			p.mp = minf(p.mmp, p.mp + p.mmp * 0.09)
		else:
			p.sp = minf(p.msp, p.sp + p.msp * 0.3)
func shout(m: Mob) -> void:
	G.ui.bark(m, G.pick(["Help! Over here!", "To me! To me!", "This one's a monster!", "I'm not paid enough for this!"]))
	for a in G.actors:
		if a is Mob and a.team == m.team and a.alert <= 0 and a.global_position.distance_to(m.global_position) < 34 and m.foe:
			a.rouse(m.foe, false)
func player_died(_f: Actor) -> void:
	await get_tree().create_timer(1.4).timeout
	if not playing or not is_instance_valid(G.player) or not G.player.dead:
		return
	Engine.time_scale = 1
	G.ui.death()
func echo() -> void:
	for a in G.actors:
		if a is Mob and a.dead and not a.get_meta("echo", false) and a.global_position.distance_to(G.player.global_position) < 4.5 + a.rad and not a.has_meta("summon"):
			a.set_meta("echo", true)
			var p := G.player
			p.hp = minf(p.mhp, p.hp + p.mhp * 0.16)
			p.mp = minf(p.mmp, p.mp + p.mmp * 0.2)
			G.s.echo += 1
			Fx.burst(a.mid(), Color(0.7, 0.85, 1), 40, 2.5, 0.14, 1.4, 2.5)
			Fx.bolt(a.mid(), p.mid(), Color(0.7, 0.85, 1), 0.05)
			G.sfx("heal", a.mid(), -4, 0.6)
			p._anim("cast", 0.7)
			if a.team == "beast":
				p.status("swift", 20)
			elif a.team == "undead":
				p.status("stone", 20, 25)
			else:
				p.status("might", 20)
			G.say("You take the echo of %s.  (%d / 12)" % [a.nm, G.s.echo % 12], Color(0.75, 0.88, 1))
			if G.s.echo % 12 == 0:
				G.s.perk += 1
				G.ui.banner("The echoes gather", "You gain a perk point")
			return
	G.say("There is no echo here.")
# ---------- summons and companions ----------
func summon(c: Actor, id: String, mul: float, i: int) -> void:
	var o := {}
	if id == "drake":
		var d := Mobs.def("dragon")
		d.look.s = 0.75
		d.hp = 420
		d.d = 26
		d.n = "Ashen Wing"
		o.def = d
	elif id == "mirror":
		var d := Mobs.def("bandit")
		d.erase("rand")
		d.n = "Reflection"
		d.look = G.player.cur_look.duplicate() if c == G.player else {}
		d.look.fade = 0.6
		o.def = d
		if c == G.player:
			o.look = d.look
			o.eq = G.player.rig.eq
	var a := c.rotation.y + PI + (i - 1) * 0.9
	var q := c.global_position + Vector3(sin(a), 0, cos(a)) * (c.rad + 2.2)
	q.y = G.floor_y(q)
	var m := Mob.make(id, c.lv, q, o)
	add_child(m)
	m.master = c
	m.team = c.team
	m.ttl = 60 * (mul if c == G.player else 1.0)
	m.set_meta("summon", true)
	if id in ["wolf", "bear"] and c == G.player:
		m.rig.look.fade = 0.7
		if c is Mob and c.foe:
			m.rouse(c.foe, false)
	if c == G.player:
		var cnt := 0
		for b in G.actors:
			if b is Mob and b.master == c and not b.dead:
				cnt += 1
				if cnt > 7:
					b.die(null)
					break
	Fx.burst(m.mid(), Color(0.65, 0.5, 1), 40, 3, 0.15, 0.9, 1)
	G.sfx("dark", q)
func _advent(sd: int, r: RandomNumberGenerator) -> Dictionary:
	var cls: String = ["warrior", "archer", "mage", "warrior"][sd % 4]
	return {"name": Names.full(r), "cls": cls, "look": Mobs.rand_look(r, {"robe": cls == "mage"}), "seed": sd, "lv": maxi(1, G.s.lv), "like": 10, "fee": 60 + sd % 5 * 25, "mood": ["loyal", "greedy", "grim", "merry"][sd / 7 % 4]}
func ally_eq(a: Dictionary) -> Dictionary:
	var t := clampi(a.lv / 5, 0, 4)
	var m: String = {"warrior": ["Iron", "Steel", "Silver", "Dwarven", "Obsidian"], "archer": ["Leather", "Leather", "Elven", "Elven", "Dragonscale"], "mage": ["Cloth", "Cloth", "Cloth", "Elven", "Elven"]}[a.cls][t]
	var e := {}
	for s: String in ["chest", "legs", "feet", "hands"]:
		e[s] = {"m": m} if m != "Cloth" else {"m": m, "tint": Color(0.25, 0.3, 0.5)}
	var w: String = ["Iron", "Steel", "Silver", "Dwarven", "Obsidian"][t]
	e.weapon = Items.weapon({"warrior": "sword", "archer": "bow", "mage": "staff"}[a.cls], w)
	if a.cls == "warrior":
		e.shield = Items.armor("shield", "Steel")
		e.cape = Color(0.25, 0.3, 0.45)
	return e
func spawn_ally(a: Dictionary) -> void:
	var e := ally_eq(a)
	var d := {"n": a.name, "team": "player", "hp": {"warrior": 130, "archer": 90, "mage": 80}[a.cls], "d": {"warrior": 13, "archer": 12, "mage": 14}[a.cls], "sp": 5.6, "look": a.look, "snd": "grunt", "xp": 0, "blk": 0.4 if a.cls == "warrior" else 0.0, "atk": {"warrior": [["melee", 1, 1.1], ["heavy", 1.7, 6]], "archer": [["bow", 1, 1.6]], "mage": [["bolt", 1, 2.0, "Firebolt"], ["bolt", 1.3, 7, "Chain Lightning"]]}[a.cls]}
	var c := G.player.global_position + G.player.global_basis.z * 2.5 + Vector3(G.rng.randf_range(-1.5, 1.5), 0, 0)
	c.y = G.floor_y(c)
	a.lv = maxi(a.lv, G.s.lv)
	var m := Mob.make("ally", a.lv, c, {"def": d, "look": a.look, "eq": e, "seed": a.seed})
	m.ally = a
	m.keep = true
	m.uid = G.s.allies.find(a)
	m.armor = 20 + a.lv * 3
	m.npc = {"role": "ally", "id": "ally%d" % a.seed, "place": -1, "region": 3, "seed": a.seed}
	add_child(m)
func ally_down(m: Mob) -> void:
	G.say(m.nm + " has fallen. They will recover in a while.", Color(1, 0.6, 0.5))
	var a := m.ally
	await get_tree().create_timer(3).timeout
	if is_instance_valid(m):
		m.remove()
	await get_tree().create_timer(30).timeout
	if playing and a in G.s.allies and is_instance_valid(G.player):
		spawn_ally(a)
		G.say(a.name + " rejoins you.")
# ---------- interiors ----------
func enter(sp: Dictionary) -> void:
	if loading:
		return
	loading = true
	G.sfx("door")
	await G.ui.fade(true)
	var p := G.player
	p.soar = false
	if p.mount:
		p.fly = false
		p.dismount()
	if G.inside:
		G.inside.visible = false
		G.inside.process_mode = PROCESS_MODE_DISABLED
		for a: Variant in G.inside.actors:
			if is_instance_valid(a):
				a.queue_free()
		G.inside.actors.clear()
		G.inside.queue_free()
	else:
		for k: int in G.world.sites:
			G.world.sites[k].mine = false
		for a in G.actors.duplicate():
			if a != p and not (a is Mob and (a.keep or a.master == p)):
				a.queue_free()
		for k: int in G.world.sites:
			G.world.sites[k].live = false
			G.world.sites[k].actors.clear()
	stack.append(sp)
	_open(sp, false)
	await get_tree().physics_frame
	await get_tree().physics_frame
	loading = false
	G.ui.fade(false)
	G.ui.banner(G.inside.title, "")
func _open(sp: Dictionary, back: bool) -> void:
	var n := Interior.new()
	G.inside = n
	add_child(n)
	n.build(sp)
	var p := G.player
	var at: Vector3 = stack[-1].get("ret", n.entry) if back else n.entry
	p.global_position = at
	p.velocity = Vector3.ZERO
	if not back:
		p.yaw = n.entry_yaw
		p.pitch = -0.05
	_carry(at)
	if G.on:
		G.net.claim(n.key)
	else:
		_fill(n)
func _spawns(n: Interior) -> void:
	var vault_boss := ""
	for q: Dictionary in G.s.q.values():
		var s := Quests.cur(q)
		if s.get("t", "") == "keep" and n.key == "p%d_k" % s.place:
			vault_boss = s.who
	if int(G.s.cleared.get(n.key, -99)) + 5 <= G.day() or vault_boss != "" or G.on:
		var sn := -1
		for s: Array in n.spawns:
			sn += 1
			if stack[-1].has("left") and not stack[-1].left.has(sn): continue  # beaten before the visit to the secret room
			var id := String(G.pick(Mobs.GR[s[0]]))
			var m := _put_in(n, id, scaled(n.lv), s[1], _leader(s[0], id))
			m.set_meta(&"sn", sn)
			if s.size() > 2 and vault_boss != "":
				m.nm = vault_boss
				m.mhp *= 1.5
				m.hp = m.mhp
func _fill(n: Interior) -> void:
	var sp: Dictionary = stack[-1]
	if not G.on or int(G.s.cleared.get(n.key, -99)) + 5 <= G.day():
		_spawns(n)
	var pl := {"id": sp.get("place", int(sp.key.substr(1).get_slice("_", 0))), "region": n.region, "lv": n.lv, "type": "city"}
	var i := 0
	for f: Dictionary in n.folk:
		var m := person(f.role, absi(hash(n.key)) % 90000 + i, pl, f.at, {"fix": true, "shop": n.itype, "yaw": 0.0})
		add_child(m)
		n.actors.append(m)
		i += 1
	if n.town:
		for f: Dictionary in n.town.folk:
			var pts: Array = []
			for h: Dictionary in n.town.homes:
				pts.append(h.out)
				if pts.size() == n.town.homes.size():
					var m := person(f.role, pl.id * 1000 + f.i, {"id": pl.id, "region": 6, "lv": 16, "type": "city"}, pts[f.i % pts.size()], {"pts": pts, "door": pts[0]})
					add_child(m)
					n.actors.append(m)
	if n.itype == "home" and not G.is_night() and G.h1(hash(n.key)) < 0.3:
		for a: Mob in n.actors:
			a.queue_free()
func _put_in(n: Interior, id: String, l: int, at: Vector3, o := {}) -> Mob:
	var m := Mob.make(id, l, at, o)
	add_child(m)
	n.actors.append(m)
	return m
func _carry(at: Vector3) -> void:
	var i := 0
	for a in G.actors:
		if a is Mob and a != G.player and (a.keep or a.master == G.player) and not a.is_queued_for_deletion():
			i += 1
			a.global_position = at + Vector3(sin(i * 2.0), 0, cos(i * 2.0)) * 1.4
			a.foe = null
			a.fly = 0
func leave() -> void:
	if loading:
		return
	loading = true
	G.sfx("door")
	await G.ui.fade(true)
	var sp: Dictionary = stack.pop_back()
	for a: Variant in G.inside.actors:
		if is_instance_valid(a):
			a.queue_free()
	G.inside.queue_free()
	G.inside = null
	var p := G.player
	if not stack.is_empty():
		_open(stack[-1], false)
		stack[-1].erase("left")
		p.global_position = sp.out + Vector3(0, 0.1, 0)
		p.yaw = sp.yaw + PI
		_carry(p.global_position)
	else:
		p.global_position = sp.out + Vector3(0, 0.2, 0)
		p.yaw = sp.yaw + PI
		p.velocity = Vector3.ZERO
		await G.world.settle(p.global_position)
		p.global_position = sp.out + Vector3(0, 0.2, 0)
		p.velocity = Vector3.ZERO
		_carry(p.global_position)
	if sp.itype == "hoard":
		p.pitch = sp.pitch
		p.soar = sp.soar
		p.soar_y = sp.out.y + 0.2
		p.soar_t = 0.0
	await get_tree().physics_frame
	loading = false
	G.ui.fade(false)
	if not in_fight() and save("auto"):
		pass
func travel(to: Vector3, hours: float) -> void:
	loading = true
	await G.ui.fade(true)
	G.player.cart = null
	while G.inside:
		for a: Variant in G.inside.actors:
			if is_instance_valid(a):
				a.queue_free()
		G.inside.queue_free()
		G.inside = null
		stack.clear()
	var p := G.player
	if p.mount:
		p.fly = false
		p.dismount()
	if not G.on:
		G.s.time += hours
	to.y = G.world.height(to.x, to.z) + 0.4
	p.global_position = to
	p.velocity = Vector3.ZERO
	await G.world.settle(to)
	_carry(to)
	await get_tree().physics_frame
	loading = false
	G.ui.fade(false)
func gate(p: Dictionary) -> Vector3:
	return Burg.arrive(p)
# ---------- a friendly fight with a guard ----------
var rival: Mob
var spar_t := 0.0
func spar(m: Mob, k: int) -> void:
	rival = m
	spar_t = -3.0
	m.set_meta("spar", k)
	m.set_meta("was", [m.mhp, m.hp])
	m.mhp = G.player.mhp * [0.9, 1.6, 2.6][k]
	m.hp = m.mhp
	m.fx.clear()
	var n := 3
	for i in n: get_tree().create_timer(i).timeout.connect(func() -> void: if rival: G.ui.banner(str(3 - i), "A friendly fight"))
	get_tree().create_timer(3.0).timeout.connect(func() -> void: if rival: G.ui.banner("Fight!", "First one to yield loses"))
	G.sfx("quest")
func _spar(dt: float) -> void:
	if rival == null: return
	if not is_instance_valid(rival) or rival.dead or not rival.has_meta("spar"):
		rival = null
		return
	var was := spar_t
	spar_t += dt
	if spar_t < 0:
		rival.face(G.player.global_position - rival.global_position, dt)
	elif was < 0:
		rival.foe = G.player
		rival.alert = 8
	elif G.inside or G.player.dead or G.player.soar or rival.global_position.distance_to(G.player.global_position) > 45 or spar_t > 180: spar_end(0)
	else:
		rival.foe = G.player
		rival.alert = 8
func spar_end(won: int) -> void:  # 1 the hero, -1 the guard, 0 nobody
	var m := rival
	rival = null
	if m == null or not is_instance_valid(m): return
	var k: int = m.get_meta("spar")
	var w: Array = m.get_meta("was")
	m.remove_meta("spar")
	m.mhp = w[0]
	m.hp = m.mhp
	m.foe = null
	m.alert = 0
	m.pend = {}
	m.fx.clear()
	m.look_for()
	G.player.lock = null
	G.player.pend = {}
	fight_t = 0
	if won == 0:
		m.speak("Had enough? No shame in it. Another day.")
		return
	G.player.hp = maxf(G.player.hp, G.player.mhp * 0.6)
	G.sfx("level" if won > 0 else "bell" if G.snd.has_method("bell") else "quest", Vector3.INF, -4, 0.9)
	if won > 0:
		m.rig.play("stagger", 0.8)
		G.ui.banner("You win", "A good clean fight")
		m.speak(["I yield! I yield! Where did you learn that? No, do not tell me. Let me wonder.", "Ha! Down I go. That was a pleasure. My captain must never hear of it.", "Enough! You are good. If you ever want a cape and bad pay, come to us."][m.uid % 3])
		var f := "spar%s_%d" % [m.npc.id, k]
		remember(m.npc.id, 12)
		G.player.xp(12 + G.s.lv * 5 * (k + 1))
		if not G.s.flags.has(f):
			G.s.flags[f] = 1
			var g: int = [15, 35, 80][k] + G.s.lv * 4 * (k + 1)
			G.s.gold += g
			G.ui.toast("The guards bet on this. Your share: %d gold" % g, Color(1, 0.86, 0.5))
	else:
		G.ui.banner("You yield", "No harm done")
		m.speak(["Up you get. Nothing broken? Good. Keep your guard higher next time.", "You are quick. I am older, and I cheat. Come back and try again.", "A fine try. Drink something, and mind that left foot."][m.uid % 3])
		remember(m.npc.id, 4)
# ---------- a ride in a wagon ----------
func hire(m: Mob, to: Dictionary) -> void:
	var st: Site = G.world.sites.get(int(m.npc.place))
	var far := G.player.global_position.distance_to(to.pos)
	var b: Buggy = st.node.get_meta("buggy") if st and st.node and st.node.has_meta("buggy") else null
	if b == null or not is_instance_valid(b) or b.going:
		travel(gate(to), far / 1400.0)
		return
	var home_ := b.global_transform
	if G.player.mount: G.player.dismount()
	if G.player.mount: return
	m.visible = false
	b.driver = Rig.new()
	b.add_child(b.driver)
	b.driver.build(m.rig.look, m.rig.eq)
	b.driver.position = Vector3(0, 0.95, -0.5)
	b.line = Buggy.road(st, b.global_position, to.pos)
	b.along = 0.0
	b.v = 0.0
	b.t = 0.0
	b.going = true
	G.player.cart = b
	G.player.yaw = b.global_rotation.y
	G.player.pitch = -0.12
	G.say("Sit back and look around.   Press E to be there at once.", Color(1, 0.86, 0.5))
	G.sfx("growl", b.global_position, -6, 1.7)
	b.gone = func() -> void:
		await travel(gate(to), far / 1400.0)
		if is_instance_valid(b):
			b.going = false
			b.global_transform = home_
			if b.driver: b.driver.queue_free()
			b.driver = null
		if is_instance_valid(m): m.visible = true
		G.player.cart = null
		G.player.rig.sit = false
func recall() -> void:
	travel(gate(G.world.places[maxi(0, int(G.s.last_town))]), 0.0)
# ---------- using things ----------
func find_focus() -> Dictionary:
	var p := G.player
	var o := p.mid() + Vector3(0, 0.3, 0)
	var f := p.aim_dir()
	var hit := [0.45, {}]  # an array, because a lambda only gets copies of plain variables
	var L: Array = []
	if G.inside:
		L = G.inside.spots
	else:
		L = G.deeds.spots.duplicate()
		for id: int in G.world.sites:
			if G.world.sites[id].live:
				L = L + G.world.sites[id].spots
	var ck := func(pos: Vector3, reach: float, d: Dictionary) -> void:
		var v := pos - o
		var l := v.length()
		if l > reach:
			return
		var s: float = v.normalized().dot(f) - l * 0.12 + (0.35 if l < 1.3 else 0.0) + (0.6 if d.kind == "player" and d.who.dead else 0.0)
		if s > hit[0]:
			hit[0] = s
			hit[1] = d
	for s: Dictionary in L:
		ck.call(s.pos, 3.3, s)
	for a in G.actors:
		if a is Remote:
			ck.call(a.mid(), 3.4, {"label": ("Help up " if a.dead else "") + a.nm, "kind": "player", "who": a})
		if a == p or not a is Mob or a.gone or (a.remote and not a.ally.is_empty()):
			continue
		if a.dead:
			if not a.looted and not a.loot.is_empty():
				ck.call(a.global_position + Vector3(0, 0.4, 0), 3.0 + a.rad, {"label": "Search " + a.nm, "kind": "corpse", "mob": a})
		elif a.npc.has("role") and a.foe == null and not a.has_meta("spar"):
			ck.call(a.mid(), 3.4, {"label": ("Pickpocket " if p.sneak and a.ally.is_empty() else "Talk to ") + a.nm, "kind": "npc", "mob": a})
	if Learn.now() == "dog" and is_instance_valid(Learn.dog): ck.call(Learn.dog.global_position + Vector3(0, 0.4, 0), 3.4, {"label": "Pat Button", "kind": "dog"})
	for q: Dictionary in G.s.q.values():
		var s := Quests.cur(q)
		if s.get("t", "") == "place" and not G.inside:
			ck.call(altar_pos(s) + Vector3(0, 1.0, 0), 3.6, {"label": s.txt, "kind": "qplace", "q": q.id})
	if not G.inside:
		for h: Array in Flora.near(G.world, p.global_position, 3.4):
			var q: Array = h[0]
			var k: int = q[0]
			var lb: String = {12: "Mine ore vein", 13: "Gather moonpetal", 14: "Gather glowcap", 15: "Break soul crystal"}.get(k, "Chop wood" if k < 9 and count("hatchet") > 0 else "")
			if lb != "":
				ck.call(q[1] + Vector3(0, 0.9 if k < 9 or k == 12 else 0.3, 0), 3.2 + (Flora.RAD.get(k, 0.0) * q[2]), {"label": lb, "kind": "gather", "q": q, "p": h[1]})
		if hit[1].is_empty() and count("rod") > 0 and p.fish <= 0 and not p.swim:
			var w := p.global_position - Basis(Vector3.UP, p.yaw).z * 4
			if G.world.water_y(w) > G.world.height(w.x, w.z) + 0.5 and p.pitch < 0.1:
				hit[1] = {"label": "Fish here", "kind": "fish"}
		for d: Dictionary in G.s.digs:
			ck.call(d.pos + Vector3(0, 0.3, 0), 4.0, {"label": "Dig for buried treasure", "kind": "dig", "dig": d})
	if p.fish > 0:
		hit[1] = {"label": "Reel in!" if p.fish_bite <= 0 else "Wait for a bite", "kind": "hook"}
	return hit[1]
func use(f: Dictionary) -> void:
	if f.is_empty():
		return
	var p := G.player
	match f.kind:
		"door":
			if f.itype == "shop" and G.is_night():
				G.say("The shop is closed until morning.")
				return
			enter(f)
		"exit":
			leave()
		"flag":
			if G.net.guild.is_empty() or G.deeds.land.get(f.r, {}).get("own", "") == G.net.guild.name:
				G.ui.soc = "land"
				G.ui.open_tab("social")
			else:
				G.net.send("siege", [f.r])
		"plot":
			G.net.send("bopen", [f.plot])
			G.ui.biz(f.plot, {})
		"gpage":
			G.ui.soc = f.page
			G.ui.open_tab("social")
		"npc":
			if p.sneak and f.mob.ally.is_empty():
				pickpocket(f.mob)
			else:
				G.ui.talk(f.mob)
		"player":
			if f.who.dead:
				p._anim("pick", 0.8)
				p.busy = 0.8
				G.net.send("to", [[f.who.pid], "raise", []])
			else:
				G.ui.person(f.who.pid)
		"corpse":
			p._anim("pick", 0.6)
			G.ui.loot(f.mob.nm, f.mob.loot, func() -> void: f.mob.looted = f.mob.loot.is_empty())
		"chest":
			var c: Chest = f.chest
			if c.id.begins_with("hoard_"):
				Hoard.open(c)
				return
			if G.s.looted.has(c.id) and not G.s.looted[c.id] is Array:
				G.say("It is empty.")
				return
			if c.lock > 0 and not G.s.looted.has(c.id):
				if count("pick") <= 0:
					G.say("It is locked, and you have no lockpicks.")
					return
				if not await G.ui.lockpick(c.lock, c.to_global(Vector3(0, 0.44, 0.335)), c.global_basis.z):
					return
				p.gain("lockpick", 14 + c.lock * 12)
			if not G.s.looted.has(c.id):
				var r := RandomNumberGenerator.new()
				r.seed = hash(c.id) + G.s.kills
				var L := Items.loot(maxi(1, c.lv), r, c.rich)
				L.append(Items.stack("gold", int((8 + c.lv * 6) * r.randf_range(0.6, 1.6) * (3 if c.rich else 1) * (1 + p.pk("chestg")))))
				G.s.looted[c.id] = L
				if G.inside and not G.inside.dungeon:
					crime("theft", 30, null)
			if c.lid.rotation.x > -1.0 and G.s.looted[c.id] is Array: await G.ui.unchest(c, G.s.looted[c.id])
			else: c.open()
			G.ui.loot("Chest", G.s.looted[c.id], func() -> void: if G.s.looted.has(c.id) and G.s.looted[c.id] is Array and G.s.looted[c.id].is_empty(): G.s.looted[c.id] = 1)
		"search":
			f.label = "Searched"
			G.inside.spots.erase(f)
			if G.s.looted.has(f.id):
				G.say("Nothing left here.")
				return
			G.s.looted[f.id] = 1
			var L: Array = [Items.stack(G.pick(["bone", "skull", "candle", "bonedust", "bottle", "arrow", "cloth"]), G.rng.randi_range(1, 3)), Items.stack("gold", G.rng.randi_range(3, 12 + G.inside.lv * 2))]
			if G.rng.randf() < 0.4:
				L.append(Items.book(G.rng))
			G.ui.loot("Remains", L, func() -> void: pass)
		"item":
			f.node.queue_free()
			G.inside.spots.erase(f)
			G.s.looted[f.id] = 1
			give(Items.stack(f.item))
			if f.owned:
				crime("theft", 5 + Items.D[f.item].v, null)
		"dog":
			Learn.pat()
		"carriage":  # a boat
			G.ui.carriage()
		"station":
			G.ui.craft(f.st)
		"bed":
			if f.has("cost"):
				if G.s.gold < f.cost:
					G.say("You cannot afford the bed.")
					return
				G.s.gold -= f.cost
			elif f.get("own", false) and not G.s.houses.has(G.inside.key):
				G.say("This house is not yours.")
				return
			G.ui.sleep()
		"buyhouse":
			if G.s.houses.has(G.inside.key):
				G.say("You own this house.")
			elif G.s.gold >= 1200:
				G.s.gold -= 1200
				G.s.houses[G.inside.key] = 1
				G.ui.banner("A place of your own", "Sleep and store your belongings here")
				G.sfx("quest")
			else:
				G.say("You need 1200 gold.")
		"stash":
			if G.s.houses.has(G.inside.key):
				G.ui.stash()
			else:
				G.say("This house is not yours.")
		"fire":
			rest(f)
		"qplace":
			var q: Dictionary = G.s.q.get(f.q, {})
			if not q.is_empty():
				p._anim("pick", 0.9)
				var at := altar_pos(Quests.cur(q)) + Vector3(0, 1.2, 0)
				Fx.burst(at, Color(0.6, 0.8, 1), 60, 4, 0.16, 1.4, 1.5)
				G.sfx("dark", at)
				Quests.advance(q)
		"shrine":
			p.hp = p.mhp
			p.mp = p.mmp
			p.fx.erase("poison")
			p.fx.erase("burn")
			p.status("might", 240)
			G.say("Warmth settles over you. Your wounds close.", Color(1, 0.92, 0.6))
			G.sfx("heal")
			Fx.burst(p.mid(), Color(1, 0.9, 0.5), 50, 3, 0.1, 1.2, 1)
			if f.id >= 0 and not G.s.flags.has("shr%d" % f.id):
				G.s.flags["shr%d" % f.id] = 1
				G.s.echo += 2
				give(Items.stack("seed"))
				learn(Magic.random_spell(G.s.lv + 4, G.rng))
		"brazier":
			G.inside.light_brazier(f)
		"gather":
			_gather(f.q, f.p)
		"fish":
			p.start_fish()
		"hook":
			p.hook()
		"dig":
			G.s.digs.erase(f.dig)
			p._anim("over", 0.9)
			G.sfx("chop")
			var L := Items.loot(G.s.lv + 4, G.rng, true)
			L.append(Items.stack("gold", 120 + G.s.lv * 25))
			G.ui.loot("Buried treasure", L, func() -> void: pass)
			p.xp(80 + G.s.lv * 10)
		"jailbed":
			if not G.on:
				G.s.time += 72
			G.s.bounty = 0
			for k: String in G.s.skills:
				G.s.skills[k][1] = 0.0
			G.say("You serve three days. Your skills grow stale.")
			leave()
		"jaildoor":
			if count("pick") <= 0:
				give(Items.stack("pick", 1))
				G.say("There is a bent pin in the straw.")
			if await G.ui.lockpick(2, f.pos - Vector3(0, 0.35, 0), p.global_position - f.pos):
				G.s.bounty += 60
				G.say("The cell door swings open. Go quietly.")
				leave()
func _gather(q: Array, pr: Dictionary) -> void:
	var p := G.player
	match q[0]:
		12:
			if count("pickaxe") <= 0:
				G.say("You need a pickaxe.")
				return
			p._anim("over", 0.8)
			G.sfx("clash", q[1])
			Fx.burst(q[1] + Vector3(0, 0.6, 0), Color(1, 0.8, 0.5), 20, 5, 0.07)
			var rg := G.world.region_at(q[1])
			give(Items.stack("obs" if rg == 4 else "sore" if rg in [0, 9] and G.rng.randf() < 0.5 else "ore", 2 + int(p.pk("ore"))))
			if G.rng.randf() < 0.07 + p.pk("gem"):
				give(Items.stack(G.pick(["ruby", "sapphire", "emerald", "amethyst"])))
			p.gain("mining", 20)
		13:
			give(Items.stack("petal", G.rng.randi_range(1, 2)))
			p._anim("pick", 0.6)
			p.gain("alchemy", 4)
		14:
			give(Items.stack("glowcap", G.rng.randi_range(1, 2)))
			p._anim("pick", 0.6)
			p.gain("alchemy", 4)
		15:
			give(Items.stack("crystal"))
			p._anim("over", 0.7)
			G.sfx("frost", q[1])
			p.gain("mining", 12)
		_:
			give(Items.stack("wood", 2))
			p._anim("slash1", 0.7)
			G.sfx("chop", q[1])
			p.gain("woodcutting", 12)
	Flora.harvest(q, pr)
# ---------- inventory ----------
func give(i: Dictionary, quiet := false) -> void:
	if i.get("id", "") == "gold":
		G.s.gold += i.c
		if not quiet:
			G.say("+%d gold" % i.c, Color(1, 0.86, 0.4))
			G.sfx("coin", Vector3.INF, -8)
		return
	if i.has("id"):
		for j: Dictionary in G.s.inv:
			if j.get("id", "") == i.id:
				j.c += i.c
				if not quiet:
					G.say("+ " + Items.name(i))
					G.sfx("pickup", Vector3.INF, -8)
				return
	i = i.duplicate(true)
	i.uid = G.s.uid
	G.s.uid += 1
	G.s.inv.append(i)
	if not quiet:
		G.say("+ " + Items.name(i), Items.col(i))
		G.sfx("pickup", Vector3.INF, -8)
func count(id: String) -> int:
	for i: Dictionary in G.s.inv:
		if i.get("id", "") == id:
			return i.c
	return 0
func take_item(id: String, n: int) -> void:
	for i: Dictionary in G.s.inv:
		if i.get("id", "") == id:
			i.c -= n
			if i.c <= 0:
				G.s.inv.erase(i)
				return
func remove_item(i: Dictionary, n := 1) -> void:
	if i.has("id"):
		i.c -= n
		if i.c > 0:
			return
	G.s.inv.erase(i)
	for sl: String in G.s.equip.keys():
		if G.s.equip[sl] == i.get("uid", -9):
			G.s.equip.erase(sl)
			G.player.rebuild()
func weight() -> float:
	var w := 0.0
	for i: Dictionary in G.s.inv:
		w += Items.weight(i)
	return w
func equip(i: Dictionary, off := false) -> void:
	var e: Dictionary = G.s.equip
	var sl: String = ("off" if off else "weapon") if i.k == "weapon" else i.t
	if e.get(sl, -1) == i.uid:
		e.erase(sl)
	else:
		for k: String in e.keys():
			if e[k] == i.uid:
				e.erase(k)
		e[sl] = i.uid
		var two: bool = i.k == "weapon" and Items.WT[i.t][4] == 1
		if two or sl == "off":
			e.erase("shield")
		if two:
			e.erase("off")
		if sl in ["shield", "off"]:
			var w := G.player.eq("weapon")
			if not w.is_empty() and Items.WT[w.t][4] == 1:
				e.erase("weapon")
		if sl == "shield":
			e.erase("off")
	G.sfx("clash" if i.k == "weapon" else "pickup", Vector3.INF, -14)
	G.player.rebuild()
func consume(i: Dictionary) -> void:
	var k := Items.kind(i)
	var p := G.player
	if G.deeds.kind() == "pit" and k in ["potion", "food", "scroll"]:
		G.say("No flasks or potions in the ring.")
		return
	match k:
		"potion", "food":
			var x: Dictionary = Items.D[i.id].x
			var m := 1.0 + (p.pk("cook") if k == "food" else 0.0)
			if x.has("hp"):
				p.hp = minf(p.mhp, p.hp + x.hp * m)
			if x.has("mp"):
				p.mp = minf(p.mmp, p.mp + x.mp * m)
			if x.has("sp"):
				p.sp = minf(p.msp, p.sp + x.sp * m)
			if x.has("food"):
				G.s.food = minf(100, G.s.food + x.food)
			if x.has("buff"):
				p.status(x.buff, 90 if x.buff != "invis" else 30, 45)
			G.sfx("drink", Vector3.INF, -4)
			remove_item(i)
		"scroll":
			var ok := Magic.cast(p, Items.D[i.id].x.sp, p.aim_dir(), 1.3, true)
			p._anim("cast", 0.7)
			if ok:
				remove_item(i)
		"tome":
			learn(i.sp)
			remove_item(i)
		"book":
			G.ui.read(i.n, i.tx)
		"map":
			remove_item(i)
			var a := G.rng.randf() * TAU
			var q := p.global_position + Vector3(cos(a), 0, sin(a)) * G.rng.randf_range(180, 420)
			for t in 40:
				if not (G.world.height(q.x, q.z) > 1 and G.world.slope(q.x, q.z) < 0.6):
					a += 0.5
					q = p.global_position + Vector3(cos(a), 0, sin(a)) * 260
			q.y = G.world.height(q.x, q.z)
			G.s.digs.append({"pos": q})
			G.say("The map shows a place not far from here. It is marked on your map.", Color(1, 0.86, 0.5))
func learn(n: String, quiet := false) -> void:
	var r: int = G.s.spells.get(n, 0)
	if r >= 5:
		if not quiet:
			G.say("You already know everything about %s." % n)
		return
	G.s.spells[n] = r + 1
	if G.s.spell == "":
		G.s.spell = n
		if G.player:
			G.player.cast_n = n
	if r == 0:
		for i in 8:
			if G.s.hot[i] == "":
				G.s.hot[i] = "sp:" + n
				break
	if not quiet:
		G.ui.toast(("Learned " if r == 0 else "%s strengthened to rank %d" % [n, r + 1]) + (n if r == 0 else ""), Magic.col(n).lightened(0.3))
		G.sfx("heal", Vector3.INF, -6, 0.8)
func hot(i: int) -> void:
	var h: String = G.s.hot[i]
	if h == "":
		return
	if h.begins_with("sp:"):
		var n := h.substr(3)
		if G.player.cast_n == n:
			G.player.cast(n)
		else:
			G.player.cast_n = n
			G.s.spell = n
			G.say(n, Magic.col(n).lightened(0.3))
			G.sfx("click", Vector3.INF, -8)
	elif h.begins_with("it:"):
		for it: Dictionary in G.s.inv:
			if it.get("id", "") == h.substr(3):
				consume(it)
				return
		G.say("You have none left.")
	elif h.begins_with("eq:"):
		for it: Dictionary in G.s.inv:
			if it.get("uid", -1) == int(h.substr(3)):
				equip(it)
				return
# ---------- people ----------
func remember(id: String, v: int) -> void:
	var m: Dictionary = G.s.mem.get(id, {"met": 0, "disp": 0})
	m.disp = clampi(m.disp + v, -300, 100)
	G.s.mem[id] = m
func price(i: Dictionary, buy: bool, disp := 0) -> int:
	var k := 0.42 + G.player.sk("speech") * 0.002 + G.player.pk("price") + clampf(disp, -40, 60) * 0.002
	return maxi(1, int(Items.value(i) * (1.55 - k * 0.55 if buy else minf(k, 0.9))))
func crime(what: String, cost: int, victim: Mob) -> void:
	var seen := false
	for a in G.actors:
		if a is Mob and a.team == "civil" and not a.dead and not a.gone and a.ally.is_empty() and a.global_position.distance_to(G.player.global_position) < 18 and (a == victim or a.sees(G.player)) and not (G.player.fx.has("invis")):
			seen = true
			break
	if what == "theft" and G.player.sneak and G.rng.randf() * 100 < 25 + G.player.sk("stealth"):
		seen = false
	if not seen:
		return
	G.s.bounty += cost
	G.say("Your %s was seen. Bounty: %d gold" % [what, G.s.bounty], Color(1, 0.45, 0.35))
	for a: Dictionary in G.s.allies:
		a.like = a.get("like", 0) - (12 if what == "murder" else 2)
	for a: Dictionary in G.s.allies.duplicate():
		if a.like < -15:
			G.s.allies.erase(a)
			G.say(a.name + " will not travel with a murderer.", Color(1, 0.5, 0.4))
			for m in G.actors:
				if m is Mob and m.ally == a:
					m.remove()
	if what in ["murder", "assault"]:
		for a in G.actors:
			if a is Mob and a.npc.get("role", "") == "guard" and a.global_position.distance_to(G.player.global_position) < 45:
				a.fx["charm"] = {"t": 45.0, "v": 0.0, "tick": 1.0, "from": null}
				a.rouse(G.player, false)
func arrest(g: Mob) -> void:
	arrest_cd = 12
	G.ui.arrest(g)
func jail() -> void:
	enter({"itype": "jail", "key": "jail_1", "name": "Town Gaol", "lv": 1, "out": gate(G.world.places[maxi(0, int(G.s.last_town))]), "yaw": 0.0, "region": 3})
func pickpocket(m: Mob) -> void:
	var p := G.player
	var ch := 0.4 + p.sk("pickpocket") * 0.008 + p.pk("pp")
	var k := "pp%s_%d" % [m.npc.id, G.day()]
	if G.s.flags.has(k):
		G.say("Their pockets are empty.")
		return
	G.s.flags[k] = 1
	if G.rng.randf() < ch:
		give(Items.stack("gold", G.rng.randi_range(5, 20) + G.s.lv * 2))
		if G.rng.randf() < 0.35:
			give(Items.stack(G.pick(["hp1", "pick", "amethyst", "bread", "candle"])))
		p.gain("pickpocket", 26)
	else:
		G.ui.bark(m, "Thief! THIEF!")
		crime("theft", 40, m)
		remember(m.npc.id, -40)
func bark(m: Mob) -> String:
	if G.s.mem.get(m.npc.id, {"disp": 0}).disp < -20:
		return "You. I remember you."
	if G.world.weather == "storm":
		return "Get indoors, fool. Can't you hear that?"
	if G.is_night():
		return "Late to be out."
	for f: String in G.s.flags:
		if f == "end_free" and G.rng.randf() < 0.4:
			return "I dreamed I was flying. We all did. Strange."
	if G.s.bosses.size() > 2 and G.rng.randf() < 0.4:
		return "They say you killed something with a name."
	return G.pick(["Fresh bread at the tavern, if you're quick.", "Dragons, they say. In our lifetime.", "Mind the well, the stones are loose.", "My cousin went to Blackmarsh. Went.", "Good roads to you.", "Those boots have seen some miles.", "The bell-ringer swears the dead walk now.", "If you're looking for work, read the board."])
func mount_look(k: String) -> Dictionary:
	if k == "wing":
		var l: Dictionary = Mobs.def("dragon").look
		l.s = 1.15
		l.skin = Color(0.3, 0.29, 0.32)
		l.memb = Color(0.45, 0.4, 0.45)
		l.saddle = true
		return l
	var h := {"plan": "beast", "s": 1.12, "len": 1.6, "h": 1.1, "neck": 0.6, "nu": 1.12, "nf": 0.8, "nt": 1.3, "nod": 0.62, "w": 0.19, "fat": 0.32, "leg": 0.082, "head": 0.135, "snout": 0.24, "tlen": 0.6, "tw": 0.085, "mane": 0.14, "ears": 0.08, "teeth": false, "hoof": true, "saddle": true, "eyes": Color(0.1, 0.07, 0.05), "eyeglow": 0.0}
	h.skin = {"bay": Color(0.42, 0.25, 0.15), "black": Color(0.15, 0.14, 0.15), "grey": Color(0.62, 0.62, 0.64), "gold": Color(0.75, 0.56, 0.3), "elk": Color(0.5, 0.42, 0.32)}.get(k, Color(0.42, 0.25, 0.15))
	if k == "elk":
		h.horns = 0.7
	return h
# ---------- crafting ----------
const RC := {"cook": [["steak", 1, {"meat": 1, "salt": 1}], ["gfish", 1, {"fish": 1}], ["stew", 1, {"meat": 1, "wheat": 2, "salt": 1}], ["soup", 1, {"glowcap": 2, "salt": 1}], ["bread", 2, {"wheat": 3}]], "alchemy": [["hp1", 2, {"petal": 2}], ["hp2", 1, {"petal": 3, "glowcap": 1}], ["hp3", 1, {"petal": 4, "heart": 1}], ["mp1", 2, {"glowcap": 2}], ["mp2", 1, {"glowcap": 3, "ecto": 1}], ["sp1", 2, {"petal": 1, "wheat": 2}], ["might", 1, {"fang": 2, "petal": 1}], ["ward", 1, {"bonedust": 2, "ore": 1}], ["swift", 1, {"silk": 2, "petal": 1}], ["unseen", 1, {"ecto": 2, "glowcap": 1}], ["firep", 1, {"ember": 1, "petal": 1}]], "smelt": [["ingot", 1, {"ore": 2}], ["steel", 1, {"ingot": 1, "wood": 1}], ["silver", 1, {"sore": 2}], ["leather", 1, {"hide": 1}], ["arrow", 12, {"wood": 1, "ore": 1}], ["pick", 4, {"ingot": 1}]]}
const MC := {"Iron": ["ingot", 0], "Steel": ["steel", 1], "Silver": ["silver", 1], "Elven": ["silver", 2], "Dwarven": ["gear", 2], "Obsidian": ["obs", 3], "Dragonbone": ["dbone", 3], "Dragonscale": ["dscale", 3], "Leather": ["leather", 0], "Cloth": ["cloth", 0]}
func can(c: Dictionary) -> bool:
	for k: String in c:
		if count(k) < c[k]:
			return false
	return true
func pay(c: Dictionary) -> void:
	for k: String in c:
		take_item(k, c[k])
func revive() -> void:
	G.s.gold -= int(G.s.gold * 0.1)
	for a in G.actors.duplicate():
		if a is Mob and not a.keep:
			a.foe = null
	var t: Dictionary = G.world.places[maxi(0, int(G.s.last_town))]
	stack.clear()
	G.s.hp = 9999.0
	G.s.mp = 9999.0
	var q := gate(t)
	if G.s.fire.has("pos"):
		q = G.s.fire.pos
	G.s.flask = G.s.flaskm.duplicate()
	G.s.pos = Vector3(q.x, G.world.height(q.x, q.z) + 0.4, q.z)
	await _enter_world()
	save("auto")
# ---------- memory fires, flasks, champions and quest altars ----------
const ALTAR_OFF := Vector3(5, 0, 5)
var altars := {}
func rest(f: Dictionary) -> void:
	if in_fight():
		G.say("You cannot rest while something is hunting you.", Color(1, 0.6, 0.5))
		return
	var p := G.player
	p.velocity = Vector3.ZERO
	p.hp = p.mhp
	p.mp = p.mmp
	p.sp = p.msp
	for k: String in ["poison", "burn", "chill"]:
		p.fx.erase(k)
	G.s.flask = G.s.flaskm.duplicate()
	var at: Vector3 = stack[0].out if not stack.is_empty() else p.global_position
	G.s.fire = {"pos": at, "name": f.get("name", "the fire")}
	G.sfx("fire", f.pos)
	G.sfx("heal", Vector3.INF, -6)
	Fx.burst(f.pos + Vector3(0, 0.3, 0), Color(1, 0.7, 0.3), 60, 3.5, 0.1, 1.4, 2)
	save("auto")
	G.ui.rest_menu()
func altar_pos(s: Dictionary) -> Vector3:
	var a: Vector3 = Quests.at(s) + ALTAR_OFF
	a.y = G.world.height(a.x, a.z)
	return a
func _altars() -> void:  # a glowing stone stands wherever a quest wants something laid down
	var want := {}
	if not G.inside:
		for q: Dictionary in G.s.q.values():
			var s := Quests.cur(q)
			if s.get("t", "") in ["place", "guard"] and altar_pos(s).distance_to(G.player.global_position) < 220:
				want[q.id] = altar_pos(s)
	for k: String in altars.keys():
		if not want.has(k):
			altars[k].queue_free()
			altars.erase(k)
	for k: String in want:
		if altars.has(k):
			continue
		var g := Geo.new()
		g.solid = false
		g.set_mat(16, Color(0.6, 0.62, 0.7), 0, 1.2)
		g.box(Vector3(0, 0.15, 0), Vector3(2.0, 0.7, 2.0))
		g.box(Vector3(0, 0.65, 0), Vector3(1.2, 0.5, 1.2))
		g.set_mat(12, Color(0.5, 0.75, 1), 1.6, 0.8)
		g.tube([[Vector3(0, 0.9, 0), 0.3, 0.3], [Vector3(0, 0.98, 0), 0.34, 0.34], [Vector3(0, 1.02, 0), 0.05, 0.05]], 8)
		var m := MeshInstance3D.new()
		m.mesh = g.mesh()
		m.material_override = G.world.m_out
		var o := OmniLight3D.new()
		o.light_color = Color(0.5, 0.75, 1)
		o.omni_range = 11
		o.light_energy = 2.2
		o.position.y = 2
		m.add_child(o)
		var t := Fx.trail(m, Color(0.5, 0.75, 1), 0.14, 20)
		t.position.y = 1.4
		t.lifetime = 1.6
		G.world.outdoor.add_child(m)
		m.global_position = want[k]
		altars[k] = m
func guards(q: Dictionary, s: Dictionary) -> void:  # what answers at an altar; comes back if the game was reloaded
	if G.inside or Quests.at(s).distance_to(G.player.global_position) > 60:
		return
	var n := 0
	for a in G.actors:
		if a is Mob and not a.dead and a.get_meta("quest", "") == q.id:
			n += 1
	for i in range(n, int(s.n) - int(q.cnt)):
		var a: float = i * TAU / s.n + 0.6
		var c := altar_pos(s) + Vector3(cos(a), 0, sin(a)) * 8.0
		c.y = G.world.height(c.x, c.z) + 0.1
		var m := Mob.make(s.foe, scaled(int(G.world.places[int(s.place)].lv)), c)
		m.set_meta("quest", q.id)
		add_child(m)
		m.rouse(G.player, false)
		Fx.burst(m.mid(), Color(0.55, 0.75, 1), 40, 4, 0.18, 1.0, 1)
		G.sfx("dark", c)
const CHAMP := [["troll", "Frost-Eater"], ["treant", "Rootfather"], ["drownedm", "the Bog Bride"], ["orc", "Road-Breaker"], ["demon", "Cinder-Tongue"], ["drownedm", "Who Came Ashore"], ["guardian", "the Unwound"], ["knight", "Last of the Column"], ["ogre", "Barn-Eater"], ["ogre", "Storm-Deaf"]]
func _champion(st: Site) -> void:
	var p := st.place
	var c: Array = CHAMP[p.region]
	var d := Mobs.def(c[0])
	d.look = d.look.duplicate(true)
	d.look.s = d.look.get("s", 1.0) * 1.4
	d.hp *= 3.2
	d.d *= 1.25
	d.xp *= 5
	d.chief = 1
	var r := RandomNumberGenerator.new()
	r.seed = p.id * 31
	d.n = "%s, %s" % [Names.full(r).get_slice(" ", 0), c[1]]
	var a := r.randf() * TAU
	var m := Mob.make(c[0], scaled(p.lv) + 1, st.ground(p.pos + Vector3(cos(a), 0, sin(a)) * 42) + Vector3(0, 0.1, 0), {"def": d, "seed": p.id})
	m.set_meta("champ", p.id)
	add_child(m)
	st.actors.append(m)
func helped(who: String) -> void:  # another player got you back on your feet
	var p := G.player
	if not is_instance_valid(p) or not p.dead:
		return
	p.dead = false
	p.hp = p.mhp * 0.4
	p.fx.clear()
	p.rig.dead = false
	p.rig.act = ""
	p.safe = 1.5
	p.third = G.cfg.get("third", true)
	G.ui.close()
	Fx.burst(p.mid(), Color(1, 0.85, 0.4), 50, 4, 0.12, 1.2, 1)
	G.sfx("heal", p.mid())
	G.say(who + " helped you up.", Color(0.6, 0.85, 1))
