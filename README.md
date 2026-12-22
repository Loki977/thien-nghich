# Thiên Nghịch

Thiên Nghịch là game nhập vai tu tiên **2.5D, pixel art HD‑2D**, phát triển bằng Godot và GDScript. Người chơi bắt đầu là phàm nhân ở thôn Vân Khê, tìm linh căn, dẫn khí nhập thể, đột phá Luyện Khí rồi đi từ tán tu đến lập tông. Thế giới kết hợp địa hình có chiều sâu, nhân vật pixel tám hướng, thời tiết và ánh sáng ngày đêm.

Tài liệu này dành cho người phát triển và AI tiếp tục dự án. Đọc [AGENTS.md](AGENTS.md) trước khi sửa mã. Khi tài liệu và bản chạy khác nhau, kiểm tra mã đang được nạp, dữ liệu thực tế và yêu cầu mới nhất của người dùng.

## Chạy trên Windows

1. Mở [Choi Van Khe 2.5D.bat](Choi%20Van%20Khe%202.5D.bat) ở thư mục gốc. Tệp này tìm Godot 4.7.2 trong `..\Luminara-tools\godot` và nhập tài nguyên khi cần. Cũng có thể mở [project.godot](project.godot) bằng Godot 4.7.2 và bấm F5.
2. Đăng ký tài khoản trên máy hoặc dùng tài khoản nội bộ `test` với mật khẩu `123`. Tài khoản này truy cập các nhân vật có sẵn trên máy. Dùng tài khoản riêng nếu muốn bắt đầu một lượt chơi mới.
3. Chọn máy chủ. Mỗi tài khoản có ba ô máy chủ cục bộ, mỗi ô chứa một nhân vật. Máy chủ có nhân vật sẽ tải thẳng vào thế giới. Máy chủ trống mở màn tạo nhân vật. Dùng hai mũi tên bên cạnh nhân vật để xem tám hướng và hai mũi tên ở mục tóc để đổi kiểu tóc.

Game hiện chạy ngoại tuyến. Tên máy chủ dùng để phân biệt các hồ sơ trên thiết bị. Dữ liệu không đồng bộ giữa các máy.

### Điều khiển chính

| Phím | Chức năng |
| --- | --- |
| WASD, E, G | Di chuyển, tương tác, theo nhiệm vụ |
| J, K, B | Đánh thường, kỹ năng, túi đồ và mặc nhanh |
| N, U | Ngồi thiền, mở bảng tu luyện và đột phá |
| M, I | Bản đồ, gia viên và tông môn |
| F3, F5, F7 | Sổ hành trình, danh hiệu, cửa hàng |
| Esc | Đóng bảng hoặc mở tùy chọn |

Một số chức năng mở theo tiến độ. Một giờ thực tương ứng một ngày trong game. Dẫn khí lần đầu kéo dài 10–30 giây thực theo linh căn. Thời gian kể trong đoạn dẫn khí chỉ mang ý nghĩa cốt truyện.

## Quy ước nhân vật

| Phái | Lợi thế cơ bản | Đạo phục sau khi vào Luyện Khí |
| --- | --- | --- |
| Tu Tiên | Công +12% | Lam bạc, viền sáng |
| Tu Thần | Thuật +12% | Tím đen, chỉ vàng |

- Chỉ có hai phái. Chọn phái khi tạo nhân vật. Giới tính và kiểu tóc chỉ thay ngoại hình. Nhân vật mới mặc vải thô xám. Mẫu nữ dùng áo cổ mở và váy xếp nếp ngắn với lớp quần đùi bên trong, kể cả khi đổi ngoại trang. Giữ cổ, vai và đùi tách khỏi vùng nhuộm áo. Khi đạt Luyện Khí, đạo phục phái hiện tự động nếu chưa mặc ngoại trang. Ngoại trang có sẵn vẫn được ưu tiên.
- Kiếm Tu và Thể Tu cũ được đọc thành Tu Tiên. Pháp Tu và Phù Tu cũ được đọc thành Tu Thần. Bí kíp, vũ khí phòng thủ dùng chung. Nhân vật cũ chưa chọn phái có thể xác nhận ở nhiệm vụ Chọn đạo. Giữ nguyên mã vật phẩm và mã nhiệm vụ khi cập nhật.
- Chỉ phát triển nhánh 2.5D. Giữ boss ngoài dã ngoại, tuyến tán tu lập tông và tiến trình Phàm Nhân → Luyện Khí → Trúc Cơ. Đừng khôi phục nhiệm vụ gánh nước hoặc các cảnh giới khởi đầu đã bỏ.

