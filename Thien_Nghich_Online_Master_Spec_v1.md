# Thiên Nghịch — Đặc tả triển khai game tu tiên online

**TN-ONLINE 1.0 · 22/12/2026 · Godot 4.7 / GDScript · bản thiết kế để giao cho AI lập trình**

> **Mục tiêu phát hành đầu tiên**: một nhân vật từ Vân Khê đi qua 13 tầng Luyện Khí, vượt lôi kiếp, chọn đạo, cùng bạn thắng Huyết Ma sứ giả và nhận đúng một phần thưởng dù mất kết nối. Làm tốt đoạn này trước khi mở cấp 100.
>
> **Trạng thái**: tài liệu thiết kế và bộ tính tham chiếu. Đã đối chiếu mã cục bộ, tính lại bảng cấp và kỳ vọng cường hóa. Chưa thay đổi game, triển khai máy chủ, đo FPS, tải đồng thời, tỷ lệ quay lại hay thời gian chơi thực.

## 0. Cách dùng tài liệu

- **Chủ dự án** đọc mục 1–3, 6–9, 13. **AI lập trình** đọc toàn bộ, thực hiện từng gói P0–P6 ở mục 13. **QA** dùng mục 12 và phụ lục A–C.
- **HIỆN CÓ** chỉ hành vi đã thấy trong mã hoặc dữ liệu. **V1** là quyết định mặc định cho nhánh online. **THỬ** là giá trị ban đầu có thể chỉnh qua cấu hình. **SAU** tắt bằng cờ tính năng, không dựng UI chờ mở. Ví dụ tính toán không tự tạo luật mới.
- Ưu tiên khi xung đột: yêu cầu mới của chủ dự án → các quy tắc V1 và bảng sinh tự động trong tài liệu → dữ liệu gốc ở phần không bị thay đổi → gợi ý tham khảo. Bảo toàn dữ liệu cũ. Nếu một yêu cầu đòi xóa hoặc chuyển tài sản thật, dừng riêng việc đó để xin quyết định.
- Nguồn nội bộ: `hệt hống exp kinh nghiệm(2).txt` và `hệt hống exp kinh nghiệm(3).txt` trùng nội dung văn bản, mỗi bản 932 dòng. Đã hợp nhất 21 nhóm yêu cầu một lần với `Thien_Nghich_Can_Bang_Game_Online.txt` và mã trong `D:\CODEX\thiên nghịch`. Không nhân đôi thưởng, hạn mức hay mốc.
- Các ID và tên đường dẫn trong mục 10 là điểm nối hiện có. File, API và bảng dữ liệu có nhãn **mới** cần được tạo khi triển khai. Tài liệu này tự chứa, không cần ghép tiếp hai file EXP để tính toán.

### Lệnh giao việc có thể dùng nguyên văn

> Đọc AGENTS.md, kiểm tra phiên bản và trạng thái workspace. Làm P0 rồi P1 của TN-ONLINE 1.0 trong nhánh biệt lập. Không xóa chế độ offline, không nhập hồ sơ cục bộ vào server xếp hạng. Trước khi sửa, tìm mọi nơi ghi cùng một trạng thái. Viết test thất bại có chủ đích, sửa một nguồn sự thật, chạy lại test và kiểm tra tương thích bản lưu. Chỉ chuyển gói khi đạt điều kiện nghiệm thu. Mỗi lần bàn giao ghi file đã đổi, lệnh thực chạy, kết quả, điều chưa kiểm, thay đổi dữ liệu và cách quay lui. Không tự thêm tiền, cấp, thuộc tính, nút nhận thưởng hay vòng quay. Nếu mã đã thay đổi, đối chiếu hành vi thay vì dựa vào số dòng. Không tuyên bố đã đo hiệu năng bằng số mô hình.

## 1. Chốt một bộ luật duy nhất

| Vấn đề | Quyết định V1 | Lý do và hậu quả |
|---|---|---|
| Game hiện chạy cục bộ | Tách offline và online có máy chủ quyết định | Ba ô hồ sơ cũ không phải ba máy chủ mạng |
| Cấp và cảnh giới | Cấp 1–100 bằng EXP, cảnh giới bằng linh khí và kiếp | Một thanh tiến độ chính, điều kiện kiếp hiển thị bên dưới |
| Cổng 10 giờ | Bỏ riêng điều kiện giờ Luyện Khí ở online | Giữ đồng hồ Gia viên 30 phút, không tăng tốc cả thế giới |
| 54 ID cảnh giới | Dùng 1, 5–14 trong mùa đầu, giữ nguyên ID khác | Cấp 91–100 là Nhân Tiên theo bảng game. Không đổi ID 14 thành Chân Tiên |
| Đồ đỏ/vàng | Dùng thứ tự thật 0 trắng … 5 vàng, 6 đỏ | Mọi bảng rơi bám ID tăng dần, không đảo màu save cũ |
| Tụ Khí Đan trùng tên | Giữ `gather` tăng linh khí, đan EXP ×1,2 tên Khai Ngộ Đan | Dùng ID riêng, không tiêu nhầm vật phẩm |
| 5 giờ / 8 giờ offline | 5 giờ miễn phí + tối đa 3 giờ dùng đá cho linh khí. EXP offline có trần 8 giờ riêng | Dùng chung một khoảng vắng mặt, không cộng 5+8 giờ EXP |
| PT 2–3 / 5 | Trần 5, trận hướng dẫn 1–3, máy hỗ trợ không chia thưởng | Cho phép chơi khi ít người |
| Rèn rớt cấp | Online dùng 1 đá mỗi lần, trượt giữ cấp, giới hạn lần thử | Không cần bán bùa chống tụt cấp |
| Chết trừ EXP | Online bỏ trừ EXP, hồi về điểm gần, giữ vật phẩm nhiệm vụ | Khuyến khích thử chiến thuật |
| Bạc và xu | Dùng tên Xu, phân số dư khóa và tự do | Chợ chỉ dùng xu tự do, không có đường rửa xu khóa |
| Mua lợi thế | Thử nghiệm chỉ bán ngoại hình | Chưa bật đan EXP trả phí hoặc đặc quyền xếp hạng |

### Trải nghiệm cần đạt

Bốn mục chính: **Tu luyện · Lịch luyện · Hành trang · Đồng hành**. Giữ phím F3 cho sổ, F7 cho cửa hàng, N thiền, U hành công và H thuốc. Gia viên mở theo ngữ cảnh. Mỗi lúc chỉ ghim một việc, khi người chơi tự ghim món, lưu đích cũ và trả lại khi hoàn tất.

Thứ tự gợi ý F3: cứu trạng thái mắc kẹt → bước truyện bắt buộc chưa xong → vật liệu còn thiếu → EXP/linh khí → hồi MP → độ kiếp → mục tiêu tự chọn. Tại mỗi bước cho thấy phần thưởng, nguồn miễn phí và nút đi tới. Không bật shop khi người chơi vừa thua.

**Ví dụ**: cấp 10, EXP đã đầy, tầng 13 có 270/330 linh khí, 3/3 thảo, 6/8 Yêu Đan, 2/2 quặng. Gợi ý săn hai yêu thú thường → đủ nguyên liệu và thêm 20 linh khí → thiền 40 giây tốc độ gốc hoặc đánh bốn con → U luyện đan → hồi MP → dẫn lôi. Nếu đã có đan thì bỏ bước chế tạo. Tính lại sau mỗi sự kiện.

## 2. Lộ trình chính tuyến và mở tính năng

Mốc cấp trong bảng là phạm vi dự kiến. Cổng đại cảnh giới kiểm tra đúng mức trần ở mục 3. Tiểu cảnh giới không có khóa ngày. Một lần hiện tối đa một hướng dẫn, bỏ qua nếu người chơi đã thực hiện được. Mỗi chương có một bài áp dụng trước khi dạy thứ tiếp theo.

| Mốc | Nội dung thực hiện | Chỉ mở khi có nhu cầu |
|---|---|---|
| 1.0–1.3, cấp 1 | Tạ Vân trắc căn, N dẫn khí nhận 30, U vào Luyện Khí, Mặc Lão cho kiếm | Di chuyển, né ngang, mặc kiếm. Không gợi ý quay lại nhân vật vì linh căn |
| 1.4–1.6, cấp 2–4 | A Đào, gieo hạt, hái, luyện thuốc cứu người | Luống và mẻ đầu được cấp đủ. Trong lúc chờ có cọc tập. Giữ một viên giao nhiệm vụ |
| 1.7–1.8, cấp 5–9 | Đồng Kim Diệp, Hỏa hồ lao theo hướng báo trước, Bạch Lộc dẫn đường | Hồi HP, so đồ, phím tắt F7, ghim nguyên liệu. Chưa bật toàn bộ nuôi thú |
| 1.9, cấp 10 | Tầng 13, Trúc Cơ Đan, đầy MP, lôi kiếp | Hoàn thành bằng sự kiện đã lên realm 6, không tiêu đan hai lần |
| 2.1–2.3, cấp 11–12 | Khảo hạch nhập tông, bia đá, tàn trận | Tông môn cốt truyện độc lập bang hội thật |
| 2.4–2.8, cấp 12–15 | Chọn Tu Tiên/Tu Thần, tàn quyển, gọi thú, Huyết ảnh | Thử cả hai trên cùng địch. Một lần đổi miễn phí tới hết 3.5, sửa lời thoại “không đổi”. 2.6 kiểm tra lệnh thú thay kiểm tra lại realm 6 |
| 3.1–3.4, cấp 15–17 | Đổi 3.1 thành Đạo cơ hồi hưởng, giữ stage 11. Động phủ, ngự kiếm, cưỡi lộc | Ngự kiếm đi tới điểm đã khám phá, lộc mở lối địa hình. Gia viên đã hiện với phím I từ Luyện Khí thì chỉ mở luống cơ bản, 3.2 mở quản lý đầy đủ |
| 3.5–3.9, cấp 17–20 | Hai bộ chiêu, phù trận, Thanh Vân, Huyết Ma sứ giả, boss 24 | Thử ghép đội ở 3.8. Giữ đường hai đồng môn máy. 3.9 xong mới thử Kết Đan |
| 4.1–4.8, cấp 21–30 | Kim Đan, cứu người, thú hồn, Thiên Kiêu Đài | 4.7 là đấu bóng bản thân, PvP thật tự chọn. Thức tỉnh khi có món hợp lệ |
| 5.1–5.8, cấp 31–40 | Nguyên Anh, chọn biến thể thần thông, tìm ba mảnh ngọc | Băng kiểm tra vị trí, lửa kiểm tra né, biển kiểm tra khống chế nhóm |
| 6.1–6.7, cấp 41–50 | Hóa Thần, Lĩnh vực, Cổ Thần, quyết định số phận Cổ Ngọc | Lưu kết thúc Thủ Hộ hoặc Cổ Thần Truyền Nhân, mở hồi ức tuần |
| 51–100, nội dung mới | Luyện Hư → Nhân Tiên | Chỉ bật từng dải khi đã có bản đồ, nguồn đồ, thử thách và đường chơi đơn tương ứng |

**Chống khóa vòng**: tách yêu cầu *vào thử thách* và *hoàn tất nhiệm vụ*. 1.9 yêu cầu tiến độ trước bước `realm:6`, không yêu cầu đã xong 1.9 để lên 6. 4.1, 5.1, 6.1 xác nhận kết quả sau khi lên cảnh giới. Các nhiệm vụ có `realm>=n` đọc trạng thái hiện tại. Sự kiện nhiệm vụ có ID duy nhất để không phát thưởng lại khi tải. Với save cũ đã qua 2.6 hoặc 3.1, giữ hoàn tất. Không sửa thứ tự ID đã lưu.

## 3. Cấp, linh khí và đại cảnh giới

| Cấp | ID và tên | Bước | Điều kiện bổ sung để qua trần của hàng |
|---|---|---:|---|
| 1 mở đầu | 1 Phàm Nhân | 1 | Dẫn khí xong, đủ 30 linh khí. Không trừ EXP, không nhảy cấp |
| 1–10 | 5 Luyện Khí | 13 | Xong Hỏa hồ, stage ≥8, bước dẫn lôi 1.9, 1 Trúc Cơ Đan |
| 11–20 | 6 Trúc Cơ | 6 | Xong 3.9, thắng thử thách Kết Đan |
| 21–30 | 7 Kết Đan | 6 | Xong 4.8, thắng Tâm Ma |
| 31–40 | 8 Nguyên Anh | 6 | Xong 5.8, đủ ba cờ mảnh ngọc, thắng Hóa Thần kiếp |
| 41–50 | 9 Hóa Thần | 6 | Xong 6.7, qua hồi ức Cổ Thần lần đầu |
| 51–60 | 10 Luyện Hư | 6 | Mới: đóng 3 khe hư không khác nhau, giữ một trận nhãn |
| 61–70 | 11 Hợp Thể | 6 | Mới: phối hợp người và thú phá hai ấn, có lệnh thú thay người |
| 71–80 | 12 Đại Thừa | 6 | Mới: bảo vệ thôn qua ba đợt có điểm hồi giữa đợt |
| 81–90 | 13 Độ Kiếp | 6 | Mới: hoàn thành đại kiếp ba pha, mỗi pha kiểm tra một kỹ năng |
| 91–100 | 14 Nhân Tiên | 6 | Hoàn tất tiểu cảnh giới trong giới hạn mùa, không lên ID 15 |

