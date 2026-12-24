class_name SrvX extends RefCounted
# The server's half of raids, dungeon groups, arenas, guild halls, wars, territory and businesses.
var S: Node  # srv.gd
var P: Dictionary
var W: Dictionary
var inst := {}  # private places: key -> who may enter and how far they are
var lobs := {}  # raids being gathered
var queue: Array = []
var readies := {}
var sieges := {}  # region -> battle
var min_t := 0.0
var n := 1
var told := 0
func _init(s: Node) -> void:
	S = s
	P = s.P
	W = s.world
	for k: String in ["wars", "biz", "land", "ladder"]:
		if not W.has(k):
			W[k] = [] if k == "wars" else {}
	Items.setup()
func now() -> int:
	return int(Time.get_unix_time_from_system())
func note(id: int, t: String) -> void:
	S.note(id, t)
func everyone(k: String, a: Array) -> void:
	for id: int in P:
		if P[id].here:
			S.tell(id, k, a)
func g(nm: String) -> Dictionary:  # a guild, with anything an older server did not know about filled in
	var v: Dictionary = W.guilds[nm]
	if not v.has("gold"):
		v.merge({"gold": 0, "hall": false, "ups": [], "col": hash(nm) % Feats.COLS.size(), "trophies": [], "wins": 0, "losses": 0})
	return v
func leads(id: int) -> bool:
	return P[id].guild != "" and W.guilds[P[id].guild].lead == P[id].nm
func mates(gn: String) -> Array:
	return P.keys().filter(func(o: int) -> bool: return P[o].here and P[o].guild == gn)
func trophy(gn: String, t: String) -> void:
	if gn == "" or not W.guilds.has(gn):
		return
	var v := g(gn)
	if t not in v.trophies:
		v.trophies.append(t)
		if v.trophies.size() > 12:
			v.trophies.pop_front()
		for o: int in mates(gn):
			note(o, "A trophy for the guild hall: " + t)
		S._guild_tell(gn)
func away(id: int) -> bool:  # in a private place
	return String(P[id].zone).begins_with("x:")
func hello(id: int) -> void:
	if away(id):
		return
	S.tell(id, "land", [W.land, _sieges()])
	S.tell(id, "wars", [_wars()])
	S.tell(id, "biz", [_biz()])
	acts()
# ---------- private places ----------
func open(kind: String, ids: Array, spec: Dictionary) -> String:
	var k := "x:%d" % W.nid
	W.nid += 1
	spec.key = k
	spec.kind = kind
	inst[k] = {"kind": kind, "who": ids.map(func(o: int) -> String: return P[o].nm), "spec": spec, "done": [], "t": now(), "empty": 0}
	for o: int in ids:
		P[o].hot = 0
		S.tell(o, "goto", [spec, []])
	return k
func may(id: int, z: String) -> bool:
	if not z.begins_with("x:"):
		return true
	return inst.has(z) and (P[id].nm in inst[z].who or inst[z].kind == "hall" and P[id].guild == inst[z].guild)
func inside(k: String) -> Array:
	return P.keys().filter(func(o: int) -> bool: return P[o].here and P[o].zone == k)
func mine(id: int) -> String:  # a raid, group or bout this player could go back to
	for k: String in inst:
		if inst[k].kind in ["raid", "run", "bout"] and P[id].nm in inst[k].who:
			return k
	return ""
func moved(id: int, was: String) -> void:
	if inst.has(was) and inst[was].kind == "pit" and was != P[id].zone:
		_down(id, was, true)
	acts()
func left(id: int) -> void:
	_unqueue(id)
	_unlob(id)
	for k: String in inst:
		if inst[k].kind == "pit" and P[id].nm in inst[k].who:
			_down(id, k, true)
	for r: String in readies.keys():
		if id in readies[r].ids:
			_ready(id, false)
func hostile(a: int, b: int) -> bool:
	var s: Dictionary = P[a]
	var t: Dictionary = P[b]
	if s.zone != t.zone:
		return false
	if inst.has(s.zone):
		var i: Dictionary = inst[s.zone]
		return i.kind == "pit" and i.phase == "fight" and _side(i, a) != _side(i, b)
	if s.party != 0 and s.party == t.party:
		return s.duel == b
	return s.duel == b or (s.pvp and t.pvp) or at_war(s.guild, t.guild) or _at_siege(a, b)
func strike(a: int, b: int, d: float) -> float:
	P[b].hitby = [a, Time.get_ticks_msec()]
	if inst.has(P[a].zone) and inst[P[a].zone].kind == "pit":  # in the ring a low level counts for as much as a high one
		return d * clampf(P[b].mhp / maxf(1, P[a].mhp), 0.35, 3.0)
	return d
func pulse(id: int, dead: bool) -> void:
	var s: Dictionary = P[id]
	if dead == s.dead:
		return
	s.dead = dead
	if dead and Time.get_ticks_msec() - s.hitby[1] < 15000 and P.has(s.hitby[0]):
		var o: int = s.hitby[0]
		var w := _war(s.guild, P[o].guild)
		if not w.is_empty():
			w.score[P[o].guild] += 1
			everyone("wars", [_wars()])
			for q: int in mates(s.guild) + mates(P[o].guild):
				note(q, "%s of %s struck down %s." % [P[o].nm, P[o].guild, s.nm])
		s.hitby = [0, 0]
