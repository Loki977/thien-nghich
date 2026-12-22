# Thiên Nghịch · Ưu tiên bản chơi đơn

## G1–G8 · Cân bằng và nội dung cấp 1–100

**Bản chơi đơn** · Mở U để xem nhịp EXP, F3 để chọn bản đồ hành trình, B → Lò rèn → Ghép mảnh để chế tác. Bảng dưới ghi thay đổi mới nhất và thay thế thông tin cũ nếu trùng nội dung.

| Bước | Kết quả |
|---|---|
| 1 · Đối chiếu | Giữ bảng 2.335.423.568 EXP và mốc cấp 100. Tách EXP nhân vật, công pháp và linh khí. |
| 2 · G1, G7 | Mục 1.9 có thưởng hướng dẫn khi săn ở vị trí mới. Tối đa 30 quái hướng dẫn ×5. Áp dụng chênh cấp, hệ số giờ săn và ngày mới lúc 05:00 Việt Nam. Chạm trần giữ 150% EXP. Dư đổi 10% sang quỹ EXP công pháp, tối đa 2% EXP cần lên cấp mỗi ngày. |
| 3 · G5 | Năm vùng có lối đi, vật cản, điểm xuất phát, bốn bãi săn mỗi vùng và mã đồ rơi riêng. Dùng cảnh quan sẵn có. Không sinh boss cũ tại đây. Sau 6.7, thắng hồi ức và đạt Luyện Hư, nhấn G để tới vùng hiện tại. F3 cho trở lại vùng đã qua. |
| 4 · G3 | Vật phẩm đến cấp 100. Quái thường và tinh anh dùng xác suất riêng từng phẩm theo mục 7 khi chưa tùy chỉnh trong Đồ Giám. Giữ tùy chỉnh có sẵn và hệ thống rương boss chơi đơn. Ghim bậc bằng ‹ ›, đổi 2 mảnh lấy 1 bậc kế. Chọn món và phẩm, tốn 20, 100, 500 hoặc 2.000 mảnh. |
| 5 · G4, G8 | Ưu tiên ngắm thú ấn ở Hồ Song Ấn trong 48 điểm ảnh giao diện, vẫn kiểm tra tầm thi triển. Sửa tên, cảnh giới và nhiệm vụ trên bản đồ nhỏ. Kiểm tra ảnh trong game ở Hồ Song Ấn, Vân Khê Dạ Kiều, Thiên Môn Đài, Lò rèn và Tu luyện. |
| 6 · G2, G7 | Quái bãi cấp 21–50 tăng dần HP tới cấp 51. Giữ tùy chỉnh từng loài. Đồ Giám tính cả năm vùng mới ở cấp đầu dải. Trong game quái vùng mới theo cấp nhân vật trong dải của vùng. |
| 7 · G6 | Bế quan tối đa 8 giờ/ngày, tính tối đa 72 giờ vắng gần nhất. EXP từ cấp 20 theo 25%, có động phủ 35%, động phủ cấp 5 đạt 45%. Linh khí tự nhận 5 giờ, dự trữ 3 giờ/ngày trong 7 ngày. Mỗi ngày nhận 5 mảnh từ từng nguồn thử thách cá nhân, bí cảnh và boss. Lập tông có hai đồng môn có thể giao lương thay phần boss, chung giới hạn 15 mảnh/ngày. |

**Năm vùng** · Hư Trúc Uyển (51–60), Hồ Song Ấn (61–70), Vân Khê Dạ Kiều (71–80), Lôi Đình Cốc (81–90), Thiên Môn Đài (91–100).

### Đo chiến đấu

Godot 4.7.2 · hero/check_story.gd với đối số test offline bench. Nhân vật cấp 51, cùng đầu tư và chuỗi số ngẫu nhiên, 30 lượt mỗi tình huống cho mỗi đạo. J và Q theo hồi chiêu trên mục tiêu đứng yên. Mục tiêu giáp dùng cơ chế vỡ và hồi giáp. Thời gian tính bằng giây. Mỗi dòng đạt 30/30 lượt trong 60 giây.

| Đạo | Mục tiêu | Trung vị | P90 | Sát thương/giây | Sát thương/MP |
|---|---|---:|---:|---:|---:|
| Tu Tiên | Đơn | 2,35 | 2,35 | 487 | 71,56 |
| Tu Thần | Đơn | 2,20 | 2,20 | 530 | 143,13 |
| Tu Tiên | Năm quái | 7,00 | 7,00 | 818 | 178,91 |
| Tu Thần | Năm quái | 2,85 | 2,85 | 2.052 | 357,81 |
| Tu Tiên | Giáp | 11,75 | 13,85 | 937 | 245,36 |
| Tu Thần | Giáp | 14,00 | 15,40 | 830 | 217,96 |

**Kiểm tra** · Cả 10 mốc thời gian tính từ bảng EXP khớp mô hình, tổng 56.700 phút. Qua 50 nhiệm vụ, 10 trận, hai kết thúc, năm vùng, 16 thần thuật, nhập môn, tu luyện, mở rộng, kho và chợ, sáu trường hợp rút lui và sáu vùng báo chiêu boss. Đồ Giám xác nhận 638 ID và 49 tùy chỉnh.

**Giới hạn** · Chưa đo thời gian lên cấp bằng người chơi thật. Bài J/Q không có phản công, di chuyển, tiêu thuốc, khống chế hay đội hình đầy đủ. Chưa kết luận hai đạo cân bằng toàn diện. Mảnh chọn món dùng hệ chỉ số hiện tại, chưa có dòng ngẫu nhiên riêng theo từng bản trang bị hoặc khóa giao dịch riêng. EXP công pháp dư đang tích lũy, chưa có thao tác tiêu. Chưa triển khai xu khóa khi bế quan, chưa đo hiệu năng nhiều cấu hình. Online để sau.

## G1–G8 · Lượt triển khai chơi đơn

Mở `Choi Van Khe 2.5D.bat`. Nhấn L để học chiêu, F3 để quản lý bộ chiêu sau 3.5. Dùng 1–4 để thi triển, J đánh thường, Q thi triển chiêu theo đạo, R phòng thủ, F/V dùng tuyệt kỹ. Tu Tiên giữ bộ chiêu sẵn có. Tu Thần dùng chung bậc học theo mã kỹ năng để giữ tiến trình cũ.

