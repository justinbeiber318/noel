"""Ảnh thờ của bố Hạ An: dựng chân dung từ mẫu đầu người CC0 (Human Base Meshes, Blender Studio), chụp bằng Cycles.
Người trong ảnh không có thật. Làm cũ và rửa ảnh ở cong_cu/tao_anh_tho.py.
blender --background --factory-startup --python blender/chup_anh_bo.py -- <ảnh ra.png> [số mẫu]
"""
import math
import random
import sys
from pathlib import Path

import bpy
import numpy as np
from mathutils import Vector as V
from mathutils import noise
from mathutils.bvhtree import BVHTree

RA = sys.argv[sys.argv.index("--") + 1]
MAU = int(sys.argv[-1]) if sys.argv[-1].isdigit() else 160
random.seed(7)
bpy.ops.wm.read_factory_settings(use_empty=True)
canh = bpy.context.scene
with bpy.data.libraries.load(str(Path(__file__).parent / "nguon/dau_nguoi/dau_nam.blend")) as (a, b):
    b.objects = a.objects
for o in b.objects:
    canh.collection.objects.link(o)
    o.data.shade_smooth()
nguoi = bpy.data.objects["nguoi"]


def g(p, tam, s):
    return math.exp(-((p[0] - tam[0]) ** 2 + (p[1] - tam[1]) ** 2 + (p[2] - tam[2]) ** 2) / (2 * s * s))


def canh_doan(p, a, b):
    """Khoảng cách tới đoạn a–b."""
    a, b = V(a), V(b)
    k = max(0, min(1, (p - a).dot(b - a) / (b - a).length_squared))
    return (p - a.lerp(b, k)).length


NHAN = []  # nếp nhăn: (đầu, cuối, sâu, rộng)
for s in (-1, 1):
    NHAN += [((s * .0185, -.142, 1.537), (s * .027, -.137, 1.520), .0013, .0024), ((s * .027, -.137, 1.520), (s * .034, -.128, 1.503), .0014, .0026),
             ((s * .049, -.112, 1.578), (s * .058, -.100, 1.584), .0006, .0014), ((s * .049, -.112, 1.573), (s * .059, -.099, 1.572), .0006, .0014),
             ((s * .022, -.134, 1.560), (s * .038, -.128, 1.556), .0009, .0020), ((s * .0045, -.143, 1.588), (s * .0055, -.143, 1.598), .0002, .0014)]
NHAN += [((-.030, -.133, 1.612), (.026, -.134, 1.614), .0006, .0016), ((-.024, -.128, 1.624), (.030, -.127, 1.623), .0005, .0016)]

# ---------- Nắn mặt: hơi cười, cánh mũi rộng, gò má, má hóp của người ngoài bốn mươi ----------
for v in nguoi.data.vertices:
    c = v.co
    if c.z < 1.42:
        continue
    d = V((0, 0, 0))
    for s in (-1, 1):
        d += V((s * .0022, .001, .0044)) * g(c, (s * .029, -.135, 1.498), .010)
        d += V((s * .0022, 0, 0)) * g(c, (s * .014, -.145, 1.536), .008)
        d += V((s * .0016, -.0016, 0)) * g(c, (s * .052, -.115, 1.545), .014)
        d += V((-s * .0030, .001, 0)) * g(c, (s * .055, -.095, 1.505), .016)
        d += V((0, .0016, 0)) * g(c, (s * .036, -.133, 1.553), .007)  # quầng mắt
    d += V((0, .0022, 0)) * g(c, (0, -.150, 1.572), .010)  # sống mũi thấp hơn
    d += V((.0014, .0014, .0014)) * noise.noise(c * 22)
    if c.y < -.09:
        for a_, b_, sau, rong in NHAN:
            k = canh_doan(c, a_, b_) / rong
            if k < 3:
                d += V((0, 1.7 * sau * math.exp(-k * k / 2), 0))
    v.co = c + d
nguoi.data.update()
cay = BVHTree.FromPolygons([v.co.copy() for v in nguoi.data.vertices], [tuple(f.vertices) for f in nguoi.data.polygons])


# ---------- Vật liệu ----------
def vl(ten, mau, nham=.5, **k):
    m = bpy.data.materials.new(ten)
    m.use_nodes = True
    n = next(x for x in m.node_tree.nodes if x.type == "BSDF_PRINCIPLED")
    n.inputs["Base Color"].default_value = (*([mau] * 3 if isinstance(mau, float) else mau), 1)
    n.inputs["Roughness"].default_value = nham
    for ten_o, gt in k.items():
        n.inputs[ten_o.replace("_", " ")].default_value = gt
    return m, n


