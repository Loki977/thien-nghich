# Hạng mục nâng cấp Thiên Nghịch

[Prompt và quyết định](../docs/superpowers/specs/2026-12-29-tien-trinh-va-trang-bi-design.md)

1. [x] Chốt quy tắc đồ cũ. Thử lưu, tải, mặc, cường hóa, chuyển kho, bán và mua lại cùng một món. Kiểm tra đồ ngoại lệ.
2. [x] Trang bị mới. Kiểm tra bảng bậc × phẩm, 9 ô, ngũ hành, dấu nhận dạng từng món và giới hạn mặc. So sánh chênh lực chiến trên giấy với sau khi mặc.
3. [x] Trải nghiệm nhận đồ. Thẻ góc có Trang bị ngay, khóa khi thiếu điều kiện, phản hồi thay đổi lực chiến, màu và viền động.
4. [x] Boss. Chốt EXP, xu, tiêu hao, trang bị và hồi sinh theo từng loại. Thử rời bản đồ, tải lại và trận có hai dạng.
5. [x] Hồ sơ và menu. Kiểm tra huy hiệu Lv., chữ cảnh giới, danh hiệu, camera, các nhóm chức năng, cách quay lại và phím tắt.
6. [x] Vũ khí. Kiểm tra 12 bộ khi cầm, ra đòn và chạm mục tiêu ở nhiều hướng.
7. [x] Kinh tế. Đối soát hai ví vàng, xu, giới hạn, hoàn tiền, mua lại và kho đầy.
8. [x] Phó bản. Thử 7 chủ đề × 4 độ khó, khóa cấp, số lượt, thắng, thua, quét và về làng.
9. [x] Độ kiếp. Kiểm tra hết các lần chuyển cảnh giới hợp lệ, báo sét, thời điểm trúng, thất bại, qua kiếp và quà một lần.
10. [x] Kiểm tra tích hợp. Dữ liệu Đồ Giám, tải bản cũ, HUD, chiến đấu và chạy game thật bằng dữ liệu thử.

## Kết quả kiểm tra bản chơi đơn

Chạy Godot 4.7.2 với dữ liệu thử riêng và tham số `-- test offline`. [Quy tắc và ví dụ](../docs/can-bang/README.md) · [Bảng chỉ số](../docs/can-bang/trang-bi.csv) · [Hiệu ứng](../docs/superpowers/specs/2026-12-29-vfx-55-ky-nang.md) · [Âm thanh](../docs/am_thanh_ky_nang.md)

| Hạng mục | Bài thử | Kết quả |
|---|---|---|
| Đồ cũ và mới | `check_gear_rolls`, `check_gear_live`, `check_wallet`, `check_vo_mien` | Đạt 2.940 tổ hợp. Mặc từ thẻ góc, đối chiếu lực chiến, tải lại, nhặt đồ trên đất, nhận bù khi đầy túi, rút kho, mua lại và rèn trên cấp 100 đều giữ đúng món. |
| Tiền và boss | `check_market`, `check_expansion`, `check_boss_retreat`, `check_boss_marks` | Trong 1.000 lượt rương, khoảng cách dài nhất giữa hai lượt ra đồ hiếm là 8. Đã thử giới hạn hồi sinh, mốc giờ sau tải lại, trận nhiều dạng, lãnh địa và vùng báo chiêu. |
| Giao diện và chiêu | `check_hud_groups`, `check_weapon_matrix`, `check_weapon_audio` | Đã bấm các vùng tương tác, kiểm tra hai mức thu phóng, ma trận ở 1920 × 1080 và 141 đoạn âm cho 33 chủ động cùng 22 nội tại. Kiểm tra tự động âm thanh dùng trình điều khiển Dummy. |
| Phó bản và độ kiếp | `check_daily`, `check_rift`, `check_realm_paths`, `check_expansion` | Đạt 28/28 tổ hợp phó bản và 40/40 lần chuyển bậc. Bài thử đủ 28 tổ hợp gọi trực tiếp hàm hạ quái để kiểm tra từng đợt và thưởng. Có thử đánh tự động riêng ở mức Thường. |
| Chạy game | `check_entry`, `tools/CanhSac/play.gd`, `game-data.cmd validate` | Khởi động được qua trình chơi của dự án. Đồ Giám kiểm tra thành công 758 ID với 54 tùy chỉnh. |

### Hiệu năng và những điểm cần theo dõi

- Vân Khê, RTX 4060, 1280 × 720, chi tiết 2, bật HUD, tắt VSync, giới hạn 90 FPS. Trung bình đi bộ 90,3 FPS, bay thấp 90,4, bay cao 90,5, trên mây 90,6 và hạ kiếm 90,2. Phép đo này chỉ áp dụng cho đường đi trong `hero/check_vankhe_view.gd`.
- Trong một lần mô phỏng ở cấp 90 với `hero/check_boss_balance.gd`, nhân vật dùng đồ Linh phẩm chiến đấu 240 giây và Kiếp Chủ vẫn còn 87% HP. Bộ Thần phẩm +15 hạ được boss sau 684,9 giây. Cần theo dõi thời gian trận cuối với các cách xây dựng nhân vật khác khi chơi thực tế.
