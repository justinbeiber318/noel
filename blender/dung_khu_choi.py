"""Khu chơi chương 1: trong nhà, lán củi, tủ trốn, bờ rào kín, cổng sạt lở, va chạm và đồ nhặt được.

Dùng lại kích thước và hàm của nhà, nên chạy script này cũng dựng lại nhà và sân.
Xuất: khu_choi.glb, tu_go.glb, va_cham.glb, va chai_dau, chia_khoa, to_giay, so_truc, xich_khoa.
"""
import math
import random
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bpy
from mathutils import Vector

from dung_nha_trinh_tuong import (DAY, LO, NAU, NAU_TOI, NUA, SAN, SAU, YH, YK, Luoi, bo_rao, cao, chia, mat_luoi, nhieu, xuat)

random.seed(1112)
V = Vector
NGOAI = NUA + .02

# ==================== Trong nhà ====================
nt = Luoi("noi_that")
YT, TRAN = -SAU + DAY, 2.84


def trong_nha(u, v):
    c = .82 + .18 * nhieu((u, v, 2), .8) - .35 * math.exp(-((v - SAN) / .3) ** 2)
    return V((u, YT + .012 * nhieu((u, v, 0), 1.4), v)), (.6 * c, .46 * c, .32 * c, 0), (u / 2, v / 2)


mat_luoi(nt, trong_nha, chia(-NUA, NUA, .2, [q for l in LO for q in l[:2]]), chia(SAN - .02, TRAN + .05, .2, [q for l in LO for q in l[2:]]),
         "dat_nen", (0, 1, 0), lambda u, v: any(a < u < b and c < v < d for a, b, c, d in LO))
for i in range(17):  # trần ván gác
    x = -NUA + .25 + i * .49
    nt.van((x, (.95 - SAU) / 2, TRAN), 3.6, .485, .03, (0, 1, 0), (0, 0, 1), "go_than", NAU_TOI, 0, venh=.006, doan=.4)

# Lò sưởi đá, ngay dưới ống khói
LX, LY = 2.3, .90
for t in range(6):
    z = SAN + .1 + t * .19
    for s in (-1, 1):
        for k in range(2):
            nt.da((LX + s * (.62 + .02 * random.random()), LY - .12 - .27 * k, z), (.34, .3, .21), (.62, .58, .56), 0, 4, .12, random.uniform(-.06, .06), .35)
for i in range(5):
    nt.da((LX - .60 + i * .30, LY - .27, SAN + 1.26), (.33, .58, .22), (.6, .56, .54), 0, 4, .1, 0, .3)
nt.van((LX, LY - .34, SAN + 1.42), 1.75, .52, .09, (1, 0, 0), (0, 0, 1), "go_than", NAU_TOI, 0, bo=.015)
for t in range(5):  # ống khói thu dần lên trần
    w = 1.3 - .1 * t
    for i in range(4):
        nt.da((LX + (i - 1.5) * w / 4, LY - .16, SAN + 1.58 + t * .19), (w / 4 * 1.06, .4, .21), (.5, .47, .45), 0, 3, .12, 0, .35)
nt.van((LX, LY - .01, SAN + .62), .95, 1.2, .02, (1, 0, 0), (0, -1, 0), "da_chay", (1, 1, 1), 0)
nt.van((LX, LY - .28, SAN + .02), .95, .55, .05, (1, 0, 0), (0, 0, 1), "da_chay", (1, 1, 1), 0)
for i in range(5):
    g = random.uniform(-.5, .5)
    a = V((LX - .22 + i * .11, LY - .28 + random.uniform(-.08, .08), SAN + .10 + .035 * (i % 2)))
    h = V((math.cos(g), math.sin(g), .1)) * .24
    nt.than_go(a - h, a + h, .042, .036, "go_chay", (1, 1, 1), 0, 12, .06, .01, .16)
for _ in range(60):  # than còn đỏ
    p = V((LX + random.gauss(0, .17), LY - .28 + random.gauss(0, .09), SAN + .06 + random.random() * .03))
    nt.da(p, (.05, .045, .035), (1, 1, 1), 0, 2, .2, random.random(), .4)
    for q in range(6 * 4):
        nt.chi_so[-1 - q] = nt._vl("than_hong") if _ % 3 else nt._vl("go_chay")

