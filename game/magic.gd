class_name Magic
# Spells: school, form, tier, mana cost, power and form-specific values. Each form is one behaviour in cast().
const SCH := ["Fire", "Frost", "Lightning", "Healing", "Necromancy", "Summoning", "Illusion", "Teleportation", "Blood", "Nature", "Shadow", "Gravity", "Dragon"]
const COL := {"Fire": Color(1, 0.45, 0.12), "Frost": Color(0.5, 0.82, 1), "Lightning": Color(0.75, 0.7, 1), "Healing": Color(1, 0.92, 0.55), "Necromancy": Color(0.45, 0.95, 0.6), "Summoning": Color(0.7, 0.5, 1), "Illusion": Color(1, 0.6, 0.9), "Teleportation": Color(0.4, 0.6, 1), "Blood": Color(0.9, 0.1, 0.15), "Nature": Color(0.5, 0.9, 0.3), "Shadow": Color(0.5, 0.3, 0.75), "Gravity": Color(0.55, 0.5, 0.85), "Dragon": Color(1, 0.75, 0.3)}
const EL := {"Fire": "fire", "Frost": "frost", "Lightning": "shock", "Healing": "holy", "Necromancy": "dark", "Blood": "blood", "Nature": "poison", "Shadow": "dark", "Gravity": "arcane", "Dragon": "fire", "Teleportation": "arcane", "Illusion": "arcane", "Summoning": "arcane"}
static var S := {}
const T := [
	["Ember Dart", 0, "bolt", 0, 12, 18, "Throws a bolt of flame that sets targets alight."], ["Flame Spray", 0, "spray", 0, 10, 13, "A short cone of fire."], ["Blazing Orb", 0, "ball", 2, 30, 38, "Explodes on impact."], ["Ring of Cinders", 0, "nova", 2, 34, 34, "Fire bursts outward from you."], ["Meteor Shower", 0, "rain", 4, 85, 52, "Calls burning stone from the sky onto the target area."], ["Emberskin", 0, "cloak", 1, 25, 8, "Enemies near you burn for 30 seconds."],
	["Ice Thorn", 1, "bolt", 0, 13, 17, "A shard of ice that slows."], ["Frostbreath", 1, "spray", 1, 14, 14, "A cone of cold that slows."], ["Ice Prison", 1, "freeze", 2, 32, 14, "Freezes one enemy solid. Heavy blows shatter it."], ["Glacial Nova", 1, "nova", 2, 36, 28, "Chills everything around you."], ["White Gale", 1, "rain", 3, 66, 26, "A storm of ice over the target area."], ["Ice Armour", 1, "stone", 1, 28, 35, "Hardens your skin for 60 seconds."],
	["Static Dart", 2, "bolt", 0, 11, 16, "A fast crackling bolt."], ["Leaping Lightning", 2, "chain", 2, 30, 26, "Leaps between up to five enemies."], ["Sky Hammer", 2, "nova", 1, 26, 22, "Staggers everything around you."], ["Thousand Bolts", 2, "rain", 4, 80, 44, "Bolts strike enemies in a wide area."], ["Static Cloak", 2, "cloak", 2, 32, 11, "Shocks nearby enemies for 30 seconds."], ["Smite the Heavens", 2, "smite", 3, 48, 85, "One enormous bolt from above."],
	["Mend", 3, "heal", 0, 18, 40, "Restores health."], ["Greater Heal", 3, "heal", 2, 42, 120, "Restores much health."], ["Renewal", 3, "regen", 1, 26, 6, "Heals steadily for 15 seconds."], ["Circle of Mercy", 3, "healall", 2, 50, 70, "Heals you and every ally nearby."], ["Dawnlight", 3, "bolt", 1, 18, 24, "Holy light. The undead fear it."], ["Shelter of Light", 3, "ward", 2, 36, 80, "A shield of light that absorbs damage."],
	["Raise Fallen", 4, "raise", 1, 34, 1, "Raises a dead enemy to fight for you."], ["Skeletal Army", 4, "summon", 3, 78, 4, "Four skeletons rise and serve you.", "skeleton"], ["Bone Spear", 4, "bolt", 1, 18, 28, "Pierces with splintered bone."], ["Grave Chill", 4, "spray", 1, 16, 15, "A cone of deathly cold."], ["Corpse Burst", 4, "corpse", 2, 30, 60, "Detonates nearby corpses."], ["Death Mark", 4, "mark", 2, 26, 0.35, "The target takes 35% more damage."],
	["Summon Ghost Wolf", 5, "summon", 0, 26, 1, "Calls a spirit wolf.", "wolf"], ["Summon Flame Elemental", 5, "summon", 2, 48, 1, "Calls a fire elemental.", "firele"], ["Summon Frost Elemental", 5, "summon", 2, 48, 1, "Calls a frost elemental.", "icele"], ["Summon Guardian", 5, "summon", 3, 70, 1, "Calls a clockwork guardian.", "guardian"], ["Call the Pack", 5, "summon", 2, 52, 3, "Calls three spirit wolves.", "wolf"], ["Bind Demon", 5, "summon", 4, 100, 1, "Binds a pit demon to your will.", "demon"],
	["Unseen", 6, "invis", 2, 44, 18, "You fade from sight until you strike."], ["Red Mist", 6, "charm", 1, 28, 14, "The target attacks its own friends."], ["Terror", 6, "fear", 1, 26, 8, "Enemies nearby flee."], ["Soothe", 6, "calm", 0, 18, 20, "Enemies nearby lose interest in you."], ["Mirror Selves", 6, "summon", 3, 55, 2, "Two reflections fight beside you.", "mirror"], ["Phantasmal Blade", 6, "bolt", 1, 17, 25, "A blade that is not there."],
	["Short Step", 7, "blink", 0, 14, 11, "Step instantly forward."], ["Far Step", 7, "blink", 2, 26, 24, "Step a long way forward."], ["Way Home", 7, "recall", 1, 60, 0, "Return to the last settlement you visited."], ["Displace", 7, "swap", 1, 22, 0, "Trade places with the target."], ["Send Away", 7, "banish", 3, 50, 90, "Tears a target out of the world. Deadly to summoned things."], ["Rift Bolt", 7, "bolt", 1, 16, 24, "A bolt of folded space."],
	["Life Drain", 8, "drain", 1, 16, 22, "Steals health from the target."], ["Blood Spear", 8, "bolt", 1, 8, 34, "Costs some of your own health."], ["Crimson Nova", 8, "nova", 3, 30, 48, "Bursts outward. Costs health."], ["Transfusion", 8, "manaheal", 1, 0, 60, "Turns 25% of your health into mana."], ["Haemorrhage", 8, "bleed", 2, 26, 9, "The target bleeds for 12 seconds."], ["Blood Ward", 8, "ward", 2, 22, 95, "A shield bought with health."],
	["Venom Spit", 9, "bolt", 0, 11, 13, "Poisons the target."], ["Grasping Roots", 9, "root", 1, 22, 6, "Roots hold enemies in the target area."], ["Coat of Bark", 9, "stone", 1, 26, 40, "Tough as oak for 60 seconds."], ["Wolfskin", 9, "form", 3, 70, 45, "Become a werewolf for 45 seconds."], ["Angry Bees", 9, "rain", 2, 42, 17, "Stinging insects fill the target area."], ["Call of the Wild", 9, "summon", 2, 50, 1, "A great bear answers.", "bear"],
	["Shadow Bolt", 10, "bolt", 0, 12, 19, "A bolt of living dark."], ["Shadow Step", 10, "behind", 2, 26, 0, "Appear behind the target."], ["Creeping Dark", 10, "root", 2, 30, 7, "Shadows pin enemies in place."], ["Umbral Nova", 10, "nova", 2, 34, 36, "Darkness bursts outward."], ["Night's Veil", 10, "invis", 1, 30, 10, "A short invisibility."], ["Siphon Soul", 10, "drain", 2, 24, 34, "Steals life and mana."],
	["Great Shove", 11, "push", 0, 14, 12, "Hurls enemies away."], ["Singularity", 11, "pull", 2, 40, 22, "Drags enemies into a crushing point."], ["Crush", 11, "smite", 2, 34, 58, "Enormous weight on one target."], ["Featherfall", 11, "feather", 0, 12, 40, "Fall slowly and jump high."], ["Shatterquake", 11, "quake", 3, 56, 55, "Breaks the ground around you."], ["Orbiting Stones", 11, "cloak", 1, 28, 12, "Stones circle you and strike."],
	["Wyrm's Breath", 12, "spray", 2, 26, 38, "You breathe fire as they do."], ["Wyrm's Bellow", 12, "push", 1, 22, 26, "A roar that throws enemies back."], ["Scales of the Ancients", 12, "stone", 3, 45, 90, "Drakescale skin for 60 seconds."], ["Starfall", 12, "rain", 4, 95, 68, "The oldest spell still spoken."], ["Wyrmheart", 12, "regen", 3, 46, 15, "Burning vigour for 15 seconds."], ["Call the Ashen Wing", 12, "summon", 4, 120, 1, "A young dragon fights for you.", "drake"]]
