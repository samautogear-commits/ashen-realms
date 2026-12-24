class_name Deeds extends Node
# The player's half of raids, dungeon groups, arenas, guild halls, wars, territory and businesses.
var at := {}  # the private place we are in, as the server described it
var done: Array = []
var up := {}  # waves this game has put there
var host := ""
var pit := {}
var acts := {}
var land := {}
var sieges := {}
var siege_ms := 0
var wars: Array = []
var war_ms := 0
var biz := {}
var spots: Array = []
var flags := {}
var plots := {}
var rigs: Array = []
var wait := 4.0
var beat := 0.0
func _ready() -> void:
	G.deeds = self
func clear() -> void:  # signed out, or another character
	at = {}
	done = []
	pit = {}
	host = ""
	up.clear()
	acts = {}
	land = {}
	sieges = {}
	wars = []
	biz = {}
	_unsee()
func _unsee() -> void:
	for d: Dictionary in [flags, plots]:
		for k: Variant in d:
			if is_instance_valid(d[k].node):
				d[k].node.queue_free()
		d.clear()
	spots.clear()
func kind() -> String:
	return at.get("kind", "") if G.inside and G.inside.key == at.get("key", "-") else ""
# ---------- going in ----------
func goto(spec: Dictionary, d: Array) -> void:
	while G.game.loading:
		await get_tree().process_frame
	if not G.on or G.player.dead or (G.inside and G.inside.key == spec.key):
		return
	G.ui.close()
	for k: String in G.s.looted.keys():  # what was opened in an earlier private place no longer matters
		if k.begins_with("x:") and not k.begins_with(spec.key):
			G.s.looted.erase(k)
	at = spec
	done = d.duplicate()
	up.clear()
	host = ""
	wait = 4.0
	pit = {"phase": "wait", "wins": [0, 0], "side": 0} if spec.kind == "pit" else {}
	if spec.kind == "pit":
		_home(true)
	var sp := spec.duplicate()
	sp.out = G.player.global_position
	sp.yaw = G.player.yaw + PI
	await G.game.enter(sp)
	if kind() == "run" and at.get("host", 0) == G.net.id and "chief" not in done:  # hired help walks with the one who leads, whoever runs the creatures
		var have := G.actors.filter(func(a: Actor) -> bool: return a is Mob and a.ally.has("temp")).size()
		for i in range(have, int(at.fill)):
			var r := RandomNumberGenerator.new()
			r.seed = hash(at.key) + i * 7
			var a: Dictionary = G.game._advent(absi(hash(at.key)) % 9000 + i, r)
			a.temp = true
			G.game.spawn_ally(a)
	if kind() == "raid":
		for w: String in done:
			_open(w, false)
		if not done.is_empty():
			G.player.global_position = checkpoint()
func _home(gone: bool) -> void:  # companions wait outside the ring
	for a in G.actors.duplicate():
		if a is Mob and a.keep and not a.remote and (gone or a.ally.has("temp")):
			a.remove()
	if not gone:
		var have: Array = G.actors.filter(func(a: Actor) -> bool: return a is Mob and a.keep and not a.is_queued_for_deletion()).map(func(a: Actor) -> Dictionary: return (a as Mob).ally)
		for a: Dictionary in G.s.allies:
			if not have.any(func(h: Dictionary) -> bool: return is_same(h, a)):
				G.game.spawn_ally(a)
func checkpoint() -> Vector3:
	var n := G.inside
	if n == null:
		return G.player.global_position
	if kind() == "raid" and n.fires.size() > 2:
		return n.fires[2 if "b1" in done else 1 if "b0" in done else 0] + Vector3(1.6, 0.1, 1.2)
	return n.entry
