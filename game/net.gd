class_name Net extends Node
# Playing online. The server keeps accounts, characters, time and everything that changes hands.
# Creatures are run by the game of one player in each area and copied to the others; that game decides their health and death.
var wire := Wire.new()
var id := 0
var info := {}
var zones := {}
var rem := {}
var own := {}
var pup := {}
var known := {}
var areas := {}
var zone := ""
var nn := 1
var tick := 0
var st_t := 0.0
var mob_t := 0.0
var need_t := 5.0
var miss := {}
var wanted := {}
var party: Array = []
var pp := {}
var guild := {}
var trade := {}
var market: Array = []
var who: Array = []
var friends: Array = []
var lines: Array = []
var asks: Array = []
var duel := 0
var signed := false
var leaving := false
var chars: Array = []
var srv_name := ""
var srv_say := ""
var slots := 4
var ping_t := 0.0
func _ready() -> void:
	G.net = self
	process_mode = PROCESS_MODE_ALWAYS
	get_tree().root.add_child.call_deferred(wire)
	wire.msg.connect(_msg)
	multiplayer.server_disconnected.connect(func() -> void: _lost("The connection to the server was lost."))
	get_tree().auto_accept_quit = false
func _notification(w: int) -> void:
	if w == NOTIFICATION_WM_CLOSE_REQUEST:
		if G.on and G.game.playing:
			G.game.save("auto")
			await get_tree().create_timer(0.35).timeout
		wire.drop()
		get_tree().quit()
# ---------- signing in and out ----------
func sign_in(addr: String, port: int, nm: String, pw: String, make: bool) -> void:
	wire.drop()
	signed = false
	if wire.join(addr, port) != OK:
		G.ui.nope("That address does not look right.")
		return
	var t := 0.0
	while not wire.up() and t < 8.0:
		await get_tree().process_frame
		t += get_process_delta_time()
		if wire.peer == null or wire.peer.get_connection_status() == MultiplayerPeer.CONNECTION_DISCONNECTED:
			break
	if not wire.up():
		wire.drop()
		G.ui.nope("No server answered there. Is it running, and is the address right?")
		return
	id = multiplayer.get_unique_id()
	send("hello", [Wire.PROTO, nm, ("ashen:" + nm.to_lower() + ":" + pw).sha256_text(), make])
func sign_out() -> void:
	signed = false
	G.on = false
	wire.drop()
func send(k: String, a: Array, sure := true) -> void:
	wire.send(1, k, a, sure)
func _lost(why: String) -> void:
	if not signed and wire.peer == null:
		return
	var was := G.on
	sign_out()
	if was:
		G.ui.close()
		G.game.to_menu()
	G.ui.join_menu()
	G.ui.nope(why)
func leave() -> void:  # back to the list of characters
	send("leave", [bytes()])
	G.on = false
	G.game.to_menu()
func bytes() -> PackedByteArray:
	G.game.stamp()
	return Wire.pack(G.s)
func reset() -> void:  # the world is being taken down
	for k: String in areas:
		send("release", [k])
	for d: Dictionary in [rem, own, pup, known, areas, miss, wanted]:
		d.clear()
	zone = ""
	for k: int in G.world.sites:
		G.world.sites[k].mine = false
# ---------- who is who ----------
func pid_of(a: Variant) -> int:  # the player behind an actor: themselves, or whoever leads that companion
	if not is_instance_valid(a):
		return 0
	if a == G.player:
		return id
	if a is Remote:
		return a.pid
	if a is Mob and a.team == "player":
		return a.boss_pid if a.remote else id
	return 0
func ref(a: Variant) -> int:
	if not is_instance_valid(a):
		return 0
	return -a.nid if a is Mob else pid_of(a)
func act(r: int) -> Actor:
	var a: Variant = null
	if r == id:
		a = G.player
	elif r > 0:
		a = rem.get(r)
	elif r < 0:
		a = own.get(-r, pup.get(-r))
	return a if is_instance_valid(a) else null
func hostile(a: int, b: int) -> bool:
	var x: Dictionary = info.get(a, {})
	var y: Dictionary = info.get(b, {})
	if x.is_empty() or y.is_empty():
		return false
	return G.deeds.hostile(a, b)
