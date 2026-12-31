class_name MoDauDemo
extends RefCounted
## Đoạn mở đầu của bản demo: tin nhắn của sếp và mẹ, rồi xe chết máy trước cổng. Lời theo 07_KICH_BAN, cảnh 1, 2, 5.

const ANH_TRAI := "res://models/tu_dung/anh/trai_cu.jpg"

const SEP: Array = [
	["toi", "sep_01"], ["toi", "sep_02"], ["toi", "sep_03"], ["toi", "sep_04"], ["toi", "sep_05"],
	["chon", "chon_01a", "chon_01b", "chon_01c"],
	["neu", {"chon_01a": "sep_06a", "chon_01b": "sep_06"}],
	["toi", "sep_07"], ["anh", ANH_TRAI, "dt_anh"], ["toi", "sep_08"], ["toi", "sep_09"], ["toi", "sep_10"], ["toi", "sep_11"], ["toi", "sep_12"],
	["chon", "chon_02"],
	["ngap", 1.6], ["dung", 1.3], ["toi", "sep_13"],
]
const ME: Array = [["thoai", ["c0_01_me", "c0_02_me", "c0_03_me", "c0_04_me"]]]


static func chay(gd: GiaoDien) -> void:
	await gd.dong_chu("dt_sang", 1.8)
	await gd.dien_thoai.chay("sep_ten", "11:07", SEP)
	await gd.dien_thoai.chay("dt_me", "11:12", ME)
	await gd.thoai("c0_05_ha")
	await gd.dong_chu("dt_dem", 2.4)
