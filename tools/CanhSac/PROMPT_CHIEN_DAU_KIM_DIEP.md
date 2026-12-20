# Thiên Nghịch • Nâng cấp chiến đấu và tiến trình Đồng Kim Diệp

## Yêu cầu triển khai

Hãy làm việc trực tiếp trong dự án Godot Thiên Nghịch. Triển khai, chạy thử, đo đạc và chỉnh lại cho đến khi đạt tiêu chí bên dưới. Dùng bản nâng cấp cảnh vật khởi chạy bằng `Choi Van Khe 2.5D.bat` làm đích. Giữ bản gốc và dữ liệu lưu gốc chơi được độc lập. Đọc AGENTS.md, tra Graphify rồi đối chiếu mã thực tế, bao gồm các tệp nạp đè trong `tools/CanhSac` mà chỉ mục bỏ qua. Bảo toàn Thôn Vân Khê, Khu Bờ Đông, bảng cáo thị, cổng mái vòm, cầu gỗ và các tuyến nhiệm vụ hiện có.

**Hai quyết định đã chốt**

- Vạn Kiếm **ID 26** trong sổ võ học chuyển thành chiêu phòng hộ. **Vạn Kiếm phím R** giữ nguyên chức năng tấn công, hoạt ảnh, cách học, phí và hồi chiêu. Trong giao diện, thêm mô tả “Phòng hộ” cho ID 26 để phân biệt. Chiêu V vẫn là Huyền Kiếm Sát Trận.
- **Chỉ cổng sang Trúc Hải** kiểm tra “hoàn tất nhiệm vụ bản đồ 1 HOẶC đạt ngưỡng lực chiến”. Cho phép đi toàn bộ Đồng Kim Diệp, gặp quái, tinh anh và đánh đủ hai pha boss trước khi đạt điều kiện. Không buộc giết boss để qua cổng. Đường về thôn luôn mở.

Các dãy số lượng kiếm 3/5/7/9 và 10/15/20 là yêu cầu cố định. Những con số cân bằng khác dưới đây là mốc thử đầu tiên, được phép điều chỉnh theo kết quả đo. Ghi số trước và sau vào báo cáo. Không tự đổi những chiêu ngoài danh sách.

## 1. Tỷ lệ nhân vật và linh thú

Giảm chiều cao hiển thị của Vân Trì khoảng 8% trên mọi bản đồ, giữ tỷ lệ đầu, cổ, thân và tay chân. Neo vào lòng bàn chân, đồng bộ tóc, áo choàng, skin, vũ khí, thú cưỡi, bóng, vòng sáng, vị trí xuất chiêu, hiệu ứng theo tay và mặt nạ che khuất. Giữ nguyên tốc độ, tầm đánh, va chạm và camera. Kiểm tra cạnh cửa, trụ cầu, cây, bậc thềm khi đi tám hướng, đánh, cưỡi và ngự kiếm.

Vẽ lại **Huyền Nguyệt**, linh thú tím đang bay theo Vân Trì. Tạo hình 2D nguyên bản, mềm mại theo tinh thần hoạt hình vẽ tay của Ghibli. Giữ đặc điểm nhận diện, dáng tai, cánh và sắc tím của pet hiện tại. Dùng nét viền tím than thay cho viền đen nặng, lông tím mận chuyển sang tím oải hương, bụng sáng, mắt có điểm bắt sáng, tai và chóp cánh trong nhẹ dưới nắng. Ở kích thước chơi thật vẫn đọc được mắt, thân và đôi cánh riêng biệt.

Làm các góc trước, sau, nghiêng và chéo. Cánh có nhịp nâng, ép và lướt. Tai, đuôi và lông chuyển động trễ theo gia tốc. Có chớp mắt, thở, nghiêng mình khi đổi hướng, bắt kịp chủ, ra chiêu và trở về trạng thái bay. Tránh kéo giãn nguyên tấm hình. Giữ điều kiện sở hữu, chỉ số, kỹ năng, biến hình và các dạng linh thú khác.

