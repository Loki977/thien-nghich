# Nguyên liệu và chế tác offline

Mở **Túi → Vật tư → Nguyên liệu · Đan · Khí**. Hai mũi tên bên trái chuyển phẩm. Chọn nguyên liệu để xem nguồn và cách đổi. Có thể mở trực tiếp từ **U → Đan phòng → Đan theo cảnh giới** hoặc **Lò rèn → Hợp thành → Luyện khí từ nguyên liệu**.

[Kho nguyên liệu](kiem_thu_offline/xuong0.png) · [Luyện đan](kiem_thu_offline/xuong1.png) · [Luyện khí](kiem_thu_offline/xuong2.png)

## Chế tác trực tiếp

![Nạp dược liệu, kết đan, nung phôi và rèn kiếm](kiem_thu_offline/lo_dan_va_ren.gif)

Chọn mẫu và bấm **Luyện 1 viên** hoặc **Rèn vào túi**. Khung bên trái hiện vật liệu của mẻ đang làm. Thanh dưới hình hiển thị giai đoạn và thời gian còn lại. Lửa đổi màu theo dị hỏa. Có thể bấm **Dừng mẻ** hoặc đóng cửa sổ trước khi hết giờ để hủy. Khi đồng hồ kết thúc, game kiểm tra lại điều kiện, trừ chi phí một lần và tự trao kết quả. Mẻ đan thất bại theo tỷ lệ vẫn tiêu hao nguyên liệu và tạo Phế Đan.

| Thao tác | Thời gian |
|---|---|
| [Đan phòng cơ bản](kiem_thu_offline/lo_room.png) | 3,2 giây |
| [Đan theo cảnh giới](kiem_thu_offline/lo_herbs.png) | 3,8–5,4 giây tùy phẩm |
| [Rèn từ nguyên liệu](kiem_thu_offline/lo_hammer.png) | 4,25–6,25 giây tùy phẩm |
| Hợp thành, [cường hóa](kiem_thu_offline/lo_upgrade.png), phân giải, ghép mảnh | 2,6 giây |
| Ghép nguyên liệu, đổi cùng phẩm | 2,4 giây |

Chạy Godot với `--rendering-method gl_compatibility --path . --script hero/check_hearth.gd -- test offline` để kiểm tra giao diện, kết quả, bấm lặp và hủy mẻ. Thêm `preview` để ghi chuỗi ảnh trong thư mục tạm `tn_hearth_motion` ở khung cửa sổ 1280 × 720.

## Thu thập và đồ rơi

[65 nguyên liệu](../data/realm_materials.json) chia thành chín phẩm từ Luyện Khí tới Độ Kiếp. Kho lưu theo nhân vật. Hồ sơ cũ bắt đầu với kho mới trống và giữ nguyên vật tư đã có.

| Nguồn | Phần bổ sung |
|---|---|
| Hái thuốc và phá đá | Một nguyên liệu theo vùng, tối đa bằng phẩm nhân vật |
| Trồng dược liệu | Theo phẩm nhân vật, bằng số Linh Thảo thu được |
| Quái thường | 60% rơi một nguyên liệu yêu thú. Sau bốn lần trượt cùng phẩm, lượt hợp lệ tiếp theo chắc chắn rơi |
| Tinh anh và boss | Hai nguyên liệu yêu thú hoặc một vật phẩm đặc biệt theo cảnh giới địch, tối đa bằng phẩm nhân vật |
| Linh Thạch Động, Luyện Khí Phường | Một vật phẩm đặc biệt hoặc bốn khoáng mỗi lượt |
| Dược Viên, Thú Cốc | Ba thảo dược hoặc ba nguyên liệu yêu thú mỗi lượt |

Quà phó bản chốt phẩm lúc hoàn thành hoặc quét, gửi chung thư với quà cũ. Tàng Kinh Các giữ quà tàn quyển. Sơn Quy chỉ tính nguyên liệu khi hạ dạng thứ hai. Kiếp Chủ giữ cơ chế riêng của bộ Vô Miện. Quái có mã nhiệm vụ và mục tiêu tắt thưởng mặc định không cấp nguyên liệu mới.

## Đan và trang bị

Mỗi mẻ cần thêm một Linh Thảo và một Quặng Sao. Mỗi ba lần luyện tăng một điểm phần trăm, cộng tối đa 20 điểm, trần 95%. Mười Phế Đan tự hoàn lại một cặp phụ liệu. Có thể chuẩn bị đan của phẩm kế tiếp bằng cách ghép nguyên liệu.

