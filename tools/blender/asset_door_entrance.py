import sys, os, math
sys.path.append(os.path.dirname(os.path.abspath(__file__)))
from bl_common import *

OUT = "/workspaces/codespaces-blank/highpoly/door_entrance"
os.makedirs(OUT, exist_ok=True)
reset()
m_steel = mat("Entrance_DarkSteel", (0.075, 0.035, 0.028), 0.42, metal=0.35)
m_panel = mat("Entrance_Panel", (0.055, 0.028, 0.022), 0.46, metal=0.35)
m_brass = mat("Entrance_Brass", (0.62, 0.46, 0.2), 0.26, metal=0.92)
m_chrome = mat("Entrance_Chrome", (0.7, 0.7, 0.68), 0.16, metal=0.95)
m_dark = mat("Entrance_Dark", (0.015, 0.014, 0.013), 0.5)
m_lens = mat("Entrance_Peephole", (0.02, 0.03, 0.04), 0.05, metal=0.3)

W, H = 0.98, 2.10
fr = []
fr.append(box("JambL", (0.085, 0.22, H + 0.085), (-W / 2 - 0.0425, 0, (H + 0.085) / 2), m_steel, bevel=0.012, segs=3))
fr.append(box("JambR", (0.085, 0.22, H + 0.085), (W / 2 + 0.0425, 0, (H + 0.085) / 2), m_steel, bevel=0.012, segs=3))
fr.append(box("Header", (W + 0.17, 0.22, 0.085), (0, 0, H + 0.0425), m_steel, bevel=0.012, segs=3))
fr.append(box("CasingL", (0.10, 0.03, H + 0.10), (-W / 2 - 0.05, -0.115, (H + 0.10) / 2), m_steel, bevel=0.010, segs=3))
fr.append(box("CasingR", (0.10, 0.03, H + 0.10), (W / 2 + 0.05, -0.115, (H + 0.10) / 2), m_steel, bevel=0.010, segs=3))
fr.append(box("CasingT", (W + 0.20, 0.03, 0.10), (0, -0.115, H + 0.05), m_steel, bevel=0.010, segs=3))
frame = join(fr, "EntranceFrame")

lf = []
leaf_w = W - 0.014
leaf_h = H - 0.014
lf.append(box("LeafSlab", (leaf_w, 0.06, leaf_h), (0, 0, leaf_h / 2), m_steel, bevel=0.008, segs=2))
# embossed horizontal bands + panels on both faces
for side in (-1, 1):
    y = side * 0.032
    # top and bottom raised panels
    for (cz, ph) in [(1.55, 0.72), (0.52, 0.62)]:
        lf.append(box("Panel", (0.72, 0.016, ph), (0, y, cz), m_panel, bevel=0.012, segs=3))
        for bx in (-0.37, 0.37):
            lf.append(box("RibV", (0.022, 0.022, ph + 0.03), (bx, y + side * 0.006, cz), m_steel, bevel=0.007, segs=2))
        for bz in (cz - ph / 2, cz + ph / 2):
            lf.append(box("RibH", (0.76, 0.022, 0.022), (0, y + side * 0.006, bz), m_steel, bevel=0.007, segs=2))
    # mid band
    lf.append(box("MidBand", (0.86, 0.014, 0.055), (0, y, 1.02), m_steel, bevel=0.008, segs=2))
    # peephole
    lf.append(torus("PeepRing", 0.017, 0.005, (0, y + side * 0.008, 1.66), m_chrome, rot=(90, 0, 0), major_segs=32, minor_segs=10))
    lf.append(cyl("PeepLens", 0.012, 0.014, (0, y + side * 0.004, 1.66), m_lens, verts=32, rot=(90, 0, 0)))
    # lock plate + handle (right side x=+0.36)
    lf.append(box("LockPlate", (0.085, 0.014, 0.30), (0.355, y + side * 0.006, 0.98), m_brass, bevel=0.012, segs=3))
    lf.append(cyl("Rose", 0.030, 0.022, (0.355, y + side * 0.024, 1.02), m_brass, verts=48, rot=(90, 0, 0), bevel=0.006))
    lf.append(cyl("Lever", 0.013, 0.13, (0.355 - 0.055, y + side * 0.044, 1.02), m_brass, verts=32, rot=(0, 90, 0), bevel=0.005))
    lf.append(sphere("LeverTip", 0.015, (0.355 - 0.125, y + side * 0.044, 1.02), m_brass, segs=24, rings=12))
    lf.append(cyl("Keyhole", 0.009, 0.012, (0.355, y + side * 0.014, 0.88), m_dark, verts=24, rot=(90, 0, 0)))
# hinges
for hz in (0.30, 1.05, 1.80):
    lf.append(cyl("Hinge", 0.014, 0.12, (-W / 2 + 0.005, -0.032, hz), m_brass, verts=32, bevel=0.003))
leaf = join(lf, "EntranceLeaf")
bpy.context.scene.cursor.location = (-W / 2, 0, 0)
bpy.ops.object.select_all(action='DESELECT')
leaf.select_set(True)
bpy.context.view_layer.objects.active = leaf
bpy.ops.object.origin_set(type='ORIGIN_CURSOR')

setup_preview(target=(0, 0, 1.05), dist=4.4, az=24, el=10, lens=48)
render_preview(os.path.join(OUT, "preview.png"), samples=16, res=(720, 540))
print("TRIS", tri_count([frame, leaf]))
remove_preview_objects()
export_glb(os.path.join(OUT, "door_entrance.glb"))
save_blend(os.path.join(OUT, "door_entrance.blend"))