## Tìm đúng nơi sửa

| Phần việc | Mã nguồn và dữ liệu |
| --- | --- |
| Khởi động | `hero/entry.tscn` và `hero/entry.gd` quản lý tài khoản, máy chủ, nhân vật và màn tải. Trình chạy `tools/CanhSac/play.gd` dùng cùng màn vào game khi chơi bình thường. |
| Thế giới đang chơi | `tools/CanhSac/east_game.gd` kế thừa `tools/CanhSac/campaign.gd`, tiếp đến là `game.gd`. Kiểm tra các hàm ghi đè và lời gọi `super()` trước khi thay luồng cập nhật. |
| Địa hình và camera | `world.gd`, `zones.gd`, `hamlet/` và `tools/CanhSac/weather.gd`. Dùng tọa độ và phép chiếu của bản đồ khi đặt NPC, cây, điểm va chạm và hiệu ứng. |
| Truyện và tu luyện | `hero/main_story.gd`, `data/main_story.txt`, `hero/cultivation.gd`, `data/cultivation.json`. Các đoạn đột phá, rồng linh khí và độ kiếp nằm ở `hero/awakening.gd`, `hero/qi_dragon.gd` và `hero/tribulation.gd`. |
| Nhân vật và chiến đấu | `hero/motion.gd`, `hero/gait.gd`, `hero/van_tri.gd`, `tools/CanhSac/Pixel/actor.gd`, `tools/CanhSac/arts.gd`, `shock/`. Dùng đúng khung hình của tay cầm vũ khí khi định vị hiệu ứng. |
| Trang bị và giao dịch | `gear/progress.gd`, `src/stage/loadout.gd`, `tools/CanhSac/economy.gd`, `atelier.gd`, `manuals.gd`, `market.json` trong cùng thư mục. |
| Hệ thống khác | `hud.gd` hiển thị giao diện, `hero/estate.gd` quản lý gia viên và đồng hồ, `hero/titles.gd` quản lý danh hiệu, `hero/linh_thu.gd` và `hero/kitten.gd` xử lý linh thú. |

### Hồ sơ cục bộ

Godot lưu ở `user://`, thường là `%APPDATA%\Godot\app_userdata\Thiên Nghịch`. Dùng `hero/local_accounts.gd` để xác định đường dẫn. Tài khoản thử dùng `canh_sac_01.json` đến `canh_sac_03.json`. Các tài khoản đăng ký có đường dẫn riêng. Không xóa, di chuyển, đổi tên hoặc chạy kiểm thử ghi đè hồ sơ người chơi.

Thông tin xác thực tài khoản đăng ký được băm bằng PBKDF2-HMAC-SHA256 với muối riêng. Khi người dùng bật **Ghi nhớ và tự đăng nhập**, Windows DPAPI mã hóa thông tin đăng nhập trong `user://login.dat` theo người dùng Windows hiện tại. Cần Windows PowerShell cho tùy chọn này. **Đổi tài khoản** xóa thông tin ghi nhớ. Tránh ghi mật khẩu vào nhật ký hoặc tham số dòng lệnh.

`game.gd` lưu và đọc tiến độ. Các trường ngoại hình gồm `hunts.hero_name`, `hunts.gender`, `hunts.starter_hair` và ngoại trang trong `hunts.market`. Phái nằm ở `story.dao`. Chỉ truyền `identity` khi tạo mới. Giữ giá trị dự phòng cho hồ sơ cũ thiếu trường và kiểm tra cả luồng vào lại.

## Màu phẩm chất và độ hiếm của vật phẩm

Toàn game dùng chung bảng `tiers` trong [data/rarity.json](data/rarity.json). Một vật phẩm giữ nguyên màu phẩm chất khi rơi trên đất, vào túi, được trang bị, bán trong cửa hàng hoặc xem trong đồ giám. Quy ước áp dụng cả với pháp khí và các loại vật phẩm thêm sau này.

