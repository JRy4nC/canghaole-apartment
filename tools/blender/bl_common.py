import bpy
import bmesh
import math
import os
import sys
from mathutils import Vector, Euler

TEX_DIR = "/workspaces/codespaces-blank/assets/textures"


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    for block in (bpy.data.meshes, bpy.data.materials, bpy.data.images, bpy.data.curves, bpy.data.cameras, bpy.data.lights):
        for b in list(block):
            if b.users == 0:
                block.remove(b)


def _set_input(node, name, value):
    if name in node.inputs:
        node.inputs[name].default_value = value


def mat(name, color=(0.5, 0.5, 0.5), rough=0.5, metal=0.0, tex=None, normal=None,
        emission=None, emission_strength=0.0, alpha=1.0, ior=1.45, spec=0.5):
    m = bpy.data.materials.get(name)
    if m:
        return m
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    bsdf = nt.nodes.get("Principled BSDF")
    _set_input(bsdf, "Base Color", (*color, 1.0))
    _set_input(bsdf, "Roughness", rough)
    _set_input(bsdf, "Metallic", metal)
    _set_input(bsdf, "IOR", ior)
    if "Specular IOR Level" in bsdf.inputs:
        bsdf.inputs["Specular IOR Level"].default_value = spec
    if emission is not None:
        _set_input(bsdf, "Emission Color", (*emission, 1.0))
        _set_input(bsdf, "Emission Strength", emission_strength)
    if alpha < 1.0:
        _set_input(bsdf, "Alpha", alpha)
        m.blend_method = 'BLEND'
    if tex:
        path = tex if os.path.isabs(tex) else os.path.join(TEX_DIR, tex)
        if os.path.exists(path):
            img = bpy.data.images.load(path)
            tn = nt.nodes.new("ShaderNodeTexImage")
            tn.image = img
            nt.links.new(tn.outputs["Color"], bsdf.inputs["Base Color"])
    if normal:
        path = normal if os.path.isabs(normal) else os.path.join(TEX_DIR, normal)
        if os.path.exists(path):
            img = bpy.data.images.load(path)
            img.colorspace_settings.name = 'Non-Color'
            tn = nt.nodes.new("ShaderNodeTexImage")
            tn.image = img
            nm = nt.nodes.new("ShaderNodeNormalMap")
            nm.inputs["Strength"].default_value = 1.0
            nt.links.new(tn.outputs["Color"], nm.inputs["Color"])
            nt.links.new(nm.outputs["Normal"], bsdf.inputs["Normal"])
    return m


def _link(obj):
    bpy.context.collection.objects.link(obj)


link = _link


def _finish(obj, material, bevel=0.0, bevel_segs=2, subdiv=0, smooth=True):
    if material is not None:
        obj.data.materials.append(material)
    if bevel > 0:
        b = obj.modifiers.new("Bevel", 'BEVEL')
        b.width = bevel
        b.segments = bevel_segs
        b.limit_method = 'ANGLE'
        b.angle_limit = math.radians(35)
        b.harden_normals = False
    if subdiv > 0:
        s = obj.modifiers.new("Subsurf", 'SUBSURF')
        s.levels = subdiv
        s.render_levels = subdiv
    if smooth:
        for p in obj.data.polygons:
            p.use_smooth = True
    return obj


def box(name, size, loc=(0, 0, 0), material=None, bevel=0.01, segs=2, rot=(0, 0, 0), subdiv=0):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=Vector(size), verts=bm.verts)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    _link(ob)
    ob.location = loc
    ob.rotation_euler = Euler([math.radians(a) for a in rot], 'XYZ')
    return _finish(ob, material, bevel, segs, subdiv)


def cyl(name, r, depth, loc=(0, 0, 0), material=None, verts=64, rot=(0, 0, 0), bevel=0.0, segs=2, r2=None):
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=verts,
                          radius1=r, radius2=(r if r2 is None else r2), depth=depth)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    _link(ob)
    ob.location = loc
    ob.rotation_euler = Euler([math.radians(a) for a in rot], 'XYZ')
    return _finish(ob, material, bevel, segs)


def sphere(name, r, loc=(0, 0, 0), material=None, segs=32, rings=16, scale=(1, 1, 1)):
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=segs, v_segments=rings, radius=r)
    bmesh.ops.scale(bm, vec=Vector(scale), verts=bm.verts)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    _link(ob)
    ob.location = loc
    return _finish(ob, material, 0, 0, 0, True)


