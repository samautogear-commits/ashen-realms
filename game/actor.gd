class_name Actor extends CharacterBody3D
# Anything with health. Damage, blocking, status effects and death live here.
var nm := "?"
var lv := 1
var hp := 50.0
var mhp := 50.0
var mp := 50.0
var mmp := 50.0
var sp := 100.0
var msp := 100.0
var team := "beast"
var rig: Rig
var rad := 0.4
var tall := 1.8
var dead := false
var keep := false
var fx := {}
var stag := 0.0
var res := {}
var armor := 0.0
var blocking := false
var parry := 0.0
var safe := 0.0
var knock := Vector3.ZERO
var last_hit: Actor
var poise := 1.0
var boss := ""
var shield_hp := 0.0
var glow_t := 0.0
var glow_c := Color.WHITE
var uid := 0
var remote := false  # lives in another player's game, only shown here
const FRIEND := {"civil": ["player", "civil"], "player": ["player", "civil"], "undead": ["undead", "necro"], "necro": ["undead", "necro", "cult"], "cult": ["cult", "necro"]}
func _enter_tree() -> void:
	G.actors.append(self)
func _exit_tree() -> void:
	G.actors.erase(self)
static func foes(a: Actor, b: Actor) -> bool:
	if G.on and a.team == "player" and b.team == "player" and a != b:
		var x := G.net.pid_of(a)
		var y := G.net.pid_of(b)
		return x != y and x != 0 and y != 0 and G.net.hostile(x, y)
	if G.on and (a.has_meta("guard") or b.has_meta("guard")):  # hired guards know their own guild
		var h := a if a.has_meta("guard") else b
		var o := b if h == a else a
		if o.team == "player" and G.net.info.get(G.net.pid_of(o), {}).get("guild", "") == h.get_meta("guard"):
			return false
	if a.has_meta("spar") and b == G.player or b.has_meta("spar") and a == G.player: return true
	if a == b or a.fx.has("charm") != b.fx.has("charm") and a.team == b.team:
		return a != b
	return b.team not in FRIEND.get(a.team, [a.team])
func mid() -> Vector3:
	return global_position + Vector3(0, tall * 0.55, 0)
func setup_body(r: float, h: float) -> void:
	rad = r
	tall = h
	var c := CollisionShape3D.new()
	var s := CapsuleShape3D.new()
	s.radius = minf(r, h * 0.45)
	s.height = h
	c.shape = s
	c.position.y = h * 0.5 + 0.05
	add_child(c)
	collision_layer = 2
	collision_mask = 1
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
func speed_mul() -> float:
	return 0.0 if fx.has("frozen") or fx.has("root") and self != G.player else (0.3 if fx.has("root") else 1.0) * (0.55 if fx.has("chill") else 1.0) * (1.25 if fx.has("swift") else 1.0)
func can_act() -> bool:
	return not dead and stag <= 0 and not fx.has("frozen")
func status(n: String, t: float, v := 0.0, from: Actor = null) -> void:
	if dead:
		return
	if remote:
		if from == null or not from.remote:
			G.net.stat(self, n, t, v)
		return
	if boss != "" and n in ["frozen", "fear", "charm", "root", "calm"]:
		t *= 0.25
	if n == "frozen":
		Fx.burst(mid(), Color(0.6, 0.85, 1), 20, 3, 0.12)
		glow_c = Color(0.5, 0.8, 1, 0.55)
	fx[n] = {"t": maxf(t, fx.get(n, {"t": 0.0}).t), "v": maxf(v, fx.get(n, {"v": 0.0}).v), "tick": 0.5, "from": from}
