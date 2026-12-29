# Game Data Editor · Đồ giám Thiên Nghịch

Mở **Xem Do Giam.bat** ở thư mục gốc. Cần Godot 4.7.2 như bản chơi trên máy.

- Tìm theo tên, mã, loại hoặc bản đồ. Chọn hành động và hướng. Space phát hoặc dừng. Hai phím mũi tên trái và phải xem từng khung.
- Khung xương hiển thị lưới biến dạng của quái hoặc các khớp và điểm neo có sẵn của sprite. Đường nối hỗ trợ quan sát. NPC vẽ trực tiếp và dân chợ không có dữ liệu xương. Các trạng thái quái được mô phỏng từ bộ vẽ trong game. Tốc độ phát phục vụ xem hình.
- Phóng to chỉ đổi khung xem. Tỷ lệ trong game từ 0,5 đến 1,5 áp dụng cho hình vẽ. Màu là lớp nhân RGB, trắng giữ nguyên màu gốc. Với hàng bán, màu và tỷ lệ tác động lên biểu tượng. Chỉnh hình thú cưỡi ở thẻ Tọa kỵ. Vùng va chạm và tầm đánh giữ nguyên.
- Mỗi dòng là một mục độc lập. Giá gốc giữ đơn vị tiền đang dùng. Game vẫn áp dụng giảm giá, giá sàn và điều kiện mua. Lượt mỗi ngày bằng 0 bỏ giới hạn theo lượt. Điều kiện bằng cảnh giới × 10 cộng tầng. Mã nội bộ và các trường dùng để xác định hiệu ứng được khóa.
- Bấm **Lưu vào game** trước khi chuyển mục. Công cụ tạo `data/codex_edits.json` khi lưu lần đầu. Game chạy bằng Godot trong dự án tự nạp dữ liệu sau khoảng 0,8 giây. Chiêu đang thi triển kết thúc trước khi đổi thông số. Bản xuất đóng gói cần cập nhật dữ liệu và xuất lại. Để hoàn tác một mục, chọn **Mặc định** rồi **Lưu vào game**. Nếu đồng bộ bằng Git, nhớ đưa tệp JSON này vào cùng phiên bản game.
- F5 đọc lại dữ liệu và ảnh, bỏ thay đổi chưa lưu. Mở lại công cụ khi sửa GDScript. Danh sách lấy từ bảng tên, vùng, danh mục hàng và các tệp Pixel theo định dạng hiện có. Khi thêm loại tài nguyên dùng định dạng mới cần bổ sung bộ đọc trong `codex_data.gd`. Boss mới theo chuẩn Bestiary sẽ có hình, cần khai báo liên kết khu vực để hiện đúng tên và chiêu.


## Chỉ số, kỹ năng và đồ rơi

Chọn Quái thường hoặc Boss, chọn mục rồi mở **Chỉ số • Kỹ năng • Đồ rơi**. Bảng này lưu riêng với phần ngoại hình. Các ô HP, sát thương, tốc độ và tầm đánh dùng 0 để giữ công thức game. Số dương thay thế giá trị sau khi game đã tính cấp và tinh anh. Tốc độ là tốc độ đuổi, tốc độ tuần tra thay đổi theo tỷ lệ. Tầm đánh là khoảng cách bắt đầu tung chiêu trong vùng giao tranh.

- Mỗi quái dùng kiểu đánh theo bãi hoặc kiểu bạn chọn. Có thể đổi chiêu phụ tinh anh. Boss luân phiên các chiêu được bật. Thời gian hồi là giá trị cơ bản trước hiệu ứng tăng tốc khi ít máu. 100% sát thương giữ nguyên hệ số của chiêu. Mê Hồn và vùng đặc thù của hai Quy giữ cơ chế gốc.
- Giữ đồ gốc là xác suất chạy bảng rơi mặc định mỗi lần hạ. Đặt 0 để chỉ dùng danh sách thêm, vẫn giữ thưởng nhiệm vụ, tiến độ, qua ải và mở khóa. Trang bị thường và tinh anh được quay trong bảng gốc. Để −1 giữ công thức cũ, hoặc nhập phần trăm cố định.
- Mỗi dòng thêm quay độc lập từ 0 đến 100%. Chọn trang bị, đan, rương, tài nguyên hoặc nguyên liệu. Bậc 1–6 cho trang bị và rương, 1–4 cho đan. Với tài nguyên, bậc chỉ đổi màu hiển thị. Đồ rơi qua hệ thống nhặt và lưu hiện có.
- Sơn Quy chỉ có đồ thêm khi vỡ mai. Huyền Quy có bảng riêng. Hai dạng Cửu Vỹ dùng chung cấu hình chiến đấu và chỉ rơi đồ ở mạng cuối.

