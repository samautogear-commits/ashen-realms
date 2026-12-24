class_name Learn
# The first level: an old soldier shows you how to move, look, fight and drink, while you help him find his dog.
static var skip := false  # the tests of other things go straight to the story
const WHO := "Bram Oakhand"
# what is asked, keys to show, what the scroll says, what Bram says
const S := {
	"look": [["Mouse"], "Look around with the mouse", "Good. Now look around. Move your mouse. Slowly, there is no hurry."],
	"walk": [["W", "A", "S", "D"], "Walk with W, A, S and D", "The neck works. Now the feet. Walk a little."],
	"run": [["Shift", "W"], "Hold Shift and walk, to run", "Now run. Hold Shift. You will want to know that one."],
	"jump": [["Space"], "Press Space to jump", "And hop. Space. Do not laugh, it saves lives."],
	"view": [["F"], "Press F to see through your own eyes", "Now press F. You will see the world through your own eyes. Press it again, whenever you want to step back."],
	"dog": [["E"], "Find Button the dog, and press E beside him", "Listen. My dog ran off in the fire. Button. Small, brown, not brave. He hides behind things. Go and find him for me, and press E to give him a pat."],
	"hit": [["Left click"], "Hit the straw man with the left mouse button", "Button! You daft little thing. Thank you, friend. Now, see the straw man? Hit him. Left mouse button. Three times, with feeling."],
	"heavy": [["Hold left click"], "Hold the left mouse button near the straw man, then let go", "Now hold the button down, and then let go. That is a heavy blow. It costs breath, but it opens doors. And heads."],
	"block": [["Hold right click"], "Hold the right mouse button to block", "Hold the right mouse button. Guard up. Raise it just as a blow lands, and you will throw them off balance."],
	"dodge": [["Alt"], "Press Alt to dodge", "And if it is too big to block, do not be there. Alt. Roll."],
	"cast": [["Q"], "Press Q to use your magic", "You have a little magic in you. Most people do, they are only shy about it. Press Q."],
	"foe": [["Left click", "Right click"], "Beat the looter", "Hold on. That is not one of ours. A looter, picking through our dead! Show him what you have learned."],
	"flask": [["X"], "Press X to drink from your red flask", "Ha! Well struck! You are bleeding on my boots. Drink from your red flask. X. The blue one is V, that is for magic and breath. A camp fire fills them again."],
	"inv": [["I"], "Press I to open your bag", "Press I, and look in your bag. Everything you own is in there. It is not much. It will be."],
	"map": [["M"], "Press M to look at the map", "And M is your map. The world is very large, and most of it has not met you yet."]}
const ORDER := ["look", "walk", "run", "jump", "view", "dog", "hit", "heavy", "block", "dodge", "cast", "foe", "flask", "inv", "map"]
const HELLO := ["Easy. Easy, now. You breathed in half an inn. I pulled you out by the collar.", "I am Bram. I was a soldier for thirty years. Let us see if everything on you still works. Will you let me show you?"]
const BYE := ["That is all I have. The rest you learn by being hit. See the people with gold over their heads? Those need help. They stand out in the open and wave at you. Be kind to them, and they pay you.", "One more thing. Press H to ride, once you own a horse. Every town sells them, and every town has a wagon that will take you to the next. Now go to Maera, by the well. She has not said a word since dawn."]
const QUICK := "Thirty years I have waited for somebody who listens the first time. Go on, then. Maera is by the well."
static var bram: Mob
static var dog: Rig
static var straw: Node3D
static var a := 0.0
static var b := 0.0
static var last := ""
static var rec := Vector3.ZERO
static var held := {}
static func hit(x: String) -> bool:  # just pressed, seen from here
	var was: bool = held.get(x, false)
	held[x] = Input.is_action_pressed(x)
	return held[x] and not was
static func home() -> Vector3: return Quests.ruin().pos
static func up(v: Vector3) -> Vector3:
	var p := home() + v
	p.y = G.world.height(p.x, p.z)
	return p
