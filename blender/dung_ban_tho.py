"""Bàn thờ bố Hạ An, treo tường phòng trọ. Gốc ở sát tường, giữa kệ, ngang mặt kệ.
+X hướng ra phòng, +Y là bên phải người nhìn. Đơn vị mét. Xuất ban_tho.
blender --background --factory-startup --python blender/dung_ban_tho.py
"""
import math
import random
import sys
from pathlib import Path

import bpy
import numpy as np
from mathutils import Vector as V

sys.path.insert(0, str(Path(__file__).parent))
from luoi_chi_tiet import GOC, Luoi, mat_luoi, nhieu, xuat  # noqa: E402

random.seed(11)
bpy.ops.wm.read_factory_settings(use_empty=True)
X, Y, Z = V((1, 0, 0)), V((0, 1, 0)), V((0, 0, 1))
W, D = .385, .37  # nửa bề ngang, bề sâu
p = Luoi("ban_tho")
_a = bpy.data.images.load(str(GOC / "blender/nguon/tho_cham_cao.png"))
CAO = np.array(_a.pixels[:]).reshape(_a.size[1], _a.size[0], 4)[::-1, :, 0]


def do_cao(px, py):
    """Độ nổi 0–1 của gỗ chạm tại điểm ảnh."""
    return float(CAO[min(1023, max(0, int(py))), int(px) % 2048])


def day(n):
    return [i / n for i in range(n + 1)]


SON, VANG, DEN = (.40, .085, .055), (.80, .56, .20), (.05, .045, .045)


def go(q, sac, manh=.14):
    c = 1 + manh * nhieu(q, 9)
    return (*[min(1, x * c) for x in sac], 0)


# ==================== Khối dùng chung ====================
def cham(goc, ngang, doc, ra, o, nu, nv, noi=.004, mep=None):
    """Tấm gỗ chạm nổi thật; o = (x, y, rộng, cao) trên tho_cham.png. mep(s): bớt cạnh dưới theo bề ngang, 0–1."""
    goc, ngang, doc, ra = V(goc), V(ngang), V(doc), V(ra)

    def ham(s, t):
        t2 = t * (1 - (mep(s) if mep else 0))
        px, py = o[0] + o[2] * s, o[1] + o[3] * t2
        return goc + ngang * s + doc * t2 + ra * noi * do_cao(px, py), (1, 1, 1, 0), (px / 2048, 1 - py / 1024)
    mat_luoi(p, ham, day(nu), day(nv), "p_cham", ra)
    if mep:  # cạnh dưới có bề dày
        mat_luoi(p, lambda s, t: (goc + ngang * s + doc * (1 - mep(s)) + ra * (noi * .6 - .014 * t), (.45, .3, .3, 0), (.05, .55)), day(nu), day(1), "p_cham", doc)


def phao(duong, kin, mat, vl, sac, ra=None, xet=None):
    """Kéo mặt cắt `mat` [(ra ngoài, dọc trục)] dọc theo `duong`, ghép mộng chéo ở góc. duong: [(điểm, hướng ra tại góc)]; ra: trục dọc; xet: phía nhìn thấy, mặc định là phía ngoài."""
    ra = V(ra or Z)
    n = len(duong)
    for i in range(n if kin else n - 1):
        (a, ha), (b, hb) = duong[i], duong[(i + 1) % n]
        a, b, ha, hb = V(a), V(b), V(ha), V(hb)
        dai = (b - a).length

        def ham(s, t):
            r, z = mat[int(t)]
            q = (a + ha * r).lerp(b + hb * r, s) + ra * z
            return q, go(q, sac), (s * dai / .5, t * .03)
        g = (ha + hb).normalized()
        k = max(1, int(dai / .04))
        dau = len(p.mat)
        mat_luoi(p, ham, day(k), list(range(len(mat))), vl, g)
        huong = V(xet) if xet else g
        tong = 0
        for f in p.mat[dau:]:
            q0, q1, q2 = (V(p.dinh[x]) for x in f[:3])
            tong += (q1 - q0).cross(q2 - q0).dot(huong)
        if tong < 0:
            for m in range(dau, len(p.mat)):
                p.mat[m], p.uv[m] = tuple(reversed(p.mat[m])), tuple(reversed(p.uv[m]))


def cong(ds, n=5):
    """Nội suy Catmull–Rom, để đường sinh mịn."""
    ra = []
    for i in range(len(ds) - 1):
        a, b, c, d = ds[max(0, i - 1)], ds[i], ds[i + 1], ds[min(len(ds) - 1, i + 2)]
        for k in range(n):
            t = k / n
            ra.append(tuple(.5 * (2 * b[m] + (c[m] - a[m]) * t + (2 * a[m] - 5 * b[m] + 4 * c[m] - d[m]) * t * t + (3 * b[m] - a[m] - 3 * c[m] + d[m]) * t ** 3) for m in range(2)))
    return [*ra, tuple(ds[-1])]


