class_name NhaGo
extends Node3D
## Kính cửa sổ phải để đèn trong nhà lọt ra ngoài, nên không đổ bóng.


func _ready() -> void:
	var kinh := find_child("kinh_cua_so", true, false) as GeometryInstance3D
	if kinh == null:
		push_warning("Nhà gỗ thiếu kinh_cua_so")
		return
	kinh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