func near(p: Vector3) -> float:  # how far the closest other player is
	var d := 1e9
	for r: Variant in rem.values():
		if is_instance_valid(r):
			d = minf(d, (r as Remote).to.distance_to(p))
	return d
func lead() -> bool:  # of the players standing together, one looks after what roams between the towns
	for p: int in rem:
		if p < id and is_instance_valid(rem[p]) and rem[p].to.distance_to(G.player.global_position) < 150:
			return false
	return true
func credit(m: Mob, from: Actor) -> Array:
	var c: Array = m.hitters.keys()
	var k := pid_of(from)
	if k != 0 and k not in c:
		c.append(k)
	if m.npc.has("role"):
		return [k] if k != 0 else []
	for p: int in rem.keys() + [id]:  # party members close by share in it
		var a := act(p)
		if p in c or a == null or (not G.inside and a.global_position.distance_to(m.global_position) > 120):
			continue
		for q: int in c.duplicate():
			if info.get(p, {}).get("party", 0) != 0 and info[p].party == info.get(q, {}).get("party", 0):
				c.append(p)
				break
	return c
# ---------- frame ----------
func _process(dt: float) -> void:
	for l: Array in lines:
		l[2] -= dt
	for q: Array in asks:
		q[4] -= dt
	asks = asks.filter(func(q: Array) -> bool: return q[4] > 0)
	if not G.on or not G.game.playing or not is_instance_valid(G.player):
		return
	var z := G.inside.key if G.inside else "out"
	if z != zone:
		_moved(z)
	if G.game.loading:
		return
	st_t -= dt
	if st_t <= 0:
		st_t = 0.066
		_say_me()
	mob_t -= dt
	if mob_t <= 0:
		mob_t = 0.1
		_stream()
	need_t -= dt
	if need_t <= 0:
		need_t = 2
		_need()
	if not G.ui.open_win and not asks.is_empty():
		for y: bool in [true, false]:
			if Input.is_action_just_pressed("yes" if y else "no"):
				send("ans", [asks[0][0], y])
				asks.pop_front()
				break
func _moved(z: String) -> void:  # through a door: other place, other people
	zone = z
	for d: Dictionary in [rem, pup]:
		for k: int in d:
			if is_instance_valid(d[k]):
				d[k].queue_free()
		d.clear()
	known.clear()
	for k: String in areas.keys():
		if k != z and (z != "out" or not k.begins_with("@")):
			send("release", [k])
			areas.erase(k)
	if z != "out":
		for k: int in G.world.sites:
			G.world.sites[k].mine = false
	send("zone", [z, G.player.global_position])
func look() -> void:
	if G.on and is_instance_valid(G.player) and G.player.rig:
		send("look", [G.player.rig.look, G.player.rig.eq, G.player.mkind])
func _say_me() -> void:
	var p := G.player
	var r := p.rig
	var f := int(r.combat) | int(p.blocking) << 1 | int(p.sneak) << 2 | int(p.air) << 3 | int(p.swim) << 4 | int(p.dead) << 5 | int(p.fly or p.soar) << 6 | int(p.fx.has("invis")) << 7 | int(p.fx.has("frozen")) << 9
	send("st", [p.global_position, p.rotation.y, p.velocity, f, p.draw, rad_to_deg(p.pitch), p.hp, p.mhp, G.s.lv, p.noise()], false)
func ev(k: String, a: Array) -> void:  # something I did that others should see
	if G.on:
		send("all", [k, a])
func claim(k: String) -> void:
	areas[k] = 1
	send("claim", [k])
func release(k: String) -> void:
	if areas.has(k):
		areas.erase(k)
		send("release", [k])
