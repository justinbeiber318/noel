"""Phòng trọ cấp 4 của Hạ An, sáng 24/12. Xuất phong_tro (cả hẻm trước cửa) và phong_tro_va_cham.
Góc trái trước ở gốc toạ độ, phòng lùi về +Y (trong Godot là -Z). Đơn vị mét.
blender --background --factory-startup --python blender/dung_phong_tro.py
"""
import math
import random
import sys
from pathlib import Path

import bpy
from mathutils import Vector as V

sys.path.insert(0, str(Path(__file__).parent))
from luoi_chi_tiet import Luoi, chia, mat_luoi, nhieu, xuat  # noqa: E402

random.seed(24)
bpy.ops.wm.read_factory_settings(use_empty=True)
RONG, SAU = 3.4, 5.6
CUA, CUA_SO = (.3, 1.2, 0, 2.05), (1.65, 3.05, 1.0, 2.15)
CUA_WC = (2.45, 3.15, 0, 1.95)
X, Y, Z = V((1, 0, 0)), V((0, 1, 0)), V((0, 0, 1))
p = Luoi("phong_tro")


def cao(y):
    return 3.25 - .09 * y


def hop(tam, co, vl, sac, bo=.006, huong=None):
    """Khối hộp bo cạnh thẳng trục, co = (x, y, z)."""
    p.van(tam, co[2], co[0], co[1], huong or Z, Y, vl, sac, venh=0, bo=bo, doan=5)


def ong(a, b, r, vl="son_sat", sac=(.5, .5, .5), n=10):
    p.than_go(a, b, r, vl=vl, sac=sac, n=n, cong=0, go_ghe=0, doan=5)


def giay(tam, ngang, doc, o, vl="giay_to", cong=0.0, sac=(1, 1, 1)):
    """Tờ giấy phẳng; o = (x, y, rộng, cao) trên tấm ảnh 2048, gốc trên trái."""
    tam, ngang, doc = V(tam), V(ngang), V(doc)
    n = ngang.cross(doc).normalized()
    u0, u1, v0, v1 = o[0] / 2048, (o[0] + o[2]) / 2048, 1 - (o[1] + o[3]) / 2048, 1 - o[1] / 2048

    def ham(s, t):
        q = tam + ngang * (s - .5) + doc * (t - .5) + n * cong * (abs(s - .5) * 2) ** 3 * (.5 + t)
        return q, (*sac, 0), (u0 + (u1 - u0) * s, v0 + (v1 - v0) * t)
    k = 6 if cong else 1
    ds = [i / k for i in range(k + 1)]
    mat_luoi(p, ham, ds, ds, vl, n)


# ==================== Tường, nền, mái ====================
def tuong(a, h, dai, cao_ham, lo, trong):
    a, h, trong = V(a), V(h), V(trong)
    lech = a.x * 5 + a.y * 3
    for m in (0, 1):
        def ham(s, k):
            q = a + h * s
            z = min(k, cao_ham(q))
            q = q + Z * z + trong * (.004 * nhieu((s + lech, z, m), 1.1) - .14 * m)
            am = math.exp(-(z / .4) ** 2) * (.55 + .4 * nhieu((s + lech, 0, 3), 1.7))
            chay_nuoc = max(0, nhieu((s * 3.2 + lech, z * .22, 1), 1) - .12) * max(0, z - 1.5)
            goc = max(0, min(1, min(s, dai - s, cao_ham(q) - z) / .35))
            c = (.86 + .08 * nhieu((s * .7 + lech, z * .7, 3), 1)) * (1 - .3 * am - .5 * chay_nuoc) * (.74 + .26 * goc)
            # Nửa dưới sơn dầu xanh ngọc, nửa trên vôi vàng nhạt
            mau = (c * .42, c * .62, c * .60) if z < 1.15 else (c * .86, c * .82, c * .68)
            o = min(1, .5 * am + 1.6 * chay_nuoc)  # ố ẩm
            mau = [v * (1 - o) + w * o for v, w in zip(mau, (.40, .36, .26))]
            if m:
                mau = (c * .7, c * .7, c * .66)
            return q, (*[min(1, v) for v in mau], 0), ((s + lech) / 1.8, z / 1.8)
        zs = chia(0, 3.3, .13, [v for x in lo for v in x[2:]] + [1.15, 1.17])
        mat_luoi(p, ham, chia(-.14, dai + .14, .14, [v for x in lo for v in x[:2]]), zs, "son_tuong", trong * (1 - 2 * m),
                 lambda s, z: any(x0 < s < x1 and z0 < z < z1 for x0, x1, z0, z1 in lo))
    for x0, x1, z0, z1 in lo:
        g = (x0 + x1) / 2
        for s in (x0, x1):
            hop(a + h * s - trong * .07 + Z * (z0 + z1) / 2, (.05, .17, z1 - z0) if h.x else (.17, .05, z1 - z0), "son_sat", (.30, .42, .44))
        for z in ((z0, z1) if z0 else (z1,)):
            hop(a + h * g - trong * .07 + Z * z, (x1 - x0 + .05, .18, .05), "son_sat", (.30, .42, .44))


