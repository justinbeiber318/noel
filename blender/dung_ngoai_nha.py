"""Mặt ngoài nhà ông Lâm và sân trước: mái ngói, hiên, ống khói, cổng sắt, rào đá, hòm thư, xe chết máy, sân tuyết.
Xuất nha_ngoai.glb và nha_ngoai_va_cham.glb. Cùng gốc toạ độ với dung_nha_ong_lam.py: cửa trước ở gốc, sân về -Y (Godot +Z).
blender --background --factory-startup --python blender/dung_ngoai_nha.py
"""
import math
import random
import sys
from pathlib import Path

import bpy
from mathutils import Matrix
from mathutils import Vector as V

sys.path.insert(0, str(Path(__file__).parent))
from luoi_chi_tiet import Luoi, chia, da, mat_luoi, nhieu, xuat  # noqa: E402

random.seed(2412)
bpy.ops.wm.read_factory_settings(use_empty=True)
CAO, CAO_SANH = 2.95, 5.8
Y_CONG = -9.0
RAO_TRAI, RAO_PHAI = -9.6, 6.6
NAU, NAU_TOI = (.4, .32, .26), (.28, .22, .18)

mai, vo, rao, dat, xe = Luoi("mai"), Luoi("vo_nha"), Luoi("rao_cong"), Luoi("san_truoc"), Luoi("xe")


# ==================== Mái ngói ====================
def vien_ngoi(goc, eu, ev, n, x, y, r, dai, up, nang):
    sac, am = random.uniform(.55, 1.05), random.random()
    mau = (.46 * sac, (.40 if am > .25 else .33) * sac, (.37 if am > .25 else .27) * sac, 1)
    xo, k, o = random.uniform(-.04, .04), 5, []
    for yy, nn, rr in ((y, nang + .002, r - .012), (y, nang + .014, r), (y + dai, nang, r * .92)):
        o.append([mai.d(goc + eu * (x + xo * (yy - y) + rr * math.cos(g)) + ev * yy + n * (nn + up * rr * math.sin(g) * .62), mau)
                  for g in (math.pi * (.08 + .84 * i / k) for i in range(k + 1))])
    u0, v0 = random.random(), random.random()
    for a in range(2):
        for i in range(k):
            q = [(a, i), (a, i + 1), (a + 1, i + 1), (a + 1, i)]
            if up < 0:
                q.reverse()
            mai.m(tuple(o[s][t] for s, t in q[::-1]), tuple((u0 + t * .02, v0 + s * .1) for s, t in q[::-1]), "ngoi")


def doc_mai(goc, eu, ev, rong, dai, ngoi=True):
    """Một mặt dốc: goc ở góc dưới bên trái, eu dọc diềm, ev ngược dốc."""
    goc, eu, ev = V(goc), V(eu).normalized(), V(ev).normalized()
    n = eu.cross(ev)
    if n.z < 0:
        n = -n
    for lech, huong in ((-.03, -1), (-.012, 1), *([] if ngoi else [(.05, 1)])):
        mat_luoi(mai, lambda u, v: (goc + eu * u + ev * v + n * lech, (.26, .22, .2, 1 if huong > 0 else 0), (u, v)), chia(0, rong, .5), chia(0, dai, .5), "ngoi", n * huong)
    for x in chia(.05, rong - .05, .45):  # rui thò ra dưới diềm
        p = goc + eu * x - n * .07
        mai.van(p + ev * .45, .95, .07, .07, ev, n, "go_than", NAU_TOI, 0, venh=.001)
    mai.van(goc + eu * rong / 2 - n * .05 - ev * .01, rong, .13, .025, eu, ev, "go_than", NAU, .3, venh=.003)
    if not ngoi:
        return
    kx = int(rong / .2)
    for i in range(kx + 1):
        x = .02 + i * (rong - .04) / kx
        for j in range(int(dai / .165) + 1):
            y = -.05 + j * .165
            if y > dai - .1:
                break
            vien_ngoi(goc, eu, ev, n, x + random.uniform(-.006, .006), y + random.uniform(-.012, .012), .098, .225, -1, .055)
            if i < kx and random.random() > .015:
                vien_ngoi(goc, eu, ev, n, x + .1 + random.uniform(-.008, .008), y + random.uniform(-.014, .014), .075, .22, 1, .05)


