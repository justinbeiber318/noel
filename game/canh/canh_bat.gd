class_name CanhBat
extends Node
## Cảnh bị bắt dùng chung cho mọi màn: lão vồ tới, mặt nạ dí sát mắt, giật hai cú, máu bắn, rồi tối đen.

@export_group("Mét từ mắt tới mặt nạ")
@export var giat_1: float = 0.34
@export var giat_2: float = 0.21


## Trả về khi màn hình đã đen và máu đã lau. anh_mat: đèn rọi mặt nạ, tắt sẵn. cau: câu hiện trong bóng tối.
func vo(nguoi: NguoiChoi, lao: LaoKhang, gd: GiaoDien, anh_mat: OmniLight3D, cau: String) -> void:
	nguoi.dat_den(false)
	var tu_truoc := lao.global_position - nguoi.global_position
	if nguoi.dang_tron():
		tu_truoc = nguoi.tu.global_basis.z
		nguoi.ra_khoi_tu()
	var huong := -Vector3(tu_truoc.x, 0, tu_truoc.z).normalized()  # từ lão tới người
	if huong == Vector3.ZERO:
		huong = nguoi.global_basis.z
	nguoi.dung_khung(true)
	huong = _huong_thoang(nguoi, huong)
	var mat := nguoi.mat.global_position
	gd.an_chu(true)
	lao.dung_yen(lao.cho_di_mat(mat, huong, 1.1), atan2(huong.x, huong.z))
	lao.dang.kieu = DangLao.Kieu.VO
	# Tính lại theo camera từng khung hình để mặt nạ luôn ở giữa màn hình
	var di := func(xa: float) -> void: lao.global_position = lao.cho_di_mat(nguoi.mat.global_position, huong, xa)
	quay_mat_ve(nguoi, mat - huong, 0.09)
	anh_mat.global_position = mat - huong * 0.12 - Vector3.UP * 0.34
	anh_mat.light_energy = 0.5
	var am := linear_to_db(maxf(0.001, CaiDat.am_luong_hu))
	AmThanh.phat(self, "vo_mat", am)
	nguoi.rung(1.0, 0.6)
	var t := create_tween()
	t.tween_method(di, 1.1, giat_1, 0.11).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_interval(0.31)
	# Cú giật thứ nhất trùng tiếng nặng trong vo_mat.wav (0,42 giây), cú thứ hai ở 0,8 giây
	t.tween_callback(func() -> void:
		gd.mau_ban(1.1)
		nguoi.rung(1.5, 0.5))
	t.tween_method(di, giat_1, giat_2, 0.05)
	t.tween_interval(0.33)
	t.tween_callback(nguoi.rung.bind(2.0, 0.5))
	t.tween_method(di, giat_2, giat_2 * 0.72, 0.04)
	t.tween_interval(0.3)
	await t.finished
	await gd.man_den(1.0, 0.05)
	nguoi.dung_khung(false)
	lao.xuat_hien(false)
	anh_mat.light_energy = 0.0
	AmThanh.phat(self, "bi_bat", am - 6.0)
	await get_tree().create_timer(0.7, false).timeout
	gd.lau_mau()
	gd.an_chu(false)
	gd.noi(cau, 2.4)
	await get_tree().create_timer(2.2, false).timeout


## Hướng gần nhất với hướng lão lao tới mà không bị tường, cột, tủ chắn trước mặt nạ.
func _huong_thoang(nguoi: NguoiChoi, huong: Vector3) -> Vector3:
	var mat := nguoi.mat.global_position
	var khong_gian := nguoi.get_world_3d().direct_space_state
	for do_lech: float in [0.0, 30.0, -30.0, 60.0, -60.0, 90.0, -90.0, 120.0, -120.0, 150.0, -150.0, 180.0]:
		var thu := huong.rotated(Vector3.UP, deg_to_rad(do_lech))
		var ngang := thu.cross(Vector3.UP) * 0.14
		var thoang := true
		for le: Vector3 in [Vector3.ZERO, ngang, -ngang]:
			var tia := PhysicsRayQueryParameters3D.create(mat, mat - thu * 0.75 + le, 1)
			thoang = thoang and khong_gian.intersect_ray(tia).is_empty()
		if thoang:
			return thu
	return huong


static func quay_mat_ve(nguoi: NguoiChoi, diem: Vector3, giay: float) -> void:
	var toi := diem - nguoi.mat.global_position
	var y := nguoi.rotation.y + angle_difference(nguoi.rotation.y, atan2(-toi.x, -toi.z))
	var t := nguoi.create_tween().set_parallel()
	t.tween_property(nguoi, "rotation:y", y, giay)
	t.tween_property(nguoi.dau, "rotation:x", atan2(toi.y, Vector2(toi.x, toi.z).length()), giay)