# ---------- one-second beat ----------
func sec() -> void:
	min_t += 1
	if min_t >= S.cfg.get("minute", 60):
		min_t = 0
		_minute()
	for k: String in inst.keys():
		var i: Dictionary = inst[k]
		if i.kind == "pit":
			_pit(k, i)
		if not inst.has(k):
			continue
		i.empty = i.empty + 1 if inside(k).is_empty() else 0
		if i.empty > (1800 if i.kind == "raid" and i.done.size() < 6 else 600 if i.kind == "run" and i.done.is_empty() else 60):
			inst.erase(k)
			acts()
	_match()
	for r: String in readies.keys():
		if now() - readies[r].t > 32:
			_fail_ready(r, readies[r].ids.filter(func(o: int) -> bool: return not readies[r].yes.has(o)))
	_siege_sec()
	for w: Dictionary in W.wars.duplicate():
		if now() >= w.until:
			_war_end(w, "")
func _minute() -> void:
	for r: int in W.land:
		var l: Dictionary = W.land[r]
		if W.guilds.has(l.own):
			var v := g(l.own)
			l.due = l.get("due", 0.0) + Feats.LAND[r].pay / 60.0 * (1.2 if "banners" in v.ups else 1.0)
			if l.due >= 20:
				v.gold += int(l.due)
				l.due -= int(l.due)
				S._guild_tell(l.own)
	for k: String in W.biz:
		var b: Dictionary = W.biz[k]
		if b.sup > 0:
			b.sup = maxi(0, b.sup - 1)
			var e: float = Feats.BIZ[b.kind][2] * Feats.BIZ_MUL[b.lv - 1]
			b.till += int(e)
			var o: String = W.land.get(b.region, {}).get("own", "")
			if W.guilds.has(o):  # whoever holds the region gets a tenth on top; the owner loses nothing
				b.tax = b.get("tax", 0.0) + e * 0.1
				if b.tax >= 1:
					g(o).gold += int(b.tax)
					b.tax -= int(b.tax)
			if not b.stock.is_empty() and randf() < 0.08:  # now and then a townsperson buys something fairly priced
				var it: Dictionary = b.stock.pick_random()
				if it.price <= Items.value(it.item) * it.item.get("c", 1) * 1.25:
					b.stock.erase(it)
					b.till += it.price
					_news(b, "A townsperson bought %s for %d gold." % [Items.name(it.item), it.price])
# ---------- what each player sees on the Adventures page ----------
func acts() -> void:
	told = 0
	for id: int in P:
		if P[id].here:
			_acts(id)
func _acts(id: int) -> void:
	var L: Array = []
	for k: int in lobs:
		L.append({"id": k, "raid": lobs[k].raid, "lead": lobs[k].lead, "mem": lobs[k].ids.filter(func(o: int) -> bool: return P.has(o)).map(func(o: int) -> Array: return [o, P[o].nm, P[o].lv])})
	var q := ""
	for t: Dictionary in queue:
		if id in t.ids:
			q = t.kind
	var top: Array = W.ladder.values()
	top.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.r > b.r)
	var k := mine(id)
	var won := {}
	for r: String in Feats.RAIDS:
		won[r] = P[id].a.get("raids", {}).get(P[id].nm + r, 0)
	S.tell(id, "acts", [{"lobs": L, "q": q, "qn": _count(q), "me": W.ladder.get(P[id].nm, {}), "top": top.slice(0, 10), "back": "" if k == "" or P[id].zone == k else inst[k].spec.name, "won": won, "now": now()}])
func _count(k: String) -> int:
	var c := 0
	for t: Dictionary in queue:
		c += t.ids.size() if t.kind == k else 0
	return c
func _free(o: int) -> bool:
	return P.has(o) and P[o].here and not away(o) and not P[o].dead and P[o].trade == 0
func _party_or(id: int) -> Array:
	return S.parties[P[id].party].mem.duplicate() if P[id].party != 0 else [id]
func _unlob(id: int) -> void:
	for k: int in lobs.keys():
		lobs[k].ids.erase(id)
		if lobs[k].ids.is_empty():
			lobs.erase(k)
		elif lobs[k].lead == id:
			lobs[k].lead = lobs[k].ids[0]
func _unqueue(id: int) -> void:
	for t: Dictionary in queue.duplicate():
		if id in t.ids:
			queue.erase(t)
			for o: int in t.ids:
				if o != id:
					note(o, P[id].nm + " left the queue, so your group is no longer waiting.")
# ---------- finding a group ----------
func _match() -> void:
	if queue.is_empty():
		return
	for t: Dictionary in queue.duplicate():
		if not t.ids.all(_free):
			queue.erase(t)
			for o: int in t.ids:
				if P.has(o):
					note(o, "Your group left the queue: someone is busy or down.")
			acts()
	var D: Array = queue.filter(func(t: Dictionary) -> bool: return t.kind == "dungeon")
	if not D.is_empty():
		var got: Array = [D[0]]
		var c: int = D[0].ids.size()
		for t: Dictionary in D.slice(1):
			if c + t.ids.size() <= 4:
				got.append(t)
				c += t.ids.size()
		if c >= 4 or now() - D[0].t >= S.cfg.get("wait", 30):
			_call(got, "dungeon", [])
			return
	for kind: String in Feats.PITS:
		var most: int = Feats.PITS[kind]
		var T: Array = queue.filter(func(t: Dictionary) -> bool: return t.kind == kind)
		if T.size() < 2:
			continue
		var first: Dictionary = T.pop_front()
		T.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return absf(_rate(a.ids) - _rate(first.ids)) < absf(_rate(b.ids) - _rate(first.ids)))
		var A: Array = first.ids.duplicate()
		var B: Array = []
		var used: Array = [first]
		for t: Dictionary in T:
			if B.size() + t.ids.size() <= most:
				B.append_array(t.ids)
				used.append(t)
			elif A.size() + t.ids.size() <= most:
				A.append_array(t.ids)
				used.append(t)
		if A.size() == most and B.size() == most:
			_call(used, kind, [A, B])
			return