## Công cụ F8

- **Cân bằng** so sánh quái thường và tinh anh tại tâm mỗi bãi, cùng boss ở mỗi bản đồ. HP gốc và công gốc đã gồm hệ số map. Các giá trị chỉnh cố định không tự đổi lực chiến hiển thị. Vị trí sinh ngẫu nhiên có thể làm chỉ số thực tế khác đôi chút. CSV nằm tại `user://can_bang.csv`.
- **Lịch sử** lưu tối đa 50 lần thay đổi trên máy theo đường dẫn dự án. Chọn hai phiên bản để so sánh. Hoàn tác và Làm lại áp dụng cho toàn bộ lần lưu. Ghi sau khi hoàn tác sẽ bỏ các phiên bản phía sau. Nếu tệp được thay bên ngoài bằng Git, lịch sử bắt đầu lại khi dữ liệu khác.
- **Phòng thử** mở một cửa sổ riêng với quái hoặc boss đã chọn, không đọc hoặc ghi bản lưu nhân vật. F9 đặt lại mục tiêu, F11 tùy chỉnh. DPS đo lượng HP mục tiêu mất theo thời gian từ lần trúng đòn đầu, gồm cả đồng đội và hồi phục có thể ảnh hưởng số đo.
- **Kiểm tra dữ liệu** kiểm tra danh mục và các tùy chỉnh đã lưu. F5 nạp lại Đồ Giám sau khi CLI cập nhật. Đóng và mở lại game khi thay mã GDScript hoặc thay danh mục tài nguyên gốc.

## CLI cục bộ

Chạy ở thư mục gốc. CLI và giao diện cùng dùng bộ đọc, kiểm tra và ghi dữ liệu. Mã thoát 0 là thành công.

```powershell
.\game-data.cmd list "Cửu Vỹ"
.\game-data.cmd get combat/atlas/deva
.\game-data.cmd stats combat/atlas/deva
.\game-data.cmd get shop/seed
.\game-data.cmd validate
.\game-data.cmd history
.\game-data.cmd report
```

Ví dụ dưới đây ghi thay đổi. Dùng dấu chấm thập phân, màu RGB sáu ký tự, tỷ lệ 0.5–1.5. Khi chỉnh nhiều trường, dùng patch để kiểm tra và lưu một lần.

```powershell
.\game-data.cmd set combat/atlas/deva skills.1.power 125
.\game-data.cmd set shop/seed amount 18
.\game-data.cmd patch .\can-bang.json
.\game-data.cmd undo
.\game-data.cmd redo
.\game-data.cmd reset shop/seed
```

Tệp patch là JSON UTF-8. Mỗi ID xuất hiện một lần. Đối tượng con gộp theo trường, mảng như drops thay nguyên danh sách. Mỗi dòng rơi gồm mã, tỷ lệ phần trăm, số lượng và phẩm bậc hoặc màu.

```json
[
  {"id":"combat/creep/4","changes":{"damage":35,"drops":[["gear/0",5,1,2],["coins",50,10,1]]}},
  {"id":"atlas/deva","changes":{"scale":1.1,"tint":"ffeedd"}}
]
```

## F7 · Kỹ năng Vân Trì, linh thú và vũ khí

Chọn chủ thể, chiêu rồi bậc. Ô vàng đánh dấu giá trị đã chỉnh. “Giá trị gốc” nạp lại mặc định để xem trước, “Lưu bậc này” mới ghi vào game. Lưu trước khi đổi chiêu, bậc hoặc cấp. F8 cho phép hoàn tác. Khi chạy từ dự án, đợi khoảng một giây rồi tung chiêu mới. Hồi chiêu đang đếm vẫn tiếp tục.

