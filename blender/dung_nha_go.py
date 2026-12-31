"""Nhà gỗ 6 x 5 m, mái dốc phủ tuyết, hiên trước, ống khói đá."""
import math
import random
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from dung_chung import Gom, lam_moi, vat_lieu, xem_thu, xuat

lam_moi()
GO = [vat_lieu("go_1", "#4A3527"), vat_lieu("go_2", "#3F2D22"), vat_lieu("go_3", "#553D2C")]
GO_TOI = vat_lieu("go_toi", "#2A211C")
TUYET = vat_lieu("tuyet", "#DCE6F0")
DA = [vat_lieu("da_1", "#4B5059"), vat_lieu("da_2", "#3B4048")]
BANG = vat_lieu("bang", "#A9C6DC", nham=.15)
KINH = vat_lieu("kinh_sang", "#FFB347", phat_sang=1.15)
SAT = vat_lieu("sat", "#1E2024", nham=.6, kim_loai=.6)

RONG, SAU, CAO, NOC, SAN = 3.0, 2.5, 2.75, 5.3, .3
nha, kinh = Gom("nha_go"), Gom("kinh_cua_so")
go = lambda: random.choice(GO)


def than_go(truc, co_dinh, dau, cuoi, z):
    r = .135
    p = [(dau, co_dinh, z), (cuoi, co_dinh, z)] if truc == "x" else [(co_dinh, dau, z), (co_dinh, cuoi, z)]
    nha.ong(p, [r * random.uniform(.96, 1.05), r * random.uniform(.96, 1.05)], go(), n=8)


def tuong(truc, co_dinh, nua, lo):
    z = SAN + .1
    while z < CAO + .05:
        dau, doan = -nua - .28, []
        for a, b, duoi, tren in sorted(lo):
            if duoi - .05 < z < tren + .05:
                doan.append((dau, a))
                dau = b
        doan.append((dau, nua + .28))
        for a, b in doan:
            than_go(truc, co_dinh, a, b, z)
        z += .235


CUA_SO = [(-2.3, -1.15, 1.15, 2.2), (1.15, 2.3, 1.15, 2.2)]
tuong("x", -SAU, RONG, CUA_SO + [(-.5, .5, 0, 2.42)])
tuong("x", SAU, RONG, [])
CUA_BEN = [(-.6, .6, 1.15, 2.2)]
tuong("y", -RONG, SAU, CUA_BEN)
tuong("y", RONG, SAU, CUA_BEN)

# Đầu hồi
for y in (-SAU, SAU):
    z = CAO + .1
    while z < NOC - .25:
        nua = RONG * (1 - (z - CAO) / (NOC - CAO)) + .05
        than_go("x", y, -nua, nua, z)
        z += .235

# Vách kín sau đầu hồi và sàn trong nhà, để ánh đèn không lọt qua khe
for y in (-SAU + .06, SAU - .06):
    nha.vong([[(-RONG, y + e, CAO - .1), (RONG, y + e, CAO - .1), (0, y + e, NOC + .1)] for e in (-.02, .02)], GO_TOI)
nha.hop((0, 0, .2), (2 * RONG, 2 * SAU, .1), GO_TOI)

# Móng đá
for y in (-SAU, SAU):
    for i in range(12):
        nha.hop((-RONG + .25 + i * .5, y, .12), (.52, .42, .42), random.choice(DA), lech=.04)
for x in (-RONG, RONG):
    for i in range(10):
        nha.hop((x, -SAU + .25 + i * .5, .12), (.42, .52, .42), random.choice(DA), lech=.04)


