class_name UI extends CanvasLayer
# Everything on screen: HUD, menus, dialogue, shops, crafting. Built in code so it can be read in one place.
signal lp_done(ok: bool)
const INK := Color(0.2, 0.13, 0.07)
const CREAM := Color(0.92, 0.86, 0.72)
const GOLD := Color(0.86, 0.68, 0.34)
const DIM := Color(0.66, 0.6, 0.5)
static var fonts := {}
static var box := {}
var open_win := false
var talking: Mob = null
var boss: Mob = null
var hurt := 0.0
var flash_sp := 0.0
var flash_mp := 0.0
var hud: Hud
var root := Control.new()
var win: Control = null
var stage: Stage = null
var shade := ColorRect.new()  # darkens the title pictures while one gives way to the next
var hot_stage: Stage = null
static var blank: ImageTexture = null
var fader := ColorRect.new()
var load_box := Control.new()
var load_txt := Label.new()
var toasts: Array = []
var banners: Array = []
var ban_t := 0.0
var sub := ["", "", 0.0]
var barks: Array = []
var tab := "inv"
var kind := "All"
var sel := {}
var picks := {}
var q_sel := ""
var closable := true
var map_c := Vector2.ZERO
var map_z := 0.0
var map_turn := 0.0
var on_close := Callable()
var lp := {}
var err := ""
var again := Callable()  # the online screen to show again with a message on it
var soc := "acts"
var chat_ms := 0
var online_new := false

static func font(bold: bool) -> Font:
	if not fonts.has(bold):
		var f := SystemFont.new()
		f.font_names = PackedStringArray(["Palatino Linotype", "Book Antiqua", "Georgia", "serif"])
		f.font_weight = 700 if bold else 400
		fonts[bold] = f
	return fonts[bold]

static func paper(base: Color, edge: Color, seed_: int) -> StyleBoxTexture:
	var im := Image.create(96, 96, false, Image.FORMAT_RGBA8)
	var n := FastNoiseLite.new()
	n.seed = seed_
	n.frequency = 0.09
	for y in 96:
		for x in 96:
			var e := mini(mini(x, y), mini(95 - x, 95 - y))
			var c := base * (0.93 + n.get_noise_2d(x, y) * 0.16 + G.h1(x * 97 + y, seed_) * 0.05)
			if e < 2: c = edge * 0.45
			elif e < 4: c = edge * (1.1 if x + y < 96 else 0.75)
			elif e == 4: c = edge * 0.35
			elif e < 14: c = c.darkened((14 - e) * 0.022)
			c.a = base.a if e > 4 else 1.0
			im.set_pixel(x, y, c)
	var s := StyleBoxTexture.new()
	s.texture = ImageTexture.create_from_image(im)
	s.set_texture_margin_all(16)
	s.set_content_margin_all(18)
	return s

static func plank(base: Color, edge: Color, seed_: int, m := 7) -> StyleBoxTexture:  # a carved strip of wood with a raised rim
	var im := Image.create(96, 40, false, Image.FORMAT_RGBA8)
	var n := FastNoiseLite.new()
	n.seed = seed_
	n.frequency = 0.05
	for y in 40:
		for x in 96:
			var e := mini(mini(x, y), mini(95 - x, 39 - y))
			var c := base * (0.86 + n.get_noise_2d(x * 0.35, y * 5.0) * 0.4 + 0.18 * (1.0 - y / 39.0))
			if e == 0: c = Color(0.03, 0.02, 0.015)
			elif e <= 2: c = edge * (1.25 if y <= 2 or x <= 2 else 0.6)
			elif e == 3: c = base * 0.4
			c.a = base.a
			im.set_pixel(x, y, c)
	var s := StyleBoxTexture.new()
	s.texture = ImageTexture.create_from_image(im)
	s.set_texture_margin_all(6)
	s.content_margin_left = m + 5
	s.content_margin_right = m + 5
	s.content_margin_top = m * 0.6
	s.content_margin_bottom = m * 0.6
	return s

static func flat(c: Color, b := Color.TRANSPARENT, m := 8) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.border_color = b
	s.set_border_width_all(1 if b.a > 0 else 0)
	s.content_margin_left = m + 4
	s.content_margin_right = m + 4
	s.content_margin_top = m * 0.5
	s.content_margin_bottom = m * 0.5
	return s

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	layer = 5
	box.leather = paper(Color(0.13, 0.095, 0.07, 0.97), GOLD, 3)
	box.paper = paper(Color(0.83, 0.74, 0.55), Color(0.5, 0.36, 0.18), 8)
	box.note = flat(Color(0.42, 0.25, 0.08, 0.10), Color(0.3, 0.17, 0.07, 0.8), 14)
	var t := Theme.new()
	t.default_font = font(false)
	t.default_font_size = 19
	t.set_color("font_color", "Label", CREAM)
	t.set_stylebox("normal", "Button", plank(Color(0.24, 0.165, 0.11), Color(0.36, 0.26, 0.15), 1))
	t.set_stylebox("hover", "Button", plank(Color(0.42, 0.28, 0.15), GOLD, 1))
	t.set_stylebox("pressed", "Button", plank(Color(0.5, 0.33, 0.14), GOLD, 1))
	t.set_stylebox("hover_pressed", "Button", plank(Color(0.56, 0.38, 0.17), GOLD, 1))
	t.set_stylebox("disabled", "Button", plank(Color(0.13, 0.105, 0.085), Color(0.2, 0.16, 0.11), 1))
	var es := StyleBoxEmpty.new()
	es.set_content_margin_all(18)
	box.solid = es
	blank = ImageTexture.create_from_image(Image.create(34, 30, false, Image.FORMAT_RGBA8))
	t.set_stylebox("focus", "Button", flat(Color(1, 1, 1, 0.0), GOLD))
	t.set_color("font_color", "Button", CREAM)
	t.set_color("font_hover_color", "Button", Color(1, 0.95, 0.8))
	t.set_color("font_disabled_color", "Button", Color(0.45, 0.4, 0.34))
	t.set_stylebox("normal", "LineEdit", flat(Color(0.07, 0.05, 0.04), GOLD))
	t.set_color("font_color", "LineEdit", CREAM)
	t.set_stylebox("panel", "PanelContainer", box.leather)
	t.set_color("default_color", "RichTextLabel", CREAM)
	t.set_font("bold_font", "RichTextLabel", font(true))
	t.set_font_size("normal_font_size", "RichTextLabel", 19)
	t.set_font_size("bold_font_size", "RichTextLabel", 19)
	t.set_stylebox("slider", "HSlider", flat(Color(0.08, 0.06, 0.05), Color(0.4, 0.3, 0.18), 4))
	t.set_stylebox("grabber_area", "HSlider", flat(Color(0.55, 0.4, 0.2), Color.TRANSPARENT, 4))
	t.set_stylebox("grabber_area_highlight", "HSlider", flat(Color(0.7, 0.52, 0.26), Color.TRANSPARENT, 4))
	root.theme = t
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	shade.color = Color(0, 0, 0, 0)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(shade)
	hud = Hud.new()
	hud.ui = self
	hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.visible = false
	root.add_child(hud)
	fader.color = Color(0, 0, 0, 0)
	fader.set_anchors_preset(Control.PRESET_FULL_RECT)
	fader.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fader)
	load_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	load_box.theme = t
	load_box.visible = false
	add_child(load_box)
	var bg := ColorRect.new()
	bg.color = Color(0.045, 0.035, 0.03)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	load_box.add_child(bg)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 18)
	load_box.add_child(v)
	v.add_child(label("DRAKVARN", 72, GOLD, true, true))
	load_txt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	load_txt.add_theme_font_size_override("font_size", 22)
	v.add_child(load_txt)

# ---------- small builders ----------
var book := false  # the notebook is out: only Escape and the pack do that, and all that is opened from in there
var inky := false  # what is written now goes on a page of old paper
var on_page := ""
func ink(c: Color) -> Color:  # the same meaning, as ink on paper
	if not inky or c.a < 0.05 or c.v < 0.42: return c
	if c.s < 0.3: return INK if c.v > 0.75 else Color(0.37, 0.27, 0.17)
	if c.h > 0.06 and c.h < 0.17: return Color(0.45, 0.13, 0.05) if c.s > 0.45 else Color(0.33, 0.2, 0.08)
	return Color.from_hsv(c.h, maxf(c.s, 0.85), 0.42 if c.h < 0.25 or c.h > 0.6 else 0.34, c.a)
static var hexes: RegEx = null
func label(t: String, size := 19, c := CREAM, bold := false, mid := false, wrap := false) -> Label:
	c = ink(c)
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", c)
	if bold: l.add_theme_font_override("font", font(true))
	if mid: l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if wrap: l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

func btn(t: String, f: Callable, on := true, c := CREAM, left := false) -> Button:
	var b := Button.new()
	b.text = t
	b.disabled = not on
	b.add_theme_color_override("font_color", c)
	if left: b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.set_meta("col", c)
	b.pressed.connect(func() -> void:
		G.sfx("click", Vector3.INF, -9)
		f.call())
	b.ready.connect(func() -> void: _carve(b))
	return b

func _carve(b: Button) -> void:  # buttons that stay put become solid signs; those in long lists stay flat
	if stage == null or b.has_meta("flat"):
		return
	var p: Node = b.get_parent()
	while p and p != win:
		if p is ScrollContainer and b.alignment == HORIZONTAL_ALIGNMENT_LEFT and b.get_parent() is VBoxContainer: b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		p = p.get_parent()
	if p != win or win == null:
		return
	for s: String in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		var e := StyleBoxEmpty.new()
		e.set_content_margin_all(6)
		e.content_margin_left = 24
		e.content_margin_right = 24 if not b.custom_minimum_size.x < 60 or b.text.length() > 2 else 6
		b.add_theme_stylebox_override(s, e)
	for s: String in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color", "font_disabled_color"]:
		b.add_theme_color_override(s, Color(0, 0, 0, 0))
	b.custom_minimum_size.y = maxf(b.custom_minimum_size.y, 40) if not b.get_parent() is HFlowContainer else b.custom_minimum_size.y
	if book and not b.has_meta("rim") and b.get_parent() is VBoxContainer and not b.size_flags_horizontal & Control.SIZE_EXPAND:  # a sign ends where its words end
		if font(true).get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.get_theme_font_size("font_size")).x < 470:
			b.autowrap_mode = TextServer.AUTOWRAP_OFF
			b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN if b.alignment == HORIZONTAL_ALIGNMENT_LEFT else Control.SIZE_SHRINK_CENTER
	stage.sign_(b)

func ibtn(i: Dictionary, t: String, f: Callable, on := true, c := CREAM) -> Button:  # a line in a list, with the thing itself turning beside its name
	var b := btn(t, f, on, c, true)
	b.icon = blank
	b.custom_minimum_size.y = 42
	for s: String in ["normal", "hover", "pressed", "disabled"]:
		var st: StyleBoxTexture = root.theme.get_stylebox(s, "Button").duplicate()
		st.expand_margin_left = -46
		b.add_theme_stylebox_override(s, st)
	if stage: b.ready.connect(func() -> void: stage.pic(b, i, 36, "left"))
	return b

func rich(t: String, c := CREAM) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	if inky:
		if hexes == null: hexes = RegEx.create_from_string("color=(#[0-9a-fA-F]{6,8})")
		for m: RegExMatch in hexes.search_all(t): t = t.replace(m.get_string(1), "#" + ink(Color(m.get_string(1))).to_html(false))
	r.text = t
	r.add_theme_color_override("default_color", ink(c))
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

func vbox(sep := 8) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	return v

func hbox(sep := 10) -> HBoxContainer:
	var v := HBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	return v

func scroll(child: Control) -> ScrollContainer:
	var s := ScrollContainer.new()
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	child.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.add_child(child)
	return s

func hexc(c: Color) -> String:
	return "#" + c.to_html(false)

func window(size: Vector2, title := "", pause := true, style := "leather", can_close := true, pos := Vector2.INF) -> VBoxContainer:
	var page := title + tab if title != "" else tab
	var turn := book and open_win and stage != null and on_page != "" and on_page != page
	if turn: _turn_page(rank(page) < rank(on_page))
	if win:
		win.queue_free()
		root.remove_child(win)
	win = Control.new()
	win.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(win)
	var sc := root.size
	var col := size.x
	var halves := book and (split or col <= 700)
	split = false
	if book: size = BOOK

	size = Vector2(minf(size.x, sc.x - 24), minf(size.y, sc.y - 24))
	var p := PanelContainer.new()
	if stage == null and G.world and G.world.is_node_ready():
		stage = Stage.new()
		stage.set_anchors_preset(Control.PRESET_FULL_RECT)
		root.add_child(stage)
		root.move_child(stage, win.get_index())
		stage.size = root.size
	inky = stage != null and book
	if stage:
		stage.clear()
		_blur(Rect2(((sc - size) * 0.5 if pos == Vector2.INF else pos), size), style)
	p.add_theme_stylebox_override("panel", box[style] if stage == null else box.solid)
	p.custom_minimum_size = size
	p.position = (sc - size) * 0.5 if pos == Vector2.INF else pos
	p.size = size
	win.add_child(p)
	if stage:
		if book:
			win.size = sc
			hold_book()
			stage.sketch = 0.85 if col < 500 else 0.0 if tab == "map" and title == "" else 0.5 if halves else 0.24
		else: stage.zoom = 1.0
		stage.panel(Rect2(p.position, size), style, pos == Vector2.INF, book)
		stage.on(true)
		if not open_win:
			if not book:
				win.modulate.a = 0.0
				var tw := win.create_tween()
				tw.tween_interval(0.12)
				tw.tween_property(win, "modulate:a", 1.0, 0.18)
		elif turn: G.sfx("page", Vector3.INF, -10)
		var th := Theme.new()
		if inky:
			th.set_color("font_color", "Label", INK)
			th.set_color("default_color", "RichTextLabel", INK)
		win.theme = th
	on_page = title + tab if title != "" else tab
	var v := vbox()
	p.add_child(v)
	if book and stage:  # what is written shows as the cover opens, never outside the book
		win.remove_child(p)
		veil = Control.new()
		veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
		win.add_child(veil)
		veil.add_child(p)
		veil_p = p.position
		_veil()
	left = v
	if halves and stage:  # the heading on the left page, the choices on the right one
		var two := spread(v)
		left = two[0]
		v = two[1]
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		if title != "": left.add_child(label(title, 38, GOLD, true, true))
	elif title != "":
		v.add_child(label(title, 30, GOLD if style == "leather" or book else INK, true, true))
	if not open_win: G.sfx("page", Vector3.INF, -8)
	open_win = true
	closable = can_close
	get_tree().paused = pause and G.game.playing and not G.on
	G.hold_mouse(false)
	return v

var haze: ColorRect = null
func _blur(r: Rect2, style: String) -> void:  # the living world, out of focus, behind every page
	if haze == null:
		haze = ColorRect.new()
		haze.set_anchors_preset(Control.PRESET_FULL_RECT)
		haze.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var s := Shader.new()
		s.code = """shader_type canvas_item;
uniform sampler2D scr : hint_screen_texture, filter_linear_mipmap, repeat_disable; uniform vec4 page; uniform vec2 full; uniform float k = 0.0; uniform float glass = 1.0;
void fragment(){
	vec3 c=vec3(0.0); float n=0.0; vec2 a=vec2(full.y/full.x,1.0)*0.016*k;
	for(int i=0;i<20;i++){ float f=float(i)+0.5; float r=sqrt(f/20.0); float t=f*2.39996; c+=textureLod(scr,SCREEN_UV+vec2(cos(t),sin(t))*r*a,3.2*k).rgb; n+=1.0; }
	c/=n; vec2 p=UV*full; vec2 q=abs(p-(page.xy+page.zw*0.5))-page.zw*0.5; float d=max(q.x,q.y);
	float v=length(UV-0.5); c*=mix(1.0,0.78-0.35*v,k);
	c=mix(c,c*0.22+vec3(0.012,0.016,0.028),step(d,0.0)*glass*k);
	c*=1.0-0.45*smoothstep(46.0,0.0,d)*step(0.0,d)*k*glass;

	COLOR=vec4(c,1.0); }"""
		var m := ShaderMaterial.new()
		m.shader = s
		haze.material = m
		root.add_child(haze)
		haze.visible = false
	root.move_child(haze, stage.get_index() if haze.get_index() > stage.get_index() else maxi(stage.get_index() - 1, 0))
	var on := style != "none"
	var m := haze.material as ShaderMaterial
	m.set_shader_parameter("page", Vector4(r.position.x, r.position.y, r.size.x, r.size.y))
	m.set_shader_parameter("full", root.size)
	m.set_shader_parameter("glass", 0.0 if book else 1.0 if style == "leather" else 0.35)
	if on and not haze.visible:
		var tw := haze.create_tween()
		tw.tween_method(func(x: float) -> void: m.set_shader_parameter("k", x), 0.0, 1.0, 0.28)
	haze.visible = on

func close() -> void:
	book = false
	on_page = ""
	if turner:
		if turn_tw: turn_tw.kill()
		turner.visible = false
		_letgo()
	if haze: haze.visible = false
	if win:
		win.queue_free()
		root.remove_child(win)
		win = null
	if stage:
		stage.clear()
		stage.board_key = ""
		stage.on(false)
	open_win = false
	if stage: stage.swing = true
	_unface()
	if talking or not G.game.playing: G.voice.hush()
	talking = null
	get_tree().paused = false
	if is_instance_valid(G.player):
		G.player.kneel = false
		G.player.rig.reach = []
	if hoard:
		hoard.call([])
		hoard = null
	if not lp.is_empty():
		lp = {}
		lp_done.emit(false)
	if on_close.is_valid():
		var f := on_close
		on_close = Callable()
		f.call()
	if G.game.playing: G.hold_mouse(true)

func loading(on: bool, t := "") -> void:
	load_box.visible = on
	load_txt.text = t

func fade(on: bool) -> void:
	var t := create_tween()
	t.tween_property(fader, "color:a", 1.0 if on else 0.0, 0.28)
	await t.finished

# ---------- messages ----------
func toast(t: String, c := CREAM) -> void:
	for x: Array in toasts:
		if x[0] == t:
			x[2] = 4.0
			return
	toasts.append([t, c, 4.0])
	if toasts.size() > 7: toasts.pop_front()

func subtitle(n: String, t: String) -> void:
	sub = [n, t, 3.0 + t.length() * 0.05]

func bark(m: Actor, t: String) -> void:
	barks = barks.filter(func(b: Array) -> bool: return is_instance_valid(b[0]) and b[0] != m)
	barks.append([m, t, 3.5])
	if m is Mob and G.player and m.global_position.distance_to(G.player.global_position) < 16: G.voice.say(m, t, true)

func banner(a: String, b: String) -> void:
	banners.append([a, b])
	if banners.size() > 2: banners.pop_front()

func _process(dt: float) -> void:
	for x: Array in toasts: x[2] -= dt
	toasts = toasts.filter(func(x: Array) -> bool: return x[2] > 0)
	for x: Array in barks: x[2] -= dt
	barks = barks.filter(func(x: Array) -> bool: return x[2] > 0 and is_instance_valid(x[0]))
	sub[2] -= dt
	hurt = maxf(0, hurt - dt * 1.4)
	flash_sp -= dt
	flash_mp -= dt
	if banners.size() > 0:
		ban_t += dt
		if ban_t > (4.2 if banners.size() < 2 else 2.4):
			ban_t = 0
			banners.pop_front()
	_veil()
	if not lp.is_empty(): _lock_tick(dt)
	hud.queue_redraw()
	if not G.game or not G.game.playing or G.game.loading: return
	var hit := func(a: String) -> bool: return Input.is_action_just_pressed(a)
	if open_win:
		if closable and (hit.call("pause") or (hit.call("inv") and tab != "" and lp.is_empty())): close()
		return
	if G.player.dead: return
	if hit.call("pause"): pause_menu()
	elif hit.call("inv"): open_tab("inv")
	elif hit.call("magic"): open_tab("magic")
	elif hit.call("skills"): open_tab("skills")
	elif hit.call("map"): open_tab("map")
	elif hit.call("journal"): open_tab("journal")
	elif hit.call("party"): open_tab("char")
	elif hit.call("wait"): sleep(true)
	elif hit.call("hoard"): Hoard.go()
	elif G.on and hit.call("social"): open_tab("social")
	elif G.on and hit.call("chat") and Time.get_ticks_msec() - chat_ms > 250: chat()
	elif hit.call("qsave"):
		if G.game.save("quick"): toast("Game saved")
	elif hit.call("qload") and not G.on: G.game.load_game("quick")

func _input(e: InputEvent) -> void:
	if not lp.is_empty() and (e.is_action_pressed("interact") or e.is_action_pressed("jump") or e.is_action_pressed("attack")):
		_lock_hit()
		get_viewport().set_input_as_handled()
	elif open_win and tab == "inv" and e is InputEventKey and e.pressed and not sel.is_empty() and G.game.playing:
		var n: int = e.physical_keycode - KEY_1
		if n >= 0 and n < 8: assign(n, ("it:" + String(sel.id)) if sel.has("id") else ("eq:%d" % sel.uid))
	elif open_win and tab == "magic" and e is InputEventKey and e.pressed and q_sel != "" and G.game.playing:
		var n: int = e.physical_keycode - KEY_1
		if n >= 0 and n < 8: assign(n, "sp:" + q_sel)

func assign(i: int, v: String) -> void:
	for k in 8:
		if G.s.hot[k] == v: G.s.hot[k] = ""
	G.s.hot[i] = v
	toast("Set to slot %d" % (i + 1))
	G.sfx("click", Vector3.INF, -8)

# ---------- main menu ----------
func main_menu() -> void:
	book = false
	tab = ""
	var h := root.size.y
	var v := window(Vector2(440, minf(h - 24, 820)), "", false, "none", false, Vector2(110, maxf(12, (h - 820) * 0.5)))
	v.add_theme_constant_override("separation", 9)
	var gap := Control.new()
	gap.custom_minimum_size.y = 262
	v.add_child(gap)
	if stage: stage.title(Vector2(330, maxf(12, (h - 820) * 0.5) + 92))
	v.add_child(label("The Walking Mountain", 21, Color(1, 0.9, 0.7), true, true))
	var last := ""
	var best := ""
	for s: String in ["auto", "quick", "slot1", "slot2", "slot3"]:
		var p: Dictionary = G.game.peek(s)
		if not p.is_empty() and String(p.get("stamp", "")) > best:
			best = p.stamp
			last = s
	if last != "": v.add_child(btn("Continue", func() -> void: G.game.load_game(last)))
	v.add_child(btn("New Game", func() -> void:
		online_new = false
		err = ""
		create()))
	v.add_child(btn("Load Game", func() -> void: slots(false, main_menu), last != ""))
	v.add_child(btn("Play Online", func() -> void:
		err = ""
		join_menu()))
	v.add_child(btn("Settings", func() -> void: settings(main_menu)))
	v.add_child(btn("How to Play", func() -> void: help(main_menu)))
	v.add_child(btn("Quit", func() -> void: get_tree().quit()))
	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sp)
	v.add_child(label("Version " + G.game.VERSION + "  ·  alone or online", 15, CREAM, false, true))

