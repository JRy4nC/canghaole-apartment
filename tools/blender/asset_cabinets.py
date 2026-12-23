import sys, os, math
sys.path.append(os.path.dirname(os.path.abspath(__file__)))
from bl_common import *

BASE = "/workspaces/codespaces-blank/highpoly"


def make_cabinet(kind):
    reset()
    m_wood = mat(kind + "_Wood", (0.19, 0.055, 0.032), 0.30)
    m_wood2 = mat(kind + "_WoodDark", (0.13, 0.036, 0.022), 0.36)
    m_brass = mat(kind + "_Brass", (0.62, 0.46, 0.2), 0.26, metal=0.92)
    m_dark = mat(kind + "_Dark", (0.02, 0.018, 0.015), 0.6)
    parts = []

    if kind == "tv_cabinet":
        W, D, H = 2.20, 0.55, 0.58
        leg_h = 0.10
        parts.append(box("Top", (W + 0.08, D + 0.06, 0.045), (0, 0, leg_h + H - 0.022), m_wood, bevel=0.016, segs=3))
        parts.append(box("Body", (W, D, H - 0.05), (0, 0, leg_h + (H - 0.05) / 2), m_wood2, bevel=0.02, segs=3))
        # doors left/right, open shelf center
        for sx in (-1, 1):
            cx = sx * 0.70
            parts.append(box("Door", (0.64, 0.035, 0.42), (cx, -D / 2 - 0.005, leg_h + 0.255), m_wood, bevel=0.012, segs=3))
            for bx in (cx - 0.24, cx + 0.24):
                parts.append(box("DoorMoldV", (0.045, 0.020, 0.34), (bx, -D / 2 - 0.025, leg_h + 0.255), m_wood2, bevel=0.008, segs=2))
            for bz in (leg_h + 0.255 - 0.17, leg_h + 0.255 + 0.17):
                parts.append(box("DoorMoldH", (0.52, 0.020, 0.045), (cx, -D / 2 - 0.025, bz), m_wood2, bevel=0.008, segs=2))
            parts.append(box("DoorInset", (0.44, 0.012, 0.29), (cx, -D / 2 - 0.022, leg_h + 0.255), m_wood2, bevel=0.010, segs=2))
            # handle
            hx = cx + (-0.24 if sx > 0 else 0.24)
            parts.append(cyl("HandleBase", 0.015, 0.022, (hx, -D / 2 - 0.04, leg_h + 0.28), m_brass, verts=24, rot=(90, 0, 0)))
            parts.append(curve_tube("Handle", [(hx, -D / 2 - 0.05, leg_h + 0.28), (hx, -D / 2 - 0.085, leg_h + 0.28), (hx, -D / 2 - 0.085, leg_h + 0.18), (hx, -D / 2 - 0.05, leg_h + 0.18)], 0.007, m_brass, res=12, bevel_res=6))
        # center open shelf compartment
        parts.append(box("ShelfTop", (0.70, D - 0.05, 0.03), (0, 0, leg_h + 0.335), m_wood, bevel=0.008, segs=2))
        parts.append(box("ShelfMid", (0.70, D - 0.05, 0.03), (0, 0, leg_h + 0.13), m_wood, bevel=0.008, segs=2))
        parts.append(box("ShelfBack", (0.70, 0.025, 0.44), (0, D / 2 - 0.02, leg_h + 0.26), m_wood2, bevel=0.008, segs=2))
        # legs
        for x in (-W / 2 + 0.08, W / 2 - 0.08):
            for y in (-D / 2 + 0.07, D / 2 - 0.07):
                parts.append(box("Leg", (0.075, 0.075, leg_h + 0.02), (x, y, (leg_h + 0.02) / 2), m_wood2, bevel=0.016, segs=3))
        name = "TVCabinet"
    elif kind == "sideboard":
        W, D, H = 1.26, 0.48, 0.86
        leg_h = 0.12
        parts.append(box("Top", (W + 0.06, D + 0.05, 0.04), (0, 0, leg_h + H - 0.02), m_wood, bevel=0.014, segs=3))
        parts.append(box("Body", (W, D, H - 0.045), (0, 0, leg_h + (H - 0.045) / 2), m_wood2, bevel=0.018, segs=3))
        # top drawers (2)
        for sx in (-1, 1):
            cx = sx * 0.305
            parts.append(box("Drawer", (0.57, 0.032, 0.17), (cx, -D / 2 - 0.004, leg_h + H - 0.14), m_wood, bevel=0.012, segs=3))
            parts.append(box("DrawerInset", (0.45, 0.012, 0.10), (cx, -D / 2 - 0.02, leg_h + H - 0.14), m_wood2, bevel=0.010, segs=2))
            parts.append(curve_tube("DrawerPull", [(cx - 0.07, -D / 2 - 0.02, leg_h + H - 0.14), (cx - 0.06, -D / 2 - 0.06, leg_h + H - 0.14), (cx + 0.06, -D / 2 - 0.06, leg_h + H - 0.14), (cx + 0.07, -D / 2 - 0.02, leg_h + H - 0.14)], 0.007, m_brass, res=12, bevel_res=6))
        # doors (2) lower
        for sx in (-1, 1):
            cx = sx * 0.305
            parts.append(box("Door", (0.58, 0.032, 0.47), (cx, -D / 2 - 0.004, leg_h + 0.26), m_wood, bevel=0.012, segs=3))
            parts.append(box("DoorInset", (0.44, 0.012, 0.35), (cx, -D / 2 - 0.02, leg_h + 0.26), m_wood2, bevel=0.010, segs=2))
            for bx in (cx - 0.22, cx + 0.22):
                parts.append(box("DoorMoldV", (0.04, 0.018, 0.41), (bx, -D / 2 - 0.022, leg_h + 0.26), m_wood2, bevel=0.007, segs=2))
            for bz in (leg_h + 0.26 - 0.205, leg_h + 0.26 + 0.205):
                parts.append(box("DoorMoldH", (0.48, 0.018, 0.04), (cx, -D / 2 - 0.022, bz), m_wood2, bevel=0.007, segs=2))
            hx = cx + (-0.22 if sx > 0 else 0.22)
            parts.append(cyl("HandleBase", 0.014, 0.020, (hx, -D / 2 - 0.038, leg_h + 0.34), m_brass, verts=24, rot=(90, 0, 0)))
            parts.append(curve_tube("Handle", [(hx, -D / 2 - 0.045, leg_h + 0.34), (hx, -D / 2 - 0.08, leg_h + 0.34), (hx, -D / 2 - 0.08, leg_h + 0.25), (hx, -D / 2 - 0.045, leg_h + 0.25)], 0.007, m_brass, res=12, bevel_res=6))
        for x in (-W / 2 + 0.07, W / 2 - 0.07):
            for y in (-D / 2 + 0.06, D / 2 - 0.06):
                parts.append(box("Leg", (0.07, 0.07, leg_h + 0.02), (x, y, (leg_h + 0.02) / 2), m_wood2, bevel=0.014, segs=3))
        name = "Sideboard"
    else:
        W, D, H = 1.20, 0.38, 0.86
        leg_h = 0.10
        parts.append(box("Top", (W + 0.05, D + 0.04, 0.035), (0, 0, leg_h + H - 0.0175), m_wood, bevel=0.012, segs=3))
        parts.append(box("Body", (W, D, H - 0.04), (0, 0, leg_h + (H - 0.04) / 2), m_wood2, bevel=0.016, segs=3))
        for sx in (-1, 0, 1):
            cx = sx * 0.39
            parts.append(box("Door", (0.375, 0.03, 0.64), (cx, -D / 2 - 0.004, leg_h + 0.36), m_wood, bevel=0.012, segs=3))
            parts.append(box("DoorInset", (0.29, 0.012, 0.52), (cx, -D / 2 - 0.02, leg_h + 0.36), m_wood2, bevel=0.010, segs=2))
            # slatted vent top
            for i in range(4):
                parts.append(box("Vent", (0.24, 0.014, 0.012), (cx, -D / 2 - 0.024, leg_h + 0.56 + i * 0.028), m_dark, bevel=0.003, segs=1))
            hx = cx + (0.12 if sx <= 0 else -0.12)
            parts.append(sphere("Knob", 0.016, (hx, -D / 2 - 0.035, leg_h + 0.34), m_brass, segs=24, rings=12))
        for x in (-W / 2 + 0.07, W / 2 - 0.07):
            for y in (-D / 2 + 0.055, D / 2 - 0.055):
                parts.append(box("Leg", (0.065, 0.065, leg_h + 0.02), (x, y, (leg_h + 0.02) / 2), m_wood2, bevel=0.014, segs=3))
        name = "ShoeCabinet"

    root = join(parts, name)
    out = os.path.join(BASE, kind)
    os.makedirs(out, exist_ok=True)
    setup_preview(target=(0, 0, (H + leg_h) * 0.48), dist=3.4 if kind == "tv_cabinet" else 2.4, az=30, el=16, lens=50)
    render_preview(os.path.join(out, "preview.png"), samples=16, res=(720, 540))
    print(kind, "TRIS", tri_count([root]))
    remove_preview_objects()
    export_glb(os.path.join(out, kind + ".glb"))
    save_blend(os.path.join(out, kind + ".blend"))


for k in ("tv_cabinet", "sideboard", "shoe_cabinet"):
    make_cabinet(k)