func stand(p: Vector3) -> void:  # up again, whole
	var h := G.player
	h.dead = false
	h.hp = h.mhp
	h.mp = h.mmp
	h.sp = h.msp
	h.fx.clear()
	h.busy = 0
	h.velocity = Vector3.ZERO
	h.rig.dead = false
	h.rig.act = ""
	h.safe = 1.0
	h.third = G.cfg.get("third", true)
	h.global_position = p
	Engine.time_scale = 1
	if G.ui.tab == "" and G.ui.open_win:
		G.ui.close()
# ---------- creatures, run by whoever got there first ----------
func alive(w: String) -> Array:
	return G.actors.filter(func(a: Actor) -> bool: return a is Mob and not a.dead and not a.is_queued_for_deletion() and a.get_meta("wave", "") == w)
func _put(id: String, l: int, p: Vector3, w: String, o := {}) -> Mob:
	var m := Mob.make(id, l, p + Vector3(0, 0.1, 0), o)
	if w != "":
		m.set_meta("wave", w)
	m.area = at.key
	G.game.add_child(m)
	G.inside.actors.append(m)
	return m
func fill(n: Interior) -> void:
	host = n.key
	match kind():
		"raid":
			for w: String in ["t0", "b0", "t1", "b1", "t2", "b2"]:
				if w not in done:
					if alive(w).is_empty():
						_wave(n, w)
					up[w] = 1
		"run":
			if "chief" not in done:
				up["chief"] = 1
				if alive("chief").is_empty():
					for s: Array in n.spawns:
						var ch: bool = s[0].ends_with("_chief")
						for i in 1 if ch else 2:
							var id := String(G.pick(Mobs.GR[s[0]]))
							var m := _put(id, at.lv, s[1] + Vector3(i * 1.4, 0, i * 0.8), "chief" if ch else "", G.game._leader(s[0], id))
							if ch:
								m.mhp *= 2.2
								m.hp = m.mhp
		"bout":
			up.clear()
			wait = 5.0 if done.is_empty() else 2.0
func _wave(n: Interior, w: String) -> void:
	var R: Dictionary = Feats.RAIDS[at.raid]
	var q: Rect2i = n.wings[w]
	var m := n.rc(q)
	var c := int(at.n)
	if w[0] == "b":
		var id: String = R.boss[int(w.substr(1))]
		var b := _put(id, at.lv, m + Vector3(0, 0, -6 if w != "b1" else 0), w)
		var k := Feats.boss_scale(c, at.lv, R.lv)
		b.mhp = b.d.hp * k.x
		b.hp = b.mhp
		b.dmg = b.d.d * k.y
		return
	for i in 6 + mini(8, c - 1):
		var a := i * TAU / (6 + mini(8, c - 1))
		_put(G.pick(Mobs.GR[R.grp + ("_chief" if i == 0 else "")]), at.lv, m + Vector3(cos(a) * q.size.x * 1.3, 0, sin(a) * q.size.y * 1.3), w)
func _bout(dt: float) -> void:
	var k := done.size()
	if k >= Feats.BOUT.size():
		return
	var w := "w%d" % k
	if up.has(w):
		if alive(w).is_empty() and not up.has("said" + w):
			up["said" + w] = 1
			wait = 5.0
			G.net.send("xdone", [w])
		return
	if not alive(w).is_empty():
		up[w] = 1
		return
	wait -= dt
	if wait > 0:
		return
	up[w] = 1
	var L: Array = Feats.BOUT[k].duplicate()
	for i in int(at.n) - 1:
		L.append(L[0].trim_prefix("*"))
	var who: Array = G.actors.filter(func(a: Actor) -> bool: return (a == G.player or a is Remote) and not a.dead)
	for i in L.size():
		var a: float = i * TAU / L.size()
		var big: bool = L[i].begins_with("*")
		var m := _put(L[i].trim_prefix("*"), maxi(1, at.lv - 1 + k / 2), G.inside.rc(G.inside.rooms[0]) + Vector3(cos(a) * 9, 0, sin(a) * 9), w)
		if big:
			m.mhp *= 2.0
			m.hp = m.mhp
			m.nm = "Old Grist, who never lost"
		Fx.burst(m.mid(), Color(1, 0.7, 0.3), 24, 4, 0.14, 0.9, 1)
		if not who.is_empty():
			m.rouse(who[i % who.size()], false)
	G.sfx("bell")