func _rate(ids: Array) -> float:
	var r := 0.0
	for o: int in ids:
		r += W.ladder.get(P[o].nm, {"r": 1000}).r
	return r / maxi(1, ids.size())
func _call(ts: Array, kind: String, teams: Array) -> void:
	var ids: Array = []
	for t: Dictionary in ts:
		queue.erase(t)
		ids.append_array(t.ids)
	n += 1
	readies[str(n)] = {"ids": ids, "ts": ts, "kind": kind, "teams": teams, "yes": {}, "t": now()}
	for o: int in ids:
		S.tell(o, "ask", ["ready", n, "dungeon group" if kind == "dungeon" else "arena match", ""])
	acts()
func ready(id: int, yes: bool) -> void:
	_ready(id, yes)
	acts()
func _ready(id: int, yes: bool) -> void:
	for r: String in readies.keys():
		var q: Dictionary = readies[r]
		if id not in q.ids:
			continue
		if not yes:
			_fail_ready(r, [id])
			return
		q.yes[id] = 1
		if q.yes.size() < q.ids.size():
			return
		readies.erase(r)
		if not q.ids.all(_free):
			for o: int in q.ids:
				note(o, "Someone could not come after all.")
			return
		if q.kind == "dungeon":
			_run(q.ids)
		else:
			_pit_open(q.teams, q.kind)
		return
func _fail_ready(r: String, bad: Array) -> void:
	var q: Dictionary = readies[r]
	readies.erase(r)
	for t: Dictionary in q.ts:
		var ok := true
		for o: int in t.ids:
			ok = ok and o not in bad and P.has(o)
		if ok:
			queue.append(t)
		for o: int in t.ids:
			note(o, "Someone was not ready. You are back in the queue." if ok else "Your group was not ready, so you left the queue.")
	queue.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.t < b.t)
	acts()
func _run(ids: Array) -> void:
	var q: int = P[ids[0]].party
	if ids.size() > 1 and not (q != 0 and ids.all(func(o: int) -> bool: return P[o].party == q)):
		for o: int in ids:
			S._unparty(o)
		q = W.nid
		W.nid += 1
		S.parties[q] = {"lead": ids[0], "mem": ids.duplicate()}
		for o: int in ids:
			P[o].party = q
		for o: int in ids:
			S._all_info(o)
		S._party_tell(q)
	var lv := 0
	for o: int in ids:
		lv += P[o].lv
	lv /= ids.size()
	var th: String = ["crypt", "cave", "mine", "ruin", "temple", "ice", "lava"].pick_random() if lv >= 6 else ["crypt", "cave", "mine"].pick_random()
	open("run", ids, {"itype": th, "name": "The %s %s" % [["Forgotten", "Broken", "Silent", "Hungry", "Sunken"].pick_random(), {"crypt": "Crypt", "cave": "Hollow", "mine": "Delving", "ruin": "Halls", "temple": "Sanctum", "ice": "Glacier", "lava": "Furnace"}[th]], "lv": maxi(1, lv), "region": 3, "fill": maxi(0, 4 - ids.size()), "host": ids[0]})
# ---------- raids ----------
func _raid(id: int, L: Dictionary) -> void:
	var ids: Array = L.ids.filter(_free)
	if id not in ids:
		note(id, "Not from here. Leave this place first.")
		return
	var R: Dictionary = Feats.RAIDS[L.raid]
	var lv := 0
	for o: int in ids:
		lv += P[o].lv
	for o: int in L.ids:
		if o not in ids:
			note(o, "The raid set out without you: you were busy. You can still follow from the Adventures page.")
	var k := open("raid", ids, {"itype": "raid", "raid": L.raid, "name": R.n, "theme": R.theme, "lv": maxi(R.lv, lv / ids.size()), "region": R.region, "n": ids.size()})
	for o: int in L.ids:
		if P.has(o) and P[o].nm not in inst[k].who:
			inst[k].who.append(P[o].nm)
	S.say("%s set out for %s with %d" % [P[id].nm, R.n, ids.size()])
