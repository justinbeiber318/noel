class_name DangLao
extends Node
## Cử động xương Lão Khang: bước đi có chân bám đất, thở, ngoái đầu, vươn tay, bao và chuông đung đưa.
## Chỉ lo phần hình. Thân (lao_khang) cho biết tốc độ, chỗ cần nhìn và kiểu dáng.

enum Kieu { SONG, VO }

## Số đo theo tốc độ đi: [m/s, bước dài, phần thời gian chân chạm đất, hông hạ, nhấc chân, chúi người, tay phải vươn]
const NHIP: Array[Array] = [
	[0.0, 0.50, 0.70, 0.00, 0.05, 0.00, 0.00],
	[0.8, 0.50, 0.68, 0.13, 0.09, 0.20, 0.45],
	[1.45, 0.64, 0.60, 0.075, 0.10, 0.07, 0.00],
	[4.0, 1.20, 0.32, 0.12, 0.26, 0.32, 1.00],
]

@export var goc_ngoai_dau: float = 1.05
@export var toc_ngoai_dau: float = 4.0

var kieu := Kieu.SONG
## Điểm lão đang nhìn, INF là nhìn thẳng.
var nhin := Vector3.INF
var toc: float = 0.0
## Cúi gập người khi đang đứng, radian.
var cui: float = 0.0
var pha: float = 0.0

var _x: Skeleton3D
var _id: Dictionary[StringName, int] = {}
var _nghi: Dictionary[StringName, Transform3D] = {}
var _gio: float = 0.0
var _dau := Vector2.ZERO
var _vuon: float = 0.0
var _lac := Vector2.ZERO
var _lac_toc := Vector2.ZERO
var _dang: Array = [0.0, 0.5, 0.7, 0.0, 0.05, 0.0, 0.0]


func gan(hinh: Node3D) -> void:
	_x = hinh.find_children("*", "Skeleton3D", true, false)[0]
	for i in _x.get_bone_count():
		var ten := StringName(_x.get_bone_name(i))
		_id[ten] = i
		_nghi[ten] = _x.get_bone_global_rest(i)
	for luoi: MeshInstance3D in hinh.find_children("*", "MeshInstance3D", true, false):
		luoi.extra_cull_margin = 0.8


static func buoc_dai(v: float) -> float:
	return _theo_toc(v)[1]


static func _theo_toc(v: float) -> Array:
	for i in range(1, NHIP.size()):
		if v <= NHIP[i][0] or i == NHIP.size() - 1:
			var t := clampf((v - NHIP[i - 1][0]) / (NHIP[i][0] - NHIP[i - 1][0]), 0.0, 1.0)
			var ra: Array = []
			for k in NHIP[i].size():
				ra.append(lerpf(NHIP[i - 1][k], NHIP[i][k], t))
			return ra
	return NHIP[0]


## Về ngay dáng đứng yên, dùng khi vừa đặt lão sang chỗ khác.
func dat_lai() -> void:
	toc = 0.0
	_dau = Vector2.ZERO
	_vuon = 0.0
	_lac = Vector2.ZERO
	_lac_toc = Vector2.ZERO
	cap_nhat(0.0)


## Xoay một xương theo trục của người (x phải, y lên, z trước), tính từ dáng nghỉ.
func _dat(ten: StringName, xoay: Basis) -> void:
	var i := _id[ten]
	var goc := _nghi[ten].basis
	_x.set_bone_pose_rotation(i, (_x.get_bone_rest(i).basis * goc.inverse() * xoay * goc).get_rotation_quaternion())


static func _r(x: float, y: float = 0.0, z: float = 0.0) -> Basis:
	return Basis.from_euler(Vector3(x, y, z))


func _process(delta: float) -> void:
	if _x and _x.is_visible_in_tree():
		cap_nhat(delta)


