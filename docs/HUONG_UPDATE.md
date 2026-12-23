# Thiên Nghịch — Đề xuất cải thiện và nâng cấp

**23/12/2026 · Bản thảo để thảo luận và chia việc cho Codex**

> Chưa chốt triển khai hoặc lịch thực hiện. Các mục dưới đây là đề xuất và tiêu chí cần kiểm tra. Một số nội dung đã có thay đổi trong [bản sửa QA 3b1a4a3](https://github.com/Loki977/thien-nghich/commit/3b1a4a3a675d02cede80a7f11be94f3a0bd59bf5). Khi chia việc, kiểm tra lại bản hiện hành để xác định phần còn thiếu.

**Phạm vi QA.** Phiên thử đã đi đến nhiệm vụ 3.7 và dùng công cụ dev để thử riêng hai boss. Chưa thử hết game, chưa đủ dữ liệu để kết luận về cân bằng hay xác nhận mọi vấn đề nêu dưới đây.

**Tầm nhìn.** Giữ bản sắc tu tiên và các hệ thống hiện có. Mỗi bước tu luyện cần có lý do, thử thách và phần thưởng rõ ràng. Ưu tiên hoàn chỉnh một đoạn đầu game từ lúc gặp NPC đến khi hạ boss, nhận thưởng và mở khóa nội dung tiếp theo.

| Ưu tiên | Trọng tâm |
| --- | --- |
| P0 | Sửa thông tin gây hiểu sai, kiểm tra điều kiện và bảo toàn dữ liệu lưu |
| P1 | Hoàn chỉnh vòng chơi, nhiệm vụ, chiến đấu và giao diện |
| P2 | Nâng chất lượng hình ảnh, âm thanh, cân bằng và hiệu năng |

## 1. P0 — Thông tin đáng tin cậy

- Ở bước 2.9 theo báo cáo QA, N là thiền. Chỉ cách về thôn đang khả dụng ở cảnh giới hiện tại và phân biệt với hồi thành.
- Hướng dẫn Huyền Kiếm Sát Trận theo đúng thao tác. Giữ V, nhấp trái một lần để đặt trận, tiếp tục giữ đến khi báo trận thành rồi mới thả V.
- Tự bỏ hướng dẫn đã hết ngữ cảnh. Ẩn nhãn Bảng cáo thị khi chuyển cảnh.
- Kiểm lại từng bước với phím mặc định và sau khi người chơi đổi phím.

## 2. P0 — Điều kiện rõ ràng

Hành công, cường hóa và tu luyện linh thú cần ghi rõ điều kiện còn thiếu, thời gian còn lại hoặc lượng nguyên liệu cần bổ sung. Nút chỉ khả dụng khi đáp ứng điều kiện thao tác.

Thử riêng từng điều kiện thiếu, trường hợp vừa đủ và trường hợp đạt trần. Đối chiếu thông báo, trạng thái nút và tài nguyên trước và sau thao tác. Không trừ tài nguyên khi thao tác bị từ chối do thiếu điều kiện.

## 3. P1 — Nhiệm vụ có hệ quả

**Mạch truyện gợi ý, chưa chốt**

Hồ ly nhiễm tà → dấu vết linh mạch → ghép bản đồ → Dực Vệ → manh mối mới.

Mỗi bước cần giúp người chơi hiểu thêm một điều hoặc thay đổi cách họ hành động. Hạn chế các chặng chỉ yêu cầu chạy qua lại. Phân biệt lời thoại lúc nhận việc, đang làm và khi trở về báo kết quả.

## 4. P1 — Luật mở khóa

- Với kỹ năng hoặc khu vực quan trọng, yêu cầu đồng thời mốc cốt truyện, cấp hoặc cảnh giới và chi phí đã chọn.
- Ghi nhận từng điều kiện độc lập. Lên cấp sớm vẫn cần hoàn thành mốc truyện. Hoàn thành truyện sớm thì giữ tiến độ đến khi đủ cấp.
- Bảo vệ vật phẩm cốt truyện và chỉ trao thưởng một lần. G hỗ trợ tìm đường, người chơi vẫn tự thực hiện các bước then chốt.

## 5. P1 — Chiến đấu

Thiết kế nhịp chuẩn bị, báo vùng, ra đòn và hồi phục của boss để người chơi nhận ra cơ hội phản công. Tăng độ khó qua nhịp và cách phối hợp đòn, hạn chế chỉ tăng HP.

Giảm tình trạng boss che nhân vật và các số chồng nhau. Đối chiếu vùng báo với va chạm ở cả hai phía sát mép vùng. Thử nhiều mục tiêu và các chiêu V, F trong điều kiện chơi thường. Không dùng bất tử để đánh giá cân bằng.

## 6. P1 — Giao diện

Tách thanh boss khỏi tên quái thường. Ưu tiên máu, cảnh báo và nhiệm vụ hiện tại. Trong cảnh điện ảnh, ẩn nhãn thừa nhưng giữ thông tin cần thiết để sống sót.

Cho phép chỉnh cỡ chữ, độ tương phản và mức hiệu ứng. Giữ biểu tượng, phím thao tác và thông báo nhất quán giữa các màn hình.

## 7. P2 — Hình ảnh

- Thống nhất tỷ lệ pixel, bảng màu và độ tương phản giữa nhân vật, boss và cảnh. Làm mờ vật che nhân vật và xử lý các mép nước bị lộ.
- Làm mẫu nhân vật có gương mặt phong cách anime theo 8 hướng, với các khung hình đi, chạy và lướt. Chú ý chuyển động tóc, vạt áo và điểm nối khi lặp chu kỳ.
- Ưu tiên vẽ từng khung. Tránh giả chuyển động bằng cách xoay hoặc kéo giãn ảnh tĩnh. Mục tiêu hiển thị 60 FPS không đòi hỏi vẽ 60 hình riêng mỗi giây.
- Thử và đánh giá một chu kỳ chuyển động trước khi nhân rộng.

## 8. P2 — Âm thanh

Phân biệt tiếng báo đòn nguy hiểm, trúng đòn, né và nhận thưởng. Giữ âm báo quan trọng nghe rõ khi nhiều hiệu ứng cùng phát. Cảnh báo bằng hình ảnh vẫn phải dễ nhận biết khi tắt tiếng.

Chuyển nhạc theo khu vực và trạng thái chiến đấu. Cho chỉnh riêng âm lượng tổng, nhạc và hiệu ứng.

## 9. P2 — Cân bằng

Thử trên bản chơi thường, không dùng bất tử hoặc công cụ dev. Ghi cấp, trang bị và cách xây dựng nhân vật ở từng mốc.

Đo thời gian hạ boss, số lần chết, XP, nguồn thu và mức tiêu hao tài nguyên. So sánh nhiều cách xây dựng nhân vật, chỉnh từng biến rồi đo lại. Theo dõi các đoạn phải cày quá lâu hoặc phần thưởng khiến người chơi vượt quá nhanh. Chưa đủ số liệu để chốt hệ số.

## 10. P0/P2 — Kiểm thử

| Ưu tiên | Tình huống | Kết quả cần kiểm tra |
| --- | --- | --- |
| P0 | Thiếu từng điều kiện, đạt cấp trước truyện, hoàn thành truyện trước cấp | Không mở khóa sớm, không bắt làm lại mốc đã đạt |
| P0 | Lưu và tải trước và sau khi hạ boss, giao vật phẩm hoặc nhận thưởng | Trạng thái đúng, không mất hoặc nhân đôi đồ, không nhận thưởng lặp |
| P2 | Đông quái trên máy mục tiêu | Ghi thời gian từng khung hình để phát hiện giật ngay cả khi FPS trung bình cao |

Mỗi lần thử cần ghi bản dựng, cấu hình máy, bước tái hiện, kết quả mong đợi và kết quả thực tế.

## 11. Lộ trình và tiêu chí

| Giai đoạn | Phạm vi đề xuất |
| --- | --- |
| A | Xử lý P0, kiểm lại điều kiện và lưu/tải |
| B | Hoàn chỉnh đoạn chơi 15–30 phút gồm NPC, nhiệm vụ, boss, thưởng và mở khóa trước khi mở rộng |
| C | Cân bằng, hoàn thiện âm thanh và mẫu pixel, sau đó bổ sung chuyển động xoay và lộn |

**Mục tiêu thử nghiệm**

- Không có lỗi chặn tiến độ hoặc làm mất dữ liệu lưu.
- Ít nhất 8/10 người mới tự nêu được bước tiếp theo.
- Chọn máy mục tiêu và đo hiệu năng hướng tới 60 FPS.

Chưa ấn định lịch khi chưa rõ nguồn lực.
