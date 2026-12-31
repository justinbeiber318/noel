"""Nhà trình tường vùng cao phía Bắc: tường đất nện, mái ngói âm dương, hiên cột gỗ kê đá.

Mặt tường trước ở y = -2,5, hiên và sân về phía -Y. Xuất: nha_trinh_tuong.glb và san_vung_cao.glb.
"""
import math
import random
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bpy
from mathutils import Matrix, Vector
from luoi_chi_tiet import Luoi, huong_ra_ngoai, nhieu, xuat

bpy.ops.wm.read_factory_settings(use_empty=True)
random.seed(24)

NUA, SAU, DAY = 4.2, 2.5, .42          # nửa bề ngang, nửa chiều sâu, độ dày tường
SAN, YH, YC = .38, -4.62, -4.2         # cao nền hiên, mép hiên, hàng cột
NOC, YM = 4.85, -4.95                  # nóc, mép mái
nha, go, ngoi, do, bang = (Luoi(t) for t in ("nha", "go", "mai_ngoi", "do_dac", "bang_nhon"))
NAU, NAU_TOI = (.44, .34, .26), (.30, .235, .18)


def mai(y):
    """Cao độ mặt mái; hơi võng xuống như mái cũ."""
    t = min(1, abs(y) / abs(YM))
    return NOC - 2.42 * t - .10 * math.sin(math.pi * t)


@huong_ra_ngoai
def da(self, tam, co, sac=(1, 1, 1), tuyet=1.0, k=3, gai=.16, xoay=0.0, vuong=.55):
    """Hòn đá: khối hộp bo tròn, bề mặt gồ ghề."""
    lech, c, s = random.uniform(0, 90), math.cos(xoay), math.sin(xoay)
    sang = random.uniform(.7, 1.1)
    for truc in range(3):
        for dau in (-1, 1):
            hang = []
            for i in range(k + 1):
                for j in range(k + 1):
                    p = [0, 0, 0]
                    p[truc], p[(truc + 1) % 3], p[(truc + 2) % 3] = dau, -1 + 2 * i / k, -1 + 2 * j / k
                    v = Vector(p)
                    v = v.lerp(v.normalized() * 1.18, vuong)
                    v *= 1 + gai * nhieu(v, 1.3, lech) + gai * .5 * nhieu(v, 3.1, lech)
                    v = Vector((v.x * co[0] / 2, v.y * co[1] / 2, v.z * co[2] / 2))
                    v = Vector((v.x * c - v.y * s, v.x * s + v.y * c, v.z)) + Vector(tam)
                    toi = sang * (.62 + .38 * min(1, max(0, (v.z - tam[2]) / co[2] + .6)))
                    hang.append((self.d(v, [q * toi for q in sac] + [tuyet]),
                                 (v.x * .8 + lech, v.y * .8) if truc == 2 else ((v.y if truc == 0 else v.x) * .8 + lech, v.z * .8)))
            for i in range(k):
                for j in range(k):
                    q = [hang[a * (k + 1) + b] for a, b in ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1))]
                    if dau < 0:
                        q.reverse()
                    self.m(tuple(x[0] for x in q), tuple(x[1] for x in q), "da")


Luoi.da = da


def mat_luoi(l, ham, us, vs, vl, ra, bo=None):
    """Mặt lưới mở. ham(u, v) -> (điểm, màu, uv); ra: hướng ngoài mong muốn."""
    g = [[ham(u, v) for v in vs] for u in us]
    idx = [[l.d(p, m) for p, m, _ in hang] for hang in g]
    dao = None
    for i in range(len(us) - 1):
        for j in range(len(vs) - 1):
            if bo and bo((us[i] + us[i + 1]) / 2, (vs[j] + vs[j + 1]) / 2):
                continue
            o = [(i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1)]
            if dao is None:
                a, b, c = (g[x][y][0] for x, y in o[:3])
                dao = (b - a).cross(c - a).dot(Vector(ra)) < 0
            if dao:
                o.reverse()
            l.m(tuple(idx[x][y] for x, y in o), tuple(g[x][y][2] for x, y in o), vl)


def chia(a, b, o, moc=()):
    m = sorted({a, b, *moc})
    ds = [a]
    for p, q in zip(m, m[1:]):
        k = max(1, round((q - p) / o))
        ds += [p + (q - p) * i / k for i in range(1, k + 1)]
    return ds


# ---------- Tường trình ----------
LO = [(-.72, .72, SAN, 2.42), (-2.95, -1.95, 1.2, 2.2), (1.95, 2.95, 1.2, 2.2)]  # cửa, cửa sổ


def mau_dat(p, ngang):
    """Đất vàng, chân tường ẩm sẫm, vệt nước chảy từ mái."""
    lop = .5 + .5 * nhieu((ngang * .35, math.floor((p.z - .1) / .40) * 7.3, 1), 1)
    c = (.62 + .46 * lop) * (1 + .12 * nhieu(p, 2.1))
    am = math.exp(-((p.z - .25) / .42) ** 2) * (.45 + .25 * nhieu((ngang, 0, 3), 1.7))
    vet = max(0, nhieu((ngang * 5, p.z * .4, 8), 1)) * .3 * max(0, (p.z - 1.6) / 1.6)
    c *= 1 - min(.7, max(0, am) + vet)
    return [min(1, .98 * c), min(1, .86 * c), min(1, .68 * c), 0.0]


