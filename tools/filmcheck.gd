extends SceneTree
# does the film script read well?
func _init() -> void:
	print("FILM OK" if (load("res://film.gd") as GDScript).can_instantiate() else "FILM BAD")
	quit()
