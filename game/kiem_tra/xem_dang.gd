extends SceneTree
## Chụp dáng Lão Khang ở các tốc độ và đo độ trượt của bàn chân trụ. Không dùng trong game.
## godot --path game -s res://kiem_tra/xem_dang.gd -- <thư mục ảnh>

func _init() -> void:
	_chay.call_deferred()


func _chay() -> void:
	var ra := OS.get_cmdline_user_args()[0]
	var the := Node3D.new()
	root.add_child(the)
	var mt := WorldEnvironment.new()
	mt.environment = Environment.new()
	mt.environment.background_mode = Environment.BG_COLOR
	mt.environment.background_color = Color(0.35, 0.38, 0.42)
	mt.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	mt.environment.ambient_light_color = Color.WHITE
	mt.environment.ambient_light_energy = 0.8
	the.add_child(mt)
	var nang := DirectionalLight3D.new()
	nang.rotation_degrees = Vector3(-40, 60, 0)
	nang.light_energy = 1.6
	nang.shadow_enabled = true
	the.add_child(nang)
	var san := MeshInstance3D.new()
	san.mesh = PlaneMesh.new()
	(san.mesh as PlaneMesh).size = Vector2(20, 20)
	the.add_child(san)
	var lao: LaoKhang = (load("res://nhan_vat/lao_khang_song.tscn") as PackedScene).instantiate()
	the.add_child(lao)
	lao.set_physics_process(false)
	lao.visible = true
	var dang := lao.dang
	dang.set_process(false)
	var cam := Camera3D.new()
	cam.fov = 40
	the.add_child(cam)
	cam.make_current()
	var xuong: Skeleton3D = dang._x
	for v: float in [0.0, 0.8, 1.45, 3.55]:
		dang.dat_lai()
		dang.toc = v
		dang.nhin = Vector3(3, 1.6, 4) if v == 0.0 else Vector3.INF
		var truot: float = 0.0
		var truoc := {}
		for i in 180:  # chạy đà, đo trượt ở vòng cuối
			dang.pha += v / 60.0 * PI / DangLao.buoc_dai(v)
			dang.cap_nhat(1.0 / 60.0)
			for phe: String in ["p", "t"]:
				var f := fposmod(dang.pha / TAU + (0.0 if phe == "p" else 0.5), 1.0) / float(dang._dang[2])
				var z := xuong.get_bone_global_pose(xuong.find_bone("chan_" + phe)).origin.z + v * i / 60.0
				if i > 60 and f > 0.05 and f < 0.72 and truoc.get(phe + "f", 9.0) < f:
					truot = maxf(truot, absf(z - truoc[phe]) * 60.0)
				truoc[phe] = z
				truoc[phe + "f"] = f
		print("toc %.2f: chân trụ trượt nhanh nhất %.3f m/s" % [v, truot])
		for k in 4:
			dang.pha = TAU * k / 8.0 + 0.2
			dang.cap_nhat(1.0 / 60.0)
			cam.look_at_from_position(Vector3(4.6, 1.3, 0.9) if k % 2 == 0 else Vector3(1.6, 1.4, 4.4), Vector3(0, 1.05, 0))
			await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(ra.path_join("dang_%d_%d.png" % [int(v * 100), k]))
	dang.kieu = DangLao.Kieu.VO
	for i in 60:
		dang.cap_nhat(1.0 / 60.0)
	print("chỗ mặt nạ lúc vồ lệch %.4f m" % (xuong.get_bone_global_pose(xuong.find_bone("dau")).origin - xuong.get_bone_global_rest(xuong.find_bone("dau")).origin).length())
	quit()
