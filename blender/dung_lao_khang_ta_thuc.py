"""Lão Khang tả thực: áo choàng len cháy sém, mũ trùm nhọn, mặt nạ gỗ cười hiền, bao tải, chuông.

Có xương (gan_xuong.py), cử động do game/nhan_vat/dang_lao.gd tính. Mặt quay về -Y. Chạy:
blender --background --factory-startup --python blender/dung_lao_khang_ta_thuc.py -- [thư mục ảnh xem thử]
"""
import math
import random
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bpy
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree

from gan_xuong import gan_xuong
from luoi_chi_tiet import Luoi, he_truc, nhieu, xuat
from vai_mo_phong import Khoi, cat_bo, dat_toa_do, hoan_thien, mo_phong, phap_tuyen, toa_do, uv_hop, vong_bien, deu_vong, xem_dat_set

random.seed(1224)
bpy.ops.wm.read_factory_settings(use_empty=True)
V = Vector


def bac(a, b, x):
    t = min(1, max(0, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)


def elip(z, cy, rx, ry, n=48):
    return [V((rx * math.cos(a), cy + ry * math.sin(a), z)) for a in (math.tau * k / n for k in range(n))]


# ---------- Dáng người (chỉ để vải tì vào) ----------
DAU = V((0, -.17, 1.83))
VAI_P, KHUYU_P, CO_TAY_P = V((-.25, .04, 1.58)), V((-.40, .06, 1.24)), V((-.43, -.07, .90))
VAI_T, KHUYU_T, CO_TAY_T = V((.25, .04, 1.58)), V((.44, -.10, 1.27)), V((.27, -.33, 1.41))
THAN = [(.05, .03, .44, .40), (.30, .03, .385, .35), (.60, .03, .33, .30), (.90, .02, .275, .245), (1.08, .02, .235, .205),
        (1.30, .035, .285, .245), (1.50, .055, .315, .27), (1.63, .04, .28, .24), (1.73, -.01, .19, .19), (1.80, -.06, .13, .14)]

k = Khoi()
k.vong([elip(z, cy, rx * .84, ry * .84) for z, cy, rx, ry in THAN[2:]])
k.cau((-.12, 0, .55), (.13, .15, .5))
k.cau((.12, -.03, .55), (.13, .15, .5))
k.ong([VAI_P, KHUYU_P, CO_TAY_P], [.095, .068, .05])
k.ong([VAI_T, KHUYU_T, CO_TAY_T], [.095, .068, .05])
k.cau(DAU, (.125, .15, .165))
nguoi = k.hop("nguoi", .02, 4)

# ---------- Ủng ----------
k = Khoi()
for x, y in ((-.14, -.04), (.14, -.11)):
    k.ong([(x, y + .12, .42), (x, y + .12, .10)], [.085, .075])
    k.ong([(x, y + .13, .065), (x * 1.08, y - .02, .062), (x * 1.16, y - .13, .055)], [.068, .066, .058])
ung = k.hop("ung", .01, 4)
a = toa_do(ung)
a[:, 2] = np.maximum(a[:, 2], .004)
dat_toa_do(ung, a)
uv_hop(ung, a, .4)
hoan_thien(ung, "da_thuoc", lambda p, n: (.3, .26, .23, .9))

# ---------- Áo choàng ----------
k = Khoi()
k.vong([elip(*r) for r in THAN])
for vai, khuyu, tay in ((VAI_P, KHUYU_P, CO_TAY_P), (VAI_T, KHUYU_T, CO_TAY_T)):
    k.ong([vai, khuyu, tay], [.135, .112, .122], chop=False)
ao = k.hop("ao", .0155, 5)
HP, HT = (CO_TAY_P - KHUYU_P).normalized(), (CO_TAY_T - KHUYU_T).normalized()


def mieng_ao(p, n):
    if p.z < .068 and n.z < -.3:
        return True
    if p.z > 1.70 and (p - V((0, -.04, p.z))).length < .16:
        return True
    return any((p - t).length < .2 and (p - t).dot(h) > -.012 for t, h in ((CO_TAY_P, HP), (CO_TAY_T, HT)))


cat_bo(ao, mieng_ao)
# Xếp nếp sẵn dưới thắt lưng, càng xuống càng sâu
a, n = toa_do(ao), phap_tuyen(ao)
for i, p in enumerate(a):
    if p[2] < 1.06 and abs(p[0]) < .5:
        g = math.atan2(p[0], -p[1])
        s = math.sin(g * 11 + 2.2 * nhieu((math.cos(g), math.sin(g), 0), 1.4, 3)) + .5 * math.sin(g * 19 + 4 * nhieu((math.cos(g), math.sin(g), 2), 1.2, 8))
        if (V(p) - CO_TAY_P).length > .16:
            a[i] += n[i] * s * .030 * bac(1.06, .35, p[2])
dat_toa_do(ao, a)
AO_GOC = toa_do(ao)


def ghim_ao(p):
    if p.z > 1.69 and abs(p.x) < .2:
        return 1
    if 1.055 < p.z < 1.105 and (V((p.x, p.y - .02, 0))).length < .27:
        return 1
    return 0


mo_phong(ao, ghim_ao, [nguoi, ung], khung=40, no=.11, gap=.35)
uv_hop(ao, AO_GOC, .27)


def mieng_tay(t):
    co = toa_do(ao)
    vong = min(vong_bien(ao), key=lambda v: (V(AO_GOC[v].mean(0)) - t).length)
    return deu_vong([co[q] for q in vong], 28, 3)


MIENG = [mieng_tay(CO_TAY_P), mieng_tay(CO_TAY_T)]
cay_ao = BVHTree.FromPolygons([V(p) for p in toa_do(ao)], [tuple(f.vertices) for f in ao.data.polygons])


def mau_ao(p, n):
    g = math.atan2(p.x, -p.y)
    dv = V((math.cos(g), math.sin(g), p.z))
    tay = min((p - CO_TAY_P).length, (p - CO_TAY_T).length)
    chay = bac(.75, .05, p.z + .22 * nhieu(dv, 2.2, 4)) if (p - CO_TAY_P).length > .15 else 0
    chay = max(chay, .55 * bac(.16, .04, tay), .62 * bac(.10, .42, nhieu(p, 3.1, 21)))
    ban = .55 + .5 * nhieu(p, 2.4, 11) + .35 * nhieu((p.x * 5, p.y * 5, p.z * .7), 1.6, 8) + .25 * bac(1.0, .5, p.z)
    return chay, min(1, max(0, ban)), 0, bac(1.0, 1.6, p.z) * .8


hoan_thien(ao, "vai_ao", mau_ao, chia=1, giu=.4)

# ---------- Mũ trùm ----------
k = Khoi()
k.cau(DAU + V((0, .015, .005)), (.178, .20, .215))
k.ong([DAU + V((0, .03, .10)), DAU + V((-.005, .06, .25)), DAU + V((-.03, .11, .355)), DAU + V((-.085, .18, .395)), DAU + V((-.145, .25, .325)), DAU + V((-.165, .28, .22))],
      [.170, .125, .085, .058, .036, .016])
k.vong([elip(z, cy, rx, ry) for z, cy, rx, ry in ((1.53, .03, .33, .285), (1.60, .03, .32, .275), (1.67, .0, .265, .24), (1.75, -.06, .20, .20), (1.84, -.12, .17, .19))])
mu = k.hop("mu", .012, 6)
k = Khoi()  # lõi giữ dáng nhọn, không xuất ra game
k.cau(DAU + V((0, .02, .005)), (.155, .165, .19))
k.ong([DAU + V((0, .03, .10)), DAU + V((-.005, .06, .23)), DAU + V((-.03, .105, .33)), DAU + V((-.08, .17, .372))], [.140, .090, .048, .022])
loi_mu = k.hop("loi_mu", .018, 3)


def mieng_mu(p, n):
    if p.z < 1.555 and n.z < -.2:
        return True
    q = p - DAU
    return q.y < -.09 and (q.x / .139) ** 2 + ((q.z + .022) / .200) ** 2 < 1


cat_bo(mu, mieng_mu)
MU_GOC = toa_do(mu)


def ghim_mu(p):
    q = p - DAU
    return 1 if q.y < -.10 and (q.x / .139) ** 2 + ((q.z + .022) / .200) ** 2 < 1.30 else 0


mo_phong(mu, ghim_mu, [loi_mu, nguoi, ao], khung=28, no=.17, gap=.2, cach=.005)
MIENG_MU = [V(p) for p in (lambda c: c[min(vong_bien(mu), key=lambda v: MU_GOC[v][:, 1].mean())])(toa_do(mu))]
uv_hop(mu, MU_GOC, .27)
hoan_thien(mu, "vai_ao", lambda p, n: (max(.45 * bac(.1, .5, nhieu(p, 4, 31)), .75 * bac(.02, .14, p.y + .08 * nhieu(p, 6, 2)) * bac(1.85, 1.98, p.z)),
                                       .5 + .5 * nhieu(p, 3, 5), 0, 1), chia=1, giu=.42)

# ---------- Bao tải ----------
NAM = CO_TAY_T + HT * .085
CO_BAO = [NAM + V((-.03, -.02, -.07)), NAM + V((0, 0, .02)), V((.235, -.21, 1.65)), V((.245, -.02, 1.785)), V((.245, .20, 1.80)), V((.22, .40, 1.66)), V((.19, .53, 1.46))]
ruot = Khoi()
for tam, r in (((.18, .60, .86), .19), ((-.02, .55, .98), .14), ((.36, .58, 1.02), .15), ((.17, .57, 1.25), .18), ((.08, .70, 1.12), .13), ((.32, .54, 1.33), .12), ((.19, .50, 1.50), .13)):
    ruot.cau(tam, r)
ruot.ong(CO_BAO, [.040, .028, .048, .066, .110, .155, .19])
ruot = ruot.hop("ruot", .025, 3)
k = Khoi()
k.ong(CO_BAO, [.055, .042, .065, .085, .135, .195, .25], chop=False)
k.cau((.18, .575, 1.28), (.29, .245, .42), 32)
k.cau((.18, .60, .98), (.34, .28, .34), 32)
bao = k.hop("bao_tai", .016, 6)
a, n = toa_do(bao), phap_tuyen(bao)
for i, p in enumerate(a):  # nếp dồn về cổ bao
    g = math.atan2(p[0] - .24, p[1] - .5 if p[2] < 1.5 else p[2] - 1.72)
    a[i] += n[i] * .010 * math.sin(g * 15 + 3 * nhieu(p, 3, 3)) * bac(1.05, 1.6, p[2])
dat_toa_do(bao, a)
BAO_GOC = toa_do(bao)
mo_phong(bao, lambda p: 1 if p.y < .02 else 0, [ruot, ao], khung=32, no=.07, gap=.8, cach=.006)
uv_hop(bao, BAO_GOC, .27)
cay_bao = BVHTree.FromPolygons([V(p) for p in toa_do(bao)], [tuple(f.vertices) for f in bao.data.polygons])


def mau_bao(p, n):
    return max(.8 * bac(.95, .68, p.z + .12 * nhieu(p, 4, 9)), .5 * bac(.2, .5, nhieu(p, 3.3, 44))), .5 + .5 * nhieu(p, 2.8, 17), 0, bac(.9, 1.4, p.z)


hoan_thien(bao, "vai_bao", mau_bao, chia=1, giu=.35)

# ---------- Bàn tay đeo găng da ----------
def ban_tay(ten, co, huong, long_ban_tay, cai, gap_ngon, dai=1.0, tay=.21):
    """long_ban_tay: hướng lòng bàn tay; cai: hướng ngón cái; gap_ngon: góc gập từng đốt."""
    h, lg = huong.normalized(), long_ban_tay.normalized()
    ng = cai.normalized()
    k = Khoi()
    k.ong([co - h * tay, co - h * .07, co, co + h * .03], [.050, .042, .036, .038], 14)
    for i in range(4):
        goc = co + h * .025 + ng * (.027 - .018 * i) * .8
        dot = co + h * (.108 - .006 * abs(i - 1)) + ng * (.036 - .024 * i)
        k.ong([goc, dot], [.022, .0165], 12)
        d, r, p, g = h.copy(), .0145 - .001 * abs(i - 1), dot, 0
        diem, bk = [p], [r * 1.12]
        for j, l in enumerate((.052, .036, .030)):
            g = gap_ngon[j] + .10 * (i - 1.5) * (.5 if j else 0)
            d = (d * math.cos(g) + (lg - d * lg.dot(d)).normalized() * math.sin(g)).normalized()
            p = p + d * l * dai * (1 - .07 * abs(i - 1.2))
            diem.append(p)
            bk.append(r * (.94, .86, .62)[j])
        for x, y, r1, r2 in zip(diem, diem[1:], bk, bk[1:]):
            k.ong([x, y], [r1, r2], 12)
    c0 = co + h * .03 + ng * .025
    c1 = c0 + (ng * .7 + h * .55 + lg * .35).normalized() * .05
    c2 = c1 + (h * .8 + ng * .25 + lg * .5).normalized() * .042 * dai
    c3 = c2 + (h * .75 - ng * .1 + lg * .65).normalized() * .034 * dai
    for x, y, r1, r2 in ((c0, c1, .021, .018), (c1, c2, .018, .015), (c2, c3, .015, .010)):
        k.ong([x, y], [r1, r2], 12)
    t = k.hop(ten, .0042, 4)
    goc = toa_do(t)
    uv_hop(t, goc, .4)
    a, n = toa_do(t), phap_tuyen(t)
    for i, p in enumerate(a):
        a[i] -= n[i] * .0016 * max(0, nhieu(p, 70, 2)) + n[i] * .0012 * abs(nhieu(p, 34, 8))
    dat_toa_do(t, a)
    return hoan_thien(t, "da_thuoc", lambda p, n: [(.42 + .25 * nhieu(p, 22, 6)) * x for x in (.62, .56, .5)] + [.25])


tay_p = ban_tay("tay_phai", CO_TAY_P + HP * .055, (HP + V((0, 0, -.8))).normalized(), V((.75, .55, 0)), V((.25, -.95, 0)), (.32, .42, .35), 1.35, .10)
tay_t = ban_tay("tay_trai", CO_TAY_T + HT * .02, HT, V((-.25, .75, .5)), V((-.1, -.45, .9)), (1.15, 1.45, .95), 1.12)

# ---------- Mặt nạ ----------
MX, MZT, MZD = .136, .165, .225  # nửa rộng, cao trên, cao dưới (có râu)
KX, KZ = 128, 176


def hinh_g(x, z, x0, z0, sx, sz):
    return math.exp(-((x - x0) / sx) ** 2 - ((z - z0) / sz) ** 2)


def cung_mat(x):  # đường mắt cong lên, hiền
    t = (abs(x) - .058) / .036
    return .026 + .017 * (1 - t * t), t


NUT = [(.030, .175), (.041, .128), (.034, .092), (.060, .052), (.052, .012), (.078, -.022), (.072, -.052), (.098, -.086), (.094, -.108)]


def nut(x, z):
    """Khoảng cách ngang tới vết nứt và nửa bề rộng khe."""
    for (x1, z1), (x2, z2) in zip(NUT, NUT[1:]):
        if z2 <= z <= z1:
            t = (z1 - z) / (z1 - z2)
            return x - (x1 + (x2 - x1) * t) - .0035 * nhieu((z, 0, 0), 130, 5), .0020 * bac(-.108, -.03, z) + .0006
    return 1, 0


def mep_cuoi(x):
    return -.082 + 2.9 * x * x


def do_sau(x, z):
    """Độ nhô ra trước (m) và (rãnh tối, sơn trắng, má đỏ)."""
    ax = abs(x)
    y = -3.0 * x * x - .75 * z * z - 14 * max(0, ax - .09) ** 2
    toi = trang = 0.0
    y += .014 * hinh_g(ax, z, .058, .078 - .8 * (ax - .058) ** 2 * 8, .042, .013)  # chân mày
    y -= .015 * hinh_g(ax, z, .056, .032, .036, .022)  # hốc mắt
    y += .007 * hinh_g(ax, z, .058, .014, .034, .009)  # bọng mắt
    y += .024 * hinh_g(ax, z, .074, -.022, .034, .028)  # má
    y += .020 * hinh_g(ax, z, 0, .012, .013, .045) + .030 * hinh_g(ax, z, 0, -.018, .021, .019)  # mũi
    y += .010 * hinh_g(ax, z, .021, -.024, .010, .010)
    for i in range(3):  # nếp trán
        d = z - (.112 + .015 * i - 1.6 * x * x + .002 * math.sin(x * 60 + i))
        r = math.exp(-(d / .0022) ** 2) * bac(.095, .06, ax)
        y -= .0028 * r
        toi = max(toi, .7 * r)
    for i in range(3):  # vết chân chim
        d = z - (.030 + (i - 1) * .55 * (ax - .092))
        r = math.exp(-(d / .0018) ** 2) * bac(.094, .101, ax) * bac(.125, .112, ax)
        y -= .002 * r
        toi = max(toi, .6 * r)
    mt = mep_cuoi(x)
    # Ria mép
    rz = -.056 - .7 * math.sqrt(ax * ax + 1e-4) + 7.5 * ax * ax
    ria = bac(.0, .010, z - rz + .024) * bac(.024, .008, z - rz) * bac(.092, .070, ax)
    y += .013 * ria
    ranh = .5 + .5 * math.sin((z - rz) * 430 + ax * 120 + 2 * nhieu((x, z, 0), 40, 3))
    # Râu dưới môi
    rau = bac(-.004, -.018, z - mt + .016) if ax < .098 else bac(.012, -.02, z + .05)
    y += .017 * rau * bac(-.225, -.12, z)
    gr = .5 + .5 * math.sin(x * (430 - 700 * (z + .1)) + 2.2 * math.sin(z * 55 + 9 * abs(x)) + 5.5 * nhieu((x, z * .5, 0), 24, 9))
    y -= .0052 * rau * gr ** 2 + .0034 * ria * ranh ** 2
    toi = max(toi, .75 * rau * gr ** 3, .7 * ria * ranh ** 3)
    trang = max(ria, rau, .8 * hinh_g(ax, z, .058, .080, .036, .010))
    # Miệng cười: khe khắc sâu
    mieng = math.exp(-((z - mt) / .0052) ** 2) * bac(.080, .066, ax)
    y -= .016 * mieng
    y += .006 * math.exp(-((z - mt + .013) / .007) ** 2) * bac(.055, .03, ax)
    toi = max(toi, mieng)
    # Vết đục
    y += .0011 * nhieu((x, z, 0), 75, 14) + .0016 * nhieu((x, z, 0), 28, 3)
    d, _ = nut(x, z)
    y -= .0045 * bac(0, .004, d) * bac(.05, .01, d) if d < 1 else 0
    return y, toi, trang, hinh_g(ax, z, .078, -.024, .030, .024)


mn = Luoi("mat_na")
TAM = DAU + V((0, -.150, .014))


def ho(x, z):
    """Âm: nằm trong lỗ mắt hoặc khe nứt."""
    c, t = cung_mat(x)
    mat = abs(z - c) - .0080 * math.sqrt(1 - t * t) if abs(t) < 1 else .036 * (abs(t) - 1) + abs(z - c) * .3
    d, r = nut(x, z)
    return min(mat, abs(d) - r)


def keo_ve_mep(x, z):
    """Dời đỉnh sát lỗ về đúng mép để khỏi răng cưa."""
    for _ in range(4):
        f, e = ho(x, z), 2e-4
        gx, gz = (ho(x + e, z) - ho(x - e, z)) / (2 * e), (ho(x, z + e) - ho(x, z - e)) / (2 * e)
        l2 = gx * gx + gz * gz
        if l2 < .05:
            break
        b = max(-.0012, min(.0012, f / l2))
        x, z = x - gx * b, z - gz * b
    return x, z


o, so = {}, {}
PHANG = {}
for i in range(KX + 1):
    for j in range(KZ + 1):
        u, w = -1 + 2 * i / KX, -1 + 2 * j / KZ
        x = MX * u * math.sqrt(max(0, 1 - .5 * abs(w) ** 2.4)) * (1 - .22 * w * w if w < 0 else 1)
        PHANG[i, j] = x, (MZT if w > 0 else MZD) * w * math.sqrt(max(0, 1 - .5 * u * u))
TRONG = {q for q, p in PHANG.items() if ho(*p) < 0}
for i in range(KX + 1):
    for j in range(KZ + 1):
        x, z = PHANG[i, j]
        if (i, j) not in TRONG and any((i + a_, j + b_) in TRONG for a_ in (-1, 0, 1) for b_ in (-1, 0, 1)):
            x, z = keo_ve_mep(x, z)
        y, toi, trang, ma = do_sau(x, z)
        o[i, j] = (x, y, z)
        if (i, j) in TRONG:
            continue
        d, r = nut(x, z)
        tron = .5 + .5 * nhieu((x, z, 0), 34, 77)
        son = bac(.34, .56, tron + .22 * nhieu((x, z, 0), 120, 5))  # sơn còn sót
        go = V((.50, .33, .21))
        nen = go.lerp(V((.86, .64, .47)), .75 * son).lerp(V((.80, .22, .15)), .8 * ma * son).lerp(V((.88, .84, .75)), .85 * trang * son)
        chay = max(bac(-.09, -.225, z + .05 * nhieu((x, z, 0), 18, 6)), .9 * bac(.055, .13, x + .05 * nhieu((x, z, 0), 22, 1)) * bac(-.02, .12, z))
        kh = max(math.exp(-(d / .006) ** 2) * .8, .75 * hinh_g(abs(x), z, .058, .034, .040, .014))
        nen = nen * (1 - .82 * max(toi, kh)) * (1 - .86 * chay)
        so[i, j] = mn.d(TAM + V((x, -y, z)), list(nen) + [0])


def uv_mn(i, j):
    x, _, z = o[i, j]
    return x / .55 + .3, z / .55 + .4


canh = {}
for i in range(KX):
    for j in range(KZ):
        g = ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1))
        if all(q in so for q in g):
            mn.m(tuple(so[q] for q in g), tuple(uv_mn(*q) for q in g), "go_mat_na")
            for e in zip(g, g[1:] + g[:1]):
                if (e[1], e[0]) in canh:
                    del canh[e[1], e[0]]
                else:
                    canh[e] = 1
