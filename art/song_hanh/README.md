# Thiên Nghịch · Song Hành

Mở [index.html](index.html) bằng trình duyệt trên máy. Không cần máy chủ. [Bảng đối chiếu](../../docs/animation/song-hanh.png) có ảnh gốc bên trái, sprite hướng SW bên phải và hai hàng đứng theo thứ tự hướng của game. Hai bên được đặt gần cùng chiều cao để so tỷ lệ. [sprites.json](sprites.json) là dữ liệu để nạp vào game.

## Kiểm tra hoạt ảnh

- Chọn nam hoặc nữ, động tác và hướng. N nhìn từ sau, S nhìn chính diện. ↑ và ↓ đổi hướng tại cùng pha. Phím cách bật hoặc dừng phát. ← và → bước từng khung, kể cả từ khung cuối về đầu.
- Dùng tốc độ 0,1× hoặc 0,25×, chọn mốc tư thế, kéo thanh thời gian và bật bóng khung trước để xem chuyển động. Bật dịch chuyển để xem bước chân hoặc đường lao. Xem ở 1× khi dùng thương. Phóng to chỉ thay đổi cửa sổ xem.
- Tắt **Lặp xem thử** để dừng ở khung cuối. Nút này chỉ điều khiển trình xem. Trong game hãy đọc thuộc tính `loop`. Tốc độ hiển thị thực tế phụ thuộc màn hình và tải máy.
- Các đòn cùng vũ khí bắt đầu và kết thúc ở cùng thế thủ. Dash, lộn và niệm chú về dáng đứng không vũ khí. Chưa có clip rút hoặc cất vũ khí. Không nối trực tiếp tay không sang thế thủ nếu cần chuyển động rút kiếm.

## Quy ước atlas

Mỗi mục `sheets` là một PNG RGBA nền trong suốt. Ví dụ `nu/nu_SW_spear_vertical.png`. Chỉ nạp sheet đang dùng. Một sheet 4096 × 4096 giải nén chiếm 64 MiB RGBA8. Tránh nạp đồng thời cả bộ.

- Hướng theo chỉ số `actor.gd::heading` là **S, SE, E, NE, N, NW, W, SW**. Trục màn hình X sang phải, Y đi xuống.
- Mỗi ô **512 × 512 px**, pivot **(256, 336)** tính từ góc trái trên. Mỗi hàng 8 ô. Khung `i` tính từ 0 lấy hình chữ nhật `[(i % 8) * 512, floor(i / 8) * 512, 512, 512]`. Bỏ qua các ô đệm sau `frames`. Luôn dùng lọc nearest, nén lossless, không mipmap.
- `sheets[].bounds[i]` là hộp pixel hiện hình [x, y, rộng, cao] trong ô. `anchors[i]` là tọa độ bàn tay phải, trái và mũi vũ khí nếu có. Tất cả theo pixel trong ô, kể cả khi điểm bị che. Trừ pivot để lấy độ lệch từ gốc chân.
- `clips[action]` chứa thời lượng giây, số hàng, số khung, cờ lặp, vũ khí, mốc pha và đường dịch chuyển. Tốc độ chung **60 fps**. Đọc hàng từ trái sang phải, từ trên xuống. Các mốc là chỉ dẫn xem tư thế, không phải thời điểm tính sát thương.

| Clip | Khung | Giây | Phát | Quãng gợi ý (px) |
|---|---:|---:|---|---:|
| idle | 60 | 1,00 | Lặp | 0 |
| walk | 54 | 0,90 | Lặp | 98 |
| run | 36 | 0,60 | Lặp | 164 |
| roll | 48 | 0,80 | Một lượt | 192 |
| dash | 30 | 0,50 | Một lượt | 216 |
| cast | 60 | 1,00 | Một lượt | 0 |
| sword_thrust | 36 | 0,60 | Một lượt | 0 |
| sword_diagonal | 42 | 0,70 | Một lượt | 0 |
| sword_vertical | 48 | 0,80 | Một lượt | 0 |
| spear_thrust | 42 | 0,70 | Một lượt | 0 |
| spear_diagonal | 48 | 0,80 | Một lượt | 0 |
| spear_vertical | 54 | 0,90 | Một lượt | 0 |

## Dịch chuyển và Godot

PNG giữ gốc tại chân. Nhún, nghiêng, thu người và bước đệm nằm trong tư thế. Không có dịch chuyển gốc tích lũy trong ảnh. Chỉ chọn **một** nơi điều khiển vị trí.

1. Nếu gameplay đã di chuyển nhân vật, giữ nguyên vị trí do gameplay tính. Không cộng `forward_px` lần nữa. Với đi và chạy, lấy pha theo quãng đường đã đi chia cho độ dài chu kỳ tương ứng sau khi quy đổi cùng đơn vị. Không áp cả độ dài chu kỳ cũ 123 và độ dài mới.
2. Nếu muốn dùng đường dịch chuyển mẫu, `forward_px` có N + 1 mốc từ đầu khung 0 đến hết khung N − 1. Mỗi bước cộng hiệu hai mốc liên tiếp theo hướng di chuyển trong thế giới, kiểm tra va chạm bằng gameplay. Đổi pixel sang đơn vị logic theo mật độ 2 px/đơn vị và tỷ lệ hiển thị. Ví dụ dash 216 px tương ứng 108 đơn vị ở tỷ lệ 1. Quãng này là lựa chọn cho bản xem, chưa thay đổi cân bằng trong game.

Ví dụ với Sprite2D ở vị trí chân, `sheet` là Texture2D của clip đang xem. Lấy `i` theo thời gian đã phát, không tăng một khung cho mỗi lần vẽ màn hình.

```gdscript
var n := int(clip.frames)
var i := floori(elapsed * 60.0)
i = i % n if clip.loop else mini(i, n - 1)
sprite.texture = sheet
sprite.centered = false
sprite.offset = Vector2(-256, -336)
sprite.region_enabled = true
sprite.region_rect = Rect2((i % 8) * 512, floori(i / 8.0) * 512, 512, 512)
sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
sprite.scale = Vector2.ONE * 0.5
```

