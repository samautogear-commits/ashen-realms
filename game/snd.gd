class_name Snd extends Node
var st := {}
var p3: Array[AudioStreamPlayer3D] = []
var p2: Array[AudioStreamPlayer] = []
var mus: Array[AudioStreamPlayer] = []
var cur := ""
var mi := 0
var amb := {}
var st_t := 0.0
var st_v := 0.0
var i3 := 0
var i2 := 0
# [name, setting, normal volume, a sound to hear while setting it]
const MIX := [["Everything"], ["All sound", "vol", 0.8, "bell"], ["Music", "music", 0.0, ""], ["Voices", "voice", 1.0, ""], ["All effects", "sfx", 0.9, "clash"], ["All nature sounds", "amb", 0.7, ""],
	["Effects one by one"], ["Footsteps", "a_step", 1.0, "step_stone"], ["Weapons and hits", "a_fight", 1.0, "clash"], ["Magic", "a_magic", 1.0, "shock"], ["Monsters and animals", "a_beast", 1.0, "growl"], ["Menus, coins and rewards", "a_menu", 1.0, "coin"], ["Doors, work and water splashes", "a_work", 1.0, "anvil"], ["Flying blades", "a_fly", 1.0, "blades"],
	["Nature one by one"], ["Wind", "a_wind", 1.0, ""], ["Rain and thunder", "a_rain", 1.0, "thunder"], ["Rivers and sea", "a_water", 1.0, ""], ["Birds and night", "a_birds", 1.0, ""], ["Towns, fires and caves", "a_town", 1.0, ""]]
const KIND := {"a_step": ["step_"], "a_fight": ["swing", "hit", "clash", "bow", "block", "arrow", "parry", "die", "grunt"], "a_magic": ["shock", "fire", "frost", "heal", "dark", "blink", "boom"], "a_beast": ["roar", "growl", "howl", "giant", "goblin", "hiss", "undead", "wolf"], "a_menu": ["click", "page", "coin", "pickup", "level", "quest", "bell", "drink"], "a_work": ["door", "anvil", "chop", "splash"], "a_fly": ["blades", "wind_up"], "a_rain": ["thunder"]}
const AMB := {"wind": "a_wind", "rain": "a_rain", "sea": "a_water", "stream": "a_water", "birds": "a_birds", "night": "a_birds", "hearth": "a_town", "murmur": "a_town", "cave": "a_town"}
func own(n: String) -> float:  # how loud the player wants this kind of sound
	for k: String in KIND:
		for s: String in KIND[k]:
			if n.begins_with(s): return G.cfg.get(k, 1.0)
	return 1.0
func _ready() -> void:
	G.snd = self
	process_mode = PROCESS_MODE_ALWAYS
	for b: String in ["Music", "Effects", "Ambience", "Voices"]:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, b)
	var rv := AudioEffectReverb.new()
	rv.room_size = 0.7
	rv.wet = 0.22
	rv.damping = 0.5
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Effects"), rv)
	AudioServer.set_bus_effect_enabled(AudioServer.get_bus_index("Effects"), 0, false)
	for f in ResourceLoader.list_directory("res://snd"):
		if f.ends_with(".wav"):
			st[f.get_basename()] = load("res://snd/" + f)
	for n: String in ["wind", "rain", "hearth", "sea", "cave", "birds", "night", "murmur", "stream"]:
		var a := AudioStreamPlayer.new()
		loop(st[n])
		a.stream = st[n]
		a.bus = "Ambience"
		a.volume_db = -60
		add_child(a)
		amb[n] = a
	for n: String in st:
		if n.begins_with("mus_"):
			loop(st[n])
	for i in 28:
		var a := AudioStreamPlayer3D.new()
		a.bus = "Effects"
		a.unit_size = 7
		a.max_distance = 130
		add_child(a)
		p3.append(a)
	for i in 10:
		var a := AudioStreamPlayer.new()
		a.bus = "Effects"
		add_child(a)
		p2.append(a)
	for i in 2:
		var a := AudioStreamPlayer.new()
		a.bus = "Music"
		a.volume_db = -60
		add_child(a)
		mus.append(a)
	apply()