def cua_so(tam, truc):
    """Khung, song cửa và tấm kính sáng; truc là hướng chạy của tường."""
    x, y, z = tam
    xoay = (0, 0, 0) if truc == "x" else (0, 0, math.pi / 2)
    ngoai = math.copysign(1, y if truc == "x" else x)
    dat = lambda ngang, ra, cao: ((x + ngang, y + ra * ngoai, z + cao) if truc == "x" else (x + ra * ngoai, y + ngang, z + cao))
    w, h = 1.15, 1.05
    for s in (-1, 1):
        nha.hop(dat(s * w / 2, .05, 0), (.12, .32, h + .2), GO_TOI, xoay, .01)
        nha.hop(dat(0, .05, s * h / 2), (w + .3, .32, .12), GO_TOI, xoay, .01)
    nha.hop(dat(0, .04, 0), (.06, .08, h), GO_TOI, xoay)
    nha.hop(dat(0, .04, .05), (w, .08, .06), GO_TOI, xoay)
    nha.hop(dat(0, .2, -h / 2 + .1), (w + .2, .22, .1), TUYET, xoay, .025)
    kinh.hop(dat(0, -.02, 0), (w, .02, h), KINH, xoay)


for x in (-1.725, 1.725):
    cua_so((x, -SAU, 1.675), "x")
for x in (-RONG, RONG):
    cua_so((x, 0, 1.675), "y")

# Cửa chính 2,1 x 1 m
for i in range(5):
    nha.hop((-.4 + i * .2, -SAU, SAN + 1.05), (.19, .08, 2.1), go(), lech=.008)
for z in (.75, 1.95):
    nha.hop((0, -SAU - .06, z), (.94, .05, .13), GO_TOI)
for x in (-.55, .55):
    nha.hop((x, -SAU - .03, SAN + 1.08), (.13, .34, 2.2), GO_TOI, lech=.01)
nha.hop((0, -SAU - .03, SAN + 2.17), (1.25, .34, .14), GO_TOI, lech=.01)
nha.cau((.36, -SAU - .1, 1.3), (.04, .04, .04), SAT, n=6, tang=4)

# Mái chính
GOC_MAI = math.atan2(NOC - CAO, RONG)
DAI = (RONG + .65) / math.cos(GOC_MAI)
for s in (-1, 1):
    ngang, cao = s * (RONG + .65) / 2, NOC - (RONG + .65) / 2 * math.tan(GOC_MAI)
    nha.hop((ngang, -.15, cao + .1), (DAI, 2 * SAU + 1.5, .1), GO_TOI, (0, s * GOC_MAI, 0))
    # Lớp tuyết gồ ghề
    nx, ny, d, m = 9, 12, [], []
    for i in range(nx + 1):
        for k in range(ny + 1):
            t, u = i / nx, k / ny
            mep = min(1, 5 * min(t if t > .5 else 1, 1 - t, u, 1 - u))
            day = (.09 + .2 * mep + .05 * t) * random.uniform(.88, 1.12)
            hx = s * t * (RONG + .72)
            d.append((hx, -.15 + (u - .5) * (2 * SAU + 1.6) + random.uniform(-.03, .03),
                      NOC + .14 - abs(hx) * math.tan(GOC_MAI) + day))
    so = len(d)
    d += [(p[0], p[1], NOC + .12 - abs(p[0]) * math.tan(GOC_MAI)) for p in d]
    w = ny + 1
    for i in range(nx):
        for k in range(ny):
            a = i * w + k
            m += [(a, a + 1, a + w + 1, a + w), (so + a, so + a + w, so + a + w + 1, so + a + 1)]
    vien = [k for k in range(w)] + [i * w + ny for i in range(1, nx + 1)] \
        + [nx * w + k for k in range(ny - 1, -1, -1)] + [i * w for i in range(nx - 1, 0, -1)]
    m += [(a, b, so + b, so + a) for a, b in zip(vien, vien[1:] + vien[:1])]
    nha.them(d, m, TUYET)
    # Băng nhọn dưới mép mái
    for _ in range(22):
        y, x = random.uniform(-SAU - .8, SAU + .5), s * (RONG + .63)
        z, dai = NOC - (RONG + .6) * math.tan(GOC_MAI) + .1, random.uniform(.12, .5)
        nha.ong([(x, y, z), (x, y, z - dai)], [.035, .004], BANG, n=5)
