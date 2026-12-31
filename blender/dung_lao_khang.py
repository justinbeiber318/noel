"""Lão Khang bản tượng đứng yên cho mốc 1.0. Chưa có xương; bản có xương sẽ dùng thân Quaternius."""
import math
import random
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from mathutils import Vector
from dung_chung import Gom, lam_moi, vat_lieu, xem_thu, xuat

lam_moi(1224)
DO = vat_lieu("ao_do", "#8E1B1B")
DO_TOI = vat_lieu("ao_do_toi", "#5E1414")
CHAY = vat_lieu("vai_chay", "#1A1413")
LONG = vat_lieu("long_ban", "#77736B")
GO = vat_lieu("go_mat_na", "#A87B4E", nham=.75)
GO_DAM = vat_lieu("go_mat_na_dam", "#6B4628", nham=.8)
DEN = vat_lieu("den_ham", "#050404", nham=1)
BAO = [vat_lieu("bao_1", "#4A3D2E"), vat_lieu("bao_2", "#3A3025")]
DA = vat_lieu("da_thuoc", "#1C1613", nham=.7)
DONG = vat_lieu("dong", "#A5782F", nham=.4, kim_loai=.8)

N = 20
than, mat_na, bao, chuong = Gom("than"), Gom("mat_na"), Gom("bao_tai"), Gom("chuong")


def vong_ao(z, cy, rx, ry, nep, rach=0.0):
    ds = []
    for k in range(N):
        a = math.tau * k / N
        s = 1 + (nep if k % 2 else -nep) + random.uniform(-.015, .015)
        ds.append(Vector((rx * math.cos(a) * s, cy + ry * math.sin(a) * s, z + (random.uniform(-rach, rach) if rach else 0))))
    return ds


# Áo dài: gấu cháy rách, vai rộng, lưng gù ra trước
than.vong([
    vong_ao(.10, .02, .47, .42, .07, .07), vong_ao(.24, .02, .45, .40, .07, .05), vong_ao(.42, .02, .42, .37, .06, .03),
    vong_ao(.72, .02, .375, .325, .045), vong_ao(1.0, .02, .335, .28, .02), vong_ao(1.12, .03, .345, .285, .015),
    vong_ao(1.35, .04, .40, .32, .02), vong_ao(1.55, .02, .43, .33, .015), vong_ao(1.68, -.03, .37, .29, .01),
    vong_ao(1.78, -.09, .24, .22, .01), vong_ao(1.84, -.13, .15, .15, 0)],
    [CHAY, CHAY, DO_TOI, DO, DO, DO, DO, DO, DO, DO])
# Dải rách ở gấu
for k in range(17):
    a = math.tau * k / 17 + random.uniform(-.1, .1)
    x, y = .45 * math.cos(a), .02 + .4 * math.sin(a)
    than.ong([(x, y, .22), (x * 1.05, y * 1.05, random.uniform(.0, .08))], [.055, .012], CHAY, n=4, dep=.4)
# Ủng
for x in (-.17, .17):
    than.cau((x, -.3, .09), (.11, .2, .1), DA, n=8, tang=5)
# Vạt áo lông và thắt lưng
than.ong([(.0, -.35, .3), (0, -.31, .72), (0, -.27, 1.0), (0, -.30, 1.35), (0, -.32, 1.6)],
         [.06, .06, .055, .06, .065], LONG, n=7, lech=.22, dep=.5)


def vien_long(z, cy, rx, ry, day, n=26):
    for k in range(n):
        a = math.tau * k / n
        than.cau((rx * math.cos(a), cy + ry * math.sin(a), z + random.uniform(-.015, .015)),
                 [day * random.uniform(.85, 1.25) for _ in range(3)], LONG, n=5, tang=3, lech=.15)


vien_long(1.63, -.04, .37, .30, .07, 24)
than.vong([vong_ao(1.0, .02, .36, .305, .01), vong_ao(1.09, .025, .36, .305, .01)], DA)
than.hop((0, -.31, 1.045), (.15, .05, .13), DONG, lech=.004)

