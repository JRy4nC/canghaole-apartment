extends Node3D

const SHOT_DIR := "res://screenshots"
const FONT_PATH := "res://assets/fonts/WenQuanYiZenHei.ttc"
const WhiteboxScript := preload("res://scripts/whitebox.gd")

var cam: Camera3D
var env: Environment
var wb: Dictionary
var dir_key: DirectionalLight3D
var dir_fill: DirectionalLight3D
var omnis: Array[OmniLight3D] = []
var overlay: CanvasLayer
var font: Font


func _ready() -> void:
	font = load(FONT_PATH)
	_setup_environment()
	wb = WhiteboxScript.build(self)
	_setup_lights()
	_setup_camera()
	_build_overlay()
	var uargs := OS.get_cmdline_user_args()
	if "--shots" in uargs:
		call_deferred("_run_shots", uargs)
	else:
		_apply_shot(_shot_defs()[2])


func _setup_environment() -> void:
	var we := WorldEnvironment.new()
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.07, 0.08, 0.095)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.82, 0.86, 0.95)
	env.ambient_light_energy = 0.58
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.0
	env.ssao_enabled = false
	we.environment = env
	add_child(we)


func _add_omni(pos: Vector3, energy: float, rng: float) -> void:
	var o := OmniLight3D.new()
	o.position = pos
	o.light_color = Color(1.0, 0.95, 0.88)
	o.light_energy = energy
	o.omni_range = rng
	o.omni_attenuation = 1.0
	o.shadow_enabled = false
	add_child(o)
	omnis.append(o)


func _setup_lights() -> void:
	dir_key = DirectionalLight3D.new()
	dir_key.name = "KeyLight"
	dir_key.rotation_degrees = Vector3(-58, -35, 0)
	dir_key.light_color = Color(1.0, 0.97, 0.92)
	dir_key.light_energy = 1.15
	dir_key.shadow_enabled = true
	dir_key.directional_shadow_max_distance = 40.0
	dir_key.shadow_opacity = 0.8
	add_child(dir_key)

	dir_fill = DirectionalLight3D.new()
	dir_fill.name = "FillLight"
	dir_fill.rotation_degrees = Vector3(-35, 140, 0)
	dir_fill.light_color = Color(0.78, 0.85, 1.0)
	dir_fill.light_energy = 0.22
	dir_fill.shadow_enabled = false
	add_child(dir_fill)

	# one soft fill per space (no shadows) for interior shots
	_add_omni(Vector3(5.1, 2.40, 5.2), 0.52, 6.0)   # living
	_add_omni(Vector3(4.6, 2.35, 1.2), 0.42, 5.0)   # foyer / nook
	_add_omni(Vector3(2.75, 2.35, 2.0), 0.38, 5.0)  # west hallway
	_add_omni(Vector3(8.6, 2.35, 3.5), 0.38, 5.0)   # east hallway
	_add_omni(Vector3(1.6, 2.35, 5.6), 0.42, 5.5)   # sister room
	_add_omni(Vector3(8.6, 2.35, 5.6), 0.42, 5.5)   # master
	_add_omni(Vector3(9.2, 2.35, 1.5), 0.38, 5.0)   # study
	_add_omni(Vector3(7.0, 2.35, 1.5), 0.38, 5.0)   # kitchen


func _setup_camera() -> void:
	cam = Camera3D.new()
	cam.name = "Camera"
	cam.near = 0.05
	cam.far = 80.0
	cam.current = true
	add_child(cam)


# ─────────────────────────────────────────────────────────────
# overlay (only visible in the top-down plan shot)
# ─────────────────────────────────────────────────────────────