| ID | Phẩm chất | Màu | Mã màu |
|---:|---|---|---|
| 0 | Phàm phẩm | Trắng | `#f2f2f2` |
| 1 | Linh phẩm | Xanh lá | `#4ade80` |
| 2 | Huyền phẩm | Xanh dương | `#3b82f6` |
| 3 | Địa phẩm | Tím | `#a855f7` |
| 4 | Thiên phẩm | Cam | `#ff8731` |
| 5 | Tiên phẩm | Vàng | `#fbbf24` |
| 6 | Thần phẩm | Đỏ | `#ef4444` |

- Lấy tên và màu từ `g.gear.kit.tiers[id]`. Với dữ liệu lưu bậc từ 1 đến 7, trừ 1 đúng một lần trước khi tra bảng. Khi đổi màu, cập nhật bảng trên cùng tệp dữ liệu.
- Viền ô và nhãn phẩm chất dùng màu chuẩn. Hiện tên phẩm chất trong bảng chi tiết để người chơi phân biệt được cả khi khó nhận biết màu. Viền chọn nằm riêng bên trong ô.
- Giữ màu nguyên tố cho thân pháp khí, quầng sáng, hạt và vệt chiêu. Ví dụ Băng Lệ có viền trắng Phàm phẩm và hiệu ứng băng xanh. Cảnh giới sử dụng và phẩm chất là hai thuộc tính độc lập.
- `hero/relics.gd` lưu bậc theo ID pháp khí. `hero/relic_art.gd` dựng hình 128 × 320 một lần cho mỗi mẫu, mũi hướng xuống, dùng chung hình cho đồ giám và chiến đấu.

## Dựng hình và hoạt ảnh

- Godot 4.7.2, GL Compatibility, Camera3D, sprite pixel và giao diện CanvasItem. Khung thiết kế 1440 × 810, cửa sổ mặc định 1280 × 720, giới hạn 90 FPS. Dùng VT323 hỗ trợ tiếng Việt. Giữ nét pixel bằng nearest, tránh làm mờ chữ và đường viền. Shader Godot xử lý màu vải. Các hiệu ứng chiến đấu dùng cả mã vẽ và Effekseer.
- Bộ dựng sprite ngoại tuyến ở `tools/CanhSac/Pixel/` dùng Node.js 22.15 trở lên. `bake.cjs` dựng tư thế, chiều sâu, tóc và trang phục. `game.cjs` đóng gói PNG và JSON cho nhân vật chơi được. Chạy từ thư mục gốc bằng PowerShell khi đã sửa bộ dựng.

```powershell
# Chỉ tạo lại kiểu vừa sửa, ví dụ Nguyệt Sương
node tools/CanhSac/Pixel/game.cjs 19

# Khi sửa khớp nữ, tạo lại điểm neo và các mẫu nữ
node tools/CanhSac/Pixel/stitches.cjs 18
18..39 | ForEach-Object { node tools/CanhSac/Pixel/game.cjs $_ }

# Bộ khớp nam, nhân vật gốc, tóc cửa hàng và ba kiểu khởi đầu
node tools/CanhSac/Pixel/stitches.cjs 0
0..17 | ForEach-Object { node tools/CanhSac/Pixel/game.cjs $_ }
```