tuong((0, 0, 0), X, RONG, lambda q: cao(0), [CUA, CUA_SO], Y)
tuong((0, SAU, 0), X, RONG, lambda q: cao(SAU), [CUA_WC], -Y)
tuong((0, 0, 0), Y, SAU, lambda q: cao(q.y), [], X)
tuong((RONG, 0, 0), Y, SAU, lambda q: cao(q.y), [], -X)
mat_luoi(p, lambda u, v: (V((u, v, 0)), (*[.86 + .12 * nhieu((u, v, 0), .9) - .22 * math.exp(-(min(u, RONG - u, v, SAU - v) / .16) ** 2)] * 3, 0), (u / .8, v / .8)),
         chia(0, RONG, .2), chia(0, SAU, .2), "gach_hoa", Z)
for a, b, t in ((X * .02, V((.02, SAU, 0)), 0), (V((RONG - .02, 0, 0)), V((RONG - .02, SAU, 0)), 0)):  # len chân tường
    hop((a + b) / 2 + Z * .05, (.02, SAU, .1), "gach_men", (.5, .38, .32), .003)


def mai(m):
    def ham(u, v):
        q = V((u, v, cao(v) + .03 + .016 * math.sin(u * math.tau / .16) + m * .012 + (.012 if v > 2.9 else 0)))
        ri = max(0, nhieu((u * 1.3, v * .8, 4), 1)) + max(0, .5 - abs(v - 2.9) * 5) + .5 * max(0, nhieu((u * 5, v * .4, 9), 1))
        c = .62 + .1 * nhieu((u, v, 2), 2)
        ri = min(1, ri * 1.1)
        return q, (c * (1 - .25 * ri), c * (1 - .52 * ri), c * (1.03 - .76 * ri), 0), (u / .7, v / .7)
    mat_luoi(p, ham, chia(-.3, RONG + .3, .02), chia(-.9, SAU + .3, .4, [2.88, 2.9, 2.92]), "ton", Z * (1 if m else -1))


mai(0)
mai(1)
for y in (.5, 1.75, 3.0, 4.25, 5.35):  # xà gồ sắt hộp
    hop((RONG / 2, y, cao(y) - .035), (RONG, .04, .08), "son_sat", (.34, .2, .16), .003)
ong((0, 2.0, cao(2) - .12), (RONG, 2.0, cao(2) - .12), .006, "nhua", (.12, .12, .12), 6)  # dây điện
ong((2.0, 2.0, cao(2) - .12), (2.0, 2.0, 2.52), .004, "nhua", (.12, .12, .12), 6)
p.tron_xoay((2.0, 2.0, 2.4), [(.004, .14), (.02, .12), (.022, .06), (.016, .055)][::-1], "nhua", (.2, .19, .18, 0), 12)
p.tron_xoay((2.0, 2.0, 2.33), [(.004, 0), (.026, .012), (.036, .045), (.03, .08), (.016, .115)], "su", (.86, .84, .76, 0), 14)
# Đèn tuýp trên tường phải
hop((RONG - .03, 1.75, 2.42), (.04, 1.24, .05), "nhua", (.78, .78, .74))
ong((RONG - .07, 1.17, 2.42), (RONG - .07, 2.33, 2.42), .014, "su", (.82, .84, .84), 12)

# ==================== Cửa ra vào, cửa sổ ====================
SON = (.26, .40, .44)
x0, x1 = CUA[:2]
xg = (x0 + x1) / 2
hop((xg, -.07, .005), (x1 - x0, .16, .05), "xi_mang", (.6, .6, .58))
hop((xg, -.05, .5), (x1 - x0 - .02, .035, 1.0), "son_sat", SON)
for x in (x0 + .06, x1 - .06):
    hop((x, -.05, 1.0), (.07, .04, 2.0), "son_sat", SON)
for z in (1.0, 1.98):
    hop((xg, -.05, z), (x1 - x0 - .06, .04, .07), "son_sat", SON)
hop((xg, -.05, 1.49), (x1 - x0 - .1, .008, .94), "kinh_mo", (.8, .86, .86), .002)
for i in range(1, 6):
    ong((x0 + .06 + i * .13, -.025, 1.0), (x0 + .06 + i * .13, -.025, 1.98), .007, "son_sat", SON, 8)
hop((x1 - .09, -.02, .98), (.05, .03, .16), "ton", (.6, .58, .52))
ong((x1 - .09, 0, .98), (x1 - .09, .045, .98), .009, "ton", (.7, .68, .6))
ong((x1 - .09, .045, .98), (x1 - .2, .045, .98), .009, "ton", (.7, .68, .6))
x0, x1, z0, z1 = CUA_SO
for i in range(1, 10):  # song sắt
    x = x0 + (x1 - x0) * i / 10
    ong((x, -.07, z0), (x, -.07, z1), .0075, "son_sat", (.55, .55, .5), 8)
for z in (z0 + .3, z1 - .3):
    hop((2.35, -.07, z), (x1 - x0, .012, .025), "son_sat", (.55, .55, .5), .002)


def vai(goc, ngang, doc, vl, sac, ra, gon=.03, song=7, nu=60, nv=16, k=1.0, duoi=0.0):
    """Tấm vải treo có nếp gợn, xoè dần xuống dưới."""
    goc, ngang, doc, ra = V(goc), V(ngang), V(doc), V(ra)
    lech = random.uniform(0, 50)

    def ham(s, t):
        g = math.sin(s * math.tau * song + 1.2 * nhieu((s * 3, t, lech), 1)) * gon * (.45 + .55 * t)
        q = goc + ngang * (s + .02 * math.sin(t * 9 + lech) * t) + doc * t + ra * (g + .02 * nhieu((s * 4, t * 3, lech), 1))
        q += doc * duoi * nhieu((s * 2, 0, lech), 1) * t
        c = .82 + .3 * g / max(.001, gon)
        return q, (*[min(1, x * c) for x in sac], 0), (s * ngang.length * k * 1.4, -t * doc.length * k)
    mat_luoi(p, ham, [i / nu for i in range(nu + 1)], [i / nv for i in range(nv + 1)], vl, ra)