def nut(m, kieu, **k):
    n = m.node_tree.nodes.new(kieu)
    for a_, v_ in k.items():
        setattr(n, a_, v_)
    return n


da, n = vl("da", .4, .46, Subsurface_Weight=.12, Subsurface_Scale=.006, Specular_IOR_Level=.42)
lop = nut(da, "ShaderNodeVertexColor", layer_name="Mau")
da.node_tree.links.new(lop.outputs[0], n.inputs["Base Color"])
truoc = None
for ts, manh in ((900, .10), (260, .10), (60, .06)):  # lỗ chân lông, nếp da
    x = nut(da, "ShaderNodeTexNoise")
    x.inputs["Scale"].default_value = ts
    x.inputs["Detail"].default_value = 4
    td = nut(da, "ShaderNodeTexCoord")
    da.node_tree.links.new(td.outputs["Object"], x.inputs["Vector"])
    bp = nut(da, "ShaderNodeBump")
    bp.inputs["Strength"].default_value = manh
    bp.inputs["Distance"].default_value = .002
    da.node_tree.links.new(x.outputs[0], bp.inputs["Height"])
    if truoc:
        da.node_tree.links.new(truoc.outputs[0], bp.inputs["Normal"])
    truoc = bp
da.node_tree.links.new(truoc.outputs[0], n.inputs["Normal"])


def vung_toc(p):
    """>0 là có tóc; gần 0 là đường chân tóc."""
    if p.z < 1.48:
        return -1
    y = p.y
    moc = [(-.16, 1.640), (-.125, 1.642), (-.10, 1.632), (-.082, 1.606), (-.066, 1.592), (-.052, 1.575), (-.040, 1.590), (-.012, 1.590), (0, 1.545), (.012, 1.505), (.05, 1.492)]
    for (y0, z0), (y1, z1) in zip(moc, moc[1:]):
        if y <= y1:
            han = z0 + (z1 - z0) * max(0, min(1, (y - y0) / (y1 - y0)))
            break
    else:
        han = moc[-1][1]
    if abs(p.x) > .0795 and p.z < 1.592 and -.055 < y < .02:  # vành tai
        return -1
    return p.z - han + .004 * noise.noise(p * 90)


mau = nguoi.data.color_attributes.new("Mau", "FLOAT_COLOR", "POINT")
for i, v in enumerate(nguoi.data.vertices):
    c = v.co
    m = .43 + .025 * noise.noise(c * 45) + .02 * noise.noise(c * 160)
    m *= 1 - .22 * sum(g(c, (s * .034, -.135, 1.560), .009) for s in (-1, 1))
    moi = math.exp(-((c.z - 1.4955 - abs(c.x) * .05) / .0062) ** 2) * max(0, min(1, (.029 - abs(c.x)) / .007)) * (1 if c.y < -.13 else 0)
    m *= 1 - .36 * moi
    if c.y < -.05 and 1.44 < c.z < 1.525:  # chân râu cạo
        m *= 1 - .13 * min(1, (1.525 - c.z) / .02) * (1 - moi)
    t = max(0, min(1, vung_toc(c) / .012))
    m = m * (1 - t) + .035 * t
    mau.data[i].color = (m * 1.08, m, m * .88, 1)
nguoi.data.materials.append(da)

for ten, x0 in (("mat_trai", .033), ("mat_phai", -.033)):
    m, n = vl(ten, .55, .06, Coat_Weight=1.0)
    td = nut(m, "ShaderNodeNewGeometry")
    kc = nut(m, "ShaderNodeVectorMath", operation="DISTANCE")
    tach = nut(m, "ShaderNodeVectorMath", operation="MULTIPLY")
    tach.inputs[1].default_value = (1, 0, 1)
    kc.inputs[1].default_value = (x0, 0, 1.5742)
    dai = nut(m, "ShaderNodeValToRGB")
    r = dai.color_ramp
    r.interpolation = "LINEAR"
    r.elements[0].position, r.elements[0].color = .0, (.004, .004, .004, 1)
    r.elements[1].position, r.elements[1].color = 1, (.5, .47, .44, 1)
    for vt, c in ((.20, .004), (.24, .030), (.52, .022), (.58, .008), (.66, .48)):
        r.elements.new(vt).color = (c, c, c, 1)
    ti = nut(m, "ShaderNodeMath", operation="MULTIPLY")
    ti.inputs[1].default_value = 100
    L = m.node_tree.links
    L.new(td.outputs["Position"], tach.inputs[0])
    L.new(tach.outputs[0], kc.inputs[0])
    L.new(kc.outputs["Value"], ti.inputs[0])
    L.new(ti.outputs[0], dai.inputs[0])
    L.new(dai.outputs[0], n.inputs["Base Color"])
    bpy.data.objects[ten].data.materials.append(m)


