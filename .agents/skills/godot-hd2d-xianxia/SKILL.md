---
name: godot-hd2d-xianxia
description: "Dùng khi kết hợp pixel art với môi trường 3D, dựng camera góc nghiêng, xử lý che khuất hoặc hiệu ứng linh khí trong game tu tiên Godot 4. Hỗ trợ thiết kế, triển khai GDScript và kiểm thử."
---

# Dựng cảnh tiên hiệp HD-2D

## Trước khi làm

Đọc project.godot và tìm mã đang quản lý cảnh 3D. Kiểm tra phiên bản Godot, cấu trúc scene và quy ước lưu dữ liệu. Nếu yêu cầu chỉ là thiết kế, trả bảng quy tắc và ca thử. Nếu có yêu cầu lập trình, sửa trong hệ thống sẵn có, tránh tạo thêm Autoload trùng chức năng.

## Dữ liệu cần đối chiếu

cảnh 3D, kích thước sprite, pixel_size, độ phân giải đích, góc camera, renderer và ngân sách khung hình. Dùng ID ổn định để liên kết dữ liệu. Tách cấu hình dùng chung khỏi trạng thái thay đổi theo lượt chơi. Các số ở ví dụ chỉ dùng cho bản thử.

## Quy trình

1. Dựng Node3D chứa nền MeshInstance3D, ánh sáng, WorldEnvironment và CharacterBody3D có CollisionShape3D cùng AnimatedSprite3D. Đặt gốc tại chân, di chuyển trên XZ. Chỉ xoay phần hình về camera.
2. Thử Camera3D trực giao nghiêng khoảng 30° xuống mặt đất. Đặt billboard theo trục Y cho nhân vật đứng thẳng. Dùng lọc nearest cho sprite, kiểm tra tỉ lệ và rung khi lia chậm trước khi thêm hậu kỳ.
3. Với viền cứng, thử Alpha Cut trên SpriteBase3D để giảm lỗi sắp xếp trong suốt. Tách hào quang bán trong suốt thành lớp riêng. Kiểm tra nhân vật khi đi sau mái nhà, qua cầu và đứng trong sương.
4. Thêm từng lớp ánh sáng, bụi linh khí và sương. So sánh ảnh trước và sau, đo thời gian khung hình trên thiết bị đích. Giảm hạt và tắt hiệu ứng nặng trên cấu hình thấp. Giữ dấu báo đòn rõ ràng.

## Ví dụ và kết quả mong đợi

Sprite cao 48 px, pixel_size 0,025 và scale 1 cho chiều cao hình học 1,2 đơn vị. Với tâm ở giữa, nâng node hình 0,6 đơn vị nếu mép dưới đúng chân. Đo lại khi ảnh có đệm trong suốt.

## Kiểm tra trước khi bàn giao

Chạy ở 1280×720 và 1920×1080. Lia camera chéo, kiểm tra chân trượt, viền răng cưa, thứ tự che khuất và khả năng đọc dấu báo sét. Kiểm tra hình ảnh trong cửa sổ game, headless chỉ xác minh logic.

Báo cáo đường dẫn đã thay đổi, kết quả mong đợi so với quan sát và những bước chưa chạy được. Khi thay đổi cấu trúc save, kiểm tra cả một bản lưu cũ.

## Yêu cầu mẫu

> Dùng $godot-hd2d-xianxia dựng sân tông môn có nhân vật pixel, cầu đá, sương và linh khí.
