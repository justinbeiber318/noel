"""Cái ghế trùm vải ở phòng khách nhà ông Lâm: nhìn như có người ngồi bên dưới. Vải mô phỏng thật.
nguoi_trum: tấm vải phủ lên người ngồi (bên dưới không có gì ngoài ghế). vai_tuot: cũng ghế đó, vải đã tuột xuống sàn, trên ghế không có ai.
blender -b --factory-startup -P blender/dung_trum_vai.py -> trum_vai.glb. Gốc ở giữa chân ghế, mặt quay về -Y (Godot +Z).
"""
import math
import random
import sys
from pathlib import Path

import bpy
from mathutils import Vector as V

sys.path.insert(0, str(Path(__file__).resolve().parent))
random.seed(13)
bpy.ops.wm.read_factory_settings(use_empty=True)
from do_tai_ve import dat, hop_can, tam_vai, xong_vai  # noqa: E402
from luoi_chi_tiet import nhieu, xuat  # noqa: E402


def cau(tam, r, co=(1, 1, 1)):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=r, location=tam, segments=24, ring_count=16)
    o = bpy.context.object
    o.scale = co
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    return o


def bo_ghe():
    return dat("WoodenChair_01", (0, 0, 0), (0, 0, 0), .62, giu=.5)


san = hop_can((0, 0, -.05), (4, 4, .1), "san")
ghe_can = [hop_can((0, -.02, .24), (.5, .5, .48), "ngoi"), hop_can((0, .26, .55), (.48, .07, 1.0), "lung")]
# Người ngồi: đầu gục sang một bên, hai vai lệch, hai đầu gối, tay đặt trên đùi
than = [cau((.03, -.03, 1.27), .105, (.92, 1.05, 1.2)), cau((.0, .05, .98), .17, (1.25, .75, .8)), cau((0, .07, .74), .17, (1.05, .8, 1.3)),
        cau((-.12, -.3, .56), .085, (1, 1.5, .9)), cau((.13, -.28, .55), .085, (1, 1.5, .9)), cau((-.2, -.06, .8), .06, (1, 1.2, 2.2)), cau((.21, -.05, .78), .06, (1, 1.2, 2.2))]
SAC = (.3, .275, .225)


def sac(q):
    o = .55 + .6 * nhieu((q[0], q[1], q[2]), 2.6) + .25 * nhieu((q[0] * 5, q[1] * 5, q[2]), 3)
    return tuple(c * max(.35, min(1.1, o)) for c in SAC)


kho = (2.1, 2.3)
phu = tam_vai("nguoi_trum", lambda s, t: V(((s - .5) * kho[0], (t - .5) * kho[1] - .05, 1.46 + .02 * math.sin(s * 9) * math.cos(t * 8))), 92, 100, kho, "vai_tron",
              lambda p: 0.0, [san] + ghe_can + than, khung=75, no=.0, gap=.25, tu_cham=False, cach=.008, xa_nhat=2.3)
xong_vai(phu, sac, chia=1, giu=.35)
tuot = tam_vai("vai_tuot", lambda s, t: V(((s - .5) * 1.5 + .2, (t - .5) * 1.7 - .62 + .2 * s, .62 + .5 * t + .1 * math.sin(s * 11 + t * 5))), 74, 84, (2.1, 2.3), "vai_tron",
               lambda p: 0.0, [san] + ghe_can, khung=75, no=.12, gap=.2, tu_cham=True, cach=.008, xa_nhat=2.3)
xong_vai(tuot, sac, chia=1, giu=.35)
g = bo_ghe()
g.name = "ghe"
xuat("trum_vai", [phu, tuot, g])
