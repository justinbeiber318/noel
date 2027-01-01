"""Người cháy đen: nửa người trên (ma_dau) và cả người đang bò lết (ma_bo). Dùng ở game/canh/bong_ma.gd.
Đầu nắn từ mẫu người CC0 (Human Base Meshes, Blender Studio), không phải người thật. Da vẽ bằng vat_lieu/da_chay_den.gdshader.
Màu đỉnh: đỏ = hốc tối, lục = con ngươi, lam = răng, lục và lam cùng lúc = chuông đồng.
blender -b --factory-startup -P blender/dung_ma_chay.py
"""
import math
import random
from pathlib import Path

import bpy
import numpy as np
from mathutils import Matrix, Vector, noise

GOC = Path(__file__).resolve().parents[1]
random.seed(24)
bpy.ops.wm.read_factory_settings(use_empty=True)
C = bpy.context
with bpy.data.libraries.load(str(GOC / "blender/nguon/dau_nguoi/dau_nam.blend")) as (a, b):
    b.objects = ["nguoi"]
dau = b.objects[0]
C.collection.objects.link(dau)
dau.name = "ma_dau"

ZM, MAT = 1.503, [(-.033, 1.574), (.033, 1.574)]


def muot(a, b, x):
    x = np.clip((x - a) / (b - a), 0, 1)
    return x * x * (3 - 2 * x)


def chon(o):
    bpy.ops.object.select_all(action="DESELECT")
    o.select_set(True)
    C.view_layer.objects.active = o


n = len(dau.data.vertices)
P = np.zeros(n * 3)
dau.data.vertices.foreach_get("co", P)
P = P.reshape(-1, 3)
x, y, z = P.T.copy()
truoc = y < -.045
# Hàm rớt xuống, miệng há toác
d = ZM - z
ngang = np.clip(1 - (np.abs(x) / .085) ** 2, 0, 1) ** .6 * truoc
z2 = z - np.where(d > 0, .046 * (1 - np.exp(-d / .0025)) * (1 - muot(.05, .12, d)), 0) * ngang
z2 += np.where(d <= 0, .008 * np.exp(d / .012), 0) * np.clip(1 - (np.abs(x) / .04) ** 2, 0, 1) * truoc
r = np.hypot(x / .031, (z2 - (ZM - .018)) / .030)
mieng = (1 - muot(.72, 1.05, r)) * (y < -.09)
y2 = y + .055 * mieng
hoc = mieng.copy()
# Hốc mắt, mũi cháy cụt, má hóp
for ex, ez in MAT:
    q = np.hypot((x - ex) / .0215, (z2 - ez + .001) / .0165)
    m = (1 - muot(.55, 1.15, q)) * (y < -.06)
    y2 += .019 * m
    hoc = np.maximum(hoc, m)
    y2 += .007 * np.exp(-((x - ex * 1.45) ** 2 + (z2 - 1.52) ** 2) / (2 * .014 ** 2)) * truoc
mui = np.exp(-(x ** 2 / (2 * .010 ** 2) + (z2 - 1.540) ** 2 / (2 * .013 ** 2))) * (y < -.13)
y2 += .017 * mui
for s in (-1, 1):
    hoc = np.maximum(hoc, .9 * np.exp(-((x - s * .0055) ** 2 / (2 * .0028 ** 2) + (z2 - 1.533) ** 2 / (2 * .005 ** 2))) * (y < -.12))
Q = np.stack([x, y2, z2], 1)
# Da co rúm, sần
dau.data.vertices.foreach_set("co", Q.ravel())
dau.data.update()
N = np.zeros(n * 3)
dau.data.vertices.foreach_get("normal", N)
N = N.reshape(-1, 3)
for i in range(n):
    p = Vector(Q[i])
    k = .0038 * noise.fractal(p * 34, 1, 2, 4) + .010 * noise.fractal(p * 9 + Vector((3, 1, 7)), 1, 2, 2) * (1 if p.z < 1.45 else .35)
    Q[i] += N[i] * k * (1 - hoc[i])
dau.data.vertices.foreach_set("co", Q.ravel())


def to_mau(o, mau):
    a = o.data.color_attributes.new("mau", "FLOAT_COLOR", "POINT")
    a.data.foreach_set("color", np.concatenate([mau, np.ones((len(mau), 1))], 1).ravel())


dau.data.materials.clear()
to_mau(dau, np.stack([hoc, hoc * 0, hoc * 0], 1))


def mat_truoc(px, pz):
    """Mặt da phía trước nhất quanh một điểm, lấy ngoài hốc."""
    g = (np.hypot(Q[:, 0] - px, Q[:, 2] - pz) < .006) & (Q[:, 1] < -.05)
    return Q[g, 1].min() if g.any() else -.12


