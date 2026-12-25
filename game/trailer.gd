class_name Trailer extends Node3D
# What plays behind the title: like the trailer of a film. A new picture every few seconds, made up on the spot from the whole land, and the last forty are not shown again.
const KINDS := ["swoop", "ridge", "orrun", "coast", "great", "swoop", "rise", "ridge", "stride", "orrun", "coast", "wander", "rise", "swoop", "great", "stride", "ridge", "wander"]
const LONG := {"swoop": 9.0, "ridge": 9.5, "orrun": 10.0, "coast": 9.0, "great": 7.0, "rise": 8.0, "stride": 8.0, "wander": 8.5}
const WE := {"clear": [0.18, 0, 0, 0, 0.0, 0.8], "rain": [0.9, 1, 0, 0, 0.35, 1.5], "storm": [0.85, 1, 0, 0, 0.3, 2.6], "snow": [0.6, 0, 1, 0, 0.3, 1.0], "ash": [0.6, 0, 0, 1, 0.4, 1.0], "fog": [0.6, 0, 0, 0, 0.8, 0.4]}
const BOSS := ["thromgar", "varkhul", "webs", "drowned", "azareth", "colossus", "hollowking", "nythrax"]
var cam: Camera3D
var s := {}  # the shot on screen
var t := 0.0
var dark := 0.0  # how long the screen has been black, waiting for the land to be there
var up := true
var n := 0
var body: Rig = null
var y := -1e9
var all := 0.0
var force := ""  # tests may ask for one kind
static func h(x: float, z: float) -> float: return maxf(G.world.height(x, z), 0.0)
static func open_y(p: Vector3, rad := 40.0) -> float:  # the highest ground close by
	var m := h(p.x, p.z)
	for i in 6: m = maxf(m, h(p.x + cos(i * TAU / 6) * rad, p.z + sin(i * TAU / 6) * rad))
	return m
func clear_body() -> void:
	if body: body.queue_free()
	body = null
	Orrun.send_off()
func pick(types: Array) -> Dictionary:
	var a: Array = G.world.places.filter(func(p: Dictionary) -> bool: return p.type in types and p.get("sub", "") != "under")
	return a[G.rng.randi() % a.size()] if not a.is_empty() else G.world.places[3]
func next() -> void:
	clear_body()
	var seen: Array = G.cfg.get("seen", [])
	var o := {}
	var k := ""
	for i in 24:
		k = force if force != "" else String(KINDS[(int(G.cfg.get("shotn", 0)) + i) % KINDS.size()])
		o = call("m_" + k)
		if not o.is_empty() and o.key not in seen: break
	if o.is_empty(): o = m_swoop()
	s = o
	seen.append(s.key)
	while seen.size() > 40: seen.pop_front()
	G.cfg.seen = seen
	G.cfg.shotn = (int(G.cfg.get("shotn", 0)) + 1) % 100000
	if n % 4 == 3: G.game.save_cfg()
	n += 1
	t = 0.0
	dark = 0.0
	up = false
	y = -1e9
	G.s.time = s.time
	G.world.weather = s.w
	var q: Array = WE[s.w]
	G.world.cover = q[0] if s.w != "clear" else G.rng.randf_range(0.1, 0.35)
	G.world.wet = q[1]
	G.world.snowy = q[2]
	G.world.ash = q[3]
	G.world.fogx = q[4]
	G.world.wind = q[5]
	place(0.0)
func sky(rg: int) -> Array:  # an hour and a weather that suit the land; mostly the golden hours
	var hr: float = G.pick([6.3, 6.8, 7.4, 8.5, 10.5, 13.0, 16.0, 17.2, 17.8, 18.4, 18.8, 21.5])
	var w: String = G.pick({0: ["clear", "clear", "snow"], 1: ["clear", "clear", "fog"], 2: ["fog", "clear", "rain"], 4: ["clear", "ash"], 7: ["clear", "fog", "ash"], 9: ["clear", "storm", "clear"]}.get(rg, ["clear", "clear", "clear", "clear", "rain"]))
	return [hr, w]
