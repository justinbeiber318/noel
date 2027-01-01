"""Bóng bốn đứa trẻ nắm tay nhau đổ trên tuyết (Title Screen, poster). Chân ở mép trên ảnh, đầu ở mép dưới; càng xa chân càng nhoè.
python cong_cu/tao_bong_tre.py -> game/giao_dien/tieu_de/bong_tre.png. Cần numpy, Pillow.
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

RA = Path(__file__).resolve().parents[1] / "game/giao_dien/tieu_de/bong_tre.png"
K, N = 1024, 1480  # cao, ngang
anh = Image.new("L", (N, K))
v = ImageDraw.Draw(anh)


def ong(p, q, a, b):
    """Khúc tay chân thuôn từ p (bán kính a) tới q (bán kính b)."""
    for i in range(41):
        t = i / 40
        x, y, r = p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t, a + (b - a) * t
        v.ellipse((x - r, y - r, x + r, y + r), fill=255)


# Tí 9 tuổi, Sóc 4, Na 7, Bo 6: (x, cao, váy)
TRE = [(240, 860, False), (590, 560, False), (900, 740, True), (1230, 660, False)]
tay = []
for x, h, vay in TRE:
    u = h / 100
    dau = 9.5 * u + 12
    ong((x - 7 * u, 8), (x - 6 * u, 40 * u), 3.6 * u, 5.2 * u)
    ong((x + 7 * u, 8), (x + 5 * u, 40 * u), 3.6 * u, 5.2 * u)
    v.polygon([(x - (17 if vay else 11.5) * u, 32 * u), (x + (17 if vay else 11.5) * u, 32 * u), (x + 10 * u, 74 * u), (x - 10 * u, 74 * u)], fill=255)
    ong((x - 8 * u, 73 * u), (x + 8 * u, 73 * u), 4.5 * u, 4.5 * u)
    ong((x, 74 * u), (x, 82 * u), 3.6 * u, 3.6 * u)
    c = h - dau
    v.ellipse((x - dau * .88, c - dau, x + dau * .88, c + dau), fill=255)
    if vay:  # hai bím tóc
        for s in (-1, 1):
            ong((x + s * dau * .8, c - dau * .1), (x + s * dau * 1.25, c - dau * 1.0), dau * .26, dau * .14)
    tay.append(((x - 11 * u, 71 * u), (x + 11 * u, 71 * u), u))
for a, b in zip(tay, tay[1:]):  # tay nắm tay
    gx, gy = (a[1][0] + b[0][0]) / 2, min(a[1][1], b[0][1]) * .66
    ong(a[1], (gx, gy), 3.4 * a[2], 2.6 * a[2])
    ong(b[0], (gx, gy), 3.4 * b[2], 2.6 * b[2])
ong(tay[0][0], (tay[0][0][0] - 34, 40 * tay[0][2]), 3.4 * tay[0][2], 2.6 * tay[0][2])
ong(tay[-1][1], (tay[-1][1][0] + 26, 40 * tay[-1][2]), 3.4 * tay[-1][2], 2.6 * tay[-1][2])

lop = [np.asarray(anh.filter(ImageFilter.GaussianBlur(r)), float) for r in (3, 8, 16, 26)]
y = np.linspace(0, 2.999, K)[:, None]
i = y.astype(int)
t = y - i
xep = np.stack(lop)
ra = np.take_along_axis(xep, np.broadcast_to(i, (K, N))[None], 0)[0] * (1 - t) + np.take_along_axis(xep, np.broadcast_to(i + 1, (K, N))[None], 0)[0] * t
ra *= np.linspace(.94, .62, K)[:, None]
den = np.zeros((K, N, 4), np.uint8)
den[..., :3] = (6, 11, 22)
den[..., 3] = ra
Image.fromarray(den, "RGBA").save(RA)