# ---------- Tóc, lông mày, lông mi ----------
def soi(ten, ds, day, sac, nham=.3):
    cv = bpy.data.hair_curves.new(ten)
    cv.add_curves([len(s) for s in ds])
    cv.attributes["position"].data.foreach_set("vector", np.array([q for s in ds for p in s for q in p], dtype=np.float32))
    bk = cv.attributes.get("radius") or cv.attributes.new("radius", "FLOAT", "POINT")
    bk.data.foreach_set("value", np.array([day * (1 - .85 * (k / (len(s) - 1)) ** 2) for s in ds for k in range(len(s))], dtype=np.float32))
    m = bpy.data.materials.new(ten)
    m.use_nodes = True
    m.node_tree.nodes.clear()
    h = nut(m, "ShaderNodeBsdfHairPrincipled", model="CHIANG", parametrization="MELANIN")
    h.inputs["Melanin"].default_value = sac
    h.inputs["Roughness"].default_value = nham
    h.inputs["Melanin Redness"].default_value = 0
    h.inputs["Random Color"].default_value = .1
    ra = nut(m, "ShaderNodeOutputMaterial")
    m.node_tree.links.new(h.outputs[0], ra.inputs[0])
    cv.materials.append(m)
    canh.collection.objects.link(bpy.data.objects.new(ten, cv))


tam_dau = V((0, -.045, 1.60))
mat_toc, can = [], []
for f in nguoi.data.polygons:
    t = vung_toc(f.center)
    if t > -.003:
        mat_toc.append((f.center.copy(), f.normal.copy(), [nguoi.data.vertices[i].co for i in f.vertices], t))
        can.append(f.area)
NGOI = .034  # đường ngôi, lệch sang trái của ông
ds = []
for goc, phap, dinh, t in random.choices(mat_toc, can, k=52000):
    u, w = random.random(), random.random()
    p = dinh[0].lerp(dinh[1], u).lerp(dinh[-1].lerp(dinh[-2], u), w)
    if random.random() > .25 + t / .010:
        continue
    tren = max(0, min(1, (p.z - 1.618) / .03))  # 0: mai và gáy cắt ngắn, 1: tóc trên đỉnh
    cum = V((round(p.x / .006), round(p.y / .006), round(p.z / .006)))  # tóc đi theo lọn
    lon = noise.noise_vector(cum * 7.31)
    lech = noise.noise(p * 38)
    ben = 1 if p.x + random.gauss(0, .0016) > NGOI else -1
    if tren > 0:
        chai = V((ben * 1.0, .75 + .4 * lech, .10)).lerp(V((ben * .1, .8, -.6)), (1 - tren) ** .7)
    else:
        chai = V((ben * .02, .55, -1))
    chai = (chai + lon * .22 + V((random.gauss(0, .06),) * 3)).normalized()
    dai = (.009 + .036 * tren) * random.uniform(.75, 1.15)
    cao_ = (.0012 + .0095 * tren ** 1.6 * min(1, .3 + abs(p.x - NGOI) / .03)) * (1 + .35 * lech) * random.uniform(.55, 1.1)
    buoc, s, q = dai / 7, [p - phap * .0008], p.copy()
    for k in range(1, 8):
        vt, ph, _, _ = cay.find_nearest(q)
        h = (chai - ph * chai.dot(ph)).normalized()
        q = vt + h * buoc
        vt, ph, _, _ = cay.find_nearest(q)
        e = math.sin(min(1, k / 4.5) * math.pi / 2)
        q = vt.copy()
        duoi = max(0, min(1, (vt.z - 1.600) / .025))  # xuống tới mai thì ép sát đầu
        s.append(vt + ph * (cao_ * e * (.2 + .8 * duoi) + .0004))
        chai = (h + V((0, .05, -.12 * (k / 7)))).normalized()
    ds.append(s)