Giữ `training[realm_id-1]` và `trials` của data/cultivation.json. Chi phí bước s bắt đầu từ 1 bằng `base + (s−1) × increment`. Chỉ bước cuối mới cần đủ trần cấp, 100% EXP, MP đầy, điều kiện truyện và thắng kiếp. Ở ID 14, bước 6 là trạng thái cuối, không thu phí tiến lên 15. Kiểm tra `next_realm_id`, không cộng 1 từ Phàm Nhân sang ID 2. Không đồng nhất HP, MP chiến đấu `g.qi` với linh khí tích lũy `cultivation.energy`.

**Nút thắt hiện có**: `next_hours()` yêu cầu tổng 10 × step / 13 giờ ở Luyện Khí, đồng hồ không tính thời gian offline. Tầng 13 cần 10 giờ, tương đương 20 ngày nếu mỗi ngày 30 phút hợp lệ. Trong khi đó 13 bước tiêu 3.120 linh khí, tương đương 52 phút thiền cơ bản. V1 bỏ khóa giờ cho online, giữ `played` cho nghiệp vụ khác. Không bán bỏ chờ.

**THỬ hành trình 25 phút đến cấp 10**: 5 phút thiền + 30 quái thường + 4 Tụ Khí Đan = 1.080 linh khí. Bù 2.040 bằng ba mốc một lần 1.3/1.6/1.8 lần lượt 480/660/900. Cấp bốn viên khóa qua quà 1.6 và 1.8, mỗi mốc hai. Có thể luyện thêm nếu bỏ qua thiền. Giữ dư sang bước sau. Đây là ngân sách linh khí, không phải ngân sách EXP. Đo lại nếu người mới chỉ đánh 10 con. Không bắt người chơi mới phải treo máy.

### Trạng thái và giao dịch đột phá

```text
gain(amount, event_id):
  trong giao dịch chống trùng, khóa nhân vật
  nếu L == 100: ghi thống kê, không cộng EXP, không gọi need(100)
  ngược lại xp += amount
  trong khi L < 100 và xp >= need(L):
    nếu L == trần nội dung đang phát hành: lưu tối đa 1.5*need, dừng
    nếu L == trần cảnh giới:
      excess = max(0, xp - floor(3*need(L)/2))
      xp -= excess
      mastery += floor(excess/10), giới hạn ngày xem dưới
      dừng
    xp -= need(L), L += 1, phát điểm một lần theo sp_level
  nếu L == 100: xp = 0, carry = 0
  lưu và trả biên nhận

trial_start:
  kiểm tra trần phát hành, cảnh giới, step, truyện, EXP, năng lượng, MP, đan
  tạo trial_id, ghim phiên bản cấu hình, giữ chỗ nguyên liệu, chưa trừ
trial_finish:
  khóa nhân vật và trial_id, xác minh trạng thái do server mô phỏng
  thua hoặc hủy: giải phóng giữ chỗ, giữ EXP và vật liệu, cho thử lại
  thắng: trừ giá bước cuối và vật liệu đúng một lần, đặt realm mới, step=1
  chạy lại vòng giải quyết EXP với số dư hiện tại trong cùng giao dịch
  ghi sự kiện RealmAdvanced và thưởng truyện nếu hợp lệ
```

Trần phát hành tạm thời được ưu tiên hơn trần cảnh giới. Áp dụng cùng quy tắc excess cho cả hai. EXP công pháp từ dư tối đa 2% need(L) mỗi ngày, khóa tại cấp lúc bắt đầu bị chặn trong ngày, không nhân buff. Cảnh báo ở 100% và 150%, dừng auto theo mặc định tại 150%. Khi mở dải mới gọi lại bộ xử lý, không tự thắng kiếp. Thua kiếp không hoàn lại thuốc tự dùng trong trận. Không cấp EXP nhân vật trước khi kết thúc Dẫn Khí, giữ thưởng tân thủ trong hộp chờ đến realm 5.

## 4. Hệ EXP chuẩn để lập trình

### 4.1 Đường cong và thời gian

`need(L) = round_half_up(100 × L^2.35 × K)` cho L=1..99. Cấp 100 dùng sentinel 0, luôn kiểm tra L trước vòng lặp. K theo **cấp hiện tại**, khác với dải cảnh giới và dải nội suy phút. Dùng bảng CSV ở phụ lục B khi chạy, không tính lũy thừa mỗi mạng hạ gục.

| L hiện tại | K | Đích đạt cấp | Mục tiêu nguồn EXP | Mốc mô hình V1 |
|---|---:|---:|---|---:|
| 1–10 | 1,0 | 10 | 20–30 phút | 25 phút |
| 11–20 | 1,2 | 20 | 1–2 giờ | 90 phút |
| 21–30 | 1,5 | 30 | 1–2 ngày | 1,5 ngày |
| 31–40 | 2,0 | 40 | 4–6 ngày | 5 ngày |
| 41–50 | 3,0 | 50 | 10–15 ngày | 12 ngày |
| 51–60 | 4,5 | 60 | 25–35 ngày | 30 ngày |
| 61–70 | 7,0 | 70 | 50–70 ngày | 60 ngày |
| 71–80 | 11,0 | 80 | 90–120 ngày | 105 ngày |
| 81–90 | 18,0 | 90 | 150–200 ngày | 175 ngày |
| 91–99 | 30,0 | 100 | 240–300 ngày | 270 ngày |

Một ngày mô hình = 210 phút online. 270 ngày = 56.700 phút = 945 giờ. Đây là đường mục tiêu liên tục, chưa trừ lúc chờ đội, vượt kiếp hoặc bỏ lỡ hoạt động. Không áp đặt thời gian này lên tài khoản. Nội suy tuyến tính giữa hai mốc (a,t) và (b,u) cho từng bước a ≤ L < b: `m=(u−t)/(b−a)` phút. Bảng sinh dùng đơn vị 1 micro-EXP = 0,000001 EXP.

- L<20: giả định 60% tiến độ đến từ đánh quái, 40% từ truyện. Mỗi quái chuẩn = need × 0,6 / (10m). Quái hướng dẫn chậm hơn nên dùng hệ số 5 cho tối đa 30 con được gắn cờ truyện đầu tiên mỗi nhân vật. Điều chỉnh thưởng nhiệm vụ theo tiến độ thực ở bản thử. Không nhân 5 cho mọi Hỏa hồ hồi sinh.
- Để tránh tắc ở đoạn tân thủ, mỗi bước L=1..19 có một thưởng hướng dẫn bằng 40% need(L) lấy một lần, gắn với một hành động trong hành trình hiện tại. L1–3 mặc đồ/né/gieo, L4–6 hái/luyện/giao, L7–9 hạ hồ/cứu vườn/thu quặng, L10 chuẩn bị đan, L11–19 lần lượt khảo hạch, bia, trận, chọn đạo, tàn quyển, gọi thú, ngự kiếm, cưỡi, bí cảnh. Cờ đạt sớm được giữ, không cần lặp. Không cấp thêm 40% riêng cho cùng sự kiện.
- L≥20: mẫu chuẩn có 2 giờ săn 600 con/giờ, trong đó một giờ ×1,5, một giờ ×1. Còn 1,5 giờ làm hoạt động. 2,5 giờ săn quy đổi chiếm 45% EXP online. Offline 8 giờ ×25% thêm 2 giờ chuẩn. Tổng = 2,5/0,45 + 2 = 68/9 giờ quy đổi mỗi ngày. Hệ số quy về mỗi phút online là 3,5/(68/9) = 63/136. Mỗi quái chuẩn = need × 63 / (136 × 10m).
- `mob_micro` dựa vào cấp **người nhận** trước khi hạ quái, sau đó áp chênh cấp quái. Quy tắc này tránh vừa lấy EXP gốc quái cao cấp vừa nhân chênh. Đổi dải có thể thấy EXP thô mỗi con giảm khi mục tiêu thời gian tăng. UI báo thêm % cấp/giờ, không hứa EXP/con luôn tăng.
- Nguồn EXP online 45/15/15/10/5/5/5% lần lượt là săn, mục tiêu ngày, phó bản, truyện, tông môn, boss/sự kiện, khám phá. Offline theo dõi riêng. Từ L20, đặt `R = 600 × mob_micro / 10^6` EXP/giờ. Quỹ online chuẩn ngày = R × 50/9. Chốt R khi bắt đầu ngày đủ điều kiện. 45% săn là tỷ trọng kỳ vọng, không cắt EXP sau khi đủ. Mỗi nhóm còn lại dùng quỹ riêng theo tỷ lệ, thưởng cố định không nhân buff. Khi tăng cấp giữa ngày, giữ quỹ đã chốt. Tính lại sau reset. Tỷ trọng thực có thể lệch, nhất là cấp 20–30, phải đo.
- Gói 15% ngày chia 3 mốc tự hoàn thành khi chơi. Phó bản 15% nhận khi hoàn tất lần đầu trong ngày hoặc thử thách đơn tương đương. Truyện hết thì chuyển 10% sang hồi ức. Tông môn 5% có đường hỗ trợ NPC. Boss 5% có bản sao bù. Khám phá 5% bằng một lối ẩn. Hai đường thay thế dùng cùng khóa nhận. Thưởng cố định tại L<20 dùng quỹ hướng dẫn, không dùng quỹ này.

**So với ví dụ file nguồn**: ở L50 công thức cho 2.949.177. Nếu đặt 6 giờ solo và 600 con/giờ thì 819,2158 EXP/con. V1 ưu tiên mốc 270 ngày có nhiệm vụ và bế quan, nên m(L50)=378 phút, mỗi con 361,41875 EXP, solo trần không buff khoảng 13,6 giờ. Nếu giữ 819 đồng thời tặng toàn bộ nguồn phụ, nhịp sẽ nhanh hơn mục tiêu. Không cộng hai bảng. Tổng EXP trước L100 là 2.335.423.568, lưu số nguyên 64 bit.

### 4.2 Tổ đội, khoảng cách và đóng góp

```text
d = mob.level - player.effective_level
d      <=-15  -14..-11  -10..-8  -7..-5  -4..-3  -2..0  1..3  4..5  6..8  9..12  13..15  >=16
pct        0        10       30      60      85    100   110   120   100     60      20     5

n           1    2    3    4    5
party_pct 100  140  180  220  250
mỗi người 100   70   60   55   50

gap = max(effective_level trong nhóm hợp lệ) - effective_level
gap       0..5  6..10  11..15  16..20  >=21
gap_pct    100     85      60      35    10
```

**THỬ**: cùng instance, trong 30 đơn vị thế giới Godot so với tâm quái lúc chết, có đóng góp thật trong 60 giây gần nhất vào cùng encounter. Nhân vật chết trong ≤10 giây vẫn xét, sau đó loại. Đóng góp gồm sát thương hữu hiệu, hồi máu thiếu thật, đỡ đòn, khống chế có tác dụng hoặc buff đồng đội đang tham chiến. Loại sát thương dư, hồi đầy, tự đánh vật thể, thú/triệu hồi độc lập và người ngoài phạm vi. Gộp thú vào chủ. Lấy ảnh chụp đội ở thời điểm chết trước khi chia. Đội rỗng không chia. Người d quá thấp nhận 0 nhưng vẫn tính là người tham chiến khi xét gap nếu đủ các tiêu chí khác. Sư phụ tự nguyện đồng bộ cả chỉ số lẫn cấp xuống, nhận thưởng trợ giúp khóa thay EXP cấp cao.