func pause_menu() -> void:
	book = true
	tab = "pause"
	if G.on:
		var w := window(Vector2(400, 480), G.net.srv_name)
		w.add_theme_constant_override("separation", 12)
		w.add_child(label("The world does not stop while this is open.", 16, DIM, false, true))
		w.add_child(btn("Resume", close))
		w.add_child(btn("Players, party, guild, market", func() -> void: open_tab("social")))
		w.add_child(btn("Settings", func() -> void: settings(pause_menu)))
		w.add_child(btn("How to Play", func() -> void: help(pause_menu)))
		w.add_child(btn("I am stuck: move me to the last town", func() -> void:
			close()
			if G.game.in_fight(): toast("Not while enemies are near.")
			else: G.game.recall()))
		w.add_child(btn("Leave the world", func() -> void:
			close()
			G.net.leave()))
		return
	var v := window(Vector2(460, 540), "Paused")
	if stage:
		var ar := Control.new()
		ar.size_flags_vertical = Control.SIZE_EXPAND_FILL
		left.add_child(ar)
		stage.duel(ar)
		var foot := Control.new()
		foot.custom_minimum_size.y = 190
		left.add_child(foot)
	v.add_theme_constant_override("separation", 14)
	v.add_child(btn("Resume", close))
	v.add_child(btn("Save Game", func() -> void: slots(true, pause_menu)))
	v.add_child(btn("Load Game", func() -> void: slots(false, pause_menu)))
	v.add_child(btn("Settings", func() -> void: settings(pause_menu)))
	v.add_child(btn("How to Play", func() -> void: help(pause_menu)))
	v.add_child(btn("I am stuck: move me to the last town", func() -> void:
		close()
		if G.game.in_fight(): toast("Not while enemies are near.")
		else: G.game.recall()))
	v.add_child(btn("Save and Quit to Menu", func() -> void:
		G.game.save("auto")
		close()
		G.game.to_menu()))
	v.add_child(_book_row())
func _book_row() -> Control:
	var row := hbox(10)
	for a: Array in [["Smaller book", -1], ["Bigger book", 1]]:
		var b := btn(a[0], func() -> void: book_size(a[1]))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(b)
	return row

func slots(saving: bool, back: Callable) -> void:
	split = true
	var v := window(Vector2(720, 520), "Save Game" if saving else "Load Game")
	for s: String in (["slot1", "slot2", "slot3"] if saving else ["auto", "quick", "slot1", "slot2", "slot3"]):
		var p: Dictionary = G.game.peek(s)
		var n: String = {"auto": "Autosave", "quick": "Fast save", "slot1": "Slot 1", "slot2": "Slot 2", "slot3": "Slot 3"}[s]
		var t := n + ":  empty"
		if not p.is_empty(): t = "%s:  %s, level %d %s, %s   (%s)" % [n, p.name, p.lv, p.race, p.get("where", ""), p.get("stamp", "")]
		v.add_child(btn(t, func() -> void:
			if saving:
				if G.game.save(s): toast("Game saved")
				slots(true, back)
			else: G.game.load_game(s), saving or not p.is_empty(), CREAM))
	v.add_child(btn("Back", back))

func settings(back: Callable) -> void:
	split = true
	var v := window(Vector2(860, 680), "Settings")
	var g := Cells.new()
	var opt := func(name_: String, key: String, names: Array) -> void:
		g.add_child(label(name_))
		var cur: int = int(G.cfg[key])
		var b := btn(names[cur], func() -> void: pass)
		b.custom_minimum_size.x = 210
		b.pressed.connect(func() -> void:
			var n: int = (int(G.cfg[key]) + 1) % names.size()
			G.cfg[key] = n if not G.cfg[key] is bool else n == 1
			b.text = names[n]
			G.game.apply_cfg())
		g.add_child(b)
	var sl := func(name_: String, key: String, a: float, b: float) -> void:
		g.add_child(label(name_))
		var s := HSlider.new()
		s.min_value = a
		s.max_value = b
		s.step = (b - a) / 40.0
		s.value = G.cfg.get(key, b)
		s.custom_minimum_size = Vector2(210, 40)
		s.value_changed.connect(func(x: float) -> void:
			G.cfg[key] = x
			if G.snd: G.snd.apply())
		g.add_child(s)
	g.add_child(label("Graphics"))
	g.add_child(btn("" + Look.SETS[clampi(int(G.cfg.get("quality", 2)), 0, 4)] + (" (changed)" if Look.changed() else ""), func() -> void:
		G.game.apply_cfg()
		graphics(back)))
	g.add_child(label("Size of the notebook"))
	var bk := btn("", func() -> void: pass)
	bk.text = BOOK_N[clampi(int(G.cfg.get("book", 3)), 0, 4)]
	bk.custom_minimum_size.x = 210
	bk.pressed.connect(func() -> void:
		G.cfg.book = (int(G.cfg.get("book", 3)) + 1) % 5
		bk.text = BOOK_N[G.cfg.book]
		if book: book_size(0)
		else: G.game.apply_cfg())
	g.add_child(bk)
	opt.call("Vertical sync", "vsync", ["Off", "On"])
	sl.call("Field of view", "fov", 60, 105)
	sl.call("Mouse sensitivity", "sens", 0.2, 3.0)
	sl.call("Camera shake", "shake", 0.0, 1.0)
	opt.call("Difficulty", "diff", ["Story", "Adventurer", "Legend"])
	opt.call("Damage numbers", "numbers", ["Off", "On"])
	opt.call("Finishing blows in slow motion", "finish", ["Off", "On"])
	opt.call("Survival hunger", "survival", ["Off", "On"])
	sl.call("Speed of time", "timescale", 0.25, 4.0)
	share(g.a, left if stage else v, v)
	v.add_child(btn("Audio: music, voices and every sound", func() -> void:
		G.game.apply_cfg()
		audio(back)))
	v.add_child(btn("Back", func() -> void:
		G.game.apply_cfg()
		back.call()))

func graphics(back: Callable) -> void:  # five ready-made sets, and a switch for every costly part
	split = true
	var v := window(Vector2(900, 780), "Graphics")
	var row := hbox(4)
	(left if stage else v).add_child(row)
	for i in Look.SETS.size():
		var b := btn(Look.SETS[i], func() -> void:
			Look.preset(i)
			G.game.apply_cfg()
			graphics(back))
		b.toggle_mode = true
		b.button_pressed = int(G.cfg.get("quality", 2)) == i
		b.add_theme_font_size_override("font_size", 15)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(b)
	var g := Cells.new()
	var pick := func(t: String, key: String, ch: Array, now: int) -> void:
		g.add_child(label(t))
		var b := btn("", func() -> void: pass)
		b.text = ch[clampi(now, 0, ch.size() - 1)]
		b.custom_minimum_size.x = 230
		b.pressed.connect(func() -> void:
			var n := (ch.find(b.text) + 1) % ch.size()
			b.text = ch[n]
			G.cfg[key] = (n == 1) if key == "ink" else n
			G.game.apply_cfg())
		g.add_child(b)
	for k: String in Look.KEYS: pick.call(Look.KEYS[k][0], k, Look.KEYS[k][1], Look.v(k))
	pick.call("Retro pixels", "pixel", ["Off", "Fine", "Chunky"], int(G.cfg.get("pixel", 0)))
	pick.call("Comic look with ink lines", "ink", ["Off", "On"], int(bool(G.cfg.get("ink", false))))
	g.add_child(label("Sharpness"))
	var s := HSlider.new()
	s.max_value = 1.0
	s.step = 0.05
	s.value = G.cfg.get("sharp", 0.45)
	s.custom_minimum_size = Vector2(230, 40)
	s.value_changed.connect(func(x: float) -> void: G.cfg.sharp = x)
	s.drag_ended.connect(func(_c: bool) -> void: G.game.apply_cfg())
	g.add_child(s)
	share(g.a, left if stage else v, v)
	v.add_child(btn("Back", func() -> void:
		G.game.apply_cfg()
		settings(back)))
func audio(back: Callable) -> void:  # every kind of sound has a volume of its own
	split = true
	var v := window(Vector2(900, 780), "Audio")
	var g := Cells.new()
	for a: Array in Snd.MIX:
		if a.size() == 1:  # a heading
			g.add_child(label(a[0], 22, GOLD, true))
			for i in 2: g.add_child(Control.new())
			continue
		g.add_child(label(a[0]))
		var s := HSlider.new()
		s.max_value = 1.0
		s.step = 0.05
		s.value = G.cfg.get(a[1], a[2])
		s.custom_minimum_size = Vector2(210, 30)
		var pc := label("%d%%" % roundi(s.value * 100), 18, GOLD)
		pc.custom_minimum_size.x = 64
		s.value_changed.connect(func(x: float) -> void:
			G.cfg[a[1]] = x
			pc.text = "%d%%" % roundi(x * 100)
			if G.snd: G.snd.apply())
		s.drag_ended.connect(func(_c: bool) -> void:  # let me hear it
			G.game.apply_cfg()
			if a[3] != "": G.sfx(a[3]))
		g.add_child(s)
		g.add_child(pc)
	share(g.a, left if stage else v, v, 3)
	var row := vbox(8)
	v.add_child(row)
	var mine := btn("", func() -> void: pass)
	mine.text = "My answers aloud: " + ("On" if G.cfg.get("mine", true) else "Off")
	mine.pressed.connect(func() -> void:
		G.cfg.mine = not G.cfg.get("mine", true)
		mine.text = "My answers aloud: " + ("On" if G.cfg.mine else "Off")
		G.game.apply_cfg())
	var std := btn("Set all back", func() -> void:
		for a: Array in Snd.MIX:
			if a.size() > 1: G.cfg[a[1]] = a[2]
		G.game.apply_cfg()
		audio(back))
	var ret := btn("Back", func() -> void:
		G.game.apply_cfg()
		settings(back))
	for b: Button in [mine, std, ret]: row.add_child(b)
class Cells extends RefCounted:
	var a := []
	func add_child(c: Control) -> void: a.append(c)

const HELP := [["Ember Flask: health", "V"], ["Star Flask: mana and stamina", "B"], ["Lock on to a foe", "G or middle mouse"], ["Refill flasks, set your waking place", "Rest at a memory fire"], ["Move", "W A S D"], ["Look", "Mouse"], ["Attack (hold for a heavy blow)", "Left mouse"], ["Guard, or strike with the off hand", "Right mouse"], ["Parry", "Guard just before a blow lands"], ["Shield bash", "Attack while guarding"], ["Cast the chosen spell", "Q"], ["Hotbar: choose a spell, press again to cast", "1 to 8"], ["Use, talk, open", "E"], ["Jump", "Space"], ["Fly, and land again", "Space twice"], ["Fly higher or lower", "Mouse wheel up or down"], ["Fly at a thousand miles an hour", "Shift while flying"], ["Climb in dragon flight", "Space"], ["Sprint", "Shift"], ["Dodge roll", "Alt"], ["Sneak / descend in dragon flight", "Ctrl"], ["First or third person (wheel: distance)", "F"], ["Mount", "H"], ["Take an echo from the fallen", "Z"], ["Draw or lower weapons", "R"], ["Inventory", "I or Tab"], ["Spells", "P"], ["Skills", "K"], ["Map and quick travel", "M"], ["Turn the map", "Hold the right mouse button"], ["Gold mark over somebody", "They have a story to tell: press E"], ["Journal", "J"], ["Character, party and factions", "C"], ["Wait or rest", "T"], ["Secret room with everything, in and out", "Backspace"], ["Quick save, quick load", "F5, F9"], ["Online: talk", "Enter. Start with /all, /party, /guild or /w name"], ["Online: raids, arena, groups, guild, territory, businesses, market", "O"], ["Online: answer an invitation", "Y or N"], ["Controller", "Sticks move and look, triggers attack and guard, A use, B dodge, Y jump, RB cast"]]
func help(back: Callable) -> void:
	split = true
	var v := window(Vector2(900, 720), "How to Play")
	var g := Cells.new()
	for a: Array in HELP:
		var l := label(a[0], 18, CREAM, false, false, true)
		l.custom_minimum_size.x = 290
		g.add_child(l)
		l = label(a[1], 18, GOLD, false, false, true)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		g.add_child(l)
	share(g.a, left if stage else v, v)
	v.add_child(btn("Back", back))

# ---------- character creation ----------
var cc := {}
var cc_rig: Rig = null
var cc_vp: SubViewport = null
var cc_dirty := false
func create() -> void:
	Create.open(self)
func cc_look() -> Dictionary:
	return Create.look(cc)

func begin() -> void:
	var o := {"name": cc.name.strip_edges() if cc.name.strip_edges() != "" else "Traveller", "race": cc.race, "bg": cc.bg, "look": cc_look(), "voice": cc.voice, "wear": Create.wear(cc)}
	if cc.get("guard", false): o.luck = 1
	if online_new:
		again = create
		G.game.make_hero(o)
		G.s.hero_new = 1
		G.net.send("new", [Wire.pack(G.s)])
		return
	close()
	G.game.new_game(o)

# ---------- the tabbed book ----------
var split := false  # the next window is laid out over both pages
var left: Variant = null
var veil: Control = null
var veil_p := Vector2.ZERO
func _veil() -> void:
	if not is_instance_valid(veil) or stage == null: return
	var e := stage.edge()
	var x := clampf(e, 0.0, root.size.x)
	veil.clip_contents = e > 0.0
	veil.position = Vector2(x, 0)
	veil.size = Vector2(root.size.x - x, root.size.y)
	(veil.get_child(0) as Control).position = veil_p - veil.position
func spread(v: VBoxContainer) -> Array:  # two pages with the fold between them
	var h := hbox(96)
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(h)
	var r := []
	for i in 2:
		var b := vbox()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.x = 520
		b.add_theme_constant_override("separation", 12)
		h.add_child(b)
		r.append(b)
	return r
func share(cells: Array, a: VBoxContainer, b: VBoxContainer, cols := 2) -> void:  # a long list, half on each page
	var n := cells.size() / cols
	if a == b:
		var g := GridContainer.new()
		g.columns = cols
		g.add_theme_constant_override("h_separation", 26)
		g.add_theme_constant_override("v_separation", 8)
		for c: Control in cells: g.add_child(c)
		a.add_child(scroll(g))
		return
	for s in 2:
		var g := GridContainer.new()
		g.columns = cols
		g.add_theme_constant_override("h_separation", 18)
		g.add_theme_constant_override("v_separation", 10)
		var from := 0 if s == 0 else ceili(n / 2.0)
		for i in range(from, ceili(n / 2.0) if s == 0 else n):
			for j in cols: g.add_child(cells[i * cols + j])
		(a if s == 0 else b).add_child(scroll(g))
var turner: ColorRect = null
func _turn_page(back: bool) -> void:  # the leaf carries what is printed on it: the old page in front, the new one on its back
	if DisplayServer.get_name() == "headless": return
	if stage.rise < 0.98: return  # the book is not even open yet
	if turner: turner.visible = false  # still turning: lay that leaf down first
	_letgo()
	var hand: Variant = stage.other if back else stage.mine
	if is_instance_valid(hand): hand.visible = false
	RenderingServer.force_draw(false)
	if turner == null:
		var cl := CanvasLayer.new()
		cl.layer = 6
		add_child(cl)
		var bb := BackBufferCopy.new()
		bb.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
		cl.add_child(bb)
		turner = ColorRect.new()
		turner.set_anchors_preset(Control.PRESET_FULL_RECT)
		turner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/turn.gdshader")
		turner.material = m
		cl.add_child(turner)
	var m := turner.material as ShaderMaterial
	m.set_shader_parameter("was", ImageTexture.create_from_image(get_viewport().get_texture().get_image()))
	if turn_tw: turn_tw.kill()
	_letgo()
	_grab(back)
	var k := book_k()
	m.set_shader_parameter("page", Vector2(662.0 * k / root.size.x, 432.0 * k / root.size.y))
	m.set_shader_parameter("aspect", root.size.x / root.size.y)
	m.set_shader_parameter("back", back)
	m.set_shader_parameter("k", 0.0)
	turner.visible = true
	turn_tw = turner.create_tween()
	turn_tw.tween_interval(0.07)
	turn_tw.tween_method(turn_to, 0.0, 1.0, 0.95).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	turn_tw.tween_callback(func() -> void: turner.visible = false)
	turn_tw.tween_method(_carry.bind(true), 1.0, 0.0, 0.38).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	turn_tw.tween_callback(_letgo)
var turn_tw: Tween = null
var grip: Stage = null  # the hand that turns the page, in front of the turning leaf
var grip_h: MeshInstance3D = null
var grip_p: MeshInstance3D = null
var grip_s := 1.0
func turn_to(x: float) -> void:
	(turner.material as ShaderMaterial).set_shader_parameter("k", x)
	_carry(x)
func _grab(back: bool) -> void:  # on with the right hand, back with the left one
	if stage == null or not is_instance_valid(stage.mine) or not is_instance_valid(stage.other): return
	grip_s = -1.0 if back else 1.0
	grip = Stage.new()
	grip.set_anchors_preset(Control.PRESET_FULL_RECT)
	turner.get_parent().add_child(grip)
	grip.size = root.size
	grip.zoom = stage.zoom
	grip.sway = stage.sway
	grip_h = grip._hand(stage.mine_at if grip_s > 0 else stage.other_at, grip_s)
	grip_p = MeshInstance3D.new()  # the paper between thumb and fingers: it wipes out what lies behind it
	var q := QuadMesh.new()
	q.size = Vector2(3.0, 6.0)
	q.center_offset = Vector3(-1.5 * grip_s, 0, 0)
	grip_p.mesh = q
	var mt := StandardMaterial3D.new()
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mt.cull_mode = BaseMaterial3D.CULL_DISABLED
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.blend_mode = BaseMaterial3D.BLEND_MODE_MUL
	mt.albedo_color = Color(0, 0, 0, 0)
	grip_p.material_override = mt
	grip_p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	grip.board.add_child(grip_p)
	(stage.mine if grip_s > 0 else stage.other).visible = false
	_carry(0.0)
func _carry(x: float, home := false) -> void:  # where the edge of the leaf is, there is the hand (the same bent line as in turn.gdshader)
	if not is_instance_valid(grip): return
	var th := x * PI
	var a := Vector2.ZERO
	var ang := 0.0
	for i in 40:
		ang = clampf(th - sin(th) * 1.15 * ((i + 0.5) / 40.0 - 0.25), 0.0, PI)
		a += Vector2(cos(ang), sin(ang)) / 40.0
	if home: ang = th
	var z := 1.0 / (1.0 - 0.30 * a.y)
	var rest := stage.mine_at if grip_s > 0 else stage.other_at
	var inn := smoothstep(0.55, 1.0, x) * 1.15  # at the end the flat hand lies on the page and smooths it down
	var tip := Vector3((a.x * z - 1.0) * 6.62 * grip_s + inn * grip_s, rest.y * z + (sin(th) * 0.5 if home else 0.0), 0)
	tip.x += rest.x
	var roll := Basis(Vector3(-0.76 * grip_s, 0.65, 0).normalized(), ang * grip_s)
	grip_h.basis = roll.scaled(Vector3.ONE * z)
	grip_h.position = tip - roll * Vector3(0, 0, 0.20) * z + Vector3(0, 0, 0.35 * smoothstep(0.5, 1.0, x))
	grip_p.visible = not home and x < 0.72 or home and x < 0.25
	grip_p.position = tip + Vector3(-0.02 * grip_s, 0, 0)
	grip_p.rotation.y = -ang * grip_s
	grip_p.scale = Vector3.ONE * z
func _letgo() -> void:
	if is_instance_valid(grip):
		grip.visible = false
		grip.queue_free()
	grip = null
	if stage:
		for h: Variant in [stage.mine, stage.other]:
			if is_instance_valid(h): h.visible = true
const BOOK := Vector2(1240, 800)  # every page of the notebook has one size; how big it is held is up to you
const BOOK_K := [0.62, 0.74, 0.87, 1.0, 1.1]
const BOOK_N := ["Tiny", "Small", "Medium", "Large", "Huge"]
func book_k() -> float: return BOOK_K[clampi(int(G.cfg.get("book", 3)), 0, 4)] if book else 1.0
func hold_book() -> void:  # nearer to the eyes, or further away
	if win == null or stage == null: return
	win.pivot_offset = root.size * 0.5
	win.scale = Vector2.ONE * book_k()
	stage.zoom = book_k()
func book_size(d: int) -> void:
	G.cfg.book = clampi(int(G.cfg.get("book", 3)) + d, 0, 4)
	hold_book()
	stage.board_key = ""
	stage.panel(stage.last_r, "leather", true, true)
	stage.rise = 1.0
	G.game.apply_cfg()
static func rank(p: String) -> int:  # how far into the book a page lies
	for i in TABS.size():
		if p == TABS[i][0]: return 10 + i
	return 0 if p.begins_with("Paused") else 2 if p.begins_with("Graphics") or p.begins_with("Audio") else 20 if p == "social" else 1
const TABS := [["inv", "Inventory"], ["magic", "Spells"], ["skills", "Skills"], ["map", "Map"], ["journal", "Journal"], ["char", "Character"]]
func open_tab(t: String) -> void:
	Learn.opened.call_deferred(t)
	book = true
	tab = t
	var v := window(BOOK)
	var row := hbox(6)
	v.add_child(row)
	for a: Array in TABS + ([["social", "Online"]] if G.on else []):
		if a[0] == "map" and stage:
			var gap := Control.new()  # nothing is written in the fold
			gap.custom_minimum_size.x = 84
			row.add_child(gap)
		var b := btn(a[1], func() -> void: open_tab(a[0]))
		b.toggle_mode = true
		b.button_pressed = a[0] == t
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(b)
	var air := Control.new()
	air.custom_minimum_size.y = 6
	v.add_child(air)
	match t:
		"inv": _inv(v)
		"magic": _magic(v)
		"skills": _skills(v)
		"map": _map(v)
		"journal": _journal(v)
		"char": _char(v)
		"social": _social(v)

func stats_text(i: Dictionary, vs := {}) -> String:
	var t := "[b][color=%s]%s[/color][/b]\n" % [hexc(Items.col(i)), Items.name(i)]
	if i.has("id"):
		var d: Dictionary = Items.D[i.id]
		var x: Dictionary = d.x
		for k: String in x:
			if k == "sp" and x[k] is String: t += "Casts %s once\n" % x[k]
			elif k == "buff": t += "Effect: %s\n" % {"might": "stronger blows", "stone": "tougher skin", "swift": "faster feet", "invis": "unseen", "fireward": "fire resistance"}.get(x[k], x[k])
			elif k != "food" or G.cfg.survival: t += "Restores %d %s\n" % [x[k], {"hp": "health", "mp": "mana", "sp": "stamina", "food": "hunger"}.get(k, k)]
	else:
		if i.k in ["weapon", "armor"]: t += "[color=%s]%s[/color]\n" % [hexc(Items.RCOL[i.q]), Items.RAR[i.q]]
		if i.k == "weapon":
			t += "Damage %.1f" % Items.dmg(i)
			if not vs.is_empty() and vs.k == "weapon":
				var df := Items.dmg(i) - Items.dmg(vs)
				t += "  [color=%s](%+.1f)[/color]" % ["#8fd36a" if df >= 0 else "#e2664e", df]
			t += "\n%s, swing %.2f s\n" % ["Great weapon" if Items.WT[i.t][4] else "Small weapon", Items.WT[i.t][2]]
		elif i.k == "armor" and i.a > 0:
			t += "Armour %.1f" % Items.arm(i)
			if not vs.is_empty():
				var df := Items.arm(i) - Items.arm(vs)
				t += "  [color=%s](%+.1f)[/color]" % ["#8fd36a" if df >= 0 else "#e2664e", df]
			t += "\n%s armour\n" % ("Heavy" if i.hv else "Light")
		for e: String in i.get("e", {}):
			var tb: Dictionary = Items.WE if i.k == "weapon" else Items.AE
			t += "[color=#9fc4ff]+%d %s[/color]\n" % [i.e[e], tb[e][1].trim_prefix("% ")] if not tb[e][1].begins_with("%") else "[color=#9fc4ff]+%d%s[/color]\n" % [i.e[e], tb[e][1]]
		if i.has("curse"): t += "[color=#e2664e]Cursed: drains your health while worn[/color]\n"
		if i.k == "tome": t += "Teaches %s\n%s magic\n" % [i.sp, Magic.S[i.sp].s]
	t += "[color=#a59a80]Weight %.1f    Value %d[/color]" % [Items.weight(i), Items.value(i)]
	return t

