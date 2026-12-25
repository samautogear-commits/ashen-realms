class_name Human
# Dresses and reshapes the sculpted people (tools/body.gd makes the sculpture). One smooth body, no separate shoulder balls; clothes are the body itself, a little larger, in another cloth.
static var D := {}
const HAIR := ["Shaved", "Short", "Long", "Spiked", "Long with braids", "Bun", "Cropped", "Side swept", "Middle part", "Shoulder length", "Very long", "Wavy", "Curly", "Big curls", "Ponytail", "High ponytail", "Two tails", "One thick braid", "Two braids", "Crown braid", "Topknot", "Shaved sides", "Mohawk", "Long mohawk", "Warrior braids", "Long locks", "Short locks", "Bowl cut", "Monk", "Receding", "Bald on top", "Slicked back", "Bob with fringe", "Long with fringe"]
# thickness, extra on top, kind, curtain down to, how far round (degrees), waves, extras
const HT := [[0, 0, "", 0, 0, 0, []], [0.008, 0.010, "", 0, 0, 0, ["tuft"]], [0.012, 0.007, "part", 1.36, 235, 0.0, []], [0.012, 0.012, "", 0, 0, 0, ["spikes"]], [0.012, 0.006, "part", 1.34, 215, 0.0, ["sidebraids"]], [0.010, 0.004, "", 0, 0, 0, ["bun"]], [0.004, 0.002, "", 0, 0, 0, []], [0.012, 0.016, "sweep", 0, 0, 0, ["sweep"]], [0.012, 0.010, "part", 1.60, 200, 0.0, []], [0.013, 0.007, "part", 1.49, 240, 0.0, []], [0.012, 0.007, "part", 1.08, 210, 0.0, []], [0.014, 0.009, "part", 1.38, 240, 0.07, []], [0.022, 0.014, "curl", 0, 0, 0, []], [0.048, 0.022, "curl", 0, 0, 0, []], [0.009, 0.004, "", 0, 0, 0, ["tail"]], [0.009, 0.004, "", 0, 0, 0, ["hightail"]], [0.010, 0.004, "part", 0, 0, 0, ["twotails"]], [0.010, 0.004, "", 0, 0, 0, ["braid"]], [0.011, 0.005, "part", 0, 0, 0, ["sidebraids", "longbraids"]], [0.010, 0.004, "", 1.50, 170, 0.0, ["crownbraid"]], [0.008, 0.003, "fade", 0, 0, 0, ["topknot"]], [0.013, 0.020, "fade", 0, 0, 0, ["tuft"]], [0.0, 0.062, "hawk", 0, 0, 0, []], [0.0, 0.040, "hawk", 0, 0, 0, ["tail"]], [0.010, 0.008, "left", 1.38, 190, 0.0, ["rows"]], [0.012, 0.006, "", 0, 0, 0, ["locks"]], [0.012, 0.006, "", 0, 0, 0, ["shortlocks"]], [0.015, 0.010, "", 1.655, 200, 0.0, ["fringe"]], [0.012, 0.0, "monk", 0, 0, 0, []], [0.010, 0.006, "recede", 0, 0, 0, []], [0.011, 0.0, "bald", 0, 0, 0, []], [0.009, 0.007, "slick", 1.55, 150, 0.0, []], [0.013, 0.008, "", 1.565, 225, 0.0, ["fringe"]], [0.012, 0.007, "", 1.33, 225, 0.0, ["fringe"]]]
const BEARD := ["None", "Short", "Full", "Long", "Stubble", "Moustache", "Goatee", "Chin strap", "Mutton chops", "Handlebar", "Pointed", "Braided", "Two braids", "Forked", "Great beard", "Soul patch", "Long moustache"]
const PAINT := ["None", "Cheek stripes", "Eye band", "Chin line", "Half face", "Brow marks", "Through the eyes", "Nose bar", "Jaw teeth", "Cheek arrows", "Lower mask", "Rings", "Crown lines", "Tears", "Slashes", "Hand print", "Tree of ash", "Sun", "Raven eyes", "Runes"]
const SCAR := ["None", "Left eye", "Cheek", "Lip", "Nose", "Brow", "Claw marks", "Burn", "Chin"]
const JEWEL := ["None", "Ear rings", "Ear studs", "Long ear drops", "Nose ring", "Gold chain", "Silver torc", "Bead necklace", "Gold circlet", "Leather band", "Flower crown", "Eye patch", "Spectacles", "Bone earrings", "Red scarf", "Pearl string"]
const BROW := ["Natural", "Thick", "Thin", "Arched", "Straight", "Angry", "Kind", "None"]
const EYES_Y := 1.6645
const EYES_Z := -0.0640
static func data() -> Dictionary:
	if not D.is_empty(): return D
	var f := FileAccess.open("res://baked/body.dat", FileAccess.READ)
	D = f.get_var()
	for bk: String in ["body0", "body1"]:
		var b: Dictionary = D[bk]
		for r: String in b.parts:
			var o: Dictionary = b.parts[r]
			var nn := PackedVector3Array()
			var bn := PackedInt32Array()
			var ww := PackedFloat32Array()
			for i: int in o.v:
				nn.append(b.N[i])
				bn.append_array([b.W[i][0], b.W[i][1], 0, 0])
				ww.append_array([1.0 - b.W[i][2], b.W[i][2], 0.0, 0.0])
			o.n = nn
			o.b = bn
			o.w = ww
			for ts: float in [0.6, 0.4]:
				var u: PackedVector2Array = o.u.duplicate()
				for i in u.size(): u[i] /= ts if ts > 0.5 else 0.27
				o["u%.2f" % ts] = u
	for k: String in ["head0", "head1"]:
		var h: Dictionary = D[k]
		var hl := PackedFloat32Array()
		var bl := PackedFloat32Array()
		var lp := PackedFloat32Array()
		var ck := PackedFloat32Array()
		var so := PackedFloat32Array()
		for p: Vector3 in h.P:
			var x := absf(p.x)
			# how far inside the hairline
			var ln := 1.0
			if p.z < -0.05: ln = lerpf(1.722, 1.733, smoothstep(0.05, 0.01, x))
			elif p.z < -0.028: ln = lerpf(1.722, 1.695, (p.z + 0.05) / 0.022)
			elif p.z < -0.006: ln = lerpf(1.695, 1.655, smoothstep(-0.028, -0.018, p.z))
			elif p.z < 0.026: ln = lerpf(1.655, 1.688, smoothstep(-0.006, 0.0, p.z))
			else: ln = lerpf(1.688, 1.588, smoothstep(0.026, 0.05, p.z))
			hl.append(p.y - ln)
			# beard: below a line from the ear to the corner of the mouth
			var bn2 := lerpf(1.652, 1.606, smoothstep(-0.02, -0.07, p.z)) - 0.010 * smoothstep(0.024, 0.036, x) * smoothstep(-0.05, -0.07, p.z)
			var m := smoothstep(bn2 + 0.004, bn2 - 0.007, p.y) * smoothstep(0.012, -0.006, p.z)
			var lip := exp(-pow(p.x / 0.0235, 4) - pow((p.y - 1.5955) / 0.0078, 4)) * smoothstep(-0.07, -0.08, p.z)
			bl.append(m * (1.0 - minf(1.0, lip * 1.3)))
			lp.append(exp(-pow(p.x / 0.0252, 4) - pow((p.y - 1.5950 + 0.0012 * cos(p.x * 200)) / (0.0080 - absf(p.x) * 0.12), 4)) * smoothstep(-0.066, -0.075, p.z))
			ck.append(exp(-pow((x - 0.046) / 0.017, 2) - pow((p.y - 1.632) / 0.017, 2)))
			so.append(exp(-pow((x - 0.0315) / 0.02, 2) - pow((p.y - 1.669) / 0.012, 2)) * smoothstep(-0.05, -0.07, p.z))
		h.hl = hl
		h.bl = bl
		h.lp = lp
		h.ck = ck
		h.so = so
		var bw := []
		for q: Array in [[0.0110, 1.6805], [0.0200, 1.6850], [0.0310, 1.6875], [0.0410, 1.6860], [0.0490, 1.6805]]:
			for s: float in [-1.0, 1.0]:
				var best := 0
				var bd := 9.0
				for i: int in h.P.size():
					if h.P[i].z > -0.03: continue
					var d: float = Vector2(h.P[i].x - s * q[0], h.P[i].y - q[1]).length()
					if d < bd:
						bd = d
						best = i
				bw.append(best)
		h.bw = bw
	return D
static func shape(src: Dictionary, am: Dictionary) -> PackedVector3Array:
	var P: PackedVector3Array = src.P.duplicate()
	for nm: String in am:
		var a: float = am[nm]
		if absf(a) < 0.004 or not src.morph.has(nm): continue
		var ix: PackedInt32Array = src.morph[nm][0]
		var dv: PackedVector3Array = src.morph[nm][1]
		for j in ix.size():
			P[ix[j]] += dv[j] * a
	return P
static func part(g: Geo, P: PackedVector3Array, r: String, off: float) -> void:
	var o: Dictionary = g.src.parts[r]
	var ix: PackedInt32Array = o.v
	var N: PackedVector3Array = o.n
	var n := ix.size()
	var base := g.v.size()
	var q := PackedVector3Array()
	q.resize(n)
	for i in n: q[i] = P[ix[i]] + N[i] * off
	g.v.append_array(q)
	g.n.append_array(N)
	g.bones.append_array(o.b)
	g.wts.append_array(o.w)
	_fill(g, n)
	var uk := "u0.40" if g.ts < 0.5 else "u0.60"
	g.uv.append_array(o[uk])
	var t: PackedInt32Array = o.t.duplicate()
	for i in t.size(): t[i] += base
	g.ix.append_array(t)
static func _fill(g: Geo, n: int) -> void:
	var c := PackedColorArray()
	c.resize(n)
	c.fill(g.tint)
	g.c.append_array(c)
	var u := PackedVector2Array()
	u.resize(n)
	u.fill(Vector2(g.layer, g.glow))
	g.uv2.append_array(u)
static func want(l: Dictionary) -> Dictionary:  # every reshaping, from what the look says
	var fem: bool = l.get("fem", false)
	var k: float = l.get("bulk", 1.0) - 1.0
	var f := 1.0 if fem else 0.0
	var m := {"thick": k, "arms": l.get("arms", 0.0) * 0.28 - 0.10 * f, "legs": l.get("legs", 0.0) * 0.22 - 0.03 * f, "chest": l.get("chest", 0.0) * 0.16 - 0.09 * f, "waist": l.get("waist", 0.0) * 0.2 - 0.13 * f + 0.02, "hips": l.get("hips", 0.0) * 0.16 + 0.05 * f, "belly": maxf(0.0, l.get("belly", 0.0)), "bust": f * (0.62 + 0.3 * l.get("bust", 0.0)), "neck": l.get("neckw", 0.0) * 0.22 - 0.13 * f, "muscle": l.get("muscle", 0.0) + (0.0 if fem else 0.15) + maxf(0.0, k) * 1.2, "width": wide(l)}
	var nz: float = l.get("nose", 1.0) - 1.0
	m.merge({"nosel": nz + l.get("nosel", 0.0) - 0.12 * f, "nosew": nz * 0.7 + l.get("nosew", 0.0) - 0.15 * f, "nosed": l.get("nosed", 0.0) + nz * 0.4, "bridge": l.get("bridge", 0.0), "jaww": (l.get("jaw", 1.0) - 1.0) * 2.4 - 0.45 * f, "chinl": l.get("chinl", 0.0) * 0.5 - 0.2 * f, "chinf": l.get("chinf", 0.0) - 0.15 * f, "cheekb": l.get("cheekb", 0.0) * 0.8, "cheekf": l.get("cheekf", 0.0) * 0.7 + 0.12 * f + maxf(0.0, k) * 0.9, "gaunt": maxf(0.0, -l.get("cheekf", 0.0)), "brow": l.get("brow", 0.0) + (-0.7 if fem else -0.15), "lips": l.get("lips", 0.0) + 0.35 * f, "mouthw": l.get("mouthw", 0.0), "smile": l.get("smile", 0.3), "foreh": l.get("foreh", 0.0) * 0.8, "headw": l.get("headw", 0.0) * 0.6, "eyesz": l.get("eyesz", 0.0) * 0.6 + 0.16 * f, "eyesp": l.get("eyesp", 0.0) * 0.6, "eyet": l.get("eyet", 0.0) + 0.15 * f})
	return m
