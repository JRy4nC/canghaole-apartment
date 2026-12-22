import sys, os, math
sys.path.append(os.path.dirname(os.path.abspath(__file__)))
from bl_common import *

OUT = "/workspaces/codespaces-blank/highpoly/crt_tv"
os.makedirs(OUT, exist_ok=True)

reset()
# 1990s Chinese 21-inch CRT colour TV, front faces Blender -Y (Godot +Z)
m_body = mat("CRT_PlasticDark", (0.055, 0.052, 0.05), 0.42)
m_panel = mat("CRT_FrontSilver", (0.28, 0.28, 0.27), 0.36)
m_screen = mat("CRT_ScreenGlass", (0.025, 0.032, 0.04), 0.08, metal=0.15)
m_black = mat("CRT_Black", (0.012, 0.012, 0.013), 0.55)
m_metal = mat("CRT_Metal", (0.62, 0.62, 0.6), 0.3, metal=0.85)
m_red = mat("CRT_LED", (0.7, 0.05, 0.03), 0.3, emission=(1.0, 0.08, 0.03), emission_strength=4.0)
m_badge = mat("CRT_Badge", (0.55, 0.42, 0.2), 0.35, metal=0.8)

parts = []
# main cabinet (w 0.80, d 0.52, h 0.62) with front at y=-0.26
parts.append(box("Body", (0.80, 0.52, 0.62), (0, 0.02, 0.39), m_body, bevel=0.03, segs=4))
# tapered rear hump
parts.append(box("RearHump", (0.62, 0.24, 0.46), (0, 0.32, 0.40), m_body, bevel=0.035, segs=4))
parts.append(box("RearHump2", (0.46, 0.14, 0.34), (0, 0.47, 0.42), m_body, bevel=0.03, segs=3))

# front bezel frame around a 0.58 x 0.44 screen, centered slightly left (x=-0.055)
sx, sz = 0.58, 0.44
cx, cz = -0.055, 0.43
fy = -0.265
parts.append(box("BezelTop", (0.74, 0.05, 0.075), (-0.01, fy, cz + sz / 2 + 0.0375), m_panel, bevel=0.012, segs=3))
parts.append(box("BezelBottom", (0.74, 0.05, 0.095), (-0.01, fy, cz - sz / 2 - 0.0475), m_panel, bevel=0.012, segs=3))
parts.append(box("BezelLeft", (0.085, 0.05, sz + 0.02), (-0.01 - (0.74 / 2 - 0.0425), fy, cz), m_panel, bevel=0.012, segs=3))
parts.append(box("BezelRight", (0.17, 0.05, sz + 0.02), (-0.01 + (0.74 / 2 - 0.085), fy, cz), m_panel, bevel=0.012, segs=3))

# curved screen: slightly bulged grid
bm = bmesh.new()
nx, nz = 24, 18
verts = []
for j in range(nz + 1):
    for i in range(nx + 1):
        u = i / nx - 0.5
        v = j / nz - 0.5
        x = cx + u * sx
        z = cz + v * sz
        bulge = 0.022 * (1 - (2 * u) ** 2) * (1 - (2 * v) ** 2)
        y = fy - 0.012 - bulge
        verts.append((x, y, z))
faces = []
for j in range(nz):
    for i in range(nx):
        a = j * (nx + 1) + i
        faces.append((a, a + 1, a + nx + 2, a + nx + 1))
me = bpy.data.meshes.new("Screen")
me.from_pydata(verts, [], faces)
me.update()
scr = bpy.data.objects.new("Screen", me)
_link(scr)
scr.data.materials.append(m_screen)
for p in scr.data.polygons:
    p.use_smooth = True
parts.append(scr)
# thin screen surround gasket
parts.append(box("Gasket", (sx + 0.03, 0.012, sz + 0.03), (cx, fy - 0.004, cz), m_black, bevel=0.006, segs=2))

# control panel on the right: two knobs + speaker grille + buttons
px = 0.305
for kz in (0.585, 0.505):
    parts.append(cyl("KnobBase", 0.036, 0.02, (px, fy - 0.036, kz), m_black, verts=48, rot=(90, 0, 0), bevel=0.004))
    parts.append(cyl("Knob", 0.028, 0.03, (px, fy - 0.05, kz), m_metal, verts=48, rot=(90, 0, 0), bevel=0.005))
    parts.append(box("KnobMark", (0.004, 0.012, 0.018), (px + 0.012, fy - 0.068, kz + 0.012), m_black, bevel=0.001, segs=1))
# speaker grille slots
for i in range(7):
    gz = 0.395 - i * 0.028
    parts.append(box("GrilleSlot", (0.12, 0.012, 0.012), (px, fy - 0.03, gz), m_black, bevel=0.004, segs=2))
# small buttons row under grille
for i in range(4):
    parts.append(box("Button", (0.018, 0.018, 0.026), (px - 0.045 + i * 0.03, fy - 0.038, 0.235), m_black, bevel=0.004, segs=2))
# LED + badge
parts.append(cyl("LED", 0.008, 0.012, (0.36, fy - 0.04, 0.19), m_red, verts=24, rot=(90, 0, 0)))
parts.append(box("Badge", (0.07, 0.008, 0.022), (-0.25, fy - 0.038, 0.145), m_badge, bevel=0.003, segs=2))

# top vents on rear hump
for i in range(9):
    parts.append(box("TopVent", (0.30, 0.012, 0.008), (0, 0.29 + i * 0.026, 0.655), m_black, bevel=0.002, segs=1))

# feet
for fx in (-0.31, 0.31):
    for fy2 in (-0.16, 0.20):
        parts.append(cyl("Foot", 0.035, 0.035, (fx, fy2, 0.0175), m_black, verts=32, bevel=0.005))

# rabbit-ear antenna
ant_base = box("AntBase", (0.10, 0.07, 0.04), (0.12, 0.18, 0.695), m_black, bevel=0.012, segs=2)
parts.append(ant_base)
parts.append(cyl("AntRodL", 0.004, 0.42, (-0.10, 0.18, 0.90), m_metal, verts=16, rot=(0, -38, 0)))
parts.append(cyl("AntRodR", 0.004, 0.42, (0.34, 0.18, 0.90), m_metal, verts=16, rot=(0, 38, 0)))
parts.append(sphere("AntTipL", 0.009, (-0.23, 0.18, 1.065), m_metal, segs=16, rings=8))
parts.append(sphere("AntTipR", 0.009, (0.47, 0.18, 1.065), m_metal, segs=16, rings=8))

root = join(parts, "CRT_TV")
root.location = (0, 0, 0)

# preview
setup_preview(target=(0, 0, 0.45), dist=1.75, az=32, el=16, lens=58)
render_preview(os.path.join(OUT, "preview.png"), samples=28, res=(900, 675))
print("TRIS", tri_count([root]))
remove_preview_objects()
export_glb(os.path.join(OUT, "crt_tv.glb"))
save_blend(os.path.join(OUT, "crt_tv.blend"))
