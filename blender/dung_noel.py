"""Đồ Giáng sinh cho Title Screen và poster: cây thông treo đèn (cay_noel), vòng lá thông nơ đỏ (vong_noel), hộp quà (qua_noel).
Lá kim là lưới thật, tuyết đọng bằng màu đỉnh. Xuất game/models/tu_dung/do_noel.glb. Vật liệu bong_* là bóng đèn, man_tieu_de.gd điều khiển.
blender -b --factory-startup -P blender/dung_noel.py [-- <ảnh thử.png>]
"""
import math
import sys
from pathlib import Path

import bpy
import numpy as np
from mathutils import Matrix
from mathutils import Vector as V

GOC = Path(__file__).resolve().parents[1]
ANH = sys.argv[-1] if "--" in sys.argv else ""
bpy.ops.wm.read_factory_settings(use_empty=True)
canh = bpy.context.scene
r = np.random.default_rng(24)


def vl(ten, mau, nham=.6, kim=0., sang=0., dinh=False):
    m = bpy.data.materials.new(ten)
    m.use_nodes = True
    n = next(x for x in m.node_tree.nodes if x.type == "BSDF_PRINCIPLED")
    n.inputs["Base Color"].default_value = (*mau, 1)
    n.inputs["Roughness"].default_value = nham
    n.inputs["Metallic"].default_value = kim
    if sang:
        n.inputs["Emission Color"].default_value = (*mau, 1)
        n.inputs["Emission Strength"].default_value = sang
    if dinh:
        a = m.node_tree.nodes.new("ShaderNodeVertexColor")
        a.layer_name = "Mau"
        m.node_tree.links.new(a.outputs[0], n.inputs["Base Color"])
    return m


LA = vl("la_kim", (1, 1, 1), .75, dinh=True)
GO = vl("go_canh", (.055, .035, .022), .9)
DO, VANG, XANH = vl("chau_do", (.42, .012, .015), .22, .35), vl("chau_vang", (.62, .36, .08), .25, .9), vl("chau_xanh", (.02, .20, .09), .22, .5)
NO = vl("no_do", (.40, .012, .016), .65)
GIAY = vl("giay_nau", (.27, .165, .085), .85)
DAY = vl("day_den", (.008, .02, .012), .6)
TUYET = vl("tuyet_dong", (.80, .86, .94), .8)
BONG = [vl("bong_do", (1, .05, .03), .3, sang=3), vl("bong_xanh", (.05, 1, .22), .3, sang=3), vl("bong_vang", (1, .55, .12), .3, sang=3), vl("bong_tat", (.05, .05, .055), .2)]


class Khoi:
    def __init__(s):
        s.v, s.f, s.m, s.n = [], [], [], 0

    def them(s, v, f, mau=None):
        v = np.asarray(v, float)
        s.v.append(v)
        s.f.append(np.asarray(f, int) + s.n)
        s.m.append(np.ones((len(v), 3)) if mau is None else mau)
        s.n += len(v)

    def ra(s, ten, vatlieu, muot=False, cha=None):
        me = bpy.data.meshes.new(ten)
        me.from_pydata(np.concatenate(s.v).tolist(), [], np.concatenate(s.f).tolist())
        c = np.concatenate(s.m)
        me.color_attributes.new("Mau", "FLOAT_COLOR", "POINT").data.foreach_set("color", np.c_[c, np.ones(len(c))].astype(np.float32).ravel())
        me.materials.append(vatlieu)
        if muot:
            me.shade_smooth()
        o = bpy.data.objects.new(ten, me)
        canh.collection.objects.link(o)
        o.parent = cha
        return o


def chuan(x):
    return x / np.maximum(np.linalg.norm(x, axis=-1, keepdims=True), 1e-9)