func shot(k: String, p: Dictionary, o: Dictionary) -> Dictionary:
	var a := sky(int(p.region))
	var d := {"k": k, "key": "%s %d" % [k, int(p.id)], "p": p, "time": a[0], "w": a[1], "way": 1.0 if G.rng.randf() < 0.5 else -1.0, "a": G.rng.randf() * TAU, "len": LONG[k]}
	d.merge(o, true)
	return d
# ---------- the kinds ----------
func m_swoop() -> Dictionary:  # high and wide over a city or a castle, then low and close
	var p := pick(["city", "castle", "castle", "town"])
	return shot("swoop", p, {"r": maxf(p.rad * 1.35, 130.0), "h": G.rng.randf_range(24.0, 46.0)})
func m_ridge() -> Dictionary:  # a flight low over mountains and forests
	var best := {}
	var top := -1.0
	for i in 26:
		var p := pick(["shrine", "dungeon", "giant", "camp", "nest", "castle", "arena"])
		var a := G.rng.randf() * TAU
		var c: Vector3 = p.pos + Vector3(G.rng.randf_range(-700, 700), 0, G.rng.randf_range(-700, 700))
		var d := Vector3(cos(a), 0, sin(a))
		if not Orrun.on_map(c + d * 2600.0) or not Orrun.on_map(c): continue
		var lo := 1e9
		var hi := -1e9
		for j in 14:  # what lies ahead: the wilder the better
			for e: float in [-260.0, 0.0, 260.0]:
				var q := c + d * (j * 170.0) + Vector3(-d.z, 0, d.x) * e
				var g := h(q.x, q.z)
				lo = minf(lo, g)
				hi = maxf(hi, g)
		if hi - lo > top:
			top = hi - lo
			best = shot("ridge", p, {"c": c, "d": d, "v": G.rng.randf_range(48.0, 72.0), "h": G.rng.randf_range(24.0, 48.0)})
	return best
func m_coast() -> Dictionary:  # just above the water, towards the land
	for i in 60:
		var p := pick(["city", "town", "castle", "camp", "shrine"])
		var a := G.rng.randf() * TAU
		var d := Vector3(cos(a), 0, sin(a))
		var c: Vector3 = p.pos - d * (p.rad + 640.0)
		if not Orrun.on_map(c): continue
		var wet := 0
		for j in 10:
			var q := c + d * (j * 52.0)
			if G.world.water_y(Vector3(q.x, G.world.height(q.x, q.z), q.z)) > G.world.height(q.x, q.z) + 0.4: wet += 1
		if wet >= 7: return shot("coast", p, {"c": c, "d": d, "v": 50.0, "w": G.pick(["clear", "clear", "storm"])})
	return {}
func m_rise() -> Dictionary:  # out of the grass, up, and there lies the town
	var p := pick(["town", "city", "castle", "ruin", "arena", "shrine", "giant"])
	var a := G.rng.randf() * TAU
	for i in 16:
		var q: Vector3 = p.pos + Vector3(cos(a), 0, sin(a)) * (p.rad * 1.15 + 45.0)
		if h(q.x, q.z) > 0.8 and absf(h(q.x, q.z) - p.pos.y) < 24.0: return shot("rise", p, {"a": a, "r": p.rad * 1.15 + 45.0, "h": 30.0 + p.rad * 0.22})
		a += TAU / 16
	return {}