# ---------- creatures: mine go out, theirs come in ----------
func _stream() -> void:
	tick += 1
	for a in G.actors:
		if a is Mob and not a.remote and a.nid == 0 and a.team != "omen" and not a.is_queued_for_deletion():
			a.nid = id * 100000 + nn
			nn += 1
			if a.area == "":
				a.area = "w"
			own[a.nid] = a
	for n: int in own.keys():
		if not is_instance_valid(own[n]) or own[n].is_queued_for_deletion():
			own.erase(n)
			for p: int in known:
				if known[p].erase(n):
					send("to", [[p], "mgone", [n]])
	for n: int in pup.keys():
		if not is_instance_valid(pup[n]):
			pup.erase(n)
	if rem.is_empty():
		return
	var sts := {}
	for n: int in own:
		var m: Mob = own[n]
		var r := m.rig
		var f := int(r.combat) | int(r.block) << 1 | int(r.sit) << 2 | int(r.talk) << 3 | int(r.work) << 4 | int(m.fly > 1.5) << 5 | int(m.gone) << 6 | int(m.fx.has("frozen")) << 7 | int(m.alert > 0) << 8
		var a := [n, m.global_position.snappedf(0.01), snappedf(m.rotation.y, 0.01), snappedf(r.speed, 0.1), f, snappedf(m.hp, 0.1), ref(m.foe), int(r.aim)]
		var h := a.hash()
		if h != m.sent or (tick + n) % 15 == 0:
			m.sent = h
			sts[n] = a
	for p: int in rem.keys():
		var o: Remote = rem[p]
		if not is_instance_valid(o):
			rem.erase(p)
			known.erase(p)
			continue
		if o.age > 6:
			o.queue_free()
			rem.erase(p)
			known.erase(p)
			continue
		if not known.has(p):
			known[p] = {}
		var kn: Dictionary = known[p]
		var left := 6
		var L: Array = []
		for n: int in own:
			var m: Mob = own[n]
			var d := 0.0 if G.inside else m.global_position.distance_to(o.to)
			var far := 260.0 if m.area.begins_with("@") and m.npc.has("role") else 0.0  # a city is wide, and all of its people belong to it
			if not kn.has(n):
				if left > 0 and d < 190 + far and not m.dead:
					left -= 1
					kn[n] = 1
					send("to", [[p], "mspawn", [_pack(m)]])
			elif d > 240 + far:
				kn.erase(n)
				send("to", [[p], "mgone", [n]])
			elif sts.has(n) and not m.dead and (d < 80 or (tick + n) % (3 if d < 190 else 9) == 0 or m.boss != ""):
				L.append(sts[n])
				if L.size() >= 9:
					send("to", [[p], "mst", L], false)
					L = []
		if not L.is_empty():
			send("to", [[p], "mst", L], false)
func _pack(m: Mob) -> PackedByteArray:
	var v := {"n": m.nid, "i": m.id, "lv": m.lv, "p": m.global_position, "y": m.rotation.y, "look": m.rig.look, "eq": m.rig.eq, "nm": m.nm, "hp": m.hp, "mhp": m.mhp, "npc": m.npc, "ar": m.area, "team": m.team, "home": m.home, "arm": m.armor, "ph": m.phase, "pid": pid_of(m), "ally": not m.ally.is_empty(), "wp": m.weapon}
	if m.cdef:
		v.def = m.d
	for k: String in ["site", "champ", "quest", "summon", "wave", "guard"]:
		if m.has_meta(k):
			v["m_" + k] = m.get_meta(k)
	return Wire.pack(v)
func _spawn(from: int, b: Variant) -> void:
	var v: Variant = Wire.unpack(b)
	if not v is Dictionary or own.has(v.n) or G.game.loading:
		return
	if pup.has(v.n) and is_instance_valid(pup[v.n]):
		pup[v.n].owner_pid = from
		return
	if not v.has("def") and not v.i.begins_with("boss:") and not Mobs.M.has(v.i):
		return
	var o := {"look": v.look, "eq": v.eq, "exact": true}
	if v.has("def"):
		o.def = v.def
	var m := Mob.make(v.i, v.lv, v.p, o)
	m.remote = true
	m.owner_pid = from
	m.nid = v.n
	m.area = v.ar
	m.nm = v.nm
	m.mhp = v.mhp
	m.hp = v.hp
	m.npc = v.npc
	m.team = v.team
	m.home = v.home
	m.armor = v.arm
	m.phase = v.ph
	m.weapon = v.wp
	m.boss_pid = v.pid
	m.rotation.y = v.y
	m.to = v.p
	m.to_y = v.y
	if v.ally:
		m.ally = {"theirs": true}
	for k: String in ["site", "champ", "quest", "summon", "wave", "guard"]:
		if v.has("m_" + k):
			m.set_meta(k, v["m_" + k])
	pup[v.n] = m
	G.game.add_child(m)
func _mine(m: Mob) -> void:  # from now on this creature is run here
	if not is_instance_valid(m) or not m.remote:
		return
	pup.erase(m.nid)
	own[m.nid] = m
	m.remote = false
	m.owner_pid = 0
	m.pend = {}
	m.goal = Vector3.INF
	if m.area == "w" and not G.inside:
		G.game.wilds.append(m)
