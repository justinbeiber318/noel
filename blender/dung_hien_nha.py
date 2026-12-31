"""Nhà gỗ tả thực, tập trung vào hiên trước. Cùng kích thước và gốc toạ độ với dung_nha_go.py."""
import math
import random
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bpy
from mathutils import Vector
from luoi_chi_tiet import Luoi, nhieu, xuat

bpy.ops.wm.read_factory_settings(use_empty=True)
random.seed(24)

RONG, SAU, CAO, NOC, SAN = 3.0, 2.5, 2.75, 5.3, .3
HANG, R = .235, .135
nha, hien, tuyet, bang, kinh, rem = (Luoi(t) for t in ("nha", "hien", "tuyet_dong", "bang_nhon", "kinh", "rem_cua"))
NAU, NAU_TOI, SAT = (.50, .385, .29), (.34, .255, .19), (1, 1, 1, 0)

# ---------- Tường ----------
CS_X, CS_W, CS_D, CS_T = 1.72, 1.15, 1.15, 2.2  # cửa sổ: tâm x, rộng, đáy, đỉnh
LO_TRUOC = sorted([(-CS_X - CS_W / 2, -CS_X + CS_W / 2, CS_D, CS_T), (CS_X - CS_W / 2, CS_X + CS_W / 2, CS_D, CS_T), (-.52, .52, 0, 2.42)])
LO_BEN = [(-CS_W / 2, CS_W / 2, CS_D, CS_T)]


def tuong(truc, co_dinh, nua, lo, chi_tiet, lech_z=0.0):
    z = SAN + .1 + lech_z
    while z < CAO + .05:
        dau, doan = -nua - .3 - random.uniform(0, .05), []
        for a, b, duoi, tren in lo:
            if duoi - .06 < z < tren + .06:
                doan.append((dau, a))
                dau = b
        doan.append((dau, nua + .3 + random.uniform(0, .05)))
        for a, b in doan:
            p = (lambda t, zz: (t, co_dinh, zz)) if truc == "x" else (lambda t, zz: (co_dinh, t, zz))
            nha.than_go(p(a, z), p(b, z), R * random.uniform(.96, 1.05), R * random.uniform(.96, 1.05), sac=NAU, khe=.62,
                        n=18 if chi_tiet else 10, doan=.14 if chi_tiet else .5, tuyet=.0 if chi_tiet else .35)
            # Vữa trét khe, dừng trước góc nhà
            a, b = max(a, -nua + .05), min(b, nua - .05)
            nha.van(p((a + b) / 2, z + HANG / 2), b - a, .13, .09, (1, 0, 0) if truc == "x" else (0, 1, 0), (0, 0, 1),
                    vl="go_than", sac=(.30, .27, .24), venh=.001)
        z += HANG


tuong("x", -SAU, RONG, LO_TRUOC, True)
tuong("x", SAU, RONG, [], False)
tuong("y", -RONG, SAU, LO_BEN, False, -HANG / 2)
tuong("y", RONG, SAU, LO_BEN, True, -HANG / 2)
for y, ct in ((-SAU, True), (SAU, False)):
    z = CAO + .1
    while z < NOC - .2:
        nua = RONG * (1 - (z - CAO) / (NOC - CAO)) + .12
        nha.than_go((-nua, y, z), (nua, y, z), R, sac=NAU, khe=.62, n=14, doan=.25, tuyet=.25)
        z += HANG
    for i in range(10):  # ván kín sau đầu hồi
        x = -2.7 + i * .6
        h = (NOC - CAO) * (1 - abs(x) / RONG)
        nha.van((x, y - math.copysign(.1, y), CAO - .1 + h / 2), h + .2, .62, .03, (0, 0, 1), (0, 1, 0), sac=(.4, .4, .4), venh=0)

