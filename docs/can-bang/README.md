# Thiên Nghịch · Bảng trang bị và phần thưởng

[Bảng tra 294 tổ hợp bậc × phẩm](trang-bi.csv) có 42 bậc dùng được, 7 phẩm, 10 mẫu gốc và biên của 14 loại dòng ngẫu nhiên. Khi mở bằng Excel, chọn mã UTF-8 và dấu phẩy nếu dữ liệu chưa tự tách cột. Lọc **Cảnh giới** và **Phẩm**, rồi tìm cặp cột của món muốn xem. Tất cả giá trị trong bảng đều tính lúc nhận, trước cường hóa và thức tỉnh.

## Đồ đang có và đồ mới

Đồ trong túi, trên người, trong kho, ở quầy mua lại, đang chờ nhận hoặc đã nằm trên mặt đất trước cập nhật vẫn dùng chỉ số cũ. Chuyển kho, tháo ra, mua lại và tải hồ sơ không tạo lại thuộc tính. Rương chưa mở sinh đồ khi mở. Hợp thành và rèn tạo ra một món mới. Hai bộ Vô Miện và Aurora giữ công thức riêng.

Đồ thường mới có mã riêng. Khi rơi, game lưu bậc nguồn, cấp, hệ, chỉ số và từng dòng tăng thêm ngay trên món. Ví dụ, hai Thanh Vân Kiếm cùng phẩm có thể thiên về xuyên giáp hoặc bạo kích. Phải đạt cả cấp ghi trên món lẫn cảnh giới tối thiểu để mặc. Các biến thể tên dùng chung biên của mẫu gốc cùng vị trí.

## Ví dụ với Lưu Vân Pháp Y bậc Độ Kiếp

Từ cấp 81 đến 90. Áo cũ Thần phẩm cấp 90 chưa cường hóa có dòng HP bằng 4 × 6,25 × 4,43 = 110,75. Áo mới cùng bậc và phẩm cho 1.740–2.127 HP, 242–295 Thủ và 34,80–42,54 HP hồi mỗi giây. Lực chiến thực nhận còn phụ thuộc món tháo ra và các hiệu ứng nhân vật.

| Phẩm | Màu | Hệ số | Thủ | HP | Số dòng | Biên mỗi dòng chuẩn |
|---|---|---:|---:|---:|---:|---:|
| Phàm | #f2f2f2 | 1,0000 | 97–118 | 696–851 | 0 | — |
| Linh | #4ade80 | 1,1619 | 112–137 | 809–988 | 1 | 0,38–0,76% |
| Huyền | #3b82f6 | 1,3601 | 131–161 | 947–1.157 | 2 | 0,59–1,13% |
| Địa | #a855f7 | 1,5969 | 154–189 | 1.111–1.358 | 3 | 0,86–1,57% |
| Thiên | #ff8731 | 1,8574 | 180–219 | 1.293–1.580 | 4 | 1,13–2,00% |
| Tiên | #fbbf24 | 2,1564 | 208–255 | 1.501–1.834 | 4 | 1,46–2,48% |
| Thần | #ef4444 | 2,5000 | 242–295 | 1.740–2.127 | 5 | 1,78–3,13% |

## Tăng trưởng theo cảnh giới

Các mốc tiêu biểu của Thần phẩm ở mức +0. ID 2–4 đã rút khỏi game. Phiên bản này mở đến bậc 45, cấp 999.

| Bậc | Cảnh giới | Cấp | Công Thanh Vân Kiếm | HP phụ của pháp y |
|---:|---|---:|---:|---:|
| 1 | Phàm Nhân | 1 | 11–14 | 58–71 |
| 5 | Luyện Khí | 1–10 | 16–19 | 81–99 |
| 6 | Trúc Cơ | 11–20 | 56–69 | 288–352 |
| 7 | Kim Đan | 21–30 | 96–118 | 496–606 |
| 8 | Nguyên Anh | 31–40 | 137–167 | 703–859 |
| 9 | Hóa Thần | 41–50 | 177–216 | 910–1.113 |
| 10 | Luyện Hư | 51–60 | 217–266 | 1.118–1.366 |
| 11 | Hợp Thể | 61–70 | 258–315 | 1.325–1.620 |
| 12 | Đại Thừa | 71–80 | 298–364 | 1.533–1.873 |
| 13 | Độ Kiếp | 81–90 | 338–413 | 1.740–2.127 |
| 14 | Nhân Tiên | 91–100 | 379–463 | 1.947–2.380 |
| 15 | Địa Tiên | 101–120 | 419–512 | 2.155–2.633 |
| 25 | Bán Thần | 301–329 | 1.200–1.467 | 6.172–7.544 |
| 36 | Bán Thánh | 620–657 | 2.434–2.975 | 12.516–15.297 |
| 45 | Hỗn Nguyên Vô Cực Kim Tiên | 962–999 | 3.749–4.582 | 19.281–23.566 |

