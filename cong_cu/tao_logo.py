"""Tên game "ĐÊM 24" và "NIGHT OF THE 24TH" như bị cào lên tường bằng vật nhọn: mỗi nét miết đi miết lại nhiều lần, trật tay quá góc, số 24 đỏ thẫm; dấu mũ chữ Ê (bản Anh: chữ H) là mái nhà có ống khói.
Chữ tự vẽ, không dùng font. Giữ tiết chế: màu Giáng sinh để ở cảnh, không gắn cành thông, chuông, máu vào chữ.
python cong_cu/tao_logo.py   -> game/giao_dien/tieu_de/logo.png, logo_en.png (nền trong suốt). Cần numpy, Pillow.
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter

RA = Path(__file__).resolve().parents[1] / "game/giao_dien/tieu_de"
R, C, K = 2400, 1000, 2  # K: vẽ to gấp đôi rồi thu lại cho mịn
CAO, TREN = 560, 320  # chiều cao chữ, đỉnh chữ
GIAY, DO = (228, 223, 212), (172, 16, 18)

# Nét trong ô cao 1: danh sách điểm. Mỗi phần tử: (bề ngang chữ, các nét)
NET = {
    "Đ": (.66, [[(.03, -.02), (.05, .5), (.02, 1.03)], [(-.03, .03), (.30, .05), (.55, .24), (.62, .50), (.53, .76), (.30, .95), (-.02, 1.0)], [(-.17, .50), (.33, .465)]]),
    "Ê": (.56, [[(.03, -.02), (.0, 1.04)], [(-.05, .03), (.54, -.01)], [(-.02, .50), (.42, .475)], [(-.05, 1.0), (.57, .965)], [(-.13, -.10), (.27, -.43)], [(.23, -.44), (.62, -.11)], [(.47, -.25), (.475, -.49)]]),
    "M": (.80, [[(.04, 1.05), (.02, -.03)], [(-.01, -.03), (.38, .70)], [(.35, .71), (.73, -.05)], [(.71, -.04), (.77, 1.03)]]),
    "2": (.58, [[(.0, .24), (.10, .05), (.30, -.01), (.48, .10), (.49, .32), (.30, .64), (-.01, 1.01)], [(-.04, .99), (.61, .955)]]),
    "N": (.62, [[(.03, 1.05), (.02, -.03)], [(-.01, -.04), (.60, 1.02)], [(.58, 1.04), (.61, -.05)]]),
    "I": (.10, [[(.05, -.04), (.04, 1.05)]]),
    "G": (.60, [[(.55, .14), (.34, -.01), (.10, .14), (.0, .48), (.09, .84), (.32, 1.01), (.55, .86), (.58, .58)], [(.32, .57), (.66, .545)]]),
    "H": (.56, [[(.03, -.03), (.01, 1.05)], [(.54, -.04), (.56, 1.04)], [(-.04, .51), (.60, .475)]]),
    "^": (.0, [[(-.16, -.10), (.28, -.45)], [(.24, -.46), (.74, -.09)], [(.52, -.25), (.525, -.52)]]),  # mái nhà trên chữ H
    "T": (.56, [[(-.05, .03), (.61, -.02)], [(.28, .0), (.27, 1.06)]]),
    "O": (.62, [[(.32, -.01), (.08, .14), (.0, .50), (.10, .88), (.33, 1.01), (.55, .84), (.62, .48), (.52, .12), (.26, -.03)]]),
    "F": (.50, [[(.03, -.03), (.0, 1.06)], [(-.05, .03), (.53, -.01)], [(-.02, .49), (.40, .465)]]),
    "E": (.54, [[(.03, -.02), (.0, 1.04)], [(-.05, .03), (.54, -.01)], [(-.02, .50), (.42, .475)], [(-.05, 1.0), (.57, .965)]]),
    "4": (.62, [[(.43, -.04), (-.03, .68)], [(-.06, .665), (.68, .625)], [(.43, .0), (.455, 1.13)]]),
}


def tron(p, n=90):
    """Đường cong mềm đi qua các điểm."""
    p = np.array(p, float)
    l = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]
    t = np.linspace(0, l[-1], n)
    q = np.stack([np.interp(t, l, p[:, i]) for i in (0, 1)], 1)
    for _ in range(40 if len(p) > 3 else 2):
        q[1:-1] = (q[:-2] + 2 * q[1:-1] + q[2:]) / 4
    return q


def vet(v, q, rong, sang, run=.5):
    """Một lần miết: nhọn hai đầu, tay run, bề rộng đổi theo lực."""
    n = len(q)
    d = np.gradient(q, axis=0)
    d /= np.linalg.norm(d, axis=1, keepdims=True) + 1e-9
    vuong = np.stack([-d[:, 1], d[:, 0]], 1)
    lech = np.cumsum(rng.normal(0, run, n))
    lech -= np.linspace(0, lech[-1] * .7, n)
    t = np.linspace(0, 1, n)
    b = rong * np.minimum(1, np.minimum(t / rng.uniform(.03, .10), (1 - t) / rng.uniform(.06, .30))) ** .7
    b = b * (.80 + .35 * np.interp(t, np.linspace(0, 1, 14), rng.random(14))) + .4
    a = q + vuong * (lech + b * (.5 + rng.normal(0, .07, n)))[:, None]
    c = q + vuong * (lech - b * (.5 + rng.normal(0, .07, n)))[:, None]
    v.polygon([(x * K, y * K) for x, y in np.r_[a, c[::-1]]], fill=sang)


def net(m, diem, x0, y0, cao):
    q0 = tron(diem) * cao + (x0, y0)
    k = (cao / CAO) ** .7  # chữ nhỏ thì nét mảnh theo
    dai = np.linalg.norm(np.diff(q0, axis=0), axis=1).sum()
    huong = [(q0[3] - q0[0]), (q0[-1] - q0[-4])]
    huong = [h / np.linalg.norm(h) for h in huong]
    # (số lần, bề rộng, độ lệch tay, độ sáng)
    for so, rong, lech, sang in ((7, (2, 4), 17, (90, 170)), (6, (5, 10), 9, (170, 235)), (3, (13, 20), 4, (225, 255))):
        for _ in range(so):
            a, b = rng.normal(0, lech * k, 2), rng.normal(0, lech * k, 2)
            t = np.linspace(0, 1, len(q0))[:, None]
            q = q0 + a * (1 - t) + b * t
            q = np.r_[[q[0] - huong[0] * rng.uniform(0, .05) * dai], q, [q[-1] + huong[1] * rng.uniform(0, .07) * dai]]
            lop = Image.new("L", m.size)
            vet(ImageDraw.Draw(lop), q, rng.uniform(*rong) * k, int(rng.uniform(*sang)))
            m.paste(ImageChops.lighter(m, lop))


def mot_mau(chu, x, y=TREN, cao=CAO, gian=82):
    m = Image.new("L", (R * K, C * K))
    for c in chu:
        if c == " ":
            x += cao * .30
            continue
        for d in NET[c][1]:
            net(m, d, x, y, cao)
        x += NET[c][0] * cao + (gian if c != "^" else 0)
    return np.asarray(m.resize((R, C), Image.LANCZOS), float) / 255, x


def nhieu(bx, by):
    im = Image.fromarray((rng.random((C // by + 3, R // bx + 3)) * 255).astype(np.uint8)).resize((R + 2 * bx, C + 2 * by), Image.BICUBIC)
    return np.asarray(im, float)[:C, :R] / 255


def xong(ten, trang, do):
    """Tô màu, làm sứt, đổ bóng rồi lưu."""
    hat = .5 * nhieu(3, 3) + .5 * nhieu(9, 9)
    san = np.clip((hat - .24) / .10, 0, 1)  # vôi tường sứt vài hạt, không thủng lỗ chỗ
    A = np.maximum(trang, do) * (.45 + .55 * san)
    mau = np.where((do > trang)[..., None], DO, GIAY) * (.80 + .28 * nhieu(5, 5))[..., None]
    # Rãnh sâu: mép trên tối, mép dưới bắt sáng
    mo = np.asarray(Image.fromarray((A * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(2.2)), float) / 255
    mau *= np.clip(1 + (np.roll(mo, 3, 0) - np.roll(mo, -3, 0)) * .55, .5, 1.35)[..., None]
    bong = np.asarray(Image.fromarray((np.clip(A, 0, 1) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(15)), float) / 255 * .75
    a = A + bong * (1 - A)
    ra = np.zeros((C, R, 4), np.uint8)
    ra[..., :3] = np.clip(mau * (A / np.maximum(a, 1e-4))[..., None], 0, 255)
    ra[..., 3] = np.clip(a * 255, 0, 255)
    anh = Image.fromarray(ra, "RGBA")
    anh.crop(anh.getchannel("A").point(lambda p: 255 if p > 3 else 0).getbbox()).save(RA / f"{ten}.png")


rng = np.random.default_rng(24)
trang, x = mot_mau("ĐÊM", 190)
do, _ = mot_mau("24", x + 90)
xong("logo", trang, do)
rng = np.random.default_rng(24)
trang, _ = mot_mau("NIG^HT OF THE", 105, 160, 270, 66)
do, _ = mot_mau("24TH", 650, 500, 390, 66)
xong("logo_en", trang, do)
