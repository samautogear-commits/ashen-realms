extends Control
# The Ashen Realms server. Holds accounts, characters, time, chat, parties, guilds, trades, the market and duels,
# and decides which player's game runs the creatures of each area.
const VERSION := "0.9.1"
const PARTY := 6
const SLOTS := 4
const FAR := 400.0
const NOTRADE := ["seal", "letter", "relic", "seed"]
const PASS := ["mspawn", "mst", "mev", "mgone", "mhit", "hit", "stat", "heal", "mset", "raise", "give", "want"]
const ROUND := ["act", "cast", "shot", "fx"]
var wire := Wire.new()
var cfg := {"name": "Drakvarn", "port": Wire.PORT, "most": 64, "welcome": "Welcome to the realm."}
var dir := ""
var only := ""
var P := {}  # connection id -> who that is
var world := {"time": 8.0, "names": {}, "guilds": {}, "market": [], "nid": 1}
var x: SrvX
var claims := {}  # area -> connection that runs its creatures
var waits := {}  # area -> others who are there
var parties := {}
var trades := {}
var fails := {}
var made := {}
var clock_t := 0.0
var save_t := 0.0
var pp_t := 0.0
var sec_t := 0.0
var stopping := false
var crypto := Crypto.new()
var log_box: RichTextLabel
var who_box: Label
func _ready() -> void:
	get_tree().auto_accept_quit = false
	Engine.max_fps = 60
	dir = OS.get_executable_path().get_base_dir() + "/AshenRealmsServer-data"
	if OS.has_feature("editor"):
		dir = ProjectSettings.globalize_path("user://server")
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--data="):
			dir = a.substr(7)
		elif a.begins_with("--only="):
			only = a.substr(7)
	DirAccess.make_dir_recursive_absolute(dir + "/accounts")
	var c := ConfigFile.new()
	if c.load(dir + "/server.cfg") == OK:
		for k: String in cfg:
			cfg[k] = c.get_value("server", k, cfg[k])
	else:
		for k: String in cfg:
			c.set_value("server", k, cfg[k])
		c.save(dir + "/server.cfg")
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--port="):
			cfg.port = int(a.substr(7))
	world.merge(_read(dir + "/world.dat"), true)
	for a in OS.get_cmdline_user_args():
		for k: String in ["wait", "take", "war", "minute"]:  # shorter waits, for tests
			if a.begins_with("--%s=" % k):
				cfg[k] = float(a.get_slice("=", 1))
	x = SrvX.new(self)
	if DisplayServer.get_name() != "headless":
		_window()
	get_tree().root.add_child.call_deferred(wire)
	await wire.ready
	var e := wire.listen(cfg.port, cfg.most, only)
	if e != OK:
		say("COULD NOT START: port %d is already in use, or blocked. Is another server window open?" % cfg.port)
		return
	wire.msg.connect(_msg)
	multiplayer.peer_connected.connect(func(id: int) -> void:
		P[id] = {"acc": "", "a": {}, "ch": -1, "nm": "", "save": {}, "zone": "", "pos": Vector3.ZERO, "hp": 1.0, "mhp": 1.0, "lv": 1, "look": {}, "eq": {}, "mount": "", "party": 0, "guild": "", "pvp": false, "duel": 0, "trade": 0, "asks": {}, "n": 0, "chat": 0.0, "here": false, "saved": 0, "last": 0, "dead": false, "hitby": [0, 0], "born": Time.get_ticks_msec(), "hot": 0})
	multiplayer.peer_disconnected.connect(_gone)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shot="):
			get_tree().create_timer(3).timeout.connect(func() -> void: get_viewport().get_texture().get_image().save_png(a.substr(7)))
	say("Server %s is running on port %d (UDP). Data folder: %s" % [VERSION, cfg.port, dir])
func say(t: String) -> void:
	t = Time.get_time_string_from_system() + "  " + t
	print(t)
	if log_box:
		log_box.add_text(t + "\n")
	var f := FileAccess.open(dir + "/server.log", FileAccess.READ_WRITE if FileAccess.file_exists(dir + "/server.log") else FileAccess.WRITE)
	if f:
		f.seek_end()
		f.store_line(t)
# ---------- files ----------
func _read(p: String) -> Dictionary:
	for e: String in ["", ".bak"]:
		if FileAccess.file_exists(p + e):
			var f := FileAccess.open(p + e, FileAccess.READ)
			var v: Variant = f.get_var() if f and f.get_length() > 4 else null
			if v is Dictionary or v is Array: Old.fix(v)
			if v is Dictionary:
				return v
	return {}
func _write(p: String, v: Dictionary) -> bool:  # written beside the old one first, so a power cut never leaves half a file
	var f := FileAccess.open(p + ".tmp", FileAccess.WRITE)
	if not f:
		say("COULD NOT WRITE " + p)
		return false
	f.store_var(v)
	f.close()
	var d := DirAccess.open(dir)
	if d.file_exists(p):
		if d.file_exists(p + ".bak"):
			d.remove(p + ".bak")
		d.rename(p, p + ".bak")
	return d.rename(p + ".tmp", p) == OK
func _apath(n: String) -> String:
	return dir + "/accounts/" + n.to_lower() + ".dat"
