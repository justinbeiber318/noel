class_name GuongTam
extends KinhSoi
## Gương nứt trong phòng tắm: soi được thật, thấy chính An cầm đèn (an_guong.gd). Soi bình thường mấy giây, rồi đèn nháy một phát:
## lão đang cúi sát xuống cổ An. An quay phắt lại thì không có ai. Chỉ một lần.

const CHO := Vector3(1.75, 1.55, -8.09)
## Chỗ lão đứng: lệch giữa gương, cách mắt An về phía sau.
const LECH: float = -0.215
const SAU_LUNG: float = 0.6
const TUONG_SAU: float = -6.5  # lão không đứng lẫn vào tường đối diện gương

## Nhìn mình trong gương ngần này giây rồi mới có chuyện.
@export var giay_nhin: float = 3.0
@export var gan: float = 1.2
@export var giay_hien: float = 0.3
@export var cui: float = 0.5

var da_hu := false
var an := AnGuong.new()
var _nhin_duoc: float = 0.0
var _hat := OmniLight3D.new()  # đèn pin dội từ gương lên An
var _vien := OmniLight3D.new()  # viền tóc và vai, tách An khỏi nền tối
var _doi := SpotLight3D.new()  # và lên căn phòng sau lưng

@onready var nguoi: NguoiChoi = $"../../NguoiChoi"
@onready var gd: GiaoDien = $"../../GiaoDien"
@onready var la: ChuyenLa = $"../ChuyenLa"
@onready var _tam: MeshInstance3D = $"../Guong"


func _ready() -> void:
	super()
	giua = Vector3.ZERO
	huong = Vector3.BACK
	toan_cuc = true
	toi_ro = 0.97
	nen_them = 2.0
	loa = 0.012
	_hinh.msaa_3d = Viewport.MSAA_2X
	_may.far = 7.0
	vat_lieu.set_shader_parameter(&"vua_mat", true)
	_den.omni_range = 1.3
	_tam.material_override = vat_lieu
	for d: Light3D in [$"../../DenPin", $"../../DenPin/Loang"]:  # đèn nằm ngay trong người An
		d.light_cull_mask &= ~LOP
	_hat.light_cull_mask = LOP
	_hat.light_color = Color(1.0, 0.95, 0.87)
	_hat.omni_range = 2.6
	_hat.light_energy = 0.36
	_hat.light_volumetric_fog_energy = 0.0
	add_child(_hat)
	_doi.light_color = _hat.light_color
	_doi.spot_range = 5.0
	_doi.light_energy = 0.5
	_doi.spot_angle = 50.0
	_doi.light_volumetric_fog_energy = 0.0
	add_child(_doi)
	_vien.light_cull_mask = LOP
	_vien.light_color = Color(0.72, 0.84, 1.0)
	_vien.light_energy = 0.9
	_vien.omni_range = 1.5
	_vien.light_volumetric_fog_energy = 0.0
	an.add_child(_vien)
	_vien.position = Vector3(0.3, 1.95, -0.5)
	_hat.visible = false
	_doi.visible = false
	var nut := MeshInstance3D.new()
	nut.mesh = _tam.mesh.duplicate()
	var vl := StandardMaterial3D.new()
	vl.albedo_texture = load("res://models/tu_dung/anh/hoang/guong_nut.png")
	vl.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	vl.roughness = 0.6
	vl.render_priority = 1
	nut.material_override = vl
	nut.position.z = 0.004
	_tam.add_child(nut)


func _dung_an() -> void:
	add_child(_an)  # không dùng ảnh phẳng của khung bàn thờ
	add_child(an)
	an.dung(LOP)
	an.visible = false


func _dat_goc(_do: float) -> void:
	goc_dau = an.goc_dau


func _song_mat(delta: float) -> void:
	an.theo(nguoi.mat, delta)
	var sang := nguoi.den_sang
	an.sang_den(sang)
	_hat.visible = sang
	_vien.visible = sang and not co_lao()
	_doi.visible = sang
	var truoc := nguoi.mat.global_position
	_hat.global_position = Vector3(lerpf(truoc.x, CHO.x, 0.5) + 0.22, truoc.y - 0.06, lerpf(CHO.z, truoc.z, 0.2))
	_doi.look_at_from_position(CHO + Vector3(0, 0, 0.05), CHO + (truoc - CHO) * Vector3(1, 0.6, 1) * 2.0)


