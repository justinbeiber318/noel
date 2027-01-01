"""Nhà ông Lâm. Tầng trệt: sảnh, hành lang, phòng khách, phòng ăn, bếp, phòng tắm, phòng trẻ em. Tầng hai: hành lang trên, phòng làm việc,
phòng ngủ, phòng kho (demo khóa). Đồ đạc phòng mới: dung_do_nha.py. Xuất:
nha_chung (đồ đá còn lại từ trại cũ), nha_lanh (nhà bây giờ), nha_chay (trại cháy, chỉ thấy qua ống kính), nha_va_cham, nha_cua_tre, nha_cua_truoc (hai cánh cửa xoay được).
Mặt ngoài nhà và sân: dung_ngoai_nha.py.
Cửa trước ở gốc toạ độ, nhà lùi về +Y (trong Godot là -Z). Đơn vị mét.
blender --background --factory-startup --python blender/dung_nha_ong_lam.py
"""
import math
import random
import sys
from pathlib import Path

import bpy
from mathutils import Vector as V

sys.path.insert(0, str(Path(__file__).parent))
from luoi_chi_tiet import Luoi, chia, da, mat_luoi, nhieu, xuat  # noqa: E402

random.seed(24)
bpy.ops.wm.read_factory_settings(use_empty=True)

CAO, CAO_SANH = 2.95, 5.8
# Sàn tầng hai và chiều cao phòng trên đó
TANG, CAO2 = 3.2, 2.5
THANG = dict(x0=1.0, x1=2.2, y0=1.7, bac=16, cao=.2, sau=.28)

# (đầu a, đầu b, cao, [(s0, s1, z0, z1) lỗ tính từ a], loại lỗ)
TUONG = [
    ((-7.5, 0), (-2.2, 0), CAO, [(1.1, 2.3, .9, 2.2), (3.2, 4.4, .9, 2.2)]),
    ((-2.2, 0), (2.3, 0), CAO_SANH, [(1.5, 2.9, 0, 2.2)]),
    ((2.3, 0), (2.3, 6.2), CAO_SANH, []),
    ((-7.5, 0), (-7.5, 10), CAO, [(7.7, 8.9, 1.0, 2.2)]),
    ((-2.2, 0), (-2.2, 6.2), CAO_SANH, [(1.9, 3.5, 0, 2.35)]),
    ((-7.5, 6.2), (-2.2, 6.2), CAO, [(2.0, 3.1, 0, 2.1)]),
    ((-2.2, 6.2), (2.3, 6.2), CAO_SANH, [(.45, 1.95, 0, 2.4), (3.35, 4.3, TANG, TANG + 2.07)]),
    ((-1.85, 6.2), (-1.85, 13), CAO, [(1.8, 2.9, 0, 2.1), (5.2, 6.1, 0, 2.1)]),
    ((-.15, 6.2), (-.15, 13), CAO, [(.45, 1.35, 0, 2.1), (3.3, 4.2, 0, 2.1)]),
    ((-1.85, 13), (-.15, 13), CAO, [(.45, 1.25, 1.0, 2.2)]),
    ((-7.5, 10), (-1.85, 10), CAO, [(3.9, 4.85, 0, 2.1)]),
    ((-.15, 8.2), (3.8, 8.2), CAO, []),
    ((3.8, 8.2), (3.8, 12.2), CAO, []),
    ((-.15, 12.2), (3.8, 12.2), CAO, [(1.4, 2.6, .95, 2.15)]),
    # Bếp, phòng tắm
    ((-7.5, 10), (-7.5, 13), CAO, []),
    ((-7.5, 13), (-1.85, 13), CAO, [(1.6, 2.8, .95, 2.1)]),
    ((2.3, 6.2), (3.8, 6.2), CAO, []),
    ((3.8, 6.2), (3.8, 8.2), CAO, [(.65, 1.25, 1.5, 2.15)]),
]
TUONG_TREN = [
    ((-7.5, 6.2), (-2.2, 6.2), CAO2, []),
    ((2.3, 6.2), (3.8, 6.2), CAO2, [(.35, 1.15, .9, 2.1)]),
    ((-7.5, 6.2), (-7.5, 13), CAO2, [(.4, 1.2, .9, 2.1), (3.2, 4.6, .9, 2.1)]),
    ((3.8, 6.2), (3.8, 12.2), CAO2, [(.45, 1.25, .9, 2.1), (3.3, 4.3, .9, 2.1)]),
    ((-7.5, 7.9), (3.8, 7.9), CAO2, [(2.5, 3.4, 0, 2.07), (5.6, 6.5, 0, 2.07), (8.1, 9.0, 0, 2.07)]),
    ((-3.4, 7.9), (-3.4, 13), CAO2, [(3.7, 4.6, 0, 2.07)]),
    ((-.15, 7.9), (-.15, 13), CAO2, []),
    ((-7.5, 13), (-.15, 13), CAO2, [(1.3, 2.5, .9, 2.1), (5.0, 6.2, .9, 2.1)]),
    ((-.15, 12.2), (3.8, 12.2), CAO2, []),
]


def cua_so(z0):
    return 0 < z0 < TANG


DAY = .16


# ==================== Phần đá cũ ====================
chung = Luoi("nha_chung")
T = THANG
for i in range(T["bac"]):
    y = T["y0"] + T["sau"] * (i + .5)
    for t in range(i + 1):
        z, tren = T["cao"] * (t + .5), t == i
        ghep = [(T["x0"], T["x0"] + .52 + .16 * (i % 2)), (T["x0"] + .52 + .16 * (i % 2), T["x1"])] if tren else [(T["x0"], T["x0"] + .3)]
        for x0, x1 in ghep:
            # Mặt bậc mòn, ám khói đen từ đêm cháy; càng lên càng đen
            kh = .54 - .24 * i / T["bac"]
            da(chung, ((x0 + x1) / 2, y + (.015 if tren else random.uniform(-.02, .02)), z),
               (x1 - x0 + .01, T["sau"] + (.05 if tren else .02), T["cao"] + .012), (kh * .7, kh * .92, kh * 1.25), 4 if tren else 3, .05, .1, "da_cu")
# Lò sưởi và ống khói trên tường trái
LX, LY, LR = -7.42, 3.1, .95
for tang in range(15):
    z = .1 + tang * .2
    lo = tang < 5
    y = LY - LR
    while y < LY + LR - .01:
        w = min(random.uniform(.26, .46), LY + LR - y)
        if LY + LR - y - w < .12:
            w = LY + LR - y
        a, b = y, y + w
        y = b
        if lo:  # chừa miệng lò rộng 1,0
            if a < LY - .5:
                b = min(b, LY - .5)
            elif b > LY + .5:
                a = max(a, LY + .5)
            else:
                continue
            if b - a < .05:
                continue
        s = .5 - .3 * math.exp(-((a + b) / 2 - LY) ** 2 / .35) * math.exp(-max(0, z - 1) / .7)
        da(chung, (LX + .3, (a + b) / 2, z), (.62, b - a + .015, .215), (s, s * .96, s * .92), 3, .1, .22)
for s in (-1, 1):  # thành trong lò
    chung.van((LX + .3, LY + s * .5, .5), 1.0, .6, .03, (0, 0, 1), (0, 1, 0), "da_chay", doan=1)
