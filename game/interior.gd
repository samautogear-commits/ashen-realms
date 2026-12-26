class_name Interior extends Node3D
# Seeded interiors: dungeons (rooms and corridors), buildings (one furnished room) and the cavern city of Deepholm.
const Y := -2000.0; const C := 4.0; const N := 46
const TH := {
	"crypt": {"w": 24, "f": 9, "c": 24, "t": Color(0.75, 0.8, 0.9), "fog": Color(0.03, 0.045, 0.06), "amb": Color(0.2, 0.26, 0.34), "grp": "undead", "l": Color(0.5, 0.85, 1.0)}, "cave": {"w": 3, "f": 2, "c": 3, "t": Color(0.85, 0.8, 0.75), "fog": Color(0.05, 0.045, 0.04), "amb": Color(0.27, 0.25, 0.22), "grp": "beast", "rough": 1.0, "l": Color(1, 0.65, 0.32)},
	"mine": {"w": 3, "f": 2, "c": 3, "t": Color(0.8, 0.72, 0.62), "fog": Color(0.05, 0.04, 0.03), "amb": Color(0.27, 0.23, 0.19), "grp": "goblin", "rough": 0.6, "l": Color(1, 0.65, 0.3)}, "ruin": {"w": 16, "f": 9, "c": 16, "t": Color(0.88, 0.84, 0.76), "fog": Color(0.055, 0.05, 0.04), "amb": Color(0.29, 0.27, 0.23), "grp": "necro", "l": Color(1, 0.62, 0.3)},
	"temple": {"w": 23, "f": 23, "c": 25, "t": Color(0.75, 0.75, 0.8), "fog": Color(0.05, 0.03, 0.06), "amb": Color(0.28, 0.23, 0.33), "grp": "cult", "l": Color(0.85, 0.5, 1.0)}, "ice": {"w": 12, "f": 4, "c": 12, "t": Color(0.75, 0.85, 1), "fog": Color(0.12, 0.18, 0.24), "amb": Color(0.35, 0.45, 0.56), "grp": "ice", "rough": 1.0, "l": Color(0.5, 0.8, 1)},
	"lava": {"w": 15, "f": 6, "c": 15, "t": Color(1, 0.9, 0.85), "fog": Color(0.12, 0.035, 0.012), "amb": Color(0.36, 0.2, 0.15), "grp": "fire", "rough": 0.8, "l": Color(1, 0.4, 0.12)}, "fort": {"w": 16, "f": 17, "c": 17, "t": Color(0.85, 0.82, 0.8), "fog": Color(0.05, 0.04, 0.03), "amb": Color(0.3, 0.26, 0.22), "grp": "bandit", "l": Color(1, 0.62, 0.3)},
	"hollowcity": {"w": 3, "f": 9, "c": 3, "t": Color(0.6, 0.62, 0.75), "fog": Color(0.035, 0.05, 0.085), "amb": Color(0.3, 0.36, 0.5), "rough": 1.0, "fd": 0.006, "l": Color(0.4, 0.8, 1)}, "house": {"w": 20, "f": 17, "c": 17, "t": Color(0.95, 0.9, 0.84), "fog": Color(0.05, 0.04, 0.03), "amb": Color(0.5, 0.47, 0.43), "fd": 0.002, "l": Color(1, 0.68, 0.36)}}
var theme: Dictionary
var itype: String
var key: String
var title: String
var lv := 1
var region := 3
var src: Dictionary
var dungeon := false
var cells := {}
var g := Geo.new()
var spots: Array = []
var lights: Array = []
var spawns: Array = []
var chests: Array = []
var folk: Array = []
var stalls: Array = []
var entry := Vector3.ZERO
var entry_yaw := 0.0
var rooms: Array[Rect2i] = []
var astar := AStarGrid2D.new()
var r := RandomNumberGenerator.new()
var actors: Array = []
var town: Site
var braziers := 0
var vault: Node3D
var doors := {}
var wings := {}  # raids: the room of each wave and keeper
var seals := {}  # raids: walls that open when a keeper falls
var fires: Array = []
func floor_y(_p: Vector3) -> float:
	return Y
func ctr(c: Vector2i) -> Vector3:
	return Vector3((c.x + 0.5) * C, Y, (c.y + 0.5) * C)
func cell(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x / C), floori(p.z / C))
func rc(q: Rect2i) -> Vector3:
	return Vector3((q.position.x + q.size.x * 0.5) * C, Y, (q.position.y + q.size.y * 0.5) * C)
func build(sp: Dictionary) -> void:
	src = sp
	itype = sp.itype
	key = sp.key
	title = sp.name
	lv = sp.get("lv", 1)
	region = sp.get("region", 3)
	r.seed = hash(key) + 5
	dungeon = TH.has(itype) and itype != "hollowcity"
	theme = TH[itype] if TH.has(itype) else TH.house
	if itype == "raid":
		dungeon = true
		theme = TH[sp.theme]
	if itype == "fort":
		theme = theme.duplicate()
		theme.grp = {"undead": "undead", "pirate": "pirate", "legion": "legion"}.get(sp.get("who", ""), "bandit")
		Halls.robe(self)
	if itype == "raid":
		_raid()
	elif itype == "pit":
		_pit()
	elif itype == "ghall":
		_ghall()
	elif dungeon:
		_dungeon()
	elif itype == "hollowcity":
		_hollow()
	elif itype == "hoard":
		Hoard.room(self)
	elif itype in ["hall", "manor"]:
		Halls.court(self)
	else:
		_room()
	_shell()
	var mi := MeshInstance3D.new()
	mi.mesh = g.mesh()
	mi.material_override = G.world.m_room
	add_child(mi)
	World.static_body(g.faces, self)
	g = null
	for l: Array in lights:
		var o := OmniLight3D.new()
		o.position = l[0]
		o.light_color = (l[1] as Color).lerp(Color.WHITE, 0.4)
		o.omni_range = l[2]
		o.light_energy = l[3] if l.size() > 3 else 1.7
		o.distance_fade_enabled = true
		o.shadow_bias = 0.06
		o.distance_fade_shadow = 24
		o.distance_fade_begin = 34
		o.distance_fade_length = 10
		add_child(o)
		G.world.flame(o, true)
	for i in chests.size():
		var c := Chest.make(self, chests[i][0], chests[i][1], "%s_c%d" % [key, i], lv, chests[i].size() > 2 and chests[i][2])
		spots.append(c.spot)
	if itype == "hoard": Hoard.fill(self)
	astar.region = Rect2i(0, 0, N, N)
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	astar.update()
	astar.fill_solid_region(astar.region, true)
	for c: Vector2i in cells:
		astar.set_point_solid(c, false)
	for k: String in seals:
		for c: Vector2i in seals[k][1]:
			astar.set_point_solid(c, true)
	if town:
		town.place_nodes(G.world, self)
		town.lamps(true)
func path(a: Vector3, b: Vector3) -> Vector3:  # next waypoint
	var s := cell(a)
	var e := cell(b)
	if s == e or not cells.has(s) or not cells.has(e):
		return b
	var p := astar.get_id_path(s, e, true)
	return b if p.size() < 3 else ctr(p[1]) if a.distance_to(ctr(p[1])) > 1.2 or p.size() < 4 else ctr(p[2])
