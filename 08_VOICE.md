# Đêm 24 – Voice

> Đi kèm `07_KICH_BAN.md`, **lộ cốt truyện**. Giọng Bắc **(mặc định)**. Sửa lời ở đây thì sửa cả trong kịch bản.

## 1. Nguyên tắc
- Ít mà đúng chỗ. **Không** lồng tiếng: tin nhắn sếp (chỉ nghe giọng ông ta ở cuộc gọi cuối), tin nhắn dì, ghi chép, nhận xét trong sổ tay.
- Nội tâm nói như thì thầm với chính mình, không như kể cho người nghe.
- Đang bị đuổi thì chỉ có hơi thở, không lời.
- Gọi tên cho đúng: ông già Noel là **"lão"**, không gọi "nó". "Nó" chỉ dùng cho bọn trẻ và cái bóng trong gương.
- Hạ An gọi ông là **"lão"** ở chương 1–2, đổi thành **"ông"** từ chương 4, sau khi dựng lại vụ án. Đừng thu nhầm.
- Ông Khang **không có lời nào**. Chỉ có chuông, tiếng thở, tiếng bao tải.
- Mọi câu đều có phụ đề, bật sẵn, chọn được tiếng Việt hoặc tiếng Anh (`09_CHU_VIET_ANH.csv`, cùng mã; sửa xong chép đè sang `game/he_thong/chu.csv`). Giọng luôn là tiếng Việt.

## 2. Vai
| Vai | Giọng | Tính cách | Số câu |
|---|---|---|---|
| **Hạ An** | Nữ, 27, giọng Bắc | Trầm vừa, mệt, thông minh. Không ngọt, không diễn. Đầu game mỉa, giữa game run, cuối game dịu | 111 |
| **Mẹ** | Nữ, khoảng 55, giọng Bắc | Ấm, yếu hơi, luôn cố vui. Không rên rỉ | 10 |
| **Sếp Quân** | Nam, khoảng 50, giọng Bắc | Hách dịch mà không quát. Coi mọi chuyện là món hàng. Chỉ có tiếng ở cuộc gọi cuối | 5 |
| **Hải** | Nam, khoảng 30, giọng Bắc | Thám tử tư. Chỉ có một câu, trong phim, thở dốc | 1 |
| **Tí** | Bé trai 9 tuổi hoặc người lớn giả giọng | Anh cả, lì, không tin người lớn. Không ma quái | 3 |
| **Bà cụ** | Nữ, khoảng 75 | Khàn, chậm, giọng quê miền Bắc | 2 |
| **Radio** | Bất kỳ | Giọng phát thanh viên | 1 |
| **Giám đốc** | Nam, khoảng 60, giọng Bắc | Lịch sự, đều đều. Càng nhẹ càng đáng sợ | 3 |
| **Bọn trẻ** | Trẻ em hoặc người lớn giả giọng | Hồn nhiên, vui | 6 |

Tổng: **142 câu**. Hai vai nên thu người thật trước nhất: Mẹ và Hạ An.

## 3. Toàn bộ lời thoại
Mã cũng là tên file: `c1_01_ha.wav`. Nhiều bản thu thì thêm `_a`, `_b`.