static func wide(l: Dictionary) -> float:  # how much further out the arms hang, in tenths of a metre
	return clampf((l.get("bulk", 1.0) - 1.0) * 1.3, -0.15, 1.2) + l.get("shoul", 0.0) * 0.2 - (0.15 if l.get("fem", false) else 0.0) + maxf(0.0, l.get("chest", 0.0)) * 0.05
static func skirt(g: Geo, a: Array, dark := true, trim := Color(0.4, 0.3, 0.2)) -> void:  # rings [y, rx, rz, z]; follows the thighs
	if a.size() > 2:  # cloth hangs by itself (drape.gd)
		g.set_meta(&"skirt", {"rings": a, "layer": g.layer, "col": g.tint, "trim": trim})
		return
	for side in (2 if dark else 1):
		var base := g.v.size()
		var keep := g.tint
		if side: g.tint = keep * 0.45
		var n := 18
		for r: Array in a:
			for i in n + 1:
				var t := TAU * i / n
				var nn := Vector3(sin(t) / r[1], 0.4, cos(t) / r[2]).normalized()
				var p := Vector3(sin(t) * r[1], r[0], cos(t) * r[2] + r[3])
				var fold: float = 1.0 + 0.035 * cos(t * 9) * clampf((a[0][0] - r[0]) * 4, 0, 1)
				p.x *= fold
				p.z = (p.z - r[3]) * fold + r[3]
				if side: p -= nn * 0.004
				var w := clampf((0.99 - r[0]) / 0.38, 0, 1) * 0.8 * smoothstep(0.0, 0.07, absf(p.x))
				g._vert(p, -nn if side else nn, Vector2(i * 0.05, -r[0]) / g.ts, 0, 13 if p.x > 0 else 10, w)
		for k in a.size() - 1:
			for i in n:
				var q := base + k * (n + 1) + i
				var u := q + n + 1
				var f := [q, q + 1, u, q + 1, u + 1, u] if side == 0 else [q, u, q + 1, q + 1, u, u + 1]
				for x: int in f: g.ix.append(x)
		g.tint = keep
static func build(R: Rig, g: Geo) -> void:
	data()
	var l := R.look
	var am := want(l)
	g.src = D["body1" if R.fine or R.arms else "body0"]
	var P := shape(g.src, am)
	var L: int = l.get("layer", 36)
	var sc: Color = l.get("skin", Color(0.85, 0.65, 0.52))
	if L == 36: sc = Color(sc.r * 0.97, sc.g * 0.92, sc.b * 0.88)
	var gl: float = l.get("glow", 0.0)
	var c := R._skin("chest")
	var lg := R._skin("legs")
	var h := R._skin("hands")
	var f := R._skin("feet")
	var k: float = 1.0 + am.thick
	var ka: float = 1.0 + am.thick + am.arms + am.muscle * 0.1
	var kl: float = 1.0 + am.thick + am.legs + am.muscle * 0.08
	var wd: float = am.width * 0.1
	var monster: bool = c[0] == L and c[3] == ""  # wears its own hide
	var heavy: bool = c[2] == 1
	var skin := func() -> void: g.set_mat(65 if L == 36 else L, sc, gl, 0.6)
	var cloth := func(a: Array, m := 1.0) -> void: g.set_mat(a[0], a[1] * m * (0.66 if a[2] else 1.0), gl if a[0] == L else 0.0, 0.4)
	var short: bool = l.get("sleeve", 0) == 1 and not heavy
	g.worn(1)
	var under := [32, Color(0.62, 0.56, 0.46) if c[3] == "" else Color(c[1]).lerp(Color(0.4, 0.35, 0.3), 0.55) * 0.9, 0, ""]
	# arms
	if monster: skin.call()
	elif c[3] == "Leather": cloth.call(under)
	else: cloth.call(c)
	var so := 0.0 if monster else 0.013 if heavy else 0.0075
	_arms(R, g, P, "delt", so)
	_arms(R, g, P, "uarm", so)
	if short or (c[3] == "" and not monster):
		g.worn(5)
		skin.call()
	if monster: g.worn(5)
	_arms(R, g, P, "farm", 0.0 if short or c[3] == "" else so * (0.6 if heavy else 1.0))
	for s: float in [-1.0, 1.0]:
		var ua := 4 if s < 0 else 7
		var fa := ua + 1
		var ha := ua + 2
		g.worn(5 if monster else 1)
		if not monster:
			var wy := 0.945
			var sl: bool = short or c[3] == ""
			if c[3] == "Leather": cloth.call(under, 0.85)
			else: cloth.call(c, 0.85)
			if sl: R._t(g, [[Vector3(s * (0.203 + wd), 1.20, 0), 0.043 * ka, 0.045 * ka, ua, fa, 0.3], [Vector3(s * (0.205 + wd), 1.165, 0), 0.0455 * ka, 0.048 * ka, ua, fa, 0.5]], 12)
			elif h[3] == "": R._t(g, [[Vector3(s * (0.218 + wd), wy + 0.035, -0.004), 0.0345 * ka, 0.037 * ka, fa], [Vector3(s * (0.2205 + wd), wy - 0.012, -0.004), 0.034 * ka, 0.0365 * ka, fa, ha, 0.3]], 12)
		if c[3] == "Leather":
			cloth.call(c)
			_arm(g, P, "delt", 0.0125, s)
			cloth.call(c, 0.7)
			R._t(g, [[Vector3(s * (0.1865 + wd), 1.345, 0), 0.060 * ka, 0.063 * ka, ua], [Vector3(s * (0.188 + wd), 1.330, 0), 0.061 * ka, 0.064 * ka, ua]], 14)
		if heavy:  # plate that follows the shoulder instead of sitting on it
			cloth.call(c, 1.1)
			_arm(g, P, "delt", 0.021, s)
			for i in 2:
				g.set_mat(c[0], c[1] * (1.0 - i * 0.12), 0, 0.6)
				var y := 1.348 - i * 0.030
				R._t(g, [[Vector3(s * (0.1862 + i * 0.003 + wd), y, 0), (0.066 - i * 0.004) * ka, (0.070 - i * 0.004) * ka, ua], [Vector3(s * (0.1885 + i * 0.003 + wd), y - 0.034, 0), (0.068 - i * 0.004) * ka, (0.072 - i * 0.004) * ka, ua]], 14)
			g.set_mat(31, Color(0.9, 0.8, 0.6), 0, 0.3)
			R._t(g, [[Vector3(s * (0.186 + wd), 1.352, 0), 0.0675 * ka, 0.0715 * ka, ua], [Vector3(s * (0.1865 + wd), 1.343, 0), 0.0675 * ka, 0.0715 * ka, ua]], 14, false)
			cloth.call(c, 1.05)
			g.bone = fa
			g.ball(Vector3(s * (0.205 + wd), 1.17, 0.006), Vector3(0.047, 0.044, 0.05) * ka, 10, 6)
			if c[3] in ["Obsidian", "Dragonbone"]:
				R._t(g, [[Vector3(s * (0.215 + wd), 1.46, 0), 0.022, 0.022, ua], [Vector3(s * (0.29 + wd), 1.56, 0), 0.002, 0.002, ua]], 6)
		g.worn(4 if h[3] != "" else 5)
		if h[3] != "":
			g.set_mat(h[0], h[1], 0, 0.4)
			if h[2]: _arm(g, P, "farm", 0.017, s)
			R._t(g, [[Vector3(s * (0.2145 + wd), 1.02, -0.003), (0.052 if h[2] else 0.046) * ka, (0.055 if h[2] else 0.049) * ka, fa], [Vector3(s * (0.2205 + wd), 0.93, -0.004), 0.034 * ka, 0.037 * ka, fa, ha, 0.4]], 12)
		else: skin.call()
		_hand(g, s, wd, 0.004 if h[3] != "" else 0.0, lerpf(1.0, ka, 0.6), fa, ha)
		if l.get("claws", false):
			g.set_mat(34, Color(0.6, 0.55, 0.45), 0, 0.3)
			for i in 4:
				R._t(g, [[Vector3(s * (0.189 + wd), 0.82, -0.031 + i * 0.0185), 0.008, 0.008, ha], [Vector3(s * (0.165 + wd), 0.775, -0.04 + i * 0.022), 0.0015, 0.0015, ha]], 5)
	if R.arms: return
	# body
	g.worn(5 if monster else 1)
	if monster: skin.call()
	elif c[3] == "": cloth.call(under)
	else: cloth.call(c)
	part(g, P, "torso", 0.0 if monster else 0.014 if heavy else 0.0105 if c[3] == "Leather" else 0.0085)
	skin.call()
	g.worn(5)
	part(g, P, "neck", 0.0)
	var lm: bool = lg[0] == L and lg[3] == ""
	g.worn(5 if lm else 2)
	if lm: skin.call()
	else: cloth.call(lg)
	part(g, P, "hips", 0.0 if lm else 0.0075)
	part(g, P, "thigh", 0.0 if lm else 0.011 if lg[2] else 0.0075)
	var tall: bool = f[3] != "" and f[3] != "Cloth"
	if not tall: part(g, P, "shin", 0.0 if lm else 0.006)
	if f[3] == "": part(g, P, "ankle", 0.0 if lm else 0.005)
	g.worn(3 if f[3] != "" else 5)
	if f[3] != "": g.set_mat(f[0], f[1], 0, 0.4)
	else: skin.call()
	part(g, P, "foot", 0.0065 if f[3] != "" else 0.0)
	if f[3] != "":
		part(g, P, "ankle", 0.0075)
		if tall: part(g, P, "shin", 0.0085)
	for s: float in [-1.0, 1.0]:
		var th := 10 if s < 0 else 13
		var sh := th + 1
		g.worn(3)
		if f[3] != "":
			g.set_mat(f[0], f[1] * 0.72, 0, 0.5)
			var y := 0.475 if tall else 0.30
			R._t(g, [[Vector3(s * 0.1015, y + 0.028, 0.004), (0.068 if tall else 0.062) * kl, (0.070 if tall else 0.072) * kl, sh], [Vector3(s * 0.1015, y - 0.02, 0.006), (0.0655 if tall else 0.058) * kl, (0.072 if tall else 0.068) * kl, sh]], 12)
			g.set_mat(33, Color(0.16, 0.12, 0.1), 0, 0.5)
			g.bone = sh + 1
			g.box(Vector3(s * 0.107, 0.004, 0.034), Vector3(0.075, 0.02, 0.07), Basis.IDENTITY)
		g.worn(2)
		if lg[2]:
			g.set_mat(lg[0], lg[1] * 1.08, 0, 0.5)
			g.bone = sh
			g.ball(Vector3(s * 0.1, 0.505, -0.022), Vector3(0.05, 0.062, 0.05) * kl, 10, 6)
			R._t(g, [[Vector3(s * 0.093, 0.80, -0.004), 0.092 * kl, 0.098 * kl, th], [Vector3(s * 0.0975, 0.60, -0.006), 0.073 * kl, 0.078 * kl, th]], 14)
	g.worn(6)
	if c[3] != "":
		var bw: float = (0.158 + 0.02 * am.waist) * (k + am.waist * 0.4 + am.hips * 0.4)
		var bz: float = 0.112 * (k + am.waist * 0.3) + am.belly * 0.012
		g.set_mat(33, Color(0.3, 0.2, 0.14), 0, 0.5)
		R._t(g, [[Vector3(0, 0.985, 0.002), bw * 1.05, bz * 1.09, 0], [Vector3(0, 1.027, 0.002), bw * 1.01, bz * 1.06, 0, 1, 0.3]], 18, false)
		g.set_mat(31, Color.WHITE, 0, 0.3)
		g.bone = 0
		g.box(Vector3(0, 1.006, -bz * 1.075), Vector3(0.05, 0.046, 0.014), Basis.IDENTITY, true)
		g.set_mat(33, Color(0.42, 0.29, 0.19), 0, 0.4)
		g.box(Vector3(bw * 0.86, 0.965, -bz * 0.6), Vector3(0.05, 0.075, 0.045), Basis(Vector3.UP, -0.9), true)
		var tl: float = l.get("tunic", 0.0)
		g.set_mat(c[0], c[1] * 0.92, 0, 0.6)
		if c[3] == "Cloth" and (l.get("robe", false) or l.get("gown", false)):
			skirt(g, [[1.0, bw * 1.02, bz * 1.05, 0], [0.88, bw * 1.18, bz * 1.38, 0.008], [0.68, bw * 1.32, bz * 1.64, 0.006], [0.42, bw * 1.48, bz * 1.9, 0.01], [0.07, bw * 1.72, bz * 2.25, 0.02]], true, Color(c[1]).lerp(Color(1.0, 0.8, 0.45), 0.45))
		elif heavy:
			for i in 3:
				g.set_mat(c[0], c[1] * (1.0 - i * 0.08), 0, 0.6)
				skirt(g, [[0.995 - i * 0.052, bw * (1.045 + i * 0.03), bz * (1.12 + i * 0.09), 0.004], [0.925 - i * 0.052, bw * (1.14 + i * 0.04), bz * (1.26 + i * 0.09), 0.006]], i == 2)
		else:
			var y := 0.70 - tl * 0.2 if c[3] == "Cloth" else 0.80
			skirt(g, [[1.0, bw * 1.02, bz * 1.05, 0], [0.90, bw * 1.17, bz * 1.36, 0.008], [y, bw * 1.36, bz * 1.66, 0.006]], true, Color(c[1]).lerp(Color(1.0, 0.85, 0.55), 0.4))
	g.worn(8)
	if not monster:  # collar
		var kn: float = k + am.neck * 0.5
		if heavy: g.set_mat(c[0], c[1] * 1.05, 0, 0.6)
		elif c[3] == "": cloth.call(under, 0.85)
		else: g.set_mat(c[0], Color(c[1]).lerp(Color(1.0, 0.85, 0.55), 0.25) * 0.9, 0, 0.6)
		g.ts = 0.25
		R._t(g, [[Vector3(0, 1.474, 0.014), 0.106 * kn, 0.089 * kn, 2], [Vector3(0, 1.500, 0.012), 0.083 * kn, 0.080 * kn, 2], [Vector3(0, 1.534 if heavy else 1.524, 0.010), 0.0715 * kn, 0.0705 * kn, 2]], 16, false)
		if c[3] == "Leather":
			g.set_mat(33, Color(0.2, 0.14, 0.1), 0, 0.3)
			g.bone = 2
			for i in 5:
				var q := _front(P, 1.42 - i * 0.045, g.src)
				g.box(Vector3(0, 1.42 - i * 0.045, q - 0.0135), Vector3(0.034, 0.006, 0.008), Basis(Vector3.BACK, 0.5 if i % 2 else -0.5), true)
		if heavy:
			g.set_mat(31, Color(0.9, 0.8, 0.6), 0, 0.3)
			g.bone = 2
			for i in 7:
				var y := 1.44 - i * 0.045
				g.box(Vector3(0, y, _front(P, y, g.src) - 0.0165), Vector3(0.012 - i * 0.0007, 0.046, 0.008), Basis.IDENTITY, true)
	if R.eq.get("cape") or l.get("tail", false): g.set_meta(&"back", Drape.behind(g))
	if R.eq.get("cape"): _cape(R, g, k, wd)
	g.worn(5)
	_head(R, g, am, k)
	g.worn(5)
	_extras(R, g, k, L, sc, gl)
