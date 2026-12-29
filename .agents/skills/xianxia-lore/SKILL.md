---
name: xianxia-lore
description: "Dùng khi viết truyền thuyết, hội thoại phân nhánh, nhiệm vụ hoặc kỳ ngộ tu tiên trong game tu tiên Godot 4. Hỗ trợ thiết kế, triển khai GDScript và kiểm thử."
---

# Thế giới quan, kỳ ngộ và cốt truyện

## Trước khi làm

Đọc project.godot và tìm mã đang quản lý hồ sơ thế giới. Kiểm tra phiên bản Godot, cấu trúc scene và quy ước lưu dữ liệu. Nếu yêu cầu chỉ là thiết kế, trả bảng quy tắc và ca thử. Nếu có yêu cầu lập trình, sửa trong hệ thống sẵn có, tránh tạo thêm Autoload trùng chức năng.

## Dữ liệu cần đối chiếu

hồ sơ thế giới, fact_id, faction_id, speaker_id, quest_state, flags, reward_id. Dùng ID ổn định để liên kết dữ liệu. Tách cấu hình dùng chung khỏi trạng thái thay đổi theo lượt chơi. Các số ở ví dụ chỉ dùng cho bản thử.

## Quy trình

1. Đọc thuật ngữ và mốc thời gian đã có. Lập bảng sự thật, người biết, lời đồn và điều chưa xác định. Đánh dấu chi tiết mới là đề xuất nếu chưa được duyệt.
2. Tạo kỳ ngộ có động cơ cho từng phe, dấu hiệu báo trước, ít nhất hai lựa chọn có đánh đổi và một đường thoát khi thiếu vật phẩm hoặc NPC vắng mặt.
3. Ánh xạ mỗi nhánh sang ID hội thoại, điều kiện, thay đổi cờ và hậu quả dài hạn. Tách nội dung tiếng Việt khỏi ID để hỗ trợ dịch. Chặn phần thưởng lặp bằng reward_id.
4. Duyệt đồ thị từ điểm vào tới từng kết thúc, phát hiện vòng lặp không có lối thoát và đối thoại tiết lộ điều nhân vật chưa biết. Giữ giọng xưng hô theo vai vế.

## Ví dụ và kết quả mong đợi

Nhặt ngọc giản ở khe núi. Trả sư môn được tín nhiệm nhưng mất bí thuật. Giữ lại mở nhiệm vụ giải mã. Nếu trưởng lão đã mất, cho phép giao qua bia truyền thừa.

## Kiểm tra trước khi bàn giao

Thử cả hai nhánh, bỏ giữa chừng rồi quay lại và NPC chủ chốt vắng mặt. Cờ đã trả và đang giữ không thể cùng đúng.

Báo cáo đường dẫn đã thay đổi, kết quả mong đợi so với quan sát và những bước chưa chạy được. Khi thay đổi cấu trúc save, kiểm tra cả một bản lưu cũ.

## Yêu cầu mẫu

> Dùng $xianxia-lore viết kỳ ngộ ngọc giản thất lạc kèm bảng cờ và lời thoại tiếng Việt.
