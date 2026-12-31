"""Nền sân tuyết có dấu chân và vệt kéo bao, cây thông phủ tuyết, hàng rào."""
import math
import random
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from mathutils import Vector, noise
from dung_chung import Gom, lam_moi, vat_lieu, xem_thu, xuat

lam_moi(12)
TUYET = vat_lieu("tuyet", "#DCE6F0")
TUYET_NEN = vat_lieu("tuyet_nen", "#B9C9D9")
VO = vat_lieu("vo_cay", "#2A211C")
LA = [vat_lieu("la_1", "#1D3330"), vat_lieu("la_2", "#172A2A")]
GO = [vat_lieu("go_1", "#4A3527"), vat_lieu("go_2", "#3F2D22")]

# Toạ độ Blender; trong Godot: x giữ nguyên, z = -y. Khớp vị trí đặt trong canh/san_tuyet.tscn
NHA = Vector((-3.2, 10.5))
LAO = Vector((2.3, 4.6))
DUONG = [Vector((-3.2, -4.6)), Vector((-1.5, -.9)), Vector((.9, 2.0)), LAO]  # từ chỗ người xem tới chân lão


def diem_duong(t):
    t *= len(DUONG) - 1
    i = min(int(t), len(DUONG) - 2)
    f = t - i
    p = [DUONG[max(i - 1, 0)], DUONG[i], DUONG[i + 1], DUONG[min(i + 2, len(DUONG) - 1)]]
    return .5 * (2 * p[1] + (p[2] - p[0]) * f + (2 * p[0] - 5 * p[1] + 4 * p[2] - p[3]) * f * f
                 + (3 * p[1] - p[0] - 3 * p[2] + p[3]) * f ** 3)


BUOC = []
SO_BUOC = 19
for i in range(SO_BUOC):
    t = i / (SO_BUOC - 1)
    p, h = diem_duong(t), (diem_duong(min(t + .01, 1)) - diem_duong(max(t - .01, 0))).normalized()
    ngang = Vector((-h.y, h.x))
    BUOC.append((p + ngang * (.17 if i % 2 else -.17), h))
VET = [diem_duong(i / 120) + Vector((.42, -.3)) for i in range(118)]


def cao(x, y):
    p = Vector((x, y))
    z = noise.noise(Vector((x * .16, y * .16, 0))) * .3 + noise.noise(Vector((x * .7, y * .7, 5))) * .05
    z += .11 * max(0, p.length - 16) ** 1.15 * (.6 + .4 * noise.noise(Vector((x * .06, y * .06, 9))))
    # San phẳng quanh nhà và chỗ lão đứng, đắp tuyết sát tường
    q = Vector((max(abs(x - NHA.x) - 3.2, 0), max(abs(y - NHA.y + .8) - 3.4, 0))).length
    z *= min(1, q / 2.5) if q > 0 else 0
    z *= min(1, (p - LAO).length / 1.6)
    # Vệt kéo bao lệch một bên, dấu chân ở bên kia
    if min((p - v).length_squared for v in (DUONG)) < 60:
        gan = min((p - v).length for v in VET)
        lech = gan / .3
        z += -.15 * math.exp(-lech ** 4) + .06 * math.exp(-((gan - .42) / .11) ** 2)
        for b, h in BUOC:
            d = p - b
            doc, ngang = d.dot(h) / .2, d.dot(Vector((-h.y, h.x))) / .11
            z -= .12 * math.exp(-(doc * doc + ngang * ngang) ** 2)
    return z


def truc(dau, a, b, cuoi):
    ds, v = [], a
    while v <= b:
        ds.append(v)
        v += .13
    buoc, v = .3, b
    while v < cuoi:
        v += buoc
        ds.append(v)
        buoc *= 1.12
    buoc, v = .3, a
    while v > dau:
        v -= buoc
        ds.insert(0, v)
        buoc *= 1.12
    return ds


nen = Gom("nen_tuyet")
xs, ys = truc(-42, -4, 9, 42), truc(-20, -5, 15, 48)
w = len(ys)
dinh = [(x, y, cao(x, y)) for x in xs for y in ys]
mat = [(i * w + k, (i + 1) * w + k, (i + 1) * w + k + 1, i * w + k + 1) for i in range(len(xs) - 1) for k in range(w - 1)]
nen.them(dinh, mat, TUYET_NEN)
vat_nen = nen.tao(sua_huong=False)
for p in vat_nen.data.polygons:
    p.use_smooth = True
xuat("nen_tuyet", [vat_nen])


def thong(ten, cao_cay, tang, rong):
    g = Gom(ten)
    g.ong([(0, 0, -.6), (.03, 0, cao_cay * .5), (0, 0, cao_cay * .95)], [.17, .11, .03], VO, n=7, lech=.08)
    n = 14
    for t in range(tang):
        f = t / (tang - 1)
        z, r = cao_cay * (.13 + .72 * f), rong * (1 - .82 * f)
        h, pha, nx, ny = cao_cay * .30 * (1 - .35 * f), random.random(), random.uniform(-.06, .06), random.uniform(-.06, .06)
        tia = [random.uniform(.82, 1.12) for _ in range(n)]

        def vong(ti_le, dz, nho=1.0):
            ds = []
            for k in range(n):
                a = math.tau * (k + pha) / n
                gai = 1 if k % 2 else .68
                rr = r * ti_le * tia[k] * (gai if ti_le > .5 else 1) * nho
                ds.append(Vector((nx + rr * math.cos(a), ny + rr * math.sin(a), z + dz - (.13 * r * tia[k] if k % 2 and ti_le > .9 else 0))))
            return ds
        g.vong([vong(.25, h * .12), vong(1, 0), vong(.52, h * .42), vong(.05, h)], random.choice(LA))
        phu = random.uniform(.55, .74)  # tuyết đọng, chừa lộ mũi lá
        g.vong([vong(phu, h * .30 * (1 - phu) + h * .07, .97), vong(phu, h * .30 * (1 - phu) + h * .15, .97), vong(.45, h * .56), vong(.06, h * 1.08)], TUYET)
    return g.tao()


cay = [thong("thong_1", 7.5, 7, 1.9), thong("thong_2", 6.0, 6, 1.75), thong("thong_3", 9.0, 8, 2.0)]
for c in cay:
    xuat(c.name, [c])

rao = Gom("hang_rao")  # một đoạn dài 2 m theo trục X
for x in (-1, 1):
    rao.ong([(x, 0, -.4), (x + random.uniform(-.05, .05), random.uniform(-.05, .05), 1.12)], .065, GO[0], n=7, lech=.08)
    rao.cau((x, 0, 1.14), (.1, .1, .06), TUYET, n=7, tang=4, lech=.1)
for z, lech in ((.45, .05), (.86, -.04)):
    rao.hop((0, -.05, z), (2.1, .05, .12), GO[1], (0, lech, 0), .012)
    rao.hop((0, -.05, z + .08), (1.9, .08, .05), TUYET, (0, lech, 0), .015)
hr = rao.tao()
xuat("hang_rao", [hr])

vat_nen.hide_render = True
for i, v in enumerate(cay + [hr]):
    v.location.x = (i - 1.5) * 4.2
xem_thu("cay_rao", (0, 0, 4), 22)
