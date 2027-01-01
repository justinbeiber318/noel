extends SceneTree
## Chụp nền poster và gương mặt (nền trong suốt) từ cảnh Title Screen, để cong_cu/ghep_poster.py ghép chữ và cắt icon.
## godot --path game -s ../cong_cu/chup_poster.gd -- <thư mục tạm>

const KHO := Vector2i(2000, 3000)


func _init() -> void:
	_chay.call_deferred()


func _chay() -> void:
	var ra := OS.get_cmdline_user_args()[0]
	CaiDat.tep = ""
	var khung := SubViewport.new()
	khung.size = KHO
	khung.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(khung)
	var m := (load("res://canh/man_tieu_de.tscn") as PackedScene).instantiate() as ManTieuDe
	m.chi_hinh = true
	m.mat_may = Vector3(-6.0, 1.9, 8.3)
	m.nhin_may = Vector3(-3.9, 2.5, 0.0)
	m.fov_may = 74.0
	khung.add_child(m)
	m._liec = Vector2.ZERO
	await create_timer(6.0).timeout
	await RenderingServer.frame_post_draw
	khung.get_texture().get_image().save_png(ra.path_join("poster_nen.png"))
	m._o_mat.size = Vector2i(2048, 2048)
	for _i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	m._o_mat.get_texture().get_image().save_png(ra.path_join("mat.png"))
	quit()