def do_sau(ngang, z):
    """Gờ khuôn ván mỗi 40 cm, lỗ xỏ đòn, bề mặt nứt nhẹ."""
    f = ((z - .1) / .40) % 1
    khe = -.022 * math.exp(-(min(f, 1 - f) / .045) ** 2) * (1 + .7 * nhieu((ngang * 2, z, 5), 1))
    lo = 0
    for k in range(-5, 6):
        dx, dz = ngang - k * .93 - .3, ((z - .1) % .8) - .40
        lo -= .05 * math.exp(-((dx * dx + dz * dz) / .0011) ** 2)
    return khe + lo + .014 * nhieu((ngang, z, 0), 1.1) + .006 * nhieu((ngang, z, 2), 6)


def tuong(truc, co_dinh, dau, a, b, lo, o):
    mx = [q for l in lo for q in l[:2]]
    mz = [q for l in lo for q in l[2:]]

    def ham(u, v):
        p0 = Vector((u, co_dinh, 0)) if truc == "x" else Vector((co_dinh, u, 0))
        dinh = (mai(p0.y) if truc == "y" else mai(co_dinh)) - .05
        z = min(v, dinh)
        ra = do_sau(u, z) - .03 * (z / 3)
        p = p0 + (Vector((0, dau, 0)) if truc == "x" else Vector((dau, 0, 0))) * ra + Vector((0, 0, z))
        return p, mau_dat(p, u), (u / 1.9 + (0 if truc == "x" else .37), z / 1.9)
    mat_luoi(nha, ham, chia(a, b, o, mx), chia(.05, NOC if truc == "y" else mai(co_dinh), o, mz), "dat_nen",
             (0, dau, 0) if truc == "x" else (dau, 0, 0),
             lambda u, v: any(x0 < u < x1 and z0 < v < z1 for x0, x1, z0, z1 in lo))
    for x0, x1, z0, z1 in lo:  # má cửa: đất dày
        for (ua, va), (ub, vb), n in (((x0, z0), (x0, z1), (1, 0, 0)), ((x1, z0), (x1, z1), (-1, 0, 0)), ((x0, z1), (x1, z1), (0, 0, -1)), ((x0, z0), (x1, z0), (0, 0, 1))):
            def ma(t, s, ua=ua, ub=ub, va=va, vb=vb):
                u, v = ua + (ub - ua) * t, va + (vb - va) * t
                p = Vector((u, co_dinh - dau * (s * DAY) + dau * (do_sau(u, v) - .03 * v / 3) * (1 - s), v))
                return p, [q * .85 for q in mau_dat(p, u)[:3]] + [0], ((t * 1.1), s * .3)
            mat_luoi(nha, ma, chia(0, 1, .06), chia(0, 1, .25), "dat_nen", n)


tuong("x", -SAU, -1, -NUA, NUA, LO, .06)
tuong("x", SAU, 1, -NUA, NUA, [], .3)
tuong("y", -NUA, -1, -SAU, SAU, [], .12)
tuong("y", NUA, 1, -SAU, SAU, [], .12)

# Trong nhà
trong = lambda u, v: (Vector((u, .9, v)), (.62, .47, .33, 0), (u / 2, v / 2))
mat_luoi(nha, trong, chia(-NUA, NUA, .6), chia(.3, 3.6, .6), "dat_nen", (0, -1, 0))
for s in (-1, 1):
    mat_luoi(nha, lambda u, v, s=s: (Vector((s * (NUA - DAY), u, v)), (.6, .46, .32, 0), (u / 2, v / 2)),
             chia(-SAU + .1, .9, .6), chia(.3, 3.6, .6), "dat_nen", (-s, 0, 0))
mat_luoi(nha, lambda u, v: (Vector((u, v, SAN - .01)), (.5, .4, .3, 0), (u / 2, v / 2)), chia(-NUA, NUA, .7), chia(-SAU, .9, .7), "dat_nen", (0, 0, 1))
for i in range(5):
    go.than_go((-NUA, -2 + i * .7, 2.75), (NUA, -2 + i * .7, 2.75), .06, sac=NAU_TOI, n=10, doan=.6)
bo_ke = Luoi("bo_ke")  # kệ bên phải nhường chỗ lò sưởi; vẫn dựng để chuỗi ngẫu nhiên không đổi
for x0 in (-2.95, 1.85):  # kệ chum vại
    (go if x0 < 0 else bo_ke).van((x0 + .6, .72, 1.28), 1.3, .28, .035, (1, 0, 0), (0, 0, 1), sac=(.8, .7, .6))
    for i in range(4):
        r = random.uniform(.06, .1)
        (do if x0 < 0 else bo_ke).tron_xoay((x0 + .15 + i * .32, .72, 1.3), [(r * .6, 0), (r, r * .8), (r, r * 1.6), (r * .55, r * 2.3), (r * .62, r * 2.5)], "gom",
                     (.15, .085 + .012 * i, .05, 0), n=16)