func m_orrun() -> Dictionary:  # the Walking Mountain, going away
	for i in 30:
		var p := pick(["town", "castle", "camp", "shrine", "ruin", "city", "dungeon", "giant"])
		var a := G.rng.randf() * TAU
		var d := Vector3(cos(a), 0, sin(a))
		var c: Vector3 = p.pos - d * (p.rad + 60.0)
		if h(c.x, c.z) < 1.0 or not Orrun.on_map(c + d * 2600.0): continue
		var ok := true
		for j in range(1, 12):
			var q := c + d * (j * 90.0)
			if G.world.height(q.x, q.z) > h(c.x, c.z) + 14.0 + j * 5.0 or G.world.height(q.x, q.z) < -14.0: ok = false
		if ok and bare(c, d): return shot("orrun", p, {"c": c, "d": d, "far": G.rng.randf_range(620.0, 1050.0), "look": G.rng.randf() < 0.5, "w": G.pick(["clear", "clear", "clear", "storm", "fog"]), "h": G.rng.randf_range(5.0, 40.0)})
	return {}
func m_great() -> Dictionary:  # one of the seven, seen from the ground
	var b: String = G.pick(BOSS)
	var p := Quests.arena(b)
	return shot("great", p, {"key": "great " + b, "b": b})
func m_stride() -> Dictionary: return _walk("stride", ["giant", "camp", "shrine", "dungeon", "ruin"])
func m_wander() -> Dictionary: return _walk("wander", ["castle", "city", "town", "arena", "shrine"])
func _walk(k: String, types: Array) -> Dictionary:  # an even, open strip of land to walk on
	for i in 50:
		var p := pick(types)
		var a := G.rng.randf() * TAU
		var d := Vector3(cos(a), 0, sin(a))
		var c: Vector3 = p.pos - d * (p.rad + (170.0 if k == "wander" else 90.0)) if k == "wander" else p.pos + d.rotated(Vector3.UP, 1.4) * (p.rad + 90.0)
		var y0 := G.world.height(c.x, c.z)
		var ok := y0 > 1.0 and Orrun.on_map(c)
		for j in range(-4, 9):
			var q := c + d * (j * 6.0)
			if absf(G.world.height(q.x, q.z) - y0) > 3.5 + absf(j) * 0.5 or G.world.height(q.x, q.z) < 0.8: ok = false
		for p2: Dictionary in G.world.places:  # no wall or house in the way either
			if not ok: break
			for j in 5:
				var q := c + d * (j * 10.0 - 6.0)
				if p2.get("sub", "") != "under" and Vector2(p2.pos.x - q.x, p2.pos.z - q.z).length() < maxf(p2.get("rad", 20.0), 14.0) + 16.0: ok = false
		if ok and bare(c, d): return shot(k, p, {"c": c, "d": d})
	return {}
func bare(c: Vector3, d: Vector3) -> bool:  # no tree stands in the picture
	var w := G.world
	var did := {}
	for j in range(-1, 5):
		var q := c + d * (j * 10.0)
		for e: Vector2 in [Vector2(-14, -14), Vector2(14, -14), Vector2(-14, 14), Vector2(14, 14)]:
			var k := Vector2i(floori((q.x + e.x + World.OX) / 128.0), floori((q.z + e.y + World.OZ) / 128.0))
			if did.has(k) or k.x < 0 or k.y < 0 or k.x >= World.CW or k.y >= World.CH: continue
			did[k] = 1
			var rc := Flora.recs(w, k)
			var o := rc.x
			for i in rc.y:
				var v := Vector2(k.x * 128.0 - World.OX + w.trees.decode_u16(o) / 511.0 - c.x, k.y * 128.0 - World.OZ + w.trees.decode_u16(o + 2) / 511.0 - c.z)
				var along := v.x * d.x + v.y * d.z
				if w.trees[o + 5] > 0 and along > -12.0 and along < 44.0 and absf(v.x * d.z - v.y * d.x) < 13.0: return false
				o += 6
	return true