phu = []
for ex, ez in MAT:  # con ngươi trắng đục, sâu trong hốc
    bpy.ops.mesh.primitive_uv_sphere_add(segments=12, ring_count=8, radius=.0042, location=(ex * .97, mat_truoc(ex, ez) + .003, ez - .001))
    to_mau(C.object, np.tile([0, 1, 0], (len(C.object.data.vertices), 1)))
    phu.append(C.object)
for hang, s0 in ((0, ZM + .004), (1, ZM - .043)):  # răng dài, lệch
    for k in range(9):
        t = (k - 4) / 4 + random.uniform(-.03, .03)
        rx = t * .023
        rz = s0 - (.006 if hang == 0 else -.006) * t * t
        dai = random.uniform(.009, .016) * (1 if random.random() > .14 else .4)
        bpy.ops.mesh.primitive_cone_add(vertices=7, radius1=.0031, radius2=.0016, depth=dai,
                                        location=(rx, -.128 + .012 * t * t, rz + (-dai / 2 if hang == 0 else dai / 2)), rotation=(math.pi if hang == 0 else 0, random.uniform(-.2, .2), 0))
        to_mau(C.object, np.tile([0, 0, 1], (len(C.object.data.vertices), 1)))
        phu.append(C.object)
bpy.ops.object.select_all(action="DESELECT")
for o in phu + [dau]:
    o.select_set(True)
C.view_layer.objects.active = dau
bpy.ops.object.join()

# ==================== Người bò: đầu ở -Y, chân kéo lê về +Y ====================
bo = dau.copy()
bo.data = dau.data.copy()
bo.name = "ma_bo"
C.collection.objects.link(bo)
NGA, NGUA = math.radians(66), math.radians(-62)
TAM, CO = Vector((0, 0, 1.15)), Vector((0, .02, 1.43))
DAT = Vector((0, 0, .17))


def chuyen(p):
    """Gập cổ ngửa lên rồi đổ cả thân về trước."""
    w = float(muot(1.38, 1.50, p.z))
    p = Matrix.Rotation(NGUA * w, 3, "X") @ (p - CO) + CO
    return Matrix.Rotation(NGA, 3, "X") @ (p - TAM) + DAT


for v in bo.data.vertices:
    v.co = chuyen(v.co)
khoi = []


def cau(p, r):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=10, radius=r, location=p)
    khoi.append(C.object)


def ong(a, b, ra, rb):
    a, b = Vector(a), Vector(b)
    bpy.ops.mesh.primitive_cone_add(vertices=16, radius1=ra, radius2=rb, depth=(b - a).length, location=(a + b) / 2)
    C.object.rotation_euler = (b - a).to_track_quat("Z", "Y").to_euler()
    khoi.append(C.object)
    cau(a, ra)
    cau(b, rb)


def ban_tay(goc, huong, ngua):
    """Bàn tay xương xẩu, ngón xoè, bấu xuống sàn."""
    huong = Vector(huong).normalized()
    ben = huong.cross(Vector((0, 0, 1))).normalized()
    goc = Vector(goc)
    for k in range(5):
        xoe = (k - 2) * .30 if k else -1.05
        h = (huong * math.cos(xoe) + ben * math.sin(xoe)).normalized()
        p = goc + huong * (.055 if k else .01) + ben * (k - 2) * .017
        ong(goc, p, .017, .0125)
        for dot, (dai, ha) in enumerate(((.042, .25), (.032, -.25), (.028, -.9))):
            q = p + (h * math.cos(ha) + Vector((0, 0, 1)) * math.sin(ha)) * dai
            ong(p, q, .0098 - .0012 * dot, .0086 - .0014 * dot)
            p = q


nguc, chau = DAT + Vector((0, .02, .0)), Vector((.03, .46, .115))
ong(nguc, (0, .25, .135), .135, .088)
ong((0, .25, .135), chau, .088, .105)
for s in (-1, 1):
    for k in range(5):  # xương sườn
        yk = .02 + k * .045
        ong((s * .03, yk, .285 - k * .012), (s * .135, yk + .02, .19), .012, .011)
ong((chau.x - .07, chau.y, .11), (-.15, .88, .12), .078, .05)
ong((-.15, .88, .12), (-.10, 1.28, .05), .048, .03)
ong((-.10, 1.28, .05), (-.14, 1.46, .03), .03, .02)
ong((chau.x + .07, chau.y, .11), (.20, .84, .07), .078, .05)
ong((.20, .84, .07), (.27, 1.22, .05), .048, .03)
ong((.27, 1.22, .05), (.33, 1.38, .03), .03, .02)
vai = {s: chuyen(Vector((s * .20, 0, 1.38))) for s in (-1, 1)}
# Tay trái với hẳn ra trước, tay phải chống khuỷu
kt, ct = Vector((-.30, vai[-1].y - .24, .16)), Vector((-.20, vai[-1].y - .50, .05))
ong(vai[-1], kt, .047, .034)
ong(kt, ct, .034, .020)
ban_tay(ct, (.12, -1, 0), 0)
kp, cp = Vector((.40, vai[1].y + .02, .10)), Vector((.33, vai[1].y - .25, .045))
ong(vai[1], kp, .047, .034)
ong(kp, cp, .034, .020)
ban_tay(cp, (-.18, -1, 0), 0)
bpy.ops.object.select_all(action="DESELECT")
for o in khoi:
    o.select_set(True)