static func _front(P: PackedVector3Array, y: float, src: Dictionary) -> float:
	var z := -0.09
	for i: int in src.parts.torso.v:
		if absf(P[i].x) < 0.03 and absf(P[i].y - y) < 0.025: z = minf(z, P[i].z)
	return z
static func _arms(_R: Rig, g: Geo, P: PackedVector3Array, r: String, off: float) -> void:
	part(g, P, r, off)
static func _arm(g: Geo, P: PackedVector3Array, r: String, off: float, s: float) -> void:  # both arms are one part: draw it once
	if s < 0: part(g, P, r, off)
static func _hand(g: Geo, s: float, wd: float, off: float, k: float, fa: int, ha: int) -> void:
	var h: Dictionary = D.hand
	var P: PackedVector3Array = h.P
	var N: PackedVector3Array = h.N
	var n := P.size()
	var base := g.v.size()
	var c := Vector3(0.2215, 0.92, -0.004)
	for i in n:
		var p := c + (P[i] - c) * k + N[i] * off
		g.v.append(Vector3((p.x + wd) * s, p.y, p.z))
		g.n.append(Vector3(N[i].x * s, N[i].y, N[i].z))
		var w := smoothstep(0.955, 0.905, P[i].y) * 0.4 + 0.6 * smoothstep(0.93, 0.89, P[i].y)
		g.bones.append_array([fa, ha, 0, 0])
		g.wts.append_array([1.0 - w, w, 0.0, 0.0])
		g.uv.append(Vector2(P[i].z, -P[i].y) / g.ts)
	_fill(g, n)
	var t: PackedInt32Array = h.T
	for i in range(0, t.size(), 3):
		g.ix.append(base + t[i])
		g.ix.append(base + t[i + (1 if s > 0 else 2)])
		g.ix.append(base + t[i + (2 if s > 0 else 1)])
static func _cape(R: Rig, g: Geo, k: float, wd: float) -> void:
	g.set_mat(45, R.eq.cape, 0, 0.9)
	var n := 0  # the cloth itself hangs by its own rules now (drape.gd); only the clasps are part of the body

	g.set_mat(31, Color.WHITE, 0, 0.3)
	g.bone = 2
	for s: float in [-1.0, 1.0]: g.ball(Vector3(s * 0.085, 1.475, -0.055 * k), Vector3(0.016, 0.016, 0.01), 8, 5)
# ---------------- the head ----------------
static func _hy(y: float) -> float:  # the hair was first cut for a taller head
	return y if y < 1.69 else 1.69 + (y - 1.69) * 0.86
static func _H(p: Vector3, hs: float) -> Vector3:
	return Vector3(p.x * hs, 1.53 + (p.y - 1.53) * hs, p.z * hs)