| Giai đoạn | Đã đưa vào game |
|---|---|
| G1 | Cây Tu Thần có điều kiện truyền thừa, 16 chiêu riêng trong bảng dưới, hai bộ chiêu và tư thế. Tích 5 lần đánh trúng, cách nhau ít nhất 0,8 giây để cường hóa Q thêm 35%. |
| G2 | Hỏa hồ báo vồ 0,8 giây. Sơn Quy lộ điểm yếu khi Quy Hống hụt. Tu Tiên phản kiếm sau né chuẩn, Tu Thần hồi MP khi đánh điểm yếu. |
| G3 | Rèn dùng 1 đá và 5 xu nhân cấp đích. Trúc Cơ, Kim Đan, Nguyên Anh mở các mốc +5, +10, +15. Trượt giữ cấp. Đồ cùng mã, cùng cấp vật phẩm và cùng mức rèn dùng chung bộ đếm bảo đảm. |
| G4 | Từ 4.6 và Kim Đan, F3 có vai trò công, đỡ đòn hoặc hồi máu, cùng lệnh tấn công, theo chủ, giữ chỗ. Đổi bản đồ đặt lại lệnh. Cưỡi thú hồi 1% HP mỗi giây sau 5 giây không đánh trúng địch. |
| G5 | Nhật ký theo tiến độ 5 chặng cấp 51–100 trên bản đồ hiện có. Ưu tiên vị trí cầu có đường đi ở Vân Khê. Lời nguyện và kết riêng theo đạo. |
| G6 | Động phủ 5 cấp sau khi thắng Hắc Nham. Mỗi cấp thêm 5% linh khí khi thiền tại trang viên. Hai hoặc ba đệ tử tiêu 2 lương thực tìm một đá trong 8 hoặc 7 phút chơi. |
| G7 | Cấp 20–99 nhận thêm một Đá rèn tại mỗi mốc 30 và 60 quái trong ngày. |
| G8 | 41 biểu tượng, 16 hình thi triển, hiệu ứng điện theo đạo, âm thanh theo loại chiêu. Bỏ qua hình thi triển ngoài vùng nhìn. |

### Tu Thần · Con đường trở thành Thần Minh

| Nhóm | Chiêu và hình tượng |
|---|---|
| Tấn công | Quang Dực quét cánh, Song Hồn đốt hai nhịp, Thiên Phạt giáng lôi |
| Triệu hồi | Cốt Vệ truy kích ba lần, Cốt Vương chém bốn lần. Q Thánh Triệu gọi khô lâu và vong linh gieo độc |
| Độc thuật | Độc Nha bám mục tiêu, Độc Liên nở trên mặt đất làm chậm |
| Khống chế | Phược Hồn khóa chân, U Tuyền hút vào xoáy, Thực Nhật che mắt, Thần Hống đẩy lùi |
| Hồi phục | Tịnh Liên hồi ngay và bảo hộ, Thiên Mẫu hồi từng nhịp, Linh Khốc hút sinh lực |
| Phòng thủ | Thánh Thuẫn dùng chung hồi chiêu R, Thần Quốc dựng thiên cung bảo hộ và hồi máu trong vùng |

**Đã kiểm tra** bằng Godot 4.7.2 với dữ liệu thử. Cả 16 chiêu, hai bộ chiêu, thủ hộ, hồi máu, lệnh giữ chỗ, mốc rèn, động phủ và giới hạn thưởng đều đạt. Qua 50 nhiệm vụ, 10 trận, hai kết thúc, năm chặng 51–100, nhập môn, mở rộng, sáu trường hợp rút lui và sáu vùng báo chiêu boss. Đồ Giám hợp lệ 638 mục. Đã xem một số khung hình trong game. Lượt cuối chỉ kiểm tra lại phần cây chiêu và hình ảnh có thay đổi.

**Còn mở** Việc thử dài ngày để cân bằng kinh tế và thời gian lên cấp, đo hiệu năng trên nhiều máy, duyệt từng hoạt ảnh ở nhiều góc máy, mở rộng bản đồ riêng và rà toàn bộ vật phẩm theo Master Spec vẫn cần thực hiện. Các hệ số mới là mức thử nghiệm. Online tạm dừng.

<details>
<summary>Mô tả gốc để tạo ba bộ hình</summary>

**hero/divine_arts.png**

A square game inventory texture atlas for a xianxia divinity mage, EXACT uniform 4 by 4 grid, sixteen square icons, cells perfectly edge to edge each 25% width and height. No text, labels, outlines, frames, gutters or separators. Each icon on its own dark indigo smoky background blending into adjacent cells. Vivid hand painted chunky pixel art, bold bright readable central subject occupying 70% of each tile, sparkling curved brushwork, deep shadows, intricate details. Row 1: golden feather wing, radiant ivory skull wearing gold crown, twin turquoise spirit flames, luminous gold healing lotus. Row 2: emerald poison fang dripping venom, purple ghostly grasping hand, azure soul vortex, blooming green poisonous flower. Row 3: teal banshee face, eclipsed violet sun, roaring golden lion, golden angel wings sheltering a crystal. Row 4: crowned skeleton with sapphire armor, ivory celestial goddess with halo, golden thunderbolt from a cloud, luminous heavenly jade palace floating on golden clouds. Each subject centered within its tile with ample padding. Square 1:1.

**hero/divine_forms.png**

One large square transparent PNG video game combat effects sprite sheet, a strict 4 column by 4 row regular grid of SIXTEEN separate fully isolated freeform detailed spell effects, perfectly centered in equal square cells. TRUE transparent alpha clear separation around all subjects. Original xianxia Chinese high fantasy HD pixel art, high definition painterly sprites with sharp luminous details, thick saturated colors, dramatic sparkling highlights, frothy elemental wisps, readable at small size. No icon tiles, no cards or background, NO BORDERS, NO TEXT, no geometric glyphs. Each sprite occupies 80 percent of its cell. Row 1 left to right: sweeping golden feathered wing crescent with scattering luminous feathers; ivory animated skeleton soldier in gold lamellar armor attacking with halberd; twin blue ghost wisps dancing together with flowing tails; large luminous golden healing lotus in full bloom with cascading petals. Row 2: emerald spectral viper lunging down dripping acid from fangs; huge spectral purple claw rising grasping from smoke; blue whirlpool of twisting screaming souls; poisonous green and magenta lily releasing plumes of spores. Row 3: teal wailing female ghost with streaming hair; magical eclipse with purple solar corona and angry dragon coiling around it; radiant golden roaring lion head; white and gold angel wings curved protectively around a blue faceted shield. Row 4: towering horned skeleton king in indigo armor; luminous majestic goddess in white gold robes and flowing sleeves reaching down; brilliant curving branching golden lightning strike from a dark storm cloud; ethereal jade temple palace among golden clouds with celestial waterfalls. No cropping or touching adjacent sprites. Strict equal grid, each center exactly 12.5%,37.5%,62.5%,87.5% of width and height.

**hero/divine_graces.png**

