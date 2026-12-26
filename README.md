# Thiên Nghịch

Thiên Nghịch là game nhập vai tu tiên **2.5D, pixel art HD‑2D**, phát triển bằng Godot và GDScript. Người chơi bắt đầu là phàm nhân ở thôn Vân Khê, tìm linh căn, dẫn khí nhập thể, đột phá Luyện Khí rồi đi từ tán tu đến lập tông. Thế giới kết hợp địa hình có chiều sâu, nhân vật pixel tám hướng, thời tiết và ánh sáng ngày đêm.

Tài liệu này dành cho người phát triển và AI tiếp tục dự án. Đọc [AGENTS.md](AGENTS.md) trước khi sửa mã. Khi tài liệu và bản chạy khác nhau, kiểm tra mã đang được nạp, dữ liệu thực tế và yêu cầu mới nhất của người dùng.

## Chạy trên Windows

1. Mở [Choi Van Khe 2.5D.bat](Choi%20Van%20Khe%202.5D.bat) ở thư mục gốc. Tệp này tìm Godot 4.7.2 trong `..\Luminara-tools\godot` và nhập tài nguyên khi cần. Cũng có thể mở [project.godot](project.godot) bằng Godot 4.7.2 và bấm F5.
2. Đăng ký tài khoản trên máy hoặc dùng tài khoản nội bộ `test` với mật khẩu `123`. Tài khoản này truy cập các nhân vật có sẵn trên máy. Dùng tài khoản riêng nếu muốn bắt đầu một lượt chơi mới.
3. Chọn máy chủ. Mỗi tài khoản có ba ô máy chủ cục bộ, mỗi ô chứa một nhân vật. Máy chủ có nhân vật sẽ tải thẳng vào thế giới. Máy chủ trống mở màn tạo nhân vật. Chọn nam hoặc nữ rồi dùng hai mũi tên bên cạnh nhân vật để xem tám hướng.

Game hiện chạy ngoại tuyến. Tên máy chủ dùng để phân biệt các hồ sơ trên thiết bị. Dữ liệu không đồng bộ giữa các máy.

### Điều khiển chính

| Phím | Chức năng |
| --- | --- |
| WASD, E, G | Di chuyển, tương tác, theo nhiệm vụ |
| Space | Từ Trúc Cơ, lần lượt ngự kiếm bay thấp, bay cao và hạ kiếm |
| F10 | Tại Thôn Vọng Hải và Thành Ngọc Kinh, chỉnh mật độ cỏ, sức gió, giờ chiếu sáng và mức đồ họa |
| J, K, B | Đánh thường, kỹ năng, túi đồ và mặc nhanh |
| N, U | Ngồi thiền, mở bảng tu luyện và đột phá |
| M, I | Bản đồ, gia viên và tông môn |
| F3, F5, F7 | Sổ hành trình, danh hiệu, cửa hàng |
| Esc | Đóng bảng hoặc mở tùy chọn |

Một số chức năng mở theo tiến độ. Một giờ thực tương ứng một ngày trong game. Dẫn khí lần đầu kéo dài 8,33–30 giây thực theo linh căn. Thời gian kể trong đoạn dẫn khí chỉ mang ý nghĩa cốt truyện.

## Trắc linh và Ngũ Hành Luyện Khí Quyết

Gặp Tạ Vân ở sân đình Vân Khê, nhấn **E** để trắc, đợi rãnh trên thạch bàn sáng tới mép rồi xác nhận. Chỉ những ô có trong kết quả mới sáng. Chọn một trong năm bản bằng chuột hoặc phím **1–5**. Phím **E** nhận bản đề cử đầu tiên. Bản lưu đã qua nhập môn có thể chọn sách tại **U → Linh căn**. Nhấn **N** để ngồi thiền.

| Loại | Hành | Tỉ lệ | Hệ số chỉ số | Hệ số tu luyện |
| --- | --- | ---: | ---: | ---: |
| Tạp | 5 | 55% | 1,00 | 1,00 |
| Tứ | 4 | 30% | 1,04 | 1,10 |
| Tam | 3 | 12% | 1,08 | 1,22 |
| Song | 2 | 2,7% | 1,14 | 1,38 |
| Thuần | 1 | 0,2% | 1,22 | 1,60 |
| Tiên thiên | Hợp cả 5 | 0,1% | 1,464 | 1,92 |