# ---------- Móng và nền hiên đá ----------
def hang_da(a, b, z0, tang, cao, day, tuyet):
    a, b = Vector(a), Vector(b)
    l, h = (b - a).length, (b - a).normalized()
    g = math.atan2(h.y, h.x)
    for t in range(tang):
        s = random.uniform(-.15, 0)
        while s < l:
            w = random.uniform(.22, .48)
            nha.da(a + h * (s + w / 2) + Vector((random.uniform(-.015, .015), random.uniform(-.015, .015), z0 + cao * (t + .5))),
                   (w * 1.03, day * random.uniform(.9, 1.1), cao * 1.08), (.92, .92, .95), tuyet if t == tang - 1 else .25, 4, .1, g + random.uniform(-.04, .04), .34)
            s += w


hang_da((-NUA - .3, YH, 0), (NUA + .3, YH, 0), -.12, 3, .165, .36, .75)
for s in (-1, 1):
    hang_da((s * (NUA + .15), YH, 0), (s * (NUA + .15), -SAU, 0), -.12, 3, .165, .34, .5)
    hang_da((s * (NUA + .02), -SAU, 0), (s * (NUA + .02), SAU, 0), -.1, 2, .2, .3, .5)
hang_da((-.85, YH - .36, 0), (.85, YH - .36, 0), -.14, 2, .165, .42, .55)
# Mặt hiên lát đá phẳng, tuyết tạt ở mép ngoài
def san_hien(u, v):
    t = (v - YH) / (-SAU - YH)
    mon = math.exp(-(u / .75) ** 4)
    a = max(0, .62 - 1.15 * t + .35 * nhieu((u, v, 0), 1.3)) * (1 - .75 * mon)
    c = .8 + .2 * nhieu((u, v, 3), 1.5)
    return Vector((u, v, SAN + .006 * nhieu((u, v, 0), 3))), (.8 * c, .8 * c, .82 * c, min(1, a)), (u / 2, v / 2)


mat_luoi(nha, san_hien, chia(-NUA - .25, NUA + .25, .1), chia(YH + .06, -SAU + .02, .08), "da_san", (0, 0, 1))

# ---------- Cột, xà, vì kèo ----------
COT = (-3.65, -1.3, 1.3, 3.65)
for x in COT:
    nha.da((x, YC, SAN + .07), (.36, .36, .2), (.95, .95, .98), .4, 5, .05, random.random(), .5)
    zc = mai(YC) - .19
    go.than_go((x, YC, SAN + .15), (x, YC, zc), .105, .09, sac=NAU, tuyet=.12, n=20, doan=.1, cong=.012, go_ghe=.05)
    go.van((x, (YC - SAU) / 2, 2.26), -SAU - YC + .5, .1, .17, (0, 1, 0), (0, 0, 1), "go_than", NAU, .1, bo=.012)  # xà nách
    go.van((x, YC - .3, 2.26), .14, .07, .12, (0, 1, 0), (0, 0, 1), "go_than", NAU_TOI, .1)
go.than_go((-NUA - .5, YC, mai(YC) - .17), (NUA + .5, YC, mai(YC) - .17), .085, sac=NAU, tuyet=.2, n=18, doan=.12, cong=.01)
go.than_go((-NUA - .5, -3.3, mai(-3.3) - .17), (NUA + .5, -3.3, mai(-3.3) - .17), .07, sac=NAU, n=14, doan=.2)
go.than_go((-NUA - .5, -SAU + .1, mai(-SAU) - .15), (NUA + .5, -SAU + .1, mai(-SAU) - .15), .08, sac=NAU, n=14, doan=.2)
XM = NUA + .62
ys = [YM + (0 - YM) * i / 9 for i in range(10)]
for i in range(24):  # rui
    x = -XM + .08 + i * (2 * XM - .16) / 23
    for y0, y1 in zip(ys, ys[1:]):
        if y0 > -1.6:
            break
        a, b = Vector((x, y0, mai(y0) - .062)), Vector((x, y1, mai(y1) - .062))
        h = b - a
        go.van((a + b) / 2, h.length + .01, .085, .04, h, (0, -h.z, h.y), "go_than", NAU, .15, venh=.001)
for i in range(20):  # mè
    y = YM + .06 + i * .19
    go.van((0, y, mai(y) - .032), 2 * XM - .04, .035, .022, (1, 0, 0), (0, 0, 1), "go_than", NAU_TOI, 0, venh=.002, doan=.6)