func wave_done(k: String, L: Array) -> void:
	if at.get("key", "") != k:
		return
	for w: String in L:
		if w in done:
			continue
		done.append(w)
		if at.kind == "raid" and w[0] == "b" and w != "b2":
			_open(w, true)
		elif at.kind == "bout" and done.size() < Feats.BOUT.size():
			G.ui.banner("Wave %d is down" % done.size(), "%d to go" % (Feats.BOUT.size() - done.size()))
func _open(w: String, show: bool) -> void:
	if G.inside and G.inside.seals.has(w):
		var s: Array = G.inside.seals[w]
		for c: Vector2i in s[1]:
			G.inside.astar.set_point_solid(c, false)
		if show:
			G.say("Stone grinds aside. The way on is open.", Color(1, 0.86, 0.5))
			G.sfx("boom", s[0].position, -6)
			create_tween().tween_property(s[0], "position:y", Interior.Y - 7.0, 3.0)
		else:
			s[0].position.y = Interior.Y - 7.0
func prize(k: String, t: String, gold: int, full: bool) -> void:
	G.s.gold += gold
	var L: Array = []
	var p := G.player
	match k:
		"raid":
			G.ui.banner(Feats.RAIDS[t].n, "The last keeper has fallen")
			if full:
				L = [Items.unique(Feats.RAIDS[t].boss[2].substr(5)), Items.gear(at.get("lv", G.s.lv) + 4, G.rng, 1.0), Items.stack("seed", 2), Items.stack("crystal", 4)]
			else:
				L = [Items.gear(at.get("lv", G.s.lv), G.rng, 0.4)]
				G.say("You had this raid's great prize less than a day ago, so the hoard is small.")
			p.xp(400 + G.s.lv * 60)
		"run":
			G.ui.banner("Dungeon cleared", t)
			L = [Items.gear(at.get("lv", G.s.lv) + 2, G.rng, 0.7)]
			if G.rng.randf() < 0.35:
				L.append(Items.stack("seed"))
			p.xp(80 + G.s.lv * 22)
		"bout":
			G.ui.banner("The ring is yours", "Five waves, and you still stand")
			L = [Items.stack("hp1", 2)]
			p.xp(60 + G.s.lv * 14)
		"pit":
			p.xp((60 if full else 20) + G.s.lv * 8)
	for i: Dictionary in L:
		G.game.give(i)
	G.say("+%d gold" % gold, Color(1, 0.86, 0.4))
	G.sfx("quest")
	G.game.save("auto")
# ---------- the ring ----------
func ring(a: Array) -> void:
	if kind() != "pit":
		return
	var was: int = pit.wins[a[2]]
	pit = {"phase": a[0], "wins": a[1], "side": a[2], "idx": a[3], "t": 0.0}
	match a[0]:
		"round":
			pit.phase = "count"
			pit.t = 5.5
			pit.spot = G.inside.rc(G.inside.rooms[0]) + Vector3((int(a[3]) - 1) * 3.0, 0.1, 13.0 if a[2] == 0 else -13.0)
			stand(pit.spot)
			G.player.yaw = 0.0 if a[2] == 0 else PI
		"rest":
			G.ui.banner("Round won" if a[1][a[2]] > was else "Round lost", "%d to %d" % [a[1][a[2]], a[1][1 - a[2]]])
			G.sfx("bell")
		"end":
			pit.t = 6.0
			var won: bool = a[1][a[2]] > a[1][1 - a[2]] or a[1][a[2]] >= 2
			G.ui.banner("Victory" if won else "Defeat", "Your rating is now %d" % a[3])
			G.sfx("level" if won else "bell")