## Chỉ vẽ phần nằm trong mặt gương: máy quay sau gương nhìn thẳng ra, khung hình lệch trục vừa khít mặt gương.
func _dat_may_soi() -> void:
	var mat := _mat.global_position
	var giua_guong := _tam.global_position
	var co := (_tam.mesh as QuadMesh).size
	var xa := maxf(0.15, mat.z - giua_guong.z)
	var cao := get_viewport().get_visible_rect().size.y * minf(1.0, co.y / (2.0 * xa * tan(deg_to_rad(_mat.fov * 0.5))) * 1.15)
	_hinh.size = Vector2i((Vector2(co.x / co.y, 1.0) * cao / 16.0).ceil()) * 16  # đổi theo nấc, khỏi cấp lại bộ nhớ mỗi khung hình
	_may.global_transform = Transform3D(Basis(Vector3.LEFT, Vector3.UP, Vector3.FORWARD), Vector3(mat.x, mat.y, 2.0 * giua_guong.z - mat.z))
	var ti_le := float(_hinh.size.x) / _hinh.size.y
	_may.set_frustum(co.y, Vector2(mat.x - giua_guong.x, giua_guong.y - mat.y), xa, 7.0)
	vat_lieu.set_shader_parameter(&"ngang", co.x / (co.y * ti_le))


func net(ten: StringName, giay: float, muc := 1.0) -> void:
	net_mat = ten
	an.net(ten, giay, muc)


func _trong_phong() -> bool:
	var p := nguoi.global_position
	return p.y < 1.5 and p.x > -0.1 and p.x < 3.8 and p.z < -6.3 and p.z > -8.2


func _dang_nhin() -> bool:
	var toi := CHO - nguoi.mat.global_position
	return toi.length() < gan and rad_to_deg((-nguoi.mat.global_basis.z).angle_to(toi)) < 24.0


func _physics_process(delta: float) -> void:
	var trong := _trong_phong() and not nguoi.may.thay_cu()
	if trong and not dang_soi:
		if _mat == null:
			bat(_tam, nguoi.mat)
		dang_soi = true
		an.visible = true
		nghi(false)
		dat_ro(0.8, 0.2)
	elif not trong and dang_soi:
		dang_soi = false
		an.visible = false
		_hat.visible = false
		_doi.visible = false
		nghi(true)
	if da_hu or not trong:
		return
	_nhin_duoc = _nhin_duoc + delta if _dang_nhin() and nguoi.den_sang and not nguoi.khoa else 0.0
	if _nhin_duoc > giay_nhin and la.den_luot():
		_hu()


## Chỗ đứng sau lưng An sao cho trong gương thấy ở đó: lech là mét tính từ giữa mặt gương, z là cách tường sau bao xa.
func _cho_sau(lech: float, z: float) -> Vector3:
	var m := nguoi.mat.global_position
	var d := m.z - CHO.z
	return Vector3(clampf(m.x + (CHO.x + lech - m.x) * (d + z - CHO.z) / d, 0.2, 3.5), 0, z)


func _hu() -> void:
	da_hu = true
	la.nghi_it_nhat(25.0)
	nguoi.khoa = true
	AmThanh.phat(self, "den_chap", -10.0)
	nguoi.dat_den(false)
	await _cho(0.12)
	# Nháy một phát: lão cúi sát cổ
	var mat := nguoi.mat.global_position
	var cho := _cho_sau(LECH, minf(TUONG_SAU, mat.z + SAU_LUNG))
	_lao.dang.cui = cui
	dat_lao(cho, 1.3)
	_lao.dang.nhin = mat + Vector3(0, -0.15, 0)
	_den.global_position = cho + Vector3(0.12, 1.42, -0.42)
	net(&"so", 0.05)
	nguoi.dat_den(true)
	AmThanh.phat(self, "hu", -3.0)
	AmThanh.phat_tai(self, "tho_lao", mat + Vector3(-0.15, 0, 0.35), 3.0, 2.0)
	nguoi.rung(0.6, 0.5)
	await _cho(giay_hien)
	# Chưa kịp nhìn kỹ thì đèn tắt, An đã quay phắt lại: không có ai
	nguoi.dat_den(false)
	# Luôn quay qua vai trái, chưa tới nửa vòng, để lúc quay về đi ngược lại đường cũ, không xoay trọn 360 độ
	var toi := CHO - mat
	var truoc := nguoi.rotation.y + angle_difference(nguoi.rotation.y, atan2(-toi.x, -toi.z))
	var t := nguoi.create_tween().set_parallel()
	t.tween_property(nguoi, "rotation:y", truoc + PI - 0.15, 0.25)
	t.tween_property(nguoi.dau, "rotation:x", -0.05, 0.25)
	await _cho(0.25)
	dat_lao(Vector3.INF)
	nguoi.dat_den(true)
	await _cho(1.1)
	CanhBat.quay_mat_ve(nguoi, CHO, 0.5)
	await _cho(0.5)
	nguoi.khoa = false
	await _cho(0.3)
	net(&"lo", 1.2)
	gd.thoai("c1_65_ha")


func _cho(giay: float) -> void:
	await get_tree().create_timer(giay, false).timeout