func _j(p: Vector3) -> Vector3:
	var k: float = theme.get("rough", 0.0)
	if k == 0.0:
		return p
	var a := roundi(p.x * 4)
	var b := roundi(p.z * 4) + roundi((p.y - Y) * 4) * 977
	var o := Vector3(G.h1(a, b) - 0.5, G.h1(a + 7, b) - 0.5, G.h1(a, b + 13) - 0.5) * k * 1.3
	if p.y < Y + 0.1:
		o.y = 0
		o *= 0.6
	return p + o
func _face(o: Vector3, x: Vector3, y: Vector3, n: int, m: int) -> void:
	if not theme.has("rough"):
		g.quad(o, x, y)
		return
	for j in m:
		for i in n:
			var a := _j(o + x * i / n + y * j / m)
			var b := _j(o + x * i / n + y * (j + 1) / m)
			var c := _j(o + x * (i + 1) / n + y * (j + 1) / m)
			var d := _j(o + x * (i + 1) / n + y * j / m)
			g.tri(a, b, c)
			g.tri(a, c, d)
func _shell() -> void:
	g.xf = Transform3D.IDENTITY
	var dirs := [[Vector2i(0, -1), Vector3(0, 0, 0), Vector3(C, 0, 0)], [Vector2i(0, 1), Vector3(C, 0, C), Vector3(-C, 0, 0)], [Vector2i(-1, 0), Vector3(0, 0, C), Vector3(0, 0, -C)], [Vector2i(1, 0), Vector3(C, 0, 0), Vector3(0, 0, C)]]
	for c: Vector2i in cells:
		var o := Vector3(c.x * C, Y, c.y * C)
		var h: float = cells[c]
		g.set_mat(theme.f, theme.t, 0, 2.2)
		g.quad(o + Vector3(0, 0, C), Vector3(C, 0, 0), Vector3(0, 0, -C))
		g.set_mat(theme.c, theme.t.darkened(0.25), 0, 2.4)
		_face(o + Vector3(0, h, 0), Vector3(C, 0, 0), Vector3(0, 0, C), 2, 2)
		g.set_mat(theme.w, theme.t, 0, 3.0 if theme.w == 20 else 2.4)
		for d: Array in dirs:
			var q: Vector2i = c + d[0]
			var h2: float = cells.get(q, 0.0)
			if h2 >= h:
				continue
			_face(o + d[1] + Vector3(0, h2, 0), d[2], Vector3(0, h - h2, 0), 2, maxi(1, int((h - h2) / 2.4)))
func _torch(c: Vector2i, h := 2.3) -> void:  # on whichever side of the cell has a wall
	for d: Array in [[Vector2i(0, -1), 0.0], [Vector2i(-1, 0), PI / 2], [Vector2i(0, 1), PI], [Vector2i(1, 0), -PI / 2]]:
		if cells.has(c + d[0]):
			continue
		var p := ctr(c) + Vector3(d[0].x, 0, d[0].y) * (C / 2 - (0.45 if theme.has("rough") else 0.05)) + Vector3(0, h, 0)
		Kit.at(g, p, d[1])
		Kit.torch(g)
		lights.append([p + Vector3(-d[0].x, 0.2, -d[0].y) * 0.7 + Vector3(0, 0.4, 0), theme.l, 11.0])
		g.xf = Transform3D.IDENTITY
		return
func _carve(q: Rect2i, h: float) -> void:
	for y in range(q.position.y, q.end.y):
		for x in range(q.position.x, q.end.x):
			cells[Vector2i(x, y)] = maxf(h, cells.get(Vector2i(x, y), 0.0))