const AT := {"bram": Vector3(4.6, 0, 5.8), "straw": Vector3(9.6, 0, 4.6), "dog": Vector3(15.6, 0, 15.4), "foe": Vector3(17, 0, 0)}
static func quest() -> Dictionary:
	var id: int = Quests.ruin().id
	var st: Array = [{"t": "talk", "who": "veteran", "place": id, "pos": up(AT.bram), "txt": "Talk to the old soldier: walk to him and press E", "say": HELLO}]
	for k: String in ORDER:
		var s := {"t": "learn", "k": k, "txt": S[k][1]}
		if k == "dog": s.pos = up(AT.dog)
		elif k in ["hit", "heavy"]: s.pos = up(AT.straw)
		elif k == "foe": s.pos = up(AT.foe)
		st.append(s)
	st.append({"t": "talk", "who": "veteran", "place": id, "pos": up(AT.bram), "txt": "Talk to Bram", "say": BYE})
	return {"id": "learn", "n": "Shake Off the Ashes", "d": "An old soldier pulled you out of the fire. He wants to see if you still work. His dog is missing.", "main": false, "st": 0, "cnt": 0, "gold": 30, "xp": 40, "stages": st}
static func active() -> bool: return G.s.q.has("learn")
static func now() -> String:
	if not active(): return ""
	return Quests.cur(G.s.q.learn).get("k", "")
static func done(q: Dictionary) -> void:
	if q.id == "learn": Quests.start(Quests.main(0))
static func leave(m: Mob) -> void:  # those who know it all
	G.ui.say_win(m, QUICK, [["Thank you, Bram.", func() -> void:
		G.ui.close()
		G.s.q.learn.gold = 30
		Quests.finish(G.s.q.learn)]])
static func meet() -> void:  # he always lives here; the lesson is over some day, the man is not
	if is_instance_valid(bram): return
	var p := Quests.ruin()
	bram = G.game.person("veteran", 9300, p, up(AT.bram), {"fix": true, "name": WHO})
	bram.set_meta("story", true)
	bram.rotation.y = atan2(-1.4, -3.2)
	G.game.add_child(bram)
	if G.world.sites.has(p.id): G.world.sites[p.id].actors.append(bram)
static func say(t: String) -> void:
	if not is_instance_valid(bram): return
	G.ui.subtitle("Bram", t)
	G.voice.say(bram, t)
static func go() -> void:
	a = 0
	b = 0
	Quests.advance(G.s.q.learn)
static func tick(dt: float) -> void:
	if G.inside or G.player.dead: return
	var p := G.player
	var near := p.global_position.distance_to(home()) < 130
	if near and G.world.sites.has(Quests.ruin().id) and G.world.sites[Quests.ruin().id].live: meet()
	if not near or not active():
		if dog and is_instance_valid(dog) and not near:
			dog.queue_free()
			dog = null
		if dog and is_instance_valid(dog): dog.tick(dt)
		return
	_scene()
	if is_instance_valid(dog):
		var k0 := now()
		var hid: bool = ORDER.find(k0) >= 0 and ORDER.find(k0) <= ORDER.find("dog") or G.s.q.learn.st == 0
		var to := up(AT.dog) if hid else up(AT.bram + Vector3(1.3, 0, 0.6))
		var w := to - dog.global_position
		w.y = 0
		if w.length() > 0.3:
			dog.global_position += w.normalized() * minf(w.length(), dt * 5.5)
			dog.rotation.y = atan2(-w.x, -w.z)
			dog.speed = 5.5
		else: dog.speed = 0
		dog.global_position.y = G.floor_y(dog.global_position + Vector3(0, 0.4, 0))
		dog.tick(dt)
	var k := now()
	if k != last:
		last = k
		a = 0
		b = 0
		rec = Vector3(p.yaw, p.pitch, 0)
		if S.has(k): say(S[k][2])
		if k == "foe": _foe()
	if k == "" : return
	if G.ui.open_win: return
	var v := Vector2(p.velocity.x, p.velocity.z).length()
	var straw_near := p.global_position.distance_to(up(AT.straw)) < 3.6
	b += dt
	var tap := {}
	for x: String in ["attack", "view", "cast", "flask1"]: tap[x] = hit(x)
	match k:
		"look":
			a += absf(p.yaw - rec.x) + absf(p.pitch - rec.y)
			rec = Vector3(p.yaw, p.pitch, 0)
			if a > 1.6 and b > 1.5: go()
		"walk":
			a += v * dt
			if a > 6.0: go()
		"run":
			if v > 5.0 and Input.is_action_pressed("sprint"): a += dt
			if a > 1.3: go()
		"jump":
			if p.velocity.y > 4.0: go()
		"view":
			if tap["view"] and not p.third: a = 1
			if a > 0 or not p.third and b > 2.5: go()
		"hit":
			if tap["attack"] and straw_near and b > 0.4:
				b = 0
				a += 1
				_whack(0.22)
				if a >= 3: go.call_deferred()
		"heavy":
			if Input.is_action_pressed("attack") and straw_near: a += dt
			else:
				if a > 0.45:
					_whack(0.3)
					go()
				a = 0
		"block":
			if p.blocking: a += dt
			if a > 0.8: go()
		"dodge":
			if p.roll_t > 0: go()
		"cast":
			if tap["cast"]: go()
		"foe":
			var alive := false
			for x in G.actors:
				if x is Mob and x.has_meta("looter") and not x.dead: alive = true
			if alive: a = 1
			elif a > 0 or b > 6.0: go()
		"flask":
			if tap["flask1"]: go()
