"""Thêm hoặc sửa chữ ở cả hai file CSV. Mỗi dòng nhập: mã|tiếng Việt|tiếng Anh (xuống dòng trong chữ viết là \\n). Xong thì chạy Godot --import.
python cong_cu/them_chu.py <<< 'mã|vi|en'
"""
import csv
import io
import sys
from pathlib import Path

GOC = Path(__file__).resolve().parents[1]
TEP = [GOC / "09_CHU_VIET_ANH.csv", GOC / "game/he_thong/chu.csv"]
bang = list(csv.reader(io.StringIO(TEP[0].read_text(encoding="utf-8"))))
for dong in io.TextIOWrapper(sys.stdin.buffer, encoding="utf-8").read().splitlines():
    if not dong.strip():
        continue
    moi = dong.split("|")
    assert len(moi) == 3, f"can dung 3 phan: {moi[0]}"
    ma = [r[0] for r in bang]
    if moi[0] in ma:
        bang[ma.index(moi[0])] = moi
    else:
        nhom = moi[0].split("_")[0]
        cuoi = max([i for i, m in enumerate(ma) if m.split("_")[0] == nhom], default=len(ma) - 1)
        bang.insert(cuoi + 1, moi)
ra = io.StringIO()
csv.writer(ra, lineterminator="\n").writerows(bang)
for t in TEP:
    t.write_bytes(ra.getvalue().encode("utf-8"))
print(len(bang) - 1, "dong")