const KINDS := {"All": [], "Weapons": ["weapon"], "Armour": ["armor"], "Potions": ["potion", "scroll"], "Food": ["food"], "Books": ["book", "tome", "map"], "Materials": ["mat", "ingr", "gem"], "Other": ["junk", "tool", "ammo", "quest"]}
func sorted(a: Array) -> Array:
	var b := a.duplicate()
	var ord := ["weapon", "armor", "potion", "scroll", "food", "tome", "book", "map", "ammo", "tool", "gem", "mat", "ingr", "junk", "quest"]
	b.sort_custom(func(x: Dictionary, y: Dictionary) -> bool:
		var i := ord.find(Items.kind(x))
		var j := ord.find(Items.kind(y))
		if i != j: return i < j
		if x.get("q", 0) != y.get("q", 0): return x.get("q", 0) > y.get("q", 0)
		return Items.name(x) < Items.name(y))
	return b

func worn(i: Dictionary) -> bool:
	return i.has("uid") and G.s.equip.values().has(i.uid) and i.get("k", "") in ["weapon", "armor"]

func rival(i: Dictionary) -> Dictionary:
	if i.get("k", "") == "weapon": return G.player.eq("weapon")
	if i.get("k", "") == "armor": return G.player.eq(i.t)
	return {}

func _inv(v: VBoxContainer) -> void:
	var two := spread(v)
	var ks := HFlowContainer.new()
	ks.add_theme_constant_override("h_separation", 5)
	ks.add_theme_constant_override("v_separation", 5)
	two[1].add_child(ks)
	for k: String in KINDS:
		var b := btn(k, func() -> void:
			kind = k
			open_tab("inv"))
		b.toggle_mode = true
		b.button_pressed = k == kind
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ks.add_child(b)
	var h := hbox(14)
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	two[0].add_child(h)
	var me := Control.new()
	me.custom_minimum_size.x = 205
	h.add_child(me)
	var bare := G.player.rig.eq.duplicate()  # empty hands: a long staff would lie across the words
	bare.erase("weapon")
	bare.erase("off")
	bare.erase("shield")
	if stage: stage.hero(me, G.player.rig.look, bare)
	var l := HFlowContainer.new()
	l.add_theme_constant_override("h_separation", 7)
	l.add_theme_constant_override("v_separation", 7)
	two[1].add_child(scroll(l))
	var side := vbox(8)
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(side)
	var n := 0
	if not G.s.inv.has(sel): sel = {}
	for i: Dictionary in sorted(G.s.inv):
		if kind != "All" and Items.kind(i) not in KINDS[kind]: continue
		n += 1
		var b := btn("", func() -> void:
			if sel == i and i.get("k", "") != "": _use_item(i)
			sel = i
			_inv_side(side))
		_niche(b, i)
		b.focus_entered.connect(func() -> void:
			sel = i
			_inv_side(side))
		l.add_child(b)
	if n == 0: l.add_child(label("Nothing here.", 19, DIM))
	_inv_side(side)
	var w: float = G.game.weight()
	two[0].add_child(label("Gold %d      Weight %.0f / %.0f\nClick to select, click again to use.\nPress 1 to 8 to put it on the hotbar." % [G.s.gold, w, G.player.carry_max()], 17, DIM if w <= G.player.carry_max() else Color(1, 0.45, 0.35)))

