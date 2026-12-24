# Lays every river into its bed: no water hanging in the air, no bed above the water, and an end where water belongs.
# usage, in game/: Godot --headless --path . --script ../tools/rivers.gd -- <folder with height.bin and world.json as World.cs left them>
extends SceneTree
const W := 4352
const H := 4224
const OX := 8704.0
const OZ := 8448.0
var hs: PackedFloat32Array
func hv(x: float, z: float) -> float:
	var fx := clampf((x + OX) * 0.25, 0, W - 2)
	var fz := clampf((z + OZ) * 0.25, 0, H - 2)
	var i := int(fx)
	var j := int(fz)
	fx -= i
	fz -= j
	var k := j * W + i
	return lerpf(lerpf(hs[k], hs[k + 1], fx), lerpf(hs[k + W], hs[k + W + 1], fx), fz)
func side(r: Array, i: int) -> Vector2:
	var n := r.size() / 4
	var a := maxi(i - 1, 0)
	var b := mini(i + 1, n - 1)
	var d := Vector2(r[b * 4] - r[a * 4], r[b * 4 + 2] - r[a * 4 + 2]).normalized()
	return Vector2(-d.y, d.x)
func _initialize() -> void:
	var from: String = OS.get_cmdline_user_args()[0]
	var t0 := Time.get_ticks_msec()
	hs = FileAccess.get_file_as_bytes(from + "/height.bin").decompress(W * H * 4, FileAccess.COMPRESSION_GZIP).to_float32_array()
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(from + "/world.json"))
	var R: Array = data.rivers
	for k in R.size():
		var x := _end(R, k, data.places)
		if x > 0: print("river %d goes on for %d points" % [k, x])
	# the water comes down to the ground where there is a cliff under it, and never climbs
	var low := 0
	for r: Array in R:
		var n := r.size() / 4
		for i in n:
			var s := side(r, i)
			var w: float = r[i * 4 + 3] + 1.6
			var y: float = r[i * 4 + 1]
			var g := hv(r[i * 4], r[i * 4 + 2])
			var l := minf(hv(r[i * 4] + s.x * w, r[i * 4 + 2] + s.y * w), hv(r[i * 4] - s.x * w, r[i * 4 + 2] - s.y * w))
			if y - l > 3.0 and y > 1.0:
				y = maxf(minf(y, maxf(g, l) + 1.3), -0.17)
				low += 1
			if i > 0: y = minf(y, r[i * 4 - 3])
			r[i * 4 + 1] = snappedf(y, 0.01)
	# a side stream sinks into the river it joins instead of lying on top of it
	for k in R.size():
		var r: Array = R[k]
		var n := r.size() / 4
		var e := Vector2(r[n * 4 - 4], r[n * 4 - 2])
		var best := 1e9
		var to := 0.0
		for j in R.size():
			if j == k: continue
			var o: Array = R[j]
			for i in o.size() / 4 - 2:
				var d: float = Vector2(o[i * 4] - e.x, o[i * 4 + 2] - e.y).length() - o[i * 4 + 3]
				if d < 9 and d < best:
					best = d
					to = o[i * 4 + 1]
		if best > 1e8: continue
		var m := mini(6, n - 1)
		var y0: float = r[(n - 1 - m) * 4 + 1]
		for i in range(1, m + 1):
			var q := (n - 1 - m + i) * 4 + 1
			r[q] = snappedf(minf(r[q], lerpf(y0, minf(to, y0) - 0.12, smoothstep(0.0, 1.0, i / float(m)))), 0.01)
	# every cell belongs to the piece of river nearest to it
	var near := {}
	for r: Array in R:
		var n := r.size() / 4
		for i in n:
			for h in 2:  # the points and the middles between them
				if h == 1 and i == n - 1: continue
				var j := i + h
				var x: float = (r[i * 4] + r[j * 4]) * 0.5
				var y: float = (r[i * 4 + 1] + r[j * 4 + 1]) * 0.5
				var z: float = (r[i * 4 + 2] + r[j * 4 + 2]) * 0.5
				var w: float = (r[i * 4 + 3] + r[j * 4 + 3]) * 0.5
				var c := int((w + 13) / 4) + 1
				var cx := int((x + OX) / 4)
				var cz := int((z + OZ) / 4)
				for b in range(maxi(cz - c, 0), mini(cz + c + 1, H - 1)):
					for a in range(maxi(cx - c, 0), mini(cx + c + 1, W - 1)):
						var d := Vector2(a * 4 - OX - x, b * 4 - OZ - z).length() - w
						if d > 13: continue
						var key := b * W + a
						var o: Variant = near.get(key)
						if o == null or d < o.x: near[key] = Vector3(d, y, w)
	var raised := 0
	var dug := 0
	for key: int in near:
		var q: Vector3 = near[key]
		var h := hs[key]
		if q.x < -0.6:  # the bed
			var u := clampf(1.0 + q.x / q.z, 0, 1)
			var bed := q.y - 0.55 - 0.9 * (1.0 - u * u)
			if h > bed:
				hs[key] = bed
				dug += 1
		elif q.y > 0.4:  # the bank
			var top := q.y + (0.12 if q.x < 1.6 else 0.4 - maxf(q.x - 4.5, 0) * 0.9)
			if h < top:
				hs[key] = lerpf(h, top, 1.0 - smoothstep(8.0, 13.0, q.x))
				raised += 1
	var o := FileAccess.open("res://baked/height.bin", FileAccess.WRITE)
	o.store_buffer(hs.to_byte_array().compress(FileAccess.COMPRESSION_GZIP))
	o.close()
	var txt := FileAccess.get_file_as_string(from + "/world.json")
	var at := txt.find("\"rivers\":")
	var e := txt.find("]]", at) + 2
	o = FileAccess.open("res://baked/world.json", FileAccess.WRITE)
	o.store_string(txt.substr(0, at) + "\"rivers\":" + JSON.stringify(R) + txt.substr(e))
	o.close()
	var back: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://baked/world.json"))
	print("lowered %d, cells raised %d, dug %d, same places %s, rivers %d, %d ms" % [low, raised, dug, back.places.size() == data.places.size() and back.bridges.size() == data.bridges.size(), back.rivers.size(), Time.get_ticks_msec() - t0])
	quit()