mat_luoi(ngoi, lambda u, v: (Vector((u, v, mai(v) - .018)), (.2, .17, .15, 0), (u, v)), chia(-XM, XM, 1), ys, "ngoi", (0, 0, -1))
# Lớp chắn ánh trăng lọt qua khe ngói
mat_luoi(ngoi, lambda u, v: (Vector((u, v, mai(v) - .014)), (.2, .17, .15, 0), (u, v)), chia(-XM, XM, 1), ys, "ngoi", (0, 0, 1))
mat_luoi(ngoi, lambda u, v: (Vector((u, v, mai(v) + .03)), (.4, .38, .37, 1), (u, v)), chia(-XM, XM, .5), [-y for y in ys], "ngoi", (0, 0, 1))
for s in (-1, 1):  # ván riềm đầu hồi
    for y0, y1 in list(zip(ys, ys[1:])) + [(-a, -b) for a, b in zip(ys, ys[1:])]:
        a, b = Vector((s * XM, y0, mai(y0) - .06)), Vector((s * XM, y1, mai(y1) - .06))
        go.van((a + b) / 2, (b - a).length + .01, .2, .03, b - a, (1, 0, 0), "go_than", NAU, .3, venh=.001)


# ---------- Ngói âm dương ----------
def vien_ngoi(x, y, r, dai, up, nang, xo):
    """Một viên ngói máng cong; up=1 úp, -1 ngửa. Đầu dưới dày để thấy mép."""
    y2 = y + dai
    z1, z2 = mai(y) + nang + .014, mai(min(0, y2)) + nang
    n, sac = 5, random.uniform(.55, 1.05)
    am = random.random()
    mau = (.46 * sac, (.40 if am > .25 else .33) * sac, (.37 if am > .25 else .27) * sac, 1)
    o = []
    for (yy, zz, rr) in ((y, z1 - .012, r - .012), (y, z1, r), (min(.02, y2), z2, r * .92)):
        hang = []
        for i in range(n + 1):
            g = math.pi * (.08 + .84 * i / n)
            hang.append(ngoi.d((x + xo * (yy - y) + rr * math.cos(g), yy, zz + up * rr * math.sin(g) * .62), mau))
        o.append(hang)
    u0, v0 = random.random(), random.random()
    for k in range(2):
        for i in range(n):
            q = [(k, i), (k, i + 1), (k + 1, i + 1), (k + 1, i)]
            if up > 0:
                q.reverse()
            ngoi.m(tuple(o[a][b] for a, b in q[::-1]), tuple((u0 + b * .02, v0 + a * .1) for a, b in q[::-1]), "ngoi")


BUOC_X, BUOC_Y = .2, .165
so_x, so_y = int(2 * XM / BUOC_X), int(-YM / BUOC_Y) + 1
for i in range(so_x + 1):
    x = -XM + .02 + i * (2 * XM - .04) / so_x
    for k in range(so_y):
        y = YM - .05 + k * BUOC_Y
        if y > -.08:
            continue
        l = lambda b: random.uniform(-b, b)
        vien_ngoi(x + l(.006), y + l(.012), .098, BUOC_Y + .06, -1, .055 + l(.004), l(.03))
        if i < so_x:
            if random.random() < .012:
                continue  # viên mất
            vien_ngoi(x + BUOC_X / 2 + l(.008), y + l(.014), .075, BUOC_Y + .055, 1, .05 + l(.004), l(.05))
for i in range(int(2 * XM / .22)):  # bờ nóc
    ngoi.van((-XM + .11 + i * .22, 0, NOC + .06 + .01 * random.random()), .24, .26, .1, (1, 0, 0), (0, 0, 1), "ngoi", (.42, .38, .36), 1, bo=.03, doan=.3)
bang.hang_bang((-XM, YM - .04, mai(YM) + .03), (XM, YM - .04, mai(YM) + .03), 7, .2)

# ---------- Cửa ----------
def khung(x0, x1, z0, z1, y, d=.13, sau_=.2):
    for x in (x0 + d / 2, x1 - d / 2):
        go.van((x, y, (z0 + z1) / 2), z1 - z0, d, sau_, (0, 0, 1), (0, -1, 0), "go_than", NAU_TOI, .05, bo=.01)
    go.van(((x0 + x1) / 2, y - .005, z1 - d / 2), x1 - x0 + .3, d, sau_ + .02, (1, 0, 0), (0, -1, 0), "go_than", NAU_TOI, .05, bo=.01)


YK = -SAU + .06
khung(-.72, .72, SAN, 2.42, YK)
go.van((0, YK - .03, SAN + .1), 1.5, .2, .2, (1, 0, 0), (0, -1, 0), "go_than", (.5, .4, .31), .05, bo=.015)  # bậu cửa cao


cua_t, cua_p = Luoi("canh_cua_trai"), Luoi("canh_cua_phai")


def canh_cua(l, ban_le, dau):
    """Cánh cửa ván ở thế đóng; góc mở đặt lúc xuất, bằng cách xoay vật quanh bản lề."""
    e, n = Vector((dau, 0, 0)), Vector((0, -1, 0))
    g0 = Vector((ban_le, YK + .03, 0))
    for i in range(3):
        l.van(g0 + e * (.098 + i * .192) + Vector((0, 0, SAN + 1.05)), 1.74, .188, .042, (0, 0, 1), n, sac=(.72, .62, .54), venh=.003)
    for z in (SAN + .42, SAN + 1.66):
        l.van(g0 + e * .29 + n * .034 + Vector((0, 0, z)), .54, .09, .03, e, n, sac=(.62, .53, .46), venh=.002)
    p = g0 + e * .5 + n * .05
    for z in (1.35, 1.42):
        l.tron_xoay(p + Vector((0, 0, z)), [(.012, 0), (.02, .008), (.02, .016), (.012, .024)], "sat", (1, 1, 1, 0), 10)


