"""Tranh sáp màu của Na trên tường phòng trẻ em, và biển tên hòm thư. Chạy: python cong_cu/tao_anh_na.py
Sáu ô 512x512 (3 cột, 2 hàng): nhà, bốn đứa trẻ, chuông, cây thông, lửa; ô cuối là người áo đỏ nhét trẻ con vào bao.
"""
import math
import random
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

GOC = Path(__file__).resolve().parents[1]
RA = GOC / "game/models/tu_dung/anh"
TAY = str(GOC / "game/giao_dien/font/PatrickHand-Regular.ttf")
random.seed(6)
S = 1024
DEN, DO, XANH, VANG, LA, NAU, CAM = (34, 30, 34), (178, 26, 24), (38, 66, 140), (214, 160, 32), (38, 104, 52), (104, 64, 34), (216, 92, 24)


class Tranh:
    def __init__(self):
        self.a = Image.new("RGBA", (S, S), (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.a)

    def net(self, ds, mau, w=13):
        """Nét sáp run tay, đi hai lượt lệch nhau."""
        for _ in range(2):
            p = []
            for (x0, y0), (x1, y1) in zip(ds, ds[1:]):
                k = max(2, int(math.hypot(x1 - x0, y1 - y0) / 26))
                p += [(x0 + (x1 - x0) * i / k + random.uniform(-4, 4), y0 + (y1 - y0) * i / k + random.uniform(-4, 4)) for i in range(k)]
            p.append(ds[-1])
            self.d.line(p, fill=(*mau, 235), width=w, joint="curve")

    def tron(self, x, y, r, mau, w=12, ry=None):
        ry = ry or r
        self.net([(x + r * math.cos(math.tau * i / 14 + .3), y + ry * math.sin(math.tau * i / 14 + .3)) for i in range(16)], mau, w)

    def to(self, x0, y0, x1, y1, mau, buoc=17, w=15):
        """Tô nguệch ngoạc qua lại."""
        p, y, t = [], y0, 0
        while y < y1:
            p.append(((x0 if t % 2 else x1) + random.uniform(-16, 16), y))
            y += buoc * random.uniform(.6, 1.3)
            t += 1
        self.net(p, mau, w)

    def nguoi(self, x, y, c, mau, toc=DEN, tay=(1, 1)):
        self.tron(x, y, 38 * c, DEN, 9)
        self.net([(x - 34 * c, y - 14 * c), (x, y - 48 * c), (x + 34 * c, y - 14 * c)], toc, 13)
        for s in (-1, 1):
            self.tron(x + s * 13 * c, y - 3 * c, 3, DEN, 6)
        self.net([(x, y + 38 * c), (x, y + 130 * c)], DEN, 10)
        self.to(x - 30 * c, y + 48 * c, x + 30 * c, y + 124 * c, mau, 13, 11)
        for s, t in zip((-1, 1), tay):
            self.net([(x, y + 62 * c), (x + s * 62 * c, y + (62 + 34 * t) * c)], DEN, 9)
            self.net([(x, y + 126 * c), (x + s * 28 * c, y + 194 * c)], DEN, 9)

    def xong(self):
        """Hạt sáp: thủng lỗ chỗ theo mặt tường."""
        n = Image.effect_noise((S, S), 110).filter(ImageFilter.GaussianBlur(1.2)).point(lambda v: max(0, min(255, int((v - 96) * 6))))
        r = self.a.copy()
        r.putalpha(ImageChops.multiply(self.a.getchannel("A"), n.point(lambda v: 70 + int(v * .72))))
        return r


ds = []
t = Tranh()  # nhà
t.net([(240, 470), (512, 230), (790, 470)], DO, 16)
t.net([(280, 470), (280, 820), (750, 820), (750, 470)], NAU, 15)
t.to(450, 610, 560, 815, NAU)
t.net([(330, 550), (420, 550), (420, 640), (330, 640), (330, 550)], XANH)
t.net([(610, 550), (700, 550), (700, 640), (610, 640), (610, 550)], XANH)
t.tron(850, 170, 70, VANG)
t.to(800, 120, 900, 220, VANG)
ds.append(t)
t = Tranh()  # bốn đứa trẻ nắm tay
for x, c, m, tc in ((210, 1.45, XANH, DEN), (420, 1.25, DO, NAU), (620, 1.1, LA, DEN), (800, .85, VANG, NAU)):
    t.nguoi(x, 640 - 200 * c, c, m, tc)
t.net([(100, 700), (930, 690)], LA, 12)
ds.append(t)
t = Tranh()  # chuông
t.net([(350, 640), (400, 380), (512, 300), (624, 380), (674, 640), (350, 640)], VANG, 17)
t.to(390, 400, 640, 630, VANG)
t.tron(512, 690, 36, DEN)
t.net([(512, 300), (512, 220)], DEN)
ds.append(t)
t = Tranh()  # cây thông và ngôi sao
for y, w in ((330, 130), (470, 200), (630, 270)):
    t.net([(512 - w, y + 140), (512, y - 60), (512 + w, y + 140), (512 - w, y + 140)], LA, 15)
    t.to(512 - w * .6, y + 30, 512 + w * .6, y + 130, LA)
t.net([(512, 780), (512, 900)], NAU, 32)
t.net([(512, 170), (540, 250), (620, 250), (556, 296), (580, 376), (512, 326), (444, 376), (468, 296), (404, 250), (484, 250), (512, 170)], VANG, 11)
ds.append(t)
t = Tranh()  # lửa
for _ in range(34):
    x = random.uniform(180, 850)
    h = random.uniform(180, 560) * (1 - abs(x - 512) / 700)
    t.net([(x - 40, 860), (x - 20 + random.uniform(-30, 30), 860 - h * .6), (x, 860 - h), (x + 26, 860 - h * .5), (x + 44, 860)], random.choice((DO, CAM, VANG)), 15)
t.net([(300, 860), (300, 600), (512, 430), (730, 600), (730, 860)], DEN, 15)
ds.append(t)
t = Tranh()  # người áo đỏ nhét trẻ con vào bao
x, y = 400, 270
t.net([(x - 88, y - 10), (x + 10, y - 215), (x + 92, y - 10)], DO, 18)
t.to(x - 54, y - 130, x + 58, y - 14, DO)
t.tron(x, y + 38, 78, DEN, 12)
for s in (-1, 1):
    t.to(x + s * 30 - 12, y + 14, x + s * 30 + 12, y + 40, DEN, 7, 12)
t.net([(x - 46, y + 74), (x - 14, y + 92), (x + 24, y + 90), (x + 50, y + 66)], DEN, 11)
t.net([(x - 84, y + 122), (x - 170, y + 540), (x + 160, y + 540), (x + 84, y + 122)], DO, 18)
t.to(x - 130, y + 136, x + 130, y + 536, DO, 15, 20)
t.net([(x + 70, y + 210), (x + 250, y + 300)], DO, 32)
t.net([(x - 80, y + 210), (x - 190, y + 380)], DO, 32)
for s in (-1, 1):
    t.net([(x + s * 70, y + 540), (x + s * 84, y + 640), (x + s * 130, y + 645)], DEN, 24)
bx, by = 740, 680
t.tron(bx, by + 40, 180, NAU, 17, 230)
t.to(bx - 150, by - 90, bx + 150, by + 240, NAU, 34, 11)
for dx, dy, c, tc in ((-86, -214, .95, DEN), (20, -262, .9, NAU), (106, -200, .78, DEN)):
    t.tron(bx + dx, by + dy, 40 * c, DEN, 10)
    t.net([(bx + dx - 34 * c, by + dy - 14), (bx + dx, by + dy - 50 * c), (bx + dx + 34 * c, by + dy - 14)], tc, 13)
    t.tron(bx + dx - 13, by + dy - 6, 3, DEN, 7)
    t.tron(bx + dx + 13, by + dy - 6, 3, DEN, 7)
    t.tron(bx + dx, by + dy + 18, 9, DEN, 7)
    t.net([(bx + dx - 30, by + dy + 50), (bx + dx - 58, by + dy - 14)], DEN, 9)
    t.net([(bx + dx + 30, by + dy + 50), (bx + dx + 58, by + dy - 14)], DEN, 9)
ds.append(t)
tam = Image.new("RGBA", (1536, 1024), (0, 0, 0, 0))
for i, t in enumerate(ds):
    tam.paste(t.xong().resize((512, 512), Image.LANCZOS), (i % 3 * 512, i // 3 * 512))
tam.save(RA / "tranh_na.png")

# Biển tên: chữ sơn trắng bạc trên gỗ
a = Image.new("RGBA", (512, 256), (232, 228, 214, 0))
d = ImageDraw.Draw(a)
d.text((256, 118), "LÂM", font=ImageFont.truetype(TAY, 190), fill=(226, 222, 208, 255), anchor="mm")
n = Image.effect_noise((512, 256), 120).filter(ImageFilter.GaussianBlur(1.6)).point(lambda v: max(0, min(255, (v - 92) * 5)))
a.putalpha(ImageChops.multiply(a.getchannel("A"), n))
a.save(RA / "bien_lam.png")
