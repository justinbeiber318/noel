"""Cắt, lọc, ghép bản thu thật thành tiếng trong game. Nguồn ghi ở 05_TAO_3D.md, đều CC0.

Dựng lại:         python cong_cu/cat_am_thanh.py              (Python có numpy; Blender mang sẵn một bản)
Cắt lại đoạn gốc: python cong_cu/cat_am_thanh.py --goc <thư mục chứa bản thu đầy đủ>
Muốn chỉnh to nhỏ: sửa số dB ở cuối mỗi dòng ghi(...), hoặc dB lúc phát trong code.
"""
import sys
import wave
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import numpy as np
from xu_ly_thu import SR, can, cao, deu, dinh1, doc, ghi as ghi_wav, giong, khu_xi, lap, mep, nang, sat, thap, tron

GOC = Path(__file__).resolve().parents[1]
THU = GOC / "cong_cu/nguon/thu"
RA = GOC / "game/am_thanh"

# tên đoạn: (đầu tên bản thu gốc, từ giây, tới giây)
DOAN = {
    "gio": ("R27-28", 19, 38), "gio_rit": ("WIND_Cold", 16, 35), "lua": ("R09-67", 3, 13),
    "chuong_a": ("R25-19", 20.38, 21.44), "chuong_b": ("R25-19", 36.25, 37.2), "chuong_c": ("R25-19", 25.52, 26.52), "chuong_loan": ("R25-19", 13.4, 15.3),
    "tuyet_a": ("R10-35", 0.26, 1.02), "tuyet_b": ("R10-35", 8.76, 9.4), "tuyet_c": ("R10-35", 13.37, 14.1), "tuyet_d": ("R10-35", 33.32, 34.0), "tuyet_e": ("R10-35", 36.06, 36.8),
    "da_a": ("R10-50", 0.8, 1.4), "da_b": ("R10-50", 1.45, 2.0), "da_c": ("R10-50", 2.88, 3.4), "da_d": ("R10-50", 13.79, 14.22), "da_e": ("R10-50", 30.95, 31.5),
    "ung_a": ("R10-09", 3.69, 4.42), "ung_b": ("R10-09", 4.45, 5.1), "ung_c": ("R10-09", 7.28, 7.95), "ung_d": ("R10-09", 8.61, 9.4),
    "van_a": ("R10-09", 24.95, 25.42), "van_b": ("R10-09", 25.42, 25.94), "van_c": ("R10-09", 26.46, 26.96), "van_d": ("R10-09", 26.96, 27.5), "van_e": ("R10-09", 19.13, 19.63),
    "keo_dat": ("R10-52", 30.5, 37.5), "keo_nguoi": ("R18-34", 10.6, 17.6),
    "ket_a": ("R22-45", 21.35, 22.5), "ket_b": ("R22-45", 26.3, 27.4), "cua_ket": ("DOORWood_Large_wooden_door_opens_slowly", 70.95, 74.4), "tu": ("DOORWood_Large_wooden_door_opens_slowly", 39.9, 41.1),
    "sap_a": ("R17-10", 66.75, 68.6), "sap_b": ("R17-10", 34.85, 36.4), "tim": ("HMNHart_Human", 0.79, 1.4),
    "khoa_xich": ("R09-45", 11.6, 13.3), "keo_xich": ("R16-33", 3.1, 5.2), "leng_keng": ("R09-45", 38.3, 39.1),
    "giay": ("R17-54", 0.95, 1.75), "diem": ("R16-13", 2.0, 3.2), "vun": ("FEETMisc", 26.5, 31), "sap_nha": ("R16-01", 0.35, 5.6),
    "rit": ("R28-48", 2.92, 3.85), "rong": ("CREADrgn_Two", 15.2, 16.85), "gay_a": ("R27-15", 2.1, 3.1), "gay_b": ("R27-15", 4.6, 5.8),
    "gam": ("CREAHmn-WEREWOLF_Werewolf_growls", 1.3, 2.75), "gu": ("CREAMnstr", 0.2, 6.0), "nga": ("R15-19", 5.95, 6.6),
    "vai_a": ("R26-10", 4.8, 5.4), "vai_b": ("R26-10", 5.9, 6.5), "vai_c": ("R26-10", 7.7, 8.3), "vai_d": ("R18-14", 10.85, 13.0),
    "tho": ("R15-30", 38.4, 47.5), "u": ("WINDDsgn_Eerie_wind_with", 1, 21), "ngan": ("WINDDsgn_Eerie_wind_mainly", 5, 25), "ren": ("METLMvmt", 36, 44),
    "xe_xa": ("AMBTraf", 26, 48), "chim": ("R01-24", 1.4, 21.8), "ga": ("R01-73", 5.35, 7.7), "cho": ("R29-56", 8.3, 9.8), "tre": ("R29-44", 0.5, 22),
    "cuoi_a": ("VOXChld_Young", 7.5, 8.5), "cuoi_b": ("VOXChld_Young", 11.3, 12.25), "cuoi_c": ("VOXChld_Young", 13.75, 14.95), "cuoi_d": ("VOXChld_Young", 15.95, 17.0),
    "cuoi_e": ("VOXChld_Young", 6.2, 6.95), "cuoi_f": ("VOXChld_Young", 18.5, 19.15), "cuoi_g": ("VOXChld_Young", 9.7, 10.3), "cuoi_h": ("R16-05", 12.3, 13.75),
    "but": ("R09-64", 0.95, 2.95), "tac_a": ("MECHClik", 10.44, 10.8), "tac_b": ("MECHClik", 12.6, 13.0), "tac_c": ("MECHClik", 15.69, 16.2), "tac_d": ("MECHClik", 8.13, 8.4), "tac_e": ("MECHClik", 6.42, 6.7),
    "bat_a": ("MECHSwtch", 1.52, 1.9), "bat_b": ("MECHSwtch", 2.25, 2.65), "bat_c": ("MECHSwtch", 3.8, 4.2),
}


