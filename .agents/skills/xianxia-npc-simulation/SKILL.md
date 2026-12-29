---
name: xianxia-npc-simulation
description: "Dùng khi xây dựng NPC tự tu luyện, giao dịch, kết bạn, kết thù và chọn mục tiêu trong game tu tiên Godot 4. Hỗ trợ thiết kế, triển khai GDScript và kiểm thử."
---

# Mô phỏng tu sĩ và quan hệ NPC

## Trước khi làm

Đọc project.godot và tìm mã đang quản lý hồ sơ NPC. Kiểm tra phiên bản Godot, cấu trúc scene và quy ước lưu dữ liệu. Nếu yêu cầu chỉ là thiết kế, trả bảng quy tắc và ca thử. Nếu có yêu cầu lập trình, sửa trong hệ thống sẵn có, tránh tạo thêm Autoload trùng chức năng.

## Dữ liệu cần đối chiếu

hồ sơ NPC, npc_id, needs, traits, relations, goal_id, location_id, next_tick. Dùng ID ổn định để liên kết dữ liệu. Tách cấu hình dùng chung khỏi trạng thái thay đổi theo lượt chơi. Các số ở ví dụ chỉ dùng cho bản thử.

## Quy trình

1. Giữ hồ sơ độc lập với Node3D. Tạo hiện thân khi gần người chơi và ghi kết quả vào hồ sơ trước khi chuyển sang mô phỏng xa.
2. Loại hành động bất khả thi trước khi chấm điểm. Dùng nhu cầu, tính cách, rủi ro và chi phí đi lại. Phá hòa theo ID ổn định và thêm ngưỡng đổi mục tiêu để tránh dao động.
3. Lưu quan hệ có hướng theo cặp NPC. Ghi sự kiện có ID, người chứng kiến, biến động thiện cảm và thời hạn. Chỉ áp dụng một lần.
4. NPC xa đặt lịch cho xianxia-world-simulation. Khi chuyển chế độ, hủy tác vụ trùng. Dùng giao dịch chung cho mua bán và vật phẩm có hạn.

## Ví dụ và kết quả mong đợi

Tu sĩ thiếu thuốc chấm mua thuốc 90, hái thuốc 65, bế quan 40. Nếu hết tiền và đường đi an toàn, chọn hái thuốc. Nếu đường bị chặn, chọn bế quan.

## Kiểm tra trước khi bàn giao

Cho hai NPC tranh một cây thuốc, chuyển xa sang gần giữa chuyến đi, tải lại và so lịch sử. NPC đã chết không được tiếp tục giao dịch.

Báo cáo đường dẫn đã thay đổi, kết quả mong đợi so với quan sát và những bước chưa chạy được. Khi thay đổi cấu trúc save, kiểm tra cả một bản lưu cũ.

## Yêu cầu mẫu

> Dùng $xianxia-npc-simulation cho ba tu sĩ cạnh tranh một cây linh thảo.