Các giá trị mặc định trong [cultivation.gd](hero/cultivation.gd) giữ năm hệ số đầu của game, chia 3 phần nghìn cuối cho thuần và tiên thiên. Mọi cảnh giới dùng chung sáu bậc. Tiên thiên nhân 1,20 lên **tổng** của thuần. Hệ số chỉ số áp dụng sau trang bị, phái và bảo vật, trước tùy chỉnh thử nghiệm, cho HP, MP, Công, Thuật và Thủ. Hệ số tu luyện dùng cho linh khí thiền và offline, giữ phần lẻ. Lượng khí từ hạ quái và EXP cấp nhân vật tính riêng.

Mỗi nhân vật có một lượt mỗi ngày theo lịch máy, tính cả lần đầu. Kết quả được lưu ngay khi trắc. Đóng bảng hoặc tải lại rồi gặp Tạ Vân để xem tiếp lượt đang chờ. **R** khi nói chuyện để trắc lại vào ngày mới. Nếu tốt hơn, **R** để giữ, **E** xem hậu quả và **E** lần nữa để đổi. Chỉ khi đổi mới mất điểm tinh lọc, điểm luyện của năm phép và một đại cảnh giới. Giữ tầng trong giới hạn mới, bỏ qua các ID đã nghỉ 2–4 và dừng ở Phàm Nhân. Sách, vật phẩm và võ học độc lập được giữ. Kỹ năng chưa đủ điều kiện cảnh giới dùng quy tắc tạm khóa của game.

Trong **U → Linh căn**, Tẩy Linh Sa cho 10 điểm mỗi viên, nhận 1 mỗi 5 quái. Đủ lần lượt 30, 60, 100, 150, 240 điểm thì dùng 1 Phá Cảnh Ấn để nâng một bậc. Nhận 1 Ấn mỗi 30 quái hoặc khi hạ boss. Hai vật phẩm được lưu bằng số lượng trong phần tu luyện như Linh Thạch. Giữ hành của sách nếu có, rồi ưu tiên theo thứ tự ngũ hành. Tiên thiên tương hợp toàn bộ. Tinh lọc không phạt cảnh giới hoặc điểm phép.

### Năm phép nhập môn

Quy ước tạm trong [five_arts.gd](hero/five_arts.gd) cho phép học đủ năm phép với bất kỳ bản nào. Mỗi lần thi triển hợp lệ tăng 1 điểm luyện. Phép chuyên tu tăng 2 điểm, hoặc 3 nếu hợp linh căn. Mỗi 10 điểm lên 1 cấp, tối đa cấp 5. Bấm nút trên thanh phép hoặc dùng phím số. Các phép công kích hướng về địch gần nhất trong tầm, nếu không có địch thì dùng hướng mặt. Bấm **L → Cơ bản** để xem mô tả, cấp, điểm luyện, MP và thời gian hồi. Chọn phép rồi bấm **Thi triển** hoặc dùng phím tương ứng. Cả hai phái dùng chung bảng này. Kỹ năng ở các trang khác vẫn dùng ô riêng.

| Phím | Bản | Phép | Tác dụng |
| --- | --- | --- | --- |
| 5 | Kim | Khu vật thuật | Dùng khí cuốn và phóng mảnh vật chất |
| 6 | Mộc | Ngự phong | Tụ gió ở chân và nhảy theo hướng di chuyển hoặc hướng mặt, cấp cao tăng độ cao và tầm xa |
| 7 | Thủy | Khống Thủy Thuật | Nhấn để bắn cầu nước, cấp 5 giữ 2 giây để hóa rồng |
| 8 | Hỏa | Hỏa Cầu Thuật | Tụ lửa, phóng cầu về phía địch, gây nổ và nung khi chạm |
| 9 | Thổ | Địa thứ | Gai đá trồi lên dưới mục tiêu |

Bản lưu cũ giữ mã tóc và ngoại trang. Linh căn cũ giữ hành gốc, bổ sung các hành thiếu theo thứ tự cố định để tải lại cho cùng kết quả. Các phẩm cũ từ ID 5 trở lên quy về tiên thiên, giữ ID gốc trong `legacy_root`. Mục `root_v=2` lưu loại, phẩm, danh sách hành, ngày, lượt chờ, sách, điểm phép và vật phẩm trong save phiên bản 7.

Kiểm tra tại thư mục gốc với Godot 4.7.2. Bỏ `--headless` và thêm `shots` sau `offline` ở lệnh thứ hai để lưu ảnh từ game vào `.godot/root_*.png`.

