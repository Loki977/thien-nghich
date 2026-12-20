# Chuyển động của Vân Trì và yêu thú

## Nguồn

Hai bản ghi [02_01](https://github.com/una-dinosauria/cmu-mocap/blob/master/data/002/02_01.bvh) (đi bộ) và [02_03](https://github.com/una-dinosauria/cmu-mocap/blob/master/data/002/02_03.bvh) thuộc CMU Graphics Lab Motion Capture Database. Bruce Hahne chuyển đổi sang BVH cho MotionBuilder. [Thông tin chuyển đổi và quyền sử dụng](https://github.com/una-dinosauria/cmu-mocap/blob/master/READMEFIRST.txt#L150-L162).

The data used in this project was obtained from mocap.cs.cmu.edu. The database was created with funding from NSF EIA-0196217.

## Tạo lại dữ liệu

Bản game dùng bảng đã tạo sẵn trong `hero/gait_data.gd`. Để tạo lại, tải hai tệp ở trên vào cùng một thư mục rồi chạy lệnh sau từ thư mục dự án bằng Python 3.10 trở lên.

```powershell
python tools/bake_gait.py "D:\duong-dan-toi-thu-muc-bvh"
```

Bộ chuyển đổi đọc thứ tự quay ZYX, bỏ tư thế chuẩn ở khung đầu, tính vị trí khớp theo cây xương và loại trừ phần dịch chuyển của gốc. Hai chu kỳ được căn theo lúc chân phải tiếp đất và lấy 48 mẫu mỗi chu kỳ. Các cửa sổ lấy mẫu được chọn riêng cho hai tệp này.

## Khi chạy

- Vân Trì dùng hai chu kỳ theo tốc độ và quãng đường trên màn hình. Tư thế ra chiêu điều khiển tay cầm kiếm. Tóc và tà áo có quán tính riêng.
- Dực Vệ dùng các đường chuyển động cổ chân, tay, ngực và hông. Thú bốn chân dùng đường nâng chân với thứ tự đặt chân và biên độ riêng. Loài bay dùng nhịp cánh, dao động thân và độ trễ ở đầu cánh, đuôi. Đây là chuyển động mô phỏng từ tranh 2D, không phải dữ liệu ghi hình thú thật.
- Sơn Quy và Huyền Quy dùng thứ tự đặt chân khớp với âm thanh, bụi và hiệu ứng giậm chân. Hai đầu và mai có độ trễ khác nhau.

## Kiểm tra

- Chạy `TEST Van Tri.cmd`. F5 chuyển giữa chạy, quay chậm và đi bộ. F7 so sánh với tư thế cũ. F8 bật khung xương. Tab vào bản đồ.
- Chạy `TEST Linh Thu.cmd`. Tab vào bãi quái, PgUp và PgDn đổi bãi, F6 tới Dực Vệ, F7 tới Sơn Quy.
- Chạy kiểm tra mô phỏng bằng Godot từ thư mục dự án.

```powershell
godot --headless --path . --script res://hero/check_gait.gd -- test
godot --headless --path . --script res://hero/check_expansion.gd -- test
```
