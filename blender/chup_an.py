"""Hạ An nhìn vào kính khung ảnh thờ: dựng từ mẫu người CC0 (Human Base Meshes, Blender Studio), chụp bằng Cycles, nền trong suốt.
Người trong ảnh không có thật. Dùng ở game/canh/kinh_soi.gd. Ra an_soi/00.png…: cùng một người quay đầu dần, GOC_DAU độ mỗi ảnh; mắt liếc đi trước, đầu theo sau.
blender -b --factory-startup -P blender/chup_an.py -- [thu | chan | le]   (chan, le: chia đôi số ảnh cho hai lượt chạy)
"""
import math
import random
import sys
from pathlib import Path

import bmesh
import bpy
import numpy as np
from mathutils import Matrix
from mathutils import Vector as V
from mathutils import noise
from mathutils.bvhtree import BVHTree

THU = sys.argv[-1] == "thu"
GOC_DAU = list(range(-35, 66, 5))  # độ; dương là quay về vai trái cô, nơi lão đứng. kinh_soi.gd dùng lại
GOC = Path(__file__).resolve().parents[1]
RA = GOC / "game/models/tu_dung/anh"
random.seed(5)
rng = np.random.default_rng(5)
bpy.ops.wm.read_factory_settings(use_empty=True)
canh = bpy.context.scene
with bpy.data.libraries.load(str(GOC / "blender/nguon/dau_nguoi/dau_nu.blend")) as (a, b):
    b.objects = a.objects
for o in b.objects:
    canh.collection.objects.link(o)
    o.data.shade_smooth()
nguoi = bpy.data.objects["nguoi"]
MAT = {}
for ten in ("mat_trai", "mat_phai"):
    c = np.array([v.co for v in bpy.data.objects[ten].data.vertices])
    MAT[ten] = V((c.min(0) + c.max(0)) / 2)
giua = (MAT["mat_trai"].x + MAT["mat_phai"].x) / 2  # hai mắt trong bộ mẫu lệch khỏi trục mặt
for ten in MAT:
    for v in bpy.data.objects[ten].data.vertices:
        v.co.x -= giua
    MAT[ten].x -= giua
MX, MZ = abs(MAT["mat_trai"].x), MAT["mat_trai"].z


def g(p, tam, s):
    return math.exp(-((p[0] - tam[0]) ** 2 + (p[1] - tam[1]) ** 2 + (p[2] - tam[2]) ** 2) / (2 * s * s))


# ---------- Nắn mặt: sống mũi thấp, mặt tròn hơn, quầng mắt thiếu ngủ, hai bên không đều hẳn ----------
for v in nguoi.data.vertices:
    c = v.co
    if c.z < 1.40:
        continue
    d = V((0, .0030, 0)) * g(c, (0, -.140, MZ - .004), .011) + V((0, .0020, -.0006)) * g(c, (0, -.158, 1.503), .010)
    for s in (-1, 1):
        d += V((s * .0024, -.0012, 0)) * g(c, (s * .045, -.105, 1.487), .017)
        d += V((-s * .0016, .0004, .0010)) * g(c, (s * .034, -.095, 1.437), .016)
        d += V((0, .0010, 0)) * g(c, (s * .032, -.128, MZ - .017), .006)
    v.co = c + d + V((.0007, .0007, .0007)) * noise.noise(c * 20)
nguoi.data.update()
CAY = BVHTree.FromPolygons([v.co.copy() for v in nguoi.data.vertices], [tuple(f.vertices) for f in nguoi.data.polygons])


def vl(ten, mau, nham=.5, **k):
    m = bpy.data.materials.new(ten)
    m.use_nodes = True
    n = next(x for x in m.node_tree.nodes if x.type == "BSDF_PRINCIPLED")
    n.inputs["Base Color"].default_value = (*mau, 1)
    n.inputs["Roughness"].default_value = nham
    for o_, gt in k.items():
        n.inputs[o_.replace("_", " ")].default_value = gt
    return m, n