func side(p: int) -> int:
	return 0 if G.net.info.get(p, {}).get("name", "") in at.teams[0] else 1
func hostile(a: int, b: int) -> bool:
	if kind() == "pit":
		return pit.phase == "fight" and side(a) != side(b)
	if G.inside and G.inside.key.begins_with("x:"):
		return false
	var x: Dictionary = G.net.info[a]
	var y: Dictionary = G.net.info[b]
	if x.duel == b:
		return true
	if x.party != 0 and x.party == y.party:
		return false
	if x.pvp and y.pvp:
		return true
	if x.guild == "" or y.guild == "" or x.guild == y.guild:
		return false
	for w: Dictionary in wars:
		if w.score.has(x.guild) and w.score.has(y.guild):
			return true
	for r: int in sieges:
		var s: Dictionary = sieges[r]
		if [x.guild, y.guild] in [[s.att, s.def], [s.def, s.att]] and not G.inside and _flat(G.player.global_position).distance_to(Feats.flag_at(r)) < 150:
			return true
	return false
func died() -> bool:  # true when this place has its own way of dealing with the fallen
	if kind() != "pit":
		return false
	G.net.send("adown", [])
	G.say("You are down until the round ends.", Color(1, 0.7, 0.5))
	return true
# ---------- frame ----------
func _flat(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)
func _process(dt: float) -> void:
	if not G.on or not G.game.playing or G.game.loading or not is_instance_valid(G.player):
		return
	if not at.is_empty() and kind() == "":  # we walked out
		at = {}
		pit = {}
		host = ""
		_home(false)
	if not pit.is_empty():
		pit.t = pit.get("t", 0.0) - dt
		if pit.phase == "count":
			G.player.global_position.x = pit.spot.x
			G.player.global_position.z = pit.spot.z
			if pit.t <= 0:
				pit.phase = "fight"
				G.ui.banner("Fight!", "")
				G.sfx("bell")
		elif pit.phase == "end" and pit.t <= 0:
			pit.phase = "gone"
			if G.player.dead:
				stand(G.player.global_position)
			G.game.leave()
			return
	if kind() == "bout" and host == at.key:
		_bout(dt)
	for q: Array in rigs:
		if is_instance_valid(q[0]) and q[0].is_inside_tree() and q[0].global_position.distance_to(G.player.global_position) < 45:
			q[0].tick(dt)
	beat -= dt
	if beat > 0:
		return
	beat = 0.5
	rigs = rigs.filter(func(q: Array) -> bool: return is_instance_valid(q[0]))
	if host != "" and kind() in ["raid", "run"]:
		for w: String in up.keys():
			if up[w] is int and w not in done and alive(w).is_empty():
				up[w] = "told"
				G.net.send("xdone", [w])
		if kind() == "raid":
			for w: String in ["b0", "b1", "b2"]:
				for b: Mob in alive(w):
					var q: Rect2i = G.inside.wings[w].grow(2)
					var there := G.actors.any(func(a: Actor) -> bool: return (a == G.player or a is Remote) and not a.dead and q.has_point(G.inside.cell(a.global_position)))
					if not there and not b.remote and b.hp < b.mhp:  # left alone, it mends and goes back to its post
						b.hp = minf(b.mhp, b.hp + b.mhp * 0.06)
						b.foe = null
						b.goal = b.home
						if b.hp >= b.mhp:
							b.phase = 0
							b.global_position = b.home
	if not G.inside:
		_flags()
		_plots()
