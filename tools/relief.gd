extends SceneTree
# puts a height into the alpha of every normal picture (from its brightness), so that stones and planks can stand out.  Run after tools/bake.ps1 Tex:  Godot --headless --path game -s ../tools/relief.gd
func _init() -> void:
	var d := ProjectSettings.globalize_path("res://baked/")
	var t := Image.new()
	var n := Image.new()
	t.load_png_from_buffer(FileAccess.get_file_as_bytes(d + "tex.dat"))
	n.load_png_from_buffer(FileAccess.get_file_as_bytes(d + "nrm.dat"))
	t.convert(Image.FORMAT_RGBA8)
	n.convert(Image.FORMAT_RGBA8)
	for l in t.get_height() / 64:
		var h := PackedFloat32Array()
		h.resize(4096)
		for i in 4096:
			var s := 0.0
			for k: Vector3 in [Vector3(0, 0, 2), Vector3(1, 0, 1), Vector3(-1, 0, 1), Vector3(0, 1, 1), Vector3(0, -1, 1)]:
				s += t.get_pixel(posmod(i % 64 + int(k.x), 64), l * 64 + posmod(i / 64 + int(k.y), 64)).get_luminance() * k.z
			h[i] = s / 6.0
		var o := h.duplicate()
		o.sort()
		var a := o[160]
		var b := o[2400]
		for i in 4096:
			var c := n.get_pixel(i % 64, l * 64 + i / 64)
			c.a = clampf((h[i] - a) / maxf(b - a, 0.02), 0.0, 1.0)
			n.set_pixel(i % 64, l * 64 + i / 64, c)
	var f := FileAccess.open(d + "nrm.dat", FileAccess.WRITE)
	f.store_buffer(n.save_png_to_buffer())
	print("relief ok ", n.get_size())
	quit()