Square game asset texture atlas EXACT 5 columns by 5 rows, 25 equal square icon cells filling canvas edge to edge. Every motif centered in its own cell, 15 percent dark breathing space, uniform very dark midnight navy background with no borders, absolutely no text or marks. Sumptuous detailed hand-painted Chinese divine fantasy RPG pixel art emblems, luminous, finely shaded ornate gold filigree, beautiful high contrast readable silhouettes. No crossing cells. EXACT ORDER left to right: Row 1: a golden crowned skeleton flanked by teal ghost for holy summoning; armored skull guardian helmet; jade spirit paper lantern with ghost; wrathful luminous golden deity face; ruby crystal heart. Row 2: heart sprouting green leaves; fiery critical impact flaming fist; bat fangs with red blood; deep blue glowing mana pearl; spiraling turquoise mana fountain. Row 3: open treasure chest; purple cut jewel in ornate gold; stack of ancient Chinese cash; lucky jade fish; winged speed boot. Row 4: two rapid striking golden fists; mage's purple spellcasting hand; sapphire sandglass; golden seated Buddha body meditation; pale green departing spirit with trailing robes. Row 5: glowing violet third eye; blazing gold divine heart with white wings; muscular golden armored torso; ivory divine feather blessing with golden particles; brilliant white-gold radiant star of holy light in a palm. Polished lavish unique and meaningful details. All cells equally sized, exact 5x5 grid.

</details>

Tạm dừng kết nối máy chủ và thử tải. Phần bên dưới ghi lại công việc online trước đó.

| Bước | Kết quả trong bản chơi đơn | Xác minh |
|---|---|---|
| 1 · 2.4–3.1 | F3 cho đổi đạo một lần tới hết 3.5. Bước 2.6 cần linh thú thi triển thành công. Bước 3.1 dùng Đạo Ấn đã nhận. | Đạt cả hủy ngắm, đổi đạo và tải lại. |
| 2 · 3.8–3.9 | Sứ giả ngoài Trúc Lâm, Diệp Ninh và Mộc An hỗ trợ. Đổi dấu mỗi 20 giây, giữ ấn 3 giây, ấn sau ở 60% HP. Home để thử lại gần trận. | Đạt kiểm tra ngắt ấn, đổi dấu, thử lại, sát thương vượt ngưỡng và nhận linh mạch một lần. Đã xem hình trong game. |
| 3 · 4.1–4.8 | Điều kiện độ kiếp hiển thị trong Tu luyện. Thiên Kiêu Đài dùng bóng phản chiếu nhân vật. | Đạt kiểm tra điều kiện nhiệm vụ. Đã xem hình trận 4.7. |
| 4 · 5.1–5.8 | Băng cần giữ khoảng cách, lửa cần né cú vồ, biển cần khóa hai thủy linh bằng một Q. Từ 5.4, Tu Tiên tăng tầm Q 35%, Tu Thần tăng bán kính Thánh Triệu 50%. | Đạt kiểm tra hộ thể và hai biến thể. Tỉ lệ đang dùng để thử cân bằng. |
| 5 · 6.1–6.7 | Q mở Lĩnh vực trong trận Huyết Trận Linh. Giữ hai kết thúc. Hồi ức được đánh lại, thưởng thêm 10 Linh Thạch một lần mỗi tuần theo giờ máy từ thứ Hai. | Đạt hai kết thúc, tải lại, đánh lại và đổi tuần. |
| 6 · Huyết Ma | Ngoại hình riêng, bốn tư thế. Huyết Trảo, Đoạt Phách và Vạn Hồn Kiếp có điện đỏ từ bộ Electricity Shock 1.1. | Đã xem hình trong trận 3.8 và căn hiệu ứng theo tay, ngực, điểm trúng. |
| 7 · Tu Thần | Q Thánh Triệu đánh diện rộng, gọi khô lâu hộ pháp và vong linh gieo độc. Đích đến là Thần Minh. | Đã thử sát thương triệu hồi, độc, miễn thương khi còn ấn. Hộ vệ đi theo Q, chưa có cây kỹ năng riêng. |
| 8 · Tu luyện | EXP theo phụ lục B, trần mỗi 10 cấp, giữ tối đa 150% EXP. Mốc thời gian Luyện Khí giảm từ 10 giờ xuống 25 phút. Thêm nhiệm vụ ngày và EXP nghỉ từ cấp 20. | Đã kiểm tra EXP dư, lưu cờ thưởng, độ kiếp và dừng ở ID 14. |

### Hành trình 51–100

Hoàn thành 6.7, thắng hồi ức đầu tiên và vượt kiếp lên Luyện Hư. Nhấn F3 xem nhật ký, G tìm mục tiêu. Dùng lại năm bản đồ ngoài trời với bãi quái theo cảnh giới. Thưởng một lần mỗi chặng gồm trang bị và 10 Linh Thạch.

| Cấp | Cảnh giới | Khu vực | Thử thách | Thời gian hạ quái bằng J ước tính |
|---|---|---|---|---|
| 51–60 | Luyện Hư | Trúc Lâm | Đóng ba khe riêng và giữ trận nhãn 5 giây | 3,22 giây |
| 61–70 | Hợp Thể | Hàn Nguyệt Hồ | Q phá nhân ấn, Z hoặc X phá thú ấn | 3,51 giây |
| 71–80 | Đại Thừa | Đồng Kim Diệp | Chặn ba đợt yêu binh, hồi sức giữa đợt | 3,51 giây |
| 81–90 | Độ Kiếp | Xích Vân Cốc | Né sét, phá lôi tâm, thiền 4 giây | 3,80 giây |
| 91–100 | Nhân Tiên | Thiên Khuyết | Hạ Chấp Niệm và giữ lời nguyện khi viên mãn. Tu Thần nhận danh xưng Thần Minh trong nhật ký. | 4,39 giây |

Godot 4.7.2 · Đạt check_story, check_initiation, check_expansion, check_boss_retreat và check_boss_marks. Có 50 nhiệm vụ gốc, 10 trận truyện, hai kết thúc, năm chặng mới. Thử bằng trạng thái dựng sẵn và kết thúc nhanh một số trận. Thời gian đánh tính từ HP, sát thương và tốc đánh trên một quái mẫu mỗi chặng. Chưa đo mọi trang bị hoặc linh căn.

Tổng 2.335.423.568 EXP. Nội suy theo giả định nguồn EXP của Master Spec cho 25 phút đến cấp 10, 12 ngày tới 50 và 270 ngày tới 100. Đây là mốc mô hình, chưa xác minh bằng chơi dài hạn.

### Tài sản hình ảnh và prompt gốc

Cả hai PNG nền trong suốt được tạo bằng imagegen tích hợp.

