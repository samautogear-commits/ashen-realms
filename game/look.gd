class_name Look
# How rich the picture is.  Five ready-made sets, and a switch for every costly part.
const SETS := ["Low", "Medium", "High", "Ultra", "Cinematic"]
const KEYS := {  # key: [name in the settings, choices, value in each of the five sets]
	"aa": ["Smooth edges", ["Off", "Simple", "Good", "Best", "Over time"], [1, 1, 2, 2, 3]],
	"shad": ["Shadows", ["Simple", "Medium", "Fine", "Very fine"], [0, 1, 2, 3, 3]],
	"relief": ["Deep stones and walls", ["Off", "On", "Finest"], [0, 1, 1, 2, 2]],
	"ao": ["Soft shade in corners", ["Off", "On", "On, with bounced light"], [0, 1, 1, 2, 2]],
	"mist": ["Mist and light beams in the air", ["Off", "On", "Finest"], [0, 0, 1, 1, 2]],
	"cloud": ["Clouds", ["Simple", "Good", "Finest"], [0, 1, 1, 2, 2]],
	"mirror": ["Reflections", ["Simple", "Water", "Water and wet ground"], [0, 1, 1, 2, 2]],
	"grass": ["Grass and small things", ["Little", "Medium", "Much", "Very much"], [0, 1, 2, 2, 3]],
	"touch": ["Shadows where things touch", ["Off", "On"], [0, 1, 1, 1, 1]],
	"shaft": ["Light shafts from the sun", ["Off", "On"], [0, 1, 1, 1, 1]],
	"glow": ["Glow", ["Off", "Soft", "Strong"], [1, 1, 1, 1, 1]],
	"expo": ["Eyes get used to light and dark", ["Off", "On"], [0, 0, 1, 1, 1]],
	"heat": ["Heat and shock waves", ["Off", "On"], [0, 1, 1, 1, 1]],
	"rays": ["Traced light (slower, very real)", ["Off", "On"], [0, 0, 0, 0, 1]],
	"dof": ["Blur far away", ["Off", "On"], [0, 0, 0, 0, 1]],
	"blur": ["Blur while turning", ["Off", "On"], [0, 0, 0, 0, 0]],
	"dyn": ["Keep it fast by itself", ["Off", "On"], [1, 1, 1, 1, 0]]}
static var post: Post
static var cam: CameraAttributesPractical
static var scale := 1.0
static var slow := 0.0
static var calm := 0.0
static var avg := 0.016
static func preset(n: int) -> void:
	G.cfg.quality = n
	for k: String in KEYS: G.cfg[k] = KEYS[k][2][n]
static func changed() -> bool:
	for k: String in KEYS:
		if v(k) != KEYS[k][2][clampi(int(G.cfg.get("quality", 2)), 0, 4)]: return true
	return false
static func fresh() -> void:  # settings from an older version: start with the new look, once
	if int(G.cfg.get("look", 0)) < 7:
		preset(clampi(int(G.cfg.get("quality", 2)), 0, 3))
		G.cfg.look = 7
		G.cfg.ink = false
		G.cfg.pixel = 0
		G.cfg.sharp = 0.45