## 2. Tiến trình, quái và vật phẩm

Quy ước “cref” là quái thường trong bãi. Tách chúng khỏi tinh anh, boss, mục tiêu cốt truyện và động vật cảnh.

### Mức nguy hiểm

Chia bãi theo tuyến thực tế từ cửa Vân Khê, qua các nhánh đường và cầu đến vùng sâu, cửa Trúc Hải và lãnh địa boss. Gán độ khó theo từng bãi, tránh dùng riêng tọa độ X hay cấp hiện tại của người chơi. Quái hồi sinh giữ độ khó của bãi. Thử các hệ số sau trên chỉ số cơ sở cùng loại.

| Khu vực | Cấp quái thường | HP | Sát thương |
|---|---:|---:|---:|
| Lối vào, bãi Hỏa hồ nhận nhiệm vụ | 1–2 | ×1,15 | ×1,08 |
| Đường rừng phía tây | 2–3 | ×1,35 | ×1,18 |
| Hai đường qua cầu | 3–5 | ×1,60 | ×1,32 |
| Bờ đông và đường cuối | 5–7 | ×1,90 | ×1,50 |
| Vành ngoài lãnh địa boss | 7–8 | ×2,15 | ×1,65 |

Tính lại cấp, HP, công, thủ, lực chiến và kinh nghiệm hiển thị từ cùng dữ liệu. Kiểm tra tác động của chênh lệch cảnh giới, cấp và lực chiến lên sát thương thực. Tránh nhân cùng một hệ số hai lần. Tinh anh cao hơn bãi 1–2 cấp, có đòn báo trước và khoảng né. Kiểm tra lại hệ số ×4 hiện có trước khi tăng sức mạnh. Giữ Sơn Quy Cự Thú và Huyền Quy Hai Đầu là hai pha liên tiếp, cấp cao hơn quái cuối. Thử tăng riêng HP boss 15% và sát thương 10%, rồi đo cả trận. Không làm hỏng cơ chế vỡ mai, tái sinh và phát thưởng.

Người mới dùng trang bị nhiệm vụ phải có thể hoàn thành bãi Hỏa hồ bằng đánh thường, né và kỹ năng đã học. Quái cuối khiến người chơi cần đầu tư trang bị, tu luyện hoặc kỹ năng. Giữ nguyên số Hỏa hồ phải hạ.

### EXP và chiến lợi phẩm

Hiện cấp 2 cần 100 EXP, quái thường cho 25 hoặc 33 EXP. Tách tiền, EXP, linh khí tu luyện và điểm kỹ năng trước khi chỉnh. Thử giữ mốc 100 và cho quái đầu bãi 4–5 EXP. Mục tiêu khi chỉ săn quái đồng cấp là 20–25 con để đạt cấp 2, khoảng 30–45 con cho cấp 3 và 45–65 con cho cấp 4. Cân lại đường cong về sau để tránh lên liền nhiều cấp hoặc phải cày hàng trăm con quá sớm. Giảm EXP khi săn vượt cấp ngược, vẫn thưởng hợp lý khi hạ quái mạnh. Bảo toàn EXP tích lũy, cấp, điểm đã học của save cũ. Không cho nhận điểm hai lần khi lên lại cấp cũ.

Hạ mạnh tỷ lệ rơi của quái thường. Bảng sau áp dụng trước thưởng may mắn, mỗi lần hạ một con.

| Nhóm | Hiện tại | Thử nghiệm |
|---|---:|---:|
| Nguyên liệu thông thường | 55% | 10% |
| Hồn | 6% | 0,8% |
| Đan dược | 16% | 3% |
| Trang bị trực tiếp | 10% | 1,5% |
| Rương cơ bản | 18% | 3% |