func loop(s: AudioStreamWAV) -> void:
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD
	s.loop_begin = 0
	s.loop_end = int(s.get_length() * s.mix_rate)
func apply() -> void:
	for b: Array in [["Master", "vol", 0.8], ["Music", "music", 0.0], ["Effects", "sfx", 0.9], ["Ambience", "amb", 0.7], ["Voices", "voice", 1.0]]:
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(b[0]), linear_to_db(maxf(G.cfg.get(b[1], b[2]), 0.0001)))
var heard = null  # an Array while the trailer is filmed: every sound that was played, and when
func play(n: String, at := Vector3.INF, vol := 0.0, pitch := 1.0) -> void:
	if heard != null: heard.append([n, at, vol, pitch, Engine.get_process_frames()])
	var lv := own(n)
	if lv <= 0.001: return
	vol += linear_to_db(lv)
	if not st.has(n):
		n += str(G.rng.randi() % 3)
		if not st.has(n):
			return
	if at == Vector3.INF:
		i2 = (i2 + 1) % p2.size()
		p2[i2].stream = st[n]
		p2[i2].volume_db = vol
		p2[i2].pitch_scale = pitch
		p2[i2].play()
	else:
		i3 = (i3 + 1) % p3.size()
		p3[i3].stream = st[n]
		p3[i3].volume_db = vol
		p3[i3].pitch_scale = pitch * G.rng.randf_range(0.94, 1.06)
		p3[i3].global_position = at
		p3[i3].play()
func music(n: String) -> void:
	if n == cur:
		return
	cur = n
	mi = 1 - mi
	mus[mi].stream = st.get("mus_" + n)
	mus[mi].play()
func _process(dt: float) -> void:
	for i in 2:
		mus[i].volume_db = move_toward(mus[i].volume_db, (-8.0 if G.voice and G.voice.busy() else 0.0) if i == mi else -60.0, dt * (45 if i == mi else 26))
		if mus[i].volume_db <= -59 and i != mi and mus[i].playing:
			mus[i].stop()
	if not G.world or not G.player:
		return
	var ins := G.inside != null
	var p := G.player.global_position
	var w := G.world
	var nt := G.is_night()
	st_t -= dt
	if st_t <= 0:
		st_t = 0.4
		st_v = 0.0 if ins else w.stream_at(p)
	AudioServer.set_bus_effect_enabled(AudioServer.get_bus_index("Effects"), 0, ins and G.inside.dungeon)
	var tg := {"stream": st_v * st_v * 0.9, "wind": 0.0 if ins else clampf(w.wind * 0.22 + maxf(p.y - 120, 0) * 0.002, 0, 0.9), "rain": w.wet * (0.25 if ins and not G.inside.dungeon else 0.0 if ins else 1.0), "hearth": 0.7 if ins and not G.inside.dungeon else 0.0, "sea": 0.0 if ins else clampf(1.0 - p.y / 14.0, 0, 1) * (0.8 if w.region == 5 else 0.3), "cave": 0.8 if ins and G.inside.dungeon else 0.0, "birds": 0.0 if ins or nt or w.region in [0, 4, 7] or w.wet > 0.4 else 0.5, "night": 0.5 if nt and not ins and w.region not in [0, 4, 7] else 0.0, "murmur": 0.7 if (ins and G.inside.itype == "tavern") or (not ins and not nt and G.game.in_city) else 0.0}
	for n: String in tg:
		tg[n] *= G.cfg.get(AMB.get(n, ""), 1.0)
		var a: AudioStreamPlayer = amb[n]
		a.volume_db = move_toward(a.volume_db, linear_to_db(maxf(tg[n], 0.001)), dt * 25)
		if tg[n] > 0.01 and not a.playing:
			a.play()
		elif a.volume_db < -55 and a.playing:
			a.stop()