def la_kim(k, p, q, day=300, dai=.042, tuyet=.26):
    """Lá kim mọc quanh cành từ p tới q."""
    p, q = np.array(p, float), np.array(q, float)
    l = np.linalg.norm(q - p)
    n = max(4, int(l * day))
    t = r.random(n)
    d = (q - p) / l
    g = p + (q - p) * t[:, None]
    x = chuan(r.normal(size=(n, 3)) - 0)
    x = chuan(x - (x @ d)[:, None] * d)
    h = chuan(d * r.uniform(.5, .95, (n, 1)) + x * .8 + np.array([0, 0, .12]))
    L = dai * r.uniform(.7, 1.15, (n, 1)) * (1 - .35 * t[:, None])
    b = chuan(np.cross(h, r.normal(size=(n, 3)))) * .0026
    v = np.stack([g - b, g + b, g + h * L], 1).reshape(-1, 3)
    xanh = np.array([.016, .092, .034]) * r.uniform(.6, 1.5, (n, 1)) + np.array([.012, .012, 0]) * r.random((n, 1))
    trang = np.clip((x[:, 2] - .25) * 2.2, 0, 1) * (r.random(n) < tuyet) * r.uniform(.6, 1, n)
    mau = xanh * (1 - trang[:, None]) + np.array([.78, .85, .93]) * trang[:, None]
    k.them(v, np.arange(n * 3).reshape(-1, 3), np.repeat(mau, 3, 0) * np.tile(np.array([[.6], [.6], [1.15]]), (n, 1)))


def ong(k, ds, bk, canh_=6):
    ds = [np.array(p, float) for p in ds]
    v, f = [], []
    for i, p in enumerate(ds):
        d = chuan(ds[min(i + 1, len(ds) - 1)] - ds[max(i - 1, 0)])
        a = chuan(np.cross(d, [.13, .2, 1] if abs(d[2]) < .9 else [1, .2, 0]))
        b = np.cross(d, a)
        R = bk[i] if hasattr(bk, "__len__") else bk
        v += [p + R * (a * math.cos(6.2832 * j / canh_) + b * math.sin(6.2832 * j / canh_)) for j in range(canh_)]
    for i in range(len(ds) - 1):
        f += [[i * canh_ + j, i * canh_ + (j + 1) % canh_, (i + 1) * canh_ + (j + 1) % canh_, (i + 1) * canh_ + j] for j in range(canh_)]
    k.them(v, f)


def cau(tam, bk, vatlieu, cha, ten, det=1.):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=24, ring_count=14, radius=bk, location=tam)
    o = bpy.context.object
    o.scale.z = det
    o.name = ten
    o.data.materials.append(vatlieu)
    o.data.shade_smooth()
    o.parent = cha
    return o


def rong(ten, x):
    o = bpy.data.objects.new(ten, None)
    canh.collection.objects.link(o)
    o.location.x = x
    return o


# ---------- Cây thông: thưa và hơi xiêu, không phải cây trong trung tâm thương mại ----------
cay = rong("cay_noel", 0)
CAO, RONG = 2.7, .98
la, go = Khoi(), Khoi()
ong(go, [(0, 0, 0), (.01, 0, .9), (.03, .01, 1.8), (.05, .0, CAO)], [.05, .04, .022, .006], 10)
dau_canh = []
for z in np.arange(.38, CAO - .10, .09):
    k_ = 1 - (z - .38) / (CAO - .38)
    bk = RONG * k_ ** .85 + .05
    so = int(7 + 9 * k_)
    for i in range(so):
        if r.random() < .06:
            continue  # cành gãy
        a = 6.2832 * (i + r.uniform(-.3, .3)) / so + z * 2.4
        L = bk * r.uniform(.80, 1.08)
        g = np.array([.03 * z / CAO, 0, z + r.uniform(-.03, .03)])
        h = np.array([math.cos(a), math.sin(a), 0])
        ds = [g + h * L * t + np.array([0, 0, .10 * t - .30 * k_ * t * t]) for t in np.linspace(0, 1, 5)]
        ong(go, ds, np.linspace(.009, .002, 5), 5)
        for p, q in zip(ds, ds[1:]):
            la_kim(la, p, q)
        ben = np.cross(h, [0, 0, 1])
        for t in np.linspace(.28, .95, max(2, int(L * 9))):
            for s in (-1, 1):
                i0 = min(3, int(t * 4))
                p = ds[i0] + (ds[i0 + 1] - ds[i0]) * (t * 4 - i0)
                q = p + (h * .62 + ben * s * .8 + np.array([0, 0, -.10])) * L * .34 * (1.12 - t) * r.uniform(.8, 1.2)
                la_kim(la, p, q)
        dau_canh.append((ds[-1], a, z))
