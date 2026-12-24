class_name Burg
# The plan of towns and strongholds: straight old streets with raised walks, a square, blocks of houses with yards behind them,
# walls of many shapes that can be walked, and hollow towers with a winding stair.  All in local space: +z is the front, the keep lies at -z.
const SHAPES := [
	[[0.80, 0.58], [-0.80, 0.58], [-0.80, -0.58], [0.80, -0.58]],
	[[0.70, 0.70], [-0.70, 0.70], [-0.70, -0.70], [0.70, -0.70]],
	[[0.86, 0.45], [0.50, 0.82], [-0.50, 0.82], [-0.86, 0.45], [-0.86, -0.45], [-0.50, -0.82], [0.50, -0.82], [0.86, -0.45]],
	[[0.78, 0.60], [-0.78, 0.60], [-0.78, -0.30], [-0.52, -0.74], [0.0, -0.95], [0.52, -0.74], [0.78, -0.30]],
	[[0.82, 0.56], [-0.82, 0.56], [-0.82, -0.26], [-0.52, -0.26], [-0.52, -0.82], [0.52, -0.82], [0.52, -0.26], [0.82, -0.26]],
	[[0.84, 0.50], [0.42, 0.84], [-0.62, 0.84], [-0.88, 0.40], [-0.88, -0.36], [-0.50, -0.80], [0.34, -0.92], [0.84, -0.42]],
	[[0.62, 0.76], [-0.62, 0.76], [-0.62, -0.76], [0.62, -0.76]]]
static func stone(region: int, r: RandomNumberGenerator = null) -> Array:  # layer and tint of the walls of a land
	return [[55, Color(0.92, 0.97, 1.05)], [24, Color(1, 1, 0.95)], [24, Color(0.85, 0.88, 0.75)], [55, Color(1.02, 0.98, 0.92)], [25, Color(1.35, 1.25, 1.25)], [55, Color(1.1, 1.1, 1.06)], [24, Color.WHITE], [55, Color(0.72, 0.72, 0.78)], [55, Color(1.35, 1.2, 0.95)], [55, Color(1.05, 0.92, 0.84)]][region]
static func inside(poly: PackedVector2Array, p: Vector2, inset: float) -> bool:
	if not Geometry2D.is_point_in_polygon(p, poly): return false
	for i in poly.size():
		if Geometry2D.get_closest_point_to_segment(p, poly[i], poly[(i + 1) % poly.size()]).distance_to(p) < inset: return false
	return true
static func half(p: Dictionary) -> float:  # half the width of the square
	return (40.0 if p.rad > 200 else 33.0) if p.type == "city" else 23.0
static func frame(p: Dictionary, y: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, p.get("a", 0.0)), Vector3(p.pos.x, y, p.pos.z))
# where people arrive: on the square of a town, in front of the gate of anything else
static func fire_at(p: Dictionary) -> Vector3:
	if p.type in ["city", "town"] and p.get("sub", "") != "under":
		var q := half(p)
		return p.pos + Vector3(-q * 0.5, 0, q * 0.62).rotated(Vector3.UP, p.get("a", 0.0))
	return p.pos + Vector3((p.rad + 5.0) * 0.16 + 6.0, 0, p.rad + 5.0).rotated(Vector3.UP, p.get("a", 0.0))
static func arrive(p: Dictionary) -> Vector3:
	return fire_at(p) + Vector3(3.2, 0, 1.0).rotated(Vector3.UP, p.get("a", 0.0))

# ---------- a town ----------
class Plan:
	var poly: PackedVector2Array
	var lines: Array = []  # streets: [along x?, where, from, to, width]
	var keepout: Array[Rect2] = []
	var nav: AStarGrid2D
	func clear_of(q: Rect2, inset: float) -> bool:
		for k in keepout:
			if k.intersects(q): return false
		for c: Vector2 in [q.position, q.end, Vector2(q.position.x, q.end.y), Vector2(q.end.x, q.position.y)]:
			if not Burg.inside(poly, c, inset): return false
		return true
	func block(q: Rect2) -> void:
		var a := Vector2i((q.position / 2.0).floor())
		var b := Vector2i((q.end / 2.0).ceil())
		nav.fill_solid_region(Rect2i(a, b - a), true)
