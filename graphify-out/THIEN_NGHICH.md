# Tra cứu mã nguồn Thiên Nghịch

Từ thư mục gốc, chạy `.\tools\index_game.cmd --check`. Nếu danh sách thay đổi có tệp, chạy `.\tools\index_game.cmd`. Xem [đồ thị](graph.html) hoặc [báo cáo phân nhóm](GRAPH_REPORT.md).

| Việc cần tìm | Điểm bắt đầu và đường đi |
| --- | --- |
| Khởi động | `project.godot`, `village.tscn` và `Choi Van Khe 2.5D.bat` → `hero/entry.tscn` → `hero/entry.gd` → `tools/CanhSac/east_game.gd`. `game.gd` → `tools/CanhSac/campaign.gd` → `tools/CanhSac/east_game.gd` (2.5D). |
| Hồ sơ và danh hiệu | `hero/entry.gd` → `hero/local_accounts.gd` (tài khoản cục bộ) → chọn máy chủ và nhân vật. `game.gd` lưu tên, giới tính và danh hiệu trong hunts, phái trong story.dao. F5 mở `hero/titles.gd`. |
| Cập nhật từng khung hình | `game.gd::_process` điều phối chuyển vùng, di chuyển, chiến đấu. Kiểm tra các nhánh thoát sớm khi mở bảng, độ kiếp hoặc hitstop. |
| Trang bị và phần thưởng | `game.gd` → `gear/progress.gd` → `src/stage/loadout.gd` → `loot_service.gd`, `journal.gd`, `companion.gd` trong cùng thư mục |
| Tu luyện | `hero/cultivation.gd` đọc `data/cultivation.json`. Xem thêm `hero/cultivation_panel.gd` và `hero/tribulation.gd`. |
| Linh thú | `game.gd` khởi tạo `hero/linh_thu.gd`. Đuôi mèo 16 đốt dùng `hero/kitten.gd`. Phân biệt phần hiển thị `hero/companion.gd` và dữ liệu đồng hành `src/stage/companion.gd`. |
| Thế giới và giao diện | Từ `game.gd` theo các bí danh Zones, World, Actor, Interface đến `zones.gd`, `world.gd`, `actors.gd`, `hud.gd`. |
| Kiểm thử | Các tệp `TEST*.cmd` và các script `hero/test_*.gd`, `hero/check_*.gd`. Các tham chiếu từ test cũng được tính trong đồ thị. |

```powershell
.\graphify.cmd path project.godot hero/linh_thu.gd
.\graphify.cmd path game.gd data/combat_progression.json
.\graphify.cmd explain "game.gd::_process"
.\graphify.cmd query "src/stage/loadout.gd" --budget 800
```

Graphify phân nhóm từ kết quả quét tĩnh của `tools/index_game.py`. Mỗi nút hàm dùng tên đầy đủ `đường_dẫn::hàm`. Các cạnh biểu diễn định nghĩa, tham chiếu tệp và lời gọi, mỗi cặp chỉ giữ lần đầu cho từng loại quan hệ. EXTRACTED dựa trên mẫu văn bản, INFERRED dựa trên biến gắn với script. Kiểm tra lại tín hiệu, đường dẫn ghép động, đối tượng truyền qua tham số và lời gọi gián tiếp trong mã. Thiếu cạnh không chứng minh mã không được sử dụng.

Phạm vi gồm mã game, shader, cảnh, cấu hình, dữ liệu JSON, script chạy và mã nguồn addon. Không lập chỉ mục công cụ phát triển, bộ nhớ đệm, tệp nhị phân, hình ảnh và âm thanh. Danh sách tệp và mã băm nằm trong [sources.json](sources.json).
