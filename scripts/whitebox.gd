class_name Whitebox
extends RefCounted

# 《藏好了》客厅 · 新布局白模 v0.2（门洞版）
# 坐标：x 0..10.4（西→东），y 向上，z 0..7.2（北/入户 → 南/采光），单位米。
# 本版只做：外墙 / 内墙 / 门洞 / 窗洞 / 标注。无门扇、无家具。

const FOOT_W := 10.4
const FOOT_D := 7.2
const H := 2.75
const EXT_T := 0.20
const INT_T := 0.12

const LABEL_FONT := "res://assets/fonts/WenQuanYiZenHei.ttc"


static func build(root: Node3D) -> Dictionary:
	var mats := _materials()
	var walls := Node3D.new()
	walls.name = "Walls"
	root.add_child(walls)
	var ceiling := Node3D.new()
	ceiling.name = "Ceiling"
	root.add_child(ceiling)
	var labels := Node3D.new()
	labels.name = "Labels"
	root.add_child(labels)
	var outside := Node3D.new()
	outside.name = "Outside"
	root.add_child(outside)

	_floor_and_ceiling(root, ceiling, mats)
	_exterior_walls(walls, mats)
	_interior_walls(walls, mats)
	_windows(walls, mats)
	_door_openings(walls, mats)
	_building_corridor(outside, mats)
	_labels(labels)

	return {"walls": walls, "ceiling": ceiling, "labels": labels, "outside": outside}


# ─────────────────────────────────────────────────────────────
# materials / primitives
# ─────────────────────────────────────────────────────────────

static func _mat(color: Color, rough: float = 0.92) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	return m


static func _materials() -> Dictionary:
	var floor_mat := ShaderMaterial.new()
	floor_mat.shader = load("res://shaders/floor_grid.gdshader")
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.58, 0.78, 0.88, 0.36)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.roughness = 0.45
	glass.metallic = 0.0
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	return {
		"wall": _mat(Color(0.80, 0.78, 0.74)),
		"ceiling": _mat(Color(0.92, 0.91, 0.88)),
		"floor": floor_mat,
		"door": _mat(Color(0.26, 0.46, 0.74), 0.75),
		"frame": _mat(Color(0.42, 0.45, 0.50), 0.8),
		"glass": glass,
		"board": _mat(Color(0.70, 0.58, 0.44), 0.9),
	}


static func _box(parent: Node3D, name: String, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = name
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi


# wall running along X (horizontal in plan), fixed z
static func _wz(parent: Node3D, name: String, z: float, x0: float, x1: float, y0: float, y1: float, t: float, mat: Material) -> MeshInstance3D:
	return _box(parent, name, Vector3(x1 - x0, y1 - y0, t), Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, z), mat)


# wall running along Z (vertical in plan), fixed x
static func _wx(parent: Node3D, name: String, x: float, z0: float, z1: float, y0: float, y1: float, t: float, mat: Material) -> MeshInstance3D:
	return _box(parent, name, Vector3(t, y1 - y0, z1 - z0), Vector3(x, (y0 + y1) * 0.5, (z0 + z1) * 0.5), mat)


static func _label(parent: Node3D, text: String, pos: Vector3, px: float, color: Color = Color(0.07, 0.08, 0.10)) -> Label3D:
	var l := Label3D.new()
	l.name = "L_" + text
	l.text = text
	l.font = load(LABEL_FONT)
	l.font_size = 48
	l.pixel_size = px
	l.modulate = color
	l.outline_modulate = Color(0.98, 0.97, 0.95, 0.94)
	l.outline_size = 5
	l.no_depth_test = true
	l.shaded = false
	l.double_sided = true
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.rotation_degrees = Vector3(-90, 0, 0)
	l.position = pos
	parent.add_child(l)
	return l


# ─────────────────────────────────────────────────────────────
# floor + ceiling
# ─────────────────────────────────────────────────────────────

static func _floor_and_ceiling(root: Node3D, ceiling: Node3D, mats: Dictionary) -> void:
	_box(root, "Floor", Vector3(FOOT_W + 0.40, 0.12, FOOT_D + 0.40), Vector3(FOOT_W * 0.5, -0.06, FOOT_D * 0.5), mats.floor)
	_box(ceiling, "Ceiling", Vector3(FOOT_W + 0.40, 0.10, FOOT_D + 0.40), Vector3(FOOT_W * 0.5, H + 0.05, FOOT_D * 0.5), mats.ceiling)