# Mũ trùm: nhọn, chóp gãy ra sau
def vong_nghieng(tam, r, nghieng, n=14):
    c, s = math.cos(nghieng), math.sin(nghieng)
    return [Vector(tam) + Vector((r * math.cos(a), r * 1.08 * math.sin(a) * c, r * 1.08 * math.sin(a) * s))
            * random.uniform(.97, 1.03) for a in (math.tau * k / n for k in range(n))]


than.vong([vong_nghieng((0, -.13, 1.70), .20, .1), vong_nghieng((0, -.155, 1.80), .20, .15),
           vong_nghieng((0, -.165, 1.92), .195, .1), vong_nghieng((0, -.14, 2.05), .145, -.15),
           vong_nghieng((-.01, -.08, 2.18), .095, -.4), vong_nghieng((-.03, .02, 2.27), .06, -.9),
           vong_nghieng((-.07, .13, 2.25), .04, -1.7), vong_nghieng((-.10, .20, 2.14), .02, -2.4)], DO)
than.cau((-.105, .21, 2.09), (.055, .055, .055), LONG, n=7, tang=5, lech=.15)
for k in range(18):  # viền lông quanh mặt
    a = math.tau * k / 18
    than.cau((.185 * math.cos(a), -.375 + .03 * abs(math.cos(a)), 1.835 + .185 * math.sin(a)),
             [.05 * random.uniform(.85, 1.2) for _ in range(3)], LONG, n=5, tang=3, lech=.15)

# Tay phải (x âm) buông dài quá gối
than.ong([(-.36, -.02, 1.60), (-.49, -.03, 1.40), (-.54, -.07, 1.12), (-.53, -.16, .86)],
         [.13, .125, .105, .115], DO, n=10, lech=.04)
than.ong([(-.53, -.155, .90), (-.53, -.175, .82)], [.135, .135], LONG, n=10, lech=.12)
than.ong([(-.53, -.17, .84), (-.53, -.19, .72), (-.53, -.2, .66)], [.06, .07, .055], DA, n=7)
for i in range(4):
    x = -.575 + i * .031
    than.ong([(x, -.2, .69), (x - .004, -.225, .58), (x, -.2, .49)], [.017, .015, .006], DA, n=5)
than.ong([(-.49, -.22, .73), (-.465, -.27, .66), (-.47, -.275, .6)], [.018, .015, .006], DA, n=5)
# Tay trái (x dương) co lên giữ miệng bao
than.ong([(.36, -.02, 1.60), (.53, -.05, 1.38), (.55, -.2, 1.24), (.43, -.36, 1.40)],
         [.13, .125, .11, .10], DO, n=10, lech=.04)
than.ong([(.45, -.335, 1.375), (.41, -.38, 1.435)], [.12, .12], LONG, n=10, lech=.12)
than.cau((.385, -.38, 1.50), (.075, .07, .08), DA, n=8, tang=5)
for i in range(4):
    than.ong([(.33, -.40, 1.46 + i * .032), (.375, -.455, 1.465 + i * .032), (.43, -.42, 1.47 + i * .032)], .017, DA, n=5)

# Bao tải vắt qua vai trái, phình to sau lưng
bao.ong([(.37, -.40, 1.42), (.385, -.38, 1.50), (.40, -.27, 1.68), (.42, -.08, 1.80), (.44, .12, 1.74), (.43, .30, 1.52),
         (.40, .42, 1.22), (.37, .44, .94), (.35, .42, .72), (.34, .40, .62)],
        [.075, .045, .085, .13, .22, .34, .42, .40, .27, .10],
        [BAO[0], BAO[0], BAO[1], BAO[0], BAO[1], BAO[0], BAO[1], BAO[0], BAO[1]], n=14, lech=.05)
for p, r in (((.62, .62, 1.25), .13), ((.22, .74, 1.05), .15), ((.6, .5, .92), .14)):  # đồ bên trong đội vải lên
    bao.cau(p, (r, r, r), random.choice(BAO), n=8, tang=5, lech=.08)

# Mặt nạ gỗ: tấm cong, nụ cười hiền, râu khắc
MZ = 1.835


def mat_cong(x, z):
    return -.435 + .9 * x * x + .5 * (z - MZ) ** 2


