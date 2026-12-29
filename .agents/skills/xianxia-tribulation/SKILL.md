---
name: xianxia-tribulation
description: "Dùng khi thiết kế độ kiếp, cảnh báo sét, khảo nghiệm tâm ma hoặc khôi phục lần đột phá trong game tu tiên Godot 4. Hỗ trợ thiết kế, triển khai GDScript và kiểm thử."
---

# Thiên kiếp và tâm ma

## Trước khi làm

Đọc project.godot và tìm mã đang quản lý thiên kiếp. Kiểm tra phiên bản Godot, cấu trúc scene và quy ước lưu dữ liệu. Nếu yêu cầu chỉ là thiết kế, trả bảng quy tắc và ca thử. Nếu có yêu cầu lập trình, sửa trong hệ thống sẵn có, tránh tạo thêm Autoload trùng chức năng.

## Dữ liệu cần đối chiếu

thiên kiếp, attempt_id, phase, wave_index, target_cell, impact_tick, resolved. Dùng ID ổn định để liên kết dữ liệu. Tách cấu hình dùng chung khỏi trạng thái thay đổi theo lượt chơi. Các số ở ví dụ chỉ dùng cho bản thử.

## Quy trình

1. Nhận một lần thử từ xianxia-cultivation. Xác định số đợt, phạm vi an toàn và điều kiện thắng thua. Ghi seed và danh sách vùng sét đã chọn.
2. Tách cảnh báo, đánh xuống và nghỉ. Khóa vị trí lúc cảnh báo, dùng cùng tọa độ cho dấu báo và vùng sát thương. Có biểu tượng dễ đọc khi tắt chớp sáng.
3. Tâm ma dùng lựa chọn có hậu quả rõ ràng, lưu lựa chọn trước khi chuyển pha. Nếu cho phép lưu giữa đợt, lưu tick còn lại và danh sách đòn đã xử lý.
4. Chốt một kết quả duy nhất. Quy định ưu tiên khi đòn cuối và tử vong cùng tick. Dọn vùng sát thương và trả kết quả về hệ tu luyện để xử lý cảnh giới.

## Ví dụ và kết quả mong đợi

Ba đợt sét cách nhau 120 tick, báo trước 60 tick. Bắt đầu báo ở tick 0, đánh ở 60, 180 và 300. Tải tại tick 170 còn 10 tick trước đòn thứ hai.

## Kiểm tra trước khi bàn giao

Kiểm tra tạm dừng, tải ngay sau sét, chết ở tick 300 và tín hiệu kết thúc lặp. Không cấp cảnh giới từ cả hai hệ.

Báo cáo đường dẫn đã thay đổi, kết quả mong đợi so với quan sát và những bước chưa chạy được. Khi thay đổi cấu trúc save, kiểm tra cả một bản lưu cũ.

## Yêu cầu mẫu

> Dùng $xianxia-tribulation làm ba đợt lôi kiếp có cảnh báo và chế độ giảm nhấp nháy.