static func _head(R: Rig, g: Geo, am: Dictionary, k: float) -> void:
	var l := R.look
	var h: Dictionary = D.head1 if R.fine else D.head0
	var P := shape(h, am)
	var B0: PackedVector3Array = h.P
	var N: PackedVector3Array = h.N
	var hs: float = l.get("head", 1.0)
	var n := P.size()
	var sn: float = l.get("snout", 0.0)
	if sn > 0.0:
		N = _muzzle(P, B0, h.T, sn, int(l.get("layer", 36)) == 35)
	if hs != 1.0:
		for i in n: P[i] = _H(P[i], hs)
	var L: int = l.get("layer", 36)
	var sc: Color = l.get("skin", Color(0.85, 0.65, 0.52))
	var gl: float = l.get("glow", 0.0)
	var human: bool = L == 36
	if human: sc = Color(sc.r * 0.97, sc.g * 0.92, sc.b * 0.88)
	var hc: Color = l.get("hair", Color(0.3, 0.2, 0.12))
	var hd := R._skin("head")
	var full: bool = hd[3] != "" and hd[2] == 1
	# face
	if human: L = 65
	var base := g.v.size()
	g.set_mat(L, sc, gl, 0.6)
	g.v.append_array(P)
	g.n.append_array(N)
	_fill(g, n)
	for i in n:
		g.uv.append(h.U[i] / 0.6)
		g.bones.append_array([3, R.B.jaw, 0, 0])
		g.wts.append_array([1.0 - h.jaw[i], h.jaw[i], 0.0, 0.0])
	for x: int in h.T: g.ix.append(base + x)
	if human:
		var lc: Color = l.get("lipc", Color(sc.r * 0.93, sc.g * 0.68, sc.b * 0.68))
		var bc := Color(sc.r * 1.05, sc.g * 0.94, sc.b * 0.92)
		var dark := Color(sc.r * 0.92, sc.g * 0.87, sc.b * 0.88)
		var ec2: Color = l.get("shadow", dark)
		var bd: int = l.get("beard", 0)
		var stub := 0.0 if bd == 0 else 0.42
		var pt: int = l.get("tattoo", 0)
		var pc: Color = l.get("paintc", [Color(0.1, 0.2, 0.35), Color(0.45, 0.08, 0.08), Color(0.08, 0.08, 0.08)][pt % 3])
		var sr: int = l.get("scar", 0)
		var fr: float = l.get("freckle", 0.0)
		var ag: float = l.get("age", 0.0)
		for i in n:
			var c := sc
			var lp: float = h.lp[i]
			if h.ck[i] > 0.02: c = c.lerp(bc, h.ck[i] * 0.55)
			if h.so[i] > 0.02: c = c.lerp(ec2, h.so[i] * (0.75 if l.has("shadow") else 0.35 + ag * 0.4))
			if stub > 0 and _bmask(bd, B0[i], h.bl[i]) > 0.0: c = c.lerp(Color(hc.r * 0.7 + sc.r * 0.2, hc.g * 0.7 + sc.g * 0.2, hc.b * 0.7 + sc.b * 0.2), _bmask(bd, B0[i], h.bl[i]) * stub)
			if h.hl[i] > 0.0 and l.get("style", 1) > 0 and not full and _hmask(int(l.get("style", 1)), B0[i], h.hl[i]) > 0: c = c.lerp(hc * 0.8, 0.75)
			if fr > 0 and h.ck[i] > 0.1 and absf(sin(i * 91.7)) > 0.6: c *= 1.0 - fr * 0.28
			if ag > 0 and B0[i].z < -0.05:
				var w := maxf(0.0, sin(B0[i].y * 900)) * smoothstep(1.70, 1.715, B0[i].y) + exp(-pow((absf(B0[i].x) - 0.026 - (1.63 - B0[i].y) * 0.35) / 0.0035, 2)) * smoothstep(1.592, 1.6, B0[i].y) * smoothstep(1.635, 1.625, B0[i].y)
				c *= 1.0 - ag * 0.2 * w
			if pt > 0:
				var a := paint(pt, B0[i])
				if a > 0: c = c.lerp(pc, a * 0.9)
			if sr > 0:
				var a := scar(sr, B0[i])
				if a > 0: c = c.lerp(Color(sc.r * 1.02, sc.g * 0.62, sc.b * 0.6), a)
			if lp > 0.03: c = c.lerp(lc, minf(1.0, lp * 1.15))
			if not R.fine and lp > 0.4 and absf(B0[i].y - 1.5955) < 0.0022: c *= 0.6
			g.c[base + i] = c
	g.worn(8)
	# inside of the mouth
	g.set_mat(51, Color(0.13, 0.03, 0.03))
	g.bone = 3
	if R.fine: g.box(_H(Vector3(0, 1.5965, -0.068 if R.fine else -0.064), hs), Vector3(0.036, 0.022, 0.018) * hs, Basis.IDENTITY, true)
	g.set_mat(51, Color(0.86, 0.82, 0.74))
	if R.fine: g.box(_H(Vector3(0, 1.6005, -0.0785), hs), Vector3(0.024, 0.0055, 0.005) * hs, Basis.IDENTITY, true)
	g.bone = R.B.jaw
	if R.fine: g.box(_H(Vector3(0, 1.5885, -0.0765), hs), Vector3(0.022, 0.0045, 0.005) * hs, Basis.IDENTITY, true)
	if sn > 0.0: _beast_face(R, g, P, B0, hs, sn, L, sc, gl)
	# eyes
	var eg: float = l.get("eyeglow", 0.0)
	var ez: float = 1.0 + am.eyesz * 0.45 + (0.24 if sn > 0.0 else 0.0)
	for s: float in [-1.0, 1.0]:
		var ec := Vector3(s * (0.0315 + am.eyesp * 0.009), EYES_Y, EYES_Z)
		var bone: int = R.B.el if s < 0 else R.B.er
		var ey: Color = l.get("eyes", Color(0.3, 0.45, 0.6) if sn <= 0.0 else Color(0.95, 0.60, 0.08))
		if s < 0 and l.has("eye2"): ey = l.eye2
		g.bone = bone
		if eg > 0.0:
			g.set_mat(51, Color(0.03, 0.03, 0.03))
			g.ball(_H(ec, hs), Vector3.ONE * 0.0131 * hs * ez, 10, 7)
			_iris(g, _H(ec, hs), 0.0133 * hs * ez, ey, maxf(eg, 1.0), bone, true)
		else:
			g.set_mat(51, Color(0.83, 0.80, 0.77))
			g.ball(_H(ec, hs), Vector3.ONE * 0.0131 * hs * ez, 10, 7)
			_iris(g, _H(ec, hs), 0.0133 * hs * ez, ey, 0.12 if sn > 0.0 else 0.0, bone, false, sn > 0.0)
		g.set_mat(L, sc * Color(0.93, 0.86, 0.86) if not l.has("shadow") else sc.lerp(l.shadow, 0.6), gl, 0.6)
		_lid(g, _H(ec, hs), 0.0142 * hs * ez, R.B.lids)
		# lashes and eyebrows
		if human:
			var lash: Color = l.get("liner", Color(0.09, 0.06, 0.05))
			var lw := (0.0011 if l.get("fem", false) else 0.0007) + (0.0007 if l.has("liner") else 0.0)
			g.set_mat(51, lash)
			var q := []
			for j in 6:
				var a := (j / 5.0 - 0.5) * 2.0
				var op := 0.0050 * pow(maxf(0.0, 1.0 - a * a * 0.97), 0.62) + 0.0004 + a * 0.0009
				var d := Vector3(a * 0.0142, op, 0)
				d.z = -sqrt(maxf(0.0, 0.0153 * 0.0153 - d.x * d.x - d.y * d.y))
				q.append([_H(ec + Vector3(d.x, d.y * ez, d.z) * Vector3(ez, 1, 1), hs), lw * hs, lw * 1.6 * hs, 3])
			R._t(g, q, 4)
			var bt: int = l.get("browt", 0)
			if bt != 7:
				g.set_mat(37, Color(l.get("browc", hc)) * 0.82, 0, 0.3)
				var r := []
				for j in 5:
					var i: int = h.bw[j * 2 + (0 if s < 0 else 1)]
					var p := P[i]
					var th: float = [0.0030, 0.0044, 0.0041, 0.0031, 0.0013][j] * (0.72 if l.get("fem", false) else 1.0) * [1.0, 1.6, 0.6, 0.85, 1.05, 1.15, 0.95, 0.0][bt]
					var dy: float = [[0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0.001, 0.0015, 0.001, 0], [-0.001, 0.002, 0.005, 0.003, -0.002], [0.002, 0, -0.002, 0, 0.003], [-0.005, -0.002, 0.001, 0.003, 0.004], [0.004, 0.002, 0, -0.002, -0.004], [0, 0, 0, 0, 0]][bt][j]
					r.append([p + Vector3(0, dy, -0.0006) * hs, th * hs, th * 0.55 * hs, 3])
				R._t(g, r, 6)
	# ears
	var el: float = l.get("ears", 0.0)
	if el >= 0 and not full and sn <= 0.0:
		var E: Dictionary = D.ear
		var ek: float = 1.0 + l.get("earsz", 0.0) * 0.35
		g.set_mat(L, sc * Color(1.0, 0.93, 0.92) if human else sc, gl, 0.6)
		for s: float in [-1.0, 1.0]:
			var b2 := g.v.size()
			for i: int in E.P.size():
				var p: Vector3 = E.P[i]
				var o := Vector3(0.072, 1.654, 0.006)
				p = o + (p - o) * ek
				var u := clampf((p.y - 1.660) / 0.026, 0, 1.2)
				p += Vector3(el * 0.5, el, el * 0.35) * u * u * 0.9
				p.z = lerpf(p.z, 0.012 + el * 0.35, u * minf(1.0, el * 8) * 0.6)
				p.x += am.headw * 0.02
				var q := _H(p, hs)
				g._vert(Vector3(q.x * s, q.y, q.z), Vector3(E.N[i].x * s, E.N[i].y, E.N[i].z), Vector2(p.z, -p.y) / 0.6, 3)
			var t: PackedInt32Array = E.T
			for i in range(0, t.size(), 3):
				g.ix.append(b2 + t[i])
				g.ix.append(b2 + t[i + (1 if s > 0 else 2)])
				g.ix.append(b2 + t[i + (2 if s > 0 else 1)])
	for s: float in [-1.0, 1.0]:
		if l.get("tusks", 0.0) > 0:
			g.set_mat(34, Color.WHITE, 0, 0.3)
			R._t(g, [[_H(Vector3(s * 0.019, 1.588, -0.085), hs), 0.0055 * hs, 0.0055 * hs, R.B.jaw], [_H(Vector3(s * 0.0235, 1.59 + l.tusks * 0.55, -0.1), hs), 0.004 * hs, 0.004 * hs, R.B.jaw], [_H(Vector3(s * 0.023, 1.59 + l.tusks, -0.097), hs), 0.0006, 0.0006, R.B.jaw]], 6)
		if l.get("horns", 0.0) > 0:
			var hn: float = l.horns
			g.set_mat(34, l.get("hornc", Color(0.4, 0.36, 0.33)), 0, 0.3)
			R._t(g, [[_H(Vector3(s * 0.042, 1.75, -0.035), hs), 0.02 * hs, 0.02 * hs, 3], [_H(Vector3(s * (0.055 + hn * 0.25), 1.765 + hn * 0.22, -0.02), hs), 0.017 * hs, 0.017 * hs, 3], [_H(Vector3(s * (0.07 + hn * 0.4), 1.76 + hn * 0.55, 0.02), hs), 0.012 * hs, 0.012 * hs, 3], [_H(Vector3(s * (0.05 + hn * 0.4), 1.76 + hn, 0.05 + hn * 0.4), hs), 0.0015, 0.0015, 3]], 8)
	if int(l.get("style", 1)) > 0 and hd[3] == "": _hair(R, g, h, P, N, hs, hc)
	var bd2: int = l.get("beard", 0)
	if bd2 > 0 and bd2 != 4 and not full: _beard(R, g, h, P, N, hs, hc, bd2)
	_jewel(R, g, hs, k)
	_hat(R, g, hd, hs)
static func _muzzle(P: PackedVector3Array, B0: PackedVector3Array, T: PackedInt32Array, sn: float, scaly: bool) -> PackedVector3Array:  # draws nose, lips and chin forward into one muzzle, and gives the skin its new direction
	for i in P.size():
		var b := B0[i]
		var x := absf(b.x)
		var f := smoothstep(-0.040, -0.082, b.z)
		var up := smoothstep(1.668, 1.628, b.y) * smoothstep(1.548, 1.574, b.y)
		var w := f * up * smoothstep(0.062, 0.020, x)
		var p := P[i]
		var len := sn * (1.15 if scaly else 0.95)
		var nose := smoothstep(-0.092, -0.108, b.z) * smoothstep(1.60, 1.612, b.y)
		p.z = lerpf(p.z, -0.084 - x * x * 5.0, w * 0.75 * (1.0 - nose * 0.6)) - len * w
		p.y += w * (b.y - 1.606) * (0.10 if scaly else 0.22) - w * 0.004
		p.x *= 1.0 + w * (0.30 if scaly else -0.12)  # broad, not a beak
		var fore := smoothstep(1.688, 1.775, b.y) * smoothstep(0.03, -0.07, b.z)
		p.z += fore * (0.052 if scaly else 0.030)  # the brow runs back into the skull
		p.y -= fore * (0.012 if scaly else 0.006)
		p.x *= 1.0 - (0.10 if scaly else 0.05) * smoothstep(1.70, 1.80, b.y)
		var br := exp(-pow((x - 0.030) / 0.020, 2) - pow((b.y - 1.690) / 0.011, 2)) * f  # a heavy brow over the eyes
		p.z -= br * (0.012 if scaly else 0.006)
		if scaly:
			p.y -= smoothstep(1.71, 1.79, b.y) * 0.022  # a flatter skull that runs back
			p.z += smoothstep(1.70, 1.79, b.y) * 0.018
			p.x *= 1.0 + 0.07 * smoothstep(1.64, 1.60, b.y) * smoothstep(-0.07, -0.02, b.z)
		P[i] = p
	var N := PackedVector3Array()
	N.resize(P.size())
	var same := {}  # corners that lie on one spot share their direction, or a seam would show
	var at := PackedInt32Array()
	at.resize(P.size())
	for i in P.size():
		var k := Vector3i((B0[i] * 20000.0).round())
		if not same.has(k): same[k] = i
		at[i] = same[k]
	for i in range(0, T.size(), 3):
		var d := (P[T[i + 2]] - P[T[i]]).cross(P[T[i + 1]] - P[T[i]])
		for j in 3: N[at[T[i + j]]] += d
	for i in P.size(): N[i] = N[at[i]].normalized() if at[i] == i else N[at[i]].normalized()
	return N
static func _beast_face(R: Rig, g: Geo, P: PackedVector3Array, B0: PackedVector3Array, hs: float, sn: float, L: int, sc: Color, gl: float) -> void:
	var tip := Vector3.ZERO
	var lip := 0.0
	for i in P.size():
		if absf(B0[i].x) < 0.012 and B0[i].y > 1.600 and B0[i].y < 1.64 and P[i].z < tip.z: tip = P[i]
		if absf(B0[i].x) < 0.03 and absf(B0[i].y - 1.5955) < 0.004: lip = minf(lip, P[i].z)
	tip.x = 0
	g.bone = 3
	if L == 35:  # nostrils, rows of small horns over the eyes, spines down the skull
		g.set_mat(51, Color(0.05, 0.03, 0.03))
		for s: float in [-1.0, 1.0]: g.ball(tip + Vector3(s * 0.016, 0.004, 0.006) * hs, Vector3(0.0055, 0.0035, 0.006) * hs, 8, 5)
		g.set_mat(34, sc.lerp(Color(0.75, 0.68, 0.55), 0.55), 0, 0.3)
		for s: float in [-1.0, 1.0]:
			for i in 4:
				var a := _H(Vector3(s * (0.020 + i * 0.012), 1.692 - i * i * 0.0012, -0.086 + i * 0.010), hs)
				R._t(g, [[a, 0.0062 * hs, 0.0062 * hs, 3], [a + Vector3(s * 0.004, 0.012 + (0.004 if i == 1 or i == 2 else 0.0), 0.008) * hs, 0.001, 0.001, 3]], 6)
			for i in 3:
				var a := _H(Vector3(s * (0.064 - i * 0.002), 1.625 - i * 0.022, -0.018 - i * 0.012), hs)
				R._t(g, [[a, 0.008 * hs, 0.008 * hs, 3], [a + Vector3(s * 0.020, -0.003, 0.018) * hs, 0.0015, 0.0015, 3]], 6)
		for i in 7:
			var u := i / 6.0
			var a := _H(Vector3(0, 1.752 + sin(u * 2.2) * 0.022 - u * u * 0.13, -0.055 + u * 0.155), hs)
			R._t(g, [[a, 0.0055 * hs, 0.011 * hs, 3], [a + Vector3(0, 0.020 + 0.012 * sin(u * PI), 0.016) * hs, 0.001, 0.002, 3]], 6)
	else:  # big upright ears, a wet nose, whiskers, a ruff on the cheeks
		for s: float in [-1.0, 1.0]:
			var a := _H(Vector3(s * 0.050, 1.735, 0.012), hs)
			for q in 2:
				g.set_mat(37 if q == 0 else 36, sc * (0.85 if q == 0 else 1.0) if q == 0 else Color(0.62, 0.42, 0.36), 0, 0.3)
				var f := Vector3(0, 0, -0.007 * q) * hs
				var m := 1.0 - q * 0.32
				R._t(g, [[a + f, 0.034 * m * hs, 0.013 * hs, 3], [a + f + Vector3(s * 0.012, 0.040, 0.002) * hs, 0.031 * m * hs, 0.010 * hs, 3], [a + f + Vector3(s * 0.024, 0.080 - 0.008 * q, 0.004) * hs, 0.017 * m * hs, 0.007 * hs, 3], [a + f + Vector3(s * 0.031, 0.108 - 0.020 * q, 0.003) * hs, 0.001, 0.001, 3]], 10)
		g.set_mat(51, Color(0.07, 0.05, 0.05))
		g.ball(tip + Vector3(0, 0.006, 0.002) * hs, Vector3(0.0145, 0.0095, 0.009) * hs, 12, 7)
		g.set_mat(51, Color(0.85, 0.82, 0.76))
		for s: float in [-1.0, 1.0]:
			for i in 3:
				var a := tip + Vector3(s * 0.017, -0.010 - i * 0.004, 0.020 + i * 0.004) * hs
				R._t(g, [[a, 0.0006, 0.0006, 3], [a + Vector3(s * 0.045, 0.004 - i * 0.008, 0.012) * hs, 0.0002, 0.0002, 3]], 3)
		for s: float in [-1.0, 1.0]:
			for i in 14:
				g.set_mat(37, sc.lerp(Color(0.95, 0.88, 0.75), 0.15 + 0.12 * (i % 3)), 0, 0.3)
				var a := _H(Vector3(s * (0.062 - (i % 3) * 0.006 - i * 0.0012), 1.655 - i * 0.0075, 0.010 - (i % 3) * 0.016), hs)
				R._t(g, [[a, 0.005 * hs, 0.011 * hs, 3], [a + Vector3(s * 0.010, -0.016, 0.012) * hs, 0.003 * hs, 0.007 * hs, 3], [a + Vector3(s * 0.012, -0.034, 0.022) * hs, 0.0006, 0.0006, 3]], 5)
	g.set_mat(34, Color(0.95, 0.90, 0.78), 0, 0.3)  # four fangs
	for s: float in [-1.0, 1.0]:
		var a := Vector3(s * 0.017 * hs, _H(Vector3(0, 1.5985, 0), hs).y, lip + 0.012 * hs)
		R._t(g, [[a, 0.0032 * hs, 0.0032 * hs, 3], [a + Vector3(0, -0.011, -0.001) * hs, 0.0005, 0.0005, 3]], 6)
