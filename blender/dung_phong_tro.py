"""Phòng trọ cấp 4 của Hạ An, sáng 24/12. Xuất phong_tro (cả hẻm trước cửa) và phong_tro_va_cham.
Góc trái trước ở gốc toạ độ, phòng lùi về +Y (trong Godot là -Z). Đơn vị mét.
blender --background --factory-startup --python blender/dung_phong_tro.py
"""
import math
import random
import sys
from pathlib import Path

import bpy
from mathutils import Matrix
from mathutils import Vector as V

sys.path.insert(0, str(Path(__file__).parent))
from do_tai_ve import _luoi, ao, dat, hop_can, tam_vai, xong_vai  # noqa: E402
from luoi_chi_tiet import Luoi, chia, mat_luoi, nhieu, xuat  # noqa: E402
from vai_mo_phong import ap_dung, mo_phong  # noqa: E402

random.seed(24)
bpy.ops.wm.read_factory_settings(use_empty=True)
RONG, SAU = 3.4, 5.6
CUA, CUA_SO = (.3, 1.2, 0, 2.05), (1.65, 3.05, 1.0, 2.15)
CUA_WC = (2.45, 3.15, 0, 1.95)
X, Y, Z = V((1, 0, 0)), V((0, 1, 0)), V((0, 0, 1))
p = Luoi("phong_tro")
do = []  # mẫu tải về và vải mô phỏng, xuất cùng phòng


def cao(y):
    return 3.25 - .09 * y


def hop(tam, co, vl, sac, bo=.006, huong=None):
    """Khối hộp bo cạnh thẳng trục, co = (x, y, z)."""
    p.van(tam, co[2], co[0], co[1], huong or Z, Y, vl, sac, venh=0, bo=bo, doan=5)


def khoi_bo(tam, co, vl, sac, bo=.012, muc=4, xoay=0.0):
    """Hộp bo tròn mịn nhiều nấc, cho đồ nhựa và đồ điện."""
    bpy.ops.mesh.primitive_cube_add(size=1)
    o = bpy.context.object
    o.data.transform(Matrix.Diagonal((*co, 1)))
    m = o.modifiers.new("b", "BEVEL")
    m.width, m.segments, m.limit_method = min(bo, min(co) * .49), muc, "NONE"
    ap_dung(o)
    o.data.transform(Matrix.Translation(V(tam)) @ Matrix.Rotation(xoay, 4, "Z"))
    me = o.data
    me.materials.clear()
    me.materials.append(bpy.data.materials.get(vl) or bpy.data.materials.new(vl))
    lop = me.uv_layers.active or me.uv_layers.new(name="UVMap")
    for f in me.polygons:
        t = max(range(3), key=lambda k: abs(f.normal[k]))
        for li in f.loop_indices:
            q = me.vertices[me.loops[li].vertex_index].co
            lop.data[li].uv = [(q.y, q.z), (q.x, q.z), (q.x, q.y)][t]
    c = me.color_attributes.new("Mau", "FLOAT_COLOR", "POINT")
    c.data.foreach_set("color", [x for v in me.vertices for x in (*sac, 0)])
    me.color_attributes.active_color = c
    me.shade_smooth()
    do.append(o)
    return o


def ong(a, b, r, vl="son_sat", sac=(.5, .5, .5), n=10):
    p.than_go(a, b, r, vl=vl, sac=sac, n=n, cong=0, go_ghe=0, doan=5)


def giay(tam, ngang, doc, o, vl="giay_to", cong=0.0, sac=(1, 1, 1)):
    """Tờ giấy phẳng; o = (x, y, rộng, cao) trên tấm ảnh 2048, gốc trên trái."""
    tam, ngang, doc = V(tam), V(ngang), V(doc)
    n = ngang.cross(doc).normalized()
    u0, u1, v0, v1 = o[0] / 2048, (o[0] + o[2]) / 2048, 1 - (o[1] + o[3]) / 2048, 1 - o[1] / 2048

    def ham(s, t):
        q = tam + ngang * (s - .5) + doc * (t - .5) + n * cong * (abs(s - .5) * 2) ** 3 * (.5 + t)
        return q, (*sac, 0), (u0 + (u1 - u0) * s, v0 + (v1 - v0) * t)
    k = 6 if cong else 1
    ds = [i / k for i in range(k + 1)]
    mat_luoi(p, ham, ds, ds, vl, n)


def do_gap(cho, dai, rong, d, sac, vl="p_thun", lops=3):
    """Một chiếc áo gấp: ba lớp vải cuộn mép trước, mềm và không phẳng."""
    lech = random.uniform(0, 90)

    def ham(s, t):
        # s chạy vòng theo mặt cắt zíc zắc của các lớp, t theo bề ngang
        k = s * lops
        i = min(int(k), lops - 1)
        f = k - i
        x = dai * (f if i % 2 else 1 - f)
        h = d * (i + .5) / lops
        cong = min(1, min(f, 1 - f) / .06)
        if (f > .5 and i < lops - 1) or (f <= .5 and i > 0):
            h += (d / lops) * .5 * (1 - cong) * (1 if f > .5 else -1)
        mep = min(1, min(t, 1 - t) / .08) ** .5
        phong = .35 * d * math.sin(math.pi * t) * math.sin(math.pi * x / dai) * (i + 1) / lops
        q = cho + V((x - dai / 2, (t - .5) * rong * (1 + .03 * nhieu((s * 6, i, lech), 1)), h * (.75 + .25 * mep) + phong + .005 * nhieu((x * 8, t * 3, lech + i), 1)))
        c = .72 + .28 * cong * mep + .06 * nhieu((x * 9, t * 5, lech), 1)
        return q, (*[min(1, v * c) for v in sac], 0), (x / .5, t * rong / .5)
    mat_luoi(p, ham, [i / (20 * lops) for i in range(20 * lops + 1)], [i / 12 for i in range(13)], vl, Z)