# ---------- banners of the ten regions ----------
func garrison(r: int, n: int, l: int, _who: String) -> void:
	var f := Feats.flag_at(r)
	for i in n:
		var a := i * TAU / n
		var p := Vector3(f.x + cos(a) * 9, 0, f.y + sin(a) * 9)
		p.y = G.world.height(p.x, p.z) + 0.2
		var g: String = Feats.LAND[r].grp
		var id := String(G.pick(Mobs.GR[g + ("_chief" if i == 0 else "")]))
		var m := Mob.make(id, l, p, G.game._leader(g + ("_chief" if i == 0 else ""), id))
		var own: String = land.get(r, {}).get("own", "")
		if own != "":
			m.set_meta("guard", own)
			m.nm = "Hired guard" if i > 0 else "Captain of the guard"
		G.game.add_child(m)
		G.game.wilds.append(m)
		m.rouse(G.player, false)
func _flags() -> void:
	var me := _flat(G.player.global_position)
	for r in Feats.LAND.size():
		var f := Feats.flag_at(r)
		var o: Dictionary = land.get(r, {"own": "", "col": 0})
		var sig: String = o.own + str(o.get("col", 0))
		var near := me.distance_to(f) < 260
		if flags.has(r) and (not near or flags[r].sig != sig):
			flags[r].node.queue_free()
			spots.erase(flags[r].spot)
			flags.erase(r)
		if near and not flags.has(r):
			var c: Color = Feats.COLS[o.get("col", 0)] if o.own != "" else Color(0.55, 0.52, 0.48)
			var g := Geo.new()
			g.set_mat(16, Color(0.8, 0.78, 0.75), 0, 1.4)
			g.box(Vector3(0, -0.4, 0), Vector3(3.4, 1.6, 3.4))
			g.box(Vector3(0, 0.55, 0), Vector3(2.2, 0.5, 2.2))
			g.set_mat(26)
			g.box(Vector3(0, 5.2, 0), Vector3(0.24, 9.6, 0.24))
			g.xf = Transform3D(Basis.IDENTITY.scaled(Vector3(2.4, 1.0, 1.0)), Vector3(0, 9.6, 0.1))
			g.solid = false
			Kit.banner(g, c, 5.6)
			g.xf = Transform3D(Basis(Vector3.UP, PI).scaled_local(Vector3(2.4, 1.0, 1.0)), Vector3(0, 9.6, -0.1))
			Kit.banner(g, c, 5.6)
			var p := Vector3(f.x, G.world.height(f.x, f.y), f.y)
			var nd := _stand(g, p, 0.0)
			plate(nd, Vector3(0, 10.6, 0), Feats.LAND[r].n + "\n" + ("held by " + o.own if o.own != "" else "held by no guild"), 60, c.lightened(0.5), true)
			var sp := {"pos": p + Vector3(0, 1.6, 0), "label": "The banner of " + Feats.LAND[r].n, "kind": "flag", "r": r}
			spots.append(sp)
			flags[r] = {"node": nd, "sig": sig, "spot": sp}
		if flags.has(r):
			var gn: String = G.net.guild.get("name", "")
			flags[r].spot.label = "Look at the banner" if gn == "" or o.own == gn else "Raise the banner of " + gn
func _stand(g: Geo, p: Vector3, yaw: float) -> Node3D:
	var nd := Node3D.new()
	var m := MeshInstance3D.new()
	m.mesh = g.mesh()
	m.material_override = G.world.m_out
	nd.add_child(m)
	if g.faces.size() > 0:
		World.static_body(g.faces, nd)
	G.world.outdoor.add_child(nd)
	nd.global_position = p
	nd.rotation.y = yaw
	return nd
static func plate(par: Node3D, p: Vector3, t: String, size: int, c: Color, all_round := false, yaw := 0.0, far := 90.0) -> Label3D:
	var l := Label3D.new()
	l.text = t
	l.font = UI.font(true)
	l.font_size = size
	l.outline_size = size / 5
	l.pixel_size = 0.006
	l.modulate = c
	l.outline_modulate = Color(0.08, 0.05, 0.03)
	l.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y if all_round else BaseMaterial3D.BILLBOARD_DISABLED
	l.visibility_range_end = far
	l.position = p
	l.rotation.y = yaw
	par.add_child(l)
	return l
