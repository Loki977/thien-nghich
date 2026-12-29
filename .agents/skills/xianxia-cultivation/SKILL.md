---
name: xianxia-cultivation
description: "Dùng khi thiết kế linh căn, tốc độ hấp thu linh khí, tích lũy tu vi hoặc đột phá trong game tu tiên Godot 4. Hỗ trợ thiết kế, triển khai GDScript và kiểm thử."
---

# Tu luyện và đột phá cảnh giới

## Trước khi làm

Đọc project.godot và tìm mã đang quản lý cảnh giới. Kiểm tra phiên bản Godot, cấu trúc scene và quy ước lưu dữ liệu. Nếu yêu cầu chỉ là thiết kế, trả bảng quy tắc và ca thử. Nếu có yêu cầu lập trình, sửa trong hệ thống sẵn có, tránh tạo thêm Autoload trùng chức năng.

## Dữ liệu cần đối chiếu

cảnh giới, realm_id, stage, exp, cap, root_permille, remainder, attempt_id. Dùng ID ổn định để liên kết dữ liệu. Tách cấu hình dùng chung khỏi trạng thái thay đổi theo lượt chơi. Các số ở ví dụ chỉ dùng cho bản thử.

## Quy trình

1. Xây bảng tầng có next_id, giới hạn, điều kiện vật phẩm và tuổi thọ thưởng. Kiểm tra vòng lặp và cho phép tầng cuối không có next_id.
2. Tính theo phút game nguyên. Cộng base_per_min × minutes × root_permille vào phần dư, lấy thương chia 1000 làm điểm và lưu phần dư. Chặn tại cap và xóa phần dư khi đã đầy.
3. Khi người chơi chọn đột phá, kiểm tra lại tu vi và đan dược. Khóa attempt_id, ghi trạng thái chờ, chuyển cho xianxia-tribulation nếu cần độ kiếp.
4. Chỉ xử lý một kết quả cho mỗi lần thử. Thành công đặt tầng mới và cấp thưởng một lần. Thất bại áp dụng mức hao hụt cấu hình. Hiển thị lý do nếu bị chặn.

## Ví dụ và kết quả mong đợi

Với 90/100 điểm, tốc độ 3 điểm/phút, hệ số 1250 và 3 phút, nhận 11 điểm trước giới hạn. Kết quả là 100/100, dư 0, chờ xác nhận đột phá.

## Kiểm tra trước khi bàn giao

So sánh chạy 3 phút một lần và 3 lần một phút. Thử tầng cuối, thiếu đan, tải lại khi chờ độ kiếp và tín hiệu thành công gửi hai lần.

Báo cáo đường dẫn đã thay đổi, kết quả mong đợi so với quan sát và những bước chưa chạy được. Khi thay đổi cấu trúc save, kiểm tra cả một bản lưu cũ.

## Yêu cầu mẫu

> Dùng $xianxia-cultivation tạo ba tầng Luyện Khí và điều kiện lên Trúc Cơ.