func take(d: float, type := "phys", from: Actor = null, o := {}) -> float:
	if dead or safe > 0 or (self == G.player and G.game.god):
		return 0.0
	if G.on and not o.has("net"):
		if from and from.remote:  # the blow counts in the game it came from, here it is only seen
			return 0.0
		if remote:
			return G.net.hit(self, d, type, from, o)
	var pl := self == G.player
	var dir := (global_position - from.global_position).normalized() if from else Vector3.BACK
	dir.y = 0
	var col := Color(1, 0.95, 0.85)
	var crit: bool = o.get("crit", false)
	if type == "phys" or o.get("weapon", false):
		var facing := from == null or (-global_basis.z).dot(-dir) > 0.25
		if (blocking or parry > 0) and facing and not o.get("nob", false):
			if parry > 0:
				G.sfx("parry", mid())
				Fx.sparks(mid() - global_basis.z * 0.6, Color(1, 0.75, 0.35), 34, 9, -global_basis.z + Vector3.UP, 90)
				Fx.light(mid() - global_basis.z * 0.7, Color(1, 0.8, 0.45), 6, 0.2, 5)
				Look.hot(mid() - global_basis.z * 0.6, 1.4, -0.7, 0.3)
				if from and not o.get("proj", false):
					from.stagger(1.5 if from.boss == "" else 0.6)
				if pl:
					G.player.gain("block", 14)
					G.player.shake(0.15)
					G.say("Parried!", Color(1, 0.85, 0.5))
				return 0.0
			var c := d * (0.75 if not o.get("heavy", false) else 1.4) * (1.0 - (G.player.pk("blk") if pl else 0.0))
			if sp >= c * 0.5:
				sp -= c * 0.5
				d *= 0.22 if not o.get("heavy", false) else 0.45
				G.sfx("block", mid())
				Fx.sparks(mid() - global_basis.z * 0.6, Color(1, 0.65, 0.25), 14, 6, -global_basis.z + Vector3.UP, 80)
			else:
				blocking = false
				stagger(0.9)
				d *= 0.8
			if pl:
				G.player.gain("block", 5)
		var ar = armor + (fx.stone.v if fx.has("stone") else 0.0)
		d *= 1.0 - minf(0.8, ar / (ar + 55.0 + lv * 5.0)) * (0.5 if o.get("pierce", false) else 1.0)
	if type != "phys":
		d *= 1.0 - clampf(res.get(type, 0.0), -1.0, 0.85)
		if fx.has("fireward") and type == "fire":
			d *= 0.4
		col = {"fire": Color(1, 0.55, 0.2), "frost": Color(0.55, 0.85, 1), "shock": Color(0.8, 0.7, 1), "poison": Color(0.55, 0.95, 0.35), "holy": Color(1, 0.95, 0.6), "dark": Color(0.75, 0.45, 0.95), "blood": Color(1, 0.3, 0.35), "arcane": Color(0.65, 0.65, 1)}.get(type, col)
	# elemental combinations
	if fx.has("frozen") and type == "phys" and (o.get("heavy", false) or crit):
		d *= 2.0
		fx.erase("frozen")
		Fx.impact(mid(), "frost", Color(0.7, 0.9, 1), 1.6)
		G.sfx("frost", mid())
		Fx.number(mid() + Vector3(0, 0.9, 0), "SHATTER", Color(0.6, 0.9, 1), true)
	if type == "shock" and (fx.has("chill") or (G.world.wet > 0.5 and not G.inside)):
		d *= 1.35
		Fx.burst(mid(), Color(0.8, 0.8, 1), 14, 6, 0.06)
	if type == "frost" and fx.has("burn"):
		fx.erase("burn")
		d *= 1.4
		Fx.burst(mid(), Color(0.8, 0.8, 0.85), 24, 3, 0.3, 1.0, 1.0, false)
	if type == "fire" and fx.has("poison"):
		fx.erase("poison")
		d *= 1.6
		Fx.burst(mid(), Color(0.6, 1, 0.3), 30, 6, 0.14)
	if fx.has("mark"):
		d *= 1.0 + fx.mark.v
	if pl:
		d *= [0.6, 1.0, 1.5][G.cfg.get("diff", 1)] if not G.on else 1.0
	if pl and from and from.has_meta("spar"): d = minf(d, mhp * [0.07, 0.11, 0.17][from.get_meta("spar")] * (1.5 if o.get("heavy", false) else 1.0))
	if shield_hp > 0:
		var a := minf(shield_hp, d)
		shield_hp -= a
		d -= a
		Fx.burst(mid(), Color(0.5, 0.7, 1), 8, 3, 0.08)
		if d <= 0.01:
			return 0.0
	hp -= d
	last_hit = from if from else last_hit
	if rig:
		rig.hurt = 1.0
	if not o.get("quiet", false):
		glow_t = 0.12
		glow_c = Color(1, 0.5, 0.4, 0.6)
	if from == G.player or pl or (from and from.keep) or keep:
		Fx.number(mid() + Vector3(0, tall * 0.35, 0), str(int(ceilf(d))), Color(1, 0.35, 0.3) if pl else col, crit)
	if type == "phys":
		Fx.burst(mid(), look_blood(), 9 + int(crit) * 10, 3.5, 0.06, 0.6, -10, false)
		if crit and look_blood().r < 0.6: Fx.mark(global_position + dir * 0.7, 0.7, "blood", 10.0)
		elif look_blood().g > 0.5 and look_blood().b < 0.4: Fx.sparks(mid(), Color(1, 0.6, 0.25), 10, 5)
	if from and o.get("knock", 0.0) > 0 and boss == "":
		knock += dir * o.knock / maxf(tall * 0.55, 0.6)
	var pw: float = d / mhp * (2.4 if o.get("heavy", false) else 1.0) / poise
	if hp > 0 and (pw > 0.24 or (o.get("heavy", false) and boss == "" and tall < 2.6)):
		stagger(0.65)
	if has_meta("spar") and hp < mhp * 0.12:  # a friendly fight ends while everybody is still standing
		hp = mhp * 0.12
		G.game.spar_end(1)
		return d
	if pl and G.game.rival and G.game.spar_t > 0 and hp < mhp * 0.15:
		hp = mhp * 0.15
		G.game.spar_end(-1)
		return d
	hurt_by(from, d)
	if pl and hp <= 0 and G.on and G.net.duel != 0 and G.net.pid_of(from) == G.net.duel:  # a duel ends before anyone dies
		hp = mhp * 0.25
		G.net.duel = 0
		G.net.send("dlose", [])
		return d
	if hp <= 0:
		die(from)
	return d
