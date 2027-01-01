"""Hai bàn tay Hạ An cho cảnh thắp hương: cầm ba nén hương, cầm bật lửa, chắp tay khấn.
Từ mẫu người CC0 (Human Base Meshes, Dan Ulrich): gắn khớp ngón, bẻ dáng, thêm tay áo len, xuất game/models/tu_dung/tay_an.glb.
Mỗi dáng một mesh, gốc ở chỗ cầm; trong Godot: +Y dọc theo nén hương, +Z về phía cánh tay (phía người chơi).
blender -b --factory-startup -P blender/dung_tay_an.py [-- <tiền tố ảnh thử>]
"""
import math
import sys
from pathlib import Path

import bmesh
import bpy
import numpy as np
from mathutils import Matrix, noise
from mathutils import Vector as V
from mathutils.bvhtree import BVHTree

GOC = Path(__file__).resolve().parents[1]
ANH = sys.argv[-1] if "--" in sys.argv else ""
bpy.ops.wm.read_factory_settings(use_empty=True)
with bpy.data.libraries.load(str(GOC / "blender/nguon/dau_nguoi/tay_nu.blend")) as (a, b):
    b.objects = a.objects
goc = b.objects[0].data
X0 = np.array([v.co for v in goc.vertices])
MAT = [tuple(f.vertices) for f in goc.polygons]
CAY = BVHTree.FromPolygons([V(p) for p in X0], MAT)

# Khớp đo trên lưới (y, z); x lấy giữa bề dày bàn tay
DO = {"cai": [(-.060, .846), (-.098, .825), (-.121, .809), (-.143, .794)], "tro": [(-.092, .787), (-.1125, .757), (-.124, .739), (-.133, .724)],
      "giua": [(-.073, .783), (-.089, .742), (-.098, .719), (-.105, .701)], "ap": [(-.053, .782), (-.0625, .740), (-.068, .7165), (-.072, .698)],
      "ut": [(-.034, .783), (-.030, .748), (-.028, .728), (-.027, .708)]}


def giua_tay(y, z):
    a_, c = CAY.ray_cast(V((1, y, z)), V((-1, 0, 0)))[0], CAY.ray_cast(V((0, y, z)), V((1, 0, 0)))[0]
    return V(((a_.x + c.x) / 2, y, z)) if a_ and c else None


KHOP = {}
for ten, ds in DO.items():
    ds = [giua_tay(*p) or V((.40, *p)) for p in ds]
    ds[-1] = ds[-2] + (ds[-1] - ds[-2]).normalized() * ((ds[-1] - ds[-2]).length)
    KHOP[ten] = ds
CO = giua_tay(-.025, .862)
LONG = (KHOP["tro"][0] - CO).cross(KHOP["ut"][0] - CO).normalized()  # hướng lòng bàn tay
if LONG.x > 0:
    LONG = -LONG

# ---------- Trọng số: xa xương nào gần thì theo xương đó, khớp nối mềm ----------
XUONG = [("tay", CO, KHOP["giua"][0])] + [(f"{t}{k}", p[k], p[k + 1]) for t, p in KHOP.items() for k in range(3)]
TEN = [x[0] for x in XUONG]


def cach_doan(P, a_, c):
    a_, c = np.array(a_), np.array(c)
    t = np.clip(((P - a_) @ (c - a_)) / ((c - a_) @ (c - a_)), 0, 1)
    return np.linalg.norm(P - (a_ + t[:, None] * (c - a_)), axis=1)