var hoard: Variant = null  # shows the same things lying in the open chest
func unchest(c: Chest, L: Array) -> void:  # kneel down, push the lid up with both hands, look inside
	var p := G.player
	var front := c.global_basis.z
	var y := p.global_position.y
	tab = "loot"
	open_win = true
	closable = false
	p.global_position = Vector3(c.global_position.x, y, c.global_position.z) + front * 1.02
	p.velocity = Vector3.ZERO
	p.yaw = atan2(front.x, front.z)
	p.rotation.y = p.yaw
	p.kneel = true
	if face_cam == null:
		face_cam = Camera3D.new()
		G.game.add_child(face_cam)
	face_cam.near = 0.05
	face_cam.fov = 52
	face_cam.far = p.cam.far
	var side := c.global_basis.x
	var eye := c.global_position + front * 1.30 + side * 0.95 + Vector3(0, 1.62, 0)
	var ray := PhysicsRayQueryParameters3D.create(c.global_position + Vector3(0, 1.3, 0) + front * 0.4, eye, 1)
	if p.get_world_3d().direct_space_state.intersect_ray(ray): eye = c.global_position + front * 0.95 - side * 0.35 + Vector3(0, 1.75, 0)
	face_cam.global_position = eye
	face_cam.look_at(c.global_position + side * 0.38 + Vector3(0, 0.42, 0))
	face_cam.make_current()
	await get_tree().create_timer(0.55).timeout
	c.open()
	var tw := p.create_tween()
	tw.tween_property(p.rig, "lift", 1.0, 1.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(p.rig, "lift", 0.0, 0.7)
	var got := []
	hoard = func(now: Array) -> void:
		if not is_instance_valid(c): return
		for q: Array in got:
			if is_instance_valid(q[1]) and not now.has(q[0]): q[1].queue_free()
	for n in mini(L.size(), 6):
		var h := Node3D.new()
		var m := MeshInstance3D.new()
		m.mesh = Icon3.mesh(L[n])
		m.material_override = G.world.m_in
		var b := Icon3.rest(L[n])
		var bx := Transform3D(b, Vector3.ZERO) * m.mesh.get_aabb()
		var k := 0.42 / maxf(0.01, maxf(bx.size.x, bx.size.y))
		m.transform = Transform3D(b.scaled(Vector3.ONE * k), -bx.get_center() * k)
		h.add_child(m)
		c.add_child(h)
		h.position = Vector3(((n % 3) - 1) * 0.28, 0.30 + (n / 3) * 0.09, -0.10 + (n / 3) * 0.20)
		h.rotation = Vector3(-0.95, 0.35 * ((n % 3) - 1), 0.5 * (n % 2) - 0.2)
		got.append([L[n], h])
		var t2 := h.create_tween()  # they come up to meet you
		t2.tween_interval(0.7 + n * 0.07)
		t2.tween_property(h, "position:y", h.position.y + 0.20, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(1.5).timeout
func _niche(b: Button, i: Dictionary, box_ := Vector2(130, 150), it := 94.0, fs := 16, name_ := "") -> void:  # one hollow in the shelf, with the thing itself turning in it
	b.custom_minimum_size = box_
	b.set_meta("rim", Items.col(i) if not worn(i) else GOLD * 1.3)
	b.clip_contents = true
	var c := Items.col(i)
	var w := worn(i)
	for s: Array in [["normal", 0.16, 0.45], ["hover", 0.34, 1.0], ["pressed", 0.4, 1.0], ["focus", 0.3, 1.0]]:
		var st := flat(Color(c.r * s[1] * 0.5, c.g * s[1] * 0.45, c.b * s[1] * 0.42, 0.5), GOLD if w else c * s[2])
		st.set_border_width_all(3 if w else 2)
		st.set_corner_radius_all(9)
		st.shadow_color = Color(c.r, c.g, c.b, 0.22 if i.get("q", 0) >= 2 else 0.0)
		st.shadow_size = 5
		b.add_theme_stylebox_override(s[0], st)
	var dark := inky  # these hollows are dark stone, not paper
	inky = false
	var t := label(name_ if name_ != "" else Items.name(i).get_slice(" (", 0), fs, c.lerp(Color.WHITE, 0.25), true, true, true)
	t.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	t.offset_top = -50 if fs < 20 else -62
	t.offset_left = 9
	t.offset_right = -9
	t.offset_bottom = -8
	t.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	t.add_theme_constant_override("line_spacing", -5)
	t.max_lines_visible = 2
	t.clip_text = true
	t.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	b.add_child(t)
	if i.get("c", 1) > 1 or w or i.get("up", 0) > 0:
		var m := label("worn" if w else "+%d" % i.up if i.get("up", 0) > 0 else str(int(i.c)), 21 if not w else 17, GOLD if w else CREAM, true)
		m.position = Vector2(13, 7)
		b.add_child(m)
	inky = dark
	if i.get("id", "") != "gold": b.tooltip_text = _plain(stats_text(i, rival(i)))
	if stage: b.ready.connect(func() -> void: stage.pic(b, i, it, "top"))

func _use_item(i: Dictionary) -> void:
	var k := Items.kind(i)
	if k in ["weapon", "armor"]: G.game.equip(i)
	elif k in ["potion", "food", "tome", "map", "book"]: G.game.consume(i)
	elif k == "scroll":
		close()
		G.game.consume(i)
	if tab == "inv" and open_win: open_tab("inv")

func _inv_side(side: VBoxContainer) -> void:
	for c in side.get_children(): c.queue_free()
	if sel.is_empty():
		side.add_child(label("Armour %.0f\nHealth %.0f\nMana %.0f\nStamina %.0f" % [G.player.armor, G.player.mhp, G.player.mmp, G.player.msp], 20))
		return
	var r := rival(sel)
	var show := Control.new()
	show.custom_minimum_size.y = 235
	side.add_child(show)
	if stage: stage.pic(show, sel, 215)
	side.add_child(rich(stats_text(sel, r if r != sel else {})))
	var k := Items.kind(sel)
	var i := sel
	if k in ["weapon", "armor"]:
		side.add_child(btn("Take off" if worn(i) else "Equip", func() -> void: _use_item(i)))
		if k == "weapon" and Items.WT[i.t][4] == 0 and i.t != "knives" and not worn(i):
			side.add_child(btn("Equip in off hand", func() -> void:
				G.game.equip(i, true)
				open_tab("inv")))
	elif k in ["potion", "food", "scroll", "tome", "book", "map"]:
		side.add_child(btn({"potion": "Drink", "food": "Eat", "scroll": "Cast", "tome": "Learn", "book": "Read", "map": "Study"}[k], func() -> void: _use_item(i)))
	if k != "quest":
		side.add_child(btn("Drop", func() -> void:
			G.game.remove_item(i)
			open_tab("inv")))

func _magic(v: VBoxContainer) -> void:
	var two := spread(v)
	var l := vbox(3)
	two[0].add_child(scroll(l))
	var side: VBoxContainer = two[1]
	var show := func(n: String) -> void:
		q_sel = n
		for c in side.get_children(): c.queue_free()
		var s: Dictionary = Magic.S[n]
		var rk: int = G.s.spells[n]
		side.add_child(rich("[b][color=%s]%s[/color][/b]\n%s magic, rank %d of 5\nMana %d\n\n%s\n\n[color=#a59a80]Learn the same spell again from a tome to raise its rank. Press 1 to 8 to put it on the hotbar.[/color]" % [hexc(Magic.col(n).lightened(0.3)), n, s.s, rk, s.c, s.d]))
		side.add_child(btn("Make ready (cast with Q)", func() -> void:
			G.s.spell = n
			G.player.cast_n = n
			toast(n + " is ready")))
	var any := false
	for sc: String in Magic.SCH:
		var known: Array = G.s.spells.keys().filter(func(n: String) -> bool: return Magic.S[n].s == sc)
		if known.is_empty(): continue
		any = true
		l.add_child(label("%s  (%d)" % [sc, G.player.sk(sc)], 22, Magic.COL[sc].lightened(0.25), true))
		for n: String in known:
			var b := btn("%s   rank %d   %d mana%s" % [n, G.s.spells[n], Magic.S[n].c, "   ◆" if G.player.cast_n == n else ""], func() -> void: show.call(n), true, CREAM, true)
			l.add_child(b)
	if not any: l.add_child(label("You know no spells yet. Tomes, shrines and mages can teach you.", 19, DIM))
	elif G.s.spells.has(G.player.cast_n): show.call(G.player.cast_n)

func _skills(v: VBoxContainer) -> void:
	var two := spread(v)
	two[0].add_child(label("Level %d    Talent points %d    Attribute points %d" % [G.s.lv, G.s.perk, G.s.stat], 21, GOLD, true, true))
	var row := hbox(10)
	two[1].add_child(row)
	for a: Array in [["Health +12", "up_hp"], ["Mana +12", "up_mp"], ["Stamina +12", "up_sp"]]:
		row.add_child(btn(a[0], func() -> void:
			G.s.stat -= 1
			G.s[a[1]] += 1
			G.player.recalc()
			open_tab("skills"), G.s.stat > 0))
	for b: Button in row.get_children(): b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var ls := []
	for i in 2:
		ls.append(vbox(3))
		two[i].add_child(scroll(ls[i]))
	var al: Array = Skills.all()
	for n: String in al:
		var l: VBoxContainer = ls[0 if al.find(n) < ceili(al.size() / 2.0) else 1]
		var r := hbox(10)
		var ln := HFlowContainer.new()
		ln.add_theme_constant_override("h_separation", 4)
		ln.add_theme_constant_override("v_separation", 3)
		var a: Array = G.s.skills.get(n, [1, 0.0])
		var t := label("%s  %d" % [Skills.title(n), a[0]], 20, GOLD, true)
		t.custom_minimum_size.x = 210
		r.add_child(t)
		var pb := ProgressBar.new()
		pb.show_percentage = false
		pb.custom_minimum_size = Vector2(240, 12)
		pb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pb.max_value = 30 + a[0] * 14
		pb.value = a[1]
		pb.add_theme_stylebox_override("fill", flat(GOLD, Color.TRANSPARENT, 0))
		pb.add_theme_stylebox_override("background", flat(Color(0.06, 0.05, 0.04), Color(0.3, 0.24, 0.14), 0))
		r.add_child(pb)
		var ps := Skills.perks(n)
		for i in ps.size():
			var p: Array = ps[i]
			var own: bool = G.s.perks.has(n + str(i))
			var b := btn(p[0], func() -> void:
				if Skills.buy(n, i): open_tab("skills"), not own and G.s.perk > 0 and a[0] >= p[4], CREAM)
			b.tooltip_text = "%s\nNeeds skill %d%s" % [p[1], p[4], "\nLearned" if own else ""]
			b.add_theme_font_size_override("font_size", 15)
			b.custom_minimum_size.y = 34
			if own:
				b.add_theme_color_override("font_disabled_color", Color(1, 0.85, 0.45))
				b.add_theme_stylebox_override("disabled", flat(Color(0.35, 0.25, 0.1), GOLD))
			ln.add_child(b)
		l.add_child(r)
		l.add_child(ln)
	two[1].add_child(label("Skills grow with use. Point at a perk to read it. Gold perks are learned.", 17, DIM))

func _map(v: VBoxContainer) -> void:
	var m := MapView.new()
	m.ui = self
	m.size_flags_vertical = Control.SIZE_EXPAND_FILL
	m.clip_contents = true
	v.add_child(m)
	v.add_child(label("Drag to move, wheel to zoom, right mouse button to turn it. Click a place to travel or to set a waypoint.   %s, %s, day %d, %02d:%02d" % [G.REG[G.world.region], ["spring", "summer", "autumn", "winter"][G.world.season()], G.day() + 1, int(G.hour()), int(fmod(G.hour(), 1.0) * 60)], 17, DIM))

func place_menu(p: Dictionary) -> void:  # what to do with a place on the map
	var been: bool = G.s.disc.get(str(p.id), 0) == 1
	var here: Vector3 = G.game.stack[0].out if not G.game.stack.is_empty() else G.player.global_position
	var v := window(Vector2(520, 400), p.name)
	v.add_theme_constant_override("separation", 12)
	v.add_child(label("%s in %s, %.1f km away" % [{"giantcamp": "Giants' camp", "nest": "Dragon nest"}.get(p.type, String(p.type).capitalize()), G.REG[p.region], Vector2(here.x - p.pos.x, here.z - p.pos.z).length() / 1000.0], 18, CREAM, false, true))
	if been: v.add_child(btn("Travel there now", func() -> void:
		if G.game.in_fight() or (G.inside and G.inside.dungeon):
			toast("You cannot travel from here right now.")
			return
		close()
		G.game.travel(G.game.gate(p), maxf(0.5, here.distance_to(p.pos) / 900.0))))
	else: v.add_child(label("Go there once on your own. After that you can travel in a moment.", 17, DIM, false, true, true))
	var at: Vector3 = G.game.gate(p) if p.type in ["city", "town", "castle"] else p.pos
	var on_: bool = G.s.get("wp") != null and (G.s.wp as Vector3).distance_to(at) < 5
	v.add_child(btn("Take the waypoint away" if on_ else "Set a waypoint", func() -> void:
		G.s.wp = null if on_ else at
		if on_: open_tab("map")
		else:
			close()
			toast("Follow the blue flag to %s." % p.name, Color(0.55, 0.85, 1))))
	v.add_child(btn("Back to the map", func() -> void: open_tab("map")))

func travel_ask(p: Dictionary) -> void:
	if G.game.in_fight() or (G.inside and G.inside.dungeon):
		toast("You cannot travel from here right now.")
		return
	var here: Vector3 = G.game.stack[0].out if not G.game.stack.is_empty() else G.player.global_position
	var hrs: float = maxf(0.5, here.distance_to(p.pos) / 900.0)
	ask("Travel to %s?\nThe journey takes about %d hour%s." % [p.name, ceili(hrs), "" if ceili(hrs) == 1 else "s"], func() -> void:
		close()
		G.game.travel(G.game.gate(p), hrs), func() -> void: open_tab("map"))

func ask(t: String, yes: Callable, no: Callable) -> void:
	var v := window(Vector2(560, 230))
	var l := label(t, 22, CREAM, false, true, true)
	l.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(l)
	var h := hbox()
	v.add_child(h)
	for a: Array in [["Yes", yes], ["No", no]]:
		var b := btn(a[0], a[1])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(b)

func _journal(v: VBoxContainer) -> void:
	var two := spread(v)
	var l := vbox(4)
	two[0].add_child(scroll(l))
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box.note if inky else box.paper)
	two[1].add_child(p)
	var side := vbox(10)
	p.add_child(side)
	if not G.s.q.has(q_sel): q_sel = G.s.track if G.s.q.has(G.s.track) else ""
	for m: bool in [true, false]:
		l.add_child(label("The Walking Mountain" if m else "Work and Favours", 22, GOLD, true))
		for q: Dictionary in G.s.q.values():
			if q.main != m: continue
			l.add_child(btn(("◆ " if G.s.track == q.id else "    ") + q.n, func() -> void:
				q_sel = q.id
				G.s.track = q.id
				open_tab("journal"), true, CREAM, true))
	Tales.setup()
	l.add_child(label("%d quests finished\n%d of %d side stories told" % [G.s.done.size(), Tales.told(), Tales.all], 17, DIM))
	if q_sel == "":
		side.add_child(label("No quest is being followed.", 20, INK))
		return
	var q: Dictionary = G.s.q[q_sel]
	side.add_child(label(q.n, 28, INK, true))
	side.add_child(label(q.d, 20, INK, false, false, true))
	for i in q.stages.size():
		if i > q.st: break
		var st: Dictionary = q.stages[i]
		side.add_child(label(("✓  " if i < q.st else "•  ") + st.txt + ("   %d / %d" % [q.cnt, st.n] if st.has("n") and i == q.st else ""), 20, INK if i == q.st else Color(0.45, 0.35, 0.22), i == q.st, false, true))
	side.add_child(label("Reward: %d gold" % q.gold, 18, Color(0.45, 0.32, 0.12)))
	if not q.main and not q.has("parent"):
		side.add_child(btn("Abandon", func() -> void:
			G.s.q.erase(q.id)
			if G.s.track == q.id: G.s.track = ""
			open_tab("journal")))

func _char(v: VBoxContainer) -> void:
	var two := spread(v)
	var p := G.player
	var a: VBoxContainer = two[0]
	a.add_child(label(G.s.name, 28, GOLD, true))
	a.add_child(label("Level %d %s, once a %s" % [G.s.lv, G.s.race, String(G.s.bg).to_lower()], 19, DIM))
	a.add_child(label("Experience %d / %d\nHealth %.0f\nMana %.0f\nStamina %.0f\nArmour %.0f\nBounty %d gold\nFoes felled %d\nEchoes taken %d\nPlaces found %d of %d" % [G.s.xp, p.need_xp(), p.mhp, p.mmp, p.msp, p.armor, G.s.bounty, G.s.kills, G.s.echo, G.s.disc.size(), G.world.places.filter(func(q: Dictionary) -> bool: return q.type != "rest").size()], 19))
	var res := ""
	for e: String in ["fire", "frost", "shock", "poison"]: res += "%s resistance %d%%\n" % [e.capitalize(), int(p.res.get(e, 0.0) * 100)]
	a.add_child(label(res, 18, DIM))
	var b := vbox(6)
	two[1].add_child(scroll(b))
	b.add_child(label("Fellow travellers", 24, GOLD, true))
	if G.s.allies.is_empty(): b.add_child(label("You travel alone. Adventurers can be hired in taverns.", 18, DIM))
	for al: Dictionary in G.s.allies: b.add_child(label("%s, level %d %s, %s" % [al.name, al.lv, al.cls, "devoted" if al.like > 40 else "friendly" if al.like > 15 else "uneasy" if al.like < 0 else "content"], 19))
	b.add_child(label("Mounts", 24, GOLD, true))
	for m: String in G.s.mounts:
		b.add_child(btn({"wing": "Ash dragon", "elk": "Great elk"}.get(m, m.capitalize() + " horse") + ("  ◆" if G.s.mount == m else ""), func() -> void:
			G.s.mount = m
			open_tab("char"), true, CREAM, true))
	if G.s.mounts.is_empty(): b.add_child(label("None. Horses are sold in town squares.", 18, DIM))
	b.add_child(label("Factions", 24, GOLD, true))
	for f: String in Quests.FAC:
		var r: int = G.s.fac.get(f, 0)
		b.add_child(label("%s: %s" % [f, Quests.RANK[r]] + ("   gift: " + Quests.FTXT[f][1] if r >= 3 else "   (gift at Veteran: %s)" % Quests.FTXT[f][1] if r > 0 else "   guildhall in " + String(Quests.city(Quests.FAC.find(f)).name)), 18, CREAM if r > 0 else DIM))

# ---------- containers and shops ----------
func loot(title: String, L: Array, done: Callable) -> void:
	tab = "loot"
	on_close = done
	_loot(title, L, done)

func _loot(title: String, L: Array, done: Callable) -> void:
	on_close = Callable()
	if L.is_empty():
		close()
		done.call()
		return
	if hoard: hoard.call(L)
	var sc := root.size
	var v := window(Vector2(560, 660), "", false, "none", true, Vector2(sc.x - 610, maxf(12, (sc.y - 660) * 0.5)))
	if stage: stage.swing = false
	v.add_child(edged(label(title, 32, GOLD, true, true)))
	on_close = done
	var l := GridContainer.new()
	l.columns = 2
	l.add_theme_constant_override("h_separation", 12)
	l.add_theme_constant_override("v_separation", 12)
	v.add_child(scroll(l))
	var first: Button = null
	for i: Dictionary in L.duplicate():
		var t: String = "%d gold" % i.c if i.get("id", "") == "gold" else Items.name(i)
		var b := btn("", func() -> void:
			L.erase(i)
			G.game.give(i)
			_loot(title, L, done))
		_niche(b, i, Vector2(248, 238), 178, 21, t)
		if first == null: first = b
		l.add_child(b)
	var h := hbox()
	v.add_child(h)
	var all := func() -> void:
		for i: Dictionary in L.duplicate(): G.game.give(i)
		L.clear()
		close()
	for a: Array in [["Take all (E)", all], ["Leave", close]]:
		var b := btn(a[0], a[1])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if a[0] != "Leave":
			var sk := Shortcut.new()
			var e := InputEventKey.new()
			e.physical_keycode = KEY_E
			sk.events = [e]
			b.shortcut = sk
			b.shortcut_in_tooltip = false
		h.add_child(b)

func _plain(t: String) -> String:
	var r := RegEx.create_from_string("\\[[^\\]]*\\]")
	return r.sub(t, "", true)

const STOCK := {"merchant": ["gear", "hp1", "hp1", "mp1", "sp1", "arrow", "pick", "bread", "rod", "pickaxe", "hatchet", "cloth", "leather", "tmap", "salt", "book"], "smith": ["weapon", "sore", "ore", "weapon", "weapon", "weapon", "armor", "armor", "armor", "armor", "arrow", "ingot", "steel", "ore", "pickaxe", "hatchet"], "alchemist": ["hp1", "hp1", "hp2", "mp1", "mp2", "sp1", "might", "ward", "swift", "unseen", "firep", "petal", "glowcap", "silk", "venom"], "tailor": ["cloth_", "cloth_", "cloth_", "light", "light", "light", "jewel", "cloth", "leather"], "mage": ["tome", "tome", "tome", "tome", "tome", "scroll", "scroll2", "scroll3", "crystal", "mp1", "mp2", "staff"], "innkeeper": ["bread", "cheese", "apple", "ale", "mead", "stew", "steak", "wheat", "salt", "meat"], "pedlar": ["gear", "gear", "jewel", "hp1", "mp1", "tmap", "scroll", "book", "crystal", "pick"], "jeweller": ["jewel", "jewel", "jewel", "jewel", "ruby", "sapphire", "emerald", "amethyst"]}
const ROLE := {"smith_in": "smith", "clothier": "tailor", "trader": "merchant", "shop": "merchant", "herbalist": "alchemist", "barkeep": "innkeeper", "keeper": "innkeeper", "stall": "merchant", "guildmaster": "mage"}
func stock_role(r: String) -> String:
	r = ROLE.get(r, r)
	return r if STOCK.has(r) else ""

func stock(id: String, role: String, lv: int) -> Dictionary:
	var c: Dictionary = G.s.stock.get(id, {})
	if not c.is_empty() and c.day + 2 > G.day(): return c
	var r := G.rng
	var L: Array = []
	var l := maxi(lv, int(G.s.lv * 0.8))
	for t: String in STOCK[role]:
		match t:
			"gear": L.append(Items.gear(l, r))
			"weapon": L.append(Items.weapon(G.pick(Items.WT.keys()), Items.pick_mat(Items.WM, l, r), mini(3, Items.roll_q(r)), l, r))
			"armor": L.append(Items.armor(G.pick(Items.SLOTS.keys()), Items.pick_mat(Items.AM, l, r), mini(3, Items.roll_q(r)), l, r))
			"cloth_": L.append(Items.armor(G.pick(["head", "chest", "hands", "legs", "feet"]), "Cloth", r.randi_range(1, 3), l, r))
			"light": L.append(Items.armor(G.pick(["head", "chest", "hands", "legs", "feet"]), "Leather" if l < 11 else "Leafsilver", r.randi_range(0, 3), l, r))
			"jewel": L.append(Items.jewel(r.randi_range(1, 3), l, r))
			"tome": L.append(Items.tome(Magic.random_spell(l + 3, r)))
			"staff": L.append(Items.weapon(G.pick(["staff", "wand"]), Items.pick_mat(Items.WM, l, r), r.randi_range(1, 3), l, r))
			"book": L.append(Items.book(r))
			_:
				if Items.D.has(t): L.append(Items.stack(t, 30 if t == "arrow" else 1 if Items.D[t].k in ["tool", "map", "gem"] else r.randi_range(2, 5)))
	c = {"day": G.day(), "L": L, "gold": 200 + l * 60 + r.randi() % 200}
	G.s.stock[id] = c
	return c

func shop(m: Mob, role: String) -> void:
	book = false
	tab = "shop"
	talking = m
	var c := stock(m.npc.id, role, m.lv)
	var disp: int = G.s.mem.get(m.npc.id, {"disp": 0}).disp
	var v := window(Vector2(1180, 740), m.nm)
	v.add_child(label("Your gold %d          Their gold %d" % [G.s.gold, c.gold], 20, GOLD, true, true))
	var h := hbox(18)
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(h)
	for buy: bool in [true, false]:
		var col := vbox(4)
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(col)
		col.add_child(label("Buy" if buy else "Sell", 22, GOLD, true))
		var l := vbox(3)
		col.add_child(scroll(l))
		for i: Dictionary in sorted(c.L if buy else G.s.inv):
			if not buy and (Items.kind(i) == "quest" or worn(i)): continue
			var pr: int = G.game.price(i, buy, disp)
			var b := ibtn(i, "%s     %d" % [Items.name(i), pr], func() -> void:
				if buy:
					if G.s.gold < pr: return
					G.s.gold -= pr
					c.gold += pr
					G.game.give(Items.stack(i.id, 1) if i.has("id") else i, true)
				else:
					if c.gold < pr: return
					G.s.gold += pr
					c.gold -= pr
					var one: Dictionary = Items.stack(i.id, 1) if i.has("id") else i
					var put := false
					for j: Dictionary in c.L:
						if one.has("id") and j.get("id", "") == one.id:
							j.c += 1
							put = true
					if not put: c.L.append(one.duplicate(true))
					G.game.remove_item(i)
				if buy:
					if i.has("id"):
						i.c -= 1
						if i.c <= 0: c.L.erase(i)
					else: c.L.erase(i)
				G.sfx("coin", Vector3.INF, -6)
				G.player.gain("speech", 2 + pr * 0.02)
				shop(m, role), (G.s.gold if buy else c.gold) >= pr, Items.col(i))
			b.tooltip_text = _plain(stats_text(i, rival(i)))
			l.add_child(b)
	v.add_child(btn("Done", func() -> void: talk(m)))

func stash() -> void:
	book = false
	tab = "stash"
	var v := window(Vector2(1100, 700), "Your Chest")
	var h := hbox(18)
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(h)
	for mine: bool in [true, false]:
		var col := vbox(4)
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(col)
		col.add_child(label("Carried" if mine else "Stored", 22, GOLD, true))
		var l := vbox(3)
		col.add_child(scroll(l))
		for i: Dictionary in sorted(G.s.inv if mine else G.s.stash):
			if mine and worn(i): continue
			l.add_child(ibtn(i, Items.name(i), func() -> void:
				if mine:
					G.s.inv.erase(i)
					G.s.stash.append(i)
				else:
					G.s.stash.erase(i)
					G.game.give(i, true)
				stash(), true, Items.col(i)))
	v.add_child(btn("Done", close))

# ---------- talk ----------
const RUMOR := ["Three braziers in the old crypts. Light all of them and a wall moves, they say.", "Giants keep treasure by their fires. They also keep fires by their treasure, so mind yourself.", "Old Mother Bramble hates lightning. Everything in that forest does.", "A miller's boy found a map in a dead man's coat. Dug up more gold than the mill is worth.", "The guildmaster in the city takes anyone who can hold a blade and a promise.", "Lightning is worse in the rain. My brother-in-law can't tell you himself.", "If a chest is locked and you are patient, it is not locked.", "Horses hate the Withered Lands. Horses are wise.", "There is a house for sale here, if you have twelve hundred gold and no better sense.", "Wolves go for the slow one. Do not be the slow one.", "Read the shrines. Someone made each of them for a reason."]
var face_cam: Camera3D

func _face(m: Mob) -> void: # look the speaker in the eye
	if m == null or G.player == null or not m.is_inside_tree(): return
	var v := (G.player.global_position - m.global_position) * Vector3(1, 0, 1)
	v = v.normalized() if v.length() > 0.1 else -m.global_basis.z
	m.rotation.y = atan2(-v.x, -v.z)
	if face_cam == null:
		face_cam = Camera3D.new()
		G.game.add_child(face_cam)
		face_cam.near = 0.06
		face_cam.fov = 46
	face_cam.far = G.player.cam.far
	var head := m.global_position + Vector3(0, m.tall * 0.92, 0)
	var k := clampf(m.tall / 1.8, 0.7, 2.6)
	var r := v.rotated(Vector3.UP, 0.32)
	face_cam.global_position = head + r * 1.5 * k + Vector3(0, -0.02, 0)
	face_cam.look_at(head + Vector3(0, -0.29 * k, 0))
	face_cam.make_current()
	G.player.rig.visible = false

func _unface() -> void:
	if face_cam and face_cam.current and is_instance_valid(G.player):
		G.player.cam.make_current()
		G.player.rig.visible = true

func _bare() -> void:  # words straight on the living world: no board, no book, nothing out of focus
	if win:
		win.queue_free()
		root.remove_child(win)
	if stage:
		stage.clear()
		stage.board_key = ""
		stage.on(false)
	if haze: haze.visible = false
	inky = false
	on_page = ""
	win = Control.new()
	win.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(win)
	win.size = root.size
	open_win = true
	closable = true
	get_tree().paused = false
	G.hold_mouse(false)
static func edged(l: Label) -> Label:  # letters that can be read on any background
	l.add_theme_color_override("font_outline_color", Color(0.02, 0.015, 0.01, 0.95))
	l.add_theme_constant_override("outline_size", 7)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	l.add_theme_constant_override("shadow_offset_y", 3)
	return l
func _dusk(r: Rect2, a: Color, b: Color, down := true) -> void:  # a soft shadow for the words to stand on
	var t := TextureRect.new()
	var gt := GradientTexture2D.new()
	var gr := Gradient.new()
	gr.set_color(0, a)
	gr.set_color(1, b)
	gt.gradient = gr
	gt.width = 8
	gt.height = 256
	gt.fill_to = Vector2(0, 1) if down else Vector2(1, 0)
	t.texture = gt
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	win.add_child(t)
	t.position = r.position
	t.size = r.size
func _answer(t: String, f: Callable, on: bool) -> Button:  # one answer: a lit strip that glows when you point at it
	var b := btn(t, f, on, Color(1, 0.96, 0.86), true)
	b.set_meta("flat", 1)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.add_theme_font_override("font", font(true))
	b.add_theme_font_size_override("font_size", 23)
	b.add_theme_color_override("font_outline_color", Color(0.02, 0.015, 0.01, 0.9))
	b.add_theme_constant_override("outline_size", 5)
	for s: Array in [["normal", Color(0.07, 0.055, 0.04, 0.80), Color(0.80, 0.60, 0.26)], ["hover", Color(0.62, 0.40, 0.10, 0.95), Color(1.0, 0.88, 0.5)], ["pressed", Color(0.45, 0.28, 0.07, 0.95), Color(1, 0.9, 0.6)], ["disabled", Color(0.05, 0.05, 0.05, 0.6), Color(0.3, 0.3, 0.3)]]:
		var st := StyleBoxFlat.new()
		st.bg_color = s[1]
		st.border_color = s[2]
		st.border_width_left = 6
		st.set_corner_radius_all(5)
		st.shadow_color = Color(0, 0, 0, 0.45)
		st.shadow_size = 5
		st.shadow_offset = Vector2(0, 3)
		st.set_content_margin_all(9)
		st.content_margin_left = 18
		b.add_theme_stylebox_override(s[0], st)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for s: String in ["font_hover_color", "font_pressed_color"]: b.add_theme_color_override(s, Color.WHITE)
	return b
func say_win(m: Mob, text: String, opts: Array, name_ := "", vo := []) -> void:
	book = false
	talking = m
	_face(m)
	tab = ""
	_bare()
	var sc := root.size
	var who: String = name_ if name_ != "" else m.nm if m else "The choice is yours"
	var l := vbox(8)
	var W := 500.0
	if m == null:  # a story: clear words in the middle of a darkened world
		_dusk(Rect2(Vector2.ZERO, sc), Color(0, 0, 0, 0.62), Color(0, 0, 0, 0.62))
		var mid := vbox(26)
		mid.position = Vector2(sc.x * 0.5 - 480, sc.y * 0.24)
		mid.size = Vector2(960, 0)
		win.add_child(mid)
		mid.add_child(edged(label(who, 46, Color(1, 0.84, 0.48), true, true)))
		mid.add_child(edged(label(text, 32, Color(1, 0.98, 0.93), true, true, true)))
		mid.modulate.a = 0.0
		mid.create_tween().tween_property(mid, "modulate:a", 1.0, 0.5)
	else:
		_dusk(Rect2(0, sc.y - 330, sc.x, 330), Color(0, 0, 0, 0), Color(0, 0, 0, 0.86))
		var tx_ := vbox(6)
		tx_.alignment = BoxContainer.ALIGNMENT_END
		tx_.position = Vector2(56, sc.y - 330)
		tx_.size = Vector2(sc.x - W - 150, 290)
		win.add_child(tx_)
		tx_.add_child(edged(label(who, 32, Color(1, 0.84, 0.48), true)))
		tx_.add_child(edged(label(text, 26, Color(1, 0.98, 0.93), true, false, true)))
	if m and m.rig: m.rig.refine()
	G.voice.say(m, text, false, vo)
	var s_ := scroll(l)
	win.add_child(s_)
	s_.size = Vector2(W, 100)
	var place := func() -> void:
		if not is_instance_valid(s_): return
		var h := minf(l.get_combined_minimum_size().y + 4, sc.y * 0.62)
		s_.size = Vector2(W, h)
		s_.position = Vector2(sc.x - W - 48, sc.y - h - 40)
	l.minimum_size_changed.connect(place)
	place.call_deferred()
	var i := 0
	for o: Array in opts:
		i += 1
		var tx: String = o[0]
		var b := _answer("%d.  %s" % [i, tx], func() -> void:
			if opts.size() > 1 and G.cfg.get("mine", true): G.voice.hero(tx)
			o[1].call(), o.size() < 3 or o[2])
		if opts.size() > 1 and G.cfg.get("mine", true):  # answers can be heard before they are chosen
			if opts.size() < 5: G.voice.ready_hero(tx)
			b.mouse_entered.connect(func() -> void:
				if not G.voice.busy() and not b.disabled: G.voice.hero(tx))
		if i < 10:
			var s := Shortcut.new()
			var e := InputEventKey.new()
			e.physical_keycode = (KEY_0 + i) as Key
			s.events = [e]
			b.shortcut = s
			b.shortcut_in_tooltip = false
		l.add_child(b)

func pages(m: Mob, say: Array, end: Callable, name_ := "", i := 0) -> void:
	say_win(m, say[i], [["Continue" if i < say.size() - 1 else "I understand", func() -> void:
		if i < say.size() - 1: pages(m, say, end, name_, i + 1)
		else: end.call()]], name_)
	if i < say.size() - 1: G.voice.fetch(m, say[i + 1])

func convo(m: Mob, L: Array, end: Callable, name_ := "") -> void:  # plays a scene of the campaign, see camp.gd
	var i := 0
	while i < L.size() and not Camp.cond(L[i])[0]: i += 1
	if i >= L.size():
		end.call()
		return
	var sp := Camp.speaker(Camp.cond(L[i])[1])
	var j := i + 1
	var o: Array = []
	while j < L.size():  # the answers to this line, if it has any
		var c := Camp.cond(L[j])
		if not c[1].begins_with(">"):
			if c[0]: break
			j += 1
			continue
		if c[0]: o.append(c[1].substr(1).strip_edges())
		j += 1
	var rest := L.slice(j)
	var opts: Array = []
	for x: String in o:
		var c := Camp.cond(x)
		if not c[0]: continue
		var a: PackedStringArray = c[1].split("|", true, 2)
		var say: Array = Array(a[2].split("~")).map(func(t: String) -> String: return t.strip_edges()) if a.size() > 2 else []
		opts.append([a[0].strip_edges(), func() -> void:
			Camp.mark(a[1] if a.size() > 1 else "")
			convo(m, say + rest, end, name_)])
	if opts.is_empty(): opts = [["Continue" if rest.any(func(l: String) -> bool: return Camp.cond(l)[0]) else "I understand", func() -> void: convo(m, rest, end, name_)]]
	say_win(m, sp[1], opts, sp[0] if sp[0] != "" else name_, Voice.by_name(sp[0]) if sp[0] != "" else [])
	if m == null: closable = false

func talk(m: Mob) -> void:
	var n: Dictionary = m.npc
	if n.role == "ally":
		_ally(m)
		return
	if not G.s.mem.has(n.id): G.s.mem[n.id] = {"met": 0, "disp": 0}
	if n.role == "needy" and Quests.talk_stage(n).is_empty():
		Plight.talk(m)
		return
	var mem: Dictionary = G.s.mem[n.id]
	if mem.disp < -60:
		say_win(m, "I have nothing to say to you.", [["Leave", close]])
		return
	var q := Quests.talk_stage(n)
	if not q.is_empty():
		var s := Quests.cur(q)
		if q.id == "learn" and q.st == 0:
			say_win(m, s.say[0], [["Who are you?", func() -> void: say_win(m, s.say[1], [["Yes. Show me everything.", func() -> void:
				close()
				Quests.advance(q)], ["I know how to do all that. Where do I go?", func() -> void: Learn.leave(m)]])]])
			return
		if s.get("opts", []).is_empty():
			convo(m, s.say, func() -> void:
				close()
				Quests.advance(q))
			return
		var many: bool = not s.get("opts", []).is_empty() and s.say.size() > 1
		pages(m, s.say.slice(0, -1) if many else s.say, func() -> void:
			if s.get("opts", []).is_empty():
				close()
				Quests.advance(q)
			else:
				var o: Array = []
				for x: Array in s.opts:
					o.append([x[0], func() -> void:
						G.s.flags[x[1]] = 1
						say_win(m, x[2], [["Farewell", func() -> void:
							close()
							Quests.advance(q)]])])
				say_win(m, s.say[-1], o))
		return
	mem.met += 1
	var hs := absi(hash(n.id))
	var hi: String = ["Well met, stranger.", "Good day to you, traveller.", "A new face. We do not get many.", "Come closer, I do not bite. Not before supper.", "You have the look of the road about you.", "Hail and be welcome.", "Mind the step. Everyone forgets the step.", "Ah. I thought you were somebody else.", "What brings you to these parts?", "Speak up, friend, I am listening."][hs % 10] if mem.met <= 1 else ["Back again? Good.", "There you are! Sit, sit.", "My favourite stranger."][hs % 3] if mem.disp > 15 else ["You again.", "Back so soon?", "Still in one piece, I see.", "What is it this time?"][hs % 4]
	match n.role:
		"guard": hi = "Keep your blade sheathed inside the walls."
		"ruler": hi = "Speak. The realm does not wait."
		"lord": hi = ["Welcome to my hall. Wipe your boots.", "A guest! Sit, if you can find a chair that holds.", "My family has kept this keep for nine generations. The roof leaks in all of them.", "You may look at everything and touch most of it."][hs % 4]
		"survivor": hi = "The road runs west. Do not sleep near it."
		"adventurer": hi = "%s. %s, for hire. %s" % [m.nm, n.ad.cls.capitalize(), {"loyal": "I do not leave people behind.", "greedy": "I do not work for thanks.", "grim": "I have buried better company than this.", "merry": "Buy the first round and I am half hired already."}[n.ad.mood]]
		"priest": hi = "The light finds everyone eventually."
		"guildmaster": hi = Quests.FTXT[Quests.FAC[n.region]][0]
		"pedlar": hi = "Mind the wheel. Rare goods, honest dirt."
		"driver": hi = ["Climb up. She pulls to the left, so I lean to the right.", "Dry seats, a clean blanket, and I only sing if you ask me.", "Where to? If there is a road, I know somebody who fell off it."][hs % 3]
		"ostler": hi = ["Look at those legs. The horse, not me.", "Every one of them is honest. I am a horse dealer, so take that as you like.", "Let them smell your hand first. That is manners."][hs % 3]
		"veteran": hi = "Still in one piece? Good. That is most of it."
	var o: Array = []
	if n.role == "veteran" and Learn.active(): o.append(["I know the rest already. Where do I go?", func() -> void: Learn.leave(m)])
	if n.role == "driver": o.append(["Take me somewhere.", func() -> void: carriage(m)])
	if n.role == "ostler": o.append(["Show me your horses.", horses])
	if n.role == "guard" and not G.on or n.role == "guard" and not m.remote: o.append(["Fancy a friendly fight? Just for sport.", func() -> void:
		if G.s.bounty > 0:
			say_win(m, "With you? There is a price on your head. Settle that first.", [["Fair.", close]])
			return
		var F := func(k: int) -> Callable: return func() -> void:
			close()
			G.game.spar(m, k)
		say_win(m, ["Ha! I was hoping somebody would ask. My feet have gone to sleep. How hard shall I hit?", "A friendly fight? Finally. Nobody dies, nobody tells the captain. How do you want it?", "With pleasure. Swords, manners, and no biting. How hard?"][hs % 3], [["Go easy on me.", F.call(0)], ["A fair fight.", F.call(1)], ["Show me everything you have.", F.call(2)], ["Another time.", close]])])
	var tale := Tales.offer(n)
	if not tale.is_empty():
		o.append(["You look as if something is on your mind.   ◆ %s" % tale.n, func() -> void:
			var qq := Tales.build(tale, n.id)
			var ask: Array = Array(Tales.names(tale.ask, G.world.places[tale.p]).split("~"))
			var yes := func() -> void: say_win(m, ask[-1], [["I will do it.   (%d gold, about level %d)" % [qq.gold, Tales.level(tale)], func() -> void:
				close()
				Quests.start(qq)], ["Not now.", close]])
			if ask.size() > 1: pages(m, ask.slice(0, -1), yes)
			else: yes.call()])
	var sr := stock_role(n.role)
	if sr != "": o.append(["Show me what you have for sale.", func() -> void: shop(m, sr)])
	if sr == "innkeeper": o.append(["I need a room. (10 gold)", func() -> void:
		if G.s.gold >= 10:
			G.s.gold -= 10
			sleep()
		else: say_win(m, "Beds cost money. Straw is free. That way.", [["Leave", close]])])
	if n.role == "adventurer":
		var fee: int = n.ad.fee + G.s.lv * 10
		var here := false
		for a: Dictionary in G.s.allies:
			if a.seed == n.ad.seed: here = true
		if not here:
			o.append(["Travel with me. (%d gold)" % fee, func() -> void:
				if G.s.allies.size() >= 3: say_win(m, "You have company enough already. Four is a party. Five is a parade.", [["Fair.", close]])
				elif G.s.gold < fee: say_win(m, "Come back with a heavier purse.", [["Leave", close]])
				else:
					G.s.gold -= fee
					var a: Dictionary = n.ad.duplicate(true)
					G.s.allies.append(a)
					m.remove()
					close()
					G.game.spawn_ally(a)
					banner(a.name, "has joined you")
					G.sfx("quest")])
	if n.role == "guildmaster":
		var f: String = Quests.FAC[n.region]
		var r: int = G.s.fac.get(f, 0)
		if r == 0: o.append(["I want to join the %s." % f, func() -> void:
			G.s.fac[f] = 1
			banner(f, "You are now an Initiate")
			talk(m)])
		elif G.s.q.has("fac_" + f): o.append(["About my contract...", func() -> void: say_win(m, "It is not finished. You would look more pleased.", [["Leave", close]])])
		elif r < 5: o.append(["Give me a contract. (%s)" % Quests.RANK[r], func() -> void:
			var qq := Quests.side(m.global_position if not G.inside else G.game.stack[0].out, G.rng, {"id": "fac_" + f, "fac": f})
			close()
			Quests.start(qq)])
	if n.role == "priest":
		o.append(["Heal me, please.", func() -> void:
			G.player.hp = G.player.mhp
			G.player.fx.erase("poison")
			G.sfx("heal")
			say_win(m, "There. Try to keep it that way.", [["Thank you.", close]])])
		if G.s.bounty > 0: o.append(["I want to atone. (%d gold)" % G.s.bounty, func() -> void:
			if G.s.gold >= G.s.bounty:
				G.s.gold -= G.s.bounty
				G.s.bounty = 0
				say_win(m, "It is forgiven. Not forgotten. Forgiven.", [["Thank you.", close]])
			else: say_win(m, "The light is patient. The magistrate is not. Come back with the coin.", [["Leave", close]])])
	if n.role in ["mage", "guildmaster"]: o.append(["Teach me a spell. (%d gold)" % (90 + G.s.lv * 12), func() -> void:
		var c: int = 90 + G.s.lv * 12
		if G.s.gold < c: say_win(m, "Knowledge has a price, and that is not it.", [["Leave", close]])
		else:
			G.s.gold -= c
			close()
			G.game.learn(Magic.random_spell(G.s.lv + 2, G.rng))])
	if n.role not in ["guard", "ruler", "survivor", "pedlar", "guildmaster", "driver", "ostler", "veteran"]:
		var k := "job_" + String(n.id)
		if int(G.s.flags.get(k, -9)) + 3 <= G.day(): o.append(["Do you need help with anything?", func() -> void:
			var qq := Quests.side(m.global_position if not G.inside else G.game.stack[0].out, G.rng, {"npc": n.id})
			say_win(m, qq.d + " I can pay %d gold." % qq.gold, [["I will do it.", func() -> void:
				G.s.flags[k] = G.day()
				close()
				Quests.start(qq)], ["Not now.", close]])])
	o.append(["What news is there?", func() -> void: say_win(m, _news(m), [["I see.", func() -> void: talk(m)]])])
	var pk := "pers%s_%d" % [n.id, G.day()]
	if n.role != "guard" and mem.disp < 60 and not G.s.flags.has(pk): o.append(["Flatter them. (Good Words)", func() -> void:
		G.s.flags[pk] = 1
		if G.rng.randf() < 0.45 + G.player.sk("speech") * 0.006 + G.player.pk("pers"):
			G.game.remember(n.id, 14)
			G.player.gain("speech", 20)
			say_win(m, "Oh. Well. That is kind of you. Come by any time.", [["Farewell.", close]])
		else:
			G.game.remember(n.id, -4)
			G.player.gain("speech", 7)
			say_win(m, "Does that usually work?", [["Farewell.", close]])])
	o.append(["Farewell.", close])
	say_win(m, hi, o)

func _news(m: Mob) -> String:
	var a: Array = [G.pick(RUMOR)]
	for t: Dictionary in Tales.open_at(int(m.npc.get("place", -1))): a.append("The %s has something on their mind. You can see it from across the street. Ask about it." % Tales.ROLE.get(t.who, t.who))
	if G.s.flags.has("crown"): a.append("Goldenreach has bent the knee to Aldermere. My cousin there spits when he says it.")
	if G.s.flags.has("free"): a.append("The Free Cities march beside the Queen, not behind her. There will be trouble over that. Later.")
	if G.s.flags.has("notes"): a.append("The healers have something new for the grey fever. Nobody will say where it came from.")
	for b: String in G.s.bosses:
		if Mobs.M.has(b): a.append("They say %s is dead. They say it was one person." % Mobs.M[b].n)
	var p := Quests.near(["dungeon", "camp", "giant", "nest"], G.player.global_position if not G.inside else G.game.stack[0].out, 0, G.rng.randi() + 1)
	if not p.is_empty() and G.rng.randf() < 0.5:
		G.s.disc[str(p.id)] = G.s.disc.get(str(p.id), 0)
		return "You want trouble? Try %s. I will mark it on your map." % p.name
	if m.npc.role == "guard": return "Quiet watch. I do not trust it."
	return G.pick(a)

func _ally(m: Mob) -> void:
	var a := m.ally
	var stay: bool = a.get("stay", false)
	say_win(m, {"loyal": "I am with you.", "greedy": "Is this about money?", "grim": "Say it.", "merry": "You look like someone with a plan. Or wind."}[a.mood], [["Follow me." if stay else "Wait here.", func() -> void:
		a.stay = not stay
		close()], ["Tell me about yourself.", func() -> void:
		var t: String = {"loyal": "I was a sergeant at Watch's End. I came home early. No one else did. So now I stand next to people.", "greedy": "I had a shop in Goldenreach. It burned. Insurance is a lie told by men in soft hats. I am starting again, one purse at a time.", "grim": "I dug graves in the Withered Lands. After the third week they were digging themselves out. I changed trades.", "merry": "I have been thrown out of every tavern from Saltspire to Stormhall. I am doing the rest of the realm now."}[a.mood]
		if a.like > 40: t += "\n\nI have not told many people that. I am glad it was you."
		say_win(m, t, [["I am glad you are here.", func() -> void:
			if not G.s.flags.has("bond%d" % a.seed):
				G.s.flags["bond%d" % a.seed] = 1
				a.like += 8
			close()]])], ["Here, take this. (10 gold)", func() -> void:
		G.s.gold -= 10
		a.like += 3 if a.mood != "greedy" else 6
		close(), G.s.gold >= 10], ["We part ways here.", func() -> void:
		G.s.allies.erase(a)
		close()
		toast(a.name + " heads off down the road.")
		m.remove()], ["Never mind.", close]])

func arrest(g: Mob) -> void:
	var o: Array = [["Pay the fine. (%d gold)" % G.s.bounty, func() -> void:
		G.s.gold -= G.s.bounty
		G.s.bounty = 0
		close()
		toast("Your debt is settled."), G.s.gold >= G.s.bounty], ["Take me to the gaol.", func() -> void:
		close()
		G.game.jail()], ["Never.", func() -> void:
		close()
		G.game.crime("assault", 40, g)]]
	if G.player.sk("speech") >= 10: o.insert(1, ["You have the wrong person. (Good Words)", func() -> void:
		if G.rng.randf() < 0.25 + G.player.sk("speech") * 0.007 + G.player.pk("pers"):
			G.s.bounty = 0
			G.player.gain("speech", 40)
			say_win(g, "Hm. The drawing does look more like a goat. On your way.", [["Good day.", close]])
		else: say_win(g, "I have heard that one. Coin or cell.", [["Pay.", func() -> void:
			close()
			if G.s.gold >= G.s.bounty:
				G.s.gold -= G.s.bounty
				G.s.bounty = 0
			else: G.game.jail()], ["Cell, then.", func() -> void:
			close()
			G.game.jail()]])])
	say_win(g, "Stop there. You owe the realm %d gold for your crimes." % G.s.bounty, o)
	closable = false

func story_text(name_: String, say: Array) -> void:
	pages(null, say, close, name_)

func story(q: Dictionary) -> void: # a decision made alone
	book = false
	if not G.game.playing or not G.s.q.has(q.id): return
	var s := Quests.cur(q)
	if not s.has("opts"):
		convo(null, s.say, func() -> void:
			close()
			Quests.advance(q), "An echo")
		return
	var o: Array = []
	for x: Array in s.opts:
		o.append([x[0], func() -> void:
			G.s.flags[x[1]] = 1
			say_win(null, x[2], [["...", func() -> void:
				close()
				Quests.advance(q)]], "")])
	pages(null, s.say, func() -> void:
		say_win(null, s.say[-1], o, "A choice")
		closable = false, "An echo")
	closable = false

func credits(e: String) -> void:
	var v := window(Vector2(820, 520), Camp.NARR[e], true, "paper")
	var t := "The Walking Mountain has stopped walking.\n\n"
	t += "Goldenreach stands under one crown with Aldermere.\n" if G.s.flags.has("crown") else "Goldenreach stands beside Aldermere, an equal.\n"
	var f: Dictionary = G.s.flags
	t += "The grey fever has a cure, and a history.\n" if f.has("notes") else "Skarn's work died with him.\n"
	t += "The giants sing on the northern road.\n" if f.has("a_giants") else ""
	t += "The little ones of Eldergrove hum in the moss.\n" if f.has("brood_spared") else ""
	t += "Orrin Vale lies in a quiet grave.\n" if f.has("vale_dead") else "Orrin Vale is alive, and still doing sums.\n" if f.has("seven_known") else ""
	t += "Corin Ashby is alive, and has your purse.\n" if f.has("corin_saved") else ""
	t += "\nYou felled %d foes, found %d places and took %d echoes.\n\nThe realm is still there. So are you." % [G.s.kills, G.s.disc.size(), G.s.echo]
	var l := label(t, 22, INK, false, true, true)
	l.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(l)
	v.add_child(btn("Keep exploring", close))

func read(title: String, t: String) -> void:
	tab = "read"
	var v := window(Vector2(620, 560), title, true, "paper")
	var l := label(t, 22, INK, false, false, true)
	l.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(l)
	v.add_child(btn("Close", close))

# ---------- services ----------
func board(id: int) -> void:
	book = false
	tab = "board"
	var k := "board%d" % id
	var b: Dictionary = G.s.stock.get(k, {})
	if b.is_empty() or b.day + 2 <= G.day():
		b = {"day": G.day(), "L": []}
		for i in 5: b.L.append(Quests.side(G.world.places[id].pos, G.rng))
		G.s.stock[k] = b
	var v := window(Vector2(860, 660), "Notice Board", true, "paper")
	var l := vbox(10)
	v.add_child(scroll(l))
	for t: Dictionary in Tales.open_at(id):
		l.add_child(label("◆ " + t.n, 22, INK, true))
		l.add_child(label("%s  Ask the %s." % [Tales.names(t.d, G.world.places[id]), Tales.ROLE.get(t.who, t.who)], 19, INK, false, false, true))
	if b.L.is_empty(): l.add_child(label("Nothing but old nails. New notices go up every other day.", 20, INK))
	for q: Dictionary in b.L:
		l.add_child(label(q.n, 22, INK, true))
		l.add_child(label(q.d, 19, INK, false, false, true))
		l.add_child(btn("Take this work (%d gold)" % q.gold, func() -> void:
			b.L.erase(q)
			close()
			Quests.start(q)))
	v.add_child(btn("Close", close))

func carriage(m: Mob = null) -> void:
	book = false
	tab = "carriage"
	var from: int = int(m.npc.place) if m else -1
	var v := window(Vector2(660, 680), "Where to?")
	var l := vbox(4)
	v.add_child(scroll(l))
	var me := G.player.global_position
	var nearer := func(a: Dictionary, b: Dictionary) -> bool: return a.pos.distance_squared_to(me) < b.pos.distance_squared_to(me)
	var ps: Array = G.world.places.filter(func(p: Dictionary) -> bool: return p.type in ["town", "castle"] and p.sub != "under" and p.id != from)
	ps.sort_custom(nearer)
	ps.resize(mini(ps.size(), 8))
	var cs: Array = G.world.places.filter(func(p: Dictionary) -> bool: return p.type == "city" and p.sub != "under" and p.id != from)
	cs.sort_custom(nearer)
	for q: Array in [["Near here", ps], ["The great cities", cs]]:
		l.add_child(label(q[0], 24, GOLD, true))
		for p: Dictionary in q[1]:
			var c := 4 + int(me.distance_to(p.pos) / 120.0)
			l.add_child(btn("%s, %s     %d gold" % [p.name, G.REG[p.region], c], func() -> void:
				G.s.gold -= c
				close()
				if m: G.game.hire(m, p)
				else: G.game.travel(G.game.gate(p), me.distance_to(p.pos) / 1400.0), G.s.gold >= c, CREAM, true))
	v.add_child(btn("Not today", close))

func horses() -> void:
	tab = "horse"
	var v := window(Vector2(520, 460), "Stable")
	for a: Array in [["bay", "Bay horse", 120], ["grey", "Grey horse", 240], ["black", "Black horse", 380], ["gold", "Golden horse", 650], ["elk", "Great elk", 1100]]:
		var own: bool = a[0] in G.s.mounts
		v.add_child(btn("%s     %s" % [a[1], "owned" if own else "%d gold" % a[2]], func() -> void:
			G.s.gold -= a[2]
			G.s.mounts.append(a[0])
			G.s.mount = a[0]
			toast("Press H outdoors to ride.")
			horses(), not own and G.s.gold >= a[2], CREAM, true))
	v.add_child(btn("Close", close))

func sleep(waiting := false) -> void:
	book = false
	tab = "sleep"
	if G.game.in_fight():
		close()
		toast("You cannot rest with enemies near.")
		return
	var v := window(Vector2(460, 420), "Wait" if waiting else "Sleep")
	for a: Array in [["1 hour", 1.0], ["4 hours", 4.0], ["8 hours", 8.0], ["Until morning", fposmod(7.0 - G.hour(), 24.0)], ["Until nightfall", fposmod(21.0 - G.hour(), 24.0)]]:
		v.add_child(btn(a[0], func() -> void:
			close()
			await fade(true)
			if not G.on: G.s.time += a[1]
			G.player.hp = G.player.mhp if not waiting else minf(G.player.mhp, G.player.hp + G.player.mhp * 0.1 * a[1])
			G.player.mp = G.player.mmp
			G.player.sp = G.player.msp
			if not waiting:
				G.s.rested = G.s.time + 8.0
				toast("You feel rested. Skills improve faster for a while.")
			G.game.save("auto")
			fade(false)))
	v.add_child(btn("Never mind", close))

func rest_menu() -> void:
	var sd: int = G.game.count("seed")
	var o := []
	for i in 2:
		var nm: String = ["Ember Flask (health)", "Star Flask (mana and stamina)"][i]
		o.append(["Deepen the %s: %d sips to %d.  One Memory Seed." % [nm, G.s.flaskm[i], G.s.flaskm[i] + 1], func() -> void:
			G.game.take_item("seed", 1)
			G.s.flaskm[i] += 1
			G.s.flask = G.s.flaskm.duplicate()
			G.sfx("level", Vector3.INF, -6, 1.3)
			rest_menu(), sd > 0 and G.s.flaskm[i] < 9])
	o.append(["Rest for some hours", func() -> void: sleep()])
	o.append(["Stand up", close])
	say_win(null, "You are whole again, and your flasks are full. If you fall, you will wake here.   Memory Seeds: %d" % sd, o, "Memory Fire")

func death() -> void:
	book = false
	tab = ""
	var v := window(Vector2(480, 360), "You have fallen", false, "leather", false)
	v.add_child(label("The echoes scatter. Somewhere, someone remembers you.", 19, DIM, false, true, true))
	var best := ""
	var bs := ""
	for s: String in ["auto", "quick", "slot1", "slot2", "slot3"]:
		var p: Dictionary = G.game.peek(s)
		if not p.is_empty() and String(p.get("stamp", "")) > bs:
			bs = p.stamp
			best = s
	if G.on: v.add_child(label("Another player can help you up, if one reaches you.", 17, CREAM, false, true, true))
	if G.deeds.kind() in ["raid", "run", "bout"]: v.add_child(btn("Stand up again at the entrance" if G.deeds.kind() != "raid" else "Stand up again at the nearest fire of this raid", func() -> void: G.deeds.stand(G.deeds.checkpoint())))
	if not G.on: v.add_child(btn("Load the last save", func() -> void: G.game.load_game(best), best != ""))
	v.add_child(btn("Wake at the last memory fire (lose a tenth of your gold)", func() -> void:
		close()
		G.game.revive()))
	v.add_child(btn("Quit to menu", func() -> void:
		close()
		if G.on: G.net.leave()
		else: G.game.to_menu()))

# ---------- crafting ----------
func cost_text(c: Dictionary) -> String:
	var a := PackedStringArray()
	for k: String in c: a.append("%s %d/%d" % [Items.D[k].n, G.game.count(k), c[k]])
	return ", ".join(a)

func craft(st: String, page := "") -> void:
	book = false
	tab = "craft"
	var title: String = {"forge": "Forge", "alchemy": "Brewing", "cook": "Cooking", "enchant": "Rune Craft"}[st]
	var v := window(Vector2(980, 720), title)
	if st == "forge":
		if page == "": page = "smelt"
		var row := hbox(6)
		v.add_child(row)
		for a: Array in [["smelt", "Materials"], ["weapon", "Weapons"], ["armor", "Armour"], ["up", "Improve"]]:
			var b := btn(a[1], func() -> void: craft(st, a[0]))
			b.toggle_mode = true
			b.button_pressed = page == a[0]
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(b)
	var l := vbox(4)
	v.add_child(scroll(l))
	var skill: String = {"forge": "smithing", "alchemy": "alchemy", "cook": "cooking", "enchant": "enchanting"}[st]
	if st in ["alchemy", "cook"] or page == "smelt":
		for r: Array in G.game.RC[page if page == "smelt" else st]:
			var ok: bool = G.game.can(r[2])
			l.add_child(btn("%s%s      %s" % [Items.D[r[0]].n, " x%d" % r[1] if r[1] > 1 else "", cost_text(r[2])], func() -> void:
				G.game.pay(r[2])
				var n: int = r[1]
				if st == "alchemy" and G.rng.randf() < G.player.pk("brew"): n *= 2
				G.game.give(Items.stack(r[0], n))
				G.player.gain(skill, 14 + Items.D[r[0]].v * 0.15)
				G.sfx("anvil" if st == "forge" else "splash", Vector3.INF, -6)
				craft(st, page), ok, CREAM, true))
	elif page in ["weapon", "armor"]:
		var tb: Dictionary = Items.WM if page == "weapon" else Items.AM
		for m: String in tb:
			if not G.game.MC.has(m): continue
			var mc: Array = G.game.MC[m]
			if G.player.pk("smith") < mc[1]: 
				l.add_child(label("%s work needs a smithing perk" % m, 17, DIM))
				continue
			l.add_child(label(m, 21, GOLD, true))
			for t: String in (Items.WT if page == "weapon" else Items.SLOTS):
				var amt: int = maxi(1, int((2 + Items.WT[t][5] / 5.0) if page == "weapon" else 1 + Items.SLOTS[t][2] * 2))
				var c := {mc[0]: amt}
				if mc[0] != "leather" and mc[0] != "cloth": c["leather"] = 1
				var nm: String = m + " " + (Items.WT[t][0] if page == "weapon" else Items.SLOTS[t][0 if tb[m][5] else 1])
				l.add_child(btn("%s      %s" % [nm, cost_text(c)], func() -> void:
					G.game.pay(c)
					var q := 1 if G.rng.randf() * 100 < G.player.sk("smithing") else 0
					G.game.give(Items.weapon(t, m, q, G.s.lv) if page == "weapon" else Items.armor(t, m, q, G.s.lv))
					G.player.gain(skill, 22 + tb[m][4] * 5)
					G.sfx("anvil")
					craft(st, page), G.game.can(c), CREAM, true))
	elif page == "up":
		var cap := 1 + int(G.player.sk("smithing") / 10.0)
		l.add_child(label("Each level adds 12%% strength. Your skill allows up to +%d." % cap, 18, DIM))
		for i: Dictionary in sorted(G.s.inv):
			if i.get("k", "") not in ["weapon", "armor"] or i.t in ["ring", "amulet"]: continue
			var u: int = i.get("up", 0)
			var c := {G.game.MC.get(i.m, ["steel"])[0]: 1 + u}
			l.add_child(ibtn(i, "%s      %s" % [Items.name(i), cost_text(c)], func() -> void:
				G.game.pay(c)
				i.up = u + 1
				G.player.recalc()
				G.player.gain(skill, 20 + u * 8)
				G.sfx("anvil")
				craft(st, page), u < cap and G.game.can(c), Items.col(i)))
	else:
		l.add_child(label("One echo crystal and one gem bind an enchantment to an item that has none.", 18, DIM))
		var gems := {"ruby": ["fire", "hp"], "sapphire": ["frost", "mp"], "emerald": ["poison", "sp"], "amethyst": ["shock", "spell"], "diamond": ["holy", "crit"]}
		for i: Dictionary in sorted(G.s.inv):
			if i.get("k", "") not in ["weapon", "armor"] or not i.e.is_empty(): continue
			l.add_child(label(Items.name(i), 19, Items.col(i), true))
			var row := hbox(5)
			l.add_child(row)
			for g: String in gems:
				var e: String = gems[g][0 if i.k == "weapon" else 1]
				var c := {"crystal": 1, g: 1}
				var b := btn(Items.D[g].n, func() -> void:
					G.game.pay(c)
					var tbl: Dictionary = Items.WE if i.k == "weapon" else Items.AE
					i.e[e] = int(tbl[e][2] * (1.0 + G.player.sk("enchanting") * 0.03 + G.s.lv * 0.03) * (1.0 + G.player.pk("ench")))
					i.n += " " + tbl[e][0]
					i.q = maxi(i.q, 1)
					G.player.gain(skill, 34)
					G.player.recalc()
					G.sfx("heal", Vector3.INF, -3, 0.7)
					craft(st), G.game.can(c))
				b.tooltip_text = "Adds " + (Items.WE if i.k == "weapon" else Items.AE)[e][1].trim_prefix("% ")
				b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				row.add_child(b)
		l.add_child(label("Echo crystals %d     " % G.game.count("crystal") + cost_text({"ruby": 1, "sapphire": 1, "emerald": 1, "amethyst": 1, "diamond": 1}), 17, DIM))
	v.add_child(btn("Done", close))

# ---------- lock picking: stop the sweeping pick inside the notch, once per pin ----------
func lockpick(lv: int, at := Vector3.INF, front := Vector3.ZERO) -> bool:  # no window: you kneel down and pick the lock itself
	var p := G.player
	if front == Vector3.ZERO: front = Basis(Vector3.UP, p.yaw) * Vector3.BACK
	if at == Vector3.INF: at = p.global_position - front * 0.72 + Vector3(0, 0.62, 0)
	front = (front * Vector3(1, 0, 1)).normalized()
	book = false
	tab = "lock"
	open_win = true
	closable = true
	var y := p.global_position.y
	p.global_position = Vector3(at.x, y, at.z) + front * 0.74
	p.velocity = Vector3.ZERO
	p.yaw = atan2(front.x, front.z)
	p.rotation.y = p.yaw
	p.kneel = true
	var w := LockView.new()
	G.game.add_child(w)
	w.global_transform = Transform3D(Basis(Vector3.UP.cross(front), Vector3.UP, front), at)
	w.make(1 + lv)
	var side := Vector3.UP.cross(front)
	if face_cam == null:
		face_cam = Camera3D.new()
		G.game.add_child(face_cam)
	face_cam.near = 0.05
	face_cam.fov = 42
	face_cam.far = p.cam.far
	var c := at + front * 0.40 - side * 0.60 + Vector3(0, 0.40, 0)
	var ray := PhysicsRayQueryParameters3D.create(at + front * 0.3 + Vector3(0, 0.3, 0), c, 1)
	if p.get_world_3d().direct_space_state.intersect_ray(ray): c = at + front * 0.40 + side * 0.60 + Vector3(0, 0.40, 0)
	face_cam.global_position = c
	face_cam.look_at(at + front * 0.10 + Vector3(0, 0.03, 0))
	face_cam.make_current()
	lp = {"lv": lv, "a": 0.0, "ang": 0.0, "pin": 0, "need": 1 + lv, "at": G.rng.randf_range(-1.0, 1.0), "w": (0.46 - lv * 0.06) * (1.0 + p.sk("lockpick") * 0.008 + p.pk("lock")), "view": w, "nm": ["", "Simple", "Sturdy", "Cunning", "Master"][clampi(lv, 1, 4)] + " lock"}
	return await lp_done

func _lock_tick(dt: float) -> void:
	lp.a = fposmod(lp.a + dt * (1.5 + lp.lv * 0.35 + lp.pin * 0.2), TAU)
	lp.ang = sin(lp.a) * 1.3
	G.player.rig.twist = lp.ang
	var lt: Transform3D = lp.view.global_transform
	G.player.rig.reach = [lt * Vector3(-0.125, -0.055, 0.195), lt * (Vector3(sin(lp.ang) * 0.12, cos(lp.ang) * 0.12, 0.215) + Vector3(0.035, 0.03, 0))]
	if is_instance_valid(lp.view): lp.view.show_(lp.ang, lp.at, lp.w, lp.pin)

func _lock_hit() -> void:
	var d: float = absf(lp.ang - lp.at)
	if d <= lp.w * 0.5:
		lp.pin += 1
		lp.at = clampf(-signf(lp.at) * G.rng.randf_range(0.15, 1.1), -1.1, 1.1)
		G.sfx("click", Vector3.INF, 0, 0.8 + lp.pin * 0.15)
		if lp.pin >= lp.need:
			lp = {}
			G.sfx("pickup")
			close()
			lp_done.emit(true)
	else:
		G.game.take_item("pick", 1)
		G.sfx("block", Vector3.INF, -8, 1.8)
		G.player.gain("lockpick", 2)
		toast("The wire snaps.")
		if G.game.count("pick") <= 0: close()

class LockView extends Node3D:  # the lock itself, with the pick and the bent wire sticking in it
	var pick := Node3D.new()
	var mark := MeshInstance3D.new()
	var pins: Array[MeshInstance3D] = []
	var was := Vector2.ZERO
	var glow := StandardMaterial3D.new()
	func _mi(g: Geo, par: Node3D) -> MeshInstance3D:
		var m := MeshInstance3D.new()
		m.mesh = g.mesh()
		m.material_override = G.world.m_in
		par.add_child(m)
		return m
	func make(n: int) -> void:
		var g := Geo.new()
		g.solid = false
		g.xf = Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 0, 0))
		g.set_mat(30, Color(0.40, 0.38, 0.38), 0, 0.4)
		g.cyl(Vector3.ZERO, 0.128, 0.128, 0.022, 32)
		g.set_mat(31, Color(0.86, 0.66, 0.36), 0, 0.4)
		g.cyl(Vector3(0, 0.020, 0), 0.095, 0.088, 0.014, 32)
		g.cyl(Vector3(0, 0.030, 0), 0.036, 0.032, 0.012, 20)
		g.set_mat(51, Color(0.01, 0.01, 0.01), 0, 0.4)
		g.cyl(Vector3(0, 0.0405, -0.006), 0.012, 0.012, 0.003, 12)
		g.xf = Transform3D.IDENTITY
		g.box(Vector3(0, -0.012, 0.0425), Vector3(0.010, 0.026, 0.003))
		g.set_mat(30, Color(0.7, 0.7, 0.74), 0, 0.4)
		for i in 6: g.ball(Vector3(sin(i * TAU / 6 + 0.52), cos(i * TAU / 6 + 0.52), 0) * 0.112 + Vector3(0, 0, 0.022), Vector3(0.009, 0.009, 0.007), 8, 4)
		# the bent wire that keeps the lock under tension
		g.box(Vector3(0.0, -0.020, 0.075), Vector3(0.006, 0.006, 0.075))
		g.box(Vector3(-0.045, -0.024, 0.112), Vector3(0.10, 0.006, 0.006), Basis(Vector3.BACK, 0.12))
		_mi(g, self)
		var h := Geo.new()
		h.solid = false
		h.set_mat(30, Color(0.86, 0.87, 0.92), 0.06, 0.3)
		h.xf = Transform3D(Basis(Vector3.RIGHT, 0.62), Vector3(0, 0, 0.035))
		h.cyl(Vector3.ZERO, 0.0035, 0.0045, 0.15, 8)
		h.set_mat(33, Color(0.35, 0.2, 0.12), 0, 0.4)
		h.cyl(Vector3(0, 0.125, 0), 0.009, 0.010, 0.075, 10)
		_mi(h, pick)
		add_child(pick)
		glow.albedo_color = Color(1.0, 0.72, 0.18)
		glow.emission_enabled = true
		glow.emission = Color(1.0, 0.62, 0.12)
		glow.emission_energy_multiplier = 1.6
		mark.material_override = glow
		add_child(mark)
		for i in n:
			var b := Geo.new()
			b.solid = false
			b.set_mat(31, Color(1.0, 0.8, 0.4), 0.05, 0.3)
			b.ball(Vector3.ZERO, Vector3(0.0085, 0.0085, 0.012), 10, 6)
			var q := _mi(b, self)
			q.position = Vector3((i - (n - 1) * 0.5) * 0.026, -0.064, 0.042)
			pins.append(q)
		var l := OmniLight3D.new()
		l.position = Vector3(-0.25, 0.35, 0.45)
		l.light_color = Color(1.0, 0.85, 0.62)
		l.light_energy = 0.9
		l.omni_range = 1.6
		add_child(l)
	func show_(ang: float, at_: float, w: float, pin: int) -> void:
		pick.rotation.z = -ang
		if was != Vector2(at_, w):
			was = Vector2(at_, w)
			var im := ImmediateMesh.new()
			im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
			for i in 17:
				var a := at_ - w * 0.5 + w * i / 16.0
				for r: float in [0.066, 0.090]:
					im.surface_set_normal(Vector3.BACK)
					im.surface_add_vertex(Vector3(sin(a) * r, cos(a) * r, 0.0365))
			im.surface_end()
			mark.mesh = im
		glow.cull_mode = BaseMaterial3D.CULL_DISABLED
		glow.emission_energy_multiplier = 3.2 if absf(ang - at_) <= w * 0.5 else 1.4
		for i in pins.size(): pins[i].position.z = lerpf(pins[i].position.z, 0.030 if i < pin else 0.044, 0.2)
	func _process(_dt: float) -> void:
		if G.ui.lp.is_empty() or G.ui.lp.view != self: queue_free()