chung.van((LX + .03, LY, .5), 1.0, 1.0, .03, (0, 0, 1), (1, 0, 0), "da_chay", doan=1)
for _ in range(22):
    g = random.uniform(0, math.tau)
    r = random.uniform(.02, .26)
    da(chung, (LX + .3 + r * .8 * math.cos(g), LY + r * 1.3 * math.sin(g), .03), (.08, .1, .06), (.16, .15, .15), 2, .3, .5)
da(chung, (LX + .42, LY, .015), (.95, 2.1, .07), (.42, .4, .38), 5, .04, .05)


# ==================== Vết cháy ====================
def g2(d, r):
    return math.exp(-(d / r) ** 2)


def tham(p):
    """Mức cháy thấm qua lớp vôi mới của nhà ông Lâm: quanh cầu thang, ống khói, trên các cửa."""
    x, y, z = p
    m = .10 + .16 * max(0, nhieu((x * .5, y * .5, z * .5), 1, 5))
    m += 1.0 * g2(math.hypot(x + 7.4, max(0, abs(y - LY) - LR - .1 - .16 * z)), .55) * min(1, .45 + z / 3)     # loang hai bên ống khói
    if x > .5 and y < 6.4:  # lưỡi lửa bò dọc tường cầu thang
        bac = max(0, min(3.2, (y - T["y0"]) / T["sau"] * T["cao"]))
        cao_lua = 1.5 + 1.1 * nhieu((y * 1.7, 0, 2), 1) + .5 * nhieu((y * 5, 0, 4), 1)
        m += .74 * max(0, 1 - max(0, z - bac) / max(.4, cao_lua)) * (1 if y > 1.2 else .3)
    for nen, ((ax, ay), (bx, by), cao, lo) in [(0, t) for t in TUONG] + [(TANG, t) for t in TUONG_TREN]:  # muội phụt lên từ mép trên cửa
        for s0, s1, z0, z1 in lo:
            z0, z1 = z0 + nen, z1 + nen
            s = (s0 + s1) / 2
            ngang, xa = (abs(x - ax - s), abs(y - ay)) if ay == by else (abs(y - ay - s), abs(x - ax))
            if xa < .35 and z > z1 - .25:
                m += .85 * g2(max(0, ngang - (s1 - s0) * .38 - .1 * (z - z1)), .28) * max(0, 1 - (z - z1) / 1.5)
    m += .5 * g2(math.hypot(x + 1, y - 12.9), 1.3) + .6 * g2(math.hypot(x + 7.4, y - 9.9), 1.1)
    if z < .05:  # sàn: cháy lan từ chân thang và miệng lò
        m += .7 * g2(math.hypot(x - .7, y - 2.6), 1.0) + .8 * g2(math.hypot(x + 6.5, y - LY), .8)
    return max(0, min(1, m))


def tuong(l, a, b, cao, lo, chay, nen=0):
    do_tren = min(a[1], b[1]) >= 6.2 and nen == 0 and cao == CAO  # tường đỡ tầng hai, không sụp
    a, b = V((*a, nen)), V((*b, nen))
    dai, h = (b - a).length, (b - a).normalized()
    n = V((-h.y, h.x, 0))
    ms, mz = [q for x in lo for q in x[:2]], [q for x in lo for q in x[2:]]
    lech = a.x * 3 + a.y * 7

    def dinh_chay(s):
        if do_tren:
            return cao + .25
        return cao * (.78 + .16 * nhieu((s * .5 + lech, 0, 1), 1) + .05 * nhieu((s * 3 + lech, 0, 2), 1) + .02 * nhieu((s * 11 + lech, 0, 5), 1))

    def trong(s, z):
        if any(x0 < s < x1 and z0 < z < z1 for x0, x1, z0, z1 in lo):
            return True
        return chay and z > max([dinh_chay(s)] + [q[3] for q in lo if q[0] <= s <= q[1]]) + .12
    # Chỉ chừa tường ngang chỗ giao nhau, không cần khoét
    for m in (-1, 1):
        def ham(s, z):
            if chay:
                z = min(z * (1.085 if do_tren else 1), max([dinh_chay(s)] + [q[3] for q in lo if q[0] <= s <= q[1]]))
            p = a + h * s + V((0, 0, z)) + n * m * (DAY / 2 + .008 * nhieu((s + lech, z, m), .9) + .003 * nhieu((s, z, m), 7))
            g = nhieu((s * .6 + lech, z * .6, m * 3), 1)
            am = math.exp(-(z / .35) ** 2) * (.5 + .3 * nhieu((s + lech, 0, 3), 1.5))
            vet = max(0, nhieu((s * 4 + lech, z * .3, m), 1)) * max(0, z - cao * .55) / cao
            if chay:
                c = .62 + .12 * g
                # Còn sót vài mảng vôi vàng úa, còn lại thành than; càng lên cao càng cháy
                k = .62 + .3 * z / cao + .45 * nhieu((s * .55 + lech, z * .5, m * 5), 1)
                mau = (c * .78, c * .74, c * .7, max(.3, min(1, k)))
            else:
                goc = min([z, cao - z, .5] + [abs(s - x) for x in (0, dai)])
                c = (.8 + .1 * g) * (1 - .45 * am - .6 * vet) * (.72 + .28 * min(1, goc / .3))
                nua = z < 1.02  # chân tường sơn xanh kiểu nhà cũ
                mau = (c * .30, c * .52, c * .60, tham(p)) if nua else (c * .8, c * .95, min(1, c * 1.18), tham(p))
            return p, mau, ((s + lech) / 1.8, z / 1.8)
        mat_luoi(l, ham, chia(0, dai, .09 if chay else .13, ms), chia(0, cao, .12 if chay else .13, [*mz, 1.0, 1.04]),
                 "tuong_chay" if chay else "tuong_voi", n * m, trong)
    for s0, s1, z0, z1 in lo:
        w, tam = s1 - s0, a + h * (s0 + s1) / 2
        sac = (.5, .4, .32) if chay else (.5, .38, .28)
        vl = "go_than_do" if chay else "go_van"
        r = DAY + .05
        if chay and z1 > cao * .7:
            continue
        for s in (s0, s1):
            l.van(a + h * s + V((0, 0, (z0 + z1) / 2)), z1 - z0 + .1, r, .07, (0, 0, 1), h, vl, sac)
        l.van(tam + V((0, 0, z1)), w + .14, r, .08, h, (0, 0, 1), vl, sac)
        if cua_so(z0):
            l.van(tam + V((0, 0, z0)), w + .2, r + .08, .05, h, (0, 0, 1), vl, sac)
            if not chay:
                l.van(tam + V((0, 0, (z0 + z1) / 2)), z1 - z0, .05, .045, (0, 0, 1), n, vl, sac)
                for q in (1 / 3, 2 / 3):
                    l.van(tam + V((0, 0, z0 + (z1 - z0) * q)), w, .035, .035, h, n, vl, sac)


lanh, chay = Luoi("nha_lanh"), Luoi("nha_chay")
lanh_tren, chay_tren = Luoi("nha_lanh_tren"), Luoi("nha_chay_tren")
for x in TUONG_TREN:
    tuong(lanh_tren, *x, False, TANG)
    tuong(chay_tren, *x, True, TANG)
for x in TUONG:
    tuong(lanh, *x, False)
    tuong(chay, *x, True)