func _done(id: int, w: String) -> void:  # whoever runs the creatures there reports a wave or boss beaten
	var k: String = P[id].zone
	if not inst.has(k) or S.claims.get(k, 0) != id:
		return
	var i: Dictionary = inst[k]
	var order: Array = {"raid": ["t0", "b0", "t1", "b1", "t2", "b2"], "run": ["chief"], "bout": ["w0", "w1", "w2", "w3", "w4"]}.get(i.kind, [])
	if w not in order or w in i.done or (w.begins_with("b") and w != "b0" and "b%d" % (int(w.substr(1)) - 1) not in i.done) or (i.kind == "bout" and order.find(w) != i.done.size()):
		return
	i.done.append(w)
	var L := inside(k)
	for o: int in L:
		S.tell(o, "done", [k, i.done])
	if w != order[-1]:
		return
	var gs := {}
	for o: int in L:
		var s: Dictionary = P[o]
		if i.kind == "raid":
			var R: Dictionary = Feats.RAIDS[i.spec.raid]
			var last: int = s.a.get("raids", {}).get(s.nm + i.spec.raid, 0)
			var full: bool = now() - last > 72000
			if full:
				if not s.a.has("raids"):
					s.a.raids = {}
				s.a.raids[s.nm + i.spec.raid] = now()
				S._keep(o)
			S.tell(o, "prize", ["raid", i.spec.raid, R.gold if full else R.gold / 5, full])
			if s.guild != "":
				gs[s.guild] = gs.get(s.guild, 0) + 1
		elif i.kind == "run":
			S.tell(o, "prize", ["run", i.spec.name, 60 + i.spec.lv * 22, true])
		else:
			S.tell(o, "prize", ["bout", "", 40 + i.spec.lv * 14, true])
	for q: String in gs:
		if gs[q] * 2 >= L.size():
			trophy(q, i.spec.name)
	if i.kind == "raid":
		everyone("note", ["%s has fallen to %s." % [i.spec.name, ", ".join(L.map(func(o: int) -> String: return P[o].nm))]])
	acts()
# ---------- the arena ----------
func _side(i: Dictionary, id: int) -> int:
	return 0 if P[id].nm in i.teams[0] else 1
func _pit_open(teams: Array, kind: String) -> void:
	var ids: Array = teams[0] + teams[1]
	var k := "x:%d" % W.nid
	var names := teams.map(func(t: Array) -> Array: return t.map(func(o: int) -> String: return P[o].nm))
	open("pit", ids, {"itype": "pit", "name": "The Sands of Aldermere", "lv": 1, "region": 3, "teams": names})
	inst[k].merge({"teams": names, "wins": [0, 0], "round": 0, "phase": "wait", "at": now(), "down": {}, "gone": {}, "size": kind})
func _pit(k: String, i: Dictionary) -> void:
	if not i.has("teams"):
		return
	match i.phase:
		"wait":
			if inside(k).size() >= i.who.size() - i.gone.size() or now() - i.at > 30:
				for nm: String in i.who:  # whoever never arrived forfeits
					if not inside(k).any(func(o: int) -> bool: return P[o].nm == nm):
						i.gone[nm] = 1
				_pit_round(k, i)
		"count":
			if now() - i.at >= 5:
				i.phase = "fight"
				i.at = now()
		"fight":
			var out: Array = i.teams.map(func(t: Array) -> bool: return t.all(func(q: String) -> bool: return i.down.has(q) or i.gone.has(q)))
			var win := -1
			if out[0] and out[1]:
				win = randi() % 2
			elif out[0] or out[1]:
				win = 1 if out[0] else 0
			elif now() - i.at > 180:
				var hp := [0.0, 0.0]
				for o: int in inside(k):
					if not i.down.has(P[o].nm):
						hp[_side(i, o)] += P[o].hp / maxf(1, P[o].mhp)
				win = 0 if hp[0] >= hp[1] else 1
			if win < 0:
				return
			i.wins[win] += 1
			i.at = now()
			var gone: bool = i.teams[1 - win].all(func(q: String) -> bool: return i.gone.has(q))
			if i.wins[win] >= 2 or gone:
				_pit_end(k, i, win)
			else:
				i.phase = "rest"
				for o: int in inside(k):
					S.tell(o, "pit", ["rest", i.wins, _side(i, o), 0])
		"rest":
			if now() - i.at >= 4:
				_pit_round(k, i)
		"over":
			if now() - i.at > 25:
				inst.erase(k)
func _pit_round(k: String, i: Dictionary) -> void:
	i.round += 1
	i.phase = "count"
	i.at = now()
	i.down = {}
	for o: int in inside(k):
		S.tell(o, "pit", ["round", i.wins, _side(i, o), i.teams[_side(i, o)].find(P[o].nm)])
func _down(id: int, k: String, gone := false) -> void:
	var i: Dictionary = inst.get(k, {})
	if i.is_empty() or i.kind != "pit" or not i.has("teams") or i.phase == "over":
		return
	(i.gone if gone else i.down)[P[id].nm] = 1
func _pit_end(k: String, i: Dictionary, win: int) -> void:
	i.phase = "over"
	i.at = now()
	var r := [0.0, 0.0]
	for t in 2:
		for q: String in i.teams[t]:
			r[t] += W.ladder.get(q, {"r": 1000}).r / float(i.teams[t].size())
	var d := maxi(4, int(32.0 * (1.0 - 1.0 / (1.0 + pow(10, (r[1 - win] - r[win]) / 400.0)))))
	for t in 2:
		for q: String in i.teams[t]:
			var v: Dictionary = W.ladder.get(q, {"n": q, "r": 1000, "w": 0, "l": 0})
			v.r = maxi(100, v.r + (d if t == win else -d))
			v["w" if t == win else "l"] += 1
			W.ladder[q] = v
			var o: int = S._by_name(q)
			if o != 0 and P[o].zone == k:
				S.tell(o, "pit", ["end", i.wins, _side(i, o), v.r])
				S.tell(o, "prize", ["pit", "", 80 + P[o].lv * 10 if t == win else 25, t == win])
	S._keep_world()
	acts()
