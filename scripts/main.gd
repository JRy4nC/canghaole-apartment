extends Node3D

const SHOT_DIR := "res://screenshots/final"
const RefinedSceneScript := preload("res://scripts/refined_scene.gd")

var cam: Camera3D
var env: Environment
var ctx: Dictionary
var cam_attr: CameraAttributesPractical
var lights_interior: Array[Light3D] = []
var studio_key: DirectionalLight3D
var studio_fill: DirectionalLight3D
var lamp_spot: SpotLight3D
var lamp_omni: OmniLight3D
var window_spot: SpotLight3D
var crt_omni: OmniLight3D
var window_fill: OmniLight3D


func _ready() -> void:
	_setup_environment()
	ctx = RefinedSceneScript.build(self)
	_setup_lights()
	_setup_camera()
	var uargs := OS.get_cmdline_user_args()
	if "--shots" in uargs:
		call_deferred("_run_shots", uargs)
	else:
		_apply_shot(_shot_defs()[0])


func _setup_environment() -> void:
	var we := WorldEnvironment.new()
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.008, 0.012, 0.022)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.34, 0.42, 0.58)
	env.ambient_light_energy = 0.18
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.0
	env.tonemap_white = 6.0

	env.glow_enabled = true
	env.glow_intensity = 0.65
	env.glow_strength = 1.0
	env.glow_bloom = 0.08
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.glow_hdr_threshold = 1.10
	env.glow_hdr_scale = 2.0

	env.ssr_enabled = true
	env.ssr_max_steps = 32
	env.ssr_fade_in = 0.2
	env.ssr_fade_out = 1.5
	env.ssr_depth_tolerance = 0.25

	env.ssao_enabled = true
	env.ssao_radius = 1.0
	env.ssao_intensity = 2.2
	env.ssao_power = 1.5
	env.ssao_detail = 0.5
	env.ssao_light_affect = 0.2

	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.0065
	env.volumetric_fog_albedo = Color(0.62, 0.68, 0.80)
	env.volumetric_fog_emission = Color(0.05, 0.045, 0.04)
	env.volumetric_fog_emission_energy = 0.04
	env.volumetric_fog_anisotropy = 0.45
	env.volumetric_fog_length = 32.0
	env.volumetric_fog_detail_spread = 1.5
	env.volumetric_fog_ambient_inject = 0.05

	we.environment = env
	add_child(we)


func _add_omni(pos: Vector3, color: Color, energy: float, rng: float, atten: float = 1.0, shadow: bool = false) -> OmniLight3D:
	var o := OmniLight3D.new()
	o.position = pos
	o.light_color = color
	o.light_energy = energy
	o.omni_range = rng
	o.omni_attenuation = atten
	o.shadow_enabled = shadow
	o.light_specular = 0.35
	add_child(o)
	lights_interior.append(o)
	return o


