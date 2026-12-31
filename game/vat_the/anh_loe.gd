class_name AnhLoe
extends MeshInstance3D
## Đốm kim loại loé lên khi đèn của người chơi rọi tới, để đồ nhỏ không bị lẫn vào chỗ tối.

@export var tam_loe: float = 6.0
@export var chu_ky: float = 1.9
@export var co: float = 0.16

var _gio: float = 0.0
var _vl := ShaderMaterial.new()


func _ready() -> void:
	var o := QuadMesh.new()
	o.size = Vector2(co, co)
	mesh = o
	_vl.shader = preload("res://vat_the/anh_loe.gdshader")
	material_override = _vl
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _process(delta: float) -> void:
	_gio += delta
	var muc: float = 0.0
	for nguoi: NguoiChoi in get_tree().get_nodes_in_group(NguoiChoi.NHOM):
		if nguoi.den_sang:
			var xa := nguoi.mat.global_position.distance_to(global_position)
			muc = maxf(muc, 1.0 - smoothstep(tam_loe * 0.6, tam_loe, xa))
	_vl.set_shader_parameter(&"muc", muc * (0.12 + 0.88 * pow(maxf(0.0, sin(_gio * TAU / chu_ky)), 6.0)))