```powershell
$godot = '..\Luminara-tools\godot\Godot_v4.7.2-stable_win64_console.exe'
& $godot --headless --path . --script hero/check_roots.gd -- test offline
& $godot --headless --path . --script hero/check_root_flow.gd -- test offline
```

### Khống Thủy Thuật

Nhấn 7 hoặc bấm ô phép để bắn 1–5 cầu tùy cấp. Mỗi lần tốn 7 MP, hồi cơ sở 2,2 giây, tầm 355. Các cầu chia tổng sát thương. Nước văng trong bán kính 76 khi trúng, giảm 45% tốc độ di chuyển trong 0,8–1,6 giây và làm mới khi trúng tiếp. Tinh anh chịu nửa thời gian, boss và địch cốt truyện miễn làm chậm.

Cấp 5 giữ liên tục 2 giây để đổi loạt bắn thành thủy long bay theo nhân vật trong 6 giây. Khi rồng hiện diện, phép nước tạm khóa và rồng chỉ tạo hiệu ứng. Nhả trước 2 giây vẫn phóng đủ 5 cầu. Xem thông số qua `game-data.cmd get skill/main/602/5`. Chạy Godot với `--path . --script hero/check_water.gd -- test offline shots` để kiểm tra các cấp và xem ảnh trong `.godot/water_*.png`.

### Hỏa Cầu Thuật

[Điều khiển và va chạm](hero/fireball.gd) dùng hệ tọa độ mặt đất của kỹ năng. Nhân vật quay về địch gần nhất trong tầm nhìn, tụ lửa 0,58 giây rồi phóng liên tiếp, lệch nhau 0,065 giây. Hướng cầu bám theo mục tiêu với tốc độ quay giới hạn. Không có mục tiêu thì bắn theo hướng mặt. Địch khác có thể chắn đường. Cầu trượt, gặp vật cản hoặc đi hết tầm sẽ tắt. Các cầu chạm cùng địch làm mới một hiệu ứng nung, không cộng dồn nhiều bản.

| Cấp | Số cầu | Hệ số Thuật cả lượt trước nung | Bán kính nổ |
| --- | ---: | ---: | ---: |
| 1 | 1 | 1,45 | 61 |
| 2 | 2 | 1,88 | 61 |
| 3 | 3 | 2,35 | 61 |
| 4 | 4 | 2,92 | 61 |
| 5 | 1 đại hỏa cầu | 3,95 | 105 |

Mặc định tiêu hao 8 MP một lần, tầm 410, hồi cơ sở 2 giây. Mỗi nhịp nung gây 5% hệ số cả lượt, cách nhau 0,5 giây trong 2,1 giây. Chỉnh từng cấp trong Đồ Giám, ví dụ `game-data.cmd get skill/main/603/5`.

[Hiệu ứng](shock/fireball_fx.gd) và [shader](shock/fireball.gdshaderinc) chốt màu lúc niệm. Ban ngày dùng vàng, ngày mùa đông dùng lam, đêm mọi mùa dùng đỏ tím. Cấp 5 có lõi sáng trắng lam, vành tím và đuôi theo màu lúc niệm. Xem thử bằng Godot với `--path . --script hero/check_fireball.gd -- test offline shots`. Ảnh từng pha nằm ở `.godot/fire_*.png`. Chạy kiểm thử logic với `--headless` và bỏ `shots`.

## Quy ước nhân vật

- Tu Tiên tăng Công 12%, Tu Thần tăng Thuật 12%. Phái và giới tính độc lập. Nam dùng Mặc Phong, nữ dùng Thanh Liên, kể cả khi mở nhân vật có dữ liệu tóc cũ. Đổi trang bị giữ nguyên trang phục, chỉ vũ khí đổi theo ô đang mặc.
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

## Đánh thường và cảnh thử

Mở [TEST Don Thuong.cmd](TEST%20Don%20Thuong.cmd) hoặc mở [slash_lab.tscn](hero/slash_lab.tscn) trong Godot rồi bấm **F6**. Cảnh dùng đòn J thật tại diễn võ trường, tự lặp combo ở tốc độ 0,25× với Hỏa hồ đứng yên. Cảnh không đọc hay ghi nhân vật đã lưu. Nhạc và âm thanh vẫn phát ở tốc độ gốc.

| Phím trong cảnh thử | Chức năng |
| --- | --- |
| Space, A, J | Đổi 0,25× / 1×, bật tắt tự đánh, đánh thủ công |
| W, E, ← → | Đổi kiếm / rìu, đổi màu, xoay qua tám hướng |
| H, R, M, Esc | Đổi trúng / hụt, đặt lại, bật tắt âm, thoát |