# ---------- wars ----------
func _war(a: String, b: String) -> Dictionary:
	if a != "" and b != "" and a != b:
		for w: Dictionary in W.wars:
			if w.score.has(a) and w.score.has(b):
				return w
	return {}
func at_war(a: String, b: String) -> bool:
	return not _war(a, b).is_empty()
func _busy(gn: String) -> bool:
	return W.wars.any(func(w: Dictionary) -> bool: return w.score.has(gn))
func _wars() -> Array:
	return W.wars.map(func(w: Dictionary) -> Dictionary: return {"score": w.score, "left": w.until - now()})
func war_yes(id: int, foe: String, yes: bool) -> void:  # the other leader answers
	var me: String = P[id].guild
	if not W.guilds.has(foe) or not leads(id) or W.guilds.get(me, {}).get("asked", "") != foe:
		return
	W.guilds[me].erase("asked")
	if not yes:
		for o: int in mates(foe):
			note(o, me + " will not go to war with you.")
		return
	if _busy(me) or _busy(foe) or g(me).gold < Feats.WAR_STAKE or g(foe).gold < Feats.WAR_STAKE:
		note(id, "Both guilds need %d gold in the treasury and no other war." % Feats.WAR_STAKE)
		return
	g(me).gold -= Feats.WAR_STAKE
	g(foe).gold -= Feats.WAR_STAKE
	W.wars.append({"score": {me: 0, foe: 0}, "until": now() + int(S.cfg.get("war", Feats.WAR_S))})
	everyone("note", ["War! %s and %s have taken up arms." % [foe, me]])
	_war_tell(me, foe)
func _war_tell(a: String, b: String) -> void:
	everyone("wars", [_wars()])
	S._guild_tell(a)
	S._guild_tell(b)
	S._keep_world()
func _war_end(w: Dictionary, quit: String) -> void:
	W.wars.erase(w)
	var k: Array = w.score.keys()
	var pot := Feats.WAR_STAKE * 2
	var win := ""
	if quit != "":
		win = k[1] if k[0] == quit else k[0]
	elif w.score[k[0]] != w.score[k[1]]:
		win = k[0] if w.score[k[0]] > w.score[k[1]] else k[1]
	if win == "":
		for q: String in k:
			if W.guilds.has(q):
				g(q).gold += Feats.WAR_STAKE
		everyone("note", ["The war between %s and %s ends with neither ahead. Each takes back its stake." % k])
	else:
		var lose: String = k[1] if k[0] == win else k[0]
		if W.guilds.has(win):
			g(win).gold += pot
			g(win).wins += 1
			trophy(win, "The banner of " + lose)
		if W.guilds.has(lose):
			g(lose).losses += 1
		everyone("note", ["%s has won the war against %s, %d to %d, and takes %d gold." % [win, lose, w.score[win], w.score[lose], pot]])
	_war_tell(k[0], k[1])
# ---------- territory ----------
func _sieges() -> Dictionary:
	var d := {}
	for r: int in sieges:
		var b: Dictionary = sieges[r]
		d[r] = {"att": b.att, "def": b.def, "p": snappedf(b.p, 0.01), "left": b.until - now(), "a": b.get("na", 0), "d": b.get("nd", 0)}
	return d
func _land_tell() -> void:
	everyone("land", [W.land, _sieges()])
func _at_flag(id: int, r: int, d: float) -> bool:
	return P[id].here and P[id].zone == "out" and Vector2(P[id].pos.x, P[id].pos.z).distance_to(Feats.flag_at(r)) < d
func _at_siege(a: int, b: int) -> bool:
	for r: int in sieges:
		var s: Dictionary = sieges[r]
		if [P[a].guild, P[b].guild] in [[s.att, s.def], [s.def, s.att]] and _at_flag(a, r, 150) and _at_flag(b, r, 150):
			return true
	return false
func _siege(id: int, r: int) -> void:
	var s: Dictionary = P[id]
	if r < 0 or r >= Feats.LAND.size() or s.guild == "" or s.dead or not _at_flag(id, r, Feats.HOLD):
		note(id, "Only a guild can raise its banner here." if s.guild == "" else "Stand closer to the banner.")
		return
	var l: Dictionary = W.land.get(r, {"own": "", "truce": 0})
	if l.own == s.guild or sieges.has(r):
		note(id, "Your banner already flies here." if l.own == s.guild else "This place is already being fought over.")
		return
	if l.truce > now():
		note(id, "%s took this place not long ago. It can be challenged again in %d minutes." % [l.own, ceili((l.truce - now()) / 60.0)])
		return
	for q: int in sieges:
		if sieges[q].att == s.guild:
			note(id, "Your guild is already fighting for " + Feats.LAND[q].n + ".")
			return
	sieges[r] = {"att": s.guild, "def": l.own, "p": 0.0, "until": now() + Feats.SIEGE_S, "idle": 0}
	S.tell(id, "garrison", [r, 8 if l.own != "" else 6, Feats.LAND[r].lv + (3 if l.own != "" else 0), s.guild])
	everyone("note", ["%s attacks %s%s!" % [s.guild, Feats.LAND[r].n, ", held by " + l.own if l.own != "" else ""]])
	_land_tell()