# Móng đá
for (x0, y0), (x1, y1) in (((-RONG, -SAU), (RONG, -SAU)), ((-RONG, SAU), (RONG, SAU)), ((-RONG, -SAU), (-RONG, SAU)), ((RONG, -SAU), (RONG, SAU))):
    h = Vector((x1 - x0, y1 - y0, 0))
    nha.van(((x0 + x1) / 2, (y0 + y1) / 2, .08), h.length + .36, .5, .36, h, (h.normalized().y, -h.normalized().x, 0),
            vl="da_mong", sac=(.5, .52, .56), tuyet=.6, bo=.04, venh=.02)

# ---------- Trong nhà (nhìn qua cửa sổ) ----------
for i in range(27):
    nha.van((-2.86 + i * .22, 0, SAN - .02), 4.8, .215, .03, (0, 1, 0), (0, 0, 1), sac=(.75, .7, .65), doan=2)
    nha.van((-2.86 + i * .22, .6, 1.55), 2.5, .215, .03, (0, 0, 1), (0, -1, 0), sac=(.85, .78, .7), doan=2)
    nha.van((-2.86 + i * .22, -.9, CAO - .02), 3.1, .215, .03, (0, 1, 0), (0, 0, -1), sac=(.6, .55, .5), doan=2)
for x in (1.35, 2.1):  # kệ và bình sau cửa sổ
    nha.van((x, .5, 1.75), .7, .24, .03, (1, 0, 0), (0, 0, 1), sac=(.8, .7, .6))
for i, x in enumerate((1.15, 1.32, 1.55, 1.98, 2.2, 2.36)):
    nha.tron_xoay((x, .47, 1.765), [(.045, 0), (.05, .02), (.05, .1 + .03 * (i % 3)), (.025, .15 + .03 * (i % 3)), (.028, .18 + .03 * (i % 3))],
                  "gom", (.55, .38 + .05 * (i % 3), .28, 0), n=14)
nha.van((CS_X, -SAU + .32, CS_D - .02), 1.3, .3, .035, (1, 0, 0), (0, 0, 1), sac=(.9, .8, .7))  # bệ trong


# ---------- Cửa sổ ----------
def cua_so(tam, ngang, ra):
    tam, ng, r, tr = Vector(tam), Vector(ngang), Vector(ra), Vector((0, 0, 1))
    w, h = CS_W, CS_T - CS_D
    q = lambda a, b, c: tam + ng * a + r * b + tr * c
    for s in (-1, 1):
        hien.van(q(s * (w / 2 + .01), .06, 0), h + .16, .13, .3, tr, r, "go_than", NAU_TOI, .15)
        hien.van(q(s * (w / 2 - .055), .05, 0), h, .055, .05, tr, r, "go_than", (.62, .5, .4), 0, .001)
        hien.van(q(0, .05, s * (h / 2 - .03)), w - .06, .06, .05, ng, r, "go_than", (.62, .5, .4), 0, .001)
    hien.van(q(0, .07, h / 2 + .06), w + .42, .15, .32, ng, r, "go_than", NAU_TOI, .3)
    hien.van(q(0, .12, -h / 2 - .05), w + .36, .3, .06, ng, tr, "go_than", NAU_TOI, .5)
    hien.van(q(0, .055, 0), h - .1, .035, .035, tr, r, "go_than", (.62, .5, .4), 0, .001)
    for c in (-.16, .18):
        hien.van(q(0, .055, c), w - .12, .035, .034, ng, r, "go_than", (.62, .5, .4), 0, .001)
    a = [kinh.d(q(x, .045, z), (1, 1, 1, 1)) for x, z in ((-w / 2, -h / 2), (w / 2, -h / 2), (w / 2, h / 2), (-w / 2, h / 2))]
    kinh.m(tuple(a), ((0, 0), (1, 0), (1, 1), (0, 1)), "kinh")
    tuyet.tam_tuyet(q(-w / 2 + .06, .27, -h / 2 - .02), ng * (w - .12), -r * .2, .065, o=.04, du=.012)
    # Rèm hai bên, nếp gấp hình sin, buộc lệch
    for s in (-1, 1):
        nk, nz = 40, 14
        luoi = []
        for i in range(nk + 1):
            hang = []
            for k in range(nz + 1):
                t, c = i / nk, k / nz
                be = .36 - .13 * math.exp(-((c - .3) / .22) ** 2)
                x = s * (w / 2 - .02 - be * t)
                hang.append(rem.d(q(x, -.1 + .028 * math.sin(t * 34 + .6 * nhieu((x, c, s), 3)) * (.6 + .4 * c), -h / 2 + h * c), (1, 1, 1, 1)))
            luoi.append(hang)
        for i in range(nk):
            for k in range(nz):
                rem.m((luoi[i][k], luoi[i + 1][k], luoi[i + 1][k + 1], luoi[i][k + 1]),
                      ((i / nk, k / nz), ((i + 1) / nk, k / nz), ((i + 1) / nk, (k + 1) / nz), (i / nk, (k + 1) / nz)), "vai_rem")