func cap_nhat(delta: float) -> void:
	_gio += delta
	if kieu == Kieu.VO:
		_dang_vo(delta)
		return
	_dang = _theo_toc(toc)
	var k := clampf(toc / 0.8, 0.0, 1.0)
	var s := sin(pha)
	var tho := sin(_gio * 1.25)
	var chui: float = _dang[5] + cui
	# Hông: hạ thấp, nhún hai lần mỗi vòng, đổ sang chân trụ
	var ha := Vector3(cos(pha) * -0.022 * k, -_dang[3] - absf(s) * 0.028 * k, 0.0)
	var d_hong := _r(chui * 0.25, s * 0.09 * k, cos(pha) * 0.035 * k)
	var cha := _nghi[&"goc"].basis
	var hong := _nghi[&"hong"].origin + ha
	_x.set_bone_pose_position(_id[&"hong"], cha.inverse() * (hong - _nghi[&"goc"].origin))
	_dat(&"hong", d_hong)
	_chan("p", 0.0, k, hong, d_hong)
	_chan("t", 0.5, k, hong, d_hong)
	# Thân trên: chúi, xoay ngược hông, trĩu về phía bao tải
	var d_lung := _r(chui * 0.4 + tho * 0.010, -s * 0.07 * k, -cos(pha) * 0.05 * k)
	var d_nguc := _r(chui * 0.35 + tho * 0.014, -s * 0.06 * k, 0.0)
	_dat(&"lung", d_lung)
	_dat(&"nguc", d_nguc)
	_dat_dau(delta, d_hong * d_lung * d_nguc, k)
	_dat_tay(delta, s, k, tho)
	_dung_dua(delta, k)


## phe: "p" hoặc "t"; lech: chỗ lệch trong vòng bước. Bàn chân trụ lùi đúng tốc độ đi nên không trượt trên đất.
func _chan(phe: String, lech: float, k: float, hong: Vector3, d_hong: Basis) -> void:
	var dui := _nghi[StringName("dui_" + phe)].origin
	var cang := _nghi[StringName("cang_" + phe)].origin
	var chan := _nghi[StringName("chan_" + phe)].origin
	var phan_tru: float = _dang[2]
	var nua: float = _dang[1] * phan_tru
	var f := fposmod(pha / TAU + lech, 1.0)
	var toi: float
	var cao: float = 0.0
	var ngua: float = 0.0
	if f < phan_tru:
		toi = nua * (1.0 - 2.0 * f / phan_tru)
		ngua = 0.35 * smoothstep(0.75, 1.0, f / phan_tru) - 0.22 * smoothstep(0.18, 0.0, f / phan_tru)
	else:
		var t := (f - phan_tru) / (1.0 - phan_tru)
		toi = -nua * cos(t * PI)
		cao = sin(t * PI) * _dang[4]
		ngua = lerpf(0.35, -0.22, smoothstep(0.0, 0.9, t)) + 0.35 * sin(t * PI)
	# Nhón gót thì cổ chân nhô lên
	cao += maxf(0.0, ngua) * 0.16 * (1.0 if f < phan_tru else 0.6)
	var dich := chan + Vector3(0.0, cao, toi + (dui.z - chan.z)) * k
	var h := hong + d_hong * (dui - _nghi[&"hong"].origin)
	var l1 := Vector2(cang.y - dui.y, cang.z - dui.z).length()
	var l2 := Vector2(chan.y - cang.y, chan.z - cang.z).length()
	var v := Vector2(dich.z - h.z, h.y - dich.y)  # x: ra trước, y: xuống dưới
	var l := clampf(v.length(), 0.2, l1 + l2 - 0.0005)
	var a := atan2(v.x, v.y)
	var g1 := a + acos(clampf((l1 * l1 + l * l - l2 * l2) / (2.0 * l1 * l), -1.0, 1.0))
	var g2 := a - acos(clampf((l2 * l2 + l * l - l1 * l1) / (2.0 * l2 * l), -1.0, 1.0))
	var d1 := _r(atan2(cang.z - dui.z, dui.y - cang.y) - g1)
	var d2 := _r(atan2(chan.z - cang.z, cang.y - chan.y) - g2)
	_dat(StringName("dui_" + phe), d_hong.inverse() * d1)
	_dat(StringName("cang_" + phe), d1.inverse() * d2)
	_dat(StringName("chan_" + phe), d2.inverse() * _r(ngua * k))