def xoay(tam, sinh, vl, n=48, sac=(1, 1, 1), anh=None, ngua=None, meo=0.0, sam=None):
    """Tròn xoay mịn; sinh = [(bán kính, cao)] từ dưới lên. anh = (y dưới, y trên, số lần lặp ngang) trên tho_su.png, giữa tranh quay ra phòng."""
    tam = V(tam)
    dai = [0.0]
    for (r0, z0), (r1, z1) in zip(sinh, sinh[1:]):
        dai.append(dai[-1] + math.hypot(r1 - r0, z1 - z0))
    lech = random.uniform(0, 40)

    def ham(u, k):
        r, z = sinh[int(k)]
        g = math.tau * (u - .5)
        r *= 1 + meo * nhieu((math.cos(g) * 1.5, math.sin(g) * 1.5, z * 20), 1, lech)
        q = V((r * math.cos(g), r * math.sin(g), z))
        if ngua:
            q = ngua @ q
        t = dai[int(k)] / dai[-1]
        v = 1 - (anh[0] + (anh[1] - anh[0]) * t) / 1024 if anh else t * dai[-1] / .3
        c = sam(t) if sam else 1
        return tam + q, (*[min(1, x * c) for x in sac], 0), (.5 + (u - .5) * anh[2] if anh else u * 1.5, v)
    i = max(range(len(sinh)), key=lambda j: sinh[j][0])
    j = min(i, len(sinh) - 2)
    dau = len(p.mat)
    mat_luoi(p, ham, day(n), list(range(len(sinh))), vl, X)
    # Lật cho pháp tuyến ra ngoài: xét một ô ở chỗ rộng nhất
    f = p.mat[dau + j]
    a, b, c = (V(p.dinh[x]) for x in f[:3])
    ng = (a - tam) - (ngua @ Z if ngua else Z) * (a - tam).dot(ngua @ Z if ngua else Z)
    if (b - a).cross(c - a).dot(ng) < 0:
        for m in range(dau, len(p.mat)):
            p.mat[m], p.uv[m] = tuple(reversed(p.mat[m])), tuple(reversed(p.uv[m]))


def ong(ds, r, vl, sac, n=8, thon=None):
    """Ống cong qua các điểm ds."""
    ds = [V(q) for q in ds]
    tr = (ds[1] - ds[0]).normalized().orthogonal().normalized()
    khung = []
    for i, q in enumerate(ds):
        h = (ds[min(i + 1, len(ds) - 1)] - ds[max(0, i - 1)]).normalized()
        tr = (tr - h * tr.dot(h)).normalized()
        khung.append((q, tr.copy(), h.cross(tr)))

    def ham(u, k):
        q, a, b = khung[int(k)]
        g = math.tau * u
        rr = r * (thon(k / (len(ds) - 1)) if thon else 1)
        m = sac(k / (len(ds) - 1)) if callable(sac) else sac
        return q + (a * math.cos(g) + b * math.sin(g)) * rr, (*m, 0), (u, k * .1)
    mat_luoi(p, ham, day(n), list(range(len(ds))), vl, khung[0][1] + khung[0][2])


def hop(tam, co, vl, sac, bo=.002, huong=Y):
    p.van(tam, co[1], co[0], co[2], huong, Z, vl, sac, venh=0, bo=bo, doan=5)


# ==================== Kệ: mặt kệ, gờ chỉ, diềm chạm, tai đỡ ====================
hop((D / 2 - .004, 0, -.009), (D - .02, 2 * W - .02, .018), "p_son_do", SON)
GO_CHI = cong([(-.012, 0), (.004, .0), (.010, -.004), (.011, -.009), (.006, -.014), (.004, -.017), (.008, -.021), (.004, -.026), (-.006, -.028)], 3)
VIEN = [((0, -W + .01, 0), -Y), ((D - .01, -W + .01, 0), X - Y), ((D - .01, W - .01, 0), X + Y), ((0, W - .01, 0), Y)]
phao(VIEN, False, GO_CHI, "p_son_do", SON)
CHI = cong([(.0095, -.0205), (.0125, -.0228), (.0095, -.0252)], 3)  # sợi chỉ thếp vàng
phao(VIEN, False, CHI, "p_vang", VANG)


def luon(s):
    """Mép dưới diềm lượn sóng, sâu nhất ở giữa và hai góc."""
    k = abs(s - .5) * 2
    return .08 + .30 * math.sin(math.pi * min(1, max(0, (k - .22) / .62))) ** .7 + .03 * math.sin(k * 30) * (k > .22)