J cận chiến dùng hồi chiêu trong `skill/main/j/1` có tính tốc độ trang bị. Với hoạt ảnh 0,31 giây, tiếng vung bắt đầu trước vệt khoảng 35 ms. [Vệt lưỡi liềm](shock/crescent.gdshader) xuất hiện từ 20% đến 56% động tác và lấy mũi vũ khí từ khung hình thật. [Đòn đánh](shock/melee.gd) xét trúng một lần ở 36%, theo vị trí lúc vung. Mục tiêu thoát tầm hoặc động tác bị ngắt trước đó sẽ không nhận đòn. Khựng 56 ms khi trúng, 72 ms ở nhát xoay cuối. Nhát cuối giữ hệ số sát thương và bán kính hiện có. Tay không dùng khớp tay. Tu Thần vẫn gọi phép ở điểm đích.

Màu lấy từ ngoại hình Băng Lam, Xích Hồng, Tử Điện hoặc Thanh Ngọc. Tùy chỉnh màu và số hạt của J trong Đồ Giám vẫn có hiệu lực. Màu chỉ đổi hiệu ứng. [Âm thanh mới](shock/weapon_audio.gd) được tổng hợp tại chỗ bằng GDScript, gồm gió vung, va chạm với thân thể, giáp, đá, gỗ và lớp băng, lửa, lôi. Mỗi tiếng có ba biến thể và dao động cao độ ±6% quanh tông của đòn. Các tiếng này dùng thanh Hiệu ứng và nút tắt âm của game. Không dùng mẫu âm bên ngoài hay trích hình từ GIF tham khảo.

Kiểm tra bằng Godot 4.7.2 từ thư mục gốc. Lệnh thứ hai cần môi trường đồ họa và đo tín hiệu âm thanh trong bộ trộn Godot.

```powershell
godot --headless --path . --script hero/check_slash.gd -- test offline
godot --audio-driver Dummy --path . --script hero/check_slash.gd -- test offline
godot --headless --path . --script hero/check_music.gd -- test offline
```

## Nhạc nền theo bối cảnh

Khi thêm vùng hoặc hoạt động, ưu tiên dùng lại các bản dưới đây. `game.gd::_process` gọi `Score.theme_for` trong [âm.gd](âm.gd). Gán bản đồ theo `z.field_id` trong `Score.REGIONS`. Tên trong `Score.Track` viết thường trùng tên tệp OGG ở [audio/](audio/). Giữ thứ tự bốn mã đầu cho màn đăng nhập và chọn nhân vật.

| Nhạc nền | Khi phát |
| --- | --- |
| [Tĩnh Tâm](audio/tinh_tam.ogg) | Ngồi thiền hoặc nghỉ 30 giây ở vùng an toàn, ngoài phạm vi nhạc thuyền |
| [Thanh Vân](audio/thanh_van.ogg) | Gia viên Thanh Vân |
| [Vọng Hải](audio/vong_hai.ogg) | Thôn Vọng Hải |
| [Ngọc Kinh](audio/ngoc_kinh.ogg) | Thành Ngọc Kinh và Vân Khê Dạ Kiều |
| [Kim Diệp](audio/kim_diep.ogg) | Đồng Kim Diệp và Xích Vân Cốc |
| [Trúc Lâm](audio/truc_lam.ogg) | Trúc Lâm và Hư Trúc Uyển |
| [Hàn Nguyệt](audio/han_nguyet.ogg) | Hàn Nguyệt Hồ, Hàn Tinh Động và Hồ Song Ấn |
| [Tiên Cảnh](audio/tien_canh.ogg) | Thiên Khuyết, Thiên Đài, Lôi Đình Cốc, Thiên Môn Đài và Cấm khu |
| [Ngự Kiếm](audio/ngu_kiem.ogg) | Bay thấp và bay cao, giữ nguyên câu nhạc khi đổi độ cao |
| [Kiếm Ảnh](audio/kiem_anh.ogg) | Đánh hoặc bị quái đánh ngoài vùng an toàn. Các bản đồ hành hương 9–13 giữ Chiến Trận |
| [Trấn Yêu](audio/tran_yeu.ogg) | Boss còn sống đã phát hiện người chơi và chưa rút về |
| [Thiên Kiếp](audio/thien_kiep.ogg) | Đang độ kiếp |

