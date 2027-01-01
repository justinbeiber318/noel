class_name KinhSoi
extends Node3D
## Mặt kính khung ảnh bố soi được thật: một máy quay đối xứng qua mặt kính, nhìn lại căn phòng.
## Bóng Hạ An và kẻ đội mũ đỏ là mô hình chỉ máy quay này thấy, nên quay lại thì không có ai.

const LOP := 1 << 19
## Giữa mặt kính và hướng kính, theo toạ độ của khung (blender/dung_ban_tho.py).
const GIUA := Vector3(0.0776, 0.254, 0.0)
const HUONG := Vector3(0.9945, 0.1048, 0.0)

@export var ro: float = 0.13  # độ rõ thường ngày
@export var ro_bong: float = 0.75  # độ rõ lúc dựng khung lên, phòng đang tối

var vat_lieu := ShaderMaterial.new()
var dang_soi := false
var _soi: float = 0.0
var _nen_goc: float = 1.0
var _toi: float = 0.12
var _khung: Node3D
var _mat: Camera3D
var _may := Camera3D.new()
var _hinh := SubViewport.new()
var _an := Node3D.new()
var _lao: LaoKhang
var _den := OmniLight3D.new()


func _ready() -> void:
	vat_lieu.shader = preload("res://vat_lieu/kinh_anh.gdshader")
	_hinh.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_hinh.positional_shadow_atlas_size = 1024
	add_child(_hinh)
	_hinh.add_child(_may)
	_dung_an()
	_lao = (preload("res://nhan_vat/lao_khang_song.tscn") as PackedScene).instantiate()
	add_child(_lao)
	_lao.process_mode = Node.PROCESS_MODE_DISABLED
	_lao.collision_layer = 0
	_lao.visible = false
	_den.light_cull_mask = LOP
	_den.light_color = Color(1.0, 0.62, 0.42)
	_den.omni_range = 3.5
	_den.light_volumetric_fog_energy = 0.0
	_den.light_energy = 0.0
	add_child(_den)


## Chỉ máy quay trong kính thấy, không đổ bóng ra phòng thật.
func _rieng(goc: Node) -> void:
	for m: GeometryInstance3D in goc.find_children("*", "GeometryInstance3D", true, false):
		m.layers = LOP
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Đầu, tóc, vai Hạ An: trong kính chỉ là một bóng tối.
func _dung_an() -> void:
	add_child(_an)
	_an.visible = false
	var da := StandardMaterial3D.new()
	da.albedo_color = Color(0.20, 0.13, 0.10)
	var toc := StandardMaterial3D.new()
	toc.albedo_color = Color(0.012, 0.010, 0.010)
	toc.roughness = 0.55
	var ao := StandardMaterial3D.new()
	ao.albedo_color = Color(0.045, 0.05, 0.06)
	# vị trí, cỡ, vật liệu; mặt nhìn về -x
	for x: Array in [[Vector3(-0.005, -0.03, 0), Vector3(0.17, 0.225, 0.145), da], [Vector3(0.02, 0.015, 0), Vector3(0.20, 0.20, 0.172), toc], [Vector3(0.035, -0.12, 0), Vector3(0.12, 0.36, 0.19), toc],
			[Vector3(0.01, -0.17, 0), Vector3(0.095, 0.17, 0.10), da], [Vector3(0.02, -0.37, 0), Vector3(0.22, 0.32, 0.42), ao], [Vector3(0.02, -0.62, 0), Vector3(0.24, 0.75, 0.37), ao]]:
		var m := MeshInstance3D.new()
		var cau := SphereMesh.new()
		cau.radius = 0.5
		cau.height = 1.0
		m.mesh = cau
		m.position = x[0]
		m.scale = x[1]
		m.material_override = x[2]
		_an.add_child(m)
	_rieng(_an)


func bat(khung: Node3D, mat: Camera3D) -> void:
	_khung = khung
	_mat = mat
	_mat.cull_mask &= ~LOP
	_rieng(_lao)  # gan_vat_lieu đặt lại lớp hiển thị lúc nạp, nên làm ở đây
	var troi: Environment = get_world_3d().environment.duplicate()
	troi.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	for co: StringName in [&"glow_enabled", &"ssao_enabled", &"ssil_enabled", &"ssr_enabled", &"sdfgi_enabled", &"volumetric_fog_enabled", &"adjustment_enabled"]:
		troi.set(co, false)
	_may.environment = troi
	_nen_goc = maxf(0.01, troi.ambient_light_energy)
	vat_lieu.set_shader_parameter(&"guong", _hinh.get_texture())
	_an.visible = true
	dang_soi = true
	nghi(false)
	dat_ro(ro, 0.5)


func tat() -> void:
	await dat_ro(0.0, 0.6)
	dang_soi = false
	_an.visible = false
	_hinh.render_target_update_mode = SubViewport.UPDATE_DISABLED


## Đang không thấy kính thì khỏi vẽ.
func nghi(co: bool) -> void:
	_hinh.render_target_update_mode = SubViewport.UPDATE_ALWAYS if dang_soi and not co else SubViewport.UPDATE_DISABLED


func dat_ro(muc: float, giay: float) -> void:
	var toi := 0.5 if muc > ro else 0.12
	var tu := Vector2(_soi, _toi)
	var t := create_tween()
	t.tween_method(func(k: Vector2) -> void:
		_soi = k.x
		_toi = k.y
		vat_lieu.set_shader_parameter(&"soi", _soi)
		vat_lieu.set_shader_parameter(&"toi", _toi), tu, Vector2(muc, toi), giay)
	await t.finished


## Cho kẻ mũ đỏ đứng ở đây, mặt quay về phía bàn thờ. INF: biến mất.
func dat_lao(cho: Vector3, sang := 1.0) -> void:
	_lao.visible = cho != Vector3.INF
	_den.light_energy = sang if _lao.visible else 0.0
	if not _lao.visible:
		return
	var nhin := _mat.global_position
	_lao.global_position = cho
	_lao.look_at(Vector3(nhin.x, cho.y, nhin.z), Vector3.UP, true)
	_den.global_position = nhin.lerp(cho, 0.35 if cho.distance_to(nhin) > 2.0 else 0.0) * Vector3(1, 0, 1) + Vector3(0.05, 1.45, 0.22)  # hắt từ dưới lên, trước mặt hắn
	_lao.dang.nhin = nhin
	for _i in 60:
		_lao.dang.cap_nhat(1.0 / 60.0)


func co_lao() -> bool:
	return _lao.visible


func _process(_delta: float) -> void:
	if not dang_soi:
		return
	_may.environment.ambient_light_energy = get_world_3d().environment.ambient_light_energy  # phòng tối thì trong kính cũng tối
	vat_lieu.set_shader_parameter(&"loa", 0.05 * clampf(_may.environment.ambient_light_energy / _nen_goc, 0.12, 1.0))
	_hinh.size = Vector2i(get_viewport().get_visible_rect().size * 0.6)
	_an.global_position = _mat.global_position + Vector3(0.02, 0, 0)
	var n := (_khung.global_basis * HUONG).normalized()
	var p := _khung.global_transform * GIUA
	var g := _mat.global_transform
	var cho := g.origin - 2.0 * n * n.dot(g.origin - p)
	var y := g.basis.y - 2.0 * n * n.dot(g.basis.y)
	var z := g.basis.z - 2.0 * n * n.dot(g.basis.z)
	_may.global_transform = Transform3D(Basis(y.cross(z), y, z), cho)
	_may.fov = _mat.fov
	_may.near = clampf((p - cho).dot(-z), 0.05, 3.0)  # bỏ qua bức tường sau khung
