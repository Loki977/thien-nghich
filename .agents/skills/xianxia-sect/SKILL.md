---
name: xianxia-sect
description: "Dùng khi thiết kế gia nhập môn phái, nhiệm vụ tông môn, chức vị và quyền hạn trong game tu tiên Godot 4. Hỗ trợ thiết kế, triển khai GDScript và kiểm thử."
---

# Tông môn và cống hiến

## Trước khi làm

Đọc project.godot và tìm mã đang quản lý tông môn. Kiểm tra phiên bản Godot, cấu trúc scene và quy ước lưu dữ liệu. Nếu yêu cầu chỉ là thiết kế, trả bảng quy tắc và ca thử. Nếu có yêu cầu lập trình, sửa trong hệ thống sẵn có, tránh tạo thêm Autoload trùng chức năng.

## Dữ liệu cần đối chiếu

tông môn, sect_id, member_id, rank_id, reputation, contribution, contract_id. Dùng ID ổn định để liên kết dữ liệu. Tách cấu hình dùng chung khỏi trạng thái thay đổi theo lượt chơi. Các số ở ví dụ chỉ dùng cho bản thử.

## Quy trình

1. Tạo bảng quyền theo chức vị cho kho, tàng kinh các và nhận nhiệm vụ. Kiểm tra ở lớp xử lý lệnh ngay cả khi nút UI đã ẩn.
2. Tách uy vọng tích lũy dùng xét thăng cấp khỏi điểm cống hiến có thể tiêu. Ghi biến động theo ID nhiệm vụ, từ chối nhận thưởng lặp.
3. Mô hình hóa nhiệm vụ theo chuỗi mở → đã nhận → đủ điều kiện → đã trả thưởng. Chốt chính sách quá hạn và rời môn trước khi giao.
4. Khi rời tông môn, thu hồi quyền, hủy nhiệm vụ theo quy tắc và cập nhật quan hệ NPC. Giữ lịch sử theo môn để tránh nhận lại thưởng nhập môn.

## Ví dụ và kết quả mong đợi

Ngoại môn có 80 uy vọng và 30 cống hiến. Giao nhiệm vụ +20 cho cả hai, mua sách giá 40. Còn 10 cống hiến và 100 uy vọng, đủ ngưỡng xét nội môn 100.

## Kiểm tra trước khi bàn giao

Kiểm tra giao hai lần, rời môn khi đang mở kho, quay lại môn cũ và hai thành viên tranh một nhiệm vụ độc quyền.

Báo cáo đường dẫn đã thay đổi, kết quả mong đợi so với quan sát và những bước chưa chạy được. Khi thay đổi cấu trúc save, kiểm tra cả một bản lưu cũ.

## Yêu cầu mẫu

> Dùng $xianxia-sect thiết kế ngoại môn, nội môn và chân truyền với bảng quyền.