# ---------- map ----------
const ICON := {"city": "♜", "town": "⌂", "castle": "♖", "dungeon": "▼", "camp": "▲", "giant": "◆", "nest": "✶", "shrine": "✚", "arena": "♛", "ruin": "✕"}

# ---------- heads-up display ----------
# ---------- online ----------
func nope(t: String) -> void:
	err = t
	if again.is_valid() and not G.game.playing: again.call()
	else: toast(t, Color(1, 0.5, 0.4))

func refresh(t: String) -> void:
	if open_win and tab == t and get_viewport().gui_get_focus_owner() is not LineEdit: open_tab(t)

func join_menu() -> void:
	tab = ""
	again = join_menu
	var v := window(Vector2(520, 660), "Play Online", false, "leather", false)
	v.add_child(label("Join a server that you or a friend is running. New here? Choose a name and password, then Create account.", 17, DIM, false, true, true))
	var f := {}
	for a: Array in [["Server address", "srv", "127.0.0.1"], ["Port", "port", str(Wire.PORT)], ["Account name", "acc", ""], ["Password", "", ""]]:
		var row := hbox()
		var l := label(a[0], 18)
		l.custom_minimum_size.x = 160
		row.add_child(l)
		var e := LineEdit.new()
		e.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		e.max_length = 60
		if a[1] != "": e.text = str(G.cfg.get(a[1], a[2]))
		else: e.secret = true
		row.add_child(e)
		v.add_child(row)
		f[a[0]] = e
	v.add_child(label("Use a password you use nowhere else.", 15, DIM, false, true))
	var msg := label(err, 17, Color(1, 0.5, 0.4), false, true, true)
	msg.custom_minimum_size.y = 50
	v.add_child(msg)
	err = ""
	var go := func(make: bool) -> void:
		var nm: String = f["Account name"].text.strip_edges()
		var pw: String = f["Password"].text
		if nm.length() < 3 or pw.length() < 6:
			msg.text = "The name needs 3 letters or more, the password 6 or more."
			return
		G.cfg.srv = f["Server address"].text.strip_edges()
		G.cfg.port = f["Port"].text.strip_edges()
		G.cfg.acc = nm
		G.game.apply_cfg()
		msg.text = "Knocking..."
		G.net.sign_in(G.cfg.srv, int(G.cfg.port), nm, pw, make)
	v.add_child(btn("Sign in", func() -> void: go.call(false)))
	v.add_child(btn("Create account", func() -> void: go.call(true)))
	var sv := OS.get_executable_path().get_base_dir().path_join("DrakvarnServer.exe")
	if FileAccess.file_exists(sv): v.add_child(btn("Start a server on this computer", func() -> void:
		f["Server address"].text = "127.0.0.1"
		f["Port"].text = str(Wire.PORT)
		msg.text = "The server is starting in its own window. Leave that window open while you play. Now sign in or create an account." if OS.create_process(sv, []) > 0 else "The server could not be started."))
	f["Password"].text_submitted.connect(func(_t: String) -> void: go.call(false))
	v.add_child(btn("Back", func() -> void:
		G.net.sign_out()
		again = Callable()
		main_menu()))