C.view_layer.objects.active = khoi[0]
bpy.ops.object.join()
than = C.object
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
m = than.modifiers.new("v", "REMESH")
m.mode, m.voxel_size = "VOXEL", .005
m = than.modifiers.new("s", "SMOOTH")
m.iterations, m.factor = 5, .5
bpy.ops.object.convert(target="MESH")
than = C.object
for v, nm in zip(than.data.vertices, [v.normal.copy() for v in than.data.vertices]):
    p = v.co.copy()
    tay = min(1, max(0, (vai[1].y + .05 - p.y) / .2)) if p.y < vai[1].y else 0
    v.co += nm * (.0035 * noise.fractal(p * 34, 1, 2, 4) + .016 * (1 - .8 * tay) * noise.fractal(p * 9, 1, 2, 2))
to_mau(than, np.zeros((len(than.data.vertices), 3)))
# Dây buộc ngang lưng và cái chuông trâu, như chuông lão đeo: manh mối hai người là một, đừng bỏ
deo = []


def them_deo(mau):
    bpy.ops.object.shade_smooth()
    to_mau(C.object, np.tile(mau, (len(C.object.data.vertices), 1)))
    deo.append(C.object)


bpy.ops.mesh.primitive_torus_add(major_radius=1, minor_radius=.055, major_segments=40, minor_segments=8, location=(.015, .37, .125), rotation=(math.pi / 2, 0, 0))
C.object.scale = (.116, .114, .116)
bpy.ops.object.transform_apply(scale=True, rotation=True)
them_deo([.25, 0, 0])
vong = [(.004, .072), (.022, .068), (.034, .056), (.039, .035), (.043, .005), (.049, -.025), (.058, -.048), (.061, -.056), (.055, -.056), (.042, -.02), (.03, .03)]
SO, TO = 24, 1.3
dinh = [(r * TO * math.cos(math.tau * i / SO), r * TO * math.sin(math.tau * i / SO), z * TO) for r, z in vong for i in range(SO)]
matf = [(k * SO + i, k * SO + (i + 1) % SO, (k + 1) * SO + (i + 1) % SO, (k + 1) * SO + i) for k in range(len(vong) - 1) for i in range(SO)]
luoi = bpy.data.meshes.new("chuong")
luoi.from_pydata(dinh, [], matf)
vc = bpy.data.objects.new("chuong", luoi)
C.collection.objects.link(vc)
chon(vc)
# Rơi xuống cạnh hông, miệng chuông xuôi về phía chân
vc.matrix_world = Matrix.Translation((.222, .50, .105)) @ Matrix.Rotation(math.radians(82), 4, "X") @ Matrix.Rotation(math.radians(-8), 4, "Y")
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
them_deo([0, 1, 1])
a, b = Vector((.10, .375, .19)), Vector((.217, .412, .115))  # dây treo
bpy.ops.mesh.primitive_cylinder_add(vertices=8, radius=.006, depth=(b - a).length, location=(a + b) / 2, rotation=(b - a).to_track_quat("Z", "Y").to_euler())
them_deo([.25, 0, 0])
chon(bo)
than.select_set(True)
for o in deo:
    o.select_set(True)
bpy.ops.object.join()

for o, so in ((dau, 26000), (bo, 42000)):
    chon(o)
    m = o.modifiers.new("d", "DECIMATE")
    m.ratio = min(1, so / max(1, sum(len(p.vertices) - 2 for p in o.data.polygons)))
    bpy.ops.object.convert(target="MESH")
    for lop in list(o.data.uv_layers):
        o.data.uv_layers.remove(lop)
    o.data.color_attributes.active_color_index = 0
    bpy.ops.object.shade_smooth()
    c = np.array([v.co for v in o.data.vertices])
    print("KT", o.name, len(o.data.polygons), c.min(0).round(3), c.max(0).round(3), [k.name for k in o.data.color_attributes])
for v in dau.data.vertices:  # gốc ở giữa hai mắt
    v.co -= Vector((0, -.12, 1.574))
bpy.ops.object.select_all(action="SELECT")
bpy.ops.export_scene.gltf(filepath=str(GOC / "game/models/tu_dung/ma_chay.glb"), export_apply=True, export_vertex_color="ACTIVE", export_all_vertex_colors=True)
