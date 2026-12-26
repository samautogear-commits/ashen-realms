class_name Voice extends Node
# Everybody speaks aloud. A small helper program turns the words into sound; who somebody is decides how they sound, always the same way.
const RFEM := [false, true, false, true, true, false, false, true, false, true]  # the ten rulers, in the order of Quests.RULER
var pipe: FileAccess
var pid := -1
var dead := false
var dir := ""
var want := {}  # line being made -> who should say it when it is ready
var who: Actor = null
var env := PackedFloat32Array()
var near_: AudioStreamPlayer3D
var tell: AudioStreamPlayer
var asked := {}
var t0 := 0
func _ready() -> void:
	G.voice = self
	process_mode = PROCESS_MODE_ALWAYS
	near_ = AudioStreamPlayer3D.new()
	near_.bus = "Voices"
	near_.unit_size = 6
	near_.max_distance = 40
	near_.attenuation_filter_cutoff_hz = 20500
	add_child(near_)
	tell = AudioStreamPlayer.new()
	tell.bus = "Voices"
	add_child(tell)
	dir = OS.get_user_data_dir() + "/voice"
	DirAccess.make_dir_recursive_absolute(dir)
	_open_book()
	if not Engine.is_editor_hint() and DisplayServer.get_name() != "headless": ready_()
	var old := DirAccess.get_files_at(dir)
	if old.size() > 1500:  # lines are kept, so nobody has to think twice; but not for ever
		for f in old:
			DirAccess.remove_absolute(dir + "/" + f)
func _helper() -> bool:
	if pipe:
		if pid > 0 and not OS.is_process_running(pid):
			pipe = null
			dead = true
		return not dead
	if dead or OS.get_name() != "Windows":
		return false
	for p: String in [OS.get_executable_path().get_base_dir() + "/voice/AshenVoice.exe", ProjectSettings.globalize_path("res://") + "../tools/voice/out/AshenVoice.exe"]:
		if FileAccess.file_exists(p):
			var r := OS.execute_with_pipe(p, [str(OS.get_process_id()), str(clampi(OS.get_processor_count() / 2, 2, 4))])
			if not r.is_empty():
				pipe = r.stdio
				pid = r.pid
				return true
	dead = true
	return false
static func fem(m: Actor) -> bool:
	return m != null and bool(m.rig.look.get("fem", false)) if m and m.rig else false
# people known by name have a voice of their own: person, pace, pitch
const CAST := {"Maera Thornfield": [18, 1.0, 0.98], "Bram Oakhand": [62, 1.0, 0.98], "Tamsin Reed": [27, 1.0, 1.02], "Orrin Vale": [72, 1.0, 0.96], "Corin Ashby": [79, 1.0, 1.02], "Earl Hrodwyn Ice-Mantle": [85, 1.0, 0.94], "Lady Sylmira of the Boughs": [24, 1.0, 1.0], "Reeve Odrick Mire": [65, 1.0, 1.0], "Queen Ysolde of Aldermere": [0, 1.0, 0.96], "Forgemaster Kaelra": [13, 1.0, 0.95], "Harbourmaster Brannoc": [91, 1.0, 0.97], "Hallmaster Durgrim Deepdelver": [86, 1.0, 0.88], "Commander Ilse Varn": [8, 1.0, 0.98], "Lord Aurelio Goldmantle": [70, 1.0, 1.02], "Chief Skarra Stormborn": [43, 1.0, 0.93], "Orrun": [97, 1.0, 0.68], "Morrun": [100, 1.0, 0.66], "Mother Bramble": [31, 1.0, 0.84], "Hollin": [93, 1.0, 0.76], "Skarn": [81, 1.0, 0.8], "Iron Giant": [62, 1.0, 0.7], "Bone King": [70, 1.0, 0.74], "Cinder": [13, 1.0, 0.84], "Isolde": [20, 1.0, 1.03], "Thromgar": [100, 1.0, 0.73]}
static func tone(m: Actor) -> Array:  # which of the 106 speakers (59 women, then 47 men), 1, how high
	if m == null:
		return [66, 1.0, 0.98]
	if CAST.has(m.nm): return CAST[m.nm]
	var id: String = m.npc.id if m is Mob and m.npc.has("id") else m.nm
	if m is Mob and m.npc.has("region") and m.npc.role in ["priest", "smith", "apothecary"] and m.npc.has("place") and G.world.places[int(m.npc.place)].type == "city": id = "%s of %d" % [m.npc.role, m.npc.region]
	var l: Dictionary = m.rig.look if m.rig else {}
	var t := _tone(id, fem(m), l.get("tusks", 0.0) > 0 or l.get("snout", 0.0) > 0 or m.tall > 2.3, l.get("s", 1.0) < 0.85)
	if not id.contains(" of ") and not id.begins_with("needy"): t[2] += absi(hash(id)) % 9 * 0.001  # a shade higher or lower, so that nobody is quite like anybody else
	return t