func _siege_sec() -> void:
	if sieges.is_empty():
		return
	for r: int in sieges.keys():
		var b: Dictionary = sieges[r]
		var a := 0
		var d := 0
		for o: int in P:
			if P[o].here and not P[o].dead and _at_flag(o, r, Feats.HOLD):
				a += int(P[o].guild == b.att)
				d += int(P[o].guild == b.def and b.def != "")
		b.na = a
		b.nd = d
		b.idle = 0 if a > 0 else b.idle + 1
		if a > d:
			b.p += (1.0 + 0.3 * (a - d - 1)) / float(S.cfg.get("take", Feats.TAKE_S))
		elif d > a:
			b.p = maxf(0, b.p - 0.03)
		if b.p >= 1.0:
			sieges.erase(r)
			W.land[r] = {"own": b.att, "truce": now() + Feats.TRUCE_S, "col": g(b.att).col}
			var w := _war(b.att, b.def)
			if not w.is_empty():
				w.score[b.att] += 5
				everyone("wars", [_wars()])
			everyone("note", ["%s now belongs to %s." % [Feats.LAND[r].n, b.att]])
			trophy(b.att, "First stone of " + Feats.LAND[r].n)
			S._keep_world()
		elif b.idle > 90 or now() > b.until or not W.guilds.has(b.att):
			sieges.erase(r)
			everyone("note", ["%s failed to take %s." % [b.att, Feats.LAND[r].n]])
	_land_tell()
# ---------- guild halls ----------
func hall(id: int) -> void:
	var gn: String = P[id].guild
	if gn == "" or away(id) or P[id].dead:
		return
	var v := g(gn)
	if not v.hall:
		return
	var k := "x:hall:" + gn
	inst[k] = {"kind": "hall", "guild": gn, "who": [], "spec": {}, "done": [], "t": now(), "empty": 0}
	var l: Array = []
	for r: int in W.land:
		if W.land[r].own == gn:
			l.append(Feats.LAND[r].n)
	S.tell(id, "goto", [{"key": k, "kind": "hall", "itype": "ghall", "name": "Hall of " + gn, "lv": 1, "region": 3, "ups": v.ups, "col": v.col, "trophies": v.trophies, "land": l}, []])
func gone_guild(gn: String) -> void:
	for w: Dictionary in W.wars.duplicate():
		if w.score.has(gn):
			_war_end(w, gn)
	for r: int in W.land.keys():
		if W.land[r].own == gn:
			W.land.erase(r)
	_land_tell()
func gone_char(nm: String) -> void:
	for k: String in W.biz.keys():
		if W.biz[k].own == nm:
			W.biz.erase(k)
	W.ladder.erase(nm)
	everyone("biz", [_biz()])
# ---------- businesses ----------
func _biz() -> Dictionary:
	var d := {}
	for k: String in W.biz:
		var b: Dictionary = W.biz[k]
		d[k] = {"own": b.own, "kind": b.kind, "lv": b.lv, "name": b.name, "n": b.stock.size()}
	return d
func _show(id: int, k: String) -> void:
	var b: Dictionary = W.biz.get(k, {})
	if b.is_empty():
		S.tell(id, "bshow", [k, {}])
		return
	var v := {"own": b.own, "kind": b.kind, "lv": b.lv, "name": b.name, "stock": b.stock}
	if b.own == P[id].nm:
		v.merge({"till": b.till, "sup": b.sup, "news": b.news})
	S.tell(id, "bshow", [k, v])
func _news(b: Dictionary, t: String) -> void:
	b.news.push_front(t)
	if b.news.size() > 8:
		b.news.pop_back()
func _ops(id: int, L: Array, t: String) -> void:
	S._keep(id)
	S._keep_world()
	S.tell(id, "ops", [L, t])
func _plot(k: String) -> int:  # the region of a plot, or -1 when there is no such plot
	var q := k.split("_")
	if q.size() != 2 or not q[0].is_valid_int() or not q[1].is_valid_int() or int(q[1]) < 0 or int(q[1]) >= Feats.PLOTS or k != "%d_%d" % [int(q[0]), int(q[1])]:
		return -1
	var i := int(q[0])
	if i < 0 or i > 50 or i in [6, 10]:
		return -1
	return i if i < 10 else [3, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3, 4, 4, 4, 5, 5, 5, 5, 5, 7, 7, 7, 7, 8, 8, 8, 8, 8, 8, 9, 9, 9][i - 11]
