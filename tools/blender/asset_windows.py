import sys, os, math
sys.path.append(os.path.dirname(os.path.abspath(__file__)))
from bl_common import *

BASE = "/workspaces/codespaces-blank/highpoly/windows"
os.makedirs(BASE, exist_ok=True)

VARIANTS = {
    "win_sister_1.5x1.5": dict(w=1.50, h=1.50, nv=1, nh=1, board=False, frosted=False),
    "win_living_2.2x1.6": dict(w=2.20, h=1.60, nv=2, nh=1, board=False, frosted=False),
    "win_master_1.8x1.5": dict(w=1.80, h=1.50, nv=1, nh=1, board=False, frosted=False),
    "win_kitchen_1.4x1.4": dict(w=1.40, h=1.40, nv=1, nh=1, board=False, frosted=False),
    "win_study_1.2x1.4": dict(w=1.20, h=1.40, nv=1, nh=1, board=False, frosted=False),
    "win_bath_0.5x0.5": dict(w=0.50, h=0.50, nv=0, nh=0, board=False, frosted=True),
    "win_third_0.6x0.5": dict(w=0.60, h=0.50, nv=0, nh=0, board=True, frosted=False),
    "win_easthall_0.5x0.6": dict(w=0.50, h=0.60, nv=0, nh=0, board=False, frosted=False),
}

for name, cfg in VARIANTS.items():
    reset()
    m_wood = mat(name + "_Wood", (0.17, 0.055, 0.032), 0.38)
    m_glass = mat(name + "_Glass", (0.55, 0.72, 0.80), 0.08, alpha=0.22)
    m_board = mat(name + "_Board", (0.36, 0.27, 0.18), 0.85)
    m_nail = mat(name + "_Nail", (0.45, 0.44, 0.42), 0.4, metal=0.8)
    W, H = cfg["w"], cfg["h"]
    fw = 0.075 if W > 0.8 else 0.055   # frame bar width
    depth = 0.16
    parts = []
    # outer frame
    parts.append(box("FrameL", (fw, depth, H), (-W / 2 + fw / 2, 0, H / 2), m_wood, bevel=0.010, segs=3))
    parts.append(box("FrameR", (fw, depth, H), (W / 2 - fw / 2, 0, H / 2), m_wood, bevel=0.010, segs=3))
    parts.append(box("FrameB", (W - fw * 2, depth, fw), (0, 0, fw / 2), m_wood, bevel=0.010, segs=3))
    parts.append(box("FrameT", (W - fw * 2, depth, fw), (0, 0, H - fw / 2), m_wood, bevel=0.010, segs=3))
    # inner sash border
    sw = 0.035 if W > 0.8 else 0.028
    ix0, ix1 = -W / 2 + fw, W / 2 - fw
    iz0, iz1 = fw, H - fw
    parts.append(box("SashL", (sw, depth * 0.55, iz1 - iz0), (ix0 + sw / 2, -0.025, (iz0 + iz1) / 2), m_wood, bevel=0.006, segs=2))
    parts.append(box("SashR", (sw, depth * 0.55, iz1 - iz0), (ix1 - sw / 2, -0.025, (iz0 + iz1) / 2), m_wood, bevel=0.006, segs=2))
    parts.append(box("SashB", (ix1 - ix0 - sw * 2, depth * 0.55, sw), (0, -0.025, iz0 + sw / 2), m_wood, bevel=0.006, segs=2))
    parts.append(box("SashT", (ix1 - ix0 - sw * 2, depth * 0.55, sw), (0, -0.025, iz1 - sw / 2), m_wood, bevel=0.006, segs=2))
    # mullions
    nv, nh = cfg["nv"], cfg["nh"]
    for i in range(1, nv + 1):
        mx = ix0 + (ix1 - ix0) * i / (nv + 1)
        parts.append(box("MullionV", (0.040, depth * 0.5, iz1 - iz0 - sw * 2), (mx, -0.025, (iz0 + iz1) / 2), m_wood, bevel=0.006, segs=2))
    for j in range(1, nh + 1):
        mz = iz0 + (iz1 - iz0) * j / (nh + 1)
        parts.append(box("MullionH", (ix1 - ix0 - sw * 2, depth * 0.5, 0.040), (0, -0.025, mz), m_wood, bevel=0.006, segs=2))
    # glass or boards
    if cfg["board"]:
        for k in range(3):
            zc = iz0 + (iz1 - iz0) * (k + 0.5) / 3.0
            parts.append(box("Board", (ix1 - ix0 - 0.02, 0.022, (iz1 - iz0) / 3.0 + 0.02), (0, -0.01 + 0.012 * (k % 2), zc), m_board, bevel=0.005, segs=2, rot=(0, 0, (-1) ** k * 1.5)))
        for (nx, nz) in [(-W / 2 + 0.11, H - 0.10), (W / 2 - 0.11, H - 0.10), (-W / 2 + 0.11, 0.10), (W / 2 - 0.11, 0.10)]:
            parts.append(cyl("Nail", 0.009, 0.02, (nx, -0.04, nz), m_nail, verts=16, rot=(90, 0, 0)))
    else:
        g = box("Glass", (W - fw * 2 - 0.01, 0.012, H - fw * 2 - 0.01), (0, 0.015, H / 2), m_glass, bevel=0.0, segs=1)
        parts.append(g)
    # interior sill (protrudes toward -Y / room)
    parts.append(box("Sill", (W + 0.16, 0.24, 0.045), (0, -0.085, -0.0225), m_wood, bevel=0.010, segs=3))
    root = join(parts, name)
    # save without preview for speed
    export_glb(os.path.join(BASE, name + ".glb"))
    save_blend(os.path.join(BASE, name + ".blend"))
    print(name, "TRIS", tri_count([root]))
