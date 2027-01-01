"""Các bản ma của ảnh thờ bố Hạ An, dùng trong cảnh thắp hương (game/canh/thap_huong.gd).
tho_bo_1: mắt hoá đen. tho_bo_2: mắt chảy máu. tho_bo_3: mặt cháy sém há toác miệng. tho_bo_dau: đầu cắt rời để lao vào mắt.
tho_bo_4: ảnh thường, mặt kính phản chiếu một bóng mũ đỏ đứng sau lưng (cần ảnh lão nền đen làm tham số).
Cần Pillow và numpy. python cong_cu/tao_anh_ma.py [ảnh lão nền đen.png]
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

RA = Path(__file__).resolve().parents[1] / "game/models/tu_dung/anh"
A = np.asarray(Image.open(RA / "tho_bo.jpg").convert("RGB")).astype(np.float32)
H, W = A.shape[:2]
K = W / 750  # toạ độ dưới đây đo trên bản xem rộng 750
MAT = [(297 * K, 382 * K), (452 * K, 382 * K)]
MX, MY, MW, HA = 375 * K, 547 * K, 98 * K, 215.0  # giữa môi, nửa bề rộng miệng, độ há
rng = np.random.default_rng(6)
yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)


def nhieu(o, lop=5):
    t = 0
    for k in range(lop):
        c = max(2, o >> k)
        a = rng.random((H // c + 2, W // c + 2)).astype(np.float32)
        t = t + np.asarray(Image.fromarray(a).resize((W, H), Image.BICUBIC)) / 2 ** k
    return (t - t.min()) / (t.max() - t.min())


def muot(a, b, x):
    x = np.clip((x - a) / (b - a), 0, 1)
    return x * x * (3 - 2 * x)


def mo(m, r):
    return np.asarray(m.filter(ImageFilter.GaussianBlur(r))).astype(np.float32) / 255


def hoc_mat(a, rx, ry):
    n = nhieu(20)
    for x, y in MAT:
        d = np.hypot((xx - x) / rx, (yy - y) / ry)
        q = (1 - muot(.55, 1.15, d + (n - .5) * .35))[..., None]
        a = (a * (1 - q) + np.array([5, 3, 3]) * q) * (1 - (1 - muot(.6, 2.6, d)) * .55)[..., None]
    return a


def dom_mat(a, mau, to):
    for x, y in MAT:
        a = a + np.exp(-((xx - x) ** 2 + (yy - y) ** 2) / to)[..., None] * np.array(mau)
    return a


def chay_mau(a, dai, day, mau, nguon, seed, chan=None):
    """Máu rỏ thành dòng. nguon: (x, y, lan ngang, số dòng). chan: chỗ không có da để bám."""
    r = np.random.default_rng(seed)
    m = Image.new("L", (W, H))
    d = ImageDraw.Draw(m)
    for x0, y0, lan, n in nguon:
        for _ in range(n):
            x, y, w, dai_, v = x0 + r.uniform(-lan, lan), y0, r.uniform(.3, 1) * day, dai * r.uniform(.3, 1), 0.0
            while y < y0 + dai_ and not (chan is not None and chan[min(H - 1, int(y)), int(np.clip(x, 0, W - 1))]):
                v = v * .93 + r.normal(0, .10)
                x, y = x + v, y + 2
                ww = w * (1 - .55 * (y - y0) / dai_)
                d.ellipse((x - ww, y - ww, x + ww, y + ww), fill=255)
            d.ellipse((x - w * .9, y - w * 1.3, x + w * .9, y + w * 1.1), fill=255)
    q = mo(m, 1.3)
    bong = mo(m.transform((W, H), Image.AFFINE, (1, 0, 2.5, 0, 1, 2.5)), 2.2)
    a = a * (1 - .93 * q[..., None]) + np.array(mau) * .93 * q[..., None]
    return a + (np.clip(q - bong, 0, 1) * 90)[..., None] * np.array([1, .5, .45])


def luu(a, ten):
    Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(RA / ten, quality=93)


luu(hoc_mat(A.copy(), 40, 27), "tho_bo_1.jpg")
a = dom_mat(hoc_mat(A * .86, 46, 34), (230, 190, 160), 10)
luu(chay_mau(a, 430, 7.5, (62, 4, 3), [(x, y + 18, 30, 6) for x, y in MAT], 3), "tho_bo_2.jpg")

# ---- Há toác: kéo hàm dưới xuống, vén môi trên lên ----
goc = hoc_mat(A.copy(), 60, 50)
u = np.clip(np.abs(xx - MX) / MW, 0, 1)
ho, ven = HA * (1 - u ** 2.4) ** .75, 28 * (1 - u ** 2)
tren = MY - ven
trong = (yy >= tren) & (yy < MY + ho) & (u < 1)
sy = np.where(yy < tren, np.where(yy > MY - 170, MY - 170 + (yy - MY + 170) * 170 / (170 - ven), yy), MY + (yy - MY - ho) * (H - 1 - MY) / (H - 1 - MY - ho))
sx = xx + (xx - MX) * .10 * np.exp(-((yy - MY - 90) / 130) ** 2)  # má hóp
yi, xi = np.clip(sy, 0, H - 2), np.clip(sx, 0, W - 2)
y0, x0 = yi.astype(int), xi.astype(int)
fy, fx = (yi - y0)[..., None], (xi - x0)[..., None]
b = (goc[y0, x0] * (1 - fx) + goc[y0, x0 + 1] * fx) * (1 - fy) + (goc[y0 + 1, x0] * (1 - fx) + goc[y0 + 1, x0 + 1] * fx) * fy
# Da chết: xám, loang, lỗ chỗ sém; quanh miệng và mắt sẫm hẳn
n1, n2, n3 = nhieu(170, 6), nhieu(44, 5), nhieu(9, 3)
mat = 1 - muot(.80, 1.12, np.hypot((xx - MX) / (200 * K), (yy - 500 * K) / (360 * K)))
sem = muot(.42, .74, n1 * .6 + n2 * .4) * mat
b = b * .25 + b.mean(-1, keepdims=True) * np.array([.80, .76, .69]) * .75
b = (b - 90) * 1.25 + 80  # gắt hơn ảnh gốc
b = b * (1 - sem * (.55 + .4 * n3))[..., None] + (sem * n2 * 16)[..., None] * np.array([1, .45, .3])
quanh = np.exp(-np.clip(np.hypot((xx - MX) / MW, (yy - MY - 80) / 150) - 1, 0, 9) * 3.2)
b = b * (1 - .6 * quanh * (.5 + .5 * n2))[..., None]
# Khoang miệng và răng
q = mo(Image.fromarray((trong * 255).astype(np.uint8)), 2.5)[..., None]
sau = np.clip((yy - tren) / (ho + ven + 1), 0, 1)
b = b * (1 - q) + np.stack([6 + 34 * (1 - u) * sau ** 3, 2 + 3 * sau, 2 + 2 * sau], -1) * q
T = Image.new("RGBA", (W * 2, H * 2))
d = ImageDraw.Draw(T)
r = np.random.default_rng(9)
for tr in (1, 0):
    x = MX - MW * .76
    while x < MX + MW * .72:
        w = r.uniform(16, 23)
        c = x + w / 2
        uu = min(1, abs(c - MX) / MW)
        y = MY - 28 * (1 - uu ** 2) - 4 if tr else MY + HA * (1 - uu ** 2.4) ** .75 + 5
        dai = r.uniform(26, 46) * (1 - .45 * uu) * (1 if tr else -.8)
        if r.random() > .12:
            s = r.uniform(.42, .78) * (1 - .55 * uu) * (1 if tr else .7)
            p = [(x + .5, y), (x + w - .5, y), (x + w - 2 + r.uniform(-2, 1), y + dai * .8), (c + r.uniform(-4, 4), y + dai), (x + 2 + r.uniform(-1, 2), y + dai * .8)]
            d.polygon([(i * 2, j * 2) for i, j in p], fill=tuple(int(v * s) for v in (200, 172, 122)) + (255,))
        x += w
t = np.asarray(T.resize((W, H), Image.LANCZOS).filter(ImageFilter.GaussianBlur(1))).astype(np.float32)
q = t[..., 3:] / 255
b = b * (1 - q) + t[..., :3] * (.35 + .65 * np.clip(n3 * 1.5, 0, 1))[..., None] * q
b = chay_mau(b, 480, 8, (46, 3, 2), [(x + dx, y + 34, 34, 9) for (x, y), dx in zip(MAT, (-12, 12))], 5, trong)
b = chay_mau(b, 230, 6, (44, 3, 2), [(MX, MY + HA + 4, 66, 13)], 8)
b = dom_mat(b, (255, 130, 80), 18)
luu(b, "tho_bo_3.jpg")

VIEN = [(375, 112), (440, 132), (510, 172), (548, 240), (546, 330), (566, 385), (558, 440), (540, 482), (520, 530), (500, 620), (468, 700), (430, 765), (375, 790),
        (325, 770), (285, 690), (258, 610), (226, 530), (206, 482), (190, 440), (186, 390), (204, 345), (200, 240), (236, 176), (305, 132)]
m = Image.new("L", (W, H))
ImageDraw.Draw(m).polygon([(x * K, y * K) for x, y in VIEN], fill=255)
al = np.clip(mo(m.filter(ImageFilter.MinFilter(9)), 9), 0, 1) * (1 - muot(960, 1060, yy) * .9)
Image.fromarray(np.dstack([np.clip(b * (.25 + .75 * al[..., None]), 0, 255), al * 255]).astype(np.uint8)).save(RA / "tho_bo_dau.png")

if len(sys.argv) > 1:  # bóng trong kính: lão đứng chếch sau vai, cộng sáng lên ảnh thường đã dìm bớt
    lao = Image.open(sys.argv[1]).convert("RGB")
    co = 900 / lao.height
    lao = lao.resize((int(lao.width * co), 900), Image.LANCZOS)
    nen = Image.new("RGB", (W, H))
    nen.paste(lao, (W - int(lao.width * .76), H - 900))
    lao = np.asarray(nen.filter(ImageFilter.GaussianBlur(3))).astype(np.float32)
    che = np.asarray(nen.convert("L").point(lambda v: 255 if v > 6 else 0).filter(ImageFilter.GaussianBlur(14))).astype(np.float32)[..., None] / 255
    luu(A * .55 * (1 - .62 * che) + lao * np.array([.8, .62, .6]), "tho_bo_4.jpg")