# ==================== Tường, nền, mái ====================
def tuong(a, h, dai, cao_ham, lo, trong):
    a, h, trong = V(a), V(h), V(trong)
    lech = a.x * 5 + a.y * 3
    for m, (z0_, z1_) in ((0, (0, 1.16)), (0, (1.16, 3.3)), (1, (0, 3.3))):
        def ham(s, k):
            q = a + h * s
            z = min(k, cao_ham(q))
            q = q + Z * z + trong * (.004 * nhieu((s + lech, z, m), 1.1) - .14 * m)
            am = math.exp(-(z / .4) ** 2) * (.55 + .4 * nhieu((s + lech, 0, 3), 1.7))
            chay_nuoc = max(0, nhieu((s * 3.2 + lech, z * .22, 1), 1) - .12) * max(0, z - 1.5)
            goc = max(0, min(1, min(s, dai - s, cao_ham(q) - z) / .35))
            c = (.86 + .08 * nhieu((s * .7 + lech, z * .7, 3), 1)) * (1 - .3 * am - .5 * chay_nuoc) * (.74 + .26 * goc)
            # Nửa dưới sơn dầu xanh ngọc, nửa trên vôi vàng nhạt
            mau = (c * .92, c * .95, c * .95) if k <= 1.16 and z1_ < 2 else (c * 1.08, c * 1.0, c * .80)
            o = min(1, .5 * am + 1.6 * chay_nuoc)  # ố ẩm
            mau = [v * (1 - o) + w * o for v, w in zip(mau, (.40, .36, .26))]
            if m:
                mau = (c * .7, c * .7, c * .66)
            return q, (*[min(1, v) for v in mau], 0), ((s + lech) / 1.6, z / 1.6)
        zs = chia(z0_, z1_, .13, [v for x in lo for v in x[2:]])
        mat_luoi(p, ham, chia(-.14, dai + .14, .14, [v for x in lo for v in x[:2]]), zs, "p_ve" if z1_ < 2 else "p_voi", trong * (1 - 2 * m),
                 lambda s, z: any(x0 < s < x1 and z0 < z < z1 for x0, x1, z0, z1 in lo))
    for x0, x1, z0, z1 in lo:
        g = (x0 + x1) / 2
        for s in (x0, x1):
            hop(a + h * s - trong * .07 + Z * (z0 + z1) / 2, (.05, .17, z1 - z0) if h.x else (.17, .05, z1 - z0), "p_son", (.62, .95, 1.0))
        for z in ((z0, z1) if z0 else (z1,)):
            hop(a + h * g - trong * .07 + Z * z, (x1 - x0 + .05, .18, .05), "p_son", (.62, .95, 1.0))


tuong((0, 0, 0), X, RONG, lambda q: cao(0), [CUA, CUA_SO], Y)
tuong((0, SAU, 0), X, RONG, lambda q: cao(SAU), [CUA_WC], -Y)
tuong((0, 0, 0), Y, SAU, lambda q: cao(q.y), [], X)
tuong((RONG, 0, 0), Y, SAU, lambda q: cao(q.y), [], -X)
mat_luoi(p, lambda u, v: (V((u, v, 0)), (*[.86 + .12 * nhieu((u, v, 0), .9) - .22 * math.exp(-(min(u, RONG - u, v, SAU - v) / .16) ** 2)] * 3, 0), (u / .8, v / .8)),
         chia(0, RONG, .2), chia(0, SAU, .2), "p_gach", Z)
for a, b, t in ((X * .02, V((.02, SAU, 0)), 0), (V((RONG - .02, 0, 0)), V((RONG - .02, SAU, 0)), 0)):  # len chân tường
    hop((a + b) / 2 + Z * .05, (.02, SAU, .1), "p_go", (1, .9, .85), .003)


def mai(m):
    def ham(u, v):
        q = V((u, v, cao(v) + .03 + m * .012 + (.012 if v > 2.9 else 0)))
        ri = max(0, nhieu((u * 1.3, v * .8, 4), 1)) + max(0, .5 - abs(v - 2.9) * 5) + .5 * max(0, nhieu((u * 5, v * .4, 9), 1))
        c = .62 + .1 * nhieu((u, v, 2), 2)
        ri = min(1, ri * 1.1)
        return q, (min(1, 1.3 * c), min(1, c * (1.3 - .3 * ri)), min(1, c * (1.3 - .5 * ri)), 0), (u / 1.5, v / 1.5)
    mat_luoi(p, ham, chia(-.3, RONG + .3, .2), chia(-.9, SAU + .3, .4, [2.88, 2.9, 2.92]), "p_ton", Z * (1 if m else -1))


mai(0)
mai(1)
for y in (.5, 1.75, 3.0, 4.25, 5.35):  # xà gồ sắt hộp
    hop((RONG / 2, y, cao(y) - .035), (RONG, .04, .08), "p_son", (.9, .5, .4), .003)
ong((0, 2.0, cao(2) - .12), (RONG, 2.0, cao(2) - .12), .006, "nhua", (.12, .12, .12), 6)  # dây điện
ong((2.0, 2.0, cao(2) - .12), (2.0, 2.0, 2.52), .004, "nhua", (.12, .12, .12), 6)
p.tron_xoay((2.0, 2.0, 2.4), [(.004, .14), (.02, .12), (.022, .06), (.016, .055)][::-1], "nhua", (.2, .19, .18, 0), 12)
do.append(dat("lightbulb_01", (2.0, 2.0, 2.425), (180, 0, 0), 1.1))
do.append(dat("mounted_fluorescent_lights", (RONG - .005, 1.75, 2.42), (90, 0, 90), (1.3, 1.3, 1.3), ["b"], tam_day=(0, -.2, 0)))

# ==================== Cửa ra vào, cửa sổ ====================
SON = (.62, .95, 1.0)
x0, x1 = CUA[:2]
xg = (x0 + x1) / 2
hop((xg, -.07, .005), (x1 - x0, .16, .05), "xi_mang", (.6, .6, .58))
hop((xg, -.05, .5), (x1 - x0 - .02, .035, 1.0), "p_son", SON)
for x in (x0 + .06, x1 - .06):
    hop((x, -.05, 1.0), (.07, .04, 2.0), "p_son", SON)
for z in (1.0, 1.98):
    hop((xg, -.05, z), (x1 - x0 - .06, .04, .07), "p_son", SON)
hop((xg, -.05, 1.49), (x1 - x0 - .1, .008, .94), "kinh_mo", (.8, .86, .86), .002)
for i in range(1, 6):
    ong((x0 + .06 + i * .13, -.025, 1.0), (x0 + .06 + i * .13, -.025, 1.98), .007, "p_son", SON, 8)
hop((x1 - .09, -.02, .98), (.05, .03, .16), "ton", (.6, .58, .52))
ong((x1 - .09, 0, .98), (x1 - .09, .045, .98), .009, "ton", (.7, .68, .6))
ong((x1 - .09, .045, .98), (x1 - .2, .045, .98), .009, "ton", (.7, .68, .6))
x0, x1, z0, z1 = CUA_SO
for i in range(1, 10):  # song sắt
    x = x0 + (x1 - x0) * i / 10
    ong((x, -.07, z0), (x, -.07, z1), .0075, "son_sat", (.55, .55, .5), 8)
for z in (z0 + .3, z1 - .3):
    hop((2.35, -.07, z), (x1 - x0, .012, .025), "son_sat", (.55, .55, .5), .002)


