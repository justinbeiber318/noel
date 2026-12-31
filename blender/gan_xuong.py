"""Gắn xương cho Lão Khang: dựng bộ xương và chia trọng số theo vị trí đỉnh. dung_lao_khang_ta_thuc.py gọi.

Dáng nghỉ của xương chính là dáng tượng, nên không đặt cử động thì hình giữ nguyên như cũ.
"""
import bmesh
import bpy
import numpy as np
from mathutils import Vector

from vai_mo_phong import toa_do

V = Vector
HONG = V((0, .02, .98))
# tên: (cha, đầu xương, đuôi xương)
XUONG = {
    "goc": (None, (0, 0, 0), (0, 0, .2)),
    "hong": ("goc", HONG, (0, .02, 1.12)),
    "lung": ("hong", (0, .02, 1.12), (0, .04, 1.38)),
    "nguc": ("lung", (0, .04, 1.38), (0, .03, 1.62)),
    "dau": ("nguc", (0, -.02, 1.68), (0, -.05, 1.95)),
    "chop_mu": ("dau", (-.02, -.08, 2.14), (-.10, .02, 2.22)),
    "tay_tren_p": ("nguc", (-.25, .04, 1.58), (-.40, .06, 1.24)),
    "tay_duoi_p": ("tay_tren_p", (-.40, .06, 1.24), (-.43, -.07, .90)),
    "ban_tay_p": ("tay_duoi_p", (-.43, -.07, .90), (-.44, -.11, .76)),
    "tay_tren_t": ("nguc", (.25, .04, 1.58), (.44, -.10, 1.27)),
    "tay_duoi_t": ("tay_tren_t", (.44, -.10, 1.27), (.27, -.33, 1.41)),
    "ban_tay_t": ("tay_duoi_t", (.27, -.33, 1.41), (.19, -.44, 1.47)),
    "bao": ("nguc", (.24, .12, 1.78), (.18, .60, 1.05)),
    "chuong": ("hong", (.16, -.22, 1.08), (.16, -.22, .85)),
    "dui_p": ("hong", (-.12, .03, .95), (-.13, .015, .52)),
    "cang_p": ("dui_p", (-.13, .015, .52), (-.14, .08, .10)),
    "chan_p": ("cang_p", (-.14, .08, .10), (-.16, -.17, .05)),
    "dui_t": ("hong", (.12, .00, .95), (.13, -.045, .52)),
    "cang_t": ("dui_t", (.13, -.045, .52), (.14, .01, .10)),
    "chan_t": ("cang_t", (.14, .01, .10), (.16, -.24, .05)),
}

CAO_THAN = [.30, .60, .90, 1.08, 1.30, 1.50, 1.63, 1.73]
RONG_THAN = [.385, .33, .275, .235, .285, .315, .28, .19]


