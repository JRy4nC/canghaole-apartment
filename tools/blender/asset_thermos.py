import sys, os, math
sys.path.append(os.path.dirname(os.path.abspath(__file__)))
from bl_common import *

OUT = "/workspaces/codespaces-blank/highpoly/thermos"
os.makedirs(OUT, exist_ok=True)
reset()
m_red = mat("Thermos_RedLacquer", (0.32, 0.035, 0.025), 0.28, metal=0.25)
m_chrome = mat("Thermos_Chrome", (0.72, 0.72, 0.70), 0.16, metal=0.95)
m_gold = mat("Thermos_Gold", (0.72, 0.52, 0.2), 0.25, metal=0.9)
m_dark = mat("Thermos_Dark", (0.03, 0.028, 0.026), 0.4)
parts = []
# body (double wall rim at top)
prof = [(0.0, 0.0), (0.058, 0.0), (0.063, 0.006), (0.064, 0.03), (0.064, 0.24), (0.060, 0.275),
        (0.050, 0.295), (0.040, 0.305), (0.034, 0.31), (0.034, 0.33), (0.030, 0.33), (0.030, 0.31), (0.0, 0.31)]
parts.append(lathe("ThermosBody", prof, material=m_red, segs=160))
# chrome shoulder + cap
parts.append(lathe("ThermosShoulder", [(0.034, 0.305), (0.038, 0.318), (0.038, 0.325), (0.036, 0.330), (0.034, 0.330)], material=m_chrome, segs=128))
parts.append(lathe("ThermosCap", [(0.0, 0.330), (0.035, 0.330), (0.037, 0.336), (0.037, 0.385), (0.034, 0.398), (0.028, 0.405), (0.0, 0.405)], material=m_chrome, segs=128, close_bottom=False))
# gold rings
for z in (0.028, 0.060, 0.250, 0.262):
    parts.append(torus("ThermosRing", 0.0645, 0.0028, (0, 0, z), m_gold, major_segs=128, minor_segs=8))
# base
parts.append(cyl("ThermosFoot", 0.062, 0.012, (0, 0, 0.006), m_dark, verts=96, bevel=0.004))
# handle (strap)
hpts = [(0.062, 0, 0.275), (0.095, 0, 0.285), (0.125, 0, 0.255), (0.130, 0, 0.190), (0.118, 0, 0.120), (0.080, 0, 0.085), (0.063, 0, 0.080)]
parts.append(curve_tube("ThermosHandle", hpts, 0.0095, m_dark, res=16, bevel_res=8))
# spout lip
parts.append(box("ThermosLip", (0.028, 0.018, 0.012), (0.040, 0, 0.322), m_chrome, bevel=0.005, segs=2))
root = join(parts, "Thermos")
setup_preview(target=(0, 0, 0.21), dist=1.25, az=28, el=16, lens=52)
render_preview(os.path.join(OUT, "preview.png"), samples=16, res=(720, 540))
print("TRIS", tri_count([root]))
remove_preview_objects()
export_glb(os.path.join(OUT, "thermos.glb"))
save_blend(os.path.join(OUT, "thermos.blend"))