# ─────────────────────────────────────────────────────────────
# exterior walls (t = 0.20)
# ─────────────────────────────────────────────────────────────

static func _exterior_walls(walls: Node3D, mats: Dictionary) -> void:
	var m: Material = mats.wall
	var t := EXT_T

	# ── North wall z = 0: entry door x 4.65..5.65 (h 2.05), kitchen window x 6.30..7.70 (y 0.95..2.35)
	_wz(walls, "N_WallA", 0.0, -0.10, 4.65, 0.0, H, t, m)
	_wz(walls, "N_DoorLintel", 0.0, 4.65, 5.65, 2.05, H, t, m)
	_wz(walls, "N_WallB", 0.0, 5.65, 6.30, 0.0, H, t, m)
	_wz(walls, "N_KitSill", 0.0, 6.30, 7.70, 0.0, 0.95, t, m)
	_wz(walls, "N_KitLintel", 0.0, 6.30, 7.70, 2.35, H, t, m)
	_wz(walls, "N_WallC", 0.0, 7.70, 10.50, 0.0, H, t, m)

	# ── South wall z = 7.2: 3 windows (sister 0.90..2.40, living 4.10..6.30, master 7.75..9.55)
	_wz(walls, "S_WallA", 7.2, -0.10, 0.90, 0.0, H, t, m)
	_wz(walls, "S_SisterSill", 7.2, 0.90, 2.40, 0.0, 0.85, t, m)
	_wz(walls, "S_SisterLintel", 7.2, 0.90, 2.40, 2.35, H, t, m)
	_wz(walls, "S_WallB", 7.2, 2.40, 4.10, 0.0, H, t, m)
	_wz(walls, "S_LivingSill", 7.2, 4.10, 6.30, 0.0, 0.85, t, m)
	_wz(walls, "S_LivingLintel", 7.2, 4.10, 6.30, 2.45, H, t, m)
	_wz(walls, "S_WallC", 7.2, 6.30, 7.75, 0.0, H, t, m)
	_wz(walls, "S_MasterSill", 7.2, 7.75, 9.55, 0.0, 0.85, t, m)
	_wz(walls, "S_MasterLintel", 7.2, 7.75, 9.55, 2.35, H, t, m)
	_wz(walls, "S_WallD", 7.2, 9.55, 10.50, 0.0, H, t, m)

	# ── West wall x = 0: bath high window z 0.75..1.25 (y 1.75..2.25), third room high window z 2.60..3.20 (y 1.70..2.20)
	_wx(walls, "W_WallA", 0.0, -0.10, 0.75, 0.0, H, t, m)
	_wx(walls, "W_BathSill", 0.0, 0.75, 1.25, 0.0, 1.75, t, m)
	_wx(walls, "W_BathLintel", 0.0, 0.75, 1.25, 2.25, H, t, m)
	_wx(walls, "W_WallB", 0.0, 1.25, 2.60, 0.0, H, t, m)
	_wx(walls, "W_ThirdSill", 0.0, 2.60, 3.20, 0.0, 1.70, t, m)
	_wx(walls, "W_ThirdLintel", 0.0, 2.60, 3.20, 2.20, H, t, m)
	_wx(walls, "W_WallC", 0.0, 3.20, 7.30, 0.0, H, t, m)

	# ── East wall x = 10.4: study window z 1.00..2.20 (y 0.90..2.30), east hall end window z 3.25..3.75 (y 1.50..2.10)
	_wx(walls, "E_WallA", 10.4, -0.10, 1.00, 0.0, H, t, m)
	_wx(walls, "E_StudySill", 10.4, 1.00, 2.20, 0.0, 0.90, t, m)
	_wx(walls, "E_StudyLintel", 10.4, 1.00, 2.20, 2.30, H, t, m)
	_wx(walls, "E_WallB", 10.4, 2.20, 3.25, 0.0, H, t, m)
	_wx(walls, "E_HallSill", 10.4, 3.25, 3.75, 0.0, 1.50, t, m)
	_wx(walls, "E_HallLintel", 10.4, 3.25, 3.75, 2.10, H, t, m)
	_wx(walls, "E_WallC", 10.4, 3.75, 7.30, 0.0, H, t, m)


