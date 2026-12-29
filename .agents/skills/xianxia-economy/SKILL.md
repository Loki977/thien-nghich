---
name: xianxia-economy
description: "Dùng khi thiết kế giá vật phẩm, tiền tệ, cửa hàng, đấu giá hoặc kiểm tra lạm phát trong game tu tiên Godot 4. Hỗ trợ thiết kế, triển khai GDScript và kiểm thử."
---

# Linh thạch, chợ và đấu giá

## Trước khi làm

Đọc project.godot và tìm mã đang quản lý sổ giao dịch. Kiểm tra phiên bản Godot, cấu trúc scene và quy ước lưu dữ liệu. Nếu yêu cầu chỉ là thiết kế, trả bảng quy tắc và ca thử. Nếu có yêu cầu lập trình, sửa trong hệ thống sẵn có, tránh tạo thêm Autoload trùng chức năng.

## Dữ liệu cần đối chiếu

sổ giao dịch, tx_id, wallet_id, item_id, quantity, price, escrow, close_tick. Dùng ID ổn định để liên kết dữ liệu. Tách cấu hình dùng chung khỏi trạng thái thay đổi theo lượt chơi. Các số ở ví dụ chỉ dùng cho bản thử.

## Quy trình

1. Dùng đơn vị linh thạch nhỏ nhất dạng số nguyên. Xác định nguồn phát sinh, khoản tiêu hủy và chuyển tiền giữa các ví. Chặn số lượng âm và phép nhân vượt giới hạn.
2. Tính giá từ giá nền và tỷ lệ tồn kho so với mục tiêu. Kẹp hệ số giữa hai biên cấu hình, làm tròn nhất quán và hiển thị phí trước khi xác nhận.
3. Khóa vật phẩm khi niêm yết. Giữ tiền người dẫn đầu, hoàn người bị vượt trong cùng giao dịch. Với cùng người tăng giá chỉ giữ thêm phần chênh. Từ chối khi tick >= close_tick.
4. Khi chốt, chuyển vật phẩm, trả tiền người bán và ghi phí cùng tx_id. Nếu không có giá hợp lệ, hoàn vật phẩm. Tách ô nhận hàng khỏi sức chứa túi.

## Ví dụ và kết quả mong đợi

A đặt 100, B đặt 120. A được hoàn 100. Phí 5% khi chốt lấy 6, người bán nhận 114, B nhận vật phẩm. Tổng tiền lưu thông giảm 6 nếu phí bị tiêu hủy.

## Kiểm tra trước khi bàn giao

Kiểm tra hai lệnh cùng tick, tự nâng giá, người bán tự mua, thiếu tiền và tải lại lúc chốt. Đối chiếu số dư gồm cả tiền bị giữ.

Báo cáo đường dẫn đã thay đổi, kết quả mong đợi so với quan sát và những bước chưa chạy được. Khi thay đổi cấu trúc save, kiểm tra cả một bản lưu cũ.

## Yêu cầu mẫu

> Dùng $xianxia-economy triển khai đấu giá linh thạch có hoàn tiền và phí 5%.
