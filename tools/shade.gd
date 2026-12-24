extends SceneTree
# compiles every shader and says what is wrong.  Godot --path game --windowed --position 5000,200 -s ../tools/shade.gd
var n := 0
func _init() -> void:
	for f in DirAccess.get_files_at("res://shaders"):
		if f.ends_with(".gdshader"):
			print("== ", f)
			var m := ShaderMaterial.new()
			m.shader = load("res://shaders/" + f)
			if f == "sky.gdshader" or f == "mist.gdshader": continue
			var i := MeshInstance3D.new()
			i.mesh = BoxMesh.new()
			i.material_override = m
			root.add_child.call_deferred(i)
		elif f.ends_with(".glsl"):
			var s := (load("res://shaders/" + f) as RDShaderFile).get_spirv()
			print("== ", f, " ", s.compile_error_compute)
func _process(_d: float) -> bool:
	n += 1
	return n > 8