static func town(s: Site, city: bool) -> void:
	var p := s.place
	var r := s.r
	var c: Vector3 = s.ground(p.pos)
	var base := frame(p, c.y)
	var sty := Towns.style(p, r)
	var R: float = p.rad
	var sq := half(p)
	var pl := Plan.new()
	var walled: bool = city or p.id % 5 < 2
	var shape: Array = SHAPES[(p.id * 3 + p.region) % SHAPES.size()]
	var reach := (R - 5.0) if city else R - 6.0
	var fl := 1.0 if r.randf() < 0.5 else -1.0  # and its mirror image
	for v: Array in shape: pl.poly.append(Vector2(v[0] * reach * fl, v[1] * reach))
	if fl < 0: pl.poly.reverse()
	var n := int(R / 2) + 6
	pl.nav = AStarGrid2D.new()
	pl.nav.region = Rect2i(-n, -n, n * 2, n * 2)
	pl.nav.cell_size = Vector2(2, 2)
	pl.nav.offset = Vector2(1, 1)
	pl.nav.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	pl.nav.update()
	pl.nav.fill_weight_scale_region(pl.nav.region, 3.0)
	s.plan = pl
	s.base = base
	# ---- the streets
	var W := 8.0 if city else 5.6  # the main street
	var w := 6.0 if city else 4.4
	var sw := 1.9 if city else 1.4  # the raised walk on either side
	var kd := 58.0 if R > 200 else 52.0 if city else 36.0  # the court of the keep
	var kw := sq + 1.0
	var court := Rect2(-kw + w / 2 + sw, -sq - w / 2 - sw - kd, (kw - w / 2 - sw) * 2, kd - 1)
	pl.keepout.append(court)
	pl.keepout.append(Rect2(-sq, -sq, sq * 2, sq * 2))
	var xs: Array[float] = [-sq, 0.0, sq]
	var zs: Array[float] = [-sq, 0.0, sq]
	var x := sq
	while x < R:
		x += r.randf_range(52, 62) if city else r.randf_range(36, 46)
		xs.append(x)
		xs.push_front(-x + r.randf_range(-4, 4))
	x = sq
	while x < R:
		x += r.randf_range(33, 38) if city else r.randf_range(30, 36)
		zs.append(x)
		zs.push_front(-x)
	for i in xs.size() + zs.size():
		var hz := i >= xs.size()
		var at: float = zs[i - xs.size()] if hz else xs[i]
		var wd := W if at == 0.0 else w
		var from := INF
		var t := -R
		while t <= R:
			var q := Vector2(t, at) if hz else Vector2(at, t)
			var ok := inside(pl.poly, q, 0.0 if at == 0.0 else 6.5 if walled else 1.0)
			ok = ok and not (absf(q.x) < sq - 0.1 and absf(q.y) < sq - 0.1) and not court.grow(0.5).has_point(q)
			if at == 0.0 and not hz and t < 0: ok = false
			if ok and from == INF: from = t
			if (not ok or t + 1 > R) and from != INF:
				if t - from > 14: pl.lines.append([hz, at, from, t, wd])
				from = INF
			t += 1.0
	var y := 0.035
	for l: Array in pl.lines: _street(s, base, pl, l, sw, y, city)
	_paved(s, base, Rect2(-sq, -sq, sq * 2, sq * 2), 58 if city else 57, 0.05, Color(0.95, 0.93, 0.9))
	pl.nav.fill_weight_scale_region(Rect2i(int(-sq / 2), int(-sq / 2), int(sq), int(sq)), 1.0)
	# ---- walls and gates, and the road out to where the highway begins
	var gates := [Vector2(1, 0), Vector2(-1, 0)]
	if city: gates.append(Vector2(0, 1))
	var ws := stone(p.region)
	var H: float = [9.0, 7.0, 7.0, 9.5, 11.0, 8.0, 9.0, 11.5, 9.0, 8.0][p.region] if city else 6.0
	var cr: Color = Sites.CREST[p.region]
	for d: Vector2 in gates:
		var g0 := _cut(pl.poly, d)
		_way(s, base, d, g0 - (4.0 if not walled else 0.0), R + 10.0, W)
		s.gates.append(base * Vector3(d.x * (g0 - 5), 0, d.y * (g0 - 5)))
	if walled: walls(s, base, pl.poly, gates, H, ws, cr, city, r)
	# ---- the keep in its court
	var kwl: Array = ws if city else [[sty.w if sty.w not in [20, 33, 17, 26] else 55, Color(0.95, 0.93, 0.9)], [55, Color(1, 0.96, 0.9)], [24, Color.WHITE]][p.id % 3]
	var pk: int = Towns.CITY.get(p.region, ["", 0])[1] if city else [0, 2, 3, 6, 4, 9, 1, 5, 7, 8][(p.id * 3 + p.region) % 10]
	var kz := court.position.y + kd * 0.42
	var kb := base * Transform3D(Basis.IDENTITY, Vector3(0, 0, kz))
	s.use(kb.origin)
	var F := Towns.keep(s, kb, pk, r, kwl[0], kwl[1] * r.randf_range(0.9, 1.03), sty.r, sty.rt, cr.lerp(Color.from_hsv(r.randf(), 0.6, 0.6), 0.0 if city else 0.6), 1.35 if city else 0.7)
	var kn: String = "Great Hall" if city else p.name + " Keep"
	var kk := "p%d_h" % p.id
	s.spots.append({"pos": kb * Vector3(0, 1.6, F + 0.2), "label": "Enter the " + kn, "kind": "door", "itype": "hall" if city else "manor", "key": kk, "name": kn, "lv": p.lv, "out": kb * Vector3(0, 0.4, F + 2.6), "yaw": p.get("a", 0.0), "region": p.region})
	s.homes.append({"kind": "hall" if city else "manor", "out": kb * Vector3(0, 0.4, F + 2.6), "key": kk, "name": kn})
	pl.block(Rect2(-F * 1.15, kz - F * 1.1, F * 2.3, F * 2.1))
	_paved(s, base, Rect2(-3.2, kz + F, 6.4, -sq - w / 2 - kz - F), 58, 0.06, Color(0.9, 0.88, 0.86))
	for sd: float in [-1.0, 1.0]:  # a watch tower on each side that anybody may climb, trees and benches
		var tp := Vector3(sd * (court.size.x / 2 - 6.0), 0, court.end.y - 6.0)
		s.use(base * tp)
		turret(s, base * Transform3D(Basis.IDENTITY, tp), 3.8 if city else 3.3, 11.0 if city else 7.5, kwl, [], PI if sd > 0 else 0.0, r.randf() < 0.5, r)
		pl.block(Rect2(tp.x - 4.5, tp.z - 4.5, 9, 9))
		for i in 3:
			var q := base * Vector3(sd * (5.0 + i * 0.4), 0, lerpf(kz + F + 3, court.end.y - 2, i / 3.0))
			if i % 2 == 0: s.tree(18 if p.region in [3, 5, 8] else 19, q, 0.8 + r.randf() * 0.2)
			else:
				Kit.at(s.d, q, sd * -PI / 2 + p.get("a", 0.0))
				Kit.bench(s.d)
	# ---- the houses, block by block, the best addresses first
	var roles: Array = ["tavern", "smith", "shop", "chapel", "alchemist", "guild", "forsale", "shop", "tavern", "shop", "smith", "forsale", "shop", "tavern", "alchemist", "forsale"] if city else ["tavern", "smith", "shop", "chapel", "forsale", "alchemist"]
	var lots: Array = []  # [rect, facing, distance]
	var greens: Array = []
	for i in xs.size() - 1:
		for j in zs.size() - 1:
			var x0: float = xs[i] + (W if xs[i] == 0.0 else w) / 2 + sw
			var x1: float = xs[i + 1] - (W if xs[i + 1] == 0.0 else w) / 2 - sw
			var z0: float = zs[j] + (W if zs[j] == 0.0 else w) / 2 + sw
			var z1: float = zs[j + 1] - (W if zs[j + 1] == 0.0 else w) / 2 - sw
			var cell := Rect2(x0, z0, x1 - x0, z1 - z0)
			if court.intersects(cell) or cell.intersects(Rect2(-sq, -sq, sq * 2, sq * 2).grow(-1)): continue
			var far := cell.get_center().length()
			if far > sq * 2.2 and r.randf() < (0.26 if city else 0.3):
				if pl.clear_of(cell.grow(-2), 7.0 if walled else 0.0): greens.append(cell)
				continue
			var two := cell.size.y > 23.0
			for side in 2:
				if not two and (side == 0) != (absf(z0) < absf(z1)): continue
				var X := x0 + 0.4
				while X < x1 - 6.0:
					var lw := minf(r.randf_range(7.4, 10.4) if city else r.randf_range(7.2, 9.4), x1 - 0.4 - X)
					if x1 - 0.4 - X - lw < 6.0 and x1 - 0.4 - X < 11.5: lw = x1 - 0.4 - X
					if lw < 6.4: break
					var d := r.randf_range(7.4, 9.4)
					if two: d = minf(d, cell.size.y / 2 - 2.6)
					else: d = minf(d, cell.size.y - 3.0)
					var gap := minf(r.randf_range(0.9, 1.6) if city else r.randf_range(2.0, 6.0), lw - 5.2)  # no house thinner than that
					var q := Rect2(X, z0 + 1.15 if side == 0 else z1 - 1.15 - d, lw - gap, d)
					if pl.clear_of(q, 7.5 if walled else 0.5): lots.append([q, PI if side == 0 else 0.0, q.get_center().length() + r.randf() * 4])
					X += lw
			var mid := cell.get_center()
			if inside(pl.poly, mid, 4.0):  # trodden earth and worn grass behind the houses
				s.use(base * Vector3(mid.x, 0, mid.y))
				if pl.clear_of(cell, 3.0): _paved(s, base, cell, 2, 0.04, Color(0.72, 0.74, 0.66) if far < R * 0.62 else Color(0.8, 0.88, 0.6), true)
			if cell.size.y > 24 and pl.clear_of(cell.grow(-4), 6.0): _yard(s, base, cell, r)
	lots.sort_custom(func(a: Array, b: Array) -> bool: return a[2] < b[2])
	var most := (290 if R > 200 else 180) if city else 44
	var nms := {"tavern": ["The Prancing Boar", "The Drowsy Drake", "The Cracked Flagon", "The Laughing Giant", "The Ember & Ale", "The Silver Stag", "The Weary Wanderer", "The Crooked Crown", "The Merry Badger"], "smith": ["Ironsong Smithy", "Hammerfall Forge", "The Red Anvil", "Blackcoal Smithy"], "shop": ["General Goods", "The Pedlar's Rest", "Curios & Wares", "Threadbare Trading", "The Honest Scale", "Lantern & Rope"], "chapel": ["Temple of the First Light", "Chapel of the Dawn"], "alchemist": ["The Bubbling Retort", "Moonpetal Apothecary"], "guild": ["Guildhall"], "forsale": ["Vacant House"]}
	var ways: Array[Rect2] = []  # the ground in front of the doors that must stay free
	for i in mini(most, lots.size()):
		var q: Rect2 = lots[i][0]
		var kind: String = roles[i] if i < roles.size() else "home"
		var m := q.get_center()
		var at := base * Vector3(m.x, 0, m.y)
		s.use(at)
		var big := kind in ["chapel", "tavern", "guild"]
		pl.block(q.grow(0.3))
		var own := sty
		if city or r.randf() < 0.3:  # neighbours do not all build alike
			own = sty.duplicate()
			var u := r.randf()
			if u < 0.22: own.merge({"w": 16, "wt": kwl[1] * 1.05, "beam": false, "jut": 0.0}, true)
			elif u < 0.36: own.merge({"w": 20, "wt": Color(1.02, 0.98, 0.92), "beam": true}, true)
			elif u < 0.44 and sty.r != 18: own.merge({"r": 18, "rt": Color(0.95, 0.88, 0.75), "pitch": 0.8}, true)
			if r.randf() < 0.4: own.shut = G.pick([Color(0.25, 0.45, 0.3), Color(0.5, 0.2, 0.18), Color(0.25, 0.35, 0.55), Color(0.6, 0.5, 0.25), Color(0.7, 0.68, 0.6)], r)
			own.door = G.pick([Color.WHITE, Color(0.7, 0.9, 1.3), Color(1.3, 0.7, 0.6), Color(0.7, 1.2, 0.75), Color(1.3, 1.1, 0.6)], r)
		var front := func(l: float) -> Rect2: return Rect2(m.x - 1.4, q.position.y - l if lots[i][1] > 1.0 else q.end.y, 2.8, l)
		var way: Rect2 = front.call(3.9 + own.stilt * 1.6 if own.stilt > 0.1 else 2.2)
		if own.stilt > 0.1 and ways.any(func(o: Rect2) -> bool: return o.intersects(way)):  # its ramp would run into the one across the street
			own = own.duplicate()
			own.stilt = 0.0
			way = front.call(2.2)
		ways.append(way)
		Sites.house(s, at, p.get("a", 0.0) + lots[i][1], q.size.x, q.size.y, 2 if big or r.randf() < (0.62 if city else 0.3) else 3 if city and r.randf() < 0.2 else 1, own, kind, G.pick(nms[kind], r) if nms.has(kind) else "House of " + Names.surname(r))
	for i in range(most, lots.size()):  # and gardens where nobody has built yet
		var q: Rect2 = lots[i][0]
		s.use(base * Vector3(q.get_center().x, 0, q.get_center().y))
		_garden(s, base, q, r)
	for i in greens.size():
		s.use(base * Vector3(greens[i].get_center().x, 0, greens[i].get_center().y))
		_green(s, base, pl, greens[i], i, r, cr)
	# ---- the square
	s.use(c)
	var g := s.g
	Kit.at(g, c + Vector3(0, 0.05, 0), p.get("a", 0.0))
	Towns.monument(g, Towns.MON[(p.id * 4 + p.region) % 9] if not city else ["obelisk", "stones", "bonfire", "fountain", "obelisk", "bell", "well", "cross", "statue", "bonfire"][p.region], cr, 23 if p.region in [5, 8] else 16, s)
	pl.block(Rect2(-3, -3, 6, 6))
	var ns := 10 if city else 4
	for i in ns:  # two rows of stalls
		var sx := lerpf(-0.62, 0.62, (i % (ns / 2)) / float(ns / 2 - 1)) * sq
		var sz := sq * (-0.42 if i < ns / 2 else 0.30)
		if absf(sx) < 5.0: sz *= 1.5
		Kit.at(g, base * Vector3(sx, 0.05, sz), p.get("a", 0.0) + (PI if i < ns / 2 else 0.0))
		Kit.stall(g, G.pick([Color(0.75, 0.2, 0.15), Color(0.2, 0.4, 0.65), Color(0.25, 0.5, 0.25), Color(0.8, 0.6, 0.15), Color(0.55, 0.25, 0.5)], r))
		s.stalls.append(g.xf * Vector3(0, 0, -1.0))
		pl.block(Rect2(sx - 1.8, sz - 1.2, 3.6, 2.4))
	for i in Feats.PLOTS:
		var q := Vector3((i - (Feats.PLOTS - 1) * 0.5) * sq * 0.56, 0, -sq * 0.80)
		if absf(q.x) < 4.5: q = Vector3(sq * 0.80, 0, sq * 0.80)
		s.plots.append([base * q, p.get("a", 0.0) + (0.0 if q.z < 0 else PI)])
		pl.block(Rect2(q.x - 2.4, q.z - 2, 4.8, 4))
	# the horse dealer and the wagons that take people from town to town
	var hb := base * Transform3D(Basis(Vector3.UP, PI / 2), Vector3(-sq * 0.82, 0, -sq * 0.05))
	s.buggy = [base * Transform3D(Basis(Vector3.UP, 0.0), Vector3(sq * 0.80, 0, -sq * 0.1))]
	pl.block(Rect2(sq * 0.80 - 2, -sq * 0.1 - 4, 4, 9))
	s.horses = hb
	_stable(s, hb, r)
	pl.block(Rect2(-sq * 0.82 - 3, -sq * 0.05 - 5, 6, 10))
	for i in (12 if city else 6):
		var q := Vector3([-1, 1][i % 2] * sq * r.randf_range(0.42, 0.9), 0, sq * r.randf_range(0.42, 0.9) * (1 if i % 4 < 2 else -1))
		if q.distance_to(Vector3(-sq * 0.5, 0, sq * 0.62)) < 6 or s.plots.any(func(o: Array) -> bool: return (o[0] as Vector3).distance_to(base * q) < 5): continue
		Kit.at(s.d, base * q, r.randf() * TAU)
		if i % 3 == 0: Kit.crate(s.d)
		elif i % 3 == 1: Kit.barrel(s.d)
		else: Kit.bench(s.d)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_lamp(s, base * Vector3(sx * (sq - 2.2), 0, sz * (sq - 2.2)))
			s.tree([19, 2, 5, 17, 6, 27, 1, 8, 18, 6][p.region] if city else [1, 8, 5, 21, 6, 18, 1, 25, 21, 17][p.region], base * Vector3(sx * (sq - 6), 0, sz * (sq - 4)), 0.75)
	# something tall to know the town by
	for i in range(greens.size() - 1, -1, -1):
		var cell: Rect2 = greens[i]
		if s.has_meta("mark") or cell.size.y < 15: continue
		s.set_meta("mark", true)
	if not city and p.region == 5: Sites.dock(s)
	# ---- the people
	var np := 64 if city else 24
	for i in np: s.folk.append({"role": "guard" if i < (10 if city else 4) else "farmer" if i % 3 == 0 and not city else "citizen", "i": i, "core": i % 5 < 3})
	var k := 0
	for h: Dictionary in s.homes:
		if h.kind == "smith":
			s.folk.append({"role": "smith", "i": 100 + k, "home": h})
			k += 1
	for i in s.stalls.size(): s.folk.append({"role": "merchant", "i": 120 + i, "at": s.stalls[i]})