Độ kiếp được ưu tiên cao nhất, tiếp theo là boss, giao chiến thường, nghỉ, phi kiếm và nhạc vùng. Khi nhân vật tử trận, trở về nhạc vùng với âm lượng thấp. Thôn Vân Khê và vùng chưa gán nhạc dùng Sơn Hà. Thiên Môn và Vận Mệnh vẫn dùng ở màn đầu. Hoa Đăng vang rõ dần khi tới gần thuyền và nhạc vùng tự nhỏ đi.

Dùng `Score.switch_to` để chuyển êm giữa hai bản. Giữ vòng lặp, thanh nhạc nền, nút tắt âm và mức giảm âm khi mở bảng. Khi thêm bản, nối mã vào cuối `Score.Track`, lưu OGG Vorbis stereo trong `audio/` và bổ sung cảnh vào [bài kiểm tra nhạc](hero/check_music.gd). Chạy từ thư mục gốc bằng Godot 4.7.2 với `--headless --path . --script hero/check_music.gd -- test offline`. Kiểm tra tín hiệu trước và sau điểm lặp, chuyển cảnh, âm lượng và dòng tổng kết `MUSIC tracks=12 errors=0` cho bộ hiện tại.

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

## Đồ họa môi trường

Khi làm mới hoặc nâng cấp một khu vực, mặc định dùng phương pháp của **Thôn Vọng Hải**. Giữ nhân vật pixel sắc nét trên nền 3D HD‑2D nhìn nghiêng, phối màu ấm như tranh vẽ. Điều chỉnh cây, màu và thời tiết theo từng vùng. Chỉ sửa khu vực được yêu cầu, giữ đường đi, va chạm, NPC, cổng và cơ chế chơi.

Thành Ngọc Kinh dùng `hamlet/ngoc_kinh.gd` cho bố cục phố chợ, cầu, hồ và công trình, `hamlet/jade_sun.gdshader` cho các vệt nắng ban ngày mùa hạ. Tàng Vân Các ở đông bắc và hai tứ hợp viện phía nam dùng chung sơ đồ dựng hình và va chạm trong `hamlet/jade_courts.gd`. Gặp Kỷ Trần ở phía tây quảng trường để hỏi đường. Dùng E khi ở gần hoặc nhấp vào NPC. Các nhân vật mới, lộ trình và hội thoại nằm trong `hamlet/jade_people.gd`, trang phục khách tu tiên trong `hamlet/jade_costume.gd`. Khung bản đồ có diện tích gấp ba Thôn Vân Khê. Mục tiêu riêng trên máy Intel Iris Xe là 60 FPS.

Ở cầu giữa (320, 254), dùng F10 để so sánh thuyền hoa lúc 15 giờ và 21 giờ. Mỗi thuyền trong `hamlet/jade_barge.gd` đi trong một đoạn sông riêng vì mái lầu cao hơn vòm cầu. Bấm biển cửa hàng để vào, bấm chủ quầy hoặc E để xem hàng, Esc để đóng quầy rồi ra phố. Danh sách cửa hàng nằm trong `hamlet/jade_shops.gd`.

Bốn bến thuyền hoa nằm trên bờ bắc ở X = 86, 217, 423 và 552. Bấm biển bến hoặc đến gần nhấn E. Trên thuyền dùng con lăn để đổi góc nhìn gần xa, F4 ẩn giao diện, E hoặc Esc về bến cũ. Vị trí lưu luôn ở trên bờ. Bản Hoa Đăng trong `audio/hoa_dang.ogg` là nhạc viết riêng, tổng hợp tiếng dây gảy và giọng ngân nguyên âm, không dùng mẫu thu bên ngoài. Âm lượng theo thanh nhạc nền và khoảng cách tới thuyền gần nhất.

Mốc tỷ lệ Ngọc Kinh ở khung 1280 × 720, góc máy mặc định khoảng 37,6°. Dân thường dùng ô 64 × 88, chân ở hàng 76, cao khoảng 22 đơn vị dựng hình (2,75 đơn vị thế giới). Cửa chính cao khoảng 31 đơn vị dựng hình. Khi thêm nhà, kiểm tra lối từ quảng trường tới cổng và bậc cửa, kiểm tra lại mái nhìn từ cầu khi đi bộ và bay cả hai độ cao.

