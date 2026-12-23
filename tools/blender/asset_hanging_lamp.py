import sys, os, math
sys.path.append(os.path.dirname(os.path.abspath(__file__)))
from bl_common import *

OUT = "/workspaces/codespaces-blank/highpoly/hanging_lamp"
os.makedirs(OUT, exist_ok=True)
reset()
m_out = mat("Lamp_EnamelGreen", (0.025, 0.085, 0.065), 0.22, metal=0.15)
m_in = mat("Lamp_InnerWhite", (0.86, 0.84, 0.78), 0.28)
m_brass = mat("Lamp_Brass", (0.62, 0.46, 0.2), 0.28, metal=0.9)
m_cord = mat("Lamp_Cord", (0.02, 0.02, 0.02), 0.5)
m_bulb = mat("Lamp_Bulb", (1.0, 0.85, 0.62), 0.2, emission=(1.0, 0.78, 0.48), emission_strength=5.0)
parts = []
# outer shade (bottom z=0, top z=0.30)
outer = [(0.342, 0.0), (0.344, 0.006), (0.330, 0.022), (0.265, 0.075), (0.180, 0.155), (0.110, 0.225),
         (0.070, 0.272), (0.052, 0.292), (0.050, 0.305), (0.040, 0.305), (0.040, 0.295)]
parts.append(lathe("ShadeOuter", outer, material=m_out, segs=192))
# inner surface, slightly smaller, reversed order so normals face inward
inner = [(0.038, 0.295), (0.048, 0.290), (0.066, 0.270), (0.104, 0.223), (0.172, 0.153), (0.256, 0.075),
         (0.320, 0.024), (0.336, 0.006), (0.334, 0.002)]
parts.append(lathe("ShadeInner", inner, material=m_in, segs=192))
# rolled rim
parts.append(torus("ShadeRim", 0.339, 0.0055, (0, 0, 0.006), m_out, major_segs=160, minor_segs=12))
# socket + bulb
parts.append(cyl("Socket", 0.032, 0.085, (0, 0, 0.245), m_brass, verts=48, bevel=0.004))
parts.append(cyl("SocketRing", 0.038, 0.014, (0, 0, 0.200), m_brass, verts=48, bevel=0.003))
parts.append(lathe("Bulb", [(0.0, 0.165), (0.026, 0.170), (0.042, 0.185), (0.045, 0.200), (0.040, 0.220), (0.030, 0.230), (0.0, 0.232)], material=m_bulb, segs=64))
# cord to ceiling + canopy
parts.append(cyl("Cord", 0.0065, 0.335, (0, 0, 0.470), m_cord, verts=24))
parts.append(lathe("Canopy", [(0.0, 0.610), (0.058, 0.610), (0.062, 0.618), (0.058, 0.635), (0.030, 0.655), (0.012, 0.660), (0.0, 0.660)], material=m_out, segs=64))
root = join(parts, "HangingLamp")
setup_preview(target=(0, 0, 0.24), dist=1.55, az=26, el=8, lens=52)
render_preview(os.path.join(OUT, "preview.png"), samples=16, res=(720, 540))
print("TRIS", tri_count([root]))
remove_preview_objects()
export_glb(os.path.join(OUT, "hanging_lamp.glb"))
save_blend(os.path.join(OUT, "hanging_lamp.blend"))