static func opened(t: String) -> void:  # the game stands still while a page is open
	if now() == t and t in ["inv", "map"]: go()
static func _whack(t: float) -> void:
	G.game.get_tree().create_timer(t).timeout.connect(func() -> void:
		if not is_instance_valid(straw): return
		G.sfx("hit", straw.global_position + Vector3(0, 1.2, 0))
		Fx.burst(straw.global_position + Vector3(0, 1.3, 0), Color(0.9, 0.78, 0.4), 26, 4, 0.07, 0.8, -8, false)
		var w := straw.create_tween()
		w.tween_property(straw, "rotation:x", 0.35, 0.07)
		w.tween_property(straw, "rotation:x", -0.14, 0.16)
		w.tween_property(straw, "rotation:x", 0.0, 0.2))
static func _foe() -> void:
	for x in G.actors:
		if x is Mob and x.has_meta("looter") and not x.dead: return
	var m := Mob.make("bandit", 1, up(AT.foe) + Vector3(0, 0.1, 0))
	m.set_meta("looter", true)
	m.nm = "Looter"
	m.mhp *= 0.6
	m.hp = m.mhp
	G.game.add_child(m)
	G.game.wilds.append(m)
	m.rouse(G.player, false)
static func _scene() -> void:
	if not is_instance_valid(straw):
		straw = Node3D.new()
		var g := Geo.new()
		g.solid = false
		Burg.dummy(g)
		var mi := MeshInstance3D.new()
		mi.mesh = g.mesh()
		mi.material_override = G.world.m_out
		straw.add_child(mi)
		var body := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var cy := CylinderShape3D.new()
		cy.radius = 0.3
		cy.height = 1.9
		cs.shape = cy
		cs.position.y = 0.95
		body.add_child(cs)
		straw.add_child(body)
		G.game.add_child(straw)
		straw.global_position = up(AT.straw)
		straw.rotation.y = atan2(AT.straw.x - AT.bram.x, AT.straw.z - AT.bram.z)
	if not is_instance_valid(dog):
		dog = Rig.new()
		G.game.add_child(dog)
		var l: Dictionary = Mobs.def("wolf").look.duplicate(true)
		l.s = 0.52
		l.skin = Color(1.0, 0.72, 0.42)
		l.erase("glow")
		dog.build(l)
		dog.global_position = up(AT.dog)
		var li := OmniLight3D.new()  # a lantern on his collar, or nobody would ever find him
		li.light_color = Color(1, 0.8, 0.5)
		li.light_energy = 1.2
		li.omni_range = 4.5
		li.position = Vector3(0.5, 1.1, -0.6)
		dog.add_child(li)
static func pat() -> void:
	G.player.rig.play("cast", 0.6)
	G.sfx("growl", dog.global_position, -8, 2.1)
	Fx.burst(dog.global_position + Vector3(0, 0.7, 0), Color(1, 0.6, 0.6), 14, 1.2, 0.09, 1.0, 1.5)
	go()