static func _cut(poly: PackedVector2Array, d: Vector2) -> float:  # how far the wall is in that direction
	for i in poly.size():
		var h: Variant = Geometry2D.segment_intersects_segment(Vector2.ZERO, d * 999, poly[i], poly[(i + 1) % poly.size()])
		if h != null: return (h as Vector2).length()
	return 50.0
static func _fade(g: Geo, a: Vector3, b: Vector3, o: Vector3) -> void:  # a strip from a-b outwards that ends in crumbs, not in a line
	g.quad(a + o, b - a, -o)
	var n := g.v.size()
	var e := Color(g.tint, 0.0)
	g.c[n - 4] = e
	g.c[n - 1] = e
	var L := g.ts
	for i in range(n - 4, n):
		var p := (g.xf.affine_inverse() * g.v[i]) / L
		g.uv[i] = Vector2(p.x, p.z)
static func _paved(s: Site, base: Transform3D, q: Rect2, l: int, y: float, t: Color, soft := false) -> void:
	var g := s.g
	g.xf = base
	g.set_mat(l, t, 0, 3.0)
	g.solid = false
	if soft and minf(q.size.x, q.size.y) > 6:
		q = q.grow(-1.0)
		var P := [Vector3(q.position.x, y, q.end.y), Vector3(q.end.x, y, q.end.y), Vector3(q.end.x, y, q.position.y), Vector3(q.position.x, y, q.position.y)]
		var O := [Vector3(0, -0.02, 2.4), Vector3(2.4, -0.02, 0), Vector3(0, -0.02, -2.4), Vector3(-2.4, -0.02, 0)]
		for k in 4:
			var a: Vector3 = P[k]
			var b: Vector3 = P[(k + 1) % 4]
			_fade(g, a, b, O[k])
			var o0: Vector3 = O[k]
			var o1: Vector3 = O[(k + 1) % 4]
			var m := (o0 + o1) * 0.707
			for w: Array in [[o0, m], [m, o1]]:  # round the corner
				g.tri(b + w[0], b, b + w[1])
				var n := g.v.size()
				g.c[n - 3] = Color(t, 0.0)
				g.c[n - 1] = Color(t, 0.0)
			var L := a.distance_to(b)  # stones and clods that came to lie along the edge
			var r := RandomNumberGenerator.new()
			r.seed = int(L * 100) + k
			for i in int(L / 2.6):
				var c := a.lerp(b, r.randf()) + o0 * r.randf_range(-0.1, 0.75)
				var z := r.randf_range(0.09, 0.24)
				s.d.xf = base
				s.d.set_mat(3, Color(0.95, 0.92, 0.86) * r.randf_range(0.75, 1.1), 0, 1.0)
				s.d.blob(Vector3(c.x, y + z * 0.25, c.z), Vector3(z * r.randf_range(0.9, 1.5), z * 0.75, z), i * 7 + k, 0.2, 6, 4)
		s.d.xf = Transform3D.IDENTITY
	var st := 24.0
	var X := q.position.x
	while X < q.end.x - 0.01:
		var a := minf(st, q.end.x - X)
		var Z := q.position.y
		while Z < q.end.y - 0.01:
			var b := minf(st, q.end.y - Z)
			g.quad(Vector3(X, y, Z + b), Vector3(a, 0, 0), Vector3(0, 0, -b))
			Z += b
		X += a
	g.solid = true
	g.xf = Transform3D.IDENTITY
static func _way(s: Site, base: Transform3D, d: Vector2, a: float, b: float, w: float) -> void:  # from the gate to the highway, over uneven ground
	s.use(base * Vector3(d.x * a, 0, d.y * a))
	var g := s.g
	g.xf = Transform3D.IDENTITY
	g.set_mat(57, Color(0.95, 0.92, 0.88), 0, 3.0)
	g.solid = false
	var side := Vector2(-d.y, d.x) * w / 2
	var t := a
	while t < b:
		var u := minf(t + 3.0, b)
		var q: Array[Vector3] = []
		for v: Vector2 in [d * t - side, d * t + side, d * u - side, d * u + side]:
			q.append(s.ground(base * Vector3(v.x, 0, v.y)) + Vector3(0, 0.07, 0))
		g.tri(q[0], q[2], q[1])
		g.tri(q[1], q[2], q[3])
		var ot := Vector3(q[0].x - q[1].x, 0, q[0].z - q[1].z).normalized() * 1.1  # the edges crumble away into the grass
		_fade(g, q[2], q[0], s.ground(q[0] + ot) + Vector3(0, 0.03, 0) - q[0])
		_fade(g, q[1], q[3], s.ground(q[1] - ot) + Vector3(0, 0.03, 0) - q[1])
		t = u
	g.solid = true
