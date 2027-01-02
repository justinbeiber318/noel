"""Hạ An ba chiều trong gương phòng tắm (game/canh/an_guong.gd): đầu, tóc, mặt của blender/chup_an.py, thêm thân áo len và cánh tay.
Cùng mẫu người CC0 (Human Base Meshes, Blender Studio). Đầu quay bằng shader (vat_lieu/an_guong.gdshader), nét mặt là blend shape: lo, so, nham.
Cẳng tay phải không có ở đây: game lấy bàn tay trong tay_an.glb gắn vào chỗ khuỷu (node khuyu).
blender -b --factory-startup -P blender/dung_an_guong.py [-- <ảnh thử.png>]
"""
import sys
from pathlib import Path

THU_ANH = sys.argv[-1] if "--" in sys.argv else ""
sys.argv = ["x", "--", "thu", "."]  # bản ít sợi tóc của chup_an là đủ: trong game mỗi dải là một lọn
GOC_AN = Path(__file__).resolve().parents[1]
__file__ = str(GOC_AN / "blender/chup_an.py")
ma = Path(__file__).read_text(encoding="utf-8")
d0, d1, d2 = ma.index("# ---------- Đèn:"), ma.index("# ---------- Quay đầu:"), ma.index("def dat(do, D=None")
exec(compile(ma[:d0] + ma[d1:d2], __file__, "exec"))

NET_GAME = {ten: bieu_cam(**BIEU_CAM[ten][0]) for ten in ("lo", "so", "nham")}


def vat(ten, mau_=(.5, .5, .5)):
    m = bpy.data.materials.new(ten)
    m.use_nodes = True
    n = next(x for x in m.node_tree.nodes if x.type == "BSDF_PRINCIPLED")
    n.inputs["Base Color"].default_value = (*mau_, 1)
    n.inputs["Roughness"].default_value = .6
    return m


RA_O = []


def them(ten, dinh, mat, mau_=None, net=None, tho=(.5, .5, .5)):
    me = bpy.data.meshes.new(ten)
    me.from_pydata(np.asarray(dinh, float).tolist(), [], [tuple(int(i) for i in f) for f in mat])
    if mau_ is not None:
        x = np.ones((len(dinh), 4), np.float32)
        x[:, :3] = mau_
        me.color_attributes.new("Mau", "FLOAT_COLOR", "POINT").data.foreach_set("color", x.ravel())
    me.materials.append(vat(ten, tho))
    me.shade_smooth()
    o = bpy.data.objects.new(ten, me)
    canh.collection.objects.link(o)
    if net:
        o.shape_key_add(name="Basis")
        for t, D in net.items():
            o.shape_key_add(name=t).data.foreach_set("co", (np.asarray(dinh) + D).astype(np.float32).ravel())
    RA_O.append(o)
    return o


# ---------- Da và mắt ----------
x = np.zeros(len(DA0) * 4, np.float32)
lop_mau.data.foreach_get("color", x)
them("an_da", DA0, [f.vertices[:] for f in nguoi.data.polygons], x.reshape(-1, 4)[:, :3], NET_GAME)
for ten in MAT:
    d = bpy.data.objects[ten].data
    them("an_" + ten, [v.co for v in d.vertices], [f.vertices[:] for f in d.polygons])
dinh, mat = [], []
for o, cho_r in RANG:
    bpy.context.view_layer.objects.active = o
    q = o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh()
    dau_ = len(dinh)
    dinh += [cho_r @ v.co for v in q.vertices]
    mat += [[i + dau_ for i in f.vertices] for f in q.polygons]
them("an_rang", dinh, mat, tho=(.5, .44, .35))