# ─────────────────────────────────────────────────────────────
# interior walls (t = 0.12)
# ─────────────────────────────────────────────────────────────

static func _interior_walls(walls: Node3D, mats: Dictionary) -> void:
	var m: Material = mats.wall
	var t := INT_T

	# ── A: x = 2.2, z 0..4.0 (bath / third room ↔ west hallway)
	#    bath door z 0.50..1.30 (h 2.05), third room door z 2.60..3.40 (h 2.00)
	_wx(walls, "A_Wall0", 2.2, 0.0, 0.50, 0.0, H, t, m)
	_wx(walls, "A_BathLintel", 2.2, 0.50, 1.30, 2.05, H, t, m)
	_wx(walls, "A_Wall1", 2.2, 1.30, 2.60, 0.0, H, t, m)
	_wx(walls, "A_ThirdLintel", 2.2, 2.60, 3.40, 2.00, H, t, m)
	_wx(walls, "A_Wall2", 2.2, 3.40, 4.0, 0.0, H, t, m)

	# ── B: z = 2.0, x 0..2.2 (bath ↔ third room) — solid
	_wz(walls, "B_Wall", 2.0, 0.0, 2.2, 0.0, H, t, m)

	# ── C: x = 3.3, z 0..7.2
	#    living ↔ west hallway opening z 3.05..3.95 (h 2.20)
	_wx(walls, "C_Wall0", 3.3, 0.0, 3.05, 0.0, H, t, m)
	_wx(walls, "C_WestArchLintel", 3.3, 3.05, 3.95, 2.20, H, t, m)
	_wx(walls, "C_Wall1", 3.3, 3.95, 7.2, 0.0, H, t, m)

	# ── D: z = 4.0, x 0..3.3 — sister room door x 2.35..3.15 (h 2.05)
	_wz(walls, "D_Wall0", 4.0, 0.0, 2.35, 0.0, H, t, m)
	_wz(walls, "D_SisterLintel", 4.0, 2.35, 3.15, 2.05, H, t, m)
	_wz(walls, "D_Wall1", 4.0, 3.15, 3.3, 0.0, H, t, m)

	# ── E: x = 5.9, z 0..3.0 — kitchen door z 1.20..2.00 (h 2.05)
	_wx(walls, "E_Wall0", 5.9, 0.0, 1.20, 0.0, H, t, m)
	_wx(walls, "E_KitchenLintel", 5.9, 1.20, 2.00, 2.05, H, t, m)
	_wx(walls, "E_Wall1", 5.9, 2.00, 3.0, 0.0, H, t, m)

	# ── F: z = 3.0, x 3.3..10.4
	#    nook ↔ living opening x 4.30..5.50 (h 2.20); study door x 8.60..9.40 (h 2.05)
	_wz(walls, "F_Wall0", 3.0, 3.3, 4.30, 0.0, H, t, m)
	_wz(walls, "F_NookArchLintel", 3.0, 4.30, 5.50, 2.20, H, t, m)
	_wz(walls, "F_Wall1", 3.0, 5.50, 8.60, 0.0, H, t, m)
	_wz(walls, "F_StudyLintel", 3.0, 8.60, 9.40, 2.05, H, t, m)
	_wz(walls, "F_Wall2", 3.0, 9.40, 10.4, 0.0, H, t, m)

	# ── G: x = 6.9, z 3.0..7.2
	#    living ↔ east hallway opening z 3.10..3.90 (h 2.20)
	_wx(walls, "G_Wall0", 6.9, 3.0, 3.10, 0.0, H, t, m)
	_wx(walls, "G_EastArchLintel", 6.9, 3.10, 3.90, 2.20, H, t, m)
	_wx(walls, "G_Wall1", 6.9, 3.90, 7.2, 0.0, H, t, m)

	# ── H: z = 4.0, x 6.9..10.4 — master door x 8.20..9.00 (h 2.05)
	_wz(walls, "H_Wall0", 4.0, 6.9, 8.20, 0.0, H, t, m)
	_wz(walls, "H_MasterLintel", 4.0, 8.20, 9.00, 2.05, H, t, m)
	_wz(walls, "H_Wall1", 4.0, 9.00, 10.4, 0.0, H, t, m)

	# ── I: x = 8.1, z 0..3.0 (kitchen ↔ study) — solid
	_wx(walls, "I_Wall", 8.1, 0.0, 3.0, 0.0, H, t, m)


