class_name BangChung
extends Node3D
## Chỗ đáng chụp. Đặt gốc sát bề mặt vật, trục +Z quay ra phía người xem.

enum KetQua { KHONG, CO_ROI, XA, CHE, MO, DUOC }

const NHOM := &"bang_chung"
const LOP_ONG_KINH: int = 4

@export var ma: StringName
## Đứng xa hơn ngần này mét thì ảnh không rõ.
@export var tam_xa: float = 2.6
## Lệch quá ngần này độ so với +Z thì không tính.
@export var nua_goc: float = 70.0
## Chỉ hiện khi nhìn qua máy ảnh.
@export var chi_qua_ong_kinh := false


func _ready() -> void:
	add_to_group(NHOM)
	if chi_qua_ong_kinh:
		for v: VisualInstance3D in find_children("*", "VisualInstance3D", true, false):
			v.layers = LOP_ONG_KINH


## khung: phần ảnh giữ lại, tính theo tỉ lệ màn hình. sai_net: độ lệch nét cho phép (1/mét).
func xet(mat: Camera3D, khung: Rect2, net: float, sai_net: float) -> KetQua:
	var cho := global_position + global_basis.z.normalized() * 0.05
	if not is_visible_in_tree() or mat.is_position_behind(cho):
		return KetQua.KHONG
	var o := mat.unproject_position(cho) / mat.get_viewport().get_visible_rect().size
	if not khung.grow(-0.04).has_point(o):
		return KetQua.KHONG
	var toi := mat.global_position - cho
	var xa := toi.length()
	if xa > tam_xa * 2.5 or rad_to_deg(global_basis.z.angle_to(toi)) > nua_goc:
		return KetQua.KHONG
	if SoTay.co(ma):
		return KetQua.CO_ROI
	if xa > tam_xa:
		return KetQua.XA
	var tia := PhysicsRayQueryParameters3D.create(mat.global_position, cho, 1)
	if not get_world_3d().direct_space_state.intersect_ray(tia).is_empty():
		return KetQua.CHE
	return KetQua.DUOC if absf(1.0 / xa - 1.0 / net) <= sai_net else KetQua.MO