func look_blood() -> Color:
	var l: Dictionary = rig.look if rig else {}
	return Color(0.85, 0.8, 0.7) if l.get("bony", false) else Color(0.9, 0.6, 0.2) if l.get("rocks", 0) > 0 or l.get("layer", 36) == 41 else Color(0.45, 0.02, 0.02)
func hurt_by(_f: Actor, _d: float) -> void:
	pass
func stagger(t: float) -> void:
	if dead or (boss != "" and t < 1.0 and G.rng.randf() < 0.75):
		return
	if remote:
		G.net.mset(self, "stag", t)
	elif G.on and self is Mob:
		G.net.mev(self as Mob, "pl", ["stagger", t])
	stag = maxf(stag, t)
	if rig:
		rig.play("stagger", t)
func heal(v: float) -> void:
	if remote:
		G.net.heal(self, v)
	else:
		hp = minf(mhp, hp + v)
	Fx.burst(mid(), Color(0.5, 1, 0.6), 16, 1.6, 0.09, 0.9, 1.5)
func die(_from: Actor) -> void:
	pass
func tick_fx(dt: float) -> void:
	stag = maxf(0, stag - dt)
	safe = maxf(0, safe - dt)
	parry = maxf(0, parry - dt)
	knock = knock.lerp(Vector3.ZERO, 1.0 - exp(-dt * 7))
	glow_t -= dt
	for n: String in fx.keys():
		var f: Dictionary = fx.get(n, {})
		if f.is_empty():
			continue
		f.t -= dt
		f.tick -= dt
		if f.tick <= 0 and n in ["burn", "poison", "regen", "bleed"]:
			f.tick = 0.6
			var src: Actor = f.from if is_instance_valid(f.from) else null
			if n == "regen":
				hp = minf(mhp, hp + f.v)
				Fx.burst(mid(), Color(0.5, 1, 0.6), 3, 1.2, 0.08, 0.8, 1.0)
			else:
				take(f.v, {"burn": "fire", "poison": "poison", "bleed": "blood"}[n], src, {"quiet": true, "net": 1})
				if not dead:
					Fx.burst(mid(), {"burn": Color(1, 0.5, 0.15), "poison": Color(0.5, 0.9, 0.3), "bleed": Color(0.6, 0, 0)}[n], 6, 1.6, 0.07, 0.6, 2.0 if n == "burn" else -4.0, n != "bleed")
					if n == "burn": Fx.spray(mid() + Vector3(0, tall * 0.1, 0), Fx._quad(tall * 0.42, Fx.puff(Color(1, 0.42, 0.1), 1.0, 0.75)), 7, 0.7, 0.8, 2.2, {"from": tall * 0.22, "ex": 0.2})
			if dead:
				return
		if f.t <= 0:
			fx.erase(n)
	tint()
func tint() -> void:
	if rig:
		var c := Color(1, 1, 1, 0)
		if fx.has("frozen"):
			c = Color(0.45, 0.75, 1, 0.6)
		elif glow_t > 0:
			c = glow_c
		elif fx.has("stone"):
			c = Color(0.5, 0.5, 0.45, 0.25)
		rig.mi.set_instance_shader_parameter("flash", c)
		rig.mi.set_instance_shader_parameter("fade", 0.35 if fx.has("invis") else rig.look.get("fade", 1.0))
func remove() -> void:
	queue_free()