func figure(par: Node3D, p: Vector3, yaw: float, sd: int, tint: Color, armed := false) -> Rig:  # someone who only stands there
	var r := RandomNumberGenerator.new()
	r.seed = sd
	var e := {}
	for s: String in ["chest", "legs", "feet"]:
		e[s] = {"m": "Steel"} if armed else {"m": "Cloth", "tint": tint.darkened(0.0 if s == "chest" else 0.35)}
	if armed:
		e.head = {"m": "Steel"}
		e.hands = {"m": "Steel"}
		e.cape = tint
		e.weapon = Items.weapon("spear", "Steel")
	var q := Rig.new()
	par.add_child(q)
	q.build(Mobs.rand_look(r), e)
	q.position = p
	q.rotation.y = yaw
	q.tick(0.05)
	rigs.append([q])
	return q
# ---------- businesses in the streets ----------
func _plots() -> void:
	var want := {}
	for id: int in G.world.sites:
		var st: Site = G.world.sites[id]
		if st.plots.is_empty() or st.pos.distance_to(G.player.global_position) > 190:
			continue
		for i in st.plots.size():
			want["%d_%d" % [id, i]] = st.plots[i]
	for k: String in plots.keys():
		if not want.has(k) or plots[k].sig != str(biz.get(k, {}).get("own", "")) + str(biz.get(k, {}).get("lv", 0)) + str(biz.get(k, {}).get("name", "")):
			plots[k].node.queue_free()
			spots.erase(plots[k].spot)
			plots.erase(k)
	for k: String in want:
		if plots.has(k):
			continue
		var b: Dictionary = biz.get(k, {})
		var g := Geo.new()
		var c := Color(0.6, 0.6, 0.6)
		if b.is_empty():
			g.set_mat(17, Color(0.65, 0.52, 0.42))
			g.box(Vector3(0, 0.8, 0), Vector3(0.14, 1.7, 0.14))
			g.box(Vector3(0, 1.45, 0.06), Vector3(1.7, 0.75, 0.08))
			for x: float in [-1.9, 1.9]:
				for z: float in [-1.6, 1.6]:
					g.box(Vector3(x, 0.3, z), Vector3(0.12, 0.7, 0.12))
		else:
			c = {"tavern": Color(0.75, 0.45, 0.12), "apothecary": Color(0.2, 0.5, 0.3), "smithy": Color(0.45, 0.2, 0.16), "trader": Color(0.2, 0.36, 0.62)}[b.kind]
			Kit.stall(g, c)
			g.set_mat(17, Color(0.6, 0.45, 0.35))
			g.box(Vector3(0, 3.35, 0.95), Vector3(2.9, 0.7, 0.1), Basis.IDENTITY, true)
			for i in b.lv + 1:
				g.xf = Transform3D(Basis(Vector3.UP, i * 0.7), Vector3(1.95 if i % 2 else -1.95, 0, -0.4 - i / 2 * 1.0))
				if (i + hash(b.kind)) % 2: Kit.crate(g, 0.8)
				else: Kit.barrel(g)
			g.xf = Transform3D(Basis.IDENTITY, Vector3(0, 0, -2.0))
			match b.kind:
				"smithy": Kit.anvil(g)
				"apothecary": Kit.cauldron(g)
				_: Kit.shelf(g, 2.2)
			if b.lv > 1:
				g.xf = Transform3D(Basis.IDENTITY, Vector3(-1.7, 3.6, 0.9))
				Kit.banner(g, c, 1.8)
			if b.lv > 2:
				g.xf = Transform3D(Basis.IDENTITY, Vector3(1.7, 3.6, 0.9))
				Kit.banner(g, c, 1.8)
			g.xf = Transform3D.IDENTITY
		var p: Vector3 = want[k][0]
		var nd := _stand(g, p, want[k][1])
		if b.is_empty():
			plate(nd, Vector3(0, 1.45, 0.115), "PLOT FOR SALE", 34, Color(0.98, 0.9, 0.7), false, 0.0, 40)
		else:
			var t: Label3D = plate(nd, Vector3(0, 3.42, 1.02), b.name, 46 if b.name.length() < 15 else 28, Color(1, 0.9, 0.66), false, 0.0, 70)
			t.outline_size = 6
			plate(nd, Vector3(0, 3.13, 1.02), "%s of %s" % [Feats.BIZ[b.kind][0], b.own], 20, Color(0.9, 0.84, 0.72), false, 0.0, 35)
			figure(nd, Vector3(0, 0, -1.05), PI, hash(k + b.own), c)
		var sp := {"pos": nd.global_transform * Vector3(0, 1.3, 0.3), "label": "Look at this plot" if b.is_empty() else b.name, "kind": "plot", "plot": k}
		spots.append(sp)
		plots[k] = {"node": nd, "spot": sp, "sig": str(b.get("own", "")) + str(b.get("lv", 0)) + str(b.get("name", ""))}
