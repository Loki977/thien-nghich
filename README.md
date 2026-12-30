# Thiên Nghịch

Thiên Nghịch là game nhập vai tu tiên **2.5D, pixel art HD‑2D**, phát triển bằng Godot và GDScript. Người chơi bắt đầu là phàm nhân ở thôn Vân Khê, tìm linh căn, dẫn khí nhập thể, đột phá Luyện Khí rồi đi từ tán tu đến lập tông. Thế giới kết hợp địa hình có chiều sâu, nhân vật pixel tám hướng, thời tiết và ánh sáng ngày đêm.

Tài liệu này dành cho người phát triển và AI tiếp tục dự án. Đọc [AGENTS.md](AGENTS.md) trước khi sửa mã. Khi tài liệu và bản chạy khác nhau, kiểm tra mã đang được nạp, dữ liệu thực tế và yêu cầu mới nhất của người dùng.

## Chạy trên Windows

1. Mở [thiên nghịch play (beta).bat](thiên%20nghịch%20play%20%28beta%29.bat) ở thư mục gốc. Tệp này tìm Godot 4.7.2 trong `..\Luminara-tools\godot` và nhập tài nguyên khi cần. Cũng có thể mở [project.godot](project.godot) bằng Godot 4.7.2 và bấm F5.
2. Đăng ký tài khoản trên máy hoặc dùng tài khoản nội bộ `test` với mật khẩu `123`. Tài khoản này truy cập các nhân vật có sẵn trên máy. Dùng tài khoản riêng nếu muốn bắt đầu một lượt chơi mới.
3. Chọn máy chủ. Mỗi tài khoản có ba ô máy chủ cục bộ, mỗi ô chứa một nhân vật. Máy chủ có nhân vật sẽ tải thẳng vào thế giới. Máy chủ trống mở màn tạo nhân vật. Chọn nam hoặc nữ rồi dùng hai mũi tên bên cạnh nhân vật để xem tám hướng.

Game hiện chạy ngoại tuyến. Tên máy chủ dùng để phân biệt các hồ sơ trên thiết bị. Dữ liệu không đồng bộ giữa các máy.

### Điều khiển chính

| Phím | Chức năng |
| --- | --- |
| WASD, E, G | Di chuyển, tương tác, theo nhiệm vụ |
| Space | Từ Trúc Cơ, lần lượt ngự kiếm bay thấp, bay cao, tầng mây và hạ kiếm |
| F10 | Tại Thôn Vọng Hải, Thành Ngọc Kinh và bản thử Thôn Vân Khê, chỉnh mật độ cỏ, sức gió, giờ chiếu sáng và mức đồ họa |
| J, K, B | Đánh thường, kỹ năng, túi đồ và mặc nhanh |
| N, U | Ngồi thiền, mở bảng tu luyện và đột phá |
| M, Y | Bản đồ, cưỡi thú |
| F3, F7, F12 | Nhật ký, cửa hàng, Trấn Yêu |
| Hoạt động | [Điểm danh, nhiệm vụ, thử luyện và cơ duyên](docs/hoat_dong_offline.md) |
| Enter → Hệ thống | Xem 100 thông báo vật phẩm gần nhất trong phiên. Có thể bấm thông báo ở góc dưới bên trái để mở ngay. |
| Esc | Đóng bảng hoặc mở Tùy chọn, gồm Điều khiển và Thư |

Trong **Tùy chọn → Điều khiển**, chọn một trong 16 chức năng rồi nhấn phím mới. Delete hoặc Backspace bỏ gán, Esc hủy thao tác. Máy lưu theo nhân vật và giữ riêng các phím di chuyển, chiến đấu và hệ thống. Mặc định dùng chuột để mở Danh hiệu, Nhật nguyệt, Gia viên, Pháp khí và Hoạt động. Vào **Túi đồ → Linh thú** để xem chỉ số, trang bị và nuôi thú.

Một số chức năng mở theo tiến độ. Một giờ thực tương ứng một ngày trong game. Dẫn khí lần đầu kéo dài 8,33–30 giây thực theo linh căn. Thời gian kể trong đoạn dẫn khí chỉ mang ý nghĩa cốt truyện.

### Đi lại, giao dịch và hiển thị

- **F7 → Hiệu ứng phi kiếm** nằm dưới Kiếm Các. Chọn biểu tượng để bay thử mà vẫn giữ Xu và hiệu ứng đang dùng. Mua hoặc trang bị cần xác nhận. Từ **Yêu thích**, chọn hiệu ứng rồi bấm **Xem thử khi bay**.
- Bích Thủy tạo sóng và bọt nước. Lam Sương rải bông tuyết và tinh thể. Hồng Liên nở sen giữa các cánh hoa. Kim Quang tạo ấn xoay và bụi vàng. Tử Hà đan dải lụa và bướm tím. Hai chế độ xem dùng chung `boutique.gd::draw_wake`. Ngoài bản đồ, vệt bám theo quỹ đạo thật của nhân vật.
- Bảy thú cưỡi dùng chung họa tiết ở cửa hàng và ngoài bản đồ qua `Pixel/Astral/spirit_fx.gd::signature`. Dấu chân và vệt trên không ngoài bản đồ chỉ phát sinh khi thú thực sự di chuyển.

- Nhấn **Esc → Hình ảnh → NPC đi dạo** để ẩn người qua đường và dân chỉ trò chuyện. Mức **Nhẹ** tự ẩn, khi tăng mức đồ họa sẽ dùng lại lựa chọn trước đó. Người dẫn đường, người bán, thợ, NPC nhiệm vụ và các bến thuyền vẫn hoạt động.
- Nhấn **E** cạnh Truyền Tống Trận hoặc nhấp vào trận. Vị trí quy hoạch ở Vân Khê (999, 223), Gia Viên (387, 285), Ngọc Kinh (449, 216) và Vọng Hải (459, 242). Chỉ chọn được vùng khác đã mở khóa. Phí là 10 Xu mỗi chặng theo đường ngắn nhất trên mạng cổng, tính từ nơi xuất phát. Tự tìm đường chỉ đánh dấu đích và dùng tiếp quãng đường còn lại của mỗi khung hình khi qua điểm trung gian.
- **B** hiển thị tối đa 60 ô túi mỗi trang. **P** tìm thủ kho, hiển thị đủ 60 ô kho cạnh 54 ô túi mỗi trang. Nhấp để chuyển một món hoặc kéo sang bên kia để chuyển cả chồng. Sức chứa phụ thuộc các nâng cấp đã mua. **F7** hiển thị tối đa 16 món mỗi trang.
- Vật phẩm từ Địa phẩm trở lên hoặc cường hóa từ +5 có nền khảm màu và viền sáng chạy. Để dựng lại riêng [bộ biểu tượng](gear/relics.png), chạy `node gear/draw_relics.cjs --items-only` rồi nhập lại ảnh bằng Godot. Hình xem trước tóc, trang phục và thú cưỡi dùng tài nguyên ngoại hình của game.

## Tu luyện và Tiên lộ đến cấp 999

Nhấn **U** để xem tiến độ, ngồi thiền với **N** và xem trần cấp từng cảnh giới trong **Tiên lộ**. Từ Phàm Nhân đến Nguyên Anh, tranh nam và nữ dùng hai mẫu thiền gốc. Hóa Thần mở tranh tiên nhân, Luyện Hư mở cảnh ngân hà cùng Bát Quái. Linh lực dâng trong thân theo tầng hoặc kỳ. Khi Kim Đan vỡ và ngưng tụ thành Nguyên Anh, nhấn **Esc** để bỏ qua hoạt ảnh.