func _ov_label(parent: Control, text: String, x: float, y: float, w: float, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.position = Vector2(x, y)
	l.size = Vector2(w, 26)
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	parent.add_child(l)
	return l


func _build_overlay() -> void:
	overlay = CanvasLayer.new()
	overlay.name = "PlanOverlay"
	overlay.layer = 10
	overlay.visible = false
	add_child(overlay)

	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(root)

	var ink := Color(0.90, 0.92, 0.94)
	var muted := Color(0.62, 0.67, 0.73)
	var accent := Color(0.60, 0.78, 0.96)
	var warm := Color(0.98, 0.84, 0.62)
	var blue := Color(0.55, 0.74, 0.98)

	var px := 1516.0
	var py := 36.0
	var pw := 388.0
	var ph := 1008.0
	var panel := ColorRect.new()
	panel.position = Vector2(px, py)
	panel.size = Vector2(pw, ph)
	panel.color = Color(0.065, 0.078, 0.10, 0.93)
	root.add_child(panel)

	var x := px + 20.0
	var w := pw - 40.0
	var y := py + 18.0

	_ov_label(root, "藏好了 · 客厅白模", x, y, w, 24, ink)
	y += 34.0
	_ov_label(root, "门洞版 v0.2 · 新布局 · 约 75㎡", x, y, w, 12, muted)
	y += 22.0
	var div := ColorRect.new()
	div.position = Vector2(x, y)
	div.size = Vector2(w, 1)
	div.color = Color(0.35, 0.40, 0.46)
	root.add_child(div)
	y += 12.0

	_ov_label(root, "空间（宽×深 / 面积）", x, y, w, 14, accent)
	y += 24.0
	var rooms := [
		"客厅      3.6×4.2   15.1㎡",
		"妹妹房    3.3×3.2   10.6㎡",
		"主卧      3.5×3.2   11.2㎡",
		"书房      2.3×3.0    6.9㎡",
		"厨房      2.2×3.0    6.6㎡",
		"卫生间    2.2×2.0    4.4㎡",
		"第三间房  2.2×2.0    4.4㎡",
		"玄关      2.6×2.0    5.2㎡",
		"小过厅    2.6×1.0    2.6㎡",
		"西走廊    1.1×4.0    4.4㎡",
		"东走廊    3.5×1.0    3.5㎡",
	]
	for line in rooms:
		_ov_label(root, line, x, y, w, 13, ink)
		y += 19.5
	_ov_label(root, "层高 2.75 m · 外墙 0.20 · 内墙 0.12", x, y, w, 11, muted)
	y += 26.0

	_ov_label(root, "门洞（蓝，宽×高 m）", x, y, w, 14, accent)
	y += 24.0
	var doors := [
		"大门（北）          1.0×2.05",
		"厨房门（西墙）      0.8×2.05",
		"卫生间门            0.8×2.05",
		"第三间房门          0.8×2.00",
		"妹妹房门            0.8×2.05",
		"书房门              0.8×2.05",
		"主卧门              0.8×2.05",
		"过厅↔客厅 门洞      1.2×2.20",
		"客厅↔西走廊 门洞    0.9×2.20",
		"客厅↔东走廊 门洞    0.8×2.20",
	]
	for line in doors:
		_ov_label(root, line, x, y, w, 12, blue)
		y += 19.0
	y += 8.0

	_ov_label(root, "窗（青）", x, y, w, 14, accent)
	y += 24.0
	var wins := [
		"妹妹房 南     1.5×1.5",
		"客厅 南       2.2×1.6",
		"主卧 南       1.8×1.5",
		"厨房 北       1.4×1.4",
		"书房 东       1.2×1.4",
		"卫生间 西高窗 0.5×0.5",
		"第三间房 西高窗 0.6×0.5 封板",
		"东走廊 东端   0.5×0.6",
	]
	for line in wins:
		_ov_label(root, line, x, y, w, 12, ink)
		y += 19.0
	y += 10.0

	_ov_label(root, "本版只做墙体 / 门洞 / 窗洞", x, y, w, 12, warm)
	y += 20.0
	_ov_label(root, "门扇、家具、材质待门洞确认后再做", x, y, w, 12, warm)


# ─────────────────────────────────────────────────────────────
# shots
# ─────────────────────────────────────────────────────────────

func _shot_defs() -> Array:
	return [
		{"name": "01_plan", "kind": "plan", "pos": Vector3(6.77, 10.0, 3.6), "target": Vector3(6.77, 0.0, 3.6), "fov": 0.0, "ortho": 7.8},
		{"name": "02_cutaway", "kind": "cutaway", "pos": Vector3(14.2, 11.0, 14.6), "target": Vector3(5.1, 0.55, 3.4), "fov": 32.0},
		{"name": "03_living_south", "kind": "interior", "pos": Vector3(6.45, 1.55, 3.35), "target": Vector3(4.00, 1.25, 6.80), "fov": 72.0},
		{"name": "04_living_north", "kind": "interior", "pos": Vector3(3.80, 1.55, 6.85), "target": Vector3(5.50, 1.25, 2.60), "fov": 72.0},
		{"name": "05_foyer", "kind": "interior", "pos": Vector3(4.95, 1.55, 2.80), "target": Vector3(4.85, 1.35, 0.00), "fov": 70.0},
		{"name": "06_west_hall", "kind": "interior", "pos": Vector3(2.72, 1.55, 3.85), "target": Vector3(2.62, 1.30, 0.40), "fov": 75.0},
		{"name": "07_east_hall", "kind": "interior", "pos": Vector3(7.15, 1.55, 3.50), "target": Vector3(10.30, 1.30, 3.50), "fov": 70.0},
		{"name": "08_sister", "kind": "interior", "pos": Vector3(2.95, 1.55, 4.45), "target": Vector3(0.90, 1.20, 6.80), "fov": 70.0},
		{"name": "09_master", "kind": "interior", "pos": Vector3(10.00, 1.55, 4.45), "target": Vector3(7.60, 1.20, 6.80), "fov": 70.0},
		{"name": "10_study", "kind": "interior", "pos": Vector3(8.35, 1.55, 2.75), "target": Vector3(9.90, 1.20, 0.50), "fov": 70.0},
		{"name": "11_kitchen", "kind": "interior", "pos": Vector3(6.15, 1.55, 2.75), "target": Vector3(7.30, 1.20, 0.50), "fov": 70.0},
	]


func _apply_shot(s: Dictionary) -> void:
	var kind: String = s.kind
	var walls: Node3D = wb.walls
	var ceiling: Node3D = wb.ceiling
	var labels: Node3D = wb.labels
	var outside: Node3D = wb.outside

	overlay.visible = kind == "plan"
	labels.visible = kind == "plan"
	ceiling.visible = kind == "interior"
	outside.visible = kind == "interior"
	walls.scale = Vector3(1.0, 0.34, 1.0) if kind == "cutaway" else Vector3.ONE

	var interior := kind == "interior"
	for o in omnis:
		o.visible = interior
	dir_key.visible = not interior
	dir_fill.visible = not interior
	if kind == "plan":
		env.ambient_light_energy = 0.36
		env.background_color = Color(0.07, 0.08, 0.095)
		env.tonemap_exposure = 1.0
		dir_key.light_energy = 1.15
		dir_fill.light_energy = 0.22
	elif kind == "cutaway":
		env.ambient_light_energy = 0.36
		env.background_color = Color(0.07, 0.08, 0.095)
		env.tonemap_exposure = 1.0
		dir_key.light_energy = 1.15
		dir_fill.light_energy = 0.22
	else:
		env.ambient_light_energy = 0.34
		env.background_color = Color(0.05, 0.06, 0.075)
		env.tonemap_exposure = 0.94

	if kind == "plan":
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.size = float(s.ortho)
		cam.position = s.pos
		cam.look_at(s.target, Vector3(0, 0, -1))
	else:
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
		for i in range(5):
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		var path: String = SHOT_DIR + "/" + String(s.name) + ".png"
		img.save_png(path)
		print("SHOT ", path, " ", img.get_size())
	get_tree().quit()