func _dungeon() -> void:
	var want := (10 + r.randi() % 4) if itype == "fort" else 7 + r.randi() % 4
	var tries := 0
	rooms.append(Rect2i(20, 38, 3, 4))
	while rooms.size() < want and tries < 600:
		tries += 1
		var last := rooms.size() == want - 1
		var w := 5 if last else r.randi_range(2, 5)
		var h := 6 if last else r.randi_range(2, 5)
		if itype == "fort" and not last and rooms.size() % 3 == 1:
			w = r.randi_range(4, 7)
			h = r.randi_range(4, 6)
		var b := rooms[-1] if r.randf() < 0.75 else rooms[r.randi() % rooms.size()]
		var q := Rect2i(b.position.x + r.randi_range(-10, 10), b.position.y + r.randi_range(-10, 7), w, h)
		if not Rect2i(2, 2, N - 4, N - 4).encloses(q):
			continue
		var ok := true
		for o in rooms:
			if o.grow(2).intersects(q):
				ok = false
		if ok:
			rooms.append(q)
			_link(b, q)
	for i in rooms.size():
		_carve(rooms[i], [4.4, 5.6, 6.8][r.randi() % 3] if i < rooms.size() - 1 else 9.0)
	var e := rooms[0]
	entry = rc(e) + Vector3(0, 0.1, 3)
	entry_yaw = 0.0
	var dz := (e.end.y) * C - 0.12
	Kit.at(g, rc(e) + Vector3(-3.4, 0, 2.5), 0)
	Kit.memfire(g)
	g.xf = Transform3D.IDENTITY
	lights.append([rc(e) + Vector3(-3.4, 1.5, 2.5), Color(1, 0.66, 0.34), 11.0, 2.0])
	spots.append({"pos": rc(e) + Vector3(-3.4, 0.9, 2.5), "label": "Rest at the memory fire", "kind": "fire", "name": title})
	_mouths()
	Kit.at(g, Vector3(rc(e).x, Y, dz - (0.30 if theme.has("rough") else -0.06)), PI)
	Kit.door(g, 2.0, 3.0, 16 if theme.has("rough") else theme.w, theme.t)
	g.xf = Transform3D.IDENTITY
	lights.append([Vector3(rc(e).x, Y + 2.7, dz - 1.2), theme.l, 8.0, 1.3])
	spots.append({"pos": Vector3(rc(e).x, Y + 1.4, dz), "label": "Leave " + title, "kind": "exit"})
	lights.append([rc(e) + Vector3(0, 3, 4), Color(0.7, 0.8, 1), 9.0])
	var grp: String = theme.grp
	for i in rooms.size():
		var q := rooms[i]
		var m := rc(q)
		var big := q.size.x * q.size.y >= 12
		for k in (4 if big else 2):
			_torch(Vector2i(r.randi_range(q.position.x, q.end.x - 1), q.position.y if k % 2 == 0 else q.end.y - 1))
		if big and not theme.has("rough"):
			for x: float in [-0.5, 0.5]:
				for z: float in [-0.5, 0.5]:
					Kit.at(g, m + Vector3(x * (q.size.x - 2) * C, 0, z * (q.size.y - 2) * C), 0)
					dodge(g.xf.origin)
					Kit.pillar(g, cells[q.position], 0.5, theme.w)
		for k in r.randi_range(3, 6):
			var p := Vector3(r.randf_range(q.position.x * C + 1, q.end.x * C - 1), Y, q.position.y * C + 1.0 if k % 2 == 0 else q.end.y * C - 1.0)
			if p.distance_to(m) < 3.0 or (i == 0 and p.z > m.z):
				continue
			Kit.at(g, p, r.randf() * TAU if theme.has("rough") else 0.0)
			dodge(p)
			match itype:
				"crypt":
					Kit.coffin(g, r.randf() < 0.4)
				"cave", "ice":
					Kit.spike(g, r.randf_range(1.4, 3.2), 0.6, theme.w)
				"lava":
					Kit.spike(g, r.randf_range(1, 2.6), 0.7, 15)
				"mine":
					Kit.crate(g)
				"fort": pass
				_:
					if k % 2 == 0 and not theme.has("rough"):
						Kit.shelf(g)
					else:
						Kit.barrel(g)
		if itype == "fort" and i > 0: Halls.furnish(self, Halls.ROOMS[(i + absi(hash(key))) % Halls.ROOMS.size()] if i < rooms.size() - 1 else "throne", q)
		if itype == "mine":
			for k in 2:
				Kit.at(g, m + Vector3(0, 0, (k - 0.5) * q.size.y * 2), 0)
				g.set_mat(26)
				for x: float in [-1.0, 1.0]:
					g.box(Vector3(x * (q.size.x * 2 - 0.4), 2.2, 0), Vector3(0.35, 4.4, 0.35))
					g.box(Vector3(0, 4.2, 0), Vector3(q.size.x * 4, 0.35, 0.4), Basis.IDENTITY, true)
		if itype == "lava":
			Kit.at(g, m, 0)
			g.set_mat(7, Color(1, 0.7, 0.5), 1.0, 1.6)
			g.solid = false
			g.cyl(Vector3(0, 0.03, 0), 1.6, 1.6, 0.02, 9)
			g.solid = true
			lights.append([m + Vector3(0, 1.2, 0), Color(1, 0.35, 0.1), 10.0])
		if itype in ["cave", "ice", "mine"]:
			for k in 3:
				Kit.at(g, m + Vector3(r.randf_range(-3, 3), cells[q.position] + 0.3, r.randf_range(-3, 3)), 0)
				g.solid = false
				Kit.spike(g, r.randf_range(0.8, 2.2), 0.4, theme.w, false)
				g.solid = true
		if itype in ["cave", "ice", "mine", "ruin"]:
			var cc: Color = {"cave": Color(0.35, 1, 0.75), "ice": Color(0.45, 0.8, 1), "mine": Color(1, 0.65, 0.3), "ruin": Color(0.7, 0.5, 1)}[itype]
			for k in 2:
				var p := Vector3(q.position.x * C + 0.9 if k == 0 else q.end.x * C - 0.9, Y, r.randf_range(q.position.y * C + 1.2, q.end.y * C - 1.2))
				Kit.at(g, p, r.randf() * TAU)
				dodge(p)
				Kit.crystals(g, r, cc)
				if k == 0 and clear_(p):
					lights.append([p + Vector3(0.6 if k == 0 else -0.6, 1.0, 0), cc, 7.0, 1.4])
		if itype in ["cave", "crypt"] and i % 2 == 0:
			Kit.at(g, Vector3(q.position.x * C + 0.9, Y + 2.6, q.position.y * C + 0.9), PI / 4)
			g.set_mat(49, Color(0.8, 0.8, 0.8))
			g.solid = false
			g.quad(Vector3(-1.3, -1.3, 0), Vector3(2.6, 0, 0), Vector3(0, 2.6, 0), true)
			g.solid = true
		g.xf = Transform3D.IDENTITY
		if i == 0:
			continue
		if i == rooms.size() - 1:
			spawns.append([grp + "_chief", m + Vector3(0, 0, -4), true])
			for k in 2:
				spawns.append([grp, m + Vector3(-4 + k * 8, 0, 0)])
			var bz := -q.size.y * 2 + 1.0
			for w_: Array in [[Vector3(0, 0, bz), 0.0], [Vector3(3.0, 0, bz), 0.0], [Vector3(-3.0, 0, bz), 0.0], [Vector3(q.size.x * 2 - 1.0, 0, 0), -PI / 2], [Vector3(1 - q.size.x * 2, 0, 0), PI / 2], [Vector3(6.0, 0, bz), 0.0], [Vector3(-6.0, 0, bz), 0.0]]:
				if clear_(m + w_[0], 1.0) or w_[0].x == -6.0:
					chests.append([m + w_[0], w_[1], true])
					break
			lights.append([m + Vector3(0, 5, 0), theme.l, 18.0, 1.3])
			Kit.at(g, m + Vector3(0, 3, -q.size.y * 2 + 0.2), 0)
			if not theme.has("rough"):
				Kit.banner(g, Color(0.5, 0.12, 0.14), 2.8)
			g.xf = Transform3D.IDENTITY
		else:
			for k in r.randi_range(1, 3 if big else 2):
				spawns.append([grp, m + Vector3(r.randf_range(-2.5, 2.5), 0, r.randf_range(-2.5, 2.5))])
			if r.randf() < 0.75:
				for w_: Array in [[Vector3(q.size.x * 2 - 1.0, 0, 0), -PI / 2], [Vector3(1 - q.size.x * 2, 0, 0), PI / 2], [Vector3(0, 0, 1 - q.size.y * 2), 0.0], [Vector3(q.size.x * 2 - 1.2, 0, 1 - q.size.y * 2), 0.0], [Vector3(1.2 - q.size.x * 2, 0, 1 - q.size.y * 2), 0.0]]:
					if clear_(m + w_[0], 1.0):
						chests.append([m + w_[0], w_[1]])
						break
			if r.randf() < 0.7:
				spots.append({"pos": m + Vector3(-q.size.x * 2 + 0.8, 0.9, 1), "label": "Search the remains", "kind": "search", "id": "%s_s%d" % [key, i]})
	_vault()
var ways := {}  # every cell of a hallway
var mouths: Array[Rect2] = []  # where a hallway opens into a room: nothing may stand there
func _mouths() -> void:
	mouths.clear()
	for c: Vector2i in ways:
		var room := rooms.any(func(q: Rect2i) -> bool: return q.has_point(c))
		var edge := not room
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if room and ways.has(c + d) and not rooms.any(func(q: Rect2i) -> bool: return q.has_point(c + d)): edge = true
		if edge: mouths.append(Rect2(Vector2(c) * C, Vector2(C, C)))
func clear_(p: Vector3, r_ := 0.8) -> bool:
	for q: Rect2 in mouths:
		if q.grow(r_).has_point(Vector2(p.x, p.z)): return false
	return true
func dodge(p: Vector3) -> void:  # what would block a hallway is put away, far under the floor
	if not clear_(p): g.xf.origin.y -= 90.0
func _link(a: Rect2i, b: Rect2i) -> void:
	var p := a.position + a.size / 2
	var q := b.position + b.size / 2
	var h := 3.4
	var c := p
	ways[q] = true
	if r.randf() < 0.5:
		while c.x != q.x:
			ways[c] = true
			cells[c] = maxf(h, cells.get(c, 0.0))
			c.x += signi(q.x - c.x)
	while c.y != q.y:
		ways[c] = true
		cells[c] = maxf(h, cells.get(c, 0.0))
		c.y += signi(q.y - c.y)
	while c.x != q.x:
		ways[c] = true
		cells[c] = maxf(h, cells.get(c, 0.0))
		c.x += signi(q.x - c.x)
	cells[q] = maxf(h, cells.get(q, 0.0))