# Bàn, ghế dài
BX, BY = -2.2, -.55
for i in range(4):
    nt.van((BX, BY - .28 + i * .187, SAN + .74), 1.5, .183, .04, (1, 0, 0), (0, 0, 1), sac=(.62, .52, .44), venh=.003)
for sx in (-1, 1):
    for sy in (-1, 1):
        nt.van((BX + sx * .62, BY + sy * .26, SAN + .36), .72, .075, .075, (0, 0, 1), (0, -1, 0), "go_than", NAU_TOI, bo=.01)
    nt.van((BX + sx * .62, BY, SAN + .64), .56, .08, .03, (0, 1, 0), (1, 0, 0), "go_than", NAU_TOI)
nt.van((BX, BY - .72, SAN + .43), 1.4, .26, .04, (1, 0, 0), (0, 0, 1), sac=(.6, .5, .42), venh=.003)
for sx in (-1, 1):
    nt.van((BX + sx * .55, BY - .72, SAN + .2), .42, .22, .04, (0, 0, 1), (1, 0, 0), sac=(.55, .46, .39))

# ==================== Lán củi sau nhà ====================
lan = Luoi("lan_cui")
CX, CY, RX, RY = -4.7, 8.4, 1.75, 1.35  # tâm, nửa rộng, nửa sâu; miệng lán quay về phía nhà (-Y)
z0 = cao(CX, CY)
for sx in (-1, 1):
    for sy, h in ((-1, 2.35), (1, 1.95)):
        x, y = CX + sx * RX, CY + sy * RY
        lan.than_go((x, y, cao(x, y) - .2), (x, y, z0 + h), .075, .065, sac=NAU, tuyet=.2, n=14, cong=.02, go_ghe=.08)


def vach(a, b, h0, h1, thieu=.0):
    """Vách ván đứng, cao dần từ h0 tới h1."""
    a, b = V(a), V(b)
    l, h = (b - a).length, (b - a).normalized()
    n = int(l / .175)
    for i in range(n):
        if random.random() < thieu:
            continue
        t = (i + .5) / n
        p = a + h * l * t
        H = h0 + (h1 - h0) * t - random.uniform(0, .06)
        lan.van((p.x, p.y, z0 + H / 2 - .02), H, .165, .025, (0, 0, 1), (-h.y, h.x, 0), sac=(.52, .46, .41), tuyet=.15, venh=.007)
    for z in (.45, 1.5):
        lan.van((*((a + b) / 2 + V((h.y, -h.x, 0)) * .035).xy, z0 + z), l, .07, .04, h, (-h.y, h.x, 0), "go_than", NAU_TOI, .1)


vach((CX - RX, CY + RY, 0), (CX + RX, CY + RY, 0), 1.93, 1.93)
vach((CX - RX, CY - RY, 0), (CX - RX, CY + RY, 0), 2.3, 1.93, .04)
vach((CX + RX, CY - RY, 0), (CX + RX, CY + RY, 0), 2.3, 1.93, .04)
vach((CX - RX, CY - RY, 0), (CX - .55, CY - RY, 0), 2.3, 2.3)
hm = V((0, 2 * RY + .7, -.52)).normalized()
for i in range(20):  # mái ván đè đá
    lan.van((CX - RX - .2 + i * .205, CY, z0 + 2.2), 2 * RY + .75, .2, .025, hm, (0, -hm.z, hm.y), sac=(.45, .41, .38), tuyet=1, venh=.01)
for i in range(6):
    x, y = CX + random.uniform(-RX, RX), CY + random.uniform(-RY, RY)
    lan.da((x, y, z0 + 2.27 - (y - CY) * .152), (.26, .22, .13), (.8, .8, .85), 1, 3, .15, random.random())
for t in range(8):  # củi xếp góc phải
    for i in range(8 - t % 2):
        x, z = CX + .55 + i * .135 + (t % 2) * .067, z0 + .06 + t * .112
        lan.than_go((x, CY + RY - .55, z), (x, CY + RY - .1, z), random.uniform(.052, .066), vl="vo_thong", sac=(.55, .49, .44), n=11, doan=.12, cong=.006,
                    go_ghe=.14, khe=.35, o_vl=.5, dau_vl="go_than", dau_sac=(.9, .77, .58))
