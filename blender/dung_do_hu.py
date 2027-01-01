"""Đồ cho các chuyện rợn người trong nhà ông Lâm: chuột, ghế bập bênh, nồi men. Lưới Poly Haven ở blender/nguon.
blender -b -P blender/dung_do_hu.py -> game/models/tu_dung/do_hu.glb. Mỗi món nằm ở gốc toạ độ, tâm đáy; chuột quay đầu về -Z của Godot.
"""
import sys
from pathlib import Path

import bpy
import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
bpy.ops.wm.read_factory_settings(use_empty=True)
from do_tai_ve import GOC, dat  # noqa: E402

# Chuột phóng to cho bằng chuột cống thật, khoảng 47 cm cả đuôi, và xoay đầu về -Z
for ten, goc, giu, co in (("chuot", "street_rat", .2, 3.2), ("ghe_bap_benh", "Rockingchair_01", .6, 1.0), ("noi", "pot_enamel_01", 1.0, 1.0)):
    o = dat(goc, (0, 0, 0), giu=giu, co=co, xoay=(0, 0, 180 if ten == "chuot" else 0))
    o.name = ten
    p = np.array([v.co for v in o.data.vertices])
    print("KT", ten, len(o.data.polygons), (p.max(0) - p.min(0)).round(3), [m.name for m in o.data.materials])
bpy.ops.export_scene.gltf(filepath=str(GOC / "game/models/tu_dung/do_hu.glb"), export_apply=True)
