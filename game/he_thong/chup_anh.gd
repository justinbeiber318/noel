class_name ChupAnh
extends Node
## Chụp mọi Camera3D trong nhóm "goc_chup" rồi thoát, để so ảnh cùng góc giữa các vòng.
## Cách gọi: godot --path game -- [--goc=<chữ có trong tên góc>] --chup=<thư mục>

const TIEN_TO := "--chup="
const TIEN_TO_GOC := "--goc="

## Số khung hình chờ sương và tuyết ổn định trước mỗi ảnh.
@export var khung_cho: int = 90


func _ready() -> void:
	var loc := ""
	for tham_so in OS.get_cmdline_user_args():
		if tham_so.begins_with(TIEN_TO_GOC):
			loc = tham_so.trim_prefix(TIEN_TO_GOC)
		elif tham_so.begins_with(TIEN_TO):
			_chup_tat_ca(tham_so.trim_prefix(TIEN_TO), loc)
			return


func _chup_tat_ca(thu_muc: String, loc: String) -> void:
	var ma_thoat := 0
	var khung := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(khung, true)
	for goc: Camera3D in get_tree().get_nodes_in_group("goc_chup"):
		if not loc.is_empty() and not String(goc.name).contains(loc):
			continue
		goc.make_current()
		for _i in khung_cho:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var duong_dan := thu_muc.path_join(String(goc.name) + ".png")
		var loi := get_viewport().get_texture().get_image().save_png(duong_dan)
		if loi != OK:
			push_error("Không lưu được ảnh %s (lỗi %d)" % [duong_dan, loi])
			ma_thoat = 1
		print("ANH %s | GPU %.1f ms" % [duong_dan, RenderingServer.viewport_get_measured_render_time_gpu(khung)])
	get_tree().quit(ma_thoat)