cham((D - .016, -W + .012, -.027), (0, 2 * W - .024, 0), (0, 0, -.135), X, (0, 0, 2048, 400), 420, 74, .0045, luon)
for s in (-1, 1):
    a = V((.0, s * (W - .014), -.027)) if s > 0 else V((D - .016, s * (W - .014), -.027))
    b = X * (D - .016) * (1 if s < 0 else -1)
    cham(a if s < 0 else V((D - .016, W - .014, -.027)), (-(D - .016), 0, 0) if s > 0 else (-(D - .016), 0, 0), (0, 0, -.10), Y * s, (340, 700, 900, 285), 150, 40, .004, lambda k: .1 + .25 * math.sin(math.pi * k) ** .7)
    # tai đỡ chữ S gắn tường
    ds = cong([(.300, -.030), (.262, -.062), (.205, -.078), (.150, -.074), (.105, -.098), (.075, -.150), (.040, -.205), (.012, -.232)], 6)
    ong([(x, s * (W - .075), z) for x, z in ds], .013, "p_son_do", SON, 12, lambda t: .75 + .5 * math.sin(math.pi * t))
    for cx, cz, r in ((.262, -.093, .020), (.060, -.128, .024)):
        ong([(cx + r * (1 - k / 26) * math.cos(k * .42), s * (W - .075), cz + r * (1 - k / 26) * math.sin(k * .42)) for k in range(24)], .006, "p_vang", VANG, 8, lambda t: 1 - .5 * t)
    hop((.010, s * (W - .075), -.135), (.02, .045, .24), "p_son_do", SON, .004)

# ==================== Lưng kệ: ván sơn, đố, ô thông phong chạm hoa thị, phào mái ====================
hop((.007, 0, .235), (.010, 2 * W - .05, .47), "p_son_do", (.30, .06, .04), .001)
for y in (-W + .03, W - .03, -.225, .225):
    hop((.014, y, .235), (.016, .022, .47), "p_son_do", SON, .003)
for z in (.012, .345, .462):
    hop((.015, 0, z), (.018, 2 * W - .05, .020), "p_son_do", SON, .003)
for a, b, o0, m in ((-W + .042, -.237, 0, 1), (-.213, .213, 0, 3), (.237, W - .042, 0, 1)):
    cham((.0125, a, .452), (0, b - a, 0), (0, 0, -.097), X, (448, 402, 384 * m, 296), 70 * m, 46, .005)
for a, b in ((-.366, -.237), (-.213, .213), (.237, .366)):  # nẹp vàng quanh ô dưới
    g = [((.0125, a, .336), Y - Z), ((.0125, b, .336), -Y - Z), ((.0125, b, .023), -Y + Z), ((.0125, a, .023), Y + Z)]
    phao(g, True, [(.004, 0), (.005, .003), (.007, .004), (.009, .003), (.010, 0)], "p_vang", VANG, X, X)
MAI = cong([(-.004, -.002), (.004, 0), (.006, .006), (.014, .010), (.020, .018), (.018, .026), (.024, .030), (.026, .036), (.0, .040)], 3)
phao([((.012, -W + .018, .47), -Y), ((.016, -W + .018, .47), X - Y), ((.016, W - .018, .47), X + Y), ((.012, W - .018, .47), Y)], False, MAI, "p_son_do", SON)
phao([((.012, -W + .018, .47), -Y), ((.016, -W + .018, .47), X - Y), ((.016, W - .018, .47), X + Y), ((.012, W - .018, .47), Y)], False, cong([(.0195, .018), (.0215, .021), (.0185, .025)], 3), "p_vang", VANG)

# ==================== Ảnh bố: bệ, khung đen phào chỉ vàng, bồi giấy, kính ====================
hop((.080, 0, .006), (.095, .35, .012), "p_son_do", SON, .003)
hop((.080, 0, .038), (.085, .33, .064), "p_son_do", SON, .004)
hop((.080, 0, .072), (.095, .35, .008), "p_son_do", SON, .003)
cham((.1235, -.160, .064), (0, .320, 0), (0, 0, -.050), X, (150, 700, 1340, 215), 260, 42, .003)
NG = -.105  # ngả ra sau
TR = V((math.sin(NG), 0, math.cos(NG)))
RA = V((math.cos(NG), 0, -math.sin(NG)))
A = V((.092, 0, .077))
RW, RH = .135, .355


def khung_quanh(w, h, day_, d):
    """Bốn góc hình chữ nhật trên mặt ảnh, hướng ra ngoài ở mỗi góc."""
    return [(A + Y * sy * w + TR * z + RA * d, (Y * sy + TR * st)) for sy, z, st in ((-1, day_, -1), (1, day_, -1), (1, day_ + h, 1), (-1, day_ + h, 1))]