canh_cua(cua_t, -.59, 1)
canh_cua(cua_p, .59, -1)


def cua_so(xc):
    x0, x1, z0, z1 = xc - .5, xc + .5, 1.2, 2.2
    khung(x0, x1, z0, z1, YK, .09, .16)
    go.van((xc, YK - .02, z0 + .045), 1.12, .09, .22, (1, 0, 0), (0, -1, 0), "go_than", NAU_TOI, .3, bo=.01)
    for i in range(7):  # song con tiện
        x = x0 + .16 + i * .1133
        vong = [(.016, 0), (.016, .1), (.022, .13), (.014, .16), (.02, .42), (.014, .68), (.022, .71), (.016, .74), (.016, .84)]
        go.tron_xoay((x, YK, z0 + .08), vong, "go_than", (.42, .32, .24, 0), 10)
    for s in (-1, 1):  # cánh chớp mở áp tường
        for i in range(2):
            go.van((xc + s * (.62 + i * .19), -SAU - .055 - .012 * i, (z0 + z1) / 2), .98, .183, .032, (0, 0, 1), (0, -1, 0), sac=(.62, .54, .47), tuyet=.05)
        for z in (z0 + .2, z1 - .2):
            go.van((xc + s * .715, -SAU - .092, z), .36, .07, .025, (1, 0, 0), (0, -1, 0), sac=(.55, .47, .4), venh=.002)


cua_so(-2.45)
cua_so(2.45)

# ---------- Ngô treo ----------
def bap_ngo(goc, huong):
    h = Vector(huong).normalized()
    dai, r = random.uniform(.15, .2), random.uniform(.021, .026)
    vang = random.uniform(.75, 1)
    lam = random.random() < .08
    sac = (.32, .12, .1, 0) if lam else (1.0 * vang, .62 * vang, .13 * vang, 0)
    ng, tr = Vector((1, 0, 0)), Vector((0, 1, 0))
    n, vong = 12, []
    prof = [(0, .5), (.05, .85), (.15, .98), (.4, 1), (.65, .92), (.82, .76), (.93, .5), (1, .12)]
    for t, k in prof:
        vong.append([do.d(Vector(goc) + h * (.04 + dai * t) + (ng * math.cos(math.tau * j / n) + tr * math.sin(math.tau * j / n)) * r * k, sac) for j in range(n)])
    for i in range(len(vong) - 1):
        for j in range(n):
            j2 = (j + 1) % n
            q = (vong[i][j], vong[i + 1][j], vong[i + 1][j2], vong[i][j2])
            uv = ((j / n, prof[i][0]), (j / n, prof[i + 1][0]), ((j + 1) / n, prof[i + 1][0]), ((j + 1) / n, prof[i][0]))
            do.m(q, uv, "ngo")
    for _ in range(4):  # bẹ khô bẻ ngược lên
        g = random.uniform(0, math.tau)
        ra = Vector((math.cos(g), math.sin(g), 0))
        a = Vector(goc) + h * .05
        b, c = a + ra * .03 + Vector((0, 0, .06)), a + ra * random.uniform(.02, .05) + Vector((0, 0, random.uniform(.12, .17)))
        w = Vector((-ra.y, ra.x, 0)) * .017
        toi = random.uniform(.5, .85)
        mau = (.62 * toi, .49 * toi, .29 * toi, 0)
        i = [do.d(p, mau) for p in (a - w * .6, a + w * .6, b + w, b - w, c)]
        do.m((i[0], i[1], i[2], i[3]), ((0, 0), (1, 0), (1, .5), (0, .5)), "be_ngo")
        do.m((i[3], i[2], i[4]), ((0, .5), (1, .5), (.5, 1)), "be_ngo")


YN, ZN = -3.3, 2.36
for x0, x1 in ((-3.5, -1.45), (1.45, 3.5)):
    go.than_go((x0 - .2, YN, ZN + .02), (x1 + .2, YN, ZN + .02), .022, vl="go_than", sac=(.6, .5, .36), n=10, cong=.02)
    x = x0 + .12
    while x < x1:
        dai = random.uniform(.22, .5)
        go.than_go((x, YN, ZN - dai), (x, YN, ZN + .04), .004, vl="go_than", sac=(.6, .5, .36), n=5, cong=.002, doan=.3)
        z = ZN - .06
        while z > ZN - dai:
            for k in range(5):
                g = math.tau * k / 5 + random.random()
                bap_ngo((x + .018 * math.cos(g), YN + .018 * math.sin(g), z + random.uniform(-.02, .02)),
                        (.38 * math.cos(g), .38 * math.sin(g), -1))
            z -= .1
        x += random.uniform(.19, .27)

