"""Khối hợp nhất bằng voxel, mô phỏng vải và UV cho quần áo tả thực.

Kết quả mô phỏng được nhớ trong blender/.nho_vai (không đưa lên Git), khoá theo hình dạng và thông số đầu vào.
"""
import hashlib
import math

import bmesh
import bpy
import numpy as np
from mathutils import Vector

from luoi_chi_tiet import GOC, he_truc

NHO = GOC / "blender/.nho_vai"


def toa_do(vat):
    a = np.empty(len(vat.data.vertices) * 3, np.float32)
    vat.data.vertices.foreach_get("co", a)
    return a.reshape(-1, 3)


def dat_toa_do(vat, a):
    vat.data.vertices.foreach_set("co", np.asarray(a, np.float32).ravel())
    vat.data.update()


def phap_tuyen(vat):
    a = np.empty(len(vat.data.vertices) * 3, np.float32)
    vat.data.vertex_normals.foreach_get("vector", a)
    return a.reshape(-1, 3)


class Khoi:
    """Gom các khối kín chồng nhau rồi hợp lại thành một vỏ liền."""

    def __init__(self):
        self.dinh, self.mat = [], []

    def vong(self, cac_vong):
        dau, n = len(self.dinh), len(cac_vong[0])
        for v in cac_vong:
            self.dinh += [tuple(p) for p in v]
        for i in range(len(cac_vong) - 1):
            for j in range(n):
                j2 = (j + 1) % n
                a = dau + i * n
                self.mat.append((a + j, a + j2, a + n + j2, a + n + j))
        self.mat.append(tuple(range(dau + n - 1, dau - 1, -1)))
        c = dau + (len(cac_vong) - 1) * n
        self.mat.append(tuple(range(c, c + n)))

    def ong(self, diem, r, n=20, chop=True):
        """Ống đi qua các điểm; chop: bo tròn hai đầu."""
        diem = [Vector(p) for p in diem]
        ds = []
        for i, (p, q) in enumerate(zip(diem, r)):
            h = (diem[min(i + 1, len(diem) - 1)] - diem[max(i - 1, 0)]).normalized()
            ds.append((p, h, q))
        if chop:
            p, h, q = ds[0]
            dau = [(p - h * q * math.sin(g), h, q * math.cos(g)) for g in (1.4, 1.0, .5)]
            p, h, q = ds[-1]
            ds = dau + ds + [(p + h * q * math.sin(g), h, q * math.cos(g)) for g in (.5, 1.0, 1.4)]
        vongs, ng = [], he_truc(ds[0][1])[0]
        for p, h, q in ds:
            ng = (ng - h * ng.dot(h)).normalized()
            tr = ng.cross(h)
            vongs.append([p + (ng * math.cos(a) + tr * math.sin(a)) * q for a in (math.tau * k / n for k in range(n))])
        self.vong(vongs)

    def cau(self, tam, r, n=20):
        r = (r,) * 3 if isinstance(r, (int, float)) else r
        k = n // 2
        self.vong([[Vector(tam) + Vector((r[0] * math.sin(b) * math.cos(a), r[1] * math.sin(b) * math.sin(a), -r[2] * math.cos(b)))
                    for a in (math.tau * j / n for j in range(n))] for b in (math.pi * (i + .3) / (k + .6) for i in range(k + 1))])

    def hop(self, ten, voxel=.016, muot=6):
        me = bpy.data.meshes.new(ten)
        me.from_pydata(self.dinh, [], self.mat)
        bm = bmesh.new()
        bm.from_mesh(me)
        # Hướng mặt từng khối ra ngoài để voxel hiểu đúng trong/ngoài
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(me)
        bm.free()
        vat = bpy.data.objects.new(ten, me)
        bpy.context.scene.collection.objects.link(vat)
        m = vat.modifiers.new("r", "REMESH")
        m.mode, m.voxel_size = "VOXEL", voxel
        if muot:
            s = vat.modifiers.new("s", "SMOOTH")
            s.factor, s.iterations = .5, muot
        ap_dung(vat)
        return vat


def ap_dung(vat):
    dg = bpy.context.evaluated_depsgraph_get()
    dg.update()
    me = bpy.data.meshes.new_from_object(vat.evaluated_get(dg), depsgraph=dg)
    vat.modifiers.clear()
    cu, vat.data = vat.data, me
    bpy.data.meshes.remove(cu)