static func _iris(g: Geo, c: Vector3, r: float, col: Color, glow: float, bone: int, beast: bool, slit := false) -> void:
	for q: Array in [[0.0, 0.19, Color(0.02, 0.02, 0.02), 1.012], [0.19, 0.44, col, 1.008], [0.44, 0.49, col * 0.4, 1.004]]:
		if slit: q = [q[0] * 1.55, q[1] * 1.55, q[2], q[3]]  # an animal shows hardly any white
		if beast: q = [q[0] * 1.3, q[1] * 1.3, col if q[0] > 0 else Color(0.05, 0.02, 0.02), q[3]]
		g.set_mat(51, q[2], glow if q[0] > 0 else 0.0)
		var base := g.v.size()
		for i in 11:
			var a := TAU * i / 10
			for e in 2:
				var t: float = q[e]
				var d := Vector3(cos(a) * sin(t), sin(a) * sin(t), -cos(t))
				if slit and t < 0.35: d = Vector3(cos(a) * sin(t) * 0.28, sin(a) * sin(t) * 1.25, -cos(t)).normalized()
				g._vert(c + d * r * q[3], d, Vector2(0.5, 0.5), bone)
		for i in 10:
			var x := base + i * 2
			for y: int in [x, x + 1, x + 2, x + 2, x + 1, x + 3]: g.ix.append(y)
	if not beast:  # a spark of light
		g.set_mat(51, Color(1, 1, 1), 0.5)
		g.bone = bone
		g.ball(c + Vector3(0.0022, 0.0028, -0.0133) * (r / 0.0133), Vector3.ONE * 0.0011 * (r / 0.0133), 5, 3)
static func _lid(g: Geo, c: Vector3, r: float, bone: int) -> void:
	var base := g.v.size()
	for j in 6:
		var t := deg_to_rad(27.0 + j * 13.0)
		for i in 9:
			var a := deg_to_rad(-72.0 + i * 18.0)
			var d := Vector3(sin(a) * cos(t * 0.92), sin(t), -cos(a) * cos(t)).normalized()
			g._vert(c + d * r, d, Vector2(i, j) * 0.004, bone)
	for j in 5:
		for i in 8:
			var q := base + j * 9 + i
			for x: int in [q, q + 9, q + 1, q + 1, q + 9, q + 10]: g.ix.append(x)
			for x: int in [q, q + 1, q + 9, q + 1, q + 10, q + 9]: g.ix.append(x)
static func paint(k: int, p: Vector3) -> float:
	if p.z > -0.02 or p.y > 1.76: return 0.0
	var x := absf(p.x)
	var y := p.y
	var ln := func(v: float, c: float, w: float) -> float: return smoothstep(w, w * 0.6, absf(v - c))
	match k:
		1: return maxf(ln.call(y + x * 0.4, 1.648, 0.0045), ln.call(y + x * 0.4, 1.634, 0.0045)) * smoothstep(0.024, 0.028, x)
		2: return ln.call(y, 1.667, 0.014)
		3: return ln.call(x, 0, 0.006) * smoothstep(1.588, 1.584, y)
		4: return smoothstep(-0.002, 0.002, p.x)
		5: return maxf(ln.call(x, 0.0, 0.004), maxf(ln.call(x, 0.014, 0.003), ln.call(x, 0.027, 0.003))) * smoothstep(1.70, 1.704, y) * smoothstep(1.738 - x * 0.6, 1.734 - x * 0.6, y)
		6: return ln.call(x, 0.0315, 0.0055) * smoothstep(1.61, 1.615, y) * smoothstep(1.725, 1.72, y)
		7: return ln.call(y, 1.652, 0.006) * smoothstep(0.055, 0.05, x)
		8: return smoothstep(1.592, 1.588, y) * (1.0 if fposmod(x, 0.013) < 0.0065 else 0.0)
		9: return smoothstep(0.012, 0.009, absf(y - 1.632) * 1.4 + absf(x - 0.046) * 0.7) * smoothstep(0.002, 0.004, absf(absf(y - 1.632) - (x - 0.036) * 0.6))
		10: return smoothstep(1.628, 1.624, y - x * 0.25)
		11:
			var d := Vector2(x - 0.046, y - 1.632).length()
			return maxf(ln.call(d, 0.013, 0.0028), smoothstep(0.006, 0.004, d))
		12: return maxf(ln.call(y - x * 0.2, 1.708, 0.003), maxf(ln.call(y - x * 0.2, 1.718, 0.003), ln.call(y - x * 0.2, 1.728, 0.003)))
		13: return ln.call(x, 0.0315, 0.0035) * smoothstep(1.652, 1.649, y) * smoothstep(1.612, 1.616, y)
		14: return maxf(ln.call(p.x * 0.8 + (y - 1.65), 0, 0.005), ln.call(p.x * 0.8 + (y - 1.65), 0.018, 0.004))
		15:
			var q := Vector2(p.x - 0.035, y - 1.632)
			return maxf(smoothstep(0.017, 0.014, q.length()), (1.0 if fposmod(p.x, 0.0095) < 0.006 else 0.0) * smoothstep(1.632, 1.636, y) * smoothstep(1.69, 1.685, y) * smoothstep(0.004, 0.008, p.x) * smoothstep(0.062, 0.058, p.x))
		16: return maxf(ln.call(x, 0, 0.0035) * smoothstep(1.69, 1.695, y), maxf(ln.call(y - x * 0.9, 1.70, 0.0035), ln.call(y - x * 0.9, 1.715, 0.0035)) * smoothstep(0.034, 0.03, x))
		17:
			var q := Vector2(p.x, y - 1.717)
			return maxf(smoothstep(0.009, 0.007, q.length()), (1.0 if cos(q.angle() * 8) > 0.3 else 0.0) * smoothstep(0.011, 0.012, q.length()) * smoothstep(0.02, 0.018, q.length()))
		18: return smoothstep(0.021, 0.017, Vector2((x - 0.032) * 0.8, y - 1.6655).length())
		19: return (1.0 if absf(sin(y * 420)) > 0.72 or absf(sin(y * 190 + 1.0)) < 0.25 else 0.0) * ln.call(x, 0.052, 0.006) * smoothstep(1.60, 1.604, y) * smoothstep(1.66, 1.656, y)
	return 0.0
static func scar(k: int, p: Vector3) -> float:
	if p.z > -0.02: return 0.0
	var seg := func(a: Vector2, b: Vector2, w: float) -> float:
		var q := Vector2(p.x, p.y)
		return smoothstep(w, w * 0.35, q.distance_to(Geometry2D.get_closest_point_to_segment(q, a, b)))
	match k:
		1: return seg.call(Vector2(0.024, 1.712), Vector2(0.041, 1.625), 0.0032)
		2: return seg.call(Vector2(-0.024, 1.645), Vector2(-0.056, 1.61), 0.0035)
		3: return seg.call(Vector2(0.012, 1.618), Vector2(0.007, 1.578), 0.0028)
		4: return seg.call(Vector2(-0.03, 1.655), Vector2(0.03, 1.65), 0.003)
		5: return seg.call(Vector2(-0.018, 1.725), Vector2(-0.042, 1.678), 0.0032)
		6: return maxf(seg.call(Vector2(0.018, 1.70), Vector2(0.05, 1.605), 0.0028), maxf(seg.call(Vector2(0.031, 1.71), Vector2(0.06, 1.62), 0.0028), seg.call(Vector2(0.006, 1.69), Vector2(0.038, 1.59), 0.0028)))
		7: return smoothstep(0.034, 0.02, Vector2(p.x + 0.052, p.y - 1.64).length() + 0.006 * sin(p.y * 500) * cos(p.x * 430)) * 0.8
		8: return seg.call(Vector2(-0.012, 1.572), Vector2(0.01, 1.553), 0.003)
	return 0.0
static func _hmask(st: int, p: Vector3, hl: float) -> float:
	var m := smoothstep(0.0, 0.012, hl)
	match HT[clampi(st, 0, HT.size() - 1)][2]:
		"hawk": m = smoothstep(-0.03, 0.0, hl) * smoothstep(0.024, 0.017, absf(p.x)) * smoothstep(1.6, 1.62, p.y)
		"monk": m *= smoothstep(1.757, 1.750, p.y)
		"bald": m *= smoothstep(1.742, 1.73, p.y) * smoothstep(-0.045, -0.03, p.z)
		"recede": m *= smoothstep(0.0, 0.012, hl - 0.034 * smoothstep(0.0, -0.05, p.z) * smoothstep(0.0, 0.03, absf(p.x)) - 0.012 * smoothstep(-0.02, -0.06, p.z))
		"left": m *= smoothstep(-0.034, -0.026, p.x)
	return m
static func _shell(g: Geo, h: Dictionary, P: PackedVector3Array, N: PackedVector3Array, th: PackedFloat32Array, mv: PackedVector3Array, jaw: int, shade: Callable) -> void:
	var map := PackedInt32Array()
	map.resize(P.size())
	map.fill(-1)
	var T: PackedInt32Array = h.T
	var base := g.v.size()
	var n := 0
	var keep := g.tint
	for i in range(0, T.size(), 3):
		if th[T[i]] < 0.0004 and th[T[i + 1]] < 0.0004 and th[T[i + 2]] < 0.0004: continue
		for k in 3:
			var x := T[i + k]
			if map[x] < 0:
				map[x] = base + n
				n += 1
				g.tint = keep * shade.call(h.P[x], x)
				var w: float = h.jaw[x] if jaw >= 0 else 0.0
				g._vert(P[x] + N[x] * (th[x] if th[x] > 0.0004 else -0.002) + (mv[x] if mv.size() else Vector3.ZERO), N[x], h.U[x] / g.ts, 3, maxi(jaw, 3), w)
			g.ix.append(map[x])
	g.tint = keep
