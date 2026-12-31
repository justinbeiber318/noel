class_name TranhNa
extends Node3D
## Tranh sáp màu của Na trên tường phòng trẻ em, từng bức tự hiện ra. Ảnh do cong_cu/tao_anh_na.py vẽ.

signal xong_buc(thu: int)

## [ô trong ảnh, chỗ, góc xoay (độ), cỡ]. Bức cuối là bức to đối diện cửa.
const BUC: Array[Array] = [
	[Vector2(0, 0), Vector3(3.705, 1.62, -8.95), -90.0, 0.95], [Vector2(1, 0), Vector3(3.705, 1.55, -11.55), -90.0, 1.0],
	[Vector2(2, 0), Vector3(1.75, 1.6, -8.297), 180.0, 0.85], [Vector2(0, 1), Vector3(0.55, 1.55, -12.103), 0.0, 0.95],
	[Vector2(1, 1), Vector3(2.75, 1.6, -8.297), 180.0, 0.9], [Vector2(2, 1), Vector3(3.7, 1.45, -10.2), -90.0, 1.75],
]

@export var giay_moi_buc: float = 1.7
@export var giay_buc_cuoi: float = 5.0

var _vl: Array[ShaderMaterial] = []


func _ready() -> void:
	for b: Array in BUC:
		var vl := ShaderMaterial.new()
		vl.shader = preload("res://tro_choi/tranh_sap.gdshader")
		vl.set_shader_parameter(&"anh", preload("res://models/tu_dung/anh/tranh_na.png"))
		vl.set_shader_parameter(&"o", b[0])
		var hinh := MeshInstance3D.new()
		var mat := QuadMesh.new()
		mat.size = Vector2.ONE * b[3]
		hinh.mesh = mat
		hinh.material_override = vl
		hinh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		hinh.position = b[1]
		hinh.rotation_degrees.y = b[2]
		add_child(hinh)
		_vl.append(vl)


func dat(muc: float) -> void:
	for vl in _vl:
		vl.set_shader_parameter(&"tien", muc)


func cho_buc_cuoi() -> Vector3:
	return to_global(BUC[-1][1])


## Vẽ một bức. Trả về khi vẽ xong.
func ve(thu: int) -> void:
	var giay := giay_buc_cuoi if thu == BUC.size() - 1 else giay_moi_buc
	var t := create_tween()
	t.tween_property(_vl[thu], "shader_parameter/tien", 1.0, giay).from(0.0)
	for i in ceili(giay / 1.7):
		get_tree().create_timer(i * 1.7, false).timeout.connect(func() -> void:
			AmThanh.phat_tai(self, "sap_mau", to_global(BUC[thu][1]), 0.0, 3.0, 0.08))
	await t.finished
	xong_buc.emit(thu)