ong((1.5, .07, 2.32), (3.2, .07, 2.32), .009, "ton", (.6, .58, .52))
vai((1.55, .07, 2.31), (.34, 0, 0), (0, 0, -1.42), "vai_rem_phong", (.66, .60, .46), Y, .035, 6)
vai((2.82, .07, 2.31), (.34, 0, 0), (0, 0, -1.42), "vai_rem_phong", (.66, .60, .46), Y, .035, 6)

# ==================== Giường bên tường phải, đầu giường phía trong ====================
GO = (.46, .27, .17)
BX, BY0, BY1 = 2.36, 2.3, 4.3
for x in (BX, RONG - .06):
    for y, z in ((BY0, .62), (BY1, .98)):
        hop((x, y, z / 2), (.055, .055, z), "go_ep", GO)
    hop((x, (BY0 + BY1) / 2, .33), (.03, BY1 - BY0, .13), "go_ep", GO)
bxg = (BX + RONG - .06) / 2
for y, zs in ((BY0, (.35, .56)), (BY1, (.35, .62, .92))):
    for z in zs:
        hop((bxg, y, z), (RONG - .06 - BX, .03, .09), "go_ep", GO)
for i in range(1, 8):
    hop((BX + (RONG - .06 - BX) * i / 8, BY1, .77), (.03, .02, .28), "go_ep", GO)
hop((bxg, (BY0 + BY1) / 2, .425), (.93, BY1 - BY0 - .06, .09), "vai_tron", (.52, .56, .62), .025)
giay_chieu = lambda u, v: (V((u, v, .476 + .003 * nhieu((u, v, 0), 6))), (.95, .95, .95, 0), ((u - BX) / .9, v / .9))  # noqa: E731
mat_luoi(p, giay_chieu, chia(BX + .02, RONG - .08, .1), chia(BY0 + .04, BY1 - .04, .1), "chieu", Z)


def goi(tam, co, sac, vl="vai_tron"):
    def nua(m):
        def ham(s, t):
            a, b = 2 * s - 1, 2 * t - 1
            d = max(0, (1 - a ** 4) * (1 - b ** 4)) ** .45
            lom = .35 * math.exp(-((a / .5) ** 2 + (b / .5) ** 2)) if m > 0 else 0
            q = V(tam) + V((a * co[0] / 2 * (1 - .06 * (1 - abs(b))), b * co[1] / 2 * (1 - .06 * (1 - abs(a))), m * co[2] / 2 * d * (1 - lom) + .008 * nhieu((a * 2, b * 2, m), 1.4) * d))
            c = .85 + .15 * d - .2 * lom
            return q, (*[x * c for x in sac], 0), (s * .8, t * .6)
        ds = [i / 18 for i in range(19)]
        mat_luoi(p, ham, ds, ds, vl, Z * m)
    nua(1)
    nua(-1)


goi((bxg, 4.02, .55), (.62, .42, .15), (.80, .76, .66))
# Chăn hoa hất sang phía chân giường, thõng một góc xuống cạnh


def chan(u, v):
    trong = min(u - (BX - .1), 0) if u < BX - .1 else 0
    nep = .055 * abs(math.sin(4.2 * u + 7 * v + 3 * nhieu((u, v, 3), 2))) + .07 * max(0, nhieu((u, v, 1), 3.4)) + .03 * nhieu((u, v, 6), 8)
    mep = min(1, (v - 2.3) / .12, (3.42 + .16 * math.sin(u * 5) - v) / .1)
    z = .485 + (nep + .045) * max(0, mep) ** .5
    x = u
    if u < BX - .03:  # rủ xuống ngoài thành giường
        x, z = BX - .045 - .02 * math.sin(v * 19), z - (BX - .03 - u)
    c = .72 + 4 * nep
    return V((x, v, z)), (min(1, c), min(1, c), min(1, c), 0), (u / .8, v / .8)


mat_luoi(p, chan, chia(BX - .36, RONG - .09, .025, [BX - .03]), chia(2.31, 3.4, .025), "vai_hoa", Z)

# ==================== Bàn làm việc dưới cửa sổ ====================
MZ = .74
hop((2.35, .37, MZ - .0125), (1.24, .56, .025), "go_ep", (.62, .46, .32), .003)
for x in (1.78, 2.92):
    for y in (.13, .61):
        hop((x, y, (MZ - .025) / 2), (.03, .03, MZ - .025), "son_sat", (.2, .2, .21), .002)
    hop((x, .37, .12), (.025, .48, .025), "son_sat", (.2, .2, .21), .002)