sau = {}
for a_, b_ in canh:  # thành dày 11 mm ở mép, hốc mắt, vết nứt
    for q in (a_, b_):
        if q not in sau:
            p = V(mn.dinh[so[q]])
            mep = V(((TAM.x - p.x) * .03, .011, 0))
            sau[q] = (mn.d(p, [.55 * c for c in mn.mau[so[q]][:3]] + [0]), mn.d(p + mep, (.10, .07, .05, 0)))
    ua, ub = uv_mn(*a_), uv_mn(*b_)
    mn.m((sau[b_][0], sau[a_][0], sau[a_][1], sau[b_][1]), (ub, ua, (ua[0], ua[1] + .02), (ub[0], ub[1] + .02)), "go_mat_na")
mat_na = mn.tao(50)

k = Khoi()
k.cau(DAU + V((0, -.02, -.01)), (.118, .105, .165), 28)
ham = k.hop("bong_toi", .02, 3)
uv_hop(ham, toa_do(ham), 1)
hoan_thien(ham, "den_ham", lambda p, n: (0, 0, 0, 0))

# ---------- Lông viền ----------
long_vien = Luoi("long_vien")
phap_long = []


def vien_long(diem, ngoai, r, dai, mat_do=5200, kin=False, trui=.0):
    """Lông thú bết dọc theo đường. ngoai: hướng 'ra ngoài' tại mỗi điểm."""
    diem = [V(p) for p in diem] + ([V(diem[0])] if kin else [])
    ngoai = [V(p) for p in ngoai] + ([V(ngoai[0])] if kin else [])
    for a, b, na, nb in zip(diem, diem[1:], ngoai, ngoai[1:]):
        doc = (b - a)
        for _ in range(int(doc.length * mat_do) + (random.random() < .5)):
            t = random.random()
            tam, ra = a.lerp(b, t), na.lerp(nb, t).normalized()
            d = doc.normalized()
            ben = d.cross(ra).normalized()
            if nhieu(tam, 9, 61) < trui - .5 and random.random() < .85:
                continue  # mảng lông đã cháy trụi
            g = random.uniform(-1.75, 1.75)
            hg = ra * math.cos(g) + ben * math.sin(g)
            p = tam + hg * r
            # Lông bết thành cụm: hướng ngả đổi theo nhiễu tần số thấp
            cum = V((nhieu(p, 38, 1), nhieu(p, 38, 13), nhieu(p, 38, 29))) * 2.6 + V((nhieu(p, 90, 2), nhieu(p, 90, 5), nhieu(p, 90, 9))) * 1.3
            h = (hg + cum + d * random.uniform(-.35, .35) + V((0, 0, -.6))).normalized()
            l = dai * random.uniform(.45, 1.15) * (1 + .7 * nhieu(p, 25, 3))
            ngang = h.cross(V((random.uniform(-1, 1), random.uniform(-1, 1), random.uniform(-1, 1)))).normalized() * random.uniform(.0007, .0015)
            sang = .5 + .32 * nhieu(p, 16, 4) + random.uniform(-.1, .12)
            ban = bac(-.15, .4, nhieu(p, 7, 50) + .3 * nhieu(p, 30, 7))
            c = V((.36, .325, .28)).lerp(V((.055, .042, .034)), ban) * sang * 1.5
            goc_c = list(c * .3) + [0]
            giua = p + h * l * .55 + V((0, 0, -.10 * l))
            chop = p + h * l + V((0, 0, -.38 * l))
            i = [long_vien.d(p - ngang - hg * .006, goc_c), long_vien.d(p + ngang - hg * .006, goc_c), long_vien.d(giua + ngang * .8, list(c) + [0]),
                 long_vien.d(giua - ngang * .8, list(c) + [0]), long_vien.d(chop, list(c * 1.15) + [0])]
            nn = (hg + h * .4).normalized()
            phap_long.extend([nn] * 5)
            long_vien.m((i[0], i[1], i[2], i[3]), ((0, 0),) * 4, "long_ban")
            long_vien.m((i[3], i[2], i[4]), ((0, 0),) * 3, "long_ban")