| Phẩm | Đan | Tỷ lệ gốc | Bậc rèn | Phẩm đồ |
|---|---|---:|---|---:|
| 1 | Dẫn Khí Đan | 95% | Pháp khí | 2 |
| 2 | Trúc Cơ Đan | 70% | Pháp khí | 3 |
| 3 | Giáng Trần Đan | 60% | Pháp bảo | 3 |
| 4 | Kết Anh Đan | 50% | Pháp bảo | 4 |
| 5 | Hóa Thần Đan | 42% | Linh bảo | 4 |
| 6 | Phá Hư Đan | 36% | Linh bảo | 5 |
| 7 | Hợp Đạo Đan | 30% | Tiên khí | 5 |
| 8 | Đại Thừa Đan | 25% | Tiên khí | 6 |
| 9 | Độ Ách Đan | 20% | Thần khí | 7 |

Dẫn Khí Đan tăng linh khí. Trúc Cơ Đan dùng bộ đếm cũ. Đan 3–9 dùng trước lần vượt đại cảnh giới tương ứng, giảm 25% sát thương kiếp với Giáng Trần Đan và 20% với các đan còn lại. Chỉ chuẩn bị một đan hộ kiếp mỗi lần. Điều kiện truyện, EXP và thử thách vẫn áp dụng.

Rèn vũ khí theo nghề hoặc một trong năm vị trí còn lại của nhân vật. Phòng cụ dùng 70% khoáng làm tròn lên và thêm một nguyên liệu yêu thú. Cấp đồ bằng cấp nhân vật, tối đa bằng mười lần phẩm nguyên liệu. Thần khí dùng phôi cùng loại phẩm đồ 6 cấp 71–80 +15 đầu tiên phù hợp trong túi, giữ mức cộng và thức tỉnh. Muốn giữ một phôi cụ thể, cất nó vào kho trước khi rèn.

## Kinh tế

- Ghép 10 món lấy một món cùng nhóm phẩm kế tiếp. Đổi ba món lấy một loại khác cùng nhóm và phẩm nếu nhóm có nhiều loại.
- Bán theo lô năm món, tối đa mười lô mỗi nhân vật mỗi ngày, làm mới lúc 05:00 giờ Việt Nam. Giá một lô bằng bình phương phẩm nhân với 5 cho thảo dược, 8 cho khoáng hoặc 6 cho nguyên liệu yêu thú. Vật phẩm đặc biệt chỉ dùng chế tác và chuyển đổi.
- Phí rèn lấy mức lớn hơn giữa 20 xu mỗi phẩm và chênh lệch giá bán thành phẩm với phôi cộng 5 xu mỗi phẩm. Tiên khí cấp 80 bán 96.000 xu, phí rèn 96.040 xu. Thần khí cấp 90 dùng phôi cấp 80 tốn 219.045 xu. Thời gian tích lũy thực tế cần đo qua nhiều ngày chơi.
- Giá mua vật tư cao hơn giá bán lại ít nhất một xu, kể cả khi chỉnh giá thu mua trong Đồ Giám.

## Nghiệm thu

Chạy Godot với `--headless --path . --script hero/check_workshop.gd -- test offline`. Bỏ `--headless` để kiểm tra nút và ghi ba ảnh giao diện trong thư mục tạm.

Đã thử 65 nguyên liệu, chín công thức đan, 54 trường hợp rèn, ba nghề, túi đầy, thiếu phôi, hạn mức bán, lưu thất bại và đổi phẩm. Hạt giống 733 cho 636 lượt rơi trên 1.000 lần thử quái thường tính cả bảo hiểm. Các bài `check_hunt`, `check_daily`, `check_rift` và `check_vo_mien` kiểm tra thêm bản lưu, đồ rơi và phần thưởng. Danh mục mới được kiểm tra riêng bằng `check_workshop`.

## Đan lô, dị hỏa và đan độc

Chọn [Lô · Lửa](kiem_thu_offline/dan_lo3.png) để nâng riêng từng nhánh. Mỗi bậc cộng hai điểm phần trăm vào xác suất luyện đan. Cả hai nhánh dùng chung cho mọi công thức. Thuật luyện đan tăng tối đa 20 điểm, lò và lửa mỗi nhánh tối đa 10 điểm. Tổng tỷ lệ không vượt 95%.

| Phẩm mở | Đan lô | Dị hỏa |
|---|---|---|
| 1 | Đồng Lô | Thanh Mộc Hỏa |
| 3 | Huyền Thiết Lô | Địa Tâm Hỏa |
| 5 | Tử Kim Lô | Tinh Vân Hỏa |
| 7 | Bát Quái Lô | Hư Không Hỏa |
| 9 | Càn Khôn Đỉnh | Kiếp Lôi Hỏa |

Trong [Luyện đan](kiem_thu_offline/dan_lo1.png), dùng hai mũi tên cạnh tên đan để chuyển giữa đột phá, tu vi, hồi phục và hỗ trợ. Có chín công thức mỗi nhóm. Tụ Khí Đan dùng chung với Đan phòng cũ. Thanh Độc Đan có công thức riêng tại [Đan độc](kiem_thu_offline/dan_lo4.png), dùng ba Linh Thảo và một Quặng Sao.