func _trade(id: int, k: String, a: Array) -> void:
	var s: Dictionary = P[id]
	if a.is_empty() or not a[0] is String:
		return
	var b: Dictionary = W.biz.get(a[0], {})
	if k == "bopen":
		_show(id, a[0])
		return
	if not S._save(id, a):
		return
	var own: bool = not b.is_empty() and b.own == s.nm
	match k:
		"bmake":  # plot, kind, name, save
			var r := _plot(a[0])
			if a.size() != 4 or not Feats.BIZ.has(a[1]) or r < 0 or not b.is_empty():
				note(id, "That plot is taken.")
				return
			var nm := str(a[2]).strip_edges()
			var c: int = Feats.BIZ[a[1]][1]
			var have := 0
			for q: Dictionary in W.biz.values():
				have += int(q.own == s.nm)
			if not S._word(nm, 3, 28, true) or s.save.gold < c or have >= Feats.BIZ_MOST:
				note(id, "You can own %d businesses." % Feats.BIZ_MOST if have >= Feats.BIZ_MOST else "You need %d gold." % c if s.save.gold < c else "The name needs 3 to 28 letters.")
				return
			s.save.gold -= c
			W.biz[a[0]] = {"own": s.nm, "acc": s.acc, "kind": a[1], "lv": 1, "name": nm, "till": 0, "sup": 60, "stock": [], "news": ["Open for business."], "region": r}
			_ops(id, [["gold", -c]], nm + " is yours. The first hour's supplies are in.")
			S.say("%s opened %s" % [s.nm, nm])
		"badd":  # plot, item, how many, price, save
			if a.size() != 5 or not own or not a[2] is int or not a[3] is int or a[3] < 1 or a[3] > 1000000:
				return
			var it: Dictionary = S._has(s.save, a[1], a[2])
			if it.is_empty() or b.stock.size() >= Feats.shelf(b.lv):
				note(id, "The shelves are full." if not it.is_empty() else "That cannot be sold.")
				return
			S._take(s.save, a[1], a[2])
			b.stock.append({"id": W.nid, "item": it, "price": a[3]})
			W.nid += 1
			_ops(id, [["take", a[1], a[2]]], "On the shelf.")
		"bback", "bbuy":  # plot, stock number, save
			var it := {}
			for q: Dictionary in b.get("stock", []):
				if q.id == a[1]:
					it = q
			if a.size() != 3 or it.is_empty() or own != (k == "bback"):
				note(id, "That is no longer on the shelf.")
				_show(id, a[0])
				return
			if not own:
				if s.save.gold < it.price:
					note(id, "You do not have enough gold.")
					return
				s.save.gold -= it.price
				b.till += it.price
				_news(b, "%s bought %s for %d gold." % [s.nm, Items.name(it.item), it.price])
				var o: int = S._by_name(b.own)
				if o != 0:
					note(o, "%s bought %s at %s." % [s.nm, Items.name(it.item), b.name])
			b.stock.erase(it)
			S._give(s.save, it.item)
			_ops(id, [["give", it.item]] if own else [["gold", -it.price], ["give", it.item]], "Taken off the shelf." if own else "Bought.")
		"btill":
			if not own or b.till <= 0:
				return
			var c: int = b.till
			b.till = 0
			s.save.gold += c
			_ops(id, [["gold", c]], "You empty the till: %d gold." % c)
		"bsup":  # plot, units, save
			if a.size() != 3 or not own or not a[1] is int:
				return
			var u := clampi(a[1], 0, mini(Feats.sup_most(b.lv) - b.sup, s.save.gold / Feats.SUP_COST))
			if u <= 0:
				note(id, "The storeroom is full." if b.sup >= Feats.sup_most(b.lv) else "You do not have enough gold.")
				return
			s.save.gold -= u * Feats.SUP_COST
			b.sup += u
			_ops(id, [["gold", -u * Feats.SUP_COST]], "Supplies for %d minutes." % u)
		"bgive":  # plot, item, how many, save
			if a.size() != 4 or not own or not a[2] is int:
				return
			var it: Dictionary = S._has(s.save, a[1], a[2])
			if it.is_empty() or not it.has("id") or Items.kind(it) not in Feats.BIZ[b.kind][3]:
				note(id, "This business has no use for that. It wants: %s." % Feats.BIZ[b.kind][4].to_lower())
				return
			if b.sup >= Feats.sup_most(b.lv):
				note(id, "The storeroom is full.")
				return
			var u := mini(maxi(1, int(Items.value(it) * a[2] * 0.75)), Feats.sup_most(b.lv) - b.sup)
			S._take(s.save, a[1], a[2])
			b.sup += u
			_ops(id, [["take", a[1], a[2]]], "Supplies for %d minutes." % u)
		"bup":
			if not own or b.lv >= 3 or s.save.gold < Feats.BIZ_UP[b.lv - 1]:
				note(id, "You do not have enough gold.")
				return
			var c: int = Feats.BIZ_UP[b.lv - 1]
			s.save.gold -= c
			b.lv += 1
			_ops(id, [["gold", -c]], "%s grows." % b.name)
		"bsell":
			if not own or not b.stock.is_empty():
				note(id, "Clear the shelves first.")
				return
			var c: int = Feats.BIZ[b.kind][1] / 2 + b.till
			W.biz.erase(a[0])
			s.save.gold += c
			_ops(id, [["gold", c]], "Sold for %d gold, with what was in the till." % c)
	everyone("biz", [_biz()])
	_show(id, a[0])
