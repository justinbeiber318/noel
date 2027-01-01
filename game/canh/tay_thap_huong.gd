class_name TayThapHuong
extends Node3D
## Hai bàn tay Hạ An ở bàn thờ: tay trái cầm ba nén hương, tay phải bật lửa; vẩy tắt ngọn, chắp tay vái, cắm vào bát (blender/dung_tay_an.py).
## Gắn vào máy quay. _bo là bó hương, gốc ở chỗ chạm mặt tro; tay trái bám theo nó.

const CAM := 0.036  # tay cầm cách mặt tro bao nhiêu
const NGON := Vector3(0.0, 0.037, -0.006)  # miệng lửa trên bật lửa
## Tư thế bó hương trong khung máy quay: vị trí và góc (độ).
const DUOI := [Vector3(-0.16, -0.42, -0.36), Vector3(-10, -10, -30)]
const CHO_LUA := [Vector3(-0.128, -0.158, -0.40), Vector3(-14, -16, -40)]
const SAP_VAY := [Vector3(-0.06, -0.165, -0.38), Vector3(-10, -8, -14)]
const VAI_THAP := [Vector3(0.0, -0.135, -0.37), Vector3(-24, 0, 0)]
const VAI_CAO := [Vector3(0.0, -0.085, -0.34), Vector3(-14, 0, 0)]

var _bo := Node3D.new()
var _tay: Node3D  # tay trái
var _lua: Node3D  # tay phải
var _chap: Node3D
var _dui: Array[Node3D] = []  # hai nắm tay dụi mắt, trái rồi phải
var _mo: MeshInstance3D
var _bam: MeshInstance3D
var _nen: Array[Node3D] = []
var _nen_goc: Array[Transform3D] = []
var _bat: Node3D  # cha của các nén khi đã cắm


func _ready() -> void:
	add_child(_bo)
	var hinh := (load("res://models/tu_dung/tay_an.glb") as PackedScene).instantiate()
	_tay = Node3D.new()
	_lua = Node3D.new()
	_chap = Node3D.new()
	_bo.add_child(_tay)
	_bo.add_child(_chap)
	add_child(_lua)
	for i in 2:
		_dui.append(Node3D.new())
		_dui[i].visible = false
		add_child(_dui[i])
	for x: Array in [["tay_huong", _tay], ["tay_lua", _lua], ["bat_lua", _lua], ["tay_chap_trai", _chap], ["tay_chap_phai", _chap], ["tay_dui_trai", _dui[0]], ["tay_dui_phai", _dui[1]]]:
		var n := hinh.find_child(x[0], true, false) as Node3D
		n.owner = null
		n.get_parent().remove_child(n)
		(x[1] as Node3D).add_child(n)
	hinh.free()
	for m: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF  # ở ngay trước đèn, bóng đổ trùm cả bàn thờ
		for i in m.mesh.get_surface_count():
			m.set_surface_override_material(i, load("res://vat_lieu/%s.tres" % m.mesh.surface_get_material(i).resource_name) as Material)
		if m.mesh is ArrayMesh and (m.mesh as ArrayMesh).get_blend_shape_count() > 0:
			m.set_blend_shape_value(0, 0.0)
	_mo = _tay.get_node(^"tay_huong")
	_bam = _lua.get_node(^"tay_lua")
	_tay.position.y = CAM
	_chap.position.y = -0.012
	visible = false


func _cho(giay: float) -> void:
	await get_tree().create_timer(giay, false).timeout


static func _tu_the(t: Array) -> Transform3D:
	return Transform3D(Basis.from_euler((t[1] as Vector3) * (PI / 180.0)), t[0])


## Đưa một node từ tư thế này sang tư thế khác, có đà.
func _dua(n: Node3D, toi: Transform3D, giay: float, kieu := Tween.TRANS_SINE, em := Tween.EASE_IN_OUT) -> Tween:
	var tu := n.transform
	var t := create_tween().set_trans(kieu).set_ease(em)
	t.tween_method(func(k: float) -> void: n.transform = tu.interpolate_with(toi, k), 0.0, 1.0, giay)
	return t


## Chỗ đặt bật lửa để ngọn lửa liếm đúng vào một điểm (toạ độ thế giới).
func _cho_bat_lua(dinh: Vector3, nghieng: Vector3) -> Transform3D:
	var b := Basis.from_euler(nghieng * (PI / 180.0))
	return Transform3D(b, to_local(dinh) - b * (NGON + Vector3(0, 0.013, 0)))


