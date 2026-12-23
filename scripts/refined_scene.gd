class_name RefinedScene
extends RefCounted

# 《藏好了》新布局公寓 · 写实场景 v1
# 坐标沿用白模：x 0..10.4（西→东），y 向上，z 0..7.2（北/入户 → 南/采光）

const MODELS := "res://assets/models/"
const TEX := "res://assets/textures/"
const CC0 := TEX + "cc0/"
const GEN := TEX + "gen/"

const H := 2.75
const EXT_T := 0.20
const INT_T := 0.12


static func build(root: Node3D) -> Dictionary:
	var ctx := {"root": root, "mats": {}}
	ctx.shell = Node3D.new(); ctx.shell.name = "Shell"; root.add_child(ctx.shell)
	ctx.ceiling = Node3D.new(); ctx.ceiling.name = "Ceiling"; root.add_child(ctx.ceiling)
	ctx.outside = Node3D.new(); ctx.outside.name = "Outside"; root.add_child(ctx.outside)
	ctx.props = Node3D.new(); ctx.props.name = "Props"; root.add_child(ctx.props)
	_make_materials(ctx)
	_build_floors(ctx)
	_build_walls(ctx)
	_build_wainscot(ctx)
	_build_windows(ctx)
	_build_doors(ctx)
	_build_landing(ctx)
	_build_wall_decor(ctx)
	_build_living(ctx)
	_build_foyer(ctx)
	_build_other_rooms(ctx)
	return ctx


# ─────────────────────────────────────────────────────────────
# materials
# ─────────────────────────────────────────────────────────────

