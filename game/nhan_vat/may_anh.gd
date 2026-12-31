class_name MayAnh
extends Node3D
## Máy ảnh của Hạ An: giơ lên ngắm, lấy nét, chụp có đèn flash. Đặt dưới camera của người chơi.

signal doi_giu(co: bool)
## Ngay trước khung hình được ghi, để giấu chữ hoặc dàn cảnh chỉ có trong ảnh.
signal sap_chup
## tam là null khi chạy không có hình.
signal da_chup(ket_qua: BangChung.KetQua, ma: StringName, tam: Image)
signal het_pin
## Bấm chụp trong lúc đang khoá (chưa chồng khớp ảnh).
signal bam_khi_khoa

const NET_GAN: float = 0.5
const NET_XA: float = 12.0
const CO_ANH := Vector2i(720, 480)

@export var goc_ngam: float = 44.0
@export var so_lan_moi_pin: int = 12
@export var giay_nghi: float = 0.9
## Hết pin mà không có pin dự phòng: ủ ấm ngần này giây thì chụp được thêm một tấm, để không bao giờ kẹt.
@export var giay_u_pin: float = 20.0
@export var nac_net: float = 0.12
@export var sai_net: float = 0.2
@export var tieng_chup: float = 6.0
## Máy tự lấy nét vào bằng chứng trong khung, không có thì vào thứ ở giữa. Tắt thì cuộn chuột để lấy nét.
@export var tu_net := false

var dang_giu := false
var khoa_chup := false
## Khoảng cách lấy nét (mét).
var net: float = 2.0
## Thứ ở giữa khung có đang rõ nét không, và trong khung có gì đáng chụp không.
var giua_net := false
var co_bang_chung := false
var _nghi: float = 0.0
var _dang_chup := false
var _ong_kinh := CameraAttributesPractical.new()

@onready var _nguoi: NguoiChoi = owner
@onready var _mat: Camera3D = get_parent()
@onready var _flash: SpotLight3D = $Flash


func _ready() -> void:
	_flash.visible = false
	_ong_kinh.dof_blur_amount = 0.09
	_mat.set_cull_mask_value(3, false)


## Phần ảnh giữ lại, tỉ lệ 3:2, tính theo tỉ lệ màn hình.
static func khung(man: Vector2) -> Rect2:
	var rong := minf(0.94, 0.84 * 1.5 * man.y / maxf(1.0, man.x))
	return Rect2(0.5 - rong * 0.5, 0.08, rong, 0.84)


func cap_nhat(y: YDinh, delta: float) -> void:
	_nghi = maxf(0.0, _nghi - delta)
	if SoTay.pin < _moi_tam():
		SoTay.pin = minf(_moi_tam(), SoTay.pin + _moi_tam() * delta / giay_u_pin)
	if y.giu_may != dang_giu and not _dang_chup:
		_gio(y.giu_may)
	if not dang_giu:
		return
	var tam := khung(_mat.get_viewport().get_visible_rect().size)
	if tu_net:
		_dat_net(lerpf(1.0 / net, 1.0 / _xa_can_net(tam), 1.0 - exp(-9.0 * delta)))
	elif y.lay_net != 0:
		_dat_net(1.0 / net - y.lay_net * nac_net)
		AmThanh.phat(self, "nac_net", -26.0, 0.04)
	co_bang_chung = _tim(tam)[0] >= BangChung.KetQua.MO
	giua_net = absf(1.0 / _xa_giua() - 1.0 / net) <= sai_net
	if y.chup and khoa_chup:
		bam_khi_khoa.emit()
	elif y.chup:
		_chup()


## Hạ máy tức thì, khi bị vồ hoặc về điểm lưu.
func ha_ngay() -> void:
	_flash.visible = false
	if dang_giu:
		_gio(false)
	_mat.fov = 70.0


func them_pin(so: int) -> void:
	SoTay.pin_du = mini(SoTay.PIN_DU_TOI_DA, SoTay.pin_du + so)
	_thay_pin()


func _moi_tam() -> float:
	return 1.0 / so_lan_moi_pin


func _thay_pin() -> void:
	if SoTay.pin < _moi_tam() * 0.99 and SoTay.pin_du > 0:
		SoTay.pin_du -= 1
		SoTay.pin = 1.0


