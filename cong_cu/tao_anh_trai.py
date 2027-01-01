"""Biến ảnh chụp trại cháy trong game thành ảnh cũ trong tin nhắn của sếp. python cong_cu/tao_anh_trai.py <ảnh chụp>

Easter egg: ảnh in giờ 23:41 đêm 24, lửa còn đỏ. Người chụp có mặt ngay lúc cháy, dù sếp nói là "nghe bảo".
"""
import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont, ImageOps

GOC = Path(__file__).resolve().parents[1]
a = Image.open(sys.argv[1]).convert("L").resize((900, 600), Image.LANCZOS)
a = ImageOps.autocontrast(a, cutoff=1).filter(ImageFilter.GaussianBlur(.9))
mau = ImageOps.colorize(a, (24, 21, 22), (214, 206, 188), (112, 104, 96))
hat = Image.effect_noise((900, 600), 34).convert("RGB")
mau = Image.blend(mau, ImageChops.overlay(mau, hat), .5)
toi = Image.new("L", (900, 600), 0)
ImageDraw.Draw(toi).ellipse((-120, -110, 1020, 710), fill=255)
mau = Image.composite(mau, ImageChops.multiply(mau, Image.new("RGB", (900, 600), (105, 98, 92))), toi.filter(ImageFilter.GaussianBlur(110)))
# Trời đêm, lửa còn đỏ trong cửa và trên mép tường
xa = Image.linear_gradient("L").resize((900, 600))
mau = ImageChops.multiply(mau, Image.merge("RGB", [xa.point(lambda t, c=c: int(c + t * .26)) for c in (72, 70, 74)]))
lua = Image.new("L", (900, 600), 0)
v = ImageDraw.Draw(lua)
v.rectangle((500, 292, 574, 416), fill=255)
v.rectangle((312, 296, 366, 346), fill=210)
v.line([(414, 172), (480, 128), (516, 122), (560, 156), (622, 160), (684, 138)], fill=190, width=9)
v.line([(182, 288), (250, 284), (412, 288)], fill=150, width=7)
for r, c, k in ((46, (205, 78, 20), .75), (12, (255, 140, 42), .8)):
    g = lua.filter(ImageFilter.GaussianBlur(r)).point(lambda t, k=k: min(255, int(t * k * (2.2 if r > 20 else 1))))
    mau = ImageChops.screen(mau, Image.composite(Image.new("RGB", (900, 600), c), Image.new("RGB", (900, 600)), g))
khoi = Image.effect_noise((60, 40), 120).resize((900, 600), Image.BICUBIC).filter(ImageFilter.GaussianBlur(14))
cot = Image.new("L", (900, 600), 0)
ImageDraw.Draw(cot).polygon([(420, 150), (690, 150), (860, 0), (470, 0)], fill=150)
mau = Image.composite(ImageChops.multiply(mau, Image.merge("RGB", [khoi] * 3)), mau, cot.filter(ImageFilter.GaussianBlur(28)))
ImageDraw.Draw(mau).text((872, 574), "24 12 2006  23:41", font=ImageFont.truetype(str(GOC / "game/giao_dien/font/PatrickHand-Regular.ttf"), 34), fill=(226, 128, 46), anchor="rs")
mau.save(GOC / "game/models/tu_dung/anh/trai_cu.jpg", quality=86)