- hero/huyet_ma.png — A single square transparent game sprite sheet, exactly 2 columns x 2 rows, four equal square cells, same original Xianxia blood demon emissary in 4 poses. Center each full figure inside its quadrant with generous clear padding. Clean chunky HD pixel art, crisp ink clusters, high contrast. Front facing imposing floating armored male wraith, ivory oni mask, gigantic curved obsidian horns, long wild silver hair, ornate blackened bronze dragon pauldrons, fierce glowing red heart gem, tattered flowing vermilion silks and smoky crimson ghost tails curling up at both sides. Upper left idle with claws low, upper right both claws raised charging, lower left lunging attacking with a claw reaching out, lower right staggered head bowed kneeling. Consistent size, colors, outfit, baseline. No floor, no shadow, no text, no borders or grid, no overlapping cells, no background, transparent alpha.
- hero/tu_than.png — Square game sprite atlas on transparent alpha, 2x2 equal cells with ample clear space between each full figure. Chunky high-contrast hand-pixeled HD pixel art for an original Vietnamese xianxia fantasy RPG, 3/4 view facing right. Upper left an ivory skeleton warrior with a gilded winged helm, ragged blue silk, jade glowing eyes and ornate curved gold sabre in guard pose. Upper right same skeleton lunging and striking. Lower left a floating pale turquoise spectral spirit priestess with white hair, ornate radiant gold headdress and flowing teal and ivory robes tapering into curling wisps, hands clasped. Lower right same spirit casting magic with hands outstretched and poisonous green fire in palms. No grid, no text, no ground or shadows. Keep each entirely inside its own quadrant.

---

# Thiên Nghịch Online 1.0 — tiến độ theo mục 13

Nhánh codex/tn-online-v1 từ fa5d1c3. Mỗi gói cần bằng chứng trước khi chuyển tiếp. Chỉ bật nội dung đã nghiệm thu. Không nhập tài sản offline.

## P0 — đạt điều kiện chuyển sang luật thuần

- Godot 4.7.2 ed1daf0bf, Node 24.24.0, i7-1260P. Không tìm thấy psql trong PATH. Graphify 1.630 nút, kiểm tra sạch trước sửa. Đồ Giám list exp chỉ ra shop/expand, không có profile online.
- Mốc cũ của game.gd gồm save_state/load_state v7, kill_xp 25/33/165, cộng xu riêng, mất EXP khi chết. src/stage/journey.gd có luồng EXP và xu riêng. Không cộng song song hai luồng. gear/progress chuyển số dư sang journey. gear/market và inventory đồng bộ hai chiều. loadout, loot_service, field_loot, treasury, estate ghi xu. Kiểm tra cả village_law, console và lệnh quản trị trước nối server. Không dùng client làm nguồn phát thưởng.
- Chạy Godot --headless --path . --script tests/online/run.gd -- test offline trên fixture tạm. L92 realm 14 bước truyện 3.2 XP 321 xu 123, exit 0. Bộ nhớ tĩnh tại mẫu 346409609 byte. Chưa đo FPS hoặc tải. Khi đo dùng mục 10.3, cùng seed, 30 giây làm nóng và 3 lượt 120 giây, tách CPU/GPU.
- node --test tests/online/rules.test.mjs ban đầu báo thiếu module. Khóa kiểm tra việc gửi lặp và đổi ngày trước khi viết luật.

## Các bước phụ thuộc

1. P1 — cấu hình §11.1, CSV từ A so B, profile mới và luật TypeScript BigInt. Kiểm tra T01–04, T07–12, T16, T19, đường 1.0–3.9 và gợi ý F3. Chỉ dùng dữ liệu thử.
2. P2 — tách scene Godot headless, phiên ENet và dịch vụ Node nội bộ. PostgreSQL theo §11, khóa theo thứ tự, biên nhận trước revision, ledger, túi, shop, rèn, hộp nhận. Chạy T11/14/15/17 trong DB cô lập, chợ thật tắt.
3. P3 — đội 2–5, hai đồng môn máy, ấn Huyết Ma, thưởng chung và riêng, đồng bộ vùng. T05/06/13/20, 180 trận, tải 10/30/60/100, kiểm tra F3 với 10 người mới. Chỉ sau đó mới thử kín cấp 20.
4. P4 — mở 30 rồi 40 rồi 50, động phủ, thú, hồi ức, T18 và đo 7 ngày trước mỗi lần tăng.
5. P5 — ví tự do, chợ, bang và đấu chuẩn hóa. Đối soát từng xu, thử mua/hủy đồng thời và tắt riêng từng chức năng.
6. P6 — dải 51–100 từng 10 cấp, cần bản đồ, truyện, kiếp, đồ, kinh tế và đường chơi đơn mỗi dải.

Áp dụng S1–S6 của phụ lục C cho đo tải, phân kênh, server, nội suy, hiển thị và ID. S7–S8 cho giao dịch P2. S9 cho đối soát nguồn và tiêu hao. Không đánh giá nhịp dài hạn bằng dữ liệu mô phỏng.

## Báo cáo nghiệm thu trên codex/tn-online-v1

| Gói | Đã kiểm tra | Phần còn thiếu |
|---|---|---|
| P0 | Đạt điều kiện save tạm, đường ghi và CPU | Chưa đo FPS release |
| P1 | Đạt các ca luật thuần mục 13. Mô phỏng 1.0 qua 3.9, L20 và 19 điểm. Đã xem F3 từ snapshot thử và kiểm tra tín hiệu Đi tới | Chưa điều hướng online thật, giao diện đổi đạo, ghim và bộ chiêu. Chưa đo thời gian chơi |
| P2 | Đã kiểm tra T11/14/15 và save T17 trước đó. PostgreSQL 18.7, vé thử, 9 người tranh một UID, rèn lặp, thoát sau COMMIT, hộp nhận và chuyển rèn | Chỉ chạy cục bộ. Thiếu đăng nhập tài khoản thật, khôi phục trận khi vùng chết, đồng hồ chung nhiều nhân vật, shop đầy đủ. Chuyển rèn mới nhận cùng mẫu đồ |
| P3 | Trận 3.8 chơi được tại Trúc Lâm. 10 bot, 4 trận, 10 người sang 3.9. Đã đo mạng, mô phỏng chiến đấu và thử hai cửa sổ | Chưa đủ phát hành. Thiếu hành trình client liên tục từ 1.0, đấu đội ngoài 3.8, ghép đội tự động, chat an toàn, Cần/Nhường và phục hồi khi mất máy chủ |
| P4–P6 | Khóa theo mục 13 | Chưa đủ điều kiện P3 và số liệu thực tế |

### Mã và dữ liệu