### Mở đầu
| Mã | Ai | Lời | Cảm xúc | Cách đọc |
|---|---|---|---|---|
| `c0_01_me` | Mẹ | An à, mẹ đây. Mẹ khỏe, con đừng lo nhé. | Vui gượng | Hơi hụt hơi ở cuối câu |
| `c0_02_me` | Mẹ | Bác sĩ bảo sang tháng mới tính tiếp, giờ cứ nghỉ đã. | Lảng đi | Nói nhanh, như muốn qua chuyện |
| `c0_03_me` | Mẹ | Trời lạnh rồi đấy, đi đâu nhớ quàng cái khăn vào. | Ấm | Chậm lại, đây là câu mẹ thật sự muốn nói |
| `c0_04_me` | Mẹ | Mà… hôm nay bận thì con không phải vào đâu. Mẹ đợi được. | Nhớ con mà giấu | Ngập ngừng sau "Mà", ho nhẹ trước khi tắt |
| `c0_05_ha` | Hạ An | Con ổn mà. Sếp vừa giao cho con bài lớn lắm. Chiều con ghé mẹ rồi mới đi. | Tươi giả | Cười trong giọng; tắt máy thì thở dài |
| `c0_06_ha` | Hạ An | Được có bốn mốt lượt. | Mỉa mai | Đọc khẽ, cười mũi |
| `c0_07_ha` | Hạ An | Chưa ai lên đấy thật à? Lạ nhỉ. | Ngờ ngợ | Nói với chính mình |
| `c0_08_ha` | Hạ An | Con đi làm đây, bố nhé. | Dịu | Lúc châm hương lần đầu |
| `c0_09_ha` | Hạ An | Gió ở đâu ra nhỉ… | Khó hiểu | Hương vừa tắt, ngó ra cửa sổ |
| `c0_10_ha` | Hạ An | Bố… bố đừng dọa con. | Sợ, cố nén | Sau khi khung ảnh đổ |
| `c0_11_ha` | Hạ An | Con không đi thì lấy tiền đâu đóng viện phí cho mẹ… | Nghẹn | Không khóc, nuốt lại ở "cho mẹ" |
| `c0_12_radio` | Radio | Tròn hai mươi năm kể từ vụ cháy trại trẻ Ban Mai, thi thể bốn cháu nhỏ đến nay vẫn… | Bản tin | Mất sóng giữa câu |
| `c0_13_bacu` | Bà cụ | Cô lên chỗ trại Ban Mai đấy à? | Dò xét | Già, chậm, đứng ngoài cửa xe |
| `c0_14_bacu` | Bà cụ | Người ta chôn bùa để nhốt nó trên ấy đấy. Nghe thấy chuông là phải chạy ngay, cô nhé. | Sợ thật | Hạ giọng, không dọa |
| `c0_15_ha` | Hạ An | Trong ảnh cháy rụi rồi cơ mà. Thế cái nhà này ở đâu ra? | Khựng lại | So ảnh trên điện thoại với căn nhà trước mặt |
| `c0_16_ha` | Hạ An | Tiền phòng tháng này vẫn chưa đóng… | Ngại | Xem giấy báo tiền phòng |
| `c0_17_ha` | Hạ An | Mười bốn triệu sáu. Trong tài khoản còn hơn hai triệu. | Tính nhẩm | Khựng ở "còn" |
| `c0_18_ha` | Hạ An | Mẹ bắt dán lên đây cho khỏi quên. | Ấm | Xem lịch truyền trên tủ lạnh |
| `c0_19_ha` | Hạ An | Phóng viên trẻ triển vọng. Triển vọng bốn năm rồi đấy. | Mỉa mai | Cười mũi giữa hai câu |
| `c0_20_ha` | Hạ An | Khăn mẹ đan dở. Chiều mang vào viện cho mẹ đan nốt. | Nhớ mẹ | Nhỏ dần |
| `c0_21_ha` | Hạ An | Mì từ tối qua. Pha xong thì ngủ quên mất. | Dửng dưng | Nói với chính mình |
| `c0_22_ha` | Hạ An | Quên máy ảnh rồi. | Nhắc mình | Ngắn, nhanh |
| `c0_24_ha` | Hạ An | Lát con thắp hương cho bố rồi con đi. | Dịu | Xem bàn thờ khi chưa lấy máy ảnh |
| `c0_25_ha` | Hạ An | Ơ… tắt rồi. | Hơi ngạc nhiên | Hương tắt lần một |
| `c0_26_ha` | Hạ An | Con đi đây, bố ở nhà nhé. | Khẽ | Xem lại bàn thờ sau khi đã thắp hương |
| `c0_27_ha` | Hạ An | Khoan, chưa thắp hương cho bố. | Nhắc mình | Định ra cửa khi chưa thắp hương |
| `c0_28_ha` | Hạ An | Phù… Chắc tại con thức khuya quá thôi, bố nh… | Thở phào, gần như cười; câu bị cắt ngang ở chữ "nhỉ" | Ngay trước lúc bị chộp, lần châm thứ hai |