Trang bị và rương dùng hai khoảng loại trừ nhau trong cùng lượt quay. Ba nhóm còn lại quay độc lập. Đo cả tỷ lệ quái có ít nhất một món và số món trên 100 lần hạ. Duy trì giá trị của may mắn, kiểm tra trần thưởng. Giữ riêng bảng tinh anh, boss, vật phẩm bắt buộc, phần thưởng nhiệm vụ, tiền và tài nguyên cần để tiến triển. Kiểm thử người chơi có thể tự kiếm đủ đồ hồi phục và nâng cấp ở đầu game.

Tắt tiếng do quái thường và tinh anh phát khi xuất hiện, phát hiện, di chuyển, gầm, tấn công, bị đánh hoặc chết. Giữ âm thanh boss, kiếm của người chơi, va chạm, phép, vật phẩm, linh thú và môi trường. Kiểm tra cả khi nhiều quái đồng thời tấn công.

### Cổng Đồng Kim Diệp → Trúc Hải

Đề xuất hiểu nhiệm vụ map 1 là toàn bộ nhiệm vụ chính bắt buộc đến hết 1.9 “Phá cảnh đầu tiên”. Kiểm tra dữ liệu truyện để xác nhận mọi bước đều có thể hoàn thành trước khi sang Trúc Hải. Tách các cáo thị tự chọn của Khu Bờ Đông và các nhiệm vụ chương sau. Nếu có nhiệm vụ phụ thuộc Trúc Hải, không đưa nó vào điều kiện gây vòng khóa.

Dùng một hàm xét quyền cho cổng, bản đồ, dịch chuyển bằng chuột, đi tự động và chỉ đường nhiệm vụ. Thử ngưỡng lực chiến bằng 110% trung vị lực chiến thường trực của nhóm nhân vật vừa hoàn thành chương 1, sau đó lưu thành một giá trị cấu hình cố định. Hiển thị lực chiến hiện có, mốc cần đạt, nhiệm vụ còn thiếu và chữ **HOẶC**. Không tính buff ngắn hạn. Một lần mở thành công thì ghi nhớ vĩnh viễn, kể cả khi thay đồ. Giữ quyền qua cổng của save cũ đã mở Trúc Hải. Đi bằng lực chiến không tự hoàn thành cốt truyện hay tự phát thưởng.

Rà lại điều kiện cũ của boss, cổng và câu “Mở Trúc Hải” sau nhiệm vụ Hỏa hồ. Không dùng điều kiện cổng để ẩn boss hoặc khóa khu cuối. Không bỏ qua các yêu cầu riêng của nhiệm vụ, vật phẩm hay kỹ năng khác.

## 3. Hệ thống võ học

Giữ ID, ô gán phím, yêu cầu vũ khí và tiến độ học. Trong sổ võ học phải xem được cấp, bậc, số đòn, hệ số, tầm, thời lượng, MP và hồi chiêu hiện tại cùng thay đổi khi nâng. Dùng một nguồn dữ liệu cho mô tả, vùng ngắm và thực thi.

Đề xuất dùng ba cấp hiện có của mỗi chiêu và một mốc tinh thông sau cấp 3 cho các chiêu làm lại. Mốc tinh thông là bậc IV, mở riêng theo tiến trình võ học, không tự cộng cho save cũ. Bảng nâng được phép định nghĩa riêng cho từng ID. Chiêu thuần phòng thủ và khống chế tăng hiệu quả tương ứng, không ép chúng gây sát thương.

| Bậc hiệu lực | I | II | III | IV |
|---|---:|---:|---:|---:|
| Tổng sát thương cơ sở của cả lần dùng | ×1 | ×1,18 | ×1,40 | ×1,65 |
| Tầm hoặc bán kính cơ sở | ×1 | ×1,08 | ×1,16 | ×1,25 |
| Chi phí MP cơ sở | ×1 | ×1,15 | ×1,32 | ×1,52 |
| Số kiếm của Ảnh Kiếm | 3 | 5 | 7 | 9 |
| Số kiếm phòng hộ | 10 | 15 | 20 | 20 |