static func setup() -> void:
	for a: Array in T:
		S[a[0]] = {"n": a[0], "s": SCH[a[1]], "f": a[2], "t": a[3], "c": a[4], "p": a[5], "d": a[6], "x": a[7] if a.size() > 7 else ""}
static func random_spell(lv: int, r: RandomNumberGenerator) -> String:
	var a: Array = []
	for k: String in S:
		if S[k].t * 6 <= lv + 3:
			a.append(k)
	return G.pick(a, r)
static func col(n: String) -> Color:
	return COL[S[n].s]
static func aim_point(c: Actor, dir: Vector3, rng := 40.0) -> Vector3:
	var a := c.global_position + Vector3(0, c.tall * 0.85, 0)
	var q := PhysicsRayQueryParameters3D.create(a, a + dir * rng, 1)
	var h := c.get_world_3d().direct_space_state.intersect_ray(q)
	return h.position if h else a + dir * rng
static func target(c: Actor, dir: Vector3, rng := 32.0) -> Actor:
	var best: Actor
	var bs := 0.9
	for a in G.actors:
		if not a.dead and a != c and Actor.foes(c, a):
			var v := a.mid() - c.mid()
			var d := v.length()
			if d < rng:
				var s := v.normalized().dot(dir) - d * 0.0015
				if s > bs - minf(a.rad, 1.5) / maxf(d, 1) * 0.5:
					bs = s
					best = a
	return best