def nut(m, kieu, **k):
    n = m.node_tree.nodes.new(kieu)
    for a_, v_ in k.items():
        setattr(n, a_, v_)
    return n


def san(m, n, cac):
    """Chồng vài lớp sần nhỏ dần."""
    truoc = None
    L = m.node_tree.links
    td = nut(m, "ShaderNodeTexCoord")
    for ts, manh in cac:
        x = nut(m, "ShaderNodeTexNoise")
        x.inputs["Scale"].default_value = ts
        x.inputs["Detail"].default_value = 4
        L.new(td.outputs["Object"], x.inputs["Vector"])
        bp = nut(m, "ShaderNodeBump")
        bp.inputs["Strength"].default_value = manh
        bp.inputs["Distance"].default_value = .002
        L.new(x.outputs[0], bp.inputs["Height"])
        if truoc:
            L.new(truoc.outputs[0], bp.inputs["Normal"])
        truoc = bp
    L.new(truoc.outputs[0], n.inputs["Normal"])


da, n = vl("da", (.6, .4, .3), .44, Subsurface_Weight=.16, Subsurface_Scale=.006, Specular_IOR_Level=.42)
n.inputs["Subsurface Radius"].default_value = (1, .32, .16)
lop = nut(da, "ShaderNodeVertexColor", layer_name="Mau")
da.node_tree.links.new(lop.outputs[0], n.inputs["Base Color"])
san(da, n, ((1000, .07), (300, .07)))


def chan_toc(p):
    """>0 là da đầu có tóc; 0 là đường chân tóc."""
    moc = [(-.16, 1.603), (-.118, 1.601), (-.100, 1.590), (-.086, 1.575), (-.074, 1.553), (-.060, 1.535), (-.045, 1.541), (-.022, 1.535), (-.014, 1.480), (.03, 1.462), (.09, 1.462)]
    han = moc[-1][1]
    for (y0, z0), (y1, z1) in zip(moc, moc[1:]):
        if p.y <= y1:
            han = z0 + (z1 - z0) * max(0, min(1, (p.y - y0) / (y1 - y0)))
            break
    return p.z - han + .004 * noise.noise(p * 70)


mau = nguoi.data.color_attributes.new("Mau", "FLOAT_COLOR", "POINT")
DA, MOI, HONG, TOI = V((.60, .375, .262)), V((.40, .135, .115)), V((.60, .26, .19)), V((.34, .20, .16))
for i, v in enumerate(nguoi.data.vertices):
    c = v.co
    m = DA * (1 + .05 * noise.noise(c * 45) + .04 * noise.noise(c * 170))
    ho = sum(g(c, (s * .046, -.115, 1.492), .016) for s in (-1, 1)) * .5 + g(c, (0, -.165, 1.505), .010) * .45
    m = m.lerp(HONG, min(.6, ho))
    m = m.lerp(TOI, min(.6, .55 * sum(g(c, (s * .030, -.130, MZ - .014), .007) + .5 * g(c, (s * MX, -.13, MZ + .010), .007) for s in (-1, 1))))
    moi = math.exp(-((c.z - 1.4645) / .0066) ** 4) * max(0, min(1, (.0255 - abs(c.x)) / .006)) * (1 if c.y < -.125 else 0)
    m = m.lerp(MOI, .85 * moi)
    t = max(0, min(1, chan_toc(c) / .012))
    m = m.lerp(V((.03, .022, .02)), t)
    mau.data[i].color = (*m, 1)
nguoi.data.materials.append(da)