## Hai tay đưa lên, bó hương nằm trong tay trái.
func lay_huong(nen: Array[Node3D]) -> void:
	_nen = nen
	_bat = nen[0].get_parent()
	visible = true
	_chap.visible = false
	_tay.visible = true
	_tay.transform = Transform3D(Basis.IDENTITY, Vector3(0, CAM, 0))
	_mo.set_blend_shape_value(0, 0.0)
	_bo.transform = _tu_the(DUOI)
	for i in 3:
		_nen_goc.append(nen[i].transform)
		nen[i].reparent(_bo, false)
		nen[i].transform = Transform3D(Basis.from_euler(Vector3(0.012 * (i - 1), 0, -0.028 * (i - 1))), Vector3(0.0034 * (i - 1), 0, 0.0018 * absf(i - 1)))
		nen[i].visible = true
	_lua.transform = Transform3D(Basis.from_euler(Vector3(0, 0.5, -0.5)), Vector3(0.20, -0.36, -0.36))
	_dua(_bo, _tu_the(CHO_LUA), 1.0, Tween.TRANS_CUBIC, Tween.EASE_OUT)
	await _cho(0.35)
	await sap_cham(0.75)


## Bật lửa kề sẵn dưới đầu hương.
func sap_cham(giay: float) -> void:
	visible = true
	_lua.visible = true
	await _dua(_lua, _dich_lua(0), giay, Tween.TRANS_CUBIC, Tween.EASE_OUT).finished


func _dich_lua(i: int) -> Transform3D:
	var dinh := _nen[i].global_transform * Vector3(0, ThapHuong.CAO, 0)
	if _nen[i].get_parent() == _bo:
		return _cho_bat_lua(dinh + global_basis * Vector3(0.002, -0.006, 0.002), Vector3(0, 14, -6))
	return _cho_bat_lua(dinh + global_basis * Vector3(0.006, -0.004, 0.012), Vector3(16, 8, -16))


## Với lấy bật lửa châm lại hương đã cắm.
func cham_lai() -> void:
	visible = true
	_tay.visible = false
	_chap.visible = false
	_lua.transform = Transform3D(Basis.from_euler(Vector3(0, 0.4, -0.4)), Vector3(0.22, -0.38, -0.34))
	await sap_cham(0.95)


## Đang giữ phím: ngón cái bấm xuống, bật lửa lướt qua từng đầu hương. Trả về chỗ miệng lửa.
func giu_lua(ti_le: float) -> Vector3:
	var d := get_process_delta_time()
	_bam.set_blend_shape_value(0, move_toward(_bam.get_blend_shape_value(0), 1.0 if ti_le > 0.0 else 0.0, d * 12.0))
	var dich := _dich_lua(clampi(int(ti_le * 3.0), 0, 2))
	dich.origin += Vector3(sin(Time.get_ticks_msec() * 0.011), sin(Time.get_ticks_msec() * 0.0073 + 1.0), 0) * 0.0006  # tay không bao giờ yên hẳn
	_lua.transform = _lua.transform.interpolate_with(dich, 1.0 - exp(-7.0 * d))
	return _lua.global_transform * NGON


func cat_bat_lua(giay := 0.6) -> void:
	_bam.set_blend_shape_value(0, 0.0)
	var t := _dua(_lua, Transform3D(Basis.from_euler(Vector3(-0.3, 0.5, -0.7)), Vector3(0.24, -0.42, -0.34)), giay, Tween.TRANS_CUBIC, Tween.EASE_IN)
	t.tween_callback(func() -> void: _lua.visible = false)


## Vẩy bó hương cho tắt ngọn. tat: gọi lúc vẩy mạnh nhất.
func vay(tat: Callable) -> void:
	await _dua(_bo, _tu_the(SAP_VAY), 0.45).finished
	var goc := _bo.transform
	var luc := 0.0
	var da := false
	while luc < 0.72:
		await get_tree().process_frame
		luc += get_process_delta_time()
		var k := sin(minf(1.0, luc / 0.72) * PI)
		var g := sin(luc * 27.0) * k
		_bo.transform = goc * Transform3D(Basis.from_euler(Vector3(0.05 * g, 0.0, 0.34 * g)), Vector3(0.0, 0.004 * g, 0))
		if luc > 0.26 and not da:
			da = true
			tat.call()
	_bo.transform = goc