static func _street(s: Site, base: Transform3D, pl: Plan, l: Array, sw: float, y: float, city: bool) -> void:
	var hz: bool = l[0]
	var at: float = l[1]
	var wd: float = l[4]
	var mk := func(a: float, b: float, u: float, v: float) -> Rect2: return Rect2(a, at + u, b - a, v - u) if hz else Rect2(at + u, a, v - u, b - a)
	var t: float = l[2]
	while t < l[3] - 0.1:  # in pieces, each with the block it lies in
		var e := minf(t + 48.0, l[3])
		s.use(base * (Vector3((t + e) / 2, 0, at) if hz else Vector3(at, 0, (t + e) / 2)))
		_paved(s, base, mk.call(t, e, -wd / 2, wd / 2), 57, y if hz else y + 0.012, Color(0.95, 0.92, 0.88) if city else Color(0.9, 0.82, 0.72))
		t = e
	var nr: Rect2 = mk.call(l[2], l[3], -wd / 2 - sw, wd / 2 + sw)
	pl.nav.fill_weight_scale_region(Rect2i(Vector2i((nr.position / 2).floor()), Vector2i((nr.size / 2).ceil())).intersection(pl.nav.region), 1.0)
	for sd: float in [-1.0, 1.0]:  # the walks: broken where another street crosses
		var cuts: Array = []
		for o: Array in pl.lines:
			if o[0] == hz: continue
			var side: float = at + sd * (wd / 2 + 1.0)
			if side < o[2] - 0.5 or side > o[3] + 0.5: continue
			var h: float = o[4] / 2 + (0.0 if hz else sw)
			cuts.append([o[1] - h, o[1] + h])
		cuts.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		cuts.append([l[3], l[3]])
		var from: float = l[2]
		for k: Array in cuts:
			var to := minf(k[0], l[3])
			if to - from > 0.8:
				var q: Rect2 = mk.call(from, to, sd * wd / 2, sd * (wd / 2 + sw)).abs()
				var m := q.get_center()
				s.use(base * Vector3(m.x, 0, m.y))
				s.g.xf = base
				s.g.solid = false
				s.g.set_mat(58, Color(0.98, 0.96, 0.92), 0, 2.6)
				s.g.box(Vector3(m.x, 0.02, m.y), Vector3(q.size.x, 0.18, q.size.y))
				s.g.set_mat(55, Color(0.72, 0.7, 0.68), 0, 2.0)  # the kerb
				var kb := at + sd * (wd / 2 + 0.09)
				if hz: s.g.box(Vector3(m.x, 0.03, kb), Vector3(q.size.x, 0.2, 0.18))
				else: s.g.box(Vector3(kb, 0.03, m.y), Vector3(0.18, 0.2, q.size.y))
				s.g.solid = true
				s.g.xf = Transform3D.IDENTITY
				var n := int((to - from) / 24.0)
				for i in n:
					if (i + (1 if sd > 0 else 0)) % 2 == 0:
						var lt := from + (i + 0.5) * (to - from) / n
						var lx := at + sd * (wd / 2 + 0.35)
						_lamp(s, base * (Vector3(lt, 0, lx) if hz else Vector3(lx, 0, lt)))
				s.walks.append(base * Vector3(m.x, 0, m.y))
			from = maxf(from, k[1])
static func _lamp(s: Site, q: Vector3) -> void:
	Kit.at(s.g, q, 0)
	s.g.set_mat(30, Color(0.3, 0.3, 0.32))
	s.g.tube([[Vector3.ZERO, 0.16, 0.16], [Vector3(0, 0.35, 0), 0.07, 0.07], [Vector3(0, 2.9, 0), 0.05, 0.05]], 6)
	s.g.set_mat(42, Color(1, 0.85, 0.6), -2.8, 0.4)
	s.g.box(Vector3(0, 3.12, 0), Vector3(0.26, 0.38, 0.26))
	s.g.set_mat(30, Color(0.25, 0.25, 0.27))
	s.g.tube([[Vector3(0, 3.31, 0), 0.28, 0.28], [Vector3(0, 3.55, 0), 0.03, 0.03]], 4, true, 0.5)
	s.g.xf = Transform3D.IDENTITY
	s.lights.append([q + Vector3(0, 3.0, 0), Color(1, 0.7, 0.38), 13.0, true])
static func _yard(s: Site, base: Transform3D, cell: Rect2, r: RandomNumberGenerator) -> void:  # the green strip behind the houses
	var m := cell.get_center()
	for i in int(cell.size.x / 9.0):
		var q := base * Vector3(cell.position.x + 5 + i * 9.0 + r.randf_range(-2, 2), 0, m.y + r.randf_range(-0.6, 0.6))
		s.use(q)
		match r.randi() % 5:
			0, 1: s.tree([19, 8, 5, 21, 6, 25, 0, 6, 21, 17][s.place.region], q, 0.6 + r.randf() * 0.25)
			2:
				Kit.at(s.d, q, r.randf() * TAU)
				Kit.barrel(s.d)
			3:
				Kit.at(s.d, q, r.randf() * TAU)
				Kit.crate(s.d)
static func _garden(s: Site, base: Transform3D, q: Rect2, r: RandomNumberGenerator) -> void:
	s.d.xf = base
	var m := q.get_center()
	for i in 4:
		s.d.set_mat(2, Color(0.75, 0.62, 0.5), 0, 2.0)
		s.d.box(Vector3(m.x + (i - 1.5) * 1.7, 0.06, m.y), Vector3(1.0, 0.28, q.size.y * 0.8))
		for j in 5:
			s.d.set_mat(0, G.pick([Color(0.8, 1.2, 0.6), Color(1.1, 1.3, 0.6), Color(0.7, 1.0, 0.8)], r))
			s.d.blob(Vector3(m.x + (i - 1.5) * 1.7, 0.32, m.y + (j - 2) * q.size.y * 0.17), Vector3(0.36, 0.3, 0.36), i * 7 + j, 0.3, 5, 3)
	s.g.xf = Transform3D.IDENTITY
	for e: Array in [[q.position, Vector2(q.end.x, q.position.y)], [q.end, Vector2(q.position.x, q.end.y)]]:
		Kit.fence(s.g, base * Vector3(e[0].x, 0, e[0].y), base * Vector3(e[1].x, 0, e[1].y))
	s.d.xf = Transform3D.IDENTITY
	s.g.xf = Transform3D.IDENTITY
static func _green(s: Site, base: Transform3D, pl: Plan, cell: Rect2, i: int, r: RandomNumberGenerator, cr: Color) -> void:
	var m := cell.get_center()
	var o := base * Vector3(m.x, 0, m.y)
	var rg: int = s.place.region
	var yaw: float = s.place.get("a", 0.0)
	match i % 5:
		0:  # the landmark of the town stands in a little park
			Kit.at(s.g, o, yaw)
			Towns.landmark(s.g, rg, 23 if rg == 8 else 55, Sites.CREST[rg], s)
			s.g.xf = Transform3D.IDENTITY
			pl.block(Rect2(m.x - 4, m.y - 4, 8, 8))
			for k in 6: s.tree([1, 2, 5, 2, 6, 18, 0, 6, 27, 17][rg], base * Vector3(m.x + cell.size.x * (0.4 if k % 2 else -0.4), 0, m.y + (k / 2 - 1) * cell.size.y * 0.32), 0.8 + r.randf() * 0.25)
		1:  # an orchard
			for a in int(cell.size.x / 7):
				for b in int(cell.size.y / 7): s.tree([19, 25, 5, 21, 6, 21, 19, 25, 21, 17][rg], base * Vector3(cell.position.x + 4 + a * 7, 0, cell.position.y + 4 + b * 7), 0.75 + r.randf() * 0.25)
		2:  # a graveyard with old stones
			for a in 5:
				for b in 3:
					Kit.at(s.d, base * Vector3(m.x + (a - 2) * 3.2, 0, m.y + (b - 1) * 4.0), yaw + r.randf_range(-0.12, 0.12))
					s.d.set_mat(16, Color(0.75, 0.76, 0.75), 0, 1.2)
					s.d.box(Vector3(0, 0.5, 0), Vector3(0.75, 1.1, 0.18), Basis(Vector3.RIGHT, r.randf_range(-0.14, 0.14)))
					s.d.set_mat(2, Color(0.8, 0.8, 0.7))
					s.d.box(Vector3(0, 0.02, 1.0), Vector3(0.9, 0.16, 1.7))
			s.tree(5 if rg != 0 else 6, base * Vector3(m.x + 11, 0, m.y), 0.9)
			Kit.at(s.g, base * Vector3(m.x - 11, 0, m.y), yaw)
			Kit.statue(s.g, 23, 1.1)
			pl.block(Rect2(m.x - 12, m.y - 1, 2, 2))
		3:  # a paddock with hay
			var a := cell.grow(-2.5)
			var cs := [a.position, Vector2(a.end.x, a.position.y), a.end, Vector2(a.position.x, a.end.y)]
			for k in 4:
				var u: Vector2 = cs[k]
				var v: Vector2 = cs[(k + 1) % 4]
				if k == 2: v = u.lerp(v, 0.7)
				Kit.fence(s.g, base * Vector3(u.x, 0, u.y), base * Vector3(v.x, 0, v.y))
			s.g.xf = Transform3D.IDENTITY
			for k in 4:
				Kit.at(s.g, base * Vector3(m.x + (k - 1.5) * 4.0, 0, m.y - cell.size.y * 0.25), yaw)
				hay(s.g)
			s.g.xf = Transform3D.IDENTITY
			s.herd.append(o)
		4:  # an archery ground and a drill yard for the watch
			for k in 4:
				Kit.at(s.g, base * Vector3(m.x + (k - 1.5) * 4.5, 0, m.y - cell.size.y * 0.3), yaw)
				target(s.g) if k % 2 == 0 else dummy(s.g)
			s.g.xf = Transform3D.IDENTITY
			s.drill.append(o)
