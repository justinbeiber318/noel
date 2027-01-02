"""Bề mặt tả thực cho nhà ông Lâm: lớp sơn bong và gỉ tróc (từ ảnh chụp thật, Poly Haven CC0), vết máu có độ dày, tơ nhện.
python cong_cu/tao_be_mat.py [be_mat] [mau] [nhen] -> game/models/tu_dung/anh/hoang/*. Cần numpy, Pillow. Không ghi tên phần nào thì làm hết.
Mỗi vết máu có ba ảnh: <tên>.png (màu + độ trong), <tên>_nor.png, <tên>_orm.png (chỗ dày thì bóng ướt).
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

GOC = Path(__file__).resolve().parents[1]
RA = GOC / "game/models/tu_dung/anh/hoang"
PH = GOC / "game/models/tai_ve/poly_haven/textures"
rng = np.random.default_rng(2412)
TAU = 2 * np.pi


def nhieu(w, h, o, lop=4, oy=None):
    """Nhiễu mượt 0..1, ô rộng o (ngang) và oy (dọc) điểm ảnh."""
    t = np.zeros((h, w), np.float32)
    oy = oy or o
    for k in range(lop):
        cx, cy = max(2, int(o) >> k), max(2, int(oy) >> k)
        a = Image.fromarray(rng.random((h // cy + 4, w // cx + 4)).astype(np.float32))
        t += np.asarray(a.resize(((w // cx + 4) * cx, (h // cy + 4) * cy), Image.BICUBIC))[cy:cy + h, cx:cx + w] / 2 ** k
    return (t - t.min()) / (t.max() - t.min())


def muot(a, b, x):
    x = np.clip((x - a) / (b - a), 0, 1)
    return x * x * (3 - 2 * x)


def nhoe(a, r):
    """Gauss bằng FFT: giữ số thực, không bị bậc thang như ảnh 8 bit."""
    h, w = a.shape
    fy, fx = np.fft.fftfreq(h)[:, None], np.fft.rfftfreq(w)[None]
    return np.fft.irfft2(np.fft.rfft2(a) * np.exp(-2 * (np.pi * r) ** 2 * (fx ** 2 + fy ** 2)), (h, w)).astype(np.float32)


def doc(ten, khuc):
    return np.asarray(Image.open(PH / ten / f"{ten}_{khuc}_2k.jpg").convert("RGB"), np.float32) / 255


def ghi(ten, a):
    Image.fromarray((np.clip(a, 0, 1) * 255 + .5).astype(np.uint8)).save(RA / ten)


# ==================== Tường bong sơn, gỉ tróc ====================
def be_mat():
    d = doc("peeling_painted_wall", "diff")
    do = (d.max(2) - d.min(2)) / (d.max(2) + 1e-4)  # sơn hồng thì đậm màu, vữa lộ ra thì xám
    tro = muot(.30, .22, nhoe(do, 1.2))
    sang = d @ np.array([.3, .59, .11], np.float32)
    son = sang / np.median(sang[tro < .1])
    # Sơn thành xám trung tính để nhân màu tường; vữa giữ màu thật
    mau = np.where(tro[..., None] > .5, d * 1.0, (son * .5)[..., None] * np.ones(3, np.float32))
    k = tro[..., None]
    mau = (son * .5)[..., None] * (1 - k) + d * k
    Image.fromarray((np.clip(mau, 0, 1) * 255).astype(np.uint8)).save(RA / "tuong_son.jpg", quality=93)
    g = doc("rusty_metal_04", "diff")
    tr = muot(.10, .62, g @ np.array([.3, .59, .11], np.float32))  # mảng sơn còn bám: sáng
    u = doc("wet_mossy_concrete_wall", "diff") @ np.array([.3, .59, .11], np.float32)
    u = np.clip(.5 + (u - nhoe(u, 160)) / (4.5 * u.std()), 0, 1)
    ghi("mat_na.png", np.stack([tro, tr, u], 2))  # R vữa lộ, G sơn trên sắt, B chi tiết bẩn
    print("be_mat: vua lo %.2f, son tren sat %.2f" % (tro.mean(), tr.mean()))


# ==================== Máu ====================
def ghi_mau(ten, day, tham=None, kho=0.0):
    """day: độ dày 0..1. tham: quầng thấm vào gỗ. kho 1: khô hẳn, hết bóng."""
    h, w = day.shape
    hat = nhieu(w, h, 14, 3)
    o = muot(.03, .12, day)
    d = np.clip(day, 0, 1)
    loang = np.array([.125, .013, .008], np.float32)   # chỗ mỏng: đỏ nâu
    dac = np.array([.026, .0028, .0024], np.float32)   # chỗ dày: gần đen
    k = muot(.08, .62, d + (hat - .5) * .22)[..., None]
    mau = loang * (1 - k) + dac * k
    mau *= (.8 + .4 * nhieu(w, h, 120))[..., None]
    a = o * (.86 + .14 * muot(.1, .4, d))
    a *= 1 - .6 * muot(.3, .06, d) * (.35 + .65 * hat)
    if tham is not None:
        q = tham * .62 * (1 - a)
        mau = (mau * a[..., None] + np.array([.085, .018, .010]) * q[..., None]) / np.maximum(1e-4, a + q)[..., None]
        a = a + q
    # Mặt máu đông: phồng ở giữa, mép cong, hơi sần
    cao = nhoe(np.sqrt(np.clip(d, 0, 1)), 1.6) * 9 + (hat - .5) * .9 * o * (.35 + kho) + nhoe(d, 7) * 14
    gy, gx = np.gradient(cao)
    n = np.stack([-gx, gy, np.ones_like(gx) * 1.0], 2)
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    nham = np.clip(.62 - .5 * muot(.12, .5, d) * (1 - kho) + .2 * (hat - .5), .07, .95)
    srgb = np.clip(mau, 0, 1) ** (1 / 2.2)
    for duoi, anh in (("", np.dstack([srgb, a])), ("_nor", n * .5 + .5), ("_orm", np.dstack([np.ones_like(d), nham, np.zeros_like(d)]))):
        im = Image.fromarray((np.clip(anh, 0, 1) * 255 + .5).astype(np.uint8))
        # Ảnh decal nằm chung một tấm lớn không nén trong bộ nhớ hình, nên giữ nhỏ
        im = im.resize((w * 2 // 3, h * 2 // 3) if not duoi else (w // 3, h // 3), Image.LANCZOS)
        im.save(RA / f"{ten}{duoi}.png")
    print(ten, im.size)


def giot(v, x, y, r, dx=0.0, dy=1.0, dai=1.0, sang=255):
    """Giọt bắn: bầu tròn, đuôi nhọn theo hướng bay."""
    n = np.hypot(dx, dy) + 1e-6
    dx, dy = dx / n, dy / n
    so = max(2, int(dai * 4))
    for i in range(so):
        t = i / so
        q = r * (1 - t) ** .8
        cx, cy = x + dx * r * dai * t, y + dy * r * dai * t
        v.ellipse((cx - q, cy - q, cx + q, cy + q), fill=sang)


def dong(v, x, y, dai, w, sang=235):
    """Máu chảy xuống: lượn nhẹ, mảnh dần, đọng giọt ở cuối."""
    h, buoc = 0.0, 3
    for i in range(int(dai / buoc)):
        t = i * buoc / dai
        h = h * .93 + rng.normal(0, .035)
        x += h * buoc
        y += buoc
        q = w * (1 - .5 * t) * (.9 + .15 * np.sin(i * .11))
        v.ellipse((x - q, y - q, x + q, y + q), fill=int(sang * (1 - .3 * t)))
    q = w * 1.15
    v.ellipse((x - q, y - q * 1.1, x + q, y + q * 1.9), fill=255)


def mem(im, r=3.0):
    """Ảnh vẽ nét cứng thành độ dày có mép cong."""
    a = np.asarray(im, np.float32) / 255
    return np.clip(nhoe(a, r) * .65 + nhoe(a, r * 3) * .5, 0, 1) * muot(.25, .55, nhoe(a, 1.2))


def mau_vet():
    W = 1536
    yy, xx = np.mgrid[0:W, 0:W].astype(np.float32) / W - .5
    # Vũng: méo nhiều tầng, có lưỡi chảy theo thớ ván, quanh vũng có giọt rơi
    for ten, lech in (("mau_vung", 0.0), ("mau_vung_2", .9)):
        wx = (nhieu(W, W, 420, 5) - .5) * .42 + (nhieu(W, W, 70, 3) - .5) * .05
        wy = (nhieu(W, W, 420, 5) - .5) * .42 + (nhieu(W, W, 240, 3, 30) - .5) * .05
        r = np.hypot((xx + wx) * (1 + .25 * lech), (yy + wy) * (1.2 - .3 * lech))
        r2 = np.hypot(xx + wx - .17, yy + wy * 1.1 + .12 + .1 * lech) * 1.9
        f = np.maximum(.24 - r, (.21 - r2) * .8)
        day = np.clip(muot(0, .02, f) * .35 + muot(.01, .12, f) * .6, 0, 1)
        vanh = np.exp(-((f - .006) / .005) ** 2) * .25  # mép khô trước nên đậm hơn
        im = Image.new("L", (W, W))
        v = ImageDraw.Draw(im)
        for _ in range(150):
            g, q = rng.uniform(0, TAU), rng.uniform(.22, .47)
            giot(v, W * (.5 + q * np.cos(g)), W * (.5 + q * np.sin(g)), min(11, 1.5 + rng.pareto(1.7) * 2.2) if rng.random() < .9 else rng.uniform(7, 13), np.cos(g), np.sin(g), rng.uniform(1, 2.6))
        day = np.maximum(day + vanh * (day > 0), mem(im, 2.5) * .8)
        day *= 1 - .8 * muot(.55, .75, nhieu(W, W, 46, 3)) * muot(.09, .02, f) * (f > 0)  # rìa loang lổ
        bien = muot(.5, .40, np.maximum(np.abs(xx), np.abs(yy)))
        ghi_mau(ten, day * bien, nhoe(muot(-.035, .01, f), 9) * bien, .15)

    # Kéo lê: vệt dài theo trục dọc ảnh, sớ chổi, chỗ ướt chỗ cạn
    W, H = 768, 2048
    y = np.arange(H, dtype=np.float32)[:, None] / H
    x = np.arange(W, dtype=np.float32)[None] / W - .5
    cong = .07 * np.sin(y * 5.1 + .6) + .03 * np.sin(y * 13)
    so = nhieu(W, H, 9, 3, 900) * .6 + nhieu(W, H, 34, 2, 1400) * .4  # sớ rất dài
    rong = .25 * (.75 + .35 * nhieu(4, H, 4, 2, 300)[:, :1]) * (1 - .35 * y)
    than = muot(1.0, .55, np.abs(x - cong) / rong)
    uot = .25 + .75 * nhieu(W, H, 500, 3, 420)
    vua = nhieu(W, H, 120, 4, 260)
    day = than * muot(.50, .92, so * .62 + uot * .36 + vua * .36 - .10 * y) * (.22 + .62 * uot)
    day *= muot(.02, .16, y + (so - .5) * .22) * muot(1, .62, y + (so - .5) * .5)
    day = np.maximum(day, than * muot(.16, .03, np.abs(y - .1 - .05 * vua)) * muot(.45, .7, vua) * .8)  # chỗ nằm trước khi bị kéo
    im = Image.new("L", (W, H))
    v = ImageDraw.Draw(im)
    for _ in range(130):
        b = rng.choice((-1, 1)) * rng.uniform(.18, .44)
        giot(v, W * (.5 + b), H * rng.uniform(.04, .95), min(9, 1.5 + rng.pareto(1.9) * 2), b * .4, 1, rng.uniform(1, 4))
    day = np.maximum(day, mem(im, 2) * .7)
    ghi_mau("mau_keo", day, nhoe(than * muot(.03, .2, y) * muot(1, .6, y) * vua, 14) * .6, .35)

    # Bắn lên vách: toả từ góc dưới trái, giọt to thì chảy dài xuống
    W = 1536
    im = Image.new("L", (W, W))
    v = ImageDraw.Draw(im)
    ox, oy = W * .3, W * .66
    for _ in range(950):
        g = rng.normal(-.9, .55)
        q = rng.gamma(2.1, .17) * W
        px, py = ox + q * np.cos(g), oy + q * np.sin(g)
        if not (20 < px < W - 20 and 20 < py < W * .9):
            continue
        r = min(15, 1.1 + rng.pareto(1.55) * 1.7)
        giot(v, px, py, r, np.cos(g), np.sin(g), 1 + q / W * rng.uniform(1, 5))
        if r > 6.5 and rng.random() < .75:
            dong(v, px, py, min(W * .97 - py, rng.uniform(60, 520)), r * .42)
    for _ in range(16):  # mảng đập thẳng vào vách
        px, py = ox + rng.normal(0, 60), oy + rng.normal(0, 55)
        r = rng.uniform(18, 52)
        giot(v, px, py, r, rng.normal(0, .5), -1, 1.5)
        if rng.random() < .8:
            dong(v, px, py + r * .5, min(W * .97 - py - r, rng.uniform(150, 560)), rng.uniform(4, 10))
    day = mem(im, 3)
    day *= .7 + .5 * nhieu(W, W, 60)
    ghi_mau("mau_ban", day, nhoe(day, 10) * .5, .2)

    # Năm ngón tay người lớn quệt dài trên vách, rồi chảy
    W, H = 1536, 768
    day = np.zeros((H, W), np.float32)
    x = np.arange(W, dtype=np.float32)[None] / W
    y = np.arange(H, dtype=np.float32)[:, None]
    for i, (y0, r, dau, cuoi) in enumerate([(225, 21, .10, .80), (300, 25, .05, .93), (378, 26, .06, .86), (452, 22, .09, .70), (560, 27, .17, .48)]):
        tam = y0 + 90 * np.maximum(0, x - dau) ** 1.5 + 8 * np.sin(x * 9 + i) + 2 * np.sin(x * 40 + i * 2)
        b = r * (1 - .35 * muot(dau, cuoi, x))
        than = muot(1.05, .7, np.abs(y - tam) / b) * muot(dau, dau + .015, x) * muot(cuoi, cuoi - .25, x + .06 * nhieu(W, H, 400, 2, 7))
        so = nhieu(W, H, 900, 2, 7)
        can = muot(dau, cuoi, x)
        mep = np.exp(-((np.abs(y - tam) / b - .82) / .12) ** 2) * .3  # máu dồn ra hai mép ngón
        day = np.maximum(day, than * (muot(.1 + .5 * can, .5 + .5 * can, so) * (.75 - .45 * can) + mep * (1 - can)))
    im = Image.new("L", (W, H))
    v = ImageDraw.Draw(im)
    for px, py, d in [(.11, 240, 190), (.075, 320, 330), (.10, 395, 250), (.2, 318, 120), (.12, 470, 160), (.19, 580, 110), (.31, 400, 90)]:
        dong(v, W * px, py, d, rng.uniform(4, 7))
    day = np.maximum(day, mem(im, 2.2))
    ghi_mau("mau_quet", day, nhoe(day, 9) * .5, .3)

    # Chảy từ trên xuống: mép vũng trên cao rỉ thành nhiều dòng
    W, H = 1024, 1536
    im = Image.new("L", (W, H))
    v = ImageDraw.Draw(im)
    for _ in range(46):
        px = np.clip(rng.normal(W / 2, W * .17), 50, W - 50)
        v.ellipse((px - rng.uniform(20, 60), rng.uniform(25, 60), px + rng.uniform(20, 60), rng.uniform(75, 130)), fill=255)
        dong(v, px, rng.uniform(60, 120), rng.beta(1.3, 2.3) * H * .84 + 30, rng.uniform(2.5, 9))
    day = mem(im, 3) * (.7 + .5 * nhieu(W, H, 70))
    ghi_mau("mau_chay", day, nhoe(day, 9) * .55, .25)

    # Gỉ chảy dưới đồ sắt, khung cửa
    W, H = 768, 1024
    x = np.arange(W, dtype=np.float32)[None]
    y = np.arange(H, dtype=np.float32)[:, None] / H
    a = np.zeros((H, W), np.float32)
    for _ in range(85):
        c, w, d = rng.uniform(W * .08, W * .92), rng.uniform(1.5, 13), rng.beta(1.2, 2.4) * .95 + .05
        lech = 3 * np.sin(y * rng.uniform(5, 16) + rng.uniform(0, 6))
        a = np.maximum(a, np.exp(-((x - c - lech) / (w * (1.15 - .6 * np.clip(y / d, 0, 1)))) ** 2) * muot(d, d * .35, y) * rng.uniform(.25, .95))
    n = nhieu(W, H, 60)
    a = np.clip(a * (.55 + .7 * nhieu(W, H, 24, 3, 160)) + np.exp(-y * 22) * n * .9, 0, 1) * np.clip(np.minimum(x, W - x) / 60, 0, 1)
    k = muot(.3, .85, a * .7 + n * .4)[..., None]
    mau = np.array([.44, .20, .075]) * (1 - k) + np.array([.17, .062, .028]) * k
    ghi("gi_chay.png", np.dstack([mau * (.75 + .5 * nhieu(W, H, 20))[..., None], a * .92]))


# ==================== Tơ nhện ====================
# Ảnh là một tam giác: A (giữa, trên) ở vách này, B (trái, dưới) ở vách kia, C (phải, dưới) trên trần hoặc thấp hơn. Mép tam giác neo vào tường.
TG = np.array([[.5, .01], [.01, .99], [.99, .99]])


def soi(v, p, q, vong, day, sang, SS, run=0.0):
    """Sợi tơ từ p tới q, võng xuống giữa."""
    n = max(6, int(np.hypot(*(q - p)) * 40))
    t = np.linspace(0, 1, n)[:, None]
    h = q - p
    vg = np.array([-h[1], h[0]])
    d = p + h * t + vg * vong * 4 * t * (1 - t)
    if run:
        d = d + np.cumsum(rng.normal(0, run, (n, 2)), 0) * np.sin(np.pi * t)
    v.line([tuple(x) for x in d * SS], fill=int(sang), width=day, joint="curve")
    return d


def nhen():
    W, K = 2048, 2
    SS = W * K
    yy, xx = np.mgrid[0:W, 0:W].astype(np.float32) / W
    # Cách mép tam giác: để bụi không tràn ra ngoài
    def trong(p):
        s = 9.0
        for i in range(3):
            a, b = TG[i], TG[(i + 1) % 3]
            s = np.minimum(s, ((b[0] - a[0]) * (p[1] - a[1]) - (b[1] - a[1]) * (p[0] - a[0])) * -1 / np.hypot(*(b - a)))
        return s
    vao = trong((xx, yy))

    # Mép tự do lõm vào và tả tơi, chỉ ba đỉnh còn bám
    dinh = np.min([np.hypot(xx - x, yy - y) for x, y in TG], 0)

    def xong(ten, im, bui, mang):
        hut = (.02 + .17 * nhieu(W, W, 210, 4) ** 1.3) * muot(.02, .30, dinh)
        net = np.asarray(im.resize((W, W), Image.LANCZOS), np.float32) / 255
        mo = nhoe(net, 5) * 1.5 + nhoe(net, 22) * 1.3 * mang
        b = np.asarray(bui.resize((W, W), Image.LANCZOS), np.float32) / 255
        b = b * (.5 + .7 * nhieu(W, W, 10, 2))
        n = nhieu(W, W, 150)
        xo = sum(muot(.90, 1, 1 - np.abs(2 * nhieu(W, W, c, 3) - 1)) for c in (46, 64, 90)) / 2  # màng xơ rối, thủng lỗ
        xo = xo * muot(.38, .7, n) * mang * muot(0, .05, vao) * .42
        a = np.clip(xo + net * .95 + mo * .42 * (.4 + n) + nhoe(b, 1.5) * .8 + nhoe(b, 9) * .5, 0, 1) * muot(0, .02, vao - hut)
        mau = np.array([.62, .59, .53]) * (.72 + .5 * nhieu(W, W, 60))[..., None] * (1 - .25 * np.clip(b, 0, 1))[..., None]
        ghi(ten, np.dstack([mau, a]))
        print(ten, "phu %.2f" % a.mean())

    # Ba tấm tơ rối: sợi chằng từ mép này sang mép kia, nối nhau thành chạc, bụi bám thành vón
    for so in range(3):
        im, bui = Image.new("L", (SS, SS)), Image.new("L", (SS, SS))
        v, vb = ImageDraw.Draw(im), ImageDraw.Draw(bui)
        ds = []
        mep = lambda i, t: TG[i] * (1 - t) + TG[(i + 1) % 3] * t  # noqa: E731
        for k in range(3):  # sợi khung
            ds.append(soi(v, mep(k, 0), mep(k, 1), .035, 5, 215, SS))
        for _ in range(95):
            i = int(rng.integers(3))
            # Gần đỉnh A (góc nhà) dày hơn hẳn
            a = rng.beta(1, 1.7)
            p, q = mep(0, a), mep(2, 1 - np.clip(a + rng.normal(0, .16), 0, 1))
            if i == 1:
                p, q = mep(0, rng.random()), mep(1, rng.random())
            elif i == 2:
                p, q = mep(2, rng.random()), mep(1, rng.random())
            ds.append(soi(v, p, q, abs(rng.normal(.05, .05)) * (-1 if p[0] < q[0] else 1), int(rng.choice([1, 2, 2, 3])), rng.uniform(90, 215), SS, .0006))
        for _ in range(620):  # sợi ngang nối các sợi dài
            m, n = ds[int(rng.integers(len(ds)))], ds[int(rng.integers(len(ds)))]
            p = m[int(rng.integers(len(m)))]
            q = n[np.argmin(np.hypot(*(n - p).T) + rng.random(len(n)) * .12)]
            if .008 < np.hypot(*(q - p)) < .26:
                ds.append(soi(v, p, q, rng.normal(.03, .07), int(rng.choice([1, 1, 2])), rng.uniform(70, 190), SS, .0008))
        for _ in range(900):  # bụi bám dọc sợi
            m = ds[int(rng.integers(len(ds)))]
            i = int(rng.integers(len(m)))
            r = min(.0034, .0005 + rng.pareto(2.2) * .0007) * SS
            for j in range(int(rng.integers(1, 9))):
                c = m[min(len(m) - 1, i + j)] * SS + rng.normal(0, r, 2)
                vb.ellipse((c[0] - r * 1.5, c[1] - r, c[0] + r * 1.5, c[1] + r), fill=int(rng.uniform(90, 230)))
        for _ in range(60):  # sợi dày bụi thành dải xơ
            m = ds[int(rng.integers(len(ds)))]
            i = int(rng.integers(max(1, len(m) - 6)))
            vb.line([tuple(x) for x in m[i:i + int(rng.integers(5, 40))] * SS], fill=int(rng.uniform(50, 130)), width=int(rng.integers(5, 17)), joint="curve")
        for _ in range(34):  # sợi đứt buông
            m = ds[int(rng.integers(len(ds)))]
            p = m[int(rng.integers(len(m)))]
            soi(v, p, p + np.array([rng.normal(0, .02), rng.uniform(.03, .16)]), rng.normal(0, .08), 2, 150, SS, .001)
        xong("to_nhen_%d.png" % (so + 1), im, bui, 1.0)

    # Một tấm mạng tròn còn khá nguyên, lệch tâm
    im, bui = Image.new("L", (SS, SS)), Image.new("L", (SS, SS))
    v, vb = ImageDraw.Draw(im), ImageDraw.Draw(bui)
    tam = np.array([.47, .60])
    nan = []
    for g in np.sort(np.linspace(0, TAU, 27, endpoint=False) + rng.normal(0, .07, 27)):
        h, xa = np.array([np.cos(g), np.sin(g)]), 9.0
        for i in range(3):  # chạm mép tam giác
            a, b = TG[i], TG[(i + 1) % 3]
            e = b - a
            m = h[0] * e[1] - h[1] * e[0]
            if abs(m) > 1e-6:
                t = ((a - tam)[0] * e[1] - (a - tam)[1] * e[0]) / m
                if t > 0:
                    xa = min(xa, t)
        nan.append((h, xa))
        soi(v, tam, tam + h * xa, rng.normal(0, .006), 3, 190, SS)
    for i in range(3):
        soi(v, TG[i], TG[(i + 1) % 3], .03, 5, 220, SS)
    for vg in range(44):
        r = .018 + vg * .0088 + (.008 if vg > 4 else 0)
        for i, (h, xa) in enumerate(nan):
            h2, xa2 = nan[(i + 1) % len(nan)]
            r0, r1 = r + .0088 * i / 27, r + .0088 * (i + 1) / 27
            if r0 > xa * .93 or r1 > xa2 * .93 or nhoe_dut(h, r0) or rng.random() < .05:
                continue
            p, q = tam + h * r0, tam + h2 * r1
            soi(v, p, q, .07 + rng.normal(0, .03), 1 if vg % 3 else 2, rng.uniform(110, 190), SS)
            if rng.random() < .16:
                c, k = (p + q) / 2 * SS, rng.uniform(.0006, .0022) * SS
                vb.ellipse((c[0] - k * 1.6, c[1] - k, c[0] + k * 1.6, c[1] + k), fill=int(rng.uniform(100, 220)))
    for _ in range(26):
        h, xa = nan[int(rng.integers(len(nan)))]
        p = tam + h * xa * rng.uniform(.3, .9)
        soi(v, p, p + np.array([rng.normal(0, .02), rng.uniform(.03, .13)]), .05, 2, 130, SS, .001)
    xong("to_nhen_tron.png", im, bui, .35)

    # Dây bụi treo trần: bốn dây cạnh nhau, mỗi dây một phần tư bề ngang
    W2, H2 = 512, 2048
    im, bui = Image.new("L", (W2 * 2, H2 * 2)), Image.new("L", (W2 * 2, H2 * 2))
    v, vb = ImageDraw.Draw(im), ImageDraw.Draw(bui)
    for k in range(4):
        cx, dai = (k + .5) * W2 / 2, H2 * 2 * rng.uniform(.6, .97)
        for s in range(3):
            x, d = cx + rng.normal(0, 8), []
            for y in np.arange(0, dai * rng.uniform(.5, 1), 14):
                x += rng.normal(0, 2.0) + (cx - x) * .03
                d.append((x, y))
                if rng.random() < .5 * (1 - s * .25):
                    r = 2 + rng.pareto(2) * 3
                    if r < 26:
                        vb.ellipse((x - r, y - r * 1.7, x + r, y + r * 1.7), fill=int(rng.uniform(70, 200)))
            v.line(d, fill=190, width=3)
    net = np.asarray(im.resize((W2, H2), Image.LANCZOS), np.float32) / 255
    b = np.asarray(bui.resize((W2, H2), Image.LANCZOS), np.float32) / 255 * (.4 + .8 * nhieu(W2, H2, 8, 2))
    a = np.clip(net * .9 + nhoe(b, 1.3) * .9 + nhoe(b, 6) * .4, 0, 1)
    a[-4:] = 0
    ghi("to_nhen_day.png", np.dstack([np.array([.5, .47, .42]) * (.7 + .5 * nhieu(W2, H2, 30))[..., None], a]))


def nhoe_dut(h, r):
    """Chỗ mạng rách: hai lỗ thủng cố định."""
    return any(np.hypot(*(h * r - np.array(c))) < k for c, k in (((.13, .16), .075), ((-.2, .12), .06), ((.02, -.24), .05)))


if __name__ == "__main__":
    for ten, ham in (("be_mat", be_mat), ("mau", mau_vet), ("nhen", nhen)):
        if len(sys.argv) < 2 or ten in sys.argv[1:]:
            ham()
