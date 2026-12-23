import sys, os, math
sys.path.append(os.path.dirname(os.path.abspath(__file__)))
from bl_common import *

OUT = "/workspaces/codespaces-blank/highpoly/rotary_phone"
os.makedirs(OUT, exist_ok=True)
reset()
m_body = mat("Phone_Bakelite", (0.085, 0.022, 0.016), 0.26)
m_hand = mat("Phone_Handset", (0.022, 0.020, 0.018), 0.30)
m_chrome = mat("Phone_Chrome", (0.72, 0.72, 0.70), 0.18, metal=0.95)
m_cream = mat("Phone_DialFace", (0.72, 0.67, 0.55), 0.42)
m_dark = mat("Phone_Dark", (0.012, 0.012, 0.012), 0.5)
parts = []
# base
parts.append(box("Base", (0.28, 0.22, 0.075), (0, 0, 0.058), m_body, bevel=0.028, segs=4))
parts.append(box("BaseTop", (0.24, 0.18, 0.018), (0, 0, 0.100), m_body, bevel=0.012, segs=3))
for x in (-0.105, 0.105):
    for y in (-0.075, 0.075):
        parts.append(cyl("Foot", 0.018, 0.018, (x, y, 0.009), m_dark, verts=32, bevel=0.004))
# cradle humps
for x in (-0.085, 0.085):
    parts.append(box("Cradle", (0.045, 0.07, 0.028), (x, 0.055, 0.118), m_body, bevel=0.012, segs=3))

# rotary dial on top front
dc = (0.0, -0.045, 0.114)
parts.append(torus("DialBezel", 0.064, 0.007, dc, m_body, major_segs=72, minor_segs=16))
parts.append(cyl("DialFace", 0.060, 0.008, (dc[0], dc[1], dc[2] + 0.001), m_cream, verts=72))
parts.append(torus("FingerWheel", 0.052, 0.0045, (dc[0], dc[1], dc[2] + 0.010), m_chrome, major_segs=72, minor_segs=12))
for k in range(10):
    a = 2 * math.pi * k / 10 + 0.2
    hx = dc[0] + math.cos(a) * 0.041
    hy = dc[1] + math.sin(a) * 0.041
    parts.append(torus("HoleRing", 0.0088, 0.0026, (hx, hy, dc[2] + 0.011), m_chrome, major_segs=20, minor_segs=8))
    parts.append(cyl("Hole", 0.0062, 0.004, (hx, hy, dc[2] + 0.009), m_dark, verts=20))
parts.append(cyl("DialHub", 0.015, 0.012, (dc[0], dc[1], dc[2] + 0.012), m_chrome, verts=40, bevel=0.003))
parts.append(box("FingerStop", (0.010, 0.026, 0.012), (dc[0] + 0.060, dc[1] - 0.024, dc[2] + 0.014), m_chrome, bevel=0.003, segs=2, rot=(0, 0, -30)))

# handset: handle + two cups
parts.append(box("HandsetBar", (0.185, 0.045, 0.030), (0, 0.060, 0.158), m_hand, bevel=0.020, segs=4))
for x in (-0.095, 0.095):
    parts.append(cyl("HandsetCup", 0.044, 0.042, (x, 0.060, 0.142), m_hand, verts=64, bevel=0.012, segs=3))
    parts.append(torus("HandsetCupRing", 0.038, 0.0045, (x, 0.060, 0.120), m_dark, major_segs=48, minor_segs=12))
    parts.append(cyl("HandsetCupInner", 0.034, 0.008, (x, 0.060, 0.118), m_dark, verts=48))
# coiled cord
pts = []
for i in range(90):
    t = i / 89.0
    a = t * math.pi * 2 * 7.0
    cx = 0.155 + t * 0.03
    cy = 0.02 - t * 0.13
    cz = 0.020 + 0.024 * math.sin(a)
    pts.append((cx + 0.024 * math.cos(a), cy, cz))
cord = curve_tube("Cord", pts, 0.0042, m_hand, res=2, bevel_res=4)
parts.append(cord)
# small cord tails
parts.append(curve_tube("CordA", [(0.135, 0.045, 0.028), (0.16, 0.03, 0.026), pts[0]], 0.0042, m_hand, res=4, bevel_res=4))
parts.append(curve_tube("CordB", [pts[-1], (0.185, -0.10, 0.02), (0.11, 0.04, 0.11), (0.10, 0.06, 0.125)], 0.0042, m_hand, res=4, bevel_res=4))

root = join(parts, "RotaryPhone")
setup_preview(target=(0, 0, 0.10), dist=1.25, az=28, el=28, lens=52)
render_preview(os.path.join(OUT, "preview.png"), samples=16, res=(720, 540))
print("TRIS", tri_count([root]))
remove_preview_objects()
export_glb(os.path.join(OUT, "rotary_phone.glb"))
save_blend(os.path.join(OUT, "rotary_phone.blend"))