ban = p
p = khung = Luoi("khung_anh_bo")  # vật riêng: trong game nó đổ úp xuống
phao(khung_quanh(.1075, .287, .034, 0), True, cong([(0, .001), (.001, .006), (.004, .008), (.007, .007), (.010, .011), (.017, .017), (.023, .016), (.027, .010), (.0275, .002), (.0275, -.012)], 3), "p_son_den", DEN, RA, RA)
phao(khung_quanh(.1075, .287, .034, 0), True, cong([(-.0005, .002), (.0015, .0068), (.0045, .0084)], 3), "p_vang", VANG, RA, RA)
mat_luoi(p, lambda s, t: (A + Y * (s - .5) * .27 + TR * (.012 + .33 * t) - RA * .010, (.16, .12, .10, 0), (s, t)), [0, 1], [0, 1], "p_son_den", -RA)
mat_luoi(p, lambda s, t: (A + Y * (s - .5) * .216 + TR * (.033 + .289 * t) + RA * .0005, (.86, .83, .74, 0), (s, t)), [0, 1], [0, 1], "p_nham", RA)  # giấy bồi
mat_luoi(p, lambda s, t: (A + Y * (s - .5) * .195 + TR * (.0475 + .26 * t) + RA * .0010, (1, 1, 1, 0), (s, t)), [0, 1], [0, 1], "p_anh_bo", RA)
mat_luoi(p, lambda s, t: (A + Y * (s - .5) * .216 + TR * (.033 + .289 * t) + RA * .0042, (1, 1, 1, 0), (s, t)), [0, 1], [0, 1], "p_kinh_anh", RA)
p = ban

# ==================== Gấm lót và bát hương ====================
BX = .232
mat_luoi(p, lambda s, t: (V((.150 + .19 * t, (s - .5) * .30, .0022 + .0006 * nhieu((s * 9, t * 6, 1), 1))), (1, 1, 1, 0), (s * 2.6, t * 1.65)), day(24), day(16), "p_gam", Z)
for t in (0, 1):
    hop((.150 + .19 * t, 0, .0024), (.006, .30, .0022), "p_vang", VANG, .0008)
for s in (-1, 1):
    hop((.245, s * .15, .0024), (.19, .006, .0022), "p_vang", VANG, .0008)
xoay((BX, 0, .003), cong([(.030, 0), (.043, 0), (.045, .003), (.043, .010), (.040, .015), (.048, .022), (.062, .038), (.0705, .058), (.0715, .076), (.067, .092), (.064, .100), (.067, .105), (.0685, .108)], 5), "p_su_ve", 96, anh=(640, 2, .75))
xoay((BX, 0, .003), cong([(.0685, .108), (.0665, .1095), (.062, .107), (.0605, .100), (.061, .090)], 4), "su", 96, (.86, .88, .85))


def tro(x, y):
    r = math.hypot(x, y) / .0615
    return .097 + .010 * (1 - r * r) + .0035 * nhieu((x * 60, y * 60, 2), 1) + .0018 * nhieu((x * 210, y * 210, 5), 1)


mat_luoi(p, lambda r, u: (V((BX + .0615 * r * math.cos(u * math.tau), .0615 * r * math.sin(u * math.tau), .003 + tro(.0615 * r * math.cos(u * math.tau), .0615 * r * math.sin(u * math.tau)))),
                          (*[(.62 + .22 * nhieu((r * math.cos(u * math.tau) * 7, r * math.sin(u * math.tau) * 7, 3), 1)) * m for m in (1, .96, .90)], 0), (r * .3, u)), [i / 26 for i in range(1, 27)], day(72), "p_nham", Z)
mat_luoi(p, lambda r, u: (V((BX + .003 * r * math.cos(u * math.tau), .003 * r * math.sin(u * math.tau), .003 + tro(0, 0))), (.6, .57, .53, 0), (0, 0)), [0, 1], day(8), "p_nham", Z)
CHAN = (.60, .07, .10)
p = chan = Luoi("chan_huong")  # vật riêng: trong game cháy rụi để khung ảnh úp xuống được
for i in range(46):  # chân hương cũ, đỏ bạc màu, đầu cháy sém
    r, g = .046 * math.sqrt(random.random()), random.uniform(0, math.tau)
    x, y = r * math.cos(g), r * math.sin(g)
    a = V((BX + x, y, tro(x, y) - .006))
    n = V((x * 3.2 + random.gauss(0, .06), y * 3.2 + random.gauss(0, .06), 1)).normalized()
    h = random.uniform(.034, .062)
    phai = random.uniform(.6, 1.15)
    ong([a, a + n * h * .5, a + n * h * .86, a + n * h], .00115, "nhua", lambda t, f=phai: tuple(x_ * f for x_ in CHAN) if t < .7 else (.10, .07, .06), 6, lambda t: 1 if t < .9 else .5)
for k, (x, y, dai, tan) in enumerate(((.004, -.030, .104, .034), (-.014, .030, .112, .026), (.012, .026, .096, .040))):  # ba nén tắt giữa chừng, tàn còn uốn cong
    a = V((BX + x, y, tro(x, y) - .006))
    n = V((x * 1.6, y * 1.6, 1)).normalized()
    ong([a, a + n * .062], .00115, "nhua", CHAN, 6)
    ong([a + n * .060, a + n * dai * .8, a + n * dai], .0021, "p_nham", lambda t: (.40, .25, .14) if t < .6 else (.12, .09, .08), 8)
    ph = (Y * (-1) ** k + X * .4).normalized()
    ong([a + n * (dai + tan * (t / 9) * (1 - .45 * (t / 9) ** 2)) + ph * tan * .55 * (t / 9) ** 2.2 for t in range(10)], .0019, "p_nham", (.52, .49, .45), 8, lambda t: 1 - .35 * t)