# ==================== Sàn, trần ====================
PHONG = [(-7.5, -2.2, 0, 6.2, CAO), (-2.2, 2.3, 0, 6.2, CAO_SANH), (-1.85, -.15, 6.2, 13, CAO), (-7.5, -1.85, 6.2, 10, CAO), (-.15, 3.8, 8.2, 12.2, CAO),
         (-7.5, -1.85, 10, 13, CAO), (-.15, 3.8, 6.2, 8.2, CAO)]
PHONG_TREN = [(-7.5, 3.8, 6.2, 7.9), (-7.5, -3.4, 7.9, 13), (-3.4, -.15, 7.9, 13), (-.15, 3.8, 7.9, 12.2)]


def bui(x, y):
    """Bụi phủ sàn: dày ở góc, mỏng ở giữa lối đi."""
    return max(0, min(1, .45 + .5 * nhieu((x, y, 0), .8) + .25 * nhieu((x, y, 4), 3)))


for x0, x1, y0, y1, cao, nen in [(*q, 0) for q in PHONG] + [(*q, TANG + CAO2, TANG) for q in PHONG_TREN]:
    l, c = (lanh_tren, chay_tren) if nen else (lanh, chay)
    l.van(((x0 + x1) / 2, (y0 + y1) / 2, nen - .05), y1 - y0, x1 - x0, .04, (0, 1, 0), (0, 0, 1), "go_van", (.05, .045, .04), venh=0, doan=2)
    x = x0
    while x < x1 - .01:  # sàn ván dọc nhà
        w = min(.19, x1 - x)
        y = y0 - random.uniform(0, 1.2)
        while y < y1:
            dai = random.uniform(1.6, 2.6)
            a, b = max(y, y0), min(y + dai, y1)
            y += dai
            if b - a > .05:
                d = bui(x, (a + b) / 2)
                s = [.52 + .2 * d, .42 + .26 * d, .33 + .31 * d]
                l.van((x + w / 2, (a + b) / 2, nen - .012), b - a - .004, w - .005, .024, (0, 1, 0), (0, 0, 1), "go_van", s, venh=.002, bo=.003, doan=.3)
                if nen and random.random() < .86:  # sàn gác của trại cháy thủng lỗ chỗ
                    c.van((x + w / 2, (a + b) / 2, nen - .014), b - a - random.uniform(0, .3), w - .012, .024, (0, 1, 0), (0, 0, 1), "go_than_do", (.4, .33, .28), venh=.008, bo=.003, doan=.5)
        x += w
    x = x0
    l.van(((x0 + x1) / 2, (y0 + y1) / 2, cao + .09), y1 - y0 + .14, x1 - x0 + .14, .06, (0, 1, 0), (0, 0, 1), "go_van", (.2, .16, .13), venh=0, doan=2)  # chặn sáng lọt khe
    while x < x1 - .01:  # trần ván ngang trên dầm
        w = min(.24, x1 - x)
        l.van((x + w / 2, (y0 + y1) / 2, cao + .02), y1 - y0, w - .004, .03, (0, 1, 0), (0, 0, 1), "go_van", (.36, .28, .22), venh=.004, bo=.004, doan=1)
        x += w
    k = max(2, round((y1 - y0) / 1.25))
    for i in range(k):
        y = y0 + (y1 - y0) * (i + .5) / k
        l.van(((x0 + x1) / 2, y, cao - .08), x1 - x0, .13, .17, (1, 0, 0), (0, 0, 1), "go_than", (.34, .26, .2), bo=.012)
        # Trại cháy: chỉ còn vài khúc xà than
        if not nen and random.random() < .75 and not (cao == CAO_SANH and y < 2.2):
            dai = (x1 - x0) * random.uniform(.35, .8)
            xb = x0 if random.random() < .5 else x1
            dau = 1 if xb == x0 else -1
            c.than_go((xb, y, cao * .66), (xb + dau * dai, y + random.uniform(-.5, .5), max(1.95, cao * .66 - random.uniform(.1, 1.2)) if x1 - x0 < 2 else random.uniform(.1, 1.6)), .085, .04,
                         sac=(.45, .36, .3), go_ghe=.2, cong=.05)

    if nen:
        continue

    # Nền tro của trại cũ
    def ham(u, v):
        z = .012 + .03 * max(0, nhieu((u, v, 0), 1.6)) + .012 * nhieu((u, v, 2), 6)
        c = .5 + .1 * nhieu((u, v, 1), 9)
        return V((u, v, z)), (c, c * .97, c * .95, max(.35, min(1, .72 + .5 * nhieu((u, v, 7), 1.1)))), (u / 1.6, v / 1.6)
    mat_luoi(chay, ham, chia(x0, x1, .14), chia(y0, y1, .14), "nen_tro", (0, 0, 1))


# ==================== Lan can, cửa ====================
GO = (.4, .29, .21)
doc = V((0, T["sau"], T["cao"])).normalized()
for i in range(0, T["bac"], 2):
    p = V((T["x0"] + .07, T["y0"] + T["sau"] * (i + .5), T["cao"] * (i + 1)))
    lanh.than_go(p, p + V((0, 0, .85)), .022, sac=GO, n=8, cong=0, go_ghe=.02)
a = V((T["x0"] + .07, T["y0"] + .1, T["cao"] + .86))
lanh.than_go(a, a + doc * 5.05, .036, sac=GO, n=10, cong=.004, go_ghe=.02)
lanh.than_go((a.x, a.y - .12, 0), (a.x, a.y - .12, 1.2), .06, sac=GO, n=12, cong=0, go_ghe=.02)


def canh_cua(l, tam, rong, cao, h, n, goc=0.0, sac=(.46, .34, .25)):
    """Cánh ván ghép; tam là chân bản lề, h hướng mở ra theo bề rộng."""
    h, n = V(h), V(n)
    c, s = math.cos(goc), math.sin(goc)
    h, n = h * c + n * s, n * c - h * s
    k = max(3, round(rong / .17))
    for i in range(k):
        l.van(V(tam) + h * rong * (i + .5) / k + V((0, 0, cao / 2)), cao - .02, rong / k - .003, .035, (0, 0, 1), n, "go_van", sac, venh=.002)
    for z in (.3, cao / 2, cao - .3):
        for m in (-1, 1):
            l.van(V(tam) + h * rong / 2 + n * .03 * m + V((0, 0, z)), rong - .08, .11, .022, h, n, "go_van", [x * .85 for x in sac])
    for m in (-1, 1):
        l.tron_xoay(V(tam) + h * (rong - .08) + n * .07 * m + V((0, 0, .98)), [(.012, -.05), (.02, -.02), (.02, .02), (.012, .05)], "dong", (.6, .5, .35, 0))