lan.than_go((CX - .35, CY + RY - .03, z0 + 1.42), (CX - .35, CY + RY - .12, z0 + 1.45), .006, vl="sat", sac=(1, 1, 1), n=6, cong=0)  # đinh treo chìa

# ==================== Bờ rào khép kín, cổng bị đá lở lấp ====================
rk, doan_rao = Luoi("cong_lo"), []
RAO = [[(5.72, -6.2), (8.4, -5.0), (8.6, 11.6), (-8.6, 11.6), (-8.4, -5.0), (-5.86, -6.2)],
       [(6.1, -11.4), (5.7, -14.7), (2.0, -15.3)], [(-6.2, -11.4), (-5.7, -14.7), (-1.4, -15.3)]]
for day in RAO:
    for a, b in zip(day, day[1:]):  # mỗi đoạn một vật để khuất thì khỏi vẽ
        doan_rao.append(Luoi(f"rao_{len(doan_rao)}"))
        bo_rao((*a, 0), (*b, 0), .95, doan_rao[-1], k=2)
for x in (-1.35, 1.95):
    rk.da((x, -15.3, .55), (.5, .5, 1.5), (.8, .8, .85), 1, 5, .12, .1, .4)
for _ in range(46):
    x, y = .3 + random.gauss(0, .95), -15.6 - abs(random.gauss(0, .9))
    r = random.uniform(.35, 1.15)
    rk.da((x, y, r * .3 + max(0, 1.1 - abs(x - .3) * .5) * random.random()), (r, r * random.uniform(.7, 1.1), r * random.uniform(.6, .9)),
          (.62, .58, .56), .7, 6, .26, random.uniform(0, 6), .6)
for i in range(3):  # cây đổ vắt ngang
    a = V((-2.4 + i * .5, -15.9 - i * .5, .5 + i * .35))
    rk.than_go(a, a + V((4.4, .5 - i * .6, .7 - i * .3)), .13 - .02 * i, .08, "vo_thong", (.5, .45, .42), .8, 14, .2, .06, .12)
xuat("khu_choi", [l.tao() for l in (nt, lan, rk, *doan_rao)])

# ==================== Tủ trốn (gốc ở chân, mặt trước -Y) ====================
tu = Luoi("tu_go")
W, D, H = .46, .36, 1.95
SG = (.44, .36, .30)
for s in (-1, 1):
    for i in range(3):
        tu.van((s * W, -D + .12 + i * .24, H / 2), H - .1, .235, .028, (0, 0, 1), (1, 0, 0), sac=SG, venh=.004)
for i in range(5):
    tu.van((-W + .092 + i * .184, D, H / 2), H - .1, .18, .022, (0, 0, 1), (0, -1, 0), sac=SG, venh=.004)
for z in (.07, H - .03):
    for i in range(3):
        tu.van((0, -D + .12 + i * .24, z), 2 * W + .1, .235, .035, (1, 0, 0), (0, 0, 1), sac=SG, tuyet=.6 if z > 1 else 0, venh=.003)
for i in range(5):  # cánh nan, hở khe để nhìn ra
    tu.van((-W + .092 + i * .184, -D, .62), 1.06, .166, .024, (0, 0, 1), (0, -1, 0), sac=(.5, .41, .34), venh=.004)
for i in range(9):
    tu.van((0, -D, 1.2 + i * .078), 2 * W - .1, .046, .02, (1, 0, 0), (0, -.86, .5), sac=(.5, .41, .34), venh=.002)
for s in (-1, 1):
    tu.van((s * (W - .03), -D - .012, H / 2), H - .12, .07, .035, (0, 0, 1), (0, -1, 0), "go_than", NAU_TOI)
tu.van((0, -D - .012, 1.13), 2 * W - .08, .07, .035, (1, 0, 0), (0, -1, 0), "go_than", NAU_TOI)
tu.tron_xoay((.3, -D - .04, 1.12), [(.01, 0), (.018, .01), (.018, .024), (.01, .034)], "sat", (1, 1, 1, 0), 10)
xuat("tu_go", [tu.tao()])