### Chương 1
| Mã | Ai | Lời | Cảm xúc | Cách đọc |
|---|---|---|---|---|
| `c1_01_ha` | Hạ An | Bài ma thì bài ma. Có người đọc là được. | Mỉa mai | Lúc đứng trước cổng |
| `c1_03_ha` | Hạ An | Có mùi khói… Hai mươi năm rồi cơ mà? | Rợn | Bỏ lửng |
| `c1_04_ha` | Hạ An | Tiếng chuông…? | Giật mình | Nín thở sau đó |
| `c1_05_ha` | Hạ An | Ban nãy… có ai đứng đấy đâu. | Hoảng, thì thầm | Khi xem lại ảnh |
| `c1_06_ha` | Hạ An | Viện phí… tiền phòng… tiền thuốc… | Sợ tột độ | Thì thào theo nhịp thở, trong tủ |
| `c1_07_ha` | Hạ An | Lão lôi mình ra tận đây… Không giết. Lão còn muốn săn tiếp. | Kiệt sức, rồi hiểu ra và sợ hơn | Tỉnh trong sảnh lần đầu |
| `c1_08_tre` | Bọn trẻ | Suỵt. | Rủ rê | Một bé thì thầm sát tai, như đang chơi trốn. Không ma quái |
| `c1_09_ha` | Hạ An | Tháng 12… năm 2021. Năm năm rồi. | Chững lại | Nhìn tờ lịch trên tường |
| `c1_10_ha` | Hạ An | Nhìn qua máy thì… sao lại cháy hết thế này? | Không tin nổi | Thì thầm, lần đầu thấy trại cháy |
| `c1_11_ha` | Hạ An | Tường quét vôi lại rồi mà vết cháy vẫn ám ra. | Rợn | Sờ tay lên tường |
| `c1_12_ha` | Hạ An | Khoan… cầu thang trong máy bị lệch so với cái thật. | Ngờ ngợ | Lần đầu thấy ảnh cũ đè lên cầu thang |
| `c1_13_ha` | Hạ An | Dấu tay… toàn muội than. | Rợn | Chậm, tách hai câu |
| `c1_14_ha` | Hạ An | Xe chết máy rồi. Giờ đi bộ xuống núi thì chết rét mất. | Bực, mệt | Nhìn xe qua cổng |
| `c1_15_ha` | Hạ An | Lâm. Chắc là tên chủ nhà. | Bình thường | Đọc tên trên hòm thư |
| `c1_16_ha` | Hạ An | Không ra được. Còn đứa bé ở phòng cuối nữa… Phải tìm chìa khóa phòng đó đã. | Run nhưng quyết | Cất điện thoại xong |
| `c1_17_ha` | Hạ An | Kẹt cứng rồi. | Thử sức | Đẩy cửa không được |
| `c1_18_ha` | Hạ An | Lão… không vào được à? | Nín thở | Lão đập cửa rồi im |
| `c1_19_ha` | Hạ An | Khoan đã… Mấy bức tranh đang tự hiện ra. | Sững sờ | Tranh đang tự hiện trên tường |
| `c1_20_ha` | Hạ An | Ông già Noel… đang nhét bọn trẻ vào bao. | Kinh hãi | Nhìn bức cuối, nói rất khẽ |
| `c1_21_ha` | Hạ An | Ơ… đèn pin sao thế? | Hoảng nhẹ | Đèn pin vừa tắt |
| `c1_22_ha` | Hạ An | Ơ… cửa tự mở à? | Ngơ ngác | Vừa chụp hòm thư xong, nói khẽ |
| `c1_23_ha` | Hạ An | Gió à…? Thôi, chụp vài tấm rồi về. | Giật mình, rồi tự trấn an | Cửa vừa sập sau lưng |
| `c1_24_ha` | Hạ An | Cửa khóa. Thôi, chụp cái hòm thư trước đã. | Bình thường | Thử mở cửa khi chưa chụp hòm thư |
| `c1_25_ha` | Hạ An | Cửa khóa rồi. …Em ơi? Ai nhốt em trong đấy thế? | Dỗ dành, lo | Mở cửa phòng cuối, tiếng khóc vừa im bặt |
| `c1_26_ha` | Hạ An | Phòng cuối không có ai… mà lại có tiếng trẻ con? | Ngờ vực | Vừa đọc trang nhật ký |
| `c1_27_ha` | Hạ An | Ở có một mình… thế ai bày hai cái bát? | Lạnh gáy | Vừa đọc mẩu giấy trong túi áo |
| `c1_28_ha` | Hạ An | Vết ủng… đi tới sát giường thì dừng. Dưới gầm có tờ giấy. | Lạnh gáy, nói khẽ | Chụp flash trong phòng ngủ |
| `c1_29_ha` | Hạ An | “Chúng nó” là ai? | Sợ, nói khẽ | Vừa đọc tờ giấy đó |
| `c1_30_ha` | Hạ An | Đây rồi. Lạnh ngắt. | Thở ra | Lấy được chìa trong lò sưởi |
| `c1_31_ha` | Hạ An | Có ba chiếc giày. Chiếc lẻ này của ai? | Thắc mắc | Nhìn mấy chiếc giày ở sảnh |
| `c1_32_ha` | Hạ An | Cây thông khô quắt rồi. Năm năm chẳng ai dọn. | Bình thường | Nhìn cây thông khô |
| `c1_33_ha` | Hạ An | Ghế đổ cả ra. Chắc lúc ấy chạy vội lắm. | Suy đoán | Nhìn ghế đổ ở phòng khách |
| `c1_34_ha` | Hạ An | Bo… là đứa nào? Ông Lâm ở một mình cơ mà. | Bối rối, hơi sợ | Vừa đọc giấy sáp màu trong lò |
| `c1_35_ha` | Hạ An | Một… hai… ba… bốn… năm… sáu… bảy… tám… chín… mười. | Run, càng về cuối càng khẽ | Nhắm mắt đếm, mỗi số cách nhau 1,25 giây, thu liền một câu |
| `c1_36_tre` | Bọn trẻ | Ăn gian! Chị đếm lại đi! | Nghịch, khoái chí | Bo, khi cô mở mắt sớm. Không ma quái |
| `c1_37_ha` | Hạ An | Có ai đâu… Tiếng gõ ở chỗ nào thế? | Thở phào rồi dè chừng | Mở mắt, sau lưng không có ai |
| `c1_38_ha` | Hạ An | Không có gì. | Nói khẽ | Tìm nhầm chỗ |
| `c1_39_ha` | Hạ An | Vừa ở đây xong. Nó chạy mất rồi. | Giật mình | Tìm đúng chỗ thứ nhất |
| `c1_40_ha` | Hạ An | Lại chạy rồi. Nó đang nhử mình. | Bực lẫn sợ | Tìm đúng chỗ thứ hai |
| `c1_41_ha` | Hạ An | Không, không phải lúc này! | Hoảng | Bấm đếm khi lão đang đuổi |
| `c1_42_ha` | Hạ An | Nó giấu trong chiếc giày lẻ. | Rùng mình | Thấy chìa trong giày, nói liền trước `c1_30_ha` |
| `c1_43_ha` | Hạ An | Vết ủng… đi thẳng tới cái tủ mình vừa trốn. | Lạnh gáy, nói khẽ | Thấy lối ủng trước tủ |
| `c1_44_ha` | Hạ An | Ai… ai ngoài đấy? | Hoảng, cố nén | Hai bàn tay vỗ vào kính |
| `c1_45_ha` | Hạ An | Vừa khóc xong mà… sao lại cười? | Thì thầm, rợn | Cửa phòng trẻ em bị đập từ bên trong |
| `c1_46_ha` | Hạ An | Nhà này làm gì còn điện… | Ngơ ngác, sợ | Cây thông tự sáng đèn |
| `c1_47_ha` | Hạ An | Chuột… Có con chuột thôi mà. | Giật mình rồi thở ra | Chuột chạy lần đầu |
| `c1_48_ha` | Hạ An | Làm gì có gió… | Khẽ, nghi ngờ | Châu thông rụng cả loạt |
| `c1_49_ha` | Hạ An | Ai… ai vừa thở sau lưng mình? | Hoảng, run | Đèn pin sáng lại |
| `c1_50_ha` | Hạ An | Dừng rồi. Cứ như có người vừa đứng dậy. | Lạnh gáy | Ghế bập bênh dừng phắt |
| `c1_52_ha` | Hạ An | Dưới gối không có. Tối quá… bật flash chụp thử xem. | Nói khẽ | Xem dưới gối ông Lâm |
| `c1_54_ha` | Hạ An | Đóng đinh kín mít. …Bên trong có tiếng cào. | Dừng giữa câu để nghe | Xem cửa phòng kho |
| `c1_55_ha` | Hạ An | Tin của sếp thì nhận được, mà tin mình gửi lại không đi. Là sao? | Tuyệt vọng, bực | Gửi cầu cứu không được |
| `c1_56_ha` | Hạ An | Có tiếng trẻ con khóc…? Ở cuối hành lang. | Lắng nghe | Nghe tiếng khóc lần đầu |
| `c1_57_ha` | Hạ An | Ổ khóa này thay sau. Chìa chắc vẫn ở đâu đó trong nhà. | Suy đoán | Thử cửa phòng cuối khi chưa có chìa |
| `c1_59_ha` | Hạ An | Chăn hất tung ra. Như kiểu vừa bật dậy là chạy. | Suy đoán | Xem giường ông Lâm |
| `c1_60_ha` | Hạ An | Không có! …Ồn thế này lão nghe thấy mất. | Hoảng | Thò tay vào bếp lò, chỗ sai |
| `c1_61_ha` | Hạ An | Bếp nguội từ đời nào rồi. | Bình thường | Xem bếp lò |
| `c1_62_ha` | Hạ An | Có đứa bé… đứng ngay cạnh lò sưởi. | Thì thầm, sững lại | Chồng khớp ảnh ở lò sưởi |
| `c1_63_ha` | Hạ An | Cái mũ… cái bao kia… Là lão. | Sợ, nói nhỏ | Chồng khớp ảnh trên lầu |
| `c1_64_ha` | Hạ An | Lão đang lên. Nhanh, một tấm nữa thôi… | Thì thầm gấp | Lão lên lầu lúc An đang ngắm |
| `c1_65_ha` | Hạ An | Vừa có người… đứng ngay sau mình. | Run, hụt hơi | Sau cú hù ở gương phòng tắm |
| `c1_66_ha` | Hạ An | Vẫn 23:59? Lúc nãy cũng thế mà… | Ngờ ngợ, rợn | Lần bị bắt thứ năm trong demo, giờ vẫn kẹt |
| `c1_67_ha` | Hạ An | Ổ khóa ấy mới thay, chắc là ông chủ nhà. Dưới này không thấy phòng ngủ nào, chắc ở trên lầu. | Tự trấn an, tính toán | Ngay sau c1_16, lý do lên lầu |
| `c1_68_ha` | Hạ An | Mở ra! …Kẹt cứng. Cửa sổ thì toàn song sắt. Mình bị nhốt rồi. | Hét, rồi hụt hẫng | Đập cửa trước lần đầu |
| `c1_69_ha` | Hạ An | Nắp máy ảnh bật tung ra… Viên pin đâu mất rồi? | Hoang mang | Lần đầu mất pin |
| `c1_70_tre` | Bo | Chơi ăn gian là bị bắt đấy. | Lạnh tanh, không cười | Ăn gian lần ba |
| `c1_71_ha` | Hạ An | Trong ảnh có… Nhưng trước mặt mình có gì đâu? | Rợn, nói chậm | Tấm ảnh có ma đầu tiên |
| `c1_72_ha` | Hạ An | Pin máy ảnh, còn mới. Dán chữ H… Có ai lên đây trước mình à? | Ngạc nhiên | Nhặt viên pin đầu |
| `c1_73_ha` | Hạ An | Chúng nó đang chạy trốn cái gì thế…? | Thở gấp | Đàn chuột chạy qua |
| `c1_74_ha` | Hạ An | Ghê quá… Nó bám vào mặt mình… | Ghê tởm, suýt khóc | Chuột rơi vào mặt |
| `c1_75_ha` | Hạ An | Không có ai. …Không có ai cả. | Tự nhủ, run | Lão biến mất ở hành lang |
| `c1_76_ha` | Hạ An | Cái gì… cái gì vừa bò theo mình? | Hoảng, hụt hơi | Người cháy bò theo lên thang |
| `c1_77_ha` | Hạ An | Ăn trộm, đốt nhà, rồi chạy xuống trượt chân ngã… Mà sao người lại hướng lên trên nhỉ? | Lẩm bẩm, thấy lạ | Vừa hạ máy sau bằng chứng 1, bỏ lửng |
| `c1_78_ha` | Hạ An | Không phải ngoài sân… Nó ở ngay sau lưng mình. | Thì thào, lạnh người | Vừa quay lại từ cửa kính, không thấy ai |
| `c1_79_ha` | Hạ An | T, N, B, S… Có ai đo chiều cao cho bọn trẻ ở đây. | Trầm, tò mò | Easter egg: vạch đo chiều cao |
| `c1_80_ha` | Hạ An | Có đứa nào… đang nắm vạt áo mình. | Nín thở, không dám cúi xuống | Easter egg: bàn tay trong gương |
| `c1_81_tre` | Sóc | Chị nhích ra tí. | Thì thào, ngái ngủ, không đáng sợ | Easter egg: ngồi lâu trong tủ |
| `c1_82_tre` | Bo | Chị đếm lố rồi. Lão cũng đang đếm đấy. | Thì thào sát tai, hơi cười | Easter egg: đếm tới 24 |
| `c1_83_ha` | Hạ An | Còn ướt… Máu này mới đây thôi. | Hạ giọng, rụt tay lại | Xem vũng máu ở bếp hoặc sảnh |