# ---------- Đống củi ----------
for t in range(6):
    for i in range(12 - t % 2):
        if t == 5 and i in (0, 4, 5, 11):
            continue
        x, z = 1.75 + i * .128 + (t % 2) * .064, SAN + .06 + t * .108
        r = random.uniform(.05, .066)
        y = -SAU - .1 + random.uniform(-.03, .03)
        do.than_go((x, y, z), (x + random.uniform(-.015, .015), y - .42, z), r, r * random.uniform(.9, 1.05), "vo_thong", (.62, .55, .5),
                   n=13, doan=.1, cong=.006, go_ghe=.14, khe=.35, o_vl=.5, dau_vl="go_than", dau_sac=(1, .85, .64))
go.than_go((0, -3.6, 2.54), (0, -3.6, mai(-3.6) - .08), .004, vl="sat", sac=(1, 1, 1), n=6, cong=0)  # móc đèn

# ==================== Chi tiết theo cốt truyện ====================
# Ống khói đá: lối Lão Khang đi tắt giữa các lò sưởi
OX, OY = 2.3, .55
z = 3.7
while z < 6.05:
    for a in range(4):
        g = a * math.pi / 2
        for s in (-1, 1):
            p = Vector((s * .2, -.36, 0))
            p = Vector((p.x * math.cos(g) - p.y * math.sin(g), p.x * math.sin(g) + p.y * math.cos(g), 0))
            nha.da(Vector((OX, OY, z + .09)) + p, (random.uniform(.38, .46), .26, .2), (.6, .58, .58), .5, 3, .16, g, .4)
    z += .175
for s in (-1, 1):
    nha.da((OX + s * .27, OY, 6.12), (.6, 1.05, .13), (.55, .54, .55), 1, 4, .1, 0, .35)

# Vòng lá thông treo cánh cửa trái, có chuông đồng
VX, VY, VZ = -.31, YK - .06, 1.86
for _ in range(1900):
    g = random.uniform(0, math.tau)
    r = .15 + random.gauss(0, .022)
    c = Vector((VX + r * math.cos(g), VY - .02 - abs(random.gauss(0, .018)), VZ + r * math.sin(g)))
    h = Vector((-math.sin(g) + random.uniform(-.8, .8), random.uniform(-.9, .1), math.cos(g) + random.uniform(-.8, .8))).normalized()
    w = h.cross(Vector((0, 1, 0))).normalized() * .0022
    kho = random.random()
    mau = (.025 + .06 * kho, .05 + .025 * kho, .02 + .008 * kho, 0)
    i = [cua_t.d(p, mau) for p in (c - w, c + w, c + h * random.uniform(.035, .06))]
    cua_t.m(tuple(i), ((0, 0), (1, 0), (.5, 1)), "la_thong")
cua_t.than_go((VX, VY - .03, VZ + .1), (VX, VY - .03, VZ + .19), .004, vl="sat", sac=(1, 1, 1), n=5, cong=0)
cua_t.tron_xoay((VX, VY - .045, VZ - .2), [(.045, 0), (.041, .012), (.031, .04), (.026, .07), (.013, .088), (.006, .1)], "dong", (1, 1, 1, 0), 18)
cua_t.tron_xoay((VX, VY - .045, VZ - .215), [(.004, 0), (.01, .006), (.01, .014), (.003, .02)], "dong", (1, 1, 1, 0), 10)

# Hộp quà gói giấy nâu buộc dây gai, đặt ngay trước cửa hé
HX, HY, gx = .33, -3.02, math.radians(-17)
hu, hv = Vector((math.cos(gx), math.sin(gx), 0)), Vector((-math.sin(gx), math.cos(gx), 0))
hc = Vector((HX, HY, SAN))
do.van(hc + Vector((0, 0, .1)), .32, .25, .2, hu, (0, 0, 1), "be_ngo", (.40, .27, .16), 0, venh=.004, bo=.006, doan=.05)
do.van(hc + Vector((0, 0, .205)), .333, .263, .05, hu, (0, 0, 1), "be_ngo", (.44, .30, .18), 0, venh=.004, bo=.006, doan=.05)
for a, b in ((hu * .17, hv), (hv * .135, hu)):
    do.than_go(hc - a + Vector((0, 0, .234)), hc + a + Vector((0, 0, .234)), .005, vl="be_ngo", sac=(.62, .5, .32), n=6, cong=.001, doan=.04)
    for s in (-1, 1):
        do.than_go(hc + a * s * 1.0 + Vector((0, 0, .235)), hc + a * s * .945 + Vector((0, 0, .0)), .005, vl="be_ngo", sac=(.62, .5, .32), n=6, cong=.001, doan=.04)
for s in (-1, 1):  # nơ
    vong_no = [hc + Vector((0, 0, .238)) + (hu * s * .075 * math.sin(math.pi * t / 8)) + hv * s * .03 * math.sin(math.tau * t / 8) + Vector((0, 0, .03 * math.sin(math.pi * t / 8))) for t in range(9)]
    for p, q in zip(vong_no, vong_no[1:]):
        do.than_go(p, q, .0045, vl="be_ngo", sac=(.62, .5, .32), n=6, cong=0, doan=.1)