Mỗi quái thường có đúng một nhóm nhận EXP và một cơ hội rơi chung. Nhóm gây tổng đóng góp cao nhất nhận quyền, hòa thì nhóm tham chiến hợp lệ sớm hơn, sau đó ID nhỏ hơn. Đóng góp quy về điểm = sát thương hữu hiệu + 0,5 × hồi hữu hiệu + 0,3 × sát thương chắn + số giây khống chế hữu hiệu × 0,01 HP tối đa, giới hạn phần hỗ trợ mỗi nhóm ở 50% HP tối đa. Buff cho quyền tham gia, không nhân điểm nhiều lần. Khóa nhóm khi bắt đầu giao tranh. Người ngoài vẫn được cờ truyện nếu có đóng góp. Dùng bản đồ cá nhân cho quái truyện nhạy cảm. Boss công cộng dùng mục 7.

**Kiểm tra mật độ**: solo 600, PT2/3/4/5 lần lượt 1.050/1.400/1.750/2.100 quái mỗi giờ cho tỷ lệ mỗi người 1,225/1,40/1,604/1,75 lần solo. PT5 cần ít nhất 1.800 con/giờ để đạt ×1,5. Với hồi sinh 20 giây, 2.100×20/3.600 ≈ 11,67 vị trí chỉ tính lúc chờ. Nếu sống thêm 6 giây, cần tối thiểu 16 vị trí. Thử 20 vị trí, đo thời gian chạy và tranh bãi. Tách lớp khi thiếu quái kéo dài. Không tự tăng tỷ lệ rơi theo số lớp boss thế giới.

### 4.3 Đan EXP, hiệu suất, người mới

| ID và tên | Hệ số / phút | Nguồn V1 và sản lượng mục tiêu |
|---|---|---|
| xp12 Khai Ngộ Đan | ×1,2 / 60 | thưởng thường và shop xu khóa từ L20, tổng 2/ngày |
| xp15 Ngưng Khí Đan | ×1,5 / 60 | mốc chơi đầu ngày, 1/ngày |
| xp20 Tụ Linh Đan | ×2 / 60 | bí cảnh hoặc bang hội, tổng 3/tuần |
| xp25 Thiên Linh Đan | ×2,5 / 30 | boss khó hoặc luyện đan, tổng 1/tuần |
| xp30 Cửu Chuyển Linh Đan | ×3 / 30 | sự kiện lớn, 1/tháng |
| xp40 Nghịch Thiên Đan | ×4 / 15 | 1/mùa, không bán |

Chỉ nhân EXP quái đánh thường và tinh anh, không nhân quà boss, nhiệm vụ, bế quan, vật phẩm hoặc linh khí. Thử mở dùng từ L20. Cùng loại nối thời lượng tối đa 21.600 giây, vượt trần từ chối trước khi trừ. Khác loại chỉ chạy loại mạnh nhất, đóng băng phần còn lại. Đăng xuất dừng, online trong thành vẫn chạy, chết/chuyển vùng không xóa. Cảnh báo khi còn 5 phút. Máy chủ trừ thời gian thực theo khoảng [đầu, cuối), chuyển loại ngay khi hết giữa tick.

```text
bonus_pct = min(400, 100 + (dan_pct-100) + guild + event + gear + catchup)
micro = floor(base_micro * delta_pct * party_pct * gap_pct * bonus_pct * fatigue_pct
              / (n * 100^5))
xp_add, carry = divmod(micro + carry, 1000000)
```

guild 0–15, event 0–100, gear 0–10 điểm phần trăm. Mặc định không buff = dan_pct 100. Tách lịch sử thu nhập theo nguồn. Không nhân chồng. Ví dụ 1.000 EXP, d=3, PT5, gap=0, đan ×2, guild 10, event 50, đồ 5 → 1.457 EXP và dư 500.000 micro, lần kế 1.458. Dùng số nguyên lớn ở dịch vụ tính, tránh nhân trung gian int64 tràn. Không mất EXP quái nhỏ do làm tròn từng hệ số.

**Thiên Đạo Gia Trì**: sau 14 ngày và có ≥100 tài khoản hoạt động 7 ngày qua, chọn nhân vật cấp cao nhất mỗi tài khoản, bỏ tài khoản thử/khóa, lấy sàn trung bình 100 người đầu. Cố định theo ngày. Thiếu ≤5 / 6–10 / 11–20 / 21–30 / 31–40 / ≥41 cấp thì cộng 0/20/50/100/150/200 vào bonus_pct. Chỉ EXP, không tăng tỷ lệ rơi, xu hay mảnh.

| Giờ săn tích lũy, trái đóng phải mở | EXP | Xu | Xác suất đồ thường |
|---|---:|---:|---:|
| 0–4 | 100% | 100% | 100% |
| 4–8 | 80% | 80% | 85% |
| 8–12 | 55% | 60% | 65% |
| 12–16 | 35% | 40% | 45% |
| 16–24 | 15% | 20% | 25% |

Reset lúc 05:00 Asia/Ho_Chi_Minh, lưu giờ UTC và day_key theo ngày địa phương sau khi trừ 5 giờ. Tuần bắt đầu thứ Hai 05:00. Dùng khoảng chiến đấu có đóng góp với quái thưởng và tối đa 6 giây đệm sau hành động cuối. Hợp nhất khoảng chồng nhau. Không tính thời gian trong thành, chat, PvP, giao dịch. Tách khoảng tại reset, buff và ngưỡng. 24 giờ săn tương đương 12 giờ EXP cơ bản khi cùng điều kiện, chưa tính thưởng ngoài săn. Cả auto và tay dùng chung đồng hồ theo tài khoản/máy chủ.

### 4.4 Rời game, auto và treo máy

- Máy chủ chỉ cho một trạng thái tại một thời điểm: ONLINE_IDLE, ACTIVE_PVE, AUTO_PVE, PVP, OFFLINE. AUTO dùng kỹ năng đã mở, né cơ bản, lọc nhặt, dừng ở ngưỡng thuốc hoặc túi đầy. Không tự bán đồ quý, dùng đan hiếm, giao dịch, chọn đạo hay độ kiếp. Không auto trong PvP hoặc thử thách truyện. Mất kết nối dừng auto, tối đa 30 giây giữ chỗ trước khi chuyển OFFLINE. Không truy lĩnh khoảng đang giữ chỗ.
- EXP bế quan từ L20, tối đa 8 giờ mỗi day_key. Thường/động phủ/nâng cấp qua chơi = 25/35/45% của R. Chốt cấp, R và loại động phủ lúc thoát. Mỗi đoạn nhận `floor(R_micro × giây × pct / 360000)` micro. Cộng số dư, dùng gain và trần. Không dùng tốc độ PT trước khi thoát. Chỉ thêm xu khóa bằng 10% suất xu săn chuẩn cùng thời gian, không đồ, không buff. THỬ chỉ truy lĩnh 72 giờ gần nhất khi nghỉ dài, báo rõ trước khi bật.
- Linh khí tách khỏi EXP. Giữ nhịp 60 giây rời game cho 1 linh khí cơ bản, nhân hệ số linh căn. V1 gộp các lần thoát trong ngày, tối đa 5 giờ tự nhận + 3 giờ dự trữ/ngày, 1 Linh Thạch cho tối đa 3.600 giây. Dự trữ giữ 7 ngày, tiêu phần cũ trước. Hiện xác nhận nếu chưa đầy giờ. Lưu phần lẻ theo đơn vị 1/100 giây sau nhân. Cùng khoảng vắng có hai sản phẩm khác loại, không có hai lần EXP.
- Ví dụ rời game liên tục 8 giờ trong cùng ngày, linh căn +0%, L50, động phủ thường: 300 linh khí miễn phí, thêm 180 nếu dùng 3 đá, 433.702,5 EXP trước làm tròn và trần. Chỉ ghi nhận khoảng [last_settled_at, now) một lần. Khóa phiên cũ khi đổi thiết bị. Thời gian âm cho 0 và ghi cảnh báo.

## 5. Chiến đấu, kỹ năng, linh thú

**Giữ cách điều khiển hành động 2.5D của dự án.** Đánh thường, né, chọn mục tiêu, 4 ô kỹ năng đang có và một thế đánh. Không mở thêm thanh chiêu thứ hai. F3 cho lưu bộ Đi đường và Đánh boss sau 3.5. Không đổi bộ giữa giao tranh để bỏ hồi chiêu. Chiêu cần cả điều kiện cốt truyện, cấp, cảnh giới và điểm như gear/progress.gd. Đối chiếu LEVEL=[1,3,6,10,15], STORY=[0,6,8,9,10] trước khi đổi. Mỗi cấp nhân vật mới cấp 1 điểm một lần qua sp_level. Không cộng thêm 3 điểm từ mô hình phụ.

**Đạo**: Tu Tiên đang giới thiệu Công +12%, Tu Thần Thuật +12%. Nếu 70% sát thương là đánh thường và hai thưởng tách biệt, tác động thực là 8,4% so với 3,6%. Đo tỷ trọng trước khi tăng số. THỬ Tu Tiên né chuẩn giúp kiếm kế phá giáp mạnh hơn, Tu Thần đánh điểm yếu hoàn MP tối đa một lần mỗi 5 giây. Chỉ bật sau đo đường cơ sở. Cả hai có chiêu dùng chung phá giáp và tự vệ.

**Quy tắc số học thử nghiệm cho máy chủ**: trước tiên bọc hàm sát thương cũ và ghi kết quả chuẩn. Chỉ dùng công thức dưới ở profile `combat_v1`, thay thế lớp tương ứng, không nhân thêm với công thức cũ. Quy đổi tỷ lệ thành điểm cơ bản (bp, 10.000 = 100%). Giữ số lẻ đến cuối, làm tròn nửa lên. Miễn nhiễm/né hợp lệ trả 0 trước quy tắc sát thương tối thiểu.

```text
main = base_character + sum(gear_after_temper) + additive_flat
power = main * (1 + sum(same_group_pct))
armor_eff = max(0, armor*(1-clamp(pen,0,0.50))-flat_pen)
scale = 100 + 8*attacker_level
raw = power * skill_coefficient * scale/(scale+armor_eff)
crit_factor = 1 hoặc 1.5 khi chí mạng, crit chance tối đa 50%
damage = max(1, round_half_up(raw * crit_factor * (1-clamp(reduction,0,0.50))))
absorbed = min(shield, damage)
hp_loss = min(current_hp, damage-absorbed)
life_steal = min(missing_hp, floor(hp_loss * min(0.12,steal)))
```

Ví dụ L25, power 200, chiêu 1,5, thủ 150, không xuyên hay chí mạng → 200. Khiên 60, HP còn 90 → mất 90 HP, hút 10% chỉ được 9. Không hút từ phản đòn hay sát thương dư. Chặn vòng lặp phản sát thương bằng cờ nguồn. Làm chậm lấy mức mạnh nhất, không cộng vô hạn. Boss không có MP, chống choáng bằng thanh phá thế. Không trừ giáp hai lần nếu boss đã có thanh giáp riêng. Không lấy lực chiến trong gear/realm_power.gd nhân thêm vào damage.

**Đo ngân sách sức mạnh**: cấp và nền 25%, đồ gốc 25%, rèn 10%, kỹ năng 15%, cảnh giới 10%, thú 5%, phụ kiện và hiệu ứng 10%. Gộp phần đá quý vào phụ kiện ở V1. Đây là mục tiêu kiểm thử, không cộng các tỷ trọng thành chỉ số. Tắt từng nhóm trên cùng nhân vật, đo thay đổi sát thương hữu hiệu và thời gian sống, chuẩn hóa tổng chênh lệch để so sánh.

**Linh thú**: tách dẫn đường 1.8, chiến đấu 2.6, cưỡi 3.4, đổi vai trò 4.6. Dùng một thú xuất chiến, tối đa bốn vị trí lưu theo pets.json, không cộng chỉ số của thú dự bị. Giữ điều kiện kỹ năng cấp 1 một sao, cấp 10 một sao, cấp 1 ba sao. Bạch Lộc hỗ trợ hồi phục, thú công ưu tiên phá thế, thú thủ chặn một đòn. Chỉ mở giáp và hoàn khi có thú. Lệnh theo/giữ/đánh, tự trở về khi mất đường. Giữ ID thú hiện có, không ghi đè cấu hình mốc cũ nếu chưa có bộ chuyển đổi.

### Ba bài đánh để dùng lại bản đồ