static func _tone(id: String, f: bool, big := false, short := false) -> Array:
	var h := absi(hash(id + "voice"))
	var a := (h % 997) / 996.0
	var p := lerpf(0.96, 1.05, a) if f else lerpf(0.93, 1.05, a)
	return [h / 988027 % 59 if f else 59 + h / 988027 % 47, 1.0, snappedf(p * (0.82 if big else 0.95 if short else 1.0), 0.01)]
static func fem_of(role: String, rg: int) -> bool:  # the people of a craft in the big cities are always the same ones
	return absi(hash("%s of %d" % [role, rg])) % 2 == 0
static func by_name(n: String) -> Array:
	if CAST.has(n): return CAST[n]
	for k: String in CAST:
		if k.begins_with(n) or k.contains(n.get_slice(" ", 1)) and n.contains(" "): return CAST[k]
	return tone(null)
static func me() -> Array:  # the voice that was chosen for the hero
	return mine(int(G.s.get("voice", 0)), bool(G.s.get("look", {}).get("fem", false)))
static func mine(i: int, f: bool) -> Array:
	return [i * 5 % 59 if f else 59 + i * 5 % 47, 1.0, 1.0]
static func clean(t: String) -> String:
	t = t.replace("\n", " ").replace("\t", " ").replace("◆", "").strip_edges()
	var o: PackedStringArray = []
	for w in t.split(" ", false):
		o.append(w.to_lower() if w.length() > 2 and w == w.to_upper() and w != w.to_lower() else w)
	return " ".join(o)
static func tag(k: String) -> String: return ("pocket1|" + k).md5_text()  # lines made with older voices are not used again
static func key(v: Array, text: String) -> String:
	var p := "%.3f" % v[2]
	return "%d\t%.2f\t%s\t%s" % [v[0], v[1], p.left(-1) if p.ends_with("0") else p, clean(text)]
func fetch(m: Actor, text: String, now := false, v := []) -> String:  # have a line made ready
	if G.cfg.get("voice", 1.0) <= 0.001:
		return ""
	var s := key(v if not v.is_empty() else tone(m), text)
	if clean(text).length() < 2:
		return ""
	var id := tag(s)
	if book.has(id): return "book:" + id
	var f := dir + "/" + id + ".wav"
	if FileAccess.file_exists(f) or (asked.has(f) and not now):
		return f
	if not _helper():
		return ""
	asked[f] = 1
	pipe.store_line(("!" if now else "") + f.replace("/", "\\") + "\t" + s)
	pipe.flush()
	return f
var rest: Array = []  # the sentences still to come
static func parts(t: String) -> Array:  # a long speech in pieces, so that the first words need not wait for the last
	var a: Array = []
	var at := 0
	for i in range(1, t.length()):
		if t[i] == " " and t[i - 1] in [".", "!", "?"] and i - at >= (18 if a.is_empty() else 40) and t.length() - i > 12:
			a.append(t.substr(at, i - at))
			at = i + 1
	a.append(t.substr(at))
	return a
func say(m: Actor, text: String, weak := false, v := []) -> void:  # weak: a remark in passing, never talks over anybody
	if weak and (busy() or not want.is_empty() or G.ui.open_win):
		return
	if hero_t: near_.stop()  # your own words may finish first
	else: hush()
	rest = []
	var id := tag(key(v if not v.is_empty() else tone(m), text))
	var p := parts(clean(text)) if not book.has(id) and not FileAccess.file_exists(dir + "/" + id + ".wav") else [text]
	var f := fetch(m, p[0], true, v)
	for i in range(1, p.size()): rest.append(fetch(m, p[i], false, v))
	if f != "":
		want = {"f": f, "m": m, "none": m == null, "t": Time.get_ticks_msec()}
