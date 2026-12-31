class_name VatTuongTac
extends Area3D
## Vật nhìn vào thì hiện lời nhắc, bấm (hoặc giữ) phím dùng thì báo signal.

signal da_dung(vat: VatTuongTac, nguoi: NguoiChoi)

const LOP: int = 4

@export var ma: StringName
@export var loi_nhac: String = "Xem"
## 0: bấm là được. Lớn hơn 0: phải giữ phím ngần ấy giây.
@export var giu_giay: float = 0.0


func _ready() -> void:
	collision_layer = LOP
	collision_mask = 0
	monitoring = false


func dung(nguoi: NguoiChoi) -> void:
	da_dung.emit(self, nguoi)


## Bật tắt cả hình lẫn tương tác, ví dụ khi đồ đã được nhặt.
func hien(co: bool) -> void:
	visible = co
	cho_dung(co)


func cho_dung(co: bool) -> void:
	collision_layer = LOP if co else 0