- data/online/v1/config.json và levels.csv mới, trần 20, chợ, xếp hạng và EXP trả phí tắt. Bảng đến 100 dùng cho luật và kiểm thử. Không sửa dữ liệu offline hay codex_edits.json.
- services/economy/src gồm rules.ts, story.ts, store.ts, gateway.ts và party.ts. Migration 001.sql chỉ chạy trong schema thử. Số dư từ fixture. Đồ từ bậc 5 tắt trong roll boss. boss_grants ghi quyền nhận mảnh, chưa có đường tiêu dùng hoàn chỉnh.
- online/server/main.gd và region.gd chạy ENet headless 30 Hz. tests/online/network.mjs khởi động server riêng với vé dùng một lần. Client mặc định vẫn offline. Client thử online riêng ở online/client/main.gd. game.gd và hero/main_story.gd giữ sổ cũ khi thiếu snapshot. Không dùng save v7 làm chứng thực.
- gear/tiles.gd, inventory.gd, field_loot.gd và shock/electric.gd dùng ShockFizzle 3×3, FlarePlasma 4×4 và Eletric Flipbook 2×2. Đối chiếu byte trong v1.1.unitypackage. Chỉ thay hình vẽ trong phần đã xử lý. Không chuyển prefab Unity hay sửa toàn bộ đồ họa cũ. Đã xem khung nhặt đồ và F3 trên Iris Xe, chưa đánh giá chuyển động dài hoặc thiết bị khác.
- tools/index_game.py bỏ qua node_modules, thêm TS, mjs và SQL. Đã cập nhật graphify-out, 1.752 nút.

### Kiểm tra lặp lại

- Node 24.24.0. Cài phụ thuộc bằng npm ci trong services/economy nếu cần. npm run check đã qua TypeScript strict.
- Từ gốc chạy node tests/online/balance.mjs. Đã so 100 dòng với phụ lục B và thu được forge 53.6232 100.
- powershell.exe -NoProfile -File tests/online/check.ps1 chạy các bước trên cụm PostgreSQL tạm, xóa cụm khi thoát. Có thể tách bằng -Mode db, network, visual hoặc play. Dùng gói PostgreSQL cục bộ trong services/economy/node_modules. Không cần đường dẫn tạm từ lượt P0.
- Godot --headless --path . --script tests/online/run.gd -- test offline kiểm tra save. Lượt đồ họa bỏ --headless và truyền TN_HINT từ guide cho trường hợp thiếu hai Yêu Đan. Không chạy lại mọi bản đồ.
- .\tools\index_game.cmd --check cho Changed rỗng. git diff --check sạch.

### Quay lui

Dừng tiến trình thử. Giữ thay đổi hiện tại trong nhánh riêng trước khi chuyển về main tại fa5d1c3. Không cần chuyển đổi save hay khôi phục DB. Nếu chỉ bỏ VFX, hoàn nguyên cùng nhóm gear/tiles.gd, gear/inventory.gd, gear/field_loot.gd và shock/electric.gd rồi cập nhật Graphify. Không dùng reset toàn cục.

## P2–P3 · Kết quả 22/12/2026

**Chơi thử** bằng Choi Huyet Ma Online.cmd. Enter bắt đầu với hai đồng môn máy. WASD di chuyển, Space đánh, Q dùng chiêu, Shift né, R thử lại sau khi thua, Esc thoát. Để mở hai hoặc ba cửa sổ dùng powershell.exe -NoProfile -File tests/online/check.ps1 -Mode play -Players 2 hoặc 3. Nhấn Enter ở từng cửa sổ. Chạy cục bộ, nhân vật thử L19 tại 3.8. Đóng hết cửa sổ sẽ xóa dữ liệu của lượt thử. Không chép hồ sơ cá nhân vào DB.

1. **P2, phiên và tài sản** — store.ts, gateway.ts, db.test.mjs. 19/19 bài kiểm tra Node qua, TypeScript strict qua. ClaimMail, TransferForge, biên nhận và khóa theo UID. Cùng encounter trả đúng kết quả cũ, encounter khác sau 3.9 không cấp lại. Mảnh boss dùng chung hạn mức ngày. Đã kiểm tra tiếp nhận lệnh sau thay phiên và từ chối phiên cũ.
2. **P3, gameplay** — online/client và online/server. Trận riêng trên bản đồ 2.5D thật. Dùng lại sprite Dực Vệ nhuộm đỏ cho sứ giả, không có bộ hình Huyết Ma riêng. Godot headless 30 Hz, điều khiển theo số thứ tự trên kênh 0, lệnh tin cậy kênh 1, trạng thái riêng mỗi trận 10 Hz kênh 2. Máy chủ tính di chuyển trong phạm vi trận, trúng đòn, hồi chiêu, MP, phá giáp và choáng 6 giây. Đổi dấu mỗi 20 giây. Giữ ấn 3 giây, ấn sau mở tại 60% HP. Người máy không nhận thưởng. Khi thắng, máy chủ chờ DB ghi tiến độ 3.9 cùng phần thưởng rồi thông báo. Kiểm tra trực quan solo và 2 cửa sổ ở tick 168, xác nhận gói điều khiển đến server, ấn đầu bị phá và có sát thương. Chưa chơi tay hết trận.
3. **Tổ đội, T20** — tests/online/net.gd và network.mjs. 10 tài khoản ảo đăng nhập và thay phiên một tài khoản trước trận. Hai đội 5/5 rời đội rồi ghép 3+3+3+1, người đi đơn có 2 NPC. Bốn trận thắng sau 5.206 / 5.764 / 5.812 / 5.833 tick, tương ứng 173,5–194,4 giây. Thêm 50 ms mỗi chiều, bỏ 987/49.399 gói. DB có 4 encounter và 10 phần độc lập, mỗi người đúng 5 mảnh và revision 1. Chưa kiểm tra đăng nhập lại giữa lúc giữ ấn. T13 trước đó mới có danh sách 50 phần tử và tranh chấp DB 10 tài khoản.
4. **Hiệu năng** — Godot --headless --path . --script tests/online/raid.gd trên i7-1260P. 120 tick mỗi mức với peer ENet cục bộ đã gán phiên thử, xử lý input và snapshot. p95 lần lượt 0,853 / 1,663 / 2,375 / 5,319 ms ở 10 / 30 / 60 / 100 kết nối. Dữ liệu trạng thái 2,6–3,4 KB/s/người trước overhead. Không tính khởi tạo tài khoản, DB hay tải dài hạn. Đây là phép đo riêng với 10 người chơi ảo.
5. **180 lượt tự động** — mỗi dòng 30 seed 38000–38029, cùng cấu hình kỹ năng và tài nguyên đầu trận, không thuốc. Năm mục tiêu nối tiếp. NPC bị vô hiệu hóa, không cần phá ấn. Giáp chỉ dùng ở bài boss. TTK tính giây, choáng là số giây boss bị choáng trung bình mỗi lượt. Chưa đưa trang bị thật của người chơi, khống chế nhân vật hoặc kỹ năng diện rộng vào so sánh.

