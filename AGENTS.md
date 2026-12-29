# Thiên Nghịch

## Mặc định tiết kiệm token trong mọi phiên

- Ưu tiên công việc chính, tính đúng và an toàn dữ liệu. Trả lời ngắn, chỉ nêu kết quả, quyết định quan trọng và hạn chế. Không nhắc lại yêu cầu, kế hoạch hoặc log nếu không cần.
- Tra cứu hẹp theo ID, hàm hoặc dòng. Tận dụng kết quả còn đúng trong phiên. Chỉ mở rộng khi thiếu bằng chứng. Lọc đầu ra lấy lỗi, mã thoát và kết quả chính.
- Chọn ít phép thử nhất đủ xác minh thay đổi và rủi ro liên quan. Gom kiểm tra vào cùng lượt. Chỉ chạy lại khi mã liên quan thay đổi, có lỗi hoặc kết quả chưa rõ. Mở rộng nếu sửa phần dùng chung hoặc có nguy cơ hồi quy.
- Chỉ sửa tài liệu thì kiểm tra nội dung và diff. Không chạy game, dựng lại đồ thị hay tạo bản xem thử. Với đồ họa, ưu tiên vài khung hình đại diện trong cùng phiên chạy. Chỉ xuất video khi được yêu cầu hoặc cần đánh giá chuyển động.
- Chỉ áp dụng hướng dẫn chuyên biệt bên dưới khi công việc liên quan.

## Quy trình

- Tự chọn skill trong `.agents/skills/` dù người dùng không nhắc. Đọc `SKILL.md` của từng skill đã chọn một lần trước khi dùng. Dùng `using-agent-skills` và `using-superpowers` để chọn quy trình, ưu tiên `wuxia-*` và Godot khi thiết kế game.
- Mỗi lần làm việc liên quan, tự tìm và đọc thêm skill phù hợp trong `tools/` trước khi sửa. Dùng `godot-skill-main/skill/godot/SKILL.md` cho GDScript, cảnh và kiểm thử, `godot-ui-integration-main/SKILL.md` khi tích hợp giao diện, `pixelfx-main/skills/pixelfx/SKILL.md` cho hiệu ứng và hoạt ảnh pixel. Với gán phím và hệ thống nhập, xem `awesome-gamedev-agent-skills-main/skills/disciplines/input-systems/SKILL.md`. Nếu có thư mục mới, đối chiếu mô tả trong `SKILL.md` với công việc. Các bộ mã nguồn, danh mục công cụ chỉ dùng làm tài liệu tham khảo.
- Giữ kiến trúc giao diện hiện hành của game. Với HUD vẽ bằng GDScript, kiểm tra cả bố cục hiển thị và vùng bấm bằng Godot cục bộ. Ưu tiên các kiểm thử có sẵn và dữ liệu thử tách biệt.
- Sửa mã dùng `ponytail`, sửa lỗi dùng `systematic-debugging`, xác minh theo `verification-before-completion`. Khi cần TDD, chọn một trong `test-driven-development` hoặc `agent-test-driven-development`.
- Khi tìm hiểu kiến trúc, xem `graphify-out/THIEN_NGHICH.md`, tra Graphify rồi đối chiếu mã tại dòng được chỉ ra.

## Chọn skill Tu Tiên HD-2D

- Tự chọn theo [danh mục và đường dẫn của dự án](tools/TuTien-HD2D-42-Skills/TuTien-HD2D/DANH-MUC.md) khi công việc liên quan. Tìm theo đúng chủ đề hoặc tên skill, đọc `SKILL.md` ở liên kết tương ứng trước khi làm, kể cả khi người dùng không gõ `$`. Chỉ kết hợp thêm skill khi công việc chạm nhiều hệ.
- Tu luyện dùng `xianxia-cultivation`, độ kiếp dùng `xianxia-tribulation`, chiêu thức dùng `xianxia-combat`, thuộc tính ngũ hành dùng `xianxia-five-elements`. Luyện đan, pháp bảo và kinh tế lần lượt dùng `xianxia-alchemy`, `xianxia-artifact`, `xianxia-economy`.
- Tông môn dùng `xianxia-sect`, cốt truyện và kỳ ngộ dùng `xianxia-lore`, hành vi và quan hệ NPC dùng `xianxia-npc-simulation`, lịch và tiến trình ngoại tuyến dùng `xianxia-world-simulation`. Với lưu, tải hoặc nhận quà một lần, xem thêm `save-systems`.
- Cảnh 3D với nhân vật pixel dùng `godot-hd2d-xianxia` cùng `wuxia-hd2d-art`. Tra danh mục khi làm camera, hình ảnh, âm thanh, HUD, AI, thiết kế, cân bằng và kỹ thuật Godot. Khi đo FPS, dùng bản game ở `tools/awesome-gamedev-agent-skills-main/skills/disciplines/performance-optimization/SKILL.md` để tránh trùng tên với bản tối ưu ứng dụng.
- Đối chiếu với luật dự án, Đồ Giám, mã và bản lưu hiện có. Các số mẫu, góc camera, kiến trúc, quy tắc giao dịch và công cụ ngoài trong skill chỉ để tham khảo. Giữ cơ chế đã chốt trừ phần người dùng yêu cầu đổi.

## Đồ họa môi trường