static func hay(g: Geo) -> void:
	g.set_mat(18, Color(1.25, 1.1, 0.75), 0, 1.4)
	g.tube([[Vector3(0, -0.1, 0), 1.25, 1.25], [Vector3(0, 0.9, 0), 1.35, 1.35], [Vector3(0, 1.7, 0), 0.7, 0.7], [Vector3(0, 2.1, 0), 0.08, 0.08]], 9)
static func dummy(g: Geo) -> void:
	g.set_mat(26)
	g.box(Vector3(0, 0.9, 0), Vector3(0.12, 1.9, 0.12))
	g.box(Vector3(0, 1.35, 0), Vector3(1.3, 0.1, 0.1), Basis.IDENTITY, true)
	g.set_mat(33, Color(0.85, 0.7, 0.5), 0, 1.0)
	g.tube([[Vector3(0, 0.75, 0), 0.2, 0.17], [Vector3(0, 1.2, 0), 0.26, 0.2], [Vector3(0, 1.5, 0), 0.2, 0.16]], 7)
	g.ball(Vector3(0, 1.72, 0), Vector3(0.17, 0.2, 0.17), 7, 5)
static func target(g: Geo) -> void:
	g.set_mat(26)
	for x: float in [-0.5, 0.5]: g.box(Vector3(x, 0.8, -0.2), Vector3(0.1, 1.8, 0.1), Basis(Vector3.RIGHT, 0.2))
	for k in 4:
		g.set_mat(18 if k == 0 else 45, [Color(1.2, 1.1, 0.8), Color(0.9, 0.9, 0.85), Color(0.7, 0.15, 0.12), Color(0.95, 0.8, 0.2)][k], 0, 1.0)
		var q := 0.75 - k * 0.19
		g.tube([[Vector3(0, 1.2, -0.05), q, q], [Vector3(0, 1.2, 0.08 + k * 0.012), q, q]], 14)
static func _stable(s: Site, b: Transform3D, r: RandomNumberGenerator) -> void:  # an open shed with stalls, hay and a trough
	var g := s.g
	g.xf = b
	g.set_mat(26, Color(1.0, 0.92, 0.85))
	for x: float in [-3.6, 0.0, 3.6]:
		g.box(Vector3(x, 1.4, 1.6), Vector3(0.22, 2.9, 0.22))
		g.box(Vector3(x, 1.7, -1.7), Vector3(0.22, 3.5, 0.22))
	g.set_mat(17, Color(0.7, 0.58, 0.48), 0, 1.6)
	g.box(Vector3(0, 1.0, -1.75), Vector3(7.2, 2.0, 0.12))
	for x: float in [-3.6, 0.0, 3.6]: g.box(Vector3(x, 0.7, 0), Vector3(0.1, 1.4, 3.2))
	g.set_mat(18, Color(0.95, 0.9, 0.8), 0, 2.0)
	g.box(Vector3(0, 3.2, 0), Vector3(8.4, 0.24, 4.6), Basis(Vector3.RIGHT, 0.17), true)
	g.set_mat(17, Color(0.55, 0.45, 0.4), 0, 1.4)
	g.box(Vector3(5.2, 0.4, 1.2), Vector3(0.8, 0.7, 2.0))
	g.set_mat(12, Color(0.5, 0.75, 0.95), 0.1)
	g.box(Vector3(5.2, 0.72, 1.2), Vector3(0.62, 0.08, 1.8))
	g.xf = b * Transform3D(Basis.IDENTITY, Vector3(-5.2, 0, 0.4))
	hay(g)
	g.xf = Transform3D.IDENTITY

# ---------- walls that can be walked ----------
const T := 2.8  # how thick
static func walls(s: Site, base: Transform3D, poly: PackedVector2Array, gates: Array, H: float, ws: Array, cr: Color, towers: bool, r: RandomNumberGenerator) -> void:
	var n := poly.size()
	var v3 := func(q: Vector2) -> Vector3: return Vector3(q.x, 0, q.y)
	var TR := 4.3 if towers else 3.5
	for i in n:
		var a := poly[i]
		var b := poly[(i + 1) % n]
		var d := (b - a).normalized()
		var L := a.distance_to(b)
		var inn := Vector2(-d.y, d.x)
		if not Geometry2D.is_point_in_polygon((a + b) / 2 + inn * 0.5, poly): inn = -inn
		var stops: Array = [[TR - 0.75, 0], [L - TR + 0.75, 0]]  # where the wall begins and ends
		var gt := -1.0
		for q: Vector2 in gates:
			var h: Variant = Geometry2D.segment_intersects_segment(Vector2.ZERO, q * 999, a, b)
			if h != null and absf(q.dot(d)) < 0.5: gt = a.distance_to(h)
		var parts: Array = []
		if gt > 0:
			_gate(s, base, a + d * gt, d, inn, H, ws, cr, towers)
			parts = [[TR - 0.75, gt - 9.5], [gt + 9.5, L - TR + 0.75]]
		else: parts = [[TR - 0.75, L - TR + 0.75]]
		for k in parts.size():
			var pa: Array = parts[k]
			if pa[1] - pa[0] < 1.0: continue
			var st := -1.0
			var len: float = pa[1] - pa[0]
			if gt > 0 and len > H * 1.6 + 8: st = 3.0 if k == 1 else len - 3.0 - H * 1.5  # stairs beside the gate
			_run(s, base, a + d * pa[0], d, inn, len, H, ws, st, k == 1)
			var nb := int(len / 42.0)
			for j in nb: _bastion(s, base, a + d * (pa[0] + len * (j + 1.0) / (nb + 1.0)), -inn, H, ws)
	for i in n:
		var a := poly[i]
		var p0 := poly[posmod(i - 1, n)] - a
		var p1 := poly[(i + 1) % n] - a
		var xf := base * Transform3D(Basis.IDENTITY, v3.call(a))
		s.use(xf.origin)
		var mid := (p0.normalized() + p1.normalized())
		var ins := atan2(mid.x, mid.y) if mid.length() > 0.05 else atan2(-a.x, -a.y)
		if not Geometry2D.is_point_in_polygon(a + Vector2(sin(ins), cos(ins)) * 6, poly): ins += PI
		turret(s, xf, TR, H, ws, [atan2(p0.x, p0.y), atan2(p1.x, p1.y)], ins, (s.place.id + i) % 3 != 0, r)