cua_truoc = Luoi("canh_cua_truoc")  # gốc ở bản lề, cánh nằm dọc +X, mở vào trong
canh_cua(cua_truoc, (0, 0, 0), 1.34, 2.16, (1, 0, 0), (0, 1, 0))
canh_cua(lanh_tren, (2.16, 6.34, TANG), .93, 2.03, (1, 0, 0), (0, 1, 0))       # đầu cầu thang, mở ép vào tường
canh_cua(lanh_tren, (-4.13, 8.0, TANG), .87, 2.03, (0, 1, 0), (1, 0, 0), .06)   # phòng làm việc
canh_cua(lanh_tren, (-1.03, 8.0, TANG), .87, 2.03, (0, 1, 0), (1, 0, 0), .1)    # phòng ngủ
canh_cua(lanh_tren, (.62, 7.86, TANG), .87, 2.03, (1, 0, 0), (0, 1, 0))         # phòng kho, đóng
canh_cua(lanh, (-.05, 7.52, 0), .87, 2.06, (1, 0, 0), (0, 1, 0), .05)           # phòng tắm
# Chỗ nghỉ đầu thang
lanh.van((1.6, 6.1, 3.2), 1.3, .3, .06, (1, 0, 0), (0, 0, 1), "go_van", GO)


# ==================== Đồ đạc nhà ông Lâm ====================
def ban(l, x, y, dai, rong, cao, sac=(.5, .37, .27), chan=.06):
    k = max(2, round(rong / .2))
    for i in range(k):
        l.van((x, y - rong / 2 + rong * (i + .5) / k, cao - .018), dai, rong / k - .003, .036, (1, 0, 0), (0, 0, 1), "go_van", sac)
    for sx in (-1, 1):
        for sy in (-1, 1):
            l.van((x + sx * (dai / 2 - .08), y + sy * (rong / 2 - .08), (cao - .04) / 2), cao - .04, chan, chan, (0, 0, 1), (1, 0, 0), "go_than", sac)
    for sy in (-1, 1):
        l.van((x, y + sy * (rong / 2 - .08), cao - .09), dai - .16, .1, .025, (1, 0, 0), (0, 1, 0), "go_van", sac)


def ghe(l, x, y, g, rong=.44, sac=(.46, .33, .24), nga=False):
    c, s = math.cos(g), math.sin(g)

    def q(a, b, z):
        if nga:  # ghế đổ ngửa ra sau
            b, z = -z * 1.0 + .2, b + .24
        return V((x + a * c - b * s, y + a * s + b * c, z))
    d1, d2, d3 = (q(1, 0, 0) - q(0, 0, 0)), (q(0, 1, 0) - q(0, 0, 0)), (q(0, 0, 1) - q(0, 0, 0))
    for i in range(3):
        l.van(q(0, -.21 + .14 * i + .07, .45), rong, .137, .028, d1, d3, "go_van", sac)
    for sx in (-1, 1):
        a = sx * (rong / 2 - .03)
        l.van(q(a, -.18, .22), .44, .04, .04, d3, d1, "go_than", sac)
        l.van(q(a, .2, .48), .96, .04, .04, d3, d1, "go_than", sac)
    for z in (.62, .76, .9):
        l.van(q(0, .2, z), rong - .04, .08, .02, d1, d2, "go_van", sac)


def truong_ky(l, x, y, g, dai=1.7):
    """Ghế dài gỗ kiểu phòng khách quê."""
    c, s = math.cos(g), math.sin(g)

    def q(a, b, z):
        return V((x + a * c - b * s, y + a * s + b * c, z))
    d1, d2 = V((c, s, 0)), V((-s, c, 0))
    sac = (.4, .27, .19)
    for i in range(4):
        l.van(q(0, -.24 + .15 * i, .42), dai, .145, .035, d1, (0, 0, 1), "go_van", sac)
    for a in (-1, 1):
        for b, h in ((-.27, .64), (.29, .98)):
            l.van(q(a * (dai / 2 - .04), b, h / 2), h, .06, .06, (0, 0, 1), d1, "go_than", sac)
        l.van(q(a * (dai / 2 - .04), 0, .65), .62, .08, .035, d2, (0, 0, 1), "go_van", sac)
    for z in (.52, .96):
        l.van(q(0, .29, z), dai, .09, .035, d1, d2, "go_van", sac)
    for i in range(9):
        l.van(q(-dai / 2 + .18 + i * (dai - .36) / 8, .29, .74), .38, .06, .018, (0, 0, 1), d2, "go_van", sac)


truong_ky(lanh, -5.0, 1.0, math.pi)
ban(lanh, -5.0, 1.95, 1.15, .6, .45, (.42, .3, .21))
ghe(lanh, -3.8, 2.1, -math.pi / 2 + .25)
ghe(lanh, -5.15, 3.3, .5, nga=True)
# Ấm chén phủ bụi
lanh.tron_xoay((-5.15, 1.95, .452), [(.05, 0), (.085, .03), (.09, .07), (.06, .11), (.03, .125), (.012, .15)], "gom", (.42, .4, .35, 0), 16)
for i, (x, y) in enumerate(((-4.85, 1.85), (-4.75, 2.05), (-4.62, 1.9))):
    lanh.tron_xoay((x, y, .452), [(.018, 0), (.032, .02), (.036, .045), (.033, .045), (.028, .02), (.01, .008)], "gom", (.42, .4, .35, 0), 12)
# Kệ sách sát tường sau
for x in (-3.95, -2.55):
    lanh.van((x, 5.95, .95), 1.9, .28, .03, (0, 0, 1), (1, 0, 0), "go_van", GO)
for z in (.1, .55, 1.0, 1.45, 1.88):
    lanh.van((-3.25, 5.95, z), 1.4, .28, .026, (1, 0, 0), (0, 0, 1), "go_van", GO)
MAU_SACH = [(.03, .045, .06), (.09, .06, .03), (.04, .055, .032), (.15, .125, .085), (.02, .018, .018)]
for z in (.115, .565, 1.015, 1.465):
    x = -3.9
    while x < -2.65:
        if random.random() < .2:
            x += random.uniform(.08, .3)
            continue
        d, c = random.uniform(.018, .045), random.uniform(.2, .3)
        lanh.van((x + d / 2, 5.93, z + c / 2), c, .17, d, (0, .0, 1), (1, random.uniform(-.05, .05), random.uniform(-.06, .06)), "la_thong", random.choice(MAU_SACH), venh=0, bo=.003, doan=1)
        x += d + .002
# Bàn ăn, hai bát, ghế
ban(lanh, -4.6, 8.35, 1.6, .85, .75)
for x, y, g, nga in ((-5.0, 7.65, math.pi, False), (-4.2, 7.6, math.pi + .2, False), (-4.9, 9.1, .1, False), (-6.0, 9.6, .5, True)):
    ghe(lanh, x, y, g, nga=nga)
for x, y in ((-5.0, 8.1), (-4.2, 8.1)):
    lanh.tron_xoay((x, y, .752), [(.03, 0), (.035, .012), (.06, .035), (.07, .06), (.066, .06), (.05, .03), (.01, .016)], "gom", (.45, .42, .36, 0), 16)
    for d in (0, .012):
        lanh.than_go((x + .1 + d, y - .1, .757), (x + .11 + d * 1.6, y + .12, .757), .0035, vl="go_van", sac=(.5, .35, .22), n=6, cong=0, go_ghe=0)
# Tủ bếp thấp
for x in (-7.1,):
    lanh.van((x, 8.3, .86), 2.2, .55, .035, (0, 1, 0), (0, 0, 1), "go_van", GO)
    for i in range(4):
        lanh.van((x + .24, 7.5 + i * .54, .43), .82, .52, .025, (0, 0, 1), (1, 0, 0), "go_van", (.36, .4, .35))
    for y in (7.22, 9.38):
        lanh.van((x, y, .43), .84, .5, .025, (0, 0, 1), (0, 1, 0), "go_van", GO)
