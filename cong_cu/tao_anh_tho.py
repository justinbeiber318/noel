"""Tranh cho bàn thờ bố Hạ An: men sứ lam, gỗ chạm sơn son thếp vàng, gấm, vết ám khói, và rửa ảnh thờ cho cũ.
Cần Pillow và numpy. python cong_cu/tao_anh_tho.py [ảnh chân dung từ blender/chup_anh_bo.py]
"""
import math
import random
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter

RA = Path(__file__).resolve().parents[1] / "game/models/tu_dung/anh"
random.seed(24)
rng = np.random.default_rng(24)


def nhieu(w, h, o, lop=4):
    """Nhiễu mây nhiều tầng, trong khoảng 0–1."""
    t, tong = np.zeros((h, w)), 0
    for k in range(lop):
        c = max(2, o >> k)
        a = rng.random((h // c + 2, w // c + 2)).astype(np.float32)
        t += np.asarray(Image.fromarray(a).resize((w, h), Image.BICUBIC)) / 2 ** k
        tong += 1 / 2 ** k
    t = t / tong
    return (t - t.min()) / (t.max() - t.min())


def anh(a):
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))


# ---------- Hoạ tiết, vẽ xám 0–255 (độ cao hoặc độ đậm men) ----------
def xoan(d, x, y, r, vong, w, huong=1, goc=0.0, m=255):
    ds = [(x + r * (1 - k / 60) * math.cos(goc + huong * vong * math.tau * k / 60), y + r * (1 - k / 60) * math.sin(goc + huong * vong * math.tau * k / 60)) for k in range(56)]
    for k in range(len(ds) - 1):
        d.line((ds[k], ds[k + 1]), fill=m, width=max(1, int(w * (1 - .5 * k / 56))))
        d.ellipse((ds[k][0] - w / 2.4, ds[k][1] - w / 2.4, ds[k][0] + w / 2.4, ds[k][1] + w / 2.4), fill=m)


def may(d, x, y, r, w, m=255, lat=1):
    """Cụm mây ba xoáy với đuôi dài."""
    xoan(d, x, y, r, 1.4, w, lat, math.pi, m)
    xoan(d, x + lat * r * 1.25, y + r * .25, r * .72, 1.3, w * .9, -lat, 0, m)
    xoan(d, x - lat * r * 1.15, y + r * .35, r * .6, 1.2, w * .9, lat, math.pi / 2, m)
    ds = [(x + lat * r * (1.6 + 2.4 * k / 20), y + r * (.7 - .35 * math.sin(k / 20 * 3.4))) for k in range(21)]
    for k in range(20):
        d.line((ds[k], ds[k + 1]), fill=m, width=max(1, int(w * (1.3 - k / 20))))


def canh(d, x, y, dai, rong, goc, m, vien=None):
    """Cánh sen nhọn đầu."""
    ds = []
    for s in (1, -1):
        for k in range(13):
            t = k / 12 if s == 1 else 1 - k / 12
            r = s * rong / 2 * math.sin(math.pi * t ** .8) ** .8 if 0 < t < 1 else 0
            ds.append((x + dai * t * math.cos(goc) - r * math.sin(goc), y + dai * t * math.sin(goc) + r * math.cos(goc)))
    d.polygon(ds, fill=m)
    if vien is not None:
        d.line(ds + ds[:1], fill=vien, width=max(2, int(rong / 16)), joint="curve")


def sen(d, x, y, r, m=235, vien=90):
    for lop, (n, dai, mm) in enumerate(((9, 1.0, .8), (7, .85, .9), (5, .66, 1.0))):
        for i in sorted(range(n), key=lambda i: -abs(i - (n - 1) / 2)):
            g = -math.pi / 2 + (i - (n - 1) / 2) * (2.7 - lop * .55) / n
            canh(d, x, y, r * dai, r * .46, g, int(m * mm), vien)
    d.ellipse((x - r * .5, y - r * .06, x + r * .5, y + r * .16), fill=int(m * .8))


