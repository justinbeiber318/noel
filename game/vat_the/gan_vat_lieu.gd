class_name GanVatLieu
extends Node3D
## Thay vật liệu trong GLB bằng vật liệu của game, khớp theo tên đặt trong Blender.

const THU_MUC := "res://vat_lieu/%s.tres"

## Tự lấy res://vat_lieu/<tên>.tres khi bảng dưới không có.
@export var tu_tim: bool = false
## Tên vật liệu trong Blender -> vật liệu dùng trong game.
@export var bang_vat_lieu: Dictionary[String, Material] = {}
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
				luoi.set_surface_override_material(i, bang_vat_lieu[goc.resource_name])
			elif tu_tim and ResourceLoader.exists(THU_MUC % goc.resource_name):
				luoi.set_surface_override_material(i, load(THU_MUC % goc.resource_name) as Material)
			else:
				push_warning("Chưa có vật liệu cho '%s' (%s)" % [goc.resource_name, luoi.name])
