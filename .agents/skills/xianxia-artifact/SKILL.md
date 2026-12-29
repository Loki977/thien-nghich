---
name: xianxia-artifact
description: "Dùng khi tạo pháp bảo, cường hóa, khảm ngọc hoặc tính chỉ số trang bị trong game tu tiên Godot 4. Hỗ trợ thiết kế, triển khai GDScript và kiểm thử."
---

# Luyện khí và pháp bảo

## Trước khi làm

Đọc project.godot và tìm mã đang quản lý pháp bảo. Kiểm tra phiên bản Godot, cấu trúc scene và quy ước lưu dữ liệu. Nếu yêu cầu chỉ là thiết kế, trả bảng quy tắc và ca thử. Nếu có yêu cầu lập trình, sửa trong hệ thống sẵn có, tránh tạo thêm Autoload trùng chức năng.

## Dữ liệu cần đối chiếu

pháp bảo, template_id, instance_id, owner_id, level, affixes, sockets, durability. Dùng ID ổn định để liên kết dữ liệu. Tách cấu hình dùng chung khỏi trạng thái thay đổi theo lượt chơi. Các số ở ví dụ chỉ dùng cho bản thử.

## Quy trình

1. Tách Resource mẫu khỏi từng vật phẩm sở hữu. Mỗi bản có ID riêng, lưu luôn dòng thuộc tính đã rút để tránh đổi chỉ số khi tải.
2. Lập bảng phẩm cấp giới hạn số dòng, nhóm loại trừ và cấp tối đa. Bốc theo trọng số dương, dừng khi hết ứng viên hợp lệ.
3. Kiểm tra chủ sở hữu, khóa giao dịch và tài nguyên trước khi nâng. Ghi chi phí và kết quả cùng lúc, giữ ID gốc khi nâng cấp.
4. Tính lại chỉ số từ chỉ số gốc cộng các nguồn đang trang bị rồi nhân phần trăm. Gắn khóa nguồn theo instance_id để tháo đúng hiệu ứng.

## Ví dụ và kết quả mong đợi

Kiếm gốc 40 công, nâng 2 cấp mỗi cấp +5, ngọc +10% cho 55 công. Kiếm thứ hai cùng mẫu vẫn có 40 công.

## Kiểm tra trước khi bàn giao

Tháo lắp 10 lần, kiểm tra chỉ số không tăng dồn. Thử tháo ngọc khi đầy túi, vật phẩm đang đấu giá, cấp tối đa và tải lại sau nâng.

Báo cáo đường dẫn đã thay đổi, kết quả mong đợi so với quan sát và những bước chưa chạy được. Khi thay đổi cấu trúc save, kiểm tra cả một bản lưu cũ.

## Yêu cầu mẫu

> Dùng $xianxia-artifact tạo hai phi kiếm cùng mẫu có dòng thuộc tính độc lập.