for _ in range(9):  # ngọn
    a = r.random() * 6.28
    la_kim(la, (.045, 0, CAO - .22), (.05 + .05 * math.cos(a), .05 * math.sin(a), CAO - .02), 300)
la.ra("cay_la", LA, cha=cay)
go.ra("cay_go", GO, True, cay)
kd = [x for x in dau_canh if x[2] < CAO - .3]
for j, i in enumerate(r.choice(len(kd), 46, False)):
    p, a, z = kd[i]
    bk = r.uniform(.030, .046)
    cau(tuple(p + np.array([math.cos(a), math.sin(a), 0]) * -.03 + np.array([0, 0, -bk - .018])), bk, (DO, DO, DO, VANG, XANH)[j % 5], cay, f"chau_{j}")
# Dây đèn quấn xoắn, vài bóng đã chết
day = Khoi()
ds = []
for t in np.linspace(0, 1, 420):
    z = .45 + (CAO - .68) * t
    k_ = 1 - (z - .38) / (CAO - .38)
    a = t * 6.2832 * 6.5
    bk = (RONG * k_ ** .85 + .05) * (.93 + .03 * math.sin(t * 210))
    ds.append(np.array([.03 * z / CAO + bk * math.cos(a), bk * math.sin(a), z - .17 * k_ + .02 * math.sin(t * 190)]))
ong(day, ds, .0028, 4)
day.ra("cay_day", DAY, cha=cay)
so = 0
for i in range(4, 420, 5):
    cau(tuple(ds[i] + r.normal(0, .006, 3)), .0125, BONG[3] if r.random() < .12 else BONG[so % 3], cay, f"den_{i}", 1.5)
    so += 1
# Ngôi sao thiếc, lệch một bên
me = bpy.data.meshes.new("sao")
v = [(0, -.022, 0), (0, .022, 0)] + [((.125 if i % 2 == 0 else .052) * math.sin(i * math.pi / 5), 0, (.125 if i % 2 == 0 else .052) * math.cos(i * math.pi / 5)) for i in range(10)]
me.from_pydata(v, [], [(0, 2 + i, 2 + (i + 1) % 10) for i in range(10)] + [(1, 2 + (i + 1) % 10, 2 + i) for i in range(10)])
me.materials.append(vl("sao_vang", (.80, .48, .12), .3, .9))
sao = bpy.data.objects.new("sao", me)
canh.collection.objects.link(sao)
sao.parent = cay
sao.location = (.06, 0, CAO + .09)
sao.rotation_euler = (0, math.radians(14), 0)


def no(cha, tam, co):
    """Nơ vải đỏ: hai vòng, hai đuôi."""
    k = Khoi()
    for s in (-1, 1):
        for kieu in (0, 1):
            ds = []
            for t in np.linspace(0, 1, 13):
                if kieu == 0:
                    a = t * 2 * math.pi
                    ds.append((s * (1 - math.cos(a)) * .55, -.16 * math.sin(a / 2), .30 * math.sin(a) + .10 * (1 - math.cos(a))))
                else:
                    ds.append((s * (.10 + .48 * t), -.06 - .05 * math.sin(t * 7), -1.25 * t))
            rg = .17
            v = []
            for x, y, z in ds:
                v += [(x, y - .02, z - rg * (1 if kieu == 0 else .4)), (x + (0 if kieu == 0 else s * .22), y + .05, z + rg * (1 if kieu == 0 else .4))]
            k.them(np.array(v) * co + np.array(tam), [[2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2] for i in range(12)])
    o = k.ra("no", NO, True, cha)
    s_ = o.modifiers.new("d", "SOLIDIFY")
    s_.thickness = .004
    cau(tuple(np.array(tam) + np.array([0, -.10 * co, .02 * co])), .15 * co, NO, cha, "no_nut")


