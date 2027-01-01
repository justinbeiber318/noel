extends SceneTree
## Chụp tấm ảnh cũ cho trò Chồng ảnh, từ đúng chỗ đặt ba nút ChongAnh, ChongLo, ChongLau. Dựng lại nhà thì chạy lại, rồi --import.
## godot --path game --resolution 1920x1080 -s res://kiem_tra/chup_chong_anh.gd


func _init() -> void:
	_chay.call_deferred()


func _chay() -> void:
	TienTrinh.tep = ""
	CaiDat.tep = "user://bot_chong.cfg"
	var c: NhaOngLam = (load("res://canh/nha_ong_lam.tscn") as PackedScene).instantiate()
	c.co_mo_dau = false
	root.add_child(c)
	paused = false
	c.gd.visible = false
	c.nguoi.dung_khung(true)
	c._nhin_qua_ong_kinh(true)
	c.get_node(^"DauTay").visible = true
	c._moi_truong.ambient_light_energy = 1.1
	c._moi_truong.volumetric_fog_density = 0.015
	for ten: String in ["Khoi", "Tro", "TanLua"]:
		c.get_node("TraiChay/" + ten).visible = false
	for n in c.cac_chong:
		await _mot_tam(c, n)
	quit()


func _mot_tam(c: NhaOngLam, n: ChongAnh) -> void:
	c.nguoi.global_transform = n.global_transform
	c.nguoi.dau.position.y = c.nguoi.mat_dung
	c.nguoi.dau.rotation.x = deg_to_rad(n.goc_nguoc)
	c.nguoi.mat.fov = n.goc_phong
	c.nguoi.mat.set_cull_mask_value(3, true)
	for _i in 60:
		await process_frame
		c.nguoi.mat.fov = n.goc_phong
	await RenderingServer.frame_post_draw
	var tam := root.get_texture().get_image()
	var co := Vector2(tam.get_size())
	var k := MayAnh.khung(co)
	tam = tam.get_region(Rect2i(Vector2i(k.position * co), Vector2i(k.size * co)))
	tam.resize(1200, 800, Image.INTERPOLATE_LANCZOS)
	tam.save_jpg(ChongAnh.TEP % n.ten_anh, 0.9)
