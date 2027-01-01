class_name BiMat
extends Node3D
## Easter egg trong nhà ông Lâm. Không chỉ dẫn, không tính vào sổ tay, mỗi thứ một lần. Ý nghĩa thật ở 11_KICH_BAN_DEMO, mục 7.
## Ba easter egg còn lại nằm chỗ khác: ảnh của sếp (may_tinh.gd), đếm tới 24 (bo_tron_tim.gd), bóng thứ năm (man_tieu_de.gd).

signal tim_thay(ten: StringName)

const GUONG := Vector3(1.75, 1.55, -8.085)
## Vạch đo chiều cao trên vách cạnh cửa phòng trẻ em, chỉ có trong trại năm 2006.
const VACH := Vector3(-0.23, 1.14, -9.1)

## Ngồi yên trong tủ ngần này giây thì có đứa trẻ lên tiếng.
@export var giay_trong_tu: float = 60.0

var da: Dictionary[StringName, bool] = {}
var _guong := MeshInstance3D.new()
var _trong_tu: float = 0.0
var _tho := AudioStreamPlayer3D.new()

@onready var nguoi: NguoiChoi = $"../NguoiChoi"
@onready var gd: GiaoDien = $"../GiaoDien"
@onready var kich: KichBanDemo = $"../KichBan"


func _ready() -> void:
	nguoi.may.sap_chup.connect(_sap_chup)
	nguoi.may.da_chup.connect(_da_chup)
	var the := QuadMesh.new()
	the.size = Vector2(0.48, 0.68)
	_guong.mesh = the
	var vl := StandardMaterial3D.new()
	vl.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	vl.albedo_texture = load("res://models/tu_dung/anh/guong_bi_mat.jpg")
	vl.disable_fog = true
	vl.no_depth_test = true  # xà nhà cháy đổ ngang chỗ này, không để che mất
	vl.render_priority = 10
	vl.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_guong.material_override = vl
	_guong.position = GUONG
	_guong.visible = false
	add_child(_guong)
	var vach := Decal.new()
	vach.texture_albedo = load("res://models/tu_dung/anh/vach_do.png")
	vach.size = Vector3(0.5, 0.3, 0.5)
	vach.upper_fade = 0.01
	vach.lower_fade = 0.01
	vach.transform = Transform3D(Basis(Vector3.BACK, Vector3.LEFT, Vector3.DOWN), VACH)
	$"../TraiChay".add_child.call_deferred(vach)
	_tho.stream = AmThanh.lay_lap("tho_lao")
	_tho.pitch_scale = 1.75  # hơi thở nhẹ của trẻ con
	_tho.volume_db = -9.0
	_tho.unit_size = 0.8
	_tho.bus = AmThanh.KENH
	add_child(_tho)


func _nhin(diem: Vector3, xa: float, goc: float) -> bool:
	var toi := diem - nguoi.mat.global_position
	return toi.length() < xa and rad_to_deg((-nguoi.mat.global_basis.z).angle_to(toi)) < goc


## Phơi đêm vào chỗ treo gương: trong trại cháy làm gì có gương, mà tấm ảnh lại có.
func _sap_chup() -> void:
	var p := nguoi.global_position
	if nguoi.may.thay_cu() and not da.has(&"guong") and p.y < 1.0 and p.z > GUONG.z and _nhin(GUONG, 2.2, 20.0):
		_guong.visible = true


func _da_chup(_kq: BangChung.KetQua, _ma: StringName, tam: Image) -> void:
	if _guong.visible:
		_guong.visible = false
		_thay(&"guong")
		gd.khung.xem_tam.call_deferred(tam, 5.0, true)
		await _cho(1.8)
		AmThanh.phat_tai(self, "cuoi_gan", nguoi.mat.to_global(Vector3(-0.3, -0.7, 0.25)), -4.0, 1.5)
		await _cho(0.7)
		_noi("c1_80_ha")
	elif nguoi.may.thay_cu() and not da.has(&"vach") and nguoi.global_position.x < VACH.x and nguoi.global_position.y < 1.0 and _nhin(VACH, 2.4, 20.0):
		_thay(&"vach")
		await _cho(1.2)
		_noi("c1_79_ha")


func _physics_process(delta: float) -> void:
	if da.has(&"tu"):
		return
	var yen := nguoi.dang_tron() and not nguoi.khoa and kich.doan == KichBanDemo.Doan.SAN
	_trong_tu = _trong_tu + delta if yen else 0.0
	if not yen:
		_tho.stop()
	elif _trong_tu > giay_trong_tu:
		_thay(&"tu")
		_tho.stop()
		AmThanh.phat_tai(self, "vai", _tho.global_position, -4.0, 1.5)
		gd.thoai("c1_81_tre")
	elif _trong_tu > giay_trong_tu * 0.75 and not _tho.playing:
		_tho.global_position = nguoi.mat.to_global(Vector3(0.28, -0.45, 0.05))
		_tho.play()


func _thay(ten: StringName) -> void:
	da[ten] = true
	tim_thay.emit(ten)


func _noi(ma: String) -> void:
	if not gd.dang_noi() and not nguoi.khoa:
		gd.thoai(ma)


func _cho(giay: float) -> void:
	await get_tree().create_timer(giay, false).timeout