func _vault() -> void:  # secret treasure room: light three braziers to open the wall
	for i in range(1, rooms.size() - 1):
		var q := rooms[i]
		for d: Vector2i in [Vector2i(-1, 0), Vector2i(1, 0)]:
			var c := Vector2i(q.position.x - 1 if d.x < 0 else q.end.x, q.position.y)
			var v := Rect2i(c.x - 3 if d.x < 0 else c.x + 1, c.y - 1, 3, 3)
			var ok := Rect2i(1, 1, N - 2, N - 2).encloses(v)
			for y in range(v.position.y - 1, v.end.y + 1):
				for x in range(v.position.x - 1, v.end.x + 1):
					if cells.has(Vector2i(x, y)) and not q.has_point(Vector2i(x, y)):
						ok = false
			if not ok or cells.has(c):
				continue
			cells[c] = 3.2
			_carve(v, 4.0)
			chests.append([rc(v), PI / 2 if d.x > 0 else -PI / 2, true])
			lights.append([rc(v) + Vector3(0, 2.6, 0), Color(1, 0.8, 0.4), 9.0])
			Kit.at(g, rc(v) + Vector3(0, 0, 3), 0)
			g.set_mat(31, Color.WHITE, 0.1, 0.8)
			g.tube([[Vector3.ZERO, 1.3, 1.3], [Vector3(0, 0.6, 0), 0.02, 0.02]], 8)
			g.xf = Transform3D.IDENTITY
			var w := Geo.new()
			w.set_mat(theme.w, theme.t, 0, 2.4)
			w.box(Vector3(0, 1.7, 0), Vector3(1.0, 3.5, 4.2))
			vault = MeshInstance3D.new()
			vault.mesh = w.mesh()
			vault.material_override = G.world.m_room
			vault.position = ctr(c)
			add_child(vault)
			World.static_body(w.faces, vault)
			for k in 3:
				var o := rooms[1 + (i + k) % (rooms.size() - 2)]
				var p := rc(o) + Vector3(1.6 * (k - 1), 0, 1.4 + k * 0.4)
				Kit.at(g, p, 0)
				g.set_mat(30, Color(0.35, 0.34, 0.33))
				g.tube([[Vector3.ZERO, 0.4, 0.4], [Vector3(0, 0.5, 0), 0.12, 0.12], [Vector3(0, 1.0, 0), 0.45, 0.45]], 6)
				g.xf = Transform3D.IDENTITY
				spots.append({"pos": p + Vector3(0, 1, 0), "label": "Light the old brazier", "kind": "brazier"})
			return
func light_brazier(sp: Dictionary) -> void:
	spots.erase(sp)
	braziers += 1
	var f := Geo.new()
	Kit.fire(f, Vector3.ZERO, 0.9)
	var m := MeshInstance3D.new()
	m.mesh = f.mesh()
	m.material_override = G.world.m_in
	m.position = sp.pos
	add_child(m)
	var o := OmniLight3D.new()
	o.light_color = theme.l
	o.omni_range = 10
	o.position = sp.pos + Vector3(0, 1, 0)
	add_child(o)
	G.sfx("fire", sp.pos)
	G.say("The brazier catches. %d of 3 are lit." % braziers)
	if braziers >= 3 and vault:
		G.say("Somewhere, stone grinds against stone. A hidden vault has opened.")
		G.sfx("boom", vault.position, -8)
		create_tween().tween_property(vault, "position:y", Y - 4.0, 2.5)
func _fire(p: Vector3) -> void:
	Kit.at(g, p, 0)
	Kit.memfire(g)
	g.xf = Transform3D.IDENTITY
	lights.append([p + Vector3(0, 1.5, 0), Color(1, 0.66, 0.34), 11.0, 2.0])
	spots.append({"pos": p + Vector3(0, 0.9, 0), "label": "Rest at the memory fire", "kind": "fire", "name": title})
	fires.append(p)
func _door_out(p: Vector3) -> void:  # p on the south wall
	Kit.at(g, p + Vector3(0, 0, -0.30 if theme.has("rough") else -0.05), PI)
	Kit.door(g, 2.8, 3.6, 16 if theme.has("rough") else theme.w, theme.t)
	g.xf = Transform3D.IDENTITY
	spots.append({"pos": p + Vector3(0, 1.4, -0.1), "label": "Leave " + title, "kind": "exit"})
	lights.append([p + Vector3(0, 3, -4), Color(0.7, 0.8, 1), 10.0])
func _raid() -> void:  # always the same shape, so a group can learn it: three keepers, two seals
	wings = {"in": Rect2i(6, 39, 6, 4), "t0": Rect2i(5, 30, 8, 7), "b0": Rect2i(3, 16, 12, 11), "t1": Rect2i(4, 5, 9, 8), "b1": Rect2i(17, 3, 12, 11), "t2": Rect2i(32, 5, 9, 8), "b2": Rect2i(29, 22, 14, 14)}
	for k: String in wings:
		_carve(wings[k], 13.0 if k == "b2" else 10.0 if k[0] == "b" else 6.4)
		rooms.append(wings[k])
	for q: Rect2i in [Rect2i(8, 37, 2, 2), Rect2i(8, 27, 2, 3), Rect2i(8, 13, 2, 3), Rect2i(13, 8, 4, 2), Rect2i(29, 8, 3, 2), Rect2i(36, 13, 2, 9)]:
		_carve(q, 4.4)
	entry = rc(wings["in"]) + Vector3(0, 0.1, 4)
	_door_out(Vector3(rc(wings["in"]).x, Y, wings["in"].end.y * C))
	_fire(rc(wings["in"]) + Vector3(-5, 0, 2))
	_fire(rc(wings.t1) + Vector3(-12, 0, 10))
	_fire(rc(wings.t2) + Vector3(12, 0, -10))
	for a: Array in [["b0", Vector3(9 * C, Y, 14.5 * C), Vector3(8.4, 5.0, 1.2), [Vector2i(8, 14), Vector2i(9, 14)]], ["b1", Vector3(30.5 * C, Y, 9 * C), Vector3(1.2, 5.0, 8.4), [Vector2i(30, 8), Vector2i(30, 9)]]]:
		var w := Geo.new()
		w.set_mat(theme.w, theme.t.lightened(0.15), 0, 2.4)
		w.box(Vector3(0, 2.4, 0), a[2])
		w.set_mat(12, theme.l, 1.3, 1.0)
		var o: Vector3 = Vector3(0, 0, 0.62) if a[2].x > a[2].z else Vector3(0.62, 0, 0)
		var sw: Vector3 = Vector3(1, 0, 0) if a[2].x > a[2].z else Vector3(0, 0, 1)
		for sd: float in [-1.0, 1.0]:
			for i in 3:
				w.box(Vector3(0, 1.2 + i * 1.1, 0) + o * sd, sw * (2.6 - absf(i - 1) * 1.1) + Vector3(0, 0.14, 0) + o.abs() * 0.1)
		var n := MeshInstance3D.new()
		n.mesh = w.mesh()
		n.material_override = G.world.m_in
		n.position = a[1]
		add_child(n)
		World.static_body(w.faces, n)
		seals[a[0]] = [n, a[3]]
	for k: String in wings:
		var q: Rect2i = wings[k]
		var m := rc(q)
		var top: float = cells[q.position]
		for i in 3:
			_torch(Vector2i(q.position.x + 1 + i * (q.size.x - 3) / 2, q.position.y), 2.6)
			_torch(Vector2i(q.position.x + 1 + i * (q.size.x - 3) / 2, q.end.y - 1), 2.6)
		if k[0] == "b":
			lights.append([m + Vector3(0, top - 2.5, 0), theme.l, 34.0, 2.2])
			for i in (8 if k == "b2" else 6):
				var a := (i + 0.5) * TAU / (8 if k == "b2" else 6)
				Kit.at(g, m + Vector3(cos(a) * q.size.x * 1.35, 0, sin(a) * q.size.y * 1.35), a)
				if theme.has("rough"):
					Kit.spike(g, top * 0.7, 1.3, theme.w)
				else:
					Kit.pillar(g, top, 0.8, theme.w)
			for i in 14:
				var a := i * TAU / 14
				Kit.at(g, m + Vector3(cos(a), 0, sin(a)) * minf(q.size.x, q.size.y) * 1.1, -a)
				g.set_mat(12, theme.l, 0.9, 1.0)
				g.solid = false
				g.box(Vector3(0, 0.012, 0), Vector3(0.22, 0.02, 1.7))
				g.solid = true
			Kit.at(g, m + Vector3(0, top * 0.62, -q.size.y * 2 + 0.2), 0)
			if not theme.has("rough"):
				Kit.banner(g, Color(0.5, 0.12, 0.14), 3.6)
		elif k != "in":
			lights.append([m + Vector3(0, 4.4, 0), theme.l, 18.0, 1.3])
			for i in 7:
				var p := Vector3(r.randf_range(q.position.x * C + 1.2, q.end.x * C - 1.2), Y, q.position.y * C + 1.0 if i % 2 == 0 else q.end.y * C - 1.0)
				if absf(p.x - 9 * C) < 5 or absf(p.x - 37 * C) < 5:
					continue
				Kit.at(g, p, 0)
				match src.theme:
					"crypt": Kit.coffin(g, i % 3 == 0)
					"ice": Kit.crystals(g, r, Color(0.45, 0.8, 1))
					_: Kit.spike(g, r.randf_range(1, 2.6), 0.7, 15)
			chests.append([m + Vector3(0, 0, -q.size.y * 2 + 1.0) if k != "t1" else m + Vector3(-q.size.x * 2 + 1.0, 0, 0), 0.0 if k != "t1" else PI / 2, k == "t2"])
		if src.theme == "lava" and k[0] == "b":
			for i in 5:
				var a := i * TAU / 5 + 0.3
				Kit.at(g, m + Vector3(cos(a) * q.size.x * 1.7, 0, sin(a) * q.size.y * 1.7), 0)
				g.set_mat(7, Color(1, 0.7, 0.5), 1.0, 1.6)
				g.solid = false
				g.cyl(Vector3(0, 0.03, 0), 1.7, 1.7, 0.02, 9)
				g.solid = true
		g.xf = Transform3D.IDENTITY