Tham khảo bố cục trong `hamlet/villages.gd`, cách trồng cây và gom cụm trong `hamlet/sea_meadow.gd`, ánh sáng và gió trong `hamlet/sea_meadow.gdshader`, hậu kỳ trong `hamlet/sea_lens.gdshader`. Các mục dưới đây là yêu cầu cho mỗi lần dựng cảnh, không phải danh sách tính năng đã có trên mọi bản đồ.

### Địa hình và cây cỏ

- Dùng chung dữ liệu độ cao để đặt chân nhân vật, cây và đá. Cho gốc hơi lún, thêm rễ, rêu, sỏi và bóng tiếp xúc. Pha đất với thảm cỏ theo mảng màu lớn. Đường mòn thay đổi độ rộng, có cỏ mọc lấn mép và khoảng trống dễ nhận biết.
- Dùng `MultiMeshInstance3D` chia theo vùng để loại cụm ngoài khung hình. Xen cỏ cao thấp, hoa nhỏ và bụi cây. Hòa màu chân cỏ với nền, giữ gốc đứng yên, cho ngọn và tán cây lay cùng hướng theo từng đợt gió.
- Cỏ rạp theo khoảng cách thực tới nhân vật, hồi dần khi đi qua. Giảm tác động khi rời mặt đất. Khi bay cao, cỏ dưới đường bay chỉ lay theo gió.

### Ánh sáng và hiệu ứng thiên nhiên

- Dùng một `DirectionalLight3D` cho mặt trời. Nắng vàng xiên, bóng ngả xanh. Bố trí xen kẽ khoảng nắng, vùng râm và **vùng ánh sáng xuyên tán**. Tạo cả vệt nắng trong không khí lẫn đốm sáng trên đất và cỏ. Cho chúng lay theo tán lá, đổi hướng và cường độ theo giờ, mờ khi mây che và tắt ban đêm.
- Cho bóng mây lớn, mềm trôi chậm và liên tục qua đất, cỏ, thân và tán cây. Neo ánh sáng theo cảnh để vệt nắng không chạy theo camera. Dùng sương xa, bloom và xóa phông nhẹ, giữ rõ nhân vật, chữ và vùng báo chiêu.
- Hoàn thiện hiệu ứng theo môi trường và thời điểm. Ví dụ, bụi sáng trong tia nắng, lá và cánh hoa theo gió, gợn nước và phản sáng ven bờ, đom đóm lúc chạng vạng, mưa hoặc tuyết theo mùa. Giảm mật độ ở mức Thấp nhưng giữ tương phản sáng tối và hướng gió.
- Có mức Cao/Thấp và thanh chỉnh mật độ cỏ, sức gió, giờ chiếu sáng. Chỉnh giờ để xem cảnh phải độc lập với đồng hồ gameplay.

### Kiểm thử cảnh bắt buộc

1. Xác nhận phiên bản Godot và renderer thực chạy. Dùng nhân vật thử đã đạt Trúc Cơ. Chọn một tuyến qua đường mòn, cỏ dày, tán cây và vùng nắng xuyên lá, thêm bờ nước hoặc cầu nếu có.
2. Chạy cùng tuyến khi **đi bộ, bay thấp và bay cao bằng phi kiếm**. Dùng `Space` để cất kiếm, đổi độ cao rồi hạ xuống đất hợp lệ. Kiểm tra cỏ rạp và hồi, bóng dưới nhân vật, tán cây che khuất, camera, hiệu ứng bị cắt hoặc vật thể đột ngột biến mất ở rìa màn hình.
3. Thử sáng, trưa, chiều, đêm và thay đổi sức gió. Quan sát các vệt nắng khi đứng yên lẫn di chuyển. Rời vùng rồi quay lại để kiểm tra ánh sáng và hậu kỳ không ảnh hưởng bản đồ khác.
4. Đo FPS khi di chuyển với HUD bật ở cả Cao và Thấp. Ghi GPU, độ phân giải, giới hạn FPS, VSync và kết quả riêng cho ba cách di chuyển. Mục tiêu 90 FPS. Báo rõ đoạn tụt FPS và trường hợp chưa thử, kể cả khi chưa thể mở ngự kiếm.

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

### Nhân vật chính mặc định

Mọi nhân vật chính mới và cũ dùng [bộ Song Hành](art/song_hanh/README.md). Xem tài liệu này để dựng lại atlas 60 fps và hai gói dữ liệu Godot. Thông số khung của các kiểu cũ ở trên chỉ áp dụng cho bộ cũ. Đổi giáp giữ nguyên trang phục. Xích Viêm Thương thay rìu và giữ mã vật phẩm 7.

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
