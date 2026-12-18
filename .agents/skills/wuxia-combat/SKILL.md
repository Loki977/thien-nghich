---
name: wuxia-combat
description: Dùng khi thiết kế hoặc sửa chiến đấu theo ô, AI đối thủ, lượt, nội lực, hiệu ứng võ học của Thiên Nghịch. Chuyển bài toán chỉnh thông số tổng thể sang wuxia-game-balance.
---

# Thiên Nghịch · Chiến đấu

Đọc hướng dẫn dự án, tiến độ và dữ liệu hiện có trước khi sửa. Theo engine của phiên bản đang làm. Nếu chưa có dự án chạy được, phân biệt đề xuất với kết quả đã kiểm chứng.

Tách trạng thái trận đấu khỏi Node hiển thị. Mô hình hóa lệnh bằng ID người đánh, chiêu, ô đích, hướng và lượt. Dùng Vector2i cho ô và một phép đổi ô sang tọa độ thế giới. Chốt khoảng cách, luật đi chéo, tầm nhìn và vật cản theo thiết kế.

Dùng cùng hàm truy vấn ô hợp lệ cho AI, UI và thực thi. Kiểm tra lại người đánh còn sống, ô bị chiếm, nội lực và hồi chiêu ngay trước khi trừ phí một lần. Tính vùng trúng theo hướng, loại mục tiêu trùng, xử lý hạ gục trước phản công. Giới hạn chuỗi phản đòn.

Định nghĩa lúc giảm thời hạn trạng thái. Nếu có hai chế độ, dùng chung xử lý lệnh, thay bộ lập lịch. Animation nhận danh sách sự kiện sau khi chốt trạng thái.

Test với seed cố định, ô biên, vật cản, thiếu 1 nội lực, mục tiêu chết trước lượt, nhấn đôi và bỏ qua animation. So sánh HP, phí, thứ tự sự kiện và lượt tiếp theo.

Khi sửa game Godot, chạy kiểm tra liên quan với --headless --path trên thư mục chứa project.godot, kiểm tra mã thoát và lỗi script trong log. Với thay đổi tương tác, chạy bản có cửa sổ để kiểm tra nếu có thể. Báo bằng tiếng Việt phần đã thử và phần còn thiếu.