| Cấp nhân vật | Cảnh giới | Mốc cấp |
| --- | --- | --- |
| 1–100 | Luyện Khí đến Nhân Tiên | 10 cấp mỗi cảnh giới, giữ tuyến nhiệm vụ hiện có |
| 101–300 | Địa Tiên đến Tiên Đế | 20 cấp mỗi cảnh giới |
| 301–619 | Bán Thần đến Sáng Thế Thần | 29 cấp mỗi cảnh giới |
| 620–999 | Bán Thánh đến Hỗn Nguyên Vô Cực Kim Tiên | 38 cấp mỗi cảnh giới |

Luyện Khí có 13 tầng, mỗi tầng khai một huyệt. Từ Trúc Cơ, Sơ kỳ, Trung kỳ, Hậu kỳ và Viên mãn tương ứng 25%, 50%, 75% và 100% linh lực. Khi nạp bản lưu cũ, sáu bậc lần lượt chuyển thành 1, 2, 3, 3, 4, 4. Từ Địa Tiên, bốn kỳ chia theo dải cấp của từng cảnh giới. Cảnh giới cuối chỉ viên mãn ở cấp 999. Cần tích đủ linh khí và vượt kiếp để lên đại cảnh giới tiếp theo.

Từ Đại Thừa, Đạo Quả tăng 10% phòng ngự ở bước tính chỉ số cảnh giới. Riêng trong Độ Kiếp, thiên lôi báo trước 1,5 giây rồi trừ 1% HP tối đa mỗi 60–180 giây chơi, kể cả trong thôn, khi đang bay hoặc ngồi thiền. Đồng hồ tạm dừng khi nghỉ, trong các bảng tạm dừng và khi đang thực hiện thử thách độ kiếp.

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

Khi sửa hiệu ứng, giữ cùng đồng hồ với [năm phép](hero/five_arts.gd). Kim cuộn mảnh vật chất về đích, Mộc cuốn lá từ chân khi nhảy, Thổ dựng bảy mũi đá quanh điểm đánh. Thủy và Hỏa theo cổ tay lúc tụ, chuyển sang đạn khi phóng. Mỗi loạt dùng chung tiếng phóng và giới hạn tiếng trúng dồn nhau. Chỉ phát tiếng trúng mục tiêu sau khi hệ thống chiến đấu xác nhận. Giữ tách biệt hiệu ứng tại điểm rơi với sát thương. Biểu tượng, số phím, tên hoặc thời gian hồi và vạch hồi phải cùng chỉ một phép.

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