| Đạo | Bài | Thắng | DPS | Sát thương/MP | TTK p50 | TTK p90 | Choáng |
|---|---|---:|---:|---:|---:|---:|---:|
| Tu Tiên | Đơn | 30 | 16,29 | 1,10 | 5,60 | 5,73 | 0 |
| Tu Thần | Đơn | 30 | 19,52 | 1,28 | 4,70 | 4,83 | 0 |
| Tu Tiên | Năm | 30 | 13,74 | 2,01 | 33,30 | 34,67 | 0 |
| Tu Thần | Năm | 30 | 14,10 | 2,02 | 32,47 | 33,27 | 0 |
| Tu Tiên | Giáp | 30 | 21,66 | 4,45 | 108,40 | 108,53 | 29,33 |
| Tu Thần | Giáp | 30 | 21,85 | 4,45 | 107,50 | 107,63 | 30,00 |

**Quyết định** giữ hệ số hiện tại và trần 20. Không đủ bằng chứng giảm sức mạnh một đạo. Chưa mở P4. Lượt sau cần kiểm tra khôi phục phiên đang đánh, đồng bộ lại nhân vật thật và UI tiến độ trước khi mời người chơi mới.

## Tu Thần · Quang Dực

1. Đã thay ảnh Quang Dực trong cây kỹ năng, bộ chiêu và thanh phím tắt. Các biểu tượng Tu Thần khác dùng ảnh gốc với bộ lọc thu nhỏ.
2. Đã chuyển sang tự lướt sau 0,8 giây tụ sáng. Bấm ô đã gán Quang Dực để dùng, không cần bấm thêm F hoặc Shift. Tốc chạy tăng 35% trong 3,8 giây tính từ lúc dùng chiêu.
3. Bậc 1–4 lần lượt có 3, 4, 5, 5 nhịp. Mỗi nhịp tìm địch trong 460 bước, ưu tiên mục tiêu gần nhất chưa khóa. Nếu chỉ có một địch, nhân vật lướt chéo quanh địch, mỗi lần đổi hướng 144°. Nếu không có địch lúc tụ xong, nhân vật lướt thẳng một lần theo hướng mặt. Vật cản có thể ngắt chuỗi.
4. Mỗi địch chỉ nhận một lần sát thương mỗi nhịp. Lần đầu trong chuỗi nhận đủ sát thương, các lần sau nhận 25% mỗi lần. Chiêu không đẩy lùi quái. Giữ hồi chiêu và chi phí theo bậc. Shift vẫn là né thường, F giữ chiêu riêng.
5. Đã tăng sáng nhân vật, giảm sáng cảnh nền trong chuỗi, thêm tàn ảnh và sét xanh vàng từ Electricity & Shock. Mỗi nhịp phát tiếng gió và điện, nhịp kết có sấm trầm.
6. Đã thử 16 chiêu trong Godot, không có lỗi. Kiểm tra cả bốn bậc, ưu tiên mục tiêu, năm lần trúng trên đường sao khép kín, lướt thẳng, dừng trước cây, hết hiệu lực, né thường và dữ liệu âm thanh. Đã xem khung hình trong trận. Chưa nghe trực tiếp qua loa.

<details>
<summary>Mô tả dùng để tạo hai ảnh Quang Dực</summary>

**[Biểu tượng](../hero/quang_duc_icon.png)**

Paint one square video game ability icon for a celestial speed dash called Quang Dực. High impact, legible even at 44px. Two symmetrical outstretched feathered wings with white-hot cores, ivory feathers, gilded ornate shoulder filigree and long upcurved tips, emerging from a brilliant little gold-white star at their shared root. Strong sweeping motion, flowing gold luminous wisps and a few shimmering stardust particles streaming downwards from the base of the wings to evoke flying with incredible speed. Angelic Chinese xianxia cultivation fantasy. Behind the wings, very dark midnight indigo fading into a deep cobalt ethereal cloud. Rich saturated gold and cold-white highlights against deep shadow, heroic, exquisite hand-painted details, large simple readable silhouette. The wings fit within a circle, with outer tips at 10 and 2 o'clock and center at 6 o'clock. Full bleed image, centered, no visible circle, border, frame, text, figures, lettering, or objects except the two feathered wings, star, magic and sky.

**[Đôi cánh nền trong suốt](../hero/quang_duc.png)**

Create a polished isolated transparent PNG fantasy video game VFX sprite. A wide LANDSCAPE 2:1 image showing ONLY ONE PAIR of magnificent luminous celestial feathered wings, spread up and outward in a graceful wide V, left and right mirrored, viewed straight from behind. NO body, person, halo, text, circle or border. The two small wing roots are low and near the horizontal center, separated by a tiny clear gap of 3%, never touch across center. Each wing has a graceful crane-like swept arched shoulder, long individually readable tapered primary flight feathers, layers of detailed shorter downy ivory feathers cascading beneath, a few exquisite curling antique gold filaments in the upper feathers. Hand-painted ornate xianxia Chinese divinity magic, warm brilliant white-gold light, metallic amber depth between individual feathers, pearl white and pale lemon illuminated feather edges with small cyan opalescent glints. Rich contrast even when scaled down, elegant refined readable silhouettes. The outermost long tips point upwards to the upper left and upper right. Clean transparent spaces between spread feather tips. Both wings entirely visible and occupying the full width with a small 4% clear margin, no cropping. No glow cloud, cast shadow, environment, background, sparkles outside the feathers, no other objects.

</details>

## Sơn Hà Đồ và cổng liên vùng

1. M mở bản đồ khu vực. Trở lại hoặc Esc mở sơ đồ. Esc lần nữa đóng. Hướng mặt hiện trên màn hình. Bản đồ và bản đồ nhỏ có bốn hướng. Đã sửa tỷ lệ đường, nhà và cây trên bản đồ Vân Khê.
2. Có 15 địa danh và 20 đường nối hai chiều. Sơ đồ không còn dải hướng dẫn, nút dẫn đường hay tuyến chấm nối. G tiếp tục theo nhiệm vụ. Chưa triển khai truyền tống trận. Hồi sinh, vật phẩm hồi thành và vào trận hồi ức vẫn theo cơ chế riêng.
3. Thôn Trúc An mở từ Luyện Khí, Thành Ngọc Kinh từ Nguyên Anh, Thôn Vọng Hải từ Hợp Thể sau khi mở hành trình tương ứng. Các trạm dùng cảnh an toàn, y quán, chợ và chức năng sửa có sẵn. Nhãn PK chỉ vùng chiến đấu dự kiến. Không bật đấu người chơi trực tuyến.
4. Bản lưu giữ nguyên các dấu khám phá cũ, thêm ô cho từng vùng 9–16. Không suy đoán đã khám phá một vùng từ việc từng đi địa hình trùng mẫu. Đã bỏ thao tác lưu hai lần ở cùng một lần chuyển cổng.
5. Đã kiểm tra bằng Godot với hero/check_story.gd (maps shots), hero/check_initiation.gd và hero/check_story.gd (test offline). Đã kiểm tra liên kết và đường đi của các cổng, đổi vùng thực tế qua một cổng, điều kiện Ngọc Kinh, dịch vụ, 50 chuỗi nhiệm vụ, 10 trận, hai kết thúc và năm chặng 51–100. Đã chạy lại kiểm tra bản đồ sau khi bỏ dẫn đường.
6. Rê chuột trên địa hình để nâng mảnh bản đồ và làm sáng viền. Các vùng bị khóa phủ mây tiên trắng ngà và xám bạc. Lần đầu xem sau khi mở khóa, mây tan trong 2,4 giây. Trường atlas_seen ghi nhận những vùng đã xem hiệu ứng, độc lập với discovered. Bản lưu cũ giữ nguyên các vùng đã mở. Đã kiểm tra 15 vị trí, ảnh khi khóa, khi mở và khi rê chuột.