hop((2.35, .12, .5), (1.14, .015, .25), "go_ep", (.55, .40, .28), .002)
# Laptop: bản lề ở (2.35, .26), màn hình ngửa 14 độ, quay vào phòng. Mặt hiển thị đặt trong Godot
LX, LY = 2.35, .26
hop((LX, LY + .125, MZ + .009), (.37, .25, .017), "nhua", (.20, .205, .215), .004)
giay((LX, LY + .085, MZ + .0185), (-.335, 0, 0), (0, -.125, 0), (0, 720, 1024, 400))
hop((LX, LY + .20, MZ + .0182), (.11, .065, .001), "nhua", (.13, .133, .14), .0003)
G = math.radians(14)
len_, sau_ = V((0, -math.sin(G), math.cos(G))), V((0, math.cos(G), math.sin(G)))
p.van(V((LX, LY, MZ + .018)) + len_ * .121 - sau_ * .004, .242, .37, .007, len_, sau_, "nhua", (.09, .09, .095), venh=0, bo=.003, doan=5)
ong((LX + .19, LY + .08, MZ + .008), (LX + .42, .12, MZ + .006), .003, "nhua", (.05, .05, .05), 6)
# Chuột, sổ, bút, ly mì, đèn bàn, chồng sách
p.tron_xoay((LX - .27, LY + .17, MZ), [(.028, 0), (.033, .012), (.024, .028), (.006, .034)], "nhua", (.12, .12, .13, 0), 14)
hop((2.73, .45, MZ + .008), (.15, .21, .015), "bia", (.22, .18, .28), .002)
hop((2.73, .45, MZ + .0165), (.142, .202, .003), "bia", (.86, .84, .76), .0005)
ong((2.70, .36, MZ + .024), (2.79, .5, MZ + .024), .0045, "nhua", (.1, .16, .42), 8)
MX, MY = 1.88, .48


def ong_nhan(tam, r0, r1, h, o, n=28):
    def ham(s, t):
        g = -math.tau * s
        r = r0 + (r1 - r0) * t
        return V(tam) + V((r * math.cos(g), r * math.sin(g), h * t)), (1, 1, 1, 0), ((o[0] + o[2] * s) / 2048, 1 - (o[1] + o[3] * (1 - t)) / 2048)
    ds = [i / n for i in range(n + 1)]
    for i in range(n):  # từng ô để mặt luôn hướng ra ngoài
        g = -math.tau * (i + .5) / n
        mat_luoi(p, ham, ds[i:i + 2], [0, 1], "giay_to", (math.cos(g), math.sin(g), 0))


ong_nhan((MX, MY, MZ), .034, .047, .105, (1400, 1160, 648, 300))
p.tron_xoay((MX, MY, MZ + .105), [(.044, -.012), (.0445, -.008)], "su", (.62, .30, .10, 0), 24)
p.than_go((MX - .03, MY - .02, MZ + .06), (MX + .05, MY + .05, MZ + .19), .0025, vl="go_ep", sac=(.8, .66, .46), n=6, cong=0, go_ghe=0)
p.than_go((MX - .02, MY - .03, MZ + .06), (MX + .065, MY + .03, MZ + .185), .0025, vl="go_ep", sac=(.8, .66, .46), n=6, cong=0, go_ghe=0)
z = MZ
for i in range(6):
    d = random.uniform(.014, .032)
    sac = random.choice(((.46, .16, .14), (.16, .26, .40), (.62, .54, .36), (.18, .34, .26), (.7, .68, .62)))
    p.van((1.88 + random.uniform(-.008, .008), .20, z + d / 2), .21, .15, d - .001, V((1, random.uniform(-.12, .12), 0)), Z, "bia", sac, venh=0, bo=.002, doan=5)
    z += d
p.tron_xoay((2.84, .2, MZ), [(.07, 0), (.07, .014), (.02, .022), (.008, .026)], "nhua", (.52, .14, .12, 0), 20)
ong((2.84, .2, MZ + .02), (2.88, .15, MZ + .27), .006, "ton", (.6, .6, .6))
ong((2.88, .15, MZ + .27), (2.76, .25, MZ + .40), .006, "ton", (.6, .6, .6))
p.tron_xoay((2.73, .275, MZ + .33), [(.07, 0), (.062, .03), (.03, .085), (.018, .1)], "nhua", (.52, .14, .12, 0), 20)
# Giấy dán quanh cửa sổ: lịch, tiền phòng; phiếu thu trên bàn
giay((1.42, .012, 1.62), (-.2, 0, 0), (0, 0, .28), (900, 1120, 500, 700), cong=.006)
giay((3.22, .012, 1.42), (-.145, 0, .006), (.006, 0, .2), (1400, 1460, 400, 560), cong=.012)
giay((2.06, .52, MZ + .003), (-.13, .04, 0), (-.055, -.18, 0), (1024, 0, 560, 800))


def ghe_dau(x, y, z, r, sac):
    """Ghế đẩu nhựa: mặt tròn, bốn chân xoè."""
    p.tron_xoay((x, y, z), [(r * .92, -.03), (r, -.02), (r, -.004), (r * .9, .002)], "nhua", (*sac, 0), 24)
    for i in range(4):
        g = math.pi / 4 + i * math.pi / 2
        c, s = math.cos(g), math.sin(g)
        p.van((x + c * r * .95, y + s * r * .95, (z - .02) / 2), z - .02, .062, .014, V((-c * .13, -s * .13, 1)), V((c, s, .13)), "nhua", sac, venh=0, bo=.004, doan=5)
    p.tron_xoay((x, y, z * .45), [(r * .98, 0), (r * .98, .03)], "nhua", (*[q * .8 for q in sac], 0), 24)


