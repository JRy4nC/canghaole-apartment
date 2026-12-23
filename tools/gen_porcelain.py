"""Generate blue-and-white porcelain pattern (cobalt floral scroll) for the vase lathe UV."""
from PIL import Image, ImageDraw, ImageFilter
import random, math, os
random.seed(7)
W, H = 1024, 512
img = Image.new("RGB", (W, H), (238, 240, 236))
d = ImageDraw.Draw(img)
BLUE = (28, 58, 128)
MID = (52, 88, 160)
LIGHT = (120, 148, 196)

# subtle glaze variation
for _ in range(180):
    x = random.randint(0, W); y = random.randint(0, H)
    r = random.randint(20, 90)
    d.ellipse([x-r, y-r, x+r, y+r], fill=(232+random.randint(0,8), 236+random.randint(0,8), 232+random.randint(0,8)))

# horizontal bands (rim and base)
for y, wdt in [(22, 6), (36, 3), (H-22, 6), (H-36, 3)]:
    d.rectangle([0, y-wdt//2, W, y+wdt//2], fill=BLUE)

# scrolling vines with peony-like flowers
def flower(cx, cy, s, col=BLUE):
    for k in range(8):
        a = k * math.pi / 4 + 0.2
        px = cx + math.cos(a) * s * 0.62
        py = cy + math.sin(a) * s * 0.62
        d.ellipse([px-s*0.42, py-s*0.42, px+s*0.42, py+s*0.42], outline=col, width=max(2, int(s*0.12)))
    d.ellipse([cx-s*0.34, cy-s*0.34, cx+s*0.34, cy+s*0.34], fill=col)
    d.ellipse([cx-s*0.16, cy-s*0.16, cx+s*0.16, cy+s*0.16], fill=(238,240,236))

def leaf(cx, cy, s, ang):
    pts = []
    for t in range(0, 361, 30):
        a = math.radians(t)
        r = s * (0.55 * math.sin(a) if t <= 180 else 0.0)
        lx = math.cos(a) * s * 0.8
        ly = math.sin(a) * s * 0.45
        pts.append((cx + lx*math.cos(ang) - ly*math.sin(ang), cy + lx*math.sin(ang) + ly*math.cos(ang)))
    d.polygon(pts, fill=MID)

for i in range(7):
    cx = 70 + i * 146
    cy = H * 0.50 + math.sin(i * 1.7) * 46
    # vine
    pts = [(cx - 120 + t * 4, H*0.5 + math.sin((t/240.0 + i) * math.pi * 2) * 70) for t in range(0, 61)]
    d.line(pts, fill=BLUE, width=7)
    flower(cx, cy, 62)
    for a in range(0, 360, 60):
        ang = math.radians(a + i * 23)
        leaf(cx + math.cos(ang) * 105, cy + math.sin(ang) * 80, 36, ang)
    # small buds
    for a in (0.6, 2.8, 4.4):
        bx = cx + math.cos(a + i) * 125; by = cy + math.sin(a + i) * 92
        d.ellipse([bx-12, by-12, bx+12, by+12], fill=LIGHT, outline=BLUE, width=3)

# upper/lower small repeating motif
for i in range(24):
    x = i * (W / 24) + 18
    for y in (78, H - 78):
        d.arc([x-14, y-10, x+14, y+10], 0, 300, fill=BLUE, width=4)

img = img.filter(ImageFilter.GaussianBlur(0.6))
out = "/workspaces/codespaces-blank/assets/textures/gen/porcelain_blue.png"
os.makedirs(os.path.dirname(out), exist_ok=True)
img.save(out)
print("saved", out, img.size)
