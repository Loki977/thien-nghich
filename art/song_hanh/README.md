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

Game dùng Song Hành cho mọi nhân vật chính. Nam dùng Mặc Phong (15), nữ dùng Thanh Liên (36). Mã `starter_hair` cũ và dữ liệu mua ngoại trang vẫn được giữ trong bản lưu. Trang bị phòng thủ chỉ tác động chỉ số. Trang phục và tóc Song Hành cố định. Khi đổi vũ khí, nhân vật chuyển giữa tay không, kiếm và thương. Xích Viêm Thương dùng lại mã 7 của rìu, kể cả trong túi và đồ rơi, nên giữ nguyên phẩm, cấp và cường hóa.

Godot đọc `nam.dat` và `nu.dat` tại `tools/CanhSac/Pixel/SongHanh/`. Mỗi khung đã cắt vùng trong suốt và lưu độ lệch so với chân. Hai gói bổ sung các thế đứng, đi và chạy có vũ khí, đòn tay không, cưỡi và thiền. Thiền chính diện lặp 36 khung trong 2,8 giây, mắt nhắm và mỗi tay đặt lên một đầu gối. Trình xem HTML chỉ phát các atlas PNG trong bảng trên.

Game tự tính vị trí và pha bước chân theo quãng đường. Đòn đánh khớp với thời lượng chiêu và thời điểm trúng của hệ thống chiến đấu. 60 fps là nhịp lấy mẫu của atlas gốc. Khi đổi tốc độ chiêu, game có thể bỏ qua hoặc giữ khung. Clip lộn không bổ sung phím điều khiển mới.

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
