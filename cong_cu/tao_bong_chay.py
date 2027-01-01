"""Bóng một đứa trẻ đang chạy, dùng làm Decal trên vách cuối hành lang (hu_vat.gd). Chỉ là hình bóng mờ.
python cong_cu/tao_bong_chay.py -> game/models/tu_dung/anh/bong_chay.png
"""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

GOC = Path(__file__).resolve().parents[1]
W, H = 760, 960
a = Image.new("L", (W, H), 0)
d = ImageDraw.Draw(a)


def chi(diem, day):
    """Tay chân: nét thon dần."""
    for (x0, y0), (x1, y1), r0, r1 in zip(diem, diem[1:], day, day[1:]):
        for i in range(61):
            k = i / 60
            x, y, r = x0 + (x1 - x0) * k, y0 + (y1 - y0) * k, r0 + (r1 - r0) * k
            d.ellipse((x - r, y - r, x + r, y + r), fill=255)


d.ellipse((365, 70, 545, 270), fill=255)                                   # đầu, chúi về trước
d.polygon([(372, 130), (350, 205), (385, 250), (420, 90)], fill=255)        # tóc hất ra sau
chi([(435, 260), (415, 320)], [34, 48])
chi([(415, 330), (385, 450), (365, 560)], [74, 80, 88])                     # thân áo rộng
chi([(430, 340), (530, 420), (615, 365)], [32, 25, 18])                     # tay trước
chi([(395, 340), (275, 415), (205, 510)], [32, 25, 18])                     # tay sau
chi([(385, 590), (505, 660), (490, 800), (560, 815)], [54, 40, 26, 20])     # chân trước
chi([(355, 590), (290, 715), (150, 745), (130, 690)], [54, 38, 25, 20])     # chân sau
a = a.filter(ImageFilter.GaussianBlur(17)).point(lambda v: int(v * .93))
ra = Image.new("RGBA", (W, H), (0, 0, 0, 0))
ra.putalpha(a)
ra.resize((W // 2, H // 2), Image.LANCZOS).save(GOC / "game/models/tu_dung/anh/bong_chay.png")
