"""Quà gói giấy nâu đổ tung tóe: ba hộp còn nguyên nằm nghiêng ngả, một hộp bung nắp, dây buộc rơi. Xuất qua_do.glb.
Chạy: blender --background --python blender/dung_qua_do.py"""
import math
import random
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bpy
from mathutils import Matrix, Vector

from luoi_chi_tiet import Luoi, xuat

random.seed(2412)
V = Vector
for vat in list(bpy.data.objects):
    bpy.data.objects.remove(vat, do_unlink=True)

q = Luoi("qua_do")
NAU = [(.50, .36, .21), (.44, .30, .17), (.55, .41, .26), (.40, .29, .19)]


def hop(tam, co, xoay, nau, ho=False):
    """Hộp đặc có dây chữ thập; ho=True thì rỗng, thấy lòng hộp."""
    m = Matrix.Rotation(xoay[2], 3, "Z") @ Matrix.Rotation(xoay[1], 3, "Y") @ Matrix.Rotation(xoay[0], 3, "X")
    x, y, z = m.col[0], m.col[1], m.col[2]
    a, b, c = co
    t = V(tam)
    if not ho:
        q.van(t, a, b, c, x, z, "giay", nau, 0, venh=.002, bo=.005, doan=.05)
    else:
        q.van(t - z * (c / 2 - .003), a, b, .006, x, z, "giay", nau, 0, venh=.001, bo=.002, doan=.05)
        for s in (-1, 1):
            q.van(t + x * s * a / 2, b, c, .006, y, x * s, "giay", nau, 0, venh=.002, bo=.002, doan=.05)
            q.van(t + y * s * b / 2, a, c, .006, x, y * s, "giay", nau, 0, venh=.002, bo=.002, doan=.05)
        return
    for d1, r1, d2, r2 in ((x, a, y, b), (y, b, x, a)):  # dây vòng quanh hộp
        e = .003
        p = [t + d1 * s * (r1 / 2 + e) + z * k * (c / 2 + e) for s, k in ((-1, -1), (1, -1), (1, 1), (-1, 1), (-1, -1))]
        for u, v in zip(p, p[1:]):
            q.than_go(u, v, .0028, vl="vai_day", sac=(.8, .7, .52), n=6, doan=.05, cong=0, go_ghe=0)
    for g in (.5, 2.5, 3.6, 5.6):  # nơ
        dau = t + z * (c / 2 + .004)
        q.than_go(dau, dau + x * .045 * math.cos(g) + y * .045 * math.sin(g) + z * .012, .0028, .002, vl="vai_day", sac=(.8, .7, .52), n=6, doan=.02, cong=0, go_ghe=0)


hop((-.02, .02, .056), (.2, .15, .11), (0, 0, .5), NAU[0])
hop((.29, .1, .075), (.15, .13, .12), (math.radians(90), .06, -.4), NAU[1])
hop((.17, -.2, .036), (.17, .11, .07), (0, 0, -.9), NAU[2])
hop((-.3, -.1, .064), (.2, .17, .125), (math.radians(90), 0, 1.1), NAU[3], ho=True)
q.van((-.17, -.3, .012), .21, .18, .008, (.8, .6, .06), (0, .08, 1), "giay", NAU[3], 0, venh=.004, bo=.002, doan=.05)  # nắp văng ra
p, g = V((-.02, -.28, .004)), .3  # dây rơi, uốn lượn
for i in range(34):
    g += random.gauss(0, .38)
    m = p + V((math.cos(g), math.sin(g), 0)) * .018
    q.than_go(p, m, .0028, vl="vai_day", sac=(.8, .7, .52), n=6, cong=0, go_ghe=0)
    p = m
xuat("qua_do", [q.tao()])