- Khi dựng hoặc nâng cấp cảnh, mặc định áp dụng [quy chuẩn Thôn Vọng Hải](README.md#đồ-họa-môi-trường). Làm đủ hiệu ứng thiên nhiên phù hợp từng vùng, gồm vùng nắng xuyên tán, vệt nắng và bóng mây. Bắt buộc kiểm tra đi bộ, bay thấp, bay cao bằng phi kiếm và hạ kiếm. Báo FPS từng chế độ với HUD bật.

## Hiệu ứng chiến đấu

- Không dùng nét thẳng đơn giản để vẽ hiệu ứng. Ưu tiên sprite động, hạt có quỹ đạo cong, hình khối nhiều lớp và ánh sáng chuyển theo thời gian.

## Lãnh địa và giáp boss

- Bán kính lãnh địa dùng `foe_rules.gd::domain_radius(e)`. Chỉ Huyền Quy Hai Đầu và Cửu Vỹ dùng 2.240, các boss khác dùng 1.120. Sơn Quy và Huyền Quy chung bản đồ nên cần xét đúng dạng boss. Giữ phạm vi phát hiện riêng với giới hạn đuổi. Ra khỏi lãnh địa thì ngắt chiêu, về điểm gốc và hồi HP cùng giáp. Boss không có MP.
- Đòn phá giáp gây sát thương thường. Trong 5–7 giây tiếp theo boss choáng, nhận sát thương ×3 rồi hồi đầy giáp. Kiểm tra bằng `--headless --path . --script hero/check_boss_retreat.gd -- test offline`.
- Công trình trong đấu trường dùng `begin_site` và `end_site`. Chỉ phá tại thời điểm trúng, dùng `boss_impact` để chuyển từ tọa độ game sang XZ địa hình.

## Vùng báo chiêu boss trên mặt đất

- Mọi boss dùng cùng mặt phẳng với boss rùa. Tọa độ map đã nén trục Y theo `hamlet/layout.gd::DEPTH`. Khi tính khoảng cách, chia độ lệch cho `PLANE`. Khi dựng đường tròn, nhân độ lệch với `PLANE` trước khi chiếu. Dùng `foe_rules.gd::inside_circle` và `inside_lane` cho cả người chơi và linh thú.
- Vẽ dấu báo bằng `shock/boss_marks.gdshader` trên địa hình, giữ kiểm tra chiều sâu để nhân vật và vật cản che được dấu. Trước phép chiếu camera, hai trục XZ phải có cùng tỉ lệ. Không dùng `Vector2.ONE` thay `PLANE`, không ép độ dẹt theo màn hình. Tách hoạt ảnh đếm ngược khỏi hệ số địa hình.
- Chạy Godot với `--headless --path . --script hero/check_boss_marks.gd -- test offline`. Kiểm tra thêm bằng hình ảnh ở góc camera mặc định và góc nghiêng khác, đối chiếu với boss rùa và thử sát hai phía của viền.

## Ưu tiên Game Data Editor

Khi yêu cầu liên quan đến cân bằng, vật phẩm, giá, chỉ số, kỹ năng quái/boss, đồ rơi, kích thước hoặc màu, ưu tiên CLI Đồ Giám trước khi dò mã nguồn. Chạy từ thư mục gốc, dùng từ khóa hẹp để tiết kiệm ngữ cảnh.

1. Với kỹ năng, ưu tiên `skill/main/<id>/<bậc>` hoặc `skill/pet/<id>/<sao>[/<cấp>]` qua CLI. Dùng `.\game-data.cmd list "từ khóa"` rồi `.\game-data.cmd get ID`. Dùng `.\game-data.cmd stats combat/creep/4` để xem chỉ số tính theo bãi khi thông số mặc định là 0. ID ngoại hình và chiến đấu khác nhau, ví dụ `atlas/deva` và `combat/atlas/deva`.
2. Dùng `.\game-data.cmd set ID trường giá_trị` cho một trường, kể cả `skills.1.power`. Dùng `.\game-data.cmd patch đường_dẫn.json` cho nhiều mục. Xem mục F7 trong `tools/CanhSac/DO_GIAM.md` khi cần. Chỉ thay đổi trường được yêu cầu. Giữ các tùy chỉnh khác.
3. Xác minh bằng `.\game-data.cmd validate` và `get` cho mục đã sửa. Dùng `report` cho cân bằng. Kiểm thử Godot có mục tiêu nếu ảnh hưởng chiến đấu, hiển thị hoặc cơ chế. Thay đổi được lưu trong `data/codex_edits.json`. Không commit lịch sử trên máy.
4. Nếu công cụ chưa hỗ trợ, tra Graphify và sửa mã nguồn theo quy trình dự án. Bổ sung trường và kiểm tra tương ứng trong editor khi phù hợp. Không tự ghi đè dữ liệu người dùng để chạy thử.

## Công cụ và skill dự phòng

Nếu thiếu skill trong `.agents/skills/`, tra `tools/awesome-gamedev-agent-skills-main/skills/`, `tools/agent-skills-hub-2.0.0/skills/` hoặc `tools/ai-game-dev-plugin-main/skills/`.

Từ thư mục gốc, chạy `.\graphify.cmd` để dùng Graphify CLI cục bộ. Bỏ qua `tools/` khi phân tích mã game. Mở `Sprite Sheet Creator.cmd` để chạy ứng dụng tại http://127.0.0.1:3040. Khóa fal.ai nằm trong biến môi trường `FAL_KEY` hoặc `tools/sprite-sheet-creator-master/.env.local` khi được cấu hình.

Kiểm tra độ mới bằng `.\tools\index_game.cmd --check` trước khi tra Graphify. Nếu có thay đổi hoặc thiếu đồ thị, chạy `.\tools\index_game.cmd` để tạo lại. Dùng lệnh này sau khi sửa mã game vì bộ quét mặc định của Graphify không đọc GDScript. Chỉ thêm `--force` khi đã xác minh nguyên nhân số nút giảm.
