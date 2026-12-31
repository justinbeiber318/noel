class_name ChoTron
extends VatTuongTac
## Tủ trốn. Mặt trước hướng +Z, người trốn nhìn ra qua khe nan.

@export var cho_dung_trong := Vector3(0, 0.06, 0.02)
@export var cho_buoc_ra := Vector3(0, 0.05, 0.95)


func vi_tri_trong() -> Vector3:
	return to_global(cho_dung_trong)


func vi_tri_ra() -> Vector3:
	return to_global(cho_buoc_ra)


func dung(nguoi: NguoiChoi) -> void:
	nguoi.chui_vao(self)
	super(nguoi)