# Sảnh: kệ giày, móc áo, áo khoác
for z in (.12, .38, .62):
    lanh.van((-1.97, 1.0, z), 1.0, .3, .024, (0, 1, 0), (0, 0, 1), "go_van", GO)
for y in (.5, 1.5):
    lanh.van((-1.97, y, .32), .64, .3, .024, (0, 0, 1), (0, 1, 0), "go_van", GO)
lanh.van((-2.1, 1.0, 1.65), 1.0, .1, .024, (0, 1, 0), (1, 0, 0), "go_van", GO)
for y in (.65, .88, 1.11, 1.34):
    lanh.than_go((-2.1, y, 1.65), (-2.0, y, 1.69), .009, vl="sat", sac=(.5, .45, .4), n=6, cong=0, go_ghe=0)
for k, (y, x) in enumerate(((.8, -1.93), (.96, -1.95), (1.13, -1.97))):  # giày: một đôi người lớn, một chiếc rời
    lanh.van((x, y, .67), .26, .095, .055, (1, .05 * k, 0), (0, 0, 1), "da_thuoc", (.35, .3, .26), bo=.02, doan=.05)
    lanh.van((x - .07, y, .715), .1, .085, .07, (1, .05 * k, 0), (0, 0, 1), "da_thuoc", (.35, .3, .26), bo=.02, doan=.05)


def vai_ru(l, goc, rong, dai, h, n, sac, gap=7, sau=.035, vl="vai_rem", eo=0.0):
    """Vải rủ có nếp, hai mặt."""
    goc, h, n = V(goc), V(h), V(n)
    lech = random.uniform(0, 50)
    for m in (1, -1):
        def ham(u, v):
            t = v / dai
            co = 1 - eo * math.exp(-((t - .1) / .12) ** 2)
            nep = math.sin(u / rong * math.tau * gap + 1.5 * nhieu((u, v, lech), 1.2))
            p = goc + h * (rong / 2 + (u - rong / 2) * co) + n * (sau * nep * (.5 + .5 * t) + .02 * nhieu((u, v, lech), 2) + m * .002) - V((0, 0, v - .02 * nhieu((u, 0, lech), 3) * t))
            c = (.75 + .25 * nep) * (1 - .3 * t)
            return p, [min(1, s * c) for s in sac] + [0], (u / .8, v / .8)
        mat_luoi(l, ham, chia(0, rong, .02), chia(0, dai, .1), vl, n * m)


vai_ru(lanh, (-2.03, .66, 1.68), .42, 1.0, (0, 1, 0), (1, 0, 0), (.05, .055, .04), 3, .05, eo=.6)  # áo khoác treo
for x0, x1 in ((-6.4, -5.2), (-4.3, -3.1)):  # rèm phòng khách
    lanh.than_go((x0 - .2, .16, 2.36), (x1 + .2, .16, 2.36), .012, vl="sat", sac=(.4, .36, .32), n=8, cong=0, go_ghe=0)
    vai_ru(lanh, (x0 - .18, .16, 2.35), .42, 1.75, (1, 0, 0), (0, 1, 0), (.2, .18, .13), 5)
    vai_ru(lanh, (x1 - .2, .16, 2.35), .36, 1.68, (1, 0, 0), (0, 1, 0), (.2, .18, .13), 4)

# ---------- Cây thông khô ----------
CX, CY = -3.05, 4.55
lanh.tron_xoay((CX, CY, 0), [(.15, 0), (.19, .26), (.2, .28), (.17, .28), (.15, .24)], "gom", (.13, .1, .075, 0), 16)
lanh.than_go((CX, CY, .05), (CX + .05, CY, 2.25), .035, .006, vl="vo_thong", sac=(.5, .42, .36), n=8)


def canh_thong(goc, huong, dai):
    goc, h = V(goc), V(huong).normalized()
    ngang = h.cross(V((0, 0, 1))).normalized()
    k = 5
    diem = [goc + h * dai * i / k + V((0, 0, -.22 * dai * (i / k) ** 2)) for i in range(k + 1)]
    for a, b in zip(diem, diem[1:]):
        lanh.than_go(a, b, .006, .004, vl="go_than", sac=(.36, .28, .2), n=5, cong=0, go_ghe=0, doan=1)
    for _ in range(int(dai * 210)):  # kim nâu, rụng thưa
        t = random.uniform(.12, 1) * k
        i = min(k - 1, int(t))
        p = diem[i].lerp(diem[i + 1], t - i)
        g = random.uniform(0, math.tau)
        d = (h * .75 + ngang * math.cos(g) + V((0, 0, 1)) * math.sin(g)).normalized() * random.uniform(.03, .06)
        w = d.cross(V((.3, .5, .8))).normalized() * .0014
        c = random.uniform(.55, 1.1)
        mau = (.27 * c, .19 * c, .09 * c, 0) if random.random() < .85 else (.17 * c, .2 * c, .1 * c, 0)
        lanh.m(tuple(lanh.d(q, mau) for q in (p - w, p + w, p + d)), ((0, 0), (1, 0), (0, 1)), "la_thong")


qua = []
for i in range(74):
    t = (i + .5) / 74
    z, g = .42 + 1.72 * t, i * 2.399
    dai = .78 * (1 - t) + .1
    dai *= random.uniform(.7, 1.05)
    h = (math.cos(g), math.sin(g), .18 + .5 * t)
    canh_thong((CX + .05 * t, CY, z), h, dai)
    if i % 6 == 2:
        qua.append(V((CX, CY, z)) + V(h).normalized() * dai * .85 + V((0, 0, -.22 * dai * .72)))
for p in qua:  # quả châu xỉn màu, không đỏ
    r = random.uniform(.024, .034)
    m = random.choice([(.5, .4, .2, 0), (.36, .4, .42, 0), (.3, .36, .28, 0)])
    lanh.tron_xoay(p + V((0, 0, -r * 2.2)), [(r * math.sin(math.pi * q / 8) + .0005, r - r * math.cos(math.pi * q / 8)) for q in range(9)], "qua_chau", m, 12)
for _ in range(1900):  # kim rụng quanh gốc
    r, g = abs(random.gauss(0, .5)), random.uniform(0, math.tau)
    p = V((CX + r * math.cos(g), CY + r * math.sin(g), .006 + random.uniform(0, .006)))
    a = random.uniform(0, math.tau)
    d, w = V((math.cos(a), math.sin(a), 0)) * .045, V((-math.sin(a), math.cos(a), 0)) * .0016
    c = random.uniform(.5, 1.1)
    if -7.4 < p.x < -2.3 and p.y < 6.1:
        lanh.m(tuple(lanh.d(q, (.3 * c, .21 * c, .1 * c, 0)) for q in (p - w, p + w, p + d)), ((0, 0), (1, 0), (0, 1)), "la_thong")

# ---------- Kính cửa sổ ----------
kinh = Luoi("nha_kinh")
for nen, (a, b, _, lo) in [(0, t) for t in TUONG] + [(TANG, t) for t in TUONG_TREN]:
    a, b = V((*a, nen)), V((*b, nen))
    h = (b - a).normalized()
    for s0, s1, z0, z1 in lo:
        if cua_so(z0):
            kinh.van(a + h * (s0 + s1) / 2 + V((0, 0, (z0 + z1) / 2)), s1 - s0, z1 - z0, .004, h, h.cross(V((0, 0, 1))), "kinh_ban", venh=0, bo=.001, doan=2)


