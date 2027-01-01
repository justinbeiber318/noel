"""Dấu ủng dính tuyết của lão (game/canh/chuyen_la.gd). Trắng, trong suốt ở rãnh đế. Cần Pillow và numpy. python cong_cu/tao_dau_ung.py"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

W, H = 512, 1024
rng = np.random.default_rng(24)
m = Image.new("L", (W, H))
d = ImageDraw.Draw(m)
d.polygon([(150, 250), (185, 120), (255, 60), (330, 75), (385, 150), (405, 290), (385, 450), (345, 600), (190, 600), (165, 430)], fill=255)  # mũi và thân đế
d.rounded_rectangle((180, 690, 350, 950), 70, fill=255)  # gót
m = m.filter(ImageFilter.GaussianBlur(16)).point(lambda v: 255 if v > 127 else 0)
d = ImageDraw.Draw(m)
for y in range(110, 600, 62):  # rãnh đế hình chữ V
    d.line(((120, y + 46), (270, y), (430, y + 46)), fill=0, width=17)
for y in range(740, 930, 52):
    d.line(((150, y), (380, y)), fill=0, width=16)
a = np.asarray(m.filter(ImageFilter.GaussianBlur(4))).astype(np.float32) / 255
n = sum(np.asarray(Image.fromarray(rng.random((H // c + 2, W // c + 2)).astype(np.float32)).resize((W, H), Image.BICUBIC)) * w for c, w in ((90, .45), (26, .3), (7, .25)))
a *= np.clip((n - .33) * 4.2, 0, 1) * .95  # tuyết bám chỗ dày chỗ mất
Image.fromarray(np.dstack([np.full((H, W, 3), 255), a * 255]).astype(np.uint8)).save(Path(__file__).resolve().parents[1] / "game/models/tu_dung/anh/dau_ung.png")
