"""Hình cho các easter egg (game/canh/bi_mat.gd): vạch đo chiều cao, ảnh trong gương phòng tắm, bóng An trên tuyết.
python cong_cu/tao_anh_bi_mat.py   Cần numpy, Pillow.
"""
import random
from pathlib import Path

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

GAME = Path(__file__).resolve().parents[1] / "game"
ANH = GAME / "models/tu_dung/anh"
random.seed(24)


def ong(v, p, q, a, b, mau=255):
    for i in range(41):
        t = i / 40
        x, y, r = p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t, a + (b - a) * t
        v.ellipse((x - r, y - r, x + r, y + r), fill=mau)


def vach_do():
    """Cao 0,5 m, rộng 0,5 m, tâm ở 1,14 m. Chữ và số là tuổi năm 2006: cũng là mã hòm thư, xem 07_KICH_BAN mục 4."""
    N = 768
    lop = Image.new("L", (N, N))
    v = ImageDraw.Draw(lop)
    chu = ImageFont.truetype(str(GAME / "giao_dien/font/PatrickHand-Regular.ttf"), 88)
    for ten, cao, x in (("T9", 1.30, 90), ("N7", 1.18, 330), ("B6", 1.11, 110), ("S4", .97, 300)):
        y = (1.39 - cao) / .5 * N
        p = [(x + k * 30, y + random.uniform(-3, 3) + k * .8) for k in range(10)]
        v.line(p, fill=235, width=8)
        v.text((x + 285, y - 62), ten, font=chu, fill=245)
    hat = Image.effect_noise((N, N), 90).point(lambda t: 255 if t > 88 else 70)  # phấn bám không đều
    lop = ImageChops.multiply(lop.filter(ImageFilter.GaussianBlur(1.2)), hat)
    ra = Image.new("RGBA", (N, N), (222, 214, 196, 0))
    ra.putalpha(lop)
    ra.save(ANH / "vach_do.png")