def hoi_van(d, x0, x1, y, h, m=255, w=5):
    """Dải hồi văn chữ T."""
    n = max(1, round((x1 - x0) / (h * 1.25)))
    b = (x1 - x0) / n
    for i in range(n):
        x = x0 + i * b
        d.line([(x, y + h), (x, y), (x + b * .72, y), (x + b * .72, y + h * .66), (x + b * .32, y + h * .66), (x + b * .32, y + h * .34), (x + b * .5, y + h * .34)], fill=m, width=w)
        d.line([(x, y + h), (x + b, y + h)], fill=m, width=w)


def rong_bay(d, x0, x1, y0, bien, m=255, lat=1):
    """Rồng uốn khúc: thân vảy, vây lưng, chân, đầu có sừng và râu."""
    N = 220
    truc = []
    for k in range(N + 1):
        t = k / N
        truc.append(((x0 + (x1 - x0) * t), y0 + bien * math.sin(t * 8.6 + .5) * (1 - .35 * t), 5 + 27 * math.sin(math.pi * min(1, t * .62 + .06)) ** .9))
    for k in range(4, N, 1):  # thân
        x, y, r = truc[k]
        d.ellipse((x - r, y - r, x + r, y + r), fill=int(m * .55))
    for k in range(4, N - 2, 5):
        x, y, r = truc[k]
        xs, ys, _ = truc[k + 2]
        g = math.atan2(ys - y, xs - x)
        nx, ny = -math.sin(g), math.cos(g)
        if ny > 0:
            nx, ny = -nx, -ny
        d.polygon([(x + nx * r * .9 - math.cos(g) * 9, y + ny * r * .9 - math.sin(g) * 9), (x + nx * (r + 17) - math.cos(g) * 12 * lat, y + ny * (r + 17)), (x + nx * r * .9 + math.cos(g) * 9, y + ny * r * .9 + math.sin(g) * 9)], fill=m)
        for c in (-.55, 0, .55):  # vảy
            px, py = x + nx * r * c, y + ny * r * c
            q = r * .36
            d.arc((px - q, py - q, px + q, py + q), math.degrees(g) - 100, math.degrees(g) + 100, fill=m, width=4)
    for t, chieu in ((.24, 1), (.46, -1), (.70, 1), (.84, 1)):  # chân có móng
        x, y, r = truc[int(t * N)]
        cx, cy = x + 34 * lat, y + (r + 34)
        d.line((x, y + r * .5, x - 10 * lat, y + r + 18, cx, cy), fill=m, width=15, joint="curve")
        for g in (-.9, -.3, .3, .9):
            d.line((cx, cy, cx + 30 * lat * math.cos(g), cy + 30 * math.sin(g)), fill=m, width=6)
    x, y, r = truc[-1]
    L = lat
    d.ellipse((x - 34, y - 36, x + 40, y + 30), fill=int(m * .7))
    d.polygon([(x + 10 * L, y - 26), (x + 84 * L, y - 16), (x + 92 * L, y - 2), (x + 40 * L, y + 6)], fill=int(m * .8))
    d.polygon([(x + 10 * L, y + 12), (x + 70 * L, y + 22), (x + 62 * L, y + 34), (x + 4 * L, y + 34)], fill=int(m * .8))
    for a, b in (((8, -30), (-46, -78)), ((-8, -28), (-70, -52))):
        d.line((x + a[0] * L, y + a[1], x + b[0] * L, y + b[1]), fill=m, width=9)
    for k in range(7):  # bờm
        g = 2.2 + k * .32
        d.line((x + 20 * math.cos(g) * L, y + 20 * math.sin(g), x + (66 + 12 * (k % 2)) * math.cos(g) * L, y + 62 * math.sin(g)), fill=m, width=7)
    d.ellipse((x + 14 * L - 9, y - 21, x + 14 * L + 9, y - 3), fill=0)
    d.ellipse((x + 14 * L - 4, y - 16, x + 14 * L + 4, y - 8), fill=m)
    for s in (1, -1):  # râu
        ds = [(x + (80 + 60 * k / 12) * L, y + 2 + s * 26 * math.sin(k / 12 * 3) + 8 * s) for k in range(13)]
        d.line(ds, fill=m, width=4)


