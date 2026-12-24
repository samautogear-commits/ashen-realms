class_name G
# Shared state. G.s is plain data and is exactly what a save file holds.
static var game: Node3D
static var world: World
static var player: Player
static var ui: UI
static var snd: Snd
static var voice: Voice
static var s := {}
static var cfg := {}
static var inside: Interior = null
static var actors: Array[Actor] = []
static var net: Net
static var deeds: Deeds
static var on := false  # playing on a server
static var rng := RandomNumberGenerator.new()
const REG := ["Frosthelm", "Eldergrove", "Blackmarsh Hollow", "Ironvale", "Ashen Peaks", "The Shattered Coast", "Hollowdeep", "The Withered Lands", "Goldenreach", "Stormfang Highlands"]
static func floor_y(p: Vector3) -> float:
	return inside.floor_y(p) if inside else world.height(p.x, p.z)
static func near_d(p: Vector3) -> float:  # distance to the closest player, whoever that is
	var d := player.global_position.distance_to(p) if is_instance_valid(player) else 0.0
	return minf(d, net.near(p)) if on else d
static func hour() -> float:
	return fmod(s.get("time", 9.0), 24.0)
static func day() -> int:
	return int(s.get("time", 9.0) / 24.0)
static func is_night() -> bool:
	return hour() < 5.5 or hour() > 20.0
static func say(t: String, col := Color(0.93, 0.87, 0.72)) -> void:
	if ui:
		ui.toast(t, col)
static func sfx(n: String, at := Vector3.INF, vol := 0.0, pitch := 1.0) -> void:
	if snd:
		snd.play(n, at, vol, pitch)
static func h1(a: int, b := 0) -> float:
	var n := (a * 374761393 + b * 668265263) & 0x7fffffff
	n = ((n ^ (n >> 13)) * 1274126177) & 0x7fffffff
	return float((n ^ (n >> 16)) & 0xffffff) / 16777215.0
static func pick(a: Array, r: RandomNumberGenerator = null) -> Variant:
	return a[(r if r else rng).randi() % a.size()]
static var held := false  # the mouse turns the view
static func testing() -> bool:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--qa"): return true
	return false
static func hold_mouse(on: bool) -> void:  # the only place that may catch the mouse.  A test never does: it would drag the mouse of whoever sits here to its hidden window
	held = on
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if on and not testing() else Input.MOUSE_MODE_VISIBLE
