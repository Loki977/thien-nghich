---
name: xianxia-world-simulation
description: "Dùng khi tổ chức lịch sự kiện, bế quan dài ngày, tuổi thọ và mô phỏng vùng xa trong game tu tiên Godot 4. Hỗ trợ thiết kế, triển khai GDScript và kiểm thử."
---

# Thời gian, tuổi thọ và biến động thế giới

## Trước khi làm

Đọc project.godot và tìm mã đang quản lý đồng hồ thế giới. Kiểm tra phiên bản Godot, cấu trúc scene và quy ước lưu dữ liệu. Nếu yêu cầu chỉ là thiết kế, trả bảng quy tắc và ca thử. Nếu có yêu cầu lập trình, sửa trong hệ thống sẵn có, tránh tạo thêm Autoload trùng chức năng.

## Dữ liệu cần đối chiếu

đồng hồ thế giới, tick, event_id, due_tick, priority, actor_id, seed. Dùng ID ổn định để liên kết dữ liệu. Tách cấu hình dùng chung khỏi trạng thái thay đổi theo lượt chơi. Các số ở ví dụ chỉ dùng cho bản thử.

## Quy trình

1. Chọn đơn vị tick nguyên và định nghĩa lịch. Tính tuổi từ ngày sinh và thời gian thế giới. Tách đồng hồ game khỏi tốc độ khung hình.
2. Xếp hàng sự kiện theo due_tick, priority rồi event_id. Khi bế quan, nhảy tới sự kiện kế tiếp, cập nhật sản lượng của khoảng vừa qua rồi giải quyết sự kiện.
3. Khi có biến cố bắt buộc lựa chọn, dừng đúng tick và lưu thời gian bế quan còn lại. Giới hạn số sự kiện mỗi khung hình, giữ phần chưa xử lý trong hàng đợi.
4. Lưu tick, hàng đợi, bộ đếm ID và trạng thái ngẫu nhiên. Không cho sự kiện tự lặp vô hạn cùng tick. Hủy lịch cũ của NPC đã rời thế giới.

## Ví dụ và kết quả mong đợi

Bế quan từ ngày 10 đến ngày 40, có yêu thú tấn công ngày 18. Chỉ cộng 8 ngày và còn 22 ngày. Tiếp tục phải bỏ qua sự kiện đã xử lý.

## Kiểm tra trước khi bàn giao

So sánh 30 lần tiến một ngày với một lần tiến 30 ngày bằng cùng seed. Thử hết thọ trùng ngày giao dịch và lưu khi đang chờ quyết định.

Báo cáo đường dẫn đã thay đổi, kết quả mong đợi so với quan sát và những bước chưa chạy được. Khi thay đổi cấu trúc save, kiểm tra cả một bản lưu cũ.

## Yêu cầu mẫu

> Dùng $xianxia-world-simulation tạo lịch bế quan có thể bị gián đoạn bởi biến cố.
