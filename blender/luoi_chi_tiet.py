"""Khối dựng chi tiết cho cảnh tả thực: có UV theo vân gỗ và màu đỉnh.

Màu đỉnh: RGB nhân với texture (sắc gỗ, bóng khe), A là mức hứng tuyết (0 = khuất dưới mái).
Đơn vị mét. Mặt trước quay về -Y.
"""
import functools
import math
import random
from pathlib import Path

import bpy
from mathutils import Vector, noise

GOC = Path(__file__).resolve().parents[1]


def nhieu(p, tan_so=1.0, lech=0.0):
    return noise.noise(Vector((p[0] * tan_so + lech, p[1] * tan_so - lech, p[2] * tan_so + 3.7)))


def he_truc(huong, tren=Vector((0, 0, 1))):
    """Hai trục vuông góc với hướng: ngang và 'lên'."""
    h = huong.normalized()
    if abs(h.dot(tren)) > .95:
        tren = Vector((0, 1, 0))
    ngang = h.cross(tren).normalized()
    return ngang, ngang.cross(h).normalized()


def chia(a, b, o, moc=()):
    """Chia đoạn a–b thành các bước cỡ o, luôn có điểm chia tại các mốc."""
    m = sorted({a, b, *[x for x in moc if a < x < b]})
    ds = [a]
    for p, q in zip(m, m[1:]):
        k = max(1, round((q - p) / o))
        ds += [p + (q - p) * i / k for i in range(1, k + 1)]
    return ds


def mat_luoi(l, ham, us, vs, vl, ra, bo=None):
    """Mặt lưới: ham(u, v) trả (điểm, màu, uv); ra: pháp tuyến; bo(u, v): ô bỏ trống."""
    idx = [[None] * len(vs) for _ in us]
    diem = [[ham(u, v) for v in vs] for u in us]

    def dinh(i, j):
        if idx[i][j] is None:
            idx[i][j] = l.d(diem[i][j][0], diem[i][j][1])
        return idx[i][j]
    a, b, c = diem[0][0][0], diem[1][0][0], diem[1][1][0]
    dao = (b - a).cross(c - a).dot(Vector(ra)) < 0
    for i in range(len(us) - 1):
        for j in range(len(vs) - 1):
            if bo and bo((us[i] + us[i + 1]) / 2, (vs[j] + vs[j + 1]) / 2):
                continue
            o = [(i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1)]
            if dao:
                o.reverse()
            l.m(tuple(dinh(x, y) for x, y in o), tuple(diem[x][y][2] for x, y in o), vl)


def huong_ra_ngoai(ham):
    """Mỗi khối là một khối kín: thể tích âm nghĩa là đang lật mặt, thì đảo lại."""
    @functools.wraps(ham)
    def boc(self, *a, **k):
        dau, d0 = len(self.mat), len(self.dinh)
        ham(self, *a, **k)
        goc = Vector(self.dinh[d0])
        the_tich = 0.0
        for m in self.mat[dau:]:
            p = [Vector(self.dinh[i]) - goc for i in m]
            for i in range(1, len(p) - 1):
                the_tich += p[0].dot(p[i].cross(p[i + 1]))
        if the_tich < 0:
            for i in range(dau, len(self.mat)):
                self.mat[i] = tuple(reversed(self.mat[i]))
                self.uv[i] = tuple(reversed(self.uv[i]))
    return boc


