"""Bàn tay cháy đen vươn thẳng tới người xem, xuất ảnh nền trong suốt cho cảnh thắp hương (game/canh/thap_huong.gd).
blender -b --factory-startup -P blender/dung_tay_chay.py
"""
import math
import random
from pathlib import Path

import bpy
from mathutils import Vector

RA = Path(__file__).resolve().parents[1] / "game/models/tu_dung/anh/tay_chay.png"
bpy.ops.wm.read_factory_settings(use_empty=True)
C = bpy.context
random.seed(4)
khoi = []


def cau(p, r):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=20, ring_count=12, radius=r, location=p)
    khoi.append(C.object)


def ong(a, b, ra, rb):
    a, b = Vector(a), Vector(b)
    bpy.ops.mesh.primitive_cone_add(vertices=20, radius1=ra, radius2=rb, depth=(b - a).length, location=(a + b) / 2)
    C.object.rotation_euler = (b - a).to_track_quat("Z", "Y").to_euler()
    khoi.append(C.object)
    cau(a, ra)
    cau(b, rb)


# x ngang, y lên, z về phía người xem. Ngón: gốc, nghiêng ngang, độ dài ba đốt, góc gập ba đốt
NGON = [((-.62, .78, .05), -.30, (.78, .55, .44), (.4, 1.0, 1.5)), ((-.21, .95, .1), -.09, (.92, .64, .46), (.3, .95, 1.5)),
        ((.21, .90, .1), .10, (.86, .60, .46), (.5, 1.1, 1.55)), ((.58, .68, .03), .34, (.66, .44, .38), (.35, 1.0, 1.5)), ((-.62, -.15, .15), -.95, (.62, .52, .42), (.55, .75, 1.0))]
mong = []
for (goc, ngh, dai, gap) in NGON:
    p, r = Vector(goc), .155
    ong((goc[0] * .35, -.75, -.02), p, .2, .19)  # xương bàn
    for k in range(3):
        h = Vector((math.sin(ngh) * math.cos(gap[k]), math.cos(ngh) * math.cos(gap[k]), math.sin(gap[k])))
        q = p + h * dai[k]
        cau(p, r * 1.16)  # khớp lồi
        ong(p, q, r * .88, r * .8)
        p, r = q, r * .88
    mong.append((p - h * .1, p + h * .17, r))
ong((0, -.35, .0), (0, .35, .0), .42, .45)
ong((-.38, -.45, .08), (-.5, -.1, .12), .28, .22)
ong((.1, -.85, -.1), (0, -.4, 0), .30, .40)
ong((.45, -3.6, -2.6), (.1, -.85, -.1), .36, .27)  # cẳng tay lùi về phía khung ảnh
ong((.25, -3.5, -2.5), (-.05, -.85, -.05), .2, .17)
for o in khoi:
    o.select_set(True)
C.view_layer.objects.active = khoi[0]
bpy.ops.object.join()
tay = C.object
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)


def them(kieu, **kw):
    m = tay.modifiers.new(kieu, kieu)
    for k, v in kw.items():
        setattr(m, k, v)


def van(kieu, **kw):
    t = bpy.data.textures.new(kieu, kieu)
    for k, v in kw.items():
        setattr(t, k, v)
    return t


them("REMESH", mode="VOXEL", voxel_size=.022)
them("SMOOTH", iterations=14, factor=.6)
them("DISPLACE", texture=van("CLOUDS", noise_scale=.28, noise_depth=3), strength=.17, mid_level=.5)
them("DISPLACE", texture=van("VORONOI", noise_scale=.11, distance_metric="DISTANCE"), strength=-.018, mid_level=.3)
them("SMOOTH", iterations=1, factor=.3)
bpy.ops.object.shade_smooth()