func _setup_lights() -> void:
	# hanging lamp: warm tungsten pool
	lamp_spot = SpotLight3D.new()
	lamp_spot.position = Vector3(5.30, 2.12, 5.32)
	lamp_spot.rotation_degrees = Vector3(-90, 0, 0)
	lamp_spot.light_color = Color(1.0, 0.72, 0.42)
	lamp_spot.light_energy = 3.4
	lamp_spot.spot_range = 7.0
	lamp_spot.spot_angle = 60.0
	lamp_spot.spot_angle_attenuation = 1.3
	lamp_spot.spot_attenuation = 1.1
	lamp_spot.shadow_enabled = true
	lamp_spot.shadow_bias = 0.03
	lamp_spot.shadow_blur = 1.5
	lamp_spot.light_specular = 0.45
	lamp_spot.light_volumetric_fog_energy = 1.8
	add_child(lamp_spot)
	lights_interior.append(lamp_spot)

	lamp_omni = _add_omni(Vector3(5.30, 2.25, 5.32), Color(1.0, 0.76, 0.48), 0.85, 6.5, 1.15, false)

	# cool rainy window light from the south
	window_spot = SpotLight3D.new()
	window_spot.position = Vector3(5.15, 2.55, 9.0)
	add_child(window_spot)
	window_spot.look_at(Vector3(5.0, 0.55, 4.7), Vector3.UP)
	window_spot.light_color = Color(0.42, 0.58, 0.95)
	window_spot.light_energy = 2.5
	window_spot.spot_range = 14.0
	window_spot.spot_angle = 40.0
	window_spot.spot_angle_attenuation = 1.1
	window_spot.spot_attenuation = 1.0
	window_spot.shadow_enabled = true
	window_spot.shadow_bias = 0.04
	window_spot.shadow_blur = 2.0
	window_spot.light_specular = 0.40
	window_spot.light_volumetric_fog_energy = 2.6
	lights_interior.append(window_spot)
	window_fill = _add_omni(Vector3(5.15, 1.65, 6.70), Color(0.42, 0.58, 0.95), 0.35, 3.8, 1.4, false)

	# CRT glow
	crt_omni = _add_omni(Vector3(4.15, 1.15, 5.50), Color(0.48, 0.68, 1.0), 0.38, 2.6, 1.7, false)

	# rest of the flat
	_add_omni(Vector3(4.62, 2.42, 1.25), Color(1.0, 0.82, 0.62), 0.42, 4.2, 1.3)
	_add_omni(Vector3(2.75, 2.35, 2.0), Color(0.72, 0.80, 1.0), 0.18, 3.4, 1.5)
	_add_omni(Vector3(8.70, 2.25, 3.50), Color(0.55, 0.70, 1.0), 0.42, 4.2, 1.4)
	_add_omni(Vector3(1.60, 2.35, 5.55), Color(1.0, 0.74, 0.52), 0.90, 4.8, 1.25)
	_add_omni(Vector3(8.60, 2.35, 5.60), Color(1.0, 0.80, 0.62), 0.80, 4.8, 1.25)
	_add_omni(Vector3(9.20, 2.35, 1.60), Color(1.0, 0.85, 0.70), 1.00, 4.4, 1.2)
	_add_omni(Vector3(7.00, 2.35, 1.60), Color(1.0, 0.88, 0.72), 0.85, 4.0, 1.3)
	_add_omni(Vector3(1.12, 2.30, 1.00), Color(0.80, 0.88, 1.0), 0.30, 3.4, 1.35)
	_add_omni(Vector3(1.12, 2.30, 3.00), Color(0.55, 0.65, 0.85), 0.20, 3.4, 1.4)
	_add_omni(Vector3(5.10, 2.45, 4.55), Color(1.0, 0.82, 0.62), 0.55, 5.5, 1.2)

	# studio lights for the cutaway shot
	studio_key = DirectionalLight3D.new()
	studio_key.rotation_degrees = Vector3(-52, -32, 0)
	studio_key.light_color = Color(1.0, 0.95, 0.88)
	studio_key.light_energy = 1.2
	studio_key.shadow_enabled = true
	studio_key.visible = false
	add_child(studio_key)
	studio_fill = DirectionalLight3D.new()
	studio_fill.rotation_degrees = Vector3(-32, 140, 0)
	studio_fill.light_color = Color(0.72, 0.82, 1.0)
	studio_fill.light_energy = 0.28
	studio_fill.visible = false
	add_child(studio_fill)


func _setup_camera() -> void:
	cam = Camera3D.new()
	cam.name = "Camera"
	cam.near = 0.04
	cam.far = 80.0
	cam.current = true
	add_child(cam)
	cam_attr = CameraAttributesPractical.new()
	cam_attr.dof_blur_far_enabled = true
	cam_attr.dof_blur_far_distance = 8.5
	cam_attr.dof_blur_far_transition = 3.5
	cam_attr.dof_blur_amount = 0.06
	cam.attributes = cam_attr