func chars_menu() -> void:
	tab = ""
	again = chars_menu
	var v := window(Vector2(620, 560), G.net.srv_name, false, "leather", false)
	v.add_child(label(G.net.srv_say, 18, DIM, false, true, true))
	var l := vbox(6)
	v.add_child(scroll(l))
	for i: int in G.net.chars.size():
		var c: Dictionary = G.net.chars[i]
		var row := hbox()
		var b := btn("%s   level %d %s %s,  %s" % [c.name, c.lv, c.race, c.bg, c.where], func() -> void: G.net.send("pick", [i]), true, CREAM, true)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(b)
		row.add_child(btn("Delete", func() -> void: ask("Delete %s for ever?" % c.name, func() -> void: G.net.send("del", [i]), chars_menu), true, Color(1, 0.6, 0.5)))
		l.add_child(row)
	if G.net.chars.is_empty(): l.add_child(label("You have no character on this server yet.", 18, CREAM, false, true))
	if err != "": v.add_child(label(err, 17, Color(1, 0.5, 0.4), false, true, true))
	err = ""
	v.add_child(btn("New character", func() -> void:
		online_new = true
		create(), G.net.chars.size() < G.net.slots))
	v.add_child(btn("Sign out", func() -> void:
		G.net.sign_out()
		join_menu()))

func chat() -> void:
	tab = "chat"
	win = Control.new()
	win.set_anchors_preset(Control.PRESET_FULL_RECT)
	win.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(win)
	var e := LineEdit.new()
	e.position = Vector2(24, root.size.y - 172)
	e.size = Vector2(560, 34)
	e.max_length = 180
	e.placeholder_text = "Say something   (/all  /party  /guild  /w name)"
	win.add_child(e)
	open_win = true
	closable = true
	for l: Array in G.net.lines: l[2] = maxf(l[2], 8.0)
	e.grab_focus.call_deferred()
	e.text_submitted.connect(func(t: String) -> void:
		chat_ms = Time.get_ticks_msec()
		close()
		G.net.talk(t))

func person(p: int) -> void:
	var i: Dictionary = G.net.info.get(p, {})
	if i.is_empty(): return
	tab = "person"
	var v := window(Vector2(420, 430), i.name)
	v.add_child(label("Level %d%s" % [i.lv, "   <" + i.guild + ">" if i.guild != "" else ""], 18, DIM, false, true))
	for a: Array in [["Trade", "trade", true], ["Invite to party", "party", i.party == 0], ["Invite to guild", "guild", not G.net.guild.is_empty() and i.guild == ""], ["Duel", "duel", true]]:
		v.add_child(btn(a[0], func() -> void:
			close()
			G.net.send("ask", [a[1], p]), a[2]))
	v.add_child(btn("Add friend", func() -> void:
		close()
		G.net.send("friend", [i.name, true])))
	v.add_child(btn("Close", close))

func _social(v: VBoxContainer) -> void:
	var n := G.net
	var row := hbox(6)
	v.add_child(row)
	for a: Array in [["acts", "Adventures"], ["people", "Players"], ["party", "Party"], ["guild", "Guild"], ["land", "Territory"], ["biz", "Businesses"], ["market", "Market"]]:
		var b := btn(a[1], func() -> void:
			soc = a[0]
			if soc == "market": n.send("mlist", [])
			if soc == "people": n.send("who", [])
			if soc == "acts": n.send("acts", [])
			open_tab("social"))
		b.toggle_mode = true
		b.button_pressed = soc == a[0]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(b)
	var l := vbox(4)
	var line := func(t: String, bs: Array, c := CREAM) -> void:
		var h := hbox()
		var x := label(t, 18, c)
		x.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(x)
		for q: Array in bs: h.add_child(btn(q[0], q[1], q[2] if q.size() > 2 else true))
		l.add_child(h)
	match soc:
		"acts": _acts(l, line)
		"land": _land(l, line)
		"biz": _shops(l, line)
		"people":
			if n.who.is_empty(): n.send("who", [])
			for q: Dictionary in n.who:
				var me: bool = q.id == n.id
				line.call("%s   level %d%s    %s" % [q.name, q.lv, "   <" + q.guild + ">" if q.guild != "" else "", q.where], [] if me else [["Invite", func() -> void: n.send("ask", ["party", q.id]), q.party == 0], ["Friend" if not q.friend else "Unfriend", func() -> void:
					n.send("friend", [q.name, not q.friend])
					n.send("who", [])]], GOLD if me else CREAM)
			if not n.friends.is_empty(): l.add_child(label("Friends", 20, GOLD, true))
			for q: Array in n.friends: line.call(q[0] + ("   is here" if q[1] else "   is away"), [], CREAM if q[1] else DIM)
			var pv: bool = n.info.get(n.id, {}).get("pvp", false)
			v.add_child(btn("Open fighting between players: " + ("ON" if pv else "OFF") + "   (both must allow it; duels always work)", func() -> void: n.send("pvp", [not pv])))
		"party":
			if n.party.is_empty(): l.add_child(label("You are travelling alone. Invite people from the Players page, or walk up to them and press E. Up to six share a party: everyone close by gets credit for each kill, and you see each other's health.", 18, DIM, false, false, true))
			for q: Array in n.party: line.call(q[1], [])
			if not n.party.is_empty(): v.add_child(btn("Leave the party", func() -> void: n.send("unparty", [])))
		"guild":
			if n.guild.is_empty():
				l.add_child(label("Founding a guild costs 500 gold. Members share a chest, a treasury and a chat channel, can build a hall, hold territory and go to war.", 18, DIM, false, false, true))
				var e := LineEdit.new()
				e.placeholder_text = "Name of the guild"
				e.max_length = 24
				l.add_child(e)
				l.add_child(btn("Found it", func() -> void:
					var t := e.text
					e.release_focus()
					n.send("gmake", [t, n.bytes()])))
			else:
				l.add_child(label("<%s>   led by %s" % [n.guild.name, n.guild.lead], 22, GOLD, true))
				for q: Array in n.guild.mem: line.call(q[0] + ("" if q[1] else "   (away)"), [["Remove", func() -> void: n.send("gkick", [q[0]])]] if n.guild.lead == G.s.name and q[0] != G.s.name else [], CREAM if q[1] else DIM)
				_hall(l, line)
				l.add_child(label("Guild chest", 20, GOLD, true))
				for i: int in n.guild.chest.size():
					var it: Dictionary = n.guild.chest[i]
					line.call(Items.name(it), [["Take", func() -> void: n.send("gtake", [i, it.hash(), n.bytes()])]], Items.col(it))
				l.add_child(btn("Put something in", func() -> void: pick_item("Put in the guild chest", false, func(r: Variant, c: int, _p: int) -> void:
					n.send("gput", [r, c, n.bytes()])
					open_tab("social"))))
				v.add_child(btn("Leave the guild", func() -> void: ask("Leave %s?" % n.guild.name, func() -> void:
					n.send("gleave", [])
					close(), func() -> void: open_tab("social"))))
		"market":
			if n.market.is_empty(): l.add_child(label("Nothing is for sale right now.", 18, DIM))
			for q: Dictionary in n.market:
				var mine: bool = q.who == G.s.name
				line.call("%s     %d gold     from %s" % [Items.name(q.item), q.price, q.who], [["Take back", func() -> void: n.send("mback", [q.id, n.bytes()])] if mine else ["Buy", func() -> void: n.send("mbuy", [q.id, n.bytes()]), G.s.gold >= q.price]], Items.col(q.item))
			v.add_child(btn("Sell something   (the market keeps a twentieth)", func() -> void: pick_item("What will you sell?", true, func(r: Variant, c: int, p: int) -> void:
				n.send("msell", [r, c, p, n.bytes()])
				open_tab("social"))))
	v.add_child(scroll(l))
	v.move_child(l.get_parent(), 2)

# ---------- raids, arena, groups, territory, businesses ----------
func _acts(l: VBoxContainer, line: Callable) -> void:
	var n := G.net
	var a: Dictionary = G.deeds.acts
	if a.is_empty():
		n.send("acts", [])
		return
	if a.back != "": line.call("%s is still open to you." % a.back, [["Go back in", func() -> void: n.send("back", [])], ["Give it up", func() -> void: n.send("quitx", [])]], Color(0.75, 0.88, 1))
	l.add_child(label("Raids", 24, GOLD, true))
	l.add_child(label("Three keepers, one after the other. Any number up to %d, from one party or many. The keepers grow with the group. The great prize can be won once a day in each raid." % Feats.RAID_MOST, 17, DIM, false, false, true))
	var mine := 0
	for q: Dictionary in a.lobs:
		for m: Array in q.mem: mine = q.id if m[0] == n.id else mine
	for k: String in Feats.RAIDS:
		var R: Dictionary = Feats.RAIDS[k]
		var wait: int = 72000 - (int(a.now) - int(a.won.get(k, 0)))
		line.call("%s     level %d     %s" % [R.n, R.lv, "great prize again in %d h" % ceili(wait / 3600.0) if a.won.get(k, 0) != 0 and wait > 0 else "great prize waiting"], [["Gather a raid", func() -> void: n.send("rcall", [k]), mine == 0]], Color(1, 0.72, 0.5) if G.s.lv < R.lv - 2 else CREAM)
	for q: Dictionary in a.lobs:
		var names: Array = q.mem.map(func(m: Array) -> String: return "%s (%d)" % [m[1], m[2]])
		var bs: Array = []
		if q.id == mine:
			if q.lead == n.id: bs.append(["Set out now", func() -> void: n.send("rgo", [])])
			bs.append(["Leave", func() -> void: n.send("rleave", [])])
		else: bs.append(["Join", func() -> void: n.send("rjoin", [q.id]), q.mem.size() < Feats.RAID_MOST])
		line.call("   Gathering for %s:  %s" % [Feats.RAIDS[q.raid].n, ", ".join(names)], bs, Color(0.75, 0.88, 1))
	l.add_child(label("Dungeon group", 24, GOLD, true))
	l.add_child(label("You are matched with others into a group of four and taken to a dungeon of your own. If too few people are waiting after half a minute, hired adventurers fill the gaps. A party goes in together: its leader signs up.", 17, DIM, false, false, true))
	line.call("You are waiting. Carry on playing meanwhile." if a.q == "dungeon" else "Find a group", [["Stop waiting", func() -> void: n.send("qleave", [])] if a.q == "dungeon" else ["Find a group", func() -> void: n.send("qjoin", ["dungeon"]), a.q == ""]])
	l.add_child(label("Arena", 24, GOLD, true))
	l.add_child(label("Best of three rounds. Strength is evened out, so a low level can beat a high one. Nothing is lost by losing but rating.", 17, DIM, false, false, true))
	for t: Array in [["arena1", "One against one"], ["arena2", "Two against two"], ["arena3", "Three against three"]]:
		line.call(t[1] + ("     waiting: %d" % a.qn if a.q == t[0] else ""), [["Stop waiting", func() -> void: n.send("qleave", [])] if a.q == t[0] else ["Sign up", func() -> void: n.send("qjoin", [t[0]]), a.q == ""]])
	line.call("Practice bout: five waves of hired fighters, alone or with your party", [["Enter the ring", func() -> void: n.send("bout", [])]])
	if not a.me.is_empty(): line.call("Your rating: %d     won %d, lost %d" % [a.me.r, a.me.w, a.me.l], [], GOLD)
	for i: int in a.top.size(): line.call("   %d.  %s     %d" % [i + 1, a.top[i].n, a.top[i].r], [], GOLD if a.top[i].n == G.s.name else DIM)

func _spin(l: VBoxContainer, t: String, most: int, bs: Array) -> void:
	var h := hbox()
	var x := label(t, 18)
	x.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(x)
	var s := SpinBox.new()
	s.min_value = 0
	s.max_value = maxi(1, most)
	s.step = 1
	s.value = mini(100, most)
	s.custom_minimum_size.x = 140
	h.add_child(s)
	for q: Array in bs: h.add_child(btn(q[0], func() -> void:
		s.apply()
		var v := int(s.value)
		s.get_line_edit().release_focus()
		if v > 0: q[1].call(v), q[2]))
	l.add_child(h)

func _hall(l: VBoxContainer, line: Callable) -> void:
	var n := G.net
	var g: Dictionary = n.guild
	var boss_: bool = g.lead == G.s.name
	l.add_child(label("Treasury:  %d gold" % g.gold, 20, GOLD, true))
	_spin(l, "Gold", 1000000, [["Pay in", func(v: int) -> void: n.send("gdep", [v, n.bytes()]), G.s.gold > 0], ["Take out", func(v: int) -> void: n.send("gwd", [v, n.bytes()]), boss_ and g.gold > 0]])
	l.add_child(label("Guild hall", 20, GOLD, true))
	if not g.hall: line.call("A hall of your own costs %d gold from the treasury." % Feats.HALL_COST, [["Build it", func() -> void: n.send("ghall", []), boss_ and g.gold >= Feats.HALL_COST]])
	else:
		line.call("The hall of %s" % g.name, [["Enter", func() -> void: n.send("genter", [])]])
		for k: String in Feats.UPS:
			var u: Array = Feats.UPS[k]
			line.call("   %s.  %s" % [u[0], u[2]], [] if k in g.ups else [["Add  (%d gold)" % u[1], func() -> void: n.send("gup", [k]), boss_ and g.gold >= u[1]]], Color(0.6, 0.85, 0.55) if k in g.ups else CREAM)
	if boss_:
		var h := hbox(6)
		h.add_child(label("Colour", 18))
		for i in Feats.COLS.size():
			var b := btn("  ●  " if i != g.col else " [●] ", func() -> void: n.send("gcol", [i]), true, (Feats.COLS[i] as Color).lightened(0.25))
			h.add_child(b)
		l.add_child(h)
	if not g.trophies.is_empty(): l.add_child(label("Trophies:  " + ",   ".join(g.trophies), 17, DIM, false, false, true))
	l.add_child(label("War     won %d, lost %d" % [g.wins, g.losses], 20, GOLD, true))
	var at_war := false
	for w: Dictionary in G.deeds.wars:
		if w.score.has(g.name):
			at_war = true
			line.call("At war with %s. Each foe struck down is a point, each territory taken is five." % [w.score.keys()[0] if w.score.keys()[1] == g.name else w.score.keys()[1]], [["Give up", func() -> void: n.send("gyield", []), boss_]], Color(1, 0.6, 0.5))
	if not at_war:
		l.add_child(label("Both leaders must agree. Each guild stakes %d gold from its treasury, and for half an hour its members can fight each other anywhere outdoors. The winner takes it all." % Feats.WAR_STAKE, 17, DIM, false, false, true))
		for o: String in g.all:
			if o != g.name: line.call("   " + o, [["Challenge", func() -> void: n.send("gwar", [o]), boss_ and g.gold >= Feats.WAR_STAKE]])

func _land(l: VBoxContainer, line: Callable) -> void:
	l.add_child(label("One banner in each region can be held by a guild. It pays gold into the treasury every hour, day and night. To take one, walk up to the banner and raise your own: beat the guards and hold the ground around it. More attackers go faster, and defenders push you back. If a guild holds it, its members can fight you there. After a capture nobody can attack for two hours.", 17, DIM, false, false, true))
	for r in Feats.LAND.size():
		var L: Dictionary = Feats.LAND[r]
		var o: Dictionary = G.deeds.land.get(r, {"own": "", "truce": 0})
		var busy: bool = G.deeds.sieges.has(r)
		line.call("%s,  %s     guards of level %d     %d gold an hour     %s" % [L.n, G.REG[r], L.lv, L.pay, "UNDER ATTACK" if busy else "held by " + o.own if o.own != "" else "free"], [["Show", func() -> void:
			var f := Feats.flag_at(r)
			map_at = f
			open_tab("map")]], Color(1, 0.6, 0.5) if busy else (Feats.COLS[o.col] as Color).lightened(0.45) if o.own != "" else CREAM)

func _shops(l: VBoxContainer, line: Callable) -> void:
	l.add_child(label("There are plots for sale around the square of every town and city (not in Deepholm). Walk up to the sign and open a business. It earns gold while it has supplies, also while you are away, and you can put your own goods on its shelves for other players. You can own %d." % Feats.BIZ_MOST, 17, DIM, false, false, true))
	for m: bool in [true, false]:
		l.add_child(label("Yours" if m else "Owned by others", 22, GOLD, true))
		var c := 0
		for k: String in G.deeds.biz:
			var b: Dictionary = G.deeds.biz[k]
			if (b.own == G.s.name) != m: continue
			c += 1
			line.call("%s     %s, level %d, in %s     %d things for sale%s" % [b.name, Feats.BIZ[b.kind][0], b.lv, G.deeds.where(k), b.n, "" if m else "     " + b.own], [["Look", func() -> void:
				G.net.send("bopen", [k])
				biz(k, {})]])
		if c == 0: l.add_child(label("None yet.", 17, DIM))