TRONG = []
for ten, tam in MAT.items():
    m, n = vl(ten, (.6, .5, .45), .05, Coat_Weight=1.0)
    L = m.node_tree.links
    td = nut(m, "ShaderNodeTexCoord")
    tach = nut(m, "ShaderNodeVectorMath", operation="MULTIPLY")
    tach.inputs[1].default_value = (1, 0, 1)
    kc = nut(m, "ShaderNodeVectorMath", operation="DISTANCE")
    kc.inputs[1].default_value = (tam.x, 0, tam.z)
    TRONG.append((kc.inputs[1], tam))
    nhan = nut(m, "ShaderNodeMath", operation="MULTIPLY")
    nhan.inputs[1].default_value = 100
    dai = nut(m, "ShaderNodeValToRGB")
    r = dai.color_ramp
    r.elements[0].color = (.002, .002, .002, 1)
    r.elements[1].color = (.50, .38, .33, 1)
    for vt, c in ((.21, (.002, .002, .002)), (.26, (.060, .024, .010)), (.50, (.035, .013, .006)), (.60, (.006, .004, .003)), (.69, (.56, .49, .45))):
        r.elements.new(vt).color = (*c, 1)
    L.new(td.outputs["Object"], tach.inputs[0])
    L.new(tach.outputs[0], kc.inputs[0])
    L.new(kc.outputs["Value"], nhan.inputs[0])
    L.new(nhan.outputs[0], dai.inputs[0])
    L.new(dai.outputs[0], n.inputs["Base Color"])
    bpy.data.objects[ten].data.materials.append(m)


# ---------- Áo len cổ tròn ----------
ao = nguoi.copy()
ao.data = nguoi.data.copy()
canh.collection.objects.link(ao)


def co_ao(q):
    return 1.386 + (q.y + .03) * .42


bm = bmesh.new()
bm.from_mesh(ao.data)
bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=(0, -.03, 1.386), plane_no=V((0, -.42, 1)).normalized(), clear_outer=True)
for _ in range(60):
    bmesh.ops.smooth_vert(bm, verts=[v for v in bm.verts if not v.is_boundary], factor=.5, use_axis_x=True, use_axis_y=True, use_axis_z=True)
bm.normal_update()
for v in bm.verts:
    c = v.co
    xa = co_ao(c) - c.z
    nep = .007 * noise.noise(V((c.x * 9 + c.z * 14, c.y * 6, c.z * 6))) + .003 * noise.noise(V((c.x * 30, c.y * 20, c.z * 14)))
    bo = .0045 * math.exp(-((xa - .009) / .009) ** 4)  # bo cổ dày hơn
    v.co += v.normal * (.010 + nep * min(1, xa / .03) + bo)
bm.to_mesh(ao.data)
bm.free()
ao.data.materials.clear()
len_, n = vl("len", (.085, .105, .125), .95, Sheen_Weight=.5)
L = len_.node_tree.links
td = nut(len_, "ShaderNodeTexCoord")
song = nut(len_, "ShaderNodeTexWave", wave_type="BANDS", bands_direction="X")
song.inputs["Scale"].default_value = 150
song.inputs["Distortion"].default_value = 1.2
song2 = nut(len_, "ShaderNodeTexWave", wave_type="BANDS", bands_direction="Z")
song2.inputs["Scale"].default_value = 170
song2.inputs["Distortion"].default_value = 1.5
tron = nut(len_, "ShaderNodeMath", operation="MULTIPLY")
for x in (song, song2):
    L.new(td.outputs["Object"], x.inputs["Vector"])
L.new(song.outputs["Fac"], tron.inputs[0])
L.new(song2.outputs["Fac"], tron.inputs[1])
bp = nut(len_, "ShaderNodeBump")
bp.inputs["Strength"].default_value = .7
bp.inputs["Distance"].default_value = .0014
L.new(tron.outputs[0], bp.inputs["Height"])
L.new(bp.outputs[0], n.inputs["Normal"])
ao.data.materials.append(len_)
s = ao.modifiers.new("d", "SOLIDIFY")
s.thickness = .003
bm = bmesh.new()  # da nằm trong áo thì bỏ
bm.from_mesh(nguoi.data)
bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.z < co_ao(v.co) - .025], context="VERTS")
bm.to_mesh(nguoi.data)
bm.free()
CAY_AO = BVHTree.FromPolygons([v.co.copy() for v in ao.data.vertices], [tuple(f.vertices) for f in ao.data.polygons])