def vai(goc, ngang, doc, vl, sac, ra, gon=.03, song=7, nu=60, nv=16, k=1.0, duoi=0.0):
    """Tấm vải treo có nếp gợn, xoè dần xuống dưới."""
    goc, ngang, doc, ra = V(goc), V(ngang), V(doc), V(ra)
    lech = random.uniform(0, 50)

    def ham(s, t):
        g = math.sin(s * math.tau * song + 1.2 * nhieu((s * 3, t, lech), 1)) * gon * (.45 + .55 * t)
        q = goc + ngang * (s + .02 * math.sin(t * 9 + lech) * t) + doc * t + ra * (g + .02 * nhieu((s * 4, t * 3, lech), 1))
        q += doc * duoi * nhieu((s * 2, 0, lech), 1) * t
        c = .82 + .3 * g / max(.001, gon)
        return q, (*[min(1, x * c) for x in sac], 0), (s * ngang.length * k * 1.4, -t * doc.length * k)
    mat_luoi(p, ham, [i / nu for i in range(nu + 1)], [i / nv for i in range(nv + 1)], vl, ra)


ong((1.5, .07, 2.32), (3.2, .07, 2.32), .009, "ton", (.6, .58, .52))
for k, x0r in enumerate((1.53, 2.80)):
    def rem(s, t, x0r=x0r, k=k):
        return V((x0r + .37 * s, .07 + .036 * math.sin(s * math.tau * 6.5 + k) * (.75 + .5 * t), 2.33 - 1.45 * t))
    r = tam_vai(f"rem_{k}", rem, 110, 60, (1.0, 1.45), "p_lanh", lambda q: 1.0 if q.z > 2.315 else 0.0, [], khung=34, no=.05, gap=.5)
    do.append(xong_vai(r, (1.0, .92, .72), day=.002))
for i in range(14):  # vòng rèm
    x = 1.53 + (i % 7) * .058 + (1.27 if i > 6 else 0) + .01
    p.tron_xoay((x, .07, 2.318), [(.013, -.004), (.017, 0), (.013, .004)], "ton", (.6, .58, .52, 0), 12)

# ==================== Giường sắt bên tường phải, đầu giường phía trong ====================
BX, BY0, BY1 = 2.41, 2.28, 4.29
bxg = 2.875
do.append(dat("old_bed_frame", (bxg, 3.285, 0), (0, 0, 0), (1, 1, .82), giu=.45))
nem = khoi_bo((bxg, 3.28, .443), (.87, 1.86, .10), "p_thun", (.62, .60, .55), .035, 5)
can_nem = hop_can((bxg, 3.28, .443), (.87, 1.86, .10))
san = hop_can((bxg, 3.2, -.05), (4, 4, .1))
# Ga trải: phủ quá mép nệm, mô phỏng cho nhăn
ga = tam_vai("ga", lambda s, t: V((bxg - .53 + 1.06 * s, 2.32 + 1.92 * t, .505 + .02 * nhieu((s * 3, t * 5, 1), 1))), 74, 130, (1.06, 1.92), "p_ca_ro",
             lambda q: 0.0, [can_nem], o_uv=.75, khung=34, no=.012, gap=.4)
do.append(xong_vai(ga, (.95, .97, 1.0), day=.002, chia=1))


def goi_hoi(s, t, m):
    a, b = 2 * s - 1, 2 * t - 1
    d = max(0, (1 - a ** 4) * (1 - b ** 4)) ** .5
    return V((bxg + .31 * a, 4.0 + .2 * b, .60 + m * .085 * d))


ng = 34
d_, f_, u_ = [], [], []
for m in (1, -1):
    goc_ = len(d_)
    for i in range(ng + 1):
        for j in range(ng + 1):
            d_.append(goi_hoi(i / ng, j / ng, m))
            u_.append((i / ng * 1.2, j / ng * .8))
    for i in range(ng):
        for j in range(ng):
            q = [goc_ + i * (ng + 1) + j, goc_ + (i + 1) * (ng + 1) + j, goc_ + (i + 1) * (ng + 1) + j + 1, goc_ + i * (ng + 1) + j + 1]
            f_.append(tuple(q if m > 0 else q[::-1]))
goi = _luoi("goi", d_, f_, u_, "p_thun")
bpy.context.view_layer.objects.active = goi
hn = goi.modifiers.new("w", "WELD")
hn.merge_threshold = .0005
ap_dung(goi)
can_ga = hop_can((bxg, 3.28, .4455), (.88, 1.87, .105))
dau_ = hop_can((bxg, 3.98, .705), (.15, .12, .1))  # chỗ đầu vừa nằm
mo_phong(goi, lambda q: 0.0, [can_ga, dau_], khung=36, no=.04, gap=.25, ap_luc=9.0)
do.append(xong_vai(goi, (.92, .88, .78)))


def chan0(s, t):
    u, v = s * 1.45, t * 1.60
    return V((bxg - .60 + 1.04 * s + .02 * math.sin(v * 9), 2.44 + 1.18 * t + .04 * math.sin(u * 6) + .10 * s * t,
              .60 + .05 * math.sin(v * 9 + 2.5 * nhieu((u, v, 0), 1.6)) + .05 * math.sin(u * 8 + 2 * nhieu((u, v, 4), 1.8)) + .05 * nhieu((u, v, 8), 2.2)))


tuong_can = hop_can((RONG + .05, 3.2, .6), (.1, 3, 1.4))
chan = tam_vai("chan", chan0, 105, 115, (1.45, 1.60), "p_chan", lambda q: 0.0, [can_ga, san, tuong_can], o_uv=1.5, khung=50, no=.0, gap=5.0, chat=9, cach=.008, tu_cham=True)
do.append(xong_vai(chan, (1.0, 1.0, 1.0), day=.018))

# ==================== Bàn làm việc dưới cửa sổ ====================
MZ = .74
do.append(dat("wooden_table_02", (2.35, .37, 0), (0, 0, 0), (1.24 / 1.134, .56 / .706, MZ / .8)))
# Laptop: bản lề ở (2.35, .26), màn hình ngửa 14 độ, quay vào phòng. Mặt hiển thị đặt trong Godot
LX, LY = 2.35, .26
khoi_bo((LX, LY + .125, MZ + .009), (.37, .25, .016), "p_nham", (.24, .245, .255), .005)
for hx in (-.13, .13):
    ong((LX + hx - .02, LY + .002, MZ + .018), (LX + hx + .02, LY + .002, MZ + .018), .006, "p_nham", (.1, .1, .1), 14)
for cy_, hang_ in ((.143, None),):
    khoi_bo((LX, LY + .20, MZ + .0172), (.112, .067, .001), "p_nham", (.16, .163, .17), .0004, 2)