random.shuffle(ds)
bac = len(ds) // 14
soi("toc", ds[bac:], .000078, 1.0)
soi("toc_bac", ds[:bac], .00007, .22)
ds = []
for s in (-1, 1):
    for _ in range(620):
        u = random.random() ** .85
        x = .0135 + .040 * u
        z = 1.5905 + .0052 * math.sin(min(1, u / .62) * math.pi / 2) - .0075 * max(0, u - .62) / .38
        z += random.gauss(0, .0017 * (1 - .55 * u))
        vt = cay.ray_cast(V((s * x, -.3, z)), V((0, 1, 0)))
        if vt[0] is None:
            continue
        h = V((s * (.45 + .8 * u), 0, .9 - 1.35 * u)) + V((random.gauss(0, .18), 0, random.gauss(0, .18)))
        h = (h - vt[1] * h.dot(vt[1])).normalized()
        d = random.uniform(.005, .0085)
        ds.append([vt[0] + h * d * k / 4 + vt[1] * (.0009 * math.sin(k / 4 * 2.4) + .0001) for k in range(5)])
soi("may", ds, .000058, 1.0)
ds = []
for s in (-1, 1):  # lông mi trên: mép mí là chỗ sâu đổi đột ngột khi dò từ trên xuống
    for k in range(70):
        x = s * (.0205 + .026 * k / 69)
        truoc_ = None
        for z in np.arange(1.590, 1.570, -.0004):
            vt = cay.ray_cast(V((x, -.3, z)), V((0, 1, 0)))[0]
            if vt is None or (truoc_ and vt.y - truoc_.y > .0011):
                break
            truoc_ = vt
        if truoc_:
            d = random.uniform(.003, .005)
            ds.append([truoc_ + V((s * d * .3 * j / 3, -d * j / 3, -d * .35 * j / 3 + d * .25 * (j / 3) ** 2)) for j in range(4)])
soi("mi", ds, .00006, 1.0)


# ---------- Áo sơ mi trắng, cổ cài ----------
def co_ao(q):
    """Cao độ vòng cổ áo tại điểm q."""
    return 1.432 + (q.y + .03) * .30


ao = nguoi.copy()
ao.data = nguoi.data.copy()
canh.collection.objects.link(ao)
import bmesh  # noqa: E402

bm = bmesh.new()
bm.from_mesh(ao.data)
bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.z > co_ao(v.co) + .006], context="VERTS")
for _ in range(45):  # vải căng qua các múi cơ
    bmesh.ops.smooth_vert(bm, verts=[v for v in bm.verts if not v.is_boundary], factor=.5, use_axis_x=True, use_axis_y=True, use_axis_z=True)
bm.normal_update()
for v in bm.verts:
    c = v.co
    nep = .0065 * noise.noise(V((c.x * 9 + c.z * 16, c.y * 6, c.z * 5))) + .0035 * noise.noise(V((c.x * 34, c.y * 20, c.z * 12)))
    v.co += v.normal * (.013 + nep)
bm.to_mesh(ao.data)
bm.free()
ao.data.materials.clear()
vai, n = vl("vai", (.62, .62, .62), .85)
det = nut(vai, "ShaderNodeTexNoise")
det.inputs["Scale"].default_value = 700
bp = nut(vai, "ShaderNodeBump")
bp.inputs["Strength"].default_value = .15
bp.inputs["Distance"].default_value = .001
vai.node_tree.links.new(det.outputs[0], bp.inputs["Height"])
vai.node_tree.links.new(bp.outputs[0], n.inputs["Normal"])
ao.data.materials.append(vai)
cay_ao = BVHTree.FromPolygons([v.co.copy() for v in ao.data.vertices], [tuple(f.vertices) for f in ao.data.polygons])
bm = bmesh.new()
bm.from_mesh(nguoi.data)
bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.z < co_ao(v.co) - .022], context="VERTS")
bm.to_mesh(nguoi.data)
bm.free()


def tam(ten, ham, nu, nv, day=.0012):
    me = bpy.data.meshes.new(ten)
    vs = [ham(i / nu, j / nv) for i in range(nu + 1) for j in range(nv + 1)]
    me.from_pydata(vs, [], [(i * (nv + 1) + j, (i + 1) * (nv + 1) + j, (i + 1) * (nv + 1) + j + 1, i * (nv + 1) + j + 1) for i in range(nu) for j in range(nv)])
    o = bpy.data.objects.new(ten, me)
    canh.collection.objects.link(o)
    me.materials.append(vai)
    me.shade_smooth()
    s = o.modifiers.new("d", "SOLIDIFY")
    s.thickness = day
    s = o.modifiers.new("m", "SUBSURF")
    s.levels = s.render_levels = 1
    return o


def vong(goc, r, z):
    return V((math.sin(goc) * (.066 + r), -.032 - math.cos(goc) * (.060 + r), z))


