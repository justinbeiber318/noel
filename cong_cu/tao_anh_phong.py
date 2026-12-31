"""Vẽ giấy tờ, gạch, vải cho phòng trọ của Hạ An. Cần Pillow, numpy. Chạy: python cong_cu/tao_anh_phong.py [giay: chỉ giấy tờ]
Chữ in dùng Inter (OFL, có sẵn trong Blender), chữ tay dùng Patrick Hand (OFL).
"""
import math
import random
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

GOC = Path(__file__).resolve().parents[1]
RA = GOC / "game/models/tu_dung/anh"
INTER = "C:/Program Files/Blender Foundation/Blender 5.3/5.3/datafiles/fonts/Inter.woff2"
TAY = str(GOC / "game/giao_dien/font/PatrickHand-Regular.ttf")
random.seed(24)


K = 2  # giấy tờ vẽ gấp đôi: bản lớn để phóng lên màn hình, bản nhỏ dán vào tấm ảnh chung


def f(c, tay=False):
    return ImageFont.truetype(TAY if tay else INTER, int(c * K))


class Ve:
    """ImageDraw nhân mọi toạ độ với K."""
    def __init__(self, anh):
        self.d = ImageDraw.Draw(anh)

    def __getattr__(self, ten):
        def lon(v):
            return tuple(lon(x) for x in v) if isinstance(v, (tuple, list)) else v * K

        def goi(cho, *a, **k):
            if "width" in k:
                k["width"] = int(k["width"] * K)
            if ten == "rounded_rectangle":
                a = (a[0] * K, *a[1:])
            return getattr(self.d, ten)(lon(cho), *a, **k)
        return goi


def to(w, h, mau):
    return Image.new("RGB", (w * K, h * K), mau)


