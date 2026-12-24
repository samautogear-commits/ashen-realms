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
	for p: String in [OS.get_executable_path().get_base_dir() + "/voice/AshenVoice.exe", ProjectSettings.globalize_path("res://") + "../tools/voice/AshenVoice.exe"]:
		if FileAccess.file_exists(p):
			var r := OS.execute_with_pipe(p, [str(OS.get_process_id())])
			if not r.is_empty():
				pipe = r.stdio
				pid = r.pid
				return true
	dead = true
	return false
static func fem(m: Actor) -> bool:
	return m != null and bool(m.rig.look.get("fem", false)) if m and m.rig else false
static func tone(m: Actor) -> Array:  # f or m, which voice, semitones, throat, pace
	if m == null:
		return ["m", 1, -2.5, 0.92, 0.88]
	var id: String = m.npc.id if m is Mob and m.npc.has("id") else m.nm
	var h := absi(hash(id + "voice"))
	var a := (h % 997) / 996.0
	var b := (h / 997 % 991) / 990.0
	var c := (h / 988027 % 983) / 982.0
	var l: Dictionary = m.rig.look if m.rig else {}
	var f := fem(m)
	var st := lerpf(-1.5, 3.2, a) if f else lerpf(-3.6, 2.4, a)
	var th := lerpf(0.94, 1.09, b) if f else lerpf(0.87, 1.05, b)
	if l.get("tusks", 0.0) > 0 or l.get("snout", 0.0) > 0 or m.tall > 2.3:
		st -= 3.0
		th *= 0.88
	elif l.get("s", 1.0) < 0.85:  # dwarves are short, and all chest
		st -= 1.5
		th *= 0.96
	return ["f" if f else "m", h % 7, st, th, lerpf(0.84, 1.0, c)]
static func clean(t: String) -> String:
	t = t.replace("\n", " ").replace("\t", " ").replace("◆", "").strip_edges()
	var o: PackedStringArray = []
	for w in t.split(" ", false):
		o.append(w.to_lower() if w.length() > 2 and w == w.to_upper() and w != w.to_lower() else w)
	return " ".join(o)
func fetch(m: Actor, text: String) -> String:  # have a line made ready
	if G.cfg.get("voice", 1.0) <= 0.001:
		return ""
	var v := tone(m)
	var t := clean(text)
	if t.length() < 2:
		return ""
	var s := "%s\t%d\t%.2f\t%.3f\t%.3f\t%s" % [v[0], v[1], v[2], v[3], v[4], t]
	var f := dir + "/" + s.md5_text() + ".wav"
	if asked.has(f) or FileAccess.file_exists(f):
		return f
	if not _helper():
		return ""
	asked[f] = 1
	pipe.store_line(f.replace("/", "\\") + "\t" + s)
	pipe.flush()
	return f
func say(m: Actor, text: String, weak := false) -> void:  # weak: a remark in passing, never talks over anybody
	if weak and (busy() or not want.is_empty() or G.ui.open_win):
		return
	hush()
	var f := fetch(m, text)
	if f != "":
		want = {"f": f, "m": m, "none": m == null, "t": Time.get_ticks_msec()}
func busy() -> bool:
	return near_.playing or tell.playing
func hush() -> void:
	want = {}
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
		elif FileAccess.file_exists(want.f):
			_start()
		elif Time.get_ticks_msec() - int(want.t) > 9000:
			want = {}
	if not is_instance_valid(who):
		if who != null:
			who = null
		return
	if not busy():
		_quiet()
		return
	near_.global_position = who.mid() + Vector3(0, who.tall * 0.35, 0)
	var k := int(near_.get_playback_position() / 0.04)
	who.rig.mouth = lerpf(who.rig.mouth, env[k] if k < env.size() else 0.0, 1.0 - exp(-dt * 28))
	if get_tree().paused:  # the world holds its breath while you read; the one who speaks does not
		who.rig.speed = 0.0
		who.rig.tick(dt)
func _start() -> void:
	var s := AudioStreamWAV.load_from_file(want.f)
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
	env = PackedFloat32Array()
	var n := int(s.mix_rate * 0.04)
	var d := s.data
	for i in d.size() / 2 / n:
		var e := 0.0
		for j in range(0, n, 8):
			e += absf(d.decode_s16((i * n + j) * 2)) / 32768.0
		env.append(clampf(e / (n / 8.0) * 5.5 - 0.06, 0.0, 1.0))
	who = m
	near_.global_position = m.mid() + Vector3(0, m.tall * 0.35, 0)
	near_.stream = s
	near_.play()
	m.rig.talk = true