# ─────────────────────────────────────────────────────────────
# windows (frame + glass, no wall cutting here)
# ─────────────────────────────────────────────────────────────

static func _window_z(parent: Node3D, name: String, z: float, x0: float, x1: float, y0: float, y1: float, t: float, frame: Material, glass: Material, mullions: int = 1) -> void:
	var w := x1 - x0
	var h := y1 - y0
	var cx := (x0 + x1) * 0.5
	var cy := (y0 + y1) * 0.5
	var d := t + 0.02
	var ft := 0.055
	var g := _box(parent, name + "_Glass", Vector3(w - 0.04, h - 0.04, 0.02), Vector3(cx, cy, z), glass)
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_box(parent, name + "_FT", Vector3(w, ft, d), Vector3(cx, y1 - ft * 0.5, z), frame)
	_box(parent, name + "_FB", Vector3(w, ft, d), Vector3(cx, y0 + ft * 0.5, z), frame)
	_box(parent, name + "_FL", Vector3(ft, h, d), Vector3(x0 + ft * 0.5, cy, z), frame)
	_box(parent, name + "_FR", Vector3(ft, h, d), Vector3(x1 - ft * 0.5, cy, z), frame)
	for i in range(1, mullions + 1):
		var mx := x0 + w * float(i) / float(mullions + 1)
		_box(parent, name + "_MV", Vector3(0.04, h - ft * 2.0, d * 0.8), Vector3(mx, cy, z), frame)
	if h > 1.2:
		_box(parent, name + "_MH", Vector3(w - ft * 2.0, 0.04, d * 0.8), Vector3(cx, cy, z), frame)


static func _window_x(parent: Node3D, name: String, x: float, z0: float, z1: float, y0: float, y1: float, t: float, frame: Material, glass: Material, mullions: int = 1, boarded_mat: Material = null) -> void:
	var w := z1 - z0
	var h := y1 - y0
	var cz := (z0 + z1) * 0.5
	var cy := (y0 + y1) * 0.5
	var d := t + 0.02
	var ft := 0.055
	if boarded_mat != null:
		_box(parent, name + "_Board", Vector3(0.05, h - 0.02, w - 0.02), Vector3(x, cy, cz), boarded_mat)
		_box(parent, name + "_PlankA", Vector3(0.07, 0.08, w - 0.04), Vector3(x, cy + 0.10, cz), frame)
		_box(parent, name + "_PlankB", Vector3(0.07, 0.08, w - 0.04), Vector3(x, cy - 0.10, cz), frame)
	else:
		var g := _box(parent, name + "_Glass", Vector3(0.02, h - 0.04, w - 0.04), Vector3(x, cy, cz), glass)
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_box(parent, name + "_FT", Vector3(d, ft, w), Vector3(x, y1 - ft * 0.5, cz), frame)
	_box(parent, name + "_FB", Vector3(d, ft, w), Vector3(x, y0 + ft * 0.5, cz), frame)
	_box(parent, name + "_FL", Vector3(d, h, ft), Vector3(x, cy, z0 + ft * 0.5), frame)
	_box(parent, name + "_FR", Vector3(d, h, ft), Vector3(x, cy, z1 - ft * 0.5), frame)
	for i in range(1, mullions + 1):
		var mz := z0 + w * float(i) / float(mullions + 1)
		_box(parent, name + "_MV", Vector3(d * 0.8, h - ft * 2.0, 0.04), Vector3(x, cy, mz), frame)
	if h > 1.2 and boarded_mat == null:
		_box(parent, name + "_MH", Vector3(d * 0.8, 0.04, w - ft * 2.0), Vector3(x, cy, cz), frame)