Năm lần đầu của mỗi loại mỗi ngày giữ nguyên hiệu lực. Từ lần thứ sáu, mỗi lần giảm 10 điểm phần trăm, thấp nhất 50%. Áp dụng cho lượng hồi phục, linh khí, mức hộ kiếp của đan hỗ trợ hoặc thời lượng hiệu ứng. Các chức năng như thử lại linh căn và mở thời gian nghỉ có điều kiện riêng. Thanh Độc Đan xóa toàn bộ số lần dùng. Tự làm mới lúc 05:00 giờ Việt Nam. Đan đột phá bắt buộc không bị giảm hiệu lực.

| Đan hỗ trợ | Tác dụng khi đủ hiệu lực |
|---|---|
| Tịch Cốc | Trong ngày dùng, cộng một giờ nghỉ miễn phí và một giờ vào giới hạn EXP nghỉ |
| Thanh Tâm, Định Linh | Giảm 10% hoặc 15% áp lực lần độ kiếp kế tiếp. Chỉ giữ một hiệu ứng |
| Định Nhan | Tên nhân vật màu ngọc trong 30 phút |
| Trường Sinh | Tăng 5% HP tối đa trong 30 phút |
| Tẩy Tủy | Thử lại linh căn. Chọn kết quả trong mục Linh căn, giữ quy tắc đổi căn cũ |
| Pháp Tướng | Tăng 15% công trong 5 phút |
| Minh Tâm | Mỗi giây thiền có 20% cơ hội nhận gấp đôi khí trong 10 phút |
| Tị Lôi | Giảm 25% sát thương sét và lôi kiếp trong 10 phút |

Bất Diệt Đan thuộc nhóm hồi phục phẩm 9. Dùng trước trận để chuẩn bị một lần hồi sinh với tối đa 50% HP và hai giây miễn sát thương. Thời lượng hiệu ứng tính theo thời gian game chạy. Không cộng dồn cùng hiệu ứng.

## Mô phỏng kinh tế 30 ngày

Mỗi lượt mô phỏng có 45 hồ sơ, gồm năm hạt giống 837–841 cho mỗi mốc từ cấp 10 đến 90. Mỗi hồ sơ giữ nguyên cấp, bắt đầu với 0 xu, có các bậc lò và lửa trước mốc đang thử. Nhân vật Độ Kiếp có sẵn sáu phôi cấp 80 +15. Không tính thời gian kiếm phôi.

Mỗi ngày giả định hạ 30 quái gồm năm tinh anh cùng cảnh giới, bán trang bị rơi, thu sáu thảo dược và sáu khoáng, điểm danh, quét đủ các ải đã mở ba sao và nhận thư. Bot giữ nguyên liệu dự trữ, bán phần dư, nâng lò và lửa, thử luyện mỗi nhóm đan thường một lần rồi rèn tối đa một món. Mô phỏng dùng hàm kinh tế trong game, không đo thời gian đi đường, xác suất thắng trận hay chi phí chơi từ cấp 1.

Mỗi tinh anh trong năm lượt Truy nã đầu ngày cho thêm xu theo cảnh giới thấp hơn giữa nhân vật và mục tiêu. Thưởng từ Luyện Hư đến Độ Kiếp lần lượt là 60, 140, 400 và 1.000 xu. Giữ nguyên giá bán lại và phí rèn.

| Phẩm | Ngày rèn đầu trước điều chỉnh | Ngày rèn đầu sau điều chỉnh | Tổng món sau điều chỉnh của 5 bot | Xu cuối kỳ bình quân |
|---|---|---|---:|---:|
| 1 | 5 | 5 | 30 | 10.084 |
| 2 | 2 | 2 | 30 | 20.893 |
| 3 | 3 | 3 | 30 | 30.806 |
| 4 | 3–6 | 3–6 | 30 | 10.572 |
| 5 | 4–7 | 4–7 | 30 | 12.370 |
| 6 | 6–13 | 5–11 | 14 | 10.882 |
| 7 | 6–13 | 5–11 | 15 | 17.334 |
| 8 | 20–26, một bot chưa rèn được | 14–19 | 5 | 77.738 |
| 9 | Chưa bot nào rèn được | 22–26 | 5 | 59.599 |

Dùng `hero/check_alchemy.gd` để kiểm tra đan và `hero/check_economy.gd` để mô phỏng với tham số `-- test offline`. Thêm `baseline` sau `offline` để đối chiếu khi bỏ thưởng xu Truy nã. Mỗi lượt gồm 1.350 ngày nhân vật. Kết quả chỉ phản ánh lịch hoạt động giả định trên.