def bo_noc(a, b):
    a, b = V(a), V(b)
    k = int((b - a).length / .22)
    for i in range(k):
        mai.van(a.lerp(b, (i + .5) / k) + V((0, 0, .05 + .01 * random.random())), .24, .28, .11, b - a, (0, 0, 1), "ngoi", (.42, .38, .36), 1, bo=.03, doan=.3)


# Cánh trái: nóc dọc theo x ở y = 5, mặt sau dừng ở tường khối hai tầng
GT = math.radians(23)
ht, zt = V((0, math.cos(GT), math.sin(GT))), CAO + .12 - .55 * math.tan(GT)
doc_mai((-7.95, -.55, zt), (1, 0, 0), ht, 5.72, 5.55 / math.cos(GT))
NOC_T = zt + 5.55 * math.tan(GT)
doc_mai((-7.95, 6.14, NOC_T - 1.14 * math.tan(GT)), (1, 0, 0), (0, -math.cos(GT), math.sin(GT)), 5.72, 1.14 / math.cos(GT))
bo_noc((-7.95, 5, NOC_T), (-2.25, 5, NOC_T))
# Sảnh: nóc chạy từ trước ra sau, đầu hồi quay ra cổng
GS, XG = math.radians(36), .05
ns = 2.25 + .45
zs = CAO_SANH + .1 - .45 * math.tan(GS)
for s in (-1, 1):
    doc_mai((XG + s * ns, -.6, zs), (0, 1, 0), (-s * math.cos(GS), 0, math.sin(GS)), 7.4, ns / math.cos(GS))
NOC_S = zs + ns * math.tan(GS)
bo_noc((XG, -.6, NOC_S), (XG, 6.8, NOC_S))
for s in (-1, 1):  # ván riềm đầu hồi
    a, b = V((XG + s * ns, -.62, zs - .06)), V((XG, -.62, NOC_S - .06))
    mai.van((a + b) / 2, (b - a).length + .05, .2, .03, b - a, (0, 1, 0), "go_than", NAU, .3, venh=.003)
# Khối hai tầng phía sau: nóc dọc theo x ở y = 9.6. Đoạn giữa bị mái sảnh che nên không lợp từng viên
zk = 5.9 - .45 * math.tan(GT)
for x0, rong, ngoi in ((-7.95, 5.4, True), (-2.55, 5.1, False), (2.55, 1.7, True)):
    doc_mai((x0, 5.75, zk), (1, 0, 0), ht, rong, 3.85 / math.cos(GT), ngoi)
doc_mai((-7.95, 13.45, zk), (1, 0, 0), (0, -math.cos(GT), math.sin(GT)), 12.2, 3.85 / math.cos(GT), False)
NOC_K = zk + 3.85 * math.tan(GT)
bo_noc((-7.95, 9.6, NOC_K), (4.25, 9.6, NOC_K))


# ==================== Tường đầu hồi, chân tường, cửa lá sách ====================
def voi(p, s):
    g = nhieu((s * .6, p.z * .6, 3), 1)
    vet = max(0, nhieu((s * 4, p.z * .3, 1), 1)) * .4
    c = (.78 + .12 * g) * (1 - vet)
    return (c * .8, c * .95, min(1, c * 1.18), max(0, min(1, .16 + .5 * max(0, nhieu((s * .5, p.z * .5, 0), 1, 5)))))


def hoi(goc, h, nua, cao, ra, den=None):
    """Tam giác tường đầu hồi: h dọc tường, tính từ giữa."""
    goc, h = V(goc), V(h)

    def ham(u, t):
        p = goc + h * u + V((0, 0, cao * max(.001, 1 - abs(u) / nua) * t + .01 * nhieu((u, t, 0), 2)))
        return p, voi(p, u), (u / 1.8, p.z / 1.8)
    mat_luoi(vo, ham, chia(-nua, den or nua, .15, (0,)), [i / 12 for i in range(13)], "tuong_voi", ra)


hoi((XG, -.082, CAO_SANH - .02), (1, 0, 0), 2.33, 2.33 * math.tan(GS) + .1, (0, -1, 0))
hoi((-7.582, 5, CAO - .02), (0, 1, 0), 5.08, 5.08 * math.tan(GT) + .1, (-1, 0, 0), 1.2)
for x, ra in ((-7.582, -1), (3.882, 1)):
    hoi((x, 9.6, 5.68), (0, 1, 0), 3.48, 3.48 * math.tan(GT) + .2, (ra, 0, 0))