ghe_dau(2.35, 1.02, .45, .15, (.70, .10, .09))
# Tủ đầu giường bằng ghế nhựa: điện thoại, khăn len đan dở
ghe_dau(2.08, 4.02, .45, .17, (.12, .30, .56))
hop((2.14, 3.92, .457), (.075, .155, .009), "nhua", (.05, .05, .055), .003)
hop((2.14, 3.92, .4625), (.068, .145, .001), "su", (.04, .05, .07), .0003)
LEN = (.52, .15, .17)
for i in range(4):
    p.van((2.04, 4.07, .47 + i * .022), .20 - i * .012, .17, .024, (1, .1 * (-1) ** i, 0), Z, "vai_len", LEN, venh=.004, bo=.011, doan=.03)
vai((1.945, 4.0, .54), (0, .15, 0), (-.012, 0, -.30), "vai_len", LEN, -X, .004, 3, 20, 14)
for d in ((.15, .1), (.12, .16)):
    ong((1.98, 4.0, .555), (1.98 + d[0] * 1.5, 4.0 + d[1] * 1.5, .60), .003, "go_ep", (.84, .72, .5), 8)
p.tron_xoay((2.15, 4.1, .455), [(.012, 0), (.038, .014), (.046, .042), (.036, .072), (.01, .084)], "vai_len", (*LEN, 0), 18, .06)

# ==================== Tường trái: bàn thờ, tủ lạnh, tủ vải ====================
AY = 1.62
hop((.17, AY, 1.66), (.34, .78, .028), "go_ep", (.40, .16, .10))
hop((.335, AY, 1.625), (.02, .78, .07), "go_ep", (.40, .16, .10))
for y in (AY - .3, AY + .3):
    p.van((.13, y, 1.57), .3, .03, .03, (.8, 0, .55), Y, "go_ep", (.36, .14, .09), venh=0, doan=5)
hop((.05, AY, 1.85), (.02, .25, .32), "go_ep", (.10, .07, .05))
giay((.0615, AY, 1.85), (0, .205, 0), (0, 0, .273), (1584, 640, 360, 480))
hop((.063, AY, 1.85), (.002, .21, .28), "kinh_ban", (1, 1, 1), .0005)
p.tron_xoay((.19, AY, 1.674), [(.03, 0), (.036, .006), (.05, .04), (.052, .07), (.046, .072)], "su", (.62, .66, .70, 0), 20)
p.tron_xoay((.19, AY, 1.674), [(.045, .06), (.001, .068)], "nen_dat", (.5, .48, .44, 0), 16)
for i in range(7):  # chân hương cũ
    g, r = random.uniform(0, 6.28), random.uniform(.004, .03)
    a = V((.19 + r * math.cos(g), AY + r * math.sin(g), 1.735))
    ong(a, a + V((r * .5 * math.cos(g), r * .5 * math.sin(g), random.uniform(.05, .08))), .0013, "nhua", (.62, .10, .12), 5)
p.tron_xoay((.19, AY + .22, 1.674), [(.03, 0), (.034, .01), (.075, .03), (.08, .034)], "su", (.8, .8, .76, 0), 22)
for a, b, h in ((0, 0, .055), (.035, .02, .05), (-.032, .02, .05), (0, -.036, .05), (.002, .004, .1)):
    p.tron_xoay((.19 + a, AY + .22 + b, 1.674 + h - .024), [(.008, 0), (.025, .009), (.03, .023), (.024, .039), (.006, .046)], "su", (.86, .40, .07, 0), 14, .03)
for d in (-.13, .1):
    p.tron_xoay((.2, AY + d - .05, 1.674), [(.015, 0), (.02, .004), (.022, .03), (.021, .031)], "su", (.8, .8, .78, 0), 14)
p.tron_xoay((.17, AY - .27, 1.674), [(.03, 0), (.045, .05), (.03, .12), (.022, .15), (.03, .17)], "su", (.30, .40, .58, 0), 18)
for i in range(7):
    g = i * 2.4
    b = V((.17 + .05 * math.cos(g), AY - .27 + .06 * math.sin(g), 1.98 + .04 * math.sin(i * 1.7)))
    ong((.17, AY - .27, 1.83), b, .002, "nhua", (.16, .30, .14), 5)
    p.tron_xoay(b, [(.004, -.012), (.022, 0), (.026, .01), (.012, .02)], "su", (.84, .66, .14, 0), 12, .25)
# Dưới bàn thờ: bình nước 20 lít, dép, chổi
p.tron_xoay((.24, 1.42, 0), [(.13, 0), (.137, .02), (.137, .12), (.13, .13), (.137, .14), (.137, .27), (.12, .32), (.04, .37), (.028, .38), (.028, .41)], "nhua_trong", (.35, .55, .75, 0), 24)
for i, (x, y, g) in enumerate(((.45, .42, .2), (.56, .46, .05), (.98, .34, -.5), (1.04, .5, .9))):
    s = (.16, .30, .42) if i < 2 else (.66, .30, .36)
    h = V((math.sin(g), math.cos(g), 0))
    p.van((x, y, .009), .245, .088, .017, h, Z, "nhua", s, venh=.002, bo=.008, doan=.05)
    n = h.cross(Z)
    dau = V((x, y, .02)) + h * .06
    for m in (-1, 1):
        ong(dau, dau - h * .07 + n * m * .042 + Z * .018, .006, "nhua", [q * .7 for q in s], 8)
        ong(dau - h * .07 + n * m * .042 + Z * .018, dau - h * .1 + n * m * .042 - Z * .002, .006, "nhua", [q * .7 for q in s], 8)
