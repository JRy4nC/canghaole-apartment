import sys, os, math
sys.path.append(os.path.dirname(os.path.abspath(__file__)))
from bl_common import *

OUT = "/workspaces/codespaces-blank/highpoly/curtain"
os.makedirs(OUT, exist_ok=True)
reset()
m_fab = mat("Curtain_Fabric", (0.70, 0.63, 0.50), 0.85)
m_fab2 = mat("Curtain_FabricBack", (0.64, 0.57, 0.45), 0.88)
# gathered curtain panel: width 1.05 m at bottom, 0.62 m at top, height 2.45 m, with vertical folds
W, H = 1.05, 2.45
nx, nz = 72, 24
verts = []
for j in range(nz + 1):
    t = j / nz  # 0 bottom -> 1 top
    z = t * H
    w = W * (1.0 - 0.38 * t)
    # fold amplitude grows toward bottom, folds fixed count
    amp = 0.045 * (1.0 - 0.45 * t)
    for i in range(nx + 1):
        u = i / nx
        x = (u - 0.5) * w
        fold = math.sin(u * math.pi * 2 * 7.0 + 0.5) * amp + math.sin(u * math.pi * 2 * 3.0 + 1.7) * amp * 0.45
        y = fold - 0.02 * (1.0 - t)
        verts.append((x, y, z))
faces = []
for j in range(nz):
    for i in range(nx):
        a = j * (nx + 1) + i
        faces.append((a, a + 1, a + nx + 2, a + nx + 1))
me = bpy.data.meshes.new("CurtainPanel")
me.from_pydata(verts, [], faces)
me.update()
ob = bpy.data.objects.new("CurtainPanel", me)
link(ob)
ob.data.materials.append(m_fab)
for p in ob.data.polygons:
    p.use_smooth = True
sol = ob.modifiers.new("Solidify", 'SOLIDIFY')
sol.thickness = 0.006
sol.offset = 0.0
# subtle subdivision
sub = ob.modifiers.new("Subsurf", 'SUBSURF')
sub.levels = 1
sub.render_levels = 1
# top header pleat gather
root = ob
setup_preview(target=(0, 0, 1.25), dist=4.8, az=20, el=8, lens=50)
render_preview(os.path.join(OUT, "preview.png"), samples=16, res=(540, 720))
print("TRIS", tri_count([root]))
remove_preview_objects()
export_glb(os.path.join(OUT, "curtain_panel.glb"))
save_blend(os.path.join(OUT, "curtain_panel.blend"))
