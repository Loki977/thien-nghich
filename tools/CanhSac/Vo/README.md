# Tiếng hô chiêu của Vân Tri

Các tệp MP3 được tổng hợp cục bộ bằng Supertonic, mẫu nam M3 tiếng Việt. Bản phối tăng độ ấm ở 165 Hz, giữ phụ âm rõ và giảm tiếng vang. Các tuyệt kỹ có đuôi vang dài hơn. Nghe thử bảy câu trong [VanTri.mp3](VanTri.mp3).

Mỗi dòng trong [names.tsv](names.tsv) chứa mã và tên chiêu, phân cách bằng tab. Để thay bản thu, thay tệp MP3 có cùng mã rồi khởi động lại. Âm thanh phát ngoại tuyến và dùng mức âm hiệu ứng trong game.

Cột thứ ba nếu có là tên tệp không kèm phần mở rộng. Thiên Thương Trấn Địa dùng [114_spear.mp3](114_spear.mp3), Bão Thương dùng [115_spear.mp3](115_spear.mp3). Hai câu hô tạo ngoại tuyến bằng Supertonic M3 tiếng Việt, mono 44,1 kHz. Giữ lại `114.mp3` và `115.mp3` làm bản cũ. Chạy `tools/CanhSac/check_calls.gd` với `-- test offline memory` để kiểm tra ánh xạ và công tắc.

J chỉ phát tiếng vũ khí. Công tắc Đọc tên chiêu điều khiển tiếng hô của Vân Tri và Cửu Vỹ. Khi giữ V, tiếng hô bắt đầu lúc khép trận. Ngắt trước đó sẽ hủy cả tiếng hô.

## Cửu Vỹ Hồ Yêu

[Nghe thử bốn lời thoại và sáu chiêu](CuuVy.mp3). Các bản thu dùng giọng nữ Supertonic F4 tiếng Việt. Cao độ, nhịp ngắt và độ ngân được chỉnh theo từng câu trước khi xuất tệp. Bốn lời thoại ngoài giao tranh vẫn phát khi tắt đọc tên chiêu.
