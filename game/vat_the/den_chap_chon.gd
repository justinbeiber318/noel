class_name DenChapChon
extends Light3D
## Ánh lửa dao động nhẹ và chậm. Cố ý không chớp tắt, để an toàn cho người nhạy sáng.

@export_range(0.0, 0.5) var bien_do: float = 0.12
@export var toc_do: float = 1.6

var _thoi_gian: float = 0.0
var _nhieu := FastNoiseLite.new()

@onready var _nang_luong_goc: float = light_energy


func _ready() -> void:
	_nhieu.seed = hash(name)
	_nhieu.frequency = 1.0


func _process(delta: float) -> void:
	_thoi_gian += delta * toc_do
	light_energy = _nang_luong_goc * (1.0 + bien_do * _nhieu.get_noise_1d(_thoi_gian))
