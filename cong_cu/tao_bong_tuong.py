"""Hình đứa trẻ hằn trên ống khói (Chồng ảnh 2) và vệt kéo bao trên sàn. Dùng làm Decal trong canh/anh_phu.gd.
python cong_cu/tao_bong_tuong.py -> game/models/tu_dung/anh/bong_dung.png, vet_keo.png, tay_tro.png, ung_tro.png. Cần numpy, Pillow.
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

RA = Path(__file__).resolve().parents[1] / "game/models/tu_dung/anh"
rng = np.random.default_rng(24)


def nhieu(w, h, o):
    """Nhiễu mềm 0..1, mỗi đốm cỡ o điểm ảnh."""
    a = Image.fromarray((rng.random((h // o + 2, w // o + 2)) * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC)
    return np.asarray(a, float) / 255


def ong(v, diem, day):
    for (x0, y0), (x1, y1), r0, r1 in zip(diem, diem[1:], day, day[1:]):
        for i in range(61):
            k = i / 60
            x, y, r = x0 + (x1 - x0) * k, y0 + (y1 - y0) * k, r0 + (r1 - r0) * k
            v.ellipse((x - r, y - r, x + r, y + r), fill=255)


def luu(hinh, ten, mau, nhoe):
    """Mép nhoè không đều, trong lòng loang lổ như muội bám không kín."""
    w, h = hinh.size
    a = np.asarray(hinh.filter(ImageFilter.GaussianBlur(nhoe)), float) / 255
    n = .6 * nhieu(w, h, 90) + .4 * nhieu(w, h, 22)
    a = np.clip((a - .32 * n) * 1.5, 0, 1) * (.62 + .38 * nhieu(w, h, 60))
    ra = np.zeros((h, w, 4), np.uint8)
    ra[..., :3] = np.clip(np.array(mau)[None, None] * (.75 + .5 * nhieu(w, h, 40))[..., None], 0, 255)
    ra[..., 3] = a * 255
    Image.fromarray(ra, "RGBA").save(RA / ten)


# Đứa trẻ co ro, hai tay ôm đầu, tóc rối; không cân hai bên cho giống người thật
W, H = 400, 800
a = Image.new("L", (W, H))
v = ImageDraw.Draw(a)
v.ellipse((146, 118, 250, 246), fill=255)
for _ in range(26):  # tóc
    g = rng.uniform(-2.9, -.2)
    c = (198 + 50 * np.cos(g), 178 + 58 * np.sin(g))
    ong(v, [c, (c[0] + rng.uniform(4, 26) * np.cos(g), c[1] + rng.uniform(4, 26) * np.sin(g) + 6)], [9, 2])
ong(v, [(196, 236), (194, 276)], [22, 26])
v.polygon([(152, 282), (240, 276), (262, 420), (280, 560), (236, 572), (190, 566), (138, 574), (128, 440)], fill=255)
ong(v, [(158, 296), (104, 296), (134, 196)], [21, 17, 12])
ong(v, [(236, 290), (290, 300), (252, 190)], [21, 17, 12])
ong(v, [(170, 560), (164, 660), (158, 752)], [24, 18, 14])
ong(v, [(226, 560), (238, 660), (224, 752)], [24, 18, 14])
luu(a, "bong_dung.png", (150, 130, 108), 7)

# Vệt kéo: hai rãnh chính, nhiều xước nhỏ, gạt tro sang hai bên
W, H = 384, 1536
a = np.zeros((H, W))
y = np.arange(H)
x = np.arange(W)[None]
for _ in range(34):
    c = W / 2 + rng.normal(0, 58) + 16 * np.sin(y / 240 + rng.uniform(0, .6)) + 5 * np.sin(y / 61 + rng.uniform(0, 6))
    dai = np.clip(np.sin(np.pi * np.clip((y - rng.uniform(-300, 500)) / rng.uniform(700, 1700), 0, 1)), 0, 1)
    a = np.maximum(a, np.exp(-((x - c[:, None]) / rng.uniform(3, 15)) ** 2) * dai[:, None] * rng.uniform(.35, 1))
a *= (.5 + .5 * nhieu(W, H, 20)) * np.clip(np.minimum(y, H - y) / 160, 0, 1)[:, None]
ra = np.zeros((H, W, 4), np.uint8)
ra[..., :3] = (150, 128, 106)
ra[..., 3] = np.clip(a, 0, 1) * 240
Image.fromarray(ra, "RGBA").save(RA / "vet_keo.png")

# Dấu tay và dấu ủng in trên tro: bản trắng của ảnh có sẵn, để nhuộm màu tro được
for cu, moi in (("dau_tay", "tay_tro"), ("dau_ung", "ung_tro")):
    i = Image.open(RA / f"{cu}.png").convert("RGBA").resize((256, 256) if cu == "dau_tay" else (256, 512), Image.LANCZOS)
    b = np.asarray(i).copy()
    b[..., :3] = 255
    Image.fromarray(b, "RGBA").save(RA / f"{moi}.png")