func mev(m: Mob, k: String, a: Array) -> void:
	if not G.on or m.remote or m.nid == 0:
		return
	var L: Array = []
	for p: int in known:
		if known[p].has(m.nid):
			L.append(p)
	if not L.is_empty():
		send("to", [L, "mev", [m.nid, k, a]])
func mset(m: Actor, k: String, v: Variant) -> void:
	if m is Mob:
		send("to", [[m.owner_pid], "mset", [m.nid, k, v]])
func hit(t: Actor, d: float, type: String, from: Actor, o: Dictionary) -> float:  # striking something that lives in another player's game
	if from == null or from.remote:
		return 0.0
	var q := {}
	for k: String in ["crit", "heavy", "knock", "pierce", "nob", "quiet", "proj", "weapon"]:
		if o.has(k):
			q[k] = o[k]
	var r := pid_of(from)
	if r == 0 or (from is Mob and t is Mob):
		r = ref(from)
	if t is Remote:
		send("to", [[t.pid], "hit", [0, d, type, r, q]])
	else:
		send("to", [[t.owner_pid], "mhit", [t.nid, d, type, r, q]])
		if from == G.player or from.keep:
			Fx.number(t.mid() + Vector3(0, t.tall * 0.35, 0), str(int(ceilf(d))), Color(1, 0.95, 0.85), o.get("crit", false))
	t.rig.hurt = 1.0
	if not o.get("quiet", false):
		t.glow_t = 0.12
		t.glow_c = Color(1, 0.5, 0.4, 0.6)
	if type == "phys":
		Fx.burst(t.mid(), t.look_blood(), 9, 3.5, 0.07, 0.6, -10, false)
	return d
func stat(t: Actor, n: String, tm: float, v: float) -> void:
	if t is Remote:
		send("to", [[t.pid], "stat", [0, n, tm, v]])
	else:
		send("to", [[t.owner_pid], "stat", [t.nid, n, tm, v]])
func heal(t: Actor, v: float) -> void:
	send("to", [[t.pid if t is Remote else t.owner_pid], "heal", [0 if t is Remote else t.nid, v]])
func give_away(m: Mob) -> bool:  # it has strayed from me but someone else is near
	for p: int in rem:
		if is_instance_valid(rem[p]) and rem[p].to.distance_to(m.global_position) < 140 and known.get(p, {}).has(m.nid):
			send("to", [[p], "give", [m.nid]])
			for q: int in known:
				known[q].erase(m.nid)
			own.erase(m.nid)
			m.queue_free()
			return true
	return false
