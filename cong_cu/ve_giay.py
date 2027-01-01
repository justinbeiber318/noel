"""Đồ nghề vẽ giấy tờ: vẽ gấp đôi, làm cũ, đóng dấu. Dùng bởi tao_anh_phong.py (phòng trọ) và tao_anh_lam.py (nhà ông Lâm)."""
import math
import random
from pathlib import Path

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

GOC = Path(__file__).resolve().parents[1]
RA = GOC / "game/models/tu_dung/anh"
INTER = "C:/Program Files/Blender Foundation/Blender 5.3/5.3/datafiles/fonts/Inter.woff2"
TAY = str(GOC / "game/giao_dien/font/PatrickHand-Regular.ttf")
K = 2  # giấy tờ vẽ gấp đôi: bản lớn để phóng lên màn hình, bản nhỏ dán vào tấm ảnh chung


def f(c, tay=False):
    return ImageFont.truetype(TAY if tay else INTER, int(c * K))


class Ve:
    """ImageDraw nhân mọi toạ độ với K."""
    def __init__(self, anh):
        self.d = ImageDraw.Draw(anh)

    def __getattr__(self, ten):
        def lon(v):
            return tuple(lon(x) for x in v) if isinstance(v, (tuple, list)) else v * K

        def goi(cho, *a, **k):
            if "width" in k:
                k["width"] = int(k["width"] * K)
            if ten == "rounded_rectangle":
                a = (a[0] * K, *a[1:])
            return getattr(self.d, ten)(lon(cho), *a, **k)
        return goi


def to(w, h, mau):
    return Image.new("RGB", (w * K, h * K), mau)


def nhieu(co, o, manh):
    w, h = co
    return Image.effect_noise((max(2, w // o), max(2, h // o)), manh).resize(co, Image.BICUBIC)


def cu(anh, muc=.3, gap=(), mau=(170, 134, 84)):
    """Giấy cũ: thớ giấy, ố từ mép vào, vài đốm mốc, nếp gấp. gap = [("ngang"|"doc", vị trí 0–1)]."""
    w, h = anh.size
    a = np.asarray(anh, dtype=float)
    yy, xx = np.mgrid[0:h, 0:w]
    may = sum(np.asarray(nhieu((w, h), 220 >> k, 90), dtype=float) / 2 ** k for k in range(4)) / 1.875
    may = (may - may.min()) / (may.max() - may.min())
    mep = np.minimum.reduce([xx, w - 1 - xx, yy, h - 1 - yy]) / (.16 * min(w, h))
    o = np.clip(muc * (1.5 * np.clip(1 - mep, 0, 1) ** 2 * (.35 + may) + .55 * np.clip(may - .5, 0, 1) * 2), 0, .85)
    for _ in range(int(26 * muc)):  # đốm mốc
        x, y, r = random.randint(0, w), random.randint(0, h), random.uniform(3, 11)
        o = np.maximum(o, .5 * np.exp(-((xx - x) ** 2 + (yy - y) ** 2) / (r * r)))
    o = o[..., None]
    a = a * (1 - o) + a * np.array(mau) / 200 * o
    tho = np.asarray(nhieu((w, h), 1, 60), dtype=float) - 128
    tho2 = np.asarray(nhieu((w, h), 5, 60), dtype=float) - 128
    a *= (1 + tho * .0004 + tho2 * .00025)[..., None]
    for chieu, cho in gap:
        q = (yy - cho * h if chieu == "ngang" else xx - cho * w) + tho2 * .02
        a *= (1 - .20 * np.exp(-(q / 2.4) ** 2) + .07 * np.exp(-((q - 5) / 4) ** 2) - .06 * np.exp(-np.abs(q) / 40) * (q < 0))[..., None]
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))


def dau_moc(anh, x, y, r, dong, mau=(190, 30, 36), nghieng=-14):
    """Con dấu tròn đỏ, mực không đều, đóng hơi lệch."""
    s = int(r * K * 2.3)
    m = Image.new("L", (s, s), 0)
    d = ImageDraw.Draw(m)
    c = s / 2
    for q, w in ((r, 5), (r * .92, 2), (r * .60, 3)):
        d.ellipse((c - q * K, c - q * K, c + q * K, c + q * K), outline=255, width=w * K)
    chu = dong[0]
    for i, ch in enumerate(chu):  # chữ chạy quanh vành
        g = -200 + 220 * i / max(1, len(chu) - 1)
        o = Image.new("L", (s, s), 0)
        ImageDraw.Draw(o).text((c, c - r * .76 * K), ch, font=f(r * .24), fill=255, anchor="mm")
        m = ImageChops.lighter(m, o.rotate(-(g + 90), center=(c, c), resample=Image.BICUBIC))
    d = ImageDraw.Draw(m)
    for i, ch in enumerate(dong[1:]):
        d.text((c, c + (i - (len(dong) - 2) / 2) * r * .3 * K), ch, font=f(r * .22), fill=255, anchor="mm")
    m = m.rotate(nghieng, resample=Image.BICUBIC)
    m = ImageChops.multiply(m, nhieu((s, s), 6, 120).point(lambda v: min(255, max(0, int((v - 20) * 3.2)))))
    anh.paste(Image.new("RGB", (s, s), mau), (int(x * K - c), int(y * K - c)), m)