### Chương 2
| Mã | Ai | Lời | Cảm xúc | Cách đọc |
|---|---|---|---|---|
| `c2_01_ha` | Hạ An | Hải. Thám tử tư. | Tò mò | Đọc danh thiếp |
| `c2_02_ha` | Hạ An | Có người lên đây trước mình rồi. | Lạnh người | Hạ giọng dần |
| `c2_03_ha` | Hạ An | Sếp nói dối mình. | Tức, nén | Đọc tờ hẹn có tên Quân. Phẳng, không cao giọng |
| `c2_04_ha` | Hạ An | Tí. Na. Bo. Sóc. | Chùng xuống | Đọc tên ghi dưới tranh của Na, nghỉ giữa mỗi tên |
| `c2_05_ha` | Hạ An | Lão giết cả hai người ấy rồi. | Sợ và tin chắc | Câu này sẽ bị lật lại sau |
| `c2_06_tre` | Bọn trẻ | Trời sáng là bọn em đi mất đấy. | Thì thầm, buồn nhẹ | Đầu chặng 7. Không ma quái |
| `c2_07_ha` | Hạ An | Mình ngất cả tiếng rồi à? | Choáng | Lần bị bắt đầu tiên từ chặng 7 |
| `c2_08_tre` | Bọn trẻ | Chị ở lại chơi thêm tí nữa nhé. | Nài nỉ | Đồng hồ vừa lùi |
| `c2_09_ha` | Hạ An | Ơ… ban nãy muộn hơn rồi cơ mà? | Ngơ ngác | Nhìn điện thoại, giờ đã lùi |
| `c2_10_ha` | Hạ An | Bọn nó không muốn cho mình về. | Lạnh gáy | Hiểu sai ý bọn trẻ |
| `c2_11_tre` | Bọn trẻ | Chưa sáng đâu, chị đừng lo. | Trấn an | Khi người chơi chưa mất mạng nào |
| `c2_12_ha` | Hạ An | Sắp sáng rồi. | Gấp | Từ lần bị bắt thứ tư |
| `c2_13_ha` | Hạ An | Vẫn 0 giờ à? Hay điện thoại hỏng rồi? | Ngờ ngợ | Chưa bị bắt lần nào, giờ đứng im |
| `c2_14_ha` | Hạ An | Chỉ nhắn được cho mỗi sếp. Còn lại không số nào gọi được. | Ngờ vực | Có sóng ở cửa sổ sảnh, chỉ liên lạc được với sếp |

