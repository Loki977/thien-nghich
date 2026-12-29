---
name: xianxia-five-elements
description: "Dùng khi xây dựng hệ nguyên tố, kháng tính hoặc tương tác ngũ hành trong game tu tiên Godot 4. Hỗ trợ thiết kế, triển khai GDScript và kiểm thử."
---

# Tương sinh và tương khắc ngũ hành

## Trước khi làm

Đọc project.godot và tìm mã đang quản lý ngũ hành. Kiểm tra phiên bản Godot, cấu trúc scene và quy ước lưu dữ liệu. Nếu yêu cầu chỉ là thiết kế, trả bảng quy tắc và ca thử. Nếu có yêu cầu lập trình, sửa trong hệ thống sẵn có, tránh tạo thêm Autoload trùng chức năng.

## Dữ liệu cần đối chiếu

ngũ hành, attack_element, target_element, resistance, relation_multiplier. Dùng ID ổn định để liên kết dữ liệu. Tách cấu hình dùng chung khỏi trạng thái thay đổi theo lượt chơi. Các số ở ví dụ chỉ dùng cho bản thử.

## Quy trình

1. Khai báo chu trình sinh Mộc → Hỏa → Thổ → Kim → Thủy → Mộc và khắc Mộc → Thổ → Thủy → Hỏa → Kim → Mộc. Dùng bảng tra có hướng.
2. Phân biệt hành đòn đánh với hành của mục tiêu. Đề xuất chỉ dùng tương sinh cho kỹ năng hỗ trợ và tương khắc cho tấn công. Cho phép vô thuộc tính nhận hệ số 1.
3. Tách hàm tra quan hệ thuần khỏi hàm tính sát thương. Áp dụng hệ số đúng một lần trước kháng, giới hạn kháng theo luật dự án và làm tròn ở cuối.
4. Với đòn đa hệ, chuẩn hóa trọng số, tính từng phần rồi cộng. Xuất giải thích từng hệ số cho giao diện xem trước.

## Ví dụ và kết quả mong đợi

100 sát thương Thủy lên Hỏa, khắc ×1,25 và kháng Thủy 20% cho 100 sát thương. Chiều ngược lại với hệ số trung tính và cùng kháng cho 80.

## Kiểm tra trước khi bàn giao

Lập ma trận 5×5. Xác nhận 5 cặp sinh, 5 cặp khắc và 5 cặp đồng hành. Thử vô thuộc tính, tổng trọng số bằng 0 và kháng tối đa.

Báo cáo đường dẫn đã thay đổi, kết quả mong đợi so với quan sát và những bước chưa chạy được. Khi thay đổi cấu trúc save, kiểm tra cả một bản lưu cũ.

## Yêu cầu mẫu

> Dùng $xianxia-five-elements viết hàm tra ngũ hành và kiểm thử đủ 25 cặp.