Lấy phí và thời gian hồi hiện có làm mốc ban đầu. Làm tròn MP một lần. Chia ngân sách sát thương cho các đòn thực tế, tránh nhân cả số kiếm và toàn bộ hệ số mỗi kiếm. Ở các dòng có dãy giá trị riêng bên dưới, dùng trực tiếp dãy đó. Với chiêu đặt điểm, hiện trước tầm, vùng tác dụng và điểm không hợp lệ. Chuột trái xác nhận, chuột phải hoặc Esc hủy. Mất mục tiêu trước khi xác nhận thì không mất MP. Chỉ trừ phí và bắt đầu hồi chiêu một lần sau khi xác nhận hợp lệ. Giữ quy tắc dùng chiêu trong thôn.

### 01 · Nguyệt Trảm · ID 18

Vân Trì xoay vai, vung kiếm ngang từ hông qua trước ngực. Mép sáng sinh ra từ lưỡi kiếm, tách thành một vầng trăng lưỡi liềm có lõi trắng ngà, rìa vàng lạnh và đuôi sao băng kéo dài. Vệt đuôi bám quỹ đạo cũ khi người chơi quay đi. Bay thẳng khoảng 5–7 m tùy bậc. Mờ dần ở 25% quãng cuối, tan thành tàn sáng. Quét va chạm liên tục dọc cung, mỗi mục tiêu chỉ trúng một lần. Cắt cành nhỏ, rẽ cỏ, xé mặt nước thành hai dải bọt.

### 02 · Ảnh Kiếm · ID 24

Gọi 3/5/7/9 thanh kiếm xanh tím hiện lần lượt thành cánh quạt sau vai. Khóa đúng **một mục tiêu** tại thời điểm xác nhận. Kiếm lao từ các góc khác nhau về cùng một điểm, lệch nhau khoảng 0,08 giây. Khi xuyên trúng sinh chớp trắng ngắn và tia máu đỏ theo hướng đâm. Không gây sát thương xuyên qua sang mục tiêu khác. Nếu mục tiêu chết giữa chuỗi, kiếm còn lại tan tại điểm cuối, không tự đổi đích.

### 03 · Vạn Kiếm phòng hộ · ID 26

Từ thân và vai nhân vật bay ra 10/15/20 thanh kiếm. Chúng tỏa lên, vòng xuống và khép thành lớp vỏ hình trứng bao từ gót đến trên đỉnh đầu. Dùng nhiều quỹ đạo nghiêng xoay đan xen, có lớp trước và sau thân. Khi khép kín, lớp kiếm chuyển trong mờ như kết giới chiêu V. Vùng chịu đòn lóe sáng cục bộ, có gợn lan theo mặt cong. Khi hết hiệu lực, kiếm tách ra thành bụi sáng.

| Bậc | Thời gian | Xác suất miễn đòn | Giảm sát thương nếu không miễn |
|---|---:|---:|---:|
| I | 4 giây | 5% | 20% |
| II | 5 giây | 8% | 25% |
| III | 6 giây | 11% | 30% |
| IV | 7 giây | 14% | 35% |

Thử hồi chiêu 22 giây. Mỗi đòn chỉ xét miễn một lần, hụt miễn mới giảm sát thương. Sát thương theo thời gian được giảm nhưng không quay miễn từng nhịp. Không cộng dồn nhiều lớp. Không tự phản sát thương, không phát mưa kiếm. Vỏ kiếm chỉ đẩy lá, rẽ cỏ và làm gợn nước gần chân. Giữ nguyên hệ thống miễn thương có sẵn khi lướt và tung tuyệt kỹ.

### 04 · Hồng Liên · ID 23