func _keep(id: int) -> void:
	var s: Dictionary = P[id]
	if s.ch >= 0:
		s.a.chars[s.ch] = s.save
	if s.acc != "":
		_write(_apath(s.acc), s.a)
func _keep_world() -> void:
	_write(dir + "/world.dat", world)
func _hash(pw: String, salt: PackedByteArray) -> PackedByteArray:
	var h := (pw).to_utf8_buffer()
	for i in 4000:
		h = crypto.hmac_digest(HashingContext.HASH_SHA256, salt, h)
	return h
# ---------- frame ----------
func _process(dt: float) -> void:
	if not wire.up():
		return
	world.time += dt / 60.0
	clock_t -= dt
	pp_t -= dt
	save_t += dt
	sec_t += dt
	if clock_t <= 0:
		clock_t = 10
		for id: int in P:
			if P[id].ch >= 0:
				tell(id, "clock", [world.time])
		_show()
	if pp_t <= 0:
		pp_t = 1.0
		for k: int in parties:
			var L: Array = []
			for id: int in parties[k].mem:
				L.append([id, P[id].zone, P[id].pos, P[id].hp, P[id].mhp, P[id].lv])
			for id: int in parties[k].mem:
				tell(id, "pp", [L], false)
	if sec_t >= 1:
		sec_t = 0
		if FileAccess.file_exists(dir + "/stop"):  # the tidy way to stop it without its window
			DirAccess.remove_absolute(dir + "/stop")
			stop()
			return
		x.sec()
		for id: int in P.keys():
			if P[id].n > 900:
				say("%s sent far too much and was disconnected" % _nm(id))
				_kick(id, "Too many messages.")
			elif P[id].acc == "" and Time.get_ticks_msec() - P[id].born > 60000:
				_kick(id, "Sign in took too long.")
			else:
				P[id].n = 0
				if P[id].here and Time.get_ticks_msec() - P[id].last > 4000:  # silent: let someone awake look after the creatures
					for k: String in claims.keys():
						if claims[k] == id and not waits.get(k, []).is_empty():
							tell(id, "lost", [k])
							_release(id, k)
							waits[k].append(id)
	if save_t > 60:
		save_t = 0
		_keep_world()
func _notification(w: int) -> void:
	if w == NOTIFICATION_WM_CLOSE_REQUEST:
		stop()
func stop() -> void:
	if stopping:
		return
	stopping = true
	say("Stopping. Asking every player to save.")
	for id: int in P:
		tell(id, "bye", ["The server is closing. Your character is saved."])
	var t := 0.0
	while t < 2.5 and not P.is_empty():
		await get_tree().process_frame
		t += get_process_delta_time()
	for id: int in P:
		_keep(id)
	_keep_world()
	say("Stopped.")
	wire.drop()
	get_tree().quit()
func tell(id: int, k: String, a: Array, sure := true) -> void:
	if P.has(id):
		wire.send(id, k, a, sure)
func note(id: int, t: String) -> void:
	tell(id, "note", [t])
func _nm(id: int) -> String:
	return P[id].nm if P[id].nm != "" else P[id].acc if P[id].acc != "" else "Someone"
func _kick(id: int, why: String) -> void:
	tell(id, "out", [why])
	await get_tree().create_timer(0.3).timeout
	if P.has(id) and wire.peer:
		wire.peer.disconnect_peer(id)
func _gone(id: int) -> void:
	if not P.has(id):
		return
	_leave(id)
	P.erase(id)
	_show()
func _leave(id: int) -> void:  # out of the world, back to the list of characters
	var s: Dictionary = P[id]
	if s.ch < 0:
		return
	_keep(id)
	x.left(id)
	say("%s left" % s.nm)
	_end_trade(id, "%s has left." % s.nm)
	_end_duel(id)
	_unparty(id)
	for k: String in claims.keys():
		if claims.get(k, 0) == id:
			_release(id, k)
	for k: String in waits:
		waits[k].erase(id)
	s.ch = -1
	s.here = false
	for o: int in P:
		if o != id and P[o].ch >= 0:
			tell(o, "gone", [id])
			P[o].asks = P[o].asks.duplicate()
			for k: String in P[o].asks.keys():
				if P[o].asks[k] == id:
					P[o].asks.erase(k)
	var g: String = s.guild
	s.nm = ""
	s.guild = ""
	if g != "":
		_guild_tell(g)
