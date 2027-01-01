"""Đồ đạc các phòng thêm sau ở nhà ông Lâm: bếp, phòng tắm, hành lang trên, phòng làm việc, phòng ngủ. Cùng gốc toạ độ với dung_nha_ong_lam.py.
Lưới Poly Haven ở blender/nguon. Mỗi phòng một mesh để lúc không nhìn tới thì không phải vẽ.
blender -b -P blender/dung_do_nha.py -> nha_do.glb, nha_do_va_cham.glb
"""
import math
import random
import sys
from pathlib import Path

import bpy
import numpy as np
from mathutils import Vector as V

sys.path.insert(0, str(Path(__file__).resolve().parent))
random.seed(61)
bpy.ops.wm.read_factory_settings(use_empty=True)
from do_tai_ve import dat  # noqa: E402
from luoi_chi_tiet import Luoi, chia, mat_luoi, nhieu, xuat  # noqa: E402

T = 3.2  # sàn tầng hai
GO = (.4, .29, .21)
vc, ra = [], []


def hop(x0, x1, y0, y1, a, b):
    p = [(x, y, z) for z in (a, b) for x, y in ((x0, y0), (x1, y0), (x1, y1), (x0, y1))]
    me = bpy.data.meshes.new("vc")
    me.from_pydata(p, [], [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)])
    o = bpy.data.objects.new(f"vd_{len(vc):02d}-convcolonly", me)
    bpy.context.scene.collection.objects.link(o)
    vc.append(o)


def phong(ten, mon, l=None):
    """mon: (mẫu, chỗ, góc quanh trục đứng, phóng, giữ bao nhiêu tam giác, có chặn người không)."""
    vat = []
    for ten_mau, cho, goc, co, giu, chan in mon:
        o = dat(ten_mau, cho, goc if isinstance(goc, tuple) else (0, 0, goc), co, giu=giu)
        vat.append(o)
        if chan:
            p = np.array([v.co for v in o.data.vertices]) @ np.array(o.matrix_world.to_3x3()).T + np.array(o.matrix_world.translation)
            a, b = p.min(0), p.max(0)
            hop(a[0], b[0], a[1], b[1], cho[2], b[2])
    if l:
        vat.append(l.tao())
    for o in vat:  # lưới tải về chưa có lớp màu: gộp vào mà thiếu thì cả phòng mất màu tô
        if "Mau" not in o.data.color_attributes:
            m = o.data.color_attributes.new("Mau", "FLOAT_COLOR", "POINT")
            m.data.foreach_set("color", [1.0] * (4 * len(o.data.vertices)))
    bpy.ops.object.select_all(action="DESELECT")
    for o in vat:
        o.select_set(True)
    bpy.context.view_layer.objects.active = vat[0]
    bpy.ops.object.join()
    vat[0].name = ten
    me = vat[0].data
    for ten_lop in [a.name for a in me.color_attributes if a.name != "Mau"]:
        me.color_attributes.remove(me.color_attributes[ten_lop])
    me.color_attributes.active_color = me.color_attributes["Mau"]
    print("PHONG", ten, sum(len(p.vertices) - 2 for p in vat[0].data.polygons))
    ra.append(vat[0])


# ---------- Bếp ----------
l = Luoi("bep_go")
for z in (1.35, 1.75):  # kệ bát trên tường phải
    l.van((-4.0, 12.78, z), 1.3, .26, .03, (1, 0, 0), (0, 0, 1), "go_van", GO)
for i in range(9):
    x = -4.55 + i * .135 + random.uniform(-.01, .01)
    l.tron_xoay((x, 12.78, 1.366), [(.03, 0), (.035, .012), (.055, .035), (.062, .055), (.058, .055), (.045, .03), (.01, .016)], "gom", (.45, .42, .36, 0), 14)