# ---------- messages ----------
func msg(id: int, k: String, a: Array) -> void:
	var s: Dictionary = P[id]
	match k:
		"acts":
			_acts(id)
		"rcall":
			if a.size() == 1 and Feats.RAIDS.has(a[0]) and _free(id):
				_unlob(id)
				n += 1
				lobs[n] = {"raid": a[0], "lead": id, "ids": [id]}
				everyone("note", ["%s is gathering a raid on %s. Join from the Adventures page (O)." % [s.nm, Feats.RAIDS[a[0]].n]])
				acts()
		"rjoin":
			if a.size() == 1 and lobs.has(a[0]) and lobs[a[0]].ids.size() < Feats.RAID_MOST and id not in lobs[a[0]].ids:
				_unlob(id)
				if lobs.has(a[0]):
					lobs[a[0]].ids.append(id)
				acts()
		"rleave":
			_unlob(id)
			acts()
		"rgo":
			for q: int in lobs.keys():
				if lobs[q].lead == id:
					var L: Dictionary = lobs[q]
					if _free(id):
						lobs.erase(q)
					_raid(id, L)
					break
			acts()
		"back":
			var q := mine(id)
			if q != "" and not away(id) and not s.dead:
				S.tell(id, "goto", [inst[q].spec, inst[q].done])
		"quitx":
			var q := mine(id)
			if q != "":
				inst[q].who.erase(s.nm)
			acts()
		"qjoin":
			if a.size() != 1 or not (a[0] == "dungeon" or Feats.PITS.has(a[0])):
				return
			var ids := _party_or(id)
			var most: int = 4 if a[0] == "dungeon" else Feats.PITS[a[0]]
			if s.party != 0 and S.parties[s.party].lead != id and ids.size() > 1:
				note(id, "The leader of your party has to do this.")
				return
			if ids.size() > most and a[0] != "dungeon":
				note(id, "Your party is too big for that.")
				return
			if not ids.all(_free):
				note(id, "Everyone in the party must be out in the open, on their feet and not trading.")
				return
			for o: int in ids:
				_unqueue(o)
			queue.append({"ids": ids, "kind": a[0], "t": now()})
			for o: int in ids:
				note(o, "You are in the queue. Carry on playing: you will be asked when it is time.")
			acts()
		"qleave":
			_unqueue(id)
			acts()
		"bout":
			if _free(id):
				var ids := _party_or(id).filter(_free)
				if s.party != 0 and S.parties[s.party].lead != id:
					ids = [id]
				open("bout", ids, {"itype": "pit", "name": "The Sands of Aldermere", "lv": maxi(1, s.lv), "region": 3, "n": ids.size()})
		"xdone":
			if a.size() == 1 and a[0] is String:
				_done(id, a[0])
		"adown":
			if inst.has(s.zone) and inst[s.zone].get("phase", "") == "fight":
				_down(id, s.zone)
		"genter":
			hall(id)
		"ghall", "gup", "gcol", "gwar", "gyield", "gwd":
			_guild_lead(id, k, a)
		"gdep":
			if a.size() == 2 and a[0] is int and a[0] > 0 and s.guild != "" and S._save(id, a):
				var c := mini(a[0], s.save.gold)
				if c > 0:
					s.save.gold -= c
					g(s.guild).gold += c
					_ops(id, [["gold", -c]], "%d gold into the treasury." % c)
					S._guild_tell(s.guild)
		"siege":
			if a.size() == 1 and a[0] is int:
				_siege(id, a[0])
		"bopen", "bmake", "badd", "bback", "bbuy", "btill", "bsup", "bgive", "bup", "bsell":
			_trade(id, k, a)
func _guild_lead(id: int, k: String, a: Array) -> void:
	var s: Dictionary = P[id]
	if s.guild == "" or not leads(id):
		note(id, "Only the leader of a guild can do that.")
		return
	var v := g(s.guild)
	match k:
		"ghall":
			if v.hall or v.gold < Feats.HALL_COST:
				note(id, "The treasury needs %d gold." % Feats.HALL_COST)
				return
			v.gold -= Feats.HALL_COST
			v.hall = true
			for o: int in mates(s.guild):
				note(o, "%s has a hall of its own. Enter it from the Guild page." % s.guild)
			S.say(s.guild + " built a guild hall")
		"gup":
			if a.size() != 1 or not Feats.UPS.has(a[0]) or a[0] in v.ups or not v.hall:
				return
			if v.gold < Feats.UPS[a[0]][1]:
				note(id, "The treasury needs %d gold." % Feats.UPS[a[0]][1])
				return
			v.gold -= Feats.UPS[a[0]][1]
			v.ups.append(a[0])
			for o: int in mates(s.guild):
				note(o, "New in the guild hall: %s. It is there the next time you walk in." % Feats.UPS[a[0]][0].to_lower())
		"gcol":
			if a.size() == 1 and a[0] is int:
				v.col = posmod(a[0], Feats.COLS.size())
				for r: int in W.land:
					if W.land[r].own == s.guild:
						W.land[r].col = v.col
				_land_tell()
		"gwd":
			if a.size() == 2 and a[0] is int and a[0] > 0 and S._save(id, a):
				var c := mini(a[0], v.gold)
				v.gold -= c
				s.save.gold += c
				_ops(id, [["gold", c]], "%d gold out of the treasury." % c)
		"gwar":
			var foe := str(a[0]) if a.size() == 1 else ""
			if not W.guilds.has(foe) or foe == s.guild:
				return
			var o: int = S._by_name(W.guilds[foe].lead)
			if o == 0:
				note(id, "The leader of %s is not here to answer." % foe)
			elif v.gold < Feats.WAR_STAKE or g(foe).gold < Feats.WAR_STAKE or _busy(foe) or _busy(s.guild):
				note(id, "Both guilds need %d gold in the treasury and no other war." % Feats.WAR_STAKE)
			else:
				W.guilds[foe].asked = s.guild
				S.tell(o, "ask", ["war", id, s.guild, s.guild])
				note(id, "Your challenge is on its way to %s." % W.guilds[foe].lead)
		"gyield":
			for w: Dictionary in W.wars.duplicate():
				if w.score.has(s.guild):
					_war_end(w, s.guild)
	S._keep_world()
	S._guild_tell(s.guild)
