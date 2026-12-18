---
name: wuxia-world-building
description: Dùng khi xây bản đồ, liên kết vùng, môn phái, tuyến di chuyển và lịch NPC của Thiên Nghịch. Dùng wuxia-narrative cho nhánh hội thoại.
---

# Thiên Nghịch · Thế giới giang hồ

Đọc hướng dẫn dự án, tiến độ và dữ liệu hiện có trước khi sửa. Theo engine của phiên bản đang làm. Nếu chưa có dự án chạy được, phân biệt đề xuất với kết quả đã kiểm chứng.

Lập đồ thị vùng bằng ID bền vững. Mỗi cổng lưu ID vùng đích, điểm xuất hiện, điều kiện, chiều đi và phương án thoát. Tách sơ đồ di chuyển khỏi cảnh trang trí. Trong Godot dùng Resource cho định nghĩa vùng, Marker3D cho điểm đến nếu cảnh 3D.

Với từng cụm dân cư, gắn hoạt động, tài nguyên, thế lực và xung đột có tác động tới người chơi. Lịch NPC lưu theo thời gian thế giới và ID, ưu tiên trạng thái đồng đội hoặc nhiệm vụ để tránh sinh hai bản thể.

Duyệt từ điểm đầu với tập cờ ban đầu, rồi sau từng mở khóa. Phát hiện chìa khóa nằm sau chính cửa bị khóa, cổng thiếu điểm đích, đường một chiều không có lối thoát. Test quay lại sau tải save, đổi ngày và tuyển NPC. Kiểm tra vị trí xuất hiện không kích hoạt lại cổng ngay.

Khi sửa game Godot, chạy kiểm tra liên quan với --headless --path trên thư mục chứa project.godot, kiểm tra mã thoát và lỗi script trong log. Với thay đổi tương tác, chạy bản có cửa sổ để kiểm tra nếu có thể. Báo bằng tiếng Việt phần đã thử và phần còn thiếu.