# ---------- who is in it ----------
func dress(id: String, o := {}) -> Rig:
	var d := Mobs.def(id)
	var e := {}
	var a: String = G.pick(d.get("am", [""]))
	if a != "":
		for sl: String in ["chest", "legs", "feet", "hands"]: e[sl] = {"m": a, "tint": d.tint} if d.has("tint") else {"m": a}
		if d.has("helm"): e.head = {"m": a}
	if d.has("wp"): e.weapon = Items.weapon(d.wp[0], "Steel", 0, 10, G.rng)
	if d.has("cape"): e.cape = d.cape
	e.merge(o, true)
	var r := Rig.new()
	add_child(r)
	r.build(d.look, e)
	return r
func place(u: float) -> void:
	var p: Dictionary = s.p
	var c: Vector3 = p.pos
	var e: Vector3
	var l: Vector3
	var fov := 60.0
	var roll := 0.0
	var k := smoothstep(0.0, 1.0, u)
	match s.k:
		"swoop":
			var a: float = s.a + (k * 0.85 + u * 0.12) * s.way
			var far: float = s.r * lerpf(1.3, 0.78, k)
			e = c + Vector3(cos(a) * far, 0, sin(a) * far)
			e.y = maxf(maxf(c.y, 1.0) + s.h * lerpf(2.1, 0.7, k), open_y(e) + 7.0)
			l = c + Vector3(0, 10 + u * 9, 0)
			fov = lerpf(66, 54, u)
			roll = sin(u * PI) * 0.045 * s.way
		"ridge":
			var d: Vector3 = s.d.rotated(Vector3.UP, k * 0.32 * s.way)
			e = s.c + s.d * s.v * t + (d - s.d) * s.v * t * 0.5
			var g := maxf(open_y(e, 30.0), maxf(open_y(e + d * 70.0, 30.0), open_y(e + d * 150.0, 30.0) - 12.0))
			e.y = g + s.h
			l = e + d * 100.0 + Vector3(0, -17.0, 0)
			fov = 68.0
			roll = -0.09 * s.way * sin(u * PI)
		"coast":
			e = s.c + s.d * s.v * t
			e.y = maxf(open_y(e, 12.0), open_y(e + s.d * 40.0, 12.0)) + lerpf(3.2, 13.0, k)
			l = c + Vector3(0, 14.0, 0)
			fov = lerpf(70, 58, u)
			roll = sin(u * TAU) * 0.03
		"rise":
			var a: float = s.a + k * 0.22 * s.way
			e = c + Vector3(cos(a), 0, sin(a)) * s.r
			e.y = h(e.x, e.z) + lerpf(1.1, s.h, smoothstep(0.08, 1.0, u))
			l = c + Vector3(0, lerpf(16.0, 5.0, k), 0)
			fov = 58.0
		"orrun":
			e = s.c + s.d * lerpf(0.0, 26.0, u) + Vector3(-s.d.z, 0, s.d.x) * lerpf(-14.0, 14.0, u) * s.way
			e.y = maxf(open_y(e, 10.0) + 2.0 + s.h * (0.6 + 0.4 * k), 3.0)
			if Orrun.here(): l = Orrun.one.global_position + Vector3(0, lerpf(120.0, 195.0, k), 0)
			else: l = s.c + s.d * s.far + Vector3(0, 150, 0)
			fov = lerpf(64, 50, k)
		"great":
			var b: float = s.a * 0.12 + 0.5 * s.way - k * 0.5 * s.way
			var T: float = 1.8 * (body.S if body else 5.0)
			var o := c + Vector3(0, 0, -8)
			o.y = G.world.height(o.x, o.z)
			e = o + Vector3(sin(b), 0, cos(b)) * T * lerpf(1.35, 0.95, k)
			e.y = h(e.x, e.z) + lerpf(0.9, T * 0.32, k)
			l = o + Vector3(0, T * lerpf(0.42, 0.72, k), 0)
			fov = 56.0
		"stride":
			var o: Vector3 = s.c + s.d * 4.4 * t
			var r: Vector3 = Vector3(-s.d.z, 0, s.d.x) * float(s.way)
			e = s.c + s.d * lerpf(20.0, 27.0, u) + r * lerpf(8.0, 5.5, u)
			e.y = h(e.x, e.z) + lerpf(0.8, 1.6, u)
			l = o + Vector3(0, h(o.x, o.z) - o.y + 4.4, 0)
			fov = 62.0
		"wander":
			var o: Vector3 = s.c + s.d * 1.5 * t
			o.y = h(o.x, o.z)
			var r: Vector3 = Vector3(-s.d.z, 0, s.d.x) * float(s.way)
			e = o - s.d * lerpf(3.4, 7.0, k) + r * lerpf(1.1, 2.4, k)
			e.y = maxf(h(e.x, e.z), o.y) + lerpf(1.0, 3.6, k)
			l = o + s.d * 12.0 + Vector3(0, lerpf(2.0, 4.0, k), 0)
			fov = 56.0
	if y < -1e8: y = e.y
	y = lerpf(y, e.y, 1.0 - exp(-get_process_delta_time() * 1.6))  # no bumps in the flight
	e.y = maxf(y, h(e.x, e.z) + (2.6 if s.k in ["ridge", "swoop", "coast"] else 0.7))
	cam.global_position = e
	cam.look_at(l)
	cam.rotate_object_local(Vector3.UP, 0.16)  # it stands right of the menu
	cam.rotate_object_local(Vector3.BACK, roll + sin(all * 0.6) * 0.005)
	cam.fov = fov