zc = (CS_D + CS_T) / 2
cua_so((-CS_X, -SAU - .02, zc), (1, 0, 0), (0, -1, 0))
cua_so((CS_X, -SAU - .02, zc), (1, 0, 0), (0, -1, 0))
cua_so((RONG + .02, 0, zc), (0, 1, 0), (1, 0, 0))
cua_so((-RONG - .02, 0, zc), (0, -1, 0), (-1, 0, 0))

# ---------- Cửa chính ----------
Y = -SAU - .03
for i in range(5):
    hien.van((-.384 + i * .192, Y, SAN + 1.05), 2.08, .186, .05, (0, 0, 1), (0, -1, 0), sac=(.92, .8, .7), venh=.003)
hien.van((0, Y + .05, SAN + 1.05), 2.1, 1.0, .02, (0, 0, 1), (0, -1, 0), sac=(.2, .2, .2))
for z in (.68, 1.98):
    hien.van((0, Y - .04, z), .93, .15, .035, (1, 0, 0), (0, -1, 0), sac=(.8, .7, .6), venh=.002)
    hien.van((-.2, Y - .064, z), .56, .045, .008, (1, 0, 0), (0, -1, 0), "sat", SAT[:3], 0, 0, .002)
    for x in (-.44, -.3, -.16, -.02):
        hien.tron_xoay((x, Y - .068, z - .008), [(.004, 0), (.01, .004), (.01, .012), (.004, .016)], "sat", SAT, 8)
g = Vector((.80, 0, 1.12))
hien.van((0, Y - .038, 1.33), g.length, .14, .03, g, (0, -1, 0), sac=(.76, .66, .56), venh=.002)
hien.van((.385, Y - .035, 1.32), .3, .06, .01, (0, 0, 1), (0, -1, 0), "sat", SAT[:3], 0, 0, .002)
for z0, z1, y0, y1 in ((1.25, 1.27, -.03, -.085), (1.27, 1.39, -.085, -.085), (1.39, 1.41, -.085, -.03)):
    hien.than_go((.385, Y + y0, z0), (.385, Y + y1, z1), .009, vl="sat", sac=SAT[:3], n=8, doan=.05, cong=0, go_ghe=.02)
for s in (-1, 1):
    hien.van((s * .56, Y - .02, SAN + 1.08), 2.2, .15, .32, (0, 0, 1), (0, -1, 0), "go_than", NAU_TOI, .1)
hien.van((0, Y - .02, SAN + 2.2), 1.36, .17, .33, (1, 0, 0), (0, -1, 0), "go_than", NAU_TOI, .1)
hien.van((0, Y - .1, SAN + .02), 1.0, .3, .05, (1, 0, 0), (0, 0, 1), "go_than", (.45, .37, .3), .1)

# ---------- Sàn hiên, bậc, lan can ----------
Y0, Y1, XH = -SAU - .16, -SAU - 2.0, 2.35
for i in range(23):
    x = -XH + .1 + i * .2045
    hien.van((x, (Y0 + Y1) / 2 - random.uniform(0, .025), SAN - .03), Y0 - Y1, .198, .042, (0, 1, 0), (0, 0, 1),
             sac=(.95, .9, .86), tuyet=.55, venh=.004)