# ---------- Tóc ----------
def soi(ten, P, day, sac, nham=.26):
    """P: (số sợi, số điểm, 3)."""
    k = P.shape[1]
    cv = bpy.data.hair_curves.new(ten)
    cv.add_curves([k] * len(P))
    cv.attributes["position"].data.foreach_set("vector", P.astype(np.float32).ravel())
    bk = cv.attributes.get("radius") or cv.attributes.new("radius", "FLOAT", "POINT")
    bk.data.foreach_set("value", np.tile(day * (1 - .8 * np.linspace(0, 1, k) ** 4), len(P)).astype(np.float32))
    m = bpy.data.materials.new(ten)
    m.use_nodes = True
    m.node_tree.nodes.clear()
    h = nut(m, "ShaderNodeBsdfHairPrincipled", model="CHIANG", parametrization="MELANIN")
    h.inputs["Melanin"].default_value = sac
    h.inputs["Roughness"].default_value = nham
    h.inputs["Melanin Redness"].default_value = .25
    h.inputs["Random Color"].default_value = .12
    ra = nut(m, "ShaderNodeOutputMaterial")
    m.node_tree.links.new(h.outputs[0], ra.inputs[0])
    cv.materials.append(m)
    canh.collection.objects.link(bpy.data.objects.new(ten, cv))


NGOI, DIEM, BUOC = -.012, 52, .0078  # đường ngôi lệch nhẹ
o_dau, can = [], []
for f in nguoi.data.polygons:
    if chan_toc(f.center) > 0:
        o_dau.append(f)
        can.append(f.area)
can = np.array(can) / sum(can)
TAM = V((0, -.045, 1.56))


def chai_soi(p, ph):
    """Một sợi dẫn: rẽ từ đường ngôi, ôm đầu ra sau tai, rồi rủ xuống trước và sau vai."""
    ben = 1 if p.x > NGOI else -1
    cao_ = .0035 + .007 * max(0, min(1, (p.z - 1.56) / .06)) * random.uniform(.5, 1)
    truoc = max(0, min(1, (-.045 - p.y) / .05))
    h = V((ben, .25 + .55 * truoc, .05))
    q, ds = p.copy(), [p - ph * .001]
    dai = random.uniform(.66, 1.0) * DIEM
    for k in range(1, DIEM):
        if k > dai:
            ds.append(ds[-1] + (ds[-1] - ds[-2]) * .05)
            continue
        trong_luc = .12 + .30 * min(1, k / 14)
        h = (h + V((0, 0, -1)) * trong_luc)
        if q.z < 1.53 and q.z > 1.44:  # ôm vào hàm và cổ
            h += V((-ben * .16, -.02 * truoc, 0))
        h += noise.noise_vector(V((q.x * 9, q.y * 9, q.z * 11))) * .085
        h.normalize()
        q = q + h * BUOC
        for cay, cach in ((CAY, cao_ if q.z > 1.50 else .006), (CAY_AO, .0055)):
            vt, vp, _, kc = cay.find_nearest(q)
            if vt and kc < .05 and (q - vt).dot(vp) < cach * min(1, k / 3):
                q = vt + vp * cach * min(1, k / 3)
                h = h - vp * min(0, h.dot(vp))
        if q.z > 1.485:  # tóc nằm sát đầu, không phồng ra
            vt, vp, _, kc = CAY.find_nearest(q)
            if kc > cao_ * 1.7:
                q = q - (q - vt).normalized() * (kc - cao_ * 1.7) * .45
        ds.append(q.copy())
    return ds


dan, goc_dan = [], []
for i in rng.choice(len(o_dau), 1700 if not THU else 1100, p=can):
    f = o_dau[i]
    dan.append(chai_soi(f.center.copy(), f.normal))
    goc_dan.append(f.center)