1. **Hỏa hồ** báo lao 0,8 giây, né ngang rồi phản công. Đợt sau hai con lao lệch nhịp. Không để hiệu ứng che hướng di chuyển.
2. **Sơn Quy** phòng thủ khi khép mai. Dụ húc hụt để lộ điểm yếu 3 giây hoặc phá giáp chủ động. Dùng đúng `foe_rules.gd::domain_radius(e)`. Theo quy ước dự án, Huyền Quy Hai Đầu và Cửu Vỹ 2.240, dạng boss khác 1.120 theo đơn vị hàm gốc. Phân biệt dạng boss ngay cả khi chung bản đồ. Cảnh báo ở 85% bán kính. Vượt biên thì ngắt chiêu, về gốc hồi HP và giáp, không phát thưởng.
3. **Huyết Ma sứ giả** đổi người bị đánh dấu mỗi 20 giây. Một người dụ đòn, người kia giữ ấn 3 giây. Nếu đi đơn, đồng môn máy hoặc thú giữ ấn. MVP giữ cờ `crew>=2` và `veins>0` bằng cách tính cả đồng môn nhiệm vụ, tuyệt đối không tính máy vào n chia EXP. Ở 60% HP xuất hiện ấn thứ hai, phá theo thứ tự. Thua báo ấn nào bị bỏ, cho thử lại ở điểm gần.

THỬ quái thường 5–12 giây, nhóm 20–40 giây, boss đơn 60–120 giây, boss đội 3–5 phút. Để đạt 600 quái/giờ cần trung bình 6 giây mỗi con tính cả di chuyển, nên kiểm tra kỹ năng diện rộng và mật độ. Nếu trung vị chỉ 400, tính lại mob_micro nhân 600/400 sau khi đo. Không đồng thời tăng thưởng và mật độ. Chốt số người thật khi bắt đầu boss riêng, HP thử = HP đơn × [1 + 0,65(n−1)], không nhân sát thương theo n. Không co HP khi ai đó rời trận.

## 6. Trang bị, rèn và bảo đảm tiến độ

### 6.1 Một bảng phẩm chất theo ID gốc

| ID | Tên và màu gốc | Hệ số hiện có | Hệ số V1 | Dòng V1 |
|---:|---|---:|---:|---:|
| 0 | Phàm phẩm trắng | 1,00 | 1,00 | 0 |
| 1 | Linh phẩm lục | 1,35 | 1,10 | 1 |
| 2 | Huyền phẩm lam | 1,85 | 1,25 | 2 |
| 3 | Địa phẩm tím | 2,55 | 1,40 | 3 |
| 4 | Thiên phẩm cam | 3,45 | 1,60 | 4 |
| 5 | Tiên phẩm vàng | 4,65 | 1,85 | 5 |
| 6 | Thần phẩm đỏ | 6,25 | 2,10 | 5 và một hiệu ứng |

Màu lấy từ data/rarity.json. Profile online thay hệ số **một lần**. Hai bậc trên cần mở rộng lưu dòng và UI từ bốn lên năm. Nếu chưa hỗ trợ, tắt cấp phát đồ 5/6 ở môi trường phát hành, báo lỗi khi cấu hình yêu cầu. Đừng cắt dòng âm thầm. Những chỗ file EXP nói “đỏ” áp dụng cho bậc 5 vàng của dự án, “Thần” cho bậc 6 đỏ. Không đổi màu đồ từng rơi trên hồ sơ cũ.

Mốc bộ đồ 1, 10, 20, …, 100. Đặt bậc b = floor(mốc/10). Mỗi ô có chỉ số chuẩn B50 lấy từ bộ mẫu thiết kế. `stat = round_half_up(B50 × 1,20^(b−5) × rarity × (1 + forge_pct/100))`. Làm tròn cuối, chỉ rèn phần gốc. Ví dụ B50=1.000 cho kiếm cam 50 chưa rèn 1.600, kiếm lam 60 là 1.500, trắng 70 là 1.440. Cam 50 +15 thành 2.880. Đây là ví dụ tỷ lệ, không gán 1.000 cho mọi món dự án. Lấy B50 qua kiểm thử TTK, giữ tốc độ cơ bản đủ né.

- Thanh Vân Kiếm hoặc Xích Viêm Phủ cho nhịp đánh. Ngọc Thanh Quan, Lưu Vân Pháp Y, Huyền Tơ Khố chia ngân sách phòng thủ. Đạp Phong Ngoa cơ động, Tụ Linh Bội cho hồi lực. Ngự Thú Hoàn và Lân Giáp thuộc thú. Cho xem thay đổi HP, DPS, MP và dòng bị mất trước khi thay.
- Mẫu nhóm dòng vũ khí: bạo kích 200–500 bp, xuyên giáp 300–800, hút máu 100–300, tốc đánh 200–600, hồi chiêu 100–400, sát thương kỹ năng 150–450. Chọn không lặp theo nhóm hợp lệ. Phòng cụ thay bằng HP, thủ, kháng, tốc chạy, hồi phục, giảm khống chế. THỬ mỗi dòng phòng cụ 100–400 bp. Không có đủ dòng khác nhau thì từ chối phát hành cấu hình.
- Chọn khoảng chất lượng thấp/vừa/cao/hoàn mỹ với trọng số 45/35/15/5. Lấy số u đồng đều nguyên lần lượt trong [0,4499], [4500,7499], [7500,9499], [9500,10000]. Giá trị = min + floor((max−min) × u /10000). Lưu kết quả và phiên bản, không quay lại khi đăng nhập. Hiệu ứng bậc 6 thay đổi cách chơi, ví dụ ngắt đúng lúc hoàn hồi chiêu một lần mỗi 20 giây.
- Tự khóa món đang mặc, đã ghim, phẩm ≥3 hoặc có rèn. Phân giải hàng loạt chỉ đồ được chọn sau xem trước. Túi đầy chuyển vật phẩm đã thắng sang hộp nhận bền vững, không quay lại xúc xắc. Phân giải đồ ghép chỉ trả nguyên liệu khóa, không hoàn đủ mảnh.

### 6.2 Cường hóa +15

HIỆN CÓ: src/stage/journal.gd trừ đá rồi tụt một cấp khi trượt. Từ +14 với 1 đá là 7%, 5 đá là 44,2%. Theo mô hình cố định 1 đá/lần và luôn đủ tài nguyên, kỳ vọng từ +0 lên +15 khoảng 909.736 lần. Với 5 đá/lần khoảng 78,65 lần, tương đương 393,27 đá. Có thể kiểm lại bằng D(0)=1, D(i)=[1+(1−pᵢ)D(i−1)]/pᵢ, cộng D(0..14). Đây là phân tích mã cũ, không phải tỷ lệ mới.

**V1** mỗi lần dùng 1 đá rèn, phí xu khóa hoặc xu tự do có xác nhận = 5 × cấp đích. Trượt không hạ cấp. Tách đá rèn khỏi Linh Thạch nhận giờ. Giới hạn +5 ở Trúc Cơ, +10 ở Kim Đan, +15 ở Nguyên Anh. Các hàng cùng vị trí ứng với một cấp đích.

```text
Cấp tới          1   2   3   4   5   6   7   8   9  10  11  12  13  14  15
Thành công %   100 100 100  90  80  70  60  50  40  30  22  15  10   7   5
Tăng tổng %      3   6   9  12  15  19  23  27  32  37  43  50  58  68  80
Chắc ở lần       1   1   1   2   3   3   4   5   6   8  10  12  14  15  15
```

Nếu failures + 1 ≥ cap thì chắc thắng, còn lại so số nguyên ngẫu nhiên 0..9999 < 100 × tỷ lệ %. Trừ đá, phí, đặt cấp và số thất bại trong cùng giao dịch. Thành công đặt failures=0. Bảo đảm theo item_uid và bước đích, không xóa khi tháo, thoát, bảo trì. Tối đa 100 đá cho cả hành trình, kỳ vọng 53,6232 đá theo tổng chuỗi hình học hữu hạn, chưa tính phí xu. Mục tiêu THỬ 2 đá khóa/ngày từ các mốc chơi + 4/tuần từ bí cảnh, không nhân đôi với nguồn cũ.

Chuyển rèn giữa hai món cùng ô thuộc chủ, đích +0 chưa có điểm bảo đảm. Xem trước phí 10 × cấp hiện tại, chuyển cả cấp và bộ đếm, đặt nguồn +0, khóa cả hai. Cấm hai UID giống nhau, đang rao, đang giữ chỗ. Không chuyển dòng, phẩm hay hiệu ứng. Không áp dụng thêm hệ số nhân cũ của journal.multiplier.

## 7. Bảng rơi, boss, mảnh và nguồn cung

**Đơn vị** PPM = số kết quả thắng trong 1.000.000. Máy chủ sinh số nguyên 0..999999, thắng nếu r < ppm. Không dùng 0,0002 như xác suất thập phân cho 0,0002%. Một kill_id quái thường chỉ có một bộ roll cho nhóm, độc lập theo phẩm, nên có thể rơi nhiều món. Không cấp thêm lần roll từ client. Đồ story tách pool và khóa.

| Nguồn | Nhịp | ID0 | ID1 | ID2 | ID3 | ID4 | ID5 |
|---|---|---:|---:|---:|---:|---:|---:|
| Thường | mỗi quái hợp lệ | 20000 | 5000 | 800 | 50 | 2 | 0 |
| Tinh anh | 10–20 phút | 0 | 0 | 50000 | 3000 | 100 | 0 |
| Boss bãi | 1 giờ | 0 | 0 | 300000 | 50000 | 2000 | 0 |
| Boss khu vực | 4 giờ | 0 | 0 | 600000 | 200000 | 20000 | 500 |
| Boss thế giới | 12 giờ | 0 | 0 | 1000000 | 500000 | 100000 | 5000 |
| Bí cảnh khó | 1 lượt thưởng/ngày/nhân vật | 0 | 0 | 500000 | 100000 | 5000 | 100 |
| Boss tuần | 1 lượt thưởng/tuần/nhân vật | 0 | 0 | 1000000 | 800000 | 200000 | 20000 |

ID6 chỉ chế tác nội dung cuối, chưa mở nếu chưa có nguồn bản vẽ và kiểm thử. Bậc 5–6 không mua bằng xu NPC online. Với quái thường chọn ngẫu nhiên đều một người đủ điều kiện nhận đồ **trước** khi roll, không chọn lại nếu trượt. Chỉ xét người có delta_pct>0 và gap≤15. Nhân xác suất theo fatigue đồ của người nhận. Để 2 ppm ×25% không bị làm tròn về 0, rút số 0..99.999.999 và so với ppm × fatigue_pct. Điều chỉnh này không áp dụng rương cố định boss.

Boss có **một bộ roll chung cho mỗi encounter_id** bất kể số người, một người thắng mỗi món qua lựa chọn Cần/Nhường. Chỉ Cần nếu dùng được, cùng mức chọn theo rút thăm đồng đều, quá 20 giây mặc định Nhường, tất cả nhường thì phân đều ngẫu nhiên cho người hợp lệ. Có thể giới hạn một món hiếm/người/trận nếu còn người khác chưa nhận. Lưu danh sách đủ điều kiện trước khi mở thưởng. Tham gia muộn cần ít nhất 10 giây hoạt động và đóng góp thật, trận ngắn hơn dùng ≥50% thời lượng. Boss thế giới không khóa theo nhóm gây sát thương cao nhất.

Mỗi người đủ điều kiện còn có thưởng cá nhân khóa gồm mảnh, vật liệu, xu. Boss riêng: tiêu lượt khi thắng và ghi thưởng. Người hết lượt chỉ giúp, không tính vào rút thăm hay tạo thêm bộ roll. Đội toàn người hết lượt chỉ đánh tập. Boss toàn máy chủ dùng một ID theo mùa, khu vực và thời điểm sinh, không cấp lại theo kênh. Tách số liệu món giao dịch được với đồ khóa từ bí cảnh cá nhân.

**Kiểm soát cung**: kỳ vọng = tổng số roll hợp lệ × p. Xác suất có ít nhất một sau n lần độc lập = 1−(1−p)^n. 3 triệu kill_id ở 100% mỗi ngày cho trung bình 6 món cam. 500.000 lần chỉ đạt khoảng 63,2% có ít nhất một. 600 quái/giờ thì kỳ vọng 833,3 giờ cho cam trước giảm hiệu suất. Khi có 1.000 người cùng tham gia 1 boss thế giới, giá trị kỳ vọng cam vẫn 0,1 món/trận. Kiểm tra cả số instance bí cảnh và sản lượng chế tác, không chỉ đồ quái.

**Đường chắc chắn**: Mảnh Linh Khí theo bậc bộ đồ, khóa nhân vật. 5 mảnh lần đầu hoàn thành thử thách cá nhân, 5 lần đầu bí cảnh và 5 tùy chọn boss hoặc hỗ trợ cùng ngày, tối đa 15/ngày. Tương ứng 10–15/ngày khi làm 2–3 hoạt động. Ghép chọn ô, dòng ngẫu nhiên, ID2/3/4/5 cần 20/100/500/2.000 mảnh, tức khoảng 2/7–10/34–50/134–200 ngày. Chuyển 2 mảnh bậc cũ thành 1 ở bậc liền trên, giữ dư lẻ, không chuyển ngược. Cho ghim bậc đã mở và tích lũy tại đó kể cả khi lên cấp. Không buộc mất toàn bộ tiến độ khi sang bộ mới. Món ghép không giao dịch. Theo dõi nếu 500 mảnh luôn đến sau lúc đổi bộ, thử giảm chi phí đổi bậc trước khi tăng rơi cam.