def ve_co(s, t):
    goc = .035 + s * (math.tau - .07)
    truoc_ = max(0, math.cos(goc)) ** 2  # 1 ở trước cổ
    z0 = 1.432 - math.cos(goc) * .020
    cao_ = .030 + .006 * (1 - truoc_)
    if t < .4:  # chân cổ đứng
        k = t / .4
        return vong(goc, .001 + .002 * k, z0 - .006 + cao_ * k)
    k = (t - .4) / .6
    gap = math.sin(min(1, k * 3) * math.pi / 2)
    dai = .036 + .026 * truoc_ ** 1.5
    r = .003 + .0055 * gap + (.010 + .008 * truoc_) * k + .0014 * noise.noise(V((goc * 2.2, k * 2, 3)))
    q = vong(goc + (.16 * k * truoc_ ** 3) * (1 if goc < math.pi else -1), r, z0 - .006 + cao_ + .002 * math.sin(k * math.pi) - dai * k)
    vt = cay_ao.ray_cast(q + V((0, -.2, 0)), V((0, 1, 0)))[0] if truoc_ > .35 else None
    if vt and vt.y - .005 < q.y:  # vạt cổ nằm trên ngực áo
        q.y = vt.y - .005
    return q


tam("co", ve_co, 120, 24, .0016)


def nep(s, t):  # nẹp cúc
    z = 1.408 - s * .27
    x = .004 + (t - .5) * .032
    vt = cay_ao.ray_cast(V((x, -.5, z)), V((0, 1, 0)))[0]
    return V((x, (vt.y if vt else -.09) - .0032 + .0016 * (abs(t - .5) > .44), z))


tam("nep", nep, 50, 12, .001)
cuc, _ = vl("cuc", .75, .2)
for z in (1.401, 1.325, 1.245):
    vt = cay_ao.ray_cast(V((.004, -.5, z)), V((0, 1, 0)))[0]
    bpy.ops.mesh.primitive_torus_add(location=(.004, (vt.y if vt else -.09) - .0062, z), rotation=(math.pi / 2, 0, 0), major_radius=.0040, minor_radius=.0014)
    bpy.context.object.data.materials.append(cuc)
    bpy.ops.mesh.primitive_cylinder_add(location=(.004, (vt.y if vt else -.09) - .0056, z), rotation=(math.pi / 2, 0, 0), radius=.0040, depth=.001)
    bpy.context.object.data.materials.append(cuc)

# ---------- Hiệu ảnh: phông xám, đèn chính bên trái, đèn viền tóc ----------
phong, n = vl("phong", .28, 1.0)
bpy.ops.mesh.primitive_plane_add(size=5, location=(0, 1.0, 1.5), rotation=(math.pi / 2, 0, 0))
bpy.context.object.data.materials.append(phong)
for cho, co, w, huong in (((-.85, -1.15, 2.05), .5, 19, (0, -.08, 1.53)), ((1.0, -1.3, 1.6), 1.1, 3.6, (0, -.08, 1.5)), ((.5, .55, 2.25), .35, 3.5, (0, 0, 1.62)), ((0, .3, 1.0), .8, 10, (0, 1.0, 1.75))):
    d = bpy.data.lights.new("d", "AREA")
    d.energy, d.size = w, co
    o = bpy.data.objects.new("d", d)
    canh.collection.objects.link(o)
    o.location = cho
    o.rotation_euler = (V(huong) - o.location).to_track_quat("-Z", "Y").to_euler()
canh.world = bpy.data.worlds.new("w")
canh.world.use_nodes = True
next(x for x in canh.world.node_tree.nodes if x.type == "BACKGROUND").inputs[0].default_value = (.03, .03, .03, 1)
may = bpy.data.objects.new("may", bpy.data.cameras.new("may"))
canh.collection.objects.link(may)
may.location = (0, -1.75, 1.545)
may.rotation_euler = (V((0, -.05, 1.522)) - may.location).to_track_quat("-Z", "Y").to_euler()
may.data.lens, may.data.sensor_fit, may.data.sensor_height = 105, "VERTICAL", 27.5
canh.camera = may
canh.render.engine = "CYCLES"
tc = bpy.context.preferences.addons["cycles"].preferences
for kieu in ("OPTIX", "CUDA"):
    try:
        tc.compute_device_type = kieu
        tc.get_devices()
        for d in tc.devices:
            d.use = True
        canh.cycles.device = "GPU"
        break
    except TypeError:
        pass
canh.cycles.samples = MAU
canh.cycles.use_denoising = True
canh.render.resolution_x, canh.render.resolution_y = 960, 1280
canh.view_settings.view_transform = "Standard"
canh.render.filepath = RA
bpy.ops.render.render(write_still=True)