def cat_bo(vat, bo_dinh):
    """Xoá các đỉnh mà bo_dinh(p, n) trả về True, rồi bỏ mảnh rời."""
    bm = bmesh.new()
    bm.from_mesh(vat.data)
    bm.normal_update()
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if bo_dinh(v.co, v.normal)], context="VERTS")
    con, nhom = set(bm.verts), []
    while con:
        cum, cho = set(), [con.pop()]
        while cho:
            v = cho.pop()
            cum.add(v)
            for e in v.link_edges:
                w = e.other_vert(v)
                if w in con:
                    con.remove(w)
                    cho.append(w)
        nhom.append(cum)
    nhom.sort(key=len, reverse=True)
    bmesh.ops.delete(bm, geom=[v for c in nhom[1:] for v in c], context="VERTS")
    bm.to_mesh(vat.data)
    bm.free()


def mo_phong(vat, ghim, vat_can, khung=45, no=.08, gap=.6, chat=8, ap_luc=0.0, cach=.006, tu_cham=False, xa_nhat=1.0):
    """Mô phỏng vải. ghim: hàm p -> 0..1; no: vải rộng thêm bao nhiêu (sinh nếp); gap: độ cứng khi gấp."""
    dau = toa_do(vat)
    w = np.array([ghim(Vector(p)) for p in dau], np.float32)
    khoa = hashlib.sha1(dau.tobytes() + w.tobytes() + b"".join(toa_do(c).tobytes() for c in vat_can)
                        + repr((khung, no, gap, chat, ap_luc, cach, tu_cham)).encode()).hexdigest()[:16]
    tep = NHO / f"{vat.name}_{khoa}.npy"
    if tep.exists():
        dat_toa_do(vat, np.load(tep))
        return
    g = vat.vertex_groups.new(name="ghim")
    for i, x in enumerate(w):
        if x > 0:
            g.add([i], float(x), "REPLACE")
    for c in vat_can:
        c.modifiers.new("can", "COLLISION")
        c.collision.thickness_outer, c.collision.cloth_friction = .004, 12
    m = vat.modifiers.new("vai", "CLOTH")
    s, v = m.settings, m.collision_settings
    s.quality, s.mass, s.air_damping = chat, .35, 2.0
    s.tension_stiffness = s.compression_stiffness = 25
    s.shear_stiffness, s.bending_stiffness = 8, gap
    s.tension_damping = s.compression_damping = 12
    s.vertex_group_mass, s.pin_stiffness = "ghim", 1.0
    s.shrink_min = -no
    if ap_luc:
        s.use_pressure, s.uniform_pressure_force = True, ap_luc
    v.use_collision, v.distance_min, v.collision_quality = True, cach, 3
    v.use_self_collision, v.self_distance_min = tu_cham, .005
    m.point_cache.frame_start, m.point_cache.frame_end = 1, khung
    sc = bpy.context.scene
    sc.frame_start, sc.frame_end = 1, khung
    for k in range(1, khung + 1):
        sc.frame_set(k)
    ap_dung(vat)
    for c in vat_can:
        c.modifiers.clear()
    vat.vertex_groups.clear()
    sc.frame_set(1)
    ra = toa_do(vat)
    lech = np.linalg.norm(ra - dau, axis=1)
    if not np.isfinite(ra).all() or lech.max() > xa_nhat:
        raise RuntimeError(f"Vải {vat.name} bung, lệch tối đa {lech.max():.2f} m")
    print(f"VAI {vat.name}: {len(ra)} đỉnh, lệch tb {lech.mean():.3f}, max {lech.max():.3f}")
    NHO.mkdir(exist_ok=True)
    np.save(tep, ra)


def vong_bien(vat):
    """Các vòng mép hở của lưới, mỗi vòng là danh sách chỉ số đỉnh theo thứ tự."""
    bm = bmesh.new()
    bm.from_mesh(vat.data)
    ke = {}
    for e in bm.edges:
        if e.is_boundary:
            a, b = (v.index for v in e.verts)
            ke.setdefault(a, []).append(b)
            ke.setdefault(b, []).append(a)
    bm.free()
    ra = []
    while ke:
        v = next(iter(ke))
        vong = []
        while v is not None:
            vong.append(v)
            v = next((w for w in ke.pop(v) if w in ke), None)
        ra.append(vong)
    return ra