# ---------- messages ----------
func _msg(id: int, k: String, a: Array, sure: bool) -> void:
	if not P.has(id):
		return
	var s: Dictionary = P[id]
	s.n += 1
	if s.acc == "":
		if k == "hello" and a.size() == 4:
			_hello(id, a)
		return
	if s.ch < 0:
		match k:
			"new":
				_new(id, a)
			"pick":
				if a.size() == 1 and a[0] is int and a[0] >= 0 and a[0] < s.a.chars.size():
					_enter(id, a[0])
			"del":
				if a.size() == 1 and a[0] is int and a[0] >= 0 and a[0] < s.a.chars.size():
					var nm: String = s.a.chars[a[0]].name
					var g := _guild_of(nm)
					if g != "":
						_unguild(nm, g)
					x.gone_char(nm)
					world.names.erase(nm.to_lower())
					s.a.chars.remove_at(a[0])
					_keep(id)
					_keep_world()
					say("%s deleted the character %s" % [s.acc, nm])
					_chars(id)
			"save":
				_save(id, a)
		return
	match k:
		"st":
			if a.size() < 9 or not a[0] is Vector3:
				return
			s.pos = a[0]
			s.last = Time.get_ticks_msec()
			s.hp = float(a[6])
			s.mhp = float(a[7])
			s.lv = mini(int(a[8]), s.save.lv + 20)
			x.pulse(id, int(a[3]) & 32 != 0)
			var L := _round(id)
			var every := ceili(L.size() / 16.0)  # in a big crowd the ones close by stay smooth, the others are told less often
			var by := 0
			for o: int in L:
				if every > 1:
					var close: bool = by < 6 and P[o].pos.distance_squared_to(s.pos) < 36
					by += int(close)
					if not close and (s.n + o) % every != 0: continue
				tell(o, "st", [id, a], false)
		"zone":
			if a.size() == 2 and a[0] is String and a[1] is Vector3:
				if not x.may(id, a[0]):
					tell(id, "evict", [])
					return
				var was: String = s.zone
				s.zone = a[0]
				s.pos = a[1]
				_end_duel(id)
				for o: int in P:
					if o != id and P[o].here:
						tell(o, "zone", [id, s.zone])
				if was != s.zone:
					x.moved(id, was)
		"look":
			if a.size() == 3 and a[0] is Dictionary and a[1] is Dictionary and a[2] is String:
				s.look = a[0]
				s.eq = a[1]
				s.mount = a[2]
				var first: bool = not s.here
				s.here = true
				if first:
					for o: int in P:
						if o != id and P[o].here:
							tell(id, "info", [o, _info(o)])
							tell(id, "zone", [o, P[o].zone])
							tell(o, "note", ["%s has entered the realm." % s.nm])
					_guild_tell(s.guild)
					x.hello(id)
				_all_info(id)
		"all":
			if a.size() == 2 and a[0] in ROUND:
				for o: int in _round(id):
					tell(o, a[0], [id, a[1]], sure)
		"to":
			if a.size() == 3 and a[0] is Array and a[1] in PASS and a[0].size() <= 64:
				_pass(id, a, sure)
		"claim":
			if a.size() == 1 and a[0] is String:
				var o: int = claims.get(a[0], 0)
				if not x.may(id, a[0]):
					return
				if o == 0 or o == id:
					claims[a[0]] = id
					tell(id, "grant", [a[0], false])
				else:
					if not waits.has(a[0]):
						waits[a[0]] = []
					if id not in waits[a[0]]:
						waits[a[0]].append(id)
		"release":
			if a.size() == 1 and a[0] is String:
				_release(id, a[0])
		"save":
			_save(id, a)
		"leave":
			_save(id, a)
			_leave(id)
			_chars(id)
		"chat":
			_chat(id, a)
		"ask":
			if a.size() == 2:
				_ask(id, str(a[0]), int(a[1]))
		"ans":
			if a.size() == 2:
				_answer(id, str(a[0]), bool(a[1]))
		"unparty":
			_unparty(id)
		"who":
			var L: Array = []
			for o: int in P:
				if P[o].here:
					L.append({"id": o, "name": P[o].nm, "lv": P[o].lv, "guild": P[o].guild, "where": String(P[o].save.get("where", "")), "party": P[o].party, "friend": P[o].nm in s.a.friends})
			var fr: Array = []
			for f: String in s.a.friends:
				fr.append([f, _by_name(f) != 0])
			tell(id, "who", [L, fr])
		"friend":
			if a.size() == 2:
				var f := str(a[0])
				if a[1] and world.names.has(f.to_lower()) and f not in s.a.friends and f != s.nm and s.a.friends.size() < 100:
					s.a.friends.append(f)
					note(id, f + " is now on your friends list.")
				elif not a[1]:
					s.a.friends.erase(f)
				_keep(id)
		"pvp":
			if a.size() == 1:
				if not a[0] and Time.get_ticks_msec() < s.hot:
					note(id, "You were fighting a moment ago. Wait a minute first.")
				else:
					s.pvp = bool(a[0])
					_all_info(id)
					note(id, "Other players who also allow it can now fight you." if s.pvp else "Other players can no longer fight you.")
		"dlose":
			if s.duel != 0:
				var o: int = s.duel
				for q: int in _round(id) + [id]:
					note(q, "%s wins the duel against %s." % [P[o].nm, s.nm])
				_end_duel(id)
		"toff":
			_offer(id, a)
		"tok":
			_trade_ok(id, a)
		"tend":
			_end_trade(id, "The trade was called off.")
		"mlist":
			_market(id)
		"msell":
			_sell(id, a)
		"mbuy":
			_buy(id, a)
		"mback":
			_back(id, a)
		"gmake":
			_gmake(id, a)
		"gleave":
			if s.guild != "":
				var g: String = s.guild
				_unguild(s.nm, g)
				note(id, "You have left " + g + ".")
		"gkick":
			if a.size() == 1 and s.guild != "" and world.guilds[s.guild].lead == s.nm and str(a[0]) != s.nm:
				_unguild(str(a[0]), s.guild)
		"gput":
			_gput(id, a)
		"gtake":
			_gtake(id, a)
		_:
			x.msg(id, k, a)