p = ban
for _ in range(60):  # tàn rơi trên gấm và mặt kệ
    g, r = random.uniform(0, math.tau), random.uniform(.062, .15)
    q = V((BX + r * math.cos(g) * .7, r * math.sin(g), .0042 if abs(r * math.sin(g)) < .145 and r * math.cos(g) * .7 < .1 else .0012))
    h = V((math.cos(g * 3), math.sin(g * 3), 0))
    dai = random.uniform(.0015, .007)
    if q.x < D - .02:
        ong([q - h * dai / 2, q + h * dai / 2], .0011, "p_nham", (.66, .63, .58), 5)

# ==================== Đèn thờ quả nhót ====================
CAY = cong([(.030, 0), (.036, 0), (.037, .004), (.032, .009), (.022, .013), (.012, .022), (.008, .034), (.010, .040), (.016, .046), (.010, .052), (.0065, .062), (.0062, .092), (.010, .098), (.013, .102), (.008, .107), (.0065, .114), (.012, .124), (.020, .130), (.021, .134), (.012, .136), (.0095, .140)], 4)
BONG = cong([(.0085, .138), (.0125, .146), (.0155, .158), (.0145, .172), (.0095, .188), (.0045, .200), (.0012, .209), (.0001, .212)], 5)
for s in (-1, 1):
    c = V((.215, s * .176, .0))
    xoay(c, CAY, "p_vang", 40, VANG)
    for k in range(8):  # cánh sen đỡ bóng
        g = math.tau * k / 8
        r = V((math.cos(g), math.sin(g), 0))
        t_ = V((-math.sin(g), math.cos(g), 0))
        mat_luoi(p, lambda a, b: (c + r * (.010 + .017 * b - .006 * b * b) + t_ * (a - .5) * .017 * math.sin(math.pi * min(.999, b * .8 + .2)) + Z * (.128 + .024 * b ** 1.6), (*[x * (.7 + .4 * b) for x in VANG], 0), (a, b)), day(4), day(6), "p_vang", r)
    xoay(c, BONG, "p_den_tho", 28, (1, 1, 1))
    ong([c + V(q) for q in ((-.03, 0, .003), (-.09, s * .012, .002), (-.15, s * .03, .003), (-.195, s * .05, .004), (-.203, s * .052, -.02))], .0016, "nhua", (.78, .76, .70), 6)

# ==================== Lọ hoa cúc ====================
LO = V((.165, -.292, 0))
xoay(LO, cong([(.022, 0), (.030, 0), (.031, .003), (.029, .008), (.036, .024), (.044, .050), (.043, .074), (.030, .100), (.0175, .122), (.0145, .140), (.0165, .156), (.024, .168), (.026, .171)], 5), "p_su_ve", 72, anh=(1010, 250, .5))
xoay(LO, cong([(.026, .171), (.024, .1715), (.0155, .157), (.013, .140)], 4), "su", 48, (.80, .82, .80))


def bong_cuc(b, truc, r, no=1.0):
    """Cúc đại đoá: chín lớp cánh lòng máng, trong khum vào, ngoài xoè cong xuống."""
    n1 = truc.orthogonal().normalized()
    n2 = truc.cross(n1)
    for lop in range(9):
        k = lop / 8  # 0 ngoài cùng, 1 giữa nhuỵ
        nc = int(21 - 11 * k)
        ngua = (-.22 + 1.62 * k) + (1 - no) * .9
        dai = r * (1 - .52 * k)
        rong = r * (.20 - .05 * k)
        for i in range(nc):
            g = math.tau * (i + .5 * (lop % 2)) / nc + random.gauss(0, .05)
            ra = n1 * math.cos(g) + n2 * math.sin(g)
            ng = truc.cross(ra)
            a0, dd = ngua + random.gauss(0, .07), dai * random.uniform(.9, 1.06)
            xoan, tuoi = random.gauss(0, .12), random.uniform(.90, 1.06)

            def ham(s, t):
                goc_ = a0 + (.75 * k - .28) * t * t
                q = b + truc * (r * .10 * k) + ra * (r * .05 + dd * t * math.cos(goc_)) + truc * dd * t * math.sin(goc_)
                w = rong * math.sin(math.pi * (.10 + .80 * t)) ** .6 * (1 - .25 * t)
                q += (ng + truc * xoan * t) * (s - .5) * w + truc * w * .55 * (4 * (s - .5) ** 2) * math.cos(goc_)
                m = (.55 + .50 * t) * tuoi
                return q, (min(1, .97 * m), min(1, (.60 + .20 * t - .10 * k) * m), .05 + .08 * t * (1 - k), 0), (s, t)
            mat_luoi(p, ham, day(2), day(5), "la", truc)
    xoay(b - truc * r * .12, [(.0012, 0), (r * .16, r * .02), (r * .20, r * .10), (r * .08, r * .14)], "la", 10, (.20, .32, .10), ngua=Z.rotation_difference(truc).to_matrix())