for z, d in ((5.78, .05), (2.93, .045)):  # đai gỗ
    vo.van((XG, -.1, z), 4.7, .16, d, (1, 0, 0), (0, 1, 0), "go_than", NAU, .5)
for x in (-2.24, 2.34):  # cột góc
    vo.van((x, -.09, 2.9), 5.8, .2, .1, (0, 0, 1), (0, 1, 0), "go_than", NAU, .1)
vo.van((-7.52, -.09, 1.48), 2.95, .2, .1, (0, 0, 1), (0, 1, 0), "go_than", NAU, .1)
# Cửa lá sách tầng trên, đóng kín
for s in (-1, 1):
    x0 = XG + s * .37
    for x in (x0 - .33, x0 + .33):
        vo.van((x, -.115, 4.25), 1.3, .075, .045, (0, 0, 1), (0, 1, 0), "go_than", (.3, .36, .34), .2)
    for z in (3.64, 4.25, 4.86):
        vo.van((x0, -.115, z), .66, .08, .045, (1, 0, 0), (0, 1, 0), "go_than", (.3, .36, .34), .3)
    for i in range(18):
        z = 3.72 + i * .064
        if abs(z - 4.25) > .05:
            vo.van((x0, -.115, z), .6, .062, .009, (1, 0, 0), (0, -1, .9), "go_than", (.27, .33, .31), .25, venh=.003)
vo.van((XG, -.14, 3.56), 1.7, .16, .06, (1, 0, 0), (0, 0, 1), "go_than", NAU, .9)
# Đá chân tường
for a, b, chua in ((-7.6, 2.4, True),):
    x = a
    while x < b:
        w = random.uniform(.22, .5)
        if not (chua and -.85 < x + w / 2 < .85):
            da(vo, (x + w / 2, -.13, .13), (w + .01, .16, .32), (.5, .5, .5), 3, .12, .2)
        x += w
# Ống khói đá của trại cũ, nhô khỏi mái
for t in range(15):
    z = 3.1 + t * .2
    for i in range(2):
        for j in range(2):
            k = .5 - .28 * t / 15
            da(vo, (-7.1 + (i - .5) * .44, 3.1 + (j - .5) * .44, z), (.47, .47, .21), (k, k * .96, k * .93), 3, .12, .22)
for i in range(3):
    da(vo, (-7.4 + i * .3, 3.1, 6.14), (.33, 1.05, .1), (.3, .29, .28), 3, .06, .1)

# ==================== Hiên cửa trước ====================
GH = math.radians(20)
for s in (-1, 1):
    vo.than_go((s * 1.12, -1.4, .02), (s * 1.12, -1.4, 2.5), .07, sac=NAU, tuyet=.1, cong=.004)
    da(vo, (s * 1.12, -1.4, .06), (.3, .3, .2), (.5, .5, .5), 4, .08, .3)
    vo.van((s * 1.12, -.75, 2.52), 1.45, .09, .13, (0, 1, 0), (0, 0, 1), "go_than", NAU)
vo.van((0, -1.4, 2.52), 2.6, .1, .14, (1, 0, 0), (0, 0, 1), "go_than", NAU)
doc_mai((-1.45, -1.75, 2.56), (1, 0, 0), (0, math.cos(GH), math.sin(GH)), 2.9, 1.66 / math.cos(GH))
for i in range(5):  # thềm đá sát mặt sân
    da(vo, (-1.0 + i * .5, -.45, -.055), (.49, .8, .12), (.5, .5, .48), 5, .04, .06)
    da(vo, (-1.0 + i * .5, -1.2, -.055), (.49, .66, .12), (.48, .48, .47), 5, .04, .06)
# Vòng hoa Noel bạc màu bên cửa
for i in range(24):
    g, h = math.tau * i / 24, math.tau * (i + 1) / 24
    vo.than_go((1.06 + .2 * math.cos(g), -.13, 1.72 + .2 * math.sin(g)), (1.06 + .2 * math.cos(h), -.13, 1.72 + .2 * math.sin(h)), .022, sac=(.3, .25, .18), n=8, cong=0, go_ghe=.2)
