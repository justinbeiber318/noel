"""Vẽ tờ lịch treo tường tháng 12/2021, dừng ở ngày 23, ngày 24 khoanh tròn."""
import calendar
import random
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

GOC = Path(__file__).resolve().parents[1]
FONT = str(GOC / "game/giao_dien/font/PatrickHand-Regular.ttf")
random.seed(24)
W, H = 768, 1088
anh = Image.new("RGB", (W, H), (206, 196, 170))
ve = ImageDraw.Draw(anh)
f = lambda c: ImageFont.truetype(FONT, c)  # noqa: E731
muc = (52, 58, 66)
ve.rectangle((0, 0, W, 70), fill=(70, 78, 84))
ve.text((W / 2, 180), "THÁNG 12", font=f(130), fill=muc, anchor="mm")
ve.text((W / 2, 285), "2021", font=f(76), fill=muc, anchor="mm")
o = (W - 80) / 7
for i, t in enumerate(("T2", "T3", "T4", "T5", "T6", "T7", "CN")):
    ve.text((40 + o * (i + .5), 380), t, font=f(44), fill=(104, 100, 92), anchor="mm")
for h, tuan in enumerate(calendar.Calendar(0).monthdayscalendar(2021, 12)):
    for c, n in enumerate(tuan):
        if not n:
            continue
        x, y = 40 + o * (c + .5), 475 + h * 118
        ve.text((x, y), str(n), font=f(66), fill=muc, anchor="mm")
        if n < 24:
            j = lambda: random.uniform(-7, 7)  # noqa: E731
            ve.line((x - 32 + j(), y + 28 + j(), x + 32 + j(), y - 28 + j()), fill=(36, 48, 88), width=6)
        elif n == 24:
            for k in range(3):
                ve.ellipse((x - 44 + k * 3, y - 42 + k * 2, x + 42 - k * 2, y + 42 + k * 3), outline=(36, 48, 88), width=5)
nhieu = Image.effect_noise((W // 8, H // 8), 60).resize((W, H)).filter(ImageFilter.GaussianBlur(14))
anh = Image.composite(anh, Image.new("RGB", (W, H), (128, 106, 74)), nhieu.point(lambda v: min(255, int(150 + v * .75))))
anh.save(GOC / "game/models/tu_dung/anh/lich.png")