# ---------- Tóc, mày, mi: dải mỏng quay mặt ra ngoài ----------
def dai(ten, Q, rong, ngoai=None, net=None, mau_=(.02, .014, .011)):
    """Q: (số sợi, số điểm, 3). ngoai: hướng ra ngoài của từng sợi, để bề mặt dải hướng về người nhìn."""
    n, k = Q.shape[:2]
    doc = np.gradient(Q, axis=1)
    doc /= np.linalg.norm(doc, axis=2, keepdims=True) + 1e-9
    if ngoai is None:
        ngoai = Q - np.stack([np.zeros((n, k)), np.full((n, k), -.035), np.minimum(Q[..., 2], 1.56)], 2)
    b = np.cross(doc, ngoai)
    b /= np.linalg.norm(b, axis=2, keepdims=True) + 1e-9
    w = rong * (1 - .75 * np.linspace(0, 1, k) ** 3)[None, :, None]
    X = np.stack([Q - b * w / 2, Q + b * w / 2], 2).reshape(-1, 3)
    o = np.arange(n * k * 2).reshape(n, k, 2)
    f = np.stack([o[:, :-1, 0], o[:, :-1, 1], o[:, 1:, 1], o[:, 1:, 0]], -1).reshape(-1, 4)
    sac = np.repeat(np.array(mau_)[None] * rng.uniform(.55, 1.5, (n, 1)), k * 2, 0)
    return them(ten, X, f, sac, {t: np.repeat(D, 2, 0) for t, D in net.items()} if net else None)


dai("an_toc_con", Q[:, ::2], .0004)
for ten, r in (("may", .0006), ("mi", .0005)):
    o = next(x for x in BAM if x.name == ten)
    X = goc_toc[o].reshape(-1, 5, 3)
    dai("an_" + ten, X, r, np.tile(np.array([0, -1., .15]), (*X.shape[:2], 1)), {t: D[BAM[o]] for t, D in NET_GAME.items()}, (.014, .010, .008))

# ---------- Áo len cả thân ----------
with bpy.data.libraries.load(str(GOC_AN / "blender/nguon/dau_nguoi/than_nu.blend")) as (a, b):
    b.objects = a.objects
me = b.objects[0].data
X = np.array([v.co for v in me.vertices])
VAI = np.array([.172, .020, 1.345])
TRUC_TAY = np.array([.262, .030, 1.080]) - VAI
DAI_TAY = np.linalg.norm(TRUC_TAY)
TRUC_TAY /= DAI_TAY


def xoay(P_, tam, truc, do, w):
    m = np.array(Matrix.Rotation(math.radians(do), 3, V(truc)))
    return P_ + w[:, None] * ((P_ - tam) @ m.T + tam - P_)


KHUYU = None
bo = np.zeros(len(X), bool)
TAY = np.zeros(len(X), bool)
for phe in (-1, 1):  # -1: tay phải của cô, gập lên cầm đèn pin
    la_tay = (X[:, 0] * phe > .160 + np.maximum(0, 1.17 - X[:, 2]) * .28) & (X[:, 2] < 1.40)
    TAY |= la_tay
    S_ = VAI * (phe, 1, 1)
    T_ = TRUC_TAY * (phe, 1, 1)
    doc = (X - S_) @ T_
    w = bac(doc, -.035, .060) * la_tay
    if phe < 0:
        bo |= la_tay & (doc > DAI_TAY + .012)
    Y = xoay(X, S_, (0, 1, 0), 13 * phe, w)  # khép tay vào người
    k = np.array([S_ + T_ * DAI_TAY])
    k = xoay(k, S_, (0, 1, 0), 13 * phe, np.ones(1))
    if phe < 0:
        Y = xoay(Y, S_, (1, 0, 0), -30, w)
        KHUYU = xoay(k, S_, (1, 0, 0), -30, np.ones(1))[0]
    X = Y