- Nam dùng ID 15–17. Nữ có bốn kiểu tóc theo ảnh tham khảo, lần lượt là Thanh Liên (36), Hồng Kết (37), Kim Chi (38), Song Điệp (39). Các kiểu còn lại là Song Bện (18), Nguyệt Sương (19), Song Hoàn (20) và Tuyết Liên (35). Các ID 21–34 là phiên bản nữ của tóc cửa hàng 1–14. Dữ liệu mua bán vẫn ghi ID cũ. ID 0 là Vân Trì gốc. Cặp PNG và JSON phải đi cùng nhau. Mỗi kiểu có 1.356 khung, 12 khung mỗi chu kỳ, tám hướng cho các động tác di chuyển và chiến đấu. Thiền dùng một hướng. Đứng yên chạy 8 FPS, đi bộ và chạy có nhịp mẫu 12 và 16,8 FPS. Khi chơi, pha bước chân phụ thuộc quãng đường để giảm trượt chân.
- Cả hai mẫu dùng pixel HD ở mật độ gấp đôi và cùng bộ vẽ mặt `muse.cjs`. Khung nam 160 × 144 (320 × 288 pixel), điểm đặt chân (80, 107). Mẫu nữ dùng dáng tham khảo từ `maiden.cjs`, khung 160 × 156 (320 × 312 pixel) và gốc chân (80, 119) theo đơn vị logic. `muse.cjs` vẽ mắt, mi, khuôn mặt, tóc mái và trang sức theo góc nhìn. Cùng nhịp, hướng và mốc ra đòn, mỗi dáng có tỷ lệ khớp và điểm neo riêng. `Stitches.json` và `StitchesFemale.json` cấp điểm neo cho `couture.gd`. Các cột 0–3 của mỗi hàng atlas là tọa độ và kích thước pixel thực, cột 4–9 là độ lệch, tay cầm và mũi kiếm theo đơn vị logic. `dye.gdshader` đọc mã vùng trang phục trong kênh alpha. Tránh nén mất dữ liệu hoặc làm mịn atlas. Kiểm tra cả chân dung, màn tạo, di chuyển, ngồi thiền, cưỡi và tung chiêu.

### Mẫu chuẩn cho hoạt ảnh nhân vật mới

Mặc định vẽ **HD 2D pixel art từng khung hình (frame-by-frame)** theo mẫu đi bộ dưới đây. Giữ khuôn mặt, tỷ lệ cơ thể, trang phục, màu sắc và phụ kiện nhất quán với ảnh tham chiếu của từng nhân vật.

![Vòng đi bộ nhìn chếch sang trái](docs/animation/bo-hanh.gif)

[Bảng 24 hình vẽ ban đầu](docs/animation/bo-hanh-24.png) · [20 khung theo thứ tự phát](docs/animation/bo-hanh-20.png)

1. Vẽ các tư thế chính trước. Với đi bộ, lần lượt thể hiện gót chạm đất, thân hạ xuống chịu lực, chân sau vượt qua chân trụ và thân nâng lên. Đổi chân để hoàn tất vòng bước. Tay đánh ngược nhịp chân.
2. Vẽ thêm các khung trung gian, dùng lớp mờ của hình trước và sau (onion skinning) để kiểm tra đường chuyển động. Không kéo giãn một ảnh tĩnh hoặc chỉ xoay các khớp để tạo cả động tác.
3. Tách tóc, tay áo và vạt áo thành các lớp để vẽ độ trễ theo quán tính. Chớp mắt theo nhịp riêng. Giữ đường nền, vị trí chân trụ và tỷ lệ nhân vật ổn định khi ghép hình.
4. Xem thử ở 24 FPS hoặc 30 FPS. Mẫu GIF này dùng 20 khung trong khoảng 0,83 giây ở 24 FPS. Đọc bảng từ trái sang phải, từ trên xuống dưới. Kiểm tra cả chỗ nối khung cuối về đầu để tránh giật hoặc lặp bước.
5. Dùng một hướng để duyệt tạo hình và nhịp trước khi triển khai đủ tám hướng cho đi bộ, chạy và ba nhịp chém ngang, dọc, chéo. Khi đóng gói vào game, giữ đúng điểm neo, tỷ lệ và mốc ra đòn của từng hướng.

Mẫu trong `docs/animation/` chỉ dùng để đối chiếu mỹ thuật. Các thông số của bộ sprite đang chạy trong game được mô tả ở phần trên.

### Quy ước vẽ tóc pixel