func _end(R: Array, k: int, places: Array) -> int:  # carry a river that stops in a field on to the sea or to the next river
	var r: Array = R[k]
	var n := r.size() / 4
	var e := Vector3(r[n * 4 - 4], r[n * 4 - 3], r[n * 4 - 2])
	if e.y <= 0.6: return 0
	var goal := {}
	for j in R.size():
		if j == k: continue
		var o: Array = R[j]
		for i in o.size() / 4:
			var p := Vector3(o[i * 4], o[i * 4 + 1], o[i * 4 + 2])
			if Vector2(p.x - e.x, p.z - e.z).length() < o[i * 4 + 3] + 9 and absf(p.y - e.y) < 1.5: return 0
			if p.y < e.y - 0.2: goal[Vector2i(int((p.x + OX) / 8), int((p.z + OZ) / 8))] = p.y
	var start := Vector2i(int((e.x + OX) / 8), int((e.z + OZ) / 8))
	var cost := {start: 0.0}
	var prev := {}
	var open := {}  # buckets by cost
	open[0] = [start]
	var b := 0
	var found := Vector2i(-1, -1)
	while b < 9000 and found.x < 0:
		for c: Vector2i in open.get(b, []):
			if int(cost[c]) != b: continue
			var h := hs[mini(c.y * 2, H - 1) * W + mini(c.x * 2, W - 1)]
			if goal.has(c) or h < -0.8:
				found = c
				break
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]:
				var q := c + d
				if q.x < 2 or q.y < 2 or q.x * 2 >= W - 2 or q.y * 2 >= H - 2: continue
				var hq := hs[q.y * 2 * W + q.x * 2]
				var g: float = cost[c] + Vector2(d).length() + 1.0 + maxf(hq - e.y, 0) * 3.0
				if g < cost.get(q, 1e9):
					var bad := false
					for p: Dictionary in places:
						if absf(p.x - (q.x * 8 - OX)) < p.rad + 14 and absf(p.z - (q.y * 8 - OZ)) < p.rad + 14:
							bad = true
							break
					if bad: g += 60
					if g >= cost.get(q, 1e9): continue
					cost[q] = g
					prev[q] = c
					if not open.has(int(g)): open[int(g)] = []
					open[int(g)].append(q)
		b += 1
	if found.x < 0:
		print("river %d finds no way from %s" % [k, e])
		return 0
	var P: Array[Vector2] = []
	var c := found
	while c != start:
		P.push_front(Vector2(c.x * 8 - OX, c.y * 8 - OZ))
		c = prev[c]
	for s in 3:
		for i in range(1, P.size() - 1): P[i] = (P[i - 1] + P[i] * 2 + P[i + 1]) / 4
	var to: float = goal.get(found, -0.17)
	var w: float = r[n * 4 - 1]
	for i in P.size(): r.append_array([snappedf(P[i].x, 0.01), snappedf(lerpf(e.y, to, (i + 1.0) / P.size()), 0.01), snappedf(P[i].y, 0.01), w])
	return P.size()
