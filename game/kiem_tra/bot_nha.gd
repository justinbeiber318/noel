extends SceneTree
## Kiểm nhà ông Lâm: đường đi nối đủ phòng, người đi được thật, ống kính đổi cảnh. Có thư mục thì chỉ chụp ảnh.
## godot --headless --fixed-fps 60 --path game -s res://kiem_tra/bot_nha.gd -- [thư mục ảnh] [tên góc...]
## Đoạn mở đầu ở phòng trọ thì dùng bot_phong.gd.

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
	"cua_phong_an": Vector3(-2.4, 0, -8.7), "cuoi_hanh_lang": Vector3(-1.0, 0, -12.3), "bep": Vector3(-3.1, 0, -11.0), "phong_tam": Vector3(1.0, 0, -7.3),
	"len_lau": Vector3(1.6, 3.2, -7.0), "lam_viec": Vector3(-4.6, 3.2, -11.6), "phong_ngu": Vector3(-2.75, 3.2, -11.4), "sanh": Vector3(-0.6, 0, -3.0),
}
## [tên, chỗ đứng, điểm nhìn, qua ống kính]
const GOC: Array[Array] = [
	["1_vao_sanh", Vector3(-0.3, 0, -0.5), Vector3(0.3, 1.5, -6), false], ["1_vao_sanh_chay", Vector3(-0.3, 0, -0.5), Vector3(0.3, 1.5, -6), true],
	["2_cau_thang", Vector3(0.3, 0, -1.5), Vector3(1.5, 1.4, -3.6), false], ["2_cau_thang_chay", Vector3(0.3, 0, -1.5), Vector3(1.5, 1.4, -3.6), true],
	["3_phong_khach", Vector3(-2.5, 0, -2.3), Vector3(-6.8, 0.9, -3.0), false], ["3_phong_khach_chay", Vector3(-2.5, 0, -2.3), Vector3(-6.8, 0.9, -3.0), true],
	["4_cua_so", Vector3(-6.2, 0, -4.8), Vector3(-4.2, 1.0, 0), false], ["5_cay_thong", Vector3(-5.2, 0, -2.6), Vector3(-3.1, 1.0, -4.7), false],
	["6_hanh_lang", Vector3(-1.0, 0, -6.0), Vector3(-1.0, 1.4, -13), false], ["6_hanh_lang_chay", Vector3(-1.0, 0, -6.0), Vector3(-1.0, 1.4, -13), true],
	["7_phong_an", Vector3(-2.6, 0, -8.7), Vector3(-6.0, 0.8, -7.6), false], ["9_dau_tay", Vector3(1.6, 0.45, -2.2), Vector3(1.5, 1.32, -3.36), true],
	["a_cong", Vector3(0.1, 0, 7.5), Vector3(-0.3, 2.6, 0), false], ["a_cong_chay", Vector3(0.1, 0, 7.5), Vector3(-0.3, 2.6, 0), true],
	["b_ra_cong", Vector3(0.0, 0, 3.6), Vector3(0.3, 0.9, 10), false], ["b_xe", Vector3(-0.3, 0, 7.9), Vector3(0.6, 0.7, 12), false],
	["c_hien", Vector3(-1.9, 0, 3.6), Vector3(0.4, 1.7, 0), false], ["d_canh_trai", Vector3(3.5, 0, 5.5), Vector3(-5, 2.6, -1), false],
	["e_hom_thu", Vector3(0.5, 0, 7.5), Vector3(1.25, 1.2, 6.1), false],
	["f_phong_tre", Vector3(0.35, 0, -9.95), Vector3(3.7, 1.25, -10.2), false], ["g_phong_tre", Vector3(3.2, 0, -10.2), Vector3(0.3, 0.9, -10.4), false],
	["h_phong_tre_chay", Vector3(0.35, 0, -9.95), Vector3(3.7, 1.0, -10.2), true],
	["i_bep", Vector3(-3.1, 0, -10.3), Vector3(-6.5, 0.8, -12.0), false], ["i_bep_2", Vector3(-6.4, 0, -10.4), Vector3(-2.6, 1.0, -12.9), false], ["i_bep_chay", Vector3(-3.1, 0, -10.3), Vector3(-6.5, 0.8, -12.0), true],
	["j_tam", Vector3(0.2, 0, -7.1), Vector3(3.6, 0.9, -7.2), false], ["j_tam_2", Vector3(2.5, 0, -6.9), Vector3(0.6, 0.9, -7.4), false],
	["k_len_lau", Vector3(1.65, 1.4, -4.0), Vector3(1.6, 4.4, -7.9), false], ["k_hanh_lang_tren", Vector3(3.2, 3.2, -7.0), Vector3(-7.5, 4.4, -7.0), false], ["k_hanh_lang_tren_chay", Vector3(3.2, 3.2, -7.0), Vector3(-7.5, 4.4, -7.0), true],
	["l_lam_viec", Vector3(-4.4, 3.2, -8.3), Vector3(-7.2, 3.9, -11.0), false], ["l_lam_viec_2", Vector3(-6.3, 3.2, -11.9), Vector3(-4.3, 4.0, -8.4), false], ["l_lam_viec_chay", Vector3(-4.4, 3.2, -8.3), Vector3(-7.2, 3.9, -11.0), true],
	["m_ngu", Vector3(-1.5, 3.2, -8.4), Vector3(-2.0, 3.9, -12.5), false], ["m_ngu_2", Vector3(-2.9, 3.2, -12.2), Vector3(-0.8, 4.1, -9.0), false],
	["m_kho", Vector3(0.2, 3.2, -6.6), Vector3(1.1, 4.3, -7.9), false], ["m_tu_ngoai", Vector3(-6.5, 0, 4.5), Vector3(-3.5, 4.0, -6.0), false],
	["n_trum", Vector3(-5.2, 0, -2.9), Vector3(-3.15, 0.85, -0.85), false], ["n_trum_gan", Vector3(-3.6, 0, -2.6), Vector3(-3.15, 0.95, -0.85), false], ["n_giay", Vector3(-0.9, 0, -1.3), Vector3(-1.97, 0.7, -1.0), false], ["n_guong", Vector3(1.75, 0, -7.0), Vector3(1.75, 1.55, -8.1), false],
	# Cận cảnh bề mặt
	["x_gi_ban", Vector3(-5.2, 3.2, -9.6), Vector3(-6.1, 3.7, -10.9), false], ["x_gi_giuong", Vector3(-2.6, 3.2, -10.2), Vector3(-1.9, 3.9, -11.2), false],
	["x_mau_bep", Vector3(-4.5, 0, -10.5), Vector3(-4.7, 0.85, -12.6), false], ["x_mau_tam", Vector3(2.0, 0, -7.0), Vector3(3.5, 0.6, -7.5), false],
	["x_mau_keo", Vector3(-1.0, 0, -5.0), Vector3(-0.85, 0, -7.0), false], ["x_nhen_goc", Vector3(-5.9, 0, -1.6), Vector3(-7.3, 2.75, -0.3), false],
	["x_tuong", Vector3(-1.3, 0, -9.0), Vector3(-0.15, 1.3, -8.4), false], ["x_song_sat", Vector3(-5.5, 0, -1.3), Vector3(-5.8, 1.4, 0), false],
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
	CaiDat.tep = "user://bot_nha.cfg"
	TienTrinh.tep = "user://bot_nha.json"
	var c: Node3D = (load("res://canh/nha_ong_lam.tscn") as PackedScene).instantiate()
	c.co_mo_dau = false
	root.add_child(c)
	current_scene = c
	var nguoi: NguoiChoi = c.nguoi
	c.add_child(_tay)
	nguoi.dieu_khien = _tay
	_kt(paused, "mo man thi hien bang")
	c.gd._nut.pressed.emit()
	_kt(not paused and (DisplayServer.get_name() == "headless" or Input.mouse_mode == Input.MOUSE_MODE_CAPTURED), "bam nut thi vao choi, khoa chuot")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for _i in 60 * 5:
		await physics_frame
	_kt(not nguoi.khoa, "vao nha thi di duoc")
	for _i in 10:
		await physics_frame
	var tham_so := OS.get_cmdline_user_args()
	if not tham_so.is_empty():
		await _chup(c, nguoi, tham_so[0])
		quit()
		return
	var ban_do := nguoi.get_world_3d().navigation_map
	var tu := Vector3(0, 0, -0.6)
	c.kich.dat_cua_truoc(true)
	for ten: String in DIEM:
		var duong := NavigationServer3D.map_get_path(ban_do, tu, DIEM[ten], true)
		_kt(not duong.is_empty() and duong[-1].distance_to(DIEM[ten]) < 0.6, "duong toi " + ten)
	for ten: String in DIEM:
		_kt(await _di(nguoi, ban_do, DIEM[ten]), "di bo toi " + ten)
	await _vong_trong_nha(c, nguoi)
	nguoi.may.khoa_che_do = false
	nguoi.may.dat_che_do(true)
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


## Thả lão vào nhà: nghe tiếng thì có vòng được qua phòng khác ra sau lưng không.
func _vong_trong_nha(c: Node3D, nguoi: NguoiChoi) -> void:
	var lao: LaoKhang = (load("res://nhan_vat/lao_khang_song.tscn") as PackedScene).instantiate()
	c.add_child(lao)
	var nao: NaoAI = lao.find_children("*", "NaoAI", true, false)[0]
	nao.ti_le_vong = 1.0
	var sau := 0
	# [chỗ người, hướng nhìn, chỗ lão]
	var ca: Array[Array] = [[Vector3(-1.0, 0.05, -8.0), 0.0, Vector3(-3.2, 0, -7.0)], [Vector3(-0.4, 0.05, -4.0), 0.0, Vector3(-3.0, 0, -8.6)],
		[Vector3(-3.4, 0.05, -2.8), PI / 2, Vector3(-3.2, 0, -7.0)], [Vector3(-1.0, 0.05, -9.5), PI, Vector3(-3.2, 0, -8.6)]]
	for k in ca:
		nguoi.global_position = k[0]
		nguoi.rotation.y = k[1]
		lao.xuat_hien(true, k[2], PI)
		nao.bat_dau(0)
		nao._doi(NaoAI.TrangThai.TUAN_TRA)
		await physics_frame
		await physics_frame
		nguoi.bao_tieng(9.0)
		var vong := nao.trang_thai == NaoAI.TrangThai.VONG
		var giay := 0.0
		while giay < 13.0 and lao.global_position.distance_to(nguoi.global_position) > 1.5:
			await physics_frame
			giay += 1.0 / 60.0
		var toi := (lao.global_position - nguoi.global_position) * Vector3(1, 0, 1)
		var goc := rad_to_deg((-nguoi.global_basis.z).angle_to(toi))
		sau += 1 if goc > 100.0 else 0
		print("  vong=%s sau %.1f s, lech %.0f do" % [vong, giay, goc])
		_kt(giay < 13.0, "trong nha: lao toi noi")
		lao.xuat_hien(false)
		await physics_frame
	_kt(sau >= 3, "trong nha: vo tu sau lung %d/4" % sau)


func _di(nguoi: NguoiChoi, ban_do: RID, toi: Vector3) -> bool:
	var duong := NavigationServer3D.map_get_path(ban_do, nguoi.global_position, toi, true)
	var i := 0
	for _k in 60 * 20:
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
	c.get_node(^"DauTay").visible = true
	c.kich.tranh.dat(1.0)
	var chi := OS.get_cmdline_user_args().slice(1)
	var khung := root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(khung, true)
	for g: Array in GOC:
		if not chi.is_empty() and not g[0] in chi:
			continue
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