1. Xác định hộp sọ, độ phồng và ngôi rẽ. Chọn hình bóng dễ phân biệt khi thu nhỏ. Để mái mở khoảng sáng cho mắt và mi, hai mảng mai ôm gương mặt, khối sau phủ kín gáy.
2. Phối một khối lớn, một khối vừa và vài điểm nhấn nhỏ. Vẽ bù phần khuất phía dưới. Mẫu nam dùng `lock()` trong `bake.cjs`. Tóc nữ dùng một khối liên tục trong `mantle.cjs`, mái và mai được vẽ vào cùng khung hình trong `muse.cjs`. Mọi phần dùng tọa độ đầu và pha chuyển động của chính tư thế đó. Mẫu nữ trưởng thành có dáng đứng dồn trọng tâm sang một chân, một tay đặt bên eo. Dáng đứng chỉ áp dụng cho clip idle. Khi thay đổi chiều cao, vị trí vai hoặc khuỷu tay, tạo lại điểm neo nữ cho cả ngoại trang. Nhân vật nữ không cao hơn nam. Giữ tỷ lệ hiển thị chung `FEMALE_SCALE` trong `actor.gd` cho cơ thể, đồ mặc, tay cầm, vũ khí và điểm ngồi. `Pixel/verify.gd` kiểm tra đỉnh tóc và chiều cao của 22 mẫu nữ so với 18 mẫu nam ở từng hướng và khung đứng. Tỷ lệ đầu nữ do `skull` trong `bake.cjs` điều khiển, bao gồm mặt và phụ kiện. Giữ đuôi tóc dài nhất quanh hông và thu dần về ngọn. Phần tóc phía sau áp dụng tám dáng cho đứng, đi bộ, chạy, né, tấn công, thi triển, ngồi và cưỡi. Nơ thấp của Hồng Kết bám theo tiết diện thu nhỏ gần đuôi tóc.
3. Giữ gốc tóc bám theo đầu. Tăng độ trễ dần về ngọn theo nhịp chạy và hướng quay. Khi chạy thẳng, giữ ngôi rẽ cố định để tóc không lật trái phải theo vai.
4. Dùng màu nền trung tính, bóng lớn ở gáy và các chỗ chồng nhau, dải sáng cong theo sọ và viền sáng mảnh phía trên trái. Kiểm tra cả tám hướng ở kích thước thật trong thôn, đặc biệt lúc chạy, cưỡi và quay lưng.

## Quy trình cho AI

1. Đọc các `SKILL.md` liên quan trong `.agents/skills/`. Bắt đầu với `using-agent-skills` và `using-superpowers`. Dùng `wuxia-hd2d-art` và `game-ui-ux` cho mỹ thuật, `godot-gdscript-patterns` cho GDScript, các skill `wuxia-*` tương ứng cho cốt truyện, bản đồ, chiến đấu và cân bằng. Với tài khoản, đọc `security-and-hardening`.
2. Chạy `.\tools\index_game.cmd --check`. Nếu đồ thị thiếu hoặc đã cũ, chạy `.\tools\index_game.cmd`. Tra [hướng dẫn Graphify](graphify-out/THIEN_NGHICH.md) trước, rồi đối chiếu mã tại dòng thực tế. Đồ thị bỏ qua `tools/`. Luôn kiểm tra thủ công `tools/CanhSac/` vì game đang nạp mã và tài nguyên ở đây.
3. Dùng `ponytail` cho thay đổi gọn, `systematic-debugging` khi sửa lỗi và một trong hai skill `test-driven-development` hoặc `agent-test-driven-development` để kiểm tra trước và sau khi sửa.
4. Chọn kiểm thử sát phần vừa sửa. Dùng `verification-before-completion`, đọc cả lỗi script và kết quả cuối. Sau khi sửa mã, cập nhật lại Graphify và kiểm tra độ mới. Với thay đổi hình ảnh, mở bản chơi thật để kiểm tra thêm.

```powershell
$godot = "..\Luminara-tools\godot\Godot_v4.7.2-stable_win64_console.exe"
& $godot --headless --path . --script res://hero/check_entry.gd --quit-after 2000 -- test bench
& $godot --headless --path . --script res://hero/check_story.gd -- test bench
& $godot --headless --path . --script res://hero/check_gait.gd -- test bench
& $godot --headless --path . --script res://tools/CanhSac/Pixel/verify.gd -- test bench
& $godot --headless --path . --script res://tools/CanhSac/check_realms.gd -- test bench
& $godot --headless --path . --script res://tools/CanhSac/play.gd -- test bench
.\tools\index_game.cmd
.\tools\index_game.cmd --check
```

Giữ đối số `-- test` khi kiểm thử. Kiểm tra đăng nhập trên Windows cần DPAPI. Xác nhận có thông báo thành công như `ENTRY_PASS`, `REALMS_PASS`, `CANH_SAC_PASS` hoặc tổng số lỗi bằng 0. Một tiến trình thoát do hết số khung hình chưa chứng minh bài kiểm thử đã chạy xong.