func _round(id: int) -> Array:  # everybody near enough to see this player
	var L: Array = []
	var s: Dictionary = P[id]
	for o: int in P:
		if o != id and P[o].here and P[o].zone == s.zone and (s.zone != "out" or P[o].pos.distance_to(s.pos) < FAR):
			L.append(o)
	return L
func _pass(id: int, a: Array, sure: bool) -> void:
	var s: Dictionary = P[id]
	if a[1] in ["hit", "mhit"]:  # nobody hits harder than their level could
		if not a[2] is Array or a[2].size() < 5:
			return
		a[2][1] = clampf(float(a[2][1]), 0, 600.0 + s.lv * 150.0 if a[1] == "mhit" else 4000.0)
	for o: Variant in a[0]:
		if not o is int or not P.has(o) or not P[o].here or P[o].zone != s.zone:
			continue
		if a[1] == "raise" and x.inst.get(s.zone, {}).get("kind", "") == "pit":
			continue
		if a[1] == "hit" and int(a[2][3]) > 0:  # one player striking another
			if not x.hostile(id, o):
				continue
			a[2][1] = x.strike(id, o, a[2][1])
			s.hot = Time.get_ticks_msec() + 60000
			P[o].hot = s.hot
		tell(o, a[1], [id, a[2]], sure)
func _release(id: int, k: String) -> void:
	if waits.has(k):
		waits[k].erase(id)
	if claims.get(k, 0) != id:
		return
	if waits.has(k) and not waits[k].is_empty():
		claims[k] = waits[k].pop_front()
		tell(claims[k], "grant", [k, true])
	else:
		claims.erase(k)
		waits.erase(k)
func _info(o: int) -> Dictionary:
	var s: Dictionary = P[o]
	return {"name": s.nm, "look": s.look, "eq": s.eq, "mount": s.mount, "party": s.party, "guild": s.guild, "pvp": s.pvp, "duel": s.duel, "lv": s.lv}
func _all_info(id: int) -> void:
	for o: int in P:
		if P[o].here:
			tell(o, "info", [id, _info(id)])
# ---------- accounts and characters ----------
func _hello(id: int, a: Array) -> void:
	if a[0] != Wire.PROTO:
		tell(id, "nope", ["This server needs another version of the game. The server is version %s." % VERSION])
		return
	var ip: String = wire.peer.get_peer(id).get_remote_address()
	var f: Array = fails.get(ip, [0, 0])
	if f[0] >= 6 and Time.get_ticks_msec() < f[1]:
		tell(id, "nope", ["Too many wrong passwords. Wait a minute."])
		return
	var n := str(a[1]).strip_edges()
	if not _word(n, 3, 16, false):
		tell(id, "nope", ["An account name has 3 to 16 letters or numbers, no spaces."])
		return
	var v := _read(_apath(n))
	if a[3]:
		if not v.is_empty():
			tell(id, "nope", ["That account name is taken."])
			return
		var mk: Array = made.get(ip, []).filter(func(t: int) -> bool: return Time.get_ticks_msec() - t < 3600000)
		if mk.size() >= 10:
			tell(id, "nope", ["Too many new accounts from your address. Try again in an hour."])
			return
		made[ip] = mk + [Time.get_ticks_msec()]
		var salt := crypto.generate_random_bytes(16)
		v = {"name": n, "salt": salt, "hash": _hash(str(a[2]), salt), "chars": [], "friends": [], "news": [], "made": Time.get_datetime_string_from_system()}
		_write(_apath(n), v)
		say("New account: " + n)
	elif v.is_empty() or not crypto.constant_time_compare(v.hash, _hash(str(a[2]), v.salt)):
		fails[ip] = [f[0] + 1 if Time.get_ticks_msec() < f[1] else 1, Time.get_ticks_msec() + 60000]
		tell(id, "nope", ["Wrong account name or password."])
		return
	fails.erase(ip)
	for o: int in P.keys():
		if o != id and P[o].acc.to_lower() == n.to_lower():  # the same person coming back after a lost connection
			_leave(o)
			P[o].acc = ""
			_kick(o, "Your account signed in from somewhere else.")
			v = _read(_apath(n))
	P[id].acc = v.name
	P[id].a = v
	_chars(id)
func _word(t: String, lo: int, hi: int, space: bool) -> bool:
	if t.length() < lo or t.length() > hi:
		return false
	for c in t:
		if not (c >= "a" and c <= "z" or c >= "A" and c <= "Z" or c >= "0" and c <= "9" or space and c in [" ", "'", "-"]):
			return false
	return true
func _chars(id: int) -> void:
	var L: Array = []
	for c: Dictionary in P[id].a.chars:
		L.append({"name": c.name, "lv": c.lv, "race": c.race, "bg": c.bg, "where": c.get("where", "Harrow's Rest")})
	tell(id, "chars", [cfg.name, cfg.welcome, L, SLOTS])
	_show()