7. Đã vẽ lại 15 địa danh trên một tranh pixel liền cảnh, căn ranh giới theo các dãy núi, lưu vực và thành quách. Mây có hai lớp trôi, tan theo độ dày. Đã kiểm tra lại bằng Godot ở trạng thái khóa, đang tan, mở hết và nâng vùng.

<details>
<summary>Mô tả tạo hai lớp tranh Sơn Hà Đồ</summary>

[Địa hình](../hero/son_ha_do.png)

Create an entirely original very wide 16:9 full bleed landscape game world map for a Chinese immortal cultivator pixel RPG. Use the images as mood, perspective, color and artistic references. A continuous aerial map in the style of antique Chinese shanshui silk scrolls, rendered as luxurious 32-bit pixel art, small clean visible square pixel clusters, stepped crisp ink outlines, restrained hand-pixelled shading, no vector shapes, no blurry oil painting. Deft charcoal lines, muted mineral jade, pale celadon, straw, sepia, silver ink, dusty sienna, faded indigo, tiny vermilion accents. Light aged ivory silk underpainting. No UI, border, symbols, lettering or labels. No horizon. Populate the whole image. Varied heights, deeply ridged mountains with trees growing on top of cliffs, drifting thin long bands of white and pale gray Chinese mist partially separating regions, tiny wooden bridges, detailed temples, houses and paths at miniature scale. It is ONE panoramic seamless unified illustrated map with 15 distinct landmarks. Leave room between the landmarks. Don't draw a grid. The following locations in percentages matter.
Across the upper third, from left to right: golden ginkgo woodland valley at x11%, bamboo mountain grove with a waterfall x30%, very high silver snow peaks with a temple x51%, a tall green karst grove with a hanging walkway x71%, pale blue lake with tiny twin island shrines x89%. 
Middle third: at x12% small sunny riverside rice village with traditional wooden houses, arched footbridge, crops and distant peaks. x32% quiet bamboo mountain hamlet on terrace by jade waterfall. x58% the largest focus, a grand walled ancient Chinese town on a plateau with dozens of black curved roofs, temples, pagodas, pale red walls, miniature maze of houses with gold windows as in settlement references. x83% small waterfront fishing port with timber piers and tiny boats.
Bottom third: lower left x10% peaceful noble country estate and gardens in apricot orchard. x31% rugged cinnabar red volcanic ravine and red maples. x49% icy crescent lake with sharp misty snow mountains. x59% bottom edge a divine mountain temple with glowing golden roofs. x73% dark stormy purple thunder peaks. x91% a spectacular night bridge with amber lanterns high across a misty chasm in blue ink. Blend them naturally into the same detailed living scroll. No figures or decorative frame, no large graphics or game markers.

[Mây tiên](../hero/tien_van.png)

A 16:9 landscape video game texture, Chinese ink and silk PIXEL ART. Create a standalone continuous bank of immortal realm clouds for a bird's-eye ancient Chinese world map, filling the entire canvas from edge to edge top to bottom. Use the references for the traditional outlines and scroll aesthetic of the wispy clouds only. The whole image is pure clouds with NO landscapes visible. Floating, distinctly shaped auspicious Chinese xiangyun clouds, broad organic rolling lobes and hooked curly wisps that curl back into spiral tips like a ru yi, layered long and low horizontal white feathery silk streamers through the contours. Varied groups, subtle natural irregularity, not a repetitive graphic wallpaper. Pearl white upper edges kissed by warm pale ivory, silvery dove gray shadows, dusty light gray-blue depths, light smoke shadows. Redolent of an elevated celestial fairy realm. Muted subtle hand drawn fine ash gray contours, touches of muted champagne rimlight, harmonious low saturation. Visible crisp pixel texture with restrained color clusters, old-school high-end 32bit RPG environment, almost flat softly tiered decorative cloud forms. About eight to ten overlapping cloud groups across the width, five to six levels down. Uniform scale throughout, viewed from above, no perspective vanishing point, no horizon, NO open sky, NO sun, NO mountains, NO land, NO structures, NO objects, NO text or symbols or borders, NO dark black mist, no storm. Cloud banks continue right up to and beyond all edges.

</details>

## Cảnh quan 2.5D và chuyển động thực vật

- [x] Tách 36 PNG thực vật (12 nhóm × 3), 4 thắng cảnh, 6 lớp hiệu ứng trong `hamlet/canh/`. Các tên `_01` đến `_03` là biến thể hình dáng.
- [x] `hamlet/scenery.gd` bố trí bằng tọa độ cảnh, dùng bộ số ngẫu nhiên riêng. `hamlet/scenery.gdshader` điều khiển tán, cành, thân, dây rủ, cỏ, sen và cánh hoa. Linh thảo dùng vị trí hái hiện có. Sơn Hà Đồ hiển thị núi và mây khi rê chuột ở vùng đã mở.
- [x] Godot offline kiểm tra đường đi, mở vùng, 46 tài nguyên, chuyển động tán và gốc trúc. Đã xem mẫu Vân Khê, Trúc Lâm, Hàn Nguyệt Hồ, Sơn Hà Đồ ở 1152×648 hoặc 1440×810. Chưa rà hết mọi góc máy hoặc đo FPS từng vùng.

<details><summary>Mô tả tạo các lớp ảnh</summary>