## 8. Vạn Bảo Các, chế tác và chợ

Theo dõi nguồn tạo và nơi tiêu hủy riêng biệt theo từng loại tài sản [S9].

### 8.1 Hàng hóa

Dùng giá gốc để giữ khả năng so sánh. Giá V1 là **THỬ**. Một gian tiếp tế luôn có hàng, một gian trang bị theo tiến độ, một gian đổi nguyên liệu. Không đếm ngược với thuốc cơ bản. Ẩn món vô dụng cho giai đoạn hiện tại. Phường thị người chơi là tính năng P5 riêng.

| Món | Gốc → V1, xu | Nguồn / giới hạn / lúc hiện |
|---|---|---|
| Hạt Linh Thảo | 8 → 8 | từ 1.4, mua bù, chặn bán hạt cuối khi chưa gieo |
| Hồi Xuân Đan | 15 → 15 | H hồi 70 HP, mang 2–4 viên/buổi, tặng lần đầu |
| Hồi Nguyên Đan | thử 18 | sau khi học chiêu tốn MP, hồi 25% MP, chung hồi thuốc 8 giây, dùng lại ID hiện có |
| Linh Thảo | 24 → 24 | trồng, hái, xuất hiện sau hướng dẫn vườn |
| Yêu Đan | 35 → 35 | 1/quái thường, 4/boss theo gốc, khóa khi mua NPC |
| Quặng Sao | 46 → 46 | phá mạch, bí cảnh, mua thiếu để luyện |
| Tụ Khí Đan | 110 → 110 | +120 linh khí gốc, 2 quyền mua/ngày, giữ tối đa 6, không giới hạn tự luyện |
| Linh Thạch | 90 → 40 | chỉ gợi ý khi có giờ dự trữ, không tự mua |
| Khai Ngộ Đan | mới, thử 60 | từ cấp 20, dùng chung hạn 2/ngày với quà thường |
| Kiếm/áo/giày | sàn 85/95/170 | mở sau thử kiếm, hàng cứu thiếu, mua khóa |
| Giáp thú | sàn 185 | sau 2.6 |
| Vũ khí Hỏa/pháp khí cổ | sàn 410/450 | sau chọn đạo, online giới hạn bậc 3, không bán cam sớm |

Giá trang bị NPC = max(giá sàn, 4 × giá thu lại). Nhu yếu phẩm giữ giá thu theo bảng gốc: hạt 2, thuốc Hồi Xuân 2, thảo 4, quặng 9, Yêu Đan 6, đan tụ khí và đá không thu. Thu lại luôn trả xu khóa. Vật phẩm chưa có giá bán lại thì từ chối. Không thu mua vật phẩm tặng có thể tạo vô hạn. Nút mua bù chỉ tính sau hiệu ứng tinh luyện và lượng khả dụng chưa giữ chỗ.

**Công thức** trước bổ trợ:

- 1 thảo → 2 Hồi Xuân Đan theo mô tả, 12 xu/viên, tiết kiệm 20% so mua sẵn. Kiểm tra hàm batch thực tế và chốt profile sản lượng ở server.
- 1 thảo + 2 Yêu Đan → 1 Tụ Khí Đan, 94 xu thay vì 110. 3 thảo + 8 Yêu Đan + 2 quặng → 1 Trúc Cơ Đan, 444 xu nếu mua hết hoặc 92 nếu chỉ thiếu quặng. Không bán trực tiếp đan đột phá.
- 3 Hỏa Hồ Vĩ đổi 1 Tụ Khí Đan. 2 Thanh Mộc Lộ đổi 1 Linh Thạch. 3 Hàn Ngọc Cốt + 1 Tinh Phách đổi 1 Chân Linh Huyết.
- Dực Vân Kiếm: 3 Thiên Vũ Linh + 4 Tinh Phách. Hàn Tinh Pháp Y: 3 Hàn Tinh Tủy + 4 Tinh Phách. Thiên Sương Tiên Kiếm: 5 Thiên Vũ Linh + 5 Hàn Tinh Tủy + 10 Tinh Phách. **HIỆN CÓ** các đổi vật liệu này cho bậc 5/6 từ sớm. **V1** giữ công thức nguyên bản offline. Online ẩn hai công thức đầu tới L70 và yêu cầu thêm bản vẽ khóa boss tuần, công thức cuối tới L100 và bản vẽ mùa. Tắt cấp phát nếu bản vẽ chưa có nguồn. Đồ đổi khóa. Không để bảng cũ vô hiệu hóa độ hiếm.
- Tinh luyện nguyên liệu: từ cấp r tới r+1 dùng 3 món và 80r xu, r=1..4. Hệ số 1+0,1(r−1). Lượng cần nếu số gốc a>0 là max(1, round_half_up(a/hệ số)), a=0 thì 0. Giữ cấp theo nhân vật và loại. Không áp dụng cho tiền, mảnh, bản vẽ hoặc đá rèn. Khóa đủ nguyên liệu của nhiệm vụ hiện tại ở mọi đường bán, rèn, ghép, auto.
- Ở tốc độ gốc, 2 Linh Thạch quy đổi tối đa 120 linh khí nếu đủ 2 giờ dự trữ. Giá cũ 180, mới 80, so với đan 110. Sau 30 quái thường nhận khoảng 10 đá theo logic gốc, dễ dư khi chỉ cần 3/ngày. **THỬ online** giữ nguồn gốc đến hết 1.9, sau đó tối đa 3 đá miễn phí/ngày từ săn thường và boss cộng lại, giữ đếm cho nhiệm vụ và hiện rõ hạn. Không bán đá nếu kho đủ đổi giờ. Không giảm thưởng linh khí vì hết hạn đá.

### 8.2 Không để EXP làm lạm phát xu

HIỆN CÓ game.gd trả xu theo [25,33,165] ×0,25 và hệ số đồ. Chỉ 600 quái giá 6 xu đã là 3.600 xu/giờ. Không dùng mức thu giả định 150 xu/ngày của ví dụ tân thủ cho cả server. Không thay 25 bằng EXP cấp cao để tính xu.

**THỬ** đến L19: thưởng truyện 1.3/1.6/1.8 lần lượt 60/90/150 xu khóa, quái thường 1 xu khóa, boss truyện đầu 40. Với 30 quái và một boss có 370 xu, đủ kiếm + áo + 2 quặng + 2 thuốc = 302, còn 68. Nếu đã nhận kiếm, không tự mua thêm. Theo dõi chi tiêu thực.

Từ L20, quái thường cho 0,20 xu khóa cơ bản mỗi con hợp lệ tính qua sổ phần lẻ 1/10.000 xu. Nhân party_pct/n, gap_pct, fatigue_xu và min(100, delta_pct), tất cả là phần trăm. Không nhân đan EXP. Ngân sách THỬ ngày chuẩn 1.000 xu khóa gồm 240 từ 2 giờ săn solo, 300 nhiệm vụ, 200 bí cảnh, 160 boss, 100 Gia viên. Thưởng ngoại tuyến ngoài ngân sách này tối đa 96 xu khóa/8 giờ. Các nguồn có hạn ghi một biên nhận mỗi kỳ. Chưa kể bán đồ, phải báo riêng. Chi ra gồm thuốc, rèn, tinh luyện, đổi bộ và phí chợ. Không thêm sửa đồ bắt buộc. Điều chỉnh đơn Gia viên phát lặp mỗi 30 phút để phần thưởng online dùng chung quỹ 100.

**Xu tự do** chỉ mở P5. Thử cấp 50/tuần/tài khoản qua thử thách tuần sau L30 và 7 ngày hoạt động riêng biệt. Không bán xu tự do lấy tiền thật. Mọi nguồn NPC, auto, truyện, đổi đồ khóa cho xu khóa. Chợ chỉ nhận đồ rơi trực tiếp đủ điều kiện chưa dùng, loại trừ quà đăng nhập, đồ đúc/ghép, rèn, đã mặc, đang giữ chỗ. Khi có bất kỳ đầu vào khóa, đầu ra khóa. Sau mua qua chợ thử khóa ngay để hạn chế đầu cơ. Dùng xu khóa trước ở NPC, hỏi trước nếu phải bù phần tự do. Tránh đường chuyển từ khóa sang tự do qua bán NPC.

Thuế chợ 6%, ceil(price × 6/100), giá tối thiểu 10. Ví dụ 1.000 trừ người mua 1.000, người bán +940, hủy 60. Chuyển tiền giữa người chơi không tính là sinh xu. Mỗi ngày đối soát tồn cuối = tồn đầu + phát mới − tiêu hủy, cho từng loại tiền, gồm cả khoản giữ chỗ. Cảnh báo khi lệch dù chỉ 1 xu. Dùng giá trung vị và số giao dịch thực, không dùng giá rao để đánh giá lạm phát. Nếu 7 ngày xu tự do phát thấp hơn thuế kéo dài và giao dịch giảm, thử giảm phí hoặc tăng thưởng tuần, chỉ đổi một biến mỗi đợt.

## 9. Nhịp online và vận hành nội dung

- **3 phút** nhận tiến độ, thu vườn và luyện theo món ghim. **15–25 phút** chuẩn bị, làm truyện/săn vật liệu, thử boss, chọn đích lần sau. **3–4 giờ** là mẫu dùng để cân tốc độ dài hạn, không phải thời lượng bắt buộc nhận đủ chức năng. Không thêm bảng 10 nhiệm vụ chỉ để nhận quà.
- Mỗi tuần một biến thể hồi ức Cổ Ngọc. Sương mù buộc giữ nguồn sáng, tuần lôi vũ đổi vị trí trú. Ba lượt thưởng thêm/tuần có thể dùng bất cứ ngày nào, chủ yếu vật liệu và ngoại hình, không nhân quỹ EXP.
- 05:00 làm mới. THỬ hai lần boss thế giới 08:00/20:00. 12:00 hoặc 21:00 chọn một cửa sổ Linh Khí Triều Dâng +50% trong 30 phút/ngày. Vận tiêu, tranh mạch và chiến bang để sau. Bản sao bù chỉ thưởng cá nhân, không tạo thêm đồ chung. Không cộng lại cùng một cờ thưởng khi đổi kênh.
- Tông môn cùng phục dựng Vân Khê. Trồng thuốc, săn thú, trợ giúp đều góp được. Thưởng mốc chung và phần riêng, không chỉ thưởng người gây sát thương cao nhất. Ghép đội theo nhiệm vụ, khu vực và cấp. Hết 60 giây cho chọn đồng môn máy. Có tắt chat, chặn và báo cáo từ P3.
- PvP tự nguyện, không chiếm bãi tân thủ. Thiên Kiêu Đài xếp hạng đồng bộ chỉ số nền và ngân sách kỹ năng, tắt thuốc và hiệu ứng trả phí. Đấu tự do giữ đồ thật, không rơi đồ người thua. Thử L50 đồ tốt với L55 thường, L50 cực phẩm với L60 yếu. Hai bên đổi người điều khiển và vị trí. Không dùng CP làm kết quả trận.
- Doanh thu: tóc, màu áo, vệt ngự kiếm, đồ trang trí, biểu cảm, hành trình mùa ngoại hình. Luôn cho xem trước, không che báo đòn. File EXP đề xuất bán đan giới hạn và chênh tiến độ trả phí. V1 không bật, đo chênh giữa tài khoản cùng giờ và lối chơi trước khi cân nhắc. Đặt lại điểm mùa, không xóa đồ hoặc cảnh giới.

## 10. Kiến trúc và điểm nối mã

### 10.1 Lựa chọn tối thiểu

| Lớp | Công nghệ đề xuất | Quyền và trách nhiệm |
|---|---|---|
| Client | Godot 4.7, GDScript có kiểu | Điều khiển, dự đoán, animation, HUD, trình bày. Không ghi kết quả kinh tế |
| Máy chủ vùng | Cùng Godot 4.7 chạy headless và ENet | Vị trí, va chạm, AI quái, kỹ năng, đóng góp, chốt danh sách thưởng |
| Dịch vụ lưu trữ và luật kinh tế | Một dịch vụ TypeScript trên Node.js hỗ trợ BigInt, SQL tham số hóa | Tính EXP, RNG thưởng, ví, chợ, giải quyết lệnh, ghi dữ liệu. Không cần nhiều microservice |
| Cơ sở dữ liệu | PostgreSQL, migration có phiên bản | Khóa, ràng buộc, giao dịch, biên nhận, hộp nhận, nhật ký nguồn/tiêu |
| Cấu hình | JSON có schema, CSV sinh lúc build | ID ổn định, kiểm tra tham chiếu, bản cấu hình bất biến theo trận |
| Công cụ | JavaScript phụ lục A, test GDScript và SQL | Đối chiếu thuật toán không phụ thuộc giao diện |