# ---------- Sứ men lam: 2048×1024 ----------
W, H = 2048, 1024
dam = Image.new("L", (W, H), 0)
d = ImageDraw.Draw(dam)
# 0–640 thân bát hương: hồi văn, hai rồng chầu mặt nhật, mây, cánh sen chân bát
hoi_van(d, 0, W, 22, 44, 230, 6)
for y in (8, 80):
    d.line((0, y, W, y), fill=240, width=6)
giua = W // 2
rong_bay(d, 260, giua - 210, 270, 88, 235, 1)
rong_bay(d, W - 260, giua + 210, 270, 88, 235, -1)
for r, m in ((74, 235), (60, 0), (46, 170)):
    d.ellipse((giua - r, 262 - r, giua + r, 262 + r), fill=m)
for k in range(12):
    g = math.tau * k / 12
    canh(d, giua + 76 * math.cos(g), 262 + 76 * math.sin(g), 40 + 18 * (k % 2), 20, g, 235)
for x, y, r, L in ((120, 180, 34, 1), (150, 380, 28, -1), (W - 120, 180, 34, -1), (W - 160, 390, 28, 1), (560, 150, 24, 1), (W - 560, 150, 24, -1), (720, 420, 26, -1), (W - 720, 420, 26, 1), (giua - 60, 420, 26, 1)):
    may(d, x, y, r, 9, 215, L)
for y in (486, 634):
    d.line((0, y, W, y), fill=240, width=6)
for i in range(28):
    x = (i + .5) * W / 28
    canh(d, x, 628, 128, 66, -math.pi / 2, 120, 240)
    canh(d, x, 628, 76, 30, -math.pi / 2, 220)
# 640–840 băng cho lọ hoa, chén, đĩa: dây sen
for y in (650, 834):
    d.line((0, y, W, y), fill=240, width=6)
for i in range(8):
    x = (i + .5) * W / 8
    sen(d, x, 772, 62, 225, 60)
    ds = [(x + 58 + 140 * k / 20, 748 + 46 * math.sin(k / 20 * math.tau)) for k in range(21)]
    d.line(ds, fill=220, width=7)
    for k, s in ((5, -1), (10, 1), (15, -1)):
        canh(d, ds[k][0], ds[k][1], 34, 18, s * math.pi / 2.4, 200)
# 840–1024 cánh sen úp, viền
for i in range(24):
    canh(d, (i + .5) * W / 24, 1010, 140, 78, -math.pi / 2, 90, 235)
    canh(d, (i + .5) * W / 24, 1010, 80, 34, -math.pi / 2, 210)
d.line((0, 850, W, 850), fill=240, width=6)
lam = np.asarray(dam.filter(ImageFilter.GaussianBlur(1.6)), dtype=float) / 255
loang = np.asarray(dam.filter(ImageFilter.GaussianBlur(7)), dtype=float) / 255
lam = np.clip((lam * .86 + loang * .22) * (.72 + .5 * nhieu(W, H, 64)), 0, 1)[..., None]
men = np.array([226, 229, 222]) - 14 * nhieu(W, H, 256)[..., None] * np.array([.6, .8, 1.4])
ran = np.abs(nhieu(W, H, 90, 3) - .5)  # rạn men
men = men - 24 * np.exp(-(ran / .004) ** 2)[..., None] * np.array([.8, 1, 1.2])
xanh = np.array([30, 52, 116]) * (.8 + .5 * nhieu(W, H, 40)[..., None])
anh(men * (1 - lam) + xanh * lam).save(RA / "tho_su.png")