### Chương 3
| Mã | Ai | Lời | Cảm xúc | Cách đọc |
|---|---|---|---|---|
| `c3_01_ha` | Hạ An | Nhóm máu… cân nặng… giá tiền? | Không tin nổi | Chữ cuối gần như mất tiếng |
| `c3_02_ha` | Hạ An | Đây đâu phải hồ sơ nhận nuôi. | Ghê sợ | Rất khẽ |
| `c3_03_ha` | Hạ An | Lão… không ra khỏi hàng rào được. | Nhận ra | Còn thở dốc |
| `c3_04_ha` | Hạ An | Ta không cứu được ông ấy. Ta chỉ xin ông ấy ráng đợi. | Đọc chậm | Đọc ghi chép ông Phả, giọng mềm đi |

### Chương 4
| Mã | Ai | Lời | Cảm xúc | Cách đọc |
|---|---|---|---|---|
| `c4_01_ha` | Hạ An | Mấy dấu tay này hướng lên trên. | Bừng tỉnh | Giọng nghề nghiệp trở lại |
| `c4_02_ha` | Hạ An | Lửa cháy ở trên cơ mà. Ông chạy lên đấy làm gì? | Day dứt | Lần đầu gọi là "ông", không phải "lão" |
| `c4_03_ti` | Tí | Người lớn nói dối. | Lì, giận | Trẻ con, không gằn giọng |
| `c4_04_ti` | Tí | Ông dặn phải nghe đủ ba tiếng chuông mới được ra. | Nghiêm túc | Như đọc luật chơi |
| `c4_05_ti` | Tí | Chị có mệt không? | Quan tâm | Hỏi thật. Hạ An lặng đi, không trả lời được ngay |
| `c4_06_ha` | Hạ An | Khoan! Cháu có chìa khóa đây này! | Hét, liều | Câu to nhất của cô trong cả game |
| `c4_07_ha` | Hạ An | Ông ơi, cháu lấy được chìa cho ông rồi đây. | Vỡ ra | Run, nói như dỗ dành |
| `c4_08_ha` | Hạ An | Ông bảo đợi ông. | Nghẹn | Đọc chữ phấn; ngắt sau "đợi" |
| `c4_09_ha` | Hạ An | Ông cứ tưởng mình là người của trại. | Hiểu ra | Gần như không thành tiếng |