func where(k: String) -> String:
	return G.world.places[int(k.get_slice("_", 0))].name
# ---------- what the screen shows ----------
func hud() -> Array:  # lines of [text, colour, how full a bar is or -1, bar colour]
	var L: Array = []
	var gold := Color(1, 0.86, 0.55)
	match kind():
		"pit":
			L.append(["You %d     %d Them" % [pit.wins[pit.side], pit.wins[1 - pit.side]], gold, -1.0, gold])
			L.append([{"wait": "Waiting for everyone to arrive", "count": "The round starts in %d" % ceili(maxf(pit.t, 0.0)), "fight": "Best of three rounds", "rest": "Catch your breath"}.get(pit.phase, ""), UI.CREAM, -1.0, gold])
		"raid":
			var b := 0
			for w: String in done:
				b += int(w[0] == "b")
			L.append(["%s     keepers %d of 3" % [at.name, b], gold, -1.0, gold])
		"run":
			L.append(["Find and defeat the leader of this place" if done.is_empty() else "Cleared. Leave the way you came in.", gold, -1.0, gold])
		"bout":
			L.append(["Wave %d of %d" % [mini(done.size() + 1, 5), 5] if done.size() < 5 else "You have won. The gate is open.", gold, -1.0, gold])
	var left := (Time.get_ticks_msec() - siege_ms) / 1000.0
	if not G.inside:
		for r: int in sieges:
			var s: Dictionary = sieges[r]
			if _flat(G.player.global_position).distance_to(Feats.flag_at(r)) < 220 or G.net.guild.get("name", "-") in [s.att, s.def]:
				L.append(["%s is taking %s     %s" % [s.att, Feats.LAND[r].n, Feats.clock(maxf(0, s.left - left))], gold, s.p, Color(0.85, 0.35, 0.2)])
				L.append(["at the banner: %d attacking, %d defending" % [s.a, s.d], UI.DIM, -1.0, gold])
	for w: Dictionary in wars:
		var g: String = G.net.guild.get("name", "-")
		if w.score.has(g):
			var o: String = w.score.keys()[0] if w.score.keys()[1] == g else w.score.keys()[1]
			L.append(["War     %s %d  :  %d %s     %s" % [g, w.score[g], w.score[o], o, Feats.clock(maxf(0, w.left - (Time.get_ticks_msec() - war_ms) / 1000.0))], Color(1, 0.6, 0.5), -1.0, gold])
	if acts.get("q", "") != "":
		L.append(["In the queue: %s" % {"dungeon": "dungeon group", "arena1": "arena, one against one", "arena2": "arena, two against two", "arena3": "arena, three against three"}[acts.q], Color(0.75, 0.88, 1), -1.0, gold])
	return L