static func _tube(R: Rig, g: Geo, a: Array, hs: float, r0: float, r1: float, wave := 0.0, sides := 7) -> void:  # a strand along points; braided when wave > 0
	a = a.map(func(p: Vector3) -> Vector3: return Vector3(p.x, _hy(p.y), p.z))
	var pts := PackedVector3Array()
	var n := a.size()
	var m := (n - 1) * (5 if wave > 0 else 2)
	for i in m + 1:
		var u := float(i) / m * (n - 1)
		var k := mini(int(u), n - 2)
		pts.append((a[k] as Vector3).cubic_interpolate(a[k + 1], a[maxi(k - 1, 0)], a[mini(k + 2, n - 1)], u - k))
	var r := []
	for i in pts.size():
		var u := float(i) / m
		var w := lerpf(r0, r1, u) * (1.0 + wave * (0.32 if i % 2 else -0.22)) * (1.0 if i < m else 0.35)
		var p := pts[i]
		r.append([_H(p, hs) if p.y > 1.55 else p + Vector3(0, 0, 0), w * hs, w * hs, 3, 2, smoothstep(1.60, 1.42, p.y) * 0.9])
	R._t(g, r, sides)
static func _hair(R: Rig, g: Geo, h: Dictionary, P: PackedVector3Array, N: PackedVector3Array, hs: float, hc: Color) -> void:
	var l := R.look
	var st: int = clampi(l.get("style", 1), 0, HT.size() - 1)
	var q: Array = HT[st]
	var tip: Color = l.get("hair2", hc)
	g.set_mat(37, hc, 0, 0.4)
	var th := PackedFloat32Array()
	th.resize(P.size())
	for i in P.size():
		var hl: float = h.hl[i]
		if hl < -0.03: continue
		var p: Vector3 = h.P[i]
		var m := _hmask(st, p, hl)
		if m <= 0: continue
		var top := smoothstep(1.69, 1.757, p.y)
		var t: float = q[0] + q[1] * top
		match q[2]:
			"hawk": t = q[1] * smoothstep(1.60, 1.75, p.y) * (0.85 + 0.15 * sin(p.z * 160))
			"fade": t = lerpf(0.002, t, smoothstep(1.695, 1.74, p.y))
			"part": t *= 1.0 - 0.75 * exp(-pow(p.x / 0.0045, 2)) * smoothstep(1.70, 1.74, p.y)
			"curl": t *= 0.86 + 0.2 * sin(p.x * 210) * sin(p.y * 190) + 0.16 * sin(p.z * 200 + p.y * 90)
			"sweep": t *= 0.75 + 0.45 * smoothstep(-0.05, 0.05, p.x)
			"slick": t *= 1.0 + 0.3 * smoothstep(-0.03, 0.06, p.z)
		if q[2] != "curl": t *= 0.93 + 0.12 * sin(atan2(p.x, -p.z) * 23.0)
		th[i] = maxf(t, 0.0012) * m
	_shell(g, h, P, N, th, PackedVector3Array(), -1, func(p: Vector3, _i: int) -> float: return 0.94 + 0.13 * sin(atan2(p.x, -p.z) * 23.0) + 0.05 * sin(p.y * 260))
	var body := g  # what stays on the head; everything long goes into a mesh of its own, which swings
	var loose := Geo.new()
	loose.skinned = true
	loose.solid = false
	loose.set_mat(37, hc, 0, 0.4)
	if R.arms or R.bony: loose = body
	if q[3] > 0.0: _curtain(loose if q[3] < 1.6 else body, hs, q[3], q[4], q[5], hc, tip)
	for e: String in q[6]:
		g = loose if SWING.has(e) else body
		g.set_mat(37, hc, 0, 0.4)
		match e:
			"tuft":
				for i in 5:
					var x := (i - 2) * 0.018
					_tube(R, g, [Vector3(x * 0.8, 1.775, -0.045), Vector3(x, 1.778, -0.074), Vector3(x * 1.15 + 0.006, 1.756, -0.093)], hs, 0.013, 0.004)
			"spikes":
				for i in 17:
					var a := i * 2.4
					var rr := 0.012 + 0.0125 * sqrt(float(i)) * 1.25
					var p := Vector3(cos(a) * rr, 1.79 - rr * rr * 9.0, sin(a) * rr * 1.25)
					_tube(R, g, [p, p + (p - Vector3(0, 1.70, 0.01)).normalized() * 0.03, p + (p - Vector3(0, 1.70, 0.01)).normalized() * 0.055 + Vector3(0, 0.008, 0)], hs, 0.016, 0.001, 0, 5)
			"sweep":
				for i in 7:
					var z := -0.05 - i * 0.0045
					_tube(R, g, [Vector3(-0.036 + i * 0.004, 1.775 - i * 0.002, z + 0.02), Vector3(0.0 + i * 0.004, 1.772 - i * 0.005, z - 0.03), Vector3(0.038 + i * 0.003, 1.738 - i * 0.006, z - 0.012), Vector3(0.064, 1.712 - i * 0.006, -0.05 + i * 0.002)], hs, 0.011, 0.004)
			"bun":
				g.bone = 3
				g.ball(_H(Vector3(0, 1.755, 0.105), hs), Vector3(0.042, 0.04, 0.036) * hs, 12, 8)
				_tube(R, g, [Vector3(-0.033, 1.765, 0.1), Vector3(0, 1.80, 0.112), Vector3(0.033, 1.765, 0.1), Vector3(0, 1.73, 0.112), Vector3(-0.033, 1.765, 0.1)], hs, 0.012, 0.012, 0.5)
			"topknot":
				g.bone = 3
				_tube(R, g, [Vector3(0, 1.79, 0.02), Vector3(0, 1.825, 0.03), Vector3(0, 1.85, 0.05)], hs, 0.015, 0.02)
				g.ball(_H(Vector3(0, 1.822, 0.04), hs), Vector3(0.03, 0.026, 0.03) * hs, 10, 7)
			"tail":
				_tube(R, g, [Vector3(0, 1.745, 0.095), Vector3(0, 1.74, 0.135), Vector3(0, 1.66, 0.155), Vector3(0, 1.54, 0.145), Vector3(0, 1.40, 0.15)], hs, 0.031, 0.006, 0, 9)
				_tie(g, Vector3(0, 1.744, 0.112), hs)
			"hightail":
				_tube(R, g, [Vector3(0, 1.79, 0.055), Vector3(0, 1.835, 0.095), Vector3(0, 1.79, 0.15), Vector3(0, 1.66, 0.165), Vector3(0, 1.48, 0.15), Vector3(0, 1.36, 0.155)], hs, 0.028, 0.006, 0, 9)
				_tie(g, Vector3(0, 1.803, 0.068), hs)
			"twotails":
				for s: float in [-1.0, 1.0]:
					_tube(R, g, [Vector3(s * 0.066, 1.72, 0.045), Vector3(s * 0.11, 1.715, 0.05), Vector3(s * 0.12, 1.60, 0.04), Vector3(s * 0.115, 1.48, 0.0)], hs, 0.025, 0.006, 0, 8)
					_tie(g, Vector3(s * 0.088, 1.721, 0.047), hs)
			"braid": _tube(R, g, [Vector3(0, 1.70, 0.105), Vector3(0, 1.63, 0.125), Vector3(0, 1.52, 0.115), Vector3(0, 1.38, 0.145), Vector3(0, 1.22, 0.142)], hs, 0.026, 0.012, 1.0, 8)
			"sidebraids":
				for s: float in [-1.0, 1.0]: _tube(R, g, [Vector3(s * 0.074, 1.725, -0.02), Vector3(s * 0.088, 1.65, -0.022), Vector3(s * 0.086, 1.54, -0.045), Vector3(s * 0.085, 1.44, -0.105), Vector3(s * 0.08, 1.35, -0.135)], hs, 0.013, 0.007, 0.9)
			"longbraids":
				for s: float in [-1.0, 1.0]: _tube(R, g, [Vector3(s * 0.05, 1.67, 0.085), Vector3(s * 0.075, 1.58, 0.085), Vector3(s * 0.09, 1.47, 0.09), Vector3(s * 0.095, 1.30, 0.14)], hs, 0.019, 0.009, 0.9)
			"crownbraid":
				var a := []
				for i in 13:
					var t := TAU * i / 12
					a.append(Vector3(sin(t) * 0.084, 1.742 + cos(t) * -0.012, cos(t) * 0.098 + 0.01))
				_tube(R, g, a, hs, 0.013, 0.013, 0.8)
			"rows":
				for i in 4: _tube(R, g, [Vector3(-0.045 - i * 0.008, 1.755 - i * 0.016, -0.05), Vector3(-0.066 - i * 0.004, 1.752 - i * 0.017, 0.0), Vector3(-0.052 - i * 0.004, 1.742 - i * 0.018, 0.065), Vector3(-0.03, 1.69 - i * 0.02, 0.10)], hs, 0.0075, 0.0065, 0.8, 6)
			"locks", "shortlocks":
				var dn := 1.34 if e == "locks" else 1.55
				for i in 22:
					var a := deg_to_rad(-128 + i * 256.0 / 21)
					var o := Vector3(sin(a) * 0.080, 1.735 + 0.015 * (i % 2), cos(a) * 0.096 + 0.01)
					var y := dn + 0.03 * sin(i * 2.3)
					var back := smoothstep(1.2, 0.6, absf(a))
					_tube(R, g, [o, Vector3(sin(a) * 0.094, 1.66, cos(a) * 0.108 + 0.01), Vector3(sin(a) * 0.092, lerpf(1.62, y, 0.45), cos(a) * 0.105 + 0.012), Vector3(sin(a) * (0.10 - back * 0.01), y, cos(a) * 0.118 + 0.016 * back - (0.02 if absf(a) > 1.7 else 0.0))], hs, 0.0095, 0.006, 0.25, 6)
			"fringe": _curtain(g, hs, 1.694, -118, 0.0, hc, hc)
	if loose != body and not loose.v.is_empty(): _strings(body, loose, q, hs)
const SWING := {"tail": 0, "hightail": 0, "twotails": 0, "braid": 0, "sidebraids": 1.35, "longbraids": 1.30, "locks": 1.34, "shortlocks": 1.55}  # how far down it hangs; 0 follows one line
const LINES := {"tail": [[Vector3(0, 1.745, 0.095), Vector3(0, 1.74, 0.135), Vector3(0, 1.66, 0.155), Vector3(0, 1.54, 0.145), Vector3(0, 1.40, 0.15)]],
	"hightail": [[Vector3(0, 1.79, 0.055), Vector3(0, 1.835, 0.095), Vector3(0, 1.79, 0.15), Vector3(0, 1.66, 0.165), Vector3(0, 1.48, 0.15), Vector3(0, 1.36, 0.155)]],
	"twotails": [[Vector3(-0.066, 1.72, 0.045), Vector3(-0.11, 1.715, 0.05), Vector3(-0.12, 1.60, 0.04), Vector3(-0.115, 1.48, 0.0)], [Vector3(0.066, 1.72, 0.045), Vector3(0.11, 1.715, 0.05), Vector3(0.12, 1.60, 0.04), Vector3(0.115, 1.48, 0.0)]],
	"braid": [[Vector3(0, 1.70, 0.105), Vector3(0, 1.63, 0.125), Vector3(0, 1.52, 0.115), Vector3(0, 1.38, 0.145), Vector3(0, 1.22, 0.142)]]}
