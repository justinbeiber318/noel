"""Vẽ ba tờ giấy của ông Lâm trong nhà (lục nhà tìm chìa, bản demo). Cần Pillow, numpy. Chạy: python cong_cu/tao_anh_lam.py"""
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, str(Path(__file__).resolve().parent))
from ve_giay import K, RA, Ve, cu, f, to  # noqa: E402

random.seed(2021)
MUC = (44, 46, 58)


def viet(anh, x, y, chu, co, mau=MUC, nghieng=.16):
    """Một dòng chữ tay, ngả sang phải, từng chữ hơi lệch dòng."""
    lop = Image.new("L", anh.size, 0)
    d, px = ImageDraw.Draw(lop), x * K
    ft = f(co, True)
    for tu in chu.split(" "):
        d.text((px, (y + random.uniform(-1.6, 1.6)) * K), tu, font=ft, fill=random.randint(205, 250), anchor="ls")
        px += ft.getlength(tu + " ") * random.uniform(.98, 1.05)
    lop = lop.transform(lop.size, Image.AFFINE, (1, nghieng, -nghieng * y * K, 0, 1, 0), Image.BICUBIC)
    anh.paste(Image.new("RGB", anh.size, mau), (0, 0), lop)


def ke(anh, y0, y1, buoc, le=0):
    d = Ve(anh)
    for y in range(y0, y1, buoc):
        d.line((0, y, anh.width // K, y), fill=(178, 192, 206), width=1)
    if le:
        d.line((le, 0, le, anh.height // K), fill=(214, 150, 146), width=2)


def luu(anh, ten, *a, **k):
    cu(anh, *a, **k).save(RA / f"giay/{ten}.jpg", quality=92)


# 1. Nhật ký xây nhà, trên bàn nước phòng khách
a = to(700, 940, (236, 231, 212))
ke(a, 96, 940, 42, 78)
viet(a, 96, 78, "Nhật ký làm nhà, 2021", 50)
y = 138
for ngay, dong in (
    ("12/3", ("Dọn nền trại cũ. Cầu thang đá với ống", "khói vẫn chắc, giữ lại cho đỡ tốn.")),
    ("2/4", ("Xong móng. Thợ không ai chịu ngủ lại,", "trả thêm cũng lắc.")),
    ("20/8", ("Nhà xong. Kê hai cái giường con ở phòng", "cuối, Tết hai cháu lên chơi có chỗ ngủ.")),
    ("3/11", ("Phòng cuối có ai đâu mà đêm nào", "cũng nghe trẻ con cười.")),
    ("9/12", ("Thay ổ khóa phòng ấy, khóa hẳn. Chìa", "để trong túi áo khoác ngoài sảnh.")),
):
    viet(a, 8, y - 4, ngay, 33, (150, 46, 40))
    for c in dong:
        viet(a, 96, y - 4, c, 37)
        y += 42
    y += 42
luu(a, "lam_nhat_ky", .5, (("doc", .03),))

# 2. Mẩu giấy trong túi áo khoác: tờ xé từ cùng cuốn sổ
a = to(620, 660, (236, 231, 212))
ke(a, 70, 660, 48)
for i, c in enumerate(("13/12. Lại mất chìa. Tìm cả ngày", "không ra. Tối xuống dọn cơm, thấy nó", "nằm chình ình giữa bàn ăn.", "", "Cạnh đấy ai bày sẵn hai cái bát.", "Nhà này có mỗi mình tôi.", "", "Từ giờ đi ngủ cũng phải giữ bên người.")):
    viet(a, 44, 114 + i * 48, c, 39)
luu(a, "lam_tui_ao", .7, (("ngang", .5), ("doc", .5)))

# 3. Tờ giấy dưới gầm giường ông Lâm
a = to(620, 700, (232, 226, 206))
ke(a, 70, 700, 48)
for i, c in enumerate(("23/12. Chúng nó lại lấy chìa đi chơi.", "Giấu đâu cũng lôi ra được.", "", "Chỉ có một chỗ chúng nó không dám", "bén mảng. Chúng nó sợ lửa.", "", "Đêm qua lại hai tiếng chuông. Có người", "lên cầu thang, bước nặng lắm. Tôi chui", "xuống gầm giường. Nó đứng ngay đấy.", "Mai tôi xuống xã hỏi cho ra nhẽ.")):
    viet(a, 36, 114 + i * 48, c, 38)
m = Image.new("L", a.size, 0)  # mấy vệt muội than, cỡ ngón tay trẻ con
d = ImageDraw.Draw(m)
for k, (x, yy) in enumerate(((462, 614), (492, 596), (522, 594), (550, 608))):
    d.ellipse([v * K for v in (x - 11, yy - 15, x + 11, yy + 15)], fill=150)
    d.ellipse([v * K for v in (x - 6, yy + 34, x + 10, yy + 60)], fill=70)
a.paste(Image.new("RGB", a.size, (40, 36, 34)), (0, 0), m.filter(ImageFilter.GaussianBlur(5 * K)))
luu(a, "lam_gam_giuong", .55, (("ngang", .5),))

# 4. Tờ giấy của Bo trong lò: bìa vở xé, chữ sáp màu xiêu vẹo của đứa trẻ sáu tuổi
a = to(640, 600, (214, 200, 170))
SAP = ((38, 62, 132), (176, 34, 28), (36, 100, 50))


def chu_sap(anh, x, y, chu, co, mau):
    lop = Image.new("L", anh.size, 0)
    px = x * K
    for k in chu:
        ft = f(co * random.uniform(.9, 1.14), True)
        o = Image.new("L", (int(co * K * 1.9),) * 2, 0)
        ImageDraw.Draw(o).text((co * K * .5, co * K * 1.3), k, font=ft, fill=235, anchor="ls", stroke_width=int(1.3 * K), stroke_fill=225)
        o = o.rotate(random.uniform(-9, 9), Image.BICUBIC)
        vt = (int(px - co * K * .5), int((y + random.uniform(-4, 4) - co * 1.3) * K))
        lop.paste(235, vt, o)
        px += ft.getlength(k) * 1.1
    hat = Image.effect_noise(anh.size, 120).filter(ImageFilter.GaussianBlur(1.1)).point(lambda v: max(60, min(255, int((v - 92) * 6))))
    from PIL import ImageChops
    anh.paste(Image.new("RGB", anh.size, mau), (0, 0), ImageChops.multiply(lop, hat))


for i, (c, m) in enumerate((("Bác Lâm giấu dễ ợt.", 0), ("Em lấy chìa rồi nhé.", 0), ("Lò tắt rồi, em hết sợ.", 0), ("Úp mặt vào lò", 1), ("đếm tới mười.", 1), ("Tìm được thì em trả.", 0), ("BO", 2))):
    chu_sap(a, 40 if i < 6 else 430, 88 + i * 76, c, 48 if i < 6 else 70, SAP[m])
luu(a, "bo_thach", .8, (("ngang", .5),))

# 5. Dấu tay tro của Bo: lấy hình bàn tay than có sẵn, đổi sang màu sáng để nhuộm trong game
t = Image.open(RA / "dau_tay.png").getchannel("A").resize((512, 512), Image.LANCZOS)
b = Image.new("RGBA", t.size, (255, 255, 255, 0))
b.putalpha(t.point(lambda v: min(255, int(v * 1.25))))
b.save(RA / "dau_tay_tro.png")