def cat_goc(thu_muc):
    THU.mkdir(parents=True, exist_ok=True)
    for ten, (dau, a, b) in DOAN.items():
        tep = [p for p in Path(thu_muc).glob("*.wav") if p.name.startswith(dau)]
        assert len(tep) == 1, (ten, dau, tep)
        with wave.open(str(tep[0]), "rb") as w, wave.open(str(THU / f"{ten}.wav"), "wb") as r:
            hz = w.getframerate()
            w.setpos(int(a * hz))
            r.setparams(w.getparams())
            r.writeframes(w.readframes(int((b - a) * hz)))


def lay(ten):
    x = doc(THU / f"{ten}.wav")
    return cao(x - x.mean(), 25)


def ghi(ten, x, to, nen=False):
    """to: độ to theo tai (dB). Tiếng nền đo khung 3 giây, tiếng ngắn đo 0,1 giây."""
    y = can(x, to, min(3.0, len(x) / SR) if nen else 0.1)
    assert np.isfinite(y).all(), ten
    ghi_wav(RA / f"{ten}.wav", y)
    print(f"{ten:16s}{len(y) / SR:6.2f}s  đỉnh {np.abs(y).max():.2f}")


def vang(x, dai=1.2, k=0.25, hat=1):
    """Đuôi vang ngắn cho tiếng khô: phản hồi nhiễu tắt dần, càng về sau càng đục."""
    n = int(dai * SR)
    t = np.arange(n) / SR
    d = np.random.default_rng(hat).normal(size=n) * np.exp(-5.5 * t / dai) * (t > 0.012)
    d = thap(d, 2600, 1)
    m = 2 ** int(np.ceil(np.log2(len(x) + n)))
    v = np.fft.irfft(np.fft.rfft(x, m) * np.fft.rfft(d, m), m)[:len(x) + n]
    y = np.pad(x, (0, n))
    return y + v / max(1e-9, np.abs(v).max()) * np.abs(x).max() * k