# Quanh mặt và cổ tay: bám đúng mép vải sau mô phỏng
ds = deu_vong(MIENG_MU, 60, 4)
giua = sum(ds, V((0, 0, 0))) / 60
vien_long([p + V((0, -.006, 0)) for p in ds], [V(((p.x - giua.x) * 5.5, -.75, (p.z - giua.z) * 4)) for p in ds], .021, .036, 11000, True)
for vong, h in zip(MIENG, (HP, HT)):
    giua = sum(vong, V((0, 0, 0))) / len(vong)
    vien_long([p - h * .012 for p in vong], [(p - giua) - h * h.dot(p - giua) for p in vong], .018, .034, 10000, True, .12)
# Vạt trước, từ cổ xuống quá thắt lưng
ds, ng = [], []
for i in range(40):
    z = 1.56 - i * .029
    trung, nn, *_ = cay_ao.ray_cast(V((.012 * math.sin(i * .7), -1, z)), V((0, 1, 0)))
    if trung:
        ds.append(trung)
        ng.append(V((nn.x * .5, -1, .0)).normalized())
for doan in (lambda p: p.z > 1.125, lambda p: p.z < 1.035):
    ch = [(p, q) for p, q in zip(ds, ng) if doan(p)]
    vien_long([p for p, _ in ch], [q for _, q in ch], .022, .034, 10000, False, .30)