def torus(name, major_r, minor_r, loc=(0, 0, 0), material=None, rot=(0, 0, 0), major_segs=64, minor_segs=16):
    bpy.ops.mesh.primitive_torus_add(major_radius=major_r, minor_radius=minor_r,
                                     major_segments=major_segs, minor_segments=minor_segs,
                                     location=loc, rotation=[math.radians(a) for a in rot])
    ob = bpy.context.active_object
    ob.name = name
    if material is not None:
        ob.data.materials.append(material)
    for p in ob.data.polygons:
        p.use_smooth = True
    return ob


def lathe(name, profile, loc=(0, 0, 0), material=None, segs=128, rot=(0, 0, 0), close_top=False, close_bottom=False, smooth=True, uv_v_scale=1.0):
    """profile: list of (radius, z) from bottom to top; revolve around Z. UV: u around, v along profile."""
    verts = []
    faces = []
    n = len(profile)
    for i in range(segs + 1):
        a = 2.0 * math.pi * (i % segs) / segs
        ca, sa = math.cos(a), math.sin(a)
        for (r, z) in profile:
            verts.append((r * ca, r * sa, z))
    for i in range(segs):
        for j in range(n - 1):
            a = i * n + j
            b = (i + 1) * n + j
            c = (i + 1) * n + j + 1
            d = i * n + j + 1
            faces.append((a, b, c, d))
    if close_bottom:
        faces.append(tuple(i * n for i in reversed(range(segs))))
    if close_top:
        faces.append(tuple(i * n + n - 1 for i in range(segs)))
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    me.update()
    uvl = me.uv_layers.new(name="UVMap")
    for poly in me.polygons:
        for li in poly.loop_indices:
            vi = me.loops[li].vertex_index
            i = vi // n
            j = vi % n
            if i == segs and (vi in [k * n for k in range(1)]):
                i = 0
            u = float(i) / float(segs)
            v = float(j) / float(max(n - 1, 1)) * uv_v_scale
            # handle closing caps crudely
            if poly.index >= segs * (n - 1):
                u = 0.5
                v = 0.5
            uvl.data[li].uv = (u, v)
    ob = bpy.data.objects.new(name, me)
    _link(ob)
    ob.location = loc
    ob.rotation_euler = Euler([math.radians(a) for a in rot], 'XYZ')
    if material is not None:
        ob.data.materials.append(material)
    if smooth:
        for p in ob.data.polygons:
            p.use_smooth = True
    return ob


def curve_tube(name, points, radius, material=None, res=12, bevel_res=6, cyclic=False):
    cu = bpy.data.curves.new(name, 'CURVE')
    cu.dimensions = '3D'
    cu.resolution_u = res
    cu.bevel_depth = radius
    cu.bevel_resolution = bevel_res
    sp = cu.splines.new('NURBS' if len(points) > 2 else 'POLY')
    sp.points.add(len(points) - 1)
    for i, p in enumerate(points):
        sp.points[i].co = (p[0], p[1], p[2], 1.0)
    if len(points) > 2:
        sp.use_endpoint_u = True
        sp.order_u = min(4, len(points))
    sp.use_cyclic_u = cyclic
    ob = bpy.data.objects.new(name, cu)
    _link(ob)
    if material is not None:
        cu.materials.append(material)
    return ob


def to_mesh(ob):
    bpy.ops.object.select_all(action='DESELECT')
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob
    bpy.ops.object.convert(target='MESH')
    return bpy.context.active_object


def join(objs, name=None):
    objs = [o for o in objs if o is not None]
    objs = [to_mesh(o) if o.type in ('CURVE', 'SURFACE') else o for o in objs]
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.object.join()
    ob = bpy.context.active_object
    if name:
        ob.name = name
    return ob


def apply_mods(ob):
    bpy.context.view_layer.objects.active = ob
    for m in list(ob.modifiers):
        try:
            bpy.ops.object.modifier_apply(modifier=m.name)
        except Exception:
            pass


