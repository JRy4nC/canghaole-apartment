import sys, os, math
sys.path.append(os.path.dirname(os.path.abspath(__file__)))
from bl_common import *

OUT = "/workspaces/codespaces-blank/highpoly/porcelain_vase"
os.makedirs(OUT, exist_ok=True)
reset()
m_porcelain = mat("Vase_Porcelain", (0.86, 0.88, 0.85), 0.12, tex="/workspaces/codespaces-blank/assets/textures/gen/porcelain_blue.png")
m_white = mat("Vase_White", (0.86, 0.88, 0.85), 0.12)
m_dark = mat("Vase_Inside", (0.05, 0.06, 0.07), 0.5)
# baluster profile: foot, belly, shoulder, neck, flared rim, inner
prof = [(0.0, 0.0), (0.050, 0.0), (0.058, 0.008), (0.060, 0.025), (0.075, 0.055), (0.105, 0.11),
        (0.115, 0.16), (0.108, 0.21), (0.085, 0.255), (0.060, 0.285), (0.046, 0.305), (0.045, 0.335),
        (0.052, 0.355), (0.062, 0.368), (0.060, 0.374), (0.052, 0.372), (0.044, 0.355), (0.040, 0.335),
        (0.040, 0.30), (0.050, 0.27), (0.070, 0.22), (0.050, 0.10), (0.0, 0.03)]
vase = lathe("VaseBody", prof, material=m_porcelain, segs=192)
# foot ring
foot = torus("VaseFoot", 0.056, 0.006, (0, 0, 0.006), m_white, major_segs=128, minor_segs=12)
root = join([vase, foot], "PorcelainVase")
setup_preview(target=(0, 0, 0.19), dist=1.15, az=28, el=16, lens=52)
render_preview(os.path.join(OUT, "preview.png"), samples=16, res=(720, 540))
print("TRIS", tri_count([root]))
remove_preview_objects()
export_glb(os.path.join(OUT, "porcelain_vase.glb"))
save_blend(os.path.join(OUT, "porcelain_vase.blend"))