hien.van((0, Y1 + .02, SAN - .15), 2 * XH, .17, .06, (1, 0, 0), (0, -1, 0), "go_than", NAU, .4)
for x in (-XH + .1, 0, XH - .1):
    hien.than_go((x, Y1 + .12, -.3), (x, Y1 + .12, SAN - .06), .1, sac=NAU_TOI, tuyet=.4)
hien.van((0, Y1 - .22, .13), 1.5, .32, .07, (1, 0, 0), (0, 0, 1), "go_than", NAU, .8, bo=.012)
for x in (-.6, .6):
    hien.than_go((x, Y1 - .22, -.2), (x, Y1 - .22, .1), .09, sac=NAU_TOI, n=12)
YC = Y1 + .13
for x in (-XH + .14, -.86, .86, XH - .14):
    hien.than_go((x, YC, SAN - .02), (x, YC, 2.5), .085, .075, sac=NAU, tuyet=.45, n=18, doan=.1, cong=.02, go_ghe=.09)
    for s in (-1, 1):
        if abs(x + s * .4) < XH:
            hien.than_go((x + s * .05, YC, 2.05), (x + s * .4, YC, 2.44), .04, sac=NAU, tuyet=.3, n=12, doan=.1)


def lan_can(a, b, tam_khac=.16):
    a, b = Vector(a), Vector(b)
    for z, r in ((.95, .05), (.2, .04)):
        hien.than_go(a + Vector((0, 0, z)), b + Vector((0, 0, z)), r, sac=NAU, tuyet=.8, n=14, doan=.1, cong=.015, go_ghe=.09)
    l = (b - a).length
    for i in range(1, int(l / tam_khac)):
        p = a.lerp(b, i / int(l / tam_khac))
        hien.than_go(p + Vector((0, 0, .2)), p + Vector((random.uniform(-.01, .01), 0, .95)), .023, .02, sac=NAU, tuyet=.3, n=9, doan=.12, cong=.012, go_ghe=.1)
    h = (b - a).normalized()
    w = Vector((-h.y, h.x, 0)) * .115
    tuyet.tam_tuyet(a + h * .09 - w / 2 + Vector((0, 0, .985)), h * (l - .18), w, .085, .055, o=.045, du=.008)
    tuyet.tam_tuyet(a + h * .1 - w * .35 + Vector((0, 0, .232)), h * (l - .2), w * .7, .04, .035, o=.05, du=.005)


lan_can((-XH + .14, YC, SAN), (-.86, YC, SAN))
lan_can((.86, YC, SAN), (XH - .14, YC, SAN))
lan_can((XH - .14, YC, SAN), (XH - .14, Y0, SAN))
lan_can((-XH + .14, Y0, SAN), (-XH + .14, YC, SAN))
tuyet.tam_tuyet((-.72, Y1 - .37, .165), (1.44, 0, 0), (0, .28, 0), .075, .07, o=.05, lon=.6)

# Tuyết tạt vào sàn: dày ở mép ngoài, vệt giữa bị giẫm mòn
nx, ny, luoi = 110, 40, []
for i in range(nx + 1):
    hang = []
    for k in range(ny + 1):
        x, t = -XH + .02 + (2 * XH - .04) * i / nx, k / ny
        y = Y1 + 1.35 * t
        h = .115 * max(0, 1 - t * (1.15 + .35 * nhieu((x, 0, 0), 1.1))) ** 1.6 * (1 + .5 * nhieu((x, y, 0), 2.2))
        h *= 1 - .92 * math.exp(-(x / .48) ** 4)
        h += .035 * max(0, nhieu((x, y, 2), 3.0)) * (1 - t)
        h += .16 * math.exp(-((abs(x) - XH) / .3) ** 2) * (1 - .5 * t)
        mep = math.sqrt(max(0, min(1, k / 6, (ny - k) / 8, i / 9, (nx - i) / 9)))
        hang.append(tuyet.d((x, y, SAN - .017 + h * mep - .006), (1, 1, 1, 1)))
    luoi.append(hang)