# ==================== Đồ của trại cháy ====================
def giuong_sat(x, y, g, nen=0):
    """Giường tầng sắt trẻ em, cong vì lửa."""
    l = chay_tren if nen else chay
    c, s = math.cos(g), math.sin(g)

    def q(a, b, z):
        return V((x + a * c - b * s + .05 * nhieu((a, b, z), .9, x), y + a * s + b * c + .05 * nhieu((a, b, z), .9, y), nen + z - .05 * abs(a) * z))
    o = dict(vl="sat", sac=(.16, .11, .085), n=7, cong=.012, go_ghe=.08)
    L, W = .72, .34
    for a in (-L, L):
        for b in (-W, W):
            l.than_go(q(a, b, 0), q(a, b, 1.45), .017, **o)
        for z in (.35, .62, 1.05, 1.4):
            l.than_go(q(a, -W, z), q(a, W, z), .012, **o)
        for i in range(1, 4):
            l.than_go(q(a, -W + i * W / 2, .35), q(a, -W + i * W / 2, .62), .007, **o)
    for z in (.35, 1.05):
        for b in (-W, W):
            l.than_go(q(-L, b, z), q(L, b, z), .014, **o)
        for i in range(1, 8):
            a = -L + i * L / 4
            l.than_go(q(a, -W, z), q(a, W, z - .03), .006, **o)


giuong_sat(-4.9, 1.1, .06)
giuong_sat(-6.3, 5.5, -.1)
giuong_sat(-3.3, 4.7, math.pi / 2 + .2)
giuong_sat(-5.0, 8.4, .3)
SAC_CHAY = (.45, .36, .3)
# Tầng hai của trại: dãy giường tầng
for x, y, g in ((-6.6, 9.0, math.pi / 2), (-5.4, 11.9, .1), (-4.0, 9.4, math.pi / 2 - .1), (-2.5, 9.4, math.pi / 2 + .1), (-1.3, 11.6, .2)):
    giuong_sat(x, y, g, TANG)
for cx, cy, nen, so, r in ((-4.6, 11.6, 0, 12, .7), (-6.6, 12.1, 0, 8, .4), (2.9, 7.0, 0, 8, .4), (-5.9, 7.0, TANG, 7, .5), (-2.3, 11.0, TANG, 8, .5), (-6.3, 10.6, TANG, 9, .6)):
    for i in range(so):
        g, d = random.uniform(0, math.tau), random.uniform(.4, 1.2)
        p = V((cx + random.uniform(-r, r), cy + random.uniform(-r, r), nen + .04 + .035 * i))
        h = V((math.cos(g), math.sin(g), random.uniform(-.06, .25))) * d * .5
        (chay_tren if nen else chay).than_go(p - V((h.x, h.y, 0)), p + h, random.uniform(.03, .06), .025, sac=SAC_CHAY, n=9, go_ghe=.25)
ghe(chay, -4.6, 3.2, .7, .3, SAC_CHAY, True)
ghe(chay, -.9, 4.6, 2.2, .3, SAC_CHAY)
for _ in range(46):  # xà rơi, gạch vụn; chừa lối đi
    x, y = random.uniform(-7.2, 2.0), random.uniform(.4, 9.6)
    if (y > 6 and x > -2.2) or (-2.0 < x and y < 6.2 and x < .9 and random.random() < .7):
        continue
    if x > .8:
        continue
    g, d = random.uniform(0, math.tau), random.uniform(.3, 1.1)
    p = V((x, y, .05))
    chay.than_go(p, p + V((math.cos(g) * d, math.sin(g) * d, random.uniform(0, .18))), random.uniform(.02, .05), .02, sac=SAC_CHAY, n=9, go_ghe=.25)
for _ in range(170):
    x, y = random.uniform(-7.3, 2.1), random.uniform(.2, 12.8)
    if (y > 6.2 and x > -.25) or (y > 9.9 and x < -1.75) or (x > .95 and y > 1.6):
        continue
    r = random.uniform(.02, .075)
    da(chay, (x, y, r * .35), (r * 2, r * 1.6, r), (.14, .125, .115), 2, .3, .4)
# Đống xà sập còn đỏ than: phòng khách, chân thang, phòng ăn, cuối hành lang
for cx, cy, so, r in ((-5.9, 4.3, 16, .8), (-3.9, .9, 9, .6), (.35, 5.4, 10, .45), (-5.4, 8.6, 14, .9), (-1.45, 11.9, 6, .3), (-6.6, .7, 8, .5)):
    for i in range(so):
        g, d = random.uniform(0, math.tau), random.uniform(.5, 1.5) * (.6 + r * .5)
        p = V((cx + random.uniform(-r, r), cy + random.uniform(-r, r), .04 + .035 * i))
        h = V((math.cos(g), math.sin(g), random.uniform(-.08, .3))) * d * .5
        chay.than_go(p - V((h.x, h.y, 0)), p + h, random.uniform(.03, .065), .025, sac=SAC_CHAY, n=9, go_ghe=.25)
# Khung vách gỗ trơ xương dựa tường
for (x, y), h in (((-7.3, 1.2), (0, 1)), ((-7.3, 4.6), (0, 1)), ((-2.35, 4.2), (0, 1)), ((-4.0, 6.05), (1, 0)), ((-6.8, 9.85), (1, 0))):
    for i in range(4):
        a = V((x + h[0] * i * .42, y + h[1] * i * .42, 0))
        chay.van(a + V((0, 0, .5)), random.uniform(.9, 1.1) if i % 2 else 1.0, .09, .05, (random.uniform(-.05, .05), random.uniform(-.05, .05), 1), (h[1], h[0], 0), "go_than", SAC_CHAY)
        chay.than_go(a + V((0, 0, .9)), a + V((random.uniform(-.06, .06), random.uniform(-.06, .06), random.uniform(1.3, 2.3))), .045, .012, sac=SAC_CHAY, n=8, go_ghe=.3)
# Nệm cháy quắt trên giường tầng
for x, y, g in ((-4.9, 1.1, .06), (-6.3, 5.5, -.1), (-3.3, 4.7, math.pi / 2 + .2), (-5.0, 8.4, .3)):
    for z in (.4, 1.06):
        for i in range(5):
            if random.random() < .7:
                a = -.55 + i * .27
                da(chay, (x + a * math.cos(g), y + a * math.sin(g), z), (.3, .55, .07), (.3, .26, .22), 3, .35, .2, "go_than")
# Lan can cháy dở
for i in range(0, 9, 2):
    p = V((T["x0"] + .07, T["y0"] + T["sau"] * (i + .5), T["cao"] * (i + 1)))
    chay.than_go(p, p + V((random.uniform(-.05, .05), 0, random.uniform(.25, .8))), .022, .01, sac=SAC_CHAY, n=8, go_ghe=.2)