# Biển hiệu khu nghỉ, chữ đặt trong Godot (node BienHieu)
BX, BY = -3.35, -7.3
for s in (-1, 1):
    go.than_go((BX + s * .78, BY, -.3), (BX + s * .78 + .02 * s, BY, 1.95), .06, .05, sac=NAU, tuyet=.6, n=16, doan=.12, cong=.02, go_ghe=.09)
go.than_go((BX - .98, BY, 1.86), (BX + .98, BY, 1.84), .045, sac=NAU, tuyet=.9, n=14, doan=.12, cong=.015, go_ghe=.09)
for i in range(3):
    go.van((BX + .01 * i, BY, 1.58 - i * .2), 1.36 + .04 * (i % 2), .195, .04, (1, 0, 0), (0, -1, 0), sac=(.8, .72, .64), tuyet=.7, venh=.006)
for s in (-1, 1):
    go.than_go((BX + s * .55, BY, 1.66), (BX + s * .55, BY, 1.85), .006, vl="sat", sac=(1, 1, 1), n=6, cong=0)


def cua_co_ban_le(l, x, goc):
    """Gốc toạ độ ở bản lề để Godot xoay được cánh cửa."""
    vat = l.tao()
    p = Vector((x, YK + .03, 0))
    vat.data.transform(Matrix.Translation(-p))
    vat.location, vat.rotation_euler.z = p, math.radians(goc)
    return vat


xuat("nha_trinh_tuong", [l.tao() for l in (nha, go, ngoi, do, bang)] + [cua_co_ban_le(cua_t, -.59, 0), cua_co_ban_le(cua_p, .59, -24)])

# ==================== Sân, bờ rào đá, ruộng bậc thang, núi ====================
random.seed(5)
bo_di = Luoi("bo_di")  # đá không dùng, vẫn dựng để chuỗi ngẫu nhiên phía sau không đổi
rao, dat, xa, cay = Luoi("bo_rao"), Luoi("san_dat"), Luoi("ruong_nui"), Luoi("cay_xa")


def bo_rao(a, b, cao_r=.85, l_ra=None, chua=lambda p: False, k=3):
    a, b = Vector(a), Vector(b)
    l, h = (b - a).length, (b - a).normalized()
    ng = Vector((-h.y, h.x, 0))
    g = math.atan2(h.y, h.x)
    z, tang = 0, 0
    while z < cao_r:
        day = .52 - .25 * z / cao_r
        ct = random.uniform(.13, .17)
        for mat_ in ((-1, 1) if day > .3 else (0,)):
            s = random.uniform(-.1, .1)
            while s < l:
                w = random.uniform(.17, .42)
                if z > cao_r - .2 and random.random() < .3:
                    s += w
                    continue
                p = a + h * (s + w / 2) + ng * mat_ * day * .27
                dz = cao(p.x, p.y)
                (bo_di if chua(p) else l_ra or rao).da(p + Vector((0, 0, dz + z + ct * .4 + random.uniform(-.015, .015))),
                       (w * 1.05, day * (.62 if mat_ else 1.05), ct * random.uniform(1.0, 1.3)), (.82, .83, .87), .95, k, .2, g + random.uniform(-.2, .2), .45)
                s += w
        z += ct
        tang += 1


duong = lambda y: .3 + .55 * math.sin((y + 5) * .32)  # tim lối đi lát đá
buoc = []
for i in range(12):
    y = YH - .85 - i * .47
    buoc.append((Vector((duong(y) + (.13 if i % 2 else -.13) + .5, y)), -math.pi / 2 + .12))


def cao(x, y):
    dx, dy = max(0, abs(x) - NUA - .2), max(0, y - SAU, YH - .2 - y)
    q = math.hypot(dx, dy)
    z = (.12 * nhieu((x, y, 0), .28) + .045 * nhieu((x, y, 4), 1.1) + .014 * nhieu((x, y, 9), 4)) * min(1, q / 1.2)
    lo = math.exp(-((x - duong(y)) / .8) ** 4) * (y < YH)
    z *= 1 - .6 * lo
    for b, g in buoc:
        d = Vector((x, y)) - b
        if d.length_squared < .2:
            z -= .05 / (1 + math.exp((dau_chan(d, g) - 1) * 9)) - .014 * math.exp(-((dau_chan(d, g) - 1.35) / .28) ** 2)
    return z


def dau_chan(d, g):
    a, b = d.x * math.cos(g) + d.y * math.sin(g), -d.x * math.sin(g) + d.y * math.cos(g)
    return math.sqrt((a / .15) ** 2 + (b / .062) ** 2)


def truc(dau, a, b, cuoi, o):
    k = int((b - a) / o)
    ds = [a + (b - a) * i / k for i in range(k + 1)]
    for het, huong in ((cuoi, 1), (dau, -1)):
        bb, v = o, (b if huong > 0 else a)
        while (het - v) * huong > 0:
            bb *= 1.12
            v += bb * huong
            ds.append(v)
    return sorted(ds)