func _new(id: int, a: Array) -> void:
	var v: Variant = Wire.unpack(a[0]) if a.size() == 1 else null
	var s: Dictionary = P[id]
	if not v is Dictionary or not _shape(v) or v.lv != 1 or v.gold > 200 or v.inv.size() > 24 or s.a.chars.size() >= SLOTS:
		tell(id, "nope", ["That character could not be made."])
		return
	v.name = str(v.name).strip_edges()
	if not _word(v.name, 2, 22, true):
		tell(id, "nope", ["A character name has 2 to 22 letters."])
		return
	if world.names.has(v.name.to_lower()):
		tell(id, "nope", ["Somebody on this server already has that name."])
		return
	world.names[v.name.to_lower()] = s.acc
	v.time = world.time
	s.a.chars.append(v)
	_keep(id)
	_keep_world()
	say("%s made the character %s" % [s.acc, v.name])
	_enter(id, s.a.chars.size() - 1)
func _shape(v: Dictionary) -> bool:
	return v.get("name") is String and v.get("lv") is int and v.get("gold") is int and v.get("inv") is Array and v.get("equip") is Dictionary and v.get("uid") is int and v.get("q") is Dictionary and v.get("race") is String and v.get("bg") is String
func _enter(id: int, i: int) -> void:
	var s: Dictionary = P[id]
	s.ch = i
	s.save = s.a.chars[i]
	s.nm = s.save.name
	s.lv = s.save.lv
	s.saved = Time.get_ticks_msec()
	s.guild = _guild_of(s.nm)
	s.zone = "?"
	s.last = Time.get_ticks_msec() + 20000
	say("%s entered as %s, level %d" % [s.acc, s.nm, s.lv])
	tell(id, "enter", [id, Wire.pack(s.save), world.time])
	for t: String in s.a.get("news", []):
		note(id, t)
	s.a.news = []
	_show()
func _save(id: int, a: Array) -> bool:
	var s: Dictionary = P[id]
	if s.ch < 0:
		return false
	var v: Variant = Wire.unpack(a[-1]) if a.size() > 0 else null
	if not v is Dictionary or not _shape(v):
		return false
	var o: Dictionary = s.save
	var m: float = (Time.get_ticks_msec() - s.saved) / 60000.0 + 1.0
	if v.name != o.name or v.lv < o.lv or v.lv > o.lv + 8 + m * 6 or v.gold < 0 or v.gold > o.gold + 40000 + m * 40000 or v.inv.size() > 900:
		say("A save from %s was refused: level %d to %d, gold %d to %d" % [s.nm, o.lv, v.lv, o.gold, v.gold])
		note(id, "The server refused to save an impossible change to your character.")
		return false
	s.save = v
	s.saved = Time.get_ticks_msec()
	_keep(id)
	return true
# ---------- things that change hands: always worked out here, on the server's own copy ----------
func _has(sv: Dictionary, ref: Variant, n: int) -> Dictionary:
	if n < 1:
		return {}
	for i: Dictionary in sv.inv:
		if ref is int and i.get("uid", -1) == ref and not sv.equip.values().has(ref):
			return i.duplicate(true)
		if ref is String and i.get("id", "") == ref and i.c >= n and not ref.begins_with("q") and ref not in NOTRADE:
			return {"id": ref, "c": n}
	return {}
func _take(sv: Dictionary, ref: Variant, n: int) -> void:
	for i: Dictionary in sv.inv:
		if ref is int and i.get("uid", -1) == ref:
			sv.inv.erase(i)
			return
		if ref is String and i.get("id", "") == ref:
			i.c -= n
			if i.c <= 0:
				sv.inv.erase(i)
			return
func _give(sv: Dictionary, it: Dictionary) -> void:
	if it.has("id"):
		for i: Dictionary in sv.inv:
			if i.get("id", "") == it.id:
				i.c += it.c
				return
		sv.inv.append(it.duplicate(true))
		return
	it = it.duplicate(true)
	it.uid = sv.uid
	sv.uid += 1
	sv.inv.append(it)
func _offer(id: int, a: Array) -> void:  # gold, [[item, how many]...], save
	var s: Dictionary = P[id]
	if s.trade == 0 or a.size() != 3 or not a[0] is int or not a[1] is Array or not _save(id, a):
		return
	var t: Dictionary = trades[s.trade]
	var L: Array = []
	var had := {}
	for q: Variant in a[1]:
		if q is Array and q.size() == 2 and q[1] is int and not had.has(q[0]) and L.size() < 12:
			had[q[0]] = 1
			var it := _has(s.save, q[0], q[1])
			if not it.is_empty():
				L.append([q[0], q[1], it])
	t.off[id] = {"gold": clampi(a[0], 0, s.save.gold), "items": L}
	t.ok = {}
	_show_trade(s.trade)
func _show_trade(k: int) -> void:
	var t: Dictionary = trades[k]
	for i in 2:
		var me: int = t.who[i]
		var o: int = t.who[1 - i]
		tell(me, "trade", [{"with": P[o].nm, "mine": t.off[me], "theirs": t.off[o], "ok": t.ok.has(me), "ok2": t.ok.has(o)}])
