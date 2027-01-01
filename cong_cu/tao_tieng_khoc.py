"""Tổng hợp tiếng trẻ con khóc nức nở (nghe qua tường) và tiếng móng tay cào gỗ. TẠM: thay bằng giọng thu khi có (08_VOICE.md).
Chạy: python cong_cu/tao_tieng_khoc.py   (cần numpy)"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import numpy as np
from xu_ly_thu import SR, cao, ghi, thap

RA = Path(__file__).resolve().parents[1] / "game/am_thanh"
r = np.random.default_rng(24)


def muot(n, hz):
    """Nhiễu chậm, -1..1."""
    k = max(4, int(n / SR * hz) + 3)
    return np.interp(np.linspace(0, k - 1, n), np.arange(k), r.uniform(-1, 1, k))


def than(giay, f0, f1, to, run=.012):
    """Một hơi khóc: cao độ vọt lên rồi tụt, nguyên âm 'ư' ngả sang 'a', giọng run."""
    n = int(giay * SR)
    t = np.linspace(0, 1, n)
    f = f0 + (f1 - f0) * t + 55 * np.sin(np.pi * np.minimum(1, t * 2.2)) * (giay > .4)
    f *= 1 + run * np.sin(2 * np.pi * 6.3 * t * giay + r.uniform(0, 6)) + .01 * muot(n, 28)
    pha = 2 * np.pi * np.cumsum(f) / SR
    F = [(620 + 260 * np.sin(np.pi * t), 110, 1.0), (1650 - 200 * t, 170, .55), (3300 + 0 * t, 260, .28), (4500 + 0 * t, 400, .12)]
    x = np.zeros(n)
    for h in range(1, 15):
        fh = f * h
        a = sum(g / (1 + ((fh - c) / b) ** 2) for c, b, g in F) + .02
        x += a * h ** -.55 * np.sin(h * pha + .3 * h)
    x += .1 * cao(r.normal(0, 1, n), 1800) * (.4 + .6 * t)
    vo = np.minimum(1, t * giay / .035) * np.minimum(1, (1 - t) * giay / (.28 * giay + .02)) ** .8
    return x * vo * to * (1 + .22 * muot(n, 17))


def hit(giay, to):
    """Hít vào giật cục."""
    n = int(giay * SR)
    t = np.linspace(0, 1, n)
    x = thap(cao(r.normal(0, 1, n), 900), 5200)
    return x * np.sin(np.pi * t) ** 1.4 * (1 + .5 * np.sin(2 * np.pi * 11 * t * giay)) * to


def xep(ds):
    ra = []
    for d in ds:
        ra.append(np.zeros(int(d * SR)) if isinstance(d, float) else d)
    return np.concatenate(ra)


khoc = xep([hit(.3, .25), than(.95, 430, 350, .8), .1, than(.16, 400, 370, .5), .09, than(.15, 390, 350, .45), .1, hit(.42, .4),
            than(1.35, 470, 330, 1.0), .14, hit(.2, .35), .05, hit(.18, .3), .22, than(.7, 400, 320, .6), .12, than(.14, 380, 350, .4), .08,
            than(.13, 370, 340, .32), .35, hit(.5, .35), than(1.1, 410, 290, .55), .6])
khoc = thap(khoc, 5000)
ghi(RA / "khoc.wav", khoc / np.abs(khoc).max() * .7)

n = int(2.6 * SR)
x = np.zeros(n)
for bat, dai in ((.05, .42), (.62, .36), (1.1, .5), (1.85, .6)):
    for ngon in range(4):  # bốn móng không đều nhau
        m = int(dai * SR)
        t = np.linspace(0, 1, m)
        g = thap(cao(r.normal(0, 1, m), 700 + 260 * ngon), 3800) * np.sin(np.pi * t) ** .6
        g *= (np.sin(2 * np.pi * np.cumsum(70 + 22 * ngon + 25 * muot(m, 9)) / SR) > .1) * .8 + .2  # móng vấp thớ gỗ
        a = int((bat + .012 * ngon) * SR)
        x[a:a + m] += g[:n - a]
x = thap(x, 4200)
ghi(RA / "cao_go.wav", x / np.abs(x).max() * .65)