def vat_lieu(ten, mong_tay=False):
    vl = bpy.data.materials.new(ten)
    vl.use_nodes = True
    n, l = vl.node_tree.nodes, vl.node_tree.links
    b = n["Principled BSDF"]
    if mong_tay:
        b.inputs["Base Color"].default_value = (.10, .07, .04, 1)
        b.inputs["Roughness"].default_value = .35
        return vl
    toa = n.new("ShaderNodeTexCoord")
    vet, nh = n.new("ShaderNodeTexVoronoi"), n.new("ShaderNodeTexNoise")
    vet.feature = "DISTANCE_TO_EDGE"
    vet.inputs["Scale"].default_value = 3.6
    nh.inputs["Scale"].default_value = 2.6
    nh.inputs["Detail"].default_value = 9
    meo = n.new("ShaderNodeMixRGB")
    meo.inputs[0].default_value = .3
    l.new(toa.outputs["Object"], meo.inputs[1])
    l.new(nh.outputs["Color"], meo.inputs[2])
    l.new(toa.outputs["Object"], nh.inputs["Vector"])
    l.new(meo.outputs[0], vet.inputs["Vector"])
    da = n.new("ShaderNodeValToRGB")  # than đen, xám tro, chỗ lột đỏ hỏn
    e = da.color_ramp.elements
    e[0].position, e[0].color = .36, (.012, .010, .009, 1)
    e[1].position, e[1].color = .74, (.30, .035, .018, 1)
    x = e.new(.52)
    x.color = (.075, .060, .050, 1)
    l.new(nh.outputs["Fac"], da.inputs[0])
    nut = n.new("ShaderNodeValToRGB")
    nut.color_ramp.elements[0].color = (1, 1, 1, 1)
    nut.color_ramp.elements[1].color = (0, 0, 0, 1)
    nut.color_ramp.elements[1].position = .035
    l.new(vet.outputs["Distance"], nut.inputs[0])
    tron = n.new("ShaderNodeMixRGB")
    tron.inputs[2].default_value = (.16, .008, .004, 1)
    thua = n.new("ShaderNodeMath")  # chỉ nứt ở chỗ da lột, không kín như vảy
    thua.operation = "MULTIPLY"
    vung = n.new("ShaderNodeValToRGB")
    vung.color_ramp.elements[0].position, vung.color_ramp.elements[1].position = .46, .60
    l.new(nh.outputs["Fac"], vung.inputs[0])
    l.new(nut.outputs[0], thua.inputs[0])
    l.new(vung.outputs[0], thua.inputs[1])
    l.new(thua.outputs[0], tron.inputs[0])
    l.new(da.outputs[0], tron.inputs[1])
    l.new(tron.outputs[0], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = .38
    lom = n.new("ShaderNodeBump")
    lom.inputs["Strength"].default_value = .8
    lom.inputs["Distance"].default_value = .05
    lom.invert = True
    l.new(thua.outputs[0], lom.inputs["Height"])
    l.new(lom.outputs[0], b.inputs["Normal"])
    return vl


tay.data.materials.clear()
tay.data.materials.append(vat_lieu("chay"))
vl_mong = vat_lieu("mong", True)
for a, b, r in mong:
    bpy.ops.mesh.primitive_cone_add(vertices=16, radius1=r * .75, radius2=r * .42, depth=(b - a).length, location=(a + b) / 2)
    C.object.rotation_euler = (b - a).to_track_quat("Z", "Y").to_euler()
    C.object.data.materials.append(vl_mong)
    bpy.ops.object.shade_smooth()

for vi_tri, manh, mau, to in [((-2.5, 2.5, 5), 260, (1, .78, .6), 1.5), ((3.5, -1, 3), 90, (1, .35, .2), 1), ((1.5, 3.5, -3), 300, (.7, .8, 1), 1.5)]:
    d = bpy.data.lights.new("den", "AREA")
    d.energy, d.color, d.size = manh, mau, to
    o = bpy.data.objects.new("den", d)
    o.location = vi_tri
    o.rotation_euler = (-Vector(vi_tri)).to_track_quat("-Z", "Y").to_euler()
    C.collection.objects.link(o)
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
cam.location = (0, .05, 6.9)
cam.data.angle = math.radians(52)
C.collection.objects.link(cam)
s = C.scene
s.camera = cam
s.render.engine = "CYCLES"
s.cycles.samples = 48
s.cycles.use_denoising = True
s.render.film_transparent = True
s.view_settings.view_transform = "Standard"
s.render.resolution_x = s.render.resolution_y = 1024
s.render.image_settings.color_mode = "RGBA"
s.render.filepath = str(RA)
bpy.ops.render.render(write_still=True)