Một nụ sen hư ảo mọc từ vòng sáng dưới điểm ngắm. Cánh ngoài hé trước, cánh trong mở theo nhịp, nhụy sáng dần. Khi nở trọn sau khoảng 1,1 giây, sen nổ đúng một lần, phát sóng tròn sát mặt đất. Dùng màu hồng cánh sen cho sát thương, cánh hoa văng theo quán tính, khói hồng cuộn lên rồi loãng dần. Tăng số lớp cánh và bán kính theo bậc. Để lại vết cháy ngắn trên cỏ khô và bọt nước hình vành khăn nếu nổ trên sông.

### 05 · Kiếm Lốc · ID 21

Vân Trì phóng một thanh kiếm tới vị trí chỉ định. Mũi kiếm quay xuống, cắm thẳng vào đất rồi xoay nhanh quanh trục. Vệt gió ban đầu quấn sát chuôi, mở thành cột lốc hút bụi, cỏ, lá và quái về tâm. Bán kính hút thử 2,4/2,8/3,2/3,6 m, thời gian 1,8/2,2/2,6/3 giây. Gây sát thương theo nhịp cố định. Quái giảm tốc khi đến gần tâm và dừng trước thân kiếm. Tinh anh bị hút yếu hơn, boss giữ vị trí. Không kéo mục tiêu xuyên tường, qua vực hoặc khỏi cầu. Trên nước tạo xoáy và sương nước.

### 06 · Chấn Địa · ID 114

Hiện bóng bàn tay năm ngón trên vùng ngắm. Một bàn tay hư ảo vàng kim từ trên cao hạ xuống, lớn dần, lòng bàn tay ép sát đất. Phát chấn động ngắn, đá văng theo hướng ra ngoài và bụi bung quanh mép ngón. Để lại hố nông có dấu lòng bàn tay và năm ngón, có bóng trong hố cùng viền đất trồi. Trên nước tạo dấu ép mặt nước rồi bắn tung lên. Sát thương thấp, thử bằng 35% sát thương một chiêu diện rộng cùng bậc. Choáng quái thường 1,2/1,5/1,8/2,1 giây. Tinh anh chịu nửa thời gian, boss chỉ chịu hiệu ứng phù hợp với cơ chế kháng của nó.

### 07 · Nhật Thực · ID 101

Một đĩa tối lướt qua mặt trời, để lại vành nhật hoa vàng trắng. Ánh sáng môi trường rút dần đến lúc gần tối hẳn, vẫn đọc được nhân vật, HUD, cảnh báo boss và vùng nguy hiểm. Chỉ kẻ địch ở vùng đã chọn bị mù. Chúng mất khóa, ngừng truy đuổi chính xác, đi ngắn theo hướng sai hoặc đánh hụt trong 2/2,5/3/3,5 giây. Không đi xuyên vật cản. Giảm tác dụng trên tinh anh, giữ trọn trình tự chuyển pha boss. Khi kết thúc hoặc đổi map, trả lại ánh sáng và AI trước đó. Không dùng nhiều lớp tối chồng nhau.

### 08 · Thái Dương · ID 27

Vân Trì bay thẳng lên từ vị trí thi triển, áo và tóc bị luồng khí nâng theo. Silhouette thu vào một mặt trời vàng trắng có quầng sáng, tia và hạt lửa. Bắn 3/4/5/6 chùm sáng lần lượt vào vùng dưới chân, có dấu báo ngắn trên đất. Mỗi chùm tạo xung sáng, cháy xém và thiêu đốt kéo dài. Lửa bám theo thân mục tiêu, thu nhỏ, chuyển thành than hồng rồi tắt. Đánh trúng lại làm mới thời gian cháy, giới hạn cộng dồn. Ánh sáng xuyên qua tán lá, cây khô bắt lửa, nước hóa hơi. Hạ nhân vật về điểm hợp lệ, phục hồi camera và hoạt ảnh kể cả khi bị ngắt.