# ==================== Đồ nhặt ====================
c = Luoi("chai_dau")
c.tron_xoay((0, 0, 0), [(.034, 0), (.038, .008), (.038, .13), (.03, .165), (.014, .19), (.013, .225), (.016, .228), (.016, .24)], "thuy_tinh_dau", (.3, .19, .06, 0), 20)
c.tron_xoay((0, 0, .235), [(.011, 0), (.012, .025), (.010, .03)], "go_than", (.6, .45, .3, 0), 12)
c.tron_xoay((0, 0, .04), [(.0388, 0), (.0390, .07)], "giay", (.62, .54, .38, 0), 20)
xuat("chai_dau", [c.tao()])

c = Luoi("chia_khoa")  # treo thẳng đứng, gốc ở lỗ treo
for i in range(16):
    g, h = math.tau * i / 16, math.tau * (i + 1) / 16
    c.than_go((.017 * math.cos(g), 0, .017 * math.sin(g) - .017), (.017 * math.cos(h), 0, .017 * math.sin(h) - .017), .0036, vl="dong", sac=(.8, .8, .8), n=8, cong=0, go_ghe=0)
c.than_go((0, 0, -.034), (0, 0, -.115), .0042, vl="dong", sac=(.8, .8, .8), n=10, cong=0, go_ghe=.03, doan=.02)
c.van((.012, 0, -.098), .02, .007, .005, (1, 0, 0), (0, 1, 0), "dong", (.8, .8, .8), bo=.001)
c.van((.010, 0, -.110), .016, .007, .005, (1, 0, 0), (0, 1, 0), "dong", (.8, .8, .8), bo=.001)
c.van((.0, 0, .05), .11, .035, .008, (0, 0, 1), (0, 1, 0), "go_than", (.75, .6, .45), bo=.003)
xuat("chia_khoa", [c.tao()])

c = Luoi("to_giay")


def giay(u, v):
    z = .004 + .006 * nhieu((u * 9, v * 9, 1), 1) + .012 * max(0, u / .105) ** 3
    b = .82 + .15 * nhieu((u, v, 4), 14)
    return V((u, v, z)), (b, .9 * b, .72 * b, 0), (u, v)


for ra in (1, -1):
    mat_luoi(c, giay, chia(-.105, .105, .02), chia(-.148, .148, .02), "giay", (0, 0, ra))
xuat("to_giay", [c.tao()])

c = Luoi("so_truc")
c.van((0, 0, .014), .21, .15, .024, (0, 1, 0), (0, 0, 1), "giay", (.72, .64, .48), venh=.001, bo=.002)
c.van((0, 0, .029), .216, .157, .004, (0, 1, 0), (0, 0, 1), "da_thuoc", (.6, .5, .42), venh=.001, bo=.001)
c.van((0, 0, .001), .216, .157, .004, (0, 1, 0), (0, 0, 1), "da_thuoc", (.6, .5, .42), venh=.001, bo=.001)
xuat("so_truc", [c.tao()])

c = Luoi("xich_khoa")  # xích vắt qua khe hai cánh cửa, gốc ở ổ khoá
for i in range(15):
    t = -1 + 2 * i / 14
    p = V((t * .2, -.01, .055 - .055 * t * t * -1 - .055))
    h = V((1, 0, .5 * t)).normalized()
    ph = V((0, 1, 0)) if i % 2 else V((-h.z, 0, h.x))
    ds = [p + h * .019 * math.cos(g) + ph * .010 * math.sin(g) for g in (math.tau * k / 10 for k in range(11))]
    for a, b in zip(ds, ds[1:]):
        c.than_go(a, b, .0032, vl="sat", sac=(.8, .75, .7), n=6, cong=0, go_ghe=0)
c.van((0, -.028, -.045), .07, .06, .026, (0, 0, 1), (0, -1, 0), "sat", (.9, .8, .7), bo=.006, doan=.02)
for s in (-1, 1):
    c.than_go((s * .017, -.028, -.012), (s * .017, -.028, .015), .005, vl="sat", sac=(1, 1, 1), n=8, cong=0)
c.than_go((-.017, -.028, .015), (.017, -.028, .015), .005, vl="sat", sac=(1, 1, 1), n=8, cong=0)
xuat("xich_khoa", [c.tao()])

# ==================== Va chạm ====================
vc = []


