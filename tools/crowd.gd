extends SceneTree
# Many pretend players on one real server on this computer.  usage: crowd.sh players together(0|1)
class Bot extends Node:
	var w := Wire.new()
	var nm := ""
	var at := Vector3.ZERO
	var state := 0
	var got := 0
	var echo: Array = []
	var t := 0.0
	var nope := ""
	func _ready() -> void:
		add_child(w)
		w.msg.connect(on)
		w.join("127.0.0.1", int(OS.get_environment("CPORT")))
	func on(_f: int, k: String, a: Array, _s: bool) -> void:
		match k:
			"chars":
				state = 2
				w.send(1, "pick", [0])
			"enter":
				state = 3
				w.send(1, "zone", ["out", at])
				w.send(1, "look", [{}, {}, ""])
			"nope", "kick": nope = str(a)
			"st":
				got += 1
				if a.size() > 1 and a[1] is Array and a[1][9] is float: echo.append(Time.get_ticks_msec() - a[1][9])
	func _process(dt: float) -> void:
		if state == 0 and w.up():
			state = 1
			w.send(1, "hello", [Wire.PROTO, nm, "x", false])
		if state != 3: return
		t -= dt
		if t > 0: return
		t = 0.066
		var a := Time.get_ticks_msec() * 0.001
		w.send(1, "st", [at + Vector3(cos(a), 0, sin(a)) * 4, a, Vector3.ZERO, 0, 0.0, 0.0, 100.0, 100.0, 1, float(Time.get_ticks_msec())], false)
func _initialize() -> void: go()
func go() -> void:
	var n := int(OS.get_environment("CN"))
	var all := OS.get_environment("CALL") == "1"
	var d := OS.get_environment("CDIR")
	if OS.get_environment("CMAKE") == "1":
		DirAccess.make_dir_recursive_absolute(d + "/accounts")
		for i in n:
			var h := "x".to_utf8_buffer()
			var salt := PackedByteArray([1, 2, 3, 4])
			for k in 4000: h = Crypto.new().hmac_digest(HashingContext.HASH_SHA256, salt, h)
			var c := {"name": "Folk " + char(65 + i / 26) + char(65 + i % 26), "lv": 1, "gold": 0, "inv": [], "equip": {}, "uid": 1, "q": {}, "race": "Human", "bg": "Soldier", "look": {}, "time": 10.0}
			var f := FileAccess.open(d + "/accounts/folk%d.dat" % i, FileAccess.WRITE)
			f.store_var({"name": "folk%d" % i, "salt": salt, "hash": h, "chars": [c], "friends": [], "news": []})
			f.close()
		quit()
		return
	var B: Array = []
	for i in n:
		var b := Bot.new()
		b.name = "bot%d" % i
		b.nm = "folk%d" % i
		b.at = Vector3(0 if all else (i / 8) * 900, 20, (i % 8) * 3)
		set_multiplayer(SceneMultiplayer.new(), NodePath("/root/bot%d" % i))
		root.add_child(b)
		B.append(b)
		await create_timer(0.15).timeout
	await create_timer(6).timeout
	for b: Bot in B:
		b.got = 0
		b.echo.clear()
	await create_timer(15).timeout
	var inn := 0
	var e: Array = []
	var got := 0
	for b: Bot in B:
		if b.state == 3 and b.w.up(): inn += 1
		if b.nope != "": print("NOPE ", b.nope)
		got += b.got
		e.append_array(b.echo)
	e.sort()
	var want: float = 15.0 * 15 * n * ((n if all else 8) - 1)
	print("CROWD %d of %d inside, together=%s, %d position messages (%d%% of %d at most), delay ms half %s, worst twentieth %s, test fps %d" % [inn, n, all, got, got * 100 / want, want, e[e.size() / 2] if e.size() else "-", e[int(e.size() * 0.95)] if e.size() else "-", Engine.get_frames_per_second()])
	quit()
