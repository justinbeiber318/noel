"""Biến ảnh chụp trại cháy trong game thành ảnh cũ trong tin nhắn của sếp. python cong_cu/tao_anh_trai.py <ảnh chụp>"""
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
ImageDraw.Draw(mau).text((872, 574), "25 12 2006", font=ImageFont.truetype(str(GOC / "game/giao_dien/font/PatrickHand-Regular.ttf"), 34), fill=(226, 128, 46), anchor="rs")
mau.save(GOC / "game/models/tu_dung/anh/trai_cu.jpg", quality=86)
