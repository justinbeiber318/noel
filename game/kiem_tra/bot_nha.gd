extends SceneTree
## Kiểm nhà ông Lâm: đường đi nối đủ phòng, người đi được thật, ống kính đổi cảnh. Có thư mục thì chỉ chụp ảnh.
## godot --headless --fixed-fps 60 --path game -s res://kiem_tra/bot_nha.gd -- [thư mục ảnh]

class Tay:
	extends Node
	var huong := Vector2.ZERO
	var giu := false
	func cap_nhat(y: YDinh) -> void:
		y.xoa()
		y.huong = huong
		y.giu_may = giu


const DIEM: Dictionary[String, Vector3] = {
	"phong_khach": Vector3(-3.0, 0, -2.9), "lo_suoi": Vector3(-6.3, 0, -3.1), "phong_an": Vector3(-5.8, 0, -7.0),
	"cua_phong_an": Vector3(-2.4, 0, -8.7), "cuoi_hanh_lang": Vector3(-1.0, 0, -12.3), "sanh": Vector3(-0.6, 0, -3.0),
}
## [tên, chỗ đứng, điểm nhìn, qua ống kính]
const GOC: Array[Array] = [
	["1_vao_sanh", Vector3(-0.3, 0, -0.5), Vector3(0.3, 1.5, -6), false], ["1_vao_sanh_chay", Vector3(-0.3, 0, -0.5), Vector3(0.3, 1.5, -6), true],
	["2_cau_thang", Vector3(0.3, 0, -1.5), Vector3(1.5, 1.4, -3.6), false], ["2_cau_thang_chay", Vector3(0.3, 0, -1.5), Vector3(1.5, 1.4, -3.6), true],
	["3_phong_khach", Vector3(-2.5, 0, -2.3), Vector3(-6.8, 0.9, -3.0), false], ["3_phong_khach_chay", Vector3(-2.5, 0, -2.3), Vector3(-6.8, 0.9, -3.0), true],
	["4_cua_so", Vector3(-6.2, 0, -4.8), Vector3(-4.2, 1.0, 0), false], ["5_cay_thong", Vector3(-5.2, 0, -2.6), Vector3(-3.1, 1.0, -4.7), false],
	["6_hanh_lang", Vector3(-1.0, 0, -6.0), Vector3(-1.0, 1.4, -13), false], ["6_hanh_lang_chay", Vector3(-1.0, 0, -6.0), Vector3(-1.0, 1.4, -13), true],
	["7_phong_an", Vector3(-2.6, 0, -8.7), Vector3(-6.0, 0.8, -7.6), false], ["9_dau_tay", Vector3(1.6, 0.45, -2.2), Vector3(1.5, 1.32, -3.36), true],
	["8_lich", Vector3(-4.75, 0, -1.6), Vector3(-4.75, 1.6, 0), false],
]

var _loi := 0
var _tay := Tay.new()


func _init() -> void:
	_chay.call_deferred()


func _kt(dung: bool, ten: String) -> void:
	print(("DAT  " if dung else "HONG ") + ten)
	_loi += 0 if dung else 1


func _chay() -> void:
	var c: Node3D = (load("res://canh/nha_ong_lam.tscn") as PackedScene).instantiate()
	root.add_child(c)
	current_scene = c
	var nguoi: NguoiChoi = c.nguoi
	c.add_child(_tay)
	nguoi.dieu_khien = _tay
	_kt(paused, "mo man thi hien bang")
	c.gd.bat_dau_moi.emit()
	_kt(not paused and (DisplayServer.get_name() == "headless" or Input.mouse_mode == Input.MOUSE_MODE_CAPTURED), "bam nut thi vao choi, khoa chuot")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for _i in 10:
		await physics_frame
	var tham_so := OS.get_cmdline_user_args()
	if not tham_so.is_empty():
		await _chup(c, nguoi, tham_so[0])
		quit()
		return
	var ban_do := nguoi.get_world_3d().navigation_map
	var tu := Vector3(0, 0, -0.6)
	for ten: String in DIEM:
		var duong := NavigationServer3D.map_get_path(ban_do, tu, DIEM[ten], true)
		_kt(not duong.is_empty() and duong[-1].distance_to(DIEM[ten]) < 0.6, "duong toi " + ten)
	for ten: String in DIEM:
		_kt(await _di(nguoi, ban_do, DIEM[ten]), "di bo toi " + ten)
	_tay.giu = true
	for _i in 20:
		await physics_frame
	_kt(not c.get_node(^"NhaBayGio").visible and c.get_node(^"TraiChay").visible, "gio may thi thay trai chay")
	_tay.giu = false
	for _i in 20:
		await physics_frame
	_kt(c.get_node(^"NhaBayGio").visible and not c.get_node(^"TraiChay").visible, "ha may thi nha tro lai")
	print("XONG loi=%d" % _loi)
	quit(1 if _loi else 0)


func _di(nguoi: NguoiChoi, ban_do: RID, toi: Vector3) -> bool:
	var duong := NavigationServer3D.map_get_path(ban_do, nguoi.global_position, toi, true)
	var i := 0
	for _k in 60 * 14:
		if i >= duong.size():
			break
		var lech := duong[i] - nguoi.global_position
		lech.y = 0
		if lech.length() < 0.18:
			i += 1
			continue
		nguoi.rotation.y = atan2(-lech.x, -lech.z)
		_tay.huong = Vector2(0, 1)
		await physics_frame
	_tay.huong = Vector2.ZERO
	print("  dung o %s" % nguoi.global_position)
	return Vector2(toi.x - nguoi.global_position.x, toi.z - nguoi.global_position.z).length() < 0.6


func _chup(c: Node3D, nguoi: NguoiChoi, thu_muc: String) -> void:
	c.gd.visible = false
	var khung := root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(khung, true)
	for g: Array in GOC:
		nguoi.dung_khung(true)
		nguoi.global_position = g[1]
		nguoi.dau.position.y = nguoi.mat_dung
		nguoi.dau.rotation = Vector3.ZERO
		nguoi.rotation = Vector3.ZERO
		nguoi.mat.look_at(g[2])
		nguoi.reset_physics_interpolation()
		c._nhin_qua_ong_kinh(g[3])
		nguoi.mat.set_cull_mask_value(3, g[3])
		for _i in 40:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(thu_muc.path_join(g[0] + ".png"))
		print("ANH %s | GPU %.1f ms" % [g[0], RenderingServer.viewport_get_measured_render_time_gpu(khung)])