func _pit() -> void:  # a round of sand under a high roof, with people in the stands
	theme = {"w": 16, "f": 2, "c": 17, "t": Color(1.12, 1.0, 0.8), "fog": Color(0.12, 0.09, 0.06), "amb": Color(0.42, 0.36, 0.3), "l": Color(1, 0.75, 0.42)}
	rooms.append(Rect2i(16, 16, 14, 14))
	var m := rc(rooms[0])
	for y in N:
		for x in N:
			if Vector2(x + 0.5 - 23, y + 0.5 - 23).length() < 7.9:
				cells[Vector2i(x, y)] = 15.0
	entry = m + Vector3(0, 0.1, 17.5)
	for i in 40:  # the ring wall, then three steps of seats
		var a := i * TAU / 40
		for t: Array in [[20.6, 3.2, 1.2, 16, Color(0.95, 0.85, 0.72)], [22.4, 3.9, 2.4, 9, Color(0.85, 0.8, 0.72)], [24.8, 5.0, 2.4, 9, Color(0.8, 0.75, 0.68)], [27.4, 6.2, 2.8, 9, Color(0.75, 0.7, 0.64)]]:
			if i == 10 and t[0] < 21:
				continue
			Kit.at(g, m + Vector3(cos(a), 0, sin(a)) * t[0], -a + PI / 2)
			g.set_mat(t[3], t[4], 0, 2.0)
			g.box(Vector3(0, t[1] / 2, 0), Vector3(t[0] * TAU / 40 + 0.25, t[1], t[2]))
		if i % 5 == 0:
			Kit.at(g, m + Vector3(cos(a), 0, sin(a)) * 19.9 + Vector3(0, 3.2, 0), -a - PI / 2)
			Kit.banner(g, Color(0.6, 0.13, 0.12) if i % 10 == 0 else Color(0.14, 0.28, 0.55), 2.4)
			lights.append([m + Vector3(cos(a), 0, sin(a)) * 18.5 + Vector3(0, 5.5, 0), theme.l, 16.0, 1.5])
			Kit.at(g, m + Vector3(cos(a + 0.08), 0, sin(a + 0.08)) * 20.6 + Vector3(0, 3.2, 0), 0)
			g.set_mat(30, Color(0.35, 0.34, 0.33))
			g.tube([[Vector3.ZERO, 0.35, 0.35], [Vector3(0, 0.5, 0), 0.5, 0.5]], 6)
			Kit.fire(g, Vector3(0, 0.5, 0), 0.8)
	g.xf = Transform3D.IDENTITY
	lights.append([m + Vector3(0, 11, 0), Color(1, 0.9, 0.74), 34.0, 2.4])
	for i in 4:
		var a := i * TAU / 4 + PI / 4
		Kit.at(g, m + Vector3(cos(a), 0, sin(a)) * 9.0, a)
		g.set_mat(16, Color(0.9, 0.82, 0.7), 0, 1.6)
		g.tube([[Vector3.ZERO, 1.0, 1.0], [Vector3(0, 0.4, 0), 0.8, 0.8], [Vector3(0, 2.6 + (i % 2) * 1.2, 0), 0.7, 0.7]], 9)
	g.xf = Transform3D.IDENTITY
	_door_out(m + Vector3(0, 0, 19.9))
	for i in 16:
		var a := i * TAU / 16 + 0.17
		var t := i % 3
		var q := G.deeds.figure(self, m + Vector3(cos(a), 0, sin(a)) * [22.4, 24.8, 27.2][t] + Vector3(0, [3.9, 5.0, 6.2][t], 0), -a + PI / 2, i * 31 + 5, G.pick(Feats.COLS, r))
		q.sit = false