def guong():
    """Trong gương: An, và một đứa bé đứng nép bên hông, tay nắm vạt áo. Chỉ là bóng, không có mặt."""
    W, H = 720, 1020
    y = np.linspace(0, 1, H)[:, None, None]
    nen = np.array([44, 26, 17]) * (1 - y) + np.array([150, 74, 32]) * y
    nen = Image.fromarray(np.broadcast_to(nen, (H, W, 3)).astype(np.uint8)).copy()
    an = Image.open(ANH / "an_soi/07.png").convert("RGBA").resize((620, 620), Image.LANCZOS)
    x0, y0 = 90, 30
    than = an.crop((0, 600, 620, 604)).resize((620, H - y0 - 600), Image.BILINEAR)
    for im, yy in ((than, y0 + 600), (an, y0)):
        rgb = im.convert("RGB").point(lambda t: int(t * .5))
        nen.paste(rgb, (x0, yy), im.getchannel("A"))
    den = Image.new("L", (W, H))
    v = ImageDraw.Draw(den)
    c = (150, 640)  # đầu
    v.ellipse((c[0] - 74, c[1] - 84, c[0] + 74, c[1] + 80), fill=255)
    v.pieslice((c[0] - 86, c[1] - 96, c[0] + 86, c[1] + 96), 165, 375, fill=255)  # tóc cắt ngang, che tai
    for k in range(14):
        x = c[0] - 84 + k * 13 if k < 4 else c[0] + 84 - (k - 4) * 13 if k < 8 else c[0]
        ong(v, (x, c[1]), (x + random.uniform(-5, 5), c[1] + random.uniform(44, 66)), 9, 4)
    ong(v, (150, 715), (150, 745), 26, 28)
    v.polygon([(88, 760), (212, 760), (238, 1020), (60, 1020)], fill=255)
    ong(v, (92, 775), (208, 775), 30, 30)
    ong(v, (205, 785), (268, 850), 24, 18)
    ong(v, (268, 850), (322, 800), 18, 13)
    for k in range(4):  # ngón tay túm áo
        ong(v, (322 + k * 2, 786 + k * 11), (350, 790 + k * 11), 8, 6)
    vien = ImageChops.subtract(den, ImageChops.offset(den, -5, 4)).filter(ImageFilter.GaussianBlur(2))
    nen = Image.composite(Image.new("RGB", (W, H), (9, 7, 7)), nen, den.filter(ImageFilter.GaussianBlur(2.2)))
    nen = Image.composite(Image.new("RGB", (W, H), (120, 66, 34)), nen, vien.point(lambda t: t // 2))
    nep = Image.new("L", (W, H))  # chỗ túm áo nhăn lại
    d = ImageDraw.Draw(nep)
    for k in range(7):
        d.line([(350, 806), (350 + 130 * np.cos(-1.1 + k * .36), 806 + 130 * np.sin(-1.1 + k * .36))], fill=150, width=5)
    nen = Image.composite(Image.new("RGB", (W, H), (8, 7, 8)), nen, nep.filter(ImageFilter.GaussianBlur(5)))
    hat = Image.effect_noise((W, H), 40).convert("RGB")
    nen = Image.blend(nen, ImageChops.overlay(nen, hat), .5)
    k = ImageDraw.Draw(nen)
    k.rectangle((0, 0, W - 1, H - 1), outline=(46, 30, 20), width=22)  # khung gỗ
    k.rectangle((22, 22, W - 23, H - 23), outline=(15, 9, 6), width=5)
    nut = Image.open(ANH / "hoang/guong_nut.png").convert("RGBA").resize((W, H))
    nen.paste(nut.convert("RGB").point(lambda t: int(t * .5)), (0, 0), nut.getchannel("A"))
    nen.save(ANH / "guong_bi_mat.jpg", quality=90)


def bong_an():
    """Bóng thứ năm trên Title Screen: người lớn, tóc dài. Cùng kiểu với bong_tre.png (chân ở mép trên)."""
    K, N = 1184, 480
    im = Image.new("L", (N, K))
    v = ImageDraw.Draw(im)
    x, h = 240, 1150
    u = h / 100
    for s in (-1, 1):
        ong(v, (x + s * 5 * u, 8), (x + s * 4.5 * u, 45 * u), 2.4 * u, 4 * u)
        ong(v, (x + s * 8.5 * u, 80 * u), (x + s * 11.5 * u, 60 * u), 2.8 * u, 2.1 * u)
        ong(v, (x + s * 11.5 * u, 60 * u), (x + s * 10.5 * u, 43 * u), 2.1 * u, 1.6 * u)
    v.polygon([(x - 9.5 * u, 40 * u), (x + 9.5 * u, 40 * u), (x + 8 * u, 82 * u), (x - 8 * u, 82 * u)], fill=255)
    ong(v, (x - 7 * u, 81 * u), (x + 7 * u, 81 * u), 3 * u, 3 * u)
    c = 93 * u
    v.ellipse((x - 5.6 * u, c - 7 * u, x + 5.6 * u, c + 7 * u), fill=255)
    v.polygon([(x - 6.4 * u, 96 * u), (x + 6.4 * u, 96 * u), (x + 7.6 * u, 74 * u), (x - 7.6 * u, 74 * u)], fill=255)
    lop = np.stack([np.asarray(im.filter(ImageFilter.GaussianBlur(r)), float) for r in (3, 8, 16, 26)])
    t = np.linspace(0, 2.999, K)[:, None]
    i = t.astype(int)
    lay = lambda j: np.take_along_axis(lop, np.broadcast_to(j, (K, N))[None], 0)[0]
    ra = (lay(i) * (1 - t + i) + lay(i + 1) * (t - i)) * np.linspace(.94, .62, K)[:, None]
    den = np.zeros((K, N, 4), np.uint8)
    den[..., :3] = (6, 11, 22)
    den[..., 3] = ra
    Image.fromarray(den, "RGBA").save(GAME / "giao_dien/tieu_de/bong_an.png")


vach_do()
guong()
bong_an()
