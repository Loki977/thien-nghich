---
name: wuxia-narrative
description: Dùng khi viết hoặc triển khai hội thoại, lựa chọn, nhiệm vụ, quan hệ và kết cục trong Thiên Nghịch.
---

# Thiên Nghịch · Cốt truyện

Đọc hướng dẫn dự án, tiến độ và dữ liệu hiện có trước khi sửa. Theo engine của phiên bản đang làm. Nếu chưa có dự án chạy được, phân biệt đề xuất với kết quả đã kiểm chứng.

Đọc thiết lập nhân vật và sự kiện đã chốt. Tách điều nhân vật biết khỏi thông tin người chơi biết. Viết lời thoại tiếng Việt nhất quán vai vế, xưng hô và động cơ. Đánh dấu nội dung mới đề xuất khi chưa được chốt.

Mỗi nút có ID ổn định, người nói, khóa văn bản, điều kiện đọc, lựa chọn, hiệu ứng và nút đích. Tách văn bản khỏi khóa save. Gắn hệ quả gần và xa cho quyết định quan trọng. Dùng trạng thái nhiệm vụ loại trừ nhau khi các nhánh xung đột.

Ghi chuyển bước và nhận thưởng cùng một giao dịch có ID chống nhận lại. Có nhánh dự phòng khi NPC rời đội. Duyệt nút không tới được, vòng lặp thiếu lối ra và nhánh không có lựa chọn hợp lệ.

Chạy thử mỗi kết thúc, từ chối rồi nhận lại, lưu trước quyết định và tải sau nhận thưởng. Đối chiếu cờ, thiện cảm, hành trang và nhật ký.

Khi sửa game Godot, chạy kiểm tra liên quan với --headless --path trên thư mục chứa project.godot, kiểm tra mã thoát và lỗi script trong log. Với thay đổi tương tác, chạy bản có cửa sổ để kiểm tra nếu có thể. Báo bằng tiếng Việt phần đã thử và phần còn thiếu.
