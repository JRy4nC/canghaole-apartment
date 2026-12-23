import sys, os, math
sys.path.append(os.path.dirname(os.path.abspath(__file__)))
from bl_common import *

OUT = "/workspaces/codespaces-blank/highpoly/sofa"
os.makedirs(OUT, exist_ok=True)
reset()
m_wood = mat("Sofa_Wood", (0.19, 0.055, 0.032), 0.34)
m_fabric = mat("Sofa_FabricRed", (0.22, 0.035, 0.04), 0.82)
m_fabric2 = mat("Sofa_FabricRedDark", (0.16, 0.025, 0.03), 0.86)
parts = []
# base frame / apron
parts.append(box("Base", (2.02, 0.84, 0.20), (0, 0.02, 0.30), m_wood, bevel=0.025, segs=3))
parts.append(box("BaseFabric", (1.72, 0.74, 0.12), (0, 0.01, 0.42), m_fabric2, bevel=0.035, segs=3))
# 4 short wooden legs
for x in (-0.92, 0.92):
    for y in (-0.34, 0.36):
        parts.append(box("Leg", (0.11, 0.11, 0.20), (x, y, 0.10), m_wood, bevel=0.025, segs=3))
# seat cushions (3) - rounded boxes with subdivision
for x in (-0.62, 0.0, 0.62):
    c = box("SeatCushion", (0.615, 0.68, 0.16), (x, -0.03, 0.545), m_fabric, bevel=0.055, segs=5, subdiv=1)
    parts.append(c)
    # piping seam
    parts.append(box("SeatPiping", (0.60, 0.70, 0.012), (x, -0.03, 0.625), m_fabric2, bevel=0.005, segs=2))
# back frame + top rail
parts.append(box("BackFrame", (2.02, 0.11, 0.58), (0, 0.385, 0.62), m_wood, bevel=0.025, segs=3))
parts.append(cyl("BackTopRail", 0.055, 2.02, (0, 0.395, 0.925), m_wood, verts=64, rot=(0, 90, 0), bevel=0.012, segs=3))
# 3 back cushions, tilted slightly
for x in (-0.62, 0.0, 0.62):
    parts.append(box("BackCushion", (0.61, 0.17, 0.48), (x, 0.275, 0.74), m_fabric, bevel=0.055, segs=5, rot=(9, 0, 0), subdiv=1))
    parts.append(box("BackPiping", (0.59, 0.175, 0.012), (x, 0.275, 0.985), m_fabric2, bevel=0.005, segs=2, rot=(9, 0, 0)))
# armrests: wooden panel + rolled top + front scroll
for x in (-0.985, 0.985):
    parts.append(box("ArmPanel", (0.14, 0.86, 0.46), (x, 0.02, 0.56), m_wood, bevel=0.025, segs=3))
    parts.append(cyl("ArmRoll", 0.075, 0.88, (x, 0.02, 0.815), m_wood, verts=64, rot=(90, 0, 0), bevel=0.012, segs=3))
    parts.append(cyl("ArmScroll", 0.105, 0.15, (x, -0.405, 0.68), m_wood, verts=64, rot=(0, 90, 0), bevel=0.02, segs=3))
    parts.append(cyl("ArmScrollCap", 0.045, 0.17, (x, -0.405, 0.68), m_wood, verts=48, rot=(0, 90, 0), bevel=0.01, segs=2))
    # arm cushion pad on top inner side
    parts.append(box("ArmPad", (0.13, 0.62, 0.06), (x - (0.04 if x > 0 else -0.04), 0.0, 0.86), m_fabric, bevel=0.025, segs=3))
# front apron wood trim
parts.append(box("FrontRail", (2.02, 0.07, 0.10), (0, -0.405, 0.30), m_wood, bevel=0.02, segs=3))
root = join(parts, "Sofa")
setup_preview(target=(0, 0, 0.50), dist=4.3, az=32, el=14, lens=50)
render_preview(os.path.join(OUT, "preview.png"), samples=16, res=(720, 540))
print("TRIS", tri_count([root]))
remove_preview_objects()
export_glb(os.path.join(OUT, "sofa.glb"))
save_blend(os.path.join(OUT, "sofa.blend"))