### Chương 5
| Mã | Ai | Lời | Cảm xúc | Cách đọc |
|---|---|---|---|---|
| `c5_01_gd` | Giám đốc | Đốt cho sạch. Lần này đừng để sót cái gì. | Lạnh, bình thản | Như giao việc vặt |
| `c5_02_gd` | Giám đốc | Con bé nhà báo đâu? Quân bảo nó vẫn còn trên này. | Khó chịu | Từ xa, vọng lại |
| `c5_03_hai` | Hải | Đừng, ông ơi! Ngoài kia có người! | Van xin | Trong phim, hụt hơi, không phải sợ ông mà sợ người ngoài cổng |
| `c5_04_ha` | Hạ An | Tiếng chuông… Cứ đi theo tiếng chuông. | Quyết tâm | Ho vì khói |

### Chương 6
| Mã | Ai | Lời | Cảm xúc | Cách đọc |
|---|---|---|---|---|
| `c6_01_ha` | Hạ An | Dấu tay ở cầu thang hướng lên trên. Ông không hề bỏ chạy. | Run mà rõ | Đọc như đọc bài báo |
| `c6_02_ha` | Hạ An | Hồ sơ của trại ghi giá từng đứa trẻ. Kẻ ác là bọn họ, không phải ông. | Giận | Chắc dần |
| `c6_03_ha` | Hạ An | Lúc ông đặt anh Hải xuống, anh ấy vẫn còn sống. | Biết ơn | Nhìn thẳng vào ông |
| `c6_04_ha` | Hạ An | Bọn trẻ vẫn đợi ông. Còn ông thì đã quay lại lấy chìa. | Nghẹn | Nghỉ dài trước câu sau |
| `c6_05_ha` | Hạ An | Ông tên là Trần Văn Khang. | Trang trọng | Chậm, rõ từng chữ. **Câu quan trọng nhất game** |
| `c6_06_ha` | Hạ An | Ông không giết ai cả. | Dịu | Như báo tin cho người thân |
| `c6_07_tre` | Bọn trẻ | Ông ơi! Mình về được chưa ạ? | Hồn nhiên | Một bé nói, ba bé cười. Không vang, không ma quái |

