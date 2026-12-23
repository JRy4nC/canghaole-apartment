import sys, os, math
sys.path.append(os.path.dirname(os.path.abspath(__file__)))
from bl_common import *

OUT = "/workspaces/codespaces-blank/highpoly/coffee_table"
os.makedirs(OUT, exist_ok=True)
reset()
m_wood = mat("Table_Rosewood", (0.20, 0.055, 0.032), 0.30)
m_wood2 = mat("Table_RosewoodDark", (0.145, 0.040, 0.024), 0.36)
parts = []
# top slab with rounded edge + raised rim
parts.append(box("Top", (1.60, 0.80, 0.045), (0, 0, 0.578), m_wood, bevel=0.018, segs=4))
parts.append(box("TopInset", (1.46, 0.66, 0.012), (0, 0, 0.604), m_wood2, bevel=0.008, segs=2))
# apron frame
for y in (-0.33, 0.33):
    parts.append(box("ApronY", (1.46, 0.045, 0.12), (0, y, 0.495), m_wood2, bevel=0.012, segs=2))
for x in (-0.73, 0.73):
    parts.append(box("ApronX", (0.045, 0.66, 0.12), (x, 0, 0.495), m_wood2, bevel=0.012, segs=2))
# decorative lower bead
parts.append(box("ApronBead", (1.50, 0.85, 0.016), (0, 0, 0.438), m_wood, bevel=0.006, segs=2))
# 4 legs (slightly tapered boxes via two stacked boxes) with carved blocks
for x in (-0.70, 0.70):
    for y in (-0.33, 0.33):
        parts.append(box("Leg", (0.085, 0.085, 0.50), (x, y, 0.27), m_wood, bevel=0.018, segs=3))
        parts.append(box("LegBlock", (0.105, 0.105, 0.06), (x, y, 0.505), m_wood2, bevel=0.012, segs=2))
        parts.append(box("Foot", (0.095, 0.095, 0.05), (x, y, 0.025), m_wood2, bevel=0.012, segs=2))
# lower shelf
parts.append(box("LowerShelf", (1.40, 0.62, 0.028), (0, 0, 0.17), m_wood2, bevel=0.010, segs=2))
parts.append(box("ShelfRimX", (0.03, 0.62, 0.045), (-0.685, 0, 0.175), m_wood, bevel=0.008, segs=2))
parts.append(box("ShelfRimX2", (0.03, 0.62, 0.045), (0.685, 0, 0.175), m_wood, bevel=0.008, segs=2))
parts.append(box("ShelfRimY", (1.40, 0.03, 0.045), (0, -0.295, 0.175), m_wood, bevel=0.008, segs=2))
parts.append(box("ShelfRimY2", (1.40, 0.03, 0.045), (0, 0.295, 0.175), m_wood, bevel=0.008, segs=2))
# carved corner brackets under top
for x in (-0.68, 0.68):
    for y in (-0.31, 0.31):
        parts.append(box("Bracket", (0.11, 0.11, 0.035), (x * 0.94, y * 0.94, 0.415), m_wood, bevel=0.014, segs=3, rot=(0, 0, 45)))
root = join(parts, "CoffeeTable")
setup_preview(target=(0, 0, 0.32), dist=3.3, az=32, el=20, lens=50)
render_preview(os.path.join(OUT, "preview.png"), samples=16, res=(720, 540))
print("TRIS", tri_count([root]))
remove_preview_objects()
export_glb(os.path.join(OUT, "coffee_table.glb"))
save_blend(os.path.join(OUT, "coffee_table.blend"))