lv = long_vien.tao(180)
lv.data.normals_split_custom_set_from_vertices(phap_long)

# ---------- Thắt lưng, dây, chuông ----------
do = Luoi("do_deo")
vong_tl = []
for i in range(72):
    g = math.tau * i / 72
    h = V((math.sin(g), -math.cos(g), 0))
    r = []
    for dz in (-.028, 0, .028):
        c = cay_ao.ray_cast(V((0, .02, 1.08 + dz)) + h * .33, -h, .3)[0]
        r.append((V((c.x, c.y - .02, 0))).length if c else .235)
    vong_tl.append(max(r))
vong_tl = [max(vong_tl[(i + q) % 72] for q in (-1, 0, 1)) for i in range(72)]
vong_tl = [sum(vong_tl[(i + q) % 72] for q in range(-2, 3)) / 5 for i in range(72)]
CAT = [(0, -.033), (.008, -.031), (.0095, 0), (.008, .031), (0, .033)]
hang = []
for i in range(72):
    g = math.tau * i / 72
    h = V((math.sin(g), -math.cos(g), 0))
    hang.append([do.d(V((0, .02, 1.08 + .008 * math.sin(g * 2 + 1))) + h * (vong_tl[i] + .003 + cr) + V((0, 0, cz)),
                      [.42 + .2 * nhieu(h * .3, 30, 2)] * 3 + [.1]) for cr, cz in CAT])