### Cuộc gọi lúc 7:40
| Mã | Ai | Lời | Cảm xúc | Cách đọc |
|---|---|---|---|---|
| `c7_01_sep` | Sếp Quân | Tôi xem tin rồi. Cháy sạch rồi chứ gì. Thế càng hay. | Hài lòng | Lần đầu nghe giọng ông ta. Thong thả, như bàn giá |
| `c7_02_sep` | Sếp Quân | Cô viết thế này cho tôi. Ông già Noel hiện về, nhận là đã giết bốn đứa trẻ. Chính mắt cô thấy. | Ra lệnh | Đọc như đọc chính tả |
| `c7_03_ha` | Hạ An | Ông ấy không giết ai cả. Tôi có bằng chứng. | Mệt mà cứng | Lần đầu xưng "tôi" với sếp, đáp lại việc ông ta đổi sang "tôi – cô" |
| `c7_04_sep` | Sếp Quân | Bằng chứng thì được mấy lượt đọc? | Cười | Cười trước rồi mới nói |
| `c7_05_sep` | Sếp Quân | Viết theo ý tôi thì cô lên trưởng ban, viện phí của mẹ cô tòa soạn lo. Không thì mai khỏi đi làm. | Mua bán | Đều giọng ở cả hai vế |
| `c7_06_sep` | Sếp Quân | Người chết có kiện được ai đâu. Tám giờ nhé. | Lạnh | Tắt máy ngay sau chữ "giờ" |