giay((LX, LY + .085, MZ + .0185), (-.335, 0, 0), (0, -.125, 0), (0, 720, 1024, 400))
G = math.radians(14)
len_, sau_ = V((0, -math.sin(G), math.cos(G))), V((0, math.cos(G), math.sin(G)))
p.van(V((LX, LY, MZ + .018)) + len_ * .121 - sau_ * .004, .242, .37, .007, len_, sau_, "nhua", (.09, .09, .095), venh=0, bo=.003, doan=5)
ong((LX + .19, LY + .08, MZ + .008), (LX + .42, .12, MZ + .006), .003, "nhua", (.05, .05, .05), 6)
# Chuột, sổ, bút, ly mì, đèn bàn, chồng sách
p.tron_xoay((LX - .27, LY + .17, MZ), [(.028, 0), (.033, .012), (.024, .028), (.006, .034)], "nhua", (.12, .12, .13, 0), 14)
do.append(dat("binder_notebook", (2.74, .50, MZ), (0, 0, 172), .8, ["binder_notebook"]))
do.append(dat("stationery_supplies", (2.77, .47, MZ + .0145), (0, 0, 40), 1, ["pen_blue"]))
do.append(dat("stationery_supplies", (2.06, .17, MZ), (0, 0, 15), 1.05, ["pencilcup"]))
for i, (k, nx_, ny_) in enumerate((("pencil_new_a", 9, 4), ("pen_red", -8, 7), ("pencil_used", 5, -9), ("pen_fancy", -6, -8))):
    a = 1.4 * i
    do.append(dat("stationery_supplies", (2.06 + .018 * math.cos(a), .17 + .018 * math.sin(a), MZ + .012 + .085), (nx_, 90 + ny_, 0), 1, [k], tam_day="giua"))
do.append(dat("digital_wrist_watch", (2.60, .54, MZ), (0, 0, 70), 1))
do.append(dat("desk_lamp_arm_01", (2.86, .13, MZ - .05), (0, 0, 168), .68, giu=.6, tam_day=(-.02, .24, -.09)))
do.append(dat("potted_plant_04", (2.90, .30, MZ), (0, 0, 30), .7))
for x, z, g, k in ((3.17, 1.72, 4, "sticky_sheet"), (3.26, 1.70, -5, "sticky_sheet"), (3.2, 1.62, 2, "sticky_sheet"), (1.44, 1.38, -3, "note_sheet")):
    do.append(dat("office_notepads", (x, .009, z), (90, g, 180), 1, [k]))
MX, MY = 1.88, .48


def ong_nhan(tam, r0, r1, h, o, n=28):
    def ham(s, t):
        g = -math.tau * s
        r = r0 + (r1 - r0) * t
        return V(tam) + V((r * math.cos(g), r * math.sin(g), h * t)), (1, 1, 1, 0), ((o[0] + o[2] * s) / 2048, 1 - (o[1] + o[3] * (1 - t)) / 2048)
    ds = [i / n for i in range(n + 1)]
    for i in range(n):  # từng ô để mặt luôn hướng ra ngoài
        g = -math.tau * (i + .5) / n
        mat_luoi(p, ham, ds[i:i + 2], [0, 1], "giay_to", (math.cos(g), math.sin(g), 0))


ong_nhan((MX, MY, MZ), .034, .047, .105, (1400, 1160, 648, 300))
p.tron_xoay((MX, MY, MZ + .105), [(.044, -.012), (.0445, -.008)], "su", (.62, .30, .10, 0), 24)
p.than_go((MX - .03, MY - .02, MZ + .06), (MX + .05, MY + .05, MZ + .19), .0025, vl="go_ep", sac=(.8, .66, .46), n=6, cong=0, go_ghe=0)
p.than_go((MX - .02, MY - .03, MZ + .06), (MX + .065, MY + .03, MZ + .185), .0025, vl="go_ep", sac=(.8, .66, .46), n=6, cong=0, go_ghe=0)
z = MZ
for i in range(6):
    d = random.uniform(.014, .032)
    sac = random.choice(((.46, .16, .14), (.16, .26, .40), (.62, .54, .36), (.18, .34, .26), (.7, .68, .62)))
    q, hs = V((1.88 + random.uniform(-.008, .008), .20, z + d / 2)), V((1, random.uniform(-.12, .12), 0)).normalized()
    ns = Z.cross(hs)
    for m in (-1, 1):
        p.van(q + Z * m * (d / 2 - .0015), .21, .15, .0025, hs, Z, "bia", sac, venh=0, bo=.0008, doan=5)
    p.van(q + ns * .074, .21, .0025, d - .001, hs, Z, "bia", sac, venh=0, bo=.0008, doan=5)
    for k in range(5):  # ruột giấy thành từng tay sách
        p.van(q - ns * .003 + Z * ((k + .5) / 5 - .5) * (d - .006), .203, .142, (d - .006) / 5 - .0003, hs, Z, "giay", (.86, .82, .72), venh=.0004, bo=.0005, doan=.07)
    z += d
# Giấy dán quanh cửa sổ: lịch, tiền phòng; phiếu thu trên bàn
giay((1.43, .012, 1.62), (-.2, 0, 0), (0, 0, .28), (900, 1120, 500, 700), cong=.006)
giay((3.22, .012, 1.40), (-.145, 0, .006), (.006, 0, .2), (1400, 1460, 400, 560), cong=.012)
giay((2.06, .52, MZ + .003), (-.13, .04, 0), (-.055, -.18, 0), (1024, 0, 560, 800))


do.append(dat("plastic_monobloc_chair_01", (2.33, .98, 0), (0, 0, 14), (.92, .92, .95)))
# Tủ đầu giường bằng ghế nhựa: điện thoại, khăn len đan dở
do.append(dat("painted_wooden_stool", (2.08, 4.02, 0), (0, 0, 8), (.95, .95, .45 / .579)))
do.append(dat("alarm_clock_01", (2.17, 4.13, .45), (0, 0, -35), .62, kim={"houd_hand": 188, "minute_hand": 102}))
khoi_bo((2.19, 3.92, .4555), (.075, .155, .009), "p_nham", (.05, .05, .055), .004)
hop((2.19, 3.92, .4605), (.068, .145, .001), "su", (.04, .05, .07), .0003)
LEN = (.52, .15, .17)
do_gap(V((2.05, 3.99, .45)), .20, .17, .075, [min(1, x * 1.5) for x in LEN], "p_ni", 5)
vai((1.95, 3.92, .54), (0, .15, 0), (-.012, 0, -.30), "vai_len", LEN, -X, .004, 3, 20, 14)
for d in ((.15, .1), (.12, .16)):
    ong((1.98, 4.0, .555), (1.98 + d[0] * 1.5, 4.0 + d[1] * 1.5, .60), .003, "go_ep", (.84, .72, .5), 8)
p.tron_xoay((1.99, 4.13, .455), [(.012, 0), (.038, .014), (.046, .042), (.036, .072), (.01, .084)], "vai_len", (*LEN, 0), 18, .06)

