"""Ảnh cho lớp hoang phế của nhà ông Lâm (canh/hoang_phe.gd): mạng nhện, vệt chảy, vết cào, vết loang, vạch đếm ngày, gương nứt, ảnh gia đình bị cào mất mặt.
python cong_cu/tao_hoang_phe.py -> game/models/tu_dung/anh/hoang/*. Cần numpy, Pillow.
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

RA = Path(__file__).resolve().parents[1] / "game/models/tu_dung/anh/hoang"
RA.mkdir(exist_ok=True)
rng = np.random.default_rng(1224)


def nhieu(w, h, o, lop=4):
    t = np.zeros((h, w))
    for k in range(lop):
        c = max(2, o >> k)
        a = Image.fromarray((rng.random((h // c + 3, w // c + 3)) * 255).astype(np.uint8))
        t += np.asarray(a.resize((w, h), Image.BICUBIC), float) / 255 / 2 ** k
    return (t - t.min()) / (t.max() - t.min())


def muot(a, b, x):
    x = np.clip((x - a) / (b - a), 0, 1)
    return x * x * (3 - 2 * x)


def luu(ten, mau, alpha):
    h, w = alpha.shape
    ra = np.zeros((h, w, 4), np.uint8)
    ra[..., :3] = np.clip(mau, 0, 255)
    ra[..., 3] = np.clip(alpha, 0, 1) * 255
    Image.fromarray(ra, "RGBA").save(RA / ten)


# ---------- Mạng nhện giăng góc: tâm ở góc trên trái, toả ra tam giác ----------
W = 1024
a = Image.new("L", (W, W))
v = ImageDraw.Draw(a)
tia = [np.radians(g) for g in np.linspace(1, 89, 11) + rng.uniform(-2.5, 2.5, 11)]
dai = [W * rng.uniform(.78, .97) for _ in tia]
for g, d in zip(tia, dai):
    v.line([(0, 0), (d * np.cos(g), d * np.sin(g))], fill=225, width=3)
for r in np.linspace(.1, .94, 19):
    for i in range(len(tia) - 1):
        if rng.random() < .16 + .25 * r ** 3:  # đứt
            continue
        r0, r1 = dai[i] * r * rng.uniform(.96, 1.04), dai[i + 1] * r * rng.uniform(.96, 1.04)
        p = np.array([r0 * np.cos(tia[i]), r0 * np.sin(tia[i])])
        q = np.array([r1 * np.cos(tia[i + 1]), r1 * np.sin(tia[i + 1])])
        m = (p + q) / 2 * .93
        t = np.linspace(0, 1, 12)[:, None]
        c = (1 - t) ** 2 * p + 2 * t * (1 - t) * m + t ** 2 * q
        v.line([tuple(x) for x in c], fill=int(rng.integers(150, 255)), width=1 if rng.random() < .5 else 2)
for _ in range(26):  # sợi buông, vón bụi
    g, r = rng.uniform(.1, 1.45), rng.uniform(.2, .8) * W
    x, y = r * np.cos(g), r * np.sin(g)
    v.line([(x, y), (x + rng.uniform(-20, 20), min(W, y + rng.uniform(40, 220)))], fill=120, width=2)
    k = rng.uniform(2, 6)
    v.ellipse((x - k, y - k, x + k, y + k), fill=210)
b = np.asarray(a, float) / 255
mo = np.asarray(a.filter(ImageFilter.GaussianBlur(7)), float) / 255
yy, xx = np.mgrid[0:W, 0:W] / W
goc = np.exp(-(xx ** 2 + yy ** 2) * 9)  # gần góc thì tơ dày đặc
luu("mang_nhen.png", np.array([158, 150, 136])[None, None] * (.8 + .4 * nhieu(W, W, 80))[..., None], b * .9 + mo * .9 + goc * .9 * nhieu(W, W, 50))

# ---------- Nước bẩn chảy từ trần xuống ----------
W, H = 768, 1024
al = np.zeros((H, W))
x = np.arange(W)[None]
y = np.arange(H)[:, None]
for _ in range(46):
    c, w, d = rng.normal(W / 2, W * .2), rng.uniform(2, 15), rng.beta(1.4, 2.2) * H
    lech = 5 * np.sin(y / rng.uniform(60, 150) + rng.uniform(0, 6))
    al = np.maximum(al, np.exp(-((x - c - lech) / (w * (1 - .5 * np.clip(y / max(d, 1), 0, 1)))) ** 2) * muot(d, d * .8, y) * rng.uniform(.4, 1))
n = nhieu(W, H, 180)
al = np.maximum(al, muot(.42, .7, n + .55 * np.exp(-y / 130) - .3 * np.abs(x / W - .5) * 2) * np.exp(-y / 300)) * (.55 + .45 * nhieu(W, H, 30))
al *= np.clip(np.minimum(x, W - x) / 90, 0, 1)
luu("vet_chay.png", np.array([17, 13, 9])[None, None] * (.7 + .9 * n)[..., None], al * .95)

# ---------- Vết loang khô: rìa đậm, lòng nhạt ----------
W = 1024
yy, xx = np.mgrid[0:W, 0:W] / W - .5
r = np.hypot(xx, yy) + (nhieu(W, W, 260) - .5) * .32
al = muot(.37, .33, r)
ria = np.exp(-((r - .335) / .016) ** 2) * .6
for _ in range(70):  # bắn quanh
    g, d, k = rng.uniform(0, 6.28), rng.uniform(.3, .49), rng.exponential(.006) + .002
    al = np.maximum(al, muot(k, k * .6, np.hypot(xx - d * np.cos(g), yy - d * np.sin(g))) * .9)
al = np.clip(al * (.5 + .45 * nhieu(W, W, 60)) + ria, 0, 1)
luu("vet_loang.png", np.array([44, 13, 8])[None, None] * (.45 + .9 * nhieu(W, W, 90))[..., None], al)

# ---------- Vết cào: bốn móng kéo dài, toạc gỗ ----------
W, H = 512, 1024
sau, sang = np.zeros((H, W)), np.zeros((H, W))
x = np.arange(W)[None]
y = np.arange(H)[:, None] / H
for luot in range(3):
    gx, gn = rng.uniform(-60, 60), rng.uniform(-70, 70)
    for i in range(4):
        c = W / 2 + gx + (i - 1.5) * 52 + gn * y + 9 * np.sin(y * 9 + i + luot)
        w = rng.uniform(3.5, 8) * np.sin(np.pi * np.clip((y - rng.uniform(.02, .12)) / rng.uniform(.6, .85), 0, 1)) + .01
        w = w * (.7 + .6 * nhieu(1, H, 20))
        sau = np.maximum(sau, np.exp(-((x - c) / w) ** 2) * (w > .8))
        sang = np.maximum(sang, np.exp(-((x - c - w * 1.5) / (w * .7)) ** 2) * (w > .8) * .65)
al = np.maximum(sau, sang * (.4 + .6 * nhieu(W, H, 14)))
k = (sau / np.maximum(1e-4, sau + sang))[..., None]
luu("vet_cao.png", np.array([8, 6, 4]) * k + np.array([128, 104, 78]) * (1 - k), al)

# ---------- Vạch đếm ngày khắc vào vữa ----------
W, H = 1024, 640
a = Image.new("L", (W, H))
v = ImageDraw.Draw(a)
for hang in range(4):
    for cum in range(7):
        if hang == 3 and cum > 3:
            break
        x0, y0 = 60 + cum * 134 + rng.uniform(-8, 8), 50 + hang * 145 + rng.uniform(-9, 9)
        so = 4 if not (hang == 3 and cum == 3) else 2
        for i in range(so):
            v.line([(x0 + i * 22 + rng.uniform(-3, 3), y0), (x0 + i * 22 + rng.uniform(-6, 6), y0 + rng.uniform(86, 108))], fill=255, width=int(rng.integers(3, 7)))
        if so == 4:
            v.line([(x0 - 14, y0 + 84 + rng.uniform(-9, 9)), (x0 + 84, y0 + 20 + rng.uniform(-9, 9))], fill=255, width=5)
b = np.asarray(a.filter(ImageFilter.GaussianBlur(1.3)), float) / 255
luu("dem_ngay.png", np.array([14, 11, 9])[None, None] * np.ones((H, W, 1)), b * (.5 + .5 * nhieu(W, H, 12)))

# ---------- Gương nứt ----------
W, H = 720, 1024
a = Image.new("L", (W, H))
v = ImageDraw.Draw(a)
c = np.array([W * .17, H * .2])  # lệch góc, để mặt người soi không bị che
gs = np.sort(rng.uniform(0, 6.28, 17))
nut = []
for g in gs:
    p, ds, h = c.copy(), [c.copy()], g
    for _ in range(40):
        h += rng.normal(0, .07)
        p = p + 34 * np.array([np.cos(h), np.sin(h)])
        ds.append(p.copy())
    nut.append(ds)
    v.line([tuple(q) for q in ds], fill=230, width=1)
for r in (2, 3, 5, 9):
    for i in range(len(nut)):
        if rng.random() < .4:
            v.line([tuple(nut[i][r]), tuple(nut[(i + 1) % len(nut)][r])], fill=170, width=1)
b = np.maximum(np.asarray(a, float), np.asarray(a.filter(ImageFilter.GaussianBlur(2.5)), float)) / 255
bui = muot(.5, .85, nhieu(W, H, 200)) * .5
yy, xx = np.mgrid[0:H, 0:W]
mep = np.minimum(np.minimum(xx, W - xx) / W, np.minimum(yy, H - yy) / H)
o = muot(.13, 0, mep + (nhieu(W, H, 70) - .5) * .1) * .9  # bạc thuỷ bong từ mép vào
al = np.maximum(np.maximum(b * .7, bui), o)
k = (b / np.maximum(.001, al))[..., None].clip(0, 1)
luu("guong_nut.png", np.array([120, 124, 120]) * k + np.array([30, 24, 17]) * (1 - k), al)


# ---------- Ảnh gia đình cũ, mặt bị cào nát hoặc đốt thủng ----------
def nguoi(v, x, y, c, ao, nu=False):
    """Hình người chụp thẳng: c là bề cao đầu."""
    vai = [(x + s * c * (.34 + .78 * np.sin(k * 1.57)), y + c * (.78 + .5 * (1 - np.cos(k * 1.57)))) for s in (-1, 1) for k in (np.linspace(1, 0, 9) if s < 0 else np.linspace(0, 1, 9))]
    v.polygon([(x - c * 1.3, y + c * 9)] + vai + [(x + c * 1.3, y + c * 9)], fill=ao)
    v.polygon([(x - c * .2, y + c * .4), (x + c * .2, y + c * .4), (x + c * .24, y + c * .85), (x - c * .24, y + c * .85)], fill=150)
    if nu:
        v.ellipse((x - c * .52, y - c * .62, x + c * .52, y + c * .72), fill=34)
    v.ellipse((x - c * .38, y - c * .52, x + c * .38, y + c * .52), fill=172)
    v.chord((x - c * .42, y - c * .6, x + c * .42, y + c * .25), 180, 360, fill=30)


def anh(ten, ds, chay=()):
    W = 1024
    nen = Image.fromarray((70 + 75 * nhieu(W, W, 400)).astype(np.uint8))
    v = ImageDraw.Draw(nen)
    for d in ds:
        nguoi(v, *d)
    a = np.asarray(nen.filter(ImageFilter.GaussianBlur(5)), float)
    yy, xx = np.mgrid[0:W, 0:W]
    for x, y, c, *_ in ds:  # mặt nhoè như người lắc đầu lúc chụp
        x0, y0, r = int(x), int(y), int(c * .75)
        o = a[y0 - r:y0 + r, x0 - r:x0 + r]
        m = np.mean([np.roll(o, k, 1) * (.55 if abs(k) > c * .2 else 1) for k in range(-int(c * .42), int(c * .42), 3)], 0)
        q = muot(1, .6, np.hypot(xx, yy)[:2 * r, :2 * r] * 0 + np.hypot(*np.mgrid[-r:r, -r:r]) / r)
        a[y0 - r:y0 + r, x0 - r:x0 + r] = o * (1 - q) + m * q
    a = a * (.75 + .4 * nhieu(W, W, 90)) + rng.normal(0, 7, (W, W))
    cao = Image.new("L", (W, W))
    vc = ImageDraw.Draw(cao)
    for x, y, c, *_ in ds:  # cào đi cào lại trên mặt
        for i in range(int(rng.integers(22, 34))):
            g = rng.normal(.9 if i % 3 else -.7, .28)
            d = c * rng.uniform(.3, .78)
            px, py = x + rng.normal(0, c * .13), y + rng.normal(0, c * .15)
            vc.line([(px - d * np.cos(g), py - d * np.sin(g)), (px + d * np.cos(g), py + d * np.sin(g))], fill=255, width=int(rng.integers(2, 6)))
    k = np.asarray(cao.filter(ImageFilter.GaussianBlur(.8)), float) / 255
    a = a * (1 - k * .8) + 178 * k * .8 * (.7 + .5 * nhieu(W, W, 16))
    mau = a[..., None] * np.array([1.0, .84, .62])
    o = muot(.55, .8, nhieu(W, W, 300))[..., None]  # ố nước
    mau = mau * (1 - .55 * o) + np.array([46, 30, 15]) * .55 * o
    for cx, cy, r in chay:
        yy, xx = np.mgrid[0:W, 0:W]
        q = np.hypot(xx - cx, yy - cy) / r + (nhieu(W, W, 120) - .5) * .7
        mau *= (.02 + .98 * muot(.8, 1.35, q))[..., None]
        mau += (np.exp(-((q - .95) / .06) ** 2) * 46)[..., None] * np.array([1, .5, .2])
    Image.fromarray(np.clip(mau * .8, 0, 255).astype(np.uint8)).save(RA / ten, quality=90)


anh("anh_1.jpg", [(330, 430, 150, 44, False), (660, 450, 140, 110, True)], [(665, 440, 84)])
anh("anh_2.jpg", [(520, 410, 210, 40, False)], [(545, 400, 120)])
anh("anh_3.jpg", [(300, 400, 118, 52, False), (500, 385, 122, 100, True), (700, 420, 112, 60, False), (410, 590, 84, 120, True), (600, 600, 78, 84, False)], [(300, 396, 62), (604, 596, 44)])
anh("anh_4.jpg", [(400, 480, 130, 110, True), (640, 500, 120, 60, False)], [(400, 470, 74)])