# ---------- what the server and the others send ----------
func _msg(from: int, k: String, a: Array, _sure: bool) -> void:
	if from != 1:
		return
	match k:
		"nope":
			G.ui.nope(a[0])
		"chars":
			signed = true
			srv_name = a[0]
			srv_say = a[1]
			chars = a[2]
			slots = a[3]
			G.ui.chars_menu()
		"enter":
			_enter(a)
		"out", "bye":
			if k == "bye" and G.on:
				G.game.save("auto")
				await get_tree().create_timer(0.4).timeout
			_lost(a[0])
	if not G.on:
		return
	match k:
		"clock":
			G.s.time = a[0]
		"note":
			G.say(a[0], Color(0.75, 0.88, 1))
			line(a[0], Color(0.75, 0.88, 1))
		"info":
			var had: Dictionary = info.get(a[0], {})
			info[a[0]] = a[1]
			var r: Variant = rem.get(a[0])
			if is_instance_valid(r):
				if had.get("look") != a[1].look or had.get("eq") != a[1].eq or had.get("mount") != a[1].mount:
					r.dress(a[1])
				else:
					r.inf = a[1]
		"zone":
			zones[a[0]] = a[1]
			if a[1] != zone:
				_unsee(a[0])
		"gone":
			_unsee(a[0])
			info.erase(a[0])
			zones.erase(a[0])
			for m: Variant in pup.values():
				if is_instance_valid(m) and m.owner_pid == a[0]:
					if m.area == "a" or (m.area == "w" and m.has_meta("summon")):
						m.queue_free()
					elif m.area == "w" and lead():
						_mine(m)
		"st":
			if zones.get(a[0], "") != zone or not info.has(a[0]) or G.game.loading or a[1].size() < 10:
				return
			var r: Variant = rem.get(a[0])
			if is_instance_valid(r):
				r.state(a[1])
			else:
				r = Remote.new()
				r.setup(a[0], info[a[0]], a[1])
				rem[a[0]] = r
				G.game.add_child(r)
		"act":
			var r := act(a[0])
			if r is Remote:
				r.act(str(a[1][0]), float(a[1][1]))
		"cast":
			var r := act(a[0])
			if r is Remote and Magic.S.has(a[1][0]):
				Magic.cast(r, a[1][0], a[1][1], 1.0, true)
		"shot":
			var r := act(a[0])
			if r is Remote:
				var o := {"d": 0.0, "el": a[1][2], "c": a[1][3]}
				if a[1][4]:
					o.mesh = Gear.arrow()
					o.g = 9.8
					G.sfx("bow", r.mid())
				Magic.shoot(r, a[1][0], a[1][1], o)
		"grant":
			_grant(a[0], a[1])
		"lost":
			if a[0] == G.deeds.host:
				G.deeds.host = ""
			for n: int in own.keys():
				if is_instance_valid(own[n]) and own[n].area == a[0]:
					own[n].queue_free()
					own.erase(n)
					for p: int in known:
						known[p].erase(n)
		"mspawn":
			if zones.get(a[0], "") == zone:
				_spawn(a[0], a[1][0])
		"mst":
			for q: Array in a[1]:
				var m: Variant = pup.get(q[0])
				if is_instance_valid(m):
					m.owner_pid = a[0]
					m.told(q)
				elif not own.has(q[0]) and zones.get(a[0], "") == zone and Time.get_ticks_msec() > wanted.get(q[0], 0):  # we missed its introduction
					wanted[q[0]] = Time.get_ticks_msec() + 2000
					send("to", [[a[0]], "want", [q[0]]])
		"want":
			if known.has(a[0]):
				known[a[0]].erase(a[1][0])
		"mev":
			var m: Variant = pup.get(a[1][0])
			if is_instance_valid(m):
				m.event(a[1][1], a[1][2])
		"mgone":
			var m: Variant = pup.get(a[1][0])
			if is_instance_valid(m) and not m.dead and m.owner_pid == a[0]:
				m.queue_free()
				pup.erase(a[1][0])
		"give":
			if pup.has(a[1][0]):
				_mine(pup[a[1][0]])
		"mhit":
			var m: Variant = own.get(a[1][0])
			if is_instance_valid(m):
				var o: Dictionary = a[1][4]
				o.net = 1
				if not m.dead and pid_of(rem.get(a[0])) != 0:
					m.hitters[a[0]] = 1
				m.take(a[1][1], a[1][2], act(a[1][3]), o)
		"hit":
			var o: Dictionary = a[1][4]
			o.net = 1
			G.player.take(a[1][1], a[1][2], act(a[1][3]), o)
		"stat", "heal", "mset":
			var t: Variant = G.player if a[1][0] == 0 else own.get(a[1][0])
			if not is_instance_valid(t) or t.dead:
				return
			if k == "stat":
				t.status(str(a[1][1]), float(a[1][2]), float(a[1][3]), act(a[0]))
			elif k == "heal":
				t.heal(float(a[1][1]))
			elif t is Mob:
				match a[1][1]:
					"stag":
						t.stagger(float(a[1][2]))
					"knock":
						t.knock += a[1][2]
					"pos":
						t.global_position = a[1][2]
		"raise":
			G.game.helped(info.get(a[0], {}).get("name", "Someone"))
		"chat":
			var c: Color = {"say": Color(0.95, 0.92, 0.84), "all": Color(0.95, 0.8, 0.5), "party": Color(0.55, 0.8, 1), "guild": Color(0.55, 0.9, 0.55), "tell": Color(1, 0.65, 0.9)}[a[0]]
			line("%s%s: %s" % [{"say": "", "all": "[Realm] ", "party": "[Party] ", "guild": "[Guild] ", "tell": "[To you] "}[a[0]], a[2], a[3]], c)
			var r := act(a[1])
			if r is Remote and a[0] == "say":
				G.ui.bark(r, a[3])
			G.sfx("click", Vector3.INF, -14, 1.4)
		"ask":
			asks = asks.filter(func(q: Array) -> bool: return q[0] != a[0])
			asks.append([a[0], a[1], a[2], a[3], 30.0])
			G.sfx("quest", Vector3.INF, -10, 1.6)
		"party":
			party = a[0]
			if party.is_empty():
				pp.clear()
			G.ui.refresh("social")
		"pp":
			for q: Array in a[0]:
				pp[q[0]] = q
		"guild":
			guild = a[0]
			G.ui.refresh("social")
		"who":
			who = a[0]
			friends = a[1]
			G.ui.refresh("social")
		"market":
			market = a[0]
			G.ui.refresh("social")
		"trade":
			trade = a[0]
			G.ui.trade_win()
		"duel":
			duel = a[0]
			if duel != 0:
				G.ui.banner("Duel", "against " + str(info.get(duel, {}).get("name", "?")))
				G.sfx("bell")
		"ops":
			_ops(a[0], a[1])
		"goto":
			G.deeds.goto(a[0], a[1])
		"evict":
			if G.inside and G.inside.key.begins_with("x:") and not G.game.loading:
				G.say("That place is closed to you now.")
				if G.player.dead:
					G.deeds.stand(G.player.global_position)
				G.game.leave()
		"done":
			G.deeds.wave_done(a[0], a[1])
		"prize":
			G.deeds.prize(a[0], a[1], a[2], a[3])
		"pit":
			G.deeds.ring(a)
		"acts":
			G.deeds.acts = a[0]
			G.ui.refresh("social")
		"land":
			var new: bool = G.deeds.land != a[0] or G.deeds.sieges.keys() != a[1].keys()
			G.deeds.land = a[0]
			G.deeds.sieges = a[1]
			G.deeds.siege_ms = Time.get_ticks_msec()
			if new:
				G.ui.refresh("social")
		"wars":
			G.deeds.wars = a[0]
			G.deeds.war_ms = Time.get_ticks_msec()
			G.ui.refresh("social")
		"garrison":
			G.deeds.garrison(a[0], a[1], a[2], a[3])
		"biz":
			G.deeds.biz = a[0]
			G.ui.refresh("social")
		"bshow":
			if G.ui.open_win and G.ui.tab == "biz:" + a[0] and not get_viewport().gui_get_focus_owner() is LineEdit:
				G.ui.biz(a[0], a[1])