# Tủ vải
hop((.27, 2.42, .82), (.50, .76, 1.6), "vai_soc", (.72, .72, .70), .03)
hop((.525, 2.42, .84), (.006, .012, 1.4), "nhua", (.3, .3, .3), .001)
hop((.27, 2.3, 1.72), (.36, .42, .2), "bia", (.58, .44, .28), .004)
hop((.27, 2.3, 1.822), (.365, .05, .003), "nhua", (.72, .66, .5), .001)
# Tủ lạnh cũ
FY = 3.2
TL = (.80, .80, .74)
hop((.29, FY, .60), (.50, .52, 1.12), "nhua", TL, .018)
hop((.555, FY, .43), (.03, .515, .78), "nhua", TL, .012)
hop((.555, FY, 1.0), (.03, .515, .31), "nhua", TL, .012)
for z, h in ((.72, .16), (.95, .12)):
    hop((.585, FY - .21, z), (.02, .025, h), "nhua", (.62, .62, .58), .006)
for y in (FY - .2, FY + .2):
    hop((.3, y, .02), (.4, .04, .04), "nhua", (.1, .1, .1))
giay((.5735, FY + .05, 1.0), (0, .17, .004), (0, -.004, .235), (1584, 0, 464, 640), cong=.006)
for d, s in ((.05, (.72, .12, .10)), (-.13, (.14, .42, .24))):
    p.van((.576, FY + d, 1.105 if d > 0 else .72), .03, .03, .008, Z, X, "nhua", s, venh=0, bo=.003, doan=5)
hop((.27, FY - .12, 1.17), (.3, .2, .02), "vai_soc", (.8, .8, .8), .004)
# Bếp
hop((1.0, 5.31, .76), (1.86, .56, .045), "gach_men", (.95, .95, .93))
for x in (.09, .98, 1.91):
    hop((x, 5.31, .37), (.05, .54, .74), "gach_men", (.9, .9, .88))
giay_men = lambda u, v: (V((u, SAU - .008, v)), (.94, .94, .92, 0), (u / .6, v / .6))  # noqa: E731
mat_luoi(p, giay_men, [0, 1.94], [.78, 1.45], "gach_men", -Y)
hop((.48, 5.3, .815), (.62, .34, .06), "ton", (.60, .60, .60), .01)
for x in (.33, .63):
    p.tron_xoay((x, 5.31, .845), [(.05, 0), (.055, .012), (.04, .02)], "sat", (.2, .2, .2, 0), 18)
    for i in range(4):
        g = i * math.pi / 2 + .78
        p.van((x + .065 * math.cos(g), 5.31 + .065 * math.sin(g), .862), .08, .006, .008, (math.cos(g), math.sin(g), 0), Z, "sat", (.3, .3, .3), venh=0, doan=5)
    ong((x, 5.13, .815), (x, 5.105, .815), .018, "nhua", (.08, .08, .08), 14)
p.tron_xoay((.33, 5.31, .868), [(.09, 0), (.1, .01), (.1, .1), (.104, .103), (.1, .11), (.05, .13), (.012, .137), (.014, .155)], "ton", (.72, .72, .72, 0), 28)
p.tron_xoay((.95, 5.3, .783), [(.10, 0), (.115, .02), (.118, .15), (.11, .17), (.07, .2), (.02, .205)], "nhua", (.80, .78, .76, 0), 28)  # nồi cơm
hop((.95, 5.185, .85), (.05, .01, .07), "nhua", (.5, .1, .1), .003)
for i in range(4):  # bát úp
    p.tron_xoay((1.24 + .012 * (i % 2), 5.3, .785 + i * .02), [(.058, 0), (.05, .025), (.025, .045), (.024, .05)], "su", (.80, .82, .84, 0), 20)
p.tron_xoay((1.62, 5.28, .783), [(.12, 0), (.15, .09), (.158, .092), (.155, .1)], "nhua", (.20, .46, .40, 0), 26)
for i, (h, s) in enumerate(((.24, (.32, .08, .03)), (.2, (.62, .46, .14)), (.16, (.8, .8, .8)))):
    p.tron_xoay((1.38 + i * .075, 5.5, .783), [(.028, 0), (.03, h * .6), (.012, h * .85), (.013, h)], "nhua", (*s, 0), 14)
p.tron_xoay((.42, 5.3, 0), [(.12, 0), (.145, .03), (.15, .3), (.12, .4), (.05, .44), (.045, .5)], "son_sat", (.46, .48, .52, 0), 24)
ong((.42, 5.3, .5), (.5, 5.42, .74), .008, "nhua", (.55, .25, .08), 8)
p.tron_xoay((1.45, 5.3, 0), [(.12, 0), (.16, .26), (.165, .265)], "nhua", (.62, .14, .14, 0), 24)
# Kệ gia vị, chảo treo
hop((.75, 5.5, 1.62), (1.1, .16, .02), "go_ep", (.55, .42, .3))
for i in range(6):
    s = random.choice(((.7, .16, .1), (.74, .62, .2), (.3, .5, .3), (.7, .7, .66)))
    h = random.uniform(.09, .17)
    p.tron_xoay((.3 + i * .16, 5.5, 1.63), [(.035, 0), (.036, h * .8), (.03, h * .85), (.032, h)], "nhua", (*s, 0), 16)
# Cửa nhà vệ sinh bằng nhựa
hop((2.8, SAU + .06, .005), (.7, .14, .05), "xi_mang", (.6, .6, .58))
hop((2.8, SAU + .04, .98), (.69, .03, 1.96), "nhua", (.42, .60, .72))
for z in (.55, 1.4):
    hop((2.8, SAU + .02, z), (.5, .012, .62), "nhua", (.48, .66, .78), .006)
