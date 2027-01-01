class_name BanPhim
extends Node
## Đọc bàn phím và chuột thành ý định.

const PHIM: Dictionary[StringName, Array] = {
	&"tien": [KEY_W, KEY_UP], &"lui": [KEY_S, KEY_DOWN], &"trai": [KEY_A, KEY_LEFT], &"phai": [KEY_D, KEY_RIGHT],
	&"chay": [KEY_SHIFT], &"cui": [KEY_CTRL, KEY_C], &"ron_ren": [KEY_ALT], &"dung": [KEY_E], &"den": [KEY_F],
	&"so_tay": [KEY_TAB], &"net_gan": [KEY_Z], &"net_xa": [KEY_X], &"doi_che_do": [KEY_Q],
}
const CHUOT: Dictionary[StringName, MouseButton] = {&"giu_may": MOUSE_BUTTON_RIGHT, &"chup": MOUSE_BUTTON_LEFT}

var _chuot := Vector2.ZERO
var _vua_dung := false
var _vua_den := false
var _vua_chup := false
var _vua_so := false
var _vua_doi := false
var _net: int = 0


func _ready() -> void:
	for ten in PHIM:
		if InputMap.has_action(ten):
			continue
		InputMap.add_action(ten)
		for ma: Key in PHIM[ten]:
			var phim := InputEventKey.new()
			phim.physical_keycode = ma
			InputMap.action_add_event(ten, phim)
	for ten in CHUOT:
		if not InputMap.has_action(ten):
			InputMap.add_action(ten)
			var nut := InputEventMouseButton.new()
			nut.button_index = CHUOT[ten]
			InputMap.action_add_event(ten, nut)


func _unhandled_input(su_kien: InputEvent) -> void:
	if su_kien is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_chuot += (su_kien as InputEventMouseMotion).screen_relative
	elif su_kien.is_action_pressed(&"dung"):
		_vua_dung = true
	elif su_kien.is_action_pressed(&"den"):
		_vua_den = true
	elif su_kien.is_action_pressed(&"chup"):
		_vua_chup = true
	elif su_kien.is_action_pressed(&"so_tay"):
		_vua_so = true
	elif su_kien.is_action_pressed(&"doi_che_do"):
		_vua_doi = true
	elif su_kien.is_action_pressed(&"net_gan", true):
		_net -= 1
	elif su_kien.is_action_pressed(&"net_xa", true):
		_net += 1
	elif su_kien is InputEventMouseButton and su_kien.pressed:
		match (su_kien as InputEventMouseButton).button_index:
			MOUSE_BUTTON_WHEEL_UP: _net += 1
			MOUSE_BUTTON_WHEEL_DOWN: _net -= 1


func cap_nhat(y: YDinh) -> void:
	y.huong = Input.get_vector(&"trai", &"phai", &"lui", &"tien")
	y.nhin = Vector2(_chuot.x, -_chuot.y) * CaiDat.do_nhay_chuot
	y.chay = Input.is_action_pressed(&"chay")
	y.ron_ren = Input.is_action_pressed(&"ron_ren")
	y.cui = Input.is_action_pressed(&"cui")
	y.dung = _vua_dung
	y.giu_dung = Input.is_action_pressed(&"dung")
	y.bat_den = _vua_den
	y.giu_may = Input.is_action_pressed(&"giu_may")
	y.chup = _vua_chup
	y.lay_net = _net
	y.mo_so = _vua_so
	y.doi_che_do = _vua_doi
	_chuot = Vector2.ZERO
	_vua_dung = false
	_vua_den = false
	_vua_chup = false
	_vua_so = false
	_vua_doi = false
	_net = 0