# Ván viền đầu hồi
for s in (-1, 1):
    nha.hop((s * (RONG + .65) / 2, -SAU - .88, NOC - (RONG + .65) / 2 * math.tan(GOC_MAI) + .06),
            (DAI, .07, .24), GO[2], (0, s * GOC_MAI, 0))

# Hiên
for i in range(9):
    nha.hop((0, -SAU - .28 - i * .2, .2), (4.6, .185, .1), go(), lech=.01)
nha.hop((0, -SAU - 2.15, .1), (1.6, .4, .16), GO_TOI, lech=.02)
nha.hop((0, -SAU - 2.0, .28), (4.5, .3, .07), TUYET, lech=.03)
for x in (-2.15, 2.15):
    nha.ong([(x, -SAU - 1.85, .1), (x, -SAU - 1.85, 2.62)], .08, GO[1], n=7, lech=.05)
    nha.hop((x * .87, -SAU - 1.85, 2.4), (.62, .07, .08), GO_TOI, (0, math.copysign(.75, x), 0))
    nha.ong([(x, -SAU - 1.85, 1.1), (x, -SAU - .1, 1.1)], .05, GO[1], n=6)
    for k in range(5):
        nha.ong([(x, -SAU - .4 - k * .32, .2), (x, -SAU - .4 - k * .32, 1.1)], .03, GO[2], n=5)
nha.ong([(-2.35, -SAU - 1.85, 2.62), (2.35, -SAU - 1.85, 2.62)], .08, GO[1], n=7)
nghieng = math.radians(13)
nha.hop((0, -SAU - .98, 2.83), (5.0, 2.25, .08), GO_TOI, (nghieng, 0, 0))
nha.hop((0, -SAU - 1.0, 2.98), (5.05, 2.3, .2), TUYET, (nghieng, 0, 0), .045)
for _ in range(20):
    x, dai = random.uniform(-2.4, 2.4), random.uniform(.08, .36)
    nha.ong([(x, -SAU - 2.05, 2.6), (x, -SAU - 2.05, 2.6 - dai)], [.03, .004], BANG, n=5)

# Đèn bão treo ở hiên
DX, DY, DZ = .95, -SAU - 1.6, 2.08
nha.ong([(DX, DY, DZ + .16), (DX, DY, 2.75)], .01, SAT, n=4)
nha.ong([(DX, DY, DZ + .12), (DX, DY, DZ + .2)], [.1, .03], SAT, n=8)
nha.ong([(DX, DY, DZ - .16), (DX, DY, DZ - .11)], [.1, .1], SAT, n=8)
kinh.ong([(DX, DY, DZ - .11), (DX, DY, DZ + .12)], [.07, .07], KINH, n=8)
for a in range(4):
    x, y = DX + .085 * math.cos(a * math.pi / 2), DY + .085 * math.sin(a * math.pi / 2)
    nha.ong([(x, y, DZ - .12), (x, y, DZ + .13)], .008, SAT, n=4)

# Ống khói đá
for t in range(13):
    for a, b in ((-1, -1), (1, -1), (-1, 1), (1, 1)):
        nha.hop((1.75 + a * .19, 1.0 + b * .19, 2.7 + t * .24), (.4, .4, .25), random.choice(DA), lech=.03)
nha.hop((1.75, 1.0, 5.86), (1.0, 1.0, .14), DA[1], lech=.03)
nha.hop((1.75, 1.0, 5.99), (.95, .95, .16), TUYET, lech=.05)

# Đống củi bên hông
for t in range(4):
    for i in range(9 - t):
        y = -1.9 + i * .23 + t * .115
        nha.ong([(RONG + .3, y, .13 + t * .2), (RONG + .95, y + random.uniform(-.03, .03), .13 + t * .2)],
                random.uniform(.09, .115), go(), n=7)
nha.hop((RONG + .62, -.98, 1.0), (.75, 1.6, .14), TUYET, lech=.05)

vat = [nha.tao(), kinh.tao()]
xuat("nha_go", vat)
xem_thu("nha_go", (0, 0, 2.6), 15)