p.tron_xoay((2.53, SAU - .0, .95), [(.022, -.02), (.028, 0), (.022, .02)], "ton", (.7, .68, .6, 0), 14)

# ==================== Tường phải, dây phơi ====================
KH = V((RONG - .012, 3.1, 1.86))
hop(KH, (.022, .62, .45), "go_ep", (.34, .20, .12))
giay(KH - X * .0125, (0, -.56, 0), (0, 0, .394), (0, 0, 1024, 720))
giay((RONG - .008, 4.55, 1.42), (0, -.46, .02), (0, .02, .46), (0, 1120, 900, 900), cong=.014)
# Quạt treo tường
QT = V((RONG - .25, 2.2, 2.2))
hop((RONG - .03, 2.2, 2.12), (.05, .12, .18), "nhua", (.70, .72, .72))
ong((RONG - .04, 2.2, 2.14), QT, .018, "nhua", (.70, .72, .72))
hq = V((-1, .25, -.25)).normalized()
ng, tr = hq.cross(Z).normalized(), None
tr = ng.cross(hq)
for lop, r in ((.0, .17), (.05, .195), (.10, .17)):
    vong = [QT + hq * (.05 + lop) + (ng * math.cos(math.tau * i / 28) + tr * math.sin(math.tau * i / 28)) * r for i in range(29)]
    for a, b in zip(vong, vong[1:]):
        ong(a, b, .0035, "ton", (.7, .7, .7), 5)
for i in range(28):
    d = ng * math.cos(math.tau * i / 28) + tr * math.sin(math.tau * i / 28)
    q = [QT + hq * .165 + d * .035, QT + hq * .15 + d * .17, QT + hq * .10 + d * .195, QT + hq * .05 + d * .17]
    for a, b in zip(q, q[1:]):
        ong(a, b, .0014, "ton", (.7, .7, .7), 4)
for i in range(3):
    g = math.tau * i / 3
    d, e = ng * math.cos(g) + tr * math.sin(g), -ng * math.sin(g) + tr * math.cos(g)
    p.van(QT + hq * .1 + d * .09, .13, .1, .004, d, hq + e * .5, "nhua", (.24, .48, .66), venh=0, bo=.001, doan=5)
p.van(QT + hq * .1, .06, .06, .06, hq, tr, "nhua", (.70, .72, .72), venh=0, bo=.02, doan=5)


def ao(tam, ngang, ra, dai, sac, vl="vai_tron", rong=.46):
    """Áo treo móc: vai xuôi, thân có nếp, hai tay buông."""
    tam, ngang, ra = V(tam), V(ngang), V(ra)
    lech = random.uniform(0, 40)
    ong(tam + Z * .04, tam + ngang * rong * .42 - Z * .05, .004, "nhua", (.2, .4, .6), 6)
    ong(tam + Z * .04, tam - ngang * rong * .42 - Z * .05, .004, "nhua", (.2, .4, .6), 6)
    ong(tam + Z * .04, tam + Z * .11, .003, "ton", (.6, .6, .6), 6)
    for m in (-1, 1):
        def ham(s, t):
            a = 2 * s - 1
            day = .045 * max(0, 1 - a ** 4) ** .5 + .012 * math.sin(a * 9 + lech + t * 2) * t
            q = tam + ngang * a * rong / 2 * (1 + .06 * t) + ra * m * day - Z * (.03 + .07 * abs(a) ** 1.5 + dai * t)
            c = .78 + 3 * (day - .03)
            return q, (*[min(1, x * c) for x in sac], 0), (s * .5, -t * dai)
        mat_luoi(p, ham, [i / 20 for i in range(21)], [i / 12 for i in range(13)], vl, ra * m)
    for m in (-1, 1):
        a = tam + ngang * m * rong * .47 - Z * .11
        p.than_go(a, a - Z * dai * .72 + ngang * m * .05, .052, .038, vl=vl, sac=[x * .85 for x in sac], n=12, cong=.02, go_ghe=.12, doan=.05)


for y in (1.18, 1.5):
    hop((RONG - .02, y, 1.83), (.02, .02, .05), "ton", (.6, .6, .6))
ao((RONG - .10, 1.18, 1.72), Y, X, .74, (.24, .28, .22), rong=.44)      # áo khoác đi làm
ong((.0, 4.8, 2.28), (RONG, 4.8, 2.28), .004, "nhua", (.7, .3, .2), 6)
for x, dai, s, vl in ((.55, .58, (.78, .78, .76), "vai_tron"), (1.05, .52, (.30, .44, .58), "vai_tron"), (1.5, .60, (.66, .42, .42), "vai_tron")):
    ao((x, 4.8, 2.17), V((.55, .83, 0)), V((.83, -.55, 0)), dai, s, vl, .42)
vai((1.95, 4.8, 2.285), (.42, 0, 0), (0, 0, -.66), "vai_soc", (.75, .85, .85), -Y, .012, 3, 30, 12)
# Mũ bảo hiểm trên móc
hop((RONG - .03, 1.62, 1.72), (.06, .02, .02), "ton", (.6, .6, .6))
p.tron_xoay((RONG - .15, 1.68, 1.5), [(.118, 0), (.135, .03), (.132, .09), (.10, .15), (.04, .18), (.004, .184)], "nhua", (.66, .62, .52, 0), 26)
hop((RONG - .29, 1.68, 1.565), (.10, .19, .006), "nhua", (.10, .10, .11), .002)
p.tron_xoay((RONG - .15, 1.68, 1.535), [(.1365, 0), (.137, .02)], "nhua", (.10, .10, .11, 0), 26)
# Ổ cắm, dây
hop((1.45, .012, .42), (.08, .02, .12), "nhua", (.8, .8, .76))
ong((1.45, .03, .42), (1.55, .06, .01), .004, "nhua", (.1, .1, .1), 6)
ong((1.55, .06, .01), (2.85, .06, .01), .004, "nhua", (.1, .1, .1), 6)

