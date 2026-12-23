import sys, os, math
sys.path.append(os.path.dirname(os.path.abspath(__file__)))
from bl_common import *

OUT = "/workspaces/codespaces-blank/highpoly/armchair"
os.makedirs(OUT, exist_ok=True)
reset()
m_wood = mat("Armchair_Wood", (0.20, 0.060, 0.034), 0.32)
m_wood2 = mat("Armchair_WoodDark", (0.14, 0.040, 0.024), 0.38)
m_cushion = mat("Armchair_Cushion", (0.24, 0.035, 0.045), 0.85)
parts = []
# legs
for x in (-0.31, 0.31):
    for y in (-0.27, 0.27):
        parts.append(box("Leg", (0.06, 0.06, 0.44), (x, y, 0.22), m_wood, bevel=0.012, segs=3))
        parts.append(box("LegBlock", (0.075, 0.075, 0.05), (x, y, 0.42), m_wood2, bevel=0.010, segs=2))
# seat frame + slats
parts.append(box("SeatFrame", (0.70, 0.62, 0.075), (0, 0, 0.435), m_wood, bevel=0.018, segs=3))
for y in (-0.24, -0.08, 0.08, 0.24):
    parts.append(box("SeatSlat", (0.62, 0.09, 0.018), (0, y, 0.478), m_wood2, bevel=0.006, segs=2))
# seat cushion
parts.append(box("SeatCushion", (0.60, 0.54, 0.085), (0, -0.015, 0.535), m_cushion, bevel=0.04, segs=5, subdiv=1))
parts.append(box("SeatPiping", (0.585, 0.525, 0.012), (0, -0.015, 0.585), m_cushion, bevel=0.005, segs=2))
# back posts + top rail (curved-ish) + slats
for x in (-0.325, 0.325):
    parts.append(box("BackPost", (0.06, 0.06, 0.66), (x, 0.285, 0.74), m_wood, bevel=0.014, segs=3))
parts.append(box("TopRail", (0.74, 0.075, 0.11), (0, 0.285, 1.02), m_wood, bevel=0.025, segs=4))
parts.append(box("MidRail", (0.66, 0.05, 0.055), (0, 0.285, 0.60), m_wood2, bevel=0.012, segs=2))
for x in (-0.24, -0.12, 0.0, 0.12, 0.24):
    parts.append(box("BackSlat", (0.058, 0.035, 0.44), (x, 0.285, 0.80), m_wood2, bevel=0.012, segs=2))
# back cushion tied to back
parts.append(box("BackCushion", (0.52, 0.10, 0.38), (0, 0.215, 0.76), m_cushion, bevel=0.04, segs=5, rot=(-8, 0, 0), subdiv=1))
# arms: side rails + posts + scroll knobs
for x in (-0.365, 0.365):
    parts.append(box("ArmRail", (0.065, 0.60, 0.06), (x, 0.0, 0.685), m_wood, bevel=0.018, segs=3))
    parts.append(box("ArmPostFront", (0.06, 0.06, 0.31), (x, -0.27, 0.55), m_wood, bevel=0.012, segs=3))
    parts.append(box("ArmPostBack", (0.06, 0.06, 0.34), (x, 0.27, 0.57), m_wood, bevel=0.012, segs=3))
    parts.append(sphere("ArmKnob", 0.045, (x, -0.27, 0.725), m_wood, segs=32, rings=16))
    parts.append(box("ArmSupport", (0.04, 0.50, 0.035), (x, 0.0, 0.60), m_wood2, bevel=0.010, segs=2))
# front stretcher
parts.append(cyl("Stretcher", 0.018, 0.60, (0, -0.27, 0.24), m_wood2, verts=32, rot=(0, 90, 0), bevel=0.004))
root = join(parts, "Armchair")
setup_preview(target=(0, 0, 0.52), dist=2.4, az=30, el=16, lens=50)
render_preview(os.path.join(OUT, "preview.png"), samples=16, res=(720, 540))
print("TRIS", tri_count([root]))
remove_preview_objects()
export_glb(os.path.join(OUT, "armchair.glb"))
save_blend(os.path.join(OUT, "armchair.blend"))
