import sys, os, math
sys.path.append(os.path.dirname(os.path.abspath(__file__)))
from bl_common import *

OUT = "/workspaces/codespaces-blank/highpoly/door_interior"
os.makedirs(OUT, exist_ok=True)
reset()
m_wood = mat("Door_Wood", (0.17, 0.055, 0.032), 0.34)
m_wood2 = mat("Door_WoodPanel", (0.145, 0.045, 0.026), 0.38)
m_brass = mat("Door_Brass", (0.62, 0.46, 0.2), 0.26, metal=0.92)
m_dark = mat("Door_Dark", (0.02, 0.018, 0.015), 0.5)

W, H = 0.80, 2.05
# ---------- frame ----------
fr = []
fr.append(box("JambL", (0.07, 0.16, H + 0.07), (-W / 2 - 0.035, 0, (H + 0.07) / 2), m_wood, bevel=0.010, segs=3))
fr.append(box("JambR", (0.07, 0.16, H + 0.07), (W / 2 + 0.035, 0, (H + 0.07) / 2), m_wood, bevel=0.010, segs=3))
fr.append(box("Header", (W + 0.14, 0.16, 0.07), (0, 0, H + 0.035), m_wood, bevel=0.010, segs=3))
fr.append(box("CasingL", (0.085, 0.025, H + 0.085), (-W / 2 - 0.0425, -0.085, (H + 0.085) / 2), m_wood, bevel=0.008, segs=3))
fr.append(box("CasingR", (0.085, 0.025, H + 0.085), (W / 2 + 0.0425, -0.085, (H + 0.085) / 2), m_wood, bevel=0.008, segs=3))
fr.append(box("CasingT", (W + 0.17, 0.025, 0.085), (0, -0.085, H + 0.0425), m_wood, bevel=0.008, segs=3))
fr.append(box("StopL", (0.018, 0.03, H), (-W / 2 + 0.009, 0.025, H / 2), m_wood2, bevel=0.004, segs=2))
fr.append(box("StopR", (0.018, 0.03, H), (W / 2 - 0.009, 0.025, H / 2), m_wood2, bevel=0.004, segs=2))
fr.append(box("StopT", (W, 0.03, 0.018), (0, 0.025, H - 0.009), m_wood2, bevel=0.004, segs=2))
frame = join(fr, "DoorFrame")

# ---------- leaf (closed, origin at hinge) ----------
lf = []
leaf_w = W - 0.012
leaf_h = H - 0.012
lf.append(box("LeafSlab", (leaf_w, 0.042, leaf_h), (0, 0, leaf_h / 2), m_wood, bevel=0.006, segs=2))
# 4 raised panels on both faces (2 columns x 2 rows)
cols = [-0.19, 0.19]
rows = [(1.45, 0.95), (0.50, 0.62)]  # (center z, height)
for x in cols:
    for (cz, ph) in rows:
        for side in (-1, 1):
            y = side * 0.024
            # panel slab
            lf.append(box("Panel", (0.30, 0.012, ph), (x, y, cz), m_wood2, bevel=0.008, segs=2))
            # molding frame bars
            bw = 0.026
            for bx in (x - 0.15 + bw / 2, x + 0.15 - bw / 2):
                lf.append(box("MoldV", (bw, 0.020, ph + 0.02), (bx, y + side * 0.006, cz), m_wood, bevel=0.006, segs=2))
            for bz in (cz - ph / 2 + bw / 2, cz + ph / 2 - bw / 2):
                lf.append(box("MoldH", (0.30 - bw * 2 + 0.02, 0.020, bw), (x, y + side * 0.006, bz), m_wood, bevel=0.006, segs=2))
# brass lever handle + escutcheon on front (-Y) and back
for side in (-1, 1):
    y = side * 0.022
    lf.append(box("Escutcheon", (0.052, 0.012, 0.17), (0.325, y + side * 0.006, 1.0), m_brass, bevel=0.010, segs=3))
    lf.append(cyl("Rose", 0.026, 0.020, (0.325, y + side * 0.022, 1.02), m_brass, verts=48, rot=(90, 0, 0), bevel=0.005))
    lf.append(cyl("Lever", 0.011, 0.115, (0.325 - 0.05, y + side * 0.040, 1.02), m_brass, verts=32, rot=(0, 90, 0), bevel=0.005))
    lf.append(sphere("LeverTip", 0.013, (0.325 - 0.108, y + side * 0.040, 1.02), m_brass, segs=24, rings=12))
    lf.append(cyl("Keyhole", 0.008, 0.010, (0.325, y + side * 0.013, 0.93), m_dark, verts=24, rot=(90, 0, 0)))
# hinges on hinge edge (-X)
for hz in (0.28, 1.02, 1.76):
    lf.append(cyl("Hinge", 0.012, 0.11, (-W / 2 + 0.004, -0.018, hz), m_brass, verts=32, bevel=0.003))
leaf = join(lf, "DoorLeaf")
# set leaf origin to hinge axis (-W/2, 0, 0)
bpy.context.scene.cursor.location = (-W / 2, 0, 0)
bpy.ops.object.select_all(action='DESELECT')
leaf.select_set(True)
bpy.context.view_layer.objects.active = leaf
bpy.ops.object.origin_set(type='ORIGIN_CURSOR')

setup_preview(target=(0, 0, 1.02), dist=4.2, az=24, el=10, lens=48)
render_preview(os.path.join(OUT, "preview.png"), samples=16, res=(720, 540))
print("TRIS", tri_count([frame, leaf]))
remove_preview_objects()
export_glb(os.path.join(OUT, "door_interior.glb"))
save_blend(os.path.join(OUT, "door_interior.blend"))
