import sys, os, math
sys.path.append(os.path.dirname(os.path.abspath(__file__)))
from bl_common import *

OUT = "/workspaces/codespaces-blank/highpoly/enamel_mug"
os.makedirs(OUT, exist_ok=True)
reset()
m_enamel = mat("Mug_Enamel", (0.88, 0.86, 0.79), 0.22)
m_blue = mat("Mug_BlueRim", (0.06, 0.14, 0.36), 0.22)
m_chip = mat("Mug_Chip", (0.045, 0.04, 0.036), 0.6)
parts = []
# double-walled lathe profile (outside up, rim, inside down)
prof = [(0.0, 0.0), (0.038, 0.0), (0.043, 0.004), (0.045, 0.02), (0.047, 0.06), (0.048, 0.085),
        (0.050, 0.092), (0.051, 0.095), (0.049, 0.097), (0.0465, 0.095), (0.0455, 0.085),
        (0.0445, 0.06), (0.0425, 0.02), (0.038, 0.008), (0.0, 0.007)]
parts.append(lathe("MugBody", prof, material=m_enamel, segs=160, close_bottom=False))
parts.append(torus("MugRim", 0.0485, 0.0032, (0, 0, 0.095), m_blue, major_segs=128, minor_segs=12))
# strap handle
hpts = [(0.047, 0, 0.082), (0.068, 0, 0.087), (0.083, 0, 0.074), (0.086, 0, 0.052), (0.077, 0, 0.032), (0.046, 0, 0.024)]
parts.append(curve_tube("MugHandle", hpts, 0.0062, m_enamel, res=16, bevel_res=8))
# chipped enamel spots (dark)
for (cx, cy, cz, sx, sy, sz, rx, ry, rz) in [
    (0.050, 0.008, 0.093, 0.006, 0.009, 0.002, 20, 0, 15),
    (0.036, -0.032, 0.050, 0.005, 0.008, 0.002, 10, 40, -20),
    (0.030, 0.038, 0.022, 0.007, 0.005, 0.002, -30, 20, 30),
]:
    parts.append(sphere("MugChip", 1.0, (cx, cy, cz), m_chip, segs=16, rings=8, scale=(sx, sy, sz)))
root = join(parts, "EnamelMug")
setup_preview(target=(0, 0, 0.052), dist=0.55, az=30, el=22, lens=55)
render_preview(os.path.join(OUT, "preview.png"), samples=16, res=(720, 540))
print("TRIS", tri_count([root]))
remove_preview_objects()
export_glb(os.path.join(OUT, "enamel_mug.glb"))
save_blend(os.path.join(OUT, "enamel_mug.blend"))