def trong_so():
    """Chọn ngón theo khoảng cách, rồi chia dọc ngón bằng vị trí so với các khớp."""
    W = np.zeros((len(X0), len(XUONG)))
    d = np.stack([np.min([cach_doan(X0, p[k], p[k + 1]) for k in range(3)], 0) for p in KHOP.values()], 1)
    d_tay = np.min([cach_doan(X0, CO, p[0]) for t, p in KHOP.items()] + [cach_doan(X0, CO, CO + (CO - KHOP["giua"][0]) * 3)], 0)
    ngon = np.argmin(d, 1)
    for i, (t, p) in enumerate(KHOP.items()):
        c = ngon == i
        P = X0[c]
        doc = [(np.array(p[k + 1]) - np.array(p[k])) / (p[k + 1] - p[k]).length for k in range(3)]
        mem = [.014 if t == "cai" else .010, .0055, .0045]
        muc = []  # đã qua khớp k bao nhiêu
        for k in range(3):
            huong = doc[k] + (doc[k - 1] if k else (np.array(p[0]) - np.array(CO)) / (p[0] - CO).length)
            huong /= np.linalg.norm(huong)
            x = np.clip(((P - np.array(p[k])) @ huong) / mem[k] * .5 + .5, 0, 1)
            muc.append(x * x * (3 - 2 * x))
        gan = np.clip((d_tay[c] - .0) / np.maximum(d[c, i], 1e-4), 0, 1) if t == "cai" else 1
        w0 = muc[0] * gan
        w1, w2 = np.minimum(muc[1], w0), np.minimum(muc[2], w0)
        cot = 1 + 3 * i
        W[c, cot + 2] = w2
        W[c, cot + 1] = np.clip(w1 - w2, 0, 1)
        W[c, cot] = np.clip(w0 - w1, 0, 1)
        W[c, 0] = 1 - w0
    ke = [[] for _ in X0]  # làm mượt theo lưới
    for e in goc.edges:
        ke[e.vertices[0]].append(e.vertices[1])
        ke[e.vertices[1]].append(e.vertices[0])
    dem = np.array([len(k) for k in ke])
    ai = np.concatenate([[i] * len(k) for i, k in enumerate(ke)])
    ban = np.concatenate(ke).astype(int)
    for _ in range(7):
        t = np.zeros_like(W)
        np.add.at(t, ai, W[ban])
        W = .4 * W + .6 * t / dem[:, None]
    return W / W.sum(1, keepdims=True)


W = trong_so()


def quay(tam, truc, do):
    return Matrix.Translation(tam) @ Matrix.Rotation(math.radians(do), 4, truc) @ Matrix.Translation(-tam)


def be(dang):
    """dang: {ngón: (gập gốc, gập giữa, gập đầu, xoè)}; ngón cái: (ngang, khép, vặn, gập giữa, gập đầu). Trả về ma trận từng xương."""
    M = {"tay": Matrix()}
    for t, p in KHOP.items():
        if t == "cai":
            ngang, khep, van, g1, g2 = dang[t]
            doc = (p[1] - p[0]).normalized()
            dau = (KHOP["giua"][0] - CO).normalized()
            m = quay(p[0], LONG, khep) @ quay(p[0], dau, ngang) @ quay(p[0], doc, van)
            M["cai0"] = m
            ben = (p[2] - p[1]).normalized().cross((LONG + dau * -.2).normalized()).normalized()
            m = m @ quay(p[1], ben, g1)
            M["cai1"] = m
            M["cai2"] = m @ quay(p[2], ben, g2)
        else:
            g0, g1, g2, xoe = dang[t]
            truc = (p[1] - p[0]).normalized().cross(LONG).normalized()
            m = quay(p[0], LONG, xoe) @ quay(p[0], truc, g0)
            M[t + "0"] = m
            m = m @ quay(p[1], truc, g1)
            M[t + "1"] = m
            M[t + "2"] = m @ quay(p[2], truc, g2)
    return M


def ap(M, P=None, w=None):
    P, w = X0 if P is None else P, W if w is None else w
    Q = np.zeros_like(P)
    for i, t in enumerate(TEN):
        m = np.array(M[t])
        Q += w[:, i:i + 1] * (P @ m[:3, :3].T + m[:3, 3])
    return Q


def dau(M, t, lui=.35):
    """Giữa đốt cuối của ngón."""
    p = KHOP[t]
    return M[t + "2"] @ p[3].lerp(p[2], lui)


