# Chợ Vân Khê

Chạy **Choi Van Khe 2.5D.bat** ở thư mục dự án. Từ sân Thái Cực đi về phía tây để gặp Dì Liễu, sang đông gặp A Phúc, qua cầu tới hai xe còn lại. Bấm **E** hoặc nhấp chuột gần người bán. Bấm **E** trong thoại để xác nhận, **Esc** để rời đi.

| Người bán | Món | Tọa độ thôn |
|---|---|---|
| Dì Liễu | Bánh bao nóng | 204, 199 |
| A Phúc | Phở cuốn mắm nêm | 432, 222 |
| Bà Trần | Trà gừng mật mía | 683, 210 |
| Chú Mộc | Hạt dẻ rang | 794, 233 |

Một phần dùng ngay giá 5 xu, hồi tối đa 30 HP và 15 MP. Khi cả hai thanh đầy hoặc không đủ xu, giao dịch không trừ tiền. Tại Túy Nguyệt và An Vân, tương tác nhiệm vụ của bảng cáo thị được ưu tiên. Hai cửa tiệm có lời mời và hội thoại ngoài cửa.

## Hình ảnh và hoạt ảnh

- `../Pixel/village.cjs` tạo 12 mẫu người, mỗi mẫu 8 hướng và 8 khung cho động tác theo vai. Dựng lại `dan.png` và bảng mẫu `DanVanKhe.png` bằng `node tools/CanhSac/Pixel/village.cjs` từ thư mục dự án.
- `crowd.gd` quản lý 19 người lớn đi đường, 6 trẻ nhỏ và 6 người đứng bán hoặc đón khách. Tám đường cong dùng tọa độ của `../hamlet/layout.gd`. Chỉ hướng né cập nhật 8 lần mỗi giây. Vị trí nội suy theo từng khung. Người và bóng nằm trong hai MultiMesh, chỉ ghi các cá thể trong khung nhìn.
- `../hamlet/east.gd` dựng xe, bếp và biển hiệu. `hoi.gdshader` tạo luồng hơi trên mỗi bếp. Danh sách `CARTS` trong layout điều khiển vị trí hình ảnh, người bán, vùng tương tác và vật cản.

## Lời thoại

Mỗi dòng trong `loi.txt` có dạng `mã|vai|phụ đề`. Để thay giọng, giữ mã và thay tệp MP3 cùng tên. Ví dụ `wine1.mp3` là lời mời uống trà. Các câu chào của Tạ Vân, A Đào, Lục An, Tô Cẩm phát khi bắt đầu tương tác. Nội dung chi tiết của nhiệm vụ giữ theo kịch bản gốc.

38 bản thu tổng hợp từ lời Việt viết cho thôn, dùng hai giọng vi-VN-HoaiMyNeural và vi-VN-NamMinhNeural qua edge-tts. Điều chỉnh nhịp, cao độ và âm sắc bằng FFmpeg theo vai. Âm thanh chạy cục bộ, theo mức âm hiệu ứng và phím T. Một nguồn phát dùng chung, ưu tiên hội thoại trực tiếp. Video `ChoVanKhe.mp4` là bản dựng từ Godot ở 30 khung hình/giây với sáu đoạn thoại được chọn trước.

## Kiểm tra

Chạy ở thư mục gốc với Godot 4.7.2. Cờ `test` cách ly dữ liệu chơi.

```powershell
godot --headless --path . --script res://tools/CanhSac/Cho/check.gd -- test offline
godot --headless --path . --script res://tools/CanhSac/play.gd -- test offline
```