def muot(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def cach_doan(p, a, b):
    a, b = np.array(a), np.array(b)
    t = np.clip((p - a) @ (b - a) / ((b - a) @ (b - a)), 0, 1)
    return np.linalg.norm(p - a - t[:, None] * (b - a), axis=1)


def doc_tay(p, phe):
    """Trọng số dọc cánh tay: trên, dưới, bàn. Nối êm ở khuỷu và cổ tay."""
    vai, khuyu = (np.array(XUONG[f"tay_{q}_{phe}"][1]) for q in ("tren", "duoi"))
    tay = np.array(XUONG[f"ban_tay_{phe}"][1])
    huong_k = (khuyu - vai) / np.linalg.norm(khuyu - vai) + (tay - khuyu) / np.linalg.norm(tay - khuyu)
    huong_k /= np.linalg.norm(huong_k)
    huong_t = (tay - khuyu) / np.linalg.norm(tay - khuyu)
    qua_k = muot(-.07, .07, (p - khuyu) @ huong_k)
    qua_t = muot(-.03, .03, (p - tay) @ huong_t)
    return {f"tay_tren_{phe}": 1 - qua_k, f"tay_duoi_{phe}": qua_k * (1 - qua_t), f"ban_tay_{phe}": qua_k * qua_t}


def than(p):
    """Thân áo: ngực, lưng, hông theo cao độ; vạt dưới theo hai chân."""
    x, z = p[:, 0], p[:, 2]
    nguc = muot(1.26, 1.46, z)
    lung = muot(1.06, 1.24, z) * (1 - nguc)
    hong = 1 - nguc - lung
    vat = muot(.98, .45, z)  # càng xuống vạt càng theo chân
    trai = muot(-.17, .17, x)
    cang = muot(.62, .30, z)
    w = {"nguc": nguc, "lung": lung, "hong": hong * (1 - .85 * vat)}
    for phe, k in (("p", 1 - trai), ("t", trai)):
        w[f"dui_{phe}"] = hong * .85 * vat * k * (1 - .75 * cang)
        w[f"cang_{phe}"] = hong * .85 * vat * k * .75 * cang
    return w


def ao(p):
    w = than(p)
    x = p[:, 0]
    for phe, dau in (("p", -1), ("t", 1)):
        a, b, c = (XUONG[f"tay_tren_{phe}"][1], XUONG[f"tay_duoi_{phe}"][1], XUONG[f"ban_tay_{phe}"][1])
        d_tay = np.minimum(cach_doan(p, a, b), cach_doan(p, b, c))
        # So với bán kính ống tay và bán kính thân áo ở cùng độ cao: bên nào gần hơn thì theo bên đó.
        # Gần vai nối rộng cho êm, từ khuỷu xuống tách gọn để ống tay không dính vạt áo.
        rx = np.interp(p[:, 2], CAO_THAN, RONG_THAN)
        e = np.hypot(p[:, 0] / rx, (p[:, 1] - .03) / (rx * .88))
        diem = d_tay / .122 - e
        hep = muot(1.45, 1.22, p[:, 2])
        nua = .34 * (1 - hep) + .02 * hep
        k = muot(-1, 1, (.10 - diem) / nua) * muot(.15, .22, x * dau) * muot(.68, .72, p[:, 2])
        for t in w:
            w[t] = w[t] * (1 - k)
        for t, q in doc_tay(p, phe).items():
            w[t] = w.get(t, 0) + q * k
    return w


def mu(p):
    dau = muot(1.60, 1.80, p[:, 2])
    chop = muot(2.09, 2.19, p[:, 2]) + muot(.02, .10, p[:, 1]) * muot(1.98, 2.05, p[:, 2])
    chop = np.clip(chop, 0, 1) * dau
    return {"nguc": 1 - dau, "dau": dau - chop, "chop_mu": chop}


def bao(p):
    than_bao = muot(-.05, .28, p[:, 1])
    tay = muot(-.10, -.26, p[:, 1])
    return {"bao": than_bao, "ban_tay_t": tay, "nguc": np.clip(1 - than_bao - tay, 0, 1)}


def ung(p):
    w = {}
    trai = (p[:, 0] > 0).astype(float)
    chan = muot(.16, .09, p[:, 2])
    for phe, k in (("p", 1 - trai), ("t", trai)):
        w[f"cang_{phe}"], w[f"chan_{phe}"] = k * (1 - chan), k * chan
    return w


def do_deo(p):
    """Thắt lưng theo hông; chuông treo phía trước đung đưa; dây buộc cổ bao theo tay."""
    day = ((p[:, 2] > 1.25)).astype(float)
    g = np.arctan2(p[:, 0], -(p[:, 1] - .02))
    ch = muot(1.055, 1.03, p[:, 2]) * (1 - day) * (np.abs(g) > .25)
    return {"ban_tay_t": day * .5, "nguc": day * .5, "chuong": ch, "hong": np.clip(1 - day - ch, 0, 1)}


def long_vien(p):
    """Lông viền mặt theo mũ, lông cổ tay theo tay, lông vạt trước theo áo. Cả sợi (5 đỉnh) theo gốc sợi."""
    return {t: np.repeat(np.broadcast_to(q, len(p) // 5), 5) for t, q in _long_goc(p[::5]).items()}


def _long_goc(p):
    w = ao(p)
    mat = ((p[:, 2] > 1.585) & (np.abs(p[:, 0]) < .24)).astype(float)
    m = mu(p)
    ra = {t: q * (1 - mat) for t, q in w.items()}
    for t, q in m.items():
        ra[t] = ra.get(t, 0) + q * mat
    for phe in "pt":
        co = np.array(XUONG[f"ban_tay_{phe}"][1])
        gan = (np.linalg.norm(p - co, axis=1) < .19).astype(float)
        ra = {t: q * (1 - gan) for t, q in ra.items()}
        ra[f"tay_duoi_{phe}"] = ra.get(f"tay_duoi_{phe}", 0) + gan
    return ra


def tat_ca(ten):
    return lambda p: {ten: np.ones(len(p))}


CACH = {"ao": ao, "mu": mu, "bao_tai": bao, "ung": ung, "do_deo": do_deo, "long_vien": long_vien,
        "mat_na": tat_ca("dau"), "bong_toi": tat_ca("dau"),
        "tay_phai": lambda p: doc_tay(p, "p"), "tay_trai": lambda p: doc_tay(p, "t")}


def tach_ong_tay(vat):
    """Ống tay chạm vạt áo nên lưới dính liền; bỏ các mặt nối hai bên để giơ tay không kéo theo vạt."""
    p = toa_do(vat)
    w = ao(p)
    bm = bmesh.new()
    bm.from_mesh(vat.data)
    bo = set()
    for phe in "pt":
        tay = sum(w[f"{q}_{phe}"] for q in ("tay_tren", "tay_duoi", "ban_tay"))
        for m in bm.faces:
            i = [v.index for v in m.verts]
            if p[i, 2].max() < 1.36 and tay[i].max() - tay[i].min() > .2:
                bo.add(m)
    print(f"tách ống tay: bỏ {len(bo)} mặt")
    bmesh.ops.delete(bm, geom=list(bo), context="FACES")
    bm.to_mesh(vat.data)
    bm.free()


def gan_xuong(cac_vat):
    arm = bpy.data.objects.new("xuong", bpy.data.armatures.new("xuong"))
    bpy.context.scene.collection.objects.link(arm)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="EDIT")
    for ten, (cha, dau, duoi) in XUONG.items():
        x = arm.data.edit_bones.new(ten)
        x.head, x.tail = dau, duoi
        if cha:
            x.parent = arm.data.edit_bones[cha]
    bpy.ops.object.mode_set(mode="OBJECT")
    for vat in cac_vat:
        if vat.name == "ao":
            tach_ong_tay(vat)
        p = toa_do(vat)
        w = CACH[vat.name](p)
        ten = list(w)
        a = np.stack([np.broadcast_to(w[t], len(p)) for t in ten], 1).astype(float)
        # Mỗi đỉnh tối đa bốn xương
        bo = np.argsort(a, axis=1)[:, :-4]
        np.put_along_axis(a, bo, 0, axis=1)
        tong = a.sum(1, keepdims=True)
        if (tong < 1e-4).any():
            raise RuntimeError(f"{vat.name}: {(tong < 1e-4).sum()} đỉnh không có xương")
        a = np.round(a / tong, 3)
        for k, t in enumerate(ten):
            if not a[:, k].any():
                continue
            nhom = vat.vertex_groups.new(name=t)
            for muc in np.unique(a[:, k]):
                if muc > 0:
                    nhom.add(np.nonzero(a[:, k] == muc)[0].tolist(), float(muc), "REPLACE")
        vat.parent = arm
        vat.modifiers.new("xuong", "ARMATURE").object = arm
    return arm