# ==================== Phòng trẻ em ====================
def giuong_go(x, y, dai=1.75, rong=.82, chan=(.5, .5, .5)):
    """Giường gỗ con, đầu giường quay về +x; chăn gối còn nguyên, phủ bụi."""
    sac = (.5, .4, .3)
    for sx in (-1, 1):
        cao = .95 if sx > 0 else .62
        for sy in (-1, 1):
            lanh.than_go((x + sx * dai / 2, y + sy * rong / 2, 0), (x + sx * dai / 2, y + sy * rong / 2, cao), .032, sac=sac, n=12, cong=.002, go_ghe=.02)
        for i in range(4):
            lanh.van((x + sx * dai / 2, y, cao - .08 - i * .115), rong - .05, .105, .02, (0, 1, 0), (1, 0, 0), "go_van", sac)
    for sy in (-1, 1):
        lanh.van((x, y + sy * rong / 2, .32), dai, .14, .026, (1, 0, 0), (0, 1, 0), "go_van", sac)

    def nem(u, v):
        ria = min(u, dai - u, v, rong - v)
        z = .36 + .12 * min(1, max(0, ria) / .07) ** .5 + .012 * nhieu((x + u, y + v, 0), 5)
        return V((x - dai / 2 + u, y - rong / 2 + v, z)), (.42, .4, .36, 0), (u, v)
    mat_luoi(lanh, nem, chia(.02, dai - .02, .06), chia(.02, rong - .02, .06), "vai_tron", (0, 0, 1))

    def phu(u, v):  # chăn trùm quá mép, kéo lệch
        xa = max(0, abs(v) - rong / 2)
        z = .5 + .03 * nhieu((x + u * 1.3, y + v * 1.3, 2), 3) + .018 * nhieu((x + u, y + v, 7), 9)
        z -= min(.3, xa * 1.0)
        yy = max(-rong / 2 - .035, min(rong / 2 + .035, v)) + .012 * math.sin(u * 21 + x) * (1 if xa else 0)
        c = .8 + .3 * nhieu((u, v, 3), 6)
        return V((x - dai / 2 + .05 + u + .12 * nhieu((v, 0, x), 2), y + yy, z)), [q * c for q in chan] + [0], (u, v)
    mat_luoi(lanh, phu, chia(0, dai * .66, .045), chia(-rong / 2 - .24, rong / 2 + .24, .045), "vai_hoa", (0, 0, 1))

    def goi(g, t):
        a, b = math.cos(g), math.sin(g)
        k = math.sin(t * math.pi) ** .55
        q = max(abs(a), abs(b)) ** .6
        return V((x + dai / 2 - .24 + .15 * a / q * k, y + .27 * b / q * k, .53 - .055 * math.cos(t * math.pi) + .01 * nhieu((a, b, x), 4))), (.5, .48, .43, 0), (g * .2, t * .3)
    mat_luoi(lanh, goi, [math.tau * i / 28 for i in range(29)], [i / 10 for i in range(11)], "vai_tron", (-1, 0, 0))


giuong_go(2.72, 11.66, chan=(.4, .46, .5))
giuong_go(2.72, 8.76, chan=(.5, .47, .36))
# Chiếu giữa phòng
lanh.van((1.95, 10.2, .006), 1.7, 1.25, .006, (1, 0, 0), (0, 0, 1), "chieu", (.5, .47, .38), venh=.003, bo=.002, doan=.1)
# Rương đồ chơi, nắp hé
for sy in (-1, 1):
    lanh.van((.75, 11.86 + sy * .2, .21), .8, .4, .022, (1, 0, 0), (0, 1, 0), "go_van", (.44, .36, .28))
for sx in (-1, 1):
    lanh.van((.75 + sx * .39, 11.86, .21), .4, .4, .022, (0, 1, 0), (1, 0, 0), "go_van", (.44, .36, .28))
lanh.van((.75, 11.86, .02), .78, .4, .022, (1, 0, 0), (0, 0, 1), "go_van", (.44, .36, .28))
lanh.van((.75, 11.9, .5), .84, .45, .024, (1, 0, 0), (0, -.42, 1), "go_van", (.44, .36, .28))
for i, m in enumerate(((.2, .24, .34), (.36, .32, .2), (.2, .3, .22), (.34, .3, .28), (.24, .22, .3))):  # khối gỗ
    g = i * 1.3
    x, y = (1.35, 1.52, 1.44, 1.72, 1.2)[i], (10.55, 10.62, 10.6, 10.35, 10.75)[i]
    lanh.van((x, y, .045 if i != 2 else .118), .07, .07, .07, (math.cos(g), math.sin(g), 0), (0, 0, 1), "go_van", m, venh=0, bo=.005)
# Bàn học thấp, hai ghế đẩu, giấy vẽ, sáp màu
ban(lanh, .72, 8.68, .95, .5, .5, (.48, .38, .28), .045)
for x, y in ((.45, 9.13), (1.4, 8.66)):
    for i in range(2):
        lanh.van((x, y - .07 + .14 * i, .29), .28, .135, .024, (1, 0, 0), (0, 0, 1), "go_van", (.46, .36, .27))
    for sx in (-1, 1):
        for sy in (-1, 1):
            lanh.than_go((x + sx * .13, y + sy * .12, 0), (x + sx * .1, y + sy * .09, .28), .014, sac=(.46, .36, .27), n=8, cong=0, go_ghe=.02)
for i in range(4):
    g = .3 * i - .4
    lanh.van((.5 + .13 * i, 8.66 + .05 * (i % 2), .503 + i * .0012), .297, .21, .001, (math.cos(g), math.sin(g), 0), (0, 0, 1), "vai_tron", (.62, .6, .54), venh=.001, bo=.0002, doan=.05)
for i, m in enumerate(((.3, .06, .05), (.07, .12, .3), (.4, .3, .06), (.07, .2, .1), (.05, .05, .05))):
    g = i * 2.2
    p = V((.95 + .05 * i, 8.6 + .05 * (i * 2 % 5), .512))
    lanh.than_go(p, p + V((math.cos(g), math.sin(g), 0)) * (.075 - .009 * i), .0048, vl="vai_tron", sac=m, n=8, cong=0, go_ghe=0)
# Kệ treo tường và rèm
lanh.van((-.0 + .02, 11.35, 1.35), .9, .2, .024, (0, 1, 0), (0, 0, 1), "go_van", GO)
lanh.than_go((1.05, 12.03, 2.3), (2.65, 12.03, 2.3), .012, vl="sat", sac=(.4, .36, .32), n=8, cong=0, go_ghe=0)
vai_ru(lanh, (1.08, 12.03, 2.29), .4, 1.6, (1, 0, 0), (0, 1, 0), (.17, .18, .17), 5)
vai_ru(lanh, (2.2, 12.03, 2.29), .42, 1.56, (1, 0, 0), (0, 1, 0), (.17, .18, .17), 5)
# Trại cháy: phòng ngủ của bọn trẻ, chỉ còn khung giường
giuong_sat(2.7, 11.6, 0)
giuong_sat(2.7, 8.85, .05)
for i in range(9):
    g = i * 2.4
    p = V((1.0 + .25 * math.cos(g), 11.4 + .3 * math.sin(g), .04 + .03 * i))
    chay.than_go(p - V((math.cos(g), math.sin(g), 0)) * .4, p + V((math.cos(g), math.sin(g), .15)) * .45, .045, .02, sac=SAC_CHAY, n=9, go_ghe=.25)