def tim_cai(dang, dich):
    """Dò ngón cái sao cho đầu ngón tới đúng chỗ, càng ít gượng càng tốt."""
    r = np.random.default_rng(3)
    tot, x = 1e9, np.array([20., 10, 10, 10, 10])
    bien = np.array([[-20, 95], [-40, 45], [-50, 50], [-10, 50], [-10, 60]], float)
    for k in range(5000):
        y = np.clip(x + r.normal(0, 1, 5) * (26 * (1 - k / 5000) + 1.2), bien[:, 0], bien[:, 1]) if k else x
        M = be({**dang, "cai": tuple(y)})
        e = (dau(M, "cai") - dich(M)).length * 1000 + .012 * np.abs(y - np.array([35, 0, 0, 15, 15])).sum()
        if e < tot:
            tot, x = e, y
    print("CAI", [round(v) for v in x], "sai", round(tot, 2))
    return {**dang, "cai": tuple(x)}


LEN = (KHOP["tro"][0] - KHOP["ut"][0]).normalized()  # từ ngón út lên ngón trỏ: hướng nén hương, bật lửa
SAU = (CO - KHOP["giua"][0]).normalized()
SAU = (SAU - LEN * SAU.dot(LEN)).normalized()
PHAI = LEN.cross(SAU)

SAU_TAY = V((.300, .018, .95)) - CO  # từ cổ tay lên khuỷu
SAU_TAY.normalize()

DANG = {}
d = {"tro": (48, 52, 18, -5), "giua": (56, 52, 22, 0), "ap": (66, 62, 30, 4), "ut": (70, 62, 30, 9)}
DANG["huong"] = tim_cai(d, lambda M: (dau(M, "tro") + dau(M, "giua")) / 2 + LONG * .0 + (M["tro2"].to_3x3() @ LONG).normalized() * .0185)
d = {"tro": (60, 78, 36, -4), "giua": (66, 80, 40, 0), "ap": (70, 80, 40, 3), "ut": (72, 76, 40, 7)}
DANG["lua"] = tim_cai(d, lambda M: (M["tro1"] @ KHOP["tro"][1].lerp(KHOP["tro"][2], .5)) + LEN * .022 + LONG * .016 + SAU * .002)
DANG["chap"] = {"tro": (-9, -7, -5, -16), "giua": (-10, -8, -6, -5), "ap": (-9, -8, -6, 4), "ut": (-7, -6, -5, 17), "cai": (-4, -24, 0, 2, 2)}

d = {"tro": (52, 74, 34, -3), "giua": (60, 80, 40, 0), "ap": (66, 82, 42, 2), "ut": (70, 80, 42, 5)}  # nắm hờ để dụi mắt
DANG["dui"] = tim_cai(d, lambda M: (M["tro1"] @ KHOP["tro"][1].lerp(KHOP["tro"][2], .6)) + LEN * .009 + LONG * .016)

canh = bpy.context.scene


def vat_lieu(ten, mau, nham):
    m = bpy.data.materials.new(ten)
    m.use_nodes = True
    n = next(x for x in m.node_tree.nodes if x.type == "BSDF_PRINCIPLED")
    n.inputs["Base Color"].default_value = (*mau, 1)
    n.inputs["Roughness"].default_value = nham
    return m, n


VL_DA, n = vat_lieu("p_da_an", (.6, .38, .27), .5)
x = VL_DA.node_tree.nodes.new("ShaderNodeVertexColor")
x.layer_name = "Mau"
VL_DA.node_tree.links.new(x.outputs[0], n.inputs["Base Color"])
VL_LEN = vat_lieu("p_len_an", (.085, .105, .125), .95)[0]