def khoi_vc(dinh, mat, duoi):
    me = bpy.data.meshes.new("vc")
    me.from_pydata([tuple(p) for p in dinh], [], mat)
    vat = bpy.data.objects.new(f"vc_{len(vc):02d}-{duoi}", me)
    bpy.context.scene.collection.objects.link(vat)
    vc.append(vat)


HOP = [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)]


def hop(x0, x1, y0, y1, a, b):
    khoi_vc([(x0, y0, a), (x0, y1, a), (x1, y1, a), (x1, y0, a), (x0, y0, b), (x0, y1, b), (x1, y1, b), (x1, y0, b)], HOP, "convcolonly")


def tuong_rao(a, b, d=.3, h=3.0):
    a, b = V((*a, 0)), V((*b, 0))
    t = (b - a).normalized()
    a, b, n = a - t * .15, b + t * .15, V((-t.y, t.x, 0)) * d
    p = [a - n, a + n, b + n, b - n]
    khoi_vc([q + V((0, 0, -.5)) for q in p] + [q + V((0, 0, h)) for q in p], HOP, "convcolonly")


xs, ys = chia(-9.4, 9.4, .3), chia(-16.4, 12.4, .3)
khoi_vc([(x, y, cao(x, y)) for x in xs for y in ys],
        [(i * len(ys) + j, (i + 1) * len(ys) + j, (i + 1) * len(ys) + j + 1, i * len(ys) + j + 1) for i in range(len(xs) - 1) for j in range(len(ys) - 1)], "colonly")
hop(-4.5, 4.5, YH - .02, -SAU, -.3, SAN)              # nền hiên
hop(-NUA, NUA, -SAU, .95, -.3, SAN - .01)              # nền trong nhà
khoi_vc([(-.95, YH - 1.0, -.06), (.95, YH - 1.0, -.06), (.95, YH, SAN), (-.95, YH, SAN), (.95, YH, -.3), (-.95, YH, -.3)],
        [(0, 1, 2, 3), (0, 3, 5), (1, 4, 2), (3, 2, 4, 5), (0, 5, 4, 1)], "convcolonly")  # dốc thay bậc thềm
hop(-NGOAI, -.62, -SAU, YT, 0, 3.4)
hop(.62, NGOAI, -SAU, YT, 0, 3.4)
hop(-NGOAI, -NUA + DAY, -SAU, SAU, 0, 3.4)
hop(NUA - DAY, NGOAI, -SAU, SAU, 0, 3.4)
hop(-NGOAI, NGOAI, .9, SAU + .02, 0, 3.4)
hop(LX - .85, LX + .85, .32, .95, 0, 2.8)
hop(BX - .78, BX + .78, BY - .88, BY + .4, 0, SAN + .76)
for x in (-3.65, -1.3, 1.3, 3.65):
    hop(x - .15, x + .15, -4.35, -4.05, 0, 2.5)
hop(1.68, 3.3, -3.1, -SAU, 0, 1.1)                      # đống củi
for x in (-3.35 - .78, -3.35 + .78):
    hop(x - .07, x + .07, -7.37, -7.23, -.2, 2)
hop(-4.0, -2.7, -7.33, -7.27, 1.0, 1.7)
hop(3.2, 3.8, -7.3, -6.7, -.2, .5)
hop(CX - RX - .06, CX + RX + .06, CY + RY - .05, CY + RY + .08, -.3, 2.2)
hop(CX + .45, CX + RX, CY + RY - .6, CY + RY, -.3, .95)
hop(CX - RX - .06, CX - .55, CY - RY - .05, CY - RY + .05, -.3, 2.4)
for s in (-1, 1):
    hop(CX + s * RX - .06, CX + s * RX + .06, CY - RY - .06, CY + RY, -.3, 2.3)
for day in RAO + [[(5.72, -6.2), (6.1, -11.5)], [(-5.86, -6.2), (-6.2, -11.5)], [(-1.6, -15.2), (2.2, -15.2)]]:
    for a, b in zip(day, day[1:]):
        tuong_rao(a, b)
xuat("va_cham", vc)
print("CAO lan", round(z0, 3), "tu2", round(cao(2.7, 3.0), 3), "goc", round(cao(3.5, -7), 3), "dau", round(cao(3.05, -7.35), 3), "bat dau", round(cao(.6, -13.2), 3))
