# Đối chiếu Thiên Nghịch với bản thiết kế tu tiên v2.0

[Nguyên liệu, đồ rơi, luyện đan, luyện khí và kinh tế offline](nguyen_lieu_offline.md)

## Cách chơi

Bấm **Hoạt động** trên HUD. Mỗi thẻ mở một trang riêng. Dùng **Quay lại** để về danh sách.

- **Mỗi ngày** gồm Điểm danh, Nhiệm vụ và Vấn đáp. Trang Nhiệm vụ tách việc đang theo dõi, Sư môn, Truy nã và Săn boss tuần.
- **Thử luyện** gồm Phó bản ngày, Linh Cảnh EXP và Săn boss tuần.
- **Cơ duyên** gồm Nhân duyên, Kỳ ngộ và Ủy thác Nguyên Anh.

Mỗi nhân vật có lịch riêng. Quà cộng trực tiếp khi nhận hoặc hoàn thành. Xem tên vật phẩm tại **Enter → Hệ thống**. Quà còn trong thư từ bản lưu trước vẫn nhận được tại **Esc → Thư → Nhận tất cả**.

| Cấp | Mục | Điều kiện và quyền lợi |
|---|---|---|
| 10 | Điểm danh | Mỗi lần nhận 1 Linh Thạch. Mốc 7, 14, 21, 30 thêm 3 Đá cường hóa và 2 Tụ Khí Đan. Ngày 30 thêm 10 Tinh Phách Thú. Nghỉ không mất tiến độ. Sau 30 lần bắt đầu vòng mới. |
| 15 | Sư môn | Mỗi 3 quái dã ngoại hoàn thành 1 vòng Sư môn. Vòng 10 có rương. |
| 15 | Kỳ ngộ | Gặp lão tu sĩ sau 4–25 lần hạ quái trong ngày. Chọn thuốc và hạt hoặc đan trước khi sang ngày mới. |
| 20 | Truy nã | Tối đa 5 tinh anh dã ngoại tính vào truy nã. |
| 20 | Vấn đáp | Gồm 15 câu, có thể làm tiếp trong ngày. Hoàn thành nhận 10 Xu và 1 Linh Thạch, mỗi câu đúng thêm 5 Xu, mỗi 5 câu đúng thêm 1 Linh Thạch. |
| 20 | Nhân duyên | Tặng quà cho từng người một lần mỗi ngày. Ba ngày tặng quà mở nhiệm vụ riêng. |
| 30 | Săn boss tuần | Ba lần hạ boss khu vực đầu tiên trong tuần có thêm thưởng. Hai dạng rùa tính chung một trận. |
| Nguyên Anh | Ủy thác Nguyên Anh | Phái Nguyên Anh đi ủy thác một lần mỗi ngày. Sau một giờ thực, tự nhận 2 Quặng Sao và 4 Linh Thảo. Nếu đang ngoại tuyến, quà cộng khi vào lại. |