# ---------- Gỗ chạm sơn son thếp vàng: 2048×1024 ----------
cao = Image.new("L", (W, H), 0)
d = ImageDraw.Draw(cao)
# 0–400 diềm trước kệ: sen giữa, mây hai bên
for y0, y1 in ((0, 26), (374, 400)):
    d.rectangle((0, y0, W, y1), fill=230)
hoi_van(d, 0, W, 44, 40, 190, 9)
sen(d, giua, 318, 170, 250, 70)
for s in (-1, 1):
    for k, (dx, y, r) in enumerate(((270, 230, 62), (520, 250, 54), (740, 220, 48), (920, 250, 40))):
        may(d, giua + s * dx, y, r, 22, 215, -s if k % 2 else s)
    for dx, y, g in ((190, 340, .3), (400, 330, -.4), (640, 325, .2), (850, 325, -.3)):
        canh(d, giua + s * dx, y, 90, 40, g if s > 0 else math.pi - g, 200, 60)
# 400–700 lưng kệ: song hoa thị
for i in range(17):
    for j in range(3):
        x, y = i * 128, 450 + j * 100
        for k in range(8):
            canh(d, x, y, 58, 26, math.tau * k / 8, 190 if k % 2 else 230, 60)
        d.ellipse((x - 14, y - 14, x + 14, y + 14), fill=250)
        d.rectangle((x + 58, y - 50, x + 70, y + 50), fill=140)
# 700–1024 chân, trụ: mây dọc và hồi văn
for i in range(6):
    may(d, 170 + i * 340, 800, 58, 20, 220, 1 if i % 2 else -1)
hoi_van(d, 0, W, 930, 50, 200, 10)
z = np.asarray(cao.filter(ImageFilter.GaussianBlur(3)), dtype=float) / 255
z = .6 * z + .4 * np.asarray(cao.filter(ImageFilter.GaussianBlur(9)), dtype=float) / 255
van_go = nhieu(W, 256, 48)
van_go = np.asarray(anh(van_go * 255).resize((W, H), Image.BICUBIC), dtype=float) / 255
son = np.array([92, 20, 14]) * (.7 + .5 * van_go[..., None])
thep = np.array([206, 150, 58]) * (.72 + .45 * nhieu(W, H, 24)[..., None])
cu_ = np.clip((z - .42) * 5 - 1.1 * np.clip(nhieu(W, H, 70) - .55, 0, 1) * 4, 0, 1)[..., None]  # vàng tróc
bui = np.clip(1 - 1.5 * np.asarray(cao.filter(ImageFilter.GaussianBlur(14)), dtype=float) / 255, 0, 1)[..., None]
mau = (son * (1 - cu_) + thep * cu_) * (1 - .35 * bui * (cu_ < .2))
anh(mau).save(RA / "tho_cham.png")
anh(z * 255).save(RA.parents[3] / "blender/nguon/tho_cham_cao.png")  # để chạm nổi thật trong Blender
gy, gx = np.gradient(z + .012 * nhieu(W, H, 6, 2))
n = np.dstack((-gx * 26, gy * 26, np.ones_like(gx)))
n /= np.linalg.norm(n, axis=2, keepdims=True)
anh((n * .5 + .5) * 255).save(RA / "tho_cham_nor.png")

# ---------- Gấm đỏ lót bát hương ----------
g_ = Image.new("L", (512, 512), 0)
d = ImageDraw.Draw(g_)
for i in range(3):
    for j in range(3):
        x, y = i * 256 + (128 if j % 2 else 0) - 64, j * 256
        for k in range(8):
            canh(d, x, y, 74, 34, math.tau * k / 8, 230, 40)
        d.ellipse((x - 100, y - 100, x + 100, y + 100), outline=200, width=7)