Không bắt buộc viết thêm C++, Redis, Kubernetes hoặc đổi engine. Godot giao tiếp Godot qua multiplayer cùng phiên bản. Dịch vụ TypeScript nhận API nội bộ có xác thực từ vùng, không cố tái tạo giao thức high-level của Godot. Một máy phát triển có thể chạy ba tiến trình. Bản mock đơn máy không kết nối DB sản xuất. Tách lệnh quản trị và tài khoản test khỏi bản phát hành.

### 10.2 Bản đồ thay đổi

| Đường dẫn đang có | Kiểm tra / thay đổi ở nhánh online |
|---|---|
| project.godot, hero/entry.tscn, hero/entry.gd | entry thực tế. Thêm lựa chọn môi trường, xác thực, chọn vùng và handshake phiên bản |
| game.gd, quanh need(), kill_xp(), nhánh hạ địch, chết, save_state/load_state | thay [25,33,165] và vòng cộng XP bằng gửi sự kiện máy chủ. Không cho client cộng lần hai. Bỏ phạt chết 10% online. Không dùng save cục bộ làm số dư |
| src/stage/journey.gd và data/journey.json | need cũ 100×L^1,6. Tách truy vấn profile online, kiểm tra cả on_kill, clear_xp, side_xp |
| hero/cultivation.gd, hero/cultivation_panel.gd | cost, eligible, act, ascend, restore, next_hours, defeat, root_rate. Tắt cộng offline cục bộ ở online |
| hero/main_story.gd, data/main_story.txt | kiểm tra bước 1.9, 2.4, 2.6, 3.1, 3.8 và cờ câu chuyện. Không phát quà khi chỉ xem lại |
| hero/estate.gd, game.gd quanh played | giữ lịch Gia viên, dùng thời gian server khi online. Không tăng tốc played |
| gear/progress.gd, gear/realm_power.gd | thống nhất điểm kỹ năng, tính CP chỉ để xem, không nhân lặp |
| gear/treasury.gd, gear/market.gd, data/treasury.json | đặt giá, giới hạn, cờ khóa và công thức trên server. Không dùng giờ máy cho chợ |
| gear/inventory.gd, src/stage/journal.gd, src/stage/loadout.gd, src/stage/loot_service.gd | UI hiển thị cùng tỷ lệ server, bỏ hạ cấp ở online. Không dùng mã số đóng gói item.y làm UID |
| gear/field_loot.gd, data/field.json, data/rarity.json, data/chests.json | một luồng phát thưởng. Kiểm tra trùng gear.reward, boutique.shop.reward và đồ rơi ngoài đất |
| data/pets.json, data/canopy.json, data/codex_edits.json, foe_rules.gd | kiểm tra mốc thú và override, xuất bản cấu hình hợp nhất. Không bỏ thay đổi cục bộ của người dùng |

**Tạo mới** theo mô-đun, đường dẫn đề xuất: `online/shared/` chứa hợp đồng, `online/client/` chứa đầu nối và dự đoán, `online/server/` chứa scene không HUD, `services/economy/src/` chứa progression, rewards, inventory, market và clock. `services/economy/migrations/`, `data/online/v1/`, `tests/online/`. Chọn vị trí tương đương nếu dự án đã có mô-đun cùng chức năng. Không chỉnh trực tiếp thư mục .godot.

### 10.3 Tối ưu có số đo

1. Lưu bản chuẩn trước khi tối ưu. Cùng thiết bị, bản release, độ phân giải, tuyến chạy, seed và lượng nhân vật. Tách tải cảnh lần đầu với lượt đã ấm. Chạy 3 lần 120 giây sau 30 giây khởi động, báo p50/p95/p99 khung hình, CPU/GPU, draw calls, RAM, tick và KB/s. Mục tiêu thử 60 FPS tương ứng 16,67 ms hoặc cấu hình thấp 30 FPS 33,33 ms. Không suy FPS từ số dòng code. [S1]
2. Giữ physics hiện tại khi đo lần đầu. Thử server 30 tick/s, ảnh chụp 10/s, hiển thị 60 FPS, nội suy lùi 100–150 ms. Dự đoán nhân vật mình, nhận ack_seq, đặt về vị trí server rồi chạy lại input chưa xác nhận. Không dự đoán phần thưởng. Dừng ngoại suy sau 200 ms. Đo cảm giác né trước khi giảm tick. [S2][S3][S4]
3. Phân vùng không gian bằng lưới theo tọa độ mặt đất. Chỉ gửi thực thể lân cận và mục tiêu liên quan. Dùng bình phương khoảng cách. Đánh thức AI khi có người gần, giữ boss đang đánh hoạt động. Cập nhật đường đi theo nhóm lệch tick, không gọi tìm đường mỗi khung. Dùng pool có trần cho số sát thương, đạn và hiệu ứng nếu profiler xác nhận nghẽn cấp phát. Reset timer, tín hiệu và chủ sở hữu khi tái dùng.
4. Tách kênh input/snapshot ngắn dùng unreliable_ordered theo luồng đồng kích thước, giao dịch/truyện dùng reliable riêng, chat kênh khác. Gửi delta theo baseline đã xác nhận và keyframe định kỳ 2 giây. Gói thiếu baseline yêu cầu đồng bộ lại. Ví dụ 40 thực thể × 28 byte × 10 Hz = 11.200 byte/s mỗi người trước overhead. Đo payload thật. Không gửi toàn bộ kho mỗi tick.
5. Giữ pixel art tám hướng, ưu tiên cảnh báo đòn, bóng nhân vật và thanh boss. Hạ mật độ lá, bụi, ánh sáng phụ, hiệu ứng đồng đội trước. Với vật tĩnh lặp dạng mesh 3D, thử MultiMesh theo cụm và kiểm tra culling. Không áp hàng loạt lên nhân vật hoạt ảnh riêng. UI chỉ cập nhật trường thay đổi, ảo hóa danh sách kho. [S5]
6. Chạy máy chủ không GPU qua --headless và scene riêng, tránh nạp nhạc, ảnh chân dung và HUD. Thử tải 10/30/60/100 kết nối, đo p95 tick mục tiêu <25 ms ở 30 Hz. Nếu quá ngân sách, giảm phạm vi cập nhật và số AI tỉnh trước khi tăng máy. Chưa công bố sức chứa khi chưa đo. [S3]

## 11. Hợp đồng dữ liệu, chống trùng và hồi phục

### 11.1 Cấu hình mẫu mới

```json
{
  "version": "tn-online-1.0.0",
  "profile": "online",
  "release_cap": 20,
  "design_cap": 100,
  "reset_zone": "Asia/Ho_Chi_Minh",
  "reset_hour": 5,
  "party_max": 5,
  "party_total_pct": [100,140,180,220,250],
  "delta_min_pct": [[-999,0],[-14,10],[-10,30],[-7,60],[-4,85],[-2,100],[1,110],[4,120],[6,100],[9,60],[13,20],[16,5]],
  "gap_min_pct": [[0,100],[6,85],[11,60],[16,35],[21,10]],
  "fatigue_min_hour_xp_coin_drop": [[0,100,100,100],[4,80,80,85],[8,55,60,65],[12,35,40,45],[16,15,20,25]],
  "bonus_cap_pct": 400,
  "realm_ids": [5,6,7,8,9,10,11,12,13,14],
  "offline_exp_seconds": 28800,
  "free_qi_seconds": 18000,
  "reserve_qi_seconds": 10800,
  "legacy_time_gate": false,
  "enhance_rates": [100,100,100,90,80,70,60,50,40,30,22,15,10,7,5],
  "enhance_guarantee": [1,1,1,2,3,3,4,5,6,8,10,12,14,15,15],
  "market_enabled": false,
  "ranked_enabled": false,
  "paid_xp_enabled": false
}
```

Các cặp min_pct dùng hàng có ngưỡng lớn nhất ≤ giá trị đầu vào. Lỗi nếu thiếu hàng, ID sai, ngưỡng không tăng, trùng vật phẩm, tỷ lệ vượt miền hoặc chuỗi nhiệm vụ không có đường hoàn tất. release_cap là trần P1–P3, có thể nâng 30, 40, 50 rồi từng chục theo nghiệm thu. Phải luôn có nội dung tới trần đã bật. Vật phẩm mới có id bất biến, name_vi, category, rarity_id, stack_limit, bind_rule, min_level, min_realm, source_ids, effect_id, sell_price, config_version. Văn bản UI dùng khóa dịch, không dùng tên hiển thị làm khóa logic.

### 11.2 Bảng dữ liệu tối thiểu mới

Mọi bảng kinh tế có phạm vi server_id, định danh không tái sử dụng, thời gian UTC. Truyền ID, BIGINT và giá trị micro dưới dạng chuỗi thập phân qua JSON. Giải mã bằng parser có kiểm tra miền. Từ chối số âm, NaN, vô cực, trường lạ ảnh hưởng kinh tế và phiên bản không hỗ trợ. [S6]

| Bảng | Trường và ràng buộc chính |
|---|---|
| characters | id, account_id, server_id, level 1..100, xp BIGINT, carry 0..999999, realm_id, step, energy, hp, mp, sp_level, points, path, revision, config_version |
| sessions | account_id, server_id, character_id, lease_id, mode, last_seen, settled_until, last_input_seq. Tối đa một phiên hoạt động mỗi tài khoản/server |
| quest_flags | character_id, quest_id, step_id, status, progress, completed_at. Khóa ghép theo nhân vật và bước |
| day_state | account_id, server_id, day_key, active_ms, offline_ms, free_qi_ms, reserve_qi_ms, daily_grants, R_snapshot. Hạn theo nhân vật dùng thêm character_id theo đúng nghiệp vụ |
| wallets, ledger | số dư khóa/tự do ≥0. Ledger chỉ thêm, event_id, line_no, currency, delta, reason, balance_after. UNIQUE(event_id,line_no) |
| items, stacks | uid, owner_id, template_id, tier, rarity_id, affixes, forge_level, failures, bound, status, revision. Stack theo chủ, loại, khóa, hạn. Không âm |
| buffs, qi_reserve | nhân vật, loại, remaining_ms hoặc thời gian dự trữ, hạn, settled_at. Tách các lô hết hạn khác ngày |
| trials, encounters | id, instance_id, state, participant_snapshot, config_version, result_id. Chỉ một lần kết thúc |
| grants, command_receipts | khóa nghiệp vụ duy nhất theo nguồn và người nhận, request_id, payload_fingerprint, result, committed_at |
| listings, mailbox, outbox | một rao đang mở trên một UID, trạng thái OPEN/SOLD/CANCELLED/EXPIRED, giá, chủ. Hộp nhận và sự kiện có ID duy nhất |
| parties, guilds, membership | vai trò, leader, vùng, revision. Kiểm tra số chỗ dưới khóa, một PT/nhân vật |

Ví dụ DDL PostgreSQL tối thiểu cho lớp chống trùng. Đây là đoạn mẫu để đưa vào migration, chưa phải migration trọn bộ. [S7][S8]

```sql
CREATE TABLE command_receipts (
  server_id bigint NOT NULL,
  actor_id bigint NOT NULL,
  request_id uuid NOT NULL,
  payload_fingerprint text NOT NULL,
  result jsonb,
  PRIMARY KEY (server_id, actor_id, request_id)
);
CREATE TABLE reward_grants (
  server_id bigint NOT NULL,
  event_id text NOT NULL,
  recipient_id bigint NOT NULL,
  reward_slot text NOT NULL,
  amount bigint NOT NULL CHECK (amount >= 0),
  PRIMARY KEY (server_id, event_id, recipient_id, reward_slot)
);
```

### 11.3 Giao thức

Client chỉ gửi ý định. Ví dụ thử rèn, request_id giữ nguyên khi gửi lại. actor_id lấy từ phiên ở máy chủ, không tin ID đính kèm từ người chơi.

```json
{"v":1,"op":"Enhance","request_id":"b57be8dd-0617-46e0-9088-e7aeae21ac66","expected_revision":"41","item_uid":"89012","target":7}
```