def san(x, y):
    """Màu: R = lối đá, G = độ ẩm, A = tuyết."""
    z = cao(x, y)
    lo = math.exp(-((x - duong(y)) / .72) ** 4) if y < YH else 0
    a = .60 + .38 * nhieu((x, y, 20), .45) + .22 * nhieu((x, y, 21), 1.6) - .22 * lo
    dx, dy = max(0, abs(x) - NUA - .6), max(0, YH - .35 - y)
    a -= .75 * math.exp(-(math.hypot(dx, dy) / .35) ** 2) * (y < SAU)  # giọt gianh
    for b, g in buoc:
        d = Vector((x, y)) - b
        if d.length_squared < .2:
            a -= .7 / (1 + math.exp((dau_chan(d, g) - 1) * 9))
    return Vector((x, y, z)), (lo, .5, 0, max(0, min(1, a))), (x, y)


mat_luoi(dat, san, truc(-30, -3.2, 4.4, 30, .045), truc(-22, -10.8, -4.5, 16, .045), "nen_dat", (0, 0, 1))
LOI_DI = lambda p: p.y > -6.3  # chừa lối vòng ra sau nhà
bo_rao((5.5, -4.2, 0), (6.1, -11.5, 0), chua=LOI_DI)
bo_rao((-5.7, -4.0, 0), (-6.2, -11.5, 0), chua=LOI_DI)


def doi(x, y):
    """Sườn đồi bậc thang ôm lưng và hai bên nhà."""
    r = math.hypot(x, (y + 2) * 1.0)
    h = max(0, r - 15.5) * (.30 + .12 * nhieu((x, y, 0), .05)) * (1 if y > -6 else max(0, 1 - (-6 - y) / 14))
    h += max(0, r - 15.5) * .05 * nhieu((x, y, 3), .12)
    bac = 1.25
    k, f = divmod(h / bac, 1)
    g = max(0, (f - .5) / .5)
    return (k + g * g * (3 - 2 * g)) * bac + 0 - .12, f


def ruong(x, y):
    z, f = doi(x, y)
    a = .85 + .3 * nhieu((x, y, 0), .3) if f < .52 else .1
    return Vector((x, y, z)), (0, .4, 0, max(0, min(1, a))), (x, y)


mat_luoi(xa, ruong, chia(-58, 58, .42), chia(9.5, 62, .42), "nen_dat", (0, 0, 1))
for s in (-1, 1):
    mat_luoi(xa, ruong, chia(min(s * 12, s * 58), max(s * 12, s * 58), .42), chia(-20, 9.5, .42), "nen_dat", (0, 0, 1))

# Núi đá vôi: chóp dựng, sườn gồ ghề
for x, y, r, h in ((-62, 88, 20, 50), (-34, 104, 17, 62), (-8, 112, 22, 47), (20, 100, 15, 66), (44, 96, 21, 55), (72, 84, 20, 48),
                   (-88, 50, 20, 44), (90, 44, 21, 46), (-20, 128, 24, 78), (55, 126, 22, 74)):
    lech = random.uniform(0, 90)

    def nui(g, t, x=x, y=y, r=r, h=h, lech=lech):
        rr = r * (1 - t ** 1.9) ** .72 * (1 + .42 * nhieu((math.cos(g) * 2, math.sin(g) * 2, t * 1.4 + lech), 1) + .3 * nhieu((math.cos(g) * 5, math.sin(g) * 5, t * 3 + lech), 1) - .22 * abs(nhieu((math.cos(g) * 11, math.sin(g) * 11, t * 9 + lech), 1)))
        return Vector((x + rr * math.cos(g), y + rr * math.sin(g), h * t * (1 + .14 * nhieu((math.cos(g) * 1.5, math.sin(g) * 1.5, lech), 1)) - 2)), (.5, .52, .56, .55), (g * 6, t * 12)
    mat_luoi(xa, nui, [math.tau * i / 72 for i in range(73)], [i / 40 for i in range(41)], "nui", (1, 0, 0))

for _ in range(95):  # cây sa mộc bằng ảnh thẻ
    g, r = random.uniform(-.25, math.pi + .25), random.uniform(13, 40)
    x, y = r * math.cos(g), r * math.sin(g) + 1
    if y < 9 and abs(x) < 11:
        continue
    z = doi(x, y)[0] - .1
    c, q = random.uniform(5, 10.5), random.uniform(0, math.pi)
    for k in range(2):
        w = Vector((math.cos(q + k * math.pi / 2), math.sin(q + k * math.pi / 2), 0)) * c * .375
        i = [cay.d(p, (1, 1, 1, 1)) for p in (Vector((x, y, z)) - w, Vector((x, y, z)) + w, Vector((x, y, z + c)) + w, Vector((x, y, z + c)) - w)]
        cay.m(tuple(i), ((0, 0), (1, 0), (1, 1), (0, 1)), "the_thong")

xuat("san_vung_cao", [rao.tao(), dat.tao(180), xa.tao(50), cay.tao()])