# ---------- Vòng lá thông treo cửa ----------
vong = rong("vong_noel", 3)
la, go = Khoi(), Khoi()
for i in range(150):
    a = 6.2832 * i / 150 + r.uniform(-.03, .03)
    b = a + r.uniform(.22, .36)
    R1, R2 = .24 + r.uniform(-.03, .03), .24 + r.uniform(-.06, .075)
    la_kim(la, (R1 * math.cos(a), r.uniform(-.05, .0), R1 * math.sin(a)), (R2 * math.cos(b), r.uniform(-.08, .0), R2 * math.sin(b)), 420, .032, .4)
la.ra("vong_la", LA, cha=vong)
for i in range(17):
    a = 6.2832 * i / 17 + .2
    if abs(math.sin(a) + 1) < .12:
        continue
    for _ in range(3):
        cau((.24 * math.cos(a) + r.normal(0, .016), -.075 + r.normal(0, .006), .24 * math.sin(a) + r.normal(0, .016)), .0125, DO, vong, f"qua_{i}")
no(vong, (0, -.08, -.235), .13)

# ---------- Hộp quà giấy nâu, ruy băng đỏ ----------
qua = rong("qua_noel", 5)
for i, (x, y, rx, ry, cao, xoay) in enumerate(((-.05, -.05, .42, .34, .27, .2), (.42, .10, .26, .26, .20, -.5), (-.02, -.06, .24, .20, .15, .7))):
    z0 = .27 if i == 2 else 0
    hop = bpy.data.objects.new(f"hop_{i}", None)
    canh.collection.objects.link(hop)
    hop.parent = qua
    hop.matrix_local = Matrix.Translation((x, y, z0)) @ Matrix.Rotation(xoay, 4, "Z")
    for co, tam, m in (((rx, ry, cao), (0, 0, cao / 2), GIAY), ((rx + .004, .035, cao + .004), (0, 0, cao / 2), NO), ((.035, ry + .004, cao + .004), (0, 0, cao / 2), NO), ((rx * .97, ry * .97, .014), (0, 0, cao + .005), TUYET)):
        if m == TUYET and i == 0:
            continue
        bpy.ops.mesh.primitive_cube_add(size=1, location=tam)
        o = bpy.context.object
        o.scale = co
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
        q = o.modifiers.new("v", "BEVEL")
        q.width, q.segments = .005, 3
        o.data.materials.append(m)
        o.data.shade_smooth()
        o.parent = hop
    if i:
        no(hop, (0, 0, cao + .035), .08)

if ANH:
    canh.render.engine = "BLENDER_EEVEE"
    canh.render.resolution_x, canh.render.resolution_y = 1400, 800
    for cho, w in (((-3, -5, 5), 500), ((6, -4, 3), 300)):
        l = bpy.data.lights.new("d", "AREA")
        l.energy, l.size = w, 1
        q = bpy.data.objects.new("d", l)
        canh.collection.objects.link(q)
        q.location = cho
        q.rotation_euler = (V((2, 0, 1)) - V(cho)).to_track_quat("-Z", "Y").to_euler()
    k = bpy.data.objects.new("k", bpy.data.cameras.new("k"))
    canh.collection.objects.link(k)
    canh.camera = k
    k.location = (2.2, -9, 1.5)
    k.rotation_euler = (math.radians(89), 0, 0)
    k.data.lens = 46
    canh.render.filepath = ANH
    bpy.ops.render.render(write_still=True)
    for o in [o for o in canh.objects if o.type in ("LIGHT", "CAMERA")]:
        bpy.data.objects.remove(o)
# Gộp các quả châu, bóng cùng vật liệu để nhẹ máy
for cha in (cay, vong):
    for m in (DO, VANG, XANH, NO, *BONG):
        ds = [o for o in cha.children if o.type == "MESH" and o.data.materials[:1] == [m] and not o.modifiers]
        if len(ds) > 1:
            bpy.ops.object.select_all(action="DESELECT")
            for o in ds:
                o.select_set(True)
            bpy.context.view_layer.objects.active = ds[0]
            bpy.ops.object.join()
            ds[0].name = m.name
bpy.ops.export_scene.gltf(filepath=str(GOC / "game/models/tu_dung/do_noel.glb"), export_apply=True, export_vertex_color="ACTIVE", export_all_vertex_colors=True)
print("TAM GIAC", sum(len(o.data.polygons) for o in canh.objects if o.type == "MESH"))
