import sys, os, math, random
sys.path.append(os.path.dirname(os.path.abspath(__file__)))
from bl_common import *

random.seed(5)
BASE = "/workspaces/codespaces-blank/highpoly"


def make_bed(kind, W, L, head_h, nx=24, ny=26):
    out = os.path.join(BASE, kind)
    os.makedirs(out, exist_ok=True)
    reset()
    m_wood = mat(kind + "_Wood", (0.18, 0.06, 0.035), 0.5)
    m_matt = mat(kind + "_Mattress", (0.78, 0.78, 0.76), 0.9)
    m_sheet = mat(kind + "_Sheet", (0.82, 0.80, 0.74), 0.9)
    m_blanket = mat(kind + "_Blanket", (0.35, 0.08, 0.08), 0.9)
    m_pillow = mat(kind + "_Pillow", (0.84, 0.82, 0.76), 0.9)
    parts = []
    # legs
    for sx in (-1, 1):
        for sy in (-1, 1):
            parts.append(box("Leg", (0.085, 0.085, 0.22), (sx * (W / 2 - 0.07), sy * (L / 2 - 0.09), 0.11), m_wood, bevel=0.014, segs=3))
    # side rails + foot rail
    for sx in (-1, 1):
        parts.append(box("SideRail", (0.055, L - 0.12, 0.22), (sx * (W / 2 - 0.028), 0, 0.30), m_wood, bevel=0.014, segs=3))
    parts.append(box("FootBoard", (W, 0.065, 0.34), (0, -L / 2 + 0.04, 0.37), m_wood, bevel=0.020, segs=3))
    parts.append(box("FootBoardTop", (W + 0.04, 0.085, 0.055), (0, -L / 2 + 0.04, 0.55), m_wood, bevel=0.020, segs=3))
    # headboard: panel + frame + top rail
    parts.append(box("HeadPanel", (W - 0.10, 0.055, head_h - 0.14), (0, L / 2 - 0.035, 0.22 + (head_h - 0.14) / 2), m_wood, bevel=0.020, segs=3))
    for sx in (-1, 1):
        parts.append(box("HeadPost", (0.085, 0.095, head_h), (sx * (W / 2 - 0.0425), L / 2 - 0.045, head_h / 2), m_wood, bevel=0.016, segs=3))
    parts.append(box("HeadTopRail", (W + 0.02, 0.10, 0.09), (0, L / 2 - 0.045, head_h), m_wood, bevel=0.028, segs=4))
    parts.append(cyl("HeadRailRoll", 0.048, W + 0.02, (0, L / 2 - 0.045, head_h + 0.045), m_wood, rot=(0, 90, 0), verts=48, bevel=0.012, segs=3))
    # inner raised panels on headboard front (-Y)
    for (sx, sw) in [(-1, W / 2 - 0.18), (1, W / 2 - 0.18)] if W > 1.3 else [(0, W - 0.36)]:
        parts.append(box("HeadInset", (sw, 0.022, head_h - 0.42), (sx * (W / 4 - 0.04) if W > 1.3 else 0, L / 2 - 0.075, head_h * 0.52), m_wood, bevel=0.014, segs=3))
    # mattress
    parts.append(box("Mattress", (W - 0.13, L - 0.16, 0.20), (0, -0.01, 0.51), m_matt, bevel=0.06, segs=5, subdiv=1))
    # fitted sheet / top sheet band near head
    parts.append(box("Sheet", (W - 0.115, L * 0.46, 0.045), (0, L * 0.245, 0.625), m_sheet, bevel=0.03, segs=4, subdiv=1))
    # pillows
    if W > 1.3:
        for sx in (-1, 1):
            p = box("Pillow", (0.64, 0.38, 0.16), (sx * (W * 0.24), L / 2 - 0.33, 0.70), m_pillow, bevel=0.075, segs=5, subdiv=1)
            p.rotation_euler = Euler((math.radians(-7), 0, math.radians(sx * 3)), 'XYZ')
            parts.append(p)
    else:
        p = box("Pillow", (W - 0.34, 0.36, 0.16), (0, L / 2 - 0.33, 0.70), m_pillow, bevel=0.075, segs=5, subdiv=1)
        p.rotation_euler = Euler((math.radians(-7), 0, 0), 'XYZ')
        parts.append(p)

    # duvet / blanket: draped cloth mesh from foot to ~62% up the bed, with folds and side drape
    y0 = -L / 2 + 0.075
    y1 = L * 0.10
    Wb = W - 0.035
    verts = []
    for iy in range(ny + 1):
        v = iy / ny
        y = y0 + (y1 - y0) * v
        for ix in range(nx + 1):
            u = ix / nx
            x = (u - 0.5) * Wb
            edge = max(0.0, (abs(x) - (Wb / 2 - 0.10)) / 0.10)  # 0 top -> 1 at outer edge
            # wavy folds on top
            fold = 0.018 * math.sin(u * math.pi * 2 * 3.0 + 0.5) + 0.010 * math.sin(v * math.pi * 2 * 2.3 + 1.2) \
                   + 0.006 * math.sin((u + v) * math.pi * 2 * 5.0)
            z = 0.665 + fold
            # top edge rolled fold (toward head)
            z += 0.045 * math.exp(-((v - 0.94) / 0.055) ** 2)
            # drape down the sides
            if edge > 0:
                z = z - edge * edge * 0.34
                x = x + (-1 if x < 0 else 1) * edge * 0.035
            verts.append((x, y, z))
    faces = []
    for iy in range(ny):
        for ix in range(nx):
            a = iy * (nx + 1) + ix
            faces.append((a, a + 1, a + nx + 2, a + nx + 1))
    me = bpy.data.meshes.new("Duvet")
    me.from_pydata(verts, [], faces)
    me.update()
    duv = bpy.data.objects.new("Duvet", me)
    link(duv)
    duv.data.materials.append(m_blanket)
    for p in duv.data.polygons:
        p.use_smooth = True
    sol = duv.modifiers.new("Solidify", 'SOLIDIFY')
    sol.thickness = 0.035
    sol.offset = 0.0
    sub = duv.modifiers.new("Subsurf", 'SUBSURF')
    sub.levels = 1
    sub.render_levels = 1
    parts.append(duv)

    root = join(parts, kind)
    setup_preview(target=(0, 0, 0.55), dist=4.6 if W > 1.3 else 4.0, az=34 if W > 1.3 else 42, el=18, lens=48)
    render_preview(os.path.join(out, "preview.png"), samples=16, res=(720, 540))
    print(kind, "TRIS", tri_count([root]))
    remove_preview_objects()
    export_glb(os.path.join(out, kind + ".glb"))
    save_blend(os.path.join(out, kind + ".blend"))


make_bed("bed_single", 1.08, 2.02, 0.95, nx=20, ny=22)
make_bed("bed_double", 1.55, 2.08, 1.05, nx=26, ny=26)