## Công thức dùng chung

- Gọi bậc là R và cấp đầu bậc là L. Ngân sách B bằng 36 với Phàm Nhân. Từ Luyện Khí, B = 50 + 12 × (L − 1) + 8 × (R − 5). Nhân B với căn bậc hai của hệ số phẩm trong [bảng phẩm](../../data/rarity.json) để có S.
- Chỉ số chính bằng cơ số trong Đồ Giám × S / 50. Tốc độ dùng căn bậc hai của S / 50. Từng chỉ số chính và phụ được rút độc lập trong khoảng 90–110%, làm tròn về số nguyên, riêng Tốc giữ hai số lẻ. Nâng cấp trong bậc tăng chỉ số chính 1,2% mỗi cấp so với mức rút ban đầu.
- Hồi HP mỗi giây bằng 2% HP phụ ban đầu của từng món nhân vật. Hồi MP mỗi giây bằng 1,2% MP phụ. Cường hóa không nhân thêm hai khoản hồi này. Đồ linh thú dùng HP thú phụ.
- Một hệ ngẫu nhiên trong Kim, Mộc, Thủy, Hỏa, Thổ. Sáu ô nhân vật tăng kháng hệ tương ứng bằng 7 điểm phần trăm × phẩm. Bảng ghi mức đóng góp trước giới hạn tổng. Kháng Quang và Lôi vẫn theo luật ô trang bị hiện hành.
- Mỗi dòng chỉ xuất hiện một lần trên cùng món. Dòng đầu có 70% cơ hội lấy từ nhóm ưu tiên của ô. Biên phần trăm tăng 1% tương đối mỗi bậc từ Luyện Khí, tối đa 40%. Làm tròn theo đơn vị 0,01 điểm phần trăm trước và sau khi áp dụng hệ số từng dòng.
- Bạo kích, xuyên giáp, chính xác, kháng bạo, kháng khống chế và tốc độ tu luyện dùng hệ số 1. Sát thương bạo kích ×2, máu và linh lực ×1,5, uy lực ngũ hành ×1,25, giảm hồi chiêu ×0,7, giảm sát thương ×0,65, né tránh ×0,6, hút máu ×0,45. Ví dụ, trang bị Thần phẩm Độ Kiếp có thể rút 3,56–6,26% sát thương bạo kích hoặc 0,80–1,41% hút máu.

| Ô | Chỉ số phụ | Tỉ lệ S | Dòng ưu tiên |
|---|---|---:|---|
| Kiếm, thương | MP | 20% | Bạo kích, xuyên giáp, sát thương bạo kích |
| Quan | MP | 18% | Linh lực %, kháng bạo |
| Pháp y | HP | 72% | Máu %, giảm sát thương |
| Khố | HP | 12% | Máu %, kháng khống chế |
| Ngoa | HP | 32% | Né tránh, giảm hồi chiêu |
| Bội | MP | 28% | Bạo kích, uy lực ngũ hành, hút máu |
| Hoàn thú | HP thú | 36% | Chính xác, sát thương bạo kích |
| Giáp thú | HP thú | 24% | Giảm sát thương, máu % |
| Phù thú | HP thú | 58% | Kháng khống chế, tốc độ tu luyện |

## Vàng, xu và phần thưởng

Hàng bán và mua lại dùng một ví Vàng khóa hoặc Vàng nạp do người chơi chọn. Thiếu tiền thì giao dịch dừng. Chỉ chi Vàng nạp mới tính tích lũy nạp. Vàng cũ giữ ở ví nạp. Một ngày giao dịch bằng 60 phút chơi, thưởng 10 Vàng khóa và có thưởng theo mốc cấp, nhiệm vụ và cảnh giới. Có thể bấm Ngọc ở Vân Các và xác nhận để đổi 20 Ngọc lấy 10 Vàng khóa. Xu trả chi phí như chữa trị, mở rộng, rèn, sửa đồ. Đổi nguyên liệu theo công thức, gửi và rút linh thạch vẫn là nghiệp vụ riêng. Không có kết nối thanh toán tiền thật.