func _unsee(p: int) -> void:
	if rem.has(p) and is_instance_valid(rem[p]):
		rem[p].queue_free()
	rem.erase(p)
	known.erase(p)
func _enter(a: Array) -> void:
	var v: Variant = Wire.unpack(a[1])
	if not v is Dictionary:
		return
	id = a[0]
	info.clear()
	zones.clear()
	party = []
	pp = {}
	guild = {}
	trade = {}
	duel = 0
	lines = []
	asks = []
	G.deeds.clear()
	var s: Dictionary = G.game.fresh()
	s.merge(v, true)
	G.s = s
	G.game.older(s)
	G.s.time = a[2]
	G.on = true
	need_t = 1.0
	await G.game._enter_world()
	if not G.on:
		return
	zone = ""
	_moved("out")
	look()
	if G.s.has("hero_new"):
		G.s.erase("hero_new")
		G.player.global_position += Vector3(G.rng.randf_range(-2.5, 2.5), 0.1, G.rng.randf_range(-2.5, 2.5))
		G.game.opening()
	line("%s   Press Enter to talk, O for players, party, guild and market." % srv_say, Color(0.95, 0.8, 0.5))
func _grant(k: String, adopt: bool) -> void:
	if not areas.has(k):
		send("release", [k])
		return
	var n := 0
	if adopt:
		for m: Variant in pup.values():
			if is_instance_valid(m) and m.area == k and not m.dead:
				_mine(m)
				n += 1
				if G.inside:
					G.inside.actors.append(m)
				elif G.world.sites.has(int(k.substr(1))):
					G.world.sites[int(k.substr(1))].actors.append(m)
	var L: Array = []
	if k.begins_with("@"):
		var st: Site = G.world.sites.get(int(k.substr(1)))
		if st == null or not st.live or G.inside:
			release(k)
			return
		st.mine = true
		if n == 0:
			G.game.populate(st)
		L = st.actors
	elif G.inside and G.inside.key == k:
		if k.begins_with("x:"):
			G.deeds.fill(G.inside)
		elif n == 0:
			G.game._fill(G.inside)
		L = G.inside.actors
	for m: Variant in L:
		if is_instance_valid(m):
			m.area = k
