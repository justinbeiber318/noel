class_name BanPhim
extends Node
## Đọc bàn phím và chuột thành ý định.

const PHIM: Dictionary[StringName, Array] = {
	&"tien": [KEY_W, KEY_UP], &"lui": [KEY_S, KEY_DOWN], &"trai": [KEY_A, KEY_LEFT], &"phai": [KEY_D, KEY_RIGHT],
	&"chay": [KEY_SHIFT], &"cui": [KEY_CTRL, KEY_C], &"ron_ren": [KEY_ALT], &"dung": [KEY_E], &"den": [KEY_F],
}

var _chuot := Vector2.ZERO
var _vua_dung := false
var _vua_den := false


func _ready() -> void:
	for ten in PHIM:
		if InputMap.has_action(ten):
			continue
		InputMap.add_action(ten)
		for ma: Key in PHIM[ten]:
			var phim := InputEventKey.new()
			phim.physical_keycode = ma
			InputMap.action_add_event(ten, phim)


func _unhandled_input(su_kien: InputEvent) -> void:
	if su_kien is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_chuot += (su_kien as InputEventMouseMotion).screen_relative
	elif su_kien.is_action_pressed(&"dung"):
		_vua_dung = true
	elif su_kien.is_action_pressed(&"den"):
		_vua_den = true


func cap_nhat(y: YDinh) -> void:
	y.huong = Input.get_vector(&"trai", &"phai", &"lui", &"tien")
	y.nhin = Vector2(_chuot.x, -_chuot.y) * CaiDat.do_nhay_chuot
	y.chay = Input.is_action_pressed(&"chay")
	y.ron_ren = Input.is_action_pressed(&"ron_ren")
	y.cui = Input.is_action_pressed(&"cui")
	y.dung = _vua_dung
	y.giu_dung = Input.is_action_pressed(&"dung")
	y.bat_den = _vua_den
	_chuot = Vector2.ZERO
	_vua_dung = false
	_vua_den = false