static func _windows(walls: Node3D, mats: Dictionary) -> void:
	var frame: Material = mats.frame
	var glass: Material = mats.glass
	var board: Material = mats.board

	# North: kitchen window x 6.30..7.70, y 0.95..2.35
	_window_z(walls, "Win_Kitchen_N", 0.0, 6.30, 7.70, 0.95, 2.35, EXT_T, frame, glass, 1)
	# South: sister, living, master
	_window_z(walls, "Win_Sister_S", 7.2, 0.90, 2.40, 0.85, 2.35, EXT_T, frame, glass, 1)
	_window_z(walls, "Win_Living_S", 7.2, 4.10, 6.30, 0.85, 2.45, EXT_T, frame, glass, 2)
	_window_z(walls, "Win_Master_S", 7.2, 7.75, 9.55, 0.85, 2.35, EXT_T, frame, glass, 1)
	# West: bath high window, third room high boarded window
	_window_x(walls, "Win_Bath_W", 0.0, 0.75, 1.25, 1.75, 2.25, EXT_T, frame, glass, 1)
	_window_x(walls, "Win_Third_W_Boarded", 0.0, 2.60, 3.20, 1.70, 2.20, EXT_T, frame, glass, 1, board)
	# East: study window, east hall end window
	_window_x(walls, "Win_Study_E", 10.4, 1.00, 2.20, 0.90, 2.30, EXT_T, frame, glass, 1)
	_window_x(walls, "Win_EastHall_E", 10.4, 3.25, 3.75, 1.50, 2.10, EXT_T, frame, glass, 1)


# ─────────────────────────────────────────────────────────────
# door openings: blue liner + threshold (no door leaves yet)
# ─────────────────────────────────────────────────────────────

static func _liner_z(parent: Node3D, name: String, z: float, x0: float, x1: float, h: float, t: float, mat: Material) -> void:
	# opening in a wall running along X (fixed z)
	var ft := 0.06
	var d := t + 0.06
	_box(parent, name + "_JambA", Vector3(ft, h, d), Vector3(x0 + ft * 0.5, h * 0.5, z), mat)
	_box(parent, name + "_JambB", Vector3(ft, h, d), Vector3(x1 - ft * 0.5, h * 0.5, z), mat)
	_box(parent, name + "_Head", Vector3(x1 - x0, ft, d), Vector3((x0 + x1) * 0.5, h - ft * 0.5, z), mat)
	_box(parent, name + "_Threshold", Vector3(x1 - x0, 0.016, t + 0.26), Vector3((x0 + x1) * 0.5, 0.008, z), mat)


static func _liner_x(parent: Node3D, name: String, x: float, z0: float, z1: float, h: float, t: float, mat: Material) -> void:
	# opening in a wall running along Z (fixed x)
	var ft := 0.06
	var d := t + 0.06
	_box(parent, name + "_JambA", Vector3(d, h, ft), Vector3(x, h * 0.5, z0 + ft * 0.5), mat)
	_box(parent, name + "_JambB", Vector3(d, h, ft), Vector3(x, h * 0.5, z1 - ft * 0.5), mat)
	_box(parent, name + "_Head", Vector3(d, ft, z1 - z0), Vector3(x, h - ft * 0.5, (z0 + z1) * 0.5), mat)
	_box(parent, name + "_Threshold", Vector3(t + 0.26, 0.016, z1 - z0), Vector3(x, 0.008, (z0 + z1) * 0.5), mat)


static func _door_openings(walls: Node3D, mats: Dictionary) -> void:
	var door: Material = mats.door

	# ── doors (to be fitted with leaves later)
	_liner_z(walls, "Open_Entrance", 0.0, 4.65, 5.65, 2.05, EXT_T, door)
	_liner_x(walls, "Open_Kitchen", 5.9, 1.20, 2.00, 2.05, INT_T, door)
	_liner_x(walls, "Open_Bath", 2.2, 0.50, 1.30, 2.05, INT_T, door)
	_liner_x(walls, "Open_Third", 2.2, 2.60, 3.40, 2.00, INT_T, door)
	_liner_z(walls, "Open_Sister", 4.0, 2.35, 3.15, 2.05, INT_T, door)
	_liner_z(walls, "Open_Study", 3.0, 8.60, 9.40, 2.05, INT_T, door)
	_liner_z(walls, "Open_Master", 4.0, 8.20, 9.00, 2.05, INT_T, door)

	# ── open archways
	_liner_z(walls, "Open_NookLiving", 3.0, 4.30, 5.50, 2.20, INT_T, door)
	_liner_x(walls, "Open_LivingWestHall", 3.3, 3.05, 3.95, 2.20, INT_T, door)
	_liner_x(walls, "Open_LivingEastHall", 6.9, 3.10, 3.90, 2.20, INT_T, door)


