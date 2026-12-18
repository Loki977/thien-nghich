---
name: wuxia-hd2d-art
description: Dùng khi dựng cảnh HD-2D, sprite, ánh sáng, camera hoặc VFX trong Thiên Nghịch. Phân biệt với thiết kế đường đi giữa các vùng.
---

# Thiên Nghịch · Mỹ thuật HD-2D

Đọc hướng dẫn dự án, tiến độ và dữ liệu hiện có trước khi sửa. Theo engine của phiên bản đang làm. Nếu chưa có dự án chạy được, phân biệt đề xuất với kết quả đã kiểm chứng.

Chọn một khung hình kiểm chuẩn có nhân vật đứng cạnh cửa, cây che một phần và mặt nước. Ghi kích thước sprite, điểm neo bàn chân, chiều cao thế giới, góc camera và độ phân giải gốc để các cảnh dùng chung tỷ lệ.

Trong Godot 4, thử Camera3D trực giao, AnimatedSprite3D lọc nearest, billboard khóa trục Y nếu góc nhìn phù hợp. Tính pixel_size từ chiều cao nhân vật theo mét chia số pixel phần thân. Kiểm tra độ nghiêng và điểm tiếp đất trước khi dùng chung cho mọi hướng.

Tách bóng tiếp xúc, vật che và hiệu ứng trong suốt. Kiểm tra alpha cut và depth trước khi tăng render priority. Đặt vệt kiếm theo hướng ra đòn, tách thời điểm gây sát thương khỏi thời lượng hạt.

Đi chéo qua cầu và sau mái ở hai độ phân giải. Kiểm tra rung viền, xuyên nền, che UI, chuyển hướng và độ rõ vùng nguy hiểm. Chỉ đánh giá hình ảnh trong bản chạy có cửa sổ. Ghi rõ asset tạm và nguồn sử dụng.

Khi sửa game Godot, chạy kiểm tra liên quan với --headless --path trên thư mục chứa project.godot, kiểm tra mã thoát và lỗi script trong log. Với thay đổi tương tác, chạy bản có cửa sổ để kiểm tra nếu có thể. Báo bằng tiếng Việt phần đã thử và phần còn thiếu.