def o_mat(u, w):  # u ngang, w dọc trong [-1, 1], ra hình trái xoan
    x = .145 * u * math.sqrt(max(0, 1 - .5 * w * w))
    return x, MZ + .175 * w * math.sqrt(max(0, 1 - .5 * u * u))


K, d, m = 10, [], []
for i in range(K + 1):
    for k in range(K + 1):
        x, z = o_mat(-1 + 2 * i / K, -1 + 2 * k / K)
        d.append((x, mat_cong(x, z), z))
so, w = len(d), K + 1
d += [(p[0], p[1] + .035, p[2]) for p in d]
for i in range(K):
    for k in range(K):
        a = i * w + k
        m += [(a, a + w, a + w + 1, a + 1), (so + a, so + a + 1, so + a + w + 1, so + a + w)]
vien = list(range(w)) + [i * w + K for i in range(1, w)] + [K * w + k for k in range(K - 1, -1, -1)] \
    + [i * w for i in range(K - 1, 0, -1)]
m += [(a, b, so + b, so + a) for a, b in zip(vien, vien[1:] + vien[:1])]
mat_na.them(d, m, GO)


def net(cac_diem, r, vl, nhoo=.004, n=5):
    mat_na.ong([(x, mat_cong(x, MZ + z) - nhoo, MZ + z) for x, z in cac_diem], r, vl, n=n)


for s in (-1, 1):
    # Mắt cong hiền như đang cười
    net([(s * .025, .028), (s * .045, .046), (s * .065, .05), (s * .085, .044), (s * .105, .022)], [.006, .013, .015, .013, .005], DEN, .003)
    net([(s * .02, .085), (s * .06, .105), (s * .11, .08)], [.008, .013, .006], GO_DAM, .008)
    x = s * .078
    mat_na.cau((x, mat_cong(x, MZ - .025), MZ - .025), (.032, .018, .026), GO, n=8, tang=5)
    net([(0, -.048), (s * .035, -.062), (s * .075, -.05), (s * .1, -.03)], [.016, .018, .012, .004], GO_DAM, .01)
mat_na.cau((0, mat_cong(0, MZ) - .018, MZ - .012), (.022, .028, .03), GO_DAM, n=8, tang=5)
net([(-.085, -.062), (-.05, -.088), (0, -.098), (.05, -.088), (.085, -.062)], [.004, .010, .013, .010, .004], DEN, .006)
for i in range(9):  # râu gỗ
    x = -.1 + i * .025
    dai = .21 - 7 * x * x
    y = mat_cong(x, MZ - .12)
    mat_na.ong([(x, y - .004, MZ - .115), (x * .85, y - .03, MZ - .115 - dai * .6), (x * .55, y - .015, MZ - .115 - dai)],
               [.017, .02, .005], GO if i % 2 else GO_DAM, n=6)
# Vết nứt chéo qua mắt trái
net([(.035, .165), (.05, .115), (.042, .085), (.072, .05), (.06, .015), (.092, -.02), (.085, -.055), (.118, -.085)],
    [.006, .007, .005, .009, .006, .007, .004, .002], DEN, .006)
net([(.072, .05), (.105, .065), (.125, .06)], [.005, .004, .002], DEN, .006)

# Chuông ở thắt lưng
def mot_chuong(x, y, z, c):
    chuong.ong([(x, y + .02, z + .13 * c), (x, y, z + .06 * c)], .008, DA, n=4)
    vongs = [[Vector((x + r * c * math.cos(a), y + r * c * math.sin(a), z + h * c)) for a in (math.tau * k / 10 for k in range(10))]
             for r, h in ((.062, -.075), (.055, -.06), (.042, -.02), (.036, .03), (.02, .058), (.008, .066))]
    chuong.vong(vongs, DONG)
    chuong.cau((x, y, z - .085 * c), (.014 * c,) * 3, DA, n=6, tang=4)


mot_chuong(-.24, -.29, .93, 1.25)
mot_chuong(-.33, -.22, .95, .85)

vat = [g.tao() for g in (than, mat_na, bao, chuong)]
xuat("lao_khang_tuong", vat)
xem_thu("lao_khang", (0, 0, 1.1), 4.6)
xem_thu("mat_na", (0, -.3, 1.83), 1.3)
