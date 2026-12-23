"""Generate 2D art assets (90s Chinese apartment props) with PIL — no old project textures."""
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import numpy as np, random, math, os, datetime

OUT = "/workspaces/codespaces-blank/assets/textures/gen"
os.makedirs(OUT, exist_ok=True)
F_BRUSH = "/workspaces/codespaces-blank/assets/fonts/MaShanZheng-Regular.ttf"
F_HEI = "/workspaces/codespaces-blank/assets/fonts/WenQuanYiZenHei.ttc"
random.seed(1996)
np.random.seed(1996)


def font(path, size):
    try:
        return ImageFont.truetype(path, size)
    except Exception:
        return ImageFont.load_default()


def grain(img, amount=10, mono=True):
    a = np.array(img).astype(np.int16)
    n = np.random.normal(0, amount, a.shape[:2])
    if mono:
        n = n[..., None]
    else:
        n = np.random.normal(0, amount, a.shape)
    a = np.clip(a + n, 0, 255).astype(np.uint8)
    return Image.fromarray(a)


def vignette(img, strength=0.55):
    w, h = img.size
    y, x = np.ogrid[:h, :w]
    cx, cy = w / 2, h / 2
    r = np.sqrt(((x - cx) / cx) ** 2 + ((y - cy) / cy) ** 2)
    v = np.clip(1 - strength * np.clip(r - 0.35, 0, 2) ** 1.4, 0.25, 1.0)[..., None]
    a = np.array(img).astype(np.float32) * v
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))


def aged(img, sepia=0.0, blur=0.4, noise=7, vig=0.5):
    if sepia > 0:
        a = np.array(img).astype(np.float32)
        r, g, b = a[..., 0], a[..., 1], a[..., 2]
        sr = 0.393 * r + 0.769 * g + 0.189 * b
        sg = 0.349 * r + 0.686 * g + 0.168 * b
        sb = 0.272 * r + 0.534 * g + 0.131 * b
        s = np.stack([sr, sg, sb], -1)
        a = a * (1 - sepia) + s * sepia
        img = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))
    img = img.filter(ImageFilter.GaussianBlur(blur))
    img = grain(img, noise)
    img = vignette(img, vig)
    return img