Create one TRANSPARENT production game sprite sheet, portrait 3:4 aspect ratio, precisely THREE equal columns and FOUR equal-height rows. Exactly 12 distinct, stand-alone cut-out sprites with transparent alpha gutters. Treat as 12 equally sized SQUARE cells with centers x=16.67%,50%,83.33% and y=12.5%,37.5%,62.5%,87.5%. Fill about 80% of each cell, even gutters, generous invisible padding around every sprite. Keep all branches, objects and roots INSIDE their own cells. No clipping. Absolutely NO borders, lines, shadows, terrain platforms, pots, backdrop, grid marks, numbers, labels, text or characters. Beautiful detailed Chinese immortal cultivation fantasy 2.5D RPG pixel art, crisp square pixel clusters, tasteful dark colored pixel edges, layered dappled afternoon light catching individual leaf sprays, luminous tips, deep cool jade shadows, rich natural color variations, consistent soft lighting from upper left. Mostly frontal view from slightly above (isometric adventure camera), clearly visible highlights across tops. Use the reference pictures for palette and artistry. Distinct silhouettes within every row. All trees stand fully upright on their bare roots at bottom center of each cell. Tall strong textured trunks.
Top row: THREE ancient Chinese pine trees, majestic windswept twisted trunks and sculpted tiers of deep sea-green needles, one wide, one tall forked, one bent to the side.
Second row: THREE graceful tall jade bamboo groves, 5-9 slim segmented stems each with lush feathery canopies at different heights, sunlit leaves.
Third row: THREE beautiful mature weeping willows, gnarled trunks, long trailing light chartreuse hanging leaves flowing down like green silk curtains.
Bottom row: THREE flowering peach trees, ancient dark twisting trunks each with rich luxuriant pink blossom canopies, one pale rose, one coral-pink, one deep magenta with lighter tips.

Create one TRANSPARENT production game sprite sheet, portrait 3:4 aspect ratio, precisely THREE equal columns and FOUR equal-height rows. Exactly 12 distinct, stand-alone cut-out sprites with transparent alpha gutters. Treat as 12 equally sized SQUARE cells with centers x=16.67%,50%,83.33% and y=12.5%,37.5%,62.5%,87.5%. Fill about 80% of each cell, even gutters, generous invisible padding around every sprite. Keep all branches, objects and roots INSIDE their own cells. No clipping. Absolutely NO borders, lines, shadows, terrain platforms, pots, backdrop, grid marks, numbers, labels, text or characters. Beautiful detailed Chinese immortal cultivation fantasy 2.5D RPG pixel art, crisp square pixel clusters, tasteful dark colored pixel edges, layered dappled afternoon light catching individual leaf sprays, luminous tips, deep cool jade shadows, rich natural color variations, consistent soft lighting from upper left. Mostly frontal view from slightly above (isometric adventure camera), clearly visible highlights across tops. Use the reference pictures for palette and artistry. Distinct silhouettes within every row. Top row: THREE floating lotus plant clusters viewed from above at a slight angle, 4-7 lily pads each with pink, white, and rose lotus flowers, unopened buds, no water.
Second row: THREE distinct Chinese lingzhi reishi mushrooms in clusters, shiny red-orange kidney-shaped caps with gold creamy growth rings and stems, rich burgundy shadows.
Third row: THREE distinct glowing magical spirit herbs, luminous cyan and mint leaf blades unfurling from the base, with one or more brilliant aquamarine glowing flower buds and tiny starlight glints, clean cutouts.
Bottom row: THREE different low irregular green moss cushions, dense richly textured carpets of soft velvety moss, fern tips, tiny yellow spores, flat and spreading, no container or background.

Create one TRANSPARENT production game sprite sheet, portrait 3:4 aspect ratio, precisely THREE equal columns and FOUR equal-height rows. Exactly 12 distinct, stand-alone cut-out sprites with transparent alpha gutters. Treat as 12 equally sized SQUARE cells with centers x=16.67%,50%,83.33% and y=12.5%,37.5%,62.5%,87.5%. Fill about 80% of each cell, even gutters, generous invisible padding around every sprite. Keep all branches, objects and roots INSIDE their own cells. No clipping. Absolutely NO borders, lines, shadows, terrain platforms, pots, backdrop, grid marks, numbers, labels, text or characters. Beautiful detailed Chinese immortal cultivation fantasy 2.5D RPG pixel art, crisp square pixel clusters, tasteful dark colored pixel edges, layered dappled afternoon light catching individual leaf sprays, luminous tips, deep cool jade shadows, rich natural color variations, consistent soft lighting from upper left. Mostly frontal view from slightly above (isometric adventure camera), clearly visible highlights across tops. Use the reference pictures for palette and artistry. Distinct silhouettes within every row. Top row: THREE distinct dangling leafy vine curtains, thick twisting vines with ivy leaves hanging from the TOP center down and curling into thinner tendrils with a few little lilac blooms. Clean isolated vine sprites, no supports.
Second row: THREE short wild grass tufts with fresh fine sunlit blades, one with white dew, one with tiny white florets, one lime green, low wide shapes.
Third row: THREE medium lush clumps of meadow grass with slender curving blades, some with pink, blue and yellow flowers.
Bottom row: THREE tall fine feathery grass and wild reeds with elegant leaning silver, golden and pearly seed plumes, green blades, root meeting at center bottom.

A landscape transparent 2:1 game sprite sheet of FOUR isolated stand-alone Chinese Xianxia scenic formations for a 2.5D pixel art RPG. Precisely two columns two rows with generous transparent margins between, shapes must not touch. Cut-outs only, alpha background. Very high quality detailed 32bit pixel clusters, elegant painted edges, exaggerated towering vertical scale. The peaks are isolated vertical mountains with very tiny trees, temples, flying birds and long slender waterfalls to show their gigantic height. No sky. Top left: a towering blue-green karst spire with a tiny crimson pagoda at the very top, crooked bonsai pines, streaming tall white waterfalls. Top right: an imposing jade mountain fortress with massive dark tiled gold pagodas, slender bridges, rose blossoms hanging from rocky ridges. Bottom left: icy blue, silver snowy pinnacle with a pale temple, little frozen waterfalls and ancient pines. Bottom right: huge dark red and purple floating mountain with tiered temple gates burning gold in sunset, red maple trees, veils of vapor wrapped around its sides. Complete bases, wisps of cloud partially covering craggy roots. 4 cutouts only, no common ground, no typography, borders, labels, UI, grid lines, or frames.

Create an isolated transparent sprite sheet of 2D game visual effect layers for a beautiful Chinese xianxia fantasy pixel art RPG, hand painted effects rendered in crisp delicate pixel clusters. Landscape 3:2 ratio, exactly TWO columns and THREE rows, six distinct images absolutely separated by 15% transparent gutters, no overlap. Each object lies within its own landscape 2.25:1 cell. No backdrop. Top left: isolated horizontal wispy silver-white thin ribbon of ethereal morning fog, soft and transparent. Top right: another rolling bank of mist, bluish pale and soft tapering off at both ends. Mid left: warm golden dusty sunbeams coming from above left to below right, shafts and floating motes tapering off softly. Mid right: twilight apricot sunset rays with dusty sparks, shafts of warm diffuse light. Bottom left: a cluster of distinct scattered floating pink peach petals torn by wind, no branches. Bottom right: delicate firefly motes with small halos, golden flecks. NO terrain, NO opaque shapes, no grid marks, backdrop, borders, words or lettering; just six separate transparent floating vfx layers.

</details>