static func v(k: String) -> int: return int(G.cfg.get(k, KEYS[k][2][clampi(int(G.cfg.get("quality", 2)), 0, 4)]))
static func rid(e: Environment) -> RID: return e.get_rid()
static func set_up(w: World) -> void:
	var e := w.env
	var vp := w.get_viewport()
	var aa := v("aa")
	vp.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X, Viewport.MSAA_DISABLED][aa] as Viewport.MSAA
	vp.screen_space_aa = (Viewport.SCREEN_SPACE_AA_SMAA if aa in [1, 2, 3] else Viewport.SCREEN_SPACE_AA_DISABLED) as Viewport.ScreenSpaceAA
	vp.use_taa = aa == 4
	var s := v("shad")
	w.sun.directional_shadow_max_distance = [70.0, 110.0, 170.0, 240.0][s]
	w.sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if s < 1 else DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	w.sun.directional_shadow_blend_splits = s >= 2
	w.sun.directional_shadow_split_1 = 0.07
	w.sun.directional_shadow_split_2 = 0.2
	w.sun.directional_shadow_split_3 = 0.48
	RenderingServer.directional_shadow_atlas_set_size([2048, 3072, 4096, 6144][s], true)
	RenderingServer.directional_soft_shadow_filter_set_quality(([RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW, RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM, RenderingServer.SHADOW_QUALITY_SOFT_HIGH][s]) as RenderingServer.ShadowQuality)
	RenderingServer.positional_soft_shadow_filter_set_quality(([RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW, RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM][s]) as RenderingServer.ShadowQuality)
	RenderingServer.global_shader_parameter_set("w_det", float(v("relief")))
	var ao := v("ao")
	e.ssao_enabled = ao >= 1
	e.ssao_radius = 1.6
	e.ssao_intensity = 2.0
	e.ssao_power = 1.5
	e.ssao_light_affect = 0.12
	e.ssil_enabled = ao >= 2
	e.ssil_intensity = 0.9
	e.ssil_radius = 4.0
	e.ssr_enabled = v("mirror") >= 2
	e.ssr_max_steps = 40
	e.ssr_fade_in = 0.2
	e.sdfgi_enabled = v("rays") >= 1  # light that bounces, traced through a small copy of the world
	e.sdfgi_use_occlusion = true
	e.sdfgi_cascades = 5
	e.sdfgi_min_cell_size = 0.3
	e.sdfgi_energy = 1.1
	e.sdfgi_read_sky_light = true
	var m := v("mist")
	e.volumetric_fog_enabled = m >= 1
	e.volumetric_fog_density = 0.0
	e.volumetric_fog_length = 130.0
	e.volumetric_fog_detail_spread = 1.6
	e.volumetric_fog_anisotropy = 0.55
	e.volumetric_fog_ambient_inject = 0.35
	e.volumetric_fog_temporal_reprojection_enabled = true
	e.volumetric_fog_temporal_reprojection_amount = 0.92
	RenderingServer.environment_set_volumetric_fog_volume_size([64, 64, 96][m], [48, 64, 96][m])
	RenderingServer.environment_set_volumetric_fog_filter_active(true)
	w.mist_box.visible = m >= 1
	w.m_sky.set_shader_parameter("steps", [10.0, 26.0, 36.0][v("cloud")])
	for q: ShaderMaterial in [w.m_water, w.m_river]: q.set_shader_parameter("mirror", 1.0 if v("mirror") >= 1 else 0.0)
	var g := v("grass")
	for k: String in w.lawn: (w.lawn[k] as Node3D).visible = g >= {"Grass": 0, "Near": 2, "Stones": 0, "Sticks": 1, "Ferns": 1, "Lush": 3}[k]
	var gl := v("glow")
	e.glow_enabled = gl >= 1
	e.glow_intensity = 0.55 if gl < 2 else 1.0
	e.glow_bloom = 0.0
	e.glow_hdr_threshold = 1.35 if gl < 2 else 1.1
	e.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	var inky := bool(G.cfg.get("ink", false))
	e.adjustment_saturation = 1.18 if inky else 1.03
	e.adjustment_contrast = 1.04
	if cam:
		cam.auto_exposure_enabled = v("expo") >= 1
		cam.dof_blur_far_enabled = v("dof") >= 1
	if post:
		post.on = {"sharp": G.cfg.get("sharp", 0.45), "vig": 0.34, "touch": float(v("touch")), "blur": 0.55 * v("blur"), "shaft": 0.55 * v("shaft")}
	scale = 1.0
	zoom(vp)
static func zoom(vp: Viewport) -> void:
	var px: int = G.cfg.get("pixel", 0)
	vp.scaling_3d_mode = ([Viewport.SCALING_3D_MODE_FSR if scale < 0.99 and v("aa") != 4 else Viewport.SCALING_3D_MODE_BILINEAR, Viewport.SCALING_3D_MODE_NEAREST, Viewport.SCALING_3D_MODE_NEAREST][px]) as Viewport.Scaling3DMode
	vp.scaling_3d_scale = [1.0, 0.6, 0.4][px] * (scale if px == 0 else 1.0)
	vp.fsr_sharpness = 0.6
static func make(we: WorldEnvironment) -> void:
	if DisplayServer.get_name() == "headless" or RenderingServer.get_rendering_device() == null: return
	post = Post.new()
	var c := Compositor.new()
	c.compositor_effects = [post]
	we.compositor = c
	cam = CameraAttributesPractical.new()
	cam.auto_exposure_scale = 0.32
	cam.auto_exposure_speed = 1.2
	cam.auto_exposure_min_sensitivity = 78.0
	cam.auto_exposure_max_sensitivity = 175.0
	cam.dof_blur_far_distance = 70.0
	cam.dof_blur_far_transition = 260.0
	cam.dof_blur_amount = 0.045
	we.camera_attributes = cam
static func hot(p: Vector3, r: float, s: float, life: float) -> void:  # the air trembles here; s below 0: a wave runs outward
	if post == null or v("heat") < 1: return
	var now := Time.get_ticks_msec() * 0.001
	if post.spots.size() > 7: post.spots = post.spots.filter(func(q: Array) -> bool: return q[3] > now)
	if post.spots.size() < 12: post.spots.append([p, r, s, now + life, now])
static func tick(dt: float, w: World) -> void:
	if post:
		var now := Time.get_ticks_msec() * 0.001
		if post.spots.size() > 0 and post.spots[0][3] < now: post.spots = post.spots.filter(func(q: Array) -> bool: return q[3] > now)
	# when the pictures come too slowly, draw a little smaller; when there is time to spare, larger again
	avg = lerpf(avg, minf(dt, 0.1), 0.04)
	if v("dyn") < 1 or int(G.cfg.get("pixel", 0)) > 0 or G.game.loading: return
	calm -= dt
	if calm > 0: return
	if avg > 1.0 / 50.0 and scale > 0.68:
		scale = maxf(scale - 0.08, 0.68)
		calm = 2.0
		zoom(w.get_viewport())
	elif avg < 1.0 / 58.0 and scale < 1.0:
		slow += dt
		if slow > 6.0:
			slow = 0.0
			scale = minf(scale + 0.08, 1.0)
			calm = 4.0
			zoom(w.get_viewport())
	else: slow = 0.0