m = np.asarray(g_.filter(ImageFilter.GaussianBlur(1)), dtype=float)[..., None] / 255
soi_ = (.86 + .14 * ((np.indices((512, 512)).sum(0) // 2) % 3 / 2))[..., None]
anh((np.array([132, 18, 22]) * (1 - m) + np.array([204, 156, 66]) * m) * soi_).save(RA / "tho_gam.png")

# ---------- Vết ám khói trên tường ----------
w, h = 512, 1024
yy, xx = np.mgrid[0:h, 0:w]
t = 1 - yy / h
lech = (nhieu(w, h, 200) - .5) * .5
rong = .10 + .30 * t
a = np.exp(-(((xx / w - .5) + lech * t * .5) / rong) ** 2) * np.clip(t / .06, 0, 1) * np.clip((1 - t) / .55, 0, 1) * (.55 + .6 * nhieu(w, h, 120))
a[:, :40] *= np.linspace(0, 1, 40)
a[:, -40:] *= np.linspace(1, 0, 40)
Image.fromarray(np.dstack([np.full((h, w), v, np.uint8) for v in (34, 26, 18)] + [np.clip(a * 120, 0, 255).astype(np.uint8)])).save(RA / "tho_am_khoi.png")

# ---------- Rửa ảnh thờ ----------
if len(sys.argv) > 1:
    a = Image.open(sys.argv[1]).convert("L").filter(ImageFilter.GaussianBlur(1.1))
    w, h = a.size
    x = np.asarray(a, dtype=float) / 255
    x = np.clip((x - .03) / .80, 0, 1) ** .92
    x = x + .22 * (x - .5) * (1 - np.abs(2 * x - 1))  # đậm tương phản như giấy ảnh
    yy, xx = np.mgrid[0:h, 0:w]
    kc = np.hypot((xx / w - .5) / .62, (yy / h - .47) / .66)
    phai = np.clip((kc - .62) / .5, 0, 1) ** 1.6
    x = x * (1 - phai) + .84 * phai  # quanh người mờ dần ra trắng, kiểu ảnh thờ phóng từ ảnh thẻ
    hat = rng.normal(0, 1, (h, w))
    hat = (hat + np.roll(hat, 1, 0) + np.roll(hat, 1, 1) + np.roll(hat, (1, 1), (0, 1))) / 2
    x = x + hat * .040 * (1.1 - x)
    x = .055 + x * .86  # đen bạc đi
    mau = np.dstack((x * 255 * 1.0, x * 255 * .965, x * 255 * .885))
    o = np.clip(nhieu(w, h, 420) - .56, 0, 1) * 1.6 + .5 * np.clip(1 - np.minimum.reduce([xx, w - xx, yy, h - yy]) / 90, 0, 1) ** 2
    o = np.clip(o * (.6 + .8 * nhieu(w, h, 60)), 0, .6)[..., None] * np.clip((kc - .35) / .6, .12, 1)[..., None]  # mặt người thì còn rõ
    mau = mau * (1 - o) + mau * np.array([.90, .76, .54]) * o
    a = anh(mau)
    d = ImageDraw.Draw(a)
    for _ in range(26):  # chấm mốc, vết xước mảnh
        px, py, r = random.randint(0, w), random.randint(0, h), random.uniform(.8, 2.4)
        d.ellipse((px - r, py - r, px + r, py + r), fill=random.choice(((206, 196, 172), (96, 82, 64))))
    lop = a.copy()
    d = ImageDraw.Draw(lop)
    for _ in range(7):
        px, py, g = random.randint(0, w), random.randint(0, h), random.uniform(1.2, 1.9)
        dai = random.randint(30, 150)
        d.line((px, py, px + dai * math.cos(g), py + dai * math.sin(g)), fill=(214, 206, 186), width=1)
    Image.blend(a, lop, .5).save(RA / "tho_bo.jpg", quality=95)
