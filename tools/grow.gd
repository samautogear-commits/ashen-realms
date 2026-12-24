# Gives cities, towns and castles more room: levels the ground around them and clears the trees.  Works from copies of the files as World.cs and dig.pl left them.
# usage, in game/: Godot --headless --path . --script ../tools/grow.gd -- <folder with height.bin ground.bin trees.bin world.json>
extends SceneTree
const W := 1920
const H := 1856
const OX := 3840.0
const OZ := 3712.0
func ss(a: float, b: float, x: float) -> float:
	return smoothstep(a, b, x)
func _initialize() -> void:
	var from: String = OS.get_cmdline_user_args()[0]
	var hs := FileAccess.get_file_as_bytes(from + "/height.bin").to_float32_array()
	var gr := FileAccess.get_file_as_bytes(from + "/ground.bin")
	var tr := FileAccess.get_file_as_bytes(from + "/trees.bin")
	var txt := FileAccess.get_file_as_string(from + "/world.json")
	var data: Dictionary = JSON.parse_string(txt)
	var riv := {}
	for r: Array in data.rivers:
		for i in range(0, r.size(), 4):
			var rr: float = r[i + 3] + 20
			for b in range(-int(rr / 4) - 1, int(rr / 4) + 2):
				for a in range(-int(rr / 4) - 1, int(rr / 4) + 2):
					var c := Vector2i(int((r[i] + OX) / 4) + a, int((r[i + 2] + OZ) / 4) + b)
					var d: float = Vector2(c.x * 4 - OX - r[i], c.y * 4 - OZ - r[i + 2]).length() - r[i + 3]
					if d < riv.get(c, 99.0): riv[c] = d
	var big := {}
	for p: Dictionary in data.places:
		if p.type not in ["city", "town", "castle"] or p.sub == "under": continue
		var want: float = {"city": 150.0, "town": 80.0, "castle": 60.0}[p.type]
		for o: Dictionary in data.places:
			if o.id != p.id: want = minf(want, Vector2(o.x - p.x, o.z - p.z).length() - (o.rad if o.type not in ["city", "town", "castle"] else {"city": 150.0, "town": 80.0, "castle": 60.0}[o.type]) - 14)
		var R: float = p.rad
		while R < want:
			var ok := true
			for i in 60:
				var q := Vector2i(int((p.x + cos(i * TAU / 60) * (R + 6) + OX) / 4), int((p.z + sin(i * TAU / 60) * (R + 6) + OZ) / 4))
				if riv.get(q, 99.0) < 6 or hs[q.y * W + q.x] < 1.0 or absf(hs[q.y * W + q.x] - p.y) > (R + 6 - p.rad) * 0.45 + 5.0: ok = false
			if not ok: break
			R += 2
		big[int(p.id)] = maxf(p.rad, minf(R, want))
	var line := ""
	for p: Dictionary in data.places:
		if not big.has(int(p.id)): continue
		var R: float = big[int(p.id)]
		line += "%s %d  " % [p.name, R]
		var far: float = R + 0.8 * (R - p.rad) + p.rad * 0.6 + 8
		var n := int(far / 4) + 1
		for b in range(-n, n + 1):
			for a in range(-n, n + 1):
				var c := Vector2i(int((p.x + OX) / 4) + a, int((p.z + OZ) / 4) + b)
				if c.x < 1 or c.y < 1 or c.x >= W - 1 or c.y >= H - 1: continue
				var x: float = c.x * 4 - OX
				var z := c.y * 4 - OZ
				var d := Vector2(x - p.x, z - p.z).length()
				var w := 1.0 - ss(R, far, d)
				w *= ss(2, 16, riv.get(c, 99.0))
				for o: Dictionary in data.places:
					if o.id != p.id and absf(o.x - x) < 200 and absf(o.z - z) < 200:
						var oR: float = big.get(int(o.id), o.rad)
						w *= ss(oR + 2, oR + 22, Vector2(o.x - x, o.z - z).length())
				var k := c.y * W + c.x
				if hs[k] < 0.3: w = 0.0
				hs[k] = lerpf(hs[k], p.y, w)
				if d < R + 3: gr[k * 4 + 3] = 0
				if p.type != "castle":  # a paved square, with a ragged edge
					var sq: float = (24.0 if p.type == "city" else 15.0) + sin(c.x * 2.7 + c.y) * 1.6 + sin(c.y * 1.9) * 1.6
					if d < sq: gr[k * 4] = 9
					elif d < sq + 4 and gr[k * 4] not in [9, 7]: gr[k * 4] = 2
		txt = txt.replace("{\"id\":%d,\"name\":\"%s\"" % [p.id, p.name], "@@{\"id\":%d,\"name\":\"%s\"" % [p.id, p.name])
		var at := txt.find("@@")
		var e := txt.find("}", at)
		var old := txt.substr(at + 2, e - at - 1)
		txt = txt.substr(0, at) + old.substr(0, old.find("\"rad\":")) + "\"rad\":%d}" % int(R) + txt.substr(e + 1)
	print(line)
	var cw := W / 32
	var ch := H / 32
	var head := PackedByteArray()
	head.resize(cw * ch * 8)
	var body := PackedByteArray()
	var off := 0
	var cut := 0
	for i in cw * ch:
		var o := tr.decode_s32(i * 8)
		var n := tr.decode_s32(i * 8 + 4)
		var kept := 0
		head.encode_s32(i * 8, off)
		for j in n:
			var q := cw * ch * 8 + (o + j) * 6
			var x: float = (i % cw) * 128 + tr.decode_u16(q) / 511.0 - OX
			var z: float = (i / cw) * 128 + tr.decode_u16(q + 2) / 511.0 - OZ
			var inside := false
			for id: int in big:
				var p: Dictionary = data.places[id]
				if absf(p.x - x) < 160 and absf(p.z - z) < 160 and Vector2(p.x - x, p.z - z).length() < big[id] + 4: inside = true
			if inside:
				cut += 1
				continue
			body.append_array(tr.slice(q, q + 6))
			kept += 1
		head.encode_s32(i * 8 + 4, kept)
		off += kept
	for f: Array in [["height.bin", hs.to_byte_array()], ["ground.bin", gr], ["trees.bin", head + body], ["world.json", txt.to_utf8_buffer()]]:
		var o := FileAccess.open("res://baked/" + f[0], FileAccess.WRITE)
		o.store_buffer(f[1])
		o.close()
	print("places %d, trees cut %d, left %d, same number of places %s" % [big.size(), cut, off, JSON.parse_string(txt).places.size() == data.places.size()])
	quit()