func biz(k: String, b: Dictionary) -> void:  # one business: a plot for sale, somebody's shop, or your own books
	var n := G.net
	var known: Dictionary = G.deeds.biz.get(k, {})
	tab = "biz:" + k
	var v := window(Vector2(860, 740), known.get("name", "A plot in " + G.deeds.where(k)))
	tab = "biz:" + k
	var l := vbox(5)
	var line := func(t: String, bs: Array, c := CREAM) -> void:
		var h := hbox()
		var x := label(t, 18, c)
		x.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(x)
		for q: Array in bs: h.add_child(btn(q[0], q[1], q[2] if q.size() > 2 else true))
		l.add_child(h)
	if known.is_empty():
		l.add_child(label("Open a business here. It earns gold every minute as long as it has supplies, whether you are playing or not. You can also sell your own things to other players from its shelves, and keep the whole price.", 18, DIM, false, false, true))
		var e := LineEdit.new()
		e.placeholder_text = "Name of the business"
		e.max_length = 28
		l.add_child(e)
		for t: String in Feats.BIZ:
			var q: Array = Feats.BIZ[t]
			line.call("%s     earns %d gold a minute     runs on: %s" % [q[0], q[2], q[4].to_lower()], [["Open  (%d gold)" % q[1], func() -> void:
				var nm := e.text.strip_edges()
				if nm.length() < 3:
					toast("Give it a name first, of 3 letters or more.", Color(1, 0.6, 0.5))
					return
				e.release_focus()
				n.send("bmake", [k, t, nm, n.bytes()]), G.s.gold >= q[1]]])
	elif b.is_empty(): l.add_child(label("One moment...", 18, DIM))
	elif b.own != G.s.name:
		l.add_child(label("%s of %s, in %s" % [Feats.BIZ[b.kind][0], b.own, G.deeds.where(k)], 18, DIM, false, true))
		if b.stock.is_empty(): l.add_child(label("The shelves are empty today.", 18))
		for q: Dictionary in b.stock:
			line.call("%s     %d gold" % [Items.name(q.item), q.price], [["Buy", func() -> void: n.send("bbuy", [k, q.id, n.bytes()]), G.s.gold >= q.price]], Items.col(q.item))
			var x: Label = l.get_child(-1).get_child(0)
			x.tooltip_text = _plain(stats_text(q.item))
			x.mouse_filter = Control.MOUSE_FILTER_STOP
	else:
		var most := Feats.sup_most(b.lv)
		var rate := int(Feats.BIZ[b.kind][2] * Feats.BIZ_MUL[b.lv - 1])
		line.call("%s, level %d     earns %d gold a minute" % [Feats.BIZ[b.kind][0], b.lv, rate], [["Enlarge  (%d gold)" % Feats.BIZ_UP[b.lv - 1], func() -> void: n.send("bup", [k, n.bytes()]), G.s.gold >= Feats.BIZ_UP[b.lv - 1]]] if b.lv < 3 else [], GOLD)
		line.call("In the till:  %d gold" % b.till, [["Empty the till", func() -> void: n.send("btill", [k, n.bytes()]), b.till > 0]], GOLD)
		line.call("Supplies for %d minutes, of at most %d" % [b.sup, most], [["Buy 60  (%d gold)" % (60 * Feats.SUP_COST), func() -> void: n.send("bsup", [k, 60, n.bytes()]), b.sup < most], ["Fill up", func() -> void: n.send("bsup", [k, most, n.bytes()]), b.sup < most], ["Bring goods", func() -> void: pick_item("Bring: " + Feats.BIZ[b.kind][4].to_lower(), false, func(r: Variant, c: int, _p: int) -> void:
			biz(k, b)
			n.send("bgive", [k, r, c, n.bytes()]), Feats.BIZ[b.kind][3]), b.sup < most]], CREAM if b.sup > 0 else Color(1, 0.6, 0.5))
		if b.sup == 0: l.add_child(label("Without supplies it earns nothing.", 17, Color(1, 0.6, 0.5)))
		l.add_child(label("On the shelves  (%d of %d)" % [b.stock.size(), Feats.shelf(b.lv)], 22, GOLD, true))
		for q: Dictionary in b.stock: line.call("%s     %d gold" % [Items.name(q.item), q.price], [["Take back", func() -> void: n.send("bback", [k, q.id, n.bytes()])]], Items.col(q.item))
		line.call("", [["Put something up for sale", func() -> void: pick_item("What goes on the shelf?", true, func(r: Variant, c: int, p: int) -> void:
			biz(k, b)
			n.send("badd", [k, r, c, p, n.bytes()]))]])
		l.add_child(label("What happened here", 22, GOLD, true))
		for t: String in b.news: l.add_child(label(t, 17, DIM, false, false, true))
		line.call("", [["Sell the business  (%d gold)" % (Feats.BIZ[b.kind][1] / 2), func() -> void: ask("Sell %s for good?" % b.name, func() -> void:
			n.send("bsell", [k, n.bytes()])
			close(), func() -> void: biz(k, b)), b.stock.is_empty()]])
	v.add_child(scroll(l))
	v.add_child(btn("Close", close))

func tradable(i: Dictionary) -> bool:
	return not G.s.equip.values().has(i.get("uid", -9)) and Items.kind(i) != "quest"

func pick_item(title: String, price: bool, f: Callable, kinds := []) -> void:
	tab = "pick"
	var v := window(Vector2(620, 680), title)
	var l := vbox(3)
	for i: Dictionary in G.s.inv:
		if not tradable(i) or (not kinds.is_empty() and (not i.has("id") or Items.kind(i) not in kinds)): continue
		l.add_child(ibtn(i, Items.name(i), func() -> void: _how_many(i, price, f), true, Items.col(i)))
	v.add_child(scroll(l))
	v.add_child(btn("Back", func() -> void: open_tab("social")))

func _how_many(i: Dictionary, price: bool, f: Callable) -> void:
	var r: Variant = i.id if i.has("id") else i.uid
	if not price and (not i.has("id") or i.c == 1):
		f.call(r, 1, 0)
		return
	var v := window(Vector2(460, 300), Items.name(i))
	var b: Array = []
	for a: Array in [["How many", 1, i.get("c", 1)], ["Price in gold, for all of it", maxi(1, Items.value(i)), 1000000]]:
		if a[0] != "How many" and not price: continue
		var h := hbox()
		var t := label(a[0], 18)
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(t)
		var s := SpinBox.new()
		s.min_value = 1
		s.max_value = a[2]
		s.value = a[1]
		s.custom_minimum_size.x = 150
		h.add_child(s)
		v.add_child(h)
		b.append(s)
	v.add_child(btn("Do it", func() -> void: f.call(r, int(b[0].value), int(b[1].value) if price else 0)))
	v.add_child(btn("Back", func() -> void: open_tab("social")))

var map_at := Vector2.INF
var tr_gold := 0
var tr_items: Array = []
func trade_win() -> void:
	var t := G.net.trade
	if t.is_empty():
		tr_gold = 0
		tr_items = []
		if tab in ["trade", "tpick"] and open_win:
			on_close = Callable()
			close()
		return
	if tab == "tpick" and open_win: return
	on_close = Callable()
	tab = "trade"
	var v := window(Vector2(900, 620), "Trade with " + t.with)
	on_close = func() -> void: G.net.send("tend", [])
	var h := hbox(20)
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(h)
	for a: Array in [["You give", t.mine, t.ok], [t.with + " gives", t.theirs, t.ok2]]:
		var c := vbox(4)
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(c)
		c.add_child(label(a[0] + ("   (agreed)" if a[2] else ""), 22, Color(0.6, 0.9, 0.55) if a[2] else GOLD, true))
		c.add_child(label("%d gold" % a[1].gold, 19, GOLD))
		for q: Array in a[1].items:
			var x := label(Items.name(q[2]), 18, Items.col(q[2]))
			x.tooltip_text = _plain(stats_text(q[2]))
			x.mouse_filter = Control.MOUSE_FILTER_STOP
			c.add_child(x)
	var g := hbox()
	v.add_child(g)
	g.add_child(btn("Add an item", func() -> void: _trade_pick()))
	g.add_child(label("Gold", 18))
	var s := SpinBox.new()
	s.max_value = G.s.gold
	s.value = t.mine.gold
	s.custom_minimum_size.x = 140
	g.add_child(s)
	var send := func() -> void: G.net.send("toff", [tr_gold, tr_items, G.net.bytes()])
	g.add_child(btn("Set gold", func() -> void:
		s.apply()
		tr_gold = int(s.value)
		send.call()))
	g.add_child(btn("Clear", func() -> void:
		tr_gold = 0
		tr_items = []
		send.call()))
	var e := hbox()
	v.add_child(e)
	for a: Array in [["Agree", func() -> void: G.net.send("tok", [G.net.bytes()])], ["Call it off", close]]:
		var b := btn(a[0], a[1])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		e.add_child(b)

func _trade_pick() -> void:
	on_close = Callable()
	tab = "tpick"
	var v := window(Vector2(560, 640), "Add an item")
	on_close = func() -> void: G.net.send("tend", [])
	var l := vbox(3)
	var done := func(r: Variant, c: int, _p: int) -> void:
		tr_items = tr_items.filter(func(q: Array) -> bool: return q[0] != r)
		tr_items.append([r, c])
		tab = "trade"
		G.net.send("toff", [tr_gold, tr_items, G.net.bytes()])
	for i: Dictionary in G.s.inv:
		if tradable(i):
			l.add_child(ibtn(i, Items.name(i), func() -> void:
				if i.get("c", 1) > 1: _trade_count(i, done)
				else: done.call(i.id if i.has("id") else i.uid, 1, 0), true, Items.col(i)))
	v.add_child(scroll(l))
	v.add_child(btn("Back", func() -> void:
		tab = "trade"
		trade_win()))

func _trade_count(i: Dictionary, f: Callable) -> void:
	var v := window(Vector2(420, 240), Items.name(i))
	var s := SpinBox.new()
	s.min_value = 1
	s.max_value = i.c
	s.value = i.c
	v.add_child(s)
	v.add_child(btn("Offer", func() -> void: f.call(i.id, int(s.value), 0)))