def la_cuc(a, h, dai):
    """Lá cúc xẻ thuỳ, gân giữa, hơi rủ."""
    h = V(h).normalized()
    ng = h.cross(Z).normalized()
    len_ = ng.cross(h)
    lech = random.uniform(0, 9)

    def ham(s, t):
        w = dai * .30 * math.sin(math.pi * (.06 + .90 * t)) ** .7 * (.72 + .28 * abs(math.cos(t * math.pi * 3.2 + .3)))
        x = (s - .5) * 2
        q = a + h * dai * t + ng * w * x + len_ * (dai * (-.45 * t * t) + w * .35 * abs(x) + .002 * nhieu((s * 4, t * 4, lech), 1))
        c = (.75 + .35 * abs(x)) * (1 + .2 * nhieu((s * 3, t * 3, lech), 1))
        return q, (.16 * c, .30 * c, .10 * c, 0), (s, t)
    mat_luoi(p, ham, day(6), day(16), "la", len_)


HOA = [((.000, .000), .335, .042, 1), ((.052, -.030), .300, .038, 1), ((.030, .056), .285, .038, 1), ((-.052, -.036), .325, .036, .95), ((-.030, .050), .345, .035, .9),
       ((.070, .022), .245, .034, 1), ((.010, -.066), .262, .034, 1), ((-.010, .012), .395, .022, .35), ((.034, -.012), .378, .019, .2)]
for (x, y), z, r, no in HOA:
    b = LO + V((x, y, z))
    a = LO + V((x * .08, y * .08, .150))
    giua = a.lerp(b, .55) + V((x, y, 0)) * -.18 + Z * .012
    ds = [a.lerp(giua, t / 6).lerp(giua.lerp(b, t / 6), t / 6) for t in range(7)]
    ong(ds, .0021, "la", (.22, .36, .13), 7)
    truc = ((ds[-1] - ds[-2]).normalized() + V((x * 5 + .28, y * 4, .1))).normalized()
    bong_cuc(b, truc, r, no)
    for k in (2, 3, 4):
        g = random.uniform(0, math.tau)
        la_cuc(ds[k], (math.cos(g), math.sin(g), .35), random.uniform(.040, .062))
for x, y in ((.27, -.235), (.315, -.29), (.25, -.33)):  # cánh rụng
    g = random.uniform(0, 6)
    h, ng = V((math.cos(g), math.sin(g), 0)), V((-math.sin(g), math.cos(g), 0))
    mat_luoi(p, lambda s, t: (V((x, y, .0014)) + h * .026 * t + ng * (s - .5) * .008 * math.sin(math.pi * (.12 + .76 * t)) + Z * (.004 * (2 * t - 1) ** 2 + .003 * (2 * s - 1) ** 2), (.86, .60, .10, 0), (s, t)), day(4), day(8), "la", Z)

# ==================== Đĩa bồng, chuối, quýt ====================
DIA = V((.205, .286, 0))
xoay(DIA, cong([(.030, 0), (.040, 0), (.041, .004), (.034, .012), (.024, .024), (.022, .034), (.034, .042), (.060, .050), (.082, .060), (.090, .068)], 5), "p_su_ve", 84, anh=(1012, 640, 1))
xoay(DIA, cong([(.090, .068), (.0885, .0695), (.080, .0635), (.058, .0545), (.030, .049), (.0005, .048)], 4), "su", 72, (.86, .88, .85))


def chuoi(a, mat, goc, dai, r):
    """Một quả chuối năm cạnh, cong lên, cuống dính nải."""
    h0 = V((math.cos(goc), math.sin(goc), 0))
    ds = []
    for k in range(17):
        t = k / 16
        ds.append(a + h0 * dai * (math.sin(t * 1.25) / 1.25) + Z * (mat + dai * .40 * t * t))

    def bk(t):
        return (.36 + .64 * min(1, max(0, (t - .08) / .16)) ** .7) * (1 if t < .82 else max(.16, 1 - ((t - .82) / .18) ** 1.8 * .86))

    def sac(t):
        m = 1 + .10 * nhieu((t * 6, goc * 3, mat * 40), 1)
        if t > .965:
            return (.12, .09, .05)
        x = min(1, max(0, (t - .05) / .25))
        return ((.40 + .46 * x) * m, (.50 + .15 * x) * m, .10 * m)
    tr = h0.cross(Z)
    khung = [(q, tr, (ds[min(k + 1, 16)] - ds[max(0, k - 1)]).normalized().cross(tr)) for k, q in enumerate(ds)]

    def ham(u, k):
        q, a_, b_ = khung[int(k)]
        g = math.tau * u
        rr = r * bk(k / 16) * (1 + .055 * math.cos(5 * g))
        return q + (a_ * math.cos(g) + b_ * math.sin(g)) * rr, (*[min(1, c) for c in sac(k / 16)], 0), (u, k / 16)
    mat_luoi(p, ham, day(20), list(range(17)), "p_chuoi", khung[4][1])
    f = V(ds[16])
    ong([f - V((0, 0, .001)), f + h0 * .003 + Z * .004], r * .17, "p_chuoi", (.09, .07, .05), 8)


