# Âm thanh 55 kỹ năng

Cả 33 chiêu chủ động, 22 nội tại và đòn thường của 12 vũ khí dùng kênh `SkillFX`. Chỉnh âm lượng bằng mục **Hiệu ứng** trong game. Nhạc, âm thanh môi trường và võ học cũ vẫn dùng đường phát riêng.

## Nhịp theo hành động

[Điều khiển chiêu](../hero/matrix_cast.gd) phát tiếng tụ khí theo thời gian lấy đà, để trống 0,10–0,16 giây trước khi ra chiêu nếu động tác đủ dài. Hủy chiêu sẽ dừng riêng tiếng tụ khí. Các đòn tức thời giữ nhịp đánh. Mỗi nhịp tiếp theo dùng mốc hoạt ảnh hoặc kết quả va chạm của [hệ chiến đấu](../hero/matrix_combat.gd).

| Chiêu | Âm thanh gắn với tình huống |
|---|---|
| Lưu Vân Tam Trảm | Ba nhát vung có cao độ khác nhau. Nhát cuối chỉ ngân khi trúng. Gõ vào mộc nhân phát tiếng gỗ. |
| Vạn Kiếm Quy Tông | Kim khí tụ lại, sáu đợt kiếm xé gió, đợt cuối nặng hơn và ngân dài. |
| Đại Băng Tiễn | Kéo dây, bật dây, tên chạm đích. Tiếng kết băng và tan băng đi theo trạng thái của mục tiêu. |
| Phượng Hoàng Vũ | Tiếng vỗ cánh và lửa cuộn lúc bay. Tiếng nổ theo va chạm, tàn lửa theo lúc lửa lan. |
| Thiên Trụy | Đá nghiến, gió lao xuống rồi trầm và đá vỡ ở hai nhịp tiếp đất. |
| Cửu Cung Lôi Trận | Vải cờ và kim loại rung, chín tiếng điện theo vị trí chín ô, sấm dồn ở nhịp tổng kích. |
| Hồi Xuân và Phạn Âm Chấn | Nước, lá và chuông nhỏ khi hồi máu. Ba tiếng chuông đồng trầm dần theo ba vòng sóng. |
| Phòng ngự và Linh Thú | [Khiên](../hero/matrix_defense.gd) có tiếng đỡ, phản, vỡ riêng. [Linh thú](../hero/linh_thu.gd) phát tiếng theo lúc phóng đạn, chạm đích, trăng giáng, rồng nện hoặc bổ nhào. |

Các chiêu đặt trên mặt nước bổ sung tiếng nước tại vị trí tác động. Nội tại chỉ lên tiếng khi kích hoạt. Các hiệu ứng dồn cùng lúc có giới hạn số lần phát.

## Chỉnh âm và đóng gói

- [Bảng âm thanh](../shock/skill_audio.gd) có `MOVES` theo thứ tự tụ, phát, từng nhịp, trúng, dư âm. `PASSIVES` đặt mẫu, mức dB và tốc độ phát cho nội tại. Độ lệch ngẫu nhiên là ±7% cao độ và ±8% biên độ. Mỗi lần phát chọn một trong ba biến thể, tránh lặp liền nhau.
- `finish` dùng cùng bậc cảnh giới với [hiệu ứng linh khí](../shock/qi_flow.gd). Dư âm tuyệt kỹ có bốn mức tối đa 0,39 / 0,69 / 1,10 / 1,68 giây. Lớp trầm tăng 1,55 dB mỗi bậc. Một số tuyệt kỹ kim khí có thêm tiếng chuông ở bậc cao nhất.
- Kênh hiệu ứng kỹ năng có tối đa 18 tiếng đồng thời và giới hạn đỉnh ở −5 dB trước thanh âm lượng. Âm tại mục tiêu dùng vị trí chiếu lên màn hình.
- [Tệp WAV](../audio/skill_foley.wav) là PCM mono 16 bit, 32 kHz. [Bảng vị trí](../audio/skill_foley.json) ghi khung bắt đầu và số khung mỗi biến thể. Ba biến thể cùng độ dài nằm liền nhau. Giữ `compress/mode=0`, giữ nguyên tần số và phần im lặng khi nhập WAV. Đóng gói cả chỉ mục JSON cùng dữ liệu game.
- Trên Godot 4.7.2, chạy `godot --headless --path . --script hero/check_weapon_audio.gd -- test offline` sau khi nhập tài nguyên. Thêm `record` để thu bảy chiêu vào `%TEMP%\skill-mix.wav`. Chạy `godot --audio-driver Dummy --path . --script hero/check_weapon_matrix.gd -- test offline hd` để kiểm tra cùng hoạt ảnh và bảng kỹ năng.

## Nguồn âm thanh

11 bản hiệu ứng tạo riêng bằng [OpenAI Sound](https://help.openai.com/en/articles/20001764-generating-sound-in-chatgpt-and-codex) gồm kiếm, băng, lửa, sét, đá, gỗ, đồng, gió, chuông, cung và nước. Các đoạn đã được cắt, lọc và phối với mẫu thu của Kenney. Không dùng nhạc hoặc giọng nói. [Điều khoản về đầu ra của OpenAI](https://openai.com/policies/terms-of-use/)

- [Impact Sounds 1.0 của Kenney](https://kenney.nl/assets/impact-sounds) gồm các mẫu Bell, Metal, Mining, Plate, Punch, Soft và Wood, các biến thể 000–002.
- [RPG Audio của Kenney Vleugels](https://kenney.nl/assets/rpg-audio) gồm cloth, creak, drawKnife và knifeSlice.

Đã đối chiếu tệp giấy phép đi kèm cả hai gói Kenney. Hai gói này dùng [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/), cho phép chỉnh sửa, phân phối và sử dụng thương mại. CC0 ở đây chỉ áp dụng cho mẫu gốc của Kenney.