# ==================== Tường trái: bàn thờ, tủ lạnh, tủ vải ====================
AY = 1.62
hop((.17, AY, 1.66), (.34, .78, .028), "p_go_do", (.95, .6, .5))
hop((.335, AY, 1.625), (.02, .78, .07), "p_go_do", (.95, .6, .5))
for y in (AY - .3, AY + .3):
    p.van((.13, y, 1.57), .3, .03, .03, (.8, 0, .55), Y, "p_go_do", (.9, .55, .45), venh=0, doan=5)
hop((.05, AY, 1.85), (.02, .25, .32), "p_go_do", (.5, .45, .4))
giay((.0615, AY, 1.85), (0, .205, 0), (0, 0, .273), (1584, 640, 360, 480))
hop((.063, AY, 1.85), (.002, .21, .28), "kinh_ban", (1, 1, 1), .0005)
p.tron_xoay((.19, AY, 1.674), [(.03, 0), (.036, .006), (.05, .04), (.052, .07), (.046, .072)], "su", (.62, .66, .70, 0), 20)
p.tron_xoay((.19, AY, 1.674), [(.045, .06), (.001, .068)], "nen_dat", (.5, .48, .44, 0), 16)
for i in range(7):  # chân hương cũ
    g, r = random.uniform(0, 6.28), random.uniform(.004, .03)
    a = V((.19 + r * math.cos(g), AY + r * math.sin(g), 1.735))
    ong(a, a + V((r * .5 * math.cos(g), r * .5 * math.sin(g), random.uniform(.05, .08))), .0013, "nhua", (.62, .10, .12), 5)
p.tron_xoay((.19, AY + .22, 1.674), [(.03, 0), (.034, .01), (.075, .03), (.08, .034)], "su", (.8, .8, .76, 0), 22)
for a, b, h in ((0, 0, .055), (.035, .02, .05), (-.032, .02, .05), (0, -.036, .05), (.002, .004, .1)):
    p.tron_xoay((.19 + a, AY + .22 + b, 1.674 + h - .024), [(.008, 0), (.025, .009), (.03, .023), (.024, .039), (.006, .046)], "p_cam", (.93, .44, .07, 0), 30, .03)
for d in (-.13, .1):
    p.tron_xoay((.2, AY + d - .05, 1.674), [(.015, 0), (.02, .004), (.022, .03), (.021, .031)], "su", (.8, .8, .78, 0), 14)
do.append(dat("ceramic_vase_01", (.17, AY - .27, 1.674), (0, 0, 0), .42))
for i in range(9):  # cúc vàng, mỗi bông ba lớp cánh
    g = i * 2.4
    r = .02 + .05 * (i / 9) ** .5
    b = V((.17 + r * math.cos(g), AY - .27 + r * 1.2 * math.sin(g), 1.965 + .035 * math.sin(i * 1.7)))
    ong((.17, AY - .27, 1.83), b, .0018, "la", (.20, .36, .14), 6)
    truc = (b - V((.17, AY - .27, 1.80))).normalized()
    n1 = truc.orthogonal().normalized()
    n2 = truc.cross(n1)
    for lop, (nc, dc, ngua) in enumerate(((18, .026, .15), (15, .021, .55), (11, .014, 1.05))):
        for k in range(nc):
            h = math.tau * (k + .5 * lop) / nc + random.uniform(-.08, .08)
            ra_ = (n1 * math.cos(h) + n2 * math.sin(h)) * math.cos(ngua) + truc * math.sin(ngua)
            p.van(b + ra_ * dc * .55 + truc * .002 * lop, dc, .0062, .0009, ra_, truc.lerp(-ra_, .3), "la", (.92, .70 + .08 * random.random(), .10), venh=.0006, bo=.0004, doan=.009)
    p.tron_xoay(b, [(.002, 0), (.005, .004), (.003, .009)], "la", (.72, .48, .06, 0), 10)
for k in range(8):  # lá cúc
    g = k * 1.9
    a = V((.17, AY - .27, 1.86 + .008 * k))
    h = V((math.cos(g), math.sin(g), .35))
    p.van(a + h * .03, .05, .022, .001, h, Z, "la", (.15, .28, .11), venh=.004, bo=.0004, doan=.012)
# Dưới bàn thờ: bình nước 20 lít, dép, chổi
p.tron_xoay((.24, 1.42, 0), [(.13, 0), (.137, .02), (.137, .12), (.13, .13), (.137, .14), (.137, .27), (.12, .32), (.04, .37), (.028, .38), (.028, .41)], "nhua_trong", (.35, .55, .75, 0), 24)
for i, (x, y, g) in enumerate(((.45, .42, .2), (.56, .46, .05), (.98, .34, -.5), (1.04, .5, .9))):
    s = (.16, .30, .42) if i < 2 else (.66, .30, .36)
    h = V((math.sin(g), math.cos(g), 0))
    p.van((x, y, .009), .245, .088, .017, h, Z, "nhua", s, venh=.002, bo=.008, doan=.05)
    n = h.cross(Z)
    dau = V((x, y, .02)) + h * .06
    for m in (-1, 1):
        ong(dau, dau - h * .07 + n * m * .042 + Z * .018, .006, "nhua", [q * .7 for q in s], 8)
        ong(dau - h * .07 + n * m * .042 + Z * .018, dau - h * .1 + n * m * .042 - Z * .002, .006, "nhua", [q * .7 for q in s], 8)
do.append(dat("plastic_crate_02", (.27, 1.80, 0), (0, 0, 92), .74, giu=.8))
for i in range(5):
    p.van((.2 + .035 * i, 1.80, .115), .24, .17, .018 + .004 * (i % 3), (.06, 1, .12), X, "bia", ((.4, .16, .14), (.2, .3, .42), (.6, .55, .4), (.24, .36, .28), (.66, .64, .6))[i], venh=.001, bo=.002, doan=.1)
do.append(dat("rubber_boots", (1.335, .20, 0), (0, 0, 186), .92, ["l"], giu=.3))
do.append(dat("rubber_boots", (1.445, .19, 0), (0, 0, 172), .92, ["r"], giu=.3))
do.append(dat("plastic_broom", (.20, 1.14, .012), (17, 0, 90), 1, giu=.35, tam_day=(0, 0, 0)))
do.append(dat("dustpan", (.24, .86, .0), (0, 0, 74), .85, giu=.6))
do.append(dat("plastic_container", (2.86, 2.95, 0), (0, 0, 90), (.62, .62, .62)))
do.append(dat("cardboard_box_01", (2.88, 3.72, 0), (0, 0, 80), .78, giu=.25))
do.append(dat("wall_clock", (.004, 3.2, 2.12), (0, 0, 90), 1, tam_day=(0, 0, 0), kim={"hours_hand": 29, "minute_hand": -12}))
do.append(dat("power_box_01", (.004, .62, 1.95), (0, 0, 90), .62, ["box", "door"], giu=.4, tam_day=(0, .045, 0)))
# Dây điện nổi
for cho, g, k in (((1.45, .001, .42), 180, "cable_plug_4x"), ((1.268, .001, 1.28), 180, "cable_lightswitch_2"), ((RONG - .001, 2.05, .75), -90, "cable_plug_covered")):
    do.append(dat("modular_electric_cables", cho, (0, 0, g), 1, [k], tam_day="lung"))