Boss thường cấp EXP theo hệ số 5 của quái, có điều chỉnh bởi chênh cấp, giới hạn EXP và mệt mỏi. Xu hạ quái được cộng trực tiếp, hoàn tất trận nhận thêm 70 Xu và 3 Quặng Sao. Phần rơi mặc định có đan, vật liệu, một lượt thưởng rương và món phẩm 4–6. Phần tùy chỉnh vẫn theo Đồ Giám. Bảo đảm từ Thiên phẩm ở lần thứ tám nếu bảy lượt rương trước chưa có món đạt ngưỡng. Kiếp Chủ giữ lần đầu Vô Miện và giới hạn hai món về sau. Hồi Xuân Đan của Kiếp Chủ cộng thẳng vào túi.

| Mã khu | 1 | 2 | 6 | 7 | 8 | 14 |
|---|---:|---:|---:|---:|---:|---:|
| Thời gian hồi boss | 3 phút | 4 phút | 5 phút | 6 phút | 7 phút | 10 phút |

Thời gian tính từ khi kết thúc toàn bộ trận, kể cả các dạng và mạng phụ. Chuyển bản đồ hoặc đóng game vẫn giữ mốc giờ. Nhiệm vụ bắt buộc và sân thử có ngoại lệ để tránh chặn tiến trình.

## Phó bản và độ kiếp

| Độ khó | Mở từ | HP quái | Sát thương | Kim Tiền Trận | EXP cơ bản khi đủ điểm | Quái mỗi đợt EXP |
|---|---|---:|---:|---:|---:|---:|
| Thường | Luyện Khí | ×1 | ×1 | 300 Xu | 12% | 10, có 2 tinh anh |
| Khó | Nguyên Anh | ×1,25 | ×1,12 | 450 Xu | 15% | 12, có 2 tinh anh |
| Ác mộng | Hợp Thể | ×1,55 | ×1,24 | 600 Xu | 18% | 14, có 3 tinh anh |
| Địa ngục | Nhân Tiên | ×1,90 | ×1,40 | 900 Xu | 24% | 16, có 3 tinh anh |

Điều kiện cấp và số lượt của từng phó bản vẫn áp dụng. Kim Tiền Trận có Tiền Tinh và Kim Tiền Vương chạy. Linh Cảnh có 12 đợt tiếp viện, thưởng theo điểm. Linh Thạch Động mở rương, Luyện Khí Phường phá giáp Thợ Rèn, Tàng Kinh Các giải ấn, Dược Viên bảo vệ luống và Thú Cốc săn tinh anh. Mỗi nơi dùng một vùng địa hình và điểm xuất phát riêng trên các bản đồ hiện có. Mở quét từng độ khó riêng, dùng chung số lượt trong ngày của phó bản đó.

Từ Luyện Khí đến bậc 45 có 40 lần độ kiếp. Mốc đòn đầu là 7,45 giây. Khoảng nghỉ giảm từ 1,16 xuống 0,848 giây. Mỗi lượt có cảnh báo đợt kế, thời gian còn lại và phần máu dự kiến mất. Trọng lôi và đợt cuối mạnh hơn trong cùng tổng sát thương. Vượt lần đầu nhận một món theo cảnh giới đích. Mốc phẩm 3, 4, 5, 6, 7 bắt đầu lần lượt ở bậc 6, 9, 13, 25, 36. Đầy túi thì món được đưa vào danh sách chờ.

## Quà trưởng thành

Mở **Phúc lợi → Quà trưởng thành**. Nhân vật cũ có thể nhận bù. Mỗi mốc có một mã riêng trong sổ nhận quà. Quà này cộng thêm vào phần thưởng lần đầu vượt kiếp. Các vật phẩm Vân Các đã sở hữu được đổi thành 5 Vàng khóa mỗi món. Tự chọn trước khi nhận trứng, công pháp hay thần khí. Nếu Thú Viên đầy, quà trứng vẫn còn.

| Cấp | Quà |
|---|---|
| 10 | Ấp một trong ba trứng Mật Nhĩ, Lam Tuyết, Đào Yêu |
| 20 | Thanh Vân Tông gồm áo, quần và quan Băng lam |
| 30 | Hồng Liên Hồ |
| 40 | Khung chân dung và ô ấn hộ mệnh. Đổi miễn phí giữa Công +5%, HP +7% và Thủ +7% |
| 50 | Cửu Dương Kiếm Điển, Thái Âm Chân Giải hoặc Bát Hoang Thể Quyết |
| 60 | Kiếm Quang Tử Điện, 30 Quặng Sao, 25 đá cường hóa |
| 70 | Bộ Lưu kim, Kiếm Quang Băng Lam và danh hiệu Thiên Vũ |