class Luoi:
    def __init__(self, ten):
        self.ten, self.dinh, self.mau, self.mat, self.uv, self.chi_so, self.vl = ten, [], [], [], [], [], []

    def _vl(self, ten):
        if ten not in self.vl:
            self.vl.append(ten)
        return self.vl.index(ten)

    def d(self, p, mau):
        self.dinh.append(tuple(p))
        self.mau.append(tuple(mau))
        return len(self.dinh) - 1

    def m(self, idx, uv, vl):
        self.mat.append(idx)
        self.uv.append(uv)
        self.chi_so.append(self._vl(vl))

    @huong_ra_ngoai
    def than_go(self, a, b, r0, r1=None, vl="go_than", sac=(.5, .39, .3), tuyet=0.0, n=16, doan=.16,
                cong=.012, go_ghe=.05, khe=0.0, o_vl=.75, dau_vl=None, dau_sac=None):
        """Thân gỗ tròn. khe: làm tối mặt trên/dưới, nơi các thân ép vào nhau."""
        a, b = Vector(a), Vector(b)
        r1 = r1 or r0
        dai = (b - a).length
        k = max(2, int(dai / doan))
        ng, tr = he_truc(b - a)
        h = (b - a).normalized()
        lech, u0, v0 = random.uniform(0, 50), random.random(), random.random()
        cx, cy = random.uniform(-cong, cong), random.uniform(-cong, cong)
        sang = random.uniform(.78, 1.12)
        vong = []
        # vòng đầu và cuối thu nhỏ để bo mép
        ds = [(0, .9)] + [(min(.012, dai * .1), 1)] + [(dai * i / k, 1) for i in range(1, k)] + [(dai - min(.012, dai * .1), 1), (dai, .9)]
        for s, ti in ds:
            t = s / dai
            tam = a + h * s + (ng * cx + tr * cy) * math.sin(math.pi * t)
            r = (r0 + (r1 - r0) * t) * ti
            hang = []
            for j in range(n):
                g = math.tau * j / n - math.pi / 2  # mối nối UV nằm dưới
                hg = ng * math.cos(g) + tr * math.sin(g)
                p = tam + hg * r
                p += hg * r * go_ghe * (nhieu(p, 3.5, lech) + .5 * nhieu(p, 11, lech))
                toi = 1 - khe * abs(math.sin(g)) ** 3
                c = sang * toi * (1 + .12 * nhieu(p, 1.3, lech))
                hang.append(self.d(p, [min(1, x * c) for x in sac] + [tuyet]))
            vong.append((hang, s))
        cv = math.tau * max(r0, r1) / o_vl
        for i in range(len(vong) - 1):
            (h1, s1), (h2, s2) = vong[i], vong[i + 1]
            for j in range(n):
                j2 = (j + 1) % n
                u1, u2 = u0 + cv * j / n, u0 + cv * (j + 1) / n
                self.m((h1[j], h1[j2], h2[j2], h2[j]),
                       ((u1, v0 + s1 / o_vl), (u2, v0 + s1 / o_vl), (u2, v0 + s2 / o_vl), (u1, v0 + s2 / o_vl)), vl)
        # Mặt cắt: UV toạ độ cực để ra vòng tuổi gỗ
        sd = dau_sac or [min(1, x * 1.25) for x in sac]
        for hang, tam, dao in ((vong[0][0], a, True), (vong[-1][0], b, False)):
            ria = [self.d(self.dinh[i], [x * .8 for x in sd] + [0]) for i in hang]
            giua = self.d(tam + h * (-.004 if dao else .004), [x * .7 for x in sd] + [0])
            for j in range(n):
                j2 = (j + 1) % n
                uv = [(u0 + .45, v0 + (j + .5) / n * .15), (u0 + .45 - r0 * 3, v0 + j / n * .15), (u0 + .45 - r0 * 3, v0 + (j + 1) / n * .15)]
                self.m((giua, ria[j2], ria[j]) if dao else (giua, ria[j], ria[j2]),
                       (uv[0], uv[2], uv[1]) if dao else tuple(uv), dau_vl or vl)

    @huong_ra_ngoai
    def van(self, tam, dai, rong, day, huong, mat_tren, vl="go_van", sac=(1, 1, 1), tuyet=0.0, venh=.004, bo=.006, doan=.25):
        """Tấm ván bo cạnh. huong: chiều dài (theo vân), mat_tren: pháp tuyến mặt rộng."""
        tam, h, nn = Vector(tam), Vector(huong).normalized(), Vector(mat_tren).normalized()
        w = h.cross(nn).normalized()
        k = max(1, int(dai / doan))
        lech, sang = random.uniform(0, 50), random.uniform(.72, 1.1)
        # go_van: 9 tấm trong ảnh 2 m, lấy trọn trong lòng một tấm; go_than: vân tự do
        if vl == "go_van":
            u0, ur, vs = .065 + .1123 * random.randrange(8), .1, 2.0
        else:
            u0, ur, vs = random.random(), max(rong, .06) / .75, .75
        v0 = random.random()
        x, y = rong / 2, day / 2
        b = min(bo, y * .6, x * .6)
        cat = [(-x + b, -y), (x - b, -y), (x, -y + b), (x, y - b), (x - b, y), (-x + b, y), (-x, y - b), (-x, -y + b)]
        vong = []
        nghieng = random.uniform(-venh, venh)
        for i in range(k + 1):
            s = -dai / 2 + dai * i / k
            hang = []
            for cx, cy in cat:
                p = tam + h * s + w * cx + nn * (cy + nghieng * cx / x)
                p += nn * venh * nhieu(p, 1.8, lech) + w * venh * .6 * nhieu(p, 2.3, lech + 9)
                c = sang * (1 + .15 * nhieu(p, 1.7, lech))
                hang.append(self.d(p, [max(0, min(1, q * c)) for q in sac] + [tuyet]))
            vong.append((hang, s))
        m8 = len(cat)
        vien = [0.0]  # chu vi cộng dồn, để vân không bị kéo giãn ở mặt bên
        for j in range(m8):
            j2 = (j + 1) % m8
            vien.append(vien[-1] + math.hypot(cat[j2][0] - cat[j][0], cat[j2][1] - cat[j][1]))
        for i in range(k):
            (h1, s1), (h2, s2) = vong[i], vong[i + 1]
            for j in range(m8):
                j2 = (j + 1) % m8
                ua, ub = ((u0 + ur * (cat[q][0] + x) / rong + (.0 if abs(cat[q][1]) >= y - 1e-6 else .004)) for q in (j, j2))
                if vl != "go_van":
                    ua, ub = u0 + vien[j] / .75, u0 + vien[j + 1] / .75
                self.m((h1[j2], h1[j], h2[j], h2[j2]),
                       ((ub, v0 + s1 / vs), (ua, v0 + s1 / vs), (ua, v0 + s2 / vs), (ub, v0 + s2 / vs)), vl)
        for (hang, s), dao in ((vong[0], False), (vong[-1], True)):
            ria = [self.d(self.dinh[i], [q * .7 for q in self.mau[i][:3]] + [tuyet * .5]) for i in hang]
            idx = list(range(m8))[::-1] if dao else list(range(m8))
            self.m(tuple(ria[j] for j in idx), tuple((u0 + ur * (cat[j][0] + x) / rong, v0 + cat[j][1]) for j in idx), vl)

    @huong_ra_ngoai
    def tam_tuyet(self, goc, u, v, cao, ban_kinh=None, o=.09, lon=.25, du=.03, vl="tuyet", seg=5):
        """Tuyết đọng bo tròn trên hình chữ nhật (goc, u, v). u x v phải hướng lên."""
        goc, u, v = Vector(goc), Vector(u), Vector(v)
        lu, lv = u.length, v.length
        eu, ev = u / lu, v / lv
        nn = eu.cross(ev).normalized()
        R = min(ban_kinh or cao, lu * .49, lv * .49)
        lech = random.uniform(0, 80)

        def truc(l):
            mep = [(R * (1 - math.cos(math.pi / 2 * i / seg)), math.sin(math.pi / 2 * i / seg)) for i in range(seg + 1)]
            giua = max(0, int((l - 2 * R) / o))
            ds = mep + [(R + (l - 2 * R) * i / (giua + 1), 1) for i in range(1, giua + 1)]
            return ds + [(l - s, h) for s, h in reversed(mep)]
        tu, tv = truc(lu), truc(lv)
        luoi = []
        for su, hu in tu:
            hang = []
            for sv, hv in tv:
                h = hu * hv
                p = goc + eu * su + ev * sv
                z = cao * h * (1 + lon * (nhieu(p, 1.6, lech) + .5 * nhieu(p, 5, lech)))
                ra = du * (1 - h) * (1 + 1.6 * nhieu(p, 2.6, lech + 5))
                p += eu * ra * (1 if su > lu / 2 else -1) * (1 - hu) + ev * ra * (1 if sv > lv / 2 else -1) * (1 - hv)
                hang.append(self.d(p + nn * z, (1, 1, 1, 1)))
            luoi.append(hang)
        for i in range(len(tu) - 1):
            for j in range(len(tv) - 1):
                g = ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1))
                self.m(tuple(luoi[a][b] for a, b in g), tuple((tu[a][0] + lech, tv[b][0]) for a, b in g), vl)
        # Mặt dưới
        q = [luoi[0][0], luoi[0][-1], luoi[-1][-1], luoi[-1][0]]
        self.m(tuple(q), ((0, 0), (0, lv), (lu, lv), (lu, 0)), vl)

    @huong_ra_ngoai
    def tron_xoay(self, tam, vong, vl, mau=(1, 1, 1, 0), n=10, meo=0.0):
        """Khối tròn xoay quanh trục đứng; vong = [(bán kính, cao)] từ dưới lên."""
        hs, lech = [], random.uniform(0, 50)
        for r, z in vong:
            hang = []
            for j in range(n):
                g = math.tau * j / n
                p = Vector(tam) + Vector((r * math.cos(g), r * math.sin(g), z))
                p += Vector((math.cos(g), math.sin(g), 0)) * r * meo * nhieu(p, 14, lech)
                hang.append(self.d(p, mau))
            hs.append(hang)
        for i in range(len(hs) - 1):
            for j in range(n):
                j2 = (j + 1) % n
                self.m((hs[i][j], hs[i][j2], hs[i + 1][j2], hs[i + 1][j]),
                       ((j / n, vong[i][1]), ((j + 1) / n, vong[i][1]), ((j + 1) / n, vong[i + 1][1]), (j / n, vong[i + 1][1])), vl)
        self.m(tuple(reversed(hs[0])), tuple((0, 0) for _ in range(n)), vl)
        self.m(tuple(hs[-1]), tuple((0, 0) for _ in range(n)), vl)

    def bang_nhon(self, p, dai, r):
        k = 9
        vong = []
        for i in range(k + 1):
            t = i / k
            vong.append((max(.0008, r * t ** 1.25 * (1 + .16 * math.sin(i * 2.4 + dai * 40))), -dai * (1 - t) + .015))
        self.tron_xoay(p, vong, "bang", n=8, meo=.25)

    def hang_bang(self, a, b, mat_do=16, dai_max=.45):
        a, b = Vector(a), Vector(b)
        l = (b - a).length
        for _ in range(int(l * mat_do)):
            p = a.lerp(b, random.random())
            cum = max(0, .5 + nhieu(p, 1.9, 7))
            dai = dai_max * (.12 + cum * random.random() ** 1.6)
            self.bang_nhon(p + Vector((0, random.uniform(-.02, .02), 0)), dai, .006 + dai * .045)

    def tao(self, goc_sac=38):
        me = bpy.data.meshes.new(self.ten)
        me.from_pydata(self.dinh, [], self.mat)
        for t in self.vl:
            me.materials.append(bpy.data.materials.get(t) or bpy.data.materials.new(t))
        me.polygons.foreach_set("material_index", self.chi_so)
        uv = me.uv_layers.new(name="UVMap")
        uv.data.foreach_set("uv", [x for m in self.uv for p in m for x in p])
        mau = me.color_attributes.new("Mau", "FLOAT_COLOR", "POINT")
        mau.data.foreach_set("color", [x for m in self.mau for x in m])
        me.color_attributes.active_color = mau
        me.shade_smooth()
        me.set_sharp_from_angle(angle=math.radians(goc_sac))
        vat = bpy.data.objects.new(self.ten, me)
        bpy.context.scene.collection.objects.link(vat)
        print(f"TAM_GIAC {self.ten}: {sum(len(p.vertices) - 2 for p in me.polygons)}")
        return vat


