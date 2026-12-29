# Thiên Nghịch · Kỹ năng theo vũ khí

**Giai đoạn 4 · Đợt 4.** Cả 12 vũ khí đã dùng được trong chiến đấu. Mục 2 ghi lại kiến trúc lúc khảo sát ở giai đoạn 1. Các hệ số ở mục 5–7 vẫn đang trong giai đoạn chơi thử.

[Hiệu ứng HD‑2D của 55 kỹ năng](superpowers/specs/2026-12-29-vfx-55-ky-nang.md) ghi rõ lớp, màu, nhịp, texture và sáu trường điều chỉnh trong Đồ Giám. Bảng K dùng biểu tượng tĩnh. Hiệu ứng động chỉ phát trong trận.

[Âm thanh 55 kỹ năng](am_thanh_ky_nang.md) mô tả nhịp phát theo hoạt ảnh và va chạm, kênh âm lượng, nguồn âm và cách kiểm tra bản phối trong Godot.

## Ghi chú cho phiên sau

**Đã thực hiện ghi chú 16:55 ngày 29/12/2026** · Hoàn tất đợt 4 với 12/12 vũ khí và 55/55 kỹ năng. Gợi ý mới của Phất trần là P3/P5. Bộ đã lưu vẫn giữ nguyên, kể cả bộ P3/P7.

- [Trận địa](../hero/matrix_fields.gd) dùng cùng tọa độ cho va chạm và [hiệu ứng](../shock/field_fx.gd). Cửu Cung xét tâm địch, tính biên trái và trên. Trận Nhãn kiểm tra vị trí ở mỗi nhịp, kể cả khi hai trận giao nhau.
- Lôi Ấn thử một lần khi hành động trực tiếp trúng đích. Lửa gốc lan tối đa một lần. Giảm thủ của Trấn Sơn Hà độc lập với Phá Giáp. Các hiệu ứng này dừng khi địch về gốc.
- Tiếp theo là cân bằng theo thực chiến. Các giá trị thử cho Quạt, Bảo ấn và Trận kỳ nằm ở mục 7. Chạy [kiểm thử ma trận](../hero/check_weapon_matrix.gd) với `-- test offline fields hd` để kiểm tra vùng bấm và lưu ảnh đợt 4.

**Số đo đợt 3.** Mốc so sánh trên Intel Iris Xe, Full HD, HUD bật, 60 khung mỗi cảnh là 59,2 FPS khi đứng yên, 44,5/48,2 khi dùng F và 43,0/48,1 khi nối Q–F, lần lượt cho Phất trần/Phi kiếm. Đây là bài đo cảnh hiệu ứng, chưa mô phỏng toàn bộ AI.

Nhấn **K** để xem kỹ năng của vũ khí đang dùng. Vũ khí đó đứng đầu cột trái. Các hàng xám không nhận thao tác. Giữa bảng là đòn thường, các chiêu riêng và 18 kỹ năng chung. Hình tròn là chủ động, hình thoi là bị động. Rê chuột để xem chi tiết, bấm để ghim. Rời chuột khỏi biểu tượng sẽ hiện lại chiêu đã chọn. Đoạn hướng dẫn chính tuyến 7 vẫn mở trang học riêng.

Để chuyển vũ khí chiến đấu, vào **Túi đồ → Trang bị → Đổi kiểu đánh**. Chọn một trong sáu kiểu của đạo đang tu khi đủ điều kiện. Thao tác này đổi đòn thường và bộ chiêu, giữ nguyên trang bị. Khi dùng võ học cũ, bảng K tìm kiểu tương ứng. Nếu đang dùng bí kíp, bảng đối chiếu vũ khí đang đeo. Khi tháo vũ khí, bảng ẩn các nút học và xếp chiêu.

**Phạm vi chơi được.** 37 kỹ năng độc quyền, 8 chủ động chung và 10 nội tại chung. Mỗi vũ khí có chuỗi J riêng, tính ngoài 55 kỹ năng. Cung có ba lựa chọn cho hai ô chủ động.

**Thao tác.** J đánh thường, Q và F dùng chiêu độc quyền, 1 và 2 dùng chiêu chung. Giữ Ctrl khi dùng chiêu để ngắm theo chuột. Bấm chuột phải khi đang lấy đà để hủy. Thanh chiêu cho biết thời gian hồi, số tầng Kiếm Tâm, Long Tức, thời gian còn lại của Tụ Linh, độ bền khiên, lực đã đỡ và lượt Bất Khuất. Lướt Ảnh dùng hồi riêng và khóa Shift đến cuối cú lướt.

- [Danh mục](../data/weapon_matrix.json) dùng ID cố định. [Bộ kỹ năng](../hero/weapon_matrix.gd) kiểm tra điều kiện, lưu riêng từng vũ khí trong `weapon_matrix` v3 và giữ nguyên hai khối cũ. [Bộ điều phối](../hero/matrix_cast.gd) kiểm tra lại mục tiêu và tính chi phí một lần lúc phát. [Chiến đấu](../hero/matrix_combat.gd) quét đoạn bay, xét lại từng nhịp và chỉ cộng tầng khi xác nhận trúng. Mỗi địch được xét tối đa một lần mỗi nhịp. Khi boss rút về, đòn đang rơi bỏ qua boss đó ở các nhịp còn lại.
- [Hiệu ứng chiến đấu](../shock/matrix_fx.gd) chiếu vùng trúng lên địa hình, vẽ dải sáng cong, hạt và hình kiếm, tên có chuyển sắc. Giảm chi tiết làm thưa hạt và vũ khí trang trí, giữ nguyên các mốc tính sát thương. Kiếm và Mưa Tên dùng hệ Kim, Đại Băng Tiễn hệ Thủy, Bão Đạn hệ Hỏa. Tam Trảm hất quái thường 0,52 giây. Đại Băng Tiễn tính lúc tan băng từ đầu động tác, mặc định ở giây 2. Phá Giáp dùng mức cao hơn khi trùng lộ điểm yếu và nhường cơ chế ×3 khi giáp đã vỡ.
- [Bảng chọn và HUD](../gear/matrix_view.gd) dùng chung [67 hình vector](../gear/matrix_icons.gd) với Đồ Giám. Hình được vẽ bằng mã SVG trong dự án, dùng ID làm khóa, tạo texture 192 × 192 có mipmap khi cần và giữ lại để dùng tiếp. Bảng chi tiết hiện điều kiện, cơ chế và thay đổi chỉ số khi nâng bậc.
- [Kiểm thử](../hero/check_weapon_matrix.gd) chạy với `--path . --script hero/check_weapon_matrix.gd -- test offline`. Chạy có hiển thị để kiểm tra vùng bấm và 55 lựa chọn. Thêm `shots` để lưu khung hình vào thư mục tạm, `wards` để chỉ lưu đợt phòng thủ, `perf` để so sánh 60 khung mỗi cảnh khi đứng yên, dùng F của từng bộ gợi ý với HUD bật. Kết hợp `perf short stress` để đo riêng đợt phòng thủ, gồm cả lượt dùng liên tiếp S2, Q và F. Thêm `ink` để chuyển sang đợt 3, chụp các nhịp kéo, quét, truy đích, cắm trận và đo cả Q nối F. Bài này điều khiển thời gian kỹ năng riêng, không đo toàn bộ mô phỏng AI. Xem thêm [Đồ Giám](../tools/CanhSac/DO_GIAM.md).

