import sys, os, math, random
sys.path.append(os.path.dirname(os.path.abspath(__file__)))
from bl_common import *

random.seed(11)
OUT = "/workspaces/codespaces-blank/highpoly/plant"
os.makedirs(OUT, exist_ok=True)
reset()
m_wood = mat("Plant_StandWood", (0.19, 0.055, 0.032), 0.34)
m_pot = mat("Plant_PotCeramic", (0.72, 0.78, 0.76), 0.16)
m_pot_blue = mat("Plant_PotBlue", (0.10, 0.20, 0.38), 0.20)
m_soil = mat("Plant_Soil", (0.045, 0.035, 0.025), 0.95)
m_stem = mat("Plant_Stem", (0.12, 0.16, 0.07), 0.75)
m_leaf = mat("Plant_Leaf", (0.07, 0.19, 0.055), 0.55)
m_leaf2 = mat("Plant_LeafDark", (0.045, 0.13, 0.04), 0.6)
parts = []
# stand
parts.append(box("StandTop", (0.50, 0.44, 0.045), (0, 0, 0.435), m_wood, bevel=0.012, segs=3))
parts.append(box("StandShelf", (0.42, 0.36, 0.03), (0, 0, 0.12), m_wood, bevel=0.008, segs=2))
for x in (-0.20, 0.20):
    for y in (-0.17, 0.17):
        parts.append(box("StandLeg", (0.045, 0.045, 0.43), (x, y, 0.215), m_wood, bevel=0.010, segs=3))
# pot (lathe) with blue rim band
pot_prof = [(0.0, 0.0), (0.13, 0.0), (0.145, 0.012), (0.165, 0.05), (0.185, 0.13), (0.200, 0.22), (0.212, 0.27), (0.218, 0.285), (0.212, 0.295), (0.200, 0.288)]
parts.append(lathe("Pot", pot_prof, loc=(0, 0, 0.457), material=m_pot, segs=128))
parts.append(torus("PotRimBand", 0.212, 0.007, (0, 0, 0.457 + 0.286), m_pot_blue, major_segs=128, minor_segs=10))
parts.append(torus("PotFootBand", 0.142, 0.006, (0, 0, 0.457 + 0.015), m_pot_blue, major_segs=128, minor_segs=10))
parts.append(cyl("Soil", 0.202, 0.03, (0, 0, 0.457 + 0.265), m_soil, verts=64))


def make_leaf(name, length, width, bend, mat_leaf):
    n, m = 14, 4
    verts = []
    for i in range(n + 1):
        t = i / n
        w = math.sin(math.pi * min(1.0, t * 0.95 + 0.02)) * width * (0.55 + 0.45 * t)
        zc = bend * (t ** 1.8) - 0.35 * bend * t
        for j in range(m + 1):
            s = j / m - 0.5
            y = s * w
            z = zc + 0.10 * width * (1 - (2 * s) ** 2) * (-0.5)
            verts.append((t * length, y, z))
    faces = []
    for i in range(n):
        for j in range(m):
            a = i * (m + 1) + j
            faces.append((a, a + 1, a + m + 2, a + m + 1))
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    me.update()
    ob = bpy.data.objects.new(name, me)
    link(ob)
    ob.data.materials.append(mat_leaf)
    for p in ob.data.polygons:
        p.use_smooth = True
    sol = ob.modifiers.new("Solidify", 'SOLIDIFY')
    sol.thickness = 0.004
    return ob


base_z = 0.457 + 0.28
# stems and leaves radiating from pot
for k in range(15):
    ang = k * 2.399 + random.uniform(-0.2, 0.2)
    tilt = random.uniform(0.35, 1.15)  # radians from vertical
    length = random.uniform(0.42, 0.86)
    tx = math.sin(tilt) * math.cos(ang) * length
    ty = math.sin(tilt) * math.sin(ang) * length
    tz = math.cos(tilt) * length
    p0 = (random.uniform(-0.05, 0.05), random.uniform(-0.05, 0.05), base_z)
    p1 = (tx * 0.35 + p0[0], ty * 0.35 + p0[1], base_z + tz * 0.55)
    p2 = (tx + p0[0], ty + p0[1], base_z + tz)
    parts.append(curve_tube("Stem", [p0, p1, p2], 0.0085, m_stem, res=10, bevel_res=5))
    lf = make_leaf("Leaf", random.uniform(0.34, 0.50), random.uniform(0.16, 0.23), random.uniform(0.04, 0.12), m_leaf if k % 3 else m_leaf2)
    lf.location = p2
    # orient leaf: local +X along stem direction, leaf plane roughly horizontal-ish with droop
    from mathutils import Vector
    d = Vector((tx, ty, tz)).normalized()
    lf.rotation_euler = d.to_track_quat('X', 'Z').to_euler()
    lf.rotation_euler.rotate_axis('X', random.uniform(-0.5, 0.5))
    parts.append(lf)
root = join(parts, "PottedPlant")
setup_preview(target=(0, 0, 0.95), dist=3.0, az=28, el=12, lens=48)
render_preview(os.path.join(OUT, "preview.png"), samples=16, res=(720, 540))
print("TRIS", tri_count([root]))
remove_preview_objects()
export_glb(os.path.join(OUT, "plant.glb"))
save_blend(os.path.join(OUT, "plant.blend"))