static func _run(s: Site, base: Transform3D, a: Vector2, d: Vector2, inn: Vector2, len: float, H: float, ws: Array, st: float, up: bool) -> void:
	var t := 0.0
	var run := H * 1.5
	while t < len - 0.01:
		var e := minf(t + 24.0, len)
		var m := a + d * (t + e) / 2
		s.use(base * Vector3(m.x, 0, m.y))
		var b := Basis(Vector3(d.x, 0, d.y), Vector3.UP, Vector3(-d.y, 0, d.x))
		if b.determinant() < 0: b.z = -b.z
		var o := base * Transform3D(b, Vector3(m.x, 0, m.y))
		var iz := signf((base.basis * Vector3(inn.x, 0, inn.y)).dot(o.basis.z))
		var g := s.g
		var L := e - t
		g.xf = o
		g.set_mat(ws[0], ws[1], 0, 2.6)
		g.box(Vector3(0, H / 2 - 1.5, 0), Vector3(L, H + 3, T))
		g.box(Vector3(0, H + 0.45, -iz * (T / 2 - 0.05)), Vector3(L, 0.95, 0.5))
		g.set_mat(64, ws[1] * 0.9, 0, 2.2)
		g.box(Vector3(0, -0.6, -iz * 0.16), Vector3(L, 3.2, T + 0.34))
		g.set_mat(58, ws[1] * 0.95, 0, 2.6)
		g.box(Vector3(0, H + 0.03, 0.0), Vector3(L, 0.1, T - 0.1))
		g.set_mat(ws[0], ws[1] * 0.93, 0, 2.6)
		var n := maxi(1, int(L / 2.0))
		for i in n: g.box(Vector3((i + 0.5) / n * L - L / 2, H + 1.35, -iz * (T / 2 - 0.05)), Vector3(1.05, 0.9, 0.5))
		var f := s.d
		f.xf = o
		f.set_mat(ws[0], ws[1] * 1.08, 0, 2.6)
		f.box(Vector3(0, H - 0.25, -iz * (T / 2 + 0.08)), Vector3(L, 0.3, 0.3), Basis.IDENTITY, true)
		for i in int(L / 1.2): f.box(Vector3((i + 0.5) * 1.2 - L / 2, H - 0.62, -iz * (T / 2 + 0.1)), Vector3(0.34, 0.45, 0.36), Basis.IDENTITY, true)
		for i in int(L / 6.0):  # arrow loops
			f.set_mat(25, Color(0.16, 0.15, 0.17))
			f.box(Vector3((i + 0.5) * 6.0 - L / 2, H * 0.55, -iz * (T / 2 + 0.02)), Vector3(0.16, 1.3, 0.06))
			f.box(Vector3((i + 0.5) * 6.0 - L / 2, H * 0.55 + 0.15, -iz * (T / 2 + 0.02)), Vector3(0.55, 0.16, 0.06))
		# the rail on the town side, open where the stairs arrive
		g.set_mat(26, Color(0.95, 0.88, 0.8))
		for i in int(L / 2.0) + 1:
			var x := minf(i * 2.0, L)
			var top := st + run if up else st
			if st >= 0 and absf(t + x - top) < 2.4: continue
			g.box(Vector3(x - L / 2, H + 0.5, iz * (T / 2 - 0.12)), Vector3(0.12, 1.0, 0.12))
			if i < int(L / 2.0) and not (st >= 0 and absf(t + x + 1 - top) < 2.4): g.box(Vector3(x + 1 - L / 2, H + 0.95, iz * (T / 2 - 0.12)), Vector3(2.0, 0.1, 0.1), Basis.IDENTITY, true)
		g.xf = Transform3D.IDENTITY
		f.xf = Transform3D.IDENTITY
		if st >= 0 and st + run / 2 >= t and st + run / 2 < e: _steps(s, base, a, d, inn, st, run, H, ws, up)
		t = e
static var seen: Array = []  # where stairs were built lately, for the tests
static func _steps(s: Site, base: Transform3D, a: Vector2, d: Vector2, inn: Vector2, st: float, run: float, H: float, ws: Array, up: bool) -> void:
	var g := s.g
	g.xf = Transform3D.IDENTITY
	var P := func(t: float, w: float, y: float) -> Vector3:
		var q := a + d * t + inn * (T / 2 - 0.05 + w)
		return base * Vector3(q.x, y, q.y)
	var n := int(H / 0.32)
	seen.append([P.call(st if up else st + run, 1.0, 0.0), P.call(st + run / 2, 1.0, H / 2), base.basis * Vector3(inn.x, 0, inn.y)])
	if seen.size() > 40: seen.pop_front()
	var b := Basis(Vector3(d.x, 0, d.y), Vector3.UP, Vector3(d.x, 0, d.y).cross(Vector3.UP))
	g.solid = false
	g.set_mat(ws[0], ws[1] * 0.98, 0, 2.4)
	for i in n:
		var u := (i + 0.5) / n
		var y := H * (i + 1.0) / n
		var t := st + run * (u if up else 1.0 - u)
		var m: Vector3 = P.call(t, 0.9, y / 2 - 0.3)
		g._box(m, Vector3(run / n + 0.02, y + 0.6, 1.8), base.basis * b)
	g.set_mat(58, ws[1] * 1.02, 0, 1.6)  # worn treads that stand out over the step below
	for i in n:
		var u := (i + 0.5) / n
		var c: Vector3 = P.call(st + run * (u if up else 1.0 - u) - (0.035 if up else -0.035), 0.93, H * (i + 1.0) / n - 0.02)
		g.box(c, Vector3(run / n + 0.1, 0.11, 1.98), base.basis * b)
	var foot: float = st - 0.35 if up else st + run + 0.35
	g.box(P.call(foot, 0.95, 0.02), Vector3(0.9, 0.22, 2.5), base.basis * b)
	# a stone rail on the open side: posts with caps, and a coping that climbs with the steps
	var k := maxi(2, int(run / 2.4))
	var was := P.call(st if up else st + run, 1.72, 0.0) as Vector3
	for i in k + 1:
		var u := float(i) / k
		var c: Vector3 = P.call(st + run * (u if up else 1.0 - u), 1.72, H * u)
		g.set_mat(ws[0], ws[1], 0, 1.6)
		g.box(c + Vector3(0, 0.5, 0), Vector3(0.3, 1.5, 0.3), base.basis * b)
		g.set_mat(58, ws[1] * 1.05, 0, 1.6)
		g.box(c + Vector3(0, 1.3, 0), Vector3(0.42, 0.14, 0.42), base.basis * b)
		if i > 0:
			var v := c - was
			var lb := Basis(v.normalized(), v.normalized().cross(Vector3.UP).cross(v.normalized()).normalized(), v.normalized().cross(Vector3.UP).normalized())
			g.box((c + was) / 2 + Vector3(0, 1.0, 0), Vector3(v.length(), 0.16, 0.24), lb, true)
			g.set_mat(ws[0], ws[1] * 0.94, 0, 1.6)
			for j in 3: g.box(was.lerp(c, (j + 1) / 4.0) + Vector3(0, 0.55, 0), Vector3(0.14, 0.95, 0.14), base.basis * b)
		was = c
	g.solid = true
	var lo := st if up else st + run
	var hi := st + run if up else st
	var A: Vector3 = P.call(lo, 0, 0)
	var B: Vector3 = P.call(lo, 1.8, 0)
	var C: Vector3 = P.call(hi, 0, H + 0.08)
	var D: Vector3 = P.call(hi, 1.8, H + 0.08)
	var E: Vector3 = P.call(hi, 1.8, 0)
	var F: Vector3 = P.call(hi, 0, 0)
	g.faces.append_array([A, B, C, B, D, C, B, E, D, F, C, D, F, D, E])
static func _bastion(s: Site, base: Transform3D, a: Vector2, out: Vector2, H: float, ws: Array) -> void:  # a half round tower against the wall
	s.use(base * Vector3(a.x, 0, a.y))
	var g := s.g
	var yaw := atan2(out.x, out.y)
	g.xf = base * Transform3D(Basis(Vector3.UP, yaw), Vector3(a.x, 0, a.y) + Vector3(out.x, 0, out.y) * (T / 2 - 0.4))
	g.set_mat(64, ws[1] * 0.9, 0, 2.2)
	g.cyl(Vector3(0, -2, 0), 3.5, 3.15, 3.2, 12, false)
	g.set_mat(ws[0], ws[1], 0, 2.6)
	g.cyl(Vector3(0, 1, 0), 3.05, 2.95, H - 1.6, 12, false)
	g.tube([[Vector3(0, H - 0.7, 0), 2.95, 2.95], [Vector3(0, H - 0.2, 0), 3.35, 3.35], [Vector3(0, H + 0.08, 0), 3.35, 3.35]], 12)
	for i in 7:
		var q := (i - 3) * 0.42
		g.box(Vector3(sin(q) * 3.1, H + 0.85, cos(q) * 3.1), Vector3(0.85, 1.6 if i % 2 == 0 else 0.9, 0.45), Basis(Vector3.UP, q))
	g.xf = Transform3D.IDENTITY