for i in range(1500):
    g, r = random.uniform(0, math.tau), .2 + random.gauss(0, .03)
    p = V((1.06 + r * math.cos(g), -.12 + random.uniform(-.04, .01), 1.72 + r * math.sin(g)))
    d = V((-math.sin(g) + random.uniform(-.7, .7), random.uniform(-.8, .1), math.cos(g) + random.uniform(-.7, .7))).normalized() * .065
    w = d.cross(V((.3, .5, .8))).normalized() * .0032
    c = random.uniform(.8, 1.7)
    vo.m(tuple(vo.d(q, (.27 * c, .24 * c, .15 * c, 0)) for q in (p - w, p + w, p + d)), ((0, 0), (1, 0), (0, 1)), "la_thong")
for s in (-1, 1):
    vo.van((1.06 + s * .05, -.17, 1.5), .16, .05, .006, (s * .5, 0, -1), (0, 1, 0), "vai_tron", (.42, .39, .33), venh=.01, bo=.001, doan=.03)


# ==================== Sân ====================
def loi(y):
    return .1 + .3 * math.sin(y * .55)


BUOC = [(V((loi(y) + (.12 if i % 2 else -.12), y)), 1) for i, y in enumerate(-8.0 + .62 * i for i in range(9))]


def san(x, y):
    d = max(0, -y - .1)
    z = (.07 * nhieu((x, y, 0), .3) + .035 * nhieu((x, y, 4), 1.1) + .012 * nhieu((x, y, 9), 4)) * min(1, d / 1.4)
    lo = math.exp(-((x - loi(y)) / .85) ** 4) * (y < 0)
    z = z * (1 - .75 * lo) - .012 - .02 * lo
    a = .8 + .4 * nhieu((x, y, 20), .45) + .22 * nhieu((x, y, 21), 1.6) - .42 * lo
    if abs(x) < 1.35 and y > -1.8:
        a -= .6
    if -.9 < y < 0:
        a -= .45 * (1 + y / .9)
    if y < -10.2 and x > -14:  # đường ngoài cổng, vệt bánh
        for r in (-.7, .7):
            v = math.exp(-((x - .4 - r - (y + 12) * .2) / .16) ** 2) if y < -13 else 0
            z -= .03 * v
            a -= .7 * v
    for p, _ in BUOC:
        e = ((x - p.x) / .06) ** 2 + ((y - p.y) / .14) ** 2
        if e < 6:
            z -= .035 / (1 + math.exp((math.sqrt(e) - 1) * 7))
            a -= .5 / (1 + math.exp((math.sqrt(e) - 1) * 7))
    ria = max(0, max(abs(x) - 13, -y - 18, y - 13)) / 3
    return V((x, y, z - .3 * min(1, ria))), (lo, .5, 0, max(0, min(1, a))), (x, y)


def trong_nha(x, y):
    return y > -.05 and -7.5 < x < 2.3 or y > 6 and -7.5 < x < 3.8


def truc(ds):
    ra = []
    for a, b, o in ds:
        ra += chia(a, b, o)[1 if ra else 0:]
    return ra


mat_luoi(dat, san, truc([(-17, -9.6, .35), (-9.6, -2.4, .14), (-2.4, 2.4, .06), (2.4, 6.6, .14), (6.6, 17, .35)]),
         truc([(-22, -13, .3), (-13, -9, .13), (-9, 0, .06), (0, 15, .4)]), "nen_dat", (0, 0, 1), trong_nha)


# ==================== Cổng, rào, hòm thư ====================
for s in (-1, 1):  # trụ đá
    z = 0
    for t in range(11):
        for i in range(2):
            le = (i - .5) * .27
            c = (.29, .56, .205) if t % 2 else (.56, .29, .205)
            q = (le, 0) if t % 2 else (0, le)
            da(rao, (s * 1.62 + q[0], Y_CONG + q[1], .1 + t * .2), c, (.52, .52, .53), 3, .12, .25)
    da(rao, (s * 1.62, Y_CONG, 2.27), (.7, .7, .14), (.5, .5, .5), 5, .06, .12)
    rao.tam_tuyet((s * 1.62 - .33, Y_CONG - .33, 2.32), (.66, 0, 0), (0, .66, 0), .11)