static func _strings(body: Geo, loose: Geo, q: Array, hs: float) -> void:  # the hidden strings the long hair hangs on, and which string every corner follows
	var kn := PackedVector3Array()
	var line := ""
	var low: float = q[3] if q[3] > 0.0 and q[3] < 1.6 else 1.6
	for e: String in q[6]:
		if LINES.has(e): line = e
		elif SWING.has(e): low = minf(low, SWING[e])
	var gn := 6
	var cu := PackedFloat32Array()
	if line != "":
		gn = LINES[line].size()
		var fine := []  # each line in small steps, to find the nearest spot
		kn.resize(6 * gn)
		for s in gn:
			var a: Array = LINES[line][s].map(func(p: Vector3) -> Vector3: return Vector3(p.x, _hy(p.y), p.z))
			var pts := PackedVector3Array()
			for i in 26:
				var u := i / 25.0 * (a.size() - 1)
				var k := mini(int(u), a.size() - 2)
				var p := (a[k] as Vector3).cubic_interpolate(a[k + 1], a[maxi(k - 1, 0)], a[mini(k + 2, a.size() - 1)], u - k)
				pts.append(_H(p, hs) if p.y > 1.55 else p)
				if i % 5 == 0: kn[(i / 5) * gn + s] = pts[i]
			fine.append(pts)
		for p in loose.v:
			var s := 0 if gn == 1 or p.x < 0 else 1
			var best := 9.0
			var at := 0
			for i in 26:
				var d := p.distance_squared_to(fine[s][i])
				if d < best:
					best = d
					at = i
			cu.append_array([float(s) if gn == 2 else 0.5, at / 25.0, 0.0, 18.0])
	else:
		for j in 6:
			for s in 6:
				var a := deg_to_rad(-128 + s * 51.2)
				var y := lerpf(1.70, low, j / 5.0)
				a *= lerpf(1.0, 0.72, smoothstep(1.555, 1.46, y))
				var r := fall(y)
				var p := Vector3(sin(a) * r.x, y, cos(a) * r.y + 0.008)
				kn.append(_H(p, hs) if y > 1.55 else p)
		var top := _H(Vector3(0, 1.70, 0), hs).y
		for p in loose.v: cu.append_array([clampf(rad_to_deg(atan2(p.x, p.z - 0.008)) / 256.0 / lerpf(1.0, 0.72, smoothstep(1.555, 1.46, p.y)) + 0.5, 0, 1), clampf((top - p.y) / (top - low), 0, 1), 0.0, 18.0])
	body.set_meta(&"locks", {"geo": loose, "cu": cu, "kn": kn, "gn": gn, "hs": hs})
	if not body.has_meta(&"back"): body.set_meta(&"back", Drape.behind(body))
static func fall(y: float) -> Vector2:  # how wide and how deep a fall of hair is at this height
	return Vector2(lerpf(lerpf(0.0885, 0.078, smoothstep(1.62, 1.54, y)), 0.108, smoothstep(1.52, 1.42, y)), lerpf(lerpf(0.1085, 0.093, smoothstep(1.62, 1.54, y)), 0.150, smoothstep(1.52, 1.40, y)))
static func _tie(g: Geo, p: Vector3, hs: float) -> void:
	g.set_mat(33, Color(0.45, 0.12, 0.1), 0, 0.3)
	g.bone = 3
	g.ball(_H(p, hs), Vector3(0.024, 0.024, 0.014) * hs, 9, 5)
static func _curtain(g: Geo, hs: float, yb: float, arc: float, wave: float, hc: Color, tip: Color) -> void:  # a fall of hair; arc below zero hangs in front
	var front := arc < 0
	var n := 25 if absf(arc) > 160 else 15
	var rows := clampi(int((1.74 - yb) / 0.045) + 2, 3, 14)
	for side in 2:
		var base := g.v.size()
		for j in rows:
			var u := float(j) / (rows - 1)
			for i in n:
				var e := (i / float(n - 1) - 0.5)
				var a := deg_to_rad(absf(arc)) * e
				var y := lerpf(1.738, yb + 0.018 * sin(i * 2.1) * (1.0 if not front else 0.3), u)
				var rx := lerpf(0.0835, 0.0885, smoothstep(1.74, 1.68, y))
				var rz := lerpf(0.0985, 0.1085, smoothstep(1.74, 1.68, y))
				rx = lerpf(rx, 0.078, smoothstep(1.62, 1.54, y))
				rz = lerpf(rz, 0.093, smoothstep(1.62, 1.54, y))
				rx = lerpf(rx, 0.108, smoothstep(1.52, 1.42, y))
				rz = lerpf(rz, 0.150, smoothstep(1.52, 1.40, y))
				a *= lerpf(1.0, 0.60, smoothstep(1.555, 1.46, y))
				var rp := 1.0 + 0.045 * cos(i * PI) * smoothstep(0.0, 0.3, u) + wave * sin(y * 95 + i * 0.9) * smoothstep(0.1, 0.5, u)
				if u > 0.99 and not front: rp *= 0.95
				var d := Vector3(sin(a), 0, -cos(a) if front else cos(a))
				var p := Vector3(d.x * rx, y, d.z * rz + 0.008) * Vector3(rp, 1, rp)
				if front: p += d * 0.004
				if side: p -= d * 0.005
				g.set_mat(37, hc.lerp(tip, smoothstep(0.35, 0.9, u)) * (1.0 + 0.09 * cos(i * PI) + 0.04 * sin(i * 1.7)) * (0.6 if side else 1.0), 0, 0.4)
				g._vert(_H(p, hs) if y > 1.55 else p, (d if side == 0 else -d) + Vector3(cos(a) * 0.35 * cos(i * PI), 0.15, 0), Vector2(i * 0.03, y * 0.8), 3, 2, 0.0 if front else smoothstep(1.60, 1.43, y) * 0.92)
		for j in rows - 1:
			for i in n - 1:
				var q := base + j * n + i
				var f := [q, q + 1, q + n, q + 1, q + n + 1, q + n]
				if (side == 1) != front: f.reverse()
				for x: int in f: g.ix.append(x)
static func _bmask(k: int, p: Vector3, b: float) -> float:
	var x := absf(p.x)
	var lip := smoothstep(0.0285, 0.024, x) * smoothstep(1.5985, 1.6015, p.y) * smoothstep(1.6165, 1.6125, p.y) * smoothstep(-0.066, -0.076, p.z)  # moustache
	match k:
		5, 9, 16: return lip
		6: return b * smoothstep(0.024, 0.018, x) * smoothstep(1.592, 1.588, p.y)
		7: return b * smoothstep(1.582, 1.574, p.y - smoothstep(0.03, 0.05, x) * 0.2)
		8: return b * smoothstep(0.034, 0.041, x)
		10: return maxf(lip, b * smoothstep(0.026, 0.02, x))
		15: return b * smoothstep(0.009, 0.006, x) * smoothstep(1.587, 1.584, p.y)
	return maxf(b, lip)
static func _beard(R: Rig, g: Geo, h: Dictionary, P: PackedVector3Array, N: PackedVector3Array, hs: float, hc: Color, k: int) -> void:
	var T: float = {1: 0.006, 2: 0.013, 3: 0.016, 5: 0.0075, 6: 0.011, 7: 0.006, 8: 0.012, 9: 0.007, 10: 0.009, 11: 0.014, 12: 0.014, 13: 0.015, 14: 0.022, 15: 0.006, 16: 0.0075}.get(k, 0.008) * hs
	var ln: float = {2: 0.03, 3: 0.12, 6: 0.02, 10: 0.045, 11: 0.03, 12: 0.03, 13: 0.09, 14: 0.19}.get(k, 0.0) * hs
	var bc: Color = R.look.get("beardc", hc)
	g.set_mat(37, bc * 0.95, 0, 0.3)
	var th := PackedFloat32Array()
	th.resize(P.size())
	var mv := PackedVector3Array()
	mv.resize(P.size())
	for i in P.size():
		var p: Vector3 = h.P[i]
		if p.y > 1.66 or p.z > 0.02: continue
		var m := _bmask(k, p, h.bl[i])
		if m <= 0.02: continue
		th[i] = T * m * (0.9 + 0.2 * sin(p.x * 420)) * (0.55 if p.y > 1.597 else 1.0)
		if ln > 0:
			var d := smoothstep(1.592, 1.55, p.y) * smoothstep(0.012, -0.05, p.z) * exp(-pow(p.x / (0.042 if k != 10 else 0.018), 2))
			if k == 13: d *= 0.55 + 0.45 * smoothstep(0.004, 0.02, absf(p.x))
			mv[i] = Vector3(-p.x * 0.35 * d if k != 13 else p.x * 0.5 * d, -ln * d, -0.012 * d - ln * 0.12 * d)
	_shell(g, h, P, N, th, mv, R.B.jaw, func(p: Vector3, _i: int) -> float: return 0.93 + 0.14 * sin(p.x * 420))
	var jt := func(a: Array, r0: float, r1: float, wv: float) -> void:
		var pts := []
		var m2 := (a.size() - 1) * (5 if wv > 0 else 2)
		for i in m2 + 1:
			var u := float(i) / m2 * (a.size() - 1)
			var j := mini(int(u), a.size() - 2)
			var w := lerpf(r0, r1, float(i) / m2) * (1.0 + wv * (0.3 if i % 2 else -0.2))
			pts.append([_H((a[j] as Vector3).lerp(a[j + 1], u - j), hs), w * hs, w * hs, R.B.jaw])
		R._t(g, pts, 7)
	match k:
		9:
			for s: float in [-1.0, 1.0]: jt.call([Vector3(s * 0.018, 1.606, -0.092), Vector3(s * 0.036, 1.60, -0.082), Vector3(s * 0.05, 1.609, -0.077), Vector3(s * 0.051, 1.622, -0.08)], 0.0055, 0.0015, 0.0)
		16:
			for s: float in [-1.0, 1.0]: jt.call([Vector3(s * 0.018, 1.606, -0.092), Vector3(s * 0.034, 1.59, -0.085), Vector3(s * 0.036, 1.55, -0.086), Vector3(s * 0.034, 1.495, -0.09)], 0.0065, 0.002, 0.0)
		11: jt.call([Vector3(0, 1.55, -0.085), Vector3(0, 1.50, -0.105), Vector3(0, 1.43, -0.122), Vector3(0, 1.36, -0.132)], 0.017, 0.007, 1.0)
		12, 14:
			for s: float in [-1.0, 1.0]: jt.call([Vector3(s * 0.022, 1.555, -0.08), Vector3(s * 0.034, 1.50, -0.105), Vector3(s * 0.038, 1.43, -0.128), Vector3(s * 0.036, 1.385, -0.135)], 0.013, 0.006, 1.0)
	if k in [11, 12, 14]:
		g.set_mat(31, Color.WHITE, 0, 0.3)
		g.bone = R.B.jaw
		for s: float in ([0.0] if k == 11 else [-1.0, 1.0]): g.ball(_H(Vector3(s * 0.0365, 1.368 if k == 11 else 1.40, -0.131), hs), Vector3(0.0115, 0.009, 0.0115) * hs, 8, 5)