func _dat_dau(delta: float, than: Basis, k: float) -> void:
	var muon := Vector2.ZERO
	if nhin != Vector3.INF:
		var toi := _x.global_transform.affine_inverse() * nhin - _nghi[&"dau"].origin - Vector3(0, 0.15, 0)
		var ngang := atan2(toi.x, toi.z)
		# Ở hẳn sau lưng thì thôi, không vặn ngược cổ
		if absf(ngang) < 2.4:
			muon = Vector2(clampf(ngang, -goc_ngoai_dau, goc_ngoai_dau), clampf(-atan2(toi.y, Vector2(toi.x, toi.z).length()), -0.45, 0.5))
	_dau = _dau.lerp(muon, 1.0 - exp(-toc_ngoai_dau * delta))
	# Giữ mặt thẳng dù người chúi, nghiêng nhẹ khi đang nhìn ai đó
	var nghieng := sin(_gio * 0.55) * 0.05 + _dau.x * 0.16
	_dat(&"dau", than.inverse() * _r(_dau.y + sin(pha * 2.0) * 0.02 * k, _dau.x, nghieng))


func _dat_tay(delta: float, s: float, k: float, tho: float) -> void:
	_vuon = move_toward(_vuon, _dang[6], delta * 2.5)
	var v := smoothstep(0.0, 1.0, _vuon)
	# Tay phải: đánh nhịp khi đi, giơ ra trước mặt khi đuổi
	_dat(&"tay_tren_p", _r(lerpf(s * 0.30 * k + tho * 0.012, -1.05 + s * 0.12, v), v * 0.18, lerpf(0.0, 0.10, v)))
	_dat(&"tay_duoi_p", _r(lerpf(-0.12 * k - maxf(0.0, -s) * 0.22 * k, -0.42 + s * 0.10, v)))
	_dat(&"ban_tay_p", _r(lerpf(0.0, -0.30, v)))
	# Tay trái giữ miệng bao, chỉ nhún nhẹ
	_dat(&"tay_tren_t", _r(tho * 0.008 + sin(pha * 2.0) * 0.015 * k))


## Bao, chuông, chóp mũ lắc trễ theo người như con lắc có cản.
func _dung_dua(delta: float, k: float) -> void:
	var day := Vector2(sin(pha * 2.0) * 0.9 + _dang[5] * 1.5, cos(pha) * 1.1) * k
	var d := minf(delta, 0.05)
	_lac_toc += ((day * 0.09 - _lac) * 60.0 - _lac_toc * 5.0) * d
	_lac += _lac_toc * d
	_dat(&"bao", _r(_lac.x * 0.7, 0.0, _lac.y * 0.8))
	_dat(&"chuong", _r(-maxf(0.0, _lac.x) * 2.2, 0.0, _lac.y * 2.4))
	_dat(&"chop_mu", _r(_lac.x * 1.6, 0.0, _lac.y * 1.8 + sin(_gio * 0.9) * 0.02))


## Đang dí sát mặt người bị bắt: thân và mặt giữ nguyên chỗ để mặt nạ ở giữa màn hình, tay phải chụp tới.
func _dang_vo(delta: float) -> void:
	_x.reset_bone_poses()
	_vuon = move_toward(_vuon, 1.0, delta * 6.0)
	var v := smoothstep(0.0, 1.0, _vuon)
	_dat(&"tay_tren_p", _r(-1.25 * v, 0.0, 0.25 * v))
	_dat(&"tay_duoi_p", _r(-0.75 * v))
	_dat(&"ban_tay_p", _r(-0.35 * v + sin(_gio * 40.0) * 0.05 * v))
	_dat(&"chop_mu", _r(sin(_gio * 17.0) * 0.12, 0.0, sin(_gio * 13.0) * 0.12))