def rao_da(a, b, cao=.95):
    a, b = V(a), V(b)
    dai, h = (b - a).length, (b - a).normalized()
    ng, z = V((-h.y, h.x, 0)), 0
    while z < cao:
        ct, day = random.uniform(.15, .2), .5 - .2 * z / cao
        for m in (-1, 1):
            s = random.uniform(-.1, .1)
            while s < dai:
                w = random.uniform(.22, .5)
                p = a + h * (s + w / 2) + ng * m * day * .26
                c = (w * 1.05, day * .62, ct * 1.2) if abs(h.x) > .5 else (day * .62, w * 1.05, ct * 1.2)
                da(rao, p + V((0, 0, z + ct * .45 + random.uniform(-.015, .015))), c, (.5, .5, .52), 3, .2, .45)
                s += w
        z += ct
    rao.tam_tuyet(a - ng * .16 + V((0, 0, cao - .02)), h * dai, ng * .32, .1, lon=.7, du=.05)


rao_da((-1.9, Y_CONG, 0), (RAO_TRAI, Y_CONG, 0))
rao_da((1.9, Y_CONG, 0), (RAO_PHAI, Y_CONG, 0))
for x, (xc, yc) in ((RAO_TRAI, (-7.6, .7)), (RAO_PHAI, (2.4, .7))):  # rào gỗ hai bên
    diem = [V((x, Y_CONG + .3 + i * (.4 - Y_CONG) / 6, 0)) for i in range(7)]
    k = 2 if abs(xc - x) < 3 else 3
    diem += [V((x + (xc - x) * i / k, yc, 0)) for i in range(1, k + 1)]
    for p in diem:
        rao.than_go(p + V((0, 0, -.3)), p + V((random.uniform(-.05, .05), random.uniform(-.05, .05), 1.35)), .06, .05, sac=NAU, tuyet=.8, n=12, cong=.02, go_ghe=.1)
    for p, q in zip(diem, diem[1:]):
        for z in (.35, .75, 1.13):
            rao.van((p + q) / 2 + V((0, 0, z + random.uniform(-.04, .04))), (q - p).length + .15, .11, .035, q - p + V((0, 0, random.uniform(-.07, .07))), (q - p).cross(V((0, 0, 1))), "go_than", NAU, .7, venh=.012)
# Cổng sắt khép, quấn xích
for s in (-1, 1):
    x0, x1 = s * 1.33, s * .03
    for x in (x0, x1):
        rao.than_go((x, Y_CONG, .06), (x, Y_CONG, 2.0), .022, vl="sat", sac=(.3, .24, .2), n=10, cong=0, go_ghe=.03)
    for z in (.14, 1.0, 1.72):
        rao.than_go((x0, Y_CONG, z), (x1, Y_CONG, z), .016, vl="sat", sac=(.3, .24, .2), n=8, cong=.003, go_ghe=.03)
    for i in range(1, 9):
        x = x0 + (x1 - x0) * i / 9
        zz = 1.9 + .22 * math.sin(math.pi * .5 * i / 9)
        rao.than_go((x, Y_CONG, .1), (x, Y_CONG, zz), .009, vl="sat", sac=(.3, .24, .2), n=7, cong=.003, go_ghe=.03)
        rao.tron_xoay((x, Y_CONG, zz - .01), [(.009, 0), (.02, .03), (.013, .06), (.001, .11)], "sat", (.3, .24, .2, 0), 8)
for i in range(9):  # xích
    g = i / 8 * math.pi
    p = V((.07 * math.cos(g), Y_CONG + .045, 1.02 - .13 * math.sin(g)))
    rao.than_go(p - V((.016, 0, .01)), p + V((.016, 0, .01 * (-1) ** i)), .007, vl="sat", sac=(.42, .38, .34), n=7, cong=0, go_ghe=0)
# Hòm thư cạnh lối đi, mặt quay ra cổng
HX, HY = 1.25, -6.1
rao.than_go((HX, HY, -.3), (HX + .02, HY, 1.08), .045, sac=NAU, tuyet=.2, n=12, cong=.012, go_ghe=.08)
for m, c, h, n in (((HX, HY - .13, 1.24), (.36, .3), (1, 0, 0), (0, 1, 0)), ((HX, HY + .13, 1.24), (.36, .3), (1, 0, 0), (0, 1, 0)),
                   ((HX - .18, HY, 1.24), (.26, .3), (0, 1, 0), (1, 0, 0)), ((HX + .18, HY, 1.24), (.26, .3), (0, 1, 0), (1, 0, 0)), ((HX, HY, 1.1), (.36, .26), (1, 0, 0), (0, 0, 1))):
    rao.van(m, c[0], c[1], .02, h, n, "go_than", (.3, .3, .27), .1, venh=.002)