class Hud extends Control:
	var bar3: Stage = null  # the things on the hotbar, turning in their slots
	var bar_key := ""
	var st3 := {}  # solid pieces: name -> [Stage, key, parts]
	const STONE := Color(0.7, 0.66, 0.62)
	const GILT := Color(1.15, 0.92, 0.5)
	func _st(n: String, r: Rect2, key: String) -> Array:  # one small stage behind the lettering; true when it has to be built again
		var fresh := false
		if not st3.has(n):
			var a := Stage.new()
			a.still = true
			a.vp.positional_shadow_atlas_size = 0
			a.sun.shadow_enabled = false
			a.show_behind_parent = true
			add_child(a)
			st3[n] = [a, "", {}]
		var q: Array = st3[n]
		var k := "%s|%s" % [r, key]
		if q[1] != k:
			q[1] = k
			fresh = true
			q[0].wake = 6
			q[0].position = r.position
			q[0].size = r.size
			for c in q[0].board.get_children(): c.queue_free()
			q[2] = {}
		if not q[0].visible:
			q[0].visible = true
			q[0].wake = 4
		q.resize(3)
		q[2].stage = q[0]
		return [q[0], fresh, q[2]]
	func _process(_dt: float) -> void:
		var p := G.player
		var show: bool = is_instance_valid(p) and G.game.playing and not ui.open_win
		for n: String in st3:
			if not show or n == "boss" and not is_instance_valid(ui.boss) or n == "keys" and (ui.open_win or not Learn.S.has(Learn.now())) or n == "quest" and G.s.q.get(G.s.track, {}).is_empty(): st3[n][0].visible = false
	func _slab(g: Geo, a: Vector3, b: Vector3, z := 0.0, l := 16) -> void:  # cut stone with a gilded lip
		var c := (a + b) * 0.5
		var w := absf(b.x - a.x)
		var h := absf(b.y - a.y)
		g.set_mat(l, STONE * 0.75, 0, 1.1)
		g.box(Vector3(c.x, c.y, z - 0.16), Vector3(w, h, 0.2), Basis.IDENTITY, true)
		for s: float in [-1.0, 1.0]:
			g.set_mat(l, STONE, 0, 0.8)
			g.box(Vector3(c.x + s * (w * 0.5 - 0.035), c.y, z), Vector3(0.07, h, 0.2), Basis.IDENTITY, true)
			g.box(Vector3(c.x, c.y + s * (h * 0.5 - 0.035), z), Vector3(w, 0.07, 0.2), Basis.IDENTITY, true)
			g.set_mat(31, GILT, 0.06, 0.6)
			g.box(Vector3(c.x + s * (w * 0.5 - 0.08), c.y, z + 0.07), Vector3(0.02, h - 0.14, 0.05), Basis.IDENTITY, true)
			g.box(Vector3(c.x, c.y + s * (h * 0.5 - 0.08), z + 0.07), Vector3(w - 0.14, 0.02, 0.05), Basis.IDENTITY, true)
	func _tube(a: Stage, r: Rect2, c: Color, n: String, parts: Dictionary) -> void:  # a glass rod full of colour between two gilded caps
		var g := Geo.new()
		g.solid = false
		var p := a.at(Vector2(r.position.x, r.get_center().y))
		var w := r.size.x * 0.01
		var rad := r.size.y * 0.005
		g.xf = Transform3D(Basis(Vector3.BACK, -PI / 2), p)
		g.set_mat(30, Color(0.1, 0.09, 0.09), 0, 0.5)
		g.cyl(Vector3.ZERO, rad * 0.98, rad * 0.98, w, 12, false)
		g.set_mat(31, GILT, 0.06, 0.4)
		for y: float in [-0.06, w - 0.02]:
			g.cyl(Vector3(0, y, 0), rad * 1.35, rad * 1.35, 0.08, 16)
			g.cyl(Vector3(0, y + 0.02, 0), rad * 1.55, rad * 1.55, 0.04, 16)
		if n != "xp":  # a round jewel in a golden ring in front of the bar
			g.ball(Vector3(0, -rad * 1.2, 0), Vector3(rad * 1.75, rad * 1.75, rad * 0.9), 18, 8)
			g.set_mat(51, c * 1.1, 0.35, 0.3)
			g.ball(Vector3(0, -rad * 1.2, rad * 0.55), Vector3(rad * 1.3, rad * 1.3, rad * 1.0), 18, 10)
			g.set_mat(51, Color(1, 1, 1), 0.9, 0.3)
			g.ball(Vector3(-rad * 0.55, -rad * 1.65, rad * 1.42), Vector3(rad * 0.24, rad * 0.16, rad * 0.08), 8, 4)
			g.set_mat(31, GILT, 0.06, 0.4)
		if w > 2.6:
			for i in range(1, 4): g.cyl(Vector3(0, w * i / 4.0 - 0.01, 0), rad * 1.12, rad * 1.12, 0.02, 12)
		a._mi(g, a.board)
		for q: Array in [["lag", Color(0.95, 0.8, 0.5), 1.0], ["", c, 1.06]]:
			var m := MeshInstance3D.new()
			var cy := CylinderMesh.new()
			cy.top_radius = rad * q[2]
			cy.bottom_radius = rad * q[2]
			cy.height = 1.0
			cy.radial_segments = 14
			m.mesh = cy
			var mt := StandardMaterial3D.new()
			mt.albedo_color = q[1]
			mt.roughness = 0.18
			mt.metallic_specular = 0.9
			mt.emission_enabled = true
			mt.emission = q[1]
			mt.emission_energy_multiplier = 0.35
			m.material_override = mt
			a.board.add_child(m)
			parts[n + q[0]] = [m, p, w, q[1]]
		var gl := MeshInstance3D.new()  # the light running along the glass
		var sh := CylinderMesh.new()
		sh.top_radius = rad * 0.16
		sh.bottom_radius = rad * 0.16
		sh.height = w - 0.1
		gl.mesh = sh
		var gm := StandardMaterial3D.new()
		gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		gm.albedo_color = Color(1, 1, 1, 0.55)
		gl.material_override = gm
		gl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		gl.transform = Transform3D(Basis(Vector3.BACK, -PI / 2), p + Vector3(w * 0.5, rad * 0.52, rad * 0.95))
		a.board.add_child(gl)
	func _fill(parts: Dictionary, n: String, v: float, flash := false) -> void:
		var q: Array = parts[n]
		v = clampf(v, 0.0, 1.0)
		q[0].visible = v > 0.004
		q[0].transform = Transform3D(Basis(Vector3.BACK, -PI / 2) * Basis.from_scale(Vector3(1, maxf(q[2] * v, 0.001), 1)), q[1] + Vector3(q[2] * v * 0.5, 0, 0))
		var c: Color = Color(1, 0.4, 0.3) if flash else q[3]
		var now := [snappedf(v, 0.002), flash]
		if parts.get(n + "was") == now: return
		parts[n + "was"] = now
		parts.stage.wake = maxi(parts.stage.wake, 2)
		q[0].material_override.albedo_color = c
		q[0].material_override.emission = c
	func _slots(x0: float, s: float) -> void:
		var k := "%s%s%s" % [G.s.hot, size, x0]
		if k == bar_key:
			if is_instance_valid(bar3) and not bar3.visible and not ui.open_win:
				bar3.visible = true
				bar3.wake = 4
			return
		bar_key = k
		var W := 8 * (s + 6) + 20
		var q := _st("hot", Rect2(x0 - 10, size.y - s - 34, W, s + 26), k)
		bar3 = q[0]
		for c in get_children():
			if c.has_meta("slot"): c.queue_free()
		bar3.clear()
		var g := Geo.new()
		g.solid = false
		g.set_mat(16, STONE * 0.8, 0, 1.0)
		g.box(bar3.at(Vector2(W * 0.5, s * 0.5 + 12), -0.25), Vector3(W * 0.01 - 0.06, s * 0.01 + 0.14, 0.12), Basis.IDENTITY, true)
		for i in 8:
			var o := Vector2(10 + i * (s + 6), 12)
			_slab(g, bar3.at(o), bar3.at(o + Vector2(s, s)))
		bar3._mi(g, bar3.board)
		for i in 8:
			var h: String = G.s.hot[i]
			if h == "": continue
			var it := {}
			if h.begins_with("it:"): it = Items.stack(h.substr(3))
			elif not h.begins_with("sp:"):
				for z: Dictionary in G.s.inv:
					if z.get("uid", -1) == int(h.substr(3)): it = z
				if it.is_empty(): continue
			var c := Control.new()
			c.set_meta("slot", 1)
			c.mouse_filter = Control.MOUSE_FILTER_IGNORE
			c.position = Vector2(x0 + i * (s + 6), size.y - s - 22)
			c.size = Vector2(s, s)
			add_child(c)
			bar3.pic(c, it, 38, "mid", Magic.col(h.substr(3)) if h.begins_with("sp:") else Color.TRANSPARENT)
	var ui: UI
	var hp_l := 1.0
	func txt(s: String, at: Vector2, sz: int, c: Color, mid := false, bold := true) -> void:
		var f := UI.font(bold)
		if mid: at.x -= f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x * 0.5
		draw_string_outline(f, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, 6, Color(0.05, 0.03, 0.02, 0.85 * c.a))
		draw_string(f, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, c)
	func bar(r: Rect2, v: float, c: Color, lag := -1.0) -> void:
		draw_rect(r.grow(4), Color(0.1, 0.07, 0.045, 0.9))
		draw_rect(r.grow(4), Color(0.6, 0.46, 0.24), false, 2)
		draw_rect(r, Color(0.05, 0.035, 0.03))
		if lag > v: draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(lag, 0, 1), r.size.y)), Color(0.9, 0.75, 0.5))
		var w := r.size.x * clampf(v, 0, 1)
		draw_rect(Rect2(r.position, Vector2(w, r.size.y)), c)
		draw_rect(Rect2(r.position, Vector2(w, r.size.y * 0.35)), Color(1, 1, 1, 0.16))
	func _draw() -> void:
		var p := G.player
		if not is_instance_valid(p) or not G.game.playing: return
		var W := size.x
		var H := size.y
		if ui.hurt > 0.01 or p.hp < p.mhp * 0.25:
			var a: float = maxf(ui.hurt * 0.6, 0.22 + sin(Time.get_ticks_msec() * 0.006) * 0.08 if p.hp < p.mhp * 0.25 else 0.0)
			for i in 6: draw_rect(Rect2(i * 14, i * 14, W - i * 28, H - i * 28), Color(0.6, 0.03, 0.02, a * (1 - i / 6.0)), false, 16)
		if not ui.open_win: _barks(p)
		if not ui.open_win: _core(p, W, H)
		if not ui.lp.is_empty():
			txt(ui.lp.nm, Vector2(size.x * 0.5, size.y - 118), 30, UI.GOLD, true)
			txt("Press E or click when the pick is on the glowing gold.   Esc: give up", Vector2(size.x * 0.5, size.y - 80), 21, UI.CREAM, true)
			txt("Lock wires: %d" % G.game.count("pick"), Vector2(size.x * 0.5, size.y - 50), 19, UI.CREAM, true)
		if not ui.open_win: _keys(W, H)
		_msgs(W, H)
	func _keys(W: float, H: float) -> void:  # the first level: big stone keys that say what to press
		var k := Learn.now()
		if not Learn.S.has(k): return
		var K: Array = Learn.S[k][0]
		var w := 0.0
		for t: String in K: w += maxf(64, 26 + t.length() * 15) + 10
		var e := _st("keys", Rect2(W * 0.5 - 260, H - 322, 520, 100), k)
		if e[1]:
			var a: Stage = e[0]
			var x := 260 - w * 0.5
			for t: String in K:
				var kw := maxf(64, 26 + t.length() * 15)
				var g := Geo.new()
				g.solid = false
				_slab(g, a.at(Vector2(x, 14)), a.at(Vector2(x + kw, 78)), 0.0)
				a._mi(g, a.board)
				var m := MeshInstance3D.new()
				m.mesh = Stage.text(t, 26 if t.length() < 3 else 20)
				m.material_override = Stage.paint(UI.CREAM)
				m.position = a.at(Vector2(x + kw * 0.5, 46)) + Vector3(0, 0, 0.02)
				a.board.add_child(m)
				x += kw + 10
		txt(Learn.S[k][1], Vector2(W * 0.5, H - 216), 24, Color(1, 0.88, 0.6), true)
	func _core(p: Player, W: float, H: float) -> void:
		# bars
		hp_l = maxf(p.hp / p.mhp, hp_l - get_process_delta_time() * 0.35)
		var y := H - 124.0
		var q := _st("bars", Rect2(6, H - 152, 540, 150), "")
		var a: Stage = q[0]
		var o := Vector2(6, H - 152)
		if q[1]:
			var g := Geo.new()
			g.solid = false
			a.sun.shadow_enabled = true
			_slab(g, a.at(Vector2(16, 14)), a.at(Vector2(350, 142)), -0.16)
			g.set_mat(16, STONE, 0, 0.7)
			for x: float in [16.0, 350.0]:  # two little towers hold the slab
				g.xf = Transform3D(Basis.IDENTITY, a.at(Vector2(x, 146), 0))
				g.cyl(Vector3.ZERO, 0.14, 0.115, 1.27, 12)
				g.cyl(Vector3(0, 1.22, 0), 0.115, 0.15, 0.08, 12)
				for i in 4: g.box(Vector3(cos(i * PI / 2 + 0.78), 0, sin(i * PI / 2 + 0.78)) * 0.10 + Vector3(0, 1.33, 0), Vector3(0.08, 0.1, 0.08))
			g.xf = Transform3D.IDENTITY
			var lc := a.at(Vector2(316, 90), 0.02)
			g.set_mat(31, GILT, 0.06, 0.5)
			g.ball(lc, Vector3(0.27, 0.27, 0.1), 16, 8)
			g.set_mat(25, Color(0.35, 0.1, 0.09), 0, 0.6)
			g.ball(lc + Vector3(0, 0, 0.05), Vector3(0.21, 0.21, 0.08), 16, 8)
			for i in 2: _slab(g, a.at(Vector2(368 + i * 72, 64)), a.at(Vector2(434 + i * 72, 136)))
			a._mi(g, a.board)
			_tube(a, Rect2(48, 24, 290, 26), Color(0.85, 0.05, 0.04), "hp", q[2])
			_tube(a, Rect2(48, 62, 230, 20), Color(0.08, 0.26, 0.95), "mp", q[2])
			_tube(a, Rect2(48, 92, 230, 20), Color(0.14, 0.62, 0.10), "sp", q[2])
			_tube(a, Rect2(48, 121, 230, 9), UI.GOLD, "xp", q[2])
			a.board.rotation = Vector3(0.10, 0.10, 0)
			for e: String in ["mp", "sp", "xp"]: q[2][e + "lag"][0].visible = false
			for i in 2:
				var c := Control.new()
				c.mouse_filter = Control.MOUSE_FILTER_IGNORE
				c.position = o + Vector2(368 + i * 72, 64)
				c.size = Vector2(66, 68)
				add_child(c)
				a.pic(c, Items.stack(["hp1", "mp1"][i]), 54)
		_fill(q[2], "hplag", hp_l)
		_fill(q[2], "hp", p.hp / p.mhp)
		_fill(q[2], "mp", p.mp / p.mmp, ui.flash_mp > 0)
		_fill(q[2], "sp", p.sp / p.msp, ui.flash_sp > 0)
		_fill(q[2], "xp", G.s.xp / p.need_xp())
		txt("%d / %d" % [ceili(p.hp), int(p.mhp)], o + Vector2(193, 43), 18, UI.CREAM, true)
		txt(str(G.s.lv), o + Vector2(316, 98), 23, Color(1, 0.88, 0.55), true)
		if G.s.perk > 0 or G.s.stat > 0: txt("Points to spend: press K", Vector2(28, y - 34), 17, Color(1, 0.86, 0.45))
		var ox := 28.0
		for e: String in p.fx:
			if e == "from" or not {"might": 1, "stone": 1, "swift": 1, "invis": 1, "poison": 1, "burn": 1, "fireward": 1, "feather": 1, "regen": 1, "cloak": 1, "ward": 1, "chill": 1, "frozen": 1}.has(e): continue
			var nm: String = e.capitalize()
			txt(nm, Vector2(ox, y - 56), 15, Color(0.7, 0.9, 1) if e not in ["poison", "burn", "chill", "frozen"] else Color(1, 0.5, 0.4))
			ox += UI.font(true).get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 14
		for i in 2:
			var fc := o + Vector2(401 + i * 72, 98)
			txt(str(G.s.flask[i]), fc + Vector2(17, 27), 19, UI.CREAM if G.s.flask[i] > 0 else Color(1, 0.4, 0.3), true)
			txt(["V", "B"][i], fc + Vector2(-19, -14), 14, UI.CREAM, true)
		if is_instance_valid(p.lock) and not p.cam.is_position_behind(p.lock.mid()):
			var lp_ := p.cam.unproject_position(p.lock.mid())
			draw_circle(lp_, 7, Color(0.1, 0.05, 0.03, 0.8))
			draw_circle(lp_, 4.5, Color(1, 0.9, 0.7))
		# hotbar
		var n := 8
		var s := 54.0
		var x0 := W * 0.5 - n * (s + 6) * 0.5
		_slots.call_deferred(x0, s)
		for i in n:
			var r := Rect2(x0 + i * (s + 6), H - s - 22, s, s)
			var h: String = G.s.hot[i]
			var on := h == "sp:" + p.cast_n
			if on: draw_rect(r.grow(1), Color(1, 0.85, 0.4), false, 3)
			if h != "":
				var c := UI.CREAM
				var t := h.substr(3)
				var cnt := ""
				if h.begins_with("sp:"): c = Magic.col(t).lightened(0.15)
				elif h.begins_with("it:"):
					cnt = str(G.game.count(t))
					c = {"potion": Color(0.9, 0.35, 0.35) if t.begins_with("hp") else Color(0.4, 0.55, 1) if t.begins_with("mp") else Color(0.5, 0.85, 0.4)}.get(Items.D[t].k, UI.CREAM)
					t = Items.D[t].n
				else:
					for it: Dictionary in G.s.inv:
						if it.get("uid", -1) == int(t):
							c = Items.col(it)
							t = it.n
							break
				if cnt != "": txt(cnt, r.position + Vector2(s - 16, 14), 13, UI.CREAM if int(cnt) > 0 else Color(1, 0.4, 0.3))
			txt(str(i + 1), r.position + Vector2(4, 14), 12, UI.DIM)
		if p.cast_n != "" and G.s.spells.has(p.cast_n): txt("Q  " + p.cast_n, Vector2(W * 0.5, H - s - 34), 16, Magic.col(p.cast_n).lightened(0.35), true)
		q = _st("purse", Rect2(W - 330, H - 86, 324, 82), "")
		if q[1]:
			a = q[0]
			var g := Geo.new()
			g.solid = false
			_slab(g, a.at(Vector2(8, 10)), a.at(Vector2(316, 76)), -0.05)
			g.set_mat(31, GILT, 0.08, 0.4)
			for i in 5: g.cyl(a.at(Vector2(290 + (i % 2) * 3, 66 - i * 5), 0.12), 0.11, 0.11, 0.035, 12)
			a._mi(g, a.board)
		var w := p.eq("weapon")
		if not w.is_empty():
			txt(Items.name(w), Vector2(W - 306, H - 50), 18, Items.col(w))
			if w.t == "bow": txt("Arrows %d" % G.game.count("arrow"), Vector2(W - 306, H - 24), 16, UI.DIM)
		txt("%d gold" % G.s.gold, Vector2(W - 150, H - 24), 17, UI.GOLD)
		_compass(p, W)
		_quest(p, W)
		if G.on: _online(p, W, H)
		# crosshair, stealth, focus
		var c := size * 0.5
		if p.draw > 0: draw_arc(c, 14 - p.draw * 7, 0, TAU, 24, Color(1, 0.95, 0.8, 0.9), 2)
		elif not p.mount: draw_circle(c, 2.5, Color(1, 0.96, 0.85, 0.75))
		if p.sneak:
			var seen_ := p.seen
			draw_arc(c + Vector2(0, -2), 26, PI * 1.15, PI * 1.85, 16, Color(1, 0.9 - seen_ * 0.7, 0.6 - seen_ * 0.5, 0.9), 2 + seen_ * 4)
			draw_arc(c + Vector2(0, -30), 26, PI * 0.15, PI * 0.85, 16, Color(1, 0.9 - seen_ * 0.7, 0.6 - seen_ * 0.5, 0.9), 2 + seen_ * 4)
			txt("Hidden" if seen_ < 0.1 else "Noticed" if seen_ < 1 else "Seen", c + Vector2(0, 40), 15, UI.CREAM, true)
		if not p.focus.is_empty() and not ui.open_win: txt("E   " + String(p.focus.label), c + Vector2(0, 74), 21, Color(1, 0.94, 0.78), true)
		var b := ui.boss
		if b and is_instance_valid(b) and not b.dead:
			q = _st("boss", Rect2(W * 0.5 - 370, 98, 740, 44), "")
			if q[1]:
				a = q[0]
				var g := Geo.new()
				g.solid = false
				_slab(g, a.at(Vector2(6, 4)), a.at(Vector2(734, 40)), -0.12, 25)
				a._mi(g, a.board)
				_tube(a, Rect2(28, 13, 684, 18), Color(0.72, 0.05, 0.05), "hp", q[2])
				q[2]["hplag"][0].visible = false
			_fill(q[2], "hp", b.hp / b.mhp)
			txt(b.nm, Vector2(W * 0.5, 126), 21, Color(1, 0.88, 0.7), true)
	func _compass(p: Player, W: float) -> void:
		var x := W * 0.5
		var hw := 260.0
		var e := _st("way", Rect2(x - 320, 2, 640, 70), "")
		var a: Stage = e[0]
		var mid := a.at(Vector2(320, 34))
		if e[1]:  # a drum of dark marble turning behind a gilded frame
			var g := Geo.new()
			g.solid = false
			g.set_mat(16, STONE, 0, 0.8)
			for s: float in [-1.0, 1.0]:
				g.box(mid + Vector3(0, s * 0.215, 0.02), Vector3(5.6, 0.08, 0.24), Basis.IDENTITY, true)
				g.xf = Transform3D(Basis.IDENTITY, mid + Vector3(s * 2.78, -0.3, 0.02))
				g.cyl(Vector3.ZERO, 0.13, 0.11, 0.6, 8)
				g.xf = Transform3D.IDENTITY
				g.set_mat(31, GILT, 0.06, 0.6)
				g.box(mid + Vector3(0, s * 0.17, 0.1), Vector3(5.4, 0.02, 0.06), Basis.IDENTITY, true)
				g.ball(mid + Vector3(s * 2.78, 0.33, 0.02), Vector3(0.09, 0.09, 0.09), 10, 6)
				g.set_mat(16, STONE, 0, 0.8)
			g.set_mat(23, Color(0.17, 0.15, 0.16), 0, 1.2)
			g.box(mid + Vector3(0, 0, -0.3), Vector3(5.4, 0.4, 0.1))
			g.set_mat(31, Color(1.5, 0.35, 0.2), 0.3, 0.6)
			g.box(mid + Vector3(0, 0.23, 0.17), Vector3(0.13, 0.13, 0.05), Basis(Vector3.BACK, PI / 4))
			a._mi(g, a.board)
			var L := []
			for i in 24:
				var m := MeshInstance3D.new()
				if i % 3 == 0: m.mesh = Stage.text(["N", "NE", "E", "SE", "S", "SW", "W", "NW"][i / 3], 25 if i % 6 == 0 else 17)
				else:
					var bm := BoxMesh.new()
					bm.size = Vector3(0.018, 0.12, 0.04)
					m.mesh = bm
				m.material_override = Stage.paint(Color(1, 0.35, 0.2) if i == 0 else UI.CREAM if i % 6 == 0 else UI.GOLD)
				a.board.add_child(m)
				L.append(m)
			e[2]["L"] = L
		if absf(e[2].get("yaw", 99.0) - p.yaw) > 0.001:
			e[2].yaw = p.yaw
			a.wake = maxi(a.wake, 2)
		for i in 24:
			var d := wrapf(-i * PI / 12 - p.yaw, -PI, PI)
			var m: MeshInstance3D = e[2]["L"][i]
			m.visible = absf(d) < 1.32
			m.position = mid + Vector3(-sin(d) / 0.97 * hw * 0.01, 0, -0.42 + cos(d) * 0.44)
			m.rotation.y = -d * 0.75
		var place := func(u: float) -> float:
			var d := wrapf(u - p.yaw, -PI, PI)
			return x - sin(d) / 0.97 * hw if absf(d) < 1.32 else -1.0
		if G.inside: return
		var me := p.global_position
		for pl: Dictionary in G.world.places:
			var v: Vector3 = pl.pos - me
			var d := Vector2(v.x, v.z).length()
			if d > 480 or pl.sub == "under" or pl.type == "rest": continue
			var q: float = place.call(atan2(-v.x, -v.z))
			if q > 0: draw_circle(Vector2(q, 66), 5.0 - d / 160.0, UI.GOLD if G.s.disc.has(str(pl.id)) else Color(0.7, 0.7, 0.7, 0.8))
		for ma in G.actors:  # people who need somebody
			if ma is Mob and ma.get_meta("mk", 0) > 0 and not ma.gone:
				var v: Vector3 = ma.global_position - me
				var d := Vector2(v.x, v.z).length()
				if d > 130: continue
				var q: float = place.call(atan2(-v.x, -v.z))
				if q < 0: continue
				var r := 7.0 - d / 45.0
				draw_colored_polygon(PackedVector2Array([Vector2(q, 66 - r - 1), Vector2(q + r, 66), Vector2(q, 66 + r + 1), Vector2(q - r, 66)]), Color(0.1, 0.06, 0.02))
				draw_colored_polygon(PackedVector2Array([Vector2(q, 67 - r), Vector2(q + r - 1.4, 66), Vector2(q, 65 + r), Vector2(q - r + 1.4, 66)]), Color(1, 0.8, 0.3) if ma.get_meta("mk") == 1 else Color(0.55, 0.85, 1))
		if G.s.get("wp") != null:  # the blue flag set on the map
			var v: Vector3 = G.s.wp - me
			var q: float = place.call(atan2(-v.x, -v.z))
			if q < 0: q = x + hw * signf(-wrapf(atan2(-v.x, -v.z) - p.yaw, -PI, PI))
			draw_line(Vector2(q, 80), Vector2(q, 58), Color(0.03, 0.08, 0.14), 4)
			draw_colored_polygon(PackedVector2Array([Vector2(q, 57), Vector2(q + 15, 63), Vector2(q, 70)]), Color(0.35, 0.8, 1))
			txt("%d m" % int(Vector2(v.x, v.z).length()), Vector2(q, 107), 13, Color(0.55, 0.88, 1), true)
		var tq: Dictionary = G.s.q.get(G.s.track, {})
		if not tq.is_empty():
			var at := Quests.at(Quests.cur(tq))
			if at != Vector3.INF:
				var v := at - me
				var q: float = place.call(atan2(-v.x, -v.z))
				if q < 0: q = x + hw * signf(-wrapf(atan2(-v.x, -v.z) - p.yaw, -PI, PI))
				draw_colored_polygon(PackedVector2Array([Vector2(q, 78), Vector2(q - 8, 66), Vector2(q, 60), Vector2(q + 8, 66)]), Color(1, 0.75, 0.25))
				txt("%d m" % int(v.length()), Vector2(q, 93), 13, UI.GOLD, true)
	func _quest(_p: Player, W: float) -> void:
		var q: Dictionary = G.s.q.get(G.s.track, {})
		if q.is_empty(): return
		var s := Quests.cur(q)
		if s.is_empty(): return
		var f := UI.font(false)
		var t: String = s.txt + ("  %d/%d" % [q.cnt, s.n] if s.has("n") else "")
		var th := minf(f.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, 320, 17, 3).y, 78)
		var hh := 62 + th
		var e := _st("quest", Rect2(W - 402, 4, 398, hh + 30), "")
		if e[1]:  # a sheet of parchment hanging from a gilded rod
			var a: Stage = e[0]
			var g := Geo.new()
			g.solid = false
			var c := a.at(Vector2(199, 14 + hh * 0.5))
			var w := 3.6
			var h := hh * 0.01
			g.set_mat(39, Color(0.95, 0.84, 0.62), 0, 2.0)
			g.box(c + Vector3(0, 0, -0.08), Vector3(w, h, 0.03), Basis.IDENTITY, true)
			g.set_mat(39, Color(0.68, 0.52, 0.32), 0, 2.0)
			for sg: float in [-1.0, 1.0]: g.box(c + Vector3(sg * (w * 0.5 - 0.03), 0, -0.07), Vector3(0.06, h, 0.04), Basis.IDENTITY, true)
			for sg: float in [-1.0, 1.0]:
				g.xf = Transform3D(Basis(Vector3.BACK, -PI / 2), c + Vector3(-w * 0.5 - 0.06, sg * h * 0.5, 0))
				g.set_mat(39, Color(0.85, 0.7, 0.48), 0, 2.0)
				g.cyl(Vector3(0, 0.08, 0), 0.085, 0.085, w - 0.04, 12)
				g.set_mat(31, GILT, 0.06, 0.4)
				for y: float in [0.0, w + 0.06]: g.cyl(Vector3(0, y, 0), 0.11, 0.11, 0.07, 12)
				g.xf = Transform3D.IDENTITY
			g.set_mat(32, Color(0.75, 0.08, 0.07), 0.05, 0.5)
			g.ball(c + Vector3(w * 0.5 - 0.3, -h * 0.5 + 0.02, 0.09), Vector3(0.15, 0.15, 0.05), 12, 6)
			a._mi(g, a.board)
		draw_string(UI.font(true), Vector2(W - 366, 46), q.n, HORIZONTAL_ALIGNMENT_LEFT, 326, 20, Color(0.42, 0.1, 0.05))
		draw_multiline_string(f, Vector2(W - 366, 70), t, HORIZONTAL_ALIGNMENT_LEFT, 320, 17, 3, UI.INK)
	func _msgs(W: float, H: float) -> void:
		var y := 150.0
		for x: Array in ui.toasts:
			var c: Color = x[1]
			c.a = clampf(x[2], 0, 1)
			txt(x[0], Vector2(30, y), 18, c, false, false)
			y += 25
		if ui.banners.size() > 0 and not ui.open_win:
			var b: Array = ui.banners[0]
			var a := clampf(ui.ban_t * 2, 0, 1) * clampf(4.2 - ui.ban_t, 0, 1)
			txt(b[0], Vector2(W * 0.5, H * 0.27), 44, Color(1, 0.88, 0.6, a), true)
			txt(b[1], Vector2(W * 0.5, H * 0.27 + 34), 21, Color(0.9, 0.84, 0.72, a), true, false)
		if ui.sub[2] > 0:
			txt(ui.sub[0], Vector2(W * 0.5, H - 172), 18, UI.GOLD, true)
			txt(ui.sub[1], Vector2(W * 0.5, H - 146), 22, UI.CREAM, true, false)
	func _barks(p: Player) -> void:
		if not p.cam.is_inside_tree(): return
		for a in G.actors:
			if a is Remote: _person(p, a)
			if not a is Mob or a == ui.boss or a.dead: continue
			var m: Mob = a
			var d := m.global_position.distance_to(p.global_position)
			if m.npc.has("role") and d < 130 and (Engine.get_process_frames() + m.uid) % 40 == 0:  # who wants something from you: 2 your quest, 1 a new one
				m.set_meta("mk", 0 if m.gone or m.foe != null else 2 if not Quests.talk_stage(m.npc).is_empty() else 1 if Plight.open(m.npc) or not Tales.offer(m.npc).is_empty() else 0)
			var mk: int = m.get_meta("mk", 0)
			if d > (26 if mk == 0 else 110): continue
			var at := m.global_position + Vector3(0, m.tall + 0.35, 0)
			if p.cam.is_position_behind(at): continue
			var s := p.cam.unproject_position(at)
			if not s.is_finite() or absf(s.x) > 6000 or absf(s.y) > 6000: continue
			if m.npc.has("role") and not m.gone and m.foe == null:
				var due := mk == 2
				if mk > 0:
					var t := Time.get_ticks_msec() * 0.003
					var c := s + Vector2(0, -20 + sin(t) * 3)
					var w := 9.0 * absf(cos(t * 0.6)) + 2.0
					draw_colored_polygon(PackedVector2Array([c + Vector2(0, -15), c + Vector2(w + 2, 0), c + Vector2(0, 15), c + Vector2(-w - 2, 0)]), Color(0.12, 0.07, 0.02, 0.9))
					draw_colored_polygon(PackedVector2Array([c + Vector2(0, -12), c + Vector2(w, 0), c + Vector2(0, 12), c + Vector2(-w, 0)]), Color(0.55, 0.85, 1) if due else Color(1, 0.8, 0.3))
			if m.hp < m.mhp or m.keep:
				draw_rect(Rect2(s.x - 32, s.y, 64, 6), Color(0.05, 0.03, 0.02, 0.8))
				draw_rect(Rect2(s.x - 31, s.y + 1, 62 * clampf(m.hp / m.mhp, 0, 1), 4), Color(0.7, 0.13, 0.1) if m.team != "player" else Color(0.35, 0.7, 0.35))
				if d < 14: txt("%s  %d" % [m.nm, m.lv], s + Vector2(0, -6), 14, UI.CREAM, true)
		for b: Array in ui.barks:
			if not is_instance_valid(b[0]): continue
			var at: Vector3 = b[0].global_position + Vector3(0, b[0].tall + 0.6, 0)
			if at.distance_to(p.global_position) > 24 or p.cam.is_position_behind(at): continue
			txt(b[1], p.cam.unproject_position(at), 18, Color(1, 0.97, 0.88, clampf(b[2], 0, 1)), true, false)
	# ---------- online ----------
	func _person(p: Player, a: Remote) -> void:
		var d := a.global_position.distance_to(p.global_position)
		if d > 70 or a.fl & 4 and d > 8 or a.fl & 128: return
		var at := a.global_position + Vector3(0, a.tall + (0.35 if not a.mount else 1.5), 0)
		if p.cam.is_position_behind(at): return
		var s := p.cam.unproject_position(at)
		var foe := Actor.foes(p, a)
		var mate := false
		for q: Array in G.net.party: mate = mate or q[0] == a.pid
		txt(a.nm + ("  (down)" if a.dead else "  %d" % a.lv), s + Vector2(0, -8), 16, Color(1, 0.45, 0.4) if foe else Color(0.6, 0.82, 1) if mate else UI.CREAM, true)
		if a.inf.get("guild", "") != "" and d < 25: txt("<" + a.inf.guild + ">", s + Vector2(0, -26), 13, Color(0.6, 0.85, 0.6), true, false)
		draw_rect(Rect2(s.x - 34, s.y, 68, 6), Color(0.05, 0.03, 0.02, 0.8))
		draw_rect(Rect2(s.x - 33, s.y + 1, 66 * clampf(a.hp / a.mhp, 0, 1), 4), Color(0.75, 0.15, 0.12) if foe else Color(0.35, 0.7, 0.35))
	func _online(p: Player, W: float, H: float) -> void:
		var n := G.net
		var hy := 100.0 if not ui.boss else 146.0
		for q: Array in G.deeds.hud():
			txt(q[0], Vector2(W * 0.5, hy), 19, q[1], true)
			if q[2] >= 0:
				bar(Rect2(W * 0.5 - 150, hy + 8, 300, 10), q[2], q[3])
				hy += 16
			hy += 24
		var y := H - 176.0
		var shown := 0
		for i in range(n.lines.size() - 1, -1, -1):
			var l: Array = n.lines[i]
			if shown >= 7 or l[2] <= 0: break
			var c: Color = l[1]
			c.a = clampf(l[2], 0, 1)
			txt(l[0], Vector2(28, y), 16, c, false, false)
			y -= 21
			shown += 1
		y = 190.0
		for q: Array in n.party:
			if q[0] == n.id: continue
			var v: Array = n.pp.get(q[0], [])
			if v.is_empty(): continue
			txt("%s  %d" % [q[1], v[5]], Vector2(W - 230, y), 16, Color(0.6, 0.82, 1))
			bar(Rect2(W - 230, y + 8, 180, 8), v[3] / maxf(v[4], 1), Color(0.35, 0.7, 0.35))
			y += 42
			if not G.inside and v[1] == "out":
				var to: Vector3 = v[2] - p.global_position
				var a := wrapf(atan2(-to.x, -to.z) - p.yaw, -PI, PI)
				if absf(a) < 1.32: draw_circle(Vector2(W * 0.5 - sin(a) / 0.97 * 260.0, 66), 5, Color(0.45, 0.72, 1))
		if not n.asks.is_empty():
			var q: Array = n.asks[0]
			var t: String = {"party": "%s invites you to a party", "guild": "%s invites you to the guild " + str(q[3]).replace("%", ""), "trade": "%s wants to trade", "duel": "%s challenges you to a duel", "ready": "Your %s is ready. Go now?", "war": "The guild %s declares war on yours. Accept?"}.get(q[0], "%s") % q[2]
			txt(t, Vector2(W * 0.5, H * 0.36), 24, Color(0.75, 0.88, 1), true)
			txt("Y  accept        N  decline", Vector2(W * 0.5, H * 0.36 + 28), 18, UI.CREAM, true, false)