def mau_da():
    """Màu da theo dáng gốc: khớp hồng, móng hồng nhạt bóng."""
    N = np.array([v.normal for v in goc.vertices])
    M = np.zeros((len(X0), 4))
    M[:, 3] = 1
    for i, p in enumerate(X0):
        c = V(p)
        m = V((.60, .375, .262)) * (1 + .07 * noise.noise(c * 60) + .05 * noise.noise(c * 190))
        do = 0
        for t, ds in KHOP.items():
            for k, r in ((0, .010), (1, .007), (2, .006), (3, .008)):
                do = max(do, math.exp(-(c - ds[k]).length_squared / (2 * r * r)) * (.55 if k < 3 else .5))
        m = m.lerp(V((.60, .255, .185)), min(.7, do))
        for t, ds in KHOP.items():
            doc = (ds[3] - ds[2]).normalized()
            lung = -LONG if t != "cai" else (KHOP["cai"][1] - KHOP["cai"][0]).cross(V((0, 0, 1)).cross(LONG)).normalized() * 0 - LONG
            tl = (c - ds[3]).dot(doc)
            if (c - ds[3]).length < .020 and -.0115 < tl < .0005:
                ngang = (c - ds[3] - doc * tl)
                rong = abs(ngang.dot(doc.cross(lung).normalized()))
                if ngang.dot(lung) > .0015 and rong < (.0052 if t != "cai" else .0066):
                    m = V((.68, .42, .34)) if tl < -.0012 else V((.78, .62, .50))
                    M[i, 3] = 0
        M[i, :3] = m
    return M


MAU = mau_da()


def tay_ao(P, R):
    """Ống tay áo len: phần cẳng tay phồng ra, mép bo."""
    doc = (X0[:, 2] - .902)
    ong = R @ np.array(SAU_TAY)  # dọc cẳng tay, trong toạ độ đã xoay
    me = bpy.data.meshes.new("ao")
    me.from_pydata(P.tolist(), [], MAT)
    bm = bmesh.new()
    bm.from_mesh(me)
    bm.verts.ensure_lookup_table()
    bo = [v for i, v in enumerate(bm.verts) if doc[i] < -.0045]
    giu = {v: doc[i] for i, v in enumerate(bm.verts)}
    bmesh.ops.delete(bm, geom=bo, context="VERTS")
    for v in bm.verts:  # mép áo thẳng
        if v.is_boundary and giu[v] < .02:
            v.co -= V(ong) * (giu[v] / SAU_TAY.z)
            giu[v] = 0.0
    for _ in range(12):
        bmesh.ops.smooth_vert(bm, verts=[v for v in bm.verts if not v.is_boundary], factor=.5, use_axis_x=True, use_axis_y=True, use_axis_z=True)
    bm.normal_update()
    for v in bm.verts:
        z = giu.get(v, .05)
        nep = .0035 * noise.noise(V((v.co.x * 25, v.co.y * 25, v.co.z * 45))) * min(1, max(0, z - .02) / .02)
        v.co += v.normal * (.0058 + .0035 * min(1, max(0, z - .022) / .01) + .006 * min(1, max(0, z - .03) / .10) + nep)
    xa = [e for e in bm.edges if e.is_boundary and all(giu.get(v, 0) > .1 for v in e.verts)]  # nối ống tay về phía khuỷu
    for _ in range(2):
        ra = bmesh.ops.extrude_edge_only(bm, edges=xa)["geom"]
        for v in ra:
            if isinstance(v, bmesh.types.BMVert):
                v.co += V(ong) * .11
        xa = [e for e in ra if isinstance(e, bmesh.types.BMEdge)]
    bm.to_mesh(me)
    bm.free()
    return me


def xuat(ten, dang, tam, khung, lat, phu=None):
    """khung: (phải, sau, lên) theo toạ độ gốc. lat: soi gương thành tay kia. phu: {tên: dáng} thành blend shape."""
    R = np.array([list(khung[0]), list(-khung[1]), list(khung[2])])
    guong = np.array([-1, 1, 1]) if lat else 1
    dat = lambda g: ((ap(be(g)) - np.array(tam)) @ R.T) * guong
    Q = dat(dang)
    giu = np.nonzero(X0[:, 2] <= .925)[0]  # da trong tay áo thì bỏ
    so = {int(i): k for k, i in enumerate(giu)}
    mat = [[so[i] for i in f] for f in MAT if all(i in so for i in f)]
    me = bpy.data.meshes.new(ten)
    me.from_pydata(Q[giu].tolist(), [], mat)
    me.color_attributes.new("Mau", "FLOAT_COLOR", "POINT").data.foreach_set("color", MAU[giu].astype(np.float32).ravel())
    ao = tay_ao(Q * guong, R)
    if lat:
        ao.transform(Matrix.Scale(-1, 4, (1, 0, 0)))
    ra = []
    for m, vl, t in ((me, VL_DA, ten), (ao, VL_LEN, ten + "_ao")):
        if lat:
            m.flip_normals()
        m.materials.append(vl)
        m.shade_smooth()
        o = bpy.data.objects.new(t, m)
        canh.collection.objects.link(o)
        if t.endswith("_ao"):
            s = o.modifiers.new("d", "SOLIDIFY")
            s.thickness = .0025
        ra.append(o)
    if phu:
        ra[0].shape_key_add(name="Basis")
        for t, g in phu.items():
            ra[0].shape_key_add(name=t).data.foreach_set("co", dat(g)[giu].astype(np.float32).ravel())
    ra[1].parent = ra[0]
    return ra[0]