for i in range(72):
    j = (i + 1) % 72
    for q in range(4):
        do.m((hang[i][q], hang[j][q], hang[j][q + 1], hang[i][q + 1]),
             ((i * .052, q * .04), ((i + 1) * .052, q * .04), ((i + 1) * .052, q * .04 + .04), (i * .052, q * .04 + .04)), "da_thuoc")


def mat_tl(g):
    h = V((math.sin(g), -math.cos(g), 0))
    return V((0, .02, 1.08)) + h * (vong_tl[int(g / math.tau * 72) % 72] + .014), h


# Khoá sắt
p, h = mat_tl(0)
for a_, b_ in (((-.042, -.042), (.042, -.042)), ((.042, -.042), (.042, .042)), ((.042, .042), (-.042, .042)), ((-.042, .042), (-.042, -.042)), ((-.042, 0), (.03, 0))):
    do.than_go(p + V((a_[0], -.004, a_[1])), p + V((b_[0], -.004, b_[1])), .0055, vl="sat", sac=(.5, .42, .36), n=8, doan=.02, cong=0, go_ghe=.12)


def chuong(tam, c):
    """Chuông trâu bằng đồng: vai tròn, thân loe, có quả lắc."""
    ngoai = [(.004, .072), (.022, .068), (.034, .056), (.039, .035), (.043, .005), (.049, -.025), (.058, -.048), (.061, -.056)]
    trong = [(.056, -.056), (.044, -.022), (.036, .02), (.02, .05), (.002, .055)]
    do.tron_xoay(tam, [(r * c, z * c) for r, z in reversed(ngoai + trong)], "dong", (.8, .75, .7, 0), 28, .03)
    do.than_go(V(tam) + V((0, 0, .02 * c)), V(tam) + V((.004, 0, -.066 * c)), .004 * c, .011 * c, vl="sat", sac=(.4, .34, .3), n=10, doan=.02, cong=0)
    for s in (-1, 1):
        do.than_go(V(tam) + V((s * .013 * c, 0, .062 * c)), V(tam) + V((0, 0, .092 * c)), .0045 * c, vl="dong", sac=(.7, .65, .6), n=8, doan=.02, cong=0)