var hero_t := ""
func hero(text: String, i := -1, f := false) -> void:  # what you say yourself
	text = text.get_slice("(", 0).get_slice("◆", 0).strip_edges() if text.find("(") > 3 else text
	if hero_t == text: return  # already being said
	hush()
	var v := me() if i < 0 else mine(i, f)
	var a := fetch(null, text, true, v)
	if a != "":
		hero_t = text
		want = {"f": a, "m": null, "none": true, "t": Time.get_ticks_msec()}
func ready_hero(text: String) -> void:
	fetch(null, text.get_slice("(", 0).get_slice("◆", 0).strip_edges() if text.find("(") > 3 else text, false, me())
func ready_() -> void:  # start the helper early, so that the first words do not wait for it
	_helper()
var book := {}  # lines that come ready made with the game: id -> [where, length]
var book_f: FileAccess
func _open_book() -> void:
	for p: String in [OS.get_executable_path().get_base_dir() + "/voice/story.bin", ProjectSettings.globalize_path("res://") + "../tools/voice/out/story.bin"]:
		if FileAccess.file_exists(p):
			book_f = FileAccess.open(p, FileAccess.READ)
			book = book_f.get_var()
			return
func _read(f: String) -> AudioStreamWAV:
	if not f.begins_with("book:"): return AudioStreamWAV.load_from_file(f)
	var e: Array = book[f.substr(5)]
	book_f.seek(int(book["at"]) + int(e[0]))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_IMA_ADPCM
	s.mix_rate = 24000
	s.data = book_f.get_buffer(int(e[1]))
	var b := book_f.get_buffer(int(e[2]))
	env = PackedFloat32Array()
	for x in b: env.append(x / 255.0)
	return s
func busy() -> bool:
	return near_.playing or tell.playing or (not rest.is_empty() and is_instance_valid(who))
func hush() -> void:
	want = {}
	if not rest.is_empty() and pipe:  # nobody will hear the rest of that speech
		pipe.store_line("-")
		pipe.flush()
		asked.clear()
	rest = []
	hero_t = ""
	near_.stop()
	tell.stop()
	_quiet()
func _quiet() -> void:
	if is_instance_valid(who) and who.rig:
		who.rig.mouth = 0.0
		who.rig.talk = false
	who = null
func _process(dt: float) -> void:
	if not want.is_empty():
		if not want.none and not is_instance_valid(want.m):
			want = {}
		elif tell.playing and hero_t != "" and not want.none: pass  # one at a time
		elif want.f.begins_with("book:") or FileAccess.file_exists(want.f):
			_start()
		elif Time.get_ticks_msec() - int(want.t) > 14000 or FileAccess.file_exists(want.f + ".no"):
			want = {}
	if hero_t != "" and want.is_empty() and not tell.playing: hero_t = ""
	if not is_instance_valid(who):
		if who != null:
			who = null
		return
	if not near_.playing and not rest.is_empty() and want.is_empty():  # on to the next sentence
		who.rig.mouth = 0.0
		want = {"f": rest.pop_front(), "m": who, "none": false, "t": Time.get_ticks_msec()}
		return
	if not busy() and want.is_empty():
		_quiet()
		return
	near_.global_position = who.mid() + Vector3(0, who.tall * 0.35, 0)
	var k := int(near_.get_playback_position() / 0.04)
	who.rig.mouth = lerpf(who.rig.mouth, env[k] if k < env.size() else 0.0, 1.0 - exp(-dt * 28))
	if get_tree().paused:  # the world holds its breath while you read; the one who speaks does not
		who.rig.speed = 0.0
		who.rig.tick(dt)
func _start() -> void:
	var said: bool = want.f.begins_with("book:")
	var s := _read(want.f)
	asked.erase(want.f)
	var m: Actor = want.m if not want.none else null
	t0 = Time.get_ticks_msec() - int(want.t)
	want = {}
	if s == null or s.data.size() < 400:
		return
	if m == null:
		tell.stream = s
		tell.play()
		return
	var n := int(s.mix_rate * 0.04)
	var d := s.data
	if not said: env = PackedFloat32Array()
	for i in (0 if said else d.size() / 2 / n):
		var e := 0.0
		for j in range(0, n, 8):
			e += absf(d.decode_s16((i * n + j) * 2)) / 32768.0
		env.append(clampf(e / (n / 8.0) * 5.5 - 0.06, 0.0, 1.0))
	who = m
	near_.global_position = m.mid() + Vector3(0, m.tall * 0.35, 0)
	near_.stream = s
	near_.play()
	m.rig.talk = true