for z in (1.41, 2.0, 2.45):
    do.append(dat("modular_electric_cables", (1.268, .001, z), (0, 0, 180), 1, ["cable_straight_long"], tam_day="lung"))
# Kệ quần áo kèm ngăn kéo
do.append(dat("drawer_cabinet", (.26, 2.42, 0), (0, 0, 90), (.70, .98, .87), giu=.7))
for tang, z0c in enumerate((.985, 1.27)):
    for cot in range(3):
        y0c, zc = 2.19 + cot * .235, z0c
        for i in range(random.randint(3, 6)):
            sac = random.choice(((.80, .81, .83), (.32, .42, .58), (.80, .66, .56), (.46, .56, .46), (.88, .84, .72), (.62, .30, .30), (.26, .26, .30)))
            d = random.uniform(.018, .030)
            do_gap(V((.28 + random.uniform(-.01, .01), y0c + random.uniform(-.006, .006), zc)), .30 + random.uniform(-.02, .02), .205, d, sac)
            zc += d
do.append(dat("vintage_suitcase", (.27, 2.44, 1.64), (90, 0, 90), (.98, .9, .72), ["01_bottom", "01_top", "01_clasp", "01_handle"], giu=.6))
# Tủ lạnh cũ
FY = 3.2
TL = (.80, .80, .74)
khoi_bo((.28, FY, .60), (.48, .52, 1.12), "p_tu_lanh", TL, .022)
hop((.527, FY, .60), (.014, .495, 1.09), "nhua", (.30, .30, .29), .003)
khoi_bo((.553, FY, .432), (.04, .515, .782), "p_tu_lanh", TL, .014)
khoi_bo((.553, FY, .996), (.04, .515, .328), "p_tu_lanh", TL, .014)
for z, h in ((.72, .16), (.95, .12)):
    khoi_bo((.592, FY - .21, z), (.012, .024, h), "ton", (.74, .74, .72), .005)
    for dz in (-h * .42, h * .42):
        khoi_bo((.58, FY - .21, z + dz), (.026, .022, .016), "nhua", (.4, .4, .4), .004)
for y in (FY - .2, FY + .2):
    hop((.3, y, .02), (.4, .04, .04), "nhua", (.1, .1, .1))
giay((.5735, FY + .05, 1.0), (0, .17, .004), (0, -.004, .235), (1584, 0, 464, 640), cong=.006)
for d, s in ((.05, (.72, .12, .10)), (-.13, (.14, .42, .24))):
    p.van((.576, FY + d, 1.105 if d > 0 else .72), .03, .03, .008, Z, X, "nhua", s, venh=0, bo=.003, doan=5)
# Bếp
hop((1.0, 5.31, .76), (1.86, .56, .045), "p_men", (.95, .95, .93))
for x in (.09, .98, 1.91):
    hop((x, 5.31, .37), (.05, .54, .74), "p_men", (.9, .9, .88))
giay_men = lambda u, v: (V((u, SAU - .008, v)), (.94, .94, .92, 0), (u / .6, v / .6))  # noqa: E731
mat_luoi(p, giay_men, [0, 1.94], [.78, 1.45], "p_men", -Y)
khoi_bo((.48, 5.3, .818), (.64, .35, .058), "p_inox", (.70, .70, .70), .010)
for x in (.33, .63):
    p.tron_xoay((x, 5.31, .845), [(.05, 0), (.055, .012), (.04, .02)], "sat", (.2, .2, .2, 0), 18)
    for i in range(4):
        g = i * math.pi / 2 + .78
        p.van((x + .065 * math.cos(g), 5.31 + .065 * math.sin(g), .862), .08, .006, .008, (math.cos(g), math.sin(g), 0), Z, "sat", (.3, .3, .3), venh=0, doan=5)
    ong((x, 5.13, .815), (x, 5.105, .815), .018, "nhua", (.08, .08, .08), 14)
do.append(dat("pot_enamel_01", (.33, 5.31, .868), (0, 0, 12), .95, giu=.5))
do.append(dat("vintage_electric_kettle", (.65, 5.31, .868), (0, 0, 200), .72, giu=.5))
p.tron_xoay((.95, 5.3, .783), [(.10, 0), (.108, .004), (.115, .02), (.118, .06), (.118, .15), (.121, .153), (.121, .160), (.116, .166), (.10, .184), (.07, .198), (.03, .205), (.028, .222), (.012, .226)], "p_inox", (.86, .84, .80, 0), 48)  # nồi cơm
khoi_bo((.95, 5.183, .85), (.055, .014, .075), "nhua", (.42, .08, .08), .005)
for i in range(4):  # bát úp
    p.tron_xoay((1.24 + .012 * (i % 2), 5.3, .785 + i * .02), [(.058, 0), (.05, .025), (.025, .045), (.024, .05)], "su", (.80, .82, .84, 0), 40)
do.append(dat("wooden_cutting_board", (1.60, 5.24, .783), (0, 0, 6), .86, giu=.5))
do.append(dat("fish_knife", (1.52, 5.18, .826), (0, 90, 28), 1.1))
do.append(dat("yellow_onion", (1.66, 5.29, .818), (0, 0, 0), .95, giu=.4))
do.append(dat("yellow_onion", (1.74, 5.24, .818), (0, 70, 60), .85, giu=.4))
do.append(dat("lemon", (1.64, 5.19, .845), (90, 0, 40), .7, giu=.4, tam_day=(0, 0, 0)))
do.append(dat("modified_thermos", (1.83, 5.46, .783), (0, 0, 150), 1.05, giu=.5))
do.append(dat("brass_pan_01", (1.22, 5.585, 1.235), (90, 0, 0), .8, giu=.6, tam_day=(0, 0, 0)))
for i, (h, s) in enumerate(((.24, (.32, .08, .03)), (.2, (.62, .46, .14)), (.16, (.8, .8, .8)))):
    p.tron_xoay((1.38 + i * .075, 5.5, .783), [(.028, 0), (.03, h * .6), (.012, h * .85), (.013, h)], "nhua", (*s, 0), 14)
