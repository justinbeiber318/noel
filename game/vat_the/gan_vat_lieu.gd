class_name GanVatLieu
extends Node3D
## Thay vật liệu trong GLB bằng vật liệu của game, khớp theo tên đặt trong Blender.

const THU_MUC := "res://vat_lieu/%s.tres"
## Đồ sắt và đồ tráng men: gỉ loang. Còn lại chỉ mốc và bụi.
const GI: Array[String] = ["sat", "dong", "metal", "stove", "pot", "jug", "bed_frame", "lamp", "clock", "radio", "cabinet"]
## Ảnh trong khung tải về là phong cảnh nước ngoài: thay bằng ảnh gia đình bị cào mất mặt (cong_cu/tao_hoang_phe.py).
const ANH_CU: Dictionary[String, String] = {
	"ph_hanging_picture_frame_01_artwork": "anh_1", "ph_hanging_picture_frame_02_artwork": "anh_2",
	"ph_hanging_picture_frame_03_artwork": "anh_3", "ph_standing_picture_frame_01_artwork": "anh_4",
}

const GI_MAU := preload("res://models/tai_ve/poly_haven/textures/rust_coarse_01/rust_coarse_01_diff_2k.jpg")
const GI_NOI := preload("res://models/tai_ve/poly_haven/textures/rust_coarse_01/rust_coarse_01_nor_gl_2k.jpg")
const MAT_NA := preload("res://models/tu_dung/anh/hoang/mat_na.png")

static var _da_cu: Dictionary[String, ShaderMaterial] = {}

## Tự lấy res://vat_lieu/<tên>.tres khi bảng dưới không có.
@export var tu_tim: bool = false
## Tên vật liệu trong Blender -> vật liệu dùng trong game.
@export var bang_vat_lieu: Dictionary[String, Material] = {}
## Đồ trong nhà bỏ hoang: vật liệu thường được đổi sang hoang.gdshader (bụi, mốc, gỉ, vệt nước). Kính và đồ phát sáng giữ nguyên.
@export var hoang: bool = false
## Chỉ làm cũ các vật liệu có tên này, khi hoang đang tắt (ví dụ sắt ở cổng).
@export var hoang_ten: PackedStringArray = []
## Các mesh không đổ bóng, ví dụ kính để đèn trong nhà lọt ra.
@export var khong_do_bong: PackedStringArray = []
## Lớp hiển thị, để đèn bỏ qua chính vỏ đèn bằng light_cull_mask.
@export_flags_3d_render var lop_hien_thi: int = 1


func _ready() -> void:
	for luoi: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		luoi.layers = lop_hien_thi
		if luoi.name in khong_do_bong:
			luoi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if bang_vat_lieu.is_empty() and not tu_tim:
			continue
		for i in luoi.mesh.get_surface_count():
			var goc := luoi.mesh.surface_get_material(i)
			if goc == null:
				continue
			if bang_vat_lieu.has(goc.resource_name):
				luoi.set_surface_override_material(i, _cu_di(bang_vat_lieu[goc.resource_name], goc.resource_name))
			elif tu_tim and ResourceLoader.exists(THU_MUC % goc.resource_name):
				luoi.set_surface_override_material(i, _cu_di(load(THU_MUC % goc.resource_name) as Material, goc.resource_name))
			else:
				push_warning("Chưa có vật liệu cho '%s' (%s)" % [goc.resource_name, luoi.name])


func _cu_di(vl: Material, ten: String) -> Material:
	return lam_cu(vl, ten) if hoang or ten in hoang_ten else vl


## Bản cũ nát của một vật liệu, dùng chung giữa các đồ. Kính, lá, đồ phát sáng và shader riêng thì trả lại nguyên.
static func lam_cu(vl: Material, ten: String) -> Material:
	if _da_cu.has(ten):
		return _da_cu[ten]
	var go := vl as ShaderMaterial
	if go != null and go.shader == preload("res://vat_lieu/phu_tuyet.gdshader"):  # gỗ ván: cùng ảnh, đổi tuyết lấy bụi
		var g := ShaderMaterial.new()
		g.shader = preload("res://vat_lieu/hoang.gdshader")
		_anh_gi(g)
		for ts: StringName in [&"anh_mau", &"anh_phap_tuyen", &"anh_arm", &"nhieu", &"do_noi"]:
			g.set_shader_parameter(ts, go.get_shader_parameter(ts))
		g.set_shader_parameter(&"mau_dinh", 1.0)
		g.set_shader_parameter(&"bac", 0.3)
		_da_cu[ten] = g
		return g
	var c := vl as StandardMaterial3D
	if c == null or c.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or c.emission_enabled:
		return vl
	var s := ShaderMaterial.new()
	s.shader = preload("res://vat_lieu/hoang.gdshader")
	_anh_gi(s)
	s.set_shader_parameter(&"nhieu", preload("res://vat_lieu/nhieu.tres"))
	s.set_shader_parameter(&"mau_goc", c.albedo_color)
	s.set_shader_parameter(&"mau_dinh", 1.0 if c.vertex_color_use_as_albedo else 0.0)
	s.set_shader_parameter(&"nham", c.roughness)
	s.set_shader_parameter(&"kim_loai", c.metallic)
	s.set_shader_parameter(&"do_noi", c.normal_scale)
	for cap: Array in [[&"anh_mau", c.albedo_texture], [&"anh_phap_tuyen", c.normal_texture], [&"anh_arm", c.roughness_texture]]:
		if cap[1] != null:
			s.set_shader_parameter(cap[0], cap[1])
	s.set_shader_parameter(&"gi", 1.0 if GI.any(func(x: String) -> bool: return x in ten) else (0.3 if "gom" in ten else 0.0))  # men sứ chỉ ố vài mảng
	s.set_shader_parameter(&"rach", 1.0 if "rem" in ten else 0.0)
	if ANH_CU.has(ten):
		s.set_shader_parameter(&"anh_mau", load("res://models/tu_dung/anh/hoang/%s.jpg" % ANH_CU[ten]))
	_da_cu[ten] = s
	return s


static func _anh_gi(s: ShaderMaterial) -> void:
	s.set_shader_parameter(&"gi_mau", GI_MAU)
	s.set_shader_parameter(&"gi_phap_tuyen", GI_NOI)
	s.set_shader_parameter(&"mat_na", MAT_NA)
