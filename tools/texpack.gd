extends SceneTree
# packs what tools/tex2.ps1 painted into game/baked/surf.bin (colours) and surfn.bin (relief, roughness, height), ready for the graphics card.
# Godot --headless --path game -s ../tools/texpack.gd
const N := 65
const S := 512
func _init() -> void:
	var d := ProjectSettings.globalize_path("res://../shots/paint/")
	var old := Image.new()
	old.load_png_from_buffer(FileAccess.get_file_as_bytes("res://baked/tex.dat"))
	old.convert(Image.FORMAT_RGBA8)
	for f: String in ["tex", "nrm"]:
		var raw := FileAccess.get_file_as_bytes(d + f + ".mip")
		var n := raw.size() / N
		var got: Array = []
		got.resize(N)
		var one := func(l: int) -> void:
			var im := Image.create_from_data(S, S, true, Image.FORMAT_RGBA8, raw.slice(l * n, l * n + n))
			if f == "tex" and l != 53:  # the same middle brightness as the old picture, so the light of the game still fits
				var a := _mean(old, l * 64, 64, 1)
				var b := _mean(im, 0, S, 4)
				var g := clampf(a / b, 0.7, 1.6)
				var by := im.get_data()
				var lut := PackedByteArray()
				for i in 256: lut.append(clampi(roundi(pow(pow(i / 255.0, 2.2) * g, 1 / 2.2) * 255), 0, 255))
				for i in range(0, by.size(), 4):
					by[i] = lut[by[i]]
					by[i + 1] = lut[by[i + 1]]
					by[i + 2] = lut[by[i + 2]]
				im = Image.create_from_data(S, S, true, Image.FORMAT_RGBA8, by)
				print("layer %d gain %.2f" % [l, g])
			im.compress(Image.COMPRESS_BPTC, Image.COMPRESS_SOURCE_GENERIC)
			got[l] = im
		var t := WorkerThreadPool.add_group_task(one, N, maxi(OS.get_processor_count() - 2, 1))
		WorkerThreadPool.wait_for_group_task_completion(t)
		var out := PackedByteArray()
		for im: Image in got: out.append_array(im.get_data())
		var w := FileAccess.open("res://baked/" + ("surf.bin" if f == "tex" else "surfn.bin"), FileAccess.WRITE)
		w.store_32(out.size())
		w.store_buffer(out.compress(FileAccess.COMPRESSION_ZSTD))
		print(f, " format ", got[0].get_format(), " bytes ", out.size(), " packed ", w.get_position())
	quit()
func _mean(im: Image, y0: int, s: int, st: int) -> float:
	var t := 0.0
	var n := 0.001
	for y in range(0, s, st):
		for x in range(0, s, st):
			var c := im.get_pixel(x, y0 + y)
			if c.a < 0.4: continue
			c = c.srgb_to_linear()
			t += c.r * 0.3 + c.g * 0.55 + c.b * 0.15
			n += 1
	return t / n