- Tu Tiên tăng Công 12%, Tu Thần tăng Thuật 12%. Phái và giới tính độc lập. Mặc định nam dùng Mặc Phong, nữ dùng Thanh Liên, kể cả khi mở nhân vật có dữ liệu tóc cũ. Đổi trang bị giữ nguyên trang phục, chỉ vũ khí đổi theo ô đang mặc. Có thể chọn [ngoại trang và tóc](#bàn-giao-ngoại-trang-vân-y) riêng trong F7.
- Kiếm Tu và Thể Tu cũ được đọc thành Tu Tiên. Pháp Tu và Phù Tu cũ được đọc thành Tu Thần. Bí kíp, vũ khí phòng thủ dùng chung. Nhân vật cũ chưa chọn phái có thể xác nhận ở nhiệm vụ Chọn đạo. Giữ nguyên mã vật phẩm và mã nhiệm vụ khi cập nhật.
- Chỉ phát triển nhánh 2.5D. Giữ boss ngoài dã ngoại, tuyến tán tu lập tông và tiến trình Phàm Nhân → Luyện Khí → Trúc Cơ. Đừng khôi phục nhiệm vụ gánh nước hoặc các cảnh giới khởi đầu đã bỏ.

## Tìm đúng nơi sửa

Xem [bàn giao Lôi Cổ Long](tools/CanhSac/VanCac/README.md#bàn-giao-lôi-cổ-long) để tiếp tục chỉnh ngoại hình, vùng báo chiêu và trận thử ở Hàn Nguyệt Hồ.

Xem [ghi chú cho phiên sau về kỹ năng vũ khí](docs/he_thong_ky_nang_vu_khi.md#ghi-chú-cho-phiên-sau) để tiếp tục từ đợt gần nhất, tra ma trận chiêu, hiệu ứng và kiểm thử.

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
| W, E, ← → | Đổi kiếm / thương, đổi màu, xoay qua tám hướng |
| H, R, M, Esc | Đổi trúng / hụt, đặt lại, bật tắt âm, thoát |

Kiếm chém chéo, thương đâm theo trục cán. Nhịp thứ hai bổ dọc, nhịp cuối xoay quét. [Song Hành](tools/CanhSac/Pixel/SongHanh/song_hanh.gd) lấy các khung trụ chân, tăng tốc và thu thế từ bộ động tác của nhân vật. Các dải sáng phụ uốn quanh đường vũ khí, khi đâm thì xoắn dọc cán, khi xoay thì trải thành các cung quanh thân. Vệt vung vẫn hiện khi hụt. Chớp va chạm, khựng và tiếng trúng chỉ phát khi thật sự tiếp xúc.

J cận chiến dùng hồi chiêu trong `skill/main/j/1` có tính tốc độ trang bị. Với hoạt ảnh 0,31 giây, tiếng vung bắt đầu trước vệt khoảng 35 ms. [Vệt lưỡi liềm](shock/crescent.gdshader) xuất hiện từ 20% đến 56% động tác và lấy mũi vũ khí từ khung hình thật. [Đòn đánh](shock/melee.gd) xét trúng một lần ở 36%, theo vị trí lúc vung. Mục tiêu thoát tầm hoặc động tác bị ngắt trước đó sẽ không nhận đòn. Khựng 56 ms khi trúng, 72 ms ở nhát xoay cuối. Nhát cuối giữ hệ số sát thương và bán kính hiện có. Tay không dùng khớp tay. Tu Thần vẫn gọi phép ở điểm đích.

Màu lấy từ ngoại hình Băng Lam, Xích Hồng, Tử Điện hoặc Thanh Ngọc. Tùy chỉnh màu và số hạt của J trong Đồ Giám vẫn có hiệu lực. Màu chỉ đổi hiệu ứng. [Âm thanh mới](shock/weapon_audio.gd) được tổng hợp tại chỗ bằng GDScript, gồm gió vung, va chạm với thân thể, giáp, đá, gỗ và lớp băng, lửa, lôi. Mỗi tiếng có ba biến thể và dao động cao độ ±6% quanh tông của đòn. Các tiếng này dùng thanh Hiệu ứng và nút tắt âm của game. Không dùng mẫu âm bên ngoài hay trích hình từ GIF tham khảo.

Vệt J nội suy giữa các điểm mũi vũ khí, phân biệt đâm thương và quét ngang. Khi thêm âm thanh, dùng bộ sinh 24 kHz trong [weapon_audio.gd](shock/weapon_audio.gd), giữ ngẫu nhiên hiệu ứng riêng khỏi chiến đấu. [Bước chân](tools/CanhSac/east_game.gd) theo hai mốc mỗi chu kỳ di chuyển. Chọn nền lát hoặc đất theo vùng, ưu tiên tuyết rồi mặt cầu. Đi và chạy dùng [hai bộ mẫu riêng](art/song_hanh/README.md). Năm thú chạy chia ba nhóm tiếng chân, hai thú bay không phát bước. Khi đứng yên, lướt hoặc bay không phát bước. Dùng `music.shutdown()` khi thoát cảnh để giải phóng cả tiếng rừng và hai kênh nhạc đang chuyển hoặc tạm dừng.

[Tiếng kiếm](audio/sword.wav) gồm 3 biến thể vung (Freesound Community 36274) và 3 biến thể chém trúng (Universfield 352708), mỗi mẫu 250 ms. Các chiêu dùng `sword` dùng chung tiếng vung. Đòn J bằng kiếm chỉ phát `sword_hit` khi trúng phần không giáp của mục tiêu mềm, tối đa một lần mỗi nhát. Giữ tiếng kim loại và đá riêng. Đã thử 480 tình huống và đo âm trong Godot. Khi đổi mẫu, kiểm tra cả nhát hụt và nhát trúng.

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
| [Ngự Kiếm](audio/ngu_kiem.ogg) | Ba bậc bay, giữ nguyên câu nhạc khi đổi độ cao |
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

## Vô Diện Kiếp Chủ ở Cấm Khu

Trong menu mod **F11**, chọn **Mở khóa Cấm Khu** để bỏ điều kiện cảnh giới và nhiệm vụ Tử Lan Thảo trong phiên thử. Nút đổi thành **Đến Cấm Khu** để vào qua màn cảnh báo. **Mở khóa tất cả** cũng cấp quyền này. Muốn quay về khi chưa mở các cổng lân cận, chọn **F11 → Thử chiến → Về Thôn Vân Khê**. Bản lưu gốc và tiến độ nhiệm vụ được giữ nguyên.

Boss ở đàn đá phía tây Cấm Khu, tọa độ bản đồ (80, 239). Từ Độ Kiếp, boss sẽ phát hiện người chơi trong phạm vi 420. Người chơi cảnh giới thấp hơn có thể đến gần và nhấn E hoặc đánh trước. Linh thú không tự mở trận. Trận không giới hạn thời gian. Khi người chơi rời phạm vi 1.120, boss ngắt chiêu, trở về đàn và hồi đầy HP cùng giáp.

- Boss mặc định ở cấp 90, Độ Kiếp Viên mãn. Boss đón hướng chạy, áp sát bằng đường bộ hoặc bay. Sau một chuỗi búa hoặc khi đối thủ liên tục kéo giãn khoảng cách, boss có thể dùng Huyết Vũ. Từ 66% HP, khe nứt gây bỏng. Dưới 33% HP, boss cuồng hóa, bổ búa và bắn gai nhanh hơn.
- **Huyết Vũ** kéo dài 20 giây. Sáu xoáy máu phóng [Huyết Nhận](art/kiep_chu/huyet_nhan.svg) hình thoi đỏ, có vòng xé gió và đuôi lửa. Đường bay và va chạm dùng chung đường cong trên màn hình. Nhân vật và linh thú có thể trúng dọc đường bay dù đứng ngoài vòng đỏ. Mỗi mũi chỉ đánh mỗi mục tiêu một lần, kể cả lúc chạm đất. Khi boss lơ lửng, mỗi đòn chỉ gây 1 sát thương, không phá giáp và không thể hạ boss. Mũi nhận cắm sâu 12% theo góc tiếp đất, tồn tại gần 2 giây rồi tan. Trúng đòn bị đẩy lùi và tích Huyết Ấn. Mỗi ấn tăng sát thương đợt sau, đủ 10 ấn sẽ tử vong. Hết mưa xóa ấn, phải chờ ít nhất 35 giây mới có đợt tiếp theo.
- **[Tẩy Địa](hero/tay_dia.gd)** là chiêu thứ ba, dùng mã `skills.3` để giữ cấu hình Huyết Xích cũ. Khi Huyết Vũ đang hồi, boss có thể quét 6 đợt trong 15 giây, mặc định hồi 32 giây sau khi quét xong. Mỗi đợt, 6 tay đổi hướng ngẫu nhiên, mỗi tay một trục riêng. Dải đỏ cố định từ lúc tụ sáng và chừa chỗ né gần người chơi. Tia đỏ tím hạ xuống trong 1,35 giây rồi kéo nhanh trong 0,89 giây.
- Mỗi đợt chỉ đánh nhân vật và linh thú tối đa một lần mỗi mục tiêu, khi đầu tia quét qua vị trí chân trong dải đỏ. Khi bắt đầu chiêu, vết bỏng từ búa tắt để giữ ô né an toàn. Thân tia trên không, vết cháy và khói đều vô hại. Tia chạm cây hoặc tường trong lãnh địa mới làm đổ và bắt lửa. Cây mọc lại sau 11 giây khi người chơi đã tránh gốc. Đã thử 36 lượt, hai mép dải, ô né, linh thú, vật cản, ngắt chiêu và hai góc camera. Khi chỉnh bề rộng ở Đồ Giám, kiểm tra lại khoảng trống giữa các tia bằng `hero/check_kiep_chu.gd`.
- **Huyết Xích** kích hoạt một lần mỗi trận khi boss còn từ 50% HP trở xuống, sau khi hết mưa, hết quét hoặc hết choáng nếu đang vỡ giáp. Trong 5 giây, xích trói nhân vật, boss bước tới, bay lên tụ máu quanh đầu búa rồi lao xuống. Đòn trúng ở giây 3,75 lấy 40% HP tối đa, bỏ qua né và kháng. Hố sâu thu lại sau 8 giây. Camera và điều khiển tự trở về sau cảnh.
- **[Vô Miện Thần Trang](data/vo_mien.gd)** chỉ rơi từ Vô Diện Kiếp Chủ. Lần đầu mỗi nhân vật hạ boss sau cập nhật sẽ rơi đúng một món Thần Trang. Các lần sau mặc định có 45% không rơi trang bị, 46% chỉ rơi đồ phẩm thấp hơn và 9% có Thần Trang. Mỗi lần rơi tối đa hai món. Nhặt mỗi món mới mở vĩnh viễn một dòng thuộc tính. Mặc đủ sáu món sẽ hiện ngoại hình riêng. Tháo một món sẽ trở về ngoại hình cũ.
- **[Hóa thân Vô Miện Thần Chủ](hero/incarnation.gd)** mở vĩnh viễn khi nhặt đủ 6 món khác nhau. Nhấn **0** hoặc bấm **Hóa thân** để điều khiển Thần Chủ trong 30 giây. Thuộc tính, chỉ số và lực chiến tăng 40%, tỷ lệ HP và MP được giữ khi chuyển dạng. Vòng vàng dưới chân phân biệt người chơi với boss. Hết giờ hoặc tử trận sẽ trả lại thanh chiêu cũ và bắt đầu hồi 5 phút. Thời gian ngoại tuyến được trừ vào thời gian chờ.
- **[Chiêu hóa thân](hero/divine_skills.gd)** dùng phím **1** Búa Trấn Địa, **2** Huyết Vũ, **3** Tẩy Địa, **4** Huyết Xích hoặc bấm từng ô. Giữ **J** để tự đánh bằng búa, nhấp trái để chọn hướng. Huyết Vũ và Tẩy Địa tiếp tục khi di chuyển hoặc ra chiêu khác. Chạy `hero/check_incarnation.gd` với `-- test offline memory` để kiểm tra, thêm `picture` khi chạy có đồ họa để xem thanh chiêu và thử chuột.
- Khi thay đổi khung Song Hành, chạy `node tools/CanhSac/Pixel/SongHanh/VoMien/pack.cjs` sau khi dựng lại khung gốc. Thêm `nu` ở cuối lệnh để chỉ dựng bản nữ. [Tóc nữ](tools/CanhSac/Pixel/SongHanh/VoMien/layers.cjs) dùng [bốn góc tóc pixel](tools/CanhSac/Pixel/SongHanh/VoMien/hair.png) cho phần mái, tóc sau và hai lớp buông trước vai. [Khuôn mặt](tools/CanhSac/Pixel/SongHanh/VoMien/face.cjs) giữ nguyên theo nhân vật. Chạy `hero/check_vo_mien.gd` với `-- test offline memory` để kiểm tra ngoại hình, đồ rơi và lưu tiến độ.
- **F11 → Thử chiến → Thử Huyết Vũ / Thử Tẩy Địa / Thử Huyết Xích** đưa thẳng đến chiêu tương ứng trong phiên thử. Tắt Bất tử để kiểm tra sát thương và tích ấn.
- Để thử riêng, vào **F11 → Thử chiến → Vô Diện Kiếp Chủ**. Để xem chậm, mở [Đồ Giám](Develoop%20admin.bat) → Boss → Vô Diện Kiếp Chủ → Búa Trấn Địa hoặc chạy `& ".\Develoop admin.bat" kiep-preview` trong PowerShell. Chọn hướng, tốc độ 0,25× và bật **Khung xương**. Space tạm dừng, phím trái/phải đổi khung.
- [Khung xương](art/kiep_chu/skeleton.gd) dùng 284 xương. Game và Đồ Giám dùng chung [bộ dựng hình](art/kiep_chu/puppet.gd). [Đầu búa](art/kiep_chu/hammer.gd) giữ mặt đập theo hướng bổ. Ba nhát chạm đất ở khung 12, 24 và 36 trong 40 khung. Bán kính lần lượt bằng 100%, 135%, 170% và sát thương bằng 100%, 120%, 145% mức cơ bản. Chỉ nhát cuối mở khe nứt dài 760, từ pha hai dài 930. Diện tích đàn đá tăng gấp ba, bán kính lãnh địa vẫn là 1.120. Búa Trấn Địa, cú bổ Huyết Xích, đòn giậm và vỡ mai của boss rùa dùng [tiếng đá vỡ](audio/rock_slam.wav) từ LordSonny 184891, cắt phần dẫn để khớp lúc va chạm.
- [Cấu hình](data/kiep_chu.gd) và [xử lý chiến đấu](hero/kiep_chu.gd) dùng mã Đồ Giám `combat/atlas/kiep_chu`. Chạy `godot --headless --path . --script hero/check_kiep_chu.gd -- test offline memory` để thử khớp cầm búa, vùng trúng, tích ấn, sát thương Huyết Xích, camera, giáp, rút lui và đồ rơi. Đã thử trúng trên đường bay, chống trúng lặp, đủ 20 giây và xem hai góc camera. Khi đổi dáng Huyết Nhận, đối chiếu lại vị trí đầu mũi với điểm va chạm.

## Đồ họa môi trường

### Bản đồ và địa hình ngày 28/12/2026

Camera chung nhìn xuống 37,6° so với phương ngang, không xoay chéo. Tỷ lệ nén trục sâu của dữ liệu bản đồ vẫn là 0,58. Dùng màu nắng ấm, bóng lam và nước ngọc ở Vân Khê làm chuẩn. Giữ sắc riêng của rừng trúc, hồ băng, núi lửa và vùng sấm. Vân Khê có thêm hai dải diên vĩ và lau ven cầu gỗ.

| Vùng | Thay đổi và điểm thử |
| --- | --- |
| Ngọc Kinh | Khung 1280 × 800, gấp đôi mỗi chiều và bằng 12 lần diện tích khung Vân Khê. Giữ tọa độ phố cũ, cổng và bốn bến thuyền. Thêm 29 nhà, đại điện, 6 tháp, 2 lầu trên cây, 5 cổng trăng, 2 cụm thác và 18 cầu. Thử Thác Tây (175, 478), lầu cổ thụ (320, 479), tháp đảo (584, 615) và đại điện (928, 120) ban đêm. |
| Vọng Hải | Khung 848 × 456, theo tỷ lệ thế giới có diện tích gấp 3,17 lần khung Vân Khê. Bốn cầu nối các lối đi, đảo phía đông có hải đăng, cổng trăng, đầm sen và phố cảng. |
| Ngoại cảnh | Mở thêm đất và đường đến đài ngắm cảnh ở 10 vùng có bãi quái ngoài Cấm khu. Giữ bãi quái, cấp, điểm sinh và đường nhiệm vụ cũ. Hư Trúc Uyển có cổ thụ, Hồ Song Ấn có đôi ấn, Dạ Kiều có đèn và thuyền, Lôi Đình Cốc có trụ sét, Thiên Môn Đài có vòng ngũ hành. Mã 3 và 4 chỉ phục vụ dữ liệu cũ. |

Ở Ngọc Kinh, các đường lát đá nối sân và cổng của 21 cụm tường bao mới. Thử đường chính (720, 209), sân phía đông (1152, 178) và tháp đảo (584, 602). Cổng có lối đi bộ, tường chặn đi bộ và cho phép bay qua. Dân đi dạo theo các đường trong [jade_gardens.gd](hamlet/jade_gardens.gd).

Mở **M**, chọn bản đồ khu vực và nhấp dấu ngọc để đi đến thắng cảnh. Tọa độ trong bảng tính theo đơn vị quy hoạch, tức vị trí game chia cho `z.s`. Bản đồ nhỏ và bản đồ khu vực dùng chung các đường bờ có trong dữ liệu địa hình.

**Đường bay ở Vân Khê.** Trước đây, đường viền đi bộ thắt lại ở cầu gỗ nên nhân vật mắc ở hai bờ khi bay ngang qua suối. [zones.gd](zones.gd) dùng bao lồi của làng làm ranh giới riêng cho phi kiếm và tọa kỵ bay. Chuột phải và bản đồ M dùng đường bay thẳng, kể cả khi vừa cất kiếm. Đi bộ và hạ kiếm vẫn xét mặt đất, cầu, vật cản và công trình. Đã thử 12 tuyến, hai cách điều khiển, ba tầng phi kiếm và một tọa kỵ bay. Trước khi sửa có 64 lượt bị chặn, sau khi sửa đạt 96/96. Kiểm tra lại bằng `hero/check_vankhe_view.gd` với `-- test offline`.

[Sinh cảnh](hamlet/habitat.gd) dùng cùng đường viền để tô mặt đất và xét vị trí chân. Nước nông màu ngọc giảm 30% tốc độ di chuyển. Dung nham màu cam trừ 5% HP tối đa mỗi giây đứng trong vùng và có thể gây tử trận. Đường tự tìm ưu tiên vòng qua dung nham. Khu an toàn, điểm vào, thời gian bảo hộ sau hồi sinh và lúc đang bay được miễn. Hồ sâu và miệng núi lửa vẫn là địa hình chặn đường. Hạ kiếm ở bờ, đi bộ vào vùng màu để thử. Không thêm bãi quái ở các khu mới.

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

- [Vệt nắng](hamlet/day_shafts.gd) dùng mặt phẳng 3D neo chân tại địa hình, mặc định kiểm tra chiều sâu. Lấy độ nghiêng từ hướng mặt trời và giới hạn góc sát đường chân trời. Đỉnh và độ cao của [shader](hamlet/jade_sun.gdshader) cùng đơn vị với lưới, nút cha đã chia 8. Tránh áp tỷ lệ lần nữa hoặc dán vệt sáng theo màn hình. Giảm nắng khi có tuyết, giữ ngoại lệ Ngọc Kinh chỉ có vệt vào mùa hạ. Đây là mô phỏng tán xạ trên mặt phẳng.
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

Mọi nhân vật chính mới và cũ dùng [bộ Song Hành](art/song_hanh/README.md). Xem tài liệu này để dựng lại atlas 60 fps, hai gói gốc và [hai gói chuyển động bổ sung](art/song_hanh/README.md#gói-chuyển-động-dùng-chung). Thông số khung của các kiểu cũ ở trên chỉ áp dụng cho bộ cũ. Đổi giáp giữ nguyên trang phục. Xích Viêm Thương thay rìu và giữ mã vật phẩm 7.

Ngoại lệ khi mặc [Vân Y hoặc tóc rời](art/song_hanh/README.md#ngoại-trang-vân-y-và-tóc) áp dụng cho nhân vật chính trên các bản đồ. Giữ khớp, nhịp và tỷ lệ Song Hành. Số tư thế giới hạn của bộ nguyên thân là phần đang hoàn thiện, không thay thế chuẩn hoạt ảnh bên dưới.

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

## Quy ước và bàn giao

- **Đồng bộ Git (28/12/2026)** · Đã đối chiếu `main` với `origin/main` tại `7851786`. Commit tạo nhầm được giữ trên nhánh cục bộ `backup/local-fdc3bfa` để có thể lấy lại từng file. Hai lệnh `.\git-pull.cmd` và `.\git-push.cmd` được giữ riêng trên máy. Xem `git status --short` trước khi đẩy vì lệnh push tự commit cả file mới và file xóa.

### Chuẩn chung

- **Kích thước trong thế giới** · Đợt sửa chiêu thương giảm 20% so với mốc trước. `codex_rules.gd::FIGURE` áp dụng cho người chơi, người ngồi trên yên và NPC, gồm đám đông. Giữ chân hoặc yên làm mốc. Vùng bấm và nhãn NPC theo `figure_scale`. Cỡ chữ, camera, quái, boss, linh thú đồng hành và thân tọa kỵ giữ nguyên. `skill_rules.gd::VISUAL` điều chỉnh kích thước phần hình của chiêu người chơi. Giữ dấu báo, điểm đến và va chạm của các phép cũ. Riêng [hai chiêu thương](art/song_hanh/README.md#chiêu-thương) dùng bán kính mới cho cả hiệu ứng và vùng trúng.
- Dùng [biểu tượng](tools/CanhSac/hud_icons.gd) và [khung bảng](tools/CanhSac/hud_ink.gd) chung. Nền xanh mực, viền đồng, chữ ngà, điểm nhấn ngọc. Thẻ đang chọn có viền vàng và dấu hình thoi để phân biệt cả khi khó nhận màu. Giữ nhãn chữ và phím tắt. Khi bay, đặt hướng và độ cao cùng hàng trên các bản đồ có chỉ hướng. Nhường vị trí này cho thanh boss. Bố cục và zoom riêng của Vân Khê được mô tả bên dưới.
- Tra [nơi sửa và luồng nạp](#tìm-đúng-nơi-sửa) trước khi đổi mã. Giữ [quy ước nhân vật](#quy-ước-nhân-vật), [màu phẩm chất](#màu-phẩm-chất-và-độ-hiếm-của-vật-phẩm) và các quy tắc gameplay theo từng mục ở trên. Cập nhật tại nguồn khi có quyết định mới, ghi rõ phần thay thế và ngoại lệ.
- Theo [chuẩn môi trường Vọng Hải](#đồ-họa-môi-trường) và [quy ước hoạt ảnh](#dựng-hình-và-hoạt-ảnh). Giữ nét pixel trên địa hình 3D, điểm neo chân, tay và yên cưỡi. Dùng tài nguyên có quyền sử dụng, ghi nguồn và giữ thông báo giấy phép khi có tài nguyên bên thứ ba.
- Khi đổi camera hoặc HUD, kiểm tra phép chiếu hai chiều, nhãn và vùng bấm trên cùng khung hình. Trong `hud.gd`, dùng `add()` cho vùng bấm và cùng phép biến đổi với phần vẽ. Thử chuột, phím tắt, ẩn/hiện bằng F4 và đi qua cổng rồi quay lại. Khi sửa cảnh, làm đủ [kiểm thử cảnh](#kiểm-thử-cảnh-bắt-buộc).

Ghi bàn giao theo phần việc ngay dưới quy ước liên quan. Giữ lý do, phạm vi và kết quả có thể kiểm tra lại, đánh dấu điều chưa thử. Chỉ đưa thử nghiệm vào chuẩn chung khi đã thống nhất phạm vi áp dụng.

### Thử nghiệm riêng tại Thôn Vân Khê

Chỉ áp dụng cho `field_id == 0`. Các thông số sau phục vụ thử nghiệm bố cục làng và độ dễ đọc ở quảng trường. Các vùng khác giữ thiết lập riêng.

- **Cảnh và ánh sáng.** [khe_grove.gd](hamlet/khe_grove.gd) kế thừa `sea_meadow.gd`, dùng hạt giống cố định rồi trả trạng thái ngẫu nhiên. Viền hoa thấp, đá và cờ ngọc dẫn mắt về lối đi. Nắng ấm, bóng lam, nước ngọc và điểm san hô tách các lớp cảnh. Hòa vệt nắng với bóng mây, làm mờ mái che người chơi. Dùng F10 thử giờ sáng và gió độc lập với đồng hồ game.
- **Tỷ lệ.** `zones.gd` đặt zoom mặc định 0,81 thay cho 1,04. [vankhe.gd](hamlet/vankhe.gd) dùng độ lệch 77 thay cho 111 để thấy thêm cảnh quanh nhân vật. Mốc thử ban đầu 8–9% chiều cao khung hình nay là 6,4–7,2% sau yêu cầu giảm 20%. Dùng chung phép chiếu cho NPC, linh thú, tọa kỵ và chiêu, giữ nguyên phạm vi tương tác. Đám đông trang trí có hệ số riêng trong `tools/CanhSac/Cho/crowd.gd`.
- **HUD.** [khe_hud.gd](hamlet/khe_hud.gd) dùng khung logic 1440×810. Bên trái lần lượt là hồ sơ với hai thanh HP/MP, linh thú khi xuất trận và nhiệm vụ. Bản đồ và công cụ ở bên phải, thao tác ở đáy. Nút chức năng chỉ hiện phím đã gán. Theo `game-ui-ux` và tài liệu `color-expert`, dùng nền xanh mực `#0C2630` / `#164849`, chữ ngà `#FFF5DA`, hành động vàng `#FFDA8F`, gợi ý ngọc `#A9EFDA`. Sáu cặp chữ trên nền đặc đạt 7,62–14,47∶1. Khi thay màu, kiểm tra thêm trên nền cảnh thực có độ trong suốt.
- **Nhãn.** Ưu tiên NPC đang trỏ, sau đó NPC gần nhất trong 166 đơn vị, mở đến 330 cho mục tiêu nhiệm vụ. Chỉ hiện tối đa một nhãn từ danh sách NPC, né HUD và người chơi. Khi đã có nút E, bỏ nhãn lặp của cùng NPC. Nhân vật có dấu ngọc và hiện danh hiệu khi trỏ, nhường chỗ cho lời nhắc tương tác.

### Bàn giao bản thử Vân Khê

Chơi theo [hướng dẫn Windows](#chạy-trên-windows). Từ gốc dự án, chạy bài thử có dựng hình với tài khoản thử ngoại tuyến bằng PowerShell.

```powershell
& "..\Luminara-tools\godot\Godot_v4.7.2-stable_win64_console.exe" --path . --disable-vsync --script hero/check_vankhe_view.gd -- test offline bench
```

- [Bài thử](hero/check_vankhe_view.gd) đã báo `VK DONE failures 0`. Ảnh cục bộ ở `.godot/vankhe_review/`. Lệnh tạo lại ảnh sau sửa, ảnh `before_*` là mốc cũ lưu riêng trên máy. So hai khung cùng thời điểm chỉ ẩn/hiện sprite nhân vật, loại chữ và bóng. Tại sân đình (319, 210), cao 80/720 px trước sửa, 60/720 px (8,33%) và 92/1080 px (8,52%) sau sửa.
- Đã thử đường qua cầu, bay hai độ cao, hạ kiếm, Tạ Vân bằng E và chuột, dẫn đường, 10 nút HUD ở hai độ phân giải, F4, F10, bốn giờ sáng/tối, linh thú, Bạch Lộc, Hỏa Cầu và Khống Thủy. Rời làng và quay lại đạt cả bài `hero/check_village_return.gd`.
- Godot 4.7.2 Compatibility, RTX 4060, 1280×720, HUD bật, VSync tắt, giới hạn thử 90 FPS. Trung bình đi bộ / bay thấp / bay cao lần lượt là 90,3 / 88,8 / 90,7 ở Cao và 90,1 / 90,4 / 90,5 ở Thấp. Mẫu ngắn 183–277 khung mỗi lượt, khung lâu nhất 16,1 ms gần cầu khi đi bộ ở Thấp.
- **Đã xử lý ở lượt toàn game.** `tools/CanhSac/check_camera.gd` từng dừng ở vùng 9. Đã cấp đủ điều kiện cho hồ sơ thử và kiểm tra `field_id` thay vì mã địa hình dùng lại. Giữ luật mở vùng. Đã qua 15 vùng, sai số chiếu ngược lớn nhất 0,0384 đơn vị. Các việc còn mở được ghi dưới đây.

### Bàn giao đợt nâng cấp toàn game

**Đã kiểm tra Né, chữ sát thương, lò rèn và Linh Cảnh.** Lượt chơi 1–100 vẫn dừng ở cấp 10 theo yêu cầu chủ dự án. Không tự tiếp tục lượt cân bằng. Xem [kết quả và việc còn lại](QA_lo_trinh_3_16.txt). Các hệ số thuộc tính dưới đây đang dùng thử.

- **Hồ sơ → Thuộc tính** có hai trang cho chiến đấu và tu luyện. Trong túi B, rê chuột lên đồ để xem thay đổi khi mặc. Mở L → Nội công để xem thưởng theo bậc. F11 cho phép chỉnh thử từng tỷ lệ trong phiên riêng. Đồ Giám → Chiến đấu → Thuộc tính % dùng đơn vị phần trăm cho quái và boss.
- **Né tránh** của người chơi có trần 25%. Tỷ lệ né thực tế bằng Né tránh trừ Chính xác của bên đánh, thấp nhất là 0%. Ví dụ 24 điểm Nhanh nhẹn cho 9%, thêm giày bậc 2 cường hóa +2 được 10,4%. Gặp đối thủ có 3% Chính xác thì còn 7,4%. Chỉ hiện “Né” khi chỉ số vô hiệu đòn đã chạm. Đánh hụt, lướt và miễn đòn không hiện chữ này. Né không mất máu, giáp hay nhận hiệu ứng kèm đòn. Sát thương định kỳ đã gắn không xét né lần nữa.
- **Bạo kích** bị trừ tỷ lệ bởi Kháng bạo. Giảm sát thương bạo chỉ giảm phần sát thương cộng thêm. Xuyên giáp giảm Thủ dùng để tính sát thương, không bỏ qua thanh giáp boss. Giảm sát thương của nhân vật tối đa 65%. Xuyên giáp, Giảm sát thương bạo và Kháng khống chế tối đa 80%. Linh thú dùng riêng máu và thủ, cùng chủ hưởng Né, Kháng bạo và Giảm thương.
- **Nguồn thưởng** gồm trang bị người và thú, 14 nội công, 18 pháp khí, ngọc F7 và F12, linh thú theo cấp và sao, thú ấp đang đồng hành, vũ khí bản mệnh, bí kíp, tọa kỵ và phi kiếm đang chọn. Sáu pháp bảo F8 có thêm thuộc tính tăng theo tinh luyện. Các món cũ tự tính thưởng khi nạp. Trang phục thuần trang trí giữ nguyên.
- **Tu luyện** cộng tốc độ vào linh khí khi thiền. Ngộ tính tăng EXP thiền và nghỉ từ cấp 20 đến 99. Uy lực ngũ hành cộng thêm 2 điểm phần trăm mỗi bậc linh căn hợp hệ. Mộc giảm hồi chiêu, Kim, Thủy, Hỏa và Thổ tăng sát thương. Xem các phép và tám loại kháng trong Hồ sơ.
- Dịch vụ tại bốn vùng an toàn dùng ID riêng. F7 có Thực Quán và bình EXP ở Đan Phường. F12 mở Khảm ngọc hoặc Linh Cảnh từ Luyện Khí tại vùng an toàn. Lượt 10 phút, 12 đợt, 2 lượt/ngày. Trừ lượt và bình khi vào, thưởng theo điểm khi kết thúc. Thoát game giữa lượt mất thưởng. Hệ số thử 12% EXP một cấp ở đúng cảnh giới, giảm khi chọn bậc thấp. Giao diện khảm dùng khung đồng, ngọc và dấu chọn riêng theo [game-ui-ux](.agents/skills/game-ui-ux/SKILL.md), phù hợp cao với trạng thái ô và phân cấp thao tác.
- Các vùng dùng chung lớp lá và đom đóm theo giờ, sương 3D chỉ ở bậc bay thứ ba. Đã bổ sung cảnh riêng theo địa hình, khớp chân thú chạy, hiệu ứng ngũ hành và pháp khí. Chưa nghiệm thu hình ảnh cuối, đầy đủ ngoại trang hoặc cân bằng. Các ghi chú dưới đây là mốc lịch sử.

### Kiểm tra bản đồ và vũ khí ngày 28/12/2026

Godot 4.7.2 Compatibility, Intel Iris Xe, 1280 × 720, HUD bật, mức Cao, VSync tắt, giới hạn 90 FPS. Bảng ghi lượt đo đủ 15 vùng, mỗi chế độ lấy 54 khung trên một đoạn ngắn, gồm lúc tới đích. Cột cuối đo sau khi hạ kiếm. Đây là kết quả tại điểm thử, có thể thay đổi theo cảnh, thời tiết và tải máy.

| Vùng | Đi bộ | Bay thấp | Bay cao | Tầng mây | Sau hạ |
| --- | ---: | ---: | ---: | ---: | ---: |
| Vân Khê | 46,8 | 47,2 | 44,6 | 43,1 | 47,4 |
| Đồng Kim Diệp | 52,3 | 50,8 | 50,5 | 41,9 | 53,7 |
| Trúc Lâm | 54,5 | 54,2 | 56,7 | 53,6 | 54,0 |
| Gia viên Thanh Vân | 69,2 | 69,8 | 70,2 | 69,6 | 67,9 |
| Xích Vân Cốc | 37,7 | 38,6 | 36,5 | 36,4 | 53,6 |
| Hàn Nguyệt Hồ | 55,7 | 59,0 | 54,8 | 50,1 | 55,1 |
| Thiên Khuyết | 59,4 | 62,6 | 63,2 | 58,5 | 62,1 |
| Hư Trúc Uyển | 67,5 | 70,2 | 69,3 | 66,5 | 66,9 |
| Hồ Song Ấn | 66,4 | 67,4 | 66,3 | 64,9 | 65,6 |
| Vân Khê Dạ Kiều | 65,8 | 67,4 | 67,6 | 64,8 | 65,5 |
| Lôi Đình Cốc | 65,7 | 65,5 | 64,7 | 61,8 | 64,7 |
| Thiên Môn Đài | 64,7 | 64,6 | 65,3 | 62,0 | 62,9 |
| Cấm khu | 41,6 | 35,4 | 47,4 | 37,1 | 48,3 |
| Ngọc Kinh | 61,9 | 63,2 | 64,2 | 63,6 | 58,4 |
| Vọng Hải | 78,1 | 77,5 | 68,3 | 64,4 | 42,3 |

Đo thêm 76 khung di chuyển qua lại sau khi giảm xử lý bản đồ nhỏ, theo thứ tự năm cột trên. Ngọc Kinh đạt 69,1 / 71,0 / 71,8 / 71,4 / 73,4. Vọng Hải đạt 84,1 / 87,7 / 77,6 / 87,3 / 87,7. Xích Vân Cốc đạt 53,9 / 55,7 / 53,5 / 52,7 / 54,0. Lượt đo bổ sung không phủ đủ 15 vùng, hai đoạn sau hạ kiếm ở vùng 12 và 13 đi quá ngắn để đối chiếu. Dừng tối ưu FPS tại đây.

Đã kiểm tra 20 dấu thắng cảnh, 75 lượt thi triển ở 15 vùng, phép chiếu camera, lãnh địa và dấu báo của sáu trường hợp boss. Bài thử J đạt 480 tổ hợp đòn, hướng, màu và trúng/hụt. Các phép thử dùng hồ sơ ngoại tuyến riêng.

**Nghiệm thu giao diện cấp 40 và 100 · chờ chủ dự án xác nhận.** Bản sao trong `%TEMP%\ThienNghich-UI-7791648a185c4e0b870b97edaefc5665` có hai tệp `Thu-cap-40.cmd` và `Thu-cap-100.cmd`. Mỗi lần mở tạo nhân vật mới trong bộ nhớ. Godot dùng `OfflineMultiplayerPeer` và thư mục dữ liệu riêng. Đã tách `data/online`, `tests/online` khỏi bản chạy và bổ sung dữ liệu hoạt ảnh Pixel. Đã thử L, F7, F12, khảm và nâng ngọc ở lỗ 1 và 90, vượt tầng 1 và chặn càn quét lần hai. Bước tiếp theo sau nghiệm thu là rà thú cưỡi. Chỉ tối ưu theo bất cập ghi nhận khi chơi chính tuyến thực tế x4 hoặc x8. Bản đồ làm cuối.

Áp dụng qua mã dùng chung cho cả 15 vùng. Giữ riêng thiết kế quảng trường, zoom, mật độ nhãn và bố cục HUD Vân Khê. Giữ thông số sát thương, thời gian hồi, tiêu hao và điều kiện tiến độ. Khi cổng từ chối chuyển vùng, giữ lại hiệu ứng pháp khí và trạng thái thức tỉnh đang chạy.

| Phạm vi | Kết quả kiểm tra trong bản thử ngoại tuyến |
| --- | --- |
| [Song Hành](art/song_hanh/README.md) | 19.688 khung được kiểm tra dữ liệu, gồm 4.064 khung mới. Dựng mẫu nam và nữ, tám hướng, tay không, kiếm, thương, bay, nhảy và phản ứng mất HP. Thiền giữ hướng chính diện. Đã thử chọn đúng tư thế yên ở 224 tổ hợp của 7 tọa kỵ. |
| [Chiến đấu](hero/check_slash.gd) | 480 trường hợp kiếm và thương, tám hướng, ba nhát, năm màu, trúng và trượt. Thử thêm tay không, ngắt đòn, giáp boss, kiểm tra không phát tiếng trúng khi hụt. |
| [Ngũ hành và môi trường](hero/check_world_fields.gd) | 556 phép kiểm, 75 lượt thi triển, 0 lỗi. Ở mỗi vùng thử trừ MP, chặn lặp, hồi và kết thúc hiệu ứng, cả hai độ cao, hạ kiếm, ngày, đêm và tuyết. Tại Đồng Kim Diệp thử thêm bốn phép gây sát thương và Mộc di chuyển. Thủy, Hỏa có bài riêng đủ năm cấp. |
| [Âm thanh](hero/check_world_sound.gd) | Đã đo nền lát, cầu, đất, tuyết và vó bằng bộ trộn Godot. Đỉnh 0,045–0,075, khi tắt Hiệu ứng bằng 0. Năm phép 0,165–0,224, toàn bộ hỗn âm bài J đạt đỉnh 0,362. [Bài nhạc](hero/check_music.gd) qua 12 bản và dừng luồng lặp khi thoát. |
| [Giao diện](hero/check_world_art.gd) | 27 biểu tượng chức năng, kiểm tra bấm 6 thẻ túi và 4 thẻ cài đặt. 10 nút HUD ở 720p và 1080p tại Vân Khê. Đổi độ cao buộc các lớp HUD cập nhật cùng lúc, tránh hiện hướng hoặc gợi ý cũ. |

Từ gốc dự án chạy từng bài cần kiểm tra, dùng cửa sổ Godot dựng hình ngoài màn hình. Tệp cục bộ tại `.godot/world_review/` gồm `hud/`, `fields/report.csv`, `fields/high_<ID>.png` và năm ảnh phép. Thư mục `before/` giữ mốc sau bản thử Vân Khê và trước đợt toàn game. `after/` có ảnh cùng kịch bản. Cặp `cut.gif` (đòn J 0,25×) và `flight.gif` ghép từ 76 và 48 khung thật, không âm thanh. Lệnh `film` chỉ ghi chuỗi PNG sau sửa.

```powershell
$godot = (Resolve-Path "../Luminara-tools/godot/*console.exe").Path
& $godot --path . --disable-vsync --audio-driver Dummy --script hero/check_world_fields.gd -- test offline
& $godot --path . --disable-vsync --audio-driver Dummy --script hero/check_world_sound.gd -- test offline
& $godot --path . --disable-vsync --audio-driver Dummy --script hero/check_world_art.gd -- test offline film
& $godot --path . --disable-vsync --audio-driver Dummy --script hero/check_vankhe_view.gd -- test offline bench world
```

- **Hiệu năng sau nâng cấp.** Trên cùng cấu hình Vân Khê ở trên, 180–275 khung mỗi lượt, HUD bật. Đi bộ / bay thấp / bay cao đạt lần lượt 86,7 / 90,0 / 89,2 FPS ở Cao và 89,9 / 90,2 / 90,7 ở Thấp. Khung lâu nhất 20,1 ms lúc bay cao gần cầu. Hạ kiếm hợp lệ ở hai mức. Tỷ lệ nhân vật vẫn 8,33% và 8,52%.
- **Còn mở.** Nghe thử loa và tai nghe trên thiết bị thật, đo tuyến dài từng vùng, màn hình khác 16∶9, rà cảnh đông quái dưới HUD, kỹ năng nâng cao và ngoại trang cũ. Kiểm tra sát thương theo từng vùng và đường đi mở khóa bằng hồ sơ chơi từ đầu. Các vùng 3 và 4 chỉ còn mã lưu cũ.

### Bàn giao tọa kỵ linh thú và thương

**Đợt sửa chiêu thương** · Trang bị Xích Viêm Thương, mở **L → Chiêu thức**, gán **Thiên Thương Trấn Địa** hoặc **Bão Thương** vào ô 1–4. Nhấn phím ô rồi bấm trái chọn mục tiêu hoặc hướng, bấm phải để hủy. Giữ ID và thiết lập sát thương trong Đồ Giám. Xem [vùng trúng, thời điểm, giọng hô và cách thử](art/song_hanh/README.md#chiêu-thương). Đo nhân vật đứng ở quảng trường Vân Khê được 47/720 px (6,53%) và 72/1080 px (6,67%). Đã kiểm tra E, chuột, nút tương tác và ẩn hiện HUD. Các số đo trong những đợt trước là mốc lịch sử.

Từ cấp 10, xuống thú rồi vào **F7 → Thú Viên → chọn thú đã sở hữu → Chọn → Xác nhận**. Đóng bảng và bấm **Y**. Bảy thú mới thay toàn bộ dáng cũ trên các bản đồ, giữ ID 163–169, quyền sở hữu và giá. Mỗi loài có chân dung riêng trong khung viền vàng. Thân thú còn 70% so với đợt trước, người cưỡi giữ nguyên tỉ lệ. Trên Hải Kình và Tử Loan, nhân vật ngồi khoanh chân theo tám hướng. Năm loài chạy vẫn cưỡi như trước.

Đã kiểm tra trong Godot ở Vân Khê với HUD bật, gồm F7, hồ sơ thử, tư thế yên, cánh, dấu chân, hạt sáng và âm thanh. Đồ Giám giữ mã chỉnh cũ và hiển thị thú mới. Xem [nguồn chân dung, bảng đối chiếu, cách dựng và kiểm thử](art/song_hanh/README.md#tọa-kỵ-linh-thú-và-thương). NPC ở khu an toàn dùng khung Song Hành. Xem [32 mẫu nhân vật](tools/CanhSac/Cho/DanVanKhe.png). Phần khớp gối khi chạy còn ở mục 10. Tối ưu sau lượt chơi thực tế, nâng cấp bản đồ sau cùng.

### Bàn giao ngoại trang Vân Y

**Đợt đồng bộ chuyển động** · Đọc [quy ước, giới hạn và lệnh kiểm tra](art/song_hanh/README.md#điểm-tiếp-tục-hoạt-ảnh-vân-y) trước khi sửa tiếp. Đã sửa mặt trong suốt khi thử 27 kiểu tóc trong F7. Giữ lại mốc đầu, cằm, cổ và kích thước ban đầu, chỉ sửa alpha. Cả 8 bộ dùng khớp Song Hành và các lớp xoay riêng cho tay, tóc, vạt áo. Nhân vật chạy ở tốc độ 308 có 3 bước/giây, dùng 12 mẫu âm trên 4 loại nền. Không thay đổi tốc độ di chuyển, sát thương hoặc quy tắc vùng. Đợt này dùng chế độ `memory`, không xuất ảnh hoặc video.

**Kết quả mới** · Trong game đã thử F7, lưu tải, 2.240 tổ hợp ngoại trang và tóc, đi, bay, hạ kiếm, cưỡi và ba lượt đánh trúng. Kim Ấn đứng tại Vân Khê cao 59/720 px (8,19%) khi tắt vòng sáng. Với HUD bật và giới hạn 90 FPS, đi bộ / bay thấp / bay cao đạt trung bình 87,3 / 89,3 / 90,1 ở Cao và 90,4 / 90,3 / 90,4 ở Thấp trên RTX 4060. Phép thử riêng đã vẽ 157.504 tổ hợp bộ và khung. Còn cần rà đường nối tay áo và vạt áo khi xoay nhanh. Chưa xác nhận 60 FPS ổn định trên mọi máy và mọi vùng.

**Đợt tích hợp trước** · Các ảnh, GIF, số liệu và việc còn mở bên dưới ghi lại mốc trước khi đồng bộ chuyển động.

- **Cách thử** — F7 → Y Phục Phường → Vân Y, Tóc nam hoặc Tóc nữ → Ảnh gốc. Xem [bảng nguồn, mốc căn mặt, cách lưu và lệnh thử](art/song_hanh/README.md#ngoại-trang-vân-y-và-tóc) cùng [ảnh và GIF](docs/animation/van_y/). Cổ điển vẫn giữ danh mục cũ. Tên và giá cơ sở 600 Xu/bộ, 300 Xu/tóc là lựa chọn tạm cho đợt này.
- **Đã thử** — Godot 4.7.2 Compatibility, 1280 × 720, RTX 4060. Thử và mua bằng Xu ngoại tuyến cả 8 bộ và 27 tóc, tháo và mặc lại đại diện từng nhóm, lưu bộ phối và nạp lại tệp riêng với `vesture3` và `locks27`. Bài [check_van_y.gd](hero/check_van_y.gd) xác minh 512 tổ hợp cho bộ và 1.728 cho tóc. Ba đòn trong phòng thử trúng mục tiêu. Song Hành kiểm tra 19.688 khung và khớp đầu, hồi quy đòn thường 480 trường hợp, cửa hàng 333 giá, Đồ Giám 686 ID. Cập nhật cấp và EXP trong dữ liệu thử cửa hàng, dừng âm thanh trước khi thoát bài thử Song Hành.
- **Hiển thị** — [Kim Ấn đứng tại Vân Khê](docs/animation/van_y/size.png) cao 60/720 px (8,33%) sau khi loại vòng sáng. Tuyến cầu, HUD bật, giới hạn 90 FPS, đi bộ / bay thấp / bay cao lần lượt 90,2 / 90,2 / 89,9 ở Cao và 62,7 / 90,1 / 90,3 ở Thấp. Hạ kiếm thành công ở cả hai mức. Lượt trước dao động 37,7–50,7 FPS nên chưa kết luận về độ ổn định hay chi phí riêng của skin.
- **Còn mở** — Tóc dùng khung gốc. Các bộ dùng tư thế chính theo trạng thái, chưa khớp từng khung tóc, vạt áo và tay của mọi đòn. Cần xem lại lúc quay nhanh, hướng phản chiếu, điểm khuất khi cưỡi, độ rõ trên màn hình khác và kiểm thử bản xuất. Chưa kiểm chứng từng bộ trên từng bản đồ. Camera và quy tắc vùng vẫn giữ như trước.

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