def dan(x, dai):
    return np.pad(x, (0, max(0, int(dai * SR) - len(x))))[:int(dai * SR)]


def dung():
    # ---- Nền ----
    g = lay("gio")
    ghi("gio", lap(tron(18, (dinh1(g), 0, 1.0), (dinh1(lay("gio_rit")), 0, 0.35)), 2.0), -20, True)
    ghi("lua", lap(cao(lay("lua"), 70), 1.5), -28, True)
    # Hẻm ban ngày nghe từ trong phòng: xe xa, chim, gà, chó, trẻ con chơi; tất cả đã qua cửa nên đục
    hem = tron(21.5, (dinh1(deu(lay("xe_xa"))), 0, 0.55), (thap(dinh1(khu_xi(lay("chim"))), 6500), 0, 0.10), (thap(dinh1(deu(lay("tre"))), 1500), 0, 0.10),
               (mep(vang(thap(dinh1(lay("ga")), 1900), 1.5, 0.4), .02, .3), 6.5, 0.25), (mep(vang(thap(dinh1(lay("cho")), 1100), 1.2, 0.4), .02, .3), 15.0, 0.10))
    ghi("hem_ngay", lap(thap(hem, 5000, 1), 1.5), -34, True)
    # Nền căng: gió máy hạ một quãng tám rưỡi, tiếng dầm thép rên rất xa
    u = thap(giong(lay("u"), 0.5), 420)
    ren = vang(thap(giong(lay("ren"), 0.33), 600), 2.0, 0.6)
    ghi("nen_cang", lap(tron(16, (dinh1(deu(u)), 0, 1.0), (dinh1(giong(lay("ngan"), 0.42)), 0, 0.22), (mep(dinh1(ren[:int(9 * SR)]), 2.5, 3), 3.0, 0.4)), 2.5), -31, True)

    # ---- Chuông tay của lão: chuông đồng gõ một tiếng, hạ giọng cho nặng ----
    for so, (d, k) in enumerate((("a", 0.74), ("b", 0.72), ("c", 0.76)), 1):
        x = mep(sat(giong(khu_xi(lay("chuong_" + d), bot=10), k)), 0.001, 0.35)
        ghi(f"chuong_{so}", dan(mep(vang(dinh1(x), 1.4, 0.16, so), 0.001, 0.3), 2.6), -15.5)

    # ---- Bước chân ----
    for so, d in enumerate("abcde", 1):
        ghi(f"buoc_tuyet_{so}", mep(sat(khu_xi(lay("tuyet_" + d), bot=9), 0.25, 0.02)[:int(0.62 * SR)], 0.012, 0.15), -21)
        ghi(f"buoc_da_{so}", mep(sat(khu_xi(lay("da_" + d), bot=12))[:int(0.42 * SR)], 0.004, 0.12), -24.5)
        ghi(f"buoc_go_{so}", mep(sat(giong(khu_xi(lay("van_" + d), bot=12), 1.1))[:int(0.45 * SR)], 0.004, 0.12), -24)
    # Ủng của lão: hạ giọng, thêm lực ở bụng tiếng; trên ván có tiếng gỗ oằn
    for so, d in enumerate("abcd", 1):
        ung = sat(nang(giong(khu_xi(lay("ung_" + d), bot=12), 0.78), 90, 7, 0.7), 0.12)
        oan = giong(lay("ket_" + "abab"[so - 1]), 0.62 + 0.06 * so)
        ghi(f"buoc_lao_go_{so}", mep(tron(0.95, (dinh1(ung), 0, 1.0), (mep(dinh1(oan), .02, .2)[:int(.55 * SR)], 0.12, 0.13 if so % 2 else 0.05)), 0.003, 0.2), -21)
        tuyet = nang(giong(lay("tuyet_" + d), 0.72), 110, 5, 0.8)
        ghi(f"buoc_lao_tuyet_{so}", mep(tron(0.95, (dinh1(tuyet), 0, 1.0), (thap(dinh1(ung), 180), 0, 0.8)), 0.006, 0.25), -21)
    # Bao tải: vải nặng rê, mạnh yếu theo mỗi bước kéo 1,25 giây
    keo = tron(6.2, (dinh1(deu(lay("keo_nguoi"), 1.0)), 0, 1.0), (dinh1(deu(thap(lay("keo_dat"), 2400), 1.0)), 0, 0.7))
    t = np.arange(len(keo)) / SR
    ghi("keo_bao", lap(nang(keo, 260, 4) * (0.3 + 0.7 * np.maximum(0, np.sin(2 * np.pi * t / 1.25)) ** 1.3), 1.2), -23, True)

    # ---- Cửa, gỗ, tủ ----
    ghi("go_ket", mep(vang(dinh1(giong(khu_xi(lay("ket_b"), bot=10), 0.72)), 0.5, 0.2), 0.01, 0.3)[:int(1.9 * SR)], -23)
    ghi("cua", mep(dan(khu_xi(lay("cua_ket"), bot=8), 3.3), 0.02, 0.5), -20.5)
    sap = tron(2.2, (dinh1(sat(lay("sap_a"))), 0, 1.0), (thap(dinh1(sat(giong(lay("sap_b"), 0.6))), 260), 0, 1.1))
    ghi("cua_sap", mep(vang(sap, 1.0, 0.22), 0.002, 0.8)[:int(2.4 * SR)], -14)
    ghi("tu", mep(lay("tu")[:int(1.05 * SR)], 0.02, 0.2), -22)

    # ---- Đồ vật ----
    xich = tron(1.75, (dinh1(lay("khoa_xich")), 0, 1.0), (dinh1(giong(lay("keo_xich"), 0.85))[:int(1.6 * SR)], 0, 0.5))
    ghi("xich", mep(xich, 0.02, 0.3), -15)
    ghi("kim_loai", mep(lay("leng_keng"), 0.01, 0.15), -17)
    ghi("giay", mep(khu_xi(lay("giay"), bot=8)[:int(0.72 * SR)], 0.02, 0.2), -27)
    ghi("vai", mep(tron(1.3, (thap(dinh1(lay("vai_b")), 3500), 0, 0.8), (thap(dinh1(lay("vai_c")), 3000), 0.45, 0.6)), 0.03, 0.3), -27)
    ghi("quet_diem", mep(khu_xi(lay("diem"), bot=8), 0.01, 0.3), -19)
    ghi("bat_lua", mep(tron(.42, (mep(giong(dinh1(sat(khu_xi(lay("diem"), bot=8))), 1.9)[:int(.11 * SR)], .001, .03), 0, .9), (dinh1(sat(lay("tac_d")))[:int(.06 * SR)], .07, .7), (thap(dinh1(giong(khu_xi(lay("diem"), bot=8), .8))[:int(.3 * SR)], 1800), .09, .35)), .001, .15), -24)
    ghi("cong_tac", mep(sat(lay("tac_d"))[:int(0.2 * SR)], 0.002, 0.08), -25)
    ghi("sap_mau", mep(giong(khu_xi(lay("but"), bot=10), 0.86), 0.02, 0.1), -20)
    bat = [thap(dinh1(sat(lay("bat_" + d))), 5200) for d in "abc"]
    ghi("den_chap", mep(tron(0.95, (bat[0], 0, 1), (bat[1], 0.09, 0.5), (bat[2], 0.27, 0.8), (bat[1], 0.33, 0.4), (bat[0], 0.52, 0.9)), 0.002, 0.25), -26)
    tac = {d: dinh1(sat(lay("tac_" + d))) for d in "abcde"}
    ghi("nac_net", mep(giong(tac["d"], 1.3)[:int(0.08 * SR)], 0.001, 0.03), -25)
    ghi("go_phim", mep(thap(giong(tac["e"], 0.9), 3200)[:int(0.09 * SR)], 0.001, 0.04), -28)
    man = tron(0.42, (giong(tac["a"], 0.8), 0, 1.0), (tac["d"], 0.05, 0.5), (giong(tac["b"], 0.7), 0.115, 0.9))
    ghi("man_trap", mep(man, 0.001, 0.12), -21)
    bo = tron(3.0, (thap(dinh1(lay("sap_nha")), 1500)[:int(2.4 * SR)], 0, 0.9), (dinh1(lay("vun")), 0.5, 0.6))
    ghi("bo_hong", mep(vang(bo, 0.8, 0.25), 0.02, 1.2)[:int(3.2 * SR)], -18)

    # ---- Bọn trẻ: gõ tường, chân chạy nhỏ, tiếng đùa vọng xa ----
    coc = mep(sat(giong(khu_xi(lay("van_b"), bot=12), 1.22))[:int(.16 * SR)], .001, .08)
    ghi("go_tuong", mep(vang(nang(dinh1(coc), 420, 6, .8), .35, .18), .001, .15), -19)
    for so, d in enumerate("bde", 1):
        ghi(f"buoc_tre_{so}", mep(sat(giong(khu_xi(lay("van_" + d), bot=12), 1.5))[:int(.2 * SR)], .003, .08), -25)
    # Cười khúc khích: một đứa, hạ giọng chút xíu cho lạ tai, đuôi vang dài như ở phòng trống
    c = {d: mep(dinh1(giong(cao(lay("cuoi_" + d), 180), .96)), .012, .06) for d in "abcdefgh"}
    for so, lop in enumerate((((c["c"], 0, 1.0),), ((c["a"], 0, 1.0), (c["e"], 1.35, .6)), ((c["d"], 0, 1.0),), ((c["b"], 0, 1.0), (c["g"], 1.2, .7))), 1):
        ghi(f"cuoi_{so}", mep(vang(tron(2.1 if so % 2 == 0 else 1.3, *lop), 1.5, .32, so), .005, .7), -19)
    ghi("cuoi_gan", mep(vang(tron(1.7, (c["f"], 0, .8), (c["e"], .8, .7)), .5, .1), .005, .3), -22)  # nín cười, sát bên tai
    ghi("cuoi_tre", mep(vang(thap(c["h"], 4200), 2.2, .6), .02, 1.0), -21)  # cả bọn, vọng từ xa

    # ---- Bàn thờ: hương bùng cháy, khung ảnh đổ úp ----
    ghi("bung_lua", mep(tron(1.7, (dinh1(giong(khu_xi(lay("diem"), bot=8), .6)), 0, 1.0), (dinh1(giong(cao(lay("lua"), 70)[:int(1.6 * SR)], .8)), .1, .6)), .004, .5), -19)
    ghi("khung_do", mep(vang(tron(.8, (dinh1(sat(giong(lay("van_c"), .72))), 0, 1.0), (dinh1(sat(giong(lay("van_e"), .8))), .17, .35), (dinh1(lay("leng_keng")), .01, .12)), .4, .15), .001, .3), -18)

    # ---- Chuyện lạ trong nhà ----
    cach = np.cumsum([0, .32, .3, .2, .26, .3, .34, .38, .42, .48, .55, .6])
    ghi("chau_lan", mep(tron(4.9, *[(thap(dinh1(sat(giong(lay("leng_keng"), 1.5 + .07 * (i % 3)))), 6000)[:int(.25 * SR)], l, .5 * .86 ** i) for i, l in enumerate(cach)],
                              *[(mep(giong(dinh1(sat(lay("van_c"))), 1.9)[:int(.1 * SR)], .001, .05), l, .6 * .9 ** i) for i, l in enumerate(cach)],
                              (thap(dinh1(lay("keo_dat")[:int(4 * SR)]), 900) * np.linspace(1, 0, len(lay("keo_dat")[:int(4 * SR)])) ** 1.5, .8, .3)), .001, .3), -21)
    ghi("vo_kinh", mep(vang(tron(1.3, (thap(dinh1(sat(giong(lay("nga"), 1.25))), 2400), 0, 1.0), (dinh1(sat(giong(lay("leng_keng"), .55))), .004, .35), (dinh1(sat(giong(lay("leng_keng"), .8))), .03, .2)), .35, .14), .001, .4), -15)
    ghi("dap_cua", mep(vang(tron(.9, (thap(dinh1(sat(giong(lay("nga"), .9))), 1500), 0, 1.0), (dinh1(sat(giong(lay("van_e"), .7))), 0, .6), (dinh1(lay("leng_keng")), .02, .1)), .4, .16), .001, .3), -16)

    # ---- Đồ hù: chuột chạy, nồi rơi, ghế bập bênh, bát vỡ ----
    hat = np.random.default_rng(8)
    vuot = [(mep(giong(dinh1(sat(lay("van_" + "abcde"[i % 5]))), 2.7)[:int(.05 * SR)], .001, .02), .05 + i * .043 + hat.uniform(-.008, .008), .35 * (1 - abs(i - 12) / 16)) for i in range(25)]
    chit = [(mep(cao(giong(rit_c, c), 1500)[:int(.11 * SR)], .008, .05), l, m) for rit_c, c, l, m in ((dinh1(lay("rit")), 2.7, 0.0, .9), (dinh1(lay("rit")), 3.1, .15, .7), (dinh1(lay("rit")), 2.5, .62, .5))]
    ghi("chuot", mep(vang(tron(1.3, *vuot, *chit), .3, .1), .002, .2), -19)
    keng = [(dinh1(sat(giong(lay("leng_keng"), c))), l, m) for c, l, m in ((.42, 0, 1.0), (.5, .31, .6), (.46, .52, .4), (.55, .66, .28), (.52, .76, .2), (.57, .84, .14), (.55, .90, .1))]
    ghi("noi_roi", mep(vang(tron(1.7, *keng, (thap(dinh1(sat(giong(lay("nga"), 1.1))), 900), 0, .8)), .7, .22), .001, .5), -14)
    ghi("ghe_bap", mep(tron(1.5, (mep(dinh1(giong(khu_xi(lay("ket_a"), bot=10), .8)), .03, .2), 0, .8), (thap(dinh1(sat(giong(lay("van_d"), .6))), 700), .05, .35)), .01, .3), -25)
    vo_b = [(mep(cao(dinh1(sat(giong(lay("leng_keng"), hat.uniform(1.5, 2.6)))), 1200)[:int(.22 * SR)], .001, .12), l, m) for l, m in [(0, 1.0), (.012, .9), (.03, .8)] + [(float(.08 + hat.exponential(.14)), float(hat.uniform(.15, .45))) for _ in range(9)]]
    ghi("bat_vo", mep(vang(tron(1.6, *vo_b, (thap(dinh1(sat(lay("nga"))), 1200), 0, .5)), .8, .25), .001, .5), -17)

    # ---- Người ----
    tim = thap(dan(mep(lay("tim"), 0.01, 0.15), 0.95), 700)
    ghi("tim", nang(tim, 75, 6, 0.8), -30)
    tho = deu(khu_xi(lay("tho"), bot=12), 3.0, 0.5)
    ghi("tho_lao", lap(nang(nang(giong(tho, 0.82), 420, 8, 0.5), 3500, -8, 1.0), 1.2), -26, True)

    # ---- Hù ----
    gay, nga = dinh1(sat(lay("gay_a")[int(0.32 * SR):], 0.4, 0.001)), dinh1(sat(lay("nga")))
    dap = thap(dinh1(sat(giong(lay("sap_b"), 0.45))), 220)
    rit = dinh1(sat(lay("rit"), 0.5, 0.001))
    ghi("hu", mep(vang(tron(2.6, (mep(rit, .004, .3), 0, 1.0), (mep(giong(rit, 0.71), .004, .5), 0, 0.7), (mep(dinh1(lay("rong")), .02, .6), 0.03, 0.45), (gay, 0, 1.1), (dap, 0, 1.4)), 1.4, 0.3), 0.002, 1.2)[:int(3.8 * SR)], -14)
    vo = tron(2.6, (mep(dinh1(sat(giong(lay("gam"), 0.86), 0.3)), .004, .4), 0, 1.0), (mep(dinh1(giong(lay("gu"), 1.25))[:int(2 * SR)], .004, .8), 0, 0.6), (mep(rit, .004, .4), 0, 0.45),
              (dinh1(sat(lay("gay_b"), 0.4, 0.001)), 0, 0.9), (dap, 0, 1.2), (dinh1(giong(lay("chuong_loan"), 0.74)), 0.1, 0.3),
              *[(giong(nga, 0.8), l, 0.9) for l in (0.42, 0.8)], *[(dinh1(lay("vai_" + d)), l, 0.5) for d, l in (("a", 0.4), ("c", 0.78))])
    ghi("vo_mat", mep(vang(vo, 0.7, 0.18), 0.002, 0.7)[:int(2.8 * SR)], -11)
    trum = tron(1.7, (dinh1(lay("vai_a")), 0, 0.9), (thap(dinh1(lay("vai_b")), 1800), 0.22, 0.8), (thap(dinh1(lay("vai_d")), 700), 0.3, 0.7), (giong(nga, 0.6), 0.06, 1.0))
    # Bàn thờ rung dồn dập dần, và tiếng gào của khuôn mặt trong ảnh
    lanh = [(dinh1(sat(giong(lay("leng_keng"), c))), 2.9 * (1 - (1 - i / 26) ** 1.7), .12 + .6 * i / 26) for i, c in enumerate(np.random.default_rng(4).uniform(.7, 1.25, 26))]
    ghi("rung_ban", mep(tron(3.4, *lanh, *[(mep(giong(nga, .7), .002, .1), 2.9 * (1 - (1 - i / 12) ** 1.7), .1 + .6 * i / 12) for i in range(12)], (thap(dinh1(lay("u")[:int(3.3 * SR)]), 160) * np.linspace(0, 1, int(3.3 * SR)), 0, 1.2)), .05, .08), -19)
    # Gào phải to hết cỡ ngay từ phần nghìn giây đầu: bỏ đoạn lấy đà của từng bản thu, thêm một cú dập và tiếng gãy chồng lên đầu
    def ngay(x, nguong=.55):
        x = dinh1(x)
        return mep(x[int(np.argmax(np.abs(x) > nguong)):], .001, .4)
    gao = tron(2.2, (ngay(giong(rit, .84)), 0, 1.2), (ngay(giong(rit, 1.3)), 0, .7), (ngay(giong(rit, .55)), .02, .8), (ngay(giong(lay("rong"), .8)), 0, 1.0), (ngay(giong(lay("gu"), 1.5))[:int(1.5 * SR)], 0, .8),
               (ngay(dap), 0, 1.5), (ngay(gay), 0, 1.2), (ngay(giong(nga, .8)), 0, 1.0), (ngay(giong(lay("gam"), .7)), .3, .7))
    gao *= 1 + .9 * np.exp(-np.arange(len(gao)) / (.12 * SR))
    ghi("gao_bo", mep(sat(vang(gao, .8, .16), .5), .001, .6)[:int(2.6 * SR)], -9)
    # Bị lôi tuột vào: rít ngược lên rồi cụt ngang
    hut = tron(.62, (mep(dinh1(giong(lay("u"), 1.6))[:int(.6 * SR)], .01, .01), 0, .7), (mep(giong(rit, .5)[::-1][-int(.6 * SR):], .01, .005), 0, .8), (mep(dinh1(lay("vai_d"))[:int(.6 * SR)], .01, .01), 0, .6))
    ghi("keo_vao", mep(hut * np.linspace(.25, 1, len(hut)) ** 2, .01, .006), -13)
    ghi("bi_bat", mep(trum, 0.004, 0.7), -18)


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    if "--goc" in sys.argv:
        cat_goc(sys.argv[sys.argv.index("--goc") + 1])
    dung()
