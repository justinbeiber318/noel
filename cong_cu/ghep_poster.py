"""Ghép poster và icon từ ảnh chụp của cong_cu/chup_poster.gd, cùng logo và gương mặt với Title Screen.
python cong_cu/ghep_poster.py <thư mục tạm> -> quang_ba/poster.png, poster_en.png; game/giao_dien/tieu_de/icon.png, icon.ico, man_cho.png. Cần numpy, Pillow.
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter, ImageFont

GOC = Path(__file__).resolve().parents[1]
TD = GOC / "game/giao_dien/tieu_de"
TAM = Path(sys.argv[1])
CAU = {"poster": "Đêm nay, ông già Noel không tới để tặng quà.", "poster_en": "Tonight, Santa isn't here to bring gifts."}


def chu_gian(anh, y, chu, co, gian, mau):
    """Một dòng chữ thưa ở giữa."""
    f = ImageFont.truetype(str(GOC / "game/giao_dien/font/Lora.ttf"), co)
    rong = sum(f.getlength(c) + gian for c in chu) - gian
    x = (anh.width - rong) / 2
    v = ImageDraw.Draw(anh)
    for c in chu:
        v.text((x, y), c, font=f, fill=mau, anchor="ls")
        x += f.getlength(c) + gian


nen = Image.open(TAM / "poster_nen.png").convert("RGB")
R, C = nen.size
y = np.linspace(0, 1, C)[:, None, None]
toi = 1 - .80 * np.clip((y - .74) / .20, 0, 1) ** 1.2  # chân poster tối dần cho chữ
nen = Image.fromarray((np.asarray(nen, float) * toi).astype(np.uint8))


def lay_logo(ten, rong):
    l = Image.open(TD / f"{ten}.png")
    return l.resize((rong, int(rong * l.height / l.width)), Image.LANCZOS)


(GOC / "quang_ba").mkdir(exist_ok=True)
for ten, cau in CAU.items():
    p = nen.copy()
    logo = lay_logo(ten.replace("poster", "logo"), int(R * .80))
    p.paste(logo, ((R - logo.width) // 2, int(C * .925) - logo.height), logo)
    chu_gian(p, int(C * .962), cau, 50, 5, (206, 212, 220))
    p.save(GOC / "quang_ba" / f"{ten}.png")

# Icon: cắt sát mặt nạ, nền xanh đêm, góc bo; nhỏ tới 16 px vẫn ra hai mắt cười và vết nứt
K = 1024
mat = Image.open(TAM / "mat.png").convert("RGBA")
n = mat.width
mat = mat.crop((int(n * .24), int(n * .24), int(n * .76), int(n * .76))).resize((K, K), Image.LANCZOS)
yy, xx = np.mgrid[0:K, 0:K] / K - .5
d = np.clip(1 - np.hypot(xx, yy + .05) * 1.5, 0, 1)[..., None]
ic = Image.fromarray((np.array((9, 17, 30)) + d * np.array((52, 74, 98))).astype(np.uint8)).convert("RGBA")
ic.alpha_composite(mat)
ic = ImageEnhance.Contrast(ImageEnhance.Brightness(ic.convert("RGB")).enhance(1.25)).enhance(1.12).convert("RGBA")
bo = Image.new("L", (K, K))
ImageDraw.Draw(bo).rounded_rectangle((0, 0, K - 1, K - 1), 190, fill=255)
ic.putalpha(bo)
ic.resize((256, 256), Image.LANCZOS).save(TD / "icon.png")
co = [256, 128, 64, 48, 32, 24, 16]
cac = [ic.resize((c, c), Image.LANCZOS).filter(ImageFilter.UnsharpMask(1, 60 if c < 65 else 0, 0)) for c in co]
cac[0].save(TD / "icon.ico", sizes=[(c, c) for c in co], append_images=cac[1:])

# Màn chờ lúc mở game: logo giữa nền đen, trùng khung đầu của Title Screen
cho = Image.new("RGB", (1920, 1080))
l = lay_logo("logo", 900)
cho.paste(l, ((1920 - 900) // 2, (1080 - l.height) // 2), l)
cho.save(TD / "man_cho.png")
