extends RefCounted
# The same places every time, to compare the picture before and after:  --qa=looks   (env SET=name goes before each file, PICK=a,b only those)
var q: Node
func at(p: Vector3, look: Vector3) -> void: q.cam_at(p, look)
func up(p: Vector3, h: float) -> Vector3: return Vector3(p.x, maxf(G.world.height(p.x, p.z), 0.0) + h, p.z)
func run(qa: Node) -> void:
	q = qa
	seed(7)
	G.rng.seed = 7
	await q.start("Human", "Soldier", 20)
	q.god_on()
	G.ui.hud.visible = false
	var W := G.world
	var pre := OS.get_environment("SET")
	var only := OS.get_environment("PICK").split(",", false)
	var L := [["city", "city", 3, 10.0, "clear"], ["sunset", "castle", 8, 17.3, "clear"], ["forest", "wood", 1, 9.0, "clear"], ["night", "town", 3, 22.5, "clear"], ["rain", "town", 8, 13.0, "rain"], ["snow", "city", 0, 11.0, "snow"], ["swamp", "town", 2, 8.0, "fog"], ["ash", "town", 4, 15.0, "clear"], ["river", "", 0, 11.0, "clear"], ["coast", "town", 5, 16.6, "clear"], ["home", "in", 3, 12.0, "clear"], ["crypt", "in", 4, 12.0, "clear"], ["hero", "town", 3, 10.0, "clear"], ["magic", "town", 8, 21.5, "clear"]]
	for a: Array in L:
		if not only.is_empty() and not a[0] in only: continue
		G.s.time = a[3]
		W.last_y = 0
		W.weather = a[4]
		W.w_t = 99.0
		W.snowy = 1.0 if a[0] == "snow" else 0.0
		var w: Array = {"clear": [0.18, 0.0, 0.0, 0.8], "rain": [0.9, 1.0, 0.35, 1.5], "snow": [0.8, 0.0, 0.45, 1.0], "fog": [0.7, 0.0, 1.7, 0.4]}[a[4]]
		W.cover = w[0]
		W.wet = w[1]
		W.fogx = w[2]
		W.wind = w[3]
		if a[1] == "in":
			await G.game.enter({"itype": a[0], "key": "qa_" + a[0], "name": "Test", "lv": 5, "out": G.player.global_position, "yaw": 0.0, "region": a[2], "who": "bandit"})
			G.player.cam.current = true
			await q.wait(3.0)
			await q.shot("lo_%s_%s" % [pre, a[0]])
			await G.game.leave()
			await q.wait(0.6)
			continue
		if a[0] == "river":
			var r: Array = W.data.rivers[33]
			var i := mini(566, r.size() / 4 - 4)
			var p := Vector3(r[i * 4], r[i * 4 + 1], r[i * 4 + 2])
			var d := Vector3(r[i * 4 + 12] - p.x, 0, r[i * 4 + 14] - p.z).normalized()
			await q.go(p + Vector3(-d.z, 0, d.x) * (r[i * 4 + 3] + 8))
			var c := p + d * 22 + Vector3(-d.z, 0, d.x) * 10
			c.y = maxf(W.height(c.x, c.z), p.y - 6) + 6
			at(c, p)
		else:
			var pl: Dictionary = {}
			for z: Dictionary in W.places:
				if z.region == a[2] and (z.type == a[1] or z.sub == a[1]) and z.sub != "under":
					pl = z
					break
			if pl.is_empty():
				print("INFO no place for ", a[0])
				continue
			var p: Vector3 = pl.pos
			await q.go(p + Vector3(14, 1, 14))
			match a[0]:
				"sunset": at(up(p + Vector3(-95, 0, 50), 16), p + Vector3(0, 22, 0))
				"forest": at(up(p + Vector3(46, 0, 40), 2.6), up(p + Vector3(20, 0, 5), 3.0))
				"coast": at(up(p + Vector3(60, 0, 60), 14), p + Vector3(0, 4, 0))
				"hero":
					G.player.third = true
					var h := G.player.global_position
					at(h + Vector3(sin(G.player.yaw + PI) * 2.6 + 0.8, 1.7, cos(G.player.yaw + PI) * 2.6), h + Vector3(0, 1.15, 0))
				"magic":
					var h := G.player.global_position
					G.s.spells["Fireball"] = 1
					at(h + Vector3(5, 2.4, 7), h + Vector3(0, 1.2, -4))
				_: at(up(p + Vector3(30, 0, 34), 7.5), p + Vector3(0, 4, 0))
		await q.wait(4.0)
		if a[0] == "magic":
			var h := G.player.global_position
			Fx.light(h + Vector3(0, 1.5, -5), Color(1, 0.5, 0.2), 14, 1.2, 5)
			Magic.blast(G.player, h + Vector3(0, 1.0, -5), 3.0, 1.0, "fire", Color(1, 0.5, 0.15))
			Fx.bolt(h + Vector3(0, 1.4, 0), h + Vector3(3, 1.0, -6), Color(0.6, 0.75, 1))
			await q.wait(0.12)
		await q.shot("lo_%s_%s" % [pre, a[0]])
