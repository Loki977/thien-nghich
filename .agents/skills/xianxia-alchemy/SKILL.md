---
name: xianxia-alchemy
description: "Dùng khi thiết kế công thức đan dược, lò luyện, dược liệu và xác suất thành đan trong game tu tiên Godot 4. Hỗ trợ thiết kế, triển khai GDScript và kiểm thử."
---

# Luyện đan và đan phương

## Trước khi làm

Đọc project.godot và tìm mã đang quản lý đan phương. Kiểm tra phiên bản Godot, cấu trúc scene và quy ước lưu dữ liệu. Nếu yêu cầu chỉ là thiết kế, trả bảng quy tắc và ca thử. Nếu có yêu cầu lập trình, sửa trong hệ thống sẵn có, tránh tạo thêm Autoload trùng chức năng.

## Dữ liệu cần đối chiếu

đan phương, recipe_id, ingredients, furnace_id, heat, batch_id, finish_tick, outcome. Dùng ID ổn định để liên kết dữ liệu. Tách cấu hình dùng chung khỏi trạng thái thay đổi theo lượt chơi. Các số ở ví dụ chỉ dùng cho bản thử.

## Quy trình

1. Gộp nguyên liệu trùng ID trước khi kiểm tra kho. Xác thực số lượng dương, phẩm cấp lò, nhiên liệu và quyền sử dụng công thức.
2. Tạo mẻ có ID riêng, chuyển nguyên liệu vào vùng giữ chỗ trong cùng giao dịch. Ghi tick hoàn thành và kết quả rút ngẫu nhiên một lần từ seed của mẻ.
3. Tách xác suất thành công khỏi phẩm cấp. Ví dụ dùng p = clamp(base + bonus - heat_penalty, 0, 1). Với r thuộc [0,1), thành công khi r < p.
4. Khi kết thúc, tiêu nguyên liệu đã giữ, chuyển đan hoặc phế phẩm vào ô nhận. Cho phép nhận sau nếu đầy túi. Chỉ hủy theo chính sách hoàn trả đã hiển thị.

## Ví dụ và kết quả mong đợi

Một mẻ cần 2 Linh Thảo và 1 Thanh Diệp. Với base 0,70, bonus 0,10 và phạt 0,05, p là 0,75. Khi r = 0,75 mẻ thất bại.

## Kiểm tra trước khi bàn giao

Thử hai lò cùng lấy nguyên liệu cuối, thiếu một cây, tải giữa mẻ, túi đầy và bấm nhận liên tục. Đếm vật phẩm trước và sau.

Báo cáo đường dẫn đã thay đổi, kết quả mong đợi so với quan sát và những bước chưa chạy được. Khi thay đổi cấu trúc save, kiểm tra cả một bản lưu cũ.

## Yêu cầu mẫu

> Dùng $xianxia-alchemy làm lò luyện Tụ Khí Đan hỗ trợ lưu giữa mẻ.