for tang, (n, cao_, dai) in enumerate(((6, .070, .118), (5, .086, .108))):  # nải chuối ôm lấy đĩa, ngửa ra phía người cúng
    for i in range(n):
        g = (i - (n - 1) / 2) * .36 + random.gauss(0, .02)
        goc_nai = DIA + V((-.052 + .008 * tang, 0, cao_))
        chuoi(goc_nai + V((.012 * math.cos(g), .034 * math.sin(g), 0)), 0, g, dai * random.uniform(.94, 1.05), .0145)
ong([DIA + V((-.066, 0, .064)), DIA + V((-.056, 0, .080)), DIA + V((-.052, 0, .104)), DIA + V((-.056, 0, .118))], .013, "p_chuoi", (.36, .44, .12), 12, lambda t: 1.15 - .5 * t)


def quyt(c, r, la=True, ng=(0, 0, 1)):
    """Quả quýt dẹt, núm lõm, cuống sao và đôi lá."""
    lech = random.uniform(0, 30)
    xoay_ = Z.rotation_difference(V(ng).normalized()).to_matrix()
    c = V(c)

    def ham(u, v):
        g, e = u * math.tau, (v - .5) * math.pi
        ce, se = math.cos(e), math.sin(e)
        rr = r * (1 + .018 * nhieu((ce * math.cos(g) * 2, ce * math.sin(g) * 2, se * 2), 1, lech) + .010 * math.cos(9 * g) * abs(se) ** 3)
        lom = 1 - .22 * math.exp(-((1 - se) / .035) ** 2) - .10 * math.exp(-((1 + se) / .04) ** 2)
        q = V((rr * ce * math.cos(g), rr * ce * math.sin(g), rr * se * .82 * lom))
        x = .5 + .5 * nhieu((ce * math.cos(g), ce * math.sin(g), se), 1.4, lech)
        xanh = max(0, se - .80) * 2.2
        m = (.93 - .18 * xanh, (.36 + .13 * x) + .06 * xanh, .035)
        return c + xoay_ @ q, (*m, 0), (u * 3, v * 1.5)
    mat_luoi(p, ham, day(40), [.004 + .992 * i / 26 for i in range(27)], "p_cam", X if ham(.0, .5)[0].x > c.x else -X)
    dinh = c + xoay_ @ V((0, 0, r * .66))
    tr = xoay_ @ Z
    for k in range(5):
        g = math.tau * k / 5
        h = xoay_ @ V((math.cos(g), math.sin(g), .12))
        w = tr.cross(h)
        mat_luoi(p, lambda s, t: (dinh + h * r * .20 * t + w * (s - .5) * r * .13 * (1 - t) + tr * .001, (.20, .30, .09, 0), (s, t)), day(2), day(3), "la", tr)
    cuong = dinh + tr * r * .30 + xoay_ @ V((r * .10, 0, 0))
    ong([dinh, dinh.lerp(cuong, .5) + tr * .001, cuong], .0013, "la", (.26, .27, .12), 7)
    if la:
        for k in range(2):
            g = random.uniform(0, math.tau)
            h = (xoay_ @ V((math.cos(g), math.sin(g), .35))).normalized()
            w, lg = tr.cross(h).normalized(), random.uniform(.030, .040)
            mat_luoi(p, lambda s, t: (cuong.lerp(dinh, .4) + h * lg * t + w * (s - .5) * lg * .44 * math.sin(math.pi * (.03 + .94 * t)) + tr * lg * (.10 * abs(2 * s - 1) - .35 * t * t), (.10 + .05 * abs(2 * s - 1), .24, .07, 0), (s, t)), day(6), day(12), "p_la_bong", tr)


for c, r, la, ng in (((.040, -.046, .110), .0290, 1, (.4, -.4, 1)), ((.034, .046, .112), .0295, 0, (.5, .5, 1)), ((-.018, .002, .125), .0290, 1, (-.2, 0, 1)), ((.050, .000, .128), .0280, 0, (.8, .1, 1)), ((.014, .004, .160), .0300, 1, (.25, -.1, 1))):
    quyt(DIA + V(c), r, la, ng)