M = be(DANG["huong"])
TAM_H = (dau(M, "tro") + dau(M, "giua") + dau(M, "cai") * 2) / 4
xuat("tay_huong", DANG["huong"], TAM_H, (PHAI, SAU, LEN), False, {"mo": {"tro": (26, 30, 10, -9), "giua": (34, 32, 12, 0), "ap": (46, 42, 20, 5), "ut": (52, 42, 20, 11), "cai": tuple(v * .35 for v in DANG["huong"]["cai"])}})
M = be(DANG["lua"])
TAM_L = (M["tro1"] @ KHOP["tro"][1].lerp(KHOP["tro"][2], .6) + M["ut1"] @ KHOP["ut"][1].lerp(KHOP["ut"][2], .6)) / 2 + LONG * .0050 + SAU * .004
xuat("tay_lua", DANG["lua"], TAM_L, (PHAI, SAU, LEN), True, {"bam": {**DANG["lua"], "cai": tuple(np.array(DANG["lua"]["cai"]) + np.array([4, 3, 0, 9, 16]))}})
M = be(DANG["dui"])
TAM_D = M["tro1"] @ KHOP["tro"][1].lerp(KHOP["tro"][2], .3)
xuat("tay_dui_trai", DANG["dui"], TAM_D, (PHAI, SAU, LEN), False)
xuat("tay_dui_phai", DANG["dui"], TAM_D, (PHAI, SAU, LEN), True)
# Chắp tay: lòng bàn tay áp vào mặt phẳng giữa, ngón hướng lên
NGON = (KHOP["giua"][3] - CO)
NGON = (NGON - LONG * NGON.dot(LONG)).normalized()
P = ap(be(DANG["chap"]))
VAO = LONG
khong_cai = (X0[:, 2] < .85) & (W[:, 1:4].sum(1) < .05)
NGHIENG = Matrix.Rotation(math.radians(9), 3, VAO.cross(NGON))  # chụm đầu ngón vào nhau
VAO2 = NGHIENG @ VAO
KHUNG_C = (VAO2, VAO.cross(NGON), NGHIENG @ NGON)
TAM_C = CO + NGON * .085
TAM_C += VAO2 * (np.percentile((P[khong_cai] - np.array(TAM_C)) @ np.array(VAO2), 97) + .0015)
xuat("tay_chap_trai", DANG["chap"], TAM_C, KHUNG_C, False)
xuat("tay_chap_phai", DANG["chap"], TAM_C, KHUNG_C, True)

# ---------- Bật lửa ga rẻ tiền: vỏ nhựa trong xanh, chụp thép, bánh răng, nút bấm ----------
VO = vat_lieu("p_vo_bat_lua", (.05, .30, .34), .12)[0]
THEP = vat_lieu("p_thep_bat_lua", (.62, .62, .60), .28)[0]
NHUA = vat_lieu("p_nut_bat_lua", (.02, .02, .022), .4)[0]
bat = bpy.data.objects.new("bat_lua", None)
canh.collection.objects.link(bat)


def khoi(ten, co, tam, vl, vat=.002, doan=4):
    bpy.ops.mesh.primitive_cube_add(size=1, location=tam)
    o = bpy.context.object
    o.name, o.scale = ten, co
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    s = o.modifiers.new("v", "BEVEL")
    s.width, s.segments = vat, doan
    o.data.materials.append(vl)
    o.data.shade_smooth()
    o.parent = bat
    return o