func _trade_ok(id: int, a: Array) -> void:
	var s: Dictionary = P[id]
	if s.trade == 0 or not _save(id, a):
		return
	var t: Dictionary = trades[s.trade]
	t.ok[id] = true
	if t.ok.size() < 2:
		_show_trade(s.trade)
		return
	for me: int in t.who:  # both still have what they offered?
		var good: bool = P[me].save.gold >= t.off[me].gold
		for q: Array in t.off[me].items:
			good = good and _has(P[me].save, q[0], q[1]).hash() == q[2].hash()
		if not good:
			_end_trade(id, "Something in the trade has changed, so nothing was exchanged.")
			return
	var ops := {t.who[0]: [], t.who[1]: []}
	for i in 2:
		var me: int = t.who[i]
		var o: int = t.who[1 - i]
		var g: int = t.off[me].gold
		P[me].save.gold -= g
		P[o].save.gold += g
		ops[me].append(["gold", -g])
		ops[o].append(["gold", g])
		for q: Array in t.off[me].items:
			_take(P[me].save, q[0], q[1])
			ops[me].append(["take", q[0], q[1]])
	for i in 2:
		for q: Array in t.off[t.who[i]].items:
			_give(P[t.who[1 - i]].save, q[2])
			ops[t.who[1 - i]].append(["give", q[2]])
	for me: int in t.who:
		_keep(me)
		P[me].trade = 0
		tell(me, "trade", [{}])
		tell(me, "ops", [ops[me], "The trade is done."])
	say("%s and %s traded" % [P[t.who[0]].nm, P[t.who[1]].nm])
	trades.erase(trades.find_key(t))
func _end_trade(id: int, why: String) -> void:
	var k: int = P[id].trade
	if k == 0:
		return
	for me: int in trades[k].who:
		P[me].trade = 0
		tell(me, "trade", [{}])
		note(me, why)
	trades.erase(k)
func _market(id: int) -> void:
	var L: Array = []
	for m: Dictionary in world.market:
		L.append({"id": m.id, "who": m.who, "item": m.item, "price": m.price})
	tell(id, "market", [L])
func _sell(id: int, a: Array) -> void:  # item, how many, price, save
	var s: Dictionary = P[id]
	if a.size() != 4 or not a[1] is int or not a[2] is int or a[2] < 1 or a[2] > 1000000 or not _save(id, a):
		return
	var n := 0
	for m: Dictionary in world.market:
		n += int(m.who == s.nm)
	var it := _has(s.save, a[0], a[1])
	if it.is_empty() or n >= 12:
		note(id, "You can only have 12 things for sale at once." if n >= 12 else "That cannot be sold.")
		return
	_take(s.save, a[0], a[1])
	world.market.append({"id": world.nid, "who": s.nm, "acc": s.acc, "item": it, "price": a[2]})
	world.nid += 1
	_keep(id)
	_keep_world()
	tell(id, "ops", [[["take", a[0], a[1]]], "It is up for sale. You will be paid as soon as somebody buys it."])
	_market(id)
func _buy(id: int, a: Array) -> void:
	var s: Dictionary = P[id]
	if a.size() != 2 or not _save(id, a):
		return
	for m: Dictionary in world.market:
		if m.id != a[0]:
			continue
		if m.who == s.nm:
			return
		if s.save.gold < m.price:
			note(id, "You do not have enough gold.")
			return
		world.market.erase(m)
		s.save.gold -= m.price
		_give(s.save, m.item)
		_keep(id)
		var pay := maxi(1, int(m.price * 0.95))
		var t := "Your goods sold at the market for %d gold, after the market's twentieth." % pay
		var o := _by_name(m.who)
		if o != 0:
			P[o].save.gold += pay
			_keep(o)
			tell(o, "ops", [[["gold", pay]], t])
		else:
			var on := 0  # the account may be signed in without being in the world
			for q: int in P:
				if P[q].acc == m.acc:
					on = q
			var v: Dictionary = P[on].a if on != 0 else _read(_apath(m.acc))
			for c: Dictionary in v.get("chars", []):
				if c.name == m.who:
					c.gold += pay
					v.news.append(t)
			if not v.is_empty():
				_write(_apath(m.acc), v)
		_keep_world()
		tell(id, "ops", [[["gold", -m.price], ["give", m.item]], "Bought."])
		_market(id)
		return
	note(id, "Somebody else was quicker.")
	_market(id)
func _back(id: int, a: Array) -> void:
	if a.size() != 2 or not _save(id, a):
		return
	for m: Dictionary in world.market:
		if m.id == a[0] and m.who == P[id].nm:
			world.market.erase(m)
			_give(P[id].save, m.item)
			_keep(id)
			_keep_world()
			tell(id, "ops", [[["give", m.item]], "Taken back from the market."])
			_market(id)
			return
# ---------- people ----------
func _by_name(n: String) -> int:
	for o: int in P:
		if P[o].here and P[o].nm.to_lower() == n.to_lower():
			return o
	return 0