do.append(dat("propane_tank", (.36, 5.32, 0), (0, 0, 20), .98))
ong((.36, 5.32, .5), (.5, 5.42, .74), .008, "nhua", (.55, .25, .08), 8)
do.append(dat("all_purpose_cleaner", (1.14, 5.36, 0), (0, 0, 20), .95, giu=.5))
do.append(dat("bleach_bottle", (1.28, 5.42, 0), (0, 0, -30), 1, giu=.5))
do.append(dat("plastic_bottle_gallon", (1.46, 5.36, 0), (0, 0, 60), 1.05, giu=.3))
do.append(dat("plastic_bottle_gallon", (1.68, 5.40, 0), (0, 0, 110), 1.05, giu=.3))
do.append(dat("trashbag", (2.16, 5.36, 0), (0, 0, 40), .62, giu=.8))
do.append(dat("wooden_spoon", (.86, 5.585, 1.30), (90, 0, 0), 1, giu=.3, tam_day=(0, 0, 0)))
# Kệ gia vị, chảo treo
hop((.75, 5.5, 1.62), (1.1, .16, .02), "p_go_ep", (.85, .72, .55))
for i in range(6):
    s = random.choice(((.7, .16, .1), (.74, .62, .2), (.3, .5, .3), (.7, .7, .66)))
    h = random.uniform(.09, .17)
    p.tron_xoay((.3 + i * .16, 5.5, 1.63), [(.035, 0), (.036, h * .8), (.03, h * .85), (.032, h)], "nhua", (*s, 0), 16)
# Cửa nhà vệ sinh bằng nhựa
hop((2.8, SAU + .06, .005), (.7, .14, .05), "xi_mang", (.6, .6, .58))
khoi_bo((2.8, SAU + .04, .98), (.69, .03, 1.96), "p_nham", (.42, .60, .72), .006)
for z in (.55, 1.4):
    khoi_bo((2.8, SAU + .022, z), (.5, .016, .62), "p_nham", (.48, .66, .78), .007)
p.tron_xoay((2.53, SAU - .0, .95), [(.022, -.02), (.028, 0), (.022, .02)], "ton", (.7, .68, .6, 0), 14)

# ==================== Tường phải, dây phơi ====================
KH = V((RONG - .012, 3.1, 1.86))
for m in (-1, 1):
    p.van(KH + Z * m * .211, .62, .028, .024, Y, X, "p_go_do", (.8, .6, .45), venh=0, bo=.006, doan=.1)
    p.van(KH + Y * m * .296, .40, .028, .024, Z, X, "p_go_do", (.8, .6, .45), venh=0, bo=.006, doan=.1)
hop(KH, (.012, .60, .43), "bia", (.5, .42, .3))
giay(KH - X * .0075, (0, -.56, 0), (0, 0, .394), (0, 0, 1024, 720))
giay((RONG - .008, 4.55, 1.42), (0, -.46, .02), (0, .02, .46), (0, 1120, 900, 900), cong=.014)
# Quạt treo tường
QT = V((RONG - .25, 2.2, 2.2))
hop((RONG - .03, 2.2, 2.12), (.05, .12, .18), "nhua", (.70, .72, .72))
ong((RONG - .04, 2.2, 2.14), QT, .018, "nhua", (.70, .72, .72))
hq = V((-1, .25, -.25)).normalized()
ng, tr = hq.cross(Z).normalized(), None
tr = ng.cross(hq)
for lop, r in ((.0, .17), (.05, .195), (.10, .17)):
    vong = [QT + hq * (.05 + lop) + (ng * math.cos(math.tau * i / 28) + tr * math.sin(math.tau * i / 28)) * r for i in range(29)]
    for a, b in zip(vong, vong[1:]):
        ong(a, b, .0035, "ton", (.7, .7, .7), 5)
for i in range(28):
    d = ng * math.cos(math.tau * i / 28) + tr * math.sin(math.tau * i / 28)
    q = [QT + hq * .165 + d * .035, QT + hq * .15 + d * .17, QT + hq * .10 + d * .195, QT + hq * .05 + d * .17]
    for a, b in zip(q, q[1:]):
        ong(a, b, .0014, "ton", (.7, .7, .7), 4)
for i in range(3):
    g = math.tau * i / 3
    d, e = ng * math.cos(g) + tr * math.sin(g), -ng * math.sin(g) + tr * math.cos(g)
    p.van(QT + hq * .1 + d * .09, .13, .1, .004, d, hq + e * .5, "nhua", (.24, .48, .66), venh=0, bo=.001, doan=5)
p.van(QT + hq * .1, .06, .06, .06, hq, tr, "nhua", (.70, .72, .72), venh=0, bo=.02, doan=5)


def moc(tam, ngang, sac=(.2, .4, .6)):
    tam, ngang = V(tam), V(ngang).normalized()
    for m in (-1, 1):
        ong(tam + Z * .035, tam + ngang * m * .19 - Z * .045, .0045, "nhua", sac, 10)
    ong(tam - ngang * .19 - Z * .045, tam + ngang * .19 - Z * .045, .003, "nhua", sac, 8)
    vong = [tam + Z * .035, tam + Z * .085, tam + Z * .105 + ngang * .018, tam + Z * .13 + ngang * .012, tam + Z * .138 - ngang * .008, tam + Z * .125 - ngang * .022]
    for a, b in zip(vong, vong[1:]):
        ong(a, b, .0022, "ton", (.7, .7, .7), 8)


for y in (1.18, 1.5):
    hop((RONG - .02, y, 1.83), (.02, .02, .05), "ton", (.6, .6, .6))
moc((RONG - .11, 1.18, 1.72), Y)
do.append(ao("ao_khoac", (RONG - .11, 1.18, 1.735), Y, "p_bo", (.72, .78, .70), dai=.70, tay=.50, rong=.27, ho=.03, khung=80))
ong((.0, 4.8, 2.28), (RONG, 4.8, 2.28), .004, "nhua", (.7, .3, .2), 8)
for i, (x, g, sac, vl, tay_) in enumerate(((.52, .95, (.86, .86, .83), "p_thun", .16), (1.0, 1.15, (.36, .50, .66), "p_thun", .16), (1.46, .85, (.92, .80, .78), "p_ca_ro", .48))):
    ng_ = V((math.cos(g), math.sin(g), 0))
    moc((x, 4.8, 2.145), ng_, ((.2, .4, .6), (.7, .3, .3), (.8, .8, .8))[i])
    do.append(ao(f"ao_{i}", (x, 4.8, 2.16), ng_, vl, sac, dai=.60, tay=tay_, khung=60 if tay_ < .3 else 80))


def khan0(s, t):
    v = 1.25 * t - .56
    y = 4.8 + (.009 if v > 0 else -.009) * min(1, abs(v) / .012)
    return V((1.90 + .37 * s, y + .05 * math.sin(s * 15 + 1.5 * v) * abs(v) ** .7, 2.286 - abs(v)))


