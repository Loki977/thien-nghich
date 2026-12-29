# Thiên Nghịch · Trang bị, thế giới và tiến trình

## Prompt triển khai theo từng phần

Nâng cấp bản chơi đơn Godot hiện hành theo thứ tự trong [danh sách công việc](../../../tasks/tien-trinh-55.md). Giữ nguyên mọi chỉ số, cường hóa, số lượng, nội tại và quyền sử dụng của đồ đã có trước bản cập nhật. Không rút lại thuộc tính lúc tải, nhặt, mua lại hoặc rút kho. Chỉ tạo hồ sơ mới khi sinh vật phẩm mới. Giữ hai bộ Vô Miện và Aurora theo luật riêng. Không thay đổi tỷ lệ loot tùy chỉnh trong Đồ Giám, mốc truyện, chiêu hiện có hay quà đã nhận.

Người chơi nhìn thấy danh hiệu có chuyển động, hàng cảnh giới đầy đủ kèm giai đoạn bên dưới, rồi tên và bảng Lv. ở hàng cuối. Cụm bám theo thế giới đổi kích thước và vị trí theo camera. HUD thao tác giữ tỉ lệ giao diện và vùng bấm khớp hình. Ảnh đại diện mở hồ sơ có Danh hiệu. Nhóm Nhiệm vụ gom các loại nhiệm vụ, Kỹ năng có cả linh thú. Mỗi vũ khí có hình, độ dài và chuyển động riêng trong tay và khi ra đòn. Bảng giữa hiển thị chiêu của vũ khí đang dùng. Bốn chiêu riêng mở theo cấp. Kỹ năng chung tiêu điểm và có giới hạn theo cấp.

Đồ mới có bậc theo cảnh giới nguồn, phẩm theo bảng màu đã có, ngũ hành, giới hạn cấp và cảnh giới, chỉ số cơ sở cùng các dòng cộng thêm có biên. Hai món cùng tên, cấp, bậc và phẩm có thể cho cách xây dựng nhân vật khác nhau. Áp dụng cùng một phép tính cho so sánh và chiến đấu. Khi nhặt món phẩm cao hơn, hiện thẻ có nút Trang bị ngay. Cho thấy thay đổi lực chiến có dấu, kể cả khi giảm. Không tự thay đồ.

Dùng Xu cho chi phí cơ bản. Mua hàng chỉ bằng Vàng khóa hoặc Vàng nạp do người chơi chọn. Tách tiền thưởng khỏi số nạp. Boss có một lần chốt thưởng, hồi sinh riêng, không nhân quà bằng chuyển bản đồ. Bảy phó bản có sân, quái, nhịp và mục tiêu riêng. Có 4 độ khó theo cảnh giới, Xu dùng đồng tiền biết chạy, EXP có quái thường và tinh anh dồn dập. Mỗi lượt độ kiếp có nhịp riêng và phản hồi trước khi đánh. Các thay đổi đều cần thử trong bản lưu tách biệt.

## Quyết định thiết kế

- Đã chọn giữ nguyên đồ cũ. Tách bản ghi từng món mới khỏi mã mẫu thay cho cách sửa hệ số toàn cục vốn sẽ đổi ngược cả túi cũ. Mã thấp vẫn mang phẩm, cấp cũ, trạng thái thức tỉnh và cường hóa. Rương là vật chứa, đồ bên trong chỉ sinh khi mở. Rơi trên đất được định danh trước lúc nhặt.
- Trần cấp nhân vật 999 và cảnh giới 45 theo dữ liệu hiện hành. Các ID 2–4 đã rút. Cấp mã cũ chỉ đến 100. Không dùng bậc phẩm làm cảnh giới. Chỉ số chính của Lưu Vân Pháp Y trước đây là Thủ, dòng HP có cơ số 4. Thần phẩm cấp 90 chưa cường hóa chỉ có 4 × 6,25 × 4,43 = 110,75 HP từ dòng này. Đồ mới có riêng ngân sách sinh lực.
- Giao diện dùng luồng vẽ và vùng bấm hiện hành. Khôi phục huy hiệu cấp theo phiên bản b28a97c. Kỹ năng và tiền tệ dùng chung quy tắc ở mọi cửa vào. Các tài sản cũ và số dư được giữ lại. Không kết nối thanh toán thật.
- Trang trí cấp đổi mỗi 10 cấp đến 150. Trang trí cảnh giới dừng ở Chân Tiên. Các mốc sau giữ kiểu này và vẫn hiện số cấp, tên cảnh giới và giai đoạn thực tế. Luyện Khí chia 13 tầng thành bốn nhóm để hiện trên đầu nhân vật. Nhãn nhân vật và số sát thương thu phóng theo camera, các nút ở mép màn hình giữ kích thước và vị trí bấm.
- Dùng địa hình có sẵn cho bảy sân, thay đổi vị trí xuất phát, mục tiêu, đợt quái và phần thưởng. [Bảng cân bằng](../../can-bang/README.md) ghi biên trang bị, các mốc mở độ khó, nguồn tiền và thời gian hồi boss. [Bảng CSV](../../can-bang/trang-bi.csv) có một dòng cho mỗi cặp bậc và phẩm.
- Thông số mới là đề xuất cho bản chơi thử. Điều chỉnh sau khi đối chiếu sát thương, số lượt hạ địch, nguồn thu và số món nhận được. Quay lui trên bản sao hồ sơ, không đưa bản lưu đã sinh đồ mới vào trình đọc chưa hỗ trợ.