## Chắp tay vái ba cái. cui: gọi mỗi lần cúi, nhận số giây.
func vai(cui: Callable) -> void:
	await _dua(_bo, Transform3D(Basis.from_euler(Vector3(-0.3, 0, -0.1)), Vector3(-0.03, -0.40, -0.34)), 0.42, Tween.TRANS_SINE, Tween.EASE_IN).finished
	_tay.visible = false
	_chap.visible = true
	await _dua(_bo, _tu_the(VAI_THAP), 0.65, Tween.TRANS_CUBIC, Tween.EASE_OUT).finished
	await _cho(0.25)
	for lan in 3:
		cui.call(1.0)
		await _dua(_bo, _tu_the(VAI_CAO), 0.48).finished
		await _dua(_bo, _tu_the(VAI_THAP), 0.52).finished
	await _cho(0.15)
	await _dua(_bo, Transform3D(Basis.from_euler(Vector3(-0.3, 0, 0)), Vector3(0.0, -0.42, -0.34)), 0.42, Tween.TRANS_SINE, Tween.EASE_IN).finished
	_chap.visible = false
	_tay.visible = true


## Cắm bó hương xuống bát rồi rút tay về.
func cam() -> void:
	var giua := _bat.global_transform * _nen_goc[1].origin
	var thang := Transform3D(global_basis.inverse() * Basis.IDENTITY.rotated(Vector3.UP, global_rotation.y), to_local(giua))
	_tay.transform = Transform3D(Basis.IDENTITY, Vector3(0, CAM, 0))
	_bo.transform = Transform3D(Basis.from_euler(Vector3(-0.3, 0, -0.2)), Vector3(-0.10, -0.42, -0.40))
	# Tay trượt lên cao và chúc xuống để không chạm vành bát
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(_tay, "transform", Transform3D(Basis.from_euler(Vector3(0.12, -0.2, 0)), Vector3(0, 0.088, 0)), 0.9)
	await _dua(_bo, thang.translated(Vector3(0, 0.055, 0.0)), 0.95, Tween.TRANS_CUBIC, Tween.EASE_OUT).finished
	await _dua(_bo, thang, 0.4).finished
	for i in 3:
		_nen[i].reparent(_bat, true)
		create_tween().set_trans(Tween.TRANS_SINE).tween_property(_nen[i], "transform", _nen_goc[i], 0.45)
	create_tween().tween_method(func(k: float) -> void: _mo.set_blend_shape_value(0, k), 0.0, 1.0, 0.3)
	await _cho(0.28)
	var t := _dua(_bo, Transform3D(Basis.from_euler(Vector3(0.1, 0.1, 0.1)), Vector3(-0.22, -0.46, -0.36)), 0.8, Tween.TRANS_SINE, Tween.EASE_IN)
	await t.finished
	visible = false
	_nen_goc.clear()


## Chỗ nắm tay dụi mắt. phe: -1 tay trái, 1 tay phải. gan: 0 còn dưới khung hình, 1 áp vào mắt. xoay: vòng dụi (radian).
func _cho_dui(phe: float, gan: float, xoay: float) -> Transform3D:
	var cho := Vector3(0.10 * phe, -0.26, -0.27).lerp(Vector3(0.040 * phe, 0.004, -0.13), gan)
	cho += Vector3(cos(xoay) * phe, sin(xoay), 0) * 0.011 * gan
	var goc := Vector3(lerpf(0.9, 1.25, gan), 0.0, (0.55 + 0.10 * sin(xoay)) * phe)
	return Transform3D(Basis.from_euler(Vector3(0, 0, goc.z)) * Basis.from_euler(Vector3(goc.x, 0, 0)), cho)


func _dat_dui(gan: float, xoay: float) -> void:
	for i in 2:
		_dui[i].transform = _cho_dui(-1.0 if i == 0 else 1.0, gan, xoay + 0.5 * i)  # hai tay không đều tăm tắp


## Đưa hai nắm tay lên mắt.
func dua_len_mat(giay: float) -> void:
	visible = true
	_tay.visible = false
	_chap.visible = false
	_lua.visible = false
	_dat_dui(0.0, 0.0)
	for n in _dui:
		n.visible = true
	await create_tween().set_trans(Tween.TRANS_SINE).tween_method(_dat_dui.bind(0.0), 0.0, 1.0, giay).finished


## Dụi: nắm tay day tròn trên mắt.
func dui(vong: float, giay: float) -> void:
	await create_tween().tween_method(func(x: float) -> void: _dat_dui(1.0, x), 0.0, TAU * vong, giay).finished


func bo_tay(giay: float) -> void:
	await create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN).tween_method(_dat_dui.bind(0.0), 1.0, 0.0, giay).finished
	for n in _dui:
		n.visible = false
	visible = false
