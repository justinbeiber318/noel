"""Render cây thông con (Poly Haven fir_sapling, CC0) thành ảnh thẻ có tuyết, làm rừng nền ở xa.

Gọi: blender --background --python blender/dung_the_thong.py -- <đường dẫn fir_sapling_2k.gltf>
"""
import sys
from pathlib import Path

import bpy

nguon = sys.argv[sys.argv.index("--") + 1]
dich = Path(__file__).resolve().parents[1] / "game/models/tu_dung/the_thong.png"
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=nguon)
canh = bpy.context.scene
for o in list(canh.objects):
    if o.type == "MESH":
        o.hide_render = not o.name.startswith("fir_sapling_a")
for vl in bpy.data.materials:
    if not vl.use_nodes:
        continue
    nt = vl.node_tree
    bsdf = next((n for n in nt.nodes if n.type == "BSDF_PRINCIPLED"), None)
    if not bsdf:
        continue
    vao = bsdf.inputs["Base Color"]
    hinh = nt.nodes.new("ShaderNodeNewGeometry")
    tach = nt.nodes.new("ShaderNodeSeparateXYZ")
    khoang = nt.nodes.new("ShaderNodeMapRange")
    khoang.inputs["From Min"].default_value, khoang.inputs["From Max"].default_value = .25, .75
    tron = nt.nodes.new("ShaderNodeMix")
    tron.data_type = "RGBA"
    a, b = [s for s in tron.inputs if s.type == "RGBA"][:2]
    nt.links.new(vao.links[0].from_socket, a)
    b.default_value = (.75, .8, .86, 1)
    nt.links.new(hinh.outputs["Normal"], tach.inputs[0])
    nt.links.new(tach.outputs[2], khoang.inputs["Value"])
    nt.links.new(khoang.outputs[0], tron.inputs[0])
    nt.links.new(next(s for s in tron.outputs if s.type == "RGBA"), vao)
    bsdf.inputs["Roughness"].default_value = 1
tg = bpy.data.worlds.new("w")
canh.world = tg
tg.use_nodes = True
next(n for n in tg.node_tree.nodes if n.type == "BACKGROUND").inputs[0].default_value = (1, 1, 1, 1)
may = bpy.data.objects.new("may", bpy.data.cameras.new("may"))
canh.collection.objects.link(may)
canh.camera = may
may.data.type, may.data.ortho_scale = "ORTHO", 1.32
may.location, may.rotation_euler = (0, -5, .65), (1.5708, 0, 0)
canh.render.engine = "CYCLES"
canh.cycles.samples = 24
canh.render.film_transparent = True
canh.render.resolution_x, canh.render.resolution_y = 768, 1024
canh.view_settings.view_transform = "Standard"
canh.render.image_settings.file_format = "PNG"
canh.render.image_settings.color_mode = "RGBA"
canh.render.filepath = str(dich)
bpy.ops.render.render(write_still=True)