dan, goc_dan = np.array(dan), np.array(goc_dan)
n_soi = 62000 if not THU else 26000
i_mat = rng.choice(len(o_dau), n_soi, p=can)
goc = np.array([o_dau[i].center for i in i_mat]) + rng.normal(0, .0009, (n_soi, 3))
ben_g, ben_d = goc[:, 0] > NGOI, goc_dan[:, 0] > NGOI
P = np.zeros((n_soi, DIEM, 3))
for a_ in range(0, n_soi, 4000):  # mỗi sợi nằm giữa ba sợi dẫn gần nhất cùng bên ngôi
    x = goc[a_:a_ + 4000]
    kc = np.linalg.norm(x[:, None] - goc_dan[None], axis=2) + (ben_g[a_:a_ + 4000, None] != ben_d[None]) * 9
    gan = np.argpartition(kc, 3, axis=1)[:, :3]
    w = 1 / (np.take_along_axis(kc, gan, 1) + .0008) ** 1.6
    w /= w.sum(1, keepdims=True)
    lech = x - (dan[gan, 0] * w[..., None]).sum(1)
    giam = np.linspace(1, .55, DIEM)[None, :, None]
    P[a_:a_ + 4000] = (dan[gan] * w[..., None, None]).sum(1) + lech[:, None] * giam
t = np.linspace(0, 1, DIEM)
pha = rng.uniform(0, 6.28, (n_soi, 3, 1))
bien = rng.gamma(1.3, .0011, (n_soi, 1, 1))  # vài sợi bay ra khỏi nếp
cat = rng.uniform(.74, 1, n_soi) * (DIEM - 1)  # đuôi tóc so le
chi = np.minimum(np.arange(DIEM)[None], cat[:, None])
P = np.take_along_axis(P, np.floor(chi).astype(int)[..., None], 1) + rng.normal(0, 1e-5, P.shape)
P += (np.sin(t[None, None] * rng.uniform(5, 16, (n_soi, 3, 1)) + pha) * t[None, None]).transpose(0, 2, 1) * bien
soi("toc", P, .00006 if not THU else .00009, .97)

bay = rng.choice(n_soi, 260)  # tóc con quanh trán và ngôi
Q = P[bay][:, :20].copy()
Q += (np.linspace(0, 1, 20)[None, :, None] ** 1.4) * rng.normal(0, .010, (260, 1, 3)) + np.array([0, -.003, .004])[None, None] * np.linspace(0, 1, 20)[None, :, None]
soi("toc_con", Q, .00004, .9)

# ---------- Lông mày, lông mi ----------
ds = []
for s in (-1, 1):
    for _ in range(560):
        u = random.random() ** .9
        x = .0125 + .037 * u
        z = MZ + .0205 + .0045 * math.sin(min(1, u / .66) * math.pi / 2) - .0070 * max(0, u - .66) / .34 + random.gauss(0, .0013 * (1 - .6 * u))
        vt = CAY.ray_cast(V((s * x, -.3, z)), V((0, 1, 0)))
        if vt[0] is None:
            continue
        h = V((s * (.5 + .8 * u), 0, .8 - 1.25 * u)) + V((random.gauss(0, .15), 0, random.gauss(0, .15)))
        h = (h - vt[1] * h.dot(vt[1])).normalized()
        d = random.uniform(.0045, .0075)
        ds.append([vt[0] + h * d * k / 4 + vt[1] * (.0008 * math.sin(k / 4 * 2.4) + .0001) for k in range(5)])
soi("may", np.array(ds), .000045, .95)
ds = []
for s in (-1, 1):
    for k in range(95):
        x = s * (MX - .0135 + .028 * k / 94)
        truoc = None
        for z in np.arange(MZ + .016, MZ - .004, -.0003):
            vt = CAY.ray_cast(V((x, -.3, z)), V((0, 1, 0)))[0]
            if vt is None or (truoc and vt.y - truoc.y > .0011):
                break
            truoc = vt
        if truoc:
            d = random.uniform(.0045, .007)
            ngoai = (k / 94 - .35) * .9
            ds.append([truoc + V((s * d * ngoai * j / 4, -d * j / 4, -d * .30 * j / 4 + d * .75 * (j / 4) ** 2)) for j in range(5)])
soi("mi", np.array(ds), .00007, 1.0)