khan = tam_vai("khan", khan0, 30, 90, (.40, 1.25), "p_khan", lambda q: 1.0 if q.z > 2.27 else 0.0, [], o_uv=.45, khung=34, no=.05, gap=.4, tu_cham=True)
def mau_khan(q):
    k = q[2] - 1.60
    soc = .02 < k < .045 or .06 < k < .07 or .085 < k < .11
    return (.88, .84, .76) if soc else (.36, .52, .60)


do.append(xong_vai(khan, mau_khan, day=.005, giu=.45))
# Mũ bảo hiểm nửa đầu trên móc
hop((RONG - .03, 1.62, 1.72), (.06, .02, .02), "ton", (.6, .6, .6))
MU = V((RONG - .15, 1.68, 1.5))
ds_mu = [(.118, .006), (.124, 0), (.133, .004), (.1365, .03)] + [(.1365 * math.cos(a), .05 + .138 * math.sin(a)) for a in (i * math.pi / 2 / 14 for i in range(14))] + [(.004, .188)]
p.tron_xoay(MU, ds_mu, "p_mu", (.70, .64, .50, 0), 56)
p.tron_xoay(MU, [(.1375, .018), (.1395, .022), (.1395, .034), (.1375, .038)], "nhua", (.08, .08, .09, 0), 56)
for i in range(13):  # lưỡi trai cong
    g = math.pi + (i - 6) * .13
    h = V((math.cos(g), math.sin(g), -.22))
    p.van(MU + V((math.cos(g), math.sin(g), 0)) * .165 + Z * .040, .075 - .0012 * (i - 6) ** 2, .024, .004, h, Z, "nhua", (.09, .09, .10), venh=0, bo=.001, doan=.02)
quai = [MU + V((.02 * math.sin(i), .125 * math.cos(math.pi * i / 12), .02 - .11 * math.sin(math.pi * i / 12) ** .8)) for i in range(13)]
for a, b in zip(quai, quai[1:]):
    p.van((a + b) / 2, (b - a).length + .003, .015, .0025, b - a, X, "p_bo", (.35, .35, .38), venh=0, bo=.0008, doan=1)
p.van(quai[7], .03, .024, .008, quai[8] - quai[7], X, "nhua", (.07, .07, .08), venh=0, bo=.002, doan=1)
# Ổ cắm, dây
ong((1.45, .045, .42), (1.55, .06, .01), .004, "nhua", (.1, .1, .1), 8)
ong((1.55, .06, .01), (2.85, .06, .01), .004, "nhua", (.1, .1, .1), 6)

# ==================== Hẻm trước cửa ====================
mat_luoi(p, lambda u, v: (V((u, v, -.12)), (*[.75 + .15 * nhieu((u, v, 0), 2)] * 3, 0), (u / 1.8, v / 1.8)), chia(-6, 9, .5), chia(-2.6, -.14, .4), "p_be_tong", Z)
mat_luoi(p, lambda u, v: (V((u, -2.6, v)), (*[q * (.8 + .2 * nhieu((u, v, 5), 1)) * (.75 + .1 * v) for q in (.72, .68, .56)], 0), (u / 1.8, v / 1.8)), chia(-6, 9, .4), chia(-.12, 2.7, .3), "p_tuong_hem", Y)
mat_luoi(p, lambda u, v: (V((u, v, 2.72 - .1 * (v + 2.2) + .02 * math.sin(u * math.tau / .2))), (.40, .30, .26, 0), (u, v)), chia(-6, 9, .05), [-4.5, -2.2], "p_ton", Z)
do.append(dat("rollershutter_door", (3.45, -2.50, -.12), (0, 0, 180), 1))
do.append(dat("exterior_aircon_unit", (2.1, -2.42, 1.62), (0, 0, 180), .9, ["rusted"], giu=.6))
do.append(dat("metal_trash_can", (2.55, -2.2, -.12), (0, 0, 60), .8, ["rust", "rust_handle_left", "rust_handle_right"]))
do.append(dat("plastic_crate_03", (.95, -2.35, -.12), (0, 0, 10), 1, giu=.4))
do.append(dat("plastic_crate_03", (.98, -2.36, .13), (0, 0, -7), 1, giu=.4))
do.append(dat("potted_plant_02", (1.55, -2.25, -.12), (0, 0, 80), 1, ["leaves", "pot"], giu=.6))
do.append(dat("potted_plant_02", (.92, -2.33, .36), (0, 0, 200), .7, ["leaves", "pot"], giu=.5))

for o in [x for x in bpy.data.objects if x.type == "MESH" and x not in do]:
    bpy.data.objects.remove(o)  # khối cản lúc mô phỏng
vat = p.tao()
print("TAM_GIAC do", sum(len(f.vertices) - 2 for o in do for f in o.data.polygons), len(do))
xuat("phong_tro", [vat, *do])

# ==================== Máy ảnh trên nóc tủ lạnh (rời, vì nhặt được) ====================
xuat("may_anh_han", [dat("Camera_01", (0, 0, 0), (0, 0, 0), 1.0, tam_day=(0, 0, 0))])

# ==================== Va chạm ====================
vc = []


def khoi(x0, x1, y0, y1, a, b):
    me = bpy.data.meshes.new("vc")
    me.from_pydata([(x0, y0, a), (x1, y0, a), (x1, y1, a), (x0, y1, a), (x0, y0, b), (x1, y0, b), (x1, y1, b), (x0, y1, b)], [],
                   [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)])
    o = bpy.data.objects.new(f"vc_{len(vc):02d}-convcolonly", me)
    bpy.context.scene.collection.objects.link(o)
    vc.append(o)


khoi(-.3, RONG + .3, -.3, SAU + .3, -.3, 0)
khoi(-.3, 0, -.3, SAU + .3, 0, 3.2)
khoi(RONG, RONG + .3, -.3, SAU + .3, 0, 3.2)
khoi(-.3, RONG + .3, -.3, 0, 0, 3.2)
khoi(-.3, RONG + .3, SAU, SAU + .3, 0, 3.2)
khoi(2.40, RONG, BY0, BY1 + .03, 0, .5)
khoi(1.72, 2.98, 0, .66, 0, .75)
khoi(2.06, 2.62, .66, 1.24, 0, .45)
khoi(1.88, 2.26, 3.84, 4.2, 0, .5)
khoi(0, .53, 2.02, 2.82, 0, 1.6)
khoi(0, .57, 2.93, 3.47, 0, 1.16)
khoi(0, 1.95, 5.02, SAU, 0, .8)
khoi(0, .40, 1.26, 2.0, 0, .4)
xuat("phong_tro_va_cham", vc)