# ==================== Hẻm trước cửa ====================
mat_luoi(p, lambda u, v: (V((u, v, -.12)), (*[.5 + .1 * nhieu((u, v, 0), 2)] * 3, 0), (u / 1.8, v / 1.8)), chia(-6, 9, .5), chia(-2.6, -.14, .4), "xi_mang", Z)
mat_luoi(p, lambda u, v: (V((u, -2.6, v)), (*[q * (.8 + .2 * nhieu((u, v, 5), 1)) * (.75 + .1 * v) for q in (.72, .68, .56)], 0), (u / 1.8, v / 1.8)), chia(-6, 9, .4), chia(-.12, 2.7, .3), "tuong_hem", Y)
mat_luoi(p, lambda u, v: (V((u, v, 2.72 - .1 * (v + 2.2) + .02 * math.sin(u * math.tau / .2))), (.40, .30, .26, 0), (u, v)), chia(-6, 9, .05), [-4.5, -2.2], "ton", Z)
hop((3.7, -2.58, .85), (.9, .04, 1.95), "son_sat", (.42, .30, .20))
hop((1.9, -2.58, 1.4), (.9, .04, .8), "son_sat", (.30, .36, .32))
for x, r in ((1.0, .14), (2.75, .17), (3.05, .12)):
    p.tron_xoay((x, -2.36, -.12), [(r * .7, 0), (r, r * 1.6), (r * 1.08, r * 1.65)], "nhua", (.44, .22, .14, 0), 18)
    for i in range(26):
        g = i * 2.4
        a = V((x, -2.36, r * 1.4))
        b = a + V((r * 1.7 * math.cos(g), r * 1.3 * math.sin(g), .25 + .3 * random.random()))
        p.van((a + b) / 2, (b - a).length, .035, .003, b - a, V((0, 0, 1)) + (b - a) * .1, "nhua", (.12, .26 + .1 * random.random(), .10), venh=.02, bo=.001, doan=.08)

vat = p.tao()
xuat("phong_tro", [vat])

# ==================== Máy ảnh trên nóc tủ lạnh (rời, vì nhặt được) ====================
p = Luoi("may_anh_han")
DEN = (.06, .06, .065)
hop((0, 0, .04), (.135, .055, .08), "nhua", DEN, .010)
hop((0, 0, .09), (.055, .05, .03), "nhua", DEN, .008)
ong((0, -.02, .043), (0, -.085, .043), .031, "nhua", DEN, 24)
ong((0, -.084, .043), (0, -.09, .043), .034, "ton", (.3, .3, .3), 24)
ong((0, -.0885, .043), (0, -.0915, .043), .025, "kinh_ban", (.3, .3, .4), 24)
ong((.048, .005, .08), (.048, .005, .088), .008, "ton", (.6, .6, .6), 12)
dq = [V((-.07, .01, .06)), V((-.12, -.04, .02)), V((-.14, -.09, .004)), V((-.05, -.13, .004)), V((.08, -.11, .004)), V((.13, -.04, .015)), V((.07, .01, .06))]
for a, b in zip(dq, dq[1:]):
    p.van((a + b) / 2, (b - a).length + .01, .018, .003, b - a, Z, "vai_tron", (.30, .10, .10), venh=0, bo=.001, doan=5)
xuat("may_anh_han", [p.tao()])

# ==================== Va chạm ====================
vc = []


def khoi(x0, x1, y0, y1, a, b):
    me = bpy.data.meshes.new("vc")
    me.from_pydata([(x0, y0, a), (x1, y0, a), (x1, y1, a), (x0, y1, a), (x0, y0, b), (x1, y0, b), (x1, y1, b), (x0, y1, b)], [],
                   [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)])
    o = bpy.data.objects.new(f"vc_{len(vc):02d}-convcolonly", me)
    bpy.context.scene.collection.objects.link(o)
    vc.append(o)


khoi(-.3, RONG + .3, -.3, SAU + .3, -.3, 0)
khoi(-.3, 0, -.3, SAU + .3, 0, 3.2)
khoi(RONG, RONG + .3, -.3, SAU + .3, 0, 3.2)
khoi(-.3, RONG + .3, -.3, 0, 0, 3.2)
khoi(-.3, RONG + .3, SAU, SAU + .3, 0, 3.2)
khoi(BX - .06, RONG, BY0, BY1 + .03, 0, .5)
khoi(1.72, 2.98, 0, .66, 0, .75)
khoi(2.2, 2.5, .87, 1.17, 0, .45)
khoi(1.88, 2.26, 3.84, 4.2, 0, .5)
khoi(0, .53, 2.02, 2.82, 0, 1.6)
khoi(0, .57, 2.93, 3.47, 0, 1.16)
khoi(0, 1.95, 5.02, SAU, 0, .8)
khoi(.1, .38, 1.28, 1.56, 0, .4)
xuat("phong_tro_va_cham", vc)