# ─────────────────────────────────────────────────────────────
# building corridor stub outside the entrance door (interior shots only)
# ─────────────────────────────────────────────────────────────

static func _building_corridor(outside: Node3D, mats: Dictionary) -> void:
	var wall: Material = mats.wall
	var t := EXT_T
	_box(outside, "LandingFloor", Vector3(3.40, 0.10, 1.65), Vector3(5.15, -0.05, -0.90), mats.floor)
	_wz(outside, "LandingEndWall", -1.70, 3.40, 6.90, 0.0, H, t, wall)
	_wx(outside, "LandingSideW", 3.45, -1.70, -0.10, 0.0, H, 0.12, wall)
	_wx(outside, "LandingSideE", 6.85, -1.70, -0.10, 0.0, H, 0.12, wall)
	_box(outside, "LandingCeiling", Vector3(3.52, 0.10, 1.72), Vector3(5.15, H + 0.05, -0.92), mats.ceiling)
	# a closed neighbor door on the end wall, to read as an apartment corridor
	_box(outside, "LandingNeighborDoor", Vector3(0.90, 2.05, 0.05), Vector3(6.05, 1.025, -1.58), mats.door)


# ─────────────────────────────────────────────────────────────
# plan labels
# ─────────────────────────────────────────────────────────────

static func _labels(labels: Node3D) -> void:
	var ink := Color(0.07, 0.08, 0.10)
	var blue := Color(0.04, 0.20, 0.52)

	# rooms
	_label(labels, "卫生间", Vector3(1.10, 0.02, 1.00), 0.0030, ink)
	_label(labels, "第三间房", Vector3(1.10, 0.02, 3.00), 0.0030, ink)
	_label(labels, "妹妹房", Vector3(1.65, 0.02, 5.75), 0.0038, ink)
	_label(labels, "西走廊", Vector3(2.75, 0.02, 1.95), 0.0026, ink)
	_label(labels, "玄关", Vector3(4.60, 0.02, 1.00), 0.0034, ink)
	_label(labels, "小过厅", Vector3(4.60, 0.02, 2.50), 0.0028, ink)
	_label(labels, "厨房", Vector3(7.00, 0.02, 1.55), 0.0034, ink)
	_label(labels, "书房", Vector3(9.25, 0.02, 1.55), 0.0034, ink)
	_label(labels, "客厅", Vector3(5.10, 0.02, 5.25), 0.0048, ink)
	_label(labels, "东走廊", Vector3(7.55, 0.02, 3.50), 0.0026, ink)
	_label(labels, "主卧", Vector3(8.65, 0.02, 5.75), 0.0038, ink)

	# door / opening labels
	_label(labels, "大门", Vector3(5.15, 0.02, 0.44), 0.0026, blue)
	_label(labels, "厨房门", Vector3(5.35, 0.02, 1.62), 0.0026, blue)
	_label(labels, "卫生间门", Vector3(2.75, 0.02, 0.90), 0.0022, blue)
	_label(labels, "第三间房门", Vector3(2.75, 0.02, 3.00), 0.0020, blue)
	_label(labels, "妹妹房门", Vector3(2.75, 0.02, 4.30), 0.0024, blue)
	_label(labels, "过厅门洞", Vector3(4.90, 0.02, 3.42), 0.0026, blue)
	_label(labels, "西走廊门洞", Vector3(3.98, 0.02, 3.72), 0.0024, blue)
	_label(labels, "东走廊门洞", Vector3(6.08, 0.02, 3.72), 0.0024, blue)
	_label(labels, "书房门", Vector3(9.00, 0.02, 3.34), 0.0026, blue)
	_label(labels, "主卧门", Vector3(8.60, 0.02, 4.38), 0.0026, blue)