Ngày mới bắt đầu lúc 05:00 giờ Việt Nam, tuần mới bắt đầu vào thứ Hai cùng giờ. Dùng lịch của `hero/season.gd` và cách chia tuần của `hero/main_story.gd`. Đồng hồ máy có thể bị đổi. Lùi giờ không cấp lại lượt đã dùng. Không thể chống chỉnh đồng hồ tuyệt đối khi chơi đơn. [Tài liệu Time của Godot](https://docs.godotengine.org/en/stable/classes/class_time.html) mô tả giới hạn này.

### Nhân duyên

Sau khi đủ ba lần tặng quà, bấm **Chọn ải** trên thẻ NPC rồi tự vượt ải. Nhiệm vụ không tính lượt quét hay thành tích trước khi mở. Mỗi nhân vật chỉ nhận quà nhiệm vụ một lần. [Xem ba trạng thái của thẻ NPC](kiem_thu_offline/nhan_duyen.png).

| NPC | Mỗi lần tặng | Nhiệm vụ | Quà |
|---|---|---|---|
| A Đào | 2 Linh Thảo | Mẻ thuốc của mẹ · giữ ít nhất 3 luống ở Dược Viên | 3 Tụ Khí Đan |
| Tạ Vân | 2 Quặng | Búa cũ sân đình · hạ Thợ Rèn | 5 đá rèn |
| Lyra | 2 hạt giống | Lời khắc trên bia · vượt Tàng Kinh Các | 3 tàn quyển |

Ba câu chuyện, chi phí tặng quà, số ngày, thưởng và thời gian ủy thác là thiết lập thử nghiệm của bản offline. Mốc Nguyên Anh dùng cảnh giới hiện hành của game.

## Phó bản ngày

Đạt Luyện Khí, mở Đồng Kim Diệp và về khu an toàn trước khi vào. Mỗi lượt vào hoặc quét dùng 15 thể lực phó bản, tối đa 120, hồi 1 mỗi 5 phút kể cả lúc thoát. Chỉ số này độc lập với sức lướt. Nếu thoát giữa lượt, chết hoặc hết giờ sẽ mất lượt. Vượt ải còn thời gian và còn sống đạt 3 sao, mở quét cho riêng ải đó. Lượt đã trừ theo ngày vào ải.

| Ải | Cấp | Lượt | Phút | Mục tiêu | Quà mỗi lượt thành công |
|---|---:|---:|---:|---|---|
| Linh Thạch Động | 16 | 2 | 3 | Mở rương sau mỗi đợt | 4 Linh Thạch |
| Luyện Khí Phường | 18 | 2 | 4 | Diệt Khoáng Thú, phá giáp Thợ Rèn ở đợt cuối | 2 đá rèn, 3 quặng |
| Tàng Kinh Các | 22 | 2 | 3 | Hạ thủ vệ rồi giải ấn, sai mất 5 giây | 1 tàn quyển, 2 Tẩy Linh Sa, 1 Tụ Khí Đan |
| Dược Viên | 24 | 1 | 5 | Chặn Thú phá vườn trong 5 đợt. Mất cả 5 luống là thất bại. | 2 Linh Thảo mỗi luống còn lại và 1 hạt. Từ 3 luống thêm 1 Tụ Khí Đan, từ 4 luống thêm 1 hạt. Quét theo số luống tốt nhất. |
| Thú Cốc | 28 | 1 | 4 | 4 đợt, mỗi đợt 2 tinh anh | 3 Tinh Phách Thú, 5 Yêu Đan, 1 Dưỡng Thú Đan |

Tám lượt dùng đúng 120 thể lực. Tổng giới hạn thời gian của các lượt là 29 phút. Khi nhận đủ thưởng tối đa, riêng năm ải cho 8 Linh Thạch, 4 đá rèn, 6 quặng, 2 tàn quyển, 4 Tẩy Linh Sa, 3 Tụ Khí Đan, 10 Linh Thảo, 2 hạt, 3 Tinh Phách Thú, 5 Yêu Đan và 1 Dưỡng Thú Đan.

- **Luyện Khí Phường** có thanh máu và giáp cho Thợ Rèn. Giáp chiếm 32% HP tối đa. Đòn phá giáp tính sát thương thường. Boss choáng 5–7 giây và chịu sát thương gấp ba trong thời gian này. [Xem trận đánh](kiem_thu_offline/tho_ren.png).
- **Tàng Kinh Các** dùng biểu tượng kèm tên từng ấn. Ghép 5 tàn quyển lấy 1 bình EXP ×1,5 trong trang chọn ải. [Xem cách giải ấn](kiem_thu_offline/giai_an.png).
- **Dược Viên** có hai thú nhắm vào vườn mỗi đợt. Mỗi bốn đòn trúng mất một luống. Bản lưu cũ giữ kỷ lục theo số luống quy đổi từ thời gian.
- **Thú Cốc** có nút cho ăn ngay ở trang chọn ải. Chọn thú đã ấp tại F7 trước. Mỗi đan tăng tối đa 25 EXP, trần 1.000. Nếu chưa chọn thú hoặc thú đã đầy EXP, người chơi giữ lại đan.

## Cường hóa và hồi máu

Ở [Lò rèn → Cường hóa](kiem_thu_offline/cuong_hoa.png), chọn đồ cũ trong túi có mức + cao hơn món đang mặc cùng vị trí rồi bấm **Đổi mức**. Hai món đổi mức cộng cho nhau miễn phí. Phẩm, cấp và trạng thái thức tỉnh giữ nguyên. Nếu cần tách chồng, túi phải còn chỗ. Giới hạn lần lượt là +5 ở Trúc Cơ, +10 ở Kim Đan và +15 từ Nguyên Anh. Mỗi lần trượt giữ cấp và cộng 5 điểm phần trăm xác suất thành công đến lần bảo đảm.

Hồi Xuân Đan hồi 7% HP tối đa, tối thiểu 70 trước tinh luyện. Phó bản ngày lấy cấp và cảnh giới hiện tại của nhân vật. Linh Cảnh tu luyện vẫn dùng mười bậc tự chọn. Cấp trang bị tối đa vẫn là 100. Đã kiểm tra cấp quái trong Linh Thạch Động ở các mốc 101, 300, 301, 619, 620 và 999, chưa đo tỷ lệ vượt ải ở các mốc này.

## Cân bằng với bot

Bot chiến đấu ở cấp mở từng ải với chín ô trang bị cùng cấp, không cường hóa, chia điểm nhân vật và mang ba bình hồi máu. Bot tìm đường, dùng J, Q và H qua hệ thống chiến đấu của game, không ghi trực tiếp sát thương. Mỗi ải thử ba phẩm trang bị, mỗi phẩm ba lần với hạt giống ngẫu nhiên 781–783. Thời gian trong bảng là trung vị theo giây mô phỏng. HP thấp nhất là phần trăm thấp nhất trong chín lượt.

| Ải | Trước | Sau | HP thấp nhất | Bình đã dùng | Vượt |
|---|---:|---:|---:|---:|---:|
| Linh Thạch Động | 18,4 | 24,1 | 51% | 1 | 9/9 |
| Luyện Khí Phường | 20,9 | 35,2 | 40% | 2 | 9/9 |
| Tàng Kinh Các | 13,8 | 22,9 | 63% | 0 | 9/9 |
| Dược Viên | 33,9 | 45,3 | 64% | 0 | 9/9 |
| Thú Cốc | 32,5 | 47,2 | 48% | 2 | 9/9 |

Bot giữ 3–5 luống mỗi lượt. Tám lượt theo trung vị cộng lại mất khoảng 4 phút 17 giây chiến đấu, chưa tính đọc, chọn, chuyển cảnh và các việc ngày khác. Bot biết thứ tự ấn, phản ứng nhanh và có đủ trang bị. Mục tiêu 30–45 phút cho toàn bộ việc ngày và tỷ lệ thắng của người chơi thực vẫn cần đo.

### Boss bản đồ

Mỗi dạng được thử riêng với trang bị phẩm 2. Thời gian là kết quả một lượt ở cấp ghi trong bảng, bắt đầu gần boss. Cửu Vỹ có 13.400 HP mỗi mạng.

| Bản đồ | Boss | Cấp và cảnh giới | Lực chiến | HP tổng | Công | Giây |
|---|---|---|---:|---:|---:|---:|
| Đồng Kim Diệp | Sơn Quy Cự Thú | 9 · Luyện Khí tầng 12 | 8.810 | 13.100 | 222 | 31,7 |
| Đồng Kim Diệp | Huyền Quy Hai Đầu | 10 · Luyện Khí tầng 13 | 10.040 | 18.200 | 252 | 44,1 |
| Trúc Lâm | Dực Vệ | 19 · Trúc Cơ | 37.060 | 21.500 | 310 | 39,6 |
| Xích Vân Cốc | Xích Vũ Hầu | 29 · Kim Đan | 126.931 | 33.500 | 490 | 67,1 |
| Hàn Nguyệt Hồ | Nguyệt Ảnh Vệ | 39 · Nguyên Anh | 264.209 | 51.000 | 705 | 95,7 |
| Thiên Khuyết | Cửu Vỹ Hồ Yêu | 49 · Hóa Thần | 443.157 | 120.600 | 1.050 | 184,8 |

Kiểm tra đường tới năm đấu trường từ điểm vào. Đã dời cặp rùa, Xích Vũ Hầu và Cửu Vỹ để có thêm chỗ di chuyển. Trong lượt đánh liền hai dạng rùa, bot cấp 10 mất 66 giây, HP thấp nhất 79%. Ba boss đầu cũng đã được thử riêng với phẩm 1 và 3. Thời gian hạ Dực Vệ giảm từ 48,1 xuống 34,6 giây, HP thấp nhất tăng từ 40% lên 83%. Cấm khu giữ Vô Diện Kiếp Chủ cấp 90, lực chiến 3.363.864. Các kiểm tra kỹ năng, giai đoạn, giáp và vật phẩm của Kiếp Chủ đã qua.

Ở cấp 90, bot áp sát liên tục thua sau 21,4 giây với đồ phẩm 2 và 23,3 giây với đồ phẩm 7 thức tỉnh +15. Khi thấy mưa kiếm, bot chạy vòng quanh tâm đấu trường rồi quay lại tấn công. Với chiến thuật này, bot phẩm 2 trụ được 74,6 giây và boss còn 97% HP. Bot phẩm 7 thức tỉnh +15 có 4.994.767 lực chiến, hạ Kiếp Chủ sau 1.145,7 giây mô phỏng, HP thấp nhất 62%. Đây là một trận dùng J và Q với bộ đồ tối đa, chưa đại diện cho người chơi có trang bị trung bình hoặc sử dụng đủ bộ kỹ năng.

## Quyết định theo nhóm mục của v2.0

| Mục | Đã đối chiếu và xử lý | Khác biệt hoặc phần chưa nghiệm thu |
|---|---|---|
| 1–2 | Giữ Tiên lộ 999, Xu, Linh Thạch và vật liệu trong hồ sơ. Thêm thể lực riêng. | Không đổi cấp nhân vật cũ sang thang 110, không thêm tiền nạp. |
| 3 | Giữ chính tuyến, luyện đan, kho, linh điền, phái và linh thú. Thêm thư và điểm danh. Cường hóa hiện có trần +15, hiện tỉ lệ, bảo đảm sau số lần giới hạn và giữ cấp khi trượt. | Chưa có điểm danh bù bằng ngọc khóa, kế thừa cường hóa theo v2 hoặc bộ bốn phái theo mẫu. Giữ giới hạn tu luyện offline hiện tại. |
| 4–5 | Giữ phi kiếm, tọa kỵ, bản mệnh, trang viên và thương nhân luân phiên ở F7. Cửa hàng có lịch theo thời gian chơi, độc lập với F12. | Chưa đồng nhất giá, trao đổi, trận pháp và phù lục với mẫu. |
| 6–7 | Giữ hệ thống hóa thân hiện hành. Thêm ủy thác lấy nguyên liệu. | Chưa nghiệm thu phân thân AI 30 giây, khôi lỗi và lĩnh vực tương khắc của người chơi. |
| 8 | Năm ải dùng chung địa hình Linh Cảnh. Trấn Yêu Tháp 99 tầng và lượt EXP hoạt động độc lập. | Rương và ấn dùng HUD. Tàn quyển ghép thành bình EXP trong bản thử. Thợ Rèn dùng ngoại hình quái sẵn có. Chưa có năm địa hình riêng. |
| 9–11 | Sư môn, truy nã, kỳ ngộ, vấn đáp và thưởng boss tuần dùng hồ sơ cục bộ. | Sư môn chỉ có săn quái, truy nã tính mọi tinh anh, vấn đáp mở cả ngày. Chưa thêm hộ tống, câu cá, lễ hội hoặc bảng xếp hạng AI. |
| 12–15 | Có ba tuyến hảo cảm NPC, nhiệm vụ riêng và thưởng một lần. | Chưa có hệ thống đạo lữ. Các tính năng cần máy chủ nằm ngoài bản offline. |

## Nghiệm thu kỹ thuật

Dùng Godot 4.7.2 tại thư mục gốc với mẫu lệnh `godot --headless --path . --script hero/check_daily.gd -- test offline`. Thay script và thêm đối số ở cuối theo bảng sau. Kiểm tra log không có lỗi script, lỗi vẽ hoặc lỗi xác nhận.

| Script trong `hero/` | Đối số thêm | Nội dung |
|---|---|---|
| `check_daily.gd` | | Năm ải, hết lượt, thua, quét, quà trực tiếp, mốc ngày 30, thư cũ, hoàn tác khi ghi lỗi, tải lại, giao ngày và tuần, hảo cảm, ủy thác, cho ăn và ghép tàn quyển |
| `check_daily_balance.gd` | `series` | 45 lượt ở ba phẩm trang bị |
| `check_tiers.gd` | | Chỉ số, đan hồi, cường hóa, đổi mức và biên cảnh giới |
| `check_boss_balance.gd` | `early weak` hoặc `early strong` | Ba boss đầu với phẩm 1 hoặc 3 |
| `check_boss_balance.gd` | `kiep` | Đo thời gian trụ với phẩm 2 |
| `check_boss_balance.gd` | `endgear` | Kiếp Chủ với đồ phẩm 7 thức tỉnh +15 |
| `check_boss_balance.gd` | | Sáu dạng boss và thử thách Kiếp Chủ |
| `check_boss_balance.gd` | `chain` | Sơn Quy chuyển dạng Huyền Quy trong một trận |
| `check_boss_sites.gd` | | Tọa độ, đường tới boss và số điểm đi được trên ba vòng quanh mỗi đấu trường |
| `check_boss_retreat.gd`, `check_boss_marks.gd` | | Lãnh địa, phá giáp, hồi phục và dấu báo chiêu |
| `check_kiep_chu.gd` | `memory` | Đòn đánh, ấn, camera, rút lui và đồ rơi |
| `check_rift.gd`, `check_hunt.gd`, `check_slash.gd` | | Linh Cảnh EXP, bãi quái và 480 tình huống đòn chém |
| `check_pixel_ui.gd` | | Thay `--headless` bằng `--rendering-method gl_compatibility --disable-vsync` để thử nút và ghi ảnh vào thư mục tạm |

[Xem chữ và khung danh hiệu](kiem_thu_offline/danh_hieu.png). Hình dáng, họa tiết và vị trí gốc lấy từ `hero/ranks.png`. Bản pixel dùng chung cho nhân vật và xem trước.

Tham khảo cách phân vùng HUD và tổ chức atlas từ [Game HUD](https://github.com/threejsassets/game-hud) và [Pixel Art Studio](https://github.com/MingfengHong/pixel-art-studio). Game dùng giao diện Godot sẵn có và tài nguyên cục bộ. Không cần cài thêm plugin để chạy.