[Trải nghiệm](#1-trải-nghiệm) · [Kiến trúc hiện tại](#2-kiến-trúc-hiện-tại) · [Trang bị](#3-trang-bị) · [Ma trận](#4-ma-trận) · [Vũ khí](#5-vũ-khí) · [Chiêu chung](#6-chiêu-chung) · [Chiến đấu](#7-chiến-đấu) · [Dữ liệu](#8-dữ-liệu) · [Mỹ thuật](#9-mỹ-thuật) · [Nghiệm thu](#10-nghiệm-thu) · [Chi tiết hiệu ứng](#11-chi-tiết-hiệu-ứng)

## 1. Trải nghiệm

Chọn vũ khí để quyết định cách đánh thường và chiêu sở trường. Chọn hai chiêu hỗ trợ và hai nội tại chung để tùy biến cách đánh. **Đã chốt** giữ hai đạo, mỗi đạo sáu vũ khí.

| Đạo | Vũ khí theo thứ tự trong bảng | Sức mạnh gốc theo game |
| --- | --- | --- |
| Tu Tiên | Kiếm, Thương, Cung, Song chủy, Chùy, Đao khiên | Công từ `g.power()` |
| Tu Thần | Phất trần, Phi kiếm, Quạt, Bảo ấn, Trận kỳ, Chuông | `path_arts.power(g)`, 55% Công và 45% Thuật |

**Xếp chiêu.** Mở **K → Xếp chiêu** để xem đòn đánh thường và bảy ô của vũ khí hiện tại. **K → Võ học cũ** vẫn có cây 11 vũ khí và lựa chọn trở về bí kíp. **L** mở sách và phép nhập môn. Mỗi lần chỉ vận hành một bộ vũ khí.

| Chọn nhanh | Vai trò | Chiêu độc quyền để chọn | Nội tại | Xem chi tiết |
| --- | --- | --- | --- | --- |
| **Kiếm** | Đánh theo nhịp | Lưu Vân Tam Trảm · Vạn Kiếm Quy Tông | Kiếm Tâm | [Cách đánh](#kiếm--s1--s7) · [Hiệu ứng](#kiếm--độc-quyền) |
| **Thương** | Đâm xuyên hàng | Du Long Đột · Bách Long Phá Quân | Long Tức | [Cách đánh](#thương--s1--s7) · [Hiệu ứng](#thương--độc-quyền) |
| **Cung** | Giữ khoảng cách | Đại Băng Tiễn · Mưa Tên · Bão Đạn | Ưng Nhãn | [Cách đánh](#cung--s3--s5) · [Hiệu ứng](#cung--độc-quyền) |
| **Song chủy** | Ám sát | Ảnh Sát · Thiên Ảnh Loạn Vũ | Huyết Ấn | [Cách đánh](#song-chủy--s1--s7) · [Hiệu ứng](#song-chủy--độc-quyền) |
| **Chùy** | Dồn lực khi choáng | Liệt Địa Chùy · Thiên Trụy | Trọng Lực | [Cách đánh](#chùy--s4--s7) · [Hiệu ứng](#chùy--độc-quyền) |
| **Đao khiên** | Đỡ và trả đòn | Bất Động Thuẫn · Kim Cương Trảm | Hộ Chủ | [Cách đánh](#đao-khiên--s2--s6) · [Hiệu ứng](#đao-khiên--độc-quyền) |
| **Phất trần** | Kéo địch và giải khống chế | Vạn Ti Triền · Thanh Phong Tảo Trần | Thanh Tịnh | [Cách đánh](#phất-trần--s5--s6) · [Hiệu ứng](#phất-trần--độc-quyền) |
| **Phi kiếm** | Truy nhiều mục tiêu | Ngự Kiếm Truy Hồn · Thiên Kiếm Trận | Linh Kiếm Hộ Chủ | [Cách đánh](#phi-kiếm--s3--s7) · [Hiệu ứng](#phi-kiếm--độc-quyền) |
| **Quạt** | Lan lửa | Liệt Hỏa Phiến · Phượng Hoàng Vũ | Phong Hỏa | [Cách đánh](#quạt--s3--s5) · [Hiệu ứng](#quạt--độc-quyền) |
| **Bảo ấn** | Trấn áp và giảm thủ | Phiên Thiên Ấn · Trấn Sơn Hà | Uy Áp | [Cách đánh](#bảo-ấn--s4--s7) · [Hiệu ứng](#bảo-ấn--độc-quyền) |
| **Trận kỳ** | Đánh theo địa hình | Khốn Tiên Trận · Cửu Cung Lôi Trận | Trận Nhãn | [Cách đánh](#trận-kỳ--s3--s5) · [Hiệu ứng](#trận-kỳ--độc-quyền) |
| **Chuông** | Che chắn và phản chấn | Đông Hoàng Chung · Phạn Âm Chấn | Dư Âm | [Cách đánh](#chuông--s2--s6) · [Hiệu ứng](#chuông--độc-quyền) |

**Ba tình huống mẫu**

- **Kiếm áp sát boss.** Dùng Lướt Ảnh tránh một đòn, đặt Phá Giáp rồi căn hướng Lưu Vân Tam Trảm để nhát ba trúng. Đủ năm lần đánh trúng thì Kiếm Tâm phóng kiếm khí. Dành đại kiếm của Vạn Kiếm Quy Tông cho lúc thanh giáp thực sự vỡ.
- **Cung giữ bãi.** Trói địch giữa vùng Mưa Tên, bắn Đại Băng Tiễn trước đợt cuối để tận dụng Phá Băng. Khi chuyển sang săn boss, thay Mưa Tên bằng Bão Đạn và thay Phá Băng nếu đối phương miễn đóng băng.
- **Trận kỳ giữ vị trí.** Cắm Khốn Tiên Trận ngay lối hẹp, đứng trong trận để hưởng Trận Nhãn, dùng Tụ Linh rồi đặt Cửu Cung Lôi Trận. Địch di chuyển được giữa các ô. Người chơi có thể phải rời trận để né dấu báo boss và mất thưởng sát thương.

Nguồn thiết kế là **Ma trận skill vũ khí tu tiên (1).xlsx**. Các hàng 2–13 và 15–16 của *Ma trận* quyết định tổ hợp. *Độc quyền* 2–38 và *Dùng chung* 2–19 cho 55 kỹ năng gồm 33 chủ động và 22 bị động. *Phong cách vẽ* 2–16 quy định tỉ lệ và chuyển động. Mốc cấp, hồi chiêu, tác dụng và chỉ dẫn nghệ thuật lấy từ bảng. Các cách xử lý va chạm, giới hạn, phí, hệ số và ngoại lệ bổ sung dưới đây là đề xuất để thử.

## 2. Kiến trúc hiện tại

### Ba đường dùng chiêu cần tách biệt

| Phần đang có | Điểm vào và dữ liệu | Điều cần giữ |
| --- | --- | --- |
| Võ học ban đầu | [game.gd](../game.gd) `cast`, `cast_martial`, `begin_aim`, [gear/progress.gd](../gear/progress.gd) `active_bar`, `cast`, [hero/path_arts.gd](../hero/path_arts.gd) | J, Q, R, F/V, bốn ô bí kíp, sách, bộ lưu sẵn, bậc, điểm, biến thể theo đạo. `form=""` có ý nghĩa riêng. |
| Cây vũ khí hiện tại | [weapon_arts.json](../data/weapon_arts.json), [weapon_school.gd](../hero/weapon_school.gd) `active`, `rank`, `branch`, `apply`, [school_combat.gd](../hero/school_combat.gd) | 11 hệ × 5 ô Q/1/2/R/F = 55 vị trí nhưng chỉ **45 ID chủ động khác nhau**. Mỗi ô có 4 bậc đầu tư chung, mỗi hệ có nội tại và nhánh A/B. J riêng. |
| Phép nhập môn và thao tác ngoài bộ | [five_arts.gd](../hero/five_arts.gd), [linh_thu.gd](../hero/linh_thu.gd), [incarnation.gd](../hero/incarnation.gd), [shortcuts.gd](../hero/shortcuts.gd) | Phép 5–9 có luyện cấp riêng. Shift dùng Ảnh Bộ, H dùng đan, Z/X lệnh thú, C biến hình thú. Hóa thân nhân vật có ưu tiên riêng. |

**Điểm dễ nhầm.** Cây cũ gồm Tu Tiên với K Kiếm, T Thương, B Đao, C Cung, N Nỏ, X Xích sắt, H Khiên và Tu Thần với P Pháp trượng, L Phù chú, A Bảo ấn, D Bùa. B và H là hai hệ độc lập. Không gộp dữ liệu hai hệ này vào Đao khiên. K, T, C, A có thể cho mượn tư thế và hình dáng. Giữ ID cũ độc lập ngay cả khi trùng tên chiêu.

### Lần theo một lệnh tấn công

1. [project.godot](../project.godot) khai báo 4.8, Compatibility, khung 1440×810, cửa sổ 1280×720, `canvas_items`. [entry.gd](../hero/entry.gd) dòng 409–431 tạo game từ [play.gd](../tools/CanhSac/play.gd). [east_game.gd](../tools/CanhSac/east_game.gd) kế thừa [campaign.gd](../tools/CanhSac/campaign.gd), rồi tới `game.gd`. CLI Đồ Giám trên máy chạy Godot 4.7.2. Cần thử đúng bản chạy khi triển khai.
2. Bàn phím đi qua `game.gd::_input`. Bản 2.5D chặn J/Q/R tại `east_game.gd::cast`, 1/2 đi qua `cast_martial`, F/V qua `begin_aim`. Khi cây vũ khí bật, F vào ô 4 và V dừng. Chuột có đường riêng qua [hud.gd](../hud.gd) dòng 270–289 và [school_view.gd](../gear/school_view.gd) `hotbar`. Chỉ sửa một đường sẽ làm chuột và phím lệch nhau.
3. `game.gd` giữ một `schools`. `school_combat.gd` kế thừa `weapon_school.gd`. `cast` kiểm tra mục tiêu, tạo `pending` trong `events`. `tick_magic → tick → commit` trừ MP và đặt hồi chiêu khi phát. `projectiles` quét đường bay, `sweep` quét vũ khí, `pulse` xử lý từng nhịp. Nhiều nhánh dựa trực tiếp vào ID và chỉ số ô, gồm tích 5 điểm tăng Q 35%, thả dây cung CQ và nội tại A/B.
4. `contact` gọi [arts.gd](../tools/CanhSac/arts.gd) `hit` dòng 256–265, chọn duy nhất một nạn nhân rồi qua `east_game.strike → game.strike` dòng 1881–1971. Đây là nơi xử lý bảo vệ, né, phòng thủ, chí mạng, giáp, hút máu, công trạng và hạ gục. Kết quả hiện trả về một cờ `confirmed`. Chưa đủ để biết sát thương hữu hiệu, chí mạng hay lý do miễn đòn.
5. Chiều ngược lại qua `campaign.hurt → game.hurt` dòng 2098–2129, có né, các lớp giảm thương, giới hạn riêng của boss, pháp bảo, `schools.defend`, `pet.protect`, HP rồi `check_player_death`. Đây là chỗ cần dùng cho Đao khiên, Chuông và Bất Khuất.
6. [actor.gd](../tools/CanhSac/Pixel/actor.gd) và [school_weapons.gd](../hero/school_weapons.gd) chọn tư thế, tay cầm, mũi và thứ tự trước/sau thân. [school_fx.gd](../shock/school_fx.gd) nhận sự kiện để vẽ qua HUD. `_rim` chiếu từng điểm mặt đất. [weapon_audio.gd](../shock/weapon_audio.gd) phát tiếng vung và va chạm. Hiệu ứng trường phái hiện được HUD vẽ riêng nên phải kiểm tra che khuất khi đưa dấu mới xuống địa hình.

### Phụ thuộc ngoài chiến đấu

- `gear/progress.gd::refresh` lấy trang bị vật lý từ [loadout.gd](../src/stage/loadout.gd), cập nhật `kit.bars[0]` và tính lực chiến. `weapon_school.active` chỉ đòi có trang bị ô vũ khí, đúng đạo và không hóa thân. Hình thế cầm tách khỏi mã vật phẩm. Đây là cơ sở để thêm 12 kiểu đánh mà không phải đổi bảng rơi đồ.
- [season.gd](../hero/season.gd) `realm_cap` và `weapon_school.limit` giới hạn cấp hiệu lực theo cảnh giới. [main_story.gd](../hero/main_story.gd) có nhiệm vụ đếm sự kiện `skill` và `pet_order`. Mốc `stage == 7` mở trang học riêng. `game.casting()` hiện chỉ kiểm tra hai chiêu sunder và formation, nên chưa đủ để bảo vệ thao tác đổi bộ.
- [skill_catalog.gd](../tools/CanhSac/skill_catalog.gd) đăng ký `skill/main` và `skill/pet`. Ví dụ `skill/main/400/1` là Khai Thiên Trảm của F cũ. Cây 11 hệ đọc JSON riêng. Mưa Tên `C2` của Cung và Nỏ hồi 10 giây, rơi từ 0,7 đến 1,5 giây. Excel quy định 14 giây và rơi tới 2,2 giây. Nếu sửa thẳng `C2` thì Nỏ cũng bị đổi.
- `game.gd::save_state/load_state` dùng hồ sơ v7, `loadout` và `weapon_school` v1. [local_accounts.gd](../hero/local_accounts.gd) dùng `saves/` khi chạy từ dự án và có đường nhập một lần từ `user://`. Kiểm tra cấu trúc chỉ đọc trong `saves/` thấy cả hồ sơ thiếu `weapon_school` và hồ sơ có đủ `form, trained, choices, waits`. Không lấy tên hay chỉ số nhân vật làm mặc định.

## 3. Trang bị

**Một bộ có bốn chủ động và ba bị động.** J là đòn thường. Giữ hai phím số quen thuộc cho phép chung và F cho ô đặc trưng thứ hai. Phím hiển thị dưới đây là mặc định. Tôn trọng phím mở bảng đã đổi.

| Ô | Nguồn | Quy tắc |
| --- | --- | --- |
| Q | Độc quyền 1 | Chiêu chính. Với Cung, ưu tiên Đại Băng Tiễn, sau đó Mưa Tên nếu không mang Đại Băng Tiễn. |
| F | Độc quyền 2 | Tuyệt kỹ. Cung dùng Mưa Tên khi mang cả hai chiêu chính, hoặc Bão Đạn nếu đã chọn tuyệt kỹ. |
| 1, 2 | S1–S8 | Hai ID khác nhau. Được để trống. Có thể hoán đổi vị trí ngoài giao tranh. |
| Nội tại vũ khí | Đi theo vũ khí | Tự bật khi đủ điều kiện. Không tháo sang vũ khí khác. |
| Hai nội tại chung | P1–P10 | Hai ID khác nhau, tự kích hoạt theo điều kiện. Biểu tượng nhỏ có mô tả, không cần phím. |

**Cung chọn hai trong ba.** Cấp 5 mở Đại Băng Tiễn. Cấp 15 thêm Mưa Tên vào F nếu trống. Cấp 30 mở Bão Đạn và hiện nút thay thế, không tự lấy mất chiêu đang dùng. Ba cặp hợp lệ là Băng + Mưa, Băng + Bão, Mưa + Bão. Khi chỉ chọn Bão thì Q để trống. P4 chỉ hữu ích với mục tiêu đóng băng, nên báo nhẹ nếu bộ thiếu nguồn băng.

**Học và mở ô.** Cần chọn đạo, đạt Luyện Khí, tới chính tuyến 2 và đeo vũ khí. Cấp hiệu lực là giá trị nhỏ hơn giữa cấp nhân vật và giới hạn cảnh giới. Tuyệt kỹ còn cần chính tuyến 10. Mưa Tên mở ở cấp 15. Linh Thú cần thú đã nhận. Chiêu chung chưa học không thể gắn, không được thêm vào gợi ý và không có hiệu lực trong trận.

| Cấp hiệu lực | Nội dung có thể mở nếu đủ điều kiện khác |
| --- | --- |
| 3–5 | S1 ở 3, P1 ở 4, chiêu chính ở 5. Trước cấp 5 vẫn giữ bộ cũ. Cho xem các mốc sớm nhưng chỉ bật bộ mới khi đủ điều kiện dùng chiêu chính. |
| 6–19 | Mở dần chiêu chung. Cung được chiêu thứ hai sớm. |
| 20–29 | Nội tại vũ khí ở 20. Hoàn tất tám chiêu chung chủ động ở 25. |
| 30–35 | Tuyệt kỹ ở 30, P10 ở 35. Các cấp sau vẫn tăng sức mạnh qua Công, Thuật và trang bị. |

**Chiêu riêng tự mở.** Hàng trên có đòn đánh thường, chiêu chính cấp 5, nội tại cấp 20 và tuyệt kỹ cấp 30. Cung có thêm Mưa Tên cấp 15. Các chiêu này giữ nguyên thông số cơ bản, tự mở khi đủ điều kiện và không tốn điểm.

**Kỹ năng chung có bốn bậc.** Mỗi lần học hoặc nâng một bậc tốn 1 điểm kỹ năng. Các kỹ năng độc lập và dùng chung tiến độ cho mọi vũ khí. Bậc đầu theo cấp ghi trong Đồ Giám. Mỗi bậc sau yêu cầu thêm 10 cấp. Ví dụ Tâm Nhãn cần cấp 4, 14, 24 và 34.

Đồ Giám giữ thông số ở bậc 4. Hồi chiêu cơ bản của kỹ năng chung từ bậc 1 đến 4 lần lượt bằng 115%, 110%, 105%, 100% giá trị đó. Chiêu không có hồi dùng 85%, 90%, 95%, 100% cho một chỉ số chính hiển thị trong bảng. Các hệ số khác giữ nguyên.

### Luồng trên màn hình

- **K → Xếp chiêu.** Cột giữa hiển thị đòn đánh thường, bốn ô chủ động và ba ô bị động của vũ khí hiện tại. Cột phải hiện mô tả, thời điểm trúng, MP, hồi thực và điều kiện học. Chọn ô để lọc chiêu. **Gắn vào ô** sửa bản nháp. **Gợi ý** chỉ điền ô trống bằng chiêu đã mở. **Áp dụng** lưu và kích hoạt bộ hiện tại. Esc bỏ bản nháp.
- **K → Võ học cũ.** Cho xem cây 11 hệ nguyên trạng và nút quay lại bí kíp. Đánh dấu rõ bộ đang dùng. Mở xem không đổi bộ. **L** vẫn cho học và sắp sách. Nếu cần thi triển chiêu cũ khi đang dùng bộ mới, dẫn về nút đổi bộ. Giữ trang nhiệm vụ `stage == 7`, phím 1–4 trong bảng học và cách vào từ sách.
- **HUD bộ mới.** Hiển thị J · Q · 1 · 2 · F · Shift · H và hàng nhỏ theo dõi ba nội tại. Ẩn thước tích Q +35% của hệ cũ. Giữ cụm phép 5–9 và thú Z/X/C. R, V, 3, 4 không gọi ngầm kỹ năng bộ khác khi đang chiến đấu bằng bộ mới. H ghi **Dùng đan** để phân biệt S6 Hồi Xuân. Shift giữ số lượt Ảnh Bộ. S1 có hồi riêng, khóa thi triển chồng cùng lúc và không cộng nối thời gian bất tử.
- **Ngắm và hủy.** Nhấn một lần dùng ngay theo hướng hoặc mục tiêu gần hợp lệ. Với chiêu chỉ điểm, Ctrl cùng phím lấy điểm con trỏ theo cơ chế có sẵn. Với chiêu đặt vùng, bấm biểu tượng để ngắm và xác nhận bằng chuột trái, chuột phải hoặc Esc hủy. Bấm lên HUD không phát đòn vào thế giới. Nhả Q kiểu cũ chỉ xử lý ở CQ cũ. Khóa lặp phím và chặn hai đầu vào cùng khung. Hóa thân, cảnh bắt buộc, hộp thoại và bảng đang mở được nhận phím trước.
- **Đổi bộ.** Kiểm tra `gear.can_change()` cùng trạng thái đang ngắm, đang ra đòn, hiệu ứng còn tác dụng, hồi chiêu, hóa thân, khóa truyện, độ kiếp và địch đang giao tranh. Phải qua ít nhất 5 giây kể từ lần đánh hoặc bị đánh gần nhất. Cùng một điều kiện cho đổi đạo, mặc nhanh, tháo vũ khí, đổi bộ qua sách và áp dụng gợi ý nếu các thao tác đó làm đổi bộ đang dùng. Hiện lý do khi bị từ chối. Cưỡng bức đổi cảnh hoặc mất điều kiện thì ngừng hiệu lực, giữ lựa chọn và hồi chiêu.

## 4. Ma trận

★ phối hợp mạnh · ● dùng được · – ít phù hợp. Theo ghi chú “không nên” của Excel, cả ba đều cho phép trang bị. ★ không tự cộng sát thương. P trong cột cuối là gợi ý. Người chơi vẫn có thể tự chọn. Có 36 ô ★, 55 ô ● và 5 ô –.

| Vũ khí | S1 | S2 | S3 | S4 | S5 | S6 | S7 | S8 | Bị động nên gắn |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Kiếm | ★ | ● | ● | ● | ● | ● | ★ | ● | P1 Tâm Nhãn, P8 Liên Kích |
| Thương | ★ | ● | ● | ● | ● | ● | ★ | ● | P8 Liên Kích, P9 Phá Địch |
| Cung | ★ | ● | ★ | ● | ★ | ● | ● | ★ | P1 Tâm Nhãn, P4 Phá Băng |
| Song chủy | ★ | ● | ● | – | ● | ● | ★ | ● | P1 Tâm Nhãn, P3 Hút Linh |
| Chùy | ● | ★ | ● | ★ | ● | ● | ★ | ● | P2 Thiết Cốt, P9 Phá Địch |
| Đao khiên | ● | ★ | ● | ★ | ● | ★ | ● | ● | P2 Thiết Cốt, P10 Bất Khuất |
| Phất trần | ● | ● | ● | ● | ★ | ★ | ● | ● | P3 Hút Linh, P5 Lôi Ấn |
| Phi kiếm | ● | ● | ★ | – | ● | ● | ★ | ★ | P1 Tâm Nhãn, P8 Liên Kích |
| Quạt | ● | ● | ★ | ● | ★ | ● | ● | ● | P6 Thiêu Đốt, P7 Tụ Khí |
| Bảo ấn | – | ★ | ★ | ★ | ★ | ● | ★ | ● | P7 Tụ Khí, P9 Phá Địch |
| Trận kỳ | – | ● | ★ | ★ | ★ | ★ | ● | ★ | P6 Thiêu Đốt, P7 Tụ Khí |
| Chuông | – | ★ | ● | ★ | ● | ★ | ● | ● | P2 Thiết Cốt, P10 Bất Khuất |

S1 Lướt Ảnh · S2 Cương Khí · S3 Tụ Linh · S4 Chấn Địa · S5 Phược Linh · S6 Hồi Xuân · S7 Phá Giáp · S8 Linh Thú.

## 5. Vũ khí

Mỗi mục ghi **nhịp đánh J**, hai chiêu chung gợi ý khi đã mở đủ và cách phối hợp. Mã ngắn dùng để tra cứu. Cấp và hồi cơ bản tính bằng cấp nhân vật và giây. Cột cuối mô tả cách thực thi đề xuất. Tỉ lệ đồ họa, nhịp, âm và màu từng chiêu ở [mục 11](#11-chi-tiết-hiệu-ứng).

### Kiếm · S1 + S7

J chém hai nhát rồi xoay quét, dùng mốc tay và mũi kiếm. Tích Kiếm Tâm bằng cách giữ mục tiêu ở rìa lưỡi. Canh nhát hất để tiếp nối cơn mưa kiếm.

| ID | Kỹ năng | Cấp | Hồi | Tác dụng theo bảng | Cách xử lý |
| --- | --- | --- | --- | --- | --- |
| `kiem.main` | **Lưu Vân Tam Trảm** | 5 | 6s | Chém 3 nhát, nhát cuối hất tung | Ba cung trước mặt ở 0,15 / 0,35 / 0,60 giây, chia 25/30/45% tổng lực. Xét lại tầm mỗi nhát. Hất ở nhát ba nếu còn mục tiêu hợp lệ. |
| `kiem.ult` | **Vạn Kiếm Quy Tông** | 30 | 30s | Mưa kiếm toàn màn | Khóa tâm lúc mở kiếm trận. Đề xuất năm đợt kiếm nhỏ từ 1,0 đến 2,2 giây chia 60%, đại kiếm ở 2,5 giây nhận 40%. Kiếm trang trí không gây thêm hit. |
| `kiem.passive` | **Kiếm Tâm** | 20 | – | Mỗi đòn thứ 5 bắn thêm kiếm khí | Tích một chấm cho mỗi nhịp trực tiếp trúng ít nhất một địch. Năm chấm về 0, sau 0,3 giây bắn một kiếm khí theo hướng nhịp thứ năm. Không tự tích. |

### Thương · S1 + S7

J đâm thẳng hai lần và quét ngang ở nhịp ba. Dùng lướt để xếp địch thành hàng, đâm từ ngoài vào rồi quay mũi kết liễu.

| ID | Kỹ năng | Cấp | Hồi | Tác dụng theo bảng | Cách xử lý |
| --- | --- | --- | --- | --- | --- |
| `thuong.main` | **Du Long Đột** | 5 | 7s | Lao đâm xuyên cả hàng | Quét đoạn từ vị trí cũ đến vị trí mới trong 0,3–0,6 giây, dừng trước tường. Xếp nạn nhân theo thứ tự xuyên. |
| `thuong.ult` | **Bách Long Phá Quân** | 30 | 28s | Đâm liên hoàn, đòn cuối xuyên giáp | Tám nhịp đâm chia 60%, đại long lúc 2,2 giây nhận 40%. Nhịp cuối bỏ qua một phần phòng thủ thường trong giới hạn xuyên hiện có, vẫn đi qua thanh giáp boss. |
| `thuong.passive` | **Long Tức** | 20 | – | Xuyên mỗi địch, sát thương +8% | Mỗi địch khác nhau xuyên trúng trong một lượt đâm thêm 8% cho các đòn sau. Đề xuất tối đa 3 tầng, làm mới hạn 3 giây. Đâm lặp cùng địch trong một lượt không tích thêm. |

### Cung · S3 + S5

J bắn thẳng, liên kích thứ ba có mũi sáng dễ nhận. Dùng trói giữ vị trí rồi đông lạnh trước các đợt tên. Đổi S5 sang S1 khi cần giữ khoảng cách.

| ID | Kỹ năng | Cấp | Hồi | Tác dụng theo bảng | Cách xử lý |
| --- | --- | --- | --- | --- | --- |
| `cung.main` | **Đại Băng Tiễn** | 5 | 10s | Tên băng lớn bay thẳng, đóng băng | Phát ở 0,4 giây, quét đoạn bay tối đa 0,3 giây, trúng địch đầu tiên thì đóng băng. Đề xuất tan ở giây 2 tính từ khi bắt đầu. Mũi tên tạo băng chưa hưởng P4. |
| `cung.rain` | **Mưa Tên** | 15 | 14s | Tên rơi từ trời xuống một vùng | Khóa điểm đất ở 0,2 giây. Ba đợt ở 0,70 / 1,45 / 2,20 giây chia 30/30/40%. Ra khỏi vòng tránh được đợt sau. |
| `cung.ult` | **Bão Đạn** | 30 | 30s | Nhiều bom rơi, nổ lan | Chín mốc nổ từ 1,0 đến 2,2 giây cách 0,15 giây. Mỗi mốc một vùng nhỏ, bom chồng hình chỉ trúng một lần mỗi mốc. Giới hạn tổng lực theo mục tiêu. |
| `cung.passive` | **Ưng Nhãn** | 20 | – | Địch càng xa sát thương càng cao | Đo từ điểm bắn đến điểm trúng đã hiệu chỉnh chiều sâu, kể cả tên rơi. Đề xuất tăng tuyến tính 0–20% tới tầm tối đa, không tăng thêm khi người bắn lùi sau lúc phát. |

### Song chủy · S1 + S7

J trái, phải, cắt chéo gần thân. Nhắm một mục tiêu lẻ, vào sau lưng để mở chảy máu rồi rút bằng lướt.

| ID | Kỹ năng | Cấp | Hồi | Tác dụng theo bảng | Cách xử lý |
| --- | --- | --- | --- | --- | --- |
| `song_chuy.main` | **Ảnh Sát** | 5 | 8s | Dịch ra sau lưng, đâm chí mạng | Kiểm tra điểm sau lưng trước khi phát. Nếu tường chắn hoặc địch biến mất thì hủy. Hai vệt X là một lần trúng chí mạng, vẫn chịu né và giảm chí mạng. |
| `song_chuy.ult` | **Thiên Ảnh Loạn Vũ** | 30 | 26s | Nhiều phân thân chém liên tục | Sáu bóng đánh so le trong 0,4–1,8 giây, nghỉ 0,3 rồi kết nổ một lần. Không tạo sáu thực thể tìm mục tiêu mới. |
| `song_chuy.passive` | **Huyết Ấn** | 20 | – | Chí mạng gây chảy máu 3s | Chí mạng trực tiếp tạo một vết thương 3 giây. Đề xuất sáu nhịp cách 0,5 giây. Làm mới hạn, giữ nhịp kế, không nhân số vết. |

### Chùy · S4 + S7

J vung ngắn, bổ, nện. Mở bằng Chấn Địa để đòn nặng trúng khi mục tiêu còn choáng.

| ID | Kỹ năng | Cấp | Hồi | Tác dụng theo bảng | Cách xử lý |
| --- | --- | --- | --- | --- | --- |
| `chuy.main` | **Liệt Địa Chùy** | 5 | 9s | Đập đất, choáng 1,5s | Nện lúc 0,4 giây, chỉ một lần. Vết nứt lan là hình ảnh. Choáng sau khi tính sát thương. |
| `chuy.ult` | **Thiên Trụy** | 30 | 32s | Nhảy cao giáng xuống, choáng 2,5s | Khóa tâm đáp trước khi nhảy. Giáng ở 1,0 giây, sóng ở 1,2 giây. Chia 75/25%. Mỗi địch chỉ kiểm tra choáng một lần. Nhảy không cấp quyền bay hay miễn sát thương. |
| `chuy.passive` | **Trọng Lực** | 20 | – | Sát thương lên địch bị choáng +20% | Kiểm tra trạng thái choáng thực ngay trước từng hit. Không tính khựng hình, giật mình thường hoặc thời gian boss vỡ giáp. |

### Đao khiên · S2 + S6

J gạt khiên, đao ngang, chém trả. Quay mặt về địch để tích lượng đỡ. Đổi sang S4 để giữ bãi.

| ID | Kỹ năng | Cấp | Hồi | Tác dụng theo bảng | Cách xử lý |
| --- | --- | --- | --- | --- | --- |
| `dao_khien.main` | **Bất Động Thuẫn** | 5 | 10s | Đỡ đòn, khiêu khích, phản kích | Nhận đòn trong cung trước ±65° từ 0,2 đến 3,2 giây. Khiêu khích quái thường, phản một lần mỗi đòn nguồn. Chỉ tích phần do chính tường khiên giảm. |
| `dao_khien.ult` | **Kim Cương Trảm** | 30 | 28s | Trả lại sát thương đã đỡ | Khóa lượng đỡ ở lúc phát, tiêu đúng một lần khi chém tại 0,6 giây. Phần trả chia theo địch trúng, có trần theo Công. Không có tích vẫn có nhát chém nền. |
| `dao_khien.passive` | **Hộ Chủ** | 20 | – | Máu dưới 30% giảm sát thương nhận | Kiểm tra HP trước đòn. Dưới 30% thì giảm thương, về 30% trở lên thì tắt. Không tự thêm lớp khiên. |

### Phất trần · S5 + S6

J quất tơ cong, quét và thu. Kéo kẻ bắn xa khỏi đội hình, giữ bằng trói rồi quét đạn khi bị vây.

| ID | Kỹ năng | Cấp | Hồi | Tác dụng theo bảng | Cách xử lý |
| --- | --- | --- | --- | --- | --- |
| `phat_tran.main` | **Vạn Ti Triền** | 5 | 8s | Tơ quấn trói, kéo địch lại | Khóa địch hợp lệ, siết lúc 0,6 giây. Kéo từng đoạn tới trước người, dừng sát vật cản. Trói còn hiệu lực đến khi kén tan. |
| `phat_tran.ult` | **Thanh Phong Tảo Trần** | 30 | 26s | Quét toàn màn, hất lùi, xóa đạn | Sóng tiến từ 0,5 đến 1,2 giây. Mỗi địch bị quét một lần. Chỉ xóa đạn có cờ cho phép khi mặt sóng đi qua, loại trừ đạn kịch bản và dấu báo boss. |
| `phat_tran.passive` | **Thanh Tịnh** | 20 | – | Tự giải khống chế định kỳ | Mỗi 12 giây thử giải một hiệu ứng bất lợi có thể giải. Ưu tiên choáng, trói rồi chậm. Không giải trói kịch bản, Huyết Xích hay độ kiếp. |

### Phi kiếm · S3 + S7

J điều một kiếm rời vai, xuyên ngắn rồi thu. Chọn địch đông để tận dụng bốn kiếm. Đây là vũ khí chiến đấu độc lập với ngự kiếm di chuyển.

| ID | Kỹ năng | Cấp | Hồi | Tác dụng theo bảng | Cách xử lý |
| --- | --- | --- | --- | --- | --- |
| `phi_kiem.main` | **Ngự Kiếm Truy Hồn** | 5 | 5s | Kiếm bay tự tìm 4 địch | Tối đa bốn địch khác nhau. Mỗi kiếm đặt trước một đích, chỉ đổi sang địch chưa được chọn nếu mục tiêu chết. Kiếm dư trở về, không dồn bốn hit vào boss. |
| `phi_kiem.ult` | **Thiên Kiếm Trận** | 30 | 30s | Kiếm trận vây chém một vùng | Tám kiếm cắm tạo biên. Bốn nhịp xoáy trong 1,0–2,8 giây, kiểm tra vị trí ở mỗi nhịp. |
| `phi_kiem.passive` | **Linh Kiếm Hộ Chủ** | 20 | – | Kiếm nhỏ bay quanh, tự đỡ 1 đòn | Đỡ một đòn hợp lệ còn sát thương ở lớp phòng ngự vũ khí rồi hồi 10 giây. Đòn đã né không tiêu kiếm. Không đỡ lệnh tử vong bắt buộc. |

### Quạt · S3 + S5

J gập, xòe, phẩy quạt hình quạt tròn. Giữ cụm địch trong nón lửa để đốm cháy nhảy sang hàng sau.

| ID | Kỹ năng | Cấp | Hồi | Tác dụng theo bảng | Cách xử lý |
| --- | --- | --- | --- | --- | --- |
| `quat.main` | **Liệt Hỏa Phiến** | 5 | 7s | Lửa hình nón, thiêu đốt | Sóng lửa quét nón từ 0,35 đến 1 giây. Một tiếp xúc mỗi địch, ba lớp màu dùng chung một lần gây cháy. |
| `quat.ult` | **Phượng Hoàng Vũ** | 30 | 28s | Phượng lửa bay xuyên màn | Chốt hướng phượng lúc 0,8 giây, thân bay xuyên từ 1,0–2,5 giây. Một hit mỗi địch. Vệt đất cháy tắt ở 4 giây, đề xuất chỉ dùng làm dư ảnh. |
| `quat.passive` | **Phong Hỏa** | 20 | – | Thiêu đốt lan sang địch kề bên | Sau 0,3 giây chọn một địch gần nhất chưa cháy. Mỗi nguồn cháy gốc chỉ lan một lần. Cháy do lan không lan tiếp. |

### Bảo ấn · S4 + S7

J điểm đất bằng ấn nhỏ. Dùng choáng gần để giữ địch dưới bóng ấn, sau đó hạ núi giảm thủ.

| ID | Kỹ năng | Cấp | Hồi | Tác dụng theo bảng | Cách xử lý |
| --- | --- | --- | --- | --- | --- |
| `bao_an.main` | **Phiên Thiên Ấn** | 5 | 11s | Ấn phóng to đè xuống, choáng 2s | Tung rồi khóa điểm, bóng co tới 0,9 giây mới xét trúng một lần. Choáng sau khi đè. |
| `bao_an.ult` | **Trấn Sơn Hà** | 30 | 32s | Trấn cả màn, giảm thủ địch | Núi chạm lúc 1,8 giây. Giảm 25% phòng thủ trong 5 giây sau khi trúng. Hai vòng chữ là dư âm. Giữ riêng hiệu ứng S7. |
| `bao_an.passive` | **Uy Áp** | 20 | – | Địch gần bị giảm tốc đánh | Kiểm tra địch ở gần bằng vòng trên mặt đất. Ra khỏi vòng trả tốc độ đánh, không kéo dài mốc ra đòn đang báo hoặc tác động lịch boss. |

### Trận kỳ · S3 + S5

J phóng phù từ đầu cờ theo hướng. Dựng trận để khống chế lối vào rồi tự chọn đứng trong trận hay lùi tránh đòn.

| ID | Kỹ năng | Cấp | Hồi | Tác dụng theo bảng | Cách xử lý |
| --- | --- | --- | --- | --- | --- |
| `tran_ky.main` | **Khốn Tiên Trận** | 5 | 12s | Vùng trói chân, làm chậm | Bốn cờ tạo một vùng tồn tại từ 0,8 đến 3,8 giây. Trói một lần trong 1 giây khi chạm, làm chậm 35% trong vùng. Ra vào lại không trói lần hai. |
| `tran_ky.ult` | **Cửu Cung Lôi Trận** | 30 | 30s | Sét đánh luân phiên 9 ô | Thứ tự 9 ô từ trái sang phải, trên xuống dưới theo mặt phẳng đã khóa. Đánh lúc 0,8 + 0,2 × i với i từ 0 đến 8. Giây 2,8 đánh toàn lưới một lần. |
| `tran_ky.passive` | **Trận Nhãn** | 20 | – | Đứng trong trận tăng sát thương 15% | Chủ đứng trong bất kỳ trận đang hoạt động của mình được +15%. Hai trận giao nhau vẫn chỉ một lần. Xét lại tại từng nhịp. |

### Chuông · S2 + S6

J phát hai tiếng ngắn rồi ngân thành vành sóng. Đón đòn vào khiên rồi dùng các vòng Phạn Âm đẩy địch ra.

| ID | Kỹ năng | Cấp | Hồi | Tác dụng theo bảng | Cách xử lý |
| --- | --- | --- | --- | --- | --- |
| `chuong.main` | **Đông Hoàng Chung** | 5 | 12s | Chuông úp tạo khiên, khiêu khích | Úp chuông ở 0,3 giây, giữ 4 giây hoặc tới khi cạn khiên. Khiêu khích quái thường trong phạm vi khi chuông chạm đất. |
| `chuong.ult` | **Phạn Âm Chấn** | 30 | 28s | Sóng âm choáng và đẩy lùi | Vòng sóng phát ở 0,8 / 1,4 / 2,0 giây. Xét lúc vành quét qua, mỗi vòng trúng mỗi địch tối đa một lần. Chỉ vòng cuối gây choáng, đẩy theo từng vòng. |
| `chuong.passive` | **Dư Âm** | 20 | – | Khiên vỡ gây sóng phản đòn | Một sóng khi sát thương làm cạn khiên Đông Hoàng Chung hoặc S2. Không kích hoạt khi hết hạn, thay khiên, đổi bản đồ hoặc do sóng phản khác. |

## 6. Chiêu chung

### Chủ động

| Mã | Tên | Cấp | Hồi | Tác dụng theo bảng | Cách xử lý |
| --- | --- | --- | --- | --- | --- |
| S1 | **Lướt Ảnh** | 3 | 6s | Lướt né, miễn thương ngắn | Dùng hướng di chuyển, nếu đứng yên dùng hướng mặt. Từ 0,1 đến 0,3 giây di chuyển có kiểm tra đất. Đề xuất miễn thương trong khoảng đó. Không tiêu lượt Shift, không dùng khi bị trói. |
| S2 | **Cương Khí** | 8 | 18s | Khiên bằng 20% máu | Hấp thụ bằng 20% HP tối đa tại lúc phát, đề xuất tồn tại 5 giây. Phân biệt vỡ do bị đánh và tự tan. |
| S3 | **Tụ Linh** | 10 | 20s | Tăng sát thương 25% trong 6s | Từ giây 0,5 tăng sát thương trực tiếp của J và bộ vũ khí. Không nhân hồi máu, khiên hoặc sát thương trả lại. |
| S4 | **Chấn Địa** | 12 | 16s | Choáng vùng gần 1s | Dậm chân ở giây 0,25. Một lần khống chế quanh người. Không tự gây một hit sát thương nếu chưa có hệ số. |
| S5 | **Phược Linh** | 16 | 15s | Trói 2s | Khóa một mục tiêu, giây 0,3 bắt đầu trói. Chặn di chuyển, vẫn cho đánh tại chỗ. Mục tiêu bất hợp lệ trước lúc phát thì hủy. |
| S6 | **Hồi Xuân** | 18 | 24s | Hồi 25% máu | Hồi một lần ở giây 1,0 theo HP tối đa. Đủ máu thì từ chối. Không mất đan, không kích hoạt nhiệm vụ dùng đan. |
| S7 | **Phá Giáp** | 22 | 14s | Địch nhận thêm 20% trong 5s | Đặt dấu lên một mục tiêu ở giây 0,2. Làm mới thời gian, không cộng nhiều dấu. Chỉ tăng sát thương nhận, không tự xóa thanh giáp. |
| S8 | **Linh Thú** | 25 | 35s | Pet tung skill ngay, mạnh hơn | Chọn một lệnh Z hoặc X khi gắn. Sau 0,6 giây yêu cầu thú thực hiện lệnh đúng dạng hiện tại. Dùng giá MP, máu và hồi gốc của lệnh thú một lần. Tăng 20% sát thương của lần đó. |

### Bị động

| Mã | Tên | Cấp | Hồi | Tác dụng theo bảng | Cách xử lý |
| --- | --- | --- | --- | --- | --- |
| P1 | **Tâm Nhãn** | 4 | – | Chí mạng +8% | Cộng 0,08 vào tỉ lệ chí mạng, dùng quy tắc kháng chí mạng hiện tại. Hiện mắt khi thật sự chí mạng. |
| P2 | **Thiết Cốt** | 6 | – | Máu và thủ +12% | Nhân HP tối đa và Thủ với 1,12 một lần. Đổi bộ không tự hồi HP, hạ trần thì kẹp HP. Không ghi đè chỉ số nền. |
| P3 | **Hút Linh** | 9 | – | Hồi máu bằng 4% sát thương | Thêm 4% vào lần tính hút máu trên HP thực mất. Không hút từ sát thương vượt máu, đòn hụt, phản đòn hay thú. |
| P4 | **Phá Băng** | 11 | – | Đánh địch đóng băng +30% | Nhân 1,30 nếu mục tiêu đã đóng băng trước nhịp này. Chậm, bị trói và choáng không tính là đóng băng. |
| P5 | **Lôi Ấn** | 14 | – | 12% phóng sét lan 3 địch | Mỗi hành động trực tiếp có một lần thử 12% tại hit hợp lệ đầu. Tối đa ba địch khác nhau, cách 0,08 giây mỗi bước. Không quay lại đích cũ. |
| P6 | **Thiêu Đốt** | 17 | – | Đòn đánh có thể gây cháy | Thử 15% tại hit trực tiếp đầu của hành động, đốt 3 giây. Dùng chung một trạng thái cháy với Quạt, giữ nguồn mạnh hơn và làm mới hạn. |
| P7 | **Tụ Khí** | 21 | – | Giảm hồi chiêu 10% | Cộng 0,10 vào haste khi tính hồi bốn ô chủ động mới rồi qua hàm giảm hồi của game một lần. Không tác động J, Shift, đan, thú hay hồi nội tại. |
| P8 | **Liên Kích** | 24 | – | 15% đánh thêm một đòn | Đề xuất thử một lần với mỗi J trúng. Sau 0,1 giây đánh phụ vào cùng địch nếu còn sống trong tầm, không tăng combo và không thử thêm lần nữa. |
| P9 | **Phá Địch** | 27 | – | Sát thương lên boss +15% | Nhân 1,15 đúng một lần khi nạn nhân được game nhận diện là boss. Không áp với tinh anh chỉ vì có danh hiệu. |
| P10 | **Bất Khuất** | 35 | – | Chịu 1 đòn chí tử, mỗi ải 1 lần | Nếu lượng sát thương cuối đủ giết, giữ 1 HP và cho 0,8 giây hồi thế. Đánh dấu đã dùng trước khi phát hình. Xem cách xác định lượt ở mục 7. |

## 7. Chiến đấu

### Từ lúc bấm đến lúc trúng

1. **Nhận lệnh.** Một hàm định tuyến theo chế độ, ô và cách ngắm. Kiểm tra cấp, đạo, trang bị, bản đồ, trạng thái sống, hồi chiêu, khóa thao tác và chi phí. Tôn trọng chỗ cấm chiến đấu, tập mộc nhân và điều kiện bay của game. Mộc nhân không tích nội tại, hồi máu hoặc rơi đồ.
2. **Lấy đà.** Gán số lượt thi triển, khóa hành động xung đột, hiển thị hướng hoặc vùng dự kiến. Kiểm tra MP nhưng chưa trừ. Hủy trước lúc phát nếu bị ngắt, chết, mở bảng, chuyển vùng, mất đích bắt buộc hoặc điểm đến không hợp lệ. Không trừ phí và không đặt hồi. Chiêu theo hướng có thể vung hụt.
3. **Phát.** Xác nhận lần cuối ngay tại mốc phát. Chụp vị trí, hướng, chỉ số nguồn và đích cần khóa. Trừ đúng một lần, bắt đầu hồi theo ID, phát đúng một sự kiện nhiệm vụ nếu là Q. S8 dùng chung thao tác xác nhận của thú để không trừ MP hai lần. Nếu lệnh bị từ chối thì cả hai đồng hồ đều giữ nguyên. Đã phóng mà hụt vẫn tốn phí.
4. **Giải quyết từng nhịp.** Duyệt mọi mốc vừa vượt qua trong bước thời gian, kể cả khung chậm. Chống lặp bằng bộ `(cast_id, pulse_index, target_instance_id)`, thêm chỉ số viên đạn khi từng viên thực sự được phép trúng độc lập. Đánh dấu đã thử trước khi tung né, tránh thử lại mỗi khung. Lọc địch chết, đang hồi sinh, về gốc, bị bảo vệ và mục tiêu sau vật cản. Đòn di chuyển quét cả đoạn. Đòn rơi chốt đất, không kéo đích theo đối thủ.
5. **Xác nhận kết quả.** Vẫn dùng `arts.hit → strike`. Trả kèm kết quả riêng cho mỗi nạn nhân gồm trúng, HP mất thực, chí mạng, giáp trước/sau, trạng thái đặc biệt và hạ gục. Chụp dữ liệu trước `defeat`. Xếp hiệu ứng phụ vào hàng đợi, xử lý sau khi `single_victim` và `hit_element` đã trả về trạng thái cũ. Không gọi đệ quy `strike` từ giữa vòng lặp.
6. **Thu thế.** Tách thời điểm cho phép cử động, nhịp cuối gây sát thương và lúc hình ảnh tan. Ví dụ Mưa Tên vẫn rơi khi người chơi đã bắn chiêu khác. Ngắt sau lúc phát giữ phí và hồi, bỏ phần cần vận công tiếp, giữ đạn đã rời tay nếu còn trong cùng trận. Chết, đổi vùng, đăng xuất, hóa thân hoặc vào cảnh bắt buộc dọn sạch đòn chờ, vòng hiệu lực, đạn, âm lặp và camera tạm.

### Vùng tác dụng và ưu tiên sát thương

- Dùng mặt phẳng [foe_rules.gd](../foe_rules.gd) `PLANE`. Với khoảng cách và hướng, chia chênh lệch hai điểm cho `PLANE`. Khi dựng biên, nhân độ lệch với `PLANE` rồi chiếu bằng camera hiện hành. Không nén tọa độ thế giới lần hai. Dùng `inside_circle`, `inside_lane` cho vùng tương ứng. Với ô trận dùng biên trái/trên đóng và phải/dưới mở để một điểm không thuộc hai ô. Dùng cùng phép tính cho xem trước và gây sát thương.
- “Toàn màn” là vùng chiến đấu hữu hạn trong thế giới, cố định từ lúc phát theo cấu hình chiêu. Đề xuất thử bán kính 560 đơn vị quanh người cho Vạn Kiếm Quy Tông, Trấn Sơn Hà và Phạn Âm Chấn, dải dài 900 theo hướng cho Thanh Phong Tảo Trần và Phượng Hoàng Vũ. Giới hạn thử 12 mục tiêu mỗi đợt, ưu tiên khoảng cách rồi ID ổn định. Zoom, màn rộng, rung và số hạt không thay đổi kết quả. Không lôi quái đang về gốc hoặc đánh boss ngoài lãnh địa.
- Công hoặc hỗn hợp Công/Thuật → hệ số tổng × trọng số nhịp → thưởng nguồn, nguyên tố một lần và điều kiện mục tiêu → đường tính phòng thủ, chí mạng, giảm thương và giáp hiện có. Xét điều kiện động như P4, Trọng Lực và Trận Nhãn ngay trước hit. Chỉ sau khi trúng mới áp khống chế, cộng tầng, hút máu và phát phản hồi. Không dùng màu VFX để suy ngược hệ ngũ hành.
- Đòn trực tiếp gồm J và nhịp sát thương của chiêu vũ khí mới. Phép 5–9, thú, chiêu cũ, độc, bỏng, chảy máu, kiếm khí sinh thêm, sét lan, phản kích và Liên Kích không kích lại nội tại tấn công mới. Mỗi hành động có tối đa một lần thử cho từng P5, P6 và P8 đủ điều kiện. Một nhịp quét năm địch giúp Kiếm Tâm tăng một chấm. Ba nhịp Tam Trảm có thể tăng ba chấm. Dùng sự kiện nguồn riêng cho mỗi hiệu ứng phụ, vẫn qua bảo vệ và giáp của game.
- P2 và Hộ Chủ tuân theo giới hạn chỉ số theo `gear/progress.gd`. P1/P3/P7 chỉ tác động đường tính của bộ mới. P2 có hiệu lực khi bộ đang dùng, tính từ giá trị gốc mỗi lần thay bộ. Giữ điểm lực chiến, lợi ích sách đã học và trang bị theo hệ hiện có trong bản thử, không cộng điểm bộ mới lần hai. Theo dõi riêng chênh lệch lực chiến do bộ bí kíp cũ khi so sánh hai nhân vật.

### Tương tác phải kiểm soát

| Trường hợp | Quy tắc đề xuất |
| --- | --- |
| Phá Giáp S7, lộ điểm yếu, giáp boss | S7 là dấu tăng sát thương nhận 20% trong 5 giây. Tách khỏi `exposed_until` cũ 30%. Cùng lúc chỉ lấy mức lớn hơn. Trong cửa sổ vỡ giáp, tạm bỏ cả hai dấu nhưng đồng hồ vẫn chạy. `BossRules.armor_damage` duy nhất trừ giáp và nhân ba. Đòn làm vỡ vẫn tính thường, các đòn sau ×3 trong 5–7 giây rồi hồi đầy giáp. |
| Khống chế | Boss, đơn vị kịch bản miễn khống chế theo luật game. Quái tinh anh nhận nửa thời lượng rồi nhân `control_scale`. Không dùng giật nhẹ mặc định `e.stun` làm bằng chứng cho Trọng Lực. Theo dõi riêng choáng kỹ năng, đóng băng, trói, chậm và nguồn hiệu ứng. Khi đặt dấu thuần hỗ trợ như S7, dùng kiểm tra mục tiêu riêng, tránh gọi đường sát thương tối thiểu 1 HP. Cùng loại lấy hạn xa hơn. |
| Lãnh địa và cơ chế đặc biệt | Gọi `domain_radius(e)`, chỉ Huyền Quy Hai Đầu và Cửu Vỹ 2.240, còn lại 1.120. Hủy dấu, sát thương chờ và liên kết khi boss về gốc. Giữ nguyên hồi giáp, HP và ngoại lệ Huyết Vũ, phong ấn, đòn kết liễu kịch bản. Không biến sát thương giới hạn của Huyết Vũ thành chuỗi nội tại. |
| Đỡ và phản | Sau pháp bảo, xử lý miễn/đỡ của vũ khí, giảm thương, rồi khiên còn lại, sau đó `pet.protect`. S2 và Chuông chia một lớp, giữ giá trị còn lại lớn hơn cùng hạn của lớp thắng, không cộng. Mỗi lớp có mã nguồn và lý do kết thúc. Chỉ vỡ do sát thương mới nổ Dư Âm. Đao khiên đo phần giảm riêng của Bất Động Thuẫn, không tính né, pháp bảo, HP thú hay lượng S2 hấp thụ. |
| S8 và lệnh thú | Dùng lại `available/can_cast/resolve` của `linh_thu.gd`, tách phần thực thi hợp lệ trong `confirm` để nhận yêu cầu từ cả hai đường. Giữ điều kiện HP của Sơn Lâm, bóng ngắm, mục tiêu và `pet_order`. Khi thú bận, chết, choáng hoặc chiêu thú đang hồi, báo nguyên nhân. S8 không xóa hồi Z/X. |
| Bất Khuất và “mỗi ải” | Ngoài trời đề xuất một lượt từ khi phát sinh giao tranh đến khi hết địch cảnh giác liên quan và qua 5 giây an toàn. Với trận kịch bản dùng mã lượt của trận. Trong `game.hurt` xét sau thú, ngay trước khi trừ HP chí tử, trước cơ chế hồi sinh khác. Không chặn tử vong cưỡng bức ở [kiep_chu.gd](../hero/kiep_chu.gd) hoặc độ kiếp. Tháp mô phỏng ở [tower.gd](../hero/tower.gd) không nhận thêm một mạng. Đổi bộ hoặc tải lại không tự cấp lượt. |
| Thời gian | Dùng thời gian mô phỏng cho đòn, khiên, trạng thái và hồi khi đang chơi. Tôn trọng nhánh dừng game và khựng hình trong `_process`. Khi tải chỉ bù thời gian ngoài game cho hồi chiêu đã lưu, không giải lại đòn dở hay tạo hit khi đăng nhập. |

### Thông số thử để so sánh

Excel chưa ấn định MP, hệ số sát thương cơ bản và nhiều bán kính. Các số sau là **giả thuyết thử nghiệm bậc đầu**, chưa phải dữ liệu cân bằng đã duyệt. Đơn vị tầm là đơn vị game trên mặt phẳng. 100% là một lần sức mạnh gốc trước phòng thủ. Hồi gốc lấy từ bảng, sau đó áp dụng `journey.remaining` một lần.

| Chiêu | MP | Tổng lực mỗi địch | Tầm và giới hạn thử | Phát và nhịp trúng tính bằng giây |
| --- | --- | --- | --- | --- |
| Lưu Vân Tam Trảm | 12 | 225% | Quạt 110°, tầm 145 / 160 / 180, 3 địch | Phát 0,15. Nhịp 0,15 / 0,35 / 0,60 |
| Vạn Kiếm Quy Tông | 50 | 900% | Vùng 560, 12 địch | Phát 1,0. Mưa 1,0 / 1,3 / 1,6 / 1,9 / 2,2. Kết 2,5 |
| Đại Băng Tiễn | 16 | 260% | Tầm 650, bán kính va chạm 18, 1 địch | Phát 0,4. Xét va chạm tới 0,7 |
| Mưa Tên | 22 | 235% | Tầm 600, bán kính 128, 6 địch | Phát 0,2. Nhịp 0,7 / 1,45 / 2,2 |
| Bão Đạn | 48 | 810% nếu trúng đủ | Tầm 600, bán kính mỗi nổ 80, tối đa 6 địch mỗi mốc | Phát 0,5. Chín nhịp × 90% |
| Du Long Đột | 14 | 265% | Tầm 360, nửa rộng 33, 8 địch | Lao 0,30–0,60. Mỗi địch chỉ trúng một lần |
| Bách Long Phá Quân | 48 | 860% | Tầm 550, nửa rộng 48, 8 địch | 8 nhịp 0,60–2,00, kết 2,20 cộng 30 điểm phần trăm xuyên thủ, tổng tối đa 80% |
| Ảnh Sát | 16 | 185% trước chí mạng | Tầm 325, kiểm tra lại trong 92 sau dịch chuyển | Dịch lúc 0,15. Một đòn lúc 0,20 |
| Thiên Ảnh Loạn Vũ | 44 | 840% | Khóa một địch trong tầm 340 | 6 lần mỗi lần 10% từ 0,40 đến 1,80, kết 40% ở 2,10 |
| Liệt Địa Chùy | 18 | 320% | Bán kính 180, 6 địch | 0,40 rồi choáng 1,5 giây |
| Thiên Trụy | 52 | 920% | Tầm 365, bán kính 191 rồi 265, 10 địch | Khóa điểm khi nhảy, phát 0,40, giáng 1,00, sóng 1,20. Choáng tối đa một lần 2,5 giây |
| Bất Động Thuẫn | 16 | Phản 75% phần đã đỡ vào nguồn | Khiêu khích bán kính 210, đỡ trước ±65° | 0,20–3,20 đỡ 50%, tích tối đa 200% Công trong 6 giây |
| Kim Cương Trảm | 44 | 560% cộng phần trả chia đều | Quạt 130°, tầm 235, 8 địch | 0,60 chém, tiêu tích một lần. Hủy trước đó giữ tích |
| Đông Hoàng Chung | 20 | Khiên 25% HP tối đa | Khiêu khích bán kính 230 | 0,30 dựng khiên trong 4 giây. Dư Âm phản 150% lực, bán kính 240, tối đa 8 địch |
| Phạn Âm Chấn | 48 | 640% chia 25/30/45% | Bán kính 560, 12 địch mỗi vòng | 0,80 / 1,40 / 2,00. Sóng đi 0,56 giây, mỗi lần đẩy 48 trong 0,16 giây. Vòng cuối choáng 1,5 giây |
| Vạn Ti Triền | 16 | 210% | Tầm 420, 1 địch | Phát 0,30, siết 0,60. Kéo trong 0,36 giây và giữ kén đến 2,50 trên quái thường |
| Thanh Phong Tảo Trần | 44 | 580% | Dài 900, nửa rộng 174, tối đa 12 địch | Sóng từ 0,50 đến 1,20. Đẩy 138 và xóa đạn thường được đánh dấu khi quét qua |
| Ngự Kiếm Truy Hồn | 15 | 190% mỗi địch | Tầm 460, 4 đích riêng | Phát 0,30. Nhịp 0,60 / 0,90 / 1,20 / 1,50. Mỗi kiếm dùng ¼ hệ số tổng 760% |
| Thiên Kiếm Trận | 50 | 880% chia 20/20/25/35% | Tầm 460, bán kính 172, 12 địch mỗi nhịp | Cắm từng kiếm từ 0,10 đến 0,80. Xoáy 1,00 / 1,60 / 2,20 / 2,80 |
| Liệt Hỏa Phiến | 16 | 245% và cháy theo P6 | Nón 110°, bán kính 225, 6 địch | 0,35–1,00. Phong Hỏa lan tối đa 150 sau 0,30 giây |
| Phượng Hoàng Vũ | 46 | 690% | Dài 900, nửa rộng 101, 12 địch | Chốt 0,80. Bay 1,00–2,50. Vệt lửa chỉ để hiển thị |
| Phiên Thiên Ấn | 22 | 335% | Tầm 410, bán kính 99, 6 địch | Tung 0,30, trấn 0,90. Choáng 2 giây |
| Trấn Sơn Hà | 50 | 600% | Bán kính 560 quanh điểm phát, 12 địch | 1,80. Giảm 25% thủ trong 5 giây, nhường trạng thái vỡ giáp |
| Khốn Tiên Trận | 20 | Khống chế | Tầm 420, bán kính 114 | 0,80–3,80. Trói 1 giây, giảm 35% tốc chạy trong trận |
| Cửu Cung Lôi Trận | 48 | 800% chia 38/62% | Tầm 460, nửa cạnh 190, 12 địch mỗi nhịp | 0,80–2,40 mỗi 0,20 giây một ô. 2,80 toàn trận |
| S1 / S2 / S3 / S4 | 8 / 18 / 16 / 14 | Theo tác dụng, không thêm sát thương | Lướt tối đa 145, hai phép tự thân, dậm bán kính 145 | 0,10 / 0,20 / 0,50 / 0,25 |
| S5 / S6 / S7 / S8 | 12 / 22 / 14 / theo thú | Theo tác dụng | 420 / tự thân / 420 / theo thú | 0,30 / 1,00 / 0,20 / 0,60 |

Căn cứ so sánh là KQ cũ 150% mỗi 4 giây và 8 MP, KF cũ 900% mỗi 20 giây và 46 MP, CQ cũ 180% mỗi 4 giây và 8 MP, C2 cũ 235% mỗi 10 giây và 22 MP. Tam Trảm đủ ba nhịp cho 37,5% lực mỗi giây như KQ trước khi tính thu thế. Bão Đạn có rủi ro hụt nhiều nhịp nên cần đo cả đích đứng và chạy. Không tăng hệ số từng mũi để bù theo cảm giác.

Với 10 vũ khí tiếp theo, đo theo cùng bài trước khi khóa số. Điểm khởi đầu đề xuất cho hiệu ứng chưa có trị số là kiếm khí Kiếm Tâm 60% lực, P8 bằng 50% đòn J nguồn, P5 mỗi bước 30% lực, bỏng 3 nhịp × 15%, chảy máu 6 nhịp × 8%. Sức chứa Chuông thử 25% HP. Đao khiên thử đỡ 50% trong góc, tích tối đa 200% Công trong 6 giây. Mọi mức thử phải có trường điều chỉnh trong Đồ Giám khi triển khai.

## 8. Dữ liệu

### Phương án tích hợp

Giữ một đầu mối `g.schools`. Bổ sung nhánh bộ mới ở chỗ điều phối và tách xử lý riêng theo trách nhiệm. Giữ `form` cũ nguyên nghĩa. Không nhét 12 dòng mới vào `data.forms` cũ vì nhiều hàm suy ra hành vi từ ký tự ID, thứ tự ô và kích thước mảng. Không cần thêm Autoload.

| Nơi sở hữu | Thay đổi dự kiến trong giai đoạn triển khai | Phạm vi sống |
| --- | --- | --- |
| `data/weapon_matrix.json` mới | 12 vũ khí, 55 định nghĩa, ký hiệu tương hợp, tổ hợp gợi ý, liên kết hình và âm. Không đọc Excel lúc chạy. | Dữ liệu gốc chỉ đọc |
| `hero/weapon_school.gd` và thành phần bộ mới | Giữ `record/restore` v1. Cung cấp `active_mode`, `resolve_slot`, `can_apply`, `apply_build`, `snapshot`. Kiểm tra điều kiện cho toàn bộ bản nháp trước khi thay bộ, tính lại chỉ số đúng một lần. | Mỗi nhân vật |
| `hero/school_combat.gd` và phần xử lý chiêu mới | Dùng lại chọn đích, khoảng cách, kiểm tra đường đi, phát, quét đạn, phân nhịp. Tách tra cứu ID mới, hàng đợi và nội tại khỏi `match` 45 chiêu cũ. Chỉ một nhánh nhận lệnh hoặc xử lý đỡ tại một thời điểm. | Phiên, trận, từng lần thi triển |
| `game.gd`, `east_game.gd`, `campaign.gd`, `arts.gd` | Đưa chuột và phím về cùng yêu cầu. Bổ sung kết quả trúng có cấu trúc bên cạnh `confirmed` để không phá lời gọi cũ. Dùng chung đường gây và nhận sát thương. Đặt kết quả trước mọi nhánh thoát sớm. | Một tiếp xúc |
| `gear/progress.gd`, `hero/path_arts.gd` | Chỉ tính thưởng bộ mới khi thực sự bật. Tách khỏi tích thế Q của cây cũ. Giữ thưởng riêng của đạo và các điều kiện nhiệm vụ. | Theo trạng thái trang bị |
| `gear/school_view.gd`, `hud.gd` | Thêm trang và thanh mới. Cùng một danh sách ô cho vẽ, tooltip, phím và vùng bấm. Chỉ giữ bản nháp và lựa chọn đang xem. | Đóng bảng thì hủy bản nháp |
| `hero/school_weapons.gd`, `Pixel/actor.gd`, `shock/school_fx.gd`, `shock/weapon_audio.gd` | Tra kiểu cầm riêng qua mã hình, nhận sự kiện lấy đà, phát, trúng, chặn, tan. Không trừ HP trong hàm vẽ. | Sự kiện và tài nguyên hiển thị |

Tách **chế độ đang dùng** khỏi **bộ đang xem**. Ba giá trị `classic`, `school`, `matrix` đại diện cho bí kíp ban đầu, cây 11 hệ và bộ 12 vũ khí. Khi chuyển sang `matrix`, giữ `weapon_school.form` để quay lại. Hàm `active` cũ phải loại trừ chế độ mới. Các nơi cần biết “đang dùng một bộ vũ khí” dùng điều kiện gộp mới, đặc biệt `path_arts.hit` và đường chọn J. Trong `tick` vẫn giảm hồi của các chế độ đã lưu, chỉ bộ thực sự hoạt động được ghi `hero.school_form`. Không để nhánh cũ gọi `clear` xóa sự kiện của bộ mới.

### Hợp đồng cho mỗi chiêu

| Nhóm | Dữ liệu cần có |
| --- | --- |
| Nhận diện | `id` cố định lấy từ mục 5–6, tên hiển thị, loại chính/phụ/tuyệt kỹ/nội tại, nguồn vũ khí hay dùng chung, cấp, điều kiện truyện, hàng Excel. Đạo lấy từ dòng vũ khí. |
| Thi triển | Kiểu ngắm, điều kiện đích, MP, hồi cơ bản, mốc phát, khóa động tác, mốc trúng, thời điểm kết thúc hiệu lực và tan hình. Tách mốc bị ngắt khỏi hiệu ứng trang trí. |
| Va chạm | Kiểu vùng, tầm, bán kính, góc, tốc độ, số đích, chính sách chặn, khóa tâm, tổng lực, trọng số từng nhịp, thuộc tính ngũ hành nếu có. Không gán hệ theo màu. |
| Nội tại và trạng thái | Sự kiện kích hoạt, điều kiện, nguồn được phép, tỉ lệ, mức thưởng, thời lượng, giới hạn tầng, hồi nội tại, luật làm mới, điều kiện dọn. |
| Hình và âm | Khóa tư thế, điểm neo tay/mũi/chân, mã hiệu ứng, bảng màu, biểu tượng, lớp trước/sau, âm lấy đà/phát/trúng, độ rung và ưu tiên hiển thị. |

Ví dụ định nghĩa rút gọn cho chiêu khác với `C2`. Giá trị `power` theo hệ số nhân giống trường damage của Đồ Giám. Bộ chuyển đổi sang dữ liệu cũ chỉ đổi đơn vị tại một nơi.

```json
{
  "id": "cung.rain", "weapon": "cung", "name": "Mưa Tên",
  "role": "main2", "source": "Độc quyền!A9:K9", "level": 15,
  "mp": 22, "cool": 14, "target": "ground", "reach": 600,
  "radius": 128, "limit": 6, "release": 0.2, "lock": 0.76,
  "pulses": [0.7, 1.45, 2.2], "weights": [0.30, 0.30, 0.40],
  "power": 2.35, "visual_end": 3.0, "fx": "arrow_rain"
}
```

**Đồ Giám.** Đã bổ sung họ `skill/matrix/<id>/1` vào [skill_catalog.gd](../tools/CanhSac/skill_catalog.gd), phần đọc hiệu chỉnh, CLI và F7 trong công cụ. Ví dụ `skill/matrix/cung.rain/1` và `skill/matrix/S7/1`. Không sửa `skill/main`, `skill/pet` hoặc ghi đè [codex_edits.json](../data/codex_edits.json) hiện có. Thứ tự tra là mặc định → hiệu chỉnh đúng ID → điều kiện lúc chơi. Màn hình kỹ năng và chiến đấu dùng cùng kết quả.

Kiểm tra dữ liệu khi nạp và khi sửa. ID duy nhất, đủ 12 vũ khí và 55 chiêu, mỗi chiêu thuộc đúng một nhóm. Ô gợi ý tham chiếu được, hồi và chi phí không âm, tỉ lệ trong miền hợp lệ, các nhịp tăng dần sau hoặc bằng mốc phát, tổng trọng số bằng 1 cho chiêu chia sát thương, hình không tan trước hit cuối. Định nghĩa hỏng thì khóa đúng chiêu, hiện lý do và giữ lựa chọn cũ. Không tự bù bằng một ID trùng tên.

### Bản lưu và khả năng quay lại

Giữ nguyên khối `loadout` và `weapon_school` v1. Thêm khối tùy chọn `weapon_matrix` có phiên bản riêng trong hồ sơ v7. Ví dụ bên dưới chỉ minh họa cấu trúc của nhân vật đủ điều kiện.

```json
{
  "weapon_matrix": {
    "version": 3,
    "ranks": {"P1": 4, "S3": 2, "S5": 1, "P4": 1},
    "mode": "matrix",
    "selected": "cung",
    "builds": {
      "cung": {
        "exclusive": ["cung.main", "cung.rain"],
        "shared": ["S3", "S5"],
        "passives": ["P1", "P4"]
      }
    },
    "cooldowns": {"cung.rain": 9.5},
    "encounter": {"id": 17, "spent_P10": true}
  }
}
```

- **Chuyển sang v3.** Chỉ lưu bậc của kỹ năng chung đã học. Bản v1 giữ sức mạnh gốc cho chiêu chung trong các bộ đã lưu. Bản v2 giữ bậc đã học và tính bậc 1 cho chiêu chung đã gắn mà chưa có bậc ghi riêng. Mỗi chiêu riêng có bậc ghi trong v2 được hoàn 1 điểm cho mỗi bậc cao hơn bậc 1. Bản v3 không cộng lại các điểm đó.
- **Thiếu khối mới** thì dùng đúng lựa chọn cũ. Có `weapon_school.form` hợp lệ và đang đủ điều kiện thì dùng `school`, còn lại dùng `classic` và giữ nguyên tiến độ cũ. Chỉ mời dùng bộ mới khi người chơi chủ động mở trang. Không ghi đè chỉ vì đọc hồ sơ. Nếu có chỉ dấu phiên bản mới hơn khả năng đọc thì không cho lưu đè.
- **Khôi phục** sau khi có đạo, cảnh giới, trang bị, giới hạn cấp và dữ liệu cũ. Xác thực kiểu, ID, số ô và trùng lặp trong bản tạm. Giữ bản hợp lệ gần nhất nếu thay thất bại. Ô chưa đủ cấp tạm khóa. Không quy đổi theo tên hoặc theo chỉ số mảng. Tự suy ra nội tại độc quyền từ vũ khí.
- **Lưu theo ID**, kể cả S1–S8 khi chuyển vị trí, hồi nội tại như Linh Kiếm Hộ Chủ và lượt P10 đã dùng. Trừ `max(0, now − saved)` đúng một lần khi tải, kẹp từ 0 tới hồi hợp lệ. P10 đã dùng chờ một lần xác nhận kết thúc trận an toàn trong game. Không lưu Node, mục tiêu, tàn ảnh, đạn đang bay, tích đánh, khiên hay hiệu ứng tạm.
- **Áp dụng bộ** qua đường lưu tập trung `save_state`, tệp tạm rồi thay tệp chính. Nếu thất bại, hoàn bộ và chỉ số trước đó, báo chưa lưu. Chống ghi đè dữ liệu lạ. Bản game cũ tạo lại toàn bộ JSON khi lưu nên có thể bỏ mất khối mới nếu hạ phiên bản. Việc chuyển bộ trong game không đòi hạ phiên bản.

## 9. Mỹ thuật

**Ưu tiên hình dáng và vật liệu từ [ảnh/vũ khí](../ảnh/vũ%20khí/), giữ màu nhận diện và nhịp phát chiêu theo Excel.** Khi hai nguồn khác nhau, giữ vật thể thật dễ nhận ở tư thế chờ, dùng linh ảnh để thể hiện biến đổi trong chiêu. Các mô tả là hướng vẽ mới. Ảnh tham khảo không được gắn thẳng vào game. Thư mục có 29 tệp. `skill.png` có 300×150 pixel trong suốt hoàn toàn, dùng `skill 1.png` thay cho phần mẫu hiệu ứng.

| Vũ khí | Dáng cầm và vật liệu | Chuyển động nhận diện và nguồn đối chiếu |
| --- | --- | --- |
| Kiếm | Thân bạc hẹp, sống lam, đốc vàng, chuôi ngọc, tua nhỏ. Giữ tay và mũi của K. | Mây cuộn sát lưỡi, lõi trắng xanh và cạnh ngọc. Nhịp chém cong theo `vfx 2.jpg`, vân mây theo `họa tiết nền.jpg`. Tuyệt kỹ chuyển vàng trên nền chàm. |
| Thương | Cán dài, chóp bạc lá liễu và tua đỏ của T để đọc được khoảng cách. | Râu rồng lam đi trước, vảy uốn chữ S theo đường đâm, không gắn thân rồng cứng vào cán. Tham khảo hướng xoay và tan trong `vfx.jpg`. |
| Cung | [Cung băng](../ảnh/vũ%20khí/5d5d2f1eebe950ae9d7397ad3cbe79f0.jpg) cong ngược, hai cánh như lông chim băng, hai hạt sáng cạnh tay nắm, ống tên cùng chất liệu. | Cánh khép khi kéo, bật lúc nhả. Băng trắng lam cho mũi chính, vàng tím cho Mưa Tên, cam đỏ cho Bão Đạn. Dây và mũi luôn gặp nhau ở tay kéo. |
| Song chủy | Hai lưỡi ngắn đối hướng, một thuận một nghịch, kim loại chàm, rãnh tím và chốt đỏ. | Hai tay đổi thứ tự che thân theo hướng. Khói tím, vết cắt giao nhau và mảnh nứt lấy nhịp từ `khe nứt ko gian.jpg`. |
| Chùy | Đầu khối lớn có đai sắt đậm, cán ngắn, lõi cam trong khe. Trọng tâm ở đầu. | Đầu rơi sau vai khi nhấc, nện trước rồi đất nứt lan theo rễ. Lửa hắt từ trong, bụi ra ngoài. Xem cụm va chạm trong `skill 1.png`. |
| Đao khiên | [Đao](../ảnh/vũ%20khí/đao.jpg) có lưỡi cong bản rộng, hoa văn vàng và cán đỏ dài. Đề xuất rút cán để cầm một tay. [Khiên](../ảnh/vũ%20khí/khiên.jpg) bạc xanh, mép vàng, chóp dưới nhọn, gờ nổi như cánh. | Khi đỡ, khiên chắn trước vai, từng ô lục giác chỉ sáng tại chỗ nhận đòn. Hạt vàng chạy từ mép khiên vào sống đao, sau đó mới chém. |
| Phất trần | Cán gỗ sẫm, khoen ngọc, chùm tơ bạc xòe như giọt nước, chấm sáng tím nhạt. | Gốc đi theo cổ tay, ngọn tơ trễ nhịp, gom thành kén rồi bung theo nét bút. Vân gió từ `họa tiết trang trí.jpg`, sen từ `icon trang trí.jpg`. |
| Phi kiếm | [Phi kiếm](../ảnh/vũ%20khí/phi%20kiếm.jpg) có vòng khuyên vàng lớn ở chuôi, lưỡi trắng, gờ ngọc, hoa văn lá. Rời tay và lơ lửng sau vai. | Khuyên dẫn hướng quay về. Đuôi lụa dài 12 khung, ngọc sáng ở lúc đổi hướng. Kiếm hộ chủ đi trước/sau thân theo nửa quỹ đạo. |
| Quạt | [Quạt](../ảnh/vũ%20khí/296395e22df69dd5165e9bc462fd6f67.jpg) có nan bạc xanh tỏa đều, đầu nan nhọn, tâm như đóa hoa và tua rủ. | Khi xòe, mặt linh quạt chuyển đỏ viền vàng, nan tối còn chóp bạc. Ba lớp lửa theo `vfx.png`. Đuôi phượng chia ba dải, tàn lông bay sau. |
| Bảo ấn | [Ấn](../ảnh/vũ%20khí/ấn.jpg) vuông, đai đồng chạm mây, lõi ngọc lục, núm rồng vàng cuộn. | Giữ rồng trên vật cầm. Hiện bóng kỳ lân theo Excel khi phóng ấn. Đáy triện sáng trước lúc đè, bụi nở sau va chạm. |
| Trận kỳ | [Trận kỳ](../ảnh/vũ%20khí/trận%20kỳ.jpg) có cán vàng mũi giáo, cờ tím đuôi rách, hai dải lụa, đồ hình âm dương trắng đen ở tâm. | Cờ chủ giữ nguyên dáng. Cờ con là tam giác tím, cán tối viền bạc. Hai vành trận xoay ngược chiều theo `bát quái.jpg`. Tách sét từng ô khỏi ánh sáng nền. |
| Chuông | [Chuông nhỏ](../ảnh/vũ%20khí/chuông%20%28bé%29.jpg) có vai như cánh lửa, hoa văn ngọc và núm sen. [Chuông lớn](../ảnh/vũ%20khí/chuông%20%28to%29.jpg) thân đồng, quai thú, đai chữ và miệng lượn. | Hai dáng riêng. Cánh thu vào khi linh chuông hóa lớn. Gợn tại mặt nhận đòn, chữ nổi chạy theo vành sóng, mỗi tiếng có khoảng lặng. |

### Quy chuẩn chung

- **Tỉ lệ.** Excel dùng khung tham chiếu 640×360, nhân vật trên canvas 128×128 cao 80 px. Đặt `H` bằng chiều cao thân tham chiếu từ chân đến đỉnh đầu ở dáng đứng chuẩn, không tính tóc bay, vũ khí hay khoảng trong suốt. Tính một tỉ lệ chiếu theo nhân vật và camera game, giữ ổn định khi cúi hoặc nhảy. Không đổi khung game 1440×810. Ví dụ mũi Đại Băng Tiễn 2H dài bằng hai thân người, không mặc định luôn 160 px màn hình. Tầm đánh tách khỏi kích thước ảnh. Vành thể hiện vùng trúng phải khớp vùng thực.
- **HD‑2D nét mượt.** Theo quyết định ở giai đoạn 2, toàn bộ kỹ năng dùng đường cong khử răng cưa, chuyển sắc, quầng sáng và chuyển động liên tục. Các mô tả pixel và số khung bên dưới chỉ còn là tham chiếu về hình khối và nhịp động tác. Giữ nhân vật và bối cảnh hiện hành. Kiểm tra hai giới tính và tám hướng. Tay dẫn, áo, tóc và tua theo sau. Vũ khí rời tay phải giữ vị trí trước/sau thân khi đổi góc.
- **Nhiều vật thể.** [Khoảng cách khi chiếu lên màn hình](../shock/volley.gd) giữ riêng đường bay và hình từng vật thể. Với Mưa Tên, mỗi đợt chia thành các đường rơi song song, mũi sau cách mũi trước hơn chiều dài phần sáng. Vạn Kiếm Quy Tông tách kiếm rơi và vòng kiếm. [Thương, Song chủy và Chùy](../shock/martial_fx.gd) lần lượt dùng tám bóng thương xòe, sáu phân thân so le và đá theo từng nhánh nứt. Áp dụng cùng nguyên tắc cho các đợt sau, giữ nguyên số lần xét trúng, tránh để quầng sáng che nhau.
- **Hiệu ứng.** `vfx 2.jpg` cho đường cong loe và thu đầu, `vfx.jpg` cho hướng va đập, `vfx.png` cho hình lửa và tàn xoáy, `vfx 1.jpg` cho tương phản lõi và quầng, `skill 1.png` cho nhịp tụ, phóng và nổ. Dùng sprite, dải cong có bề rộng thay đổi, mảnh rời và hạt có quỹ đạo. Không dùng đoạn thẳng đơn làm hiệu ứng. Vụ nổ thường 6–8 khung, tuyệt kỹ 8–12. Vệt đất và trận đồ cần kiểm tra chiều sâu, ưu tiên dấu boss. Khi quá tải, giảm hạt và ánh sáng trước, giữ nguyên nhịp tính trúng.
- **Màn hình.** Biểu tượng chiêu tham chiếu 32×32, một hình chính trên nền tối. Tách khỏi huy hiệu vũ khí 48×48 hiện có. Dùng mây lam mảnh và góc vàng từ nhóm `trang trí cho khung, viền`. Ảnh nền phong cảnh chỉ gợi màu cho bảng xem chiêu. Dấu ★, ●, – đi kèm chữ khi rê chuột. Không dựa riêng vào màu.
- **Máy quay và âm.** Giới hạn một hiệu ứng zoom hoặc tối màn liên tục, ưu tiên camera boss. Thoát sớm phải trả góc, độ sáng và zoom. Chỉ khựng do va chạm khi xác nhận trúng. Không cộng dồn rung và chớp từng hạt. Tách âm vung, âm chạm và âm kết. Âm va chạm cùng nhóm áp khoảng cách phát tối thiểu theo `school_combat` hiện hành, ưu tiên nhịp cuối. Giữ thanh Hiệu ứng và toàn bộ nhạc nền.

## 10. Nghiệm thu

Bảng chia tiêu chí theo từng đợt. Giai đoạn 2 kiểm tra khung, dữ liệu, giao diện và minh họa. Giai đoạn 3 kiểm tra chiến đấu của Kiếm, Cung và bảy chiêu chung.

| Đợt | Nội dung | Điều kiện để chuyển tiếp |
| --- | --- | --- |
| 2 · Khung chung | Định nghĩa 55 ID, bộ chọn, chuyển chế độ, hồi theo ID, hợp đồng trúng, bảng K/HUD, đường lưu và Đồ Giám | 12 bộ hợp lệ, 96 ô tương hợp khớp mục 4. Từ chối sai đạo, sai ô, ID trùng. Chiêu chưa làm phải hiện trạng thái rõ, chưa cho phát. Chuyển về cả hai hệ cũ được. |
| 3 · Kiếm và Cung | Hoàn thiện J, 7 chiêu độc quyền của hai vũ khí và 7 chiêu chung gợi ý S1/S3/S5/S7/P1/P4/P8 trước. Thử cả ba cặp Cung. | Xác nhận hit, hồi, chi phí, tư thế và âm đúng từng nhịp. Chạy đối chứng Mưa Tên cũ trên cả Nỏ và Cung. |
| 4 · Mở rộng | Thương, Song chủy, Chùy cho xuyên và di chuyển. Đao khiên, Chuông cho phòng thủ. Phất trần, Phi kiếm cho kéo và truy đích. Quạt, Bảo ấn, Trận kỳ cho trạng thái và trận địa. Hoàn thiện phần chung còn lại, gồm S8 và P10. | Từng vũ khí có J, hai chủ động, một nội tại và hai cặp chung gợi ý dùng được. Tổng đủ 37 + 18, kiểm tra riêng ba lựa chọn của Cung. |
| 5 · Hiệu chỉnh | Đối chiếu cùng cấp, cảnh giới, vũ khí nền, chỉ số và hạt giống ngẫu nhiên. So sánh 30 giây đầu và 90 giây duy trì khi đánh một địch, năm địch và boss. | Đo sát thương thực, thời gian hạ, MP, thời gian khống chế, số lần trúng, bảo vệ và FPS khi HUD bật. Tách tác động của bộ cũ và nội tại. Chốt con số sau khi chơi thử. |

### Bốn đợt của giai đoạn 4

| Đợt | Vũ khí | Chiêu chung bổ sung | Tổng sau đợt |
| --- | --- | --- | --- |
| 1 · Đã triển khai | Thương, Song chủy, Chùy | S4, P2, P3, P9 | 27/55 |
| 2 · Đã triển khai | Đao khiên, Chuông | S2, S6, P10 | 36/55 |
| 3 · Đã triển khai | Phất trần, Phi kiếm | S8, P7 | 44/55 |
| 4 · Đã triển khai | Quạt, Bảo ấn, Trận kỳ | P5, P6 | 55/55 |

Đợt 1 dùng Kim cho Thương, Song chủy và Thổ cho Chùy. J của Thương giữ nhịp T, nhát ba quét ngang. Hệ số ba đòn J thử nghiệm lần lượt là 78/78/132% cho Song chủy và 132/132/210% cho Chùy. Ảnh Sát lấy lưng theo hướng chạy của địch, khi đứng yên coi địch đang đối mặt người đánh. Nếu thiếu điểm đáp thì hủy trước khi trả phí. Thiên Trụy chỉ nâng hình nhân vật, vẫn nhận sát thương và phải đáp trên đất hợp lệ.

Đợt 2 thử hệ Kim cho hai tuyệt kỹ. J của Đao khiên dùng 89/104/162% Công. J của Chuông dùng 84/94/142% lực hỗn hợp Tu Thần. Hộ Chủ giảm thêm 20% khi dưới 30% HP, giữ trần giảm thương của trang bị. [Phòng thủ](../hero/matrix_defense.gd) xử lý đỡ, khiên, đẩy lùi và cứu mạng. Khi bị ngắt, các vành âm đã phát tiếp tục lan. Hồi Xuân kiểm tra HP cả khi bắt đầu và khi phát. Bất Khuất giữ 1 HP, hồi thế 0,8 giây và đẩy quái gần sau khi đứng dậy. Lượt đã dùng nằm trong bản lưu. Chỉ hồi sau 5 giây an toàn trong game, ngoài trận cốt truyện và bí cảnh.

Đợt 3 dùng lực hỗn hợp Tu Thần. J Phất trần thử 88/98/148%, J Phi kiếm thử 92/98/154%. Các số thử có thể điều chỉnh theo kết quả chơi. Bộ đã lưu giữ nguyên. Muốn dùng Linh Thú, gắn S8 vào ô chung, chọn lệnh Z hoặc X trong bảng rồi áp dụng. Phí và hồi của thú vẫn tính theo dạng hiện tại. Khi hủy trước mốc 0,60 cả hai đồng hồ đều giữ nguyên.

Đợt 4 dùng lực hỗn hợp cho J Quạt 88/98/143%, Bảo ấn 110/115/168% và Trận kỳ 91/99/148%. Uy Áp giảm 20% tốc đánh của quái thường trong bán kính 114, giữ nguyên thời gian báo đòn. Đứng trong trận hưởng 15% sát thương, HUD hiển thị mức cộng đang dùng. Sát thương cháy mỗi giây lấy 15% lực, làm mới thời hạn 3 giây và giữ nguồn mạnh hơn.

[VFX đợt 3](../shock/immortal_fx.gd) dùng dải mực đổi bề rộng theo nét quét và [hình vector dùng lại](../shock/spirit_ink.gd) cho tơ, sen, lá tre và khuyên kiếm. Bốn kiếm truy đích chỉ thay mục tiêu đã chết. Tám kiếm trận được đặt trước khi tính khoảng cách hiển thị với kiếm truy đích và kiếm hộ thân. Mức chi tiết thấp giảm số dải phụ và hạt, giữ nguyên số kiếm và nhịp trúng.

[Hiệu ứng đợt 2](../shock/resonance_fx.gd) dùng [nét sáng và vật liệu chuyển sắc](../shock/spirit_ink.gd). Vũ khí cầm tay có hình riêng. Khi thi triển, ưu tiên đường cong biến thiên độ dày, quầng trong suốt, nguồn sáng di động và hạt có quỹ đạo. Khiên phản ứng tại mặt đón đòn. Vành âm tính theo mặt đất, các chữ, lá và mảnh sáng giữ khoảng cách sau phép chiếu. Mức chi tiết cao dùng lại hiệu ứng khúc xạ của game. Mức thấp giảm nét phụ, tắt khúc xạ và giữ đủ nhịp trúng.

### Ca thử bắt buộc

1. **Dữ liệu và hồ sơ.** Tạo hồ sơ rỗng, v7 thiếu cây, v7 có cây v1 đủ năm ô đã học và hai kiểu nhánh, có và không có khối mới. Thử sai kiểu, phiên bản lạ, trùng ID, lưu lỗi, thoát vào lại và hai nhân vật. Đóng mở K chỉ xem không tiêu xu. Ở mức giảm hồi 0%, Mưa Tên mới hồi 14 giây, còn 9,5 giây sau 4,5 giây ngoại tuyến kể từ lúc phát. Không thay đổi bộ trang bị, nhiệm vụ hay phép đã luyện.
2. **Mốc mở.** Thử ngay trước và đúng mốc 3, 5, 15, 20, 25, 30, 35, cả trường hợp vượt trần cảnh giới, chưa chọn đạo và chưa đạt mốc truyện. Chuyển bộ khi có chiêu đang bay, còn hồi, mất vũ khí, hóa thân, hồi sinh và chuyển vùng.
3. **Bấm và ngắt.** Một lần bấm chỉ ra một chiêu qua bàn phím hoặc chuột. Thử thiếu 1 MP, nhấn đôi, hủy trước phát, mất mục tiêu sau phát, chuột trên HUD, chuyển tab và mở bảng khi đang kéo CQ cũ. Thử phím mở K/L đã đổi, trang hướng dẫn ở stage 7 và Q được tính nhiệm vụ đúng một lần.
4. **Đếm trúng.** Tam Trảm qua ba địch nhận tối đa 9 lần trúng và 3 tầng. Mưa Tên đứng đủ ba đợt có 3 hit, ra sau đợt đầu có 1 hit. P8 đi kèm P5 không sinh chuỗi vô hạn. Bốn kiếm chỉ có một địch thì một kiếm trúng. Chín ô không đánh trùng trên biên. Lặp ở 30/60/90 FPS và một bước thời gian vượt hai nhịp.
5. **Phòng thủ.** Thử đỡ trước/sau, S2 thay Chuông, vỡ vì sát thương so với hết hạn, đòn bị né, thú chia sát thương, hai nguồn chí tử liền nhau, P10 sau tải lại và khi hết trận. Huyết Xích và kết liễu bắt buộc không bị phá. S8 thất bại không mất MP và không phát lại Z/X.
6. **Boss và địa hình.** So sánh ngay trong/ngoài viền tại hai góc camera. Thử S7 trước và sau vỡ giáp, đòn đầu phá giáp không ×3. Kiểm tra về gốc, hủy đòn và hồi phục với boss nhỏ và hai boss có lãnh địa lớn. Đạn bị chắn và lao qua vách phải dừng đúng chỗ.
7. **Trình bày.** HUD bật ở 1280×720, 1440×810 và 1920×1080. Kiểm tra vị trí biểu tượng, biên bấm, chữ dài, số hồi, che khuất, tám hướng, nam/nữ, trúng/hụt và tắt âm. Xem vài khung lấy đà, tiếp xúc và tan. Dấu nguy hiểm boss vẫn đọc được lúc tuyệt kỹ.
8. **Hồi quy.** Giữ kiểm thử [check_school.gd](../hero/check_school.gd) cho cây 11/45 và [check_weapon_arts.gd](../hero/check_weapon_arts.gd) cho đường cũ. Thêm kiểm thử riêng cho ma trận, dùng dữ liệu thử tách biệt. Khi triển khai chạy `game-data.cmd validate` và đọc lại từng mục sửa. Chọn thêm `check_boss_retreat.gd`, `check_boss_marks.gd`, `check_incarnation.gd`, `check_story.gd`, `check_pixel_ui.gd`, `check_slash.gd` khi chạm hệ tương ứng. Không sử dụng hồ sơ người chơi làm dữ liệu ghi thử.

## 11. Chi tiết hiệu ứng

Đối chiếu theo số hàng Excel. Các mốc thời gian tính bằng giây từ đầu động tác, trừ hiệu ứng kích hoạt theo lần trúng hoặc trạng thái. H là chiều cao tham chiếu ở mục 9. Hình ảnh và âm thanh bên dưới là chỉ dẫn sản xuất. Quy tắc gây sát thương nằm ở các mục 5–7.

### Kiếm · Độc quyền

**2 · Lưu Vân Tam Trảm** (`kiem.main`)

- Ba vệt kiếm hình trăng non, lõi trắng, mép xanh ngọc, mỗi vệt to hơn vệt trước. Mây pixel cuộn sau lưỡi kiếm. Trắng xanh #E8ECFF, #6FE3E1. Mỗi vệt 1H → 1,8H.
- 0–0,15 thủ thế. 0,15 chém ngang. 0,35 chém chéo. 0,6 hất lên, khựng 0,08. 0,9 mây tan. Cánh hoa và mảnh sáng theo lưỡi. Đèn xanh lóe mỗi nhát. Rung nhẹ ở nhát 3. Âm thanh — Vút vút, nhát ba keng vang.

**3 · Vạn Kiếm Quy Tông** (`kiem.ult`)

- Vòng kiếm vàng đường kính gấp 3 người, khắc phù văn. Hàng trăm kiếm quang mảnh, chuôi có tua sáng. Một đại kiếm ở giữa. Vàng #FFC46B, nền chàm. Vòng 3H. Kiếm quang 0,6H. Đại kiếm 3H.
- 0–1,0 tối màn, mở vòng kiếm. 1,0–2,5 mưa kiếm. 2,5 đại kiếm giáng, khựng 0,15. 3,2 kiếm vỡ thành sáng. Nền tối 50%. Bụi vàng bay lên. Zoom ra 10%. Chớp trắng và rung mạnh cuối. Âm thanh — Kiếm ngân dâng dần rồi nổ rền.

**4 · Kiếm Tâm** (`kiem.passive`)

- Ấn hình thanh kiếm nhỏ trên đầu, 5 chấm sáng quanh ấn hiện số tầng. Xanh ngọc #6FE3E1. Ấn 0,25H.
- Đủ 5 đòn – ấn sáng 0,2, phóng kiếm khí 0,3. 5 chấm sáng dần. 1 tia chớp nhỏ. Âm thanh — Tiếng ting trong.

### Thương · Độc quyền

**5 · Du Long Đột** (`thuong.main`)

- Đầu thương hóa đầu rồng lam có sừng, râu dài. Thân rồng vảy trắng viền uốn hình chữ S. Lam #4DA3FF, trắng. Đầu rồng 0,8H. Thân dài 4H.
- 0–0,3 kéo thương, khí lam tụ. 0,3 lao. 0,3–0,6 rồng xuyên hàng. 0,9 rồng tan thành vảy. Vệt tốc độ, bụi chân. Đèn lam đi theo đầu rồng. Camera trễ nhẹ. Âm thanh — Gió rít, rồng gầm ngắn.

**6 · Bách Long Phá Quân** (`thuong.ult`)

- Tám bóng thương xòe như nan quạt, sau đó một đại long vảy lam, mắt vàng, dài hết màn hình. Lam đậm, viền vàng. Bóng thương 1,4H. Đại long dài 8H.
- 0–0,6 xoay thương. 0,6–2,0 tám nhát đâm. 2,2 đại long quét, khựng 0,12. 3,0 tan. Tia lửa mỗi nhát. Chớp lam. Rung tăng dần. Âm thanh — Dồn dập như trống trận, kết bằng tiếng gầm.

**7 · Long Tức** (`thuong.passive`)

- Vảy rồng bán trong suốt xoắn quanh cán, sáng dần khi xuyên nhiều địch. Lam nhạt. Vảy quanh cán 0,3H.
- Cộng dồn mỗi địch bị xuyên, mất sau 3 giây. Vảy lấp lánh, sáng theo tầng. Âm thanh — Rung trầm khẽ.

### Cung · Độc quyền

**8 · Đại Băng Tiễn** (`cung.main`)

- Mũi tên dài gấp đôi người, đầu kim cương băng, 3 cánh tinh thể ở đuôi. Khối băng lục lăng bọc địch. #E8ECFF, #6FE3E1, #6C7BB5. Tên 2H. Khối băng 1,3 lần địch.
- 0–0,4 hạt băng hút về cung. 0,4 bắn, giật lùi. Bay 0,3. Trúng khựng 0,08. 2,0 băng vỡ. Sương kéo sau, tinh thể rơi. Đèn xanh theo tên. Rung nhẹ, chớp trắng 0,05. Âm thanh — Lạo xạo tụ, bụp bắn, rắc vỡ băng.

**9 · Mưa Tên** (`cung.rain`)

- Một tên tín hiệu vàng. Vòng tròn phù văn dưới đất. Hàng chục tên sáng đuôi ngắn cắm nghiêng 70°. Vàng nhạt, bóng tím. Vòng 3H. Mỗi tên 0,6H.
- 0–0,2 bắn lên trời. 0,2–0,7 vòng báo co lại. 0,7–2,2 tên rơi 3 đợt. 3,0 tên mờ dần. Bụi bật mỗi mũi. Vệt sáng dọc. Trời hơi tối. Âm thanh — Vút lên, im nửa giây, rào rào.

**10 · Bão Đạn** (`cung.ult`)

- Bom linh lực tròn như đèn lồng, vỏ tối, khe nứt đỏ rực, ngòi tóe lửa. Nấm khói pixel. Cam #FFC46B, đỏ #FF4D5E. Bom 0,4H. Nổ 1,5H.
- 0–0,5 giương cung lên trời. 0,5–1,0 bom rít xuống. 1,0–2,2 nổ lệch 0,15. 3,0 khói tan. Mảnh lửa văng parabol. Chớp cam mỗi quả. Rung mạnh dần, quả cuối khựng 0,1. Âm thanh — Rít rơi, chuỗi nổ trầm.

**11 · Ưng Nhãn** (`cung.passive`)

- Vòng ngắm mảnh 4 góc, con ngươi chim ưng vàng hiện thoáng qua. Vàng. Vòng ngắm 0,5H.
- Hiện khi khóa mục tiêu xa, tồn tại 0,4. Vòng ngắm thu từ to đến nhỏ. Âm thanh — Tiếng tách khi khóa mục tiêu.

### Song chủy · Độc quyền

**12 · Ảnh Sát** (`song_chuy.main`)

- Khói đen chàm hình người tan ra, 2 tàn ảnh tím, hai vệt cắt đỏ tím giao chữ X. Tím #C79BFF, đen chàm. Vệt chữ X 1,2H.
- 0–0,1 tan khói. 0,15 hiện sau lưng. 0,2 chém X, khựng 0,06. 0,5 khói tụ lại. Lá khói tím. Chớp đỏ khi chí mạng. Không rung màn. Âm thanh — Phụt khói, xoẹt kép.

**13 · Thiên Ảnh Loạn Vũ** (`song_chuy.ult`)

- Sáu phân thân bóng tối mắt đỏ, dao phát sáng tím. Vết cắt trắng chằng chịt như kính nứt. Tím, đỏ #FF4D5E. Phân thân 1H.
- 0–0,4 tối màn. 0,4–1,8 phân thân lướt chéo. 1,8 lặng 0,3. 2,1 mọi vết cắt nổ cùng lúc. Nền xám tím. Mảnh kính vỡ. Rung mạnh ở 2,1. Âm thanh — Xoẹt dồn, lặng, rồi vỡ.

**14 · Huyết Ấn** (`song_chuy.passive`)

- Ấn giọt máu pixel trên đầu địch, vệt đỏ thẫm trên thân. Đỏ thẫm. Ấn máu 0,2H.
- 3 giây, nhỏ giọt mỗi 0,5. Giọt đỏ rơi, không phát sáng. Âm thanh — Tiếng nhỏ giọt khẽ.

### Chùy · Độc quyền

**15 · Liệt Địa Chùy** (`chuy.main`)

- Đầu chùy phình gấp 2, khe phù văn cam. Đất nứt hình rễ cây, mảng đá dựng lên. Nâu, cam lửa. Đầu chùy 0,8H. Vết nứt 3H.
- 0–0,4 nhấc chùy, lùi người. 0,4 đập, khựng 0,1. 0,5–0,8 vết nứt lan. 2,0 sao choáng hết. Đá và bụi văng. Đèn cam trong khe nứt. Rung mạnh ngắn. Âm thanh — Ầm trầm, đá lăn.

**16 · Thiên Trụy** (`chuy.ult`)

- Đại chùy linh lực to bằng 1/3 màn, đai sắt, lõi dung nham. Hố lõm và vành đá. Vàng cam, bụi nâu. Đại chùy 2,5H. Sóng 5H.
- 0–0,4 nhảy khỏi màn. 0,4–1,0 bóng lớn dần. 1,0 giáng, khựng 0,2. 1,2 sóng tròn. 3,0 bụi lắng. Chớp trắng. Đá văng cao. Zoom vào 10% rồi trả. Rung rất mạnh. Âm thanh — Gió hú, nổ cực trầm.

**17 · Trọng Lực** (`chuy.passive`)

- Vòng nén cam dẹt dưới chân, 3 mũi tên chỉ xuống. Cam. Vòng 1H.
- Hiện suốt thời gian địch choáng. Vòng co giãn theo nhịp 0,5. Âm thanh — Tiếng thụp.

### Đao khiên · Độc quyền

**18 · Bất Động Thuẫn** (`dao_khien.main`)

- Tường khiên lục giác vàng ghép tổ ong, giữa có ấn đầu thú. Vàng kim, trắng. Tường cao 1,6H.
- 0–0,2 cắm khiên. 0,2 tường bung từ giữa ra. Giữ 3. 3,2 ô lục giác tắt dần. Ô bị đánh lóe trắng, tia lửa. Đèn vàng ấm. Rung rất nhẹ. Âm thanh — Keng dày, ngân.

**19 · Kim Cương Trảm** (`dao_khien.ult`)

- Đao kéo dài thành lưỡi quang vàng gấp 3, sống đao có hoa văn mây. Vàng #FFC93C. Lưỡi quang dài 3H.
- 0–0,6 khiên truyền sáng sang đao. 0,6 chém, khựng 0,12. 1,0 vệt vàng tan. Hạt vàng chảy vào đao. Chớp vàng. Rung theo lượng sát thương trả. Âm thanh — Tụ rền, chém vang.

**20 · Hộ Chủ** (`dao_khien.passive`)

- Viền giáp vàng quanh người, khiên nhỏ mờ xoay chậm. Vàng. Khiên mờ 0,4H.
- Bật khi máu dưới 30%, tắt khi hồi lên. Viền nhấp nháy 1 lần mỗi giây. Âm thanh — Nhịp tim trầm.

### Phất trần · Độc quyền

**21 · Vạn Ti Triền** (`phat_tran.main`)

- Hàng trăm sợi tơ bạc dày mảnh khác nhau, đầu sợi có đốm tím. Kén tơ quấn địch. Bạc #E8ECFF, tím nhạt. Tơ dài 3H. Kén 1,2 lần địch.
- 0–0,3 vung phất. 0,3–0,6 tơ phóng. 0,6 siết kén. 2,5 tơ đứt bay. Sợi tơ lấp lánh. Đốm tím ở đầu sợi. Không rung. Âm thanh — Sột soạt lụa, dây căng.

**22 · Thanh Phong Tảo Trần** (`phat_tran.ult`)

- Sóng gió trắng dạng nét bút thủy mặc, cuốn lá tre xanh và bụi. Trắng, xanh lá nhạt. Sóng cao 3H, quét hết màn.
- 0–0,5 xoay người lấy đà. 0,5 quét. 0,5–1,2 sóng đi hết màn. 1,8 lá rơi. Lá tre, bụi. Vệt trắng ngang. Camera đẩy nhẹ theo hướng quét. Âm thanh — Gió lớn, chuông gió.

**23 · Thanh Tịnh** (`phat_tran.passive`)

- Đóa sen 8 cánh hồng nhạt dưới chân. Hồng nhạt, trắng. Sen rộng 1H.
- Mỗi 12 giây, nở 0,6 rồi khép. Cánh sen bay lên, ánh hồng mềm. Âm thanh — Một tiếng khánh.

### Phi kiếm · Độc quyền

**24 · Ngự Kiếm Truy Hồn** (`phi_kiem.main`)

- Bốn tiểu kiếm ngọc trong suốt, chuôi quấn tua. Đuôi sáng dài cong như dải lụa. Xanh ngọc #6FE3E1. Tiểu kiếm 0,7H. Đuôi 1,5H.
- 0–0,3 kiếm rời lưng xòe quạt. 0,3–1,5 lần lượt truy 4 địch. 1,8 quay về. Đuôi sáng 12 frame. Lóe ở điểm đổi hướng. Chém trúng nảy tia. Âm thanh — Vo ve, vút.

**25 · Thiên Kiếm Trận** (`phi_kiem.ult`)

- Tám kiếm cổ cắm vòng bát quái, tia sáng nối thành trận, xoáy kiếm hình nón ở tâm. Ngọc, vàng. Kiếm 1,2H. Trận 4H.
- 0–0,8 tám kiếm cắm lần lượt. 0,8 nối tia. 1,0–2,8 xoáy chém. 3,0 kiếm rút lên trời. Bụi ngọc xoáy lên. Đèn tâm trận. Rung nhẹ liên tục, chớp cuối. Âm thanh — Cắm cộp cộp, rít xoáy.

**26 · Linh Kiếm Hộ Chủ** (`phi_kiem.passive`)

- Một tiểu kiếm quay quỹ đạo elip, lúc trước lúc sau nhân vật. Ngọc. Tiểu kiếm 0,5H.
- Quay liên tục. Khi đỡ – chắn trước 0,2 rồi hồi sau 10. Vệt sáng ngắn. Tia lửa khi đỡ. Âm thanh — Keng nhỏ.

### Quạt · Độc quyền

**27 · Liệt Hỏa Phiến** (`quat.main`)

- Quạt xòe gấp 3, nan đen, mặt quạt đỏ viền vàng. Sóng lửa 3 lớp – lõi trắng vàng, giữa cam, ngoài đỏ. #FFC46B, #FF4D5E. Quạt 1,5H. Nón lửa dài 3H.
- 0–0,35 xoay người xòe quạt. 0,35 phẩy. 0,35–1,0 lửa lan. 2,0 tàn than. Tàn lửa bay lên. Đèn cam nhấp nháy. Méo nhiệt. Rung nhẹ. Âm thanh — Xòe quạt phạch, lửa phừng.

**28 · Phượng Hoàng Vũ** (`quat.ult`)

- Phượng hoàng sải cánh rộng nửa màn, đuôi 3 dải dài, lông lửa rơi. Vệt đất cháy. Đỏ cam, lõi vàng. Sải cánh 4H.
- 0–0,8 múa 2 vòng, lửa tụ thành trứng. 0,8 phượng nở. 1,0–2,5 bay ngang. 4,0 đất hết cháy. Lông lửa rơi. Cả màn ấm cam. Camera dõi theo. Rung vừa khi lướt qua địch. Âm thanh — Phượng kêu, lửa rền.

**29 · Phong Hỏa** (`quat.passive`)

- Đốm lửa hình giọt nhảy theo đường cong giữa các địch. Cam. Đốm lửa 0,2H.
- Lan 0,3 sau khi địch bén lửa. Tia lửa nhảy, lóe nhỏ. Âm thanh — Lách tách.

### Bảo ấn · Độc quyền

**30 · Phiên Thiên Ấn** (`bao_an.main`)

- Ấn ngọc khối vuông, núm hình kỳ lân, đáy khắc chữ triện phát vàng. Ngọc lục #62D26F, vàng. Ấn 0,3H → 2H.
- 0–0,3 tung ấn. 0,3–0,9 xoay và phóng to. 0,9 đè, khựng 0,12. 1,6 ấn thu nhỏ về tay. Bóng đất đậm dần. Chữ triện cháy sáng trên đất. Bụi vòng tròn. Rung mạnh. Âm thanh — Ù tăng dần, cạch nặng.

**31 · Trấn Sơn Hà** (`bao_an.ult`)

- Ảo ảnh ngọn núi xanh rêu viền vàng, chân núi quấn xích phù văn, mây quanh đỉnh. Vàng, xanh rêu. Núi cao 3,5H.
- 0–1,0 mây vàng mở. 1,0–1,8 núi hạ chậm. 1,8 chạm đất, khựng 0,2. 4,0 núi tan. Đá rơi. Vòng chữ lan 2 đợt. Màn ám vàng. Rung dài giảm dần. Âm thanh — Trống lớn, chuông trầm.

**32 · Uy Áp** (`bao_an.passive`)

- Bóng ấn mờ sau lưng, vòng khí vàng nhạt. Vàng nhạt. Vòng khí 1,5H.
- Luôn bật. Vòng khí thở chậm mỗi 1,5. Âm thanh — Ù rất khẽ.

### Trận kỳ · Độc quyền

**33 · Khốn Tiên Trận** (`tran_ky.main`)

- Bốn cờ tam giác tím viền bạc, cán đen. Trận đồ tròn hai lớp xoay ngược chiều. Xích quang. Tím #B56CFF. Cờ 0,8H. Trận 3H.
- 0–0,4 phóng 4 cờ. 0,4–0,8 vẽ trận. 0,8 xích trồi. 3,8 cờ rút. Phù văn bay lên. Đèn tím dưới đất. Rung nhẹ khi cắm cờ. Âm thanh — Phập cắm cờ, xích rung.

**34 · Cửu Cung Lôi Trận** (`tran_ky.ult`)

- Chín cờ, lưới 3×3 phù văn, mây đen xoáy, sét phân nhánh trắng lõi tím. Tím, vàng điện. Lưới rộng 5H. Sét cao hết màn.
- 0–0,8 cắm cờ, mây tụ. 0,8–2,6 sét đánh từng ô mỗi 0,2. 2,8 đánh cả 9 ô. 3,5 mây tan. Trời tối 40%. Chớp trắng tím. Vết cháy xém. Rung mạnh đòn cuối. Âm thanh — Sấm rền, nổ đanh.

**35 · Trận Nhãn** (`tran_ky.passive`)

- Phù văn lục giác xoay dưới chân. Tím nhạt. Phù văn 1,2H.
- Bật khi đứng trong trận. Phù văn sáng, hạt tím bay lên. Âm thanh — Ngân nền.

### Chuông · Độc quyền

**36 · Đông Hoàng Chung** (`chuong.main`)

- Chuông đồng cao gấp 2 người, bán trong suốt, hoa văn rồng và mây, quai hình thú. Vàng đồng #FFC46B. Chuông 2H.
- 0–0,3 chuông nhỏ bay lên. 0,3 phóng to, úp xuống. Giữ 4. Vỡ hoặc mờ dần. Gợn sóng ở chỗ bị đánh. Ánh đồng ấm. Bụi vòng khi chạm đất. Âm thanh — Boong sâu.

**37 · Phạn Âm Chấn** (`chuong.ult`)

- Đại chuông vàng trên không, chùy gỗ ảo ảnh đánh. Chữ cổ vàng bay theo vòng sóng. Vàng, trắng. Đại chuông 2,5H. Sóng hết màn.
- 0–0,8 chuông hiện. 0,8, 1,4, 2,0 ba tiếng, mỗi tiếng một vòng sóng. 2,8 tan. Vòng sóng méo nền. Chữ vàng. Rung tăng theo từng tiếng. Âm thanh — 3 tiếng chuông to dần.

**38 · Dư Âm** (`chuong.passive`)

- Mảnh chuông vàng hình tam giác quay quanh rồi văng ra. Vàng. Mảnh 0,2H.
- Khi khiên vỡ – văng 0,4. Mảnh vàng, chớp ngắn. Âm thanh — Ngân kéo dài.

### Chủ động chung · Dùng chung

**2 · Lướt Ảnh** (`S1`)

- 3 tàn ảnh trong dần (70%, 45%, 20%), 2 cụm bụi ở chân. Trắng tím. Tàn ảnh 1H.
- 0–0,1 nhòe người. 0,1 lướt. 0,3 tàn ảnh tan. Không rung. Âm thanh — Vụt.

**3 · Cương Khí** (`S2`)

- Cầu trong suốt ghép ô lục giác, viền sáng 1 px. #6FE3E1. Cầu 1,4H.
- 0–0,2 màng khép từ dưới lên. Bị đánh thì gợn sóng. Vỡ thành mảnh kính 0,4. Âm thanh — Vù, rạn kính khi vỡ.

**4 · Tụ Linh** (`S3`)

- Hai dải sáng xoắn từ chân lên, mắt lóe, viền vàng quanh người. #FFC46B. Dải sáng cao 1,3H.
- 0–0,5 hạt tụ. 0,5 bùng nhẹ. Viền giữ 6 giây rồi nhạt. Âm thanh — Âm dâng cao.

**5 · Chấn Địa** (`S4`)

- Vòng đất nứt tròn, 8 tảng đá nhỏ dựng lên. Nâu vàng. Vòng 3H.
- 0–0,25 dậm chân. 0,25 sóng lan, khựng 0,06. Rung vừa. Âm thanh — Thụp trầm.

**6 · Phược Linh** (`S5`)

- 3 sợi xích phù văn tím trồi từ đất, móc khóa hình trăng. #C79BFF. Xích cao 0,8H.
- 0–0,3 xích trồi. 0,3 siết, tia tím. 2,3 đứt thành mảnh. Âm thanh — Xích leng keng.

**7 · Hồi Xuân** (`S6`)

- Lá non, đom đóm lục, vòng sáng mềm dưới chân. #62D26F. Vòng 1,5H.
- 0–1,0 vòng mở, lá bay xoắn lên. Số máu xanh nổi trên đầu. Âm thanh — Chuông gió.

**8 · Phá Giáp** (`S7`)

- Ấn đỏ hình khiên nứt đôi trên đầu địch. #FF4D5E. Ấn 0,35H.
- 0–0,2 ấn giáng. 0,2 nứt, lóe đỏ. Lơ lửng 5 giây. Âm thanh — Rắc.

**9 · Linh Thú** (`S8`)

- Vòng triệu hồi hai lớp dưới linh thú, hào quang theo màu hệ. Theo hệ linh thú. Vòng gấp 2 lần linh thú.
- 0–0,6 vòng mở. 0,6 linh thú phóng to 1,2 lần, gầm. Tung chiêu. Âm thanh — Tiếng kêu linh thú, chuông.

### Bị động chung · Dùng chung

**10 · Tâm Nhãn** (`P1`)

- Con mắt nhỏ vàng lóe trên đầu. Vàng. Mắt 0,2H.
- Lóe 0,2 mỗi lần chí mạng, số sát thương to màu vàng. Âm thanh — Ting.

**11 · Thiết Cốt** (`P2`)

- Lớp giáp đá xám mờ quanh vai. Xám bạc. Giáp ôm vai 1H.
- Hiện 0,5 đầu trận, sau đó ẩn. Không có âm riêng.

**12 · Hút Linh** (`P3`)

- Đốm lục hình giọt, đuôi ngắn. #62D26F. Đốm 0,1H.
- Bay từ địch về người 0,3, chớp lục nhẹ. Âm thanh — Vút nhẹ.

**13 · Phá Băng** (`P4`)

- Mảnh băng tam giác văng tỏa. #6FE3E1. Mảnh 0,2H.
- Nổ 0,25, chớp xanh lạnh. Âm thanh — Rắc giòn.

**14 · Lôi Ấn** (`P5`)

- Tia sét gấp khúc 2 px, lõi trắng. Vàng điện. Tia dài 1–2H.
- Nhảy 3 địch, mỗi bước 0,08. Âm thanh — Xẹt.

**15 · Thiêu Đốt** (`P6`)

- Lưỡi lửa nhỏ 4 frame bám thân. Cam. Lửa 0,3H.
- Cháy 3 giây, tàn lửa bay lên. Âm thanh — Xèo.

**16 · Tụ Khí** (`P7`)

- Vòng xoáy tím 3 cánh trên đầu. #C79BFF. Xoáy 0,25H.
- Xoáy 0,4 khi chiêu hồi xong. Không có âm riêng.

**17 · Liên Kích** (`P8`)

- Bóng mờ vũ khí lệch 8 px. Trắng. Bóng bằng vũ khí.
- Đòn phụ trễ 0,1, mờ 60%. Âm thanh — Vút kép.

**18 · Phá Địch** (`P9`)

- Mũi nhọn đỏ chỉ xuống đầu boss. Đỏ. Mũi nhọn 0,3H.
- Hiện khi gặp boss, nhấp nháy 2 lần. Không có âm riêng.

**19 · Bất Khuất** (`P10`)

- Cột sáng vàng, vết nứt giáp vỡ rồi liền lại. Vàng kim. Cột sáng rộng 1H, cao hết màn.
- 0–0,3 gục, màn xám. 0,3 cột sáng. 0,8 đứng dậy, sóng đẩy lùi. Âm thanh — Tim đập, bùng nổ.
