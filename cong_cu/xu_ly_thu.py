"""Hàm đọc, lọc, cắt, nối vòng cho bản thu. Dùng bởi cat_am_thanh.py. Cần numpy (Python đi kèm Blender có sẵn)."""
import wave
import numpy as np

SR = 44100


def doc(tep):
    """Đọc WAV PCM 16/24 bit, trả về một kênh 44100 Hz."""
    with wave.open(str(tep), "rb") as w:
        kenh, byte, hz, n = w.getnchannels(), w.getsampwidth(), w.getframerate(), w.getnframes()
        tho = w.readframes(n)
    if byte == 3:
        a = np.frombuffer(tho, np.uint8).reshape(-1, 3).astype(np.int32)
        x = ((a[:, 0] << 8 | a[:, 1] << 16 | a[:, 2] << 24) / 2.0 ** 31)
    elif byte == 2:
        x = np.frombuffer(tho, "<i2") / 32768.0
    else:
        raise ValueError(f"{tep}: chỉ đọc 16 hoặc 24 bit")
    x = x.reshape(-1, kenh).mean(1)
    return x if hz == SR else doi_tan_so(x, hz, SR)


def doi_tan_so(x, tu, den):
    x = np.pad(x, (0, -len(x) % 4800))  # độ dài chẵn thì biến đổi nhanh và đúng tỉ lệ
    n = int(round(len(x) * den / tu))
    pho = np.fft.rfft(x)
    ra = np.zeros(n // 2 + 1, complex)
    k = min(len(ra), len(pho))
    ra[:k] = pho[:k]
    return np.fft.irfft(ra, n) * n / len(x)


def ghi(tep, x):
    with wave.open(str(tep), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((np.clip(x, -1, 1) * 32767).round().astype("<i2").tobytes())


def giong(x, k):
    """k < 1: trầm và dài hơn."""
    p = np.arange(0, len(x) - 1, k)
    return np.interp(p, np.arange(len(x)), x)


def _loc(x, ham):
    n = 2 ** int(np.ceil(np.log2(len(x) + SR // 2)))
    f = np.fft.rfftfreq(n, 1 / SR)
    return np.fft.irfft(np.fft.rfft(x, n) * ham(np.maximum(f, 1e-3)), n)[:len(x)]


def thap(x, f0, bac=2):
    return _loc(x, lambda f: 1 / np.sqrt(1 + (f / f0) ** (2 * bac)))


def cao(x, f0, bac=2):
    return _loc(x, lambda f: 1 / np.sqrt(1 + (f0 / f) ** (2 * bac)))


def nang(x, f0, db, rong=1.0):
    """Nâng hoặc hạ quanh f0, rong tính theo quãng tám."""
    return _loc(x, lambda f: 10 ** (db / 20 * np.exp(-0.5 * (np.log2(f / f0) / rong) ** 2)))


def khu_xi(x, nen=None, bot=14.0, phan=0.12):
    """Bớt tiếng xì băng đều: đo nền ở đoạn 'nen' (giây) hoặc ở các khung nhỏ nhất, hạ tối đa 'bot' dB."""
    n, h = 1024, 256
    cua = np.hanning(n + 1)[:n]
    y = np.pad(x, (n, n + h))
    dem = (len(y) - n) // h + 1
    X = np.stack([np.fft.rfft(y[i * h:i * h + n] * cua) for i in range(dem)])
    P = np.abs(X) ** 2
    if nen:
        on = P[int(nen[0] * SR / h) + 4:int(nen[1] * SR / h) + 4].mean(0)
    else:
        nl = P.sum(1)
        song = nl > nl.max() * 1e-7
        nguong = np.quantile(nl[song], phan)
        on = P[song & (nl <= nguong)].mean(0)
    # làm mượt theo thời gian và tần số để khỏi lóc xóc
    tl = np.maximum(1 - 1.8 * on / np.maximum(P, 1e-20), 0)
    for truc, r in ((0, 2), (1, 2)):
        tl = sum(np.roll(tl, s, truc) for s in range(-r, r + 1)) / (2 * r + 1)
    G = np.maximum(np.sqrt(tl), 10 ** (-bot / 20))
    ra, w2 = np.zeros(len(y)), np.zeros(len(y))
    for i in range(dem):
        ra[i * h:i * h + n] += np.fft.irfft(X[i] * G[i], n) * cua
        w2[i * h:i * h + n] += cua ** 2
    return (ra / np.maximum(w2, 1e-3))[n:n + len(x)]


def mep(x, vao=0.003, ra=0.03):
    """Vào và ra êm, không nghe tiếng tách."""
    y, a, b = x.copy(), max(1, int(vao * SR)), max(1, int(ra * SR))
    y[:a] *= np.linspace(0, 1, a)
    y[-b:] *= np.cos(np.linspace(0, np.pi / 2, b)) ** 2
    return y


def sat(x, nguong=0.18, truoc=0.004):
    """Bỏ khoảng lặng đầu để tiếng nổ ngay lúc gọi."""
    i = int(np.argmax(np.abs(x) > nguong * np.abs(x).max()))
    return x[max(0, i - int(truoc * SR)):]


def lap(x, giao=1.0):
    """Trộn đuôi vào đầu, lặp không vấp."""
    n = int(giao * SR)
    l = len(x) - n
    t = np.linspace(0, 1, n)
    y = x[:l].copy()
    y[:n] = x[:n] * np.sqrt(t) + x[l:] * np.sqrt(1 - t)
    return y


def _bao(x, n):
    """Mức to trung bình quanh mỗi điểm, cửa sổ n mẫu."""
    c = np.cumsum(np.pad(x ** 2, (n // 2 + 1, n), "reflect"))
    return np.sqrt((c[n:n + len(x)] - c[:len(x)]).clip(0) / n + 1e-12)


def deu(x, cua=2.0, manh=0.7):
    """San mức to nhỏ của tiếng nền dài."""
    e = _bao(x, int(cua * SR))
    return x * (np.median(e) / e) ** manh


def tron(dai, *lop):
    """lop: (tiếng, lúc bắt đầu, hệ số)."""
    y = np.zeros(int(dai * SR))
    for x, luc, k in lop:
        o = int(luc * SR)
        d = min(len(x), len(y) - o)
        if d > 0:
            y[o:o + d] += x[:d] * k
    return y


def dinh1(x):
    return x / max(1e-9, np.abs(x).max())


def do_to(x, cua=0.1):
    """Độ to dB theo tai (trọng số A gần đúng), lấy khung to nhất. Tiếng nền thì cua=3."""
    y = _loc(np.asarray(x, float), lambda f: 1.2589 * (12194.0 ** 2 * f ** 4) / ((f ** 2 + 20.6 ** 2) * np.sqrt((f ** 2 + 107.7 ** 2) * (f ** 2 + 737.9 ** 2)) * (f ** 2 + 12194.0 ** 2)))
    n = max(1, int(cua * SR))
    c = np.cumsum(np.pad(y ** 2, (n, n)))
    return 10 * np.log10((c[n:] - c[:-n]).max() / n + 1e-12)


def can(x, dich, cua=0.1, tran=0.95):
    """Đưa về độ to đích, đỉnh vượt trần thì ép mềm chứ không cắt."""
    k = 10 ** ((dich - do_to(x, cua)) / 20)
    for _ in range(6):
        y = x * k
        v = np.abs(y)
        g = tran * 0.6
        y = np.where(v > g, np.sign(y) * (g + (tran - g) * np.tanh((v - g) / (tran - g))), y)
        k *= 10 ** ((dich - do_to(y, cua)) / 20)
    return y
