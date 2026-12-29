---
name: xianxia-combat
description: "Dùng khi lập trình thi triển pháp thuật, kiếm khí, tiêu hao linh lực hoặc xử lý trúng đòn trong game tu tiên Godot 4. Hỗ trợ thiết kế, triển khai GDScript và kiểm thử."
---

# Chiến đấu bằng công pháp và thần thông

## Trước khi làm

Đọc project.godot và tìm mã đang quản lý chiêu thức. Kiểm tra phiên bản Godot, cấu trúc scene và quy ước lưu dữ liệu. Nếu yêu cầu chỉ là thiết kế, trả bảng quy tắc và ca thử. Nếu có yêu cầu lập trình, sửa trong hệ thống sẵn có, tránh tạo thêm Autoload trùng chức năng.

## Dữ liệu cần đối chiếu

chiêu thức, cast_id, windup_ticks, active_ticks, recovery_ticks, qi_cost, target_id. Dùng ID ổn định để liên kết dữ liệu. Tách cấu hình dùng chung khỏi trạng thái thay đổi theo lượt chơi. Các số ở ví dụ chỉ dùng cho bản thử.

## Quy trình

1. Đọc mô hình chiến đấu hiện có. Với thời gian thực, tách chuẩn bị → phát chiêu → hồi chiêu động tác. Với theo lượt, dùng pha tương ứng của lượt. Quy định thời điểm có thể ngắt.
2. Xác thực mục tiêu, khoảng cách và linh lực. Giữ chi phí khi bắt đầu, trừ khi phát chiêu và hoàn phần giữ nếu bị ngắt trước đó. Tách thời gian chờ kỹ năng khỏi hoạt ảnh.
3. Trong cảnh 3D dùng Area3D và collision mask phù hợp. Khử trùng theo cast_id, target_id và chỉ số nhịp đánh. Với phi kiếm nhanh, kiểm tra đoạn đường giữa hai bước vật lý.
4. Tính sát thương cơ bản sau phòng thủ, gọi xianxia-five-elements một lần, áp dụng khiên rồi trừ máu. Phát sự kiện cho VFX sau khi chốt kết quả.

## Ví dụ và kết quả mong đợi

Phi kiếm có 2 nhịp, mỗi nhịp 30 sát thương sau kháng. Mục tiêu có khiên 20 và 100 máu, cuối chiêu còn 60 máu dù có hai hitbox.

## Kiểm tra trước khi bàn giao

Thử ngắt trước khi phát chiêu, mục tiêu chết giữa hai nhịp, trùng tín hiệu va chạm và thay đổi FPS. So sánh số lần trừ linh lực.

Báo cáo đường dẫn đã thay đổi, kết quả mong đợi so với quan sát và những bước chưa chạy được. Khi thay đổi cấu trúc save, kiểm tra cả một bản lưu cũ.

## Yêu cầu mẫu

> Dùng $xianxia-combat tạo phi kiếm hai nhịp, có thời gian vận khí và ngắt chiêu.