```json
{"ok":true,"op":"Enhance","request_id":"b57be8dd-0617-46e0-9088-e7aeae21ac66","revision":"42","outcome":"failed","level":6,"failures":1,"pity_cap":4,"stones_delta":-1,"coins_delta":-35}
```

Phân biệt lệnh hợp lệ nhưng rèn trượt với lệnh bị từ chối. STALE_REVISION trả snapshot mới, INSUFFICIENT_FUNDS, ITEM_LOCKED, CAP_REACHED, GATE_MISSING, OUT_OF_RANGE, INVALID_STATE không trừ tài sản. REQUEST_REUSED khi cùng ID khác nội dung. SERVER_BUSY cho thử lại cùng ID sau thời gian chờ. Không cho client gửi số xu, tỷ lệ, kết quả xúc xắc, số EXP hoặc quyền admin.

| Ý định | Kiểm tra chính | Kết quả bền vững |
|---|---|---|
| MoveInput, Cast | seq, quyền điều khiển, tốc độ, MP, hồi chiêu, va chạm, tầm | ảnh trạng thái, damage do server chốt |
| KillResolved nội bộ | ID lần sinh, trạng thái chết, đóng góp, nhóm, cấu hình | EXP, xu, đồ, truyện, thống kê đúng một lần |
| ClaimOffline, UsePill | lease, mốc đã nhận, hạn mức, số lượng | khoảng đã chốt, buff, dư và biên nhận |
| BeginTrial, FinishTrial nội bộ | điều kiện, giữ chỗ, kết quả vùng | trạng thái kiếp, điều kiện đã tiêu, cảnh giới |
| Craft, Enhance, TransferForge | chủ, phẩm, số dư, trạng thái, hạn mức | thay đổi kho và ví nguyên tử |
| JoinParty, LeaveParty | cùng server, số chỗ, trạng thái trận | revision đội mới, không sửa snapshot đã chốt |
| ListItem, BuyListing, CancelListing | quyền sở hữu, chưa khóa, số dư, chưa hết hạn | đổi chủ hoặc trả món, phí và nhật ký |

**Mẫu giao dịch**: bắt đầu → INSERT receipt ON CONFLICT DO NOTHING RETURNING → nếu đã có, đọc và so dấu vân tay rồi trả biên nhận cũ trước khi so revision → nếu mới, khóa tài nguyên theo thứ tự toàn cục listing, character, wallet, item, stack và tăng dần ID trong mỗi nhóm → kiểm điều kiện → ghi grants với khóa nghiệp vụ → chỉ cấp khi insert thành công → ghi ví/kho, revision, outbox, kết quả → COMMIT → gửi phản hồi. Không commit receipt chưa có kết quả. Lỗi nội bộ thì rollback, thử lại hữu hạn cùng khóa. Với lệnh từ chối nghiệp vụ, trả kết quả xác định. Không tạo hai phần thưởng khi hai request_id khác nhau trỏ cùng kill_id. Chung một roll boss dùng recipient_id hệ thống dành riêng trước khi gán người thắng.

**Chợ**: rao thì giữ món ở trạng thái ESCROW. Mua kiểm người mua khác chủ, giá do DB lưu, số dư đủ và listing OPEN. Thuế tính nguyên `(price*6+99) div 100`. Khóa ví hai bên theo ID, đổi chủ, chuyển xu, hủy thuế, chuyển SOLD cùng giao dịch. Hai người bấm mua đồng thời chỉ một người thành công. Hủy/hết hạn cùng khóa listing. Nếu mất phản hồi sau commit, trả biên nhận cũ, không thu lần hai.

**Tần suất ghi**: không UPDATE vị trí mỗi frame. Mỗi vùng có một chủ sở hữu phiên, lưu checkpoint vị trí theo chu kỳ thử 10 giây và khi đổi vùng. Ghi sự kiện kinh tế bền vững trước khi thông báo. Có thể gom kill trong 100–250 ms giữ nguyên thứ tự sự kiện, ID và mốc tăng cấp, không gộp xuyên ranh giới buff. Không gọi HTTP đồng bộ trên luồng physics. Khi dịch vụ gián đoạn, giới hạn hàng chờ, ngừng cấp mới và báo đang đồng bộ, không cho chi số dư chưa xác nhận.

**Bản lưu**: mặc định tạo nhân vật online mới. Thử nhập bản cũ chỉ trong máy chủ sandbox sau khi sao lưu. Ánh xạ 2–4 theo hàm restore cũ, giữ 1 và 5–54. Realm vượt phạm vi V1 chuyển khu lưu trữ, không hạ nhân vật. XP thử chuyển theo tỷ lệ floor(old_xp × new_need / old_need) khi old_need>0, kiểm cap và nhiệm vụ trước khi áp. Dữ liệu nghi vấn đưa vào báo cáo, không tự sửa. Ghi mapping UID một lần. Rollback cấu hình bằng version trước, khóa chợ, dừng phát đồ sai, đối soát ledger. Không khôi phục cả DB đè giao dịch hợp lệ sau snapshot.

## 12. Kiểm thử và số liệu cần thu

| ID | Đầu vào | Kết quả bắt buộc |
|---|---|---|
| T01 | L1, L10, L50, L99, L100 | need 100, 22.387, 2.949.177, 146.846.622, sentinel 0 |
| T02 | L10 có 40.000 EXP, chưa lên realm 6 | giữ 33.580, dư 6.420, thưởng công pháp bị chặn ở 447 nếu chưa dùng quỹ. Thắng kiếp còn 11.193 ở L11 |
| T03 | L99 đủ lên 100 kèm dư lớn | dừng, XP và carry về 0, không cấp hai điểm khi kết nối lại |
| T04 | d = −15, −14, −2, 0, 1, 5, 6, 15, 16 | 0, 10, 100, 100, 110, 120, 100, 20, 5% |
| T05 | PT5, 1 ngoài vùng, 1 không đóng góp 61 giây, 1 hồi máu thật | còn 3 nếu hai người khác hợp lệ, tổng 180%, không tính người ngoài vào gap |
| T06 | Đồng đội chết 10 và 10,01 giây, cùng đủ đóng góp | trường hợp đầu được tính, sau bị loại |
| T07 | ×1,5 còn 20 phút, dùng ×3 trong 30 phút rồi mất mạng | online đủ 30 phút mới hết ×3, ×1,5 còn 20 phút. Cộng buff 650% chỉ nhận 400% |
| T08 | 03:00–07:00 rời game | tách hai đoạn 2 giờ hai day_key. Gửi lại yêu cầu không cộng lần nữa |
| T09 | 3:59:59 → 4:00:00 giờ săn | chuyển 100% → 80% EXP, 85% đồ. 24 giờ tương đương 12 giờ EXP |
| T10 | L50, 8 giờ offline cơ bản, không carry | 433.702 EXP, carry 500.000, không rơi trang bị |
| T11 | rèn +14 có 14 lần trượt, đủ phí | bước tới chắc +15, trừ 1 đá, 75 xu. Lệnh lặp trả cùng kết quả |
| T12 | 2 ppm, rút 0,1,2 theo thang triệu | thắng, thắng, trượt. 0 ppm luôn trượt. 1 triệu luôn thắng |
| T13 | 50 người đánh boss, đổi kênh và gửi lại kill | một bộ roll, tối đa 50 phần cá nhân nếu đủ điều kiện |
| T14 | hai yêu cầu mua cùng UID giá 1.000 | chỉ một giao dịch, người bán +940, thuế 60, một chủ sở hữu |
| T15 | túi đầy, chết, chuyển vùng, crash sau COMMIT | không mất đồ, không nhân đôi, hộp nhận có đúng UID |
| T16 | khóa thành phần A Đào, tự bán, rèn, mua bù | luôn còn đủ thành phần truyện đã giữ, không tự tiêu xu tự do |
| T17 | nhân vật cũ qua 3.1, ID 14, save trước đổi bảng | tải offline như cũ, không bị yêu cầu vượt lại, không ghi vào online |
| T18 | solo không có người thật từ 1.0 đến 6.7 | vượt 3.8 và 4.7 bằng đường truyện. Không cần PvP hoặc bang thật |
| T19 | L20 thử lên 21 khi release_cap=20 | giữ tài nguyên, không mở kiếp. Đổi cap 30 vẫn cần điều kiện 3.9 |
| T20 | server chậm, 100 ms trễ, mất gói 2%, đăng nhập lại | không nhân thưởng hoặc điều khiển hai phiên, đồng bộ lại được trạng thái |

**Cách đo**: mỗi nhóm thử ghi số người, thời lượng, phiên bản và cỡ mẫu. Đo 10 người mới không chỉ dẫn. Sau 10 phút ít nhất 8 người nói được cần làm gì, đi đâu. Nếu chưa đạt, sửa F3. So thời gian tới trận đầu, Trúc Cơ, chọn đạo, trận đội đầu, thời gian bị chặn dù đủ nguyên liệu và số lần mở menu. Tách giờ thực và giờ săn.

Hai đạo × ba bài (đơn, 5 quái, boss giáp) × 30 lần = 180 trận/vòng, cùng cấp, phẩm, đầu tư và seed. Ghi sát thương hữu hiệu/giây, mỗi MP, TTK, tỷ lệ thắng, thuốc, thời gian bị khống chế. Nếu một đạo nhanh hơn 15% ở cả ba và ít chết hơn, kiểm tra tương tác trước khi giảm toàn bộ. Tách người dùng auto và chơi tay.

Theo dõi theo ngày và dải 10 cấp: EXP/giờ theo nguồn, p50/p90, top 10%, thời gian ở cấp, tỷ lệ bỏ ở bước truyện, ngày quay lại D1/D7/D30, tỷ lệ vào đội, số quái/giờ, số đan phát/dùng, số đá trước khi rèn thành, đồ theo phẩm mỗi 1.000 giờ người chơi, số dư và dòng tiền, giá bán thật, chờ ghép đội, tỷ lệ crash và thời gian tick. D1 là tỷ lệ tài khoản mới ngày D có phiên chơi vào D+1, D7 và D30 tương tự. Không kết luận khi chưa đủ ngày quan sát.

Quy tắc can thiệp THỬ: lệch mốc >20% trong hai nhóm liên tiếp thì tìm nguồn đóng góp lớn nhất, chỉ sửa một nhóm hệ số 5–10% mỗi vòng. PT5 dưới ×1,5 kiểm tra mật độ trước tăng thưởng. Nguồn đồ tăng đột biến kiểm trùng ID và số instance trước giảm tỷ lệ. Chênh ví hoặc trùng UID chỉ cần một trường hợp đã xác nhận là tạm dừng chức năng liên quan. Phiên thử 30 ngày không chứng minh được nhịp 270 ngày.

## 13. Thứ tự AI phải thực hiện

| Gói | Phạm vi | Điều kiện chuyển tiếp |
|---|---|---|
| P0 | Kiểm tra mã đúng phiên bản, bản lưu thử, thiết bị đo, các nơi cộng EXP/tiền. Ghi đường cơ sở trước sửa | Tải được save thử offline, có test cho lỗi trùng thưởng và mốc thời gian |
| P1 | Sinh CSV, profile mới, engine luật thuần, cờ release_cap 20, nhiệm vụ 1.0–3.9 và F3 | T01–T04, T07–T12, T16, T19 ở mức test thuần. Không phụ thuộc mạng |
| P2 | Server headless, phiên, lưu bền vững, lệnh, ledger, túi, shop, rèn, hồi phục | T11, T14 ở test giao dịch, T15, T17. Chưa bật chợ thật |
| P3 | PT 2–5, đồng môn máy, Huyết Ma, chia thưởng, chống trùng, tối ưu vùng | T05–T06, T13, T20, 180 trận và thử tải. Ra bản thử kín cấp 20 |
| P4 | Nâng từng trần 30/40/50, động phủ, thú, bảng đồ và thử thách tuần | T18, có đường chơi đơn, đủ nguồn vật liệu và đo 7 ngày trước tăng trần |
| P5 | Chợ, xu tự do, bang hội, Thiên Kiêu Đài chuẩn hóa | đối soát ví, đua mua/hủy, mô phỏng nhiều tài khoản, tắt được riêng từng tính năng |
| P6 | Nội dung mới 51–100, mở theo dải 10 cấp | có bản đồ, truyện, kiếp, đường đồ, cân kinh tế và kiểm thử mỗi dải |

**Không làm ở P0–P3**: đấu giá thời gian thực, kết hôn, sinh sản thú, bộ sưu tập cộng lực chiến, ngọc nhiều lớp, máy chủ liên vùng, 54 cảnh giới đồng loạt. Chỉ thêm hệ thống khi người chơi có một quyết định mới và có thể nêu rõ tính năng cũ nào sẽ được gộp.