l.than_go((-7.05, 10.75, .85), (-7.05, 10.75, 2.9), .07, vl="sat", sac=(.12, .1, .09), n=14, cong=.004, go_ghe=.02)  # ống khói bếp lò
for i in range(7):  # củi
    l.than_go((-7.3 + .11 * (i % 4), 11.3, .06 + .1 * (i // 4)), (-7.28 + .11 * (i % 4), 11.75, .06 + .1 * (i // 4)), .05, .045, vl="vo_thong", sac=(.5, .42, .36), n=9)
phong("do_bep", [
    ("barrel_stove", (-7.05, 10.75, 0), 90, 1, 1, True), ("brass_pot_01", (-7.05, 10.75, .86), 20, 1, 1, False),
    ("painted_wooden_cabinet", (-2.55, 12.62, 0), 0, 1, 1, True), ("jug_01", (-2.8, 12.6, 1.26), (0, 88, 30), 1, 1, False), ("metal_jug", (-2.35, 12.62, 1.18), 0, 1, 1, False),
    ("wooden_table_02", (-4.75, 11.35, 0), 0, 1, .5, True), ("wicker_basket_01", (-5.95, 12.45, .2), (68, 0, 24), 1.5, .3, False),
    ("wooden_bucket_02", (-5.3, 12.45, .15), (96, 0, 35), 1, 1, False), ("rubber_boots", (-7.0, 10.2, .06), (84, 0, 60), 1, .4, False)], l)

# ---------- Phòng tắm ----------
l = Luoi("tam")
SU = (.36, .34, .285, 0)


def bon(u, v, r):
    """Mặt cắt bồn tắm: u dọc vòng, v từ đáy lên miệng."""
    return V((3.36 + .36 * r * math.copysign(abs(math.cos(u)) ** .6, math.cos(u)), 7.18 + .8 * r * math.copysign(abs(math.sin(u)) ** .6, math.sin(u)), v))


us = [math.tau * i / 40 for i in range(41)]
MC = [(.16, .74), (.3, .86), (.45, .95), (.58, 1.0), (.6, 1.05), (.585, 1.04), (.57, .97), (.4, .9), (.26, .8), (.22, .6), (.21, .02)]
for i in range(len(MC) - 1):  # ngoài, miệng, trong
    (z0, r0), (z1, r1) = MC[i], MC[i + 1]

    def ham(u, t, z0=z0, r0=r0, z1=z1, r1=r1):
        z, r = z0 + (z1 - z0) * t, r0 + (r1 - r0) * t
        o = 1 - .55 * max(0, nhieu((u * 2, z * 3, 1), 1.4)) - (.45 if z < .3 and i > 5 else 0)
        return bon(u, z, r), (SU[0] * o, SU[1] * o * .95, SU[2] * o * .85, 0), (u, z)
    mat_luoi(l, ham, us, [0, .5, 1], "gom", (1, 0, .2) if i < 5 else (-1, 0, .2))
for x, y in ((3.12, 6.6), (3.6, 6.6), (3.12, 7.76), (3.6, 7.76)):
    l.than_go((x, y, 0), (x, y, .24), .035, .05, vl="sat", sac=(.2, .15, .12), n=10, cong=0)
hop(2.98, 3.74, 6.34, 8.02, 0, .6)
l.than_go((3.36, 6.3, .78), (3.36, 6.44, .78), .018, vl="dong", sac=(.5, .42, .3), n=10, cong=0, go_ghe=0)
l.than_go((3.36, 6.44, .79), (3.36, 6.45, .7), .016, vl="dong", sac=(.5, .42, .3), n=10, cong=0, go_ghe=0)
# Bồn rửa và gương trên vách y = 8.12
l.tron_xoay((1.75, 7.86, .62), [(.06, 0), (.1, .03), (.2, .14), (.25, .2), (.255, .22), (.235, .22), (.18, .12), (.05, .08)], "gom", SU, 24)
l.than_go((1.75, 7.9, 0), (1.75, 7.9, .66), .07, .055, vl="gom", sac=SU[:3], n=14, cong=0, go_ghe=0)
l.than_go((1.75, 8.08, .96), (1.75, 7.9, .96), .014, vl="dong", sac=(.5, .42, .3), n=10, cong=0, go_ghe=0)
hop(1.5, 2.0, 7.62, 8.12, 0, .86)
for (x, z), d, h in (((1.75, 1.2), .56, (1, 0, 0)), ((1.75, 1.9), .56, (1, 0, 0)), ((1.49, 1.55), .72, (0, 0, 1)), ((2.01, 1.55), .72, (0, 0, 1))):
    l.van((x, 8.09, z), d, .05, .03, h, (0, 1, 0), "go_van", GO, doan=.1)
# Bệ xí
l.tron_xoay((1.05, 6.62, 0), [(.13, 0), (.14, .1), (.12, .2), (.2, .36), (.21, .4), (.17, .4), (.12, .3), (.03, .22)], "gom", SU, 22)
l.van((1.05, 6.38, .58), .4, .36, .16, (1, 0, 0), (0, 1, 0), "gom", SU[:3], venh=.001, bo=.03)
hop(.84, 1.26, 6.28, 6.84, 0, .75)
phong("do_tam", [("plunger", (1.42, 6.45, 0), 0, 1, 1, False), ("painted_wooden_stool", (2.45, 7.75, .17), (92, 0, 55), 1, .6, True), ("wooden_bucket_02", (2.72, 6.55, 0), 40, .8, 1, True)], l)

# ---------- Hành lang trên ----------
phong("do_hanh_lang_tren", [
    ("vintage_grandfather_clock_01", (-2.9, 7.58, T), (0, 5.5, 0), 1, .7, True), ("hanging_picture_frame_01", (-5.9, 6.3, T + 1.15), (0, 9, 180), 1, 1, False),
    ("hanging_picture_frame_02", (-4.2, 6.3, T + 1.3), (0, -14, 181), 1, 1, False), ("hanging_picture_frame_03", (-2.6, 6.3, T + 1.22), (0, 31, 180), 1, .3, False),
    ("vintage_suitcase", (3.2, 7.7, T), 0, .8, .4, True)])

# ---------- Phòng làm việc ----------
l = Luoi("ket")
KX, KY = -7.07, 8.33
l.van((KX, KY, T + .36), .68, .62, .6, (0, 0, 1), (0, 1, 0), "sat", (.16, .18, .17), venh=.001, bo=.02)   # két sắt
l.van((KX + .31, KY, T + .36), .56, .5, .03, (0, 0, 1), (1, 0, 0), "sat", (.2, .225, .21), venh=.001, bo=.01)
for x, r in ((.33, .075), (.35, .05)):
    l.than_go((KX + x, KY - .05, T + .44), (KX + x + .025, KY - .05, T + .44), r, vl="dong", sac=(.42, .37, .28), n=24, cong=0, go_ghe=0)
l.than_go((KX + .35, KY + .1, T + .44), (KX + .35, KY + .1, T + .28), .016, vl="dong", sac=(.42, .37, .28), n=10, cong=0, go_ghe=0)
hop(KX - .32, KX + .36, KY - .32, KY + .32, T, T + .72)
for i in range(26):  # giấy tờ rơi vãi
    g, x, y = random.uniform(0, math.tau), random.uniform(-6.6, -4.2), random.uniform(8.6, 11.8)
    o = random.uniform(.6, 1)
    l.van((x, y, T + .004 + .0006 * i), .29, .2, .001, (math.cos(g), math.sin(g), 0), (0, 0, 1), "vai_tron", [q * o for q in (.4, .37, .3)], venh=.002, bo=.0002, doan=.07)
phong("do_lam_viec", [
    ("metal_office_desk", (-6.92, 10.3, T), 90, 1, 1, True), ("WoodenChair_01", (-5.75, 9.75, T + .2), (88, 0, 62), .62, .5, True),
    ("vintage_oil_lamp", (-7.15, 11.0, T + .79), 0, .6, 1, False), ("vintage_radio_transceiver", (-7.1, 9.6, T + .79), 75, .8, .3, False),
    ("wooden_bookshelf_worn", (-3.77, 9.3, T), -90, 1, 1, True), ("book_encyclopedia_set_01", (-3.77, 9.2, T + 1.02), -90, 1, .1, False),
    ("drawer_cabinet", (-5.6, 12.55, T), (0, 0, 169), .8, .4, True), ("mantel_clock_01", (-3.77, 9.6, T + 1.02), -80, 1, .3, False),
    ("book_encyclopedia_set_01", (-4.5, 9.0, T), (90, 0, 25), 1, .1, False), ("book_encyclopedia_set_01", (-4.35, 10.6, T), (0, 90, -50), 1, .1, False)], l)

# ---------- Phòng ngủ ông Lâm ----------
l = Luoi("giuong_lam")
BX, BY = -1.75, 11.9


def phu(u, v):
    """Chăn bị hất sang một bên, như có người vừa vùng dậy."""
    xa = max(0, abs(u) - .47)
    z = T + .64 + .05 * max(0, nhieu((u * 2, v * 2, 2), 1.6)) + .05 * nhieu((u, v, 7), 5) * .6 - min(.4, xa * 1.3)
    c = .8 + .35 * nhieu((u, v, 3), 6)
    return V((BX + max(-.53, min(.53, u)) + .1 * nhieu((v, 0, 1), 2), BY - .95 + v + .1 * max(0, u), z)), (.34 * c, .3 * c, .27 * c, 0), (u, v)


l.van((BX, BY, T + .5), 1.86, .86, .16, (0, 1, 0), (0, 0, 1), "vai_tron", (.38, .35, .29), venh=.012, bo=.05, doan=.12)
mat_luoi(l, phu, chia(-.62, .82, .05), chia(0, 1.15, .05), "vai_hoa", (0, 0, 1))


def goi(g, t):
    a, b = math.cos(g), math.sin(g)
    k, q = math.sin(t * math.pi) ** .55, max(abs(a), abs(b)) ** .6
    return V((BX + .27 * b / q * k, BY + .72 + .15 * a / q * k, T + .64 - .06 * math.cos(t * math.pi))), (.4, .37, .3, 0), (g * .2, t * .3)


mat_luoi(l, goi, [math.tau * i / 28 for i in range(29)], [i / 10 for i in range(11)], "vai_tron", (0, -1, 0))
phong("do_ngu", [
    ("old_bed_frame", (BX, BY, T), 0, 1, .3, True), ("painted_wooden_nightstand", (-.85, 12.6, T), 0, 1, 1, True), ("alarm_clock_01", (-.95, 12.55, T + .62), 20, 1, .5, False),
    ("standing_picture_frame_01", (-.75, 12.55, T + .62), -40, 1, 1, False), ("ornate_mirror_01", (-3.28, 9.6, T + 1.1), 90, 1.3, .6, False),
    ("rubber_boots", (-2.9, 12.7, T), 150, 1, .4, False)], l)

# ---------- Kệ giày ở sảnh: một đôi ủng người lớn, một chiếc ủng trẻ con ----------
import bmesh  # noqa: E402


def ung(cho, goc, co, mot):
    """Một đôi trong mẫu (mẫu có hai đôi), hoặc chỉ một chiếc."""
    o = dat("rubber_boots", (0, 0, 0), (0, 0, 0), co)
    bm = bmesh.new()
    bm.from_mesh(o.data)
    ban = next(i for i, m in enumerate(o.data.materials) if m.name.endswith("dirty"))
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.material_index != ban], context="FACES")
    if mot:
        x = [v.co.x for v in bm.verts]
        giua = (min(x) + max(x)) / 2
        bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.x > giua], context="VERTS")
    c = sum((v.co for v in bm.verts), V()) / len(bm.verts)
    z = min(v.co.z for v in bm.verts)
    g = math.radians(goc)
    for v in bm.verts:
        a, b = v.co.x - c.x, v.co.y - c.y
        v.co = V((cho[0] + a * math.cos(g) - b * math.sin(g), cho[1] + a * math.sin(g) + b * math.cos(g), cho[2] + v.co.z - z))
    bm.to_mesh(o.data)
    bm.free()
    m = o.data.color_attributes.new("Mau", "FLOAT_COLOR", "POINT")
    m.data.foreach_set("color", [1.0] * (4 * len(o.data.vertices)))
    ra.append(o)
    return o


ung((-1.97, .84, .634), 92, .8, False).name = "ung_doi"
be = ung((-1.95, 1.2, .634), 104, .55, True)
be.name = "ung_le"

xuat("nha_do", ra)
xuat("nha_do_va_cham", vc)
