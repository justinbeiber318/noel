"""Hàm dùng chung cho các script dựng mô hình. Mặt trước mô hình quay về -Y."""
import math
import random
import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Euler, Vector

GOC = Path(__file__).resolve().parents[1]
THU_MUC_GLB = GOC / "game/models/tu_dung"


def lam_moi(hat_giong=24):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    random.seed(hat_giong)


def _tuyen_tinh(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def vat_lieu(ten, hex_mau, nham=0.95, kim_loai=0.0, phat_sang=0.0):
    mau = [_tuyen_tinh(int(hex_mau[i:i + 2], 16) / 255) for i in (1, 3, 5)] + [1.0]
    vl = bpy.data.materials.new(ten)
    vl.diffuse_color = mau
    vl.use_nodes = True
    nut = next(n for n in vl.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    nut.inputs["Base Color"].default_value = mau
    nut.inputs["Roughness"].default_value = nham
    nut.inputs["Metallic"].default_value = kim_loai
    if phat_sang:
        nut.inputs["Emission Color"].default_value = mau
        nut.inputs["Emission Strength"].default_value = phat_sang
    return vl


class Gom:
    """Gom nhiều khối đơn giản thành một mesh, mỗi mặt một vật liệu."""

    def __init__(self, ten):
        self.ten, self.dinh, self.mat, self.chi_so, self.vl = ten, [], [], [], []

    def _vl(self, vl):
        if vl not in self.vl:
            self.vl.append(vl)
        return self.vl.index(vl)

    def them(self, dinh, mat, vl):
        goc = len(self.dinh)
        self.dinh += [Vector(d) for d in dinh]
        for i, m in enumerate(mat):
            self.mat.append([goc + k for k in m])
            self.chi_so.append(self._vl(vl[i] if isinstance(vl, list) else vl))

    def hop(self, tam, co, vl, xoay=(0, 0, 0), lech=0.0):
        r = Euler(xoay).to_matrix()
        d = []
        for x in (-.5, .5):
            for y in (-.5, .5):
                for z in (-.5, .5):
                    v = Vector((x * co[0], y * co[1], z * co[2]))
                    v += Vector([random.uniform(-lech, lech) for _ in range(3)])
                    d.append(r @ v + Vector(tam))
        self.them(d, [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)], vl)

    def vong(self, cac_vong, vl):
        """Nối các vòng đỉnh thành khối kín. vl: một vật liệu hoặc danh sách theo từng đoạn."""
        n, d, m, v = len(cac_vong[0]), [], [], []
        for vg in cac_vong:
            d += vg
        for i in range(len(cac_vong) - 1):
            for k in range(n):
                a, b = i * n + k, i * n + (k + 1) % n
                m.append((a, b, b + n, a + n))
                v.append(vl[i] if isinstance(vl, list) else vl)
        m += [tuple(range(n)), tuple(range(len(d) - n, len(d)))]
        v += [vl[0], vl[-1]] if isinstance(vl, list) else [vl, vl]
        self.them(d, m, v)

    def ong(self, diem, ban_kinh, vl, n=8, lech=0.0, dep=1.0):
        """Ống đi qua các điểm; dep < 1 làm ống dẹt."""
        diem = [Vector(p) for p in diem]
        vongs = []
        for i, p in enumerate(diem):
            huong = (diem[min(i + 1, len(diem) - 1)] - diem[max(i - 1, 0)]).normalized()
            tua = Vector((0, 0, 1)) if abs(huong.z) < .9 else Vector((0, 1, 0))
            u = huong.cross(tua).normalized()
            w = huong.cross(u).normalized()
            r = ban_kinh[i] if isinstance(ban_kinh, (list, tuple)) else ban_kinh
            vongs.append([p + (u * math.cos(a) + w * math.sin(a) * dep) * r * (1 + random.uniform(-lech, lech))
                          for a in (math.tau * k / n for k in range(n))])
        self.vong(vongs, vl)

    def cau(self, tam, bk, vl, n=10, tang=6, lech=0.0, xoay=(0, 0, 0)):
        r, vongs = Euler(xoay).to_matrix(), []
        for i in range(tang + 1):
            g = math.pi * (0.04 + 0.92 * i / tang)
            vongs.append([r @ Vector((bk[0] * math.sin(g) * math.cos(a), bk[1] * math.sin(g) * math.sin(a),
                                      -bk[2] * math.cos(g))) * (1 + random.uniform(-lech, lech)) + Vector(tam)
                          for a in (math.tau * k / n for k in range(n))])
        self.vong(vongs, vl)

    def tao(self, sua_huong=True):
        me = bpy.data.meshes.new(self.ten)
        me.from_pydata(self.dinh, [], self.mat)
        for vl in self.vl:
            me.materials.append(vl)
        me.polygons.foreach_set("material_index", self.chi_so)
        if sua_huong:
            bm = bmesh.new()
            bm.from_mesh(me)
            bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
            bm.to_mesh(me)
            bm.free()
        vat = bpy.data.objects.new(self.ten, me)
        bpy.context.scene.collection.objects.link(vat)
        print(f"TAM_GIAC {self.ten}: {sum(len(p.vertices) - 2 for p in me.polygons)}")
        return vat


def xuat(ten_file, cac_vat):
    THU_MUC_GLB.mkdir(parents=True, exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    for v in cac_vat:
        v.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(THU_MUC_GLB / f"{ten_file}.glb"), use_selection=True,
                              export_format="GLB", export_yup=True, export_apply=True,
                              export_cameras=False, export_lights=False)


def xem_thu(ten, tam, xa):
    """Render 3 góc (trước, bên, chéo trên) nếu gọi kèm: -- <thư mục ảnh>."""
    if "--" not in sys.argv:
        return
    dich = Path(sys.argv[sys.argv.index("--") + 1])
    canh = bpy.context.scene
    canh.render.engine = "BLENDER_WORKBENCH"
    canh.display.shading.light = "STUDIO"
    canh.display.shading.color_type = "MATERIAL"
    canh.display.shading.show_cavity = True
    canh.render.resolution_x = canh.render.resolution_y = 640
    may = bpy.data.objects.new("may", bpy.data.cameras.new("may"))
    canh.collection.objects.link(may)
    canh.camera = may
    for goc, huong in {"truoc": (0, -1, .08), "ben": (1, 0, .08), "cheo": (.75, -1, .6)}.items():
        may.location = Vector(tam) + Vector(huong).normalized() * xa
        may.rotation_euler = (Vector(tam) - may.location).to_track_quat("-Z", "Y").to_euler()
        canh.render.filepath = str(dich / f"{ten}_{goc}.png")
        bpy.ops.render.render(write_still=True)