- Vân Trì dùng bậc võ học hoặc thuần thục vũ khí. J, Q, F (400), V (401) có một mốc. R dùng chung ID 26 với Vạn Kiếm trong sổ võ học.
- Vũ khí có 55 mục tại `skill/matrix/<ID>/1`. Bậc 1 là bản ghi duy nhất của mỗi chiêu. Cấp học là điều kiện mở khóa. Thay đổi ở đây tách biệt với chiêu cũ trùng tên. Đợt 4 đã mở đủ 12 vũ khí, S1–S8 và P1–P10. Dùng `chance_pct` của P5 và P6 để chỉnh xác suất. P6 điều khiển cả sát thương cháy và thời hạn của Quạt. Dùng `bonus_pct` của Trấn Sơn Hà, Uy Áp, Khốn Tiên Trận và Trận Nhãn để chỉnh lần lượt mức giảm thủ, giảm tốc đánh, giảm tốc chạy và tăng sát thương. Với Ngự Kiếm Truy Hồn, mỗi kiếm dùng ¼ hệ số tổng, mỗi địch chỉ trúng một kiếm. S8 và P7 dùng `bonus_pct`. Chỉnh phí và hồi của lệnh thú tại `skill/pet`, hồi riêng của S8 tại `skill/matrix/S8/1`. Chỉnh giới hạn Long Tức bằng `max_stacks`, xuyên thủ nhịp kết Bách Long Phá Quân bằng `pierce_pct`.
- Hiệu ứng của 55 kỹ năng có sáu trường. Dùng `fx_particles` (5–48) cho lượng hạt, `fx_speed` (0,25–3) cho tốc độ chảy, `fx_size` (0,3–2) cho kích thước, `tint` (RGB 6 ký tự) cho màu khí, `fx_light` (0,1–1,8) cho độ sáng và `fx_time` (0,1–2 giây) cho nhịp trang trí gốc. Thời gian dư âm tăng theo cảnh giới. Các trường này giữ nguyên tầm đánh, thời điểm trúng, thời hạn trạng thái và hồi chiêu. Xem [bảng màu, lớp và nhịp của từng chiêu](../../docs/superpowers/specs/2026-12-29-vfx-55-ky-nang.md).
- Bất Động Thuẫn dùng `reduce` cho phần đỡ và `damage` cho hệ số phản trên lượng đã đỡ. Kim Cương Trảm dùng `bonus_pct` cho trần tích theo Công và `hold` cho thời gian giữ tích. Hộ Chủ dùng `reduce` với trần giảm thương chung. Đông Hoàng Chung và Cương Khí dùng `shield_pct` và `hold` riêng. Giữ lớp còn nhiều HP hơn. Phạn Âm Chấn dùng `push` cho mỗi vành và `stun_time` cho vành cuối. Dư Âm chỉ kích hoạt khi khiên vỡ vì sát thương. Hồi Xuân dùng `heal`. Bất Khuất dùng `radius` và `push` cho lần hồi thế.
- Pet dùng sao. Cấp 0 trên giao diện là mặc định cho mọi cấp trong bậc sao. Chọn một cấp cụ thể để ghi đè riêng từng thuộc tính. Đặt lại cấp đó sẽ dùng giá trị chung theo sao. MP lấy từ Vân Trì, mặc định bằng 0, kể cả đòn tự động.
- Sát thương là hệ số, tính theo sức mạnh tương ứng. Ví dụ 2.25 là 225%. Ảnh Kiếm chia tổng sát thương cho số kiếm, Tinh Vũ tính từng viên đạn. Tầm và bán kính theo đơn vị thế giới, thời gian theo giây. Hồi chiêu cơ bản còn chịu điều chỉnh của trang bị hoặc thiên phú nếu có.
- Màu và số hạt áp dụng khi đánh trúng. Choáng, mù và chậm bổ sung có nửa thời lượng với tinh anh, không áp dụng cho boss và mục tiêu cốt truyện. Chiêu hỗ trợ chỉ hiện thuộc tính tương ứng.

Các lệnh đầu đọc dữ liệu. Hai lệnh set ghi thay đổi.

```powershell
.\game-data.cmd list "Tinh Vũ"
.\game-data.cmd get skill/main/24/2
.\game-data.cmd get skill/matrix/cung.rain/1
.\game-data.cmd get skill/matrix/S7/1
.\game-data.cmd get skill/pet/0/1/8
.\game-data.cmd set skill/main/24/2 damage 5.5
.\game-data.cmd set skill/pet/0/1/8 hits 7
.\game-data.cmd validate
```
