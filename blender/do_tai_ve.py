"""Đặt mô hình Poly Haven (lưới ở blender/nguon) vào cảnh, và các món vải mô phỏng dùng chung."""
import math

import bpy
import numpy as np
from mathutils import Matrix
from mathutils import Vector as V

from luoi_chi_tiet import GOC, nhieu
from vai_mo_phong import ap_dung, mo_phong

NGUON = GOC / "blender/nguon"


def dat(ten, cho, xoay=(0, 0, 0), co=1.0, lay=None, giu=1.0, tam_day=True, kim=None):
    """Nhập một mẫu, gộp các mảnh trong `lay` (chuỗi đầu tên), đặt tâm đáy vào `cho`.
    xoay: độ quanh x, y, z. tam_day: True tâm đáy, "giua" chính giữa, "lung" sát lưng (đồ treo tường), hoặc một điểm của mẫu.
    kim: {mảnh: độ} quay quanh trục y của mẫu (kim đồng hồ). giu: giữ lại bao nhiêu phần tam giác."""
    cu = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=str(NGUON / ten / f"{ten}.gltf"))
    moi = [o for o in bpy.data.objects if o not in cu]
    chon = [o for o in moi if o.type == "MESH" and (lay is None or any(o.name.split(".")[0] in (x, f"{ten}_{x}") for x in lay))]
    assert chon, (ten, lay)
    bpy.context.view_layer.update()
    for o in chon:
        m = o.matrix_world.copy()
        for k, g in (kim or {}).items():
            if o.name.split(".")[0].endswith(k):
                m = Matrix.Translation(m.translation) @ Matrix.Rotation(math.radians(g), 4, "Y") @ Matrix.Translation(-m.translation) @ m
        o.parent = None
        o.data = o.data.copy()
        o.data.transform(m)
        o.matrix_world = Matrix.Identity(4)
    for o in moi:
        if o not in chon:
            bpy.data.objects.remove(o)
    bpy.ops.object.select_all(action="DESELECT")
    for o in chon:
        o.select_set(True)
    vat = bpy.context.view_layer.objects.active = chon[0]
    if len(chon) > 1:
        bpy.ops.object.join()
    vat.name = f"{ten}_{len(bpy.data.objects)}"
    if giu < 1:
        d = vat.modifiers.new("g", "DECIMATE")
        d.ratio = giu
        ap_dung(vat)
    p = np.array([v.co for v in vat.data.vertices])
    a, b = p.min(0), p.max(0)
    x, y, z = (a + b) / 2
    goc = V({True: (x, y, a[2]), "giua": (x, y, z), "lung": (x, b[1], a[2])}.get(tam_day, tam_day))
    co = (co,) * 3 if isinstance(co, (int, float)) else co
    r = Matrix.Rotation(math.radians(xoay[2]), 4, "Z") @ Matrix.Rotation(math.radians(xoay[1]), 4, "Y") @ Matrix.Rotation(math.radians(xoay[0]), 4, "X")
    vat.data.transform(Matrix.Translation(V(cho)) @ r @ Matrix.Diagonal((*co, 1)) @ Matrix.Translation(-goc))
    while vat.data.color_attributes:  # màu đỉnh của mẫu gốc không dùng tới
        vat.data.color_attributes.remove(vat.data.color_attributes[0])
    for i, vl in enumerate(vat.data.materials):  # nhập nhiều lần thì Blender thêm đuôi .001
        ten_vl = vl.name.split(".0")[0]
        vat.data.materials[i] = bpy.data.materials.get(ten_vl) or vl
    vat.data.update()
    return vat


def _luoi(ten, dinh, mat, uv, vl):
    me = bpy.data.meshes.new(ten)
    me.from_pydata([tuple(p) for p in dinh], [], mat)
    me.materials.append(bpy.data.materials.get(vl) or bpy.data.materials.new(vl))
    lop = me.uv_layers.new(name="UVMap")
    lop.data.foreach_set("uv", [x for m in mat for i in m for x in uv[i]])
    o = bpy.data.objects.new(ten, me)
    bpy.context.scene.collection.objects.link(o)
    return o