cua_tre = Luoi("canh_cua_tre")  # gốc ở bản lề, cánh nằm dọc +Y
canh_cua(cua_tre, (0, .01, 0), .88, 2.07, (0, 1, 0), (-1, 0, 0))

# Gỗ trong trại cháy đều thành than; mức cháy theo từng chỗ để còn thớ gỗ nâu
for l in (chay, chay_tren):
    for i, p in enumerate(l.dinh):
        if len(l.mau[i]) == 4 and l.mau[i][3] == 0:
            l.mau[i] = (*l.mau[i][:3], max(.55, min(1, .92 + .3 * nhieu(p, 1.4, 3))))
    l.vl = [{"go_than": "go_than_do", "go_van": "go_than_do", "da": "tuong_chay"}.get(v, v) for v in l.vl]
# Nhà bây giờ: gỗ, sàn, đá thang chỉ sém ở gần nguồn lửa cũ
# Ván diềm bịt khe giữa đầu tường trệt và sàn gác
for a, b in (((-7.5, 6.2), (-7.5, 13)), ((-7.5, 13), (-.15, 13)), ((-.15, 12.2), (-.15, 13)), ((-.15, 12.2), (3.8, 12.2)), ((3.8, 6.2), (3.8, 12.2)),
             ((-7.5, 6.2), (-2.2, 6.2)), ((2.3, 6.2), (3.8, 6.2)), ((-2.2, 6.2), (2.3, 6.2))):
    h = V((b[0] - a[0], b[1] - a[1], 0))
    for l in (lanh_tren, chay_tren):
        l.van(((a[0] + b[0]) / 2, (a[1] + b[1]) / 2, 3.07), h.length + .2, .3, .2, h.normalized(), V((0, 0, 1)).cross(h.normalized()), "go_van", (.2, .16, .13), venh=0, doan=2)
# Phòng kho: ván đóng đinh ngang cửa, nhìn là biết không mở được
for z, g, d in ((.5, .06, 1.16), (1.02, -.09, 1.2), (1.58, .05, 1.14)):
    h = V((math.cos(g), 0, math.sin(g)))
    l = lanh_tren
    l.van((1.05, 7.775, TANG + z), d, .15, .025, h, (0, -1, 0), "go_van", (.5, .41, .32), venh=.006, bo=.005, doan=.15)
    for s in (-.5, -.44, .44, .5):
        q = V((1.05, 7.765, TANG + z)) + h * s + V((0, 0, .03 if abs(s) > .47 else -.03))
        l.than_go(q, q + V((0, -.008, 0)), .009, vl="sat", sac=(.2, .15, .12), n=8, cong=0, go_ghe=0)

for l, bat in ((lanh, 1.0), (lanh_tren, 1.0), (chung, .27), (cua_tre, 0.0), (cua_truoc, .5)):
    ten = {i: v for i, v in enumerate(l.vl)}
    dung = {}
    for o, v in zip(l.mat, l.chi_so):
        if ten[v] in ("go_van", "da_cu"):
            for i in o:
                dung[i] = True
    for i in dung:
        l.mau[i] = (*l.mau[i][:3], tham(l.dinh[i]) * bat)
    l.vl = [{"go_van": "go_sem"}.get(v, v) for v in l.vl]

xuat("nha_chung", [chung.tao(50)])
xuat("nha_lanh", [lanh.tao(), lanh_tren.tao(), kinh.tao()])
xuat("nha_chay", [chay.tao(45), chay_tren.tao(45)])
xuat("nha_cua_tre", [cua_tre.tao()])
xuat("nha_cua_truoc", [cua_truoc.tao()])

# ==================== Va chạm ====================
vc = []


def hop(x0, x1, y0, y1, a, b, doc_=0.0):
    """Hộp đứng; doc_: mép y1 cao thêm bao nhiêu (làm dốc)."""
    p = [(x0, y0, a), (x1, y0, a), (x1, y1, a), (x0, y1, a), (x0, y0, b), (x1, y0, b), (x1, y1, b + doc_), (x0, y1, b + doc_)]
    me = bpy.data.meshes.new("vc")
    me.from_pydata(p, [], [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)])
    o = bpy.data.objects.new(f"vc_{len(vc):02d}-convcolonly", me)
    bpy.context.scene.collection.objects.link(o)
    vc.append(o)


hop(-7.7, 4.0, -2.5, 13.2, -.3, 0)
for nen, ((ax, ay), (bx, by), cao, lo) in [(0, t) for t in TUONG] + [(TANG, t) for t in TUONG_TREN]:
    doc_x = ay == by
    dau, cuoi = (ax, bx) if doc_x else (ay, by)

    def doan(s0, s1, z0, z1):
        if s1 - s0 < .01 or z1 - z0 < .01:
            return
        if doc_x:
            hop(dau + s0, dau + s1, ay - DAY / 2, ay + DAY / 2, nen + z0, nen + z1)
        else:
            hop(ax - DAY / 2, ax + DAY / 2, dau + s0, dau + s1, nen + z0, nen + z1)
    s = 0
    for s0, s1, z0, z1 in sorted(lo):
        doan(s, s0, 0, cao)
        doan(s0, s1, z1, cao)
        doan(s0, s1, 0, cao if cua_so(z0) else z0)   # cửa sổ chắn hẳn
        s = s1
    doan(s, cuoi - dau, 0, cao)
hop(-7.6, 3.9, 6.12, 12.3, TANG - .2, TANG)  # sàn tầng hai
hop(-7.6, -.1, 12.3, 13.1, TANG - .2, TANG)
hop(.6, 1.5, 7.8, 8.0, TANG, TANG + 2.07)     # cửa phòng kho, khóa
yc = T["y0"] + T["sau"] * T["bac"]
hop(T["x0"], T["x1"], T["y0"] - .25, 6.14, -.1, .02, T["cao"] * T["bac"] - .01)  # dốc phủ lên mép sàn gác, không để lại gờ
hop(T["x0"] + .03, T["x0"] + .11, T["y0"] - .1, yc, 0, 1.1, T["cao"] * T["bac"])
hop(-7.5, -6.78, LY - LR, LY + LR, 0, CAO)
hop(-5.85, -4.15, .65, 1.35, 0, .95)
hop(-5.58, -4.42, 1.65, 2.25, 0, .46)
hop(-4.05, -3.55, 1.85, 2.35, 0, .9)
hop(-5.5, -4.65, 2.95, 3.85, 0, .4)
hop(-3.97, -2.53, 5.8, 6.12, 0, 1.9)
hop(CX - .32, CX + .32, CY - .32, CY + .32, 0, 2.0)
hop(-5.4, -3.8, 7.92, 8.78, 0, .76)
for x, y in ((-5.0, 7.65), (-4.2, 7.6), (-4.9, 9.1), (-6.0, 9.6)):
    hop(x - .25, x + .25, y - .25, y + .25, 0, .8)
hop(-7.4, -6.83, 7.2, 9.4, 0, .88)
hop(-2.12, -1.82, .5, 1.5, 0, .75)
hop(1.82, 3.62, 11.22, 12.1, 0, .6)
hop(1.82, 3.62, 8.3, 9.2, 0, .6)
hop(.33, 1.17, 11.62, 12.1, 0, .6)
hop(.24, 1.2, 8.4, 8.94, 0, .52)
xuat("nha_va_cham", vc)