def nhieu(co, o, manh):
    w, h = co
    return Image.effect_noise((max(2, w // o), max(2, h // o)), manh).resize(co, Image.BICUBIC)


def cu(anh, muc=.3, gap=(), mau=(170, 134, 84)):
    """Giấy cũ: thớ giấy, ố từ mép vào, vài đốm mốc, nếp gấp. gap = [("ngang"|"doc", vị trí 0–1)]."""
    w, h = anh.size
    a = np.asarray(anh, dtype=float)
    yy, xx = np.mgrid[0:h, 0:w]
    may = sum(np.asarray(nhieu((w, h), 220 >> k, 90), dtype=float) / 2 ** k for k in range(4)) / 1.875
    may = (may - may.min()) / (may.max() - may.min())
    mep = np.minimum.reduce([xx, w - 1 - xx, yy, h - 1 - yy]) / (.16 * min(w, h))
    o = np.clip(muc * (1.5 * np.clip(1 - mep, 0, 1) ** 2 * (.35 + may) + .55 * np.clip(may - .5, 0, 1) * 2), 0, .85)
    for _ in range(int(26 * muc)):  # đốm mốc
        x, y, r = random.randint(0, w), random.randint(0, h), random.uniform(3, 11)
        o = np.maximum(o, .5 * np.exp(-((xx - x) ** 2 + (yy - y) ** 2) / (r * r)))
    o = o[..., None]
    a = a * (1 - o) + a * np.array(mau) / 200 * o
    tho = np.asarray(nhieu((w, h), 1, 60), dtype=float) - 128
    tho2 = np.asarray(nhieu((w, h), 5, 60), dtype=float) - 128
    a *= (1 + tho * .0004 + tho2 * .00025)[..., None]
    for chieu, cho in gap:
        q = (yy - cho * h if chieu == "ngang" else xx - cho * w) + tho2 * .02
        a *= (1 - .20 * np.exp(-(q / 2.4) ** 2) + .07 * np.exp(-((q - 5) / 4) ** 2) - .06 * np.exp(-np.abs(q) / 40) * (q < 0))[..., None]
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))


atlas = Image.new("RGB", (2048, 2048), (200, 196, 186))
(RA / "giay").mkdir(exist_ok=True)


def dan(anh, x, y, ten=""):
    atlas.paste(anh.resize((anh.width // K, anh.height // K), Image.LANCZOS), (x, y))
    if ten:
        anh.save(RA / f"giay/{ten}.jpg", quality=92)


def dau_moc(anh, x, y, r, dong, mau=(190, 30, 36), nghieng=-14):
    """Con dấu tròn đỏ, mực không đều, đóng hơi lệch."""
    s = int(r * K * 2.3)
    m = Image.new("L", (s, s), 0)
    d = ImageDraw.Draw(m)
    c = s / 2
    for q, w in ((r, 5), (r * .92, 2), (r * .60, 3)):
        d.ellipse((c - q * K, c - q * K, c + q * K, c + q * K), outline=255, width=w * K)
    chu = dong[0]
    for i, ch in enumerate(chu):  # chữ chạy quanh vành
        g = -200 + 220 * i / max(1, len(chu) - 1)
        o = Image.new("L", (s, s), 0)
        ImageDraw.Draw(o).text((c, c - r * .76 * K), ch, font=f(r * .24), fill=255, anchor="mm")
        m = ImageChops.lighter(m, o.rotate(-(g + 90), center=(c, c), resample=Image.BICUBIC))
    d = ImageDraw.Draw(m)
    for i, ch in enumerate(dong[1:]):
        d.text((c, c + (i - (len(dong) - 2) / 2) * r * .3 * K), ch, font=f(r * .22), fill=255, anchor="mm")
    m = m.rotate(nghieng, resample=Image.BICUBIC)
    m = ImageChops.multiply(m, nhieu((s, s), 6, 120).point(lambda v: min(255, max(0, int((v - 20) * 3.2)))))
    anh.paste(Image.new("RGB", (s, s), mau), (int(x * K - c), int(y * K - c)), m)


# Giấy khen, bạc màu
a = to(1024, 720, (236, 224, 190))
d = Ve(a)
for i, m in ((18, (176, 60, 44)), (34, (204, 160, 74)), (44, (176, 60, 44))):
    d.rectangle((i, i, 1023 - i, 719 - i), outline=m, width=7 if i != 34 else 4)
for cx, cy in ((80, 80), (944, 80), (80, 640), (944, 640)):
    for k in range(12):
        g = math.tau * k / 12
        d.ellipse((cx + 24 * math.cos(g) - 9, cy + 24 * math.sin(g) - 9, cx + 24 * math.cos(g) + 9, cy + 24 * math.sin(g) + 9), fill=(196, 112, 60))
d.text((512, 150), "GIẤY KHEN", font=f(92), fill=(170, 40, 32), anchor="mm")
d.text((512, 245), "Tòa soạn trao tặng", font=f(30), fill=(70, 58, 48), anchor="mm")
d.text((512, 330), "Hạ An", font=f(96, True), fill=(38, 44, 84), anchor="mm")
d.text((512, 425), "PHÓNG VIÊN TRẺ TRIỂN VỌNG", font=f(42), fill=(170, 40, 32), anchor="mm")
d.text((512, 485), "Năm 2022", font=f(32), fill=(70, 58, 48), anchor="mm")
d.text((760, 540), "Tổng biên tập", font=f(24), fill=(70, 58, 48), anchor="mm")
d.text((214, 560), "Số: 24/QĐ-TS", font=f(22), fill=(70, 58, 48), anchor="mm")
for g in range(0, 360, 6):  # nền chìm toả tia
    x, y = 512 + 470 * math.cos(math.radians(g)), 360 + 300 * math.sin(math.radians(g))
    if g % 12 == 0:
        d.line((512 + 300 * math.cos(math.radians(g)), 360 + 40 * math.sin(math.radians(g)), 512 + 420 * math.cos(math.radians(g)), 360 + 60 * math.sin(math.radians(g))), fill=(226, 204, 158), width=1)
dau_moc(a, 716, 598, 62, ("TÒA SOẠN BÁO • ", "PHÒNG", "BIÊN TẬP"))
Ve(a).text((770, 616), "Quân", font=f(66, True), fill=(38, 44, 84), anchor="mm")
dan(cu(Image.blend(a, Image.new("RGB", a.size, (225, 214, 188)), .3), muc=.45), 0, 0, "giay_khen")

# Phiếu thu viện phí
a = to(560, 800, (240, 238, 231))
d = Ve(a)
den = (48, 50, 58)
d.text((30, 34), "BỆNH VIỆN UNG BƯỚU", font=f(17), fill=den, anchor="lm")
d.text((30, 56), "Phòng Tài chính – Kế toán", font=f(14), fill=den, anchor="lm")
d.text((530, 34), "Số: 0012407", font=f(16), fill=(176, 36, 36), anchor="rm")
d.text((530, 56), "Liên 2: giao người bệnh", font=f(14), fill=den, anchor="rm")
d.text((280, 104), "PHIẾU THU VIỆN PHÍ", font=f(36), fill=den, anchor="mm")
d.text((280, 138), "Ngày 07 tháng 12 năm 2026", font=f(17), fill=den, anchor="mm")
for y, a1, b1 in ((176, "Người bệnh:", "giường 14, phòng 302"), (204, "Khoa:", "Nội 2, hoá trị ban ngày"), (232, "Người nộp:", "Hạ An (con gái)")):
    d.text((40, y), a1, font=f(18), fill=den, anchor="lm")
    d.text((160, y), b1, font=f(27, True), fill=(38, 44, 110), anchor="lm")
    for x in range(156, 520, 7):
        d.line((x, y + 13, x + 2, y + 13), fill=(150, 150, 150), width=1)
d.rectangle((40, 258, 520, 290), fill=(222, 220, 212))
for x, c, an in ((54, "STT", "lm"), (120, "Nội dung", "lm"), (510, "Thành tiền (đ)", "rm")):
    d.text((x, 274), c, font=f(17), fill=den, anchor=an)
for i, (ten_, s) in enumerate((("Giường bệnh", "2.100.000"), ("Thuốc truyền", "9.850.000"), ("Xét nghiệm", "1.750.000"), ("Vật tư y tế", "900.000"))):
    y = 314 + i * 46
    d.text((66, y), str(i + 1), font=f(22), fill=den, anchor="mm")
    d.text((120, y), ten_, font=f(23), fill=den, anchor="lm")
    d.text((510, y), s, font=f(23), fill=den, anchor="rm")
    d.line((40, y + 22, 520, y + 22), fill=(170, 170, 170), width=1)
d.rectangle((40, 258, 520, 474), outline=(120, 120, 124), width=2)
for x in (94, 330):
    d.line((x, 258, x, 474), fill=(150, 150, 154), width=1)
d.text((40, 512), "Còn phải nộp", font=f(26), fill=den, anchor="lm")
d.text((520, 512), "14.600.000", font=f(40), fill=(176, 36, 36), anchor="rm")
d.text((40, 548), "(Mười bốn triệu sáu trăm nghìn đồng)", font=f(17), fill=den, anchor="lm")
d.text((130, 592), "Người nộp tiền", font=f(16), fill=den, anchor="mm")
d.text((420, 592), "Thu ngân", font=f(16), fill=den, anchor="mm")
dau_moc(a, 392, 668, 58, ("BỆNH VIỆN UNG BƯỚU • ", "THU", "VIỆN PHÍ"))
d = Ve(a)
d.text((432, 690), "Hoa", font=f(46, True), fill=(34, 40, 90), anchor="mm")
o = Image.new("L", a.size, 0)
q = Ve(o)
q.rounded_rectangle((46, 626, 282, 684), 8, outline=230, width=5)
q.text((164, 655), "CHƯA THANH TOÁN", font=f(23), fill=230, anchor="mm")
o = ImageChops.multiply(o.rotate(7, center=(164 * K, 655 * K), resample=Image.BICUBIC), nhieu(a.size, 6, 120).point(lambda v: min(255, max(0, int((v - 20) * 3.2)))))
a.paste(Image.new("RGB", a.size, (190, 40, 40)), (0, 0), o)
d.text((160, 748), "hạn 31/12 !!", font=f(58, True), fill=(38, 44, 110), anchor="mm")
d.line((62, 778, 150, 772, 262, 780), fill=(38, 44, 110), width=3)
dan(cu(a, .22, (("ngang", .33), ("ngang", .665), ("doc", .5))), 1024, 0, "phieu_thu")

# Lịch truyền thuốc của mẹ
a = to(464, 640, (246, 240, 200))
d = Ve(a)
muc = (34, 42, 104)
d.text((232, 52), "Lịch truyền của mẹ", font=f(52, True), fill=muc, anchor="mm")
for i, (t, xong) in enumerate((("đợt 1   14/9", 1), ("đợt 2   12/10", 1), ("đợt 3   9/11", 1), ("đợt 4   7/12", 1), ("đợt 5   tháng 1 ?", 0))):
    y = 140 + i * 78
    d.text((50, y), t, font=f(46, True), fill=muc if xong else (180, 40, 40), anchor="lm")
    if xong:
        d.line((370, y, 388, y + 18, 424, y - 24), fill=(40, 120, 60), width=7)
d.text((232, 570), "nhớ ăn sáng nha con", font=f(42, True), fill=(180, 40, 40), anchor="mm")
for y, chu in ((606, "BS dặn: uống nhiều nước, kiêng đồ lạnh"),):
    d.text((232, y), chu, font=f(20, True), fill=muc, anchor="mm")
for x, y, g in ((40, 14, -8), (424, 14, 7)):  # băng dính
    bd = Image.new("L", a.size, 0)
    Ve(bd).rectangle((x - 40, y - 15, x + 40, y + 15), fill=110)
    a.paste(Image.new("RGB", a.size, (226, 214, 170)), (0, 0), bd.rotate(g, center=(x * K, y * K)))
dan(cu(a, .25, (("ngang", .5),)), 1584, 0, "lich_truyen")

# Bàn phím laptop
a = to(1024, 400, (34, 35, 38))
d = Ve(a)
hang = ["`1234567890-=<", ">QWERTYUIOP[]\\", "^ASDFGHJKL;'|", "~ZXCVBNM,./~", "ccc_______ccc"]
for h, ds in enumerate(hang):
    x, w0 = 14, (1024 - 28) / (14 if h < 2 else len(ds))
    for c in ds:
        if c == "_":
            x += w0
            continue
        d.rounded_rectangle((x + 4, 14 + h * 75, x + w0 - 4, 14 + h * 75 + 66), 8, fill=(17, 18, 20))
        if c.isalnum() and c.isupper() or c.isdigit():
            d.text((x + 24, 14 + h * 75 + 24), c, font=f(24), fill=(196, 198, 200), anchor="mm")
        x += w0
    if h == 4:
        d.rounded_rectangle((14 + w0 * 3 + 4, 314, 14 + w0 * 10 - 4, 380), 8, fill=(17, 18, 20))
dan(a, 0, 720)

# Báo cũ, dán chỗ tường ẩm
a = to(900, 900, (212, 203, 176))
d = Ve(a)
nau = (50, 46, 42)
d.text((30, 28), "Thứ Bảy, 19/12/2026", font=f(17), fill=nau, anchor="lm")
d.text((870, 28), "Số 51  –  Giá 8.000 đ", font=f(17), fill=nau, anchor="rm")
d.text((450, 84), "TIN TỨC CUỐI TUẦN", font=f(68), fill=nau, anchor="mm")
d.line((30, 134, 870, 134), fill=nau, width=4)
d.line((30, 141, 870, 141), fill=nau, width=1)


def cot_bao(x, y, rong, y1, tit, co_tit, bai, co=12.5):
    """Tít rồi các dòng chữ căn đều hai bên cột."""
    for dg in tit:
        d.text((x, y), dg, font=f(co_tit), fill=nau, anchor="lt")
        y += co_tit * 1.18
    y += 12
    ft, tu, dong = f(co), bai.split(), []
    while tu and y < y1:
        dong = [tu.pop(0)]
        while tu and ft.getlength(" ".join(dong + [tu[0]])) < rong * K:
            dong.append(tu.pop(0))
        cach = (rong * K - sum(ft.getlength(w_) for w_ in dong)) / max(1, len(dong) - 1) if tu else 5 * K
        px = x * K
        for w_ in dong:
            d.d.text((px, y * K), w_, font=ft, fill=(74, 68, 60), anchor="ls")
            px += ft.getlength(w_) + cach
        y += co * 1.36
    return y, " ".join(tu)


RET = ("Theo cơ quan khí tượng, một đợt không khí lạnh mạnh sẽ tràn xuống vùng núi phía Bắc từ đêm 23. Vùng cao trên một nghìn mét có thể xuống dưới 0 độ, "
       "nhiều nơi có băng giá và khả năng có mưa tuyết. Bà con được khuyên che chắn chuồng trại, dự trữ cỏ khô và củi, không để trâu bò thả rông trên núi. "
       "Các tuyến đèo dễ trơn trượt vào ban đêm và sáng sớm, người đi đường nên kiểm tra phanh, lốp, đèn sương mù và mang theo áo ấm, nước nóng. "
       "Một số điểm trường lẻ đã cho học sinh nghỉ hoặc lùi giờ vào lớp. Trạm y tế xã trực suốt đêm để kịp thời giúp người già và trẻ nhỏ. "
       "Người dân cũng được nhắc không đốt than trong phòng kín để sưởi, vì năm nào cũng có người ngộ độc khí. ")
CHO = ("Mới bốn giờ sáng, con dốc dẫn xuống chợ đã sáng ánh đèn pin. Phiên cuối năm bao giờ cũng đông: gà buộc chân nằm trong gùi, mật ong đựng chai nhựa, "
       "vải lanh xếp thành chồng cao quá đầu người bán. Bên chảo thắng cố, mấy ông già ngồi từ lúc sương chưa tan, chén rượu ngô chuyền tay không ai nói to. "
       "Chị bán chổi chít bảo năm nay bán chậm, người ta thích mua đồ nhựa dưới xuôi chở lên hơn. Vậy mà chị vẫn ngồi tới trưa, vì đi chợ đâu phải chỉ để bán. "
       "Người đi chợ mua cái kim cuộn chỉ, xem nhau năm nay già thêm bao nhiêu, rồi hẹn phiên sau. ")
VAT = ("Rau xanh tại các chợ đầu mối tăng nhẹ do trời rét, cải bắp 14 nghìn một cân, su hào 6 nghìn một củ. Thịt lợn giữ giá so với tuần trước. "
       "Tiểu thương cho biết sức mua dịp cuối năm yếu hơn mọi năm, nhiều quầy dọn hàng từ đầu giờ chiều. Riêng quýt và cam sành bán chạy vì hợp để thắp hương. "
       "Ngành công thương nói nguồn hàng Tết đã sẵn sàng, không lo thiếu. ")
KE = ("Năm nay ban quản lý chợ kê thêm hai dãy lán lợp tôn cho bà con khỏi ngồi ngoài sương. Dãy ngoài cùng dành cho hàng thổ cẩm, dãy trong bán đồ rèn: "
      "dao, cuốc, lưỡi cày và mấy cái chuông trâu bằng đồng treo lủng lẳng, gió lùa qua là kêu. Người thợ rèn già nói cả huyện giờ còn mỗi ông biết đúc chuông, "
      "con cái đi làm công ty hết. Ông không buồn, chỉ tiếc cái lò. Trưa, sương tan, đám trẻ con kéo nhau ra bãi đất sau chợ đánh quay. Một đứa được mẹ mua cho đôi dép mới "
      "thì xách tay chứ không dám đi, sợ bẩn. Quá trưa chợ vãn dần, người về bản xa phải đi trước khi trời tối. Trên dốc chỉ còn tiếng lục lạc ngựa thồ xa dần, "
      "và mùi khói bếp của mấy hàng quán đang dọn. Phiên tới là phiên cuối cùng trước Tết, nghe nói sẽ có múa khèn. ")
NHA = ("Bạn đọc hỏi: tường nhà trọ bị thấm, dán báo cũ lên có đỡ không? Trả lời: báo chỉ hút ẩm tạm thời, để lâu sẽ mốc. Nên cạo lớp vôi bong, "
       "quét chống thấm rồi mới sơn lại. Trong lúc chờ, hãy kê đồ đạc cách tường một gang tay và mở cửa cho thoáng vào buổi trưa. ")
y, _ = cot_bao(34, 156, 194, 640, ("Vùng cao", "đón rét đậm"), 27, RET)
cot_bao(34, y + 14, 194, 880, ("Mẹo nhỏ trong nhà",), 20, NHA + VAT)
_, con = cot_bao(246, 482, 194, 880, ("Chợ phiên", "cuối năm"), 27, CHO + KE)
cot_bao(458, 482, 194, 880, (), 1, con)
cot_bao(670, 156, 196, 500, ("Giá cả", "thị trường"), 27, VAT + NHA)
d.rectangle((670, 520, 866, 700), outline=nau, width=2)
for i, (chu, co) in enumerate((("NHẬN SỬA", 26), ("MÁI TÔN, CHỐNG DỘT", 15), ("Có mặt trong ngày", 15), ("Gặp anh Tám đầu hẻm", 15))):
    d.text((768, 556 + i * 34), chu, font=f(co), fill=nau, anchor="mm")
cot_bao(670, 718, 196, 880, ("Rao vặt",), 20, "Cho thuê phòng trọ gần bệnh viện, có gác, giờ giấc tự do. Mua đồng nát, giấy vụn, giá cao. Dạy kèm toán lớp 6 đến lớp 9. " + VAT)
anh_ = nhieu((400 * K, 264 * K), 40 * K, 60).filter(ImageFilter.GaussianBlur(10))  # ảnh chợ phiên trong sương, in lưới chấm
q = Ve(anh_)
for lop, m_ in ((0, 150), (1, 112), (2, 78)):
    ds = [(x_, 96 + lop * 44 + 34 * math.sin(x_ / (52 - lop * 9) + lop * 2) + 12 * math.sin(x_ / 17 + lop)) for x_ in range(0, 405, 5)]
    q.polygon([(0, 264), *ds, (400, 264)], fill=m_)
for i in range(9):  # lán chợ và người
    x_, y_ = 20 + i * 44, 206 + 9 * math.sin(i * 2)
    q.polygon([(x_ - 24, y_), (x_, y_ - 20), (x_ + 24, y_)], fill=46)
    q.rectangle((x_ - 20, y_, x_ + 20, y_ + 22), fill=60)
    for k_ in range(3):
        px, py = x_ - 20 + 17 * k_, 234 + 7 * ((i + k_) % 3)
        q.ellipse((px - 4, py - 18, px + 4, py - 9), fill=30)
        q.polygon([(px - 5, py - 9), (px + 5, py - 9), (px + 8, py + 14), (px - 8, py + 14)], fill=36)
luoi = np.indices((264 * K, 400 * K))
cham = (np.sin((luoi[0] + luoi[1]) * .9) + np.sin((luoi[0] - luoi[1]) * .9)) * 26
anh_ = np.clip(np.asarray(anh_, dtype=float) + cham, 0, 255)[..., None] / 255
a.paste(Image.fromarray((np.array(nau) * (1 - anh_) + np.array([206, 197, 172]) * anh_).astype(np.uint8)), (246 * K, 156 * K))
d.text((246, 430), "Chợ phiên cuối năm trong sương sớm.", font=f(13), fill=nau, anchor="lt")
dan(cu(a, .75, (("ngang", .5), ("doc", .5))), 0, 1120, "bao_cu")

# Lịch bloc hôm nay
a = to(500, 700, (240, 238, 230))
d = Ve(a)
d.rectangle((0, 0, 500, 110), fill=(176, 40, 36))
d.text((250, 56), "THÁNG 12  –  2026", font=f(42), fill=(244, 236, 214), anchor="mm")
d.text((250, 330), "24", font=f(300), fill=(38, 40, 48), anchor="mm")
d.text((250, 545), "THỨ NĂM", font=f(56), fill=(38, 40, 48), anchor="mm")
d.text((250, 625), "hạn bài!", font=f(60, True), fill=(38, 44, 120), anchor="mm")
for x in (150, 350):
    d.ellipse((x - 9, 6, x + 9, 24), fill=(70, 20, 18))
d.text((250, 672), "Tết Dương lịch còn 8 ngày", font=f(18), fill=(120, 120, 120), anchor="mm")
dan(cu(a, .12), 900, 1120, "lich")

# Nhãn ly mì
a = to(648, 300, (200, 44, 30))
d = Ve(a)
for x in range(-300, 700, 60):
    d.polygon((x, 300, x + 30, 300, x + 330, 0, x + 300, 0), fill=(214, 62, 36))
for x in (170, 494):
    d.ellipse((x - 120, 60, x + 120, 240), fill=(246, 206, 70))
    d.text((x, 130), "MÌ LY", font=f(64), fill=(170, 26, 22), anchor="mm")
    d.text((x, 190), "tôm chua cay", font=f(28), fill=(120, 30, 20), anchor="mm")
dan(a, 1400, 1160)

# Giấy báo tiền phòng
a = to(400, 560, (226, 232, 240))
d = Ve(a)
for y in range(90, 560, 44):
    d.line((0, y, 400, y), fill=(168, 186, 210), width=2)
for i, t in enumerate(("Phòng 6 – T12", "phòng   1.800.000", "điện      214.000", "nước       80.000", "rác          20.000", "tổng   2.114.000", "", "An đóng sớm", "giúp cô nhé")):
    d.text((24, 62 + i * 53), t, font=f(44, True), fill=(180, 36, 36) if i == 5 else (36, 40, 60), anchor="lm")
d.line((20, 352, 330, 348), fill=(180, 36, 36), width=3)
d.text((300, 536), "cô Hòa", font=f(34, True), fill=(36, 40, 60), anchor="mm")
dan(cu(a, .2, (("ngang", .5),)), 1400, 1460, "tien_phong")
atlas.save(RA / "phong_giay.png")
if "giay" in sys.argv:  # chỉ vẽ lại giấy tờ
    sys.exit()

# Gạch nền 2x2 viên: men vàng kem, hoa góc nhạt kiểu nhà trọ
S = 1024
a = Image.new("RGB", (S, S))
d = ImageDraw.Draw(a)
for i in range(2):
    for j in range(2):
        x, y, t = i * 512, j * 512, random.randint(-7, 7)
        d.rectangle((x, y, x + 512, y + 512), fill=(186 + t, 172 + t, 146 + t))
n = Image.merge("RGB", [nhieu((S, S), 5, 40)] * 3)
a = Image.blend(a, Image.composite(Image.new("RGB", (S, S), (166, 140, 108)), a, nhieu((S, S), 24, 110).filter(ImageFilter.GaussianBlur(6))), .7)
a = Image.blend(a, n, .06)
d = ImageDraw.Draw(a)
for i in range(2):
    for j in range(2):
        x, y = i * 512, j * 512
        d.polygon((x + 256, y + 60, x + 452, y + 256, x + 256, y + 452, x + 60, y + 256), outline=(140, 104, 78), width=5)
        for k in range(8):
            g = math.tau * k / 8
            px, py = x + 256 + 62 * math.cos(g), y + 256 + 62 * math.sin(g)
            d.ellipse((px - 24, py - 24, px + 24, py + 24), outline=(146, 92, 70), width=5)
        d.ellipse((x + 234, y + 234, x + 278, y + 278), fill=(146, 92, 70))
for v in (0, 512, 1019):
    d.rectangle((v - 4, 0, v + 5, S), fill=(82, 74, 64))
    d.rectangle((0, v - 4, S, v + 5), fill=(82, 74, 64))
a.save(RA / "gach_hoa.png")

# Gạch men trắng ốp bếp, 4x4 viên
a = Image.new("RGB", (512, 512), (214, 218, 214))
d = ImageDraw.Draw(a)
for i in range(4):
    for j in range(4):
        t = random.randint(-9, 6)
        d.rounded_rectangle((i * 128 + 3, j * 128 + 3, i * 128 + 124, j * 128 + 124), 5, fill=(212 + t, 217 + t, 212 + t))
o = nhieu((512, 512), 30, 90).filter(ImageFilter.GaussianBlur(8)).point(lambda v: max(0, v - 110))
a = Image.composite(Image.new("RGB", (512, 512), (150, 128, 84)), a, o)
d = ImageDraw.Draw(a)
for v in range(0, 513, 128):
    d.line((v, 0, v, 512), fill=(112, 104, 88), width=5)
    d.line((0, v, 512, v), fill=(112, 104, 88), width=5)
a.save(RA / "gach_men.png")

# Chăn hoa
a = Image.new("RGB", (S, S), (118, 34, 44))
d = ImageDraw.Draw(a)
for _ in range(46):
    x, y, r = random.randint(0, S), random.randint(0, S), random.randint(38, 84)
    m = random.choice(((206, 116, 126), (222, 178, 150), (184, 74, 92), (196, 150, 84)))
    for ox in (-S, 0, S):
        for oy in (-S, 0, S):
            for k in range(5):  # lá
                g = math.tau * k / 5 + r
                px, py = x + ox + r * 1.3 * math.cos(g), y + oy + r * 1.3 * math.sin(g)
                d.ellipse((px - r * .3, py - r * .3, px + r * .3, py + r * .3), fill=(52, 82, 62))
            for v in (1, .7, .4):
                for k in range(7):
                    g = math.tau * k / 7 + v
                    px, py = x + ox + r * .62 * v * math.cos(g), y + oy + r * .62 * v * math.sin(g)
                    q = r * .42 * v
                    d.ellipse((px - q, py - q, px + q, py + q), fill=tuple(int(c * (1.12 - .35 * v)) for c in m))
a = Image.blend(a.filter(ImageFilter.GaussianBlur(1)), Image.merge("RGB", [nhieu((S, S), 2, 70)] * 3), .1)
a.save(RA / "vai_hoa.png")

# Chiếu cói
a = Image.new("RGB", (512, 512), (188, 164, 108))
d = ImageDraw.Draw(a)
for y in range(0, 512, 6):
    t = random.randint(-16, 16)
    d.rectangle((0, y, 512, y + 4), fill=(188 + t, 164 + t, 108 + t))
    d.line((0, y + 5, 512, y + 5), fill=(128, 106, 64))
for x in (0, 256):
    for w, m in ((26, (150, 48, 44)), (8, (188, 164, 108)), (3, (60, 96, 70))):
        d.rectangle((x + 128 - w, 0, x + 128 + w, 512), fill=m)
for y in range(5, 512, 6):
    d.line((0, y, 512, y), fill=(110, 86, 56))
a.save(RA / "chieu.png")

# Vải kẻ ca rô (tủ vải, khăn tắm)
a = Image.new("RGB", (512, 512), (176, 190, 200))
for x0, w, m in ((0, 128, (86, 116, 146)), (256, 40, (176, 74, 70)), (340, 90, (86, 116, 146))):
    for doc in (0, 1):
        lop = Image.new("RGB", a.size, m)
        mk = Image.new("L", a.size, 0)
        ImageDraw.Draw(mk).rectangle((x0, 0, x0 + w, 512) if doc else (0, x0, 512, x0 + w), fill=120)
        a = Image.composite(lop, a, mk)
a.save(RA / "vai_soc.png")