### Cách chạy kiểm tra sau khi triển khai

- Trích khối JavaScript ở phụ lục A thành `balance.mjs` trong thư mục thử, dùng `node balance.mjs`. So 100 dòng đầu với phụ lục B, dòng cuối kiểm kỳ vọng rèn. Mã chạy không cần mạng.
- Dùng đường dẫn Godot thật của dự án thay GODOT_EXE. Sau khi tạo script kiểm thử kế thừa SceneTree, chạy `GODOT_EXE --headless --path . --script res://tests/online/run.gd`. Đây là đường dẫn dự kiến, không phải file đã tồn tại. Phải kiểm cả exit code và log lỗi script. Thử đầu vào và đồ họa bằng bản cửa sổ riêng.
- Dùng cơ sở dữ liệu thử cô lập. Chạy đồng thời hai phiên mua, ngắt giữa lúc commit và gửi phản hồi, khởi động lại, đối chiếu grants, ledger, items và mailbox. Không dùng tài khoản hoặc bản lưu người chơi thật.
- Bàn giao mỗi gói gồm diff, cấu hình trước/sau, dữ liệu test, lỗi tồn, kết quả chạy thật và phương án rollback. Khi chưa đạt điều kiện, giữ cờ tính năng tắt và nêu đúng điểm còn thiếu.

## Phụ lục A — Bộ sinh tham chiếu chạy độc lập

JavaScript chuẩn có BigInt. Lũy thừa 2,35 = 47/20 được tính qua so sánh số nguyên để chốt cách làm tròn. Hàm award nhận base theo micro-EXP, các hệ số theo % nguyên, n là số người hợp lệ, carry thuộc từng người. Hàm forge chỉ tính kỳ vọng, không thay cho xử lý giao dịch rèn.

```javascript
"use strict";
const K10=[10,12,15,20,30,45,70,110,180,300];
const anchors=[[1,0],[10,25],[20,90],[30,315],[40,1050],[50,2520],
 [60,6300],[70,12600],[80,22050],[90,36750],[100,56700]];
function check(ok){if(!ok) throw Error("balance invariant");}
function need(l){
 check(Number.isInteger(l)&&l>=1&&l<=99);
 const p=BigInt(10*K10[Math.floor((l-1)/10)])**20n*BigInt(l)**47n;
 let lo=0n,hi=1n;
 while(hi**20n<=p) hi*=2n;
 while(hi-lo>1n){
   const m=(hi+lo)/2n;
   if(m**20n<=p)lo=m;else hi=m;
 }
 return ((2n*lo+1n)**20n<=p*2n**20n)?hi:lo;
}
function mobMicro(l){
 const i=anchors.findIndex(([x])=>x>l);
 const [a,t]=anchors[i-1], [b,u]=anchors[i];
 const [f,g]=l<20?[3n,5n]:[63n,136n];
 const p=need(l)*1000000n*f*BigInt(b-a),q=10n*g*BigInt(u-t);
 return (2n*p+q)/(2n*q);
}
function award(base,delta,party,n,gap,bonus,fatigue,carry=0n){
 check(n>=1&&n<=5&&base>=0n&&carry>=0n&&carry<1000000n);
 let v=base;
 for(const x of [delta,party,gap,Math.min(400,bonus),fatigue]){
   check(Number.isInteger(x)&&x>=0);v*=BigInt(x);
 }
 const micro=v/(BigInt(n)*100n**5n)+carry;
 return [micro/1000000n,micro%1000000n];
}
function forge(){
 const rates=[100,100,100,90,80,70,60,50,40,30,22,15,10,7,5];
 const caps=[1,1,1,2,3,3,4,5,6,8,10,12,14,15,15];
 let e=0;
 rates.forEach((p,k)=>{for(let j=0;j<caps[k];j++)e+=(1-p/100)**j});
 return [e.toFixed(4),caps.reduce((a,b)=>a+b,0)];
}
check(award(1000000000n,110,250,5,100,265,100).join()==="1457,500000");
check(award(1000000000n,110,250,5,100,265,100,500000n).join()==="1458,0");
check(award(1000000000n,100,100,1,100,650,100)[0]===4000n);
check(award(1000000000n,0,100,1,100,100,100)[0]===0n);
check([4,4,4,4,8].reduce((s,h,i)=>s+h*[100,80,55,35,15][i],0)===1200);
let sum=0n; const rows=[];
for(let l=1;l<100;l++){
 const x=need(l);
 check((l===1||x>need(l-1))&&mobMicro(l)>0n);
 rows.push([l,x,sum,mobMicro(l)].join(","));sum+=x;
}
rows.push([100,0,sum,0].join(","));
check(sum===2335423568n && rows.length===100);
check(need(50)===2949177n && mobMicro(50)===361418750n);
check(mobMicro(50)*1200n===433702500000n);
check(forge().join()==="53.6232,100");
console.log(rows.join("\n"));
console.log("forge",...forge());
```

Kết quả cuối mong đợi: `forge 53.6232 100`. Tổng EXP đến cấp 100: `2335423568`.

## Phụ lục B — Bảng cấp CSV dùng khi build

Cột thứ ba là tổng tối thiểu để **bắt đầu** cấp L. Cột cuối là giá trị cơ bản mỗi quái ngang cấp cho người nhận ở L, đơn vị micro-EXP, chưa nhân hệ số hướng dẫn hay PT. Cấp 100 vẫn được rơi đồ và nhận xu, không nhận EXP cấp. Các dấu phẩy chỉ dùng phân cách cột.

```csv
level,need_xp,total_at_entry,mob_micro
1,100,0,2160000
2,510,100,11016000
3,1322,610,28555200
4,2599,1932,56138400
5,4391,4531,94845600
6,6740,8922,145584000
7,9682,15662,209131200
8,13251,25344,286221600
9,17477,38595,377503200
10,22387,56072,206649231
11,33609,78459,310236923
12,41234,112068,380621538
13,49768,153302,459396923
14,59236,203070,546793846
15,69662,262306,643033846
16,81071,331968,748347692
17,93484,413039,862929231
18,106923,506523,986981538
19,121409,613446,1120698462
20,136963,734855,281982647
21,192002,871818,395298235
22,214183,1063820,440965000
23,237767,1278003,489520294
24,262777,1515770,541011471
25,289235,1778547,595483824
26,317160,2067782,652976471
27,346574,2384942,713534706
28,377496,2731516,777197647
29,409946,3109012,844006471
30,443942,3518958,279795378
31,639337,3962900,402943487
32,688862,4602237,434156723
33,740522,5291099,466715546
34,794338,6031621,500633193
35,850335,6825959,535925420
36,908533,7676294,572604832
37,968956,8584827,610686555
38,1031624,9553783,650183193
39,1096559,10585407,691108613
40,1163780,11681966,366737395
41,1849964,12845746,582971849
42,1957749,14695710,616937710
43,2069055,16653459,652013130
44,2183912,18722514,688207563
45,2302346,20906426,725529202
46,2424388,23208772,763987815
47,2550065,25633160,803591912
48,2679404,28183225,844350000
49,2812432,30862629,886270588
50,2949177,33675061,361418750
51,4634495,36624238,567952819
52,4850878,41258733,594470343
53,5072953,46109611,621685417
54,5300756,51182564,649602451
55,5534327,56483320,678226348
56,5773702,62017647,707561520
57,6018918,67791349,737612500
58,6270011,73810267,768383701
59,6527017,80080278,799879534
60,6789972,86607295,499262647
61,10980526,93397267,807391618
62,11408236,104377793,838840882
63,11845362,115786029,870982500
64,12291955,127631391,903820221
65,12748070,139923346,937358088
66,13213756,152671416,971599706
67,13689066,165885172,1006548971
68,14174051,179574238,1042209632
69,14668760,193748289,1078585294
70,15173244,208417049,743786471
71,24651866,223590293,1208424804
72,25475578,248242159,1248802843
73,26314881,273717737,1289945147
74,27169849,300032618,1331855343
75,28040558,327202467,1374537157
76,28927082,355243025,1417994216
77,29829494,384170107,1462230098
78,30747868,413999601,1507248431
79,31682274,444747469,1553052647
80,32632786,476429743,1028344097
81,54980958,509062529,1732593214
82,56589396,564043487,1783279286
83,58224534,620632883,1834806744
84,59886486,678857417,1887179181
85,61575363,738743903,1940400095
86,63291278,800319266,1994473046
87,65034342,863610544,2049401534
88,66804664,928644886,2105188992
89,68602354,995449550,2161838887
90,70427521,1064051904,1635313955
91,120467120,1134479425,2797224149
92,123601189,1254946545,2869996649
93,126781587,1378547734,2943844899
94,130008489,1505329321,3018772964
95,133282069,1635337810,3094784884
96,136602502,1768619879,3171884721
97,139969957,1905222381,3250076401
98,143384608,2045192338,3329363963
99,146846622,2188576946,3409751285
100,0,2335423568,0
```

## Phụ lục C — Nguồn tham khảo và giới hạn kiểm chứng

Tra cứu ngày 22/12/2026. Các nguồn dưới đây cung cấp cơ sở kỹ thuật hoặc phương pháp. Tỷ lệ EXP, giá, ngưỡng hoạt động, mốc chơi và cách phân bổ phần thưởng do tài liệu này chọn từ dữ liệu dự án và hai bản EXP. Chúng không phải số liệu công khai của một game thương mại.

| Mã | Tài liệu | Quyết định áp dụng |
|---|---|---|
| S1 | [Godot — General optimization tips](https://docs.godotengine.org/en/stable/tutorials/performance/general_optimization.html) | Đo bottleneck trước và sau từng thay đổi, tách CPU và GPU |
| S2 | [Godot — High-level multiplayer](https://docs.godotengine.org/en/stable/tutorials/networking/high_level_multiplayer.html) | Tách kênh truyền và chế độ tin cậy theo loại sự kiện |
| S3 | [Godot — Exporting for dedicated servers](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_dedicated_servers.html) | Máy chủ headless và bản export riêng, giảm tài nguyên hiển thị |
| S4 | [Glenn Fiedler — Snapshot Interpolation](https://new.gafferongames.com/post/snapshot_interpolation/) | Dùng bộ đệm ảnh trạng thái, đổi một phần độ trễ lấy chuyển động ổn định |
| S5 | [Godot — Optimizing 3D performance](https://docs.godotengine.org/en/stable/tutorials/performance/optimizing_3d_performance.html) | Thử gom mesh lặp theo cụm khi lớp 3D là điểm nghẽn |
| S6 | [Godot — JSON](https://docs.godotengine.org/en/stable/classes/class_json.html) | Giữ ID lớn dạng chuỗi để tránh mất chính xác khi chuyển đổi |
| S7 | [PostgreSQL — Explicit Locking](https://www.postgresql.org/docs/current/explicit-locking.html) | Khóa theo thứ tự nhất quán, giới hạn thời gian giao dịch |
| S8 | [PostgreSQL — INSERT và ON CONFLICT](https://www.postgresql.org/docs/current/sql-insert.html) | Dùng khóa duy nhất và xử lý xung đột cho biên nhận và phần thưởng |
| S9 | [Game Developer — Game Economy Design: Metagame, Monetization and Live Operations](https://www.gamedeveloper.com/design/book-excerpt-game-economy-design-metagame-monetization-and-live-operations) | Tách nguồn tạo và nơi tiêu hủy vật phẩm, theo dõi riêng dòng chuyển chủ ở mục 8 |

Các đường dẫn stable/current có thể đổi theo thời gian. Khi lập trình, chốt phiên bản tương thích Godot 4.7 đang dùng, ghi phiên bản PostgreSQL và Node thực tế vào hồ sơ build. Không tự nâng engine để chạy ví dụ trong tài liệu.

### Phạm vi xác minh khi soạn

Đã so hai nguồn EXP toàn văn, đọc lại báo cáo trước và đối chiếu các đường mã chính trong dự án. Đã chạy bộ sinh JavaScript trong môi trường V8, kiểm tra tổng EXP, thứ tự tăng cấp, số dòng, phần dư, trần buff, hiệu suất ngày, số học offline L50 và kỳ vọng rèn. Các ca T01–T20 là tiêu chí cho phiên bản triển khai tương lai. Chưa chạy các ca này trên game, chưa có máy chủ hoặc cơ sở dữ liệu được tạo từ tài liệu.

**Tiêu chí cuối**: sau một trận thua, người chơi biết vì sao thua, có một thay đổi có thể thử ngay và thấy đích dài hạn vẫn tiến gần. Nếu một hệ thống mới không giúp đạt điều này hoặc mở ra tương tác có giá trị với người khác, giữ nó ngoài bản phát hành.