### Ba kết thúc
| Mã | Ai | Lời | Cảm xúc | Cách đọc |
|---|---|---|---|---|
| `c8_01_gd` | Giám đốc | Xong rồi đấy, anh Quân. | Bình thản | Kết C. Nói vào điện thoại |
| `c8_02_me` | Mẹ | An à… hôm nay con có về không? Mẹ đợi được. | Lo mà giấu | Kết C. Tin thoại, điện thoại nằm trong tuyết |
| `c8_03_me` | Mẹ | Chuyện con viết… có thật không? | Hiền, dò hỏi | Kết A. An không trả lời |
| `c8_04_me` | Mẹ | Mẹ đọc cuốn sổ của con rồi. Tiền này mẹ không tiêu được đâu. | Buồn, không trách | Kết A. Tin thoại |
| `c8_05_me` | Mẹ | Mẹ về trước đây. Lần này… mẹ không đợi được nữa, An ạ. | Dịu, dứt khoát | Kết A. Lần duy nhất câu "đợi được" bị lật lại |
| `c8_06_ha` | Hạ An | Mẹ ơi… con mất việc rồi. | Buông xuống | Kết B. Lần đầu không giấu |
| `c8_07_me` | Mẹ | Ừ. Lại đây với mẹ. | Bình yên | Không ngạc nhiên, mẹ biết từ lâu |
| `c8_08_me` | Mẹ | Thế là cũng có người đợi được rồi. | Xúc động, mỉm cười | Câu thoại cuối cùng của game |

## 4. Âm không lời cần thu
| Ai | Âm |
|---|---|
| Hạ An | Thở nhẹ, thở dốc, nín thở, giật mình, ho khói, sụt sịt, tiếng gắng sức khi kéo tủ (mỗi loại 4–5 kiểu) |
| Mẹ | Ho nhẹ, thở dài, cười khẽ |
| Bọn trẻ | Khóc nức nở khoảng 8 giây, nấc giữa chừng. Đang dùng tiếng máy tạo `khoc.wav`, cần thay |
| Ông Khang | Thở nặng sau mặt nạ, một tiếng thở ra dài khi thấy chìa khóa |
| Bọn trẻ | Cười xa, chân chạy, "suỵt" |
| Chuông | Xa, gần, dồn dập, dẫn đường, và **một tiếng ấm** cho cảnh cuối |

## 5. Thu và xử lý
- WAV, 48 kHz, 24 bit, mono. Phòng nhỏ có chăn, rèm; micro cách miệng khoảng 15 cm.
- Thu 5 giây im lặng ở mỗi buổi để lọc nhiễu. Mỗi câu ít nhất 3 bản.
- Thu theo thứ tự truyện để cảm xúc tăng dần. Riêng câu hét để cuối buổi.

| Loại | Xử lý |
|---|---|
| Nội tâm | Gần, khô, không vang |
| Tin thoại của mẹ | Cắt trầm và cao cho giống điện thoại, thêm tiếng máy bệnh viện rất nhỏ |
| Radio | Hẹp dải, nhiễu sóng |
| Phim của Hải | Rè nhẹ, tiếng gió, vọng ngoài trời |
| Bọn trẻ | Sạch, không vang ma quái |

## 6. Dùng giọng AI cho bản thử
- Chỉ để canh nhịp. Lưu ở `am_thanh/voice_thu/`, bản thật ở `am_thanh/voice/`, trùng tên để thay là chạy.
- Đưa cột **Lời** cho công cụ đọc, dùng cột **Cảm xúc** để chọn kiểu diễn. Dùng một giọng cố định cho mỗi vai.
- Nghe lại lỗi hay gặp: đọc sai dấu, ngắt sai chỗ dấu "…", đọc quá đều.
- Nếu giữ giọng AI khi phát hành: kiểm tra gói đang dùng cho phép thương mại, và khai báo nội dung AI trên Steam.
- Không nhân bản giọng người khác khi chưa có đồng ý.

## 7. Theo dõi thu
| Mã | Người thu | Ngày | Bản chọn | Cần thu lại vì |
|---|---|---|---|---|