### 09 · Bão Rìu · ID 115

Triệu hồi một chiến phủ khổng lồ màu cam hổ phách. Vân Trì ghìm chân, xoay hông và vung tay chém ngang về mục tiêu chỉ định. Thể hiện trọng lượng qua nhịp lấy đà, tăng tốc, dừng rất ngắn ở va chạm và rung camera có giới hạn. Lưỡi rìu vỡ thành mảnh sáng lấp lánh rơi theo trọng lực. Đường chém để lại khe nứt không gian có lõi sẫm, viền cam nóng, méo nền nhẹ. Khe gây sát thương định kỳ trong 1,5/2/2,5/3 giây rồi khép từ hai đầu. Tách sát thương nhát chém và khe nứt. Thân cây đủ điều kiện bị đứt ở cao độ lưỡi rìu và đổ theo hướng lực.

### 10 · Sư Tử Hống · ID 25

Hư ảnh đầu sư tử ôm lấy Vân Trì, mắt sáng trước, bờm dựng lên, hàm mở theo nhịp gầm. Phát 2/3/4/5 vành sóng âm lan rộng. Gây méo khúc xạ cục bộ như không khí nóng, bẻ nhẹ cảnh phía sau mặt sóng, giữ HUD rõ. Bờm, bụi và cỏ dạt ra theo đúng thời điểm sóng đi qua. Có lực đẩy ngắn lên quái nhẹ, giảm trên tinh anh, không đẩy boss khỏi vùng chiến đấu. Mặt nước nổi vòng sóng đồng tâm. Giữ âm thanh võ học của nhân vật khi đã tắt tiếng quái.

## 4. Tương tác với cảnh vật

Mọi chiêu phát sự kiện va chạm có loại lực, hướng, vị trí thế giới, bán kính, mức tác động và thời điểm. Dùng cùng dữ liệu cho sát thương và phản ứng môi trường. Phân cấp từ rung lá, rẽ cỏ, gợn nước đến cháy, cắt gãy và biến dạng mặt đất. Chiêu phòng hộ hoặc làm mù chỉ tạo tác động nhẹ phù hợp. Tránh cho mọi chiêu phá mọi vật.

- Cây cháy theo trình tự bén lửa, cháy lan giới hạn trong tán, rụng lá, tắt dần và sạm thân. Cây bị chém để lại gốc, mặt cắt, cành và thân đổ có trọng lượng. Dọn hoặc hồi phục theo quy tắc bản đồ.
- Truy vấn mặt nước thực và độ cao cầu. Chém trên ván cầu không làm nước bắn qua mặt cầu. Đòn cắt mặt nước tạo vệt tách, giọt rơi theo quỹ đạo và sóng lan từ điểm chạm.
- Dùng chung mẫu cầu Vân Khê cho bản đồ sau. Bảo toàn trụ, ván, lan can, mái cổng và vị trí chân nhân vật. Chỉ thay kích thước, vật liệu, màu và trang trí. Tôn trọng cơ chế phá cầu, sửa cầu và tìm đường hiện có.
- Hố, vết cháy và vết cắt tạm thời có giới hạn số lượng và thời gian. Nếu thay đổi hình học thật, cập nhật va chạm, chiều cao chân, đường đi và phục hồi đồng bộ. Bảo vệ NPC, công trình nhiệm vụ, cổng, bảng cáo thị và đường bắt buộc. Không để người chơi mắc kẹt.

## 5. Kiến trúc và hiệu năng

Tiếp tục dùng Godot 4.7.2, GL Compatibility và chiến đấu thời gian thực. Đối chiếu game.gd, gear/progress.gd, gear/canopy.gd, gear/treasury.gd, src/stage/loadout.gd, src/stage/journey.gd, data/combat_progression.json, data/journey.json, hero/main_story.gd, hero/quy_battle.gd, hero/linh_thu.gd, hero/companion.gd, sky.gd, shock/ và tools/CanhSac/. Kiểm tra đường nạp tài nguyên thực trước khi sửa. Giữ nguyên đường chạy bản gốc và tương thích save.

