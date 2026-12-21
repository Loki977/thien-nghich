# Thiên Nghịch

Trong mỗi phiên làm việc với dự án, hãy chọn và sử dụng các skill phù hợp trong `.agents/skills/` ngay cả khi người dùng không nhắc tên. Đọc `SKILL.md` của từng skill đã chọn trước khi áp dụng. Nếu danh sách skill của phiên chưa cập nhật, đọc trực tiếp từ thư mục này.

- Dùng `using-agent-skills` và `using-superpowers` để xác định quy trình phù hợp. Ưu tiên các skill `wuxia-*` cho thiết kế game và kết hợp với skill Godot liên quan.
- Khi viết hoặc sửa mã, dùng `ponytail` để giữ thay đổi gọn. Khi sửa lỗi, dùng `systematic-debugging`. Kiểm tra kết quả theo `verification-before-completion`.
- Hai bản TDD là `test-driven-development` của Superpowers và `agent-test-driven-development` của Agent Skills. Chọn một bản phù hợp cho từng việc.
- Khi tìm hiểu kiến trúc, tra Graphify trước rồi đối chiếu mã tại dòng được chỉ ra. Xem `graphify-out/THIEN_NGHICH.md` để chọn điểm bắt đầu.

Các bản gốc nằm trong `tools/`. Chỉ nạp các skill liên quan đến yêu cầu hiện tại. Khi cần skill chưa có trong danh sách, tra trực tiếp `tools/awesome-gamedev-agent-skills-main/skills/`, `tools/agent-skills-hub-2.0.0/skills/` hoặc `tools/ai-game-dev-plugin-main/skills/`. Superpowers đã có trong `.agents/skills/`.

Từ thư mục gốc, chạy `.\graphify.cmd` để dùng Graphify CLI cục bộ. Bỏ qua `tools/` khi phân tích mã game. Mở `Sprite Sheet Creator.cmd` để chạy ứng dụng tại http://127.0.0.1:3040. Khóa fal.ai nằm trong biến môi trường `FAL_KEY` hoặc `tools/sprite-sheet-creator-master/.env.local` khi được cấu hình.

Kiểm tra độ mới bằng `.\tools\index_game.cmd --check` trước khi tra cứu. Nếu có thay đổi hoặc thiếu đồ thị, chạy `.\tools\index_game.cmd` để tạo lại. Dùng lệnh này sau khi sửa mã game vì bộ quét mặc định của Graphify không đọc GDScript. Chỉ thêm `--force` khi đã xác minh nguyên nhân số nút giảm.