def deu_vong(diem, n, muot=2):
    """Chia đều một vòng kín thành n điểm và làm mượt."""
    p = [Vector(q) for q in diem]
    p.append(p[0])
    s = [0.0]
    for a, b in zip(p, p[1:]):
        s.append(s[-1] + (b - a).length)
    ra, i = [], 0
    for k in range(n):
        t = s[-1] * k / n
        while s[i + 1] < t:
            i += 1
        ra.append(p[i].lerp(p[i + 1], (t - s[i]) / max(1e-9, s[i + 1] - s[i])))
    for _ in range(muot):
        ra = [(ra[k - 1] + ra[k] * 2 + ra[(k + 1) % n]) / 4 for k in range(n)]
    return ra


def uv_hop(vat, goc_dinh, o_vl):
    """UV chiếu hộp theo hình trước mô phỏng (đơn vị mét / o_vl) và UV2 dạng trụ cho nhiễu lớn."""
    me = vat.data
    p = np.asarray(goc_dinh)
    uv, uv2 = me.uv_layers.new(name="UVMap"), me.uv_layers.new(name="UV2")
    a, b = np.zeros((len(me.loops), 2), np.float32), np.zeros((len(me.loops), 2), np.float32)
    for f in me.polygons:
        q = p[list(f.vertices)]
        n = np.abs(np.cross(q[1] - q[0], q[2] - q[0]))
        t = (0, 2) if n[1] >= max(n[0], n[2] * .6) else ((1, 2) if n[0] >= n[2] * .6 else (0, 1))
        goc = np.arctan2(q[:, 0], -q[:, 1]) / math.tau
        if goc.max() - goc.min() > .5:
            goc[goc < 0] += 1
        ls = list(f.loop_indices)
        a[ls] = q[:, t] / o_vl
        b[ls] = np.stack([goc * 2, q[:, 2]], 1)
    uv.data.foreach_set("uv", a.ravel())
    uv2.data.foreach_set("uv", b.ravel())


def hoan_thien(vat, ten_vl, mau, chia=0, giu=1.0):
    """Chia nhỏ, làm mượt, ghi màu đỉnh mau(p, n) -> RGBA và vật liệu."""
    if chia:
        m = vat.modifiers.new("c", "SUBSURF")
        m.levels = m.render_levels = chia
        ap_dung(vat)
    if giu < 1:
        m = vat.modifiers.new("g", "DECIMATE")
        m.ratio = giu
        ap_dung(vat)
    me = vat.data
    me.materials.clear()
    me.materials.append(bpy.data.materials.get(ten_vl) or bpy.data.materials.new(ten_vl))
    me.polygons.foreach_set("material_index", [0] * len(me.polygons))
    c = me.color_attributes.new("Mau", "FLOAT_COLOR", "POINT")
    c.data.foreach_set("color", [min(1, max(0, x)) for p, n in zip(toa_do(vat), phap_tuyen(vat)) for x in mau(Vector(p), Vector(n))])
    me.color_attributes.active_color = c
    me.shade_smooth()
    print(f"TAM_GIAC {vat.name}: {sum(len(f.vertices) - 2 for f in me.polygons)}")
    return vat


def xem_dat_set(ten, cac_goc, thu_muc, cao=900, rong=700):
    """Chụp đất sét (Workbench) để duyệt hình khối. cac_goc: {tên: (vị trí, nhìn vào, tiêu cự)}."""
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_WORKBENCH"
    sh = sc.display.shading
    sh.light, sh.color_type, sh.show_cavity, sh.cavity_type = "STUDIO", "MATERIAL", True, "BOTH"
    sh.show_shadows = True
    sc.render.resolution_x, sc.render.resolution_y = rong, cao
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    sc.collection.objects.link(cam)
    sc.camera = cam
    for g, (vt, nhin, tc) in cac_goc.items():
        cam.location = vt
        cam.rotation_euler = (Vector(nhin) - Vector(vt)).to_track_quat("-Z", "Y").to_euler()
        cam.data.lens, cam.data.clip_start = tc, .01
        sc.render.filepath = f"{thu_muc}/{ten}_{g}.png"
        bpy.ops.render.render(write_still=True)
    bpy.data.objects.remove(cam)
