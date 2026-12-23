import sys, os, math
sys.path.append(os.path.dirname(os.path.abspath(__file__)))
from bl_common import *

OUT = "/workspaces/codespaces-blank/highpoly/ceiling_fan"
os.makedirs(OUT, exist_ok=True)
reset()
m_motor = mat("Fan_MotorBronze", (0.12, 0.085, 0.055), 0.35, metal=0.55)
m_wood = mat("Fan_BladeWood", (0.22, 0.085, 0.04), 0.38)
m_metal = mat("Fan_Metal", (0.55, 0.52, 0.46), 0.3, metal=0.85)
m_dark = mat("Fan_Dark", (0.02, 0.02, 0.02), 0.5)
parts = []
parts.append(lathe("FanMotor", [(0.0, 0.105), (0.075, 0.105), (0.115, 0.118), (0.145, 0.155), (0.150, 0.205),
                                 (0.140, 0.250), (0.105, 0.290), (0.060, 0.315), (0.035, 0.330), (0.0, 0.335)], material=m_motor, segs=128))
parts.append(torus("FanMotorBand", 0.149, 0.006, (0, 0, 0.205), m_metal, major_segs=128, minor_segs=10))
parts.append(torus("FanMotorBand2", 0.138, 0.005, (0, 0, 0.255), m_metal, major_segs=128, minor_segs=10))
parts.append(cyl("FanRod", 0.016, 0.30, (0, 0, 0.47), m_motor, verts=32, bevel=0.003))
parts.append(lathe("FanCanopy", [(0.0, 0.595), (0.060, 0.595), (0.064, 0.604), (0.058, 0.625), (0.030, 0.650), (0.012, 0.660), (0.0, 0.660)], material=m_motor, segs=64))
for k in range(4):
    ang = math.radians(k * 90 + 12)
    ca, sa = math.cos(ang), math.sin(ang)
    b = box("Blade", (0.60, 0.165, 0.016), (0.415 * ca, 0.415 * sa, 0.165), m_wood, bevel=0.028, segs=4, rot=(7, 0, math.degrees(ang)), subdiv=1)
    parts.append(b)
    iron = box("BladeIron", (0.16, 0.06, 0.022), (0.155 * ca, 0.155 * sa, 0.165), m_metal, bevel=0.008, segs=3, rot=(0, 0, math.degrees(ang)))
    parts.append(iron)
    for off in (-0.024, 0.024):
        sx = 0.155 * ca - off * sa
        sy = 0.155 * sa + off * ca
        parts.append(cyl("BladeScrew", 0.006, 0.008, (sx, sy, 0.155), m_dark, verts=16))
parts.append(cyl("PullChain", 0.0022, 0.16, (0.105, -0.02, 0.18), m_metal, verts=12))
parts.append(sphere("PullBall", 0.009, (0.105, -0.02, 0.095), m_metal, segs=16, rings=8))
root = join(parts, "CeilingFan")
setup_preview(target=(0, 0, 0.22), dist=2.5, az=28, el=24, lens=48)
render_preview(os.path.join(OUT, "preview.png"), samples=16, res=(720, 540))
print("TRIS", tri_count([root]))
remove_preview_objects()
export_glb(os.path.join(OUT, "ceiling_fan.glb"))
save_blend(os.path.join(OUT, "ceiling_fan.blend"))