## Nhân vật chính trong game

Thanh Liên mặc áo mặc định có cổ V nông viền tím, lộ da ở cổ và thu nhẹ phần ngực để cân đối khi nhìn nghiêng. Áp dụng cả khi chỉ đổi tóc. Giữ nguyên khớp và ngoại trang riêng. Đã kiểm tra 20.192 khung trong Godot, gồm hình cầm kiếm, cầm thương và thiền. Atlas PNG của trình xem HTML còn là bản cũ. Khi đóng gói lại, chạy `export.cjs` trước `pack.cjs` rồi đồng bộ các gói chuyển động, tóc, khớp và thương.

Game dùng Song Hành cho mọi nhân vật chính. Nam dùng Mặc Phong (15), nữ dùng Thanh Liên (36). Mã `starter_hair` cũ và dữ liệu mua ngoại trang vẫn được giữ trong bản lưu. Trang bị phòng thủ chỉ tác động chỉ số. Trang phục và tóc Song Hành cố định khi không chọn [ngoại trang Vân Y và tóc](#ngoại-trang-vân-y-và-tóc). Khi đổi vũ khí, nhân vật chuyển giữa tay không, kiếm và thương. Xích Viêm Thương dùng lại mã 7 của rìu, kể cả trong túi và đồ rơi, nên giữ nguyên phẩm, cấp và cường hóa.

Godot đọc `nam.dat` và `nu.dat` tại `tools/CanhSac/Pixel/SongHanh/`. Mỗi khung đã cắt vùng trong suốt và lưu độ lệch so với chân. Hai gói bổ sung các thế đứng, đi và chạy có vũ khí, đòn tay không, cưỡi và thiền. Thiền chính diện lặp 36 khung trong 2,8 giây, mắt nhắm và mỗi tay đặt lên một đầu gối. Trình xem HTML chỉ phát các atlas PNG trong bảng trên.

Game tự tính vị trí và pha bước chân theo quãng đường. Đòn đánh khớp với thời lượng chiêu và thời điểm trúng của hệ thống chiến đấu. 60 fps là nhịp lấy mẫu của atlas gốc. Khi đổi tốc độ chiêu, game có thể bỏ qua hoặc giữ khung. Clip lộn không bổ sung phím điều khiển mới.

### Gói chuyển động dùng chung

Đặt `nam_motion.dat` và `nu_motion.dat` cạnh hai gói gốc trong [SongHanh](../../tools/CanhSac/Pixel/SongHanh/). Game cần cả bốn tệp. Mỗi nhân vật có thêm 2.284 khung. Gói bổ sung giữ nguyên 2.032 khung trước, thêm 7 hướng × 36 khung `sit`. Góc chính diện lấy từ gói gốc. Sau khi ghép, mỗi clip có tám hướng. Chỉ khi đổi tư thế mới cần chạy `node tools/CanhSac/Pixel/SongHanh/motions.cjs` từ gốc dự án. Lệnh dùng đầu RGBA8 có sẵn và các mô-đun Node tích hợp, ghi lại riêng hai gói bổ sung. Không cần xuất lại atlas PNG.

| Trạng thái | Khung mỗi hướng | Đồng bộ |
| --- | --- | --- |
| Cất kiếm, lơ lửng, lướt, tiếp đất | 14, 30, 24, 14 | `air_time`, tốc độ di chuyển và 0,24 giây hạ kiếm |
| Trúng đòn tay không, cầm kiếm, cầm thương | 11 mỗi kiểu | `flash` sau khi mất HP. Ưu tiên động tác ra đòn đang chạy, tư thế bay và yên cưỡi |
| Ngự phong, Khu vật thuật, Địa thứ | 34, 30, 26 | Theo thời lượng của từng phép, giữ va chạm trên đường nhảy |
| Tụ và phóng Thủy, Hỏa | 28, 21 | Lặp khi giữ, nhả theo `fireball.gd::CHARGE` |

[Bộ dựng](../../tools/CanhSac/Pixel/SongHanh/render.cjs) tính lại khớp, tóc, dây và vạt áo từng khung theo pha. Giữ gốc chân, cổ tay và mũi vũ khí chung hệ tọa độ, tránh co giãn ảnh để giả chuyển động. [Trình đọc](../../tools/CanhSac/Pixel/SongHanh/song_hanh.gd) dùng tỷ lệ 0,58, đọc từng khối nén và tách vùng địa chỉ để dùng chung bộ nhớ đệm 128 khung mỗi nhân vật. Khi thêm clip, thử cả hai bộ ở tám hướng, chuyển vào và ra khỏi tư thế, kiểm tra lại điểm tiếp xúc trong [cảnh thử J](../../README.md#đánh-thường-và-cảnh-thử).

### Tọa kỵ linh thú và thương

**Phạm vi chung** · Từ cấp 10, xuống thú rồi vào **F7 → Thú Viên → chọn thú → Chọn → Xác nhận**. Đóng bảng và nhấn **Y**. Mỗi ID chỉ có một loài. Giữ khóa sở hữu, yêu thích, tốc độ, điều kiện mua, quà Hỏa hồ và thưởng boss. Bỏ qua cờ `hunts.market.spirit_forms` trong hồ sơ cũ. Không đổi tên boss Cửu Vỹ Hồ Yêu. Hai màu `dress245` và `dress246` chuyển theo ID sang Hải Kình và Bạch Hổ. Xem trước không đổi lựa chọn. Decor bản đồ tiếp tục hoãn.

| ID | Tên cũ để đối chiếu hồ sơ | Tên hiện hành | Tệp tham khảo trong `ảnh/mới` (tiền tố) | Chuyển động và hiệu ứng |
| --- | --- | --- | --- | --- |
| 163 | Truy Phong Mã | Bạch Hổ Lôi Vân | tải xuống.png | Chạy, lôi xanh ngọc |
| 164 | Bạch Lộc | Lam Giác Lộc | 0be6a6 | Chạy, tinh thể băng |
| 165 | Thanh Ngưu | Tuyết Viên | 171eed | Chạy, mảnh thạch vàng |
| 166 | Linh Hạc | Hải Kình | ea3f63 | Bay, vây lượn và bọt nước |
| 167 | Hỏa Phượng Câu | Hồng Liên Hồ | 878aca | Chạy, lửa dưới chân |
| 168 | Thanh Loan | Tử Loan | d3cd60 | Bay, lôi tím và mắt lông lam |
| 169 | Cửu Vỹ Hồ Yêu | Vân Linh | 0d88ca | Chạy, sương băng ánh tím |

- [Astral](../../tools/CanhSac/Pixel/Astral/) dùng ảnh mới tạo bằng ImageGen theo ảnh tham khảo của chủ dự án. Giữ nguyên ảnh nguồn. Năm góc từ nam đến bắc, phản chiếu cả khớp và yên cho ba hướng trái. Thân thú chạy và Hải Kình có ba tư thế nguồn mỗi góc. Riêng Hải Kình giữ thân giữa, tách vây. Dùng 16 tư thế khớp mỗi chu kỳ trong `stride.gd` và nội suy góc khi vẽ. Hệ số `MOUNT_SCALE = 0.7` trong [motion.gd](../../hero/motion.gd) giảm 30% cả hai trục, từ ×2 xuống ×1,4 cho năm loài chạy, ×3 xuống ×2,1 cho hai loài bay. Giữ kích thước người cưỡi. Dấu chân và hạt bay thu theo thân. Dấu người chơi và bảng tên dùng đỉnh khung người trên yên và tỉ lệ chiếu ở độ cao thực.
- **Tư thế** · Hải Kình và Tử Loan dùng `sit` theo hướng di chuyển, chu kỳ 2,8 giây, chân khoanh đặt trên yên. Chỉ đổi khung vẽ, giữ trạng thái di chuyển, không bật tu luyện. Năm loài chạy dùng `ride` với điểm hông cũ. Vân Y lấy tư thế 7 hoặc 6 theo khớp tương ứng. Thiền trên đất giữ góc nam.
- **Chân dung F7** · [Bản gốc vẽ riêng bằng ImageGen](mount_portraits.png) có bốn cột, hai hàng theo thứ tự ID, ô cuối là ấn chân thú dự phòng. Từ gốc, dùng Godot với `--headless --path . --script tools/CanhSac/bake_mounts.gd -- test offline` để đóng gói thành `Pixel/MountPreview.png`. [exchange.gd](../../tools/CanhSac/exchange.gd) vẽ viền vàng, góc khảm và đá màu theo loài. Đồ Giám dùng cùng bộ dựng với F7, giữ khóa `atlas/<tên cũ>` để bảo toàn tùy chỉnh. Khi đổi vùng vẽ người, đồng bộ `size_rider` và `mask_hero` để tránh cắt cánh và lệch mặt nạ hiệu ứng.
- **Tử Loan** dùng thân `phoenix.png`, hai mặt cánh `wings.png` và bốn mẫu lông `plumes.png`. `tuluan.png` chỉ là bản thử đầu. Hai vai cùng nhịp đập, mỗi bên tám lông dài, đuôi 11 lông dài và bảy lông phủ. [phoenix.gd](../../tools/CanhSac/Pixel/Astral/phoenix.gd) giữ độ dài 14 đốt mỗi lông, giảm độ cứng dần về ngọn và lệch pha theo sợi để tạo độ rủ. [fan.gd](../../tools/CanhSac/Pixel/Astral/fan.gd) cập nhật đỉnh ba lưới theo thời gian. Khung trung gian do Godot dựng từ các lớp ảnh và khớp. Nếu thay atlas phải đo lại đường cắt, điểm vai, tỉ lệ UV và gốc đuôi.
- [trail.gd](../../tools/CanhSac/Pixel/Astral/trail.gd) chỉ phát dấu chân sáng khi có dịch chuyển thật, theo hai pha tiếp đất. Trong `clops.wav`, mỗi nhóm có 4 mẫu. Lam Giác Lộc dùng tiếng vó (Universfield 123782), Bạch Hổ Lôi Vân, Hồng Liên Hồ và Vân Linh dùng tiếng đệm chân (Universfield 278819), Tuyết Viên dùng bước nặng (Soundreality 420136). Loài bay nhấp nhô, thả hạt sáng trong thế giới và không phát tiếng vó.
- **Xích Viêm Thương** (ID 7) dài thêm 28% về hình ảnh. Bậc 1–2 dùng mẫu đỏ lửa `ea77d7`, 3–4 dùng mẫu lam lôi `4dd3a0`, từ 5 dùng mẫu rồng vàng `084946`. [lance.gd](../../tools/CanhSac/Pixel/Astral/lance.gd) bám tay cầm và mũi, ẩn phần bị thân hoặc tay che, cùng bậc với biểu tượng và hiệu ứng. Không tăng tầm đánh hay sát thương.
- **Dựng lại dữ liệu** · Từ gốc dự án, chỉ chạy `node tools/CanhSac/Pixel/Astral/measure.cjs` khi thay tấm ảnh thân để cập nhật `layout.json`. Khi đổi bộ khung Song Hành, Vân Y hoặc phép chiếu thương, chạy `node tools/CanhSac/Pixel/Astral/detach.cjs` sau khi đã dựng các bộ đầu vào khớp nhau. Hai tệp `nam_shaft.dat` và `nu_shaft.dat` lưu chênh lệch điểm ảnh và khoảng nhìn thấy theo vị trí khung trong bộ gốc. Khi thêm hướng ngồi, chạy theo thứ tự `SongHanh/motions.cjs`, `VanY/socket.cjs`, `VanY/joints.cjs` trong `tools/CanhSac/Pixel` bằng Node. Dựng ở bản sao trước khi thay năm gói. Lần này chỉ nối thêm khung ở cuối, đã so từng byte dữ liệu nén, chỉ mục cũ và 9.844 bản ghi khớp mỗi giới. Mã khung thương giữ nguyên.

**Kiểm tra ở Vân Khê** · Chạy lần lượt với Godot có cửa sổ dựng hình. `memory` giữ ảnh trong bộ nhớ. Bài thử dùng hồ sơ riêng, mua Bạch Hổ bằng Xu thử, nhận Lam Giác Lộc theo tiến trình, kiểm tra khóa Vân Linh rồi giả lập sở hữu để thử đủ bảy loài. Thêm `rides` sau `memory` để chỉ thử tọa kỵ.

```powershell
$godot = (Resolve-Path "../Luminara-tools/godot/*console.exe").Path
& $godot --path . --disable-vsync --audio-driver Dummy --script hero/check_astral.gd -- test offline memory
& $godot --path . --disable-vsync --audio-driver Dummy --script hero/check_astral.gd -- test offline memory hd
```

- **Nghiệm thu thay bảy tọa kỵ** · Godot 4.7.2, RTX 4060, HUD bật. So cùng hướng đông và cùng pha ở Vân Khê, hai chiều thân `rig.size` đều bằng 70,00% trên cả bảy loài. Ví dụ Hải Kình từ 495,396 × 195,156 còn 346,777 × 136,609 đơn vị vẽ. Người, cánh động và hạt nằm ngoài phép đo.
- `check_astral.gd` với `rides` đạt 1.322 kiểm tra ở 720p và 1.316 ở 1080p, 0 lỗi. Lượt 720p có thêm bảy kiểm tra tư thế chính diện F7. Cả hai lượt thử 280 tổ hợp hướng và tư thế, hai màu, yêu thích, mua và xác nhận, ngưỡng cấp 9/10, lưu tải, 8 bộ Vân Y và 2 kiểu tóc trên cả hai loài bay. Đã xem khung hình thực tế để chỉnh yên phía sau Hải Kình, mào Tử Loan, trán thú và dấu HUD. Đồ Giám đã thử 112 góc và động tác, 9 biểu tượng kể cả màu nhuộm. CLI hợp lệ 686 ID, 49 tùy chỉnh.
- `SongHanh/check.gd` đối chiếu 20.192 khung nam và nữ. `hero/check_world_sound.gd` đạt 224 tư thế cưỡi cùng kiểm tra âm thanh, 0 lỗi. Năm loài chạy có dấu chân và tiếng vó, hai loài bay chỉ phát hạt khi di chuyển. Đo 96 khung mỗi loài được trung bình 73,0–80,5 FPS ở 720p và 72,8–78,8 FPS ở 1080p. Khung chậm nhất 22,1 ms.
- **Tiếp theo** · NPC khu an toàn ở mục 3. Phần chân dung của mục 10 đã thực hiện sớm theo yêu cầu. Còn phần khớp gối và kiểm tra khi chạy. Chưa chơi xuyên bản đồ, chưa tự đánh đủ chín mạng boss trong lượt này. Dùng `Dummy` đo tín hiệu, chưa nghe loa thật.

- **Mốc trước khi thay toàn bộ thú cũ** · Godot 4.7.2, RTX 4060, mức Cao, HUD bật. Hai lượt đạt 5.787 và 5.788 kiểm tra, 0 lỗi. Mỗi lượt gồm 280 tổ hợp hướng và tư thế cưỡi, F7, lưu tải, dấu chân, tiếng vó và hạt bay. Với Tử Loan, 120 mẫu trước và sau có sai lệch đối xứng đầu lông dưới 0,001 đơn vị, tám khung đọc từ vùng vẽ đều khác nhau và không chạm biên. Đã kiểm tra tọa độ 4.880 khung thương nam và nữ, dựng mẫu ba bậc ở tám hướng, thử phép 114 và 115. Bài `hero/check_slash.gd` đạt 480 trường hợp, 0 lỗi.
- Trung bình 96 khung mỗi đối tượng ở 720p / 1080p. Tử Loan 76,2 / 78,6 FPS, khung chậm nhất 16,0 / 16,3 ms. Thanh Loan gốc 90,8 / 91,0 FPS. Cả bảy dạng mới đạt 76,2–84,6 / 78,6–86,0 FPS trung bình. Cầm thương 82,4 / 42,8 FPS. Tải máy có dao động, lượt trước từng đo 34,9 FPS khi bay Tử Loan ở 1080p với cửa sổ Godot khác đang chạy.
- **Hồi quy** · `tools/CanhSac/Pixel/SongHanh/check.gd` kiểm tra 19.688 khung với dựng hình bật. `hero/check_world_sound.gd` kiểm tra 224 tư thế cưỡi cũ và âm thanh. Cả hai trả về 0 lỗi.
- **Còn mở** · Chủ dự án hoãn tối ưu FPS. Lần sau đo lặp cùng tải máy, ưu tiên trường hợp thương ở 1080p. Chưa bảo đảm liên tục 60 FPS, chưa chạy tuyến dài qua mọi vùng, mở khóa bằng hồ sơ chơi mới hay nghe trên loa thật.

### Chiêu thương

**Phạm vi** · Chỉ đổi hai chiêu Xích Viêm Thương của Tu Tiên. Phược Hồn và Cốt Vương của Tu Thần trùng ID nhưng dùng bảng riêng. Xem [thi triển và sát thương](../../tools/CanhSac/arts.gd), [hình học và nhịp](../../shock/spear.gd) và [hiệu ứng](../../shock/spear_fx.gd). Giữ 49 tùy chỉnh trong Đồ Giám. Các hệ số dưới đây đã gồm tùy chỉnh sát thương, trước phòng thủ và chí mạng.

| Chiêu | Cách đánh | Thông số hiện dùng từ bậc 1 đến 4 |
| --- | --- | --- |
| 114 · Thiên Thương Trấn Địa | Khi bấm vào thân địch dùng điểm chân và bám theo trong tầm đến 0,78 giây. Bấm đất giữ nguyên tâm. Thương giáng thẳng, đá văng, khe nứt và điện lan quanh điểm cắm. Trên nước dùng bọt và sóng thay khe nứt. | Bán kính 103,2–129. Một lần 90 / 110 / 135 / 165% Công. Tê liệt 1,2 / 1,5 / 1,8 / 2,1 giây bằng trạng thái choáng. Tinh anh chịu nửa thời gian. Boss và mục tiêu cốt truyện giữ miễn khống chế của chiêu. |
| 115 · Bão Thương | Tụ hình thương quanh vũ khí đang cầm, quét từ −70° đến +70° quanh hướng ngắm trong khoảng 0,36–0,64 giây. Mỗi khung xét phần quạt vừa đi qua, kể cả thân địch chạm mép. Vệt sáng còn lưu không gây thêm đòn. | Bán kính 126,4–158 từ người chơi. Một lần mỗi địch 310 / 375 / 460 / 560% Công. Tầm chọn hướng tách khỏi bán kính. Đã bỏ các trường nhịp và tỷ lệ đòn đầu của chiêu cũ. |

Lấy mẫu thương cùng bậc vũ khí, khớp tay và đầu thương từ Song Hành cho cả tóc rời, ngoại trang. Bán kính mặc định đã nhân 0,8 ở bảng chiêu, tránh nhân lại khi vẽ quạt và vùng nổ. Cả hai dùng [giọng M3 cục bộ](../../tools/CanhSac/Vo/README.md) theo công tắc đọc tên chiêu.

**Kiểm tra** · Từ gốc dùng `$godot` như trên. Thử trực tiếp tại Đồng Kim Diệp với ba mẫu thương và xem menu Võ học, thanh phím. Trong cùng lượt đấu bậc 4, mục tiêu mất 391 HP từ 114 và 1.327 HP từ 115. Mẫu này chưa đại diện cho mọi trang bị hay mọi boss. Đã thử tám hướng với ba bước thời gian, bốn bậc ở ba mức đồ họa, giọng bật/tắt, 480 ca đánh thường. Bài kiểm tra 15 vùng gồm 75 lượt ngũ hành, 556 kiểm tra, 0 lỗi. Đường thử chân dài 164 đơn vị để qua mốc tiếp đất đầu tiên. Chưa thử hai chiêu thương riêng ở từng vùng. Tiếp theo kiểm tra cân bằng khi dồn sát thương lên nhóm đông và xem vùng trúng trên dốc.

```powershell
& $godot --headless --path . --script tools/CanhSac/play.gd -- test offline combat spear
& $godot --headless --path . --script tools/CanhSac/play.gd -- test offline combat matrix
& $godot --path . --disable-vsync --audio-driver Dummy --script tools/CanhSac/check_calls.gd -- test offline memory
& $godot --path . --disable-vsync --audio-driver Dummy --script hero/check_world_fields.gd -- test offline memory
```

### Ngoại trang Vân Y và tóc

Dùng cho nhân vật chính trên các bản đồ chung. Vào **F7 → Y Phục Phường → Vân Y / Tóc nam / Tóc nữ**. Chọn **Ảnh gốc** để đối chiếu và thử Đứng, Bước, Ra đòn, Bay, Thiền. Dùng hai mũi tên để xoay từng góc hoặc **Xoay** để quay tự động. Xem thử dùng bản sao ngoại trang. Chỉ thao tác xác nhận trên món đã chọn mới đổi bộ thật. Mở **Tủ đồ** để lưu hoặc nạp bộ phối.

- [Danh mục](../../tools/CanhSac/Pixel/VanY/collection.gd) đăng ký `vesture1..8` và `locks1..27` qua `economy.gd`. Đặt tên và giá cơ sở tạm thời 600 Xu/bộ, 300 Xu/tóc theo nhóm hàng hiện có. Giá hiển thị còn phụ thuộc danh vọng và trả giá. Dùng Đồ Giám với `shop/vesture1`, `shop/locks27` khi cần đổi giá.
- Lưu trong `hunts.market.style` và `owned` như các món khác. Bộ nguyên thân có đầu và tóc riêng nên tạm che tóc rời. Tháo bộ khôi phục tóc trước đó. Chọn tóc rời khi đang mặc bộ sẽ tháo cả bộ. Không đổi giới tính, hitbox, sát thương hoặc trang bị thật.
- 10 JPG trong [ảnh/dya 2](../../ảnh/dya%202/) do chủ dự án cung cấp, đã đối chiếu SHA-256 sau khi làm. Giữ nguyên ảnh và file lưu đi kèm. Ảnh tĩnh làm tham chiếu để tạo các hướng và tư thế bằng imagegen tích hợp. Bản gốc chỉ dùng trực tiếp ở màn hình đối chiếu. Chưa xác minh quyền phát hành thương mại của ảnh nguồn.

| Nguồn JPG theo đầu tên | Món và ảnh so sánh trong game | Chi tiết giữ lại hoặc bổ sung |
|---|---|---|
| 287d2aad | [1 · Nguyệt Luân](../../docs/animation/van_y/ref_vesture1.png) | Bịt mắt, lụa trắng, vầng trăng. Giảm lớp trăng động ở tư thế có sẵn vòng trăng. |
| 29b170fb | [2 · Mặc Vô Cực](../../docs/animation/van_y/ref_vesture2.png) | Tóc đen, áo trắng viền mực, thêm mắt xám nghiêm nghị. |
| 47cf6791 | [3 · Kim Ấn](../../docs/animation/van_y/ref_vesture3.png) | Giữ mặt mắt đỏ, ấn trán, trâm vàng và áo đen. Mốc căn mặt. |
| 4c1a86e9 | [4 · Tinh Sương](../../docs/animation/van_y/ref_vesture4.png) | Váy lam trắng, ủng, sao và mắt xanh cười nhẹ. |
| 58d40059 | [5 · Sơn Hải](../../docs/animation/van_y/ref_vesture5.png) | Tóc trắng, giáp vai, lụa xanh, mắt ngọc tự tin. |
| a423313f | [6 · Xích Phượng](../../docs/animation/van_y/ref_vesture6.png) | Tóc đen, lông phượng, lụa đỏ, mắt đỏ kiên quyết. |
| dd9e0719 | [7 · Hồng Nguyệt](../../docs/animation/van_y/ref_vesture7.png) | Mắt đỏ, tóc trắng, váy đen và trang sức vàng. Mốc căn mặt. Dùng vũ khí đang trang bị. |
| f8070372 | [8 · Lam Vũ](../../docs/animation/van_y/ref_vesture8.png) | Tóc xanh, cánh vàng, váy trắng, mắt lam ngạc nhiên. |
| tóc nam | [01–15](../../docs/animation/van_y/ref_locks3.png) | Ba bảng 5 × 5, thứ tự số trên ảnh gốc. |
| tóc nữ | [16–27](../../docs/animation/van_y/ref_locks16.png) | Ba bảng 5 × 4 theo thứ tự trái qua phải, trên xuống dưới. Số trong tiệm từ 01 đến 12. |

#### Cách khớp hình và giới hạn

- [VanY](../../tools/CanhSac/Pixel/VanY/) chứa 2 bảng 5 × 4 mỗi bộ. Bảng đầu gồm đứng, hai bước và ra đòn. Bảng `_air` gồm bay, lấy đà, cưỡi và thiền. Năm góc S, SE, E, NE, N cùng ba góc phản chiếu cho tám hướng. Sửa góc đảo ở `reverse_view()`. Thiền trên đất chính diện. Khi ngồi khoanh chân trên thú bay, dùng đủ tám hướng. Một số phụ kiện đổi bên khi phản chiếu.
- Với 5 mặt trống, lấy mốc má, mắt, cằm trên Kim Ấn và Hồng Nguyệt. Hai đồng tử cách nhau 24/44 và 28/50 bề ngang mặt. Đường mắt cách cằm 21/44 và 24/50. Đo theo từng hàng, gắn mắt và miệng theo góc từ `expressions/eyes.png` lên 120 ô nhìn thấy mặt. Góc nghiêng chỉ có một mắt. Biểu cảm riêng theo bộ, chưa có hoạt ảnh nét mặt. Giữ nguyên hai mặt đã có và dải bịt mắt.
- [Bộ vẽ](../../tools/CanhSac/Pixel/VanY/robes.gd) lấy hướng, nhịp, góc nghiêng và mũi vũ khí từ khung Song Hành. Dùng 200 mốc tay đo trên các bảng, vẽ lớp trước/sau và [hiệu ứng](../../tools/CanhSac/Pixel/VanY/orbit.gd) quanh vai. Căn ảnh trên lưới 190 px toàn thân hoặc 64 px đầu, giảm bậc màu RGBA4444 rồi lấy mẫu điểm. Tranh nguồn chi tiết cao, chưa qua chỉnh tay từng pixel.
- Tóc rời thay đầu theo khớp trên 20.192 khung nam và nữ, gồm 504 khung bổ sung khi cưỡi thú bay. Phần tóc dài xoay quanh gốc riêng, giữ chiều dài. Mỗi bộ nguyên thân vẫn có 8 tư thế nguồn mỗi hướng. Các khớp và lớp rời bên dưới tạo chuyển động trung gian. Xích Phượng chính diện lấy thân áo từ tư thế chuẩn bị do ảnh ra đòn có dư tay.

#### Điểm tiếp tục hoạt ảnh Vân Y

Áp dụng cho người chơi trên các bản đồ dùng Song Hành và phòng thử F7. Giữ nguyên các thay đổi chưa commit và ảnh nguồn. Không reset, commit, push hoặc tải/cài thêm. **Tự kiểm tra trong game, không xuất ảnh, GIF hay video cho đợt này.**

**Nhịp chạy và âm thanh dùng chung**

- [hero/motion.gd](../../hero/motion.gd) dùng `step_rate(speed)` theo quãng đường thực đi được trong một giây, hai lần chạm đất mỗi chu kỳ. Bỏ phép chia theo độ nén trục Y làm chạy dọc nhanh chân hơn chạy ngang. Giữ nguyên tốc độ di chuyển và chu kỳ riêng của tọa kỵ. [exchange.gd](../../tools/CanhSac/exchange.gd) dùng cùng nhịp khi thử đồ.
- [weapon_audio.gd](../../shock/weapon_audio.gd) đọc [soft_steps.wav](../../audio/soft_steps.wav) PCM mono 24 kHz 16 bit. 12 mẫu đi từ `tieng_buoc_chan_nang_ne`, tiếp theo 12 mẫu chạy từ `tieng_buoc_chan_chay` (TiếngĐộng). Mỗi nhóm lần lượt đá, đất, gỗ, tuyết, mỗi nền 3 mẫu dài 250 ms. Trộn thêm sỏi, gỗ và tuyết từ Dragon Studio 397986, 397989, 335506. [east_game.gd](../../tools/CanhSac/east_game.gd) chuyển sang tiếng chạy ở `gait.blend >= 0.5` theo hoạt ảnh Song Hành. Hạ kiếm dùng bước đi nhấn mạnh.
- [check_gait.gd](../../hero/check_gait.gd) đo ở tốc độ 308 với 8 hướng × 30/60/120 FPS. Trước sửa 8,37–14,44 bước/giây, sau sửa 3,00 ở cả 24 tổ hợp. Hồi quy 72 trường hợp dáng đi và 17 loài qua. [check_world_sound.gd](../../hero/check_world_sound.gd) đối chiếu từng đoạn PCM với WAV cho cả 24 mẫu và thử ngưỡng đi/chạy 0,49 và 0,50. Đã nghe kênh hiệu ứng qua AudioEffectCapture khi chạy, đo 5 lần chạm đất và 5 tiếng trong 1,92 giây, sau dừng đỉnh tín hiệu bằng 0. Đã thử 224 tổ hợp cưỡi, 4 nền, 3 nhóm chân thú, tắt hiệu ứng và ngũ hành. Dùng trình âm thanh Dummy, chưa nghe qua loa thực.

**Quy ước riêng của 8 bộ và 27 tóc Vân Y**

- Đổi tóc trong F7 từng thấy cổ xuyên qua mặt. Nhiều điểm ảnh nguồn có alpha 252/255, giảm xuống 238/255 khi chuyển RGBA4444. [collection.gd](../../tools/CanhSac/Pixel/VanY/collection.gd) đưa alpha từ 230 trở lên về 255 trước bước giảm màu, giữ phần rìa mờ. Theo yêu cầu chủ game, giữ nguyên tỷ lệ `64 / r[5]`, mốc cằm `r[4], r[5]`, độ lệch 25 px của đầu theo khớp sọ, vị trí cổ và mốc chân dung. Không dịch đầu để che lỗi alpha. [check_van_y.gd](../../hero/check_van_y.gd) so màu trên cùng vùng mặt của phòng thử với lớp cổ đen, trắng và trong suốt khi chọn từng tóc.
- [joints.cjs](../../tools/CanhSac/Pixel/VanY/joints.cjs) chiếu hông, cổ áo, hai chuỗi vai–khuỷu–cổ tay–bàn tay, gối và bàn chân từ `render.cjs::pose()`. [track.gd](../../tools/CanhSac/Pixel/VanY/track.gd) dùng đúng khóa khung của bốn gói gốc, 96 byte mỗi khung trong `joints.dat`. Nếu thay tư thế hoặc đóng gói lại, đồng bộ `*_base.dat` theo hướng dẫn bên dưới rồi chạy `node tools/CanhSac/Pixel/VanY/joints.cjs`. Kiểm tra lại mốc bàn tay của cả hai thân.
- [robes.gd](../../tools/CanhSac/Pixel/VanY/robes.gd) đọc trạng thái thực của khung. [sleeves.gd](../../tools/CanhSac/Pixel/VanY/sleeves.gd) tách tay áo từ ô ra đòn của chính bộ đó, xoay và che lớp theo chiều sâu, dùng nắm tay Song Hành khi cầm vũ khí. Khi mang vũ khí đi lại, căn theo tay đo trên ảnh và giữ trục lưỡi gốc. Khi đánh, giữ mốc tay và mũi từ khung chiến đấu, thương dùng cả hai tay. Khi kiếm chĩa vào camera và ngắn hơn phần chắn tay, bỏ vệt phản sáng dễ tự cắt.
- [cloth.gd](../../tools/CanhSac/Pixel/VanY/cloth.gd) xoay tóc và vạt áo lệch pha theo từng khung, không thay tỷ lệ. Chỉ tách ủng nếu có khe trong suốt, dùng dáng thu chân khi lộn. Nếu thay atlas cần đo lại vùng tay áo, vị trí tóc, đai và khe chân. Không dùng các mốc này cho trang phục khác.

**Kiểm chứng đợt này**

- Godot 4.7.2 Compatibility, RTX 4060. [check_van_y_motion.gd](../../hero/check_van_y_motion.gd) chạy bộ vẽ thật trên SubViewport cho 8 bộ × 19.688 khung, 34 chuỗi mỗi giới, 8 hướng trừ thiền chính diện. Đã vẽ 157.504 tổ hợp, đọc vùng ảnh của 12.720 mẫu, kiểm tra mốc tay trên 65.664 lượt ra đòn và thi triển. Lượt đầu phát hiện 6 lỗi đa giác phản sáng kiếm. Sau sửa không còn lỗi trong log. Song Hành qua 19.688 mốc đầu và tay, hồi quy chiến đấu 480 trường hợp qua.
- Trong game, `check_van_y.gd` qua 7.275 kiểm tra, gồm đổi cả 27 tóc trong F7 với ba nền cổ, mặc/tháo, lưu và nạp lại bộ phối, 512 tổ hợp của 8 bộ và 1.728 tổ hợp tóc. Đã thử di chuyển, bay hai độ cao, hạ kiếm, cưỡi và 3 lượt đánh trúng. Xem [số đo trong game](../../README.md#bàn-giao-ngoại-trang-vân-y).
- Đây là ghép lớp ảnh của bộ trên khớp chuyển động. Tóc dài, vai và tay phụ vẫn có thể che nhau. Cần xem kỹ đường nối trên vạt rộng khi xoay nhanh và độ trượt chân. Các phép đo mốc và vùng hiện hình không đánh giá thẩm mỹ từng khung. Chưa kiểm tra mọi bộ ở mọi bản đồ, bản xuất và các màn hình khác.

Chạy từ thư mục gốc, không ghi ảnh. Dùng `memory` cả khi bỏ `film`. Chế độ này vẫn thử phòng thay đồ, di chuyển, chiến đấu và lưu tạm.

```powershell
$godot = (Resolve-Path '../Luminara-tools/godot/*console.exe').Path
& $godot --headless --path . --script hero/check_gait.gd -- test offline
foreach ($test in @('hero/check_world_sound.gd','tools/CanhSac/Pixel/SongHanh/check.gd','hero/check_slash.gd','hero/check_van_y_motion.gd')) {
    & $godot --disable-vsync --audio-driver Dummy --path . --script $test -- test offline memory
}
& $godot --disable-vsync --audio-driver Dummy --path . --script hero/check_van_y.gd -- test offline full bench memory
```

#### Kiểm tra lại Vân Y

Các lệnh xuất hình dưới đây thuộc đợt tích hợp trước. Chỉ dùng lại khi chủ game yêu cầu xuất hình.

Chạy từ gốc dự án với Godot 4.7.2. Thử ngoại tuyến bằng Xu giả lập. Lưu thử riêng tại `.godot/van_y/save_<PID>.json`. Bỏ `film` và `bench` nếu chỉ kiểm tra hướng và trạng thái. Chỉ dựng lại `layout.json` bằng `node tools/CanhSac/Pixel/VanY/measure.cjs` khi thay atlas hoặc mốc tay. Nếu thay các gói Song Hành, chạy `node tools/CanhSac/Pixel/VanY/socket.cjs` để đồng bộ hai tệp `*_base.dat` với vị trí khung trong gói gốc.

```powershell
$godot = (Resolve-Path ../Luminara-tools/godot/*console.exe).Path
& $godot --path . --disable-vsync --audio-driver Dummy --script hero/check_van_y.gd -- test offline full film bench
& $godot --path . --audio-driver Dummy --script tools/CanhSac/Pixel/SongHanh/check.gd -- test offline
```

[Ảnh và GIF lấy từ Godot](../../docs/animation/van_y/) gồm [xoay và thử đồ](../../docs/animation/van_y/turn.gif), [bay và hạ kiếm](../../docs/animation/van_y/travel.gif), [đánh bằng kiếm và thương](../../docs/animation/van_y/duel.gif). GIF thử đồ lấy mẫu theo các thao tác. Hai GIF còn lại phát 24 khung/giây, cảnh đánh dùng tốc độ 0,25× của phòng thử. [Kết quả và phạm vi kiểm chứng](../../README.md#bàn-giao-ngoại-trang-vân-y).

<details><summary>Chỉ dẫn tạo bảng ảnh đã dùng, tóm lược để đối chiếu</summary>

- Tham chiếu đúng JPG của từng bộ, nền trong suốt, năm góc cách đều trong mỗi hàng, giữ dáng, màu, mặt, họa tiết, trâm và giáp vai. Cần đủ thân từ đầu đến chân, giữa các ô có khoảng trống. Tách vũ khí và hiệu ứng để game điều khiển. Bảng thứ hai bám bộ đã tạo và bổ sung các tư thế trên.
- Với tóc, ghép tham chiếu từng nhóm trên hai bảng tóc với `SongHanh/heads.png`. Giữ nét mặt và góc nhìn theo đầu mẫu, theo thứ tự hàng. Với mặt còn trống, tạo lớp riêng nền trong suốt chỉ gồm chân mày, mắt và miệng, ba góc cho mỗi trong năm biểu cảm. Giữ nguyên JPG. Thay đổi bảng nào thì đo lại mốc trên bảng đó.

</details>

## Nguồn và giới hạn

Song Hành không dùng mã vùng nhuộm trong alpha. Vũ khí chưa có trong ảnh gốc nên dùng kiếm thẳng và thương tua đỏ. Mặt anime, góc sau và phần khuất được suy ra. Nếp áo, độ cong tóc, miệng tay áo và các ngón gập nhỏ có thể khác mẫu. Một số góc che tay hoặc mũi vũ khí. Khi lộn theo trục nhìn thẳng, chuyển góc đầu có thể thấy rõ hơn ở tốc độ chậm.

Bộ dựng tại `tools/CanhSac/Pixel/SongHanh/`. Ảnh đầu do công cụ imagegen tích hợp tạo theo ảnh tham chiếu. Bộ dựng dùng hình học 3D, khớp, lớp tóc và mô phỏng nếp vải theo pha, kết xuất từng tư thế thành pixel với kiểm tra chiều sâu. Năm góc đầu mỗi nhân vật được dùng cho tám hướng bằng cách phản chiếu bên đối diện. Phụ kiện bất đối xứng có thể đổi bên. Các khớp, tay cầm và trang phục được chiếu theo từng hướng.

Nếu cần xuất lại trên máy hiện tại, dùng các thư viện đã có trong môi trường Node của Codex. Lệnh export ghi đè các sheet của riêng bộ này, metadata và cấu hình trình xem. Lệnh verify đọc lại PNG.

```powershell
$env:NODE_PATH="$HOME/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules"
node tools/CanhSac/Pixel/SongHanh/export.cjs
node tools/CanhSac/Pixel/SongHanh/verify.cjs
node tools/CanhSac/Pixel/SongHanh/pack.cjs
& '..\Luminara-tools\godot\Godot_v4.7.2-stable_win64_console.exe' --path . --script tools/CanhSac/Pixel/SongHanh/check.gd -- test offline
```

<details><summary>Prompt tạo phần đầu bằng imagegen</summary>

Create a production sprite parts atlas, landscape ratio 5:2, transparent. Based strictly on these two wuxia chibi characters. ONLY TEN FLOATING HEAD SPRITES, precisely five equally spaced columns and two rows. Entire heads with scalp, buns, ears, ornaments, pointed chin. NO neck, NO torso, NO clothing. Equal head sizes with visible breathing room and a clear gap between all heads. Top row ONLY the man on the right in reference. Bottom row ONLY the woman on left. Both rows are a 180 degree turnaround looking to screen RIGHT. Order left to right: straight front face looking at viewer, 45 degree front three quarter looking to the right, exact right profile, back three quarter facing away to the right with almost no face showing, straight back view showing NO face. Rotate the same head accurately. Faithful swept black hair locks and precise hairline as reference. Male top bun with tiny antique gold band, black side curls, short nape, no ponytail. Female with her distinctive center parted black hair, flanking face-framing wisps, small high bun with violet feather ornament, back hair gathered, omit the long flowing hair below chin and trailing ribbons as they are animated separately. Complete the empty faces with beautiful expressive serious anime eyes with sparkling irises (dark teal male, deep violet female), delicate eyebrows, tiny mouth, fair peach ivory skin, subtle blush. High end detailed HD 2D JRPG PIXEL ART with crisply stepped pixels, rich near-black ink outlines, fine cool highlights on ebony hair, deliberate clean cel shade clusters. Match the face shapes of the reference, same proportions and colors in every angle. No boxes, no text, no guides, no drop shadows, no gradients on background.

</details>