func _ghall() -> void:
	var c: Color = Feats.COLS[src.col]
	theme = TH.house.duplicate()
	theme.w = 16
	theme.f = 9
	var q := Rect2i(19, 17, 8, 11)
	rooms.append(q)
	var h := 8.4
	_carve(q, h)
	var m := rc(q)
	var W := q.size.x * 2.0
	var D := q.size.y * 2.0
	var P := func(x: float, z: float, yaw := 0.0) -> void:
		Kit.at(g, m + Vector3(x, 0, z), yaw)
	entry = m + Vector3(0, 0.1, D - 2.4)
	_door_out(m + Vector3(0, 0, D))
	P.call(0, 1)
	Kit.rug(g, 3.0, D * 1.6, c.darkened(0.15))
	g.xf = Transform3D.IDENTITY
	g.set_mat(26, Color(0.8, 0.7, 0.62))
	for i in 8:
		g.box(m + Vector3(0, h - 0.2, -D + 1 + i * D * 2 / 7.4), Vector3(W * 2, 0.4, 0.4), Basis.IDENTITY, true)
	for x: float in [-W * 0.5, W * 0.5]:
		for i in 4:
			P.call(x, -D * 0.62 + i * D * 0.42)
			Kit.pillar(g, h, 0.5, 16)
			P.call(x, -D * 0.62 + i * D * 0.42 + 0.62)
			g.xf.origin.y += 5.4
			Kit.banner(g, c, 2.8)
			lights.append([m + Vector3(x * 0.55, 3.6, -D * 0.62 + i * D * 0.42), Color(1, 0.8, 0.55), 11.0, 1.4])
	g.xf = Transform3D.IDENTITY
	lights.append([m + Vector3(0, h - 1.2, 0), Color(1, 0.88, 0.72), 30.0, 1.6])
	g.set_mat(16)
	g.box(m + Vector3(0, 0.15, -D + 2.2), Vector3(8, 0.3, 4))
	P.call(0, -D + 1.5)
	g.set_mat(17, Color(0.6, 0.4, 0.3))
	g.box(Vector3(0, 0.8, 0), Vector3(1.4, 0.9, 1))
	g.box(Vector3(0, 2.0, -0.45), Vector3(1.5, 2.8, 0.2))
	g.set_mat(31)
	g.box(Vector3(0, 3.45, -0.45), Vector3(1.7, 0.18, 0.25))
	for x: float in [-3.0, 0.0, 3.0]:
		P.call(x, -D + 0.12)
		g.xf.origin.y += h - 0.9
		Kit.banner(g, c, 4.0 if x == 0 else 3.2)
	for x: float in [-W + 0.5, W - 0.5]:
		P.call(x, -2, PI / 2 if x < 0 else -PI / 2)
		Kit.hearth(g)
		lights.append([m + Vector3(x * 0.86, 1.0, -2), Color(1, 0.7, 0.45), 13.0, 2.2])
	_fire(m + Vector3(0, 0, 3.5))
	for x: float in [-W * 0.27, W * 0.27]:
		P.call(x, -4.5, PI / 2)
		Kit.table(g, 4.4, 1.2)
		for b: float in [-1.1, 1.1]:
			P.call(x + b, -4.5, PI / 2)
			Kit.bench(g, 4)
	P.call(2.9, -D + 3.4, 0.0)
	Kit.crate(g, 1.2)
	g.set_mat(31)
	g.box(Vector3(0, 0.75, 0.62), Vector3(0.3, 0.3, 0.06))
	spots.append({"pos": m + Vector3(2.9, 1, -D + 3.4), "label": "Open the guild chest", "kind": "gpage", "page": "guild"})
	var U: Array = src.ups
	var st := func(x: float, z: float, yaw: float, build_: Callable, label: String, s: String) -> void:
		P.call(x, z, yaw)
		build_.call(g)
		spots.append({"pos": m + Vector3(x, 1, z), "label": label, "kind": "station", "st": s})
	if "forge" in U:
		st.call(W - 3, 8.5, 0.0, Kit.anvil, "Use anvil", "forge")
		P.call(W - 1.6, 11.5, -PI / 2)
		Kit.forge(g)
		lights.append([m + Vector3(W - 3, 1.5, 11), Color(1, 0.55, 0.25), 9.0, 1.8])
	if "alchemy" in U:
		st.call(-W + 2.2, 8.5, PI / 2, Kit.alch, "Use alchemy table", "alchemy")
	if "enchant" in U:
		st.call(-W + 2.4, 13.5, PI / 2, Kit.enchant, "Use enchanting altar", "enchant")
		lights.append([m + Vector3(-W + 2.4, 2, 13.5), Color(0.6, 0.6, 1), 8.0, 1.5])
	if "quarters" in U:
		for i in 3:
			P.call(W - 1.6, -D + 6 + i * 3.4, -PI / 2)
			Kit.bed(g, c.lightened(0.1))
			spots.append({"pos": m + Vector3(W - 1.6, 0.8, -D + 6 + i * 3.4), "label": "Sleep", "kind": "bed"})
		st.call(-W + 2.2, 1.6, PI / 2, Kit.cauldron, "Cook", "cook")
	if "vault" in U:
		for i in 3:
			P.call(4.4 + i * 1.2, -D + 1.4)
			Kit.crate(g, 0.9 + (i % 2) * 0.3)
		P.call(5.6, -D + 3.2)
		g.set_mat(31, Color.WHITE, 0.1, 0.8)
		g.tube([[Vector3.ZERO, 1.0, 1.0], [Vector3(0, 0.5, 0), 0.02, 0.02]], 8)
	if "banners" in U:
		P.call(-4.6, -D + 4.0)
		Kit.table(g, 2.6, 1.8)
		g.set_mat(39)
		g.box(Vector3(0, 0.9, 0), Vector3(2.2, 0.03, 1.4))
		for i in 6:
			g.set_mat(31, Feats.COLS[i])
			g.box(Vector3(-0.9 + i * 0.36, 1.0, sin(i * 2.0) * 0.5), Vector3(0.07, 0.2, 0.07))
		spots.append({"pos": m + Vector3(-4.6, 1, -D + 4.0), "label": "Look over the war table", "kind": "gpage", "page": "land"})
	var T: Array = src.trophies
	for i in T.size():
		var sd := -1.0 if i % 2 == 0 else 1.0
		var z := -D + 5.0 + (i / 2) * 6.2 if sd < 0 or "quarters" not in U else -D + 5.0 + (i / 2) * 6.2
		P.call(sd * (W - 0.1), z, PI / 2 if sd < 0 else -PI / 2)
		g.xf.origin.y += 4.3
		g.set_mat(17, Color(0.55, 0.38, 0.28))
		g.solid = false
		g.box(Vector3(0, 0, 0.05), Vector3(2.6, 1.5, 0.1))
		g.set_mat(31, Color(1.1, 0.95, 0.6), 0.05, 0.8)
		g.box(Vector3(0, 0.22, 0.16), Vector3(0.62, 0.62, 0.12), Basis(Vector3.BACK, PI / 4))
		for a: float in [-0.7, 0.7]:
			g.box(Vector3(0, 0.22, 0.13), Vector3(0.09, 1.5, 0.05), Basis(Vector3.BACK, a))
		g.solid = true
		Deeds.plate(self, m + Vector3(sd * (W - 0.24), 3.78, z), T[i], 24, Color(1, 0.9, 0.66), false, PI / 2 if sd < 0 else -PI / 2, 30)
	g.xf = Transform3D.IDENTITY
	Deeds.plate(self, m + Vector3(0, 3.95, -D + 1.32), title, 54, Color(1, 0.9, 0.66), false, 0.0, 60)
	if not src.land.is_empty():
		Deeds.plate(self, m + Vector3(0, 3.6, -D + 1.32), "Holds " + ", ".join(src.land), 24, Color(0.9, 0.85, 0.75), false, 0.0, 40)
	for x: float in [-2.6, 2.6]:
		G.deeds.figure(self, m + Vector3(x, 0.3, -D + 3.0 if x < 0 else -D + 1.6), PI, int(x * 10) + src.col, c, true)