@huong_ra_ngoai
def da(l, tam, co, sac, k=3, gai=.12, vuong=.3, vl="da"):
    lech, sang = random.uniform(0, 90), random.uniform(.75, 1.1)
    for t in range(3):
        for dau in (-1, 1):
            hang = []
            for i in range(k + 1):
                for j in range(k + 1):
                    p = [0, 0, 0]
                    p[t], p[(t + 1) % 3], p[(t + 2) % 3] = dau, -1 + 2 * i / k, -1 + 2 * j / k
                    v = Vector(p)
                    v = v.lerp(v.normalized() * 1.18, vuong) * (1 + gai * nhieu(v, 1.3, lech) + gai * .5 * nhieu(v, 3.1, lech))
                    v = Vector((v.x * co[0] / 2, v.y * co[1] / 2, v.z * co[2] / 2))
                    c = sang * (.85 + .2 * nhieu(v, 6, lech))
                    q = Vector(tam) + v
                    hang.append((l.d(q, [min(1, s * c) for s in sac] + [0]), ((q[(t + 1) % 3] + lech) / .8, (q[(t + 2) % 3] + lech) / .8)))
            for i in range(k):
                for j in range(k):
                    o = [i * (k + 1) + j, (i + 1) * (k + 1) + j, (i + 1) * (k + 1) + j + 1, i * (k + 1) + j + 1]
                    if dau < 0:
                        o.reverse()
                    l.m(tuple(hang[q][0] for q in o), tuple(hang[q][1] for q in o), vl)


def xuat(ten_file, cac_vat):
    dich = GOC / f"game/models/tu_dung/{ten_file}.glb"
    dich.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    for v in cac_vat:
        v.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(dich), use_selection=True, export_format="GLB", export_yup=True,
                              export_apply=True, export_cameras=False, export_lights=False,
                              export_vertex_color="ACTIVE")