func _chat(id: int, a: Array) -> void:
	var s: Dictionary = P[id]
	if a.size() != 3:
		return
	var t := str(a[1]).strip_edges().left(180).replace("\n", " ")
	var now := Time.get_ticks_msec() / 1000.0
	s.chat = maxf(s.chat, now - 6)
	if t == "":
		return
	if s.chat > now:
		note(id, "You are talking too fast.")
		return
	s.chat += 1.2
	match str(a[0]):
		"say":
			for o: int in _round(id):
				if P[o].pos.distance_to(s.pos) < 45:
					tell(o, "chat", ["say", id, s.nm, t])
		"all":
			for o: int in P:
				if o != id:
					tell(o, "chat", ["all", id, s.nm, t])
		"party":
			if s.party != 0:
				for o: int in parties[s.party].mem:
					if o != id:
						tell(o, "chat", ["party", id, s.nm, t])
		"guild":
			for o: int in P:
				if o != id and s.guild != "" and P[o].guild == s.guild:
					tell(o, "chat", ["guild", id, s.nm, t])
		"tell":
			var o := _by_name(str(a[2]))
			if o == 0:
				note(id, "%s is not here." % str(a[2]))
			else:
				tell(o, "chat", ["tell", id, s.nm, t])
func _ask(id: int, k: String, o: int) -> void:
	if o == id or not P.has(o) or not P[o].here:
		note(id, "They are no longer here.")
		return
	var s: Dictionary = P[id]
	var t: Dictionary = P[o]
	match k:
		"party":
			if t.party != 0:
				note(id, t.nm + " is already in a party.")
				return
			if s.party != 0 and parties[s.party].mem.size() >= PARTY:
				note(id, "Your party is full.")
				return
		"guild":
			if s.guild == "" or t.guild != "":
				note(id, "They already belong to a guild." if s.guild != "" else "You have no guild.")
				return
		"trade", "duel":
			if t.zone != s.zone or t.pos.distance_to(s.pos) > 20:
				note(id, "Stand closer to them.")
				return
			if s[k] != 0 or t[k] != 0:
				note(id, "Not right now.")
				return
		_:
			return
	t.asks[k] = id
	tell(o, "ask", [k, id, s.nm, s.guild])
	note(id, "Asked %s." % t.nm)
func _answer(id: int, k: String, yes: bool) -> void:
	var s: Dictionary = P[id]
	if k == "ready":
		x.ready(id, yes)
		return
	if k == "war":
		x.war_yes(id, world.guilds.get(s.guild, {}).get("asked", ""), yes)
		return
	var o: int = s.asks.get(k, 0)
	s.asks.erase(k)
	if not P.has(o) or not P[o].here:
		return
	if not yes:
		note(o, s.nm + " said no.")
		return
	match k:
		"party":
			if s.party != 0:
				return
			var q: int = P[o].party
			if q == 0:
				q = world.nid
				world.nid += 1
				parties[q] = {"lead": o, "mem": [o]}
				P[o].party = q
				_all_info(o)
			if parties[q].mem.size() >= PARTY:
				note(id, "That party is full.")
				return
			parties[q].mem.append(id)
			s.party = q
			_all_info(id)
			for m: int in parties[q].mem:
				note(m, s.nm + " joined the party.")
			_party_tell(q)
		"guild":
			if s.guild != "" or P[o].guild == "":
				return
			s.guild = P[o].guild
			world.guilds[s.guild].mem.append(s.nm)
			_keep_world()
			_all_info(id)
			_guild_tell(s.guild)
			note(id, "You are now of " + s.guild + ".")
			note(o, s.nm + " joined the guild.")
		"trade":
			if s.trade != 0 or P[o].trade != 0:
				return
			var q: int = world.nid
			world.nid += 1
			trades[q] = {"who": [o, id], "off": {o: {"gold": 0, "items": []}, id: {"gold": 0, "items": []}}, "ok": {}}
			s.trade = q
			P[o].trade = q
			_show_trade(q)
		"duel":
			if s.duel != 0 or P[o].duel != 0:
				return
			s.duel = o
			P[o].duel = id
			_all_info(id)
			_all_info(o)
			tell(id, "duel", [o])
			tell(o, "duel", [id])
func _end_duel(id: int) -> void:
	var o: int = P[id].duel
	if o == 0:
		return
	for q: int in [id, o]:
		if P.has(q):
			P[q].duel = 0
			_all_info(q)
			tell(q, "duel", [0])
func _party_tell(q: int) -> void:
	var L: Array = []
	for m: int in parties[q].mem:
		L.append([m, P[m].nm])
	for m: int in parties[q].mem:
		tell(m, "party", [L])
func _unparty(id: int) -> void:
	var q: int = P[id].party
	if q == 0:
		return
	P[id].party = 0
	parties[q].mem.erase(id)
	tell(id, "party", [[]])
	_all_info(id)
	for m: int in parties[q].mem:
		note(m, P[id].nm + " left the party.")
	if parties[q].mem.size() < 2:
		for m: int in parties[q].mem:
			P[m].party = 0
			tell(m, "party", [[]])
			_all_info(m)
		parties.erase(q)
	else:
		_party_tell(q)
# ---------- guilds ----------
func _guild_of(n: String) -> String:
	for g: String in world.guilds:
		if n in world.guilds[g].mem:
			return g
	return ""