# ---------- Đèn: hai đèn quả nhót hắt từ dưới, cửa sổ bên phải cô, viền tóc ----------
for cho, co, w, sac in (((-.30, -.80, 1.36), .22, 2.6, (1, .66, .45)), ((.30, -.80, 1.36), .22, 2.0, (1, .66, .45)), ((-1.3, -.7, 1.9), .8, 15, (.95, .97, 1)), ((.9, -1.3, 1.7), 1.2, 4.0, (1, .95, .88)), ((.3, .9, 2.1), .5, 9, (.9, .95, 1))):
    d = bpy.data.lights.new("d", "AREA")
    d.energy, d.size, d.color = w, co, sac
    o = bpy.data.objects.new("d", d)
    canh.collection.objects.link(o)
    o.location = cho
    o.rotation_euler = (V((0, -.06, 1.5)) - o.location).to_track_quat("-Z", "Y").to_euler()
canh.world = bpy.data.worlds.new("w")
canh.world.use_nodes = True
next(x for x in canh.world.node_tree.nodes if x.type == "BACKGROUND").inputs[0].default_value = (.05, .05, .05, 1)
may = bpy.data.objects.new("may", bpy.data.cameras.new("may"))
canh.collection.objects.link(may)
may.location = (0, -1.85, MZ - .10)  # kính thấp hơn mắt một chút
may.rotation_euler = (math.pi / 2, 0, 0)
RONG = .60  # bề rộng ảnh tính bằng mét ở chỗ khuôn mặt, kinh_soi.gd dùng lại số này
may.data.sensor_width = 36
may.data.lens = 36 * 1.75 / RONG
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
canh.cycles.samples = 24 if THU else 64
canh.cycles.use_denoising = True
canh.render.film_transparent = True
canh.render.resolution_x = canh.render.resolution_y = 768
canh.render.image_settings.color_mode = "RGBA"
canh.view_settings.view_transform = "Standard"

# ---------- Quay đầu: cổ vặn dần từ vai lên, vai theo một phần ----------
TRUC = np.array([0, -.040])
goc_luoi = {o: np.array([v.co for v in o.data.vertices]) for o in (nguoi, ao)}
goc_toc = {}
for o in canh.objects:
    if o.type == "CURVES":
        x = np.zeros(len(o.data.attributes["position"].data) * 3, np.float32)
        o.data.attributes["position"].data.foreach_get("vector", x)
        goc_toc[o] = x.reshape(-1, 3)


def quay(X, do):
    k = np.clip((X[:, 2] - 1.375) / .095, 0, 1)
    a_ = math.radians(do) * (.16 + .84 * k * k * (3 - 2 * k))
    x, y = X[:, 0] - TRUC[0], X[:, 1] - TRUC[1]
    return np.stack([x * np.cos(a_) - y * np.sin(a_) + TRUC[0], x * np.sin(a_) + y * np.cos(a_) + TRUC[1], X[:, 2]], 1)


(RA / "an_soi").mkdir(exist_ok=True)
for so, do in enumerate(GOC_DAU):
    if THU and do not in (0, 15, 60) or sys.argv[-1] == "chan" and so % 2 or sys.argv[-1] == "le" and so % 2 == 0:
        continue
    for o, X in goc_luoi.items():
        o.data.vertices.foreach_set("co", quay(X, do).astype(np.float32).ravel())
        o.data.update()
    for o, X in goc_toc.items():
        o.data.attributes["position"].data.foreach_set("vector", quay(X, do).astype(np.float32).ravel())
        o.data.update_tag()
    liec = .0046 * max(-1, min(1, do / 15)) * (1 - .45 * max(0, (abs(do) - 20) / 45))
    for (o_, tam), ten in zip(TRONG, MAT):
        o = bpy.data.objects[ten]
        o.matrix_world = Matrix.Translation((TRUC[0], TRUC[1], 0)) @ Matrix.Rotation(math.radians(do), 4, "Z") @ Matrix.Translation((-TRUC[0], -TRUC[1], 0))
        o_.default_value = (tam.x + liec, 0, tam.z)
    canh.render.filepath = str(RA / "an_soi" / f"{so:02d}.png")
    bpy.ops.render.render(write_still=True)