func _ops(L: Array, t: String) -> void:
	for q: Array in L:
		match q[0]:
			"gold":
				G.s.gold += int(q[1])
			"give":
				G.game.give(q[1], true)
			"take":
				for i: Dictionary in G.s.inv.duplicate():
					if (q[1] is int and i.get("uid", -1) == q[1]) or (q[1] is String and i.get("id", "") == q[1]):
						G.game.remove_item(i, q[2])
						break
	G.say(t, Color(1, 0.86, 0.5))
	G.sfx("coin", Vector3.INF, -8)
	G.ui.refresh("social")
func line(t: String, c: Color) -> void:
	lines.append([t, c, 14.0])
	if lines.size() > 60:
		lines.pop_front()
func talk(t: String) -> void:
	t = t.strip_edges()
	if t == "":
		return
	var ch := "say"
	var whom := ""
	if t.begins_with("/"):
		var w := t.get_slice(" ", 0).to_lower()
		var rest := t.substr(w.length()).strip_edges()
		if w in ["/all", "/a"]:
			ch = "all"
		elif w in ["/party", "/p"]:
			ch = "party"
		elif w in ["/guild", "/g"]:
			ch = "guild"
		elif w in ["/w", "/tell"]:
			ch = "tell"
			for p: int in info:  # names may hold spaces, so match against the people who are here
				var n: String = info[p].name
				if rest.to_lower().begins_with(n.to_lower()) and n.length() > whom.length():
					whom = n
			if whom == "":
				G.say("Nobody here has that name.")
				return
			rest = rest.substr(whom.length()).strip_edges()
		else:
			G.say("Start with /all, /party, /guild or /w and a name.")
			return
		t = rest
	if ch == "party" and party.is_empty() or ch == "guild" and guild.is_empty():
		G.say("You are not in a %s." % ch)
		return
	if t == "":
		return
	send("chat", [ch, t, whom])
	line("%s%s: %s" % [{"say": "", "all": "[Realm] ", "party": "[Party] ", "guild": "[Guild] ", "tell": "[To %s] " % whom}[ch], "You" if ch == "tell" else G.s.name, t], {"say": Color(0.95, 0.92, 0.84), "all": Color(0.95, 0.8, 0.5), "party": Color(0.55, 0.8, 1), "guild": Color(0.55, 0.9, 0.55), "tell": Color(1, 0.65, 0.9)}[ch])
# ---------- quests in a shared world: what you were sent to kill is there, even if others were here first ----------
func _need() -> void:
	if G.player.dead:
		return
	var pos := G.player.global_position
	var seen := {}
	for q: Dictionary in G.s.q.values():
		var s := Quests.cur(q)
		var t: String = s.get("t", "")
		if t == "talk" and Camp.NAMED.has(s.who) and lead(): G.game.cast(s)
		if t not in ["kill", "boss", "clear", "keep"] or not s.has("place"):
			continue
		var pl: Dictionary = G.world.places[int(s.place)]
		var here := false
		if G.inside:
			here = t == "clear" and G.inside.dungeon and G.inside.key.begins_with("p%d_" % s.place) or t == "keep" and G.inside.key == "p%d_k" % s.place
		else:
			here = t in ["kill", "boss", "clear"] and pl.pos.distance_to(pos) < pl.rad + 60 and G.world.sites.has(pl.id) and G.world.sites[pl.id].live
		if not here:
			continue
		var there := false
		for a in G.actors:
			if a is Mob and not a.dead and (t == "boss" and a.boss == s.b or t in ["clear", "keep"] and a.chief and (G.inside or a.global_position.distance_to(pl.pos) < pl.rad + 60) or t == "kill" and (a.team == s.get("team", "-") or a.id == s.get("mob", "-")) and a.global_position.distance_to(pl.pos) < pl.rad + 30):
				there = true
				break
		if there:
			continue
		seen[q.id] = miss.get(q.id, 0) + 1
		if seen[q.id] >= (2 if lead() else 5):  # time enough to hear of a neighbour, and of what they have already called up
			seen.erase(q.id)
			G.game.refill(pl, s)
	miss = seen