khoi("bl_vo", (.0115, .0235, .058), (0, 0, -.008), VO, .0045, 5)
khoi("bl_day", (.0118, .0240, .004), (0, 0, -.0365), NHUA, .0012)
khoi("bl_chup", (.0112, .0125, .0125), (0, .0050, .0270), THEP, .0015)
khoi("bl_nut", (.0095, .0095, .0035), (0, -.0068, .0265), NHUA, .0012)
bpy.ops.mesh.primitive_cylinder_add(radius=.0040, depth=.0085, vertices=40, location=(0, -.0016, .0300), rotation=(0, math.pi / 2, 0))
o = bpy.context.object
o.name = "bl_banh"
for i, v in enumerate(o.data.vertices):
    if i % 4 < 2:
        v.co.x *= .93
        v.co.y *= .93
o.data.materials.append(THEP)
o.parent = bat

if ANH:
    canh.render.engine = "BLENDER_EEVEE"
    canh.render.resolution_x = canh.render.resolution_y = 520
    canh.view_settings.view_transform = "Standard"
    for cho, w in (((-.5, .5, .6), 9), ((.6, .2, .3), 4), ((0, -.6, .5), 5)):
        l = bpy.data.lights.new("d", "AREA")
        l.energy, l.size = w, .4
        q = bpy.data.objects.new("d", l)
        canh.collection.objects.link(q)
        q.location = cho
        q.rotation_euler = (-V(cho)).to_track_quat("-Z", "Y").to_euler()
    k = bpy.data.objects.new("k", bpy.data.cameras.new("k"))
    canh.collection.objects.link(k)
    canh.camera = k
    k.data.lens = 60
    que = []
    for i in range(3):
        bpy.ops.mesh.primitive_cylinder_add(radius=.0016, depth=.25, location=((i - 1) * .0032, 0, .075))
        que.append(bpy.context.object)
    nhom = {"huong": (["tay_huong", "tay_huong_ao"], True), "lua": (["tay_lua", "tay_lua_ao"], False), "chap": (["tay_chap_trai", "tay_chap_trai_ao", "tay_chap_phai", "tay_chap_phai_ao"], True)}
    for t, (ds, co_que) in nhom.items():
        for o in canh.objects:
            if o.type == "MESH":
                o.hide_render = not (o.name in ds or co_que and o in que or t == "lua" and o.name.startswith("bl_"))
        for j, p in enumerate(((0, -.42, .16), (-.42, -.05, .05), (.42, -.05, .05), (0, .42, .05))):
            k.location = p
            k.rotation_euler = (V((0, -.03, 0)) - k.location).to_track_quat("-Z", "Y").to_euler()
            canh.render.filepath = f"{ANH}{t}{j}.png"
            bpy.ops.render.render(write_still=True)
    for o in que:
        bpy.data.objects.remove(o)
    for o in [o for o in canh.objects if o.type in ("LIGHT", "CAMERA")]:
        bpy.data.objects.remove(o)
for o in canh.objects:  # áp modifier bằng tay: export_apply làm mất blend shape
    if o.type == "MESH" and o.modifiers:
        bpy.context.view_layer.objects.active = o
        for m in list(o.modifiers):
            bpy.ops.object.modifier_apply(modifier=m.name)
for o in canh.objects:  # Godot cần UV để tính tangent; vật liệu dùng triplanar nên UV hộp là đủ
    if o.type == "MESH" and not o.data.uv_layers:
        uv = o.data.uv_layers.new(name="UVMap")
        for l in o.data.loops:
            v = o.data.vertices[l.vertex_index].co
            uv.data[l.index].uv = (v.x * 8 + v.y * 3, v.z * 8 + v.y * 5)
bpy.ops.export_scene.gltf(filepath=str(GOC / "game/models/tu_dung/tay_an.glb"), export_morph=True, export_vertex_color="ACTIVE", export_all_vertex_colors=True)