static func near(p: Vector3, r: float, c: Actor) -> Array[Actor]:
	var o: Array[Actor] = []
	for a in G.actors:
		if not a.dead and Actor.foes(c, a) and a.global_position.distance_to(p) < r + a.rad:
			o.append(a)
	return o
static func strike(a: Actor, d: float, el: String, c: Actor, o := {}) -> void:
	if c and c.remote:
		return
	a.take(d, el, c, o)
	if a.dead:
		return
	match el:
		"fire":
			a.status("burn", 3.0, d * 0.09, c)
		"frost":
			a.status("chill", 3.5)
		"poison":
			a.status("poison", 5.0, d * 0.12, c)
		"shock":
			a.mp = maxf(0, a.mp - d * 0.5)
static func cast(c: Actor, n: String, dir: Vector3, mul := 1.0, free := false) -> bool:
	var s: Dictionary = S[n]
	var el: String = EL[s.s]
	var co: Color = COL[s.s]
	var p: float = s.p
	var hand := c.global_position + Vector3(0, c.tall * 0.78, 0) + dir * (c.rad + 0.3)
	var pow_ := p * mul
	if s.s == "Blood" and c == G.player and not free and s.f in ["bolt", "nova", "ward"]:
		c.hp = maxf(1, c.hp - c.mhp * 0.06)
	G.sfx({"Fire": "fire", "Dragon": "fire", "Frost": "frost", "Lightning": "shock", "Healing": "heal", "Teleportation": "blink", "Nature": "swing"}.get(s.s, "dark"), hand, -3)
	if c.remote and s.f not in ["bolt", "ball", "spray", "nova", "quake", "chain", "rain", "smite", "push"]:  # seen from outside, the rest is only light
		Fx.ring(c.global_position, co, 0.6, 2.2, 0.7)
		Fx.burst(c.mid(), co, 26, 3, 0.12)
		return true
	if s.t >= 2 and s.f not in ["nova", "quake", "rain", "push", "pull", "healall", "ward", "root"]:
		Fx.ring(c.global_position, co, 0.7, 1.5, 0.9)
	match s.f:
		"bolt":
			shoot(c, hand, dir * (46.0 if s.s == "Lightning" else 32.0), {"d": pow_, "el": el, "c": co})
		"ball":
			shoot(c, hand, dir * 24.0, {"d": pow_, "el": el, "c": co, "r": 4.5, "sz": 0.34})
		"spray":
			for i in 9:
				var v := dir.rotated(Vector3.UP, (i - 4) * 0.075) + Vector3(0, G.rng.randf_range(-0.06, 0.06), 0)
				shoot(c, hand, v * G.rng.randf_range(13, 18), {"d": 0.0, "el": el, "c": co, "life": 0.55, "sz": 0.3, "ghost": true})
			Fx.light(hand + dir * 3.0, co, 9, 0.5, 4)
			if el == "fire":
				Fx.embers(hand + dir * 4.0, co, 14, 2.0)
				Look.hot(hand + dir * 4.0, 2.4, 0.8, 0.9)
				Fx.mark(hand + dir * 5.5, 1.5, "burn", 7.0)
			elif el == "frost": Fx.mark(hand + dir * 5.0, 1.7, "ice", 7.0)
			for a in near(c.global_position, 9.0, c):
				if (a.mid() - c.mid()).normalized().dot(dir) > 0.72:
					strike(a, pow_, el, c)
		"nova":
			nova_fx(c.global_position, c.mid(), el, co, 8.0)
			G.sfx("boom", c.mid(), -8, 1.4)
			for a in near(c.global_position, 8.0, c):
				strike(a, pow_, el, c, {"knock": 6.0})
				if n == "Sky Hammer" and not c.remote:
					a.stagger(1.0)
		"quake":
			quake(c, c.global_position, 11.0, pow_, "phys")
		"chain":
			var a := target(c, dir)
			if not a:
				return false
			var fr := hand
			var hit: Array = []
			for i in 5:
				Fx.bolt(fr, a.mid(), co)
				strike(a, pow_ * pow(0.85, i), el, c)
				hit.append(a)
				fr = a.mid()
				var nx: Actor = null
				for b in near(a.global_position, 10, c):
					if b not in hit:
						nx = b
						break
				if not nx:
					break
				a = nx
		"rain":
			var t := target(c, dir)
			var q := t.global_position if t else aim_point(c, dir)
			var ice = s.s == "Frost"
			Fx.ring(q, co, 7.0, 7.5, 2.4)
			for i in 12: G.game.get_tree().create_timer(0.25 + i * 0.19).timeout.connect(func() -> void:
				if not is_instance_valid(c):
					return
				var a := q + Vector3(G.rng.randf_range(-5.5, 5.5), 0, G.rng.randf_range(-5.5, 5.5))
				a.y = G.floor_y(a)
				var fs := near(q, 8, c)
				if fs.size() > 0 and i % 2 == 0:
					a = fs[i % fs.size()].global_position
				if s.s == "Lightning":
					Fx.bolt(a + Vector3(0, 26 if not G.inside else 6, 0), a, co, 0.3)
					G.sfx("shock", a)
					for b in near(a, 2.6, c):
						strike(b, pow_ * 0.5, el, c)
				elif s.s == "Nature":
					Fx.burst(a + Vector3(0, 1, 0), Color(0.3, 0.35, 0.1), 16, 3, 0.07, 0.6, 0, false)
					for b in near(a, 3.0, c):
						strike(b, pow_ * 0.5, el, c)
				else: shoot(c, a + Vector3(3, 20 if not G.inside else 5, 2), Vector3(-3, -20 if not G.inside else -5, -2).normalized() * 30, {"d": pow_ * (0.5 if ice else 0.75), "el": el, "c": co, "r": 3.2, "sz": 0.55 if not ice else 0.25, "life": 2.0}))
		"smite":
			var a := target(c, dir)
			if not a:
				return false
			Fx.bolt(a.global_position + Vector3(0, 24 if not G.inside else 6, 0), a.mid(), co, 0.5)
			Fx.light(a.mid(), co, 16, 0.5, 6)
			Fx.impact(a.global_position + Vector3(0, 0.3, 0), el, co, 1.8)
			G.sfx("boom", a.mid(), -4, 1.2)
			strike(a, pow_, el, c, {"heavy": true})
			if s.s == "Gravity":
				if not c.remote:
					a.stagger(1.2)
				Break.smash(a.global_position, 2.5)
		"freeze":
			var a := target(c, dir)
			if not a:
				return false
			Fx.bolt(hand, a.mid(), co, 0.06, false)
			Fx.impact(a.mid(), "frost", co, 1.4)
			strike(a, pow_, el, c)
			a.status("frozen", 5.0 * mul)
		"heal":
			c.heal(pow_)
		"regen":
			c.status("regen", 15, pow_)
		"healall":
			Fx.ring(c.global_position, co, 1, 9, 0.8)
			for a in G.actors:
				if not a.dead and not Actor.foes(c, a) and a.global_position.distance_to(c.global_position) < 10:
					a.heal(pow_)
		"ward":
			c.shield_hp = maxf(c.shield_hp, pow_)
			Fx.ring(c.global_position, co, 0.6, 1.6, 0.8)
		"stone":
			c.status("stone", 60, pow_)
		"cloak":
			c.status("cloak", 30, pow_, c)
			c.fx.cloak.el = el
			c.fx.cloak.c = co
		"invis":
			c.status("invis", p * mul)
		"feather":
			c.status("feather", p)
		"mark":
			var a := target(c, dir)
			if not a:
				return false
			a.status("mark", 15, p)
			Fx.ring(a.global_position, co, 0.6, 1.6, 0.8)
		"bleed":
			var a := target(c, dir)
			if not a:
				return false
			a.status("bleed", 12, pow_ * 0.6, c)
			Fx.bolt(hand, a.mid(), co, 0.06)
		"charm":
			var a := target(c, dir)
			if not a:
				return false
			a.status("charm", p * mul)
			Fx.burst(a.mid(), co, 24, 3, 0.12)
		"fear", "calm":
			Fx.ring(c.global_position, co, 1, 12, 0.7)
			for a in near(c.global_position, 12, c):
				a.status(s.f, p * mul)
		"drain":
			var a := target(c, dir, 24)
			if not a:
				return false
			Fx.bolt(a.mid(), hand, co, 0.12)
			var h := a.hp
			strike(a, pow_, el, c)
			var g := maxf(0, h - a.hp) if not a.remote else pow_
			c.heal(g * 0.7)
			if n == "Siphon Soul":
				c.mp = minf(c.mmp, c.mp + g * 0.5)
		"manaheal":
			if c.hp < c.mhp * 0.3:
				return false
			c.hp -= c.mhp * 0.25
			c.mp = minf(c.mmp, c.mp + c.mmp * 0.6)
		"root":
			var t := target(c, dir)
			var q := t.global_position if t else aim_point(c, dir, 25)
			Fx.ring(q, co, 1, 6, 0.8)
			for a in near(q, 6, c):
				a.status("root", p * mul)
				strike(a, 8 * mul, el, c)
		"push":
			Fx.wave(c.global_position, co, 9, 0.5)
			Fx.burst(c.global_position + Vector3(0, 0.3, 0), Color(0.5, 0.46, 0.4), 20, 9, 0.3, 0.8, 0, false)
			if s.s == "Dragon":
				G.sfx("roar", c.mid(), -4, 1.4)
			for a in near(c.global_position, 11, c):
				if (a.mid() - c.mid()).normalized().dot(dir) > 0.3:
					strike(a, pow_, "phys", c, {"knock": 22.0, "heavy": true, "nob": true})
			Break.smash(c.global_position + dir * 4, 2.5)
		"pull":
			var t := target(c, dir)
			var q := t.global_position if t else aim_point(c, dir, 25)
			Fx.ring(q, co, 9, 0.3, 1.2)
			Fx.light(q + Vector3(0, 1, 0), co, 12, 1.4)
			Look.hot(q + Vector3(0, 1.2, 0), 4.0, 1.6, 1.3)
			Fx.impact(q + Vector3(0, 1.2, 0), "arcane", co, 1.4)
			for a in near(q, 10, c):
				var kn := (q - a.global_position) * (3.2 if a.boss == "" else 0.2)
				if a.remote:
					G.net.mset(a, "knock", kn)
				else:
					a.knock += kn
				a.take(pow_, "arcane", c)
				a.status("chill", 2)
		"blink":
			var d := c.global_position + Vector3(0, 1, 0)
			var f := Vector3(dir.x, 0, dir.z).normalized()
			var q := PhysicsRayQueryParameters3D.create(d, d + f * p, 1)
			var h := c.get_world_3d().direct_space_state.intersect_ray(q)
			var e: Vector3 = h.position - f * 0.7 if h else d + f * p
			e.y = maxf(G.floor_y(e), e.y - 1.0)
			Fx.burst(c.mid(), co, 26, 3, 0.12)
			c.global_position = e
			Fx.burst(c.mid(), co, 26, 3, 0.12)
		"behind":
			var a := target(c, dir, 30)
			if not a:
				return false
			Fx.burst(c.mid(), co, 26, 3, 0.12)
			var b := a.global_position + a.global_basis.z * (a.rad + 1.2)
			b.y = G.floor_y(b) + 0.1
			c.global_position = b
			if c == G.player:
				G.player.yaw = a.rotation.y
		"swap":
			var a := target(c, dir)
			if not a or a.boss != "" or a is Remote:
				return false
			var q := a.global_position
			if a.remote:
				G.net.mset(a, "pos", c.global_position)
			a.global_position = c.global_position
			c.global_position = q + Vector3(0, 0.1, 0)
			a.stagger(1.0)
			Fx.burst(q, co, 26, 3, 0.12)
		"banish":
			var a := target(c, dir)
			if not a:
				return false
			strike(a, 9999.0 if a.has_meta("summon") else pow_, el, c)
			Fx.burst(a.mid(), co, 50, 7, 0.14)
		"recall":
			if c != G.player or G.inside and G.inside.itype == "" :
				return false
			G.game.recall()
		"corpse":
			var ok := false
			for a in G.actors:
				if a.dead and a.global_position.distance_to(c.global_position) < 18 and a is Mob and not a.get_meta("burst", false):
					a.set_meta("burst", true)
					ok = true
					blast(c, a.global_position + Vector3(0, 0.5, 0), 4.5, pow_, el, co)
			return ok
		"raise":
			for a in G.actors:
				if a is Mob and a.dead and not a.remote and a.boss == "" and a.global_position.distance_to(c.global_position) < 14:
					(a as Mob).revive(c)
					return true
			if c == G.player:
				G.say("There is no corpse close enough.")
			return false
		"summon":
			for i in int(p):
				G.game.summon(c, s.x, mul, i)
		"form":
			if c == G.player:
				G.player.transform_beast(p)
	return true