static func _gate(s: Site, base: Transform3D, a: Vector2, d: Vector2, inn: Vector2, H: float, ws: Array, cr: Color, big: bool) -> void:
	s.use(base * Vector3(a.x, 0, a.y))
	var g := s.g
	var f := s.d
	var o := base * Transform3D(Basis(Vector3.UP, atan2(-inn.x, -inn.y)), Vector3(a.x, 0, a.y))  # +z looks out
	var top := minf(H - 1.4, 5.6)
	g.xf = o
	for sd: float in [-1.0, 1.0]:
		g.set_mat(64, ws[1] * 0.9, 0, 2.2)
		g.box(Vector3(sd * 6.9, 0, 0.2), Vector3(5.6, 3.4, 7.0))
		g.set_mat(ws[0], ws[1], 0, 2.6)
		g.box(Vector3(sd * 6.9, H / 2, 0.2), Vector3(5.2, H, 6.6))
		g.set_mat(58, ws[1] * 0.95, 0, 2.6)
		g.box(Vector3(sd * 6.9, H + 0.03, 0.2), Vector3(5.4, 0.12, 6.8), Basis.IDENTITY, true)
		g.set_mat(ws[0], ws[1] * 0.93, 0, 2.6)
		for i in 4:  # battlements outside and on the far sides
			g.box(Vector3(sd * 6.9 + (i - 1.5) * 1.5, H + 0.75, 3.35), Vector3(0.9, 1.4, 0.45))
			if i < 2: g.box(Vector3(sd * 6.9 + (i * 2 - 1) * 2.4, H + 0.75, -2.9), Vector3(0.9, 1.4, 0.45))
		g.box(Vector3(sd * 6.9, H + 0.4, 3.35), Vector3(5.4, 0.8, 0.4))
		g.set_mat(26, Color(0.9, 0.82, 0.75))  # a roof on posts, and the way along the wall passes beneath
		for x: float in [-2.3, 2.3]:
			for z: float in [-2.6, 2.9]: g.box(Vector3(sd * 6.9 + x, H + 2.0, z), Vector3(0.26, 3.9, 0.26))
		g.set_mat(19, cr.lightened(0.35), 0, 2.2)
		g.xf = o * Transform3D(Basis.IDENTITY, Vector3(sd * 6.9, 0, 0.15))
		g.tube([[Vector3(0, H + 3.8, 0), 4.7, 4.9], [Vector3(0, H + 5.2, 0), 2.6, 2.7], [Vector3(0, H + 8.6, 0), 0.06, 0.06]], 4, true, 0.5)
		g.set_mat(31)
		g.ball(Vector3(0, H + 8.8, 0), Vector3(0.2, 0.3, 0.2), 6, 4)
		g.xf = o * Transform3D(Basis.IDENTITY, Vector3(sd * 6.9, H - 0.6, 3.62))
		Kit.banner(g, cr, 4.2)
		g.xf = o * Transform3D(Basis.IDENTITY, Vector3(sd * 4.7, 2.7, 3.55))
		Kit.torch(g)
		s.lights.append([o * Vector3(sd * 4.4, 3.4, 4.6), Color(1, 0.6, 0.3), 14.0, sd > 0])
		g.xf = o
		f.xf = o
		f.set_mat(ws[0], ws[1] * 1.1, 0, 2.0)
		for y in int(H / 1.1):  # corner stones
			for x: float in [-2.6, 2.6]: f.box(Vector3(sd * 6.9 + x, 1.9 + y * 1.1, 3.5), Vector3(0.75 if y % 2 else 0.45, 0.62, 0.14))
		f.box(Vector3(sd * 6.9, H - 0.3, 0.2), Vector3(5.6, 0.34, 7.0), Basis.IDENTITY, true)
		f.set_mat(25, Color(0.16, 0.15, 0.17))
		for y: float in [0.42, 0.72]: f.box(Vector3(sd * 6.9, H * y, 3.52), Vector3(0.18, 1.3, 0.06))
		g.set_mat(17, Color(0.62, 0.5, 0.42), 0, 1.4)  # the leaves of the gate stand open
		g.box(Vector3(sd * 4.12, top / 2 - 0.2, -1.4), Vector3(0.22, top - 0.6, 3.6))
		f.set_mat(30, Color(0.4, 0.4, 0.43))
		for y: float in [0.8, 2.3, 3.8]: f.box(Vector3(sd * 3.98, y, -1.4), Vector3(0.05, 0.18, 3.5))
	# the arch, stone by stone, and the passage above
	g.set_mat(ws[0], ws[1], 0, 2.6)
	g.box(Vector3(0, (top + H) / 2, 0), Vector3(8.8, H - top, 4.6), Basis.IDENTITY, true)
	for i in 9:
		var an := PI * (i + 0.5) / 9
		var q := Vector3(cos(an) * 4.05, top - 2.0 + sin(an) * 2.2, 0)
		g.set_mat(ws[0], ws[1] * (1.08 if i % 2 else 0.94), 0, 1.6)
		g.box(q, Vector3(0.75, 1.45, 5.0), Basis(Vector3.BACK, an), true)
	g.set_mat(58, ws[1] * 0.95, 0, 2.6)
	g.box(Vector3(0, H + 0.03, 0), Vector3(8.8, 0.12, 4.7), Basis.IDENTITY, true)
	g.set_mat(ws[0], ws[1] * 0.93, 0, 2.6)
	for z: float in [2.15, -2.15]:
		g.box(Vector3(0, H + 0.4, z), Vector3(8.4, 0.8, 0.4))
		for i in 4: g.box(Vector3((i - 1.5) * 2.1, H + 1.15, z), Vector3(1.0, 0.8, 0.4))
	f.xf = o
	f.set_mat(30, Color(0.32, 0.32, 0.35))  # the portcullis, drawn up
	for i in 9: f.box(Vector3((i - 4) * 0.82, top - 0.55, 1.0), Vector3(0.09, 1.7, 0.09), Basis.IDENTITY, true)
	f.box(Vector3(0, top - 0.7, 1.0), Vector3(7.2, 0.1, 0.12), Basis.IDENTITY, true)
	g.set_mat(45, cr, 0, 1.0)  # the arms of the town
	g.box(Vector3(0, H - 1.1, 2.42), Vector3(1.4, 1.5, 0.14))
	g.set_mat(31)
	g.box(Vector3(0, H - 1.1, 2.5), Vector3(0.24, 1.2, 0.08))
	g.box(Vector3(0, H - 0.9, 2.5), Vector3(1.0, 0.22, 0.08))
	g.xf = Transform3D.IDENTITY
	f.xf = Transform3D.IDENTITY

