"""Vẽ lá bùa, dấu tay than và giấy sổ. Hình tự vẽ, ký hiệu trên bùa là nét bịa, không chép bùa thật.
Chạy: python cong_cu/tao_anh.py"""
import math
import random
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter

RA = Path(__file__).resolve().parent.parent / "game/models/tu_dung/anh"
RA.mkdir(parents=True, exist_ok=True)
random.seed(24)


def may(co, o, manh=1.0):
    """Nhiễu mây xám, cộng nhiều cỡ hạt; o là cỡ hạt to nhất (điểm ảnh)."""
    ra = Image.new("L", co, 128)
    k = 0.5
    while o >= 2:
        nho = (max(2, co[0] // o + 1), max(2, co[1] // o + 1))
        n = Image.effect_noise(nho, 110 * manh).resize(co, Image.BICUBIC)
        ra = Image.blend(ra, n, k)
        o //= 3
        k *= 0.7
    return ra


def giay(co, sang, toi, o=160):
    n = may(co, o).point(lambda v: max(0, min(255, int((v - 128) * 1.7 + 150))))
    a = Image.composite(Image.new("RGB", co, sang), Image.new("RGB", co, toi), n)
    soi = Image.effect_noise(co, 16).filter(ImageFilter.GaussianBlur(0.6))
    return ImageChops.multiply(a, Image.merge("RGB", [soi.point(lambda v: min(255, v + 122))] * 3))


def mep_rach(co, le, sau):
    m = Image.new("L", co, 0)
    d = ImageDraw.Draw(m)
    w, h = co
    p, lech = [], 0.0
    canh = [((le, le), (w - le, le)), ((w - le, le), (w - le, h - le)), ((w - le, h - le), (le, h - le)), ((le, h - le), (le, le))]
    for a, b in canh:
        n = int(math.dist(a, b) / 5)
        nx, ny = (b[1] - a[1]) / math.dist(a, b), -(b[0] - a[0]) / math.dist(a, b)
        for i in range(n):
            lech = lech * 0.86 + random.uniform(-sau, sau) * 0.5
            t = i / n
            p.append((a[0] + (b[0] - a[0]) * t + nx * lech, a[1] + (b[1] - a[1]) * t + ny * lech))
    d.polygon(p, fill=255)
    return m.filter(ImageFilter.GaussianBlur(0.8))


def net_but(d, diem, day):
    """Nét bút lông: chấm tròn dọc đường gãy, giữa nét dày, hai đầu thon."""
    dai = sum(math.dist(a, b) for a, b in zip(diem, diem[1:]))
    di = 0.0
    for a, b in zip(diem, diem[1:]):
        n = max(1, int(math.dist(a, b)))
        for i in range(n):
            t = (di + i) / max(1.0, dai)
            r = day * (0.35 + 0.65 * math.sin(math.pi * min(1, max(0, t))) ** 0.5) * random.uniform(0.9, 1.08)
            x, y = a[0] + (b[0] - a[0]) * i / n, a[1] + (b[1] - a[1]) * i / n
            d.ellipse((x - r, y - r, x + r, y + r), fill=255)
        di += math.dist(a, b)


def cong(cx, cy, r, a0, a1, buoc=26, xoan=0.0):
    return [(cx + math.cos(a0 + (a1 - a0) * i / buoc) * (r + xoan * i), cy + math.sin(a0 + (a1 - a0) * i / buoc) * (r + xoan * i)) for i in range(buoc + 1)]


def bua(ten):
    co = (420, 1000)
    a = giay(co, (196, 164, 96), (128, 98, 52))
    muc = Image.new("L", co, 0)
    d = ImageDraw.Draw(muc)
    cx = 210
    net_but(d, [(90, 90), (330, 84)], 9)
    for i in range(3):
        net_but(d, cong(100 + i * 110, 150, 26, 0, math.tau), 5)
    net_but(d, [(cx, 190), (cx - 4, 860)], 9)
    net_but(d, cong(cx, 330, 8, 0, math.tau * 2.6, 90, 1.05), 7)
    for i in range(4):
        y = 480 + i * 74
        r = 118 - i * 13
        net_but(d, [(cx - r, y - 22), (cx - r * 0.3, y + 16), (cx + r * 0.3, y - 16), (cx + r, y + 22)], 7)
    net_but(d, cong(cx, 800, 74, math.pi * 0.1, math.pi * 0.9), 8)
    for x in (120, 210, 300):
        net_but(d, [(x, 880), (x + random.randint(-14, 14), 940)], 6)
    kho = may(co, 14, 1.2).point(lambda v: 255 if v > 92 else 120)  # mực khô, chỗ đậm chỗ nhạt
    a.paste((26, 18, 14), mask=ImageChops.multiply(muc.filter(ImageFilter.GaussianBlur(0.7)), kho))
    for _ in range(5):  # vết ố nước
        x, y, r = random.randint(0, 420), random.randint(0, 1000), random.randint(40, 130)
        o = Image.new("L", co, 0)
        ImageDraw.Draw(o).ellipse((x - r, y - r, x + r, y + r), outline=80, width=6, fill=26)
        a.paste((84, 58, 28), mask=o.filter(ImageFilter.GaussianBlur(4)))
    a.putalpha(mep_rach(co, 16, 7))
    a.save(RA / ten)


def ban_tay(m, cx, cy, s, nghieng, trai, dam):
    """Một dấu bàn tay than, ngón hướng lên, kéo vệt xuống dưới."""
    lop = Image.new("L", m.size, 0)
    d = ImageDraw.Draw(lop)
    g = -1 if trai else 1

    def q(x, y):
        x *= g
        c, n = math.cos(nghieng), math.sin(nghieng)
        return cx + (x * c - y * n) * s, cy + (x * n + y * c) * s

    def khuc(a, b, ra, rb):
        for i in range(41):
            t = i / 40
            x, y = q(a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t)
            r = (ra + (rb - ra) * t) * s
            d.ellipse((x - r, y - r, x + r, y + r), fill=255)

    # Lòng bàn tay: gò ngón, gò cái, cạnh tay; giữa lòng lõm nên gần như không dính tường
    khuc((-0.23, -0.02), (0.24, 0.02), 0.095, 0.085)
    khuc((0.24, 0.06), (0.17, 0.42), 0.1, 0.12)
    khuc((-0.25, 0.1), (-0.1, 0.42), 0.12, 0.13)
    khuc((-0.06, 0.44), (0.12, 0.46), 0.1, 0.1)
    for goc, dai, day, x0, y0 in [(-0.24, 0.42, 0.058, -0.25, -0.13), (-0.07, 0.52, 0.063, -0.09, -0.17), (0.06, 0.49, 0.062, 0.08, -0.16), (0.27, 0.36, 0.052, 0.24, -0.09)]:
        for t0, t1, k in [(0.1, 0.33, 0.9), (0.45, 0.66, 0.95), (0.8, 1.0, 1.12)]:  # đốt ngón; đầu ngón ấn mạnh nên loe ra
            khuc((x0 + math.sin(goc) * dai * t0, y0 - math.cos(goc) * dai * t0), (x0 + math.sin(goc) * dai * t1, y0 - math.cos(goc) * dai * t1), day * k, day * k * 0.95)
    khuc((-0.4, 0.14), (-0.47, 0.06), 0.07, 0.065)
    khuc((-0.53, -0.03), (-0.56, -0.08), 0.066, 0.06)
    w, h = m.size
    meo = [math.sin(y * 0.021) * 3 + math.sin(y * 0.067 + 1) * 1.6 for y in range(h)]
    ngang = Image.new("L", m.size, 0)
    for y in range(h):  # mép hơi lượn cho khỏi tròn trịa
        ngang.paste(lop.crop((0, y, w, y + 1)), (round(meo[y]), y))
    lop = ngang.filter(ImageFilter.GaussianBlur(s * 0.02))
    soc = Image.effect_noise((w, 6), 150).resize((w, h), Image.BICUBIC).point(lambda v: max(0, min(255, int((v - 110) * 3))))
    vet = Image.new("L", m.size, 0)
    for i in range(1, 30):  # tay trượt: vệt kéo xuống, thành sọc
        xuong = Image.new("L", m.size, 0)
        xuong.paste(lop, (0, int(i * s * 0.03)))
        vet = ImageChops.lighter(vet, xuong.point(lambda v, k=i: int(v * 0.6 * (1 - k / 30) ** 1.4)))
    vet = ImageChops.multiply(vet, soc)
    loang = may(m.size, 220, 1.3).point(lambda v: max(70, min(255, int((v - 96) * 5))))
    hat = may(m.size, 5, 1.2).point(lambda v: max(0, min(255, int((v - 70) * 4.6))))
    lop = ImageChops.multiply(ImageChops.multiply(ImageChops.lighter(lop, vet), hat), loang).point(lambda v: int(v * dam))
    return ImageChops.lighter(m, lop)


def dau_tay(ten):
    co = (1024, 1024)
    m = Image.new("L", co, 0)
    m = ban_tay(m, 330, 690, 330, -0.16, False, 0.95)
    m = ban_tay(m, 690, 400, 320, 0.2, True, 0.85)
    vien = Image.new("L", co, 0)
    ImageDraw.Draw(vien).rectangle((30, 30, 994, 994), fill=255)
    m = ImageChops.multiply(m, vien.filter(ImageFilter.GaussianBlur(14)))
    a = Image.new("RGB", co, (13, 10, 9))
    a.putalpha(m)
    a.save(RA / ten)


def giay_so(ten):
    co = (760, 900)
    a = giay(co, (222, 211, 184), (186, 170, 136), 260)
    d = ImageDraw.Draw(a, "RGBA")
    for y in range(96, 880, 38):
        d.line([(28, y), (732, y + random.uniform(-0.6, 0.6))], fill=(96, 112, 132, 62), width=1)
    d.line([(76, 0), (76, 900)], fill=(120, 92, 82, 70), width=2)
    vet = Image.new("L", co, 0)
    ImageDraw.Draw(vet).ellipse((500, 690, 690, 880), outline=70, width=9)
    a.paste((120, 84, 44), mask=ImageChops.multiply(vet.filter(ImageFilter.GaussianBlur(2)), may(co, 60, 1.4)))
    a.save(RA / ten)


bua("bua.png")
dau_tay("dau_tay.png")
giay_so("giay_so.png")