Tách mô phỏng khỏi phần vẽ. Dùng lại bộ nhớ cho kiếm, mảnh vỡ, khói, tia máu và vết trên nền. Chia sẻ vật liệu, texture và mesh. Gom các vật thể cùng loại, giới hạn hiệu ứng ngoài màn hình và số lớp trong suốt. Bật khúc xạ trong vùng cần thiết. Có mức thấp, vừa và cao. Khi giảm chất lượng, giữ số kiếm chính, hình dạng vùng trúng, thời điểm tác động và kết quả chiến đấu. Cho phép giảm rung và chớp sáng.

Đặt mục tiêu 60 FPS ở 1920×1080 trên máy thử, đo cả 1280×720. Ghi GPU, CPU, độ phân giải, mức đồ họa và giới hạn FPS. Đo cảnh cơ sở cùng đường camera trước và sau. Thử 60 giây mỗi cảnh, ít nhất ba lần sau khi tải xong. Báo FPS trung vị, 1% thấp, thời gian khung hình p95/p99, số lệnh vẽ và bộ nhớ. Kiểm tra giật lần đầu tung chiêu, không chỉ lúc đã nạp sẵn. Tối ưu chỗ đo được là tốn thời gian. Nêu rõ giới hạn nếu chưa đạt.

## 6. Trình tự và tiêu chí nghiệm thu

1. Chụp mốc so sánh, ghi thông số đang chạy. Tạo kiểm thử thất bại trước cho EXP, vật phẩm, cổng và dữ liệu chiêu. Hỗ trợ lưu cũ và đường quay về bản gốc.
2. Cân quái, tiến trình, âm thanh và cổng. Mô phỏng ít nhất 10.000 lần hạ quái mỗi nhóm với cùng hạt giống ngẫu nhiên. Báo tỷ lệ rơi, số lần hạ để lên cấp, thời gian hạ từng loại quái và khả năng sống sót. Kiểm tra đủ bốn tổ hợp nhiệm vụ đạt/chưa đạt và lực chiến đạt/chưa đạt, thêm mốc ngay dưới, đúng bằng và trên ngưỡng.
3. Làm tỷ lệ nhân vật, pet và nền tảng kỹ năng. Hoàn thiện Nguyệt Trảm, Ảnh Kiếm và Vạn Kiếm ID 26 trước để kiểm tra ba kiểu đường đạn, khóa đơn và phòng hộ. Tiếp tục đủ bảy chiêu còn lại cùng tương tác môi trường.
4. Thử từng bậc mỗi chiêu với mục tiêu đơn, nhóm, tinh anh và boss. Kiểm tra thiếu 1 MP, nhấn đúp, hủy ngắm, mục tiêu chết giữa chiêu, chuyển map, bị ngắt, quay camera, tạm dừng, đổi vũ khí, chết và tải lại. Xác nhận R vẫn tấn công và ID 26 không gây mưa kiếm. So kết quả giữa các mức đồ họa.
5. Chạy kiểm thử Godot headless và bản có cửa sổ. Xem log lỗi script, shader, tài nguyên. Chạy lại nhiệm vụ Hỏa hồ, ba cáo thị, cổng Khu Bờ Đông, hai cầu Đồng Kim Diệp và cả hai pha boss. Kiểm tra không mất vật phẩm, tiến độ hoặc thay đổi dữ liệu gốc.
6. Bàn giao bản chơi, ảnh trước/sau tỷ lệ và pet, đoạn quay từng chiêu ở tốc độ thật, số liệu cân bằng và hiệu năng. Ghi phần đã xác minh, phần còn thiếu và cách chạy lại. Không tuyên bố hoàn tất chỉ dựa vào việc biên dịch thành công.

