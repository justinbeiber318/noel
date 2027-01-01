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
signal doi_che_do(phoi: bool)
## Đang phơi đêm mà người hay máy động đậy.
signal rung_tay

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
@export_group("Hai chế độ")
## Bật thì có Chụp thường (flash, nhà bây giờ) và Phơi đêm (giữ yên, trại năm 2006), đổi bằng phím Q.
@export var hai_che_do := false
@export var giay_phoi: float = 2.0
## Một tấm phơi đêm tốn pin bằng ngần này tấm thường.
@export var pin_phoi: int = 3
## Vật gần hơn ngần này mét thì flash yếu dần.
@export var gan_flash: float = 3.2
@export var tieng_flash: float = 9.0
@export var tieng_phoi: float = 3.0
## Rê chuột quá ngần này radian mỗi khung hình là rung tay.
@export var sai_tay: float = 0.004

var dang_giu := false
var khoa_chup := false
var phoi_dem := false
## Cảnh chỉ cho một chế độ thì khoá lại.
var khoa_che_do := false
## Đã phơi được bao nhiêu phần, 0 là chưa bấm.
var phan_phoi: float = 0.0
var _dang_phoi := false
var _sang_flash: float = 0.0
var _nghi_rung: float = 0.0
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
	_sang_flash = _flash.light_energy
	_ong_kinh.dof_blur_amount = 0.09
	_mat.set_cull_mask_value(3, false)


## Phần ảnh giữ lại, tỉ lệ 3:2, tính theo tỉ lệ màn hình.
static func khung(man: Vector2) -> Rect2:
	var rong := minf(0.94, 0.84 * 1.5 * man.y / maxf(1.0, man.x))
	return Rect2(0.5 - rong * 0.5, 0.08, rong, 0.84)


func cap_nhat(y: YDinh, delta: float) -> void:
	_nghi = maxf(0.0, _nghi - delta)
	if SoTay.pin < _gia():
		SoTay.pin = minf(_gia(), SoTay.pin + _gia() * delta / giay_u_pin)
	if y.giu_may != dang_giu and not _dang_chup:
		_gio(y.giu_may)
	if y.doi_che_do and hai_che_do and not khoa_che_do and not _dang_chup:
		dat_che_do(not phoi_dem)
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
	elif y.chup and not _dang_phoi:
		_bam()
	if _dang_phoi:
		_phoi(y, delta)


func dat_che_do(phoi: bool) -> void:
	if phoi == phoi_dem:
		return
	phoi_dem = phoi
	_thoi_phoi()
	_dat_lop()
	AmThanh.phat(self, "nac_net", -12.0)
	doi_che_do.emit(phoi)


## Thứ chỉ có trong quá khứ thì phơi đêm mới thấy.
func thay_cu() -> bool:
	return dang_giu and (phoi_dem or not hai_che_do)


func _dat_lop() -> void:
	_mat.set_cull_mask_value(3, thay_cu())


func _thoi_phoi() -> void:
	_dang_phoi = false
	phan_phoi = 0.0


func _bam() -> void:
	if not (hai_che_do and phoi_dem):
		_chup()
	elif _nghi <= 0.0 and not _dang_chup and _du_pin():
		_dang_phoi = true
		AmThanh.phat(self, "man_trap", -18.0, 0.03)


## Giữ yên thì cung chạy tới, động đậy thì lùi lại chứ không hỏng hẳn.
func _phoi(y: YDinh, delta: float) -> void:
	_nghi_rung -= delta
	if y.huong.length() > 0.1 or y.nhin.length() > sai_tay:
		phan_phoi = maxf(0.0, phan_phoi - 3.0 * delta / giay_phoi)
		if _nghi_rung <= 0.0:
			_nghi_rung = 1.2
			rung_tay.emit()
		return
	var cu := int(phan_phoi * 4.0)
	phan_phoi += delta / giay_phoi
	if int(phan_phoi * 4.0) != cu:
		AmThanh.phat(self, "nac_net", -22.0)
	if phan_phoi >= 1.0:
		_thoi_phoi()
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


## Phần pin một tấm ở chế độ đang dùng.
func _gia() -> float:
	return _moi_tam() * (pin_phoi if hai_che_do and phoi_dem else 1)


func _du_pin() -> bool:
	_thay_pin()
	if SoTay.pin >= _gia() * 0.99:
		return true
	_nghi = giay_nghi
	AmThanh.phat(self, "het_pin", -14.0)
	het_pin.emit()
	return false


func _thay_pin() -> void:
	if SoTay.pin < _gia() * 0.99 and SoTay.pin_du > 0:
		SoTay.pin_du -= 1
		SoTay.pin = 1.0


func _gio(co: bool) -> void:
	dang_giu = co
	giua_net = false
	co_bang_chung = false
	_thoi_phoi()
	_dat_lop()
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
		if bc.chi_qua_ong_kinh and not thay_cu():
			continue
		var kq := bc.xet(_mat, khung_anh, net, sai_net)
		if kq > tot[0]:
			tot = [kq, bc.ma, _mat.global_position.distance_to(bc.global_position)]
	return tot


func _chup() -> void:
	if _dang_chup or _nghi > 0.0:
		return
	if not _du_pin():
		return
	_nghi = giay_nghi
	SoTay.pin = maxf(0.0, SoTay.pin - _gia())
	var khung_anh := khung(_mat.get_viewport().get_visible_rect().size)
	if tu_net:
		_dat_net(1.0 / _xa_can_net(khung_anh))  # bấm lúc nào cũng nét
	var kq := _tim(khung_anh)
	_dang_chup = true
	sap_chup.emit()
	_flash.visible = not phoi_dem
	if hai_che_do:  # vật gần thì flash nhẹ lại, đỡ cháy trắng giấy
		_flash.light_energy = _sang_flash * clampf(pow(net / gan_flash, 1.6), 0.12, 1.0)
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
	_nguoi.bao_tieng((tieng_phoi if phoi_dem else tieng_flash) if hai_che_do else tieng_chup)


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