func _room() -> void:
	var sz: Vector2i = {"tavern": Vector2i(4, 5), "hall": Vector2i(5, 7), "guild": Vector2i(5, 5), "chapel": Vector2i(4, 6), "home": Vector2i(2, 3), "forsale": Vector2i(3, 3)}.get(itype, Vector2i(3, 3))
	var q := Rect2i(20, 20, sz.x, sz.y)
	rooms.append(q)
	var h := 6.4 if itype in ["hall", "chapel", "guild"] else 3.9
	_carve(q, h)
	var m := rc(q)
	var W := q.size.x * 2.0
	var D := q.size.y * 2.0
	if itype in ["chapel", "hall"]:
		theme = theme.duplicate()
		theme.w = 23 if region == 8 or itype == "chapel" else 16
		theme.f = 9
	entry = m + Vector3(0, 0.1, D - 1.8)
	Kit.at(g, m + Vector3(0, 0, D - 0.02), PI)
	Kit.door(g, 1.3, 2.5, 17 if theme.w == 20 else theme.w, Color(0.6, 0.5, 0.42) if theme.w == 20 else theme.t)
	g.xf = Transform3D.IDENTITY
	lights.append([m + Vector3(0, 2.2, D - 0.9), Color(1, 0.7, 0.4), 5.0, 0.8])
	spots.append({"pos": m + Vector3(0, 1.3, D), "label": "Leave", "kind": "exit"})
	lights.append([m + Vector3(0, h - 0.9, 0), Color(1, 0.88, 0.72), maxf(W, D) * 2.4, 2.1])
	lights.append([m + Vector3(0, 1.4, D - 1.6), Color(0.8, 0.85, 1), 5.0, 0.6])
	var P := func(x: float, z: float, yaw := 0.0) -> void:
		Kit.at(g, m + Vector3(x, 0, z), yaw)
	g.set_mat(26, Color(0.8, 0.7, 0.62))
	for i in q.size.y + 1:
		g.box(m + Vector3(0, h - 0.15, -D + i * C * D * 2 / (q.size.y * C)), Vector3(W * 2, 0.3, 0.3), Basis.IDENTITY, true)
	if itype != "chapel":
		P.call(-W + 0.5, -D * 0.2, PI / 2)
		Kit.hearth(g)
		lights.append([m + Vector3(-W + 1.8, 1.0, -D * 0.2), Color(1, 0.76, 0.52), 12.0, 2.4])
	var sh := {"tavern": "innkeeper", "shop": "trader", "alchemist": "apothecary", "smith": "smith_in", "chapel": "priest", "hall": "ruler", "guild": "guildmaster", "home": "resident"}
	match itype:
		"tavern":
			P.call(W - 3.2, -D + 2.6)
			Kit.counter(g, 5)
			folk.append({"role": "innkeeper", "at": m + Vector3(W - 3.2, 0, -D + 1.5)})
			P.call(W - 3, -D + 0.4)
			Kit.shelf(g, 3)
			for i in 4:
				var tx := -W * 0.35 + (i % 2) * W * 0.8
				var tz := -D * 0.05 + (i / 2) * D * 0.5
				P.call(tx, tz)
				Kit.table(g)
				for z: float in [-0.9, 0.9]:
					P.call(tx, tz + z, 0.0)
					Kit.bench(g)
			for i in 4:
				folk.append({"role": "patron", "at": m + Vector3(-W * 0.35 + (i % 2) * W * 0.8 + 1.5, 0, -D * 0.05 + (i / 2) * D * 0.5)})
			folk.append({"role": "adventurer", "at": m + Vector3(-W + 3, 0, -D * 0.2 + 1.6)})
			spots.append({"pos": m + Vector3(-W + 1.6, 1, -D * 0.2), "label": "Cook at the hearth", "kind": "station", "st": "cook"})
			P.call(-W + 1.2, -D + 1.6)
			Kit.bed(g)
			spots.append({"pos": m + Vector3(-W + 1.2, 0.8, -D + 1.6), "label": "Rent a bed (10 gold)", "kind": "bed", "cost": 10})
			for i in 5:
				_loose("mug" if i % 2 else "plate", m + Vector3(-W * 0.35 + (i % 2) * W * 0.8 + (i - 2) * 0.2, 0.86, -D * 0.05 + (i / 3) * D * 0.5))
		"shop", "alchemist", "smith":
			P.call(0, -D + 2.8)
			Kit.counter(g, 4)
			folk.append({"role": sh[itype], "at": m + Vector3(0, 0, -D + 1.7)})
			for x: float in [-W + 1.3, W - 1.3]:
				P.call(x, -D + 0.35)
				Kit.shelf(g)
			P.call(W - 0.4, 1, -PI / 2)
			Kit.shelf(g)
			P.call(W - 1, D - 1.4)
			Kit.barrel(g)
			P.call(-W + 1, D - 1.4)
			Kit.crate(g)
			if itype == "alchemist":
				P.call(-1.5, 1.5, 0.0)
				Kit.alch(g)
				spots.append({"pos": m + Vector3(-1.5, 1, 1.5), "label": "Use alchemy table", "kind": "station", "st": "alchemy"})
			if itype == "smith":
				P.call(1.5, 1.5)
				Kit.anvil(g)
				spots.append({"pos": m + Vector3(1.5, 1, 1.5), "label": "Use anvil", "kind": "station", "st": "forge"})
			for i in 4:
				_loose(["bottle", "bowl", "candle", "cup"][i], m + Vector3(-1.4 + i * 0.9, 1.1, -D + 2.8), true)
		"chapel":
			for i in 5:
				for x: float in [-1.0, 1.0]:
					P.call(x * 2.6, -D * 0.35 + i * 2.2)
					Kit.bench(g, 3.4)
			P.call(0, -D + 1.6)
			Kit.statue(g, 23, 1.0)
			folk.append({"role": "priest", "at": m + Vector3(1.8, 0, -D + 3.2)})
			spots.append({"pos": m + Vector3(0, 1.2, -D + 2.6), "label": "Pray at the altar", "kind": "shrine", "id": -1})
			lights.append([m + Vector3(0, 3.5, -D + 3), Color(1, 0.9, 0.6), 12.0, 1.6])
			P.call(0, 1)
			Kit.rug(g, 1.8, D * 1.5, Color(0.6, 0.12, 0.14))
			for x: float in [-W + 0.15, W - 0.15]:
				for i in 3:
					P.call(x, -D * 0.5 + i * D * 0.5, PI / 2 if x < 0 else -PI / 2)
					g.set_mat(21, Color(0.6, 0.8, 1.3), 0.8)
					g.quad(Vector3(-0.6, 2, 0.05), Vector3(1.2, 0, 0), Vector3(0, 2.6, 0), true)
		"hall", "guild":
			P.call(0, 0)
			Kit.rug(g, 2.4, D * 1.7, Color(0.55, 0.1, 0.12) if itype == "hall" else Color(0.15, 0.3, 0.45))
			for x: float in [-W * 0.6, W * 0.6]:
				for i in 3:
					P.call(x, -D * 0.5 + i * D * 0.5)
					Kit.pillar(g, h, 0.4, 16)
			g.set_mat(16)
			g.xf = Transform3D.IDENTITY
			g.box(m + Vector3(0, 0.12, -D + 1.8), Vector3(6, 0.24, 3))
			P.call(0, -D + 1.2)
			g.set_mat(17, Color(0.6, 0.4, 0.3))
			g.box(Vector3(0, 0.7, 0), Vector3(1.3, 0.9, 1))
			g.box(Vector3(0, 1.8, -0.45), Vector3(1.4, 2.6, 0.2))
			g.set_mat(31)
			g.box(Vector3(0, 3.15, -0.45), Vector3(1.5, 0.15, 0.25))
			folk.append({"role": sh[itype], "at": m + Vector3(0, 0, -D + 3.6)})
			for x: float in [-2.6, 2.6]:
				P.call(x, -D + 0.1)
				g.xf.origin.y += h - 1.4
				Kit.banner(g, Sites.CREST[region], 3.2)
				folk.append({"role": "guard", "at": m + Vector3(x, 0, -D + 3.6)})
			P.call(W - 2, D * 0.4, PI / 2)
			Kit.table(g, 3)
			P.call(W - 0.4, -D * 0.2, -PI / 2)
			Kit.shelf(g, 3)
			if itype == "guild":
				P.call(-W + 2, D * 0.5)
				Kit.enchant(g)
				spots.append({"pos": m + Vector3(-W + 2, 1, D * 0.5), "label": "Use enchanting altar", "kind": "station", "st": "enchant"})
				P.call(-W + 5, D * 0.6)
				Kit.alch(g)
				spots.append({"pos": m + Vector3(-W + 5, 1, D * 0.6), "label": "Use alchemy table", "kind": "station", "st": "alchemy"})
				folk.append({"role": "mage", "at": m + Vector3(-W + 3.6, 0, D * 0.3)})
		_:
			var own := itype == "forsale"
			P.call(W - 1.2, -D + 1.7)
			Kit.bed(g, Color(0.2, 0.35, 0.55))
			P.call(0.5, 1)
			Kit.table(g, 1.5)
			P.call(0.5, 1.9)
			Kit.chair(g)
			P.call(-0.6, -D + 0.35)
			Kit.shelf(g, 1.6)
			P.call(W - 0.8, D - 1)
			Kit.barrel(g)
			if itype == "jail":
				spots.clear()
				spots.append({"pos": m + Vector3(W - 1.2, 0.8, -D + 1.7), "label": "Serve your sentence", "kind": "jailbed"})
				spots.append({"pos": m + Vector3(0, 1.3, D), "label": "Pick the cell lock", "kind": "jaildoor"})
			elif own:
				folk.clear()
				spots.append({"pos": m + Vector3(0, 1.3, D * 0.3), "label": "Buy this house (1200 gold)", "kind": "buyhouse"})
				spots.append({"pos": m + Vector3(W - 1.2, 0.8, -D + 1.7), "label": "Sleep", "kind": "bed", "own": true})
				spots.append({"pos": m + Vector3(-W + 1.6, 1, -D * 0.2), "label": "Cook at the hearth", "kind": "station", "st": "cook"})
				P.call(-W + 1.2, D - 1.2, PI)
				Kit.crate(g, 1.1)
				spots.append({"pos": m + Vector3(-W + 1.2, 1, D - 1.2), "label": "Open storage", "kind": "stash"})
			else:
				folk.append({"role": "resident", "at": m + Vector3(0, 0, -0.5)})
				chests.append([m + Vector3(-W + 0.8, 0, D - 1.2), PI / 2])
				for i in 4:
					_loose(["plate", "cup", "bread", "candle"][i], m + Vector3(0.1 + i * 0.26, 0.86, 1), true)
	g.xf = Transform3D.IDENTITY