func _gio(co: bool) -> void:
	dang_giu = co
	giua_net = false
	co_bang_chung = false
	_mat.set_cull_mask_value(3, co)
	_mat.attributes = _ong_kinh if co else null
	_dat_net(1.0 / net)
	AmThanh.phat(self, "giay", -24.0)
	doi_giu.emit(co)


func _dat_net(nghich: float) -> void:
	nghich = clampf(nghich, 1.0 / NET_XA, 1.0 / NET_GAN)
	net = 1.0 / nghich
	var gan := 1.0 / (nghich + sai_net * 0.7)
	_ong_kinh.dof_blur_near_enabled = true
	_ong_kinh.dof_blur_near_distance = gan
	_ong_kinh.dof_blur_near_transition = gan * 0.5
	var xa_nghich := nghich - sai_net * 0.7
	_ong_kinh.dof_blur_far_enabled = xa_nghich > 0.03
	if _ong_kinh.dof_blur_far_enabled:
		_ong_kinh.dof_blur_far_distance = 1.0 / xa_nghich
		_ong_kinh.dof_blur_far_transition = 0.6 / xa_nghich


## Khoảng cách máy nên tự lấy nét.
func _xa_can_net(khung_anh: Rect2) -> float:
	var tim := _tim(khung_anh)
	return maxf(0.1, tim[2]) if tim[0] >= BangChung.KetQua.MO else _xa_giua()


func _xa_giua() -> float:
	var tia := PhysicsRayQueryParameters3D.create(_mat.global_position, _mat.global_position - _mat.global_basis.z * NET_XA, 1)
	var cham := get_world_3d().direct_space_state.intersect_ray(tia)
	return NET_XA if cham.is_empty() else maxf(0.1, _mat.global_position.distance_to(cham["position"]))


## Bằng chứng tốt nhất trong khung: [kết quả, mã, cách máy bao nhiêu mét].
func _tim(khung_anh: Rect2) -> Array:
	var tot: Array = [BangChung.KetQua.KHONG, &"", 0.0]
	for bc: BangChung in get_tree().get_nodes_in_group(BangChung.NHOM):
		var kq := bc.xet(_mat, khung_anh, net, sai_net)
		if kq > tot[0]:
			tot = [kq, bc.ma, _mat.global_position.distance_to(bc.global_position)]
	return tot


func _chup() -> void:
	if _dang_chup or _nghi > 0.0:
		return
	_thay_pin()
	_nghi = giay_nghi
	if SoTay.pin < _moi_tam() * 0.99:
		AmThanh.phat(self, "het_pin", -14.0)
		het_pin.emit()
		return
	SoTay.pin = maxf(0.0, SoTay.pin - _moi_tam())
	var khung_anh := khung(_mat.get_viewport().get_visible_rect().size)
	if tu_net:
		_dat_net(1.0 / _xa_can_net(khung_anh))  # bấm lúc nào cũng nét
	var kq := _tim(khung_anh)
	_dang_chup = true
	sap_chup.emit()
	_flash.visible = true
	AmThanh.phat(self, "man_trap", -6.0, 0.03)
	var tam := await _ghi_hinh(khung_anh)
	if not is_inside_tree():
		return
	_flash.visible = false
	_dang_chup = false
	SoTay.giu_anh_tam(tam)
	if kq[0] == BangChung.KetQua.DUOC:
		SoTay.them(kq[1], tam)
	da_chup.emit(kq[0], kq[1], tam)
	_nguoi.bao_tieng(tieng_chup)


func _ghi_hinh(khung_anh: Rect2) -> Image:
	if DisplayServer.get_name() == "headless":
		await get_tree().process_frame
		return null
	# Khung đầu để đèn và bóng đổ kịp dựng, lấy khung thứ hai
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	if not is_inside_tree():
		return null
	var tam := _mat.get_viewport().get_texture().get_image()
	var co := Vector2(tam.get_size())
	tam = tam.get_region(Rect2i(Vector2i(khung_anh.position * co), Vector2i(khung_anh.size * co)))
	tam.resize(CO_ANH.x, CO_ANH.y, Image.INTERPOLATE_BILINEAR)
	tam.convert(Image.FORMAT_RGB8)
	return tam
