class_name Remote extends Actor
# Another player, as seen here. Only follows what their own game reports.
var pid := 0
var to := Vector3.ZERO
var vel := Vector3.ZERO
var yaw := 0.0
var fl := 0
var age := 0.0
var mount: Rig
var mkind := ""
var noise_v := 1.0
var swing := 0.0
var inf := {}
func setup(p: int, i: Dictionary, a: Array) -> void:
	pid = p
	remote = true
	team = "player"
	position = a[0]
	setup_body(0.36, 1.8)
	collision_mask = 0
	state(a)
	dress(i)
func dress(i: Dictionary) -> void:
	inf = i
	nm = i.name
	lv = i.lv
	if rig:
		rig.queue_free()
	rig = Rig.new()
	add_child(rig)
	rig.build(i.look, i.eq)
	rig.dead = dead
	tall = 1.8 * i.look.get("s", 1.0)
	if mkind != i.mount:
		mkind = i.mount
		if mount:
			mount.queue_free()
			mount = null
		if mkind != "":
			mount = Rig.new()
			add_child(mount)
			mount.build(G.game.mount_look(mkind))
func state(a: Array) -> void:
	to = a[0]
	yaw = a[1]
	vel = a[2]
	fl = a[3]
	hp = a[6]
	mhp = maxf(1, a[7])
	lv = a[8]
	noise_v = a[9]
	velocity = vel
	age = 0
	if rig:
		rig.draw = a[4]
		rig.aim = a[5]
	if dead != (fl & 32 != 0):
		dead = not dead
		if rig:
			rig.dead = dead
			rig.act = ""
			rig.act_t = 0
	if fl & 128:
		fx["invis"] = {"t": 1.0, "v": 0.0, "tick": 1.0, "from": null}
	else:
		fx.erase("invis")
	if fl & 512:
		fx["frozen"] = {"t": 1.0, "v": 0.0, "tick": 1.0, "from": null}
	else:
		fx.erase("frozen")
func act(n: String, t: float) -> void:
	rig.play(n, t)
	if n in ["slash1", "slash2", "over", "thrust", "off", "bash"]:
		swing = t * 0.6
		G.sfx("swing", mid(), -5)
func _physics_process(dt: float) -> void:
	age += dt
	swing -= dt
	var want := to + vel * minf(age, 0.25)
	if global_position.distance_to(want) > 7:
		global_position = want
	else:
		global_position = global_position.lerp(want, 1.0 - exp(-dt * 14))
	rotation.y = lerp_angle(rotation.y, yaw, 1.0 - exp(-dt * 14))
	var s := Vector2(vel.x, vel.z).length()
	rig.combat = fl & 1 != 0
	rig.block = fl & 2 != 0
	rig.sneak = fl & 4 != 0
	rig.air = fl & 8 != 0
	rig.swim = fl & 16 != 0
	rig.soar = fl & 64 != 0 and mount == null
	rig.ride = mount != null
	rig.speed = s if not mount else 0.0
	rig.position.y = 0.0
	if mount:
		rig.position.y = 1.05 if mkind != "wing" else 2.5
		mount.speed = s
		mount.fly = fl & 64 != 0
		mount.tick(dt)
	rig.tick(dt)
	glow_t -= dt
	tint()