for s in (-1, 1):
    rao.van((HX + s * .11, HY, 1.45), .34, .27, .018, (0, 1, 0), (s * .5, 0, 1), "go_than", NAU, 1, venh=.002)
rao.van((HX, HY - .143, 1.335), .2, .022, .006, (1, 0, 0), (0, 1, 0), "sat", (.05, .05, .05), venh=0, bo=.001)

# ==================== Xe chết máy ngoài cổng ====================
DAI_XE, NUA_XE = 3.6, .79


def noi(x, ds):
    for (a, p), (b, q) in zip(ds, ds[1:]):
        if x <= b:
            t = max(0, (x - a) / (b - a))
            t = t * t * (3 - 2 * t)
            return p + (q - p) * t
    return ds[-1][1]


def mat_xe(s, k, day=0.0):
    """s: 0 mũi xe – 1 đuôi; k: 0 gầm – 1 giữa nóc."""
    w = NUA_XE * noi(s, [(0, .8), (.1, .96), (.3, 1), (.8, 1), (1, .88)])
    eo = noi(s, [(0, .66), (.08, .78), (.3, .92), (.8, .97), (1, .94)])
    noc = noi(s, [(.24, 0), (.44, 1), (.8, 1), (.98, .32)]) if s > .24 else 0
    dinh = eo + .04 + noc * .52
    diem = [(w * .8, .2), (w * .97, .3), (w, .5), (w * .985, eo - .1), (w * .95, eo), (w * (.93 - .08 * noc), eo + (dinh - eo) * .45),
            (w * (.88 - .14 * noc), eo + (dinh - eo) * .88), (w * (.72 - .12 * noc), dinh), (w * .35, dinh + .02), (0, dinh + .025)]
    t = k * (len(diem) - 1)
    i = min(len(diem) - 2, int(t))
    f = t - i
    q = [diem[max(0, i - 1)], diem[i], diem[i + 1], diem[min(len(diem) - 1, i + 2)]]
    x, z = (.5 * (2 * q[1][a] + (q[2][a] - q[0][a]) * f + (2 * q[0][a] - 5 * q[1][a] + 4 * q[2][a] - q[3][a]) * f * f + (3 * q[1][a] - q[0][a] - 3 * q[2][a] + q[3][a]) * f ** 3) for a in (0, 1))
    mep = .1 * (max(0, 1 - s / .06) ** 2 + max(0, 1 - (1 - s) / .05) ** 2) * (1 - k * .5)
    return V((max(0, x + day * .4) if k < 1 else 0, DAI_XE * (.5 - s) - mep * (1 if s < .5 else -1) * 0, z + day))


ss, ks = chia(0, 1, .02), chia(0, 1, .03)


def kinh(s, k):
    ben = .33 < s < .9 and .475 < k < .63 and abs(s - .585) > .014 and abs(s - .34) > .02
    truoc = .285 < s < .42 and k > .7
    sau = .83 < s < .955 and k > .72
    return ben or truoc or sau


for m in (-1, 1):
    for vl, loc in (("son_xe", lambda s, k: kinh(s, k)), ("kinh_xe", lambda s, k: not kinh(s, k))):
        mat_luoi(xe, lambda s, k: (V((m, 1, 1)) * mat_xe(s, k), (1, 1, 1, 0), (s * 3, k)), ss, ks, vl, (m, 0, .3), loc)

    def tuyet_xe(s, k):
        p = mat_xe(s, k)
        d = .055 * min(1, (k - .74) / .05) * min(1, s / .03, (1 - s) / .03) * (.6 + 1.3 * max(0, .5 + nhieu((p.x * m, p.y, 0), 2.2)))
        return V((p.x * m, p.y, p.z + d - .004)), (1, 1, 1, 1), (p.x * m, p.y)
    mat_luoi(xe, tuyet_xe, ss, chia(.74, 1, .025), "tuyet", (0, 0, 1), lambda s, k: .27 < s < .43)  # kính trước gạt sạch
    for y in (1.13, -1.1):  # hốc bánh, bánh, mâm
        for r, x0, x1, vl, sac in ((.345, .60, .803, "nhua", (.012, .012, .013)), (.285, .62, .815, "nhua", (.03, .03, .032)), (.18, .7, .824, "sat", (.45, .45, .46))):
            xe.than_go((m * x0, y, .285), (m * x1, y, .285), r, vl=vl, sac=sac, n=28, cong=0, go_ghe=0)
    xe.than_go((m * .54, 1.66, .64), (m * .55, 1.79, .63), .1, vl="den_xe", sac=(1, 1, 1), n=20, cong=0, go_ghe=0)
    xe.van((m * .56, -1.79, .78), .2, .1, .03, (0, 0, 1), (0, 1, 0), "nhua", (.12, .012, .01), venh=0)
    xe.van((m * .84, .62, .98), .13, .1, .07, (1, 0, 0), (0, 1, 0), "nhua", (.05, .05, .055), venh=0, bo=.02)