func _shot_defs() -> Array:
	return [
		{"name": "01_living_hero", "kind": "interior", "pos": Vector3(4.82, 1.58, 3.28), "target": Vector3(5.28, 1.12, 6.30), "fov": 68.0},
		{"name": "02_tv_wall", "kind": "interior", "pos": Vector3(5.62, 1.45, 5.95), "target": Vector3(3.50, 1.05, 5.35), "fov": 52.0},
		{"name": "03_sofa", "kind": "interior", "pos": Vector3(3.95, 1.50, 4.45), "target": Vector3(6.35, 0.95, 5.65), "fov": 62.0},
		{"name": "04_window_rain", "kind": "interior", "pos": Vector3(5.15, 1.45, 5.35), "target": Vector3(5.15, 1.35, 7.15), "fov": 58.0},
		{"name": "05_foyer", "kind": "interior", "pos": Vector3(4.95, 1.55, 2.85), "target": Vector3(4.95, 1.35, 0.10), "fov": 68.0},
		{"name": "06_west_hall", "kind": "interior", "pos": Vector3(4.30, 1.55, 4.55), "target": Vector3(2.55, 1.25, 1.20), "fov": 62.0},
		{"name": "07_east_hall", "kind": "interior", "pos": Vector3(6.35, 1.55, 3.50), "target": Vector3(10.30, 1.25, 3.50), "fov": 66.0},
		{"name": "08_sister", "kind": "interior", "pos": Vector3(2.45, 1.55, 5.05), "target": Vector3(0.95, 1.05, 6.25), "fov": 66.0},
		{"name": "09_master", "kind": "interior", "pos": Vector3(8.60, 1.55, 4.55), "target": Vector3(9.25, 1.05, 6.20), "fov": 70.0},
		{"name": "10_study", "kind": "interior", "pos": Vector3(9.92, 1.55, 2.62), "target": Vector3(8.85, 1.05, 0.90), "fov": 64.0},
		{"name": "11_kitchen", "kind": "interior", "pos": Vector3(7.88, 1.55, 0.50), "target": Vector3(6.55, 0.95, 2.35), "fov": 68.0},
		{"name": "12_cutaway", "kind": "cutaway", "pos": Vector3(14.2, 11.0, 14.6), "target": Vector3(5.1, 0.55, 3.4), "fov": 32.0},
	]


func _apply_shot(s: Dictionary) -> void:
	var kind: String = s.kind
	var ceiling: Node3D = ctx.ceiling
	var outside: Node3D = ctx.outside
	var shell: Node3D = ctx.shell
	var cutaway := kind == "cutaway"
	ceiling.visible = not cutaway
	outside.visible = not cutaway
	shell.scale = Vector3(1.0, 0.34, 1.0) if cutaway else Vector3.ONE
	for n in ctx.props.get_children():
		var nm := String(n.name)
		if nm.begins_with("Curtain") or nm.begins_with("CurtainRod"):
			n.visible = not cutaway
	for l in lights_interior:
		l.visible = not cutaway
	studio_key.visible = cutaway
	studio_fill.visible = cutaway
	if cutaway:
		env.ambient_light_energy = 0.42
		env.background_color = Color(0.06, 0.07, 0.085)
		env.volumetric_fog_enabled = false
		env.glow_intensity = 0.5
		cam.attributes = null
		cam.projection = Camera3D.PROJECTION_PERSPECTIVE
		cam.fov = float(s.fov)
		cam.position = s.pos
		cam.look_at(s.target, Vector3.UP)
	else:
		env.ambient_light_energy = 0.18
		env.background_color = Color(0.008, 0.012, 0.022)
		env.volumetric_fog_enabled = true
		env.glow_intensity = 0.65
		cam.attributes = cam_attr
		cam.projection = Camera3D.PROJECTION_PERSPECTIVE
		cam.fov = float(s.fov)
		cam.position = s.pos
		cam.look_at(s.target, Vector3.UP)


func _run_shots(uargs: PackedStringArray) -> void:
	var shots := _shot_defs()
	for a in uargs:
		if a.begins_with("--only="):
			var wanted: PackedStringArray = a.substr(7).split(",")
			var chosen: Array = []
			for sd in shots:
				if String(sd.name) in wanted:
					chosen.append(sd)
			shots = chosen
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SHOT_DIR))
	await get_tree().process_frame
	for s in shots:
		_apply_shot(s)
		for i in range(4):
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		var path: String = SHOT_DIR + "/" + String(s.name) + ".png"
		img.save_png(path)
		print("SHOT ", path, " ", img.get_size())
	get_tree().quit()
