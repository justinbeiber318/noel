class_name GuongTam
extends KinhSoi
## Gương nứt trong phòng tắm: soi được thật. Nhìn vào lâu thì bóng của An nhắm mắt lại dù An không nhắm,
## rồi tự quay đầu ra sau, và trong gương có lão đứng đó. Quay lại thì không có ai. Chỉ một lần.

const CHO := Vector3(1.75, 1.55, -8.09)
const SAU_LUNG := Vector3(2.25, 0, -6.62)

## Nhìn vào gương ngần này giây thì bắt đầu.
@export var giay_nhin: float = 1.7
@export var gan: float = 1.5

var da_hu := false
var _nhin_duoc: float = 0.0

@onready var nguoi: NguoiChoi = $"../../NguoiChoi"
@onready var gd: GiaoDien = $"../../GiaoDien"
@onready var la: ChuyenLa = $"../ChuyenLa"
@onready var _tam: MeshInstance3D = $"../Guong"


func _ready() -> void:
	super()
	giua = Vector3.ZERO
	huong = Vector3.BACK
	xoay_an = PI
	goc_nhin = 0.0
	toan_cuc = true
	an_sang = 0.6
	toi_ro = 0.97
	nen_them = 3.0
	loa = 0.012
	_an.rotation.y = xoay_an
	_dung_than()
	_tam.material_override = vat_lieu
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


## Ảnh An chỉ tới ngực, gương này thấy tới bụng: kéo hàng điểm ảnh cuối xuống làm vạt áo, tối dần.
func _dung_than() -> void:
	var the := QuadMesh.new()
	the.size = Vector2(AN_RONG, 0.7)
	var vl := ShaderMaterial.new()
	vl.shader = Shader.new()
	vl.shader.code = """shader_type spatial;
render_mode unshaded, blend_mix, shadows_disabled, cull_disabled;
uniform sampler2D anh : source_color, filter_linear;
uniform float sang_to = 0.5;
void fragment() {
	vec4 c = texture(anh, vec2(mix(0.5, UV.x, 1.0 + 0.12 * UV.y), 0.985));
	ALBEDO = c.rgb * sang_to * exp(-4.5 * UV.y);
	ALPHA = c.a;
}"""
	vl.set_shader_parameter(&"anh", _anh_an[7])
	vl.set_shader_parameter(&"sang_to", an_sang * 0.95)
	var m := MeshInstance3D.new()
	m.mesh = the
	m.material_override = vl
	m.position = Vector3(0, -AN_RONG * 0.5 - 0.345, -0.002)
	m.layers = LOP
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_an.add_child(m)


func _trong_phong() -> bool:
	var p := nguoi.global_position
	return p.y < 1.5 and p.x > -0.1 and p.x < 3.8 and p.z < -6.3 and p.z > -8.2


func _physics_process(delta: float) -> void:
	var trong := _trong_phong() and not nguoi.may.thay_cu()
	if trong and not dang_soi:
		if _mat == null:
			bat(_tam, nguoi.mat)
		dang_soi = true
		_an.visible = true
		nghi(false)
		dat_ro(0.8, 0.2)
	elif not trong and dang_soi:
		dang_soi = false
		nghi(true)
	if da_hu or not trong:
		return
	var toi := CHO - nguoi.mat.global_position
	var nhin := toi.length() < gan and rad_to_deg((-nguoi.mat.global_basis.z).angle_to(toi)) < 24.0
	_nhin_duoc = _nhin_duoc + delta if nhin else 0.0
	if _nhin_duoc > giay_nhin and la.den_luot():
		_hu()


func _hu() -> void:
	da_hu = true
	la.nghi_it_nhat(25.0)
	net(&"nham", 0.35)
	await _cho(1.5)
	var den := nguoi.den_sang
	AmThanh.phat(self, "den_chap", -10.0)
	if den:
		nguoi.dat_den(false)
	await _cho(0.3)
	dat_lao(SAU_LUNG, 1.3)
	net(&"so", 0.05)
	quay_dau(38.0)
	if den:
		nguoi.dat_den(true)
	AmThanh.phat(self, "hu", -5.0)
	AmThanh.phat_tai(self, "tho_lao", SAU_LUNG + Vector3.UP * 1.6, 2.0, 2.0)
	nguoi.rung(0.5, 0.5)
	await _cho(1.1)
	if den and nguoi.den_sang:
		nguoi.dat_den(false)
	dat_lao(Vector3.INF)
	quay_dau(0.0)
	await _cho(0.35)
	if den:
		nguoi.dat_den(true)
	net(&"", 0.6)
	await _cho(0.7)
	gd.thoai("c1_65_ha")


func _cho(giay: float) -> void:
	await get_tree().create_timer(giay, false).timeout
