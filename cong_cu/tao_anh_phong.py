"""Vẽ giấy tờ, gạch, vải cho phòng trọ của Hạ An. Chạy: python cong_cu/tao_anh_phong.py
Chữ in dùng Inter (OFL, có sẵn trong Blender), chữ tay dùng Patrick Hand (OFL).
"""
import math
import random
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

GOC = Path(__file__).resolve().parents[1]
RA = GOC / "game/models/tu_dung/anh"
INTER = "C:/Program Files/Blender Foundation/Blender 5.3/5.3/datafiles/fonts/Inter.woff2"
TAY = str(GOC / "game/giao_dien/font/PatrickHand-Regular.ttf")
random.seed(24)


def f(c, tay=False):
    return ImageFont.truetype(TAY if tay else INTER, c)


def nhieu(co, o, manh):
    w, h = co
    return Image.effect_noise((max(2, w // o), max(2, h // o)), manh).resize(co, Image.BICUBIC)


def cu(anh, mau=(150, 126, 88), muc=.35):
    """Ố giấy theo mảng."""
    n = nhieu(anh.size, 60, 90).filter(ImageFilter.GaussianBlur(12)).point(lambda v: int(max(0, v - 90) * muc * 2))
    return Image.composite(Image.new("RGB", anh.size, mau), anh, n)


atlas = Image.new("RGB", (2048, 2048), (200, 196, 186))


def dan(anh, x, y):
    atlas.paste(anh, (x, y))


# Giấy khen, bạc màu
a = Image.new("RGB", (1024, 720), (236, 224, 190))
d = ImageDraw.Draw(a)
for i, m in ((18, (176, 60, 44)), (34, (204, 160, 74)), (44, (176, 60, 44))):
    d.rectangle((i, i, 1023 - i, 719 - i), outline=m, width=7 if i != 34 else 4)
for cx, cy in ((80, 80), (944, 80), (80, 640), (944, 640)):
    for k in range(12):
        g = math.tau * k / 12
        d.ellipse((cx + 24 * math.cos(g) - 9, cy + 24 * math.sin(g) - 9, cx + 24 * math.cos(g) + 9, cy + 24 * math.sin(g) + 9), fill=(196, 112, 60))
d.text((512, 150), "GIẤY KHEN", font=f(92), fill=(170, 40, 32), anchor="mm")
d.text((512, 245), "Tòa soạn trao tặng", font=f(30), fill=(70, 58, 48), anchor="mm")
d.text((512, 330), "Hạ An", font=f(96, True), fill=(38, 44, 84), anchor="mm")
d.text((512, 425), "PHÓNG VIÊN TRẺ TRIỂN VỌNG", font=f(42), fill=(170, 40, 32), anchor="mm")
d.text((512, 485), "Năm 2022", font=f(32), fill=(70, 58, 48), anchor="mm")
d.ellipse((690, 520, 830, 660), outline=(190, 50, 50), width=6)
d.text((760, 625), "Quân", font=f(66, True), fill=(38, 44, 84), anchor="mm")
dan(cu(Image.blend(a, Image.new("RGB", a.size, (225, 214, 188)), .3)), 0, 0)

# Phiếu thu viện phí
a = Image.new("RGB", (560, 800), (238, 236, 228))
d = ImageDraw.Draw(a)
den = (48, 50, 58)
d.text((280, 60), "PHIẾU THU VIỆN PHÍ", font=f(38), fill=den, anchor="mm")
d.text((280, 104), "Khoa Ung bướu", font=f(24), fill=den, anchor="mm")
for i, (t, s) in enumerate((("Giường bệnh", "2.100.000"), ("Thuốc truyền", "9.850.000"), ("Xét nghiệm", "1.750.000"), ("Vật tư", "900.000"))):
    y = 190 + i * 64
    d.text((40, y), t, font=f(27), fill=den, anchor="lm")
    d.text((520, y), s, font=f(27), fill=den, anchor="rm")
    d.line((40, y + 30, 520, y + 30), fill=(170, 170, 170), width=2)
d.text((40, 480), "Còn phải nộp", font=f(30), fill=den, anchor="lm")
d.text((520, 480), "14.600.000", font=f(40), fill=(176, 36, 36), anchor="rm")
d.rounded_rectangle((90, 560, 470, 650), 10, outline=(190, 44, 44), width=6)
d.text((280, 605), "CHƯA THANH TOÁN", font=f(32), fill=(190, 44, 44), anchor="mm")
d.text((280, 715), "hạn 31/12 !!", font=f(58, True), fill=(38, 44, 110), anchor="mm")
dan(cu(a, muc=.12), 1024, 0)

# Lịch truyền thuốc của mẹ
a = Image.new("RGB", (464, 640), (246, 240, 200))
d = ImageDraw.Draw(a)
muc = (34, 42, 104)
d.text((232, 52), "Lịch truyền của mẹ", font=f(52, True), fill=muc, anchor="mm")
for i, (t, xong) in enumerate((("đợt 1   14/9", 1), ("đợt 2   12/10", 1), ("đợt 3   9/11", 1), ("đợt 4   7/12", 1), ("đợt 5   tháng 1 ?", 0))):
    y = 140 + i * 78
    d.text((50, y), t, font=f(46, True), fill=muc if xong else (180, 40, 40), anchor="lm")
    if xong:
        d.line((370, y, 388, y + 18, 424, y - 24), fill=(40, 120, 60), width=7)
d.text((232, 570), "nhớ ăn sáng nha con", font=f(42, True), fill=(180, 40, 40), anchor="mm")
dan(cu(a, muc=.15), 1584, 0)

# Ảnh thờ: chân dung mờ, để trong khung kính tối
a = Image.new("RGB", (360, 480), (150, 158, 164))
d = ImageDraw.Draw(a)
d.ellipse((-40, 320, 400, 700), fill=(58, 62, 72))
d.polygon((180, 330, 128, 372, 180, 460, 232, 372), fill=(196, 198, 200))
d.rectangle((150, 270, 210, 350), fill=(148, 134, 124))
d.ellipse((108, 110, 252, 312), fill=(166, 150, 138))
d.pieslice((98, 84, 262, 270), 178, 362, fill=(44, 42, 42))
for x in (150, 210):
    d.ellipse((x - 14, 196, x + 14, 208), fill=(84, 74, 70))
d.line((156, 262, 204, 262), fill=(116, 92, 88), width=5)
dan(a.filter(ImageFilter.GaussianBlur(5)), 1584, 640)

# Bàn phím laptop
a = Image.new("RGB", (1024, 400), (34, 35, 38))
d = ImageDraw.Draw(a)
hang = ["`1234567890-=<", ">QWERTYUIOP[]\\", "^ASDFGHJKL;'|", "~ZXCVBNM,./~", "ccc_______ccc"]
for h, ds in enumerate(hang):
    x, w0 = 14, (1024 - 28) / (14 if h < 2 else len(ds))
    for c in ds:
        if c == "_":
            x += w0
            continue
        d.rounded_rectangle((x + 4, 14 + h * 75, x + w0 - 4, 14 + h * 75 + 66), 8, fill=(17, 18, 20))
        if c.isalnum() and c.isupper() or c.isdigit():
            d.text((x + 24, 14 + h * 75 + 24), c, font=f(24), fill=(196, 198, 200), anchor="mm")
        x += w0
    if h == 4:
        d.rounded_rectangle((14 + w0 * 3 + 4, 314, 14 + w0 * 10 - 4, 380), 8, fill=(17, 18, 20))
dan(a, 0, 720)

# Báo cũ, dán chỗ tường ẩm
a = Image.new("RGB", (900, 900), (206, 196, 166))
d = ImageDraw.Draw(a)
d.text((450, 70), "TIN TỨC CUỐI TUẦN", font=f(70), fill=(50, 46, 42), anchor="mm")
d.line((30, 124, 870, 124), fill=(60, 56, 50), width=4)
for c in range(4):
    x = 34 + c * 212
    y = 150
    while y < 870:
        if c in (1, 2) and 200 < y < 470:
            y = 480
        for _ in range(1):
            d.line((x, y, x + random.randint(130, 194), y), fill=(112, 104, 90), width=5)
        y += 14
d.rectangle((246, 200, 646, 464), fill=(122, 116, 104))
d.polygon((246, 464, 380, 300, 470, 390, 560, 270, 646, 464), fill=(84, 80, 72))
dan(cu(a, muc=.6), 0, 1120)

# Lịch bloc hôm nay
a = Image.new("RGB", (500, 700), (240, 238, 230))
d = ImageDraw.Draw(a)
d.rectangle((0, 0, 500, 110), fill=(176, 40, 36))
d.text((250, 56), "THÁNG 12  –  2026", font=f(42), fill=(244, 236, 214), anchor="mm")
d.text((250, 330), "24", font=f(300), fill=(38, 40, 48), anchor="mm")
d.text((250, 545), "THỨ NĂM", font=f(56), fill=(38, 40, 48), anchor="mm")
d.text((250, 625), "hạn bài!", font=f(60, True), fill=(38, 44, 120), anchor="mm")
dan(a, 900, 1120)

# Nhãn ly mì
a = Image.new("RGB", (648, 300), (200, 44, 30))
d = ImageDraw.Draw(a)
for x in range(-300, 700, 60):
    d.polygon((x, 300, x + 30, 300, x + 330, 0, x + 300, 0), fill=(214, 62, 36))
for x in (170, 494):
    d.ellipse((x - 120, 60, x + 120, 240), fill=(246, 206, 70))
    d.text((x, 130), "MÌ LY", font=f(64), fill=(170, 26, 22), anchor="mm")
    d.text((x, 190), "tôm chua cay", font=f(28), fill=(120, 30, 20), anchor="mm")
dan(a, 1400, 1160)

# Giấy báo tiền phòng
a = Image.new("RGB", (400, 560), (226, 232, 240))
d = ImageDraw.Draw(a)
for y in range(90, 560, 44):
    d.line((0, y, 400, y), fill=(168, 186, 210), width=2)
for i, t in enumerate(("Phòng 6 – T12", "phòng   1.800.000", "điện      214.000", "nước       80.000", "rác          20.000", "tổng   2.114.000", "", "An đóng sớm", "giúp cô nhé")):
    d.text((24, 62 + i * 53), t, font=f(44, True), fill=(180, 36, 36) if i == 5 else (36, 40, 60), anchor="lm")
dan(cu(a, muc=.1), 1400, 1460)
atlas.save(RA / "phong_giay.png")

# Gạch nền 2x2 viên: men vàng kem, hoa góc nhạt kiểu nhà trọ
S = 1024
a = Image.new("RGB", (S, S))
d = ImageDraw.Draw(a)
for i in range(2):
    for j in range(2):
        x, y, t = i * 512, j * 512, random.randint(-7, 7)
        d.rectangle((x, y, x + 512, y + 512), fill=(186 + t, 172 + t, 146 + t))
n = Image.merge("RGB", [nhieu((S, S), 5, 40)] * 3)
a = Image.blend(a, Image.composite(Image.new("RGB", (S, S), (166, 140, 108)), a, nhieu((S, S), 24, 110).filter(ImageFilter.GaussianBlur(6))), .7)
a = Image.blend(a, n, .06)
d = ImageDraw.Draw(a)
for i in range(2):
    for j in range(2):
        x, y = i * 512, j * 512
        d.polygon((x + 256, y + 60, x + 452, y + 256, x + 256, y + 452, x + 60, y + 256), outline=(140, 104, 78), width=5)
        for k in range(8):
            g = math.tau * k / 8
            px, py = x + 256 + 62 * math.cos(g), y + 256 + 62 * math.sin(g)
            d.ellipse((px - 24, py - 24, px + 24, py + 24), outline=(146, 92, 70), width=5)
        d.ellipse((x + 234, y + 234, x + 278, y + 278), fill=(146, 92, 70))
for v in (0, 512, 1019):
    d.rectangle((v - 4, 0, v + 5, S), fill=(82, 74, 64))
    d.rectangle((0, v - 4, S, v + 5), fill=(82, 74, 64))
a.save(RA / "gach_hoa.png")

# Gạch men trắng ốp bếp, 4x4 viên
a = Image.new("RGB", (512, 512), (214, 218, 214))
d = ImageDraw.Draw(a)
for i in range(4):
    for j in range(4):
        t = random.randint(-9, 6)
        d.rounded_rectangle((i * 128 + 3, j * 128 + 3, i * 128 + 124, j * 128 + 124), 5, fill=(212 + t, 217 + t, 212 + t))
o = nhieu((512, 512), 30, 90).filter(ImageFilter.GaussianBlur(8)).point(lambda v: max(0, v - 110))
a = Image.composite(Image.new("RGB", (512, 512), (150, 128, 84)), a, o)
d = ImageDraw.Draw(a)
for v in range(0, 513, 128):
    d.line((v, 0, v, 512), fill=(112, 104, 88), width=5)
    d.line((0, v, 512, v), fill=(112, 104, 88), width=5)
a.save(RA / "gach_men.png")

# Chăn hoa
a = Image.new("RGB", (S, S), (118, 34, 44))
d = ImageDraw.Draw(a)
for _ in range(46):
    x, y, r = random.randint(0, S), random.randint(0, S), random.randint(38, 84)
    m = random.choice(((206, 116, 126), (222, 178, 150), (184, 74, 92), (196, 150, 84)))
    for ox in (-S, 0, S):
        for oy in (-S, 0, S):
            for k in range(5):  # lá
                g = math.tau * k / 5 + r
                px, py = x + ox + r * 1.3 * math.cos(g), y + oy + r * 1.3 * math.sin(g)
                d.ellipse((px - r * .3, py - r * .3, px + r * .3, py + r * .3), fill=(52, 82, 62))
            for v in (1, .7, .4):
                for k in range(7):
                    g = math.tau * k / 7 + v
                    px, py = x + ox + r * .62 * v * math.cos(g), y + oy + r * .62 * v * math.sin(g)
                    q = r * .42 * v
                    d.ellipse((px - q, py - q, px + q, py + q), fill=tuple(int(c * (1.12 - .35 * v)) for c in m))
a = Image.blend(a.filter(ImageFilter.GaussianBlur(1)), Image.merge("RGB", [nhieu((S, S), 2, 70)] * 3), .1)
a.save(RA / "vai_hoa.png")

# Chiếu cói
a = Image.new("RGB", (512, 512), (188, 164, 108))
d = ImageDraw.Draw(a)
for y in range(0, 512, 6):
    t = random.randint(-16, 16)
    d.rectangle((0, y, 512, y + 4), fill=(188 + t, 164 + t, 108 + t))
    d.line((0, y + 5, 512, y + 5), fill=(128, 106, 64))
for x in (0, 256):
    for w, m in ((26, (150, 48, 44)), (8, (188, 164, 108)), (3, (60, 96, 70))):
        d.rectangle((x + 128 - w, 0, x + 128 + w, 512), fill=m)
for y in range(5, 512, 6):
    d.line((0, y, 512, y), fill=(110, 86, 56))
a.save(RA / "chieu.png")

# Vải kẻ ca rô (tủ vải, khăn tắm)
a = Image.new("RGB", (512, 512), (176, 190, 200))
for x0, w, m in ((0, 128, (86, 116, 146)), (256, 40, (176, 74, 70)), (340, 90, (86, 116, 146))):
    for doc in (0, 1):
        lop = Image.new("RGB", a.size, m)
        mk = Image.new("L", a.size, 0)
        ImageDraw.Draw(mk).rectangle((x0, 0, x0 + w, 512) if doc else (0, x0, 512, x0 + w), fill=120)
        a = Image.composite(lop, a, mk)
a.save(RA / "vai_soc.png")