| Cảnh giới | Linh thạch | Hồi Xuân Đan | Đá cường hóa | Đặc quyền |
|---|---:|---:|---:|---|
| Trúc Cơ | 1.000 | 5 | 10 | Thanh Phong Phi Kiếm, giữ điều kiện bay theo truyện |
| Kim Đan | 3.000 | 8 | 20 | Pháp khí bản mệnh theo đường tu |
| Nguyên Anh | 8.000 | 12 | 35 | Hộ thể cứu mạng với 30% HP, hồi sau 5 giây ngoài chiến đấu |
| Hóa Thần | 20.000 | 16 | 55 | Hào quang Pháp Tướng Thiên Địa |
| Luyện Hư | 45.000 | 20 | 80 | Động phủ sinh 1 linh thạch mỗi phút ngoại tuyến, tối đa 480 mỗi lần |
| Hợp Thể | 100.000 | 25 | 110 | Linh thú tăng 12% sức đánh khi cùng chiến đấu |
| Đại Thừa | 220.000 | 30 | 150 | Đòn đầu trận làm choáng quái thường trên màn hình 1,5 giây |
| Độ Kiếp | 500.000 | 40 | 200 | Danh hiệu Lôi Đế và một trong ba món Định Hồn Châu, Chu Thiên Tinh Bàn, Hỗn Độn Chung |

Sau mỗi lần thất bại, sát thương sét ở lần thử tiếp theo giảm thêm 5 điểm phần trăm, tối đa 25%. Xóa hỗ trợ khi vượt kiếp. Số lượng tài nguyên đang theo bảng đề xuất, chưa đo theo ngày chơi.

Trên đầu nhân vật, danh hiệu nằm trên cùng, cảnh giới và giai đoạn nằm giữa, tên và cấp nằm dưới. Luyện Khí hiển thị Sơ kỳ ở tầng 1–3, Trung kỳ ở 4–6, Hậu kỳ ở 7–9 và Viên mãn ở 10–13. Phàm Nhân chưa chia giai đoạn. Từ Trúc Cơ dùng giai đoạn thực tế. Viền cấp đổi mỗi 10 cấp và giữ kiểu cấp 150 về sau. Viền cảnh giới bắt đầu có lửa từ Độ Kiếp và giữ kiểu Chân Tiên ở các bậc cao hơn.

### Đường nhận quà và thần khí

**Đường thăng cấp** gồm bảy mốc, **Đường tu tiên** gồm tám mốc. Nhân vật tiến đến mốc đã đạt gần nhất. Bấm hình quà bên dưới hoặc thẻ giới thiệu quà kế tiếp để xem chi tiết. Có thể nhận lại các mốc đã đạt mà chưa lĩnh. Phúc lợi còn có điểm danh và vấn đáp. Phó bản và Trấn Yêu Tháp ở Hoạt động.

| Thần khí | Thuộc tính ban đầu khi trang bị | Năng lực cơ bản | Hồi |
|---|---|---|---|
| Định Hồn Châu | Kháng khống chế +0,5% | Giải choáng, miễn khống chế 3 giây | 60 giây |
| Chu Thiên Tinh Bàn | Uy lực ngũ hành +0,5% | 8 đợt sao rơi trong 6 giây, tổng 800% Công trước giảm trừ | 90 giây |
| Hỗn Độn Chung | Kháng bạo +0,5% | Miễn sát thương 3 giây, hồi 25% HP | 120 giây |

Mỗi bậc tinh luyện tăng thêm 0,1 điểm phần trăm cho thuộc tính. Lúc nhận quà, nếu đã trang bị pháp bảo khác, game giữ nguyên lựa chọn đó. Có thể đổi pháp bảo trong Bách Bảo Các.

## Tạo lại bảng

Chạy Godot từ gốc dự án với `--headless --path . --script hero/check_gear_rolls.gd -- test offline table`. Kiểm tra kết quả 2.940 trường hợp và chép `trang-bi.csv` từ thư mục TEMP vào đây sau khi chỉnh [công thức](../../gear/item_rolls.gd) hoặc dữ liệu Đồ Giám. Mỗi dòng tra cứu có các cột cho đủ mười mẫu gốc.