for i in range(nx):
    for k in range(ny):
        g4 = ((i, k), (i + 1, k), (i + 1, k + 1), (i, k + 1))
        tuyet.m(tuple(luoi[a][b] for a, b in g4), tuple((a * .043, b * .034) for a, b in g4), "tuyet")

# ---------- Mái hiên ----------
MH0, MH1 = Vector((0, -SAU + .05, 3.05)), Vector((0, -SAU - 2.35, 2.52))
doc = (MH1 - MH0)
phap = Vector((1, 0, 0)).cross(-doc).normalized()
hien.than_go((-XH - .3, YC, 2.5), (XH + .3, YC, 2.5), .085, sac=NAU, tuyet=.3, n=18, doan=.12, cong=.01)
for i in range(9):
    x = -XH - .12 + i * (2 * XH + .24) / 8
    hien.than_go(Vector((x, 0, 0)) + MH0 - phap * .06, Vector((x, 0, 0)) + MH1 - phap * .06, .052, .045, sac=NAU, n=12, doan=.15)
so_van = 12
for i in range(so_van):
    c = MH0.lerp(MH1, (i + .5) / so_van)
    hien.van(c + phap * .015, 2 * XH + .62, doc.length / so_van - .006, .028, (1, 0, 0), phap, sac=(.85, .78, .72), venh=.004)
hien.van(MH1 + Vector((0, -.02, .0)), 2 * XH + .66, .16, .035, (1, 0, 0), (0, -1, 0), "go_than", NAU, .6)
L = Vector((-XH - .36, 0, .035))
tuyet.tam_tuyet(L + MH1 + Vector((0, -.07, 0)), Vector((2 * XH + .72, 0, 0)), -doc * .985, .27, .2, o=.08, lon=.45, du=.015, seg=7)
bang.hang_bang(MH1 + Vector((-XH - .28, -.045, -.06)), MH1 + Vector((XH + .28, -.045, -.06)), 17, .42)

# ---------- Mái chính ----------
for s in (-1, 1):
    a, b = Vector((0, 0, NOC + .1)), Vector((s * (RONG + .7), 0, NOC + .1 - (RONG + .7) * (NOC - CAO) / RONG))
    h = b - a
    pp = Vector((-h.z * s, 0, h.x * s)).normalized()
    for i in range(16):
        hien.van(a.lerp(b, (i + .5) / 16) + Vector((0, -.1, 0)) + pp * .02, 2 * SAU + 1.4, h.length / 16 - .005, .03, (0, 1, 0), pp,
                 sac=(.7, .64, .6), doan=1.5)
    hien.van(a.lerp(b, .5) + Vector((0, -SAU - .82, 0)), h.length, .24, .045, h, (0, -1, 0), "go_than", NAU, .5)
    g0, u, v = Vector((0, -SAU - .9, 0)), Vector((0, 2 * SAU + 1.6, 0)), h * 1.01
    if s > 0:
        tuyet.tam_tuyet(a + g0 + pp * .03, v, u, .34, .26, o=.16, lon=.4, du=.02, seg=7)
    else:
        tuyet.tam_tuyet(a + g0 + pp * .03 + v, -v, u, .34, .26, o=.16, lon=.4, du=.02, seg=7)
    bang.hang_bang(b + Vector((0, -SAU - .8, -.03)), b + Vector((0, SAU + .5, -.03)), 9, .5)
tuyet.tam_tuyet((-.3, -SAU - .9, NOC + .27), (.6, 0, 0), (0, 2 * SAU + 1.6, 0), .16, .28, o=.16, lon=.2, du=0)

