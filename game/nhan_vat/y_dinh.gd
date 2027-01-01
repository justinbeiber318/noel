class_name YDinh
extends RefCounted
## Ý định của người chơi trong một khung vật lý. Bàn phím hoặc bot điền vào, nhân vật thực hiện.

## x: phải, y: tiến.
var huong := Vector2.ZERO
## Góc xoay thêm (radian): x sang phải, y lên trên.
var nhin := Vector2.ZERO
var chay := false
## Đi chậm, nhẹ chân để lão không nghe thấy. Thắng chạy nếu giữ cả hai.
var ron_ren := false
var cui := false
var dung := false
var giu_dung := false
var bat_den := false
## Giơ máy ảnh lên ngắm.
var giu_may := false
var chup := false
## Số nấc vặn nét: dương ra xa, âm lại gần.
var lay_net: int = 0
var mo_so := false
## Đổi Chụp thường và Phơi đêm.
var doi_che_do := false


func xoa() -> void:
	huong = Vector2.ZERO
	nhin = Vector2.ZERO
	chay = false
	ron_ren = false
	dung = false
	giu_dung = false
	bat_den = false
	giu_may = false
	chup = false
	lay_net = 0
	mo_so = false
	doi_che_do = false