# ==================== Kỷ ba chén nước, nậm rượu, ống hương, hộp diêm, bật lửa ====================
hop((.334, 0, .013), (.050, .148, .006), "p_son_do", SON, .002)
for y in (-.066, .066):
    hop((.334, y, .005), (.040, .010, .010), "p_son_do", SON, .002)
for y in (-.047, 0, .047):
    c = V((.334, y, .016))
    xoay(c, cong([(.009, 0), (.011, 0), (.0115, .003), (.015, .009), (.0185, .018), (.0192, .026)], 5), "p_su_ve", 40, anh=(1010, 846, .25))
    xoay(c, cong([(.0192, .026), (.0183, .0262), (.0172, .018), (.013, .008), (.0005, .005)], 4), "su", 40, (.88, .90, .87))
    mat_luoi(p, lambda r, u: (c + V((.0180 * r * math.cos(u * math.tau), .0180 * r * math.sin(u * math.tau), .0215)), (1, 1, 1, 0), (r, u)), [0, 1], day(28), "p_nuoc", Z)
NAM = V((.085, -.186, 0))
xoay(NAM, cong([(.020, 0), (.026, 0), (.028, .004), (.036, .022), (.037, .040), (.026, .062), (.0145, .076), (.0165, .090), (.0165, .100), (.0105, .114), (.0072, .134), (.0088, .144), (.0095, .147)], 5), "p_su_ve", 60, anh=(1010, 170, .5))
xoay(NAM, cong([(.0070, .144), (.0072, .152), (.0100, .157), (.0085, .164), (.0001, .167)], 4), "p_son_do", 24, SON)
ONG = V((.088, .184, 0))
xoay(ONG, cong([(.022, 0), (.0275, 0), (.028, .003), (.0265, .008), (.0262, .060), (.0265, .112), (.028, .117), (.0285, .120)], 5), "p_su_ve", 60, anh=(640, 2, .5))
xoay(ONG, cong([(.0285, .120), (.0268, .1205), (.0245, .115), (.024, .060)], 3), "su", 40, (.84, .86, .83))
for i in range(38):  # bó hương mới
    r, g = .020 * math.sqrt((i + .5) / 38), i * 2.4
    x, y = r * math.cos(g), r * math.sin(g)
    a = ONG + V((x * .7, y * .7, .012))
    b = ONG + V((x * 1.5 - .006, y * 1.5 + .004, .285 + random.uniform(-.006, .006)))
    ong([a, a.lerp(b, .36)], .0011, "nhua", (.72, .06, .12), 6)
    ong([a.lerp(b, .36), b], .0020, "p_nham", (.46 + random.uniform(-.05, .05), .27, .13), 7)
p.van((.322, -.158, .0078), .052, .036, .0125, (.25, 1, 0), Z, "p_nham", (.72, .16, .10), venh=0, bo=.0006, doan=5)  # hộp diêm
p.van((.322, -.158, .0142), .040, .026, .0004, (.25, 1, 0), Z, "p_nham", (.86, .70, .22), venh=0, bo=.0001, doan=5)
p.van((.322, -.158, .0078), .0525, .004, .0126, (.25, 1, 0), Z, "p_nham", (.72, .16, .10), venh=0, bo=.0002, doan=5)
for i, (x, y, g) in enumerate(((.300, -.120, .5), (.338, -.112, -.9))):  # que diêm đã quẹt
    h = V((math.sin(g), math.cos(g), 0))
    ong([V((x, y, .002)), V((x, y, .002)) + h * .030, V((x, y, .0026)) + h * .040], .0010, "p_nham", lambda t: (.80, .66, .44) if t < .6 else (.08, .06, .06), 5)
BL = V((.325, .166, .0062))  # bật lửa ga
p.van(BL, .060, .022, .0110, (-.35, 1, 0), Z, "p_nhua_trong", (.10, .42, .80), venh=0, bo=.004, doan=.01)
h = V((-.35, 1, 0)).normalized()
p.van(BL + h * .036, .013, .021, .0105, h, Z, "p_inox", (.8, .8, .8), venh=0, bo=.002, doan=5)
ong([BL + h * .044 - h.cross(Z) * .005 + Z * .001, BL + h * .044 + h.cross(Z) * .004 + Z * .001], .0042, "p_inox", (.5, .5, .5), 16)
p.van(BL + h * .040 + h.cross(Z) * .008, .007, .006, .010, h, Z, "nhua", (.75, .10, .08), venh=0, bo=.001, doan=5)

# ==================== Vết ám khói trên tường ====================
mat_luoi(p, lambda s, t: (V((.012, (s - .5) * .62, .50 + 1.0 * t)), (1, 1, 1, 0), (s, t)), [0, 1], [0, 1], "p_am_khoi", X)

vat = p.tao()
print("TAM_GIAC ban tho", sum(len(f.vertices) - 2 for f in vat.data.polygons))
xuat("ban_tho", [vat, khung.tao(), chan.tao()])