# ---------- Đống củi dưới cửa sổ phải ----------
cu = Luoi("dong_cui")
for t in range(6):
    for i in range(9 - t % 2):
        x, z = 1.13 + i * .128 + (t % 2) * .064, SAN + .06 + t * .108
        if t == 5 and i in (0, 5, 6):
            continue
        r = random.uniform(.05, .066)
        y = -SAU - .22 + random.uniform(-.03, .03)
        cu.than_go((x, y, z), (x + random.uniform(-.015, .015), y - .42, z), r, r * random.uniform(.9, 1.05), "vo_thong", (.62, .55, .5),
                   n=13, doan=.1, cong=.006, go_ghe=.14, khe=.35, o_vl=.5, dau_vl="go_than", dau_sac=(1, .8, .58))
for p in ((1.0, -SAU - .62, .355, 20), (.96, -SAU - .95, .355, 75), (2.05, -SAU - 1.0, .36, -30)):
    h = Vector((math.cos(math.radians(p[3])), math.sin(math.radians(p[3])), 0)) * .2
    cu.than_go(Vector(p[:3]) - h, Vector(p[:3]) + h, .055, vl="vo_thong", sac=(.62, .55, .5), n=13, go_ghe=.14, o_vl=.5, dau_vl="go_than", dau_sac=(1, .8, .58))

# ---------- Móc treo đèn ----------
hien.than_go((0, -SAU - 1.35, 2.55), (0, -SAU - 1.35, 2.68), .004, vl="sat", sac=SAT[:3], n=6, cong=0)

vat = [l.tao() for l in (nha, hien, tuyet, bang, kinh, rem, cu)]
xuat("hien_nha", vat)

# ---------- Mặt tuyết quanh hiên ----------
random.seed(5)
buoc = []
for i in range(11):
    t = i / 10
    buoc.append((Vector((.55 + 1.3 * t + .5 * math.sin(t * 2.4) + (.12 if i % 2 else -.12), Y1 - .55 - 3.9 * t)), math.atan2(-3.9, 1.5)))


def cao(x, y):
    z = .13 * nhieu((x, y, 0), .28) + .05 * nhieu((x, y, 4), 1.1) + .016 * nhieu((x, y, 9), 3.6)
    dx, dy = max(0, abs(x) - RONG), max(0, y - SAU, Y1 - y)
    xa = math.hypot(dx, dy)
    z = z * min(1, xa / 1.2) + .16 * math.exp(-(xa / .55) ** 2) * (1 - .85 * math.exp(-(x / .85) ** 4) * (y < Y1 + .5))
    z += .09 * max(0, math.hypot(x, y) - 14)
    for b, g in buoc:
        d = Vector((x, y)) - b
        if d.length_squared < .25:
            doc_, ng = d.x * math.cos(g) + d.y * math.sin(g), -d.x * math.sin(g) + d.y * math.cos(g)
            e = math.sqrt((doc_ / .155) ** 2 + (ng / .068) ** 2)
            z += -.13 / (1 + math.exp((e - 1) * 9)) + .035 * math.exp(-((e - 1.35) / .28) ** 2) * (1 + nhieu((x, y, 1), 14))
    return z


def truc(dau, a, b, cuoi, o):
    ds = [a + (b - a) * i / int((b - a) / o) for i in range(int((b - a) / o) + 1)]
    for het, dau_ in ((cuoi, 1), (dau, -1)):
        bb, v = o, (b if dau_ > 0 else a)
        while (het - v) * dau_ > 0:
            bb *= 1.13
            v += bb * dau_
            ds.append(v)
    return sorted(ds)


nen = Luoi("nen")
xs, ys = truc(-40, -2.6, 4.2, 40, .04), truc(-24, -9.2, -4.4, 40, .04)
w = len(ys)
for x in xs:
    for y in ys:
        nen.d((x, y, cao(x, y)), (1, 1, 1, 1))
for i in range(len(xs) - 1):
    for k in range(w - 1):
        g4 = ((i, k), (i + 1, k), (i + 1, k + 1), (i, k + 1))
        nen.m(tuple(a * w + b for a, b in g4), tuple((xs[a], ys[b]) for a, b in g4), "tuyet")
xuat("nen_hien", [nen.tao(180)])