def paper_bg(w, h, color=(226, 210, 176)):
    img = Image.new("RGB", (w, h), color)
    d = ImageDraw.Draw(img)
    for _ in range(w * h // 180):
        x = random.randint(0, w); y = random.randint(0, h)
        c = random.randint(-18, 12)
        d.point((x, y), fill=(max(0, min(255, color[0] + c)), max(0, min(255, color[1] + c)), max(0, min(255, color[2] + c))))
    return img


# ── 1. family photo ──────────────────────────────────────────
def family_photo():
    W, H = 1100, 820
    img = Image.new("RGB", (W, H), (120, 104, 84))
    d = ImageDraw.Draw(img)
    # living room wall / floor / window hints
    d.rectangle([0, 0, W, 560], fill=(138, 120, 96))
    d.rectangle([0, 560, W, H], fill=(96, 76, 56))
    d.rectangle([60, 80, 330, 420], fill=(170, 160, 140))
    d.rectangle([70, 90, 320, 410], fill=(92, 104, 110))
    for x in (150, 235):
        d.rectangle([x, 90, x + 8, 410], fill=(60, 52, 42))
    d.rectangle([70, 250, 320, 258], fill=(60, 52, 42))
    # framed picture on wall
    d.rectangle([760, 130, 990, 290], fill=(64, 46, 32), outline=(50, 34, 22), width=6)
    d.rectangle([780, 150, 970, 270], fill=(150, 135, 105))
    # floor shadow
    d.ellipse([160, 690, 960, 790], fill=(78, 60, 44))

    def person(cx, top, bw, bh, head_r, coat, hair, face=(205, 170, 135), child=False):
        # body
        d.rounded_rectangle([cx - bw / 2, top, cx + bw / 2, top + bh], radius=bw * 0.28, fill=coat)
        # neck
        d.rectangle([cx - head_r * 0.35, top - head_r * 0.35, cx + head_r * 0.35, top + 8], fill=face)
        # head
        d.ellipse([cx - head_r, top - head_r * 2.0, cx + head_r, top], fill=face)
        # hair
        d.pieslice([cx - head_r * 1.08, top - head_r * 2.15, cx + head_r * 1.08, top - head_r * 0.35], 180, 360, fill=hair)
        if not child:
            d.ellipse([cx - head_r * 1.05, top - head_r * 1.75, cx - head_r * 0.45, top - head_r * 0.85], fill=hair)
            d.ellipse([cx + head_r * 0.45, top - head_r * 1.75, cx + head_r * 1.05, top - head_r * 0.85], fill=hair)
        # eyes / mouth
        ey = top - head_r * 1.12
        d.ellipse([cx - head_r * 0.45, ey, cx - head_r * 0.25, ey + head_r * 0.13], fill=(40, 30, 25))
        d.ellipse([cx + head_r * 0.25, ey, cx + head_r * 0.45, ey + head_r * 0.13], fill=(40, 30, 25))
        d.arc([cx - head_r * 0.28, top - head_r * 0.62, cx + head_r * 0.28, top - head_r * 0.38], 15, 165, fill=(120, 65, 55), width=max(2, int(head_r * 0.08)))
        # collar
        d.polygon([(cx - head_r * 0.55, top + 4), (cx, top + head_r * 0.5), (cx + head_r * 0.55, top + 4)], fill=(225, 215, 195))

    # father (left back), mother (right back), boy (left front), girl (right front, red jacket, rabbit)
    person(390, 400, 210, 300, 58, (52, 52, 58), (30, 26, 22))
    person(710, 410, 200, 290, 55, (92, 74, 86), (34, 26, 22))
    person(505, 470, 170, 250, 52, (70, 82, 96), (28, 24, 20))
    person(820, 500, 140, 220, 46, (156, 48, 44), (30, 24, 20), child=True)
    # girl long hair + rabbit plush
    d.ellipse([765, 432, 790, 520], fill=(30, 24, 20)); d.ellipse([850, 432, 875, 520], fill=(30, 24, 20))
    # rabbit plush in girl's arms
    d.ellipse([840, 590, 930, 690], fill=(228, 220, 204))
    d.ellipse([852, 540, 884, 608], fill=(228, 220, 204)); d.ellipse([888, 540, 920, 608], fill=(228, 220, 204))
    d.ellipse([862, 600, 874, 612], fill=(60, 45, 40)); d.ellipse([896, 600, 908, 612], fill=(60, 45, 40))
    d.ellipse([884, 620, 900, 632], fill=(170, 110, 110))
    # boy's hand on knees, looking slightly away
    img = aged(img, sepia=0.55, blur=0.7, noise=9, vig=0.62)
    # scratches / creases
    d = ImageDraw.Draw(img)
    for _ in range(18):
        x0 = random.randint(0, W); y0 = random.randint(0, H)
        d.line([x0, y0, x0 + random.randint(-90, 90), y0 + random.randint(-40, 40)], fill=(190, 178, 150), width=1)
    d.line([0, 612, W, 604], fill=(182, 168, 140), width=2)
    img.save(os.path.join(OUT, "family_photo.png"))


# ── 2. 福字 scroll ───────────────────────────────────────────
def fu_scroll():
    W, H = 512, 960
    img = paper_bg(W, H, (146, 38, 30))
    d = ImageDraw.Draw(img)
    # border pattern
    d.rectangle([18, 18, W - 18, H - 18], outline=(196, 160, 82), width=5)
    d.rectangle([30, 30, W - 30, H - 30], outline=(110, 24, 20), width=3)
    # aged patches
    for _ in range(30):
        x = random.randint(0, W); y = random.randint(0, H); r = random.randint(12, 60)
        d.ellipse([x - r, y - r, x + r, y + r], fill=(156 + random.randint(-10, 10), 44 + random.randint(-6, 8), 34))
    f = font(F_BRUSH, 380)
    d.text((W // 2, 400), "福", font=f, fill=(24, 20, 18), anchor="mm")
    f2 = font(F_BRUSH, 44)
    d.text((W - 70, 730), "岁岁平安", font=f2, fill=(30, 24, 20), anchor="mm")
    d.rectangle([W - 108, 770, W - 62, 816], fill=(170, 40, 30), outline=(30, 24, 20), width=2)
    img = aged(img, sepia=0.1, blur=0.3, noise=8, vig=0.45)
    img.save(os.path.join(OUT, "fu_poster.png"))


# ── 3. 囍 diamond ────────────────────────────────────────────
def xi_diamond():
    W = 512
    img = paper_bg(W, W, (142, 36, 28))
    d = ImageDraw.Draw(img)
    d.rectangle([26, 26, W - 26, W - 26], outline=(188, 150, 76), width=5)
    f = font(F_BRUSH, 320)
    d.text((W // 2, W // 2 - 10), "囍", font=f, fill=(24, 20, 18), anchor="mm")
    img = aged(img, sepia=0.1, blur=0.3, noise=8, vig=0.45)
    img.save(os.path.join(OUT, "xi_diamond.png"))


# ── 4. 1996 calendar ─────────────────────────────────────────
def calendar_1996():
    W, H = 620, 900
    img = paper_bg(W, H, (228, 214, 182))
    d = ImageDraw.Draw(img)
    # top art: 90s landscape painting (mountains, lake, pavilion, autumn trees)
    sky = Image.new("RGB", (W, 360), (196, 176, 140))
    sd = ImageDraw.Draw(sky)
    for y in range(360):
        t = y / 360
        sd.line([(0, y), (W, y)], fill=(int(202 - 30 * t), int(184 - 26 * t), int(148 - 30 * t)))
    sd.ellipse([430, 50, 520, 140], fill=(226, 196, 140))
    sd.polygon([(0, 230), (120, 120), (230, 210), (340, 100), (470, 220), (620, 150), (620, 360), (0, 360)], fill=(96, 104, 106))
    sd.polygon([(0, 270), (160, 190), (300, 260), (450, 180), (620, 250), (620, 360), (0, 360)], fill=(70, 84, 88))
    sd.rectangle([0, 300, W, 360], fill=(128, 142, 138))
    # lake reflections
    for i in range(20):
        y = 310 + i * 2
        sd.line([(random.randint(0, 150), y), (random.randint(450, 620), y)], fill=(150 + random.randint(-12, 12), 160, 152), width=1)
    # pavilion
    sd.polygon([(210, 250), (250, 220), (290, 250)], fill=(90, 52, 40))
    sd.rectangle([222, 250, 278, 292], fill=(120, 78, 58))
    # autumn trees
    for tx, col in [(60, (150, 86, 44)), (120, (166, 100, 46)), (540, (140, 80, 44))]:
        sd.rectangle([tx - 4, 250, tx + 4, 320], fill=(72, 52, 36))
        sd.ellipse([tx - 34, 190, tx + 34, 268], fill=col)
    sky = aged(sky, sepia=0.15, blur=0.6, noise=6, vig=0.25)
    img.paste(sky, (0, 0))
    # month header
    d = ImageDraw.Draw(img)
    d.rectangle([0, 360, W, 420], fill=(168, 48, 38))
    f_month = font(F_HEI, 40)
    d.text((W // 2, 390), "1996 年 9 月", font=f_month, fill=(238, 224, 190), anchor="mm")
    # weekday header (1996-09-01 = Sunday)
    wd = ["日", "一", "二", "三", "四", "五", "六"]
    f_small = font(F_HEI, 22)
    f_num = font(F_HEI, 28)
    x0, y0 = 36, 444
    cw, ch = (W - 72) / 7, 62
    for i, w in enumerate(wd):
        d.text((x0 + i * cw + cw / 2, y0), w, font=f_small, fill=(120, 44, 36), anchor="mm")
    d.line([x0, y0 + 22, W - 36, y0 + 22], fill=(120, 90, 66), width=2)
    # September 1996 starts on Sunday (index 0)
    first = datetime.date(1996, 9, 1).weekday()
    first_col = (first + 1) % 7  # Sunday=0
    day = 1
    rows = 6
    for r in range(rows):
        for c in range(7):
            if r == 0 and c < first_col:
                continue
            if day > 30:
                break
            cx = x0 + c * cw + cw / 2
            cy = y0 + 52 + r * ch
            # lunar-ish small text (fake tiny chars)
            d.text((cx, cy - 20), str(day), font=f_num, fill=(58, 42, 32), anchor="mm")
            tiny = random.choice(["初二", "初五", "初九", "十二", "十五", "十八", "廿一", "廿四", "廿七", "三十"])
            d.text((cx, cy + 12), tiny, font=font(F_HEI, 13), fill=(130, 100, 76), anchor="mm")
            if day == 14:
                d.ellipse([cx - 26, cy - 30, cx + 26, cy + 24], outline=(186, 34, 28), width=4)
            day += 1
    # red handwritten note near 14
    d.text((W - 150, y0 + 52 + 2 * ch + 36), "下雨", font=font(F_BRUSH, 44), fill=(170, 34, 28))
    # binding strip top
    d.rectangle([0, 0, W, 16], fill=(96, 66, 42))
    img = aged(img, sepia=0.12, blur=0.35, noise=6, vig=0.35)
    img.save(os.path.join(OUT, "calendar_1996.png"))


# ── 5. clock face ────────────────────────────────────────────
def clock_face():
    W = 512
    img = Image.new("RGB", (W, W), (216, 204, 176))
    d = ImageDraw.Draw(img)
    c = W // 2
    d.ellipse([8, 8, W - 8, W - 8], fill=(228, 218, 190), outline=(120, 100, 72), width=6)
    d.ellipse([34, 34, W - 34, W - 34], outline=(80, 68, 52), width=2)
    f_num = font(F_HEI, 44)
    for i in range(1, 13):
        a = math.radians(i * 30 - 90)
        x = c + math.cos(a) * 178; y = c + math.sin(a) * 178
        d.text((x, y), str(i), font=f_num, fill=(40, 34, 28), anchor="mm")
    for i in range(60):
        a = math.radians(i * 6)
        r0 = 214 if i % 5 else 206
        r1 = 228
        w = 3 if i % 5 == 0 else 1
        d.line([c + math.cos(a) * r0, c + math.sin(a) * r0, c + math.cos(a) * r1, c + math.sin(a) * r1], fill=(60, 50, 40), width=w)
    d.text((c, c - 88), "上海", font=font(F_HEI, 26), fill=(90, 72, 54), anchor="mm")
    d.text((c, c + 96), "钻石牌", font=font(F_HEI, 20), fill=(110, 88, 66), anchor="mm")
    img = aged(img, sepia=0.2, blur=0.3, noise=5, vig=0.3)
    img.save(os.path.join(OUT, "clock_face.png"))


# ── 6. opera / Shanghai poster ───────────────────────────────
def opera_poster():
    W, H = 620, 900
    img = Image.new("RGB", (W, H), (54, 30, 30))
    d = ImageDraw.Draw(img)
    # decorative border
    d.rectangle([14, 14, W - 14, H - 14], outline=(160, 120, 64), width=4)
    # fan-shaped background
    d.pieslice([-60, 80, W + 60, 720], 180, 360, fill=(86, 44, 40))
    # moon
    d.ellipse([380, 80, 560, 260], fill=(190, 160, 110))
    # woman silhouette in qipao
    skin = (222, 186, 150)
    dress = (112, 26, 34)
    # hair
    d.ellipse([248, 198, 372, 320], fill=(26, 20, 18))
    d.ellipse([262, 230, 358, 350], fill=skin)
    d.ellipse([238, 190, 300, 290], fill=(26, 20, 18))
    d.ellipse([320, 190, 382, 290], fill=(26, 20, 18))
    # neck + shoulders + qipao body
    d.polygon([(290, 340), (330, 340), (336, 392), (284, 392)], fill=skin)
    d.polygon([(230, 420), (300, 380), (330, 392), (400, 420), (430, 560), (380, 580), (390, 860), (250, 860), (260, 580), (210, 560)], fill=dress)
    d.polygon([(300, 382), (330, 392), (322, 470), (306, 470)], fill=(240, 224, 198))
    # floral dots on dress
    for _ in range(70):
        x = random.randint(235, 405); y = random.randint(440, 850)
        if 250 < x < 390 and y > 470:
            r = random.randint(2, 5)
            d.ellipse([x - r, y - r, x + r, y + r], fill=random.choice([(190, 120, 110), (212, 160, 130), (140, 60, 70)]))
    # arm holding round fan
    d.line([(392, 450), (470, 560), (480, 620)], fill=skin, width=30)
    d.ellipse([420, 560, 560, 690], fill=(226, 208, 176), outline=(120, 82, 52), width=6)
    d.line([480, 620, 470, 740], fill=(96, 66, 44), width=8)
    # face features
    d.arc([292, 272, 312, 288], 200, 340, fill=(60, 36, 30), width=3)
    d.arc([328, 272, 348, 288], 200, 340, fill=(60, 36, 30), width=3)
    d.ellipse([312, 310, 332, 322], fill=(160, 40, 44))
    # vertical title
    f = font(F_BRUSH, 96)
    for i, ch in enumerate("海上花"):
        d.text((92, 170 + i * 108), ch, font=f, fill=(226, 196, 132), anchor="mm")
    f2 = font(F_HEI, 24)
    d.text((520, 840), "一九九六年 挂历", font=f2, fill=(198, 170, 120), anchor="mm")
    img = aged(img, sepia=0.12, blur=0.35, noise=7, vig=0.5)
    img.save(os.path.join(OUT, "opera_poster.png"))


# ── 7. newspaper ─────────────────────────────────────────────
def newspaper():
    W, H = 1024, 720
    img = paper_bg(W, H, (216, 206, 180))
    d = ImageDraw.Draw(img)
    f_title = font(F_BRUSH, 84)
    f_head = font(F_HEI, 46)
    f_body = font(F_HEI, 15)
    d.text((W // 2, 66), "新民晚报", font=f_title, fill=(40, 34, 28), anchor="mm")
    d.line([40, 112, W - 40, 112], fill=(60, 48, 38), width=3)
    d.text((48, 136), "1996 年 9 月 15 日  星期日  第 4 版", font=font(F_HEI, 20), fill=(70, 56, 44))
    d.line([40, 170, W - 40, 170], fill=(60, 48, 38), width=2)
    d.text((60, 200), "秋雨连绵 申城气温骤降", font=f_head, fill=(34, 28, 24))
    d.text((60, 258), "本市未来三日仍有阵雨，市民出行注意添衣", font=font(F_HEI, 22), fill=(70, 56, 44))
    # photo block (abstract rainy street)
    ph = Image.new("RGB", (360, 230), (120, 118, 112))
    pd = ImageDraw.Draw(ph)
    pd.rectangle([0, 150, 360, 230], fill=(78, 78, 76))
    for i in range(6):
        x = 20 + i * 62
        pd.rectangle([x, 70 + (i % 3) * 16, x + 44, 180], fill=(60 + i * 4, 60 + i * 4, 62 + i * 3))
        pd.rectangle([x + 8, 90 + (i % 3) * 16, x + 18, 110 + (i % 3) * 16], fill=(190, 170, 120))
    for _ in range(80):
        x = random.randint(0, 360); y = random.randint(0, 230)
        pd.line([x, y, x - 3, y + 18], fill=(200, 205, 210), width=1)
    ph = aged(ph, sepia=0.3, blur=0.6, noise=8, vig=0.25)
    img.paste(ph, (60, 310))
    d = ImageDraw.Draw(img)
    # body columns
    cols = [(450, 310, 270, 250), (740, 310, 230, 250), (60, 570, 430, 120), (510, 570, 460, 120)]
    for (cx, cy, cw, ch) in cols:
        y = cy
        while y < cy + ch:
            w = cw - random.randint(0, 60)
            d.line([cx, y, cx + w, y], fill=(96, 86, 74), width=2)
            y += 13
    d.text((60, 292), "【本报讯】", font=font(F_HEI, 20), fill=(50, 42, 34))
    img = aged(img, sepia=0.18, blur=0.3, noise=6, vig=0.4)
    img.save(os.path.join(OUT, "newspaper.png"))


# ── 8. child drawings ────────────────────────────────────────
def crayon_bg(w=640, h=480):
    return paper_bg(w, h, (224, 208, 168))


def child_drawings():
    # drawing 1: family of four, gap between boy and girl
    img = crayon_bg(); d = ImageDraw.Draw(img)
    cols = [(190, 60, 60), (90, 130, 70), (70, 90, 160), (190, 110, 60)]
    xs = [110, 230, 390, 520]
    for x, c in zip(xs, cols):
        d.ellipse([x - 26, 150, x + 26, 205], fill=None, outline=c, width=7)
        d.line([x, 205, x, 320], fill=c, width=8)
        d.line([x, 235, x - 50, 280], fill=c, width=7)
        d.line([x, 235, x + 50, 280], fill=c, width=7)
        d.line([x, 320, x - 35, 400], fill=c, width=8)
        d.line([x, 320, x + 35, 400], fill=c, width=8)
    # gap between boy and girl (hands not joined)
    d.line([280, 280, 320, 275], fill=(190, 60, 50), width=5)
    d.line([450, 278, 470, 282], fill=(190, 60, 50), width=5)
    d.line([120, 60, 520, 60], fill=(70, 120, 70), width=5)
    img = aged(img, sepia=0.05, blur=0.3, noise=5, vig=0.25)
    img.save(os.path.join(OUT, "drawing_family.png"))

    # drawing 2: girl in black box + big shadow, text "哥哥说在这里等"
    img = crayon_bg(); d = ImageDraw.Draw(img)
    d.rectangle([170, 120, 420, 380], outline=(30, 28, 26), width=10)
    for _ in range(500):
        x = random.randint(175, 415); y = random.randint(125, 375)
        d.line([x, y, x + random.randint(-14, 14), y + random.randint(-14, 14)], fill=(30, 28, 26), width=3)
    d.ellipse([270, 250, 320, 300], fill=(224, 208, 168), outline=(30, 28, 26), width=5)
    d.line([295, 300, 295, 355], fill=(224, 208, 168), width=14)
    d.ellipse([480, 100, 560, 200], fill=(30, 28, 26))
    d.polygon([(460, 420), (500, 200), (560, 200), (610, 420)], fill=(30, 28, 26))
    f = font(F_HEI, 34)
    d.text((320, 440), "哥哥说在这里等", font=f, fill=(40, 34, 30), anchor="mm")
    img = aged(img, sepia=0.05, blur=0.3, noise=5, vig=0.25)
    img.save(os.path.join(OUT, "drawing_box.png"))

    # drawing 3: black scribble with open mouth
    img = crayon_bg(); d = ImageDraw.Draw(img)
    for _ in range(1400):
        x = random.randint(80, 560); y = random.randint(60, 420)
        d.line([x, y, x + random.randint(-40, 40), y + random.randint(-40, 40)], fill=(26, 24, 24), width=4)
    d.ellipse([260, 170, 380, 310], fill=(226, 212, 176), outline=(26, 24, 24), width=5)
    d.ellipse([285, 210, 315, 240], fill=(26, 24, 24)); d.ellipse([325, 210, 355, 240], fill=(26, 24, 24))
    d.ellipse([295, 260, 345, 315], fill=(120, 30, 30), outline=(26, 24, 24), width=4)
    img = aged(img, sepia=0.05, blur=0.3, noise=5, vig=0.25)
    img.save(os.path.join(OUT, "drawing_black.png"))

    # ending drawing: two stick figures holding hands + text
    img = crayon_bg(); d = ImageDraw.Draw(img)
    for x, s in [(250, 1.0), (390, 0.72)]:
        d.ellipse([x - 24 * s, 170, x + 24 * s, 218], outline=(200, 80, 60), width=7)
        d.line([x, 218, x, 320], fill=(70, 100, 160), width=8)
        d.line([x, 240, x - 48 * s, 285], fill=(70, 100, 160), width=7)
        d.line([x, 240, x + 48 * s, 285], fill=(70, 100, 160), width=7)
        d.line([x, 320, x - 32, 400], fill=(70, 100, 160), width=8)
        d.line([x, 320, x + 32, 400], fill=(70, 100, 160), width=8)
    d.line([298, 285, 352, 285], fill=(200, 80, 60), width=7)
    d.text((320, 70), "我最喜欢哥哥了", font=font(F_HEI, 42), fill=(50, 40, 34), anchor="mm")
    img = aged(img, sepia=0.05, blur=0.3, noise=5, vig=0.25)
    img.save(os.path.join(OUT, "drawing_love.png"))


# ── 9. lace runner (transparent) ─────────────────────────────
def lace_runner():
    W, H = 1024, 512
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, W, H], fill=(236, 228, 210, 235))
    # scalloped edge holes
    for i in range(0, W, 32):
        d.ellipse([i + 8, 8, i + 24, 24], fill=(0, 0, 0, 0))
        d.ellipse([i + 8, H - 24, i + 24, H - 8], fill=(0, 0, 0, 0))
    # floral eyelet pattern
    for gy in range(64, H - 40, 72):
        for gx in range(48, W - 30, 72):
            ox = gx + (36 if (gy // 72) % 2 else 0)
            for k in range(6):
                a = k * math.pi / 3
                cx = ox + math.cos(a) * 16; cy = gy + math.sin(a) * 16
                d.ellipse([cx - 7, cy - 7, cx + 7, cy + 7], fill=(0, 0, 0, 0))
            d.ellipse([ox - 4, gy - 4, ox + 4, gy + 4], fill=(196, 182, 152, 220))
    # bottom fringe
    for x in range(0, W, 6):
        d.line([x, H - 4, x + random.randint(-2, 2), H + 14], fill=(230, 222, 204, 200), width=2)
    img.save(os.path.join(OUT, "lace_runner.png"))


family_photo()
fu_scroll()
xi_diamond()
calendar_1996()
clock_face()
opera_poster()
newspaper()
child_drawings()
lace_runner()
print("2D art generated:", sorted(os.listdir(OUT)))