def tri_count(objs=None):
    dg = bpy.context.evaluated_depsgraph_get()
    total = 0
    for o in (objs or bpy.context.scene.objects):
        if o.type == 'MESH':
            ev = o.evaluated_get(dg)
            me = ev.to_mesh()
            me.calc_loop_triangles()
            total += len(me.loop_triangles)
            ev.to_mesh_clear()
    return total


def setup_preview(target=(0, 0, 0.3), dist=1.8, az=35, el=18, lens=50, bg=(0.035, 0.04, 0.05)):
    scene = bpy.context.scene
    scene.render.engine = 'CYCLES'
    scene.cycles.device = 'CPU'
    scene.cycles.samples = 16
    scene.cycles.use_denoising = True
    scene.render.resolution_x = 720
    scene.render.resolution_y = 540
    scene.render.resolution_percentage = 100
    scene.render.film_transparent = False
    scene.view_settings.view_transform = 'Filmic'
    scene.view_settings.look = 'Medium High Contrast'
    scene.view_settings.exposure = 0.0
    world = bpy.data.worlds.new("PreviewWorld")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (*bg, 1)
    world.node_tree.nodes["Background"].inputs[1].default_value = 0.6
    scene.world = world

    cam_data = bpy.data.cameras.new("PreviewCam")
    cam_data.lens = lens
    cam = bpy.data.objects.new("PreviewCam", cam_data)
    _link(cam)
    t = Vector(target)
    a = math.radians(az)
    e = math.radians(el)
    cam.location = t + Vector((math.sin(a) * math.cos(e) * dist, -math.cos(a) * math.cos(e) * dist, math.sin(e) * dist))
    d = t - cam.location
    cam.rotation_euler = d.to_track_quat('-Z', 'Y').to_euler()
    scene.camera = cam

    def area(name, loc, energy, size, color=(1, 0.96, 0.9)):
        ld = bpy.data.lights.new(name, 'AREA')
        ld.energy = energy
        ld.size = size
        ld.color = color
        lo = bpy.data.objects.new(name, ld)
        _link(lo)
        lo.location = loc
        dd = t - Vector(loc)
        lo.rotation_euler = dd.to_track_quat('-Z', 'Y').to_euler()
        return lo

    area("Key", t + Vector((-1.2, -1.4, 1.6)), 180 * (dist / 1.8) ** 2, 1.4, (1.0, 0.92, 0.82))
    area("Fill", t + Vector((1.6, -0.8, 0.9)), 60 * (dist / 1.8) ** 2, 1.8, (0.72, 0.82, 1.0))
    area("Rim", t + Vector((0.3, 1.5, 1.4)), 130 * (dist / 1.8) ** 2, 1.0, (1.0, 0.85, 0.7))

    # neutral ground plane
    gm = mat("PreviewGround", (0.06, 0.065, 0.075), 0.75)
    bpy.ops.mesh.primitive_plane_add(size=12, location=(0, 0, -0.002))
    gp = bpy.context.active_object
    gp.name = "PreviewGround"
    gp.data.materials.append(gm)
    return cam


def render_preview(path, samples=16, res=(720, 540)):
    scene = bpy.context.scene
    scene.cycles.samples = samples
    scene.render.resolution_x = res[0]
    scene.render.resolution_y = res[1]
    scene.render.filepath = path
    scene.render.image_settings.file_format = 'PNG'
    bpy.ops.render.render(write_still=True)


def export_glb(path, selected_only=False):
    for o in list(bpy.context.scene.objects):
        if o.type in ('CURVE', 'SURFACE'):
            to_mesh(o)
    bpy.ops.object.select_all(action='DESELECT')
    for o in bpy.context.scene.objects:
        if o.type in ('MESH', 'CURVE') and o.name != 'PreviewGround' and not o.name.startswith("Preview"):
            o.select_set(True)
    if selected_only:
        pass
    bpy.ops.export_scene.gltf(
        filepath=path,
        export_format='GLB',
        use_selection=True,
        export_apply=True,
        export_yup=True,
        export_materials='EXPORT',
        export_image_format='AUTO',
        export_cameras=False,
        export_lights=False,
    )


def save_blend(path):
    bpy.ops.wm.save_as_mainfile(filepath=path)


def remove_preview_objects():
    for name in ("PreviewGround", "PreviewCam", "Key", "Fill", "Rim"):
        o = bpy.data.objects.get(name)
        if o:
            bpy.data.objects.remove(o, do_unlink=True)