func _guild_tell(g: String) -> void:
	if g == "" or not world.guilds.has(g):
		return
	var v := x.g(g)
	var L: Array = []
	for n: String in v.mem:
		L.append([n, _by_name(n) != 0])
	for o: int in P:
		if P[o].guild == g and P[o].ch >= 0:
			tell(o, "guild", [{"name": g, "lead": v.lead, "mem": L, "chest": v.chest, "gold": v.gold, "hall": v.hall, "ups": v.ups, "col": v.col, "trophies": v.trophies, "wins": v.wins, "losses": v.losses, "all": world.guilds.keys()}])
func _gmake(id: int, a: Array) -> void:
	var s: Dictionary = P[id]
	if a.size() != 2 or s.guild != "" or not _save(id, a):
		return
	var n := str(a[0]).strip_edges()
	if not _word(n, 3, 24, true):
		note(id, "A guild name has 3 to 24 letters.")
		return
	for g: String in world.guilds:
		if g.to_lower() == n.to_lower():
			note(id, "There is already a guild with that name.")
			return
	if s.save.gold < 500:
		note(id, "Founding a guild costs 500 gold.")
		return
	s.save.gold -= 500
	world.guilds[n] = {"lead": s.nm, "mem": [s.nm], "chest": []}
	s.guild = n
	_keep(id)
	_keep_world()
	tell(id, "ops", [[["gold", -500]], "You have founded " + n + "."])
	_all_info(id)
	_guild_tell(n)
	say("%s founded the guild %s" % [s.nm, n])
func _unguild(n: String, g: String) -> void:
	var v: Dictionary = world.guilds[g]
	v.mem.erase(n)
	var o := _by_name(n)
	if o != 0:
		P[o].guild = ""
		tell(o, "guild", [{}])
		_all_info(o)
	if v.mem.is_empty():
		x.gone_guild(g)
		world.guilds.erase(g)
	else:
		if v.lead == n:
			v.lead = v.mem[0]
		_guild_tell(g)
	_keep_world()
func _gput(id: int, a: Array) -> void:
	var s: Dictionary = P[id]
	if a.size() != 3 or not a[1] is int or s.guild == "" or not _save(id, a):
		return
	var c: Array = world.guilds[s.guild].chest
	var it := _has(s.save, a[0], a[1])
	var most := 250 if "vault" in x.g(s.guild).ups else 100
	if it.is_empty() or c.size() >= most:
		note(id, "The guild chest is full." if c.size() >= most else "That cannot go in the chest.")
		return
	_take(s.save, a[0], a[1])
	c.append(it)
	_keep(id)
	_keep_world()
	tell(id, "ops", [[["take", a[0], a[1]]], "Placed in the guild chest."])
	_guild_tell(s.guild)
func _gtake(id: int, a: Array) -> void:  # which, its fingerprint (someone else may have moved things), save
	var s: Dictionary = P[id]
	if a.size() != 3 or not a[0] is int or s.guild == "" or not _save(id, a):
		return
	var c: Array = world.guilds[s.guild].chest
	if a[0] < 0 or a[0] >= c.size() or c[a[0]].hash() != a[1]:
		_guild_tell(s.guild)
		return
	var it: Dictionary = c.pop_at(a[0])
	_give(s.save, it)
	_keep(id)
	_keep_world()
	tell(id, "ops", [[["give", it]], "Taken from the guild chest."])
	_guild_tell(s.guild)
# ---------- the window ----------
func _window() -> void:
	get_window().title = "Drakvarn Server"
	OS.low_processor_usage_mode = true
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.09, 0.07, 0.06)
	bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(bg)
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for k: String in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + k, 18)
	add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	m.add_child(v)
	var t := Label.new()
	t.text = "DRAKVARN SERVER  " + VERSION
	t.add_theme_font_size_override("font_size", 26)
	t.add_theme_color_override("font_color", Color(0.86, 0.68, 0.34))
	v.add_child(t)
	var ad: Array = []
	for i in IP.get_local_addresses():
		if i.begins_with("192.168.") or i.begins_with("10.") or (i.begins_with("172.") and int(i.get_slice(".", 1)) in range(16, 32)):
			ad.append(i)
	var h := Label.new()
	h.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	h.text = "Keep this window open while people play. Closing it saves everyone and stops the server.\n\nPlaying on this computer:  127.0.0.1\nSomeone in the same house:  %s\nPort:  %d" % ["  or  ".join(ad) if not ad.is_empty() else "(no home network found)", cfg.port]
	v.add_child(h)
	who_box = Label.new()
	who_box.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	who_box.add_theme_color_override("font_color", Color(0.6, 0.85, 0.55))
	v.add_child(who_box)
	log_box = RichTextLabel.new()
	log_box.scroll_following = true
	log_box.selection_enabled = true
	log_box.size_flags_vertical = SIZE_EXPAND_FILL
	log_box.add_theme_font_size_override("normal_font_size", 14)
	v.add_child(log_box)
	var b := Button.new()
	b.text = "Save everyone and stop the server"
	b.pressed.connect(stop)
	v.add_child(b)
	_show()
func _show() -> void:
	if not who_box:
		return
	var L: Array = []
	for id: int in P:
		if P[id].ch >= 0:
			L.append("%s (level %d)" % [P[id].nm, P[id].lv])
	who_box.text = "Playing now: " + (", ".join(L) if not L.is_empty() else "nobody")
