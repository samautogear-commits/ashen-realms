# Puts people into the empty land: farms, folds, woodcutters, camps, pedlars and watch posts between the towns.  Levels the ground a little and takes the trees away there.
# usage, in game/: Godot --headless --path . --script ../tools/wayside.gd -- <folder with height.bin, world.json, ground.bin, trees.bin after tools/rivers.gd>
extends SceneTree
const W := 4352
const H := 4224
const OX := 8704.0
const OZ := 8448.0
const STEP := 330.0
func _init() -> void:
	var from := OS.get_cmdline_user_args()[0]
	var t0 := Time.get_ticks_msec()
	var hs := FileAccess.get_file_as_bytes(from + "/height.bin").decompress(W * H * 4, FileAccess.COMPRESSION_GZIP).to_float32_array()
	var gr := FileAccess.get_file_as_bytes(from + "/ground.bin").decompress(W * H * 4, FileAccess.COMPRESSION_GZIP)
	var txt := FileAccess.get_file_as_string(from + "/world.json")
	var data: Dictionary = JSON.parse_string(txt)
	var tr := FileAccess.get_file_as_bytes(from + "/trees.bin").decompress(int(data.trees), FileAccess.COMPRESSION_GZIP)
	var taken := {}  # cells of 32 m that belong to a place or a river
	for p: Dictionary in data.places:
		var R: float = p.rad + 62.0
		for z in range(floori((p.z - R) / 32), floori((p.z + R) / 32) + 1):
			for x in range(floori((p.x - R) / 32), floori((p.x + R) / 32) + 1): taken[Vector2i(x, z)] = 1
	for r: Array in data.rivers:
		for i in range(0, r.size(), 4):
			var R: float = r[i + 3] + 20.0
			for z in range(floori((r[i + 2] - R) / 32), floori((r[i + 2] + R) / 32) + 1):
				for x in range(floori((r[i] - R) / 32), floori((r[i] + R) / 32) + 1): taken[Vector2i(x, z)] = 1
	var rn := RandomNumberGenerator.new()
	rn.seed = 6060
	var n: int = data.places.size()
	var out: PackedStringArray = []
	var cnt := {}
	var road := 0
	var z := -OZ + STEP
	while z < OZ - STEP:
		var x := -OX + STEP
		while x < OX - STEP:
			var best := 1e9
			var at := Vector2.ZERO
			var near := false
			for k in 26:
				var q := Vector2(x + rn.randf_range(-0.42, 0.42) * STEP, z + rn.randf_range(-0.42, 0.42) * STEP)
				if taken.has(Vector2i(floori(q.x / 32), floori(q.y / 32))): continue
				var ci := int((q.x + OX) * 0.25)
				var cj := int((q.y + OZ) * 0.25)
				var lo := 1e9
				var hi := -1e9
				var bad := false
				var rd := false
				for j in range(-16, 17, 2):
					for i in range(-16, 17, 2):
						var c := (cj + j) * W + ci + i
						var g := gr[c * 4]
						if maxi(absi(i), absi(j)) <= 5:
							lo = minf(lo, hs[c])
							hi = maxf(hi, hs[c])
							if g in [7, 8, 9, 14]: bad = true
						elif g == 9: rd = true
				if bad or lo < 2.2 or hi - lo > 7.0: continue
				var s := hi - lo - (5.0 if rd else 0.0)
				if s < best:
					best = s
					at = q
					near = rd
			if best < 1e8:
				var ci := int((at.x + OX) * 0.25)
				var cj := int((at.y + OZ) * 0.25)
				at = Vector2(ci * 4 - OX, cj * 4 - OZ)
				var y := 0.0
				for j in range(-3, 4):
					for i in range(-3, 4): y += hs[(cj + j) * W + ci + i] / 49.0
				y = maxf(snappedf(y, 0.03125), 2.0)
				var reg := int(gr[(cj * W + ci) * 4 + 2])
				var kinds: Array = [["wood", "camp", "farm", "watch", "flock", "camp"], ["wood", "camp", "wood", "farm", "pedlar", "flock"], ["wood", "camp", "farm", "pedlar", "camp", "watch"], ["farm", "flock", "farm", "camp", "wood", "pedlar"], ["camp", "watch", "camp", "pedlar", "wood", "camp"], ["farm", "camp", "pedlar", "wood", "flock", "camp"], ["wood", "flock", "camp", "watch", "farm", "pedlar"], ["camp", "watch", "farm", "camp", "pedlar", "flock"], ["camp", "pedlar", "camp", "farm", "watch", "flock"], ["flock", "farm", "camp", "wood", "pedlar", "watch"]][reg % 10]
				var kd: String = kinds[rn.randi() % 6]
				if near and rn.randf() < 0.25: kd = "pedlar"
				if y > 260 and kd in ["farm", "flock"]: kd = "camp"
				var flat := 20.0 if kd in ["farm", "flock"] else 13.0
				for j in range(-11, 12):
					for i in range(-11, 12):
						var c := (cj + j) * W + ci + i
						var d := Vector2(i, j).length() * 4
						hs[c] = lerpf(y, hs[c], smoothstep(flat, 42.0, d))
						if d < 7 and kd != "farm":
							gr[c * 4] = 2  # trodden bare by many feet
							gr[c * 4 + 3] = 0
				for cz in range(floori((at.y - 26 + OZ) / 128), floori((at.y + 26 + OZ) / 128) + 1):
					for cx in range(floori((at.x - 26 + OX) / 128), floori((at.x + 26 + OX) / 128) + 1):
						var o := (cz * (W / 32) + cx) * 8
						var b := tr.decode_s32(o) * 6 + (W / 32) * (H / 32) * 8
						for e in tr.decode_s32(o + 4):
							var w := b + e * 6
							var tx := cx * 128.0 - OX + tr.decode_u16(w) / 511.0
							var tz := cz * 128.0 - OZ + tr.decode_u16(w + 2) / 511.0
							if Vector2(tx - at.x, tz - at.y).length() < flat + 3.0: tr[w + 5] = 0
				var id := n + out.size()
				var home := String({"farm": "Farm", "flock": "Fold", "wood": "Clearing", "camp": "Camp", "pedlar": "Halt", "watch": "Watch Post"}[kd])
				var who: String = ["Alder", "Barrow", "Crane", "Dunmore", "Elder", "Fennick", "Gorse", "Hollin", "Inkwell", "Juniper", "Kettle", "Larch", "Mossy", "Nettle", "Otter", "Pebble", "Quill", "Rook", "Sorrel", "Thistle", "Umber", "Vetch", "Willow", "Yarrow"][rn.randi() % 24]
				out.append("{\"id\":%d,\"name\":\"%s %s\",\"type\":\"rest\",\"sub\":\"%s\",\"region\":%d,\"lv\":%d,\"x\":%.2f,\"y\":%.2f,\"z\":%.2f,\"rad\":18,\"a\":%.2f}" % [id, who, home, kd, reg, [20, 6, 11, 1, 25, 8, 16, 18, 4, 14][reg % 10], at.x, y, at.y, rn.randf_range(-PI, PI)])
				cnt[kd] = int(cnt.get(kd, 0)) + 1
				if near: road += 1
			x += STEP
		z += STEP
	var cut := txt.find("],\n\"rivers\"")
	txt = txt.substr(0, cut) + ",\n" + ",\n".join(out) + txt.substr(cut)
	for e: Array in [["height.bin", hs.to_byte_array()], ["ground.bin", gr], ["trees.bin", tr]]:
		var f := FileAccess.open("res://baked/" + e[0], FileAccess.WRITE)
		f.store_buffer((e[1] as PackedByteArray).compress(FileAccess.COMPRESSION_GZIP))
	var f := FileAccess.open("res://baked/world.json", FileAccess.WRITE)
	f.store_string(txt)
	f.close()
	var back: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://baked/world.json"))
	print("waysides ", out.size(), " ", cnt, " beside a road ", road, "; places now ", back.places.size(), ", ", (Time.get_ticks_msec() - t0) / 1000, " s")
	quit()