# Áo len rộng: thân áo buông thẳng từ ngực xuống, không bó eo
than_ = ~TAY & (X[:, 2] < 1.27)
NGUC = than_ & (np.abs(X[:, 2] - 1.20) < .015)
rx, truoc, sau = np.abs(X[NGUC, 0]).max(), X[NGUC, 1].min(), X[NGUC, 1].max()
for z in np.arange(.70, 1.27, .01):
    lop_ = than_ & (X[:, 2] >= z) & (X[:, 2] < z + .01)
    q = than_ & (np.abs(X[:, 2] - z - .005) < .012)
    if not lop_.any():
        continue
    m = bac(z, 1.25, 1.12)
    gy, tr, sa = (truoc + sau) / 2, X[q, 1].min(), X[q, 1].max()
    X[lop_, 0] *= 1 + m * (max(1, .97 * rx / np.abs(X[q, 0]).max()) - 1)
    d_ = X[lop_, 1] - (tr + sa) / 2
    X[lop_, 1] = (1 - m) * X[lop_, 1] + m * (gy + d_ * max(1, .93 * (sau - truoc) / (sa - tr)))
me.vertices.foreach_set("co", X.astype(np.float32).ravel())
bm = bmesh.new()
bm.from_mesh(me)
bm.verts.ensure_lookup_table()
bmesh.ops.delete(bm, geom=[bm.verts[i] for i in np.nonzero(bo)[0]], context="VERTS")
bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=(0, -.03, 1.386), plane_no=V((0, -.42, 1)).normalized(), clear_outer=True)
for _ in range(30):
    bmesh.ops.smooth_vert(bm, verts=[v for v in bm.verts if not v.is_boundary], factor=.5, use_axis_x=True, use_axis_y=True, use_axis_z=True)
bm.normal_update()
for v in bm.verts:
    c = v.co
    xa = co_ao(c) - c.z
    duoi = bac(c.z, 1.15, .85)  # áo rộng dần xuống dưới
    nep = .014 * noise.noise(V((c.x * 9 + c.z * 14, c.y * 6, c.z * 6))) + .005 * noise.noise(V((c.x * 30, c.y * 20, c.z * 14)))
    v.co += v.normal * (.014 + .008 * duoi + nep * min(1, max(0, xa) / .03) + .0045 * math.exp(-((xa - .009) / .009) ** 4))
bm.normal_update()
them("an_ao", [v.co[:] for v in bm.verts], [[v.index for v in f.verts] for f in bm.faces], tho=(.085, .105, .125))
CAY_LEN = BVHTree.FromBMesh(bm)
bm.free()
chon = rng.choice(len(P), 5600, replace=False)
T = np.concatenate([P[chon][:, ::4], P[chon][:, -1:]], 1)
for i, j in zip(*np.nonzero(T[..., 2] < 1.43)):  # áo ở đây dày hơn áo trong ảnh: đẩy tóc ra ngoài mặt áo
    vt, vp, _, kc = CAY_LEN.find_nearest(V(T[i, j]))
    if vt and kc < .05:
        sau_ = (V(T[i, j]) - vt).dot(vp)
        cao_ = .004 + .006 * (i % 7) / 7
        if sau_ < cao_:
            T[i, j] = vt + vp * cao_
dai("an_toc", T, .0026)

k = bpy.data.objects.new("khuyu", None)
k.location = KHUYU
canh.collection.objects.link(k)
RA_O.append(k)

for o in list(canh.objects):
    if o not in RA_O:
        bpy.data.objects.remove(o)
for o in RA_O:
    if o.type == "MESH":  # Godot cần UV để tính tangent
        uv = o.data.uv_layers.new(name="UVMap")
        co = np.array([v.co for v in o.data.vertices])[[l.vertex_index for l in o.data.loops]]
        uv.data.foreach_set("uv", np.stack([co[:, 0] * 8 + co[:, 1] * 3, co[:, 2] * 8 + co[:, 1] * 5], 1).astype(np.float32).ravel())
        print("LUOI", o.name, len(o.data.vertices), len(o.data.polygons))
bpy.ops.export_scene.gltf(filepath=str(GOC_AN / "game/models/tu_dung/an_guong.glb"), export_morph=True, export_morph_normal=False, export_vertex_color="ACTIVE", export_all_vertex_colors=True)
print("KHUYU", KHUYU)