static func nova_fx(at: Vector3, m: Vector3, el: String, co: Color, r: float) -> void:  # power that runs outward along the ground
	Fx.wave(at, co, r, 0.55)
	Fx.light(m, co, r * 1.8, 0.7, 5)
	Fx.impact(m, el, co, 1.6)
	for i in 9:
		var v := Vector3(cos(i * TAU / 9.0), 0, sin(i * TAU / 9.0))
		var p := at + v * r * 0.55 + Vector3(0, 0.5, 0)
		match el:
			"shock": Fx.bolt(m, at + v * r * 0.9 + Vector3(0, 0.2, 0), co, 0.05, false)
			"frost": Fx.shards(p, 6, 4.0)
			"fire": Fx.spray(p, Fx._quad(1.1, Fx.puff(co, 1.0, 0.7)), 5, 3.5, 0.6, 1.5, {"dir": v, "spread": 40.0})
			_: Fx.burst(p, co, 6, 5, 0.12, 0.6, 0)
static func quake(c: Actor, at: Vector3, r: float, d: float, el: String) -> void:
	Fx.wave(at, Color(0.8, 0.6, 0.35), r, 0.6)
	Fx.burst(at + Vector3(0, 0.4, 0), Color(0.5, 0.45, 0.38), 40, 10, 0.42, 1.2, -3, false)
	Fx.burst(at + Vector3(0, 0.3, 0), Color(0.25, 0.22, 0.19), 40, 9, 0.11, 1.0, -14, false)
	Fx.mark(at, minf(r * 0.4, 4.0), "burn", 10.0)
	G.sfx("boom", at)
	if G.player:
		G.player.shake(clampf(1.2 - G.player.global_position.distance_to(at) / 30, 0, 1) * 0.6)
	for a in near(at, r, c):
		if a.global_position.y < G.floor_y(a.global_position) + 1.1:
			a.take(d, el, c, {"heavy": true, "knock": 11.0, "nob": true})
	Break.smash(at, r * 0.8)
static func blast(c: Actor, p: Vector3, r: float, d: float, el: String, co: Color) -> void:
	Fx.impact(p, el, co, r * 0.72)
	Fx.light(p + Vector3(0, 0.6, 0), co, r * 3.2, 0.7, 4.5)
	Fx.ring(p - Vector3(0, 0.3, 0), co, 0.5, r, 0.4, 4)
	G.sfx("boom", p, -5, 1.25)
	for a in near(p, r, c):
		strike(a, d * clampf(1.15 - a.mid().distance_to(p) / (r * 2), 0.5, 1), el, c, {"knock": 7.0})
	Break.smash(p, r * 0.5)
static func shoot(c: Actor, p: Vector3, v: Vector3, o: Dictionary) -> void:
	var b := Shot.new()
	b.src = c
	b.vel = v
	b.o = o
	b.position = p
	G.game.add_child(b)
