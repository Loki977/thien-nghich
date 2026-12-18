---
name: wuxia-game-balance
description: Dùng khi phân tích hoặc điều chỉnh sát thương, tăng trưởng, giá, tỷ lệ rơi và tài nguyên của Thiên Nghịch. Dùng wuxia-combat cho lỗi thực thi lệnh.
---

# Thiên Nghịch · Cân bằng game

Đọc hướng dẫn dự án, tiến độ và dữ liệu hiện có trước khi sửa. Theo engine của phiên bản đang làm. Nếu chưa có dự án chạy được, phân biệt đề xuất với kết quả đã kiểm chứng.

Đọc công thức đang chạy và bảng gốc. Ghi phiên bản, đơn vị, thứ tự làm tròn, giới hạn và giả định. So sánh cùng cấp, trang bị, ngân sách lượt và seed. Tách lỗi công thức khỏi thay đổi thiết kế.

Đo sát thương hữu hiệu trên lượt và trên nội lực, số lượt hạ địch, thời gian khống chế và tỷ lệ thắng. Với chiêu diện rộng, thử mục tiêu đơn và nhóm, trừ sát thương dư. Ví dụ 100 sát thương mỗi 3 lượt chỉ đạt trung bình 33,33 mỗi lượt khi không có đòn xen kẽ và chu kỳ đủ dài.

Theo dõi thu trừ chi theo giai đoạn, số trận để mua nâng cấp và vòng mua bán sinh lời vô hạn. Với rơi độc lập xác suất p cố định, xác suất chưa rơi sau n lần là (1-p)^n. Mô phỏng riêng khi có bảo hiểm.

Đối chiếu trước và sau bằng cùng tập kịch bản. Báo số mẫu, trung vị và phân vị 90 khi đủ dữ liệu. Thử biên 0, tối đa, miễn phí và cộng dồn. Không tự chốt mục tiêu khi chưa có số liệu.

Khi sửa game Godot, chạy kiểm tra liên quan với --headless --path trên thư mục chứa project.godot, kiểm tra mã thoát và lỗi script trong log. Với thay đổi tương tác, chạy bản có cửa sổ để kiểm tra nếu có thể. Báo bằng tiếng Việt phần đã thử và phần còn thiếu.