# ---------- a hollow tower: a door below, a winding stair, a room above that opens onto the walls ----------
# doors: the directions (yaw) in which the walls run off, ins: where the town lies
static func turret(s: Site, xf: Transform3D, r1: float, H: float, ws: Array, doors: Array, ins: float, roof: bool, r: RandomNumberGenerator) -> void:
	var g := s.g
	var N := 32
	var da := TAU / N
	var r0 := r1 - 0.7
	var core := 0.55
	g.xf = xf
	var dir := func(a: float) -> Vector3: return Vector3(sin(a), 0, cos(a))
	# where the stair ends: just before the first door, so the floor covers both
	var a1 := ins - 1.4
	var span := 2.8
	if doors.size() == 2:
		var df := wrapf(doors[1] - doors[0], -PI, PI)
		a1 = doors[0] if df > 0 else doors[1]
		span = absf(df)
	var end := a1 - 0.36
	# the doorway below must lie where the stair is either not yet begun or high overhead
	var best := [99.0, ins, 4.6]
	for ri in 7:
		var rise := 4.2 + ri * 0.2
		var start := end - H / rise * TAU
		for k in range(-24, 25):
			var a := ins + k * 0.065
			var ok := true
			for q: float in doors:
				if absf(angle_difference(a, q)) < 0.62: ok = false
			var u := fposmod(a - start, TAU) / TAU
			if not ok or u < 0.62 or u > 0.93: continue
			var cost := absf(k * 0.065) + absf(rise - 4.6) * 0.3
			if cost < best[0]: best = [cost, a, rise]
	var door: float = best[1]
	var rise: float = best[2]
	var start := end - H / rise * TAU
	var top := H + (3.3 if roof else 1.0)
	# the shell
	for i in N:
		var a := i * da
		var gaps: Array = [[0.0, 0.0]]
		if absf(angle_difference(a, door)) < 0.27: gaps.append([-1.0, 2.55])
		for q: float in doors:
			if absf(angle_difference(a, q)) < 0.27: gaps.append([H, H + 2.45])
		var lows: Array = []
		var y := -2.0
		for k: Array in gaps:
			if k[1] <= k[0]: continue
			if k[0] > y: lows.append([y, k[0]])
			y = k[1]
		if top > y: lows.append([y, top])
		var p0: Vector3 = dir.call(a - da / 2)
		var p1: Vector3 = dir.call(a + da / 2)
		for k: Array in lows:
			var up := Vector3(0, k[1] - k[0], 0)
			var lo := Vector3(0, k[0], 0)
			g.set_mat(ws[0], ws[1], 0, 2.6)
			_arc(g, p0 * r1 + lo, p1 * r1 + lo, up, a, da, r1)
			g.set_mat(ws[0], ws[1] * 0.85, 0, 2.6)
			_arc(g, p1 * r0 + lo, p0 * r0 + lo, up, -a, da, r0)
			g.set_mat(ws[0], ws[1] * 0.9, 0, 2.0)
			for e: float in [0.0, 1.0]:
				var h := lo + up * e
				if e > 0: g.quad(p0 * r1 + h, p1 * r1 - p0 * r1, p0 * r0 - p0 * r1)
				elif k[0] > 0: g.quad(p0 * r0 + h, p1 * r0 - p0 * r0, p0 * r1 - p0 * r0)
			if gaps.size() > 1 or true:  # the sides of the openings
				g.quad(p0 * r0 + lo, p0 * (r1 - r0), up)
				g.quad(p1 * r1 + lo, p1 * (r0 - r1), up)
	# the winding stair: flat treads to look at, a smooth ramp to walk on
	var n := int((end - start) / da)
	g.solid = false
	for i in n:
		var a := start + (i + 0.5) * (end - start) / n
		var y := H * (i + 1.0) / n
		var h := (end - start) / n / 2 + 0.004
		var q0: Vector3 = dir.call(a - h)
		var q1: Vector3 = dir.call(a + h)
		g.set_mat(58, ws[1] * 0.95, 0, 1.6)
		g.quad(q0 * r0 + Vector3(0, y, 0), q1 * r0 - q0 * r0, q0 * (core - r0))
		g.set_mat(ws[0], ws[1] * 0.8, 0, 1.6)
		g.quad(q0 * core + Vector3(0, y - H / n - 0.02, 0), q0 * (r0 - core), Vector3(0, H / n + 0.02, 0))
		g.quad(q0 * core + Vector3(0, y - 0.32, 0), q1 * core - q0 * core, q0 * (r0 - core))
		g.set_mat(58, ws[1] * 1.02, 0, 1.6)  # the worn lip of the step
		var sd := q0.cross(Vector3.UP)
		g.box(q0 * (r0 + core) / 2 + Vector3(0, y - 0.045, 0), Vector3(r0 - core, 0.12, 0.14), Basis(q0, Vector3.UP, sd), true)
	g.solid = true
	for i in n:
		var u0 := start + i * (end - start) / n
		var u1 := start + (i + 1.0) * (end - start) / n
		var y0 := H * i / n + 0.05
		var y1 := H * (i + 1.0) / n + 0.05
		var c0: Vector3 = dir.call(u0)
		var c1: Vector3 = dir.call(u1)
		var A := xf * (c0 * core + Vector3(0, y0, 0))
		var B := xf * (c0 * r0 + Vector3(0, y0, 0))
		var C := xf * (c1 * core + Vector3(0, y1, 0))
		var D := xf * (c1 * r0 + Vector3(0, y1, 0))
		g.faces.append_array([A, B, C, B, D, C])
	g.set_mat(ws[0], ws[1] * 0.95, 0, 1.6)
	g.cyl(Vector3(0, -0.5, 0), core, core, H + 0.5 if not roof else top, 8)
	# the floor of the room, open above the last turn of the stair
	var cover := minf(TAU - (2.35 / rise) * TAU, TAU * 0.6)
	var m := int(cover / da)
	for i in m:
		var a := end + (i + 0.5) * cover / m
		var h := cover / m / 2 + 0.004
		var q0: Vector3 = dir.call(a - h)
		var q1: Vector3 = dir.call(a + h)
		g.set_mat(58, ws[1] * 0.95, 0, 1.8)
		g.quad(q0 * r0 + Vector3(0, H + 0.05, 0), q1 * r0 - q0 * r0, -q0 * (r0 - 0.02))
		g.set_mat(17, Color(0.6, 0.5, 0.42), 0, 1.6)
		g.quad(q0 * 0.02 + Vector3(0, H - 0.2, 0), q1 * 0.02 - q0 * 0.02, q0 * r0)
	g.set_mat(58, ws[1] * 0.9, 0, 2.2)
	g.cyl(Vector3(0, -0.6, 0), r0 + 0.1, r0 + 0.1, 0.66, 16)
	# trimmings
	var f := s.d
	f.xf = xf
	f.set_mat(ws[0], ws[1] * 1.1, 0, 2.0)
	for y: float in [H * 0.5, H - 0.15]:
		for i in 16:
			var a := (i + 0.5) * TAU / 16
			f.box(dir.call(a) * (r1 + 0.02) + Vector3(0, y, 0), Vector3(TAU * r1 / 16 + 0.05, 0.26, 0.22), Basis(Vector3.UP, a), true)
	f.set_mat(25, Color(0.14, 0.13, 0.15))
	for k in 5:
		var a := ins + PI + (k - 2) * 0.7
		for y: float in [H * 0.3, H * 0.72, H + 1.7]:
			if y > H and (not roof or doors.any(func(q: float) -> bool: return absf(angle_difference(a, q)) < 0.45)): continue
			f.box(dir.call(a) * r1 + Vector3(0, y, 0), Vector3(0.18, 1.2, 0.08), Basis(Vector3.UP, a))
	for q: float in [door]:  # an arch over the door
		var b := Basis(Vector3.UP, q)
		f.set_mat(ws[0], ws[1] * 1.12, 0, 1.4)
		for sd: float in [-1.0, 1.0]: f.box(b * Vector3(sd * 1.22, 1.2, r1 * 0.965), Vector3(0.34, 2.7, 0.5), b)
		f.box(b * Vector3(0, 2.72, r1 * 0.985), Vector3(2.8, 0.42, 0.55), b, true)
	if roof:
		g.set_mat(ws[0], ws[1] * 0.96, 0, 2.4)
		g.tube([[Vector3(0, top - 0.5, 0), r1, r1], [Vector3(0, top, 0), r1 * 1.12, r1 * 1.12]], 24, false)
		g.set_mat(19, Color(0.72, 0.78, 0.95) if ws[0] != 24 else Color(0.85, 0.65, 0.55), 0, 2.2)
		g.tube([[Vector3(0, top - 0.1, 0), r1 * 1.3, r1 * 1.3], [Vector3(0, top + r1 * 0.7, 0), r1 * 0.82, r1 * 0.82], [Vector3(0, top + r1 * 2.1, 0), 0.05, 0.05]], 16)
		g.set_mat(31)
		g.tube([[Vector3(0, top + r1 * 2.05, 0), 0.1, 0.1], [Vector3(0, top + r1 * 2.05 + 1.3, 0), 0.02, 0.02]], 5)
	else:
		g.set_mat(ws[0], ws[1] * 0.93, 0, 2.6)
		for i in 14:
			var a := (i + 0.5) * TAU / 14
			if doors.any(func(q: float) -> bool: return absf(angle_difference(a, q)) < 0.42): continue
			g.box(dir.call(a) * (r1 - 0.3) + Vector3(0, top + 0.4, 0), Vector3(0.95, 0.85, 0.55), Basis(Vector3.UP, a))
	for q: Array in [[start + 1.5, 2.4], [end + span * 0.5 + 0.36, H + 1.6]]:
		if q[1] > H and not roof: continue
		g.xf = xf * Transform3D(Basis(Vector3.UP, q[0] + PI), dir.call(q[0]) * (r0 - 0.05) + Vector3(0, q[1], 0))
		Kit.torch(g)
		s.lights.append([xf * (dir.call(q[0]) * (r0 - 0.9) + Vector3(0, q[1] + 0.6, 0)), Color(1, 0.62, 0.3), 8.0, false])
	var bq := end + span * 0.5 + 0.36
	g.xf = xf * Transform3D(Basis(Vector3.UP, bq), dir.call(bq) * (r0 - 0.75) + Vector3(0, H + 0.05, 0))
	if s.chests.size() < 2 and s.place.type == "castle": s.chests.append([g.xf.origin, bq + PI + xf.basis.get_euler().y])
	else: Kit.barrel(g)
	g.xf = Transform3D.IDENTITY
	f.xf = Transform3D.IDENTITY
	s.towers.append([xf * (dir.call(door) * (r1 + 1.6)), xf * (dir.call(start + 0.1) * r0 * 0.6), xf, H, r0, start, end])
static func _arc(g: Geo, a: Vector3, b: Vector3, up: Vector3, an: float, da: float, r: float) -> void:  # a piece of a round wall, with stones that run on
	var i := g.v.size()
	var u0 := (an - da / 2) * r / g.ts
	var u1 := (an + da / 2) * r / g.ts
	var na := Vector3(a.x, 0, a.z).normalized()
	var nb := Vector3(b.x, 0, b.z).normalized()
	if (b - a).cross(up).dot(na) < 0:
		na = -na
		nb = -nb
	var v0 := -a.y / g.ts
	var v1 := -(a.y + up.y) / g.ts
	g._vert(a, na, Vector2(u0, v0))
	g._vert(a + up, na, Vector2(u0, v1))
	g._vert(b + up, nb, Vector2(u1, v1))
	g._vert(b, nb, Vector2(u1, v0))
	g._tri(i, i + 1, i + 2)
	g._tri(i, i + 2, i + 3)