static func _pbr(slug: String, scale: float, tint: Color = Color.WHITE, rough_mul: float = 1.0, metallic: float = 0.0, world: bool = false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = load(CC0 + slug + "/diff.jpg")
	m.albedo_color = tint
	m.roughness = rough_mul
	m.metallic = metallic
	m.metallic_specular = 0.16
	if FileAccess.file_exists(CC0 + slug + "/nor.jpg"):
		m.normal_enabled = true
		m.normal_texture = load(CC0 + slug + "/nor.jpg")
		m.normal_scale = 1.0
	if FileAccess.file_exists(CC0 + slug + "/rough.jpg"):
		m.roughness_texture = load(CC0 + slug + "/rough.jpg")
		m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	if FileAccess.file_exists(CC0 + slug + "/ao.jpg"):
		m.ao_enabled = true
		m.ao_texture = load(CC0 + slug + "/ao.jpg")
		m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		m.ao_light_affect = 0.25
	m.uv1_triplanar = true
	m.uv1_world_triplanar = world
	m.uv1_scale = Vector3(scale, scale, scale)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m


static func _plain(color: Color, rough: float = 0.6, metal: float = 0.0, emission: Color = Color.BLACK, emission_energy: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.metallic = metal
	if emission_energy > 0.0:
		m.emission_enabled = true
		m.emission = emission
		m.emission_energy_multiplier = emission_energy
	return m


static func _tex_mat(path: String, rough: float = 0.8, alpha: bool = false, emission_energy: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = load(path)
	m.roughness = rough
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if alpha:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.alpha_scissor_threshold = 0.45
	if emission_energy > 0.0:
		m.emission_enabled = true
		m.emission_texture = m.albedo_texture
		m.emission = Color(0.6, 0.55, 0.45)
		m.emission_energy_multiplier = emission_energy
	return m


static func _make_materials(ctx: Dictionary) -> void:
	var m := {}
	m.wall = _pbr("plastered_wall_02", 0.62, Color(1.0, 0.96, 0.90), 1.0, 0.0, true)
	m.wainscot = _pbr("painted_plaster_wall", 0.65, Color(0.34, 0.47, 0.40), 0.72, 0.0, true)
	m.ceiling = _pbr("painted_plaster_wall", 0.85, Color(0.84, 0.82, 0.78), 1.0, 0.0, true)
	m.floor_wood = _pbr("old_wooden_floor_02", 0.48, Color(0.92, 0.86, 0.78), 0.95, 0.0, true)
	m.floor_terrazzo = _pbr("terrazzo_tiles", 0.62, Color(0.95, 0.92, 0.88), 0.85, 0.0, true)
	m.floor_kitchen = _pbr("old_mosaic_floor", 0.55, Color(0.95, 0.90, 0.84), 0.95, 0.0, true)
	m.floor_bath = _pbr("floor_tiles_08", 0.58, Color(0.90, 0.92, 0.90), 0.90, 0.0, true)
	m.floor_concrete = _pbr("dirty_concrete", 0.60, Color(0.88, 0.86, 0.82), 0.95, 0.0, true)
	m.tile_wall = _pbr("floor_tiles_08", 0.72, Color(0.95, 0.95, 0.92), 0.85, 0.0, true)
	m.wallpaper = _pbr("decrepit_wallpaper", 0.7, Color(1.15, 1.0, 0.88), 1.0, 0.0, true)

	m.wood_rose = _pbr("rosewood_veneer1", 1.25, Color(0.70, 0.56, 0.47), 1.0, 0.0, false)
	m.wood_rose_dark = _pbr("rosewood_veneer1", 1.25, Color(0.46, 0.36, 0.30), 1.0, 0.0, false)
	m.wood_dark = _pbr("dark_wood", 1.15, Color(0.66, 0.54, 0.46), 1.0, 0.0, false)
	m.wood_door = _pbr("dark_wood", 1.15, Color(0.62, 0.48, 0.39), 1.0, 0.0, false)
	m.wood_cabinet = _pbr("wood_cabinet_worn_long", 1.2, Color(0.72, 0.58, 0.49), 1.0, 0.0, false)
	m.wood_cabinet_dark = _pbr("wood_cabinet_worn_long", 1.2, Color(0.46, 0.37, 0.31), 1.0, 0.0, false)
	m.wood_cherry = _pbr("cherry_veneer", 1.15, Color(0.68, 0.54, 0.44), 1.0, 0.0, false)
	m.wood_window = _pbr("dark_wood", 1.2, Color(0.62, 0.52, 0.44), 1.0, 0.0, false)

	m.fabric_jacquard = _pbr("quatrefoil_jacquard_fabric", 1.7, Color(0.78, 0.64, 0.62), 1.0, 0.0, false)
	m.fabric_jacquard_dark = _pbr("quatrefoil_jacquard_fabric", 1.7, Color(0.50, 0.40, 0.40), 1.0, 0.0, false)
	m.curtain = _pbr("crepe_satin", 1.4, Color(0.70, 0.60, 0.46), 1.0, 0.0, false)
	m.fabric_plaid = _pbr("fabric_pattern_07", 1.7, Color(0.86, 0.82, 0.78), 1.0, 0.0, false)
	m.fabric_velour = _pbr("velour_velvet", 1.8, Color(0.52, 0.36, 0.36), 1.0, 0.0, false)
	m.fabric_linen = _pbr("crepe_satin", 1.5, Color(0.80, 0.78, 0.72), 1.0, 0.0, false)
	m.mattress = _pbr("crepe_satin", 1.5, Color(0.80, 0.77, 0.70), 1.0, 0.0, false)
	m.sheet = _pbr("crepe_satin", 1.5, Color(0.86, 0.82, 0.74), 1.0, 0.0, false)
	m.pillow = _pbr("crepe_satin", 1.5, Color(0.86, 0.82, 0.75), 1.0, 0.0, false)
	m.fabric_green = _pbr("fabric_pattern_05", 1.7, Color(0.72, 0.78, 0.70), 1.0, 0.0, false)
	m.leather = _pbr("brown_leather", 1.6, Color(0.72, 0.62, 0.54), 1.0, 0.0, false)

	m.brass = _plain(Color(0.58, 0.44, 0.22), 0.42, 0.78)
	m.chrome = _plain(Color(0.62, 0.63, 0.64), 0.34, 0.78)
	m.metal_dark = _plain(Color(0.16, 0.15, 0.14), 0.55, 0.45)
	m.dark_plastic = _plain(Color(0.045, 0.043, 0.04), 0.42)
	m.black = _plain(Color(0.015, 0.015, 0.016), 0.5)
	m.silver = _plain(Color(0.28, 0.28, 0.27), 0.36)
	m.dial_cream = _plain(Color(0.72, 0.67, 0.55), 0.42)
	m.enamel = _plain(Color(0.86, 0.84, 0.77), 0.22)
	m.blue_enamel = _plain(Color(0.06, 0.14, 0.36), 0.22)
	m.chip = _plain(Color(0.045, 0.04, 0.036), 0.6)
	m.thermos_red = _plain(Color(0.34, 0.04, 0.03), 0.28, 0.3)
	m.lamp_green = _plain(Color(0.032, 0.085, 0.07), 0.45, 0.1)
	m.lamp_inner = _plain(Color(0.86, 0.84, 0.78), 0.3)
	m.bronze = _plain(Color(0.13, 0.09, 0.06), 0.34, 0.55)
	m.soil = _plain(Color(0.045, 0.035, 0.025), 0.95)
	m.stem = _plain(Color(0.12, 0.16, 0.07), 0.75)
	m.leaf = _plain(Color(0.07, 0.19, 0.055), 0.55)
	m.leaf_dark = _plain(Color(0.045, 0.13, 0.04), 0.6)
	m.porcelain = _plain(Color(0.86, 0.88, 0.85), 0.12)
	m.blue_ceramic = _plain(Color(0.10, 0.20, 0.38), 0.18)
	m.entrance_steel = _plain(Color(0.085, 0.038, 0.03), 0.42, 0.35)
	m.entrance_panel = _plain(Color(0.06, 0.03, 0.024), 0.46, 0.35)
	m.lens_dark = _plain(Color(0.02, 0.03, 0.04), 0.05, 0.3)
	m.bulb = _plain(Color(1.0, 0.86, 0.64), 0.2, 0.0, Color(1.0, 0.78, 0.48), 6.0)
	m.led = _plain(Color(0.6, 0.05, 0.03), 0.35, 0.0, Color(1.0, 0.08, 0.03), 2.2)
	m.vase_tex = _tex_mat(GEN + "porcelain_blue.png", 0.12)
	m.glass = _plain(Color(0.20, 0.28, 0.34, 0.30), 0.08, 0.2)
	m.glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.ash_glass = _plain(Color(0.30, 0.42, 0.40, 0.55), 0.06, 0.1)
	m.ash_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.ash_glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.win_wood = m.wood_window
	m.board = _pbr("dark_wood", 1.6, Color(0.72, 0.58, 0.42), 0.9, 0.0, false)

	# override map (Blender material names → Godot materials)
	m.override = {
		"CRT_PlasticDark": _plain(Color(0.035, 0.032, 0.03), 0.58), "CRT_FrontSilver": _plain(Color(0.12, 0.11, 0.10), 0.52), "CRT_ScreenGlass": m.black,
		"CRT_Black": m.black, "CRT_Metal": m.chrome, "CRT_LED": m.led, "CRT_Badge": m.brass,
		"Phone_Bakelite": _plain(Color(0.065, 0.022, 0.02), 0.42), "Phone_Handset": _plain(Color(0.026, 0.024, 0.022), 0.46),
		"Phone_Chrome": m.chrome, "Phone_DialFace": m.dial_cream, "Phone_Dark": m.black,
		"Mug_Enamel": m.enamel, "Mug_BlueRim": m.blue_enamel, "Mug_Chip": m.chip,
		"Thermos_RedLacquer": m.thermos_red, "Thermos_Chrome": m.chrome, "Thermos_Gold": m.brass, "Thermos_Dark": m.dark_plastic,
		"Vase_Porcelain": m.vase_tex, "Vase_White": m.porcelain, "Vase_Inside": m.black,
		"Lamp_EnamelGreen": m.lamp_green, "Lamp_InnerWhite": m.lamp_inner, "Lamp_Brass": m.brass, "Lamp_Cord": m.black, "Lamp_Bulb": m.bulb,
		"Fan_MotorBronze": m.bronze, "Fan_BladeWood": m.wood_rose, "Fan_Metal": m.chrome, "Fan_Dark": m.black,
		"Door_Wood": m.wood_door, "Door_WoodPanel": m.wood_door, "Door_Brass": m.brass, "Door_Dark": m.black,
		"Entrance_DarkSteel": m.entrance_steel, "Entrance_Panel": m.entrance_panel, "Entrance_Brass": m.brass,
		"Entrance_Chrome": m.chrome, "Entrance_Dark": m.black, "Entrance_Peephole": m.lens_dark,
		"Sofa_Wood": m.wood_rose, "Sofa_FabricRed": m.fabric_jacquard, "Sofa_FabricRedDark": m.fabric_jacquard_dark,
		"Table_Rosewood": m.wood_rose, "Table_RosewoodDark": m.wood_rose_dark,
		"Armchair_Wood": m.wood_rose, "Armchair_WoodDark": m.wood_rose_dark, "Armchair_Cushion": m.fabric_velour,
		"TVCabinet_Wood": m.wood_cabinet, "TVCabinet_WoodDark": m.wood_cabinet_dark, "TVCabinet_Brass": m.brass, "TVCabinet_Dark": m.black,
		"Sideboard_Wood": m.wood_cabinet, "Sideboard_WoodDark": m.wood_cabinet_dark, "Sideboard_Brass": m.brass, "Sideboard_Dark": m.black,
		"ShoeCabinet_Wood": m.wood_cabinet, "ShoeCabinet_WoodDark": m.wood_cabinet_dark, "ShoeCabinet_Brass": m.brass, "ShoeCabinet_Dark": m.black,
		"Plant_StandWood": m.wood_rose, "Plant_PotCeramic": m.porcelain, "Plant_PotBlue": m.blue_ceramic,
		"Plant_Soil": m.soil, "Plant_Stem": m.stem, "Plant_Leaf": m.leaf, "Plant_LeafDark": m.leaf_dark,
		"Curtain_Fabric": m.curtain, "Curtain_FabricBack": m.curtain,
		"bed_single_Wood": m.wood_cherry, "bed_single_Mattress": m.mattress, "bed_single_Sheet": m.sheet,
		"bed_single_Pillow": m.pillow, "bed_single_Blanket": m.fabric_plaid,
		"bed_double_Wood": m.wood_cherry, "bed_double_Mattress": m.mattress, "bed_double_Sheet": m.sheet,
		"bed_double_Pillow": m.pillow, "bed_double_Blanket": m.fabric_velour,
	}
	ctx.mats = m


static func _lookup_mat(nm: String, ctx: Dictionary) -> Material:
	var m: Dictionary = ctx.mats
	if m.override.has(nm):
		return m.override[nm]
	if nm.ends_with("_Glass"):
		return m.glass
	if nm.ends_with("_Wood"):
		return m.win_wood
	if nm.ends_with("_Board"):
		return m.board
	if nm.ends_with("_Nail"):
		return m.chrome
	return null


static func _apply_overrides(n: Node, ctx: Dictionary) -> void:
	if n is MeshInstance3D:
		var mi: MeshInstance3D = n
		if mi.mesh:
			for i in range(mi.mesh.get_surface_count()):
				var src := mi.mesh.surface_get_material(i)
				if src:
					var mat := _lookup_mat(String(src.resource_name), ctx)
					if mat:
						mi.set_surface_override_material(i, mat)
	for c in n.get_children():
		_apply_overrides(c, ctx)


static func _place(ctx: Dictionary, model: String, pos: Vector3, rot_y: float = 0.0, scale: Vector3 = Vector3.ONE, parent: Node3D = null, name: String = "") -> Node3D:
	var ps: PackedScene = load(MODELS + model + ".glb")
	var inst: Node3D = ps.instantiate()
	if name != "":
		inst.name = name
	inst.position = pos
	inst.rotation_degrees = Vector3(0, rot_y, 0)
	inst.scale = scale
	_apply_overrides(inst, ctx)
	(parent if parent else ctx.props).add_child(inst)
	return inst


static func _override_by_name(n: Node, mat_name: String, new_mat: Material) -> void:
	if n is MeshInstance3D:
		var mi: MeshInstance3D = n
		if mi.mesh:
			for i in range(mi.mesh.get_surface_count()):
				var src := mi.mesh.surface_get_material(i)
				if src and String(src.resource_name) == mat_name:
					mi.set_surface_override_material(i, new_mat)
	for c in n.get_children():
		_override_by_name(c, mat_name, new_mat)


# ─────────────────────────────────────────────────────────────
# primitives
# ─────────────────────────────────────────────────────────────

static func _box(parent: Node3D, name: String, size: Vector3, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = name
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot
	parent.add_child(mi)
	return mi


static func _quad(parent: Node3D, name: String, size: Vector2, pos: Vector3, rot: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = name
	var mesh := QuadMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


static func _plane(parent: Node3D, name: String, size: Vector2, pos: Vector3, rot: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = name
	var mesh := PlaneMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


static func _cyl(parent: Node3D, name: String, rt: float, rb: float, h: float, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO, segs: int = 32) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = name
	var mesh := CylinderMesh.new()
	mesh.top_radius = rt
	mesh.bottom_radius = rb
	mesh.height = h
	mesh.radial_segments = segs
	mesh.rings = 1
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot
	parent.add_child(mi)
	return mi


static func _sphere(parent: Node3D, name: String, r: float, pos: Vector3, mat: Material, scale_v: Vector3 = Vector3.ONE, segs: int = 24) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = name
	var mesh := SphereMesh.new()
	mesh.radius = r
	mesh.height = r * 2.0
	mesh.radial_segments = segs
	mesh.rings = max(4, segs / 2)
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.scale = scale_v
	parent.add_child(mi)
	return mi


static func _wz(parent: Node3D, name: String, z: float, x0: float, x1: float, y0: float, y1: float, t: float, mat: Material) -> MeshInstance3D:
	return _box(parent, name, Vector3(x1 - x0, y1 - y0, t), Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, z), mat)


static func _wx(parent: Node3D, name: String, x: float, z0: float, z1: float, y0: float, y1: float, t: float, mat: Material) -> MeshInstance3D:
	return _box(parent, name, Vector3(t, y1 - y0, z1 - z0), Vector3(x, (y0 + y1) * 0.5, (z0 + z1) * 0.5), mat)


# ─────────────────────────────────────────────────────────────
# floors / ceiling
# ─────────────────────────────────────────────────────────────

static func _floor_rect(ctx: Dictionary, name: String, x0: float, x1: float, z0: float, z1: float, mat: Material, y_top: float = 0.0) -> void:
	_box(ctx.shell, name, Vector3(x1 - x0, 0.10, z1 - z0), Vector3((x0 + x1) * 0.5, y_top - 0.05, (z0 + z1) * 0.5), mat)


static func _build_floors(ctx: Dictionary) -> void:
	var m: Dictionary = ctx.mats
	_floor_rect(ctx, "FloorLiving", 3.36, 6.84, 3.06, 7.10, m.floor_wood)
	_floor_rect(ctx, "FloorSister", 0.10, 3.24, 4.06, 7.10, m.floor_wood)
	_floor_rect(ctx, "FloorMaster", 6.96, 10.34, 4.06, 7.10, m.floor_wood)
	_floor_rect(ctx, "FloorStudy", 8.16, 10.34, 0.10, 2.94, m.floor_wood)
	_floor_rect(ctx, "FloorKitchen", 5.96, 8.04, 0.10, 2.94, m.floor_kitchen)
	_floor_rect(ctx, "FloorFoyer", 3.36, 5.84, 0.10, 3.00, m.floor_terrazzo)
	_floor_rect(ctx, "FloorBath", 0.10, 2.14, 0.10, 1.94, m.floor_bath)
	_floor_rect(ctx, "FloorThird", 0.10, 2.14, 2.06, 3.94, m.floor_concrete)
	_floor_rect(ctx, "FloorWestHall", 2.26, 3.24, 0.10, 4.00, m.floor_terrazzo)
	_floor_rect(ctx, "FloorEastHall", 6.96, 10.34, 3.06, 3.94, m.floor_terrazzo)
	# ceiling over whole footprint
	_box(ctx.ceiling, "CeilingMain", Vector3(10.80, 0.10, 7.60), Vector3(5.20, H + 0.05, 3.60), m.ceiling)


# ─────────────────────────────────────────────────────────────
# walls
# ─────────────────────────────────────────────────────────────

static func _build_walls(ctx: Dictionary) -> void:
	var w: Node3D = ctx.shell
	var m: Dictionary = ctx.mats
	var wall: Material = m.wall
	var t := EXT_T
	# north wall z=0: entrance opening x 4.64..5.66 (h 2.16), kitchen window x 6.30..7.70 (y 0.95..2.35)
	_wz(w, "N_WallA", 0.0, -0.10, 4.64, 0.0, H, t, wall)
	_wz(w, "N_DoorLintel", 0.0, 4.64, 5.66, 2.16, H, t, wall)
	_wz(w, "N_WallB", 0.0, 5.66, 6.30, 0.0, H, t, wall)
	_wz(w, "N_KitSill", 0.0, 6.30, 7.70, 0.0, 0.95, t, wall)
	_wz(w, "N_KitLintel", 0.0, 6.30, 7.70, 2.35, H, t, wall)
	_wz(w, "N_WallC", 0.0, 7.70, 10.50, 0.0, H, t, wall)
	# south wall z=7.2: three windows
	_wz(w, "S_WallA", 7.2, -0.10, 0.90, 0.0, H, t, wall)
	_wz(w, "S_SisterSill", 7.2, 0.90, 2.40, 0.0, 0.85, t, wall)
	_wz(w, "S_SisterLintel", 7.2, 0.90, 2.40, 2.35, H, t, wall)
	_wz(w, "S_WallB", 7.2, 2.40, 4.10, 0.0, H, t, wall)
	_wz(w, "S_LivingSill", 7.2, 4.10, 6.30, 0.0, 0.85, t, wall)
	_wz(w, "S_LivingLintel", 7.2, 4.10, 6.30, 2.45, H, t, wall)
	_wz(w, "S_WallC", 7.2, 6.30, 7.75, 0.0, H, t, wall)
	_wz(w, "S_MasterSill", 7.2, 7.75, 9.55, 0.0, 0.85, t, wall)
	_wz(w, "S_MasterLintel", 7.2, 7.75, 9.55, 2.35, H, t, wall)
	_wz(w, "S_WallD", 7.2, 9.55, 10.50, 0.0, H, t, wall)
	# west wall x=0
	_wx(w, "W_WallA", 0.0, -0.10, 0.75, 0.0, H, t, wall)
	_wx(w, "W_BathSill", 0.0, 0.75, 1.25, 0.0, 1.75, t, wall)
	_wx(w, "W_BathLintel", 0.0, 0.75, 1.25, 2.25, H, t, wall)
	_wx(w, "W_WallB", 0.0, 1.25, 2.60, 0.0, H, t, wall)
	_wx(w, "W_ThirdSill", 0.0, 2.60, 3.20, 0.0, 1.70, t, wall)
	_wx(w, "W_ThirdLintel", 0.0, 2.60, 3.20, 2.20, H, t, wall)
	_wx(w, "W_WallC", 0.0, 3.20, 7.30, 0.0, H, t, wall)
	# east wall x=10.4
	_wx(w, "E_WallA", 10.4, -0.10, 1.00, 0.0, H, t, wall)
	_wx(w, "E_StudySill", 10.4, 1.00, 2.20, 0.0, 0.90, t, wall)
	_wx(w, "E_StudyLintel", 10.4, 1.00, 2.20, 2.30, H, t, wall)
	_wx(w, "E_WallB", 10.4, 2.20, 3.25, 0.0, H, t, wall)
	_wx(w, "E_HallSill", 10.4, 3.25, 3.75, 0.0, 1.50, t, wall)
	_wx(w, "E_HallLintel", 10.4, 3.25, 3.75, 2.10, H, t, wall)
	_wx(w, "E_WallC", 10.4, 3.75, 7.30, 0.0, H, t, wall)

	var ti := INT_T
	# A: x=2.2
	_wx(w, "A_Wall0", 2.2, 0.0, 0.50, 0.0, H, ti, wall)
	_wx(w, "A_BathLintel", 2.2, 0.50, 1.30, 2.05, H, ti, wall)
	_wx(w, "A_Wall1", 2.2, 1.30, 2.60, 0.0, H, ti, wall)
	_wx(w, "A_ThirdLintel", 2.2, 2.60, 3.40, 2.05, H, ti, wall)
	_wx(w, "A_Wall2", 2.2, 3.40, 4.0, 0.0, H, ti, wall)
	# B: z=2.0
	_wz(w, "B_Wall", 2.0, 0.0, 2.2, 0.0, H, ti, wall)
	# C: x=3.3, opening z 3.05..3.95
	_wx(w, "C_Wall0", 3.3, 0.0, 3.05, 0.0, H, ti, wall)
	_wx(w, "C_WestArchLintel", 3.3, 3.05, 3.95, 2.20, H, ti, wall)
	_wx(w, "C_Wall1", 3.3, 3.95, 7.2, 0.0, H, ti, wall)
	# D: z=4.0, sister door x 2.35..3.15
	_wz(w, "D_Wall0", 4.0, 0.0, 2.35, 0.0, H, ti, wall)
	_wz(w, "D_SisterLintel", 4.0, 2.35, 3.15, 2.05, H, ti, wall)
	_wz(w, "D_Wall1", 4.0, 3.15, 3.3, 0.0, H, ti, wall)
	# E: x=5.9, kitchen door z 1.20..2.00
	_wx(w, "E_Wall0", 5.9, 0.0, 1.20, 0.0, H, ti, wall)
	_wx(w, "E_KitchenLintel", 5.9, 1.20, 2.00, 2.05, H, ti, wall)
	_wx(w, "E_Wall1", 5.9, 2.00, 3.0, 0.0, H, ti, wall)
	# F: z=3.0, nook opening x 4.50..5.50, study door x 8.60..9.40
	_wz(w, "F_Wall0", 3.0, 3.3, 4.50, 0.0, H, ti, wall)
	_wz(w, "F_NookArchLintel", 3.0, 4.50, 5.50, 2.20, H, ti, wall)
	_wz(w, "F_Wall1", 3.0, 5.50, 8.60, 0.0, H, ti, wall)
	_wz(w, "F_StudyLintel", 3.0, 8.60, 9.40, 2.05, H, ti, wall)
	_wz(w, "F_Wall2", 3.0, 9.40, 10.4, 0.0, H, ti, wall)
	# G: x=6.9, opening z 3.10..3.90
	_wx(w, "G_Wall0", 6.9, 3.0, 3.10, 0.0, H, ti, wall)
	_wx(w, "G_EastArchLintel", 6.9, 3.10, 3.90, 2.20, H, ti, wall)
	_wx(w, "G_Wall1", 6.9, 3.90, 7.2, 0.0, H, ti, wall)
	# H: z=4.0, master door x 8.20..9.00
	_wz(w, "H_Wall0", 4.0, 6.9, 8.20, 0.0, H, ti, wall)
	_wz(w, "H_MasterLintel", 4.0, 8.20, 9.00, 2.05, H, ti, wall)
	_wz(w, "H_Wall1", 4.0, 9.00, 10.4, 0.0, H, ti, wall)
	# I: x=8.1
	_wx(w, "I_Wall", 8.1, 0.0, 3.0, 0.0, H, ti, wall)

	# archway liners (blue? no — dark wood trim for archways)
	_arch_z(ctx, 3.0, 4.50, 5.50, 2.20)
	_arch_x(ctx, 3.3, 3.05, 3.95, 2.20)
	_arch_x(ctx, 6.9, 3.10, 3.90, 2.20)

	# tile / wallpaper overlays for kitchen, bath, sister room
	# kitchen north/west walls tiles (thin panels)
	_box(w, "KitchenTilesN", Vector3(2.04, 1.55, 0.012), Vector3(7.0, 1.25, 0.112), m.tile_wall)
	_box(w, "KitchenTilesW", Vector3(0.012, 1.55, 2.80), Vector3(5.966, 1.25, 1.50), m.tile_wall)
	_box(w, "KitchenTilesE", Vector3(0.012, 1.55, 2.80), Vector3(8.034, 1.25, 1.50), m.tile_wall)
	# bathroom walls tiles
	_box(w, "BathTilesN", Vector3(2.0, 1.70, 0.012), Vector3(1.12, 1.15, 0.112), m.tile_wall)
	_box(w, "BathTilesW", Vector3(0.012, 1.70, 1.80), Vector3(0.112, 1.15, 1.02), m.tile_wall)
	_box(w, "BathTilesE", Vector3(0.012, 1.70, 1.80), Vector3(2.134, 1.15, 1.02), m.tile_wall)
	_box(w, "BathTilesS", Vector3(2.0, 1.70, 0.012), Vector3(1.12, 1.15, 1.928), m.tile_wall)
	# sister room wallpaper (2.2 m high on three walls)
	_box(w, "SisterPaperW", Vector3(0.012, 2.25, 2.96), Vector3(0.112, 1.25, 5.58), m.wallpaper)
	_box(w, "SisterPaperS", Vector3(3.0, 2.25, 0.012), Vector3(1.67, 1.25, 7.088), m.wallpaper)
	_box(w, "SisterPaperE", Vector3(0.012, 2.25, 2.96), Vector3(3.228, 1.25, 5.58), m.wallpaper)


static func _arch_z(ctx: Dictionary, z: float, x0: float, x1: float, h: float) -> void:
	var mat: Material = ctx.mats.wood_dark
	var ft := 0.055
	_box(ctx.shell, "ArchJambL", Vector3(ft, h, 0.17), Vector3(x0 + ft * 0.5, h * 0.5, z), mat)
	_box(ctx.shell, "ArchJambR", Vector3(ft, h, 0.17), Vector3(x1 - ft * 0.5, h * 0.5, z), mat)
	_box(ctx.shell, "ArchHead", Vector3(x1 - x0, ft, 0.17), Vector3((x0 + x1) * 0.5, h - ft * 0.5, z), mat)


static func _arch_x(ctx: Dictionary, x: float, z0: float, z1: float, h: float) -> void:
	var mat: Material = ctx.mats.wood_dark
	var ft := 0.055
	_box(ctx.shell, "ArchJambA", Vector3(0.17, h, ft), Vector3(x, h * 0.5, z0 + ft * 0.5), mat)
	_box(ctx.shell, "ArchJambB", Vector3(0.17, h, ft), Vector3(x, h * 0.5, z1 - ft * 0.5), mat)
	_box(ctx.shell, "ArchHead", Vector3(0.17, ft, z1 - z0), Vector3(x, h - ft * 0.5, (z0 + z1) * 0.5), mat)


# ─────────────────────────────────────────────────────────────
# wainscot + skirting + chair rail
# ─────────────────────────────────────────────────────────────

static func _wain_z(ctx: Dictionary, z: float, x0: float, x1: float, face: float, rail: bool = true) -> void:
	# panel on wall facing +z (face=+1) or -z (face=-1), z is wall inner face
	var yz: float = z + face * 0.008
	_box(ctx.shell, "Wainscot", Vector3(x1 - x0, 0.98, 0.016), Vector3((x0 + x1) * 0.5, 0.49, yz), ctx.mats.wainscot)
	if rail:
		_box(ctx.shell, "ChairRail", Vector3(x1 - x0, 0.045, 0.032), Vector3((x0 + x1) * 0.5, 1.00, z + face * 0.016), ctx.mats.wood_dark)
	_box(ctx.shell, "Skirting", Vector3(x1 - x0, 0.11, 0.028), Vector3((x0 + x1) * 0.5, 0.055, z + face * 0.014), ctx.mats.wood_dark)


static func _wain_x(ctx: Dictionary, x: float, z0: float, z1: float, face: float, rail: bool = true) -> void:
	var xz: float = x + face * 0.008
	_box(ctx.shell, "Wainscot", Vector3(0.016, 0.98, z1 - z0), Vector3(xz, 0.49, (z0 + z1) * 0.5), ctx.mats.wainscot)
	if rail:
		_box(ctx.shell, "ChairRail", Vector3(0.032, 0.045, z1 - z0), Vector3(x + face * 0.016, 1.00, (z0 + z1) * 0.5), ctx.mats.wood_dark)
	_box(ctx.shell, "Skirting", Vector3(0.028, 0.11, z1 - z0), Vector3(x + face * 0.014, 0.055, (z0 + z1) * 0.5), ctx.mats.wood_dark)


static func _build_wainscot(ctx: Dictionary) -> void:
	# living room (inner faces: W x=3.36, E x=6.84, N z=3.06, S z=7.10)
	_wain_x(ctx, 3.36, 3.98, 7.08, +1)
	_wain_x(ctx, 6.84, 3.93, 7.08, -1)
	_wain_z(ctx, 3.06, 3.38, 4.50, +1)
	_wain_z(ctx, 3.06, 5.50, 6.82, +1)
	_wain_z(ctx, 7.10, 3.38, 4.08, -1)
	_wain_z(ctx, 7.10, 6.32, 6.82, -1)
	# foyer / nook (inner: W x=3.36, E x=5.84, N z=0.10)
	_wain_x(ctx, 3.36, 0.12, 2.98, +1)
	_wain_x(ctx, 5.84, 0.12, 1.16, -1)
	_wain_x(ctx, 5.84, 2.04, 2.96, -1)
	_wain_z(ctx, 0.10, 3.38, 4.62, +1)
	# west hallway (inner: W x=2.26, E x=3.24)
	_wain_x(ctx, 2.26, 0.12, 0.48, +1)
	_wain_x(ctx, 2.26, 1.32, 2.58, +1)
	_wain_x(ctx, 2.26, 3.42, 3.98, +1)
	_wain_x(ctx, 3.24, 0.12, 3.03, -1)
	_wain_x(ctx, 3.24, 3.97, 3.98, -1)
	# east hallway (inner: N z=3.06, S z=3.94)
	_wain_z(ctx, 3.06, 6.98, 8.58, +1)
	_wain_z(ctx, 3.06, 9.42, 10.32, +1)
	_wain_z(ctx, 3.94, 6.98, 8.18, -1)
	_wain_z(ctx, 3.94, 9.02, 10.32, -1)


# ─────────────────────────────────────────────────────────────
# windows + curtains + rain
# ─────────────────────────────────────────────────────────────

static func _rain_material() -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = load("res://shaders/rain_night.gdshader")
	return sm


static func _build_windows(ctx: Dictionary) -> void:
	# (model file, pos, rot_y, rain size, rain pos, rain rot, rain?)
	var rain_mat := _rain_material()
	# south wall (interior is -Z, front of window asset +Z → rot 180)
	_place(ctx, "win_sister_1.5x1.5", Vector3(1.65, 0.85, 7.2), 180.0, Vector3.ONE, ctx.shell, "WinSister")
	_place(ctx, "win_living_2.2x1.6", Vector3(5.20, 0.85, 7.2), 180.0, Vector3.ONE, ctx.shell, "WinLiving")
	_place(ctx, "win_master_1.8x1.5", Vector3(8.65, 0.85, 7.2), 180.0, Vector3.ONE, ctx.shell, "WinMaster")
	# north wall kitchen (front +Z faces room) rot 0
	_place(ctx, "win_kitchen_1.4x1.4", Vector3(7.00, 0.95, 0.0), 0.0, Vector3.ONE, ctx.shell, "WinKitchen")
	# east wall study / east hall (interior -X → rot -90)
	_place(ctx, "win_study_1.2x1.4", Vector3(10.4, 0.90, 1.60), -90.0, Vector3.ONE, ctx.shell, "WinStudy")
	_place(ctx, "win_easthall_0.5x0.6", Vector3(10.4, 1.50, 3.50), -90.0, Vector3.ONE, ctx.shell, "WinEastHall")
	# west wall bath / third (interior +X → rot +90)
	_place(ctx, "win_bath_0.5x0.5", Vector3(0.0, 1.75, 1.00), 90.0, Vector3.ONE, ctx.shell, "WinBath")
	_place(ctx, "win_third_0.6x0.5", Vector3(0.0, 1.70, 2.90), 90.0, Vector3.ONE, ctx.shell, "WinThird")

	# rain shader quads just inside the windows
	_quad(ctx.shell, "RainLiving", Vector2(2.02, 1.52), Vector3(5.20, 1.65, 7.085), Vector3(0, 180, 0), rain_mat)
	_quad(ctx.shell, "RainSister", Vector2(1.32, 1.42), Vector3(1.65, 1.60, 7.085), Vector3(0, 180, 0), rain_mat)
	_quad(ctx.shell, "RainMaster", Vector2(1.62, 1.42), Vector3(8.65, 1.60, 7.085), Vector3(0, 180, 0), rain_mat)
	_quad(ctx.shell, "RainKitchen", Vector2(1.22, 1.22), Vector3(7.00, 1.65, 0.115), Vector3.ZERO, rain_mat)
	_quad(ctx.shell, "RainStudy", Vector2(1.02, 1.22), Vector3(10.285, 1.60, 1.60), Vector3(0, -90, 0), rain_mat)

	# curtains (curtain_panel glb origin bottom center, height 2.45)
	var m: Dictionary = ctx.mats
	# living window
	for cx in [4.34, 6.06]:
		_place(ctx, "curtain_panel", Vector3(cx, 0.12, 6.985), 180.0, Vector3.ONE, ctx.props, "CurtainLiving")
	_cyl(ctx.props, "CurtainRodLiving", 0.016, 0.016, 2.72, Vector3(5.20, 2.62, 6.97), m.brass, Vector3(0, 0, 90), 16)
	_cyl(ctx.props, "CurtainRodFinL", 0.032, 0.032, 0.02, Vector3(3.82, 2.62, 6.97), m.brass, Vector3(0, 0, 90), 16)
	_cyl(ctx.props, "CurtainRodFinR", 0.032, 0.032, 0.02, Vector3(6.58, 2.62, 6.97), m.brass, Vector3(0, 0, 90), 16)
	# sister / master curtains
	for cx in [1.05, 2.25]:
		_place(ctx, "curtain_panel", Vector3(cx, 0.12, 6.985), 180.0, Vector3(0.72, 0.96, 1.0), ctx.props, "CurtainSister")
	for cx in [8.05, 9.25]:
		_place(ctx, "curtain_panel", Vector3(cx, 0.12, 6.985), 180.0, Vector3(0.72, 0.96, 1.0), ctx.props, "CurtainMaster")


# ─────────────────────────────────────────────────────────────
# doors
# ─────────────────────────────────────────────────────────────

static func _place_door(ctx: Dictionary, model: String, pos: Vector3, rot_y: float, leaf_angle: float = 0.0, name: String = "") -> Node3D:
	var inst := _place(ctx, model, pos, rot_y, Vector3.ONE, ctx.shell, name)
	for c in inst.get_children():
		if String(c.name).begins_with("DoorLeaf") or String(c.name).begins_with("EntranceLeaf"):
			c.rotation_degrees.y += leaf_angle
	return inst


static func _build_doors(ctx: Dictionary) -> void:
	_place_door(ctx, "door_entrance", Vector3(5.15, 0.0, 0.0), 0.0, 0.0, "DoorEntrance")
	_place_door(ctx, "door_interior", Vector3(5.9, 0.0, 1.60), -90.0, 0.0, "DoorKitchen")
	_place_door(ctx, "door_interior", Vector3(2.2, 0.0, 0.90), 90.0, 0.0, "DoorBath")
	_place_door(ctx, "door_interior", Vector3(2.2, 0.0, 3.00), 90.0, 0.0, "DoorThird")
	_place_door(ctx, "door_interior", Vector3(2.75, 0.0, 4.0), 0.0, -24.0, "DoorSister")
	_place_door(ctx, "door_interior", Vector3(9.0, 0.0, 3.0), 0.0, 0.0, "DoorStudy")
	_place_door(ctx, "door_interior", Vector3(8.6, 0.0, 4.0), 0.0, 0.0, "DoorMaster")


# ─────────────────────────────────────────────────────────────
# building corridor outside the entrance
# ─────────────────────────────────────────────────────────────

static func _build_landing(ctx: Dictionary) -> void:
	var o: Node3D = ctx.outside
	var m: Dictionary = ctx.mats
	_box(o, "LandingFloor", Vector3(3.40, 0.10, 1.60), Vector3(5.15, -0.05, -0.90), m.floor_terrazzo)
	_wz(o, "LandingEndWall", -1.70, 3.40, 6.90, 0.0, H, EXT_T, m.wall)
	_wx(o, "LandingSideW", 3.45, -1.70, -0.10, 0.0, H, 0.12, m.wall)
	_wx(o, "LandingSideE", 6.85, -1.70, -0.10, 0.0, H, 0.12, m.wall)
	_box(ctx.ceiling, "LandingCeiling", Vector3(3.52, 0.10, 1.72), Vector3(5.15, H + 0.05, -0.92), m.ceiling)
	_box(o, "LandingNeighborDoor", Vector3(0.90, 2.05, 0.05), Vector3(6.05, 1.025, -1.58), m.wood_door)
	_box(o, "LandingNeighborFrameT", Vector3(1.06, 0.07, 0.10), Vector3(6.05, 2.085, -1.58), m.wood_dark)
	_box(o, "LandingNeighborFrameL", Vector3(0.07, 2.10, 0.10), Vector3(5.555, 1.05, -1.58), m.wood_dark)
	_box(o, "LandingNeighborFrameR", Vector3(0.07, 2.10, 0.10), Vector3(6.545, 1.05, -1.58), m.wood_dark)


# ─────────────────────────────────────────────────────────────
# wall decor (2D art + frames)
# ─────────────────────────────────────────────────────────────

static func _build_wall_decor(ctx: Dictionary) -> void:
	var p: Node3D = ctx.props
	var m: Dictionary = ctx.mats
	# family photo on TV wall (x=3.36 inner face, facing +X)
	_box(p, "FamilyFrame", Vector3(0.035, 0.96, 1.26), Vector3(3.378, 2.06, 5.45), m.wood_rose_dark)
	_quad(p, "FamilyPhoto", Vector2(1.10, 0.82), Vector3(3.400, 2.06, 5.45), Vector3(0, 90, 0), _tex_mat(GEN + "family_photo.png", 0.75, false, 0.06))
	# Fu scroll on TV wall south end
	_quad(p, "FuScroll", Vector2(0.50, 0.95), Vector3(3.372, 2.00, 6.55), Vector3(0, 90, 0), _tex_mat(GEN + "fu_poster.png", 0.85))
	_box(p, "FuRodT", Vector3(0.03, 0.028, 0.58), Vector3(3.378, 2.49, 6.55), m.wood_dark)
	_box(p, "FuRodB", Vector3(0.03, 0.028, 0.58), Vector3(3.378, 1.51, 6.55), m.wood_dark)
	# clock on north wall above sideboard
	_cyl(p, "ClockRim", 0.30, 0.30, 0.05, Vector3(4.15, 2.28, 3.085), m.wood_rose_dark, Vector3(90, 0, 0), 48)
	_quad(p, "ClockFace", Vector2(0.52, 0.52), Vector3(4.15, 2.28, 3.114), Vector3.ZERO, _tex_mat(GEN + "clock_face.png", 0.6))
	var hp := Node3D.new(); hp.position = Vector3(4.15, 2.28, 3.120); hp.rotation_degrees = Vector3(0, 0, -305); p.add_child(hp)
	_box(hp, "HourHand", Vector3(0.022, 0.135, 0.006), Vector3(0, 0.055, 0), m.black)
	var mp := Node3D.new(); mp.position = Vector3(4.15, 2.28, 3.124); mp.rotation_degrees = Vector3(0, 0, -60); p.add_child(mp)
	_box(mp, "MinuteHand", Vector3(0.016, 0.195, 0.006), Vector3(0, 0.085, 0), m.black)
	var sp := Node3D.new(); sp.position = Vector3(4.15, 2.28, 3.128); sp.rotation_degrees = Vector3(0, 0, -198); p.add_child(sp)
	_box(sp, "SecondHand", Vector3(0.006, 0.215, 0.005), Vector3(0, 0.095, 0), m.chrome)
	# calendar
	_quad(p, "Calendar", Vector2(0.52, 0.76), Vector3(3.62, 1.74, 3.074), Vector3.ZERO, _tex_mat(GEN + "calendar_1996.png", 0.85))
	_box(p, "CalendarTop", Vector3(0.56, 0.03, 0.02), Vector3(3.62, 2.135, 3.082), m.wood_dark)
	# Xi diamond on foyer west wall (x=3.36 inner face, facing +X)
	_quad(p, "XiDiamond", Vector2(0.46, 0.46), Vector3(3.374, 2.05, 1.55), Vector3(0, 90, 45), _tex_mat(GEN + "xi_diamond.png", 0.85))
	# opera poster on living north wall (z=3.06 inner face, facing +Z)
	_quad(p, "OperaPoster", Vector2(0.70, 1.02), Vector3(6.15, 2.00, 3.074), Vector3.ZERO, _tex_mat(GEN + "opera_poster.png", 0.8))
	_box(p, "PosterRodT", Vector3(0.76, 0.022, 0.022), Vector3(6.15, 2.525, 3.082), m.wood_dark)
	_box(p, "PosterRodB", Vector3(0.76, 0.022, 0.022), Vector3(6.15, 1.475, 3.082), m.wood_dark)
	# child drawings in sister room (east wall x=3.24 inner face, facing -X)
	_quad(p, "DrawingFamily", Vector2(0.42, 0.32), Vector3(3.232, 1.50, 5.10), Vector3(0, -90, 0), _tex_mat(GEN + "drawing_family.png", 0.9))
	_quad(p, "DrawingBox", Vector2(0.42, 0.32), Vector3(3.232, 1.50, 5.62), Vector3(0, -90, 0), _tex_mat(GEN + "drawing_box.png", 0.9))
	_quad(p, "DrawingBlack", Vector2(0.42, 0.32), Vector3(3.232, 1.50, 6.14), Vector3(0, -90, 0), _tex_mat(GEN + "drawing_black.png", 0.9))


# ─────────────────────────────────────────────────────────────
# living room furniture & props
# ─────────────────────────────────────────────────────────────

static func _build_living(ctx: Dictionary) -> void:
	var p: Node3D = ctx.props
	var m: Dictionary = ctx.mats
	var tv_z := 5.45
	# TV cabinet along west wall (front faces +X → rot +90)
	_place(ctx, "tv_cabinet", Vector3(3.635, 0.0, tv_z), 90.0, Vector3.ONE, p, "TVCabinet")
	# CRT TV on cabinet
	_place(ctx, "crt_tv", Vector3(3.635, 0.68, tv_z), 90.0, Vector3.ONE, p, "CRTTV")
	# VCR + tapes
	_box(p, "VCR", Vector3(0.30, 0.09, 0.44), Vector3(3.62, 0.725, tv_z - 0.72), m.dark_plastic)
	_box(p, "VCRDisplay", Vector3(0.008, 0.025, 0.10), Vector3(3.775, 0.73, tv_z - 0.78), m.led)
	_box(p, "Tape1", Vector3(0.035, 0.19, 0.11), Vector3(3.70, 0.775, tv_z - 0.95), m.black)
	_box(p, "Tape2", Vector3(0.035, 0.19, 0.11), Vector3(3.66, 0.775, tv_z - 0.93), m.dark_plastic)
	# porcelain vase with dried branches
	_place(ctx, "porcelain_vase", Vector3(3.62, 0.68, tv_z + 0.95), 0.0, Vector3.ONE, p, "PorcelainVase")
	# sideboard on north wall west segment (front +Z → rot 0), slightly scaled to fit 1.2m wall
	_place(ctx, "sideboard", Vector3(3.93, 0.0, 3.30), 0.0, Vector3(0.90, 1.0, 1.0), p, "Sideboard")
	_place(ctx, "rotary_phone", Vector3(4.06, 0.86, 3.34), -12.0, Vector3.ONE, p, "RotaryPhone")
	_place(ctx, "thermos", Vector3(3.58, 0.86, 3.32), 0.0, Vector3.ONE, p, "Thermos")
	# sofa along east wall (front faces -X → rot -90)
	_place(ctx, "sofa", Vector3(6.39, 0.0, tv_z), -90.0, Vector3.ONE, p, "Sofa")
	# coffee table (long axis along z → rot 90)
	_place(ctx, "coffee_table", Vector3(5.30, 0.0, 5.32), 90.0, Vector3.ONE, p, "CoffeeTable")
	# armchair near SW window corner
	_place(ctx, "armchair", Vector3(4.40, 0.0, 6.28), 135.0, Vector3.ONE, p, "Armchair")
	# plant in SW corner
	_place(ctx, "plant", Vector3(3.64, 0.0, 6.84), 25.0, Vector3(0.75, 0.75, 0.75), p, "Plant")
	# ceiling fan + hanging lamp
	_place(ctx, "ceiling_fan", Vector3(4.60, H - 0.66, 4.20), 8.0, Vector3.ONE, p, "CeilingFan")
	_place(ctx, "hanging_lamp", Vector3(5.30, H - 0.66, 5.32), 0.0, Vector3.ONE, p, "HangingLamp")

	# lace runner over sofa back
	var lace := _tex_mat(GEN + "lace_runner.png", 0.9, true)
	_box(p, "LaceTop", Vector3(0.20, 0.006, 0.80), Vector3(6.70, 0.992, tv_z), lace)
	_box(p, "LaceFront", Vector3(0.006, 0.25, 0.80), Vector3(6.60, 0.87, tv_z), lace)
	_box(p, "LaceSeat", Vector3(0.42, 0.006, 0.80), Vector3(6.38, 0.634, tv_z), lace)
	# plaid throw folded on sofa arm (north end)
	_box(p, "PlaidThrow", Vector3(0.62, 0.07, 0.44), Vector3(6.38, 0.70, tv_z - 0.80), m.fabric_plaid, Vector3(0, 0, 3))

	# CRT glowing screen quad in front of screen (TV rotated +90)
	var crt_mat := ShaderMaterial.new()
	crt_mat.shader = load("res://shaders/crt_static.gdshader")
	crt_mat.set_shader_parameter("brightness", 0.72)
	_quad(p, "CRTScreenGlow", Vector2(0.56, 0.42), Vector3(3.935, 1.11, tv_z + 0.055), Vector3(0, 90, 0), crt_mat)

	# coffee table props
	_place(ctx, "enamel_mug", Vector3(5.05, 0.60, 5.90), 40.0, Vector3.ONE, p, "EnamelMug")
	_plane(p, "Newspaper", Vector2(0.56, 0.40), Vector3(5.28, 0.606, 5.30), Vector3(0, 14, 0), _tex_mat(GEN + "newspaper.png", 0.88))
	_cyl(p, "Ashtray", 0.085, 0.075, 0.024, Vector3(5.52, 0.612, 5.04), m.ash_glass, Vector3.ZERO, 32)
	_cyl(p, "AshtrayInner", 0.072, 0.072, 0.006, Vector3(5.52, 0.604, 5.04), m.dark_plastic, Vector3.ZERO, 32)
	for i in range(4):
		var a := i * 1.7 + 0.3
		_cyl(p, "Cigarette", 0.004, 0.004, 0.048, Vector3(5.52 + cos(a) * 0.035, 0.622, 5.04 + sin(a) * 0.035), m.dial_cream, Vector3(90, rad_to_deg(a), 0), 10)
	_box(p, "Matchbox", Vector3(0.052, 0.020, 0.036), Vector3(5.68, 0.610, 5.52), _plain(Color(0.62, 0.20, 0.14), 0.7), Vector3(0, 24, 0))
	_box(p, "MatchboxStripe", Vector3(0.054, 0.006, 0.012), Vector3(5.68, 0.622, 5.52), _plain(Color(0.88, 0.80, 0.62), 0.7), Vector3(0, 24, 0))
	_box(p, "KeyA", Vector3(0.085, 0.008, 0.022), Vector3(5.55, 0.606, 5.82), m.brass, Vector3(0, 32, 0))
	_box(p, "KeyTag", Vector3(0.045, 0.006, 0.03), Vector3(5.60, 0.605, 5.85), _plain(Color(0.62, 0.20, 0.16), 0.7), Vector3(0, 32, 0))
	# small teacups on sideboard
	_cyl(p, "TeaCup1", 0.032, 0.026, 0.05, Vector3(3.72, 0.885, 3.36), m.porcelain, Vector3.ZERO, 24)
	_cyl(p, "TeaCup2", 0.032, 0.026, 0.05, Vector3(3.82, 0.885, 3.40), m.porcelain, Vector3.ZERO, 24)


# ─────────────────────────────────────────────────────────────
# foyer
# ─────────────────────────────────────────────────────────────

static func _build_foyer(ctx: Dictionary) -> void:
	var p: Node3D = ctx.props
	var m: Dictionary = ctx.mats
	# shoe cabinet along foyer west wall (front +X → rot 90)
	_place(ctx, "shoe_cabinet", Vector3(3.57, 0.0, 0.95), 90.0, Vector3.ONE, p, "ShoeCabinet")
	# red children's shoes by the shoe cabinet
	for i in range(2):
		_box(p, "RedShoe", Vector3(0.10, 0.06, 0.20), Vector3(4.02 + i * 0.06, 0.03, 1.02 + i * 0.13), _plain(Color(0.42, 0.05, 0.04), 0.35, 0.05), Vector3(0, -12 + i * 8, 0))
	# doormat inside entrance
	_box(p, "Doormat", Vector3(0.86, 0.014, 0.50), Vector3(5.15, 0.008, 0.55), _pbr("rough_linen", 1.8, Color(0.32, 0.24, 0.18), 1.0, 0.0, false))
	# umbrella stand? small stool
	_box(p, "FoyerStool", Vector3(0.36, 0.34, 0.30), Vector3(5.55, 0.17, 1.55), m.wood_rose_dark)
	_box(p, "FoyerStoolTop", Vector3(0.40, 0.04, 0.34), Vector3(5.55, 0.36, 1.55), m.wood_rose)


# ─────────────────────────────────────────────────────────────
# other rooms (bedrooms / study / kitchen / bath / third room)
# ─────────────────────────────────────────────────────────────

static func _bed(ctx: Dictionary, name: String, pos: Vector3, rot_y: float, w: float, d: float, sheet_mat: Material, blanket_mat: Material) -> void:
	var g := Node3D.new(); g.name = name; g.position = pos; g.rotation_degrees = Vector3(0, rot_y, 0); ctx.props.add_child(g)
	var m: Dictionary = ctx.mats
	# frame + headboard
	_box(g, "BedFrame", Vector3(w, 0.30, d), Vector3(0, 0.18, 0), m.wood_cherry)
	_box(g, "Headboard", Vector3(w, 0.95, 0.08), Vector3(0, 0.48, d / 2 - 0.04), m.wood_cherry)
	_box(g, "Mattress", Vector3(w - 0.10, 0.22, d - 0.14), Vector3(0, 0.44, -0.02), m.fabric_linen)
	_box(g, "Sheet", Vector3(w - 0.08, 0.06, d - 0.30), Vector3(0, 0.57, -0.08), sheet_mat)
	_box(g, "Blanket", Vector3(w - 0.06, 0.10, d * 0.55), Vector3(0, 0.61, -d * 0.20), blanket_mat)
	_box(g, "Pillow", Vector3(w * 0.52, 0.11, 0.34), Vector3(0, 0.60, d / 2 - 0.32), m.fabric_linen)


static func _wardrobe(ctx: Dictionary, name: String, pos: Vector3, rot_y: float, w: float, h: float, d: float) -> void:
	var g := Node3D.new(); g.name = name; g.position = pos; g.rotation_degrees = Vector3(0, rot_y, 0); ctx.props.add_child(g)
	var m: Dictionary = ctx.mats
	_box(g, "Body", Vector3(w, h, d), Vector3(0, h / 2, 0), m.wood_cherry)
	_box(g, "Top", Vector3(w + 0.06, 0.05, d + 0.04), Vector3(0, h + 0.02, 0), m.wood_rose_dark)
	for sx in [-1.0, 1.0]:
		_box(g, "Door", Vector3(w * 0.46, h - 0.14, 0.025), Vector3(sx * w * 0.235, h / 2, d / 2 + 0.014), m.wood_cherry)
		_box(g, "DoorInset", Vector3(w * 0.34, h - 0.34, 0.012), Vector3(sx * w * 0.235, h / 2, d / 2 + 0.03), m.wood_rose_dark)
		_cyl(g, "Knob", 0.016, 0.016, 0.03, Vector3(sx * w * 0.06, h * 0.52, d / 2 + 0.045), m.brass, Vector3(90, 0, 0), 16)


static func _build_other_rooms(ctx: Dictionary) -> void:
	var p: Node3D = ctx.props
	var m: Dictionary = ctx.mats
	# ── sister room (x 0.10..3.24, z 4.06..7.10; door at x 2.35..3.15 z=4.0)
	var sister_bed := _place(ctx, "bed_single", Vector3(1.16, 0.0, 6.03), 90.0, Vector3.ONE, p, "SisterBed")
	_override_by_name(sister_bed, "bed_single_Blanket", m.fabric_plaid)
	# bed rotated -90: width along Z, length along X? bed local X=w, Z=d; rot -90 maps local X→+Z? (x,z)->(z,-x)? local +X → +Z? rot -90: x' = x cos + z sin = -z; z' = -x sin + z cos = x. So local X maps to +Z, local Z maps to -X. So width w=1.10 along Z, length d=2.0 along -X (head toward +X? local headboard at z=d/2 maps to x=-d/2=-1.0 → headboard west side; bed extends x 0.78±1.0 = -0.22..1.78? negative x outside room! Need fix: bed length 2.0 along X in room x 0.10..3.24; center x should be 1.15 (extends 0.15..2.15), z center 6.0 with width 1.1 (5.45..6.55). Let's set pos (1.15,0,6.05), rot -90: local Z maps to -X: headboard at local +Z maps to -X (west wall) → headboard at x=0.15 near west wall, foot at x=2.15; good. z width spans 6.05±0.55 = 5.5..6.6. Room z 4.06..7.10; south window at z=7.2; bed leaves space near window. Good.
	# desk + chair + wardrobe
	_box(p, "SisterDesk", Vector3(1.10, 0.05, 0.50), Vector3(0.75, 0.74, 4.45), m.wood_cherry)
	for xx in [0.28, 1.22]:
		_box(p, "SisterDeskLeg", Vector3(0.05, 0.72, 0.44), Vector3(xx, 0.36, 4.45), m.wood_cherry)
	_box(p, "SisterDeskDrawer", Vector3(0.46, 0.12, 0.42), Vector3(0.95, 0.66, 4.45), m.wood_rose_dark)
	_box(p, "SisterChair", Vector3(0.40, 0.05, 0.40), Vector3(0.80, 0.45, 4.95), m.wood_cherry)
	_box(p, "SisterChairBack", Vector3(0.40, 0.45, 0.04), Vector3(0.80, 0.70, 5.14), m.wood_cherry)
	_wardrobe(ctx, "SisterWardrobe", Vector3(2.95, 0.0, 5.20), -90.0, 1.05, 1.95, 0.55)
	# rabbit plush sitting on the sister's bed
	var plush := _plain(Color(0.78, 0.73, 0.66), 0.92)
	var plush_dark := _plain(Color(0.55, 0.47, 0.42), 0.95)
	var rabbit := Node3D.new(); rabbit.name = "RabbitPlush"; rabbit.position = Vector3(0.66, 0.74, 5.98); rabbit.rotation_degrees = Vector3(0, -28, 0); p.add_child(rabbit)
	_sphere(rabbit, "Body", 0.10, Vector3(0, 0.02, 0), plush, Vector3(1.05, 1.25, 0.9))
	_sphere(rabbit, "Head", 0.08, Vector3(0, 0.165, 0.015), plush, Vector3(1.08, 0.95, 0.95))
	_sphere(rabbit, "EarL", 0.028, Vector3(-0.042, 0.285, -0.01), plush, Vector3(0.75, 2.4, 0.5), 16)
	_sphere(rabbit, "EarR", 0.028, Vector3(0.042, 0.285, -0.01), plush, Vector3(0.75, 2.4, 0.5), 16)
	_sphere(rabbit, "EarInnerL", 0.016, Vector3(-0.042, 0.285, 0.005), plush_dark, Vector3(0.6, 2.2, 0.3), 12)
	_sphere(rabbit, "EarInnerR", 0.016, Vector3(0.042, 0.285, 0.005), plush_dark, Vector3(0.6, 2.2, 0.3), 12)
	_sphere(rabbit, "ArmL", 0.038, Vector3(-0.10, 0.07, 0.04), plush, Vector3(0.8, 1.25, 0.8), 16)
	_sphere(rabbit, "ArmR", 0.038, Vector3(0.10, 0.07, 0.04), plush, Vector3(0.8, 1.25, 0.8), 16)
	_sphere(rabbit, "LegL", 0.045, Vector3(-0.065, -0.07, 0.10), plush, Vector3(0.9, 0.7, 1.5), 16)
	_sphere(rabbit, "LegR", 0.045, Vector3(0.065, -0.07, 0.10), plush, Vector3(0.9, 0.7, 1.5), 16)
	_sphere(rabbit, "EyeL", 0.012, Vector3(-0.032, 0.185, 0.088), m.black, Vector3.ONE, 12)
	_sphere(rabbit, "EyeR", 0.012, Vector3(0.032, 0.185, 0.088), m.black, Vector3.ONE, 12)
	_sphere(rabbit, "Nose", 0.011, Vector3(0, 0.155, 0.098), plush_dark, Vector3.ONE, 12)

	# ── master bedroom (x 6.96..10.34, z 4.06..7.10)
	# bed: headboard against east wall, facing west
	var master_bed := _place(ctx, "bed_double", Vector3(9.26, 0.0, 5.70), -90.0, Vector3.ONE, p, "MasterBed")
	_override_by_name(master_bed, "bed_double_Blanket", m.fabric_velour)
	# nightstands north / south of the bed
	for nz in [4.55, 6.85]:
		_box(p, "Nightstand", Vector3(0.42, 0.50, 0.40), Vector3(9.92, 0.25, nz), m.wood_cherry)
		_box(p, "NightstandTop", Vector3(0.46, 0.035, 0.44), Vector3(9.92, 0.52, nz), m.wood_rose_dark)
		_box(p, "NightstandDrawer", Vector3(0.36, 0.16, 0.02), Vector3(9.92, 0.34, nz - 0.21), m.wood_rose_dark)
	# wardrobe along the north wall west of the door (x 6.96..8.20)
	_wardrobe(ctx, "MasterWardrobe", Vector3(7.52, 0.0, 4.35), 0.0, 1.10, 1.98, 0.55)
	# dresser + mirror against west wall, facing east
	_box(p, "Dresser", Vector3(0.46, 0.82, 1.20), Vector3(7.24, 0.41, 6.05), m.wood_cherry)
	_box(p, "DresserTop", Vector3(0.50, 0.04, 1.24), Vector3(7.24, 0.84, 6.05), m.wood_rose_dark)
	for dz in [5.77, 6.33]:
		_box(p, "DresserDrawer", Vector3(0.02, 0.18, 0.48), Vector3(7.485, 0.68, dz), m.wood_rose_dark)
		_cyl(p, "DresserKnob", 0.016, 0.016, 0.03, Vector3(7.51, 0.68, dz), m.brass, Vector3(0, 0, 90), 16)
	_box(p, "DresserMirrorFrame", Vector3(0.04, 0.82, 0.72), Vector3(7.10, 1.45, 6.05), m.wood_rose_dark)
	_quad(p, "DresserMirror", Vector2(0.62, 0.72), Vector3(7.125, 1.45, 6.05), Vector3(0, 90, 0), m.glass)

	# ── study (x 8.16..10.34, z 0.10..2.94)
	_box(p, "StudyDesk", Vector3(1.50, 0.06, 0.66), Vector3(9.15, 0.76, 1.30), m.wood_rose_dark)
	_box(p, "StudyDeskPedL", Vector3(0.44, 0.72, 0.58), Vector3(8.55, 0.36, 1.30), m.wood_cherry)
	_box(p, "StudyDeskPedR", Vector3(0.44, 0.72, 0.58), Vector3(9.75, 0.36, 1.30), m.wood_cherry)
	_box(p, "StudyDeskDrawer", Vector3(0.46, 0.12, 0.02), Vector3(9.15, 0.66, 0.96), m.wood_rose)
	# bookshelf on west wall (x=8.16 inner face) facing +X
	for i in range(5):
		_box(p, "ShelfBoard", Vector3(0.30, 0.035, 1.90), Vector3(8.34, 0.35 + i * 0.42, 1.15), m.wood_cherry)
	for zz in [0.22, 2.08]:
		_box(p, "ShelfSide", Vector3(0.30, 2.05, 0.04), Vector3(8.34, 1.10, zz), m.wood_cherry)
	_box(p, "ShelfBack", Vector3(0.02, 2.05, 1.90), Vector3(8.20, 1.10, 1.15), m.wood_rose_dark)
	for i in range(22):
		var bz = 0.34 + (i % 11) * 0.155
		var by = 0.60 + int(i / 11) * 0.42
		var bh = 0.24 + (i % 3) * 0.03
		_box(p, "Book", Vector3(0.20, bh, 0.045), Vector3(8.37, by - 0.02, bz), _plain(Color(0.25 + (i * 37 % 40) / 200.0, 0.16 + (i * 53 % 30) / 200.0, 0.12 + (i * 71 % 35) / 200.0), 0.8))
	# chair
	_box(p, "StudyChairSeat", Vector3(0.46, 0.05, 0.44), Vector3(9.15, 0.46, 1.85), m.wood_rose_dark)
	_box(p, "StudyChairBack", Vector3(0.46, 0.52, 0.05), Vector3(9.15, 0.74, 2.05), m.wood_rose_dark)
	for xx in [8.95, 9.35]:
		for zz in [1.66, 2.04]:
			_box(p, "StudyChairLeg", Vector3(0.04, 0.45, 0.04), Vector3(xx, 0.225, zz), m.wood_rose_dark)
	# boxes on floor
	_box(p, "FileBoxA", Vector3(0.34, 0.26, 0.26), Vector3(9.95, 0.13, 2.55), _plain(Color(0.42, 0.36, 0.26), 0.9), Vector3(0, 12, 0))
	_box(p, "FileBoxB", Vector3(0.34, 0.26, 0.26), Vector3(9.90, 0.39, 2.55), _plain(Color(0.36, 0.32, 0.24), 0.9), Vector3(0, -8, 0))

	# ── kitchen (x 5.96..8.04, z 0.10..2.94)
	_box(p, "KitchenCounterBase", Vector3(2.04, 0.82, 0.58), Vector3(7.00, 0.41, 2.62), m.wood_cabinet_dark)
	_box(p, "KitchenCounterTop", Vector3(2.08, 0.05, 0.62), Vector3(7.00, 0.855, 2.62), _plain(Color(0.72, 0.72, 0.70), 0.35, 0.1))
	_box(p, "KitchenSink", Vector3(0.50, 0.03, 0.40), Vector3(6.55, 0.865, 2.62), m.chrome)
	_cyl(p, "KitchenFaucet", 0.015, 0.015, 0.22, Vector3(6.55, 0.98, 2.82), m.chrome, Vector3.ZERO, 16)
	_box(p, "KitchenStove", Vector3(0.55, 0.03, 0.42), Vector3(7.45, 0.87, 2.62), m.dark_plastic)
	for sx in [-0.14, 0.14]:
		_cyl(p, "Burner", 0.10, 0.10, 0.02, Vector3(7.45 + sx, 0.89, 2.62), m.black, Vector3.ZERO, 24)
	# fridge in NE corner? skip

	# ── bathroom (x 0.10..2.14, z 0.10..1.94)
	_box(p, "BathVanity", Vector3(0.56, 0.78, 0.42), Vector3(1.72, 0.39, 0.42), _plain(Color(0.72, 0.74, 0.72), 0.35))
	_cyl(p, "BathBasin", 0.18, 0.14, 0.10, Vector3(1.72, 0.83, 0.42), m.porcelain, Vector3.ZERO, 32)
	_cyl(p, "BathFaucet", 0.012, 0.012, 0.18, Vector3(1.72, 0.94, 0.26), m.chrome, Vector3.ZERO, 12)
	_box(p, "BathMirrorFrame", Vector3(0.58, 0.72, 0.03), Vector3(1.72, 1.42, 0.135), m.wood_rose_dark)
	_quad(p, "BathMirror", Vector2(0.50, 0.64), Vector3(1.72, 1.42, 0.156), Vector3.ZERO, m.glass)
	# toilet (simple)
	_box(p, "ToiletTank", Vector3(0.36, 0.42, 0.16), Vector3(0.45, 0.60, 0.20), m.porcelain)
	_cyl(p, "ToiletBowl", 0.20, 0.16, 0.40, Vector3(0.45, 0.20, 0.52), m.porcelain, Vector3.ZERO, 32)
	# washing machine? skip

	# ── third room (x 0.10..2.14, z 2.06..3.94): empty, a few props
	_place(ctx, "enamel_mug", Vector3(1.15, 0.0, 3.05), 70.0, Vector3(0.8, 0.8, 0.8), p, "ThirdMug")
	_box(p, "ThirdCloth", Vector3(0.40, 0.015, 0.30), Vector3(0.60, 0.012, 3.50), _plain(Color(0.28, 0.24, 0.20), 0.95), Vector3(0, 22, 0))


# ─────────────────────────────────────────────────────────────
# dust motes around the lamp
# ─────────────────────────────────────────────────────────────

static func _build_dust(ctx: Dictionary) -> void:
	var parts := CPUParticles3D.new()
	parts.name = "DustMotes"
	parts.amount = 90
	parts.lifetime = 16.0
	parts.preprocess = 16.0
	parts.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	parts.emission_box_extents = Vector3(1.55, 0.95, 1.75)
	parts.position = Vector3(5.15, 1.55, 5.25)
	parts.direction = Vector3(0, -0.02, 0)
	parts.spread = 180.0
	parts.gravity = Vector3(0.002, -0.004, 0.0)
	parts.initial_velocity_min = 0.004
	parts.initial_velocity_max = 0.018
	parts.scale_amount_min = 0.55
	parts.scale_amount_max = 1.25
	parts.color = Color(1.0, 0.82, 0.58, 0.48)
	parts.draw_order = CPUParticles3D.DRAW_ORDER_VIEW_DEPTH
	var quad := QuadMesh.new()
	quad.size = Vector2(0.022, 0.022)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.billboard_keep_scale = true
	mat.albedo_texture = load(GEN + "dust_dot.png")
	mat.albedo_color = Color(1, 1, 1, 0.8)
	mat.vertex_color_use_as_albedo = true
	quad.material = mat
	parts.mesh = quad
	ctx.dust.add_child(parts)