def xong_vai(o, sac, day=0.0, chia=1, giu=.32):
    """Làm mượt, cho bề dày, và đậm màu ở khe nếp để vải có chiều sâu."""
    if chia:
        m = o.modifiers.new("c", "SUBSURF")
        m.levels = m.render_levels = chia
        m = o.modifiers.new("g", "DECIMATE")
        m.ratio = giu
    if day:
        m = o.modifiers.new("d", "SOLIDIFY")
        m.thickness, m.offset = day, 0
    ap_dung(o)
    me = o.data
    me.update()
    n = len(me.vertices)
    co, no = np.empty(n * 3, np.float32), np.empty(n * 3, np.float32)
    me.vertices.foreach_get("co", co)
    me.vertex_normals.foreach_get("vector", no)
    co, no = co.reshape(-1, 3), no.reshape(-1, 3)
    e = np.empty(len(me.edges) * 2, np.int32)
    me.edges.foreach_get("vertices", e)
    e = e.reshape(-1, 2)
    tong, dem = np.zeros((n, 3), np.float32), np.zeros(n)
    for a, b in ((0, 1), (1, 0)):
        np.add.at(tong, e[:, a], co[e[:, b]] - co[e[:, a]])
        np.add.at(dem, e[:, a], 1)
    lom = np.einsum("ij,ij->i", tong / np.maximum(dem, 1)[:, None], no)
    for _ in range(4):
        t = np.zeros(n)
        for a, b in ((0, 1), (1, 0)):
            np.add.at(t, e[:, a], lom[e[:, b]])
        lom = .5 * lom + .5 * t / np.maximum(dem, 1)
    lom /= max(1e-6, np.percentile(abs(lom), 95))
    k = np.clip(1 - .26 * np.clip(lom, -.4, 1.4), .5, 1)
    c = me.color_attributes.new("Mau", "FLOAT_COLOR", "POINT")
    mau = np.array([sac(q) for q in co]) if callable(sac) else np.tile(sac, (n, 1))
    c.data.foreach_set("color", np.column_stack([mau * k[:, None], np.zeros(n)]).ravel())
    me.color_attributes.active_color = c
    me.shade_smooth()
    return o


def hop_can(tam, co, ten="can"):
    bpy.ops.mesh.primitive_cube_add(size=1, location=tam)
    o = bpy.context.object
    o.name, o.scale = ten, co
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    return o


def tam_vai(ten, ham, nu, nv, kho, vl, ghim, can, o_uv=.6, **k):
    """Tấm vải chữ nhật: ham(s, t) là chỗ bắt đầu, kho = (rộng, dài) thật theo mét."""
    d = [ham(i / nu, j / nv) for i in range(nu + 1) for j in range(nv + 1)]
    uv = [(i / nu * kho[0] / o_uv, -j / nv * kho[1] / o_uv) for i in range(nu + 1) for j in range(nv + 1)]
    q = lambda i, j: i * (nv + 1) + j  # noqa: E731
    o = _luoi(ten, d, [(q(i, j), q(i + 1, j), q(i + 1, j + 1), q(i, j + 1)) for i in range(nu) for j in range(nv)], uv, vl)
    mo_phong(o, ghim, can, **k)
    return o


def ao(ten, tam, ngang, vl, sac, dai=.64, tay=.2, rong=.25, o_uv=.5, ho=.02, khung=60):
    """Áo treo móc, may từ hai thân dính nhau ở vai, sườn và dọc tay, rồi thả cho rủ xuống."""
    tam, ngang = V(tam), V(ngang).normalized()
    ra = ngang.cross(V((0, 0, 1)))
    o, r_tay = .016, .17
    nx, nt = round(rong / o), round(tay / o)
    m, hang = round(r_tay / o), round(dai / o)
    dinh, uv, so = [], [], {}
    co = .085

    def d(mat, i, j):
        x = i * o
        canh = abs(i)
        dinh_ngoai = (canh > nx or canh == nx) and j <= m
        chung = (j == 0 and canh * o >= co) or (canh == nx and j >= m) or (canh > nx and j == m)
        kh = (0 if chung else mat, i, j)
        if kh in so:
            return so[kh]
        z = -max(0, abs(x) - co) * .42 - j * o * (1 - .12 * max(0, canh - nx) / max(1, nt))
        if canh * o < co and j <= 5:  # cổ áo khoét, phía trước sâu hơn
            z -= (.075 if mat > 0 else .018) * (1 - (x / co) ** 2) * (1 - j / 6)
        day = 0 if chung else mat * (ho + .02 * math.sin(math.pi * min(1, j * o / (r_tay if dinh_ngoai else dai))))
        dinh.append(tam + ngang * x + V((0, 0, z)) + ra * (day + .004 * nhieu((x, z, mat), 9)))
        uv.append((x / o_uv + (.5 if mat > 0 else 0), z / o_uv))
        so[kh] = len(dinh) - 1
        return so[kh]
    f = []
    for mat in (1, -1):
        for i in range(-nx - nt, nx + nt):
            for j in range(m if (i < -nx or i >= nx) else hang):
                q = (d(mat, i, j), d(mat, i + 1, j), d(mat, i + 1, j + 1), d(mat, i, j + 1))
                f.append(q if mat < 0 else q[::-1])
    vat = _luoi(ten, dinh, f, uv, vl)
    ghim_d = {tuple(round(c, 4) for c in dinh[k]) for (mm, i, j), k in so.items() if j == 0 and co <= abs(i) * o < .19}
    mo_phong(vat, lambda q: 1.0 if tuple(round(c, 4) for c in q) in ghim_d else 0.0, [], khung=khung, no=.03, gap=.25, tu_cham=True, cach=.004)
    return xong_vai(vat, sac, day=.0025)