static func _jewel(R: Rig, g: Geo, hs: float, k: float) -> void:
	var j: int = R.look.get("jewel", 0)
	if j == 0: return
	var gold := func() -> void: g.set_mat(31, Color(1.05, 0.98, 0.85), 0.05, 0.3)
	g.bone = 3
	match j:
		1:
			gold.call()
			for s: float in [-1.0, 1.0]:
				var a := []
				for i in 9: a.append([_H(Vector3(s * 0.081, 1.617 + cos(TAU * i / 8) * 0.011, -0.003 + sin(TAU * i / 8) * 0.011), hs), 0.0016, 0.0016, 3])
				R._t(g, a, 5)
		2:
			g.set_mat(51, Color(0.8, 0.12, 0.2), 0.25)
			for s: float in [-1.0, 1.0]: g.ball(_H(Vector3(s * 0.0825, 1.628, -0.002), hs), Vector3.ONE * 0.0042 * hs, 7, 5)
		3, 13:
			for s: float in [-1.0, 1.0]:
				if j == 3: gold.call()
				else: g.set_mat(34, Color.WHITE, 0, 0.3)
				R._t(g, [[_H(Vector3(s * 0.082, 1.627, -0.002), hs), 0.0014, 0.0014, 3], [_H(Vector3(s * 0.084, 1.602, -0.002), hs), 0.0045, 0.0045, 3], [_H(Vector3(s * 0.084, 1.58, -0.002), hs), 0.001, 0.001, 3]], 7)
		4:
			gold.call()
			var a := []
			for i in 8: a.append([_H(Vector3(0.0105 + cos(TAU * i / 8) * 0.0055, 1.6285 + sin(TAU * i / 8) * 0.0055, -0.103), hs), 0.0011, 0.0011, 3])
			R._t(g, a, 5)
		5, 6, 7, 15:
			g.bone = 2
			if j == 6:
				g.set_mat(30, Color(1.2, 1.2, 1.25), 0, 0.3)
				R._t(g, [[Vector3(0, 1.483, 0.006), 0.088 * k, 0.084 * k, 2], [Vector3(0, 1.496, 0.006), 0.084 * k, 0.081 * k, 2]], 16, false)
				for s: float in [-1.0, 1.0]: g.ball(Vector3(s * 0.018, 1.484, -0.079 * k), Vector3.ONE * 0.011, 8, 6)
			else:
				for i in 26:
					var a := (i / 25.0 - 0.5) * 3.9
					var dn := 1.492 - 0.075 * cos(a * 0.8) * maxf(0.0, cos(a * 0.5))
					var p := Vector3(sin(a) * 0.092 * k, dn, -cos(a) * 0.104 * k - 0.028 * maxf(0.0, cos(a)))
					if j == 5: gold.call()
					elif j == 15: g.set_mat(51, Color(0.95, 0.93, 0.9), 0.12)
					else: g.set_mat(51, [Color(0.15, 0.4, 0.5), Color(0.6, 0.2, 0.12), Color(0.85, 0.75, 0.5)][i % 3])
					g.ball(p, Vector3.ONE * (0.0045 if j == 5 else 0.0065), 6, 4)
				if j == 5:
					g.set_mat(51, Color(0.15, 0.6, 0.35), 0.3)
					g.ball(Vector3(0, 1.405, -0.136 * k), Vector3(0.011, 0.015, 0.007), 8, 6)
		8, 9:
			if j == 8: gold.call()
			else: g.set_mat(33, Color(0.42, 0.26, 0.16), 0, 0.3)
			var up := 0.012 if j == 9 else 0.007
			R._t(g, [[_H(Vector3(0, 1.728 - up, 0.008), hs), 0.0875 * hs, 0.1055 * hs, 3], [_H(Vector3(0, 1.728 + up, 0.008), hs), 0.0865 * hs, 0.1045 * hs, 3]], 20, false)
			if j == 8:
				g.set_mat(51, Color(0.2, 0.35, 0.9), 0.35)
				g.ball(_H(Vector3(0, 1.73, -0.099), hs), Vector3(0.008, 0.011, 0.006) * hs, 8, 6)
		10:
			for i in 18:
				var a := TAU * i / 18
				g.set_mat(51, [Color(0.95, 0.9, 0.95), Color(0.85, 0.35, 0.5), Color(0.95, 0.8, 0.3), Color(0.55, 0.45, 0.85)][i % 4])
				g.ball(_H(Vector3(sin(a) * 0.09, 1.742 + 0.004 * (i % 2), cos(a) * 0.108 + 0.008), hs), Vector3(0.013, 0.010, 0.013) * hs, 6, 4)
				g.set_mat(37, Color(0.25, 0.45, 0.2), 0, 0.3)
				g.ball(_H(Vector3(sin(a + 0.17) * 0.09, 1.734, cos(a + 0.17) * 0.108 + 0.008), hs), Vector3(0.011, 0.006, 0.011) * hs, 5, 4)
		11:
			g.set_mat(33, Color(0.12, 0.1, 0.1), 0, 0.3)
			g.ball(_H(Vector3(0.0325, 1.664, -0.0795), hs), Vector3(0.0205, 0.018, 0.0115) * hs, 10, 7)
			_tube(R, g, [Vector3(0.016, 1.674, -0.09), Vector3(-0.03, 1.706, -0.082), Vector3(-0.076, 1.715, -0.02), Vector3(-0.07, 1.705, 0.05), Vector3(0, 1.69, 0.108), Vector3(0.075, 1.68, 0.04), Vector3(0.077, 1.67, -0.02), Vector3(0.048, 1.665, -0.075)], hs, 0.0032, 0.0032)
		12:
			gold.call()
			for s: float in [-1.0, 1.0]:
				var a := []
				for i in 13: a.append([_H(Vector3(s * 0.0325 + cos(TAU * i / 12) * 0.0185, 1.661 + sin(TAU * i / 12) * 0.0165, -0.097 + absf(cos(TAU * i / 12)) * 0.002), hs), 0.0013, 0.0013, 3])
				R._t(g, a, 5)
				_tube(R, g, [Vector3(s * 0.051, 1.664, -0.095), Vector3(s * 0.072, 1.668, -0.05), Vector3(s * 0.08, 1.672, 0.0)], hs, 0.0013, 0.0013)
			_tube(R, g, [Vector3(-0.014, 1.664, -0.0985), Vector3(0, 1.668, -0.104), Vector3(0.014, 1.664, -0.0985)], hs, 0.0013, 0.0013)
		14:
			g.set_mat(45, Color(0.6, 0.1, 0.1), 0, 0.5)
			R._t(g, [[Vector3(0, 1.465, 0.006), 0.108 * k, 0.1 * k, 2], [Vector3(0, 1.495, 0.004), 0.098 * k, 0.096 * k, 2], [Vector3(0, 1.525, 0.004), 0.08 * k, 0.08 * k, 2]], 14, false)
			R._t(g, [[Vector3(0.045, 1.48, -0.085 * k), 0.03, 0.015, 2], [Vector3(0.055, 1.36, -0.125 * k), 0.034, 0.01, 2], [Vector3(0.055, 1.25, -0.128 * k), 0.038, 0.006, 2]], 8)
static func _hat(R: Rig, g: Geo, hd: Array, hs: float) -> void:
	var l := R.look
	if hd[3] != "":
		g.set_mat(hd[0], hd[1], 0, 0.5)
		var H := func(x: float, y: float, z: float) -> Vector3: return _H(Vector3(x, y, z), hs)
		if hd[2]:
			R._t(g, [[H.call(0, 1.578, 0.006), 0.088 * hs, 0.104 * hs, 3], [H.call(0, 1.62, 0.006), 0.0925 * hs, 0.111 * hs, 3], [H.call(0, 1.70, 0.008), 0.0935 * hs, 0.1135 * hs, 3], [H.call(0, 1.755, 0.010), 0.083 * hs, 0.101 * hs, 3], [H.call(0, 1.80, 0.012), 0.057 * hs, 0.07 * hs, 3], [H.call(0, 1.828, 0.012), 0.018 * hs, 0.022 * hs, 3]], 18, false)
			g.set_mat(51, Color(0.02, 0.02, 0.02))
			for s: float in [-1.0, 1.0]: g.box(H.call(s * 0.031, 1.665, -0.099), Vector3(0.042, 0.013, 0.012) * hs, Basis(Vector3.UP, s * -0.33), true)
			for i in 5:
				for s: float in [-1.0, 1.0]: g.box(H.call(s * 0.026, 1.63 - i * 0.0095, -0.1015), Vector3(0.02, 0.0035, 0.01) * hs, Basis(Vector3.UP, s * -0.25), true)
			g.set_mat(hd[0], hd[1] * 1.15, 0, 0.5)
			g.box(H.call(0, 1.64, -0.1075), Vector3(0.012, 0.115, 0.012) * hs, Basis.IDENTITY, true)
			_tube(R, g, [Vector3(0, 1.70, -0.108), Vector3(0, 1.79, -0.072), Vector3(0, 1.838, 0.012), Vector3(0, 1.79, 0.094), Vector3(0, 1.68, 0.124)], hs, 0.009, 0.007)
			g.set_mat(31, Color(0.9, 0.85, 0.7), 0, 0.3)
			R._t(g, [[H.call(0, 1.693, 0.008), 0.0965 * hs, 0.1165 * hs, 3], [H.call(0, 1.707, 0.008), 0.0955 * hs, 0.1155 * hs, 3]], 18, false)
			g.set_mat(hd[0], hd[1] * 0.8, 0, 0.5)
			R._t(g, [[Vector3(0, 1.49, 0.02), 0.115, 0.115, 2, 3, 0.5], [H.call(0, 1.60, 0.01), 0.089 * hs, 0.105 * hs, 3]], 18, false)
		else:  # a hood
			for side in 2:
				g.tint = Color(hd[1]) * (0.4 if side else 1.0)
				var base := g.v.size()
				var n := 19
				var ys := [[1.445, 0.150, 0.125, 0.012, 200.0], [1.50, 0.108, 0.110, 0.022, 262.0], [1.57, 0.096, 0.112, 0.014, 268.0], [1.66, 0.099, 0.122, 0.008, 262.0], [1.735, 0.094, 0.118, 0.012, 266.0], [1.79, 0.066, 0.088, 0.016, 300.0], [1.825, 0.02, 0.05, 0.03, 340.0]]
				for r: Array in ys:
					for i in n:
						var a := deg_to_rad(r[4]) * (i / float(n - 1) - 0.5)
						var d := Vector3(sin(a), 0.15, cos(a)).normalized()
						var p := Vector3(sin(a) * r[1], r[0], cos(a) * r[2] + r[3])
						if side: p -= d * 0.004
						g._vert(_H(p, hs) if r[0] > 1.52 else p, -d if side else d, Vector2(i * 0.03, -r[0]) / g.ts, 3, 2, smoothstep(1.59, 1.46, r[0]))
				for j in ys.size() - 1:
					for i in n - 1:
						var q := base + j * n + i
						var f := [q, q + 1, q + n, q + 1, q + n + 1, q + n]
						if side: f.reverse()
						for x: int in f: g.ix.append(x)
		if hd[2] and hd[3] in ["Dwarven", "Obsidian", "Dragonbone", "Dragonscale"]:
			g.set_mat(34, Color(0.8, 0.75, 0.65), 0, 0.3)
			for s: float in [-1.0, 1.0]: _tube(R, g, [Vector3(s * 0.08, 1.745, 0), Vector3(s * 0.135, 1.775, -0.01), Vector3(s * 0.155, 1.84, -0.03), Vector3(s * 0.15, 1.92, -0.045)], hs, 0.02, 0.002)
	if l.get("crown", false):
		g.set_mat(31, Color.WHITE, 0.2, 0.3)
		R._t(g, [[_H(Vector3(0, 1.735, 0.008), hs), 0.0925 * hs, 0.111 * hs, 3], [_H(Vector3(0, 1.772, 0.008), hs), 0.0965 * hs, 0.115 * hs, 3]], 20, false)
		for i in 10:
			var a := i * TAU / 10
			R._t(g, [[_H(Vector3(cos(a) * 0.0945, 1.765, sin(a) * 0.113 + 0.008), hs), 0.014, 0.012, 3], [_H(Vector3(cos(a) * 0.104, 1.83 + 0.012 * (i % 2), sin(a) * 0.122 + 0.008), hs), 0.002, 0.002, 3]], 5)
			g.ball(_H(Vector3(cos(a) * 0.104, 1.832 + 0.012 * (i % 2), sin(a) * 0.122 + 0.008), hs), Vector3.ONE * 0.0055, 6, 4)
static func _extras(R: Rig, g: Geo, k: float, L: int, sc: Color, gl: float) -> void:
	var l := R.look

	if l.get("rocks", 0) > 0:
		for i in 14:
			var a := i * 2.4
			g.bone = [2, 4, 7, 3, 5, 8, 1][i % 7]
			g.set_mat(l.rocks, Color(1, 1, 1), gl, 0.8)
			g.box(R.rest[g.bone] + Vector3(cos(a) * 0.07, -0.04, sin(a) * 0.08), Vector3(0.16, 0.15, 0.16) * k, Basis(Vector3(cos(a), 1, 0).normalized(), i))