for s in (-1, 1):  # mũi và đuôi xe khép kín
    e = 0 if s > 0 else 1
    vien = [mat_xe(e, k) for k in ks]
    giua = V((0, vien[0].y + s * .05, .5))
    for m in (-1, 1):
        for p, q in zip(vien, vien[1:]):
            i = [xe.d(a, (1, 1, 1, 0)) for a in (V((p.x * m, p.y, p.z)), V((q.x * m, q.y, q.z)), giua)]
            if s * m < 0:
                i.reverse()
            xe.m(tuple(i), ((0, 0), (1, 0), (.5, 1)), "son_xe")
    xe.van((0, s * 1.83, .36), 1.36, .2, .07, (1, 0, 0), (0, 1, 0), "nhua", (.05, .05, .055), venh=0, bo=.03)
    xe.van((0, s * 1.875, .46), .44, .12, .012, (1, 0, 0), (0, 1, 0), "nhua", (.5, .5, .48), venh=0)
xe.van((0, 1.8, .58), .8, .1, .03, (1, 0, 0), (0, 1, 0), "nhua", (.02, .02, .022), venh=0)
XE = Matrix.Translation((.5, -12.4, .0)) @ Matrix.Rotation(math.radians(9), 4, "Z")
xe.dinh = [tuple(XE @ V(p)) for p in xe.dinh]

# Rừng thưa bên kia đường
cay = Luoi("cay_ngoai")
for _ in range(80):
    x, y = random.uniform(-34, 34), random.uniform(-44, -18)
    c, q = random.uniform(5, 10.5), random.uniform(0, math.pi)
    for k in range(2):
        w = V((math.cos(q + k * math.pi / 2), math.sin(q + k * math.pi / 2), 0)) * c * .375
        g = V((x, y, -.35))
        i = [cay.d(p, (1, 1, 1, 1)) for p in (g - w, g + w, g + w + V((0, 0, c)), g - w + V((0, 0, c)))]
        cay.m(tuple(i), ((0, 0), (1, 0), (1, 1), (0, 1)), "the_thong")

xuat("nha_ngoai", [cay.tao(), mai.tao(), vo.tao(), rao.tao(), dat.tao(180), xe.tao(50)])

# ==================== Va chạm ====================
vc = []


def hop(x0, x1, y0, y1, a, b):
    p = [(x, y, z) for z in (a, b) for x, y in ((x0, y0), (x1, y0), (x1, y1), (x0, y1))]
    me = bpy.data.meshes.new("vc")
    me.from_pydata(p, [], [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)])
    o = bpy.data.objects.new(f"vn_{len(vc):02d}-convcolonly", me)
    bpy.context.scene.collection.objects.link(o)
    vc.append(o)


hop(-12, 9, -11, -2.5, -.3, 0)
hop(-12, -7.7, -2.5, 2, -.3, 0)
hop(4.0, 9, -2.5, 2, -.3, 0)
hop(RAO_TRAI - .3, RAO_PHAI + .3, Y_CONG - .28, Y_CONG + .28, 0, 3)
hop(RAO_TRAI - .2, RAO_TRAI + .1, Y_CONG, .9, 0, 3)
hop(RAO_PHAI - .1, RAO_PHAI + .2, Y_CONG, .9, 0, 3)
hop(RAO_TRAI, -7.5, .6, .8, 0, 3)
hop(2.3, RAO_PHAI, .6, .8, 0, 3)
hop(1.02, 1.5, HY - .16, HY + .16, 0, 1.6)
for s in (-1, 1):
    hop(s * 1.12 - .1, s * 1.12 + .1, -1.5, -1.3, 0, 2.5)
xuat("nha_ngoai_va_cham", vc)