func _loose(id: String, p: Vector3, owned := true) -> void:
	var k := "%s_%d" % [key, spots.size()]
	if G.s.looted.has(k):
		return
	var n := MeshInstance3D.new()
	n.mesh = Gear.junk_mesh(id)
	n.material_override = G.world.m_in
	n.position = p
	add_child(n)
	spots.append({"pos": p, "label": ("Steal " if owned else "Take ") + Items.D[id].n, "kind": "item", "item": id, "owned": owned, "node": n, "id": k})
func _hollow() -> void:
	for y in N:
		for x in N:
			var d := Vector2(x - 23, y - 23).length() + G.h1(x / 2, y / 2) * 3
			if d < 17:
				cells[Vector2i(x, y)] = 16.0 + (17 - d) * 0.9
	_carve(Rect2i(21, 38, 4, 6), 6.0)
	rooms.append(Rect2i(21, 38, 4, 6))
	entry = Vector3(23 * C, Y + 0.1, 41 * C)
	var dz := 44 * C - 0.5
	g.set_mat(41)
	g.quad(Vector3(23 * C + 1.4, Y, dz), Vector3(-2.8, 0, 0), Vector3(0, 3.6, 0), true)
	spots.append({"pos": Vector3(23 * C, Y + 1.4, dz), "label": "Return to the surface", "kind": "exit"})
	lights.append([Vector3(23 * C, Y + 4, 42 * C), theme.l, 12.0])
	town = Site.new()
	town.place = {"id": 900 + src.place, "type": "city", "sub": "in", "region": 6, "rad": 60.0, "pos": Vector3(23 * C, Y, 23 * C), "lv": 16, "name": title}
	town.pos = town.place.pos
	town.r = r
	town.gy = func(_q: Vector3) -> float:
		return Y
		town.g.solid = true
	var kinds := ["hall", "tavern", "smith", "shop", "alchemist", "guild", "chapel", "forsale"]
	var dst := Towns.style(town.place, r)
	for i in 16:
		var a := i * TAU / 16 + 0.2
		if absf(angle_difference(a, PI / 2)) > 0.25:
			var k: String = kinds[i] if i < 8 else "home"
			Sites.house(town, town.pos + Vector3(cos(a), 0, sin(a)) * (30.0 if i % 2 else 45.0), -a - PI / 2, 8, 8, 1 + i % 2, dst, k, {"hall": "Hall of the Deep Hallmaster", "tavern": "The Glowcap", "smith": "The Undying Forge", "shop": "Lamplight Wares", "alchemist": "Spore & Stem", "guild": "Guildhall of the Deep", "chapel": "Shrine of Echoes", "forsale": "Vacant House"}.get(k, "House of " + Names.surname(r)))
	for i in 12:
		town.folk.append({"role": "guard" if i < 4 else "citizen", "i": i})
	for i in 22:
		var a := i * 2.4
		var p := town.pos + Vector3(cos(a), 0, sin(a)) * (14 + fmod(i * 7.3, 44.0))
		Kit.at(g, p, a)
		var hh := 2.0 + G.h1(i, 3) * 5
		g.set_mat(34, Color(0.9, 0.95, 1))
		g.cyl(Vector3.ZERO, 0.35, 0.2, hh, 6)
		g.set_mat(48, Color(0.7, 0.9, 1.1), 1.3, 1.4)
		g.tube([[Vector3(0, hh - 0.2, 0), hh * 0.42, hh * 0.42], [Vector3(0, hh + hh * 0.2, 0), hh * 0.25, hh * 0.25], [Vector3(0, hh + hh * 0.28, 0), 0.02, 0.02]], 8)
		if i % 2 == 0:
			lights.append([p + Vector3(0, hh * 0.8, 0), Color(0.35, 0.75, 1), 15.0, 1.4])
	Kit.at(g, town.pos, 0)
	Kit.statue(g, 41, 2.4)
	g.xf = Transform3D.IDENTITY

	spots.append_array(town.spots)