func cast() -> void:  # once the land is there
	match s.k:
		"orrun":
			Orrun.quick = true
			var o := Orrun.bring(s.c + s.d * s.far, s.c + s.d * (s.far + 1000.0) + Vector3(-s.d.z, 0, s.d.x) * 320.0 * s.way)
			o.look_t = 3.0 if s.look else 60.0
			o.rig.phase = G.rng.randf() * TAU
		"great":
			body = dress("boss:" + s.b)
			var o: Vector3 = s.p.pos + Vector3(0, 0, -8)
			body.position = Vector3(o.x, G.world.height(o.x, o.z), o.z)
			body.rotation.y = PI + 0.15 * s.way
			body.combat = true
		"stride":
			body = dress("giant")
			body.speed = 4.4
		"wander":
			body = dress("bandit", {"cape": G.pick([Color(0.45, 0.07, 0.06), Color(0.1, 0.2, 0.32), Color(0.16, 0.24, 0.12), Color(0.3, 0.26, 0.2)]), "chest": {"m": G.pick(["Steel", "Leather", "Iron"])}})
			body.speed = 1.5
	if body: walk()
func walk() -> void:
	if s.k in ["stride", "wander"]:
		var o: Vector3 = s.c + s.d * body.speed * t
		body.position = Vector3(o.x, G.world.height(o.x, o.z), o.z)
		body.rotation.y = atan2(-s.d.x, -s.d.z)
func tick(dt: float) -> void:
	all += dt
	if s.is_empty(): next()
	var shade: ColorRect = G.ui.shade if G.ui else null
	if not up:  # black: the next place is being made ready
		dark += dt
		place(0.0)
		G.world.w_t = 9.0
		var busy := 0
		for k: Variant in G.world.busy:
			if not k is int or Vector2(G.world.places[k].x - cam.global_position.x, G.world.places[k].z - cam.global_position.z).length() < 420: busy += 1
		if dark > 0.7 and (busy == 0 or dark > 4.0):
			up = true
			cast()
		return
	t += dt
	var u := clampf(t / (s.len + 0.8), 0, 1)
	G.world.w_t = 9.0
	place(u)
	if body:
		walk()
		body.tick(dt)
		if s.k == "great" and t > 2.4 and body.act == "" and not s.has("did"):
			s.did = 1
			body.play("roar", 2.6)
	if shade:
		var out: bool = t > s.len
		shade.color.a = move_toward(shade.color.a, 1.0 if out else 0.0, dt * (1.6 if out else 1.1))
		if out and shade.color.a >= 1.0: next()