for g, dai, c in ((-.62, .20, 1.15), (-.86, .13, .85), (-.43, .30, .72)):
    p, h = mat_tl(g % math.tau)
    # Chuông treo sát mặt áo, dây da vắt qua thắt lưng
    cuoi = p + V((0, 0, -dai))
    trung = cay_ao.ray_cast(cuoi + h * .4, -h, .6)[0]
    if trung and (trung - cuoi).dot(h) > -.05:
        cuoi = trung + h * .062 * c
    do.than_go(p + V((0, 0, .035)) + h * .002, p + V((0, 0, -.045)) + h * .006, .0055, vl="da_thuoc", sac=(.35, .3, .26), n=8, doan=.02, cong=.001)
    do.than_go(p + V((0, 0, -.04)) + h * .006, cuoi + V((0, 0, .088 * c)), .0048, vl="da_thuoc", sac=(.35, .3, .26), n=8, doan=.02, cong=.003)
    chuong(cuoi, c)
# Dây thừng buộc cổ bao, đuôi dây thả xuống
u, v = he_truc((CO_BAO[2] - CO_BAO[1]).normalized())
tam_d = CO_BAO[1].lerp(CO_BAO[2], .45)
for q in range(4):
    truoc = None
    for i in range(21):
        g = math.tau * i / 20
        tim = tam_d + (CO_BAO[2] - CO_BAO[1]).normalized() * (q * .011 - .016 + .011 * i / 20)
        ra = u * math.cos(g) + v * math.sin(g)
        trung = cay_bao.ray_cast(tim + ra * .2, -ra, .2)[0]
        x = (trung if trung else tim + ra * .055) + ra * .004
        if truoc:
            do.than_go(truoc, x, .0065, vl="vai_day", sac=(.8, .7, .55), n=7, doan=.02, cong=0)
        truoc = x
do_deo = do.tao(50)

for v_ in (nguoi, ruot, loi_mu):
    bpy.data.objects.remove(v_)
CAC_VAT = [ao, mu, bao, tay_p, tay_t, ung, mat_na, ham, lv, do_deo]
xuat("lao_khang", CAC_VAT + [gan_xuong(CAC_VAT)])

if "--" in sys.argv:
    tm = sys.argv[sys.argv.index("--") + 1]
    xem_dat_set("lao", {
        "truoc": ((0, -5.6, 1.35), (0, 0, 1.12), 70), "ben": ((-5.6, -.6, 1.35), (0, .1, 1.12), 70),
        "cheo": ((3.6, 3.8, 2.6), (0, .1, 1.1), 65), "mat": ((.25, -1.5, 1.82), (0, -.2, 1.81), 85)}, tm)
