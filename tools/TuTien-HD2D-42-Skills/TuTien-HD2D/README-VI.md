# Tu Tiên HD-2D cho Thiên Nghịch

Bộ hướng dẫn đã được tích hợp vào dự án. [Danh mục 42 skill](DANH-MUC.md) dẫn đến các tệp đang dùng. Quy tắc tự chọn theo công việc nằm trong [AGENTS.md](../../../AGENTS.md#chọn-skill-tu-tiên-hd-2d).

## Cách dùng

Mô tả thay đổi bằng tiếng Việt để Codex tự chọn. Có thể gọi đích danh bằng `$xianxia-cultivation` hoặc `$godot-hd2d-xianxia`. Nếu danh sách gợi ý chưa cập nhật, mở phiên mới tại thư mục dự án. Khi một skill chỉ nằm trong `tools/`, dùng tên hoặc liên kết trong danh mục để đọc trực tiếp.

- Khi sửa đột phá có lôi kiếp, kết hợp `xianxia-cultivation` với `xianxia-tribulation`. Chỉ chuyển cảnh giới một lần sau khi nhận kết quả.
- Khi sửa luyện đan có lưu giữa mẻ, kết hợp `xianxia-alchemy` với `save-systems`. So số nguyên liệu và thành phẩm trước và sau tải lại.
- Khi vẽ NPC, dùng `godot-hd2d-xianxia` và `wuxia-hd2d-art`. Khi thay đổi hành vi hoặc quan hệ, dùng `xianxia-npc-simulation`.
- Khi đo FPS, mở bản `performance-optimization` dành cho game theo đường dẫn trong danh mục.

## Cách chọn bản dùng

- Đã chuyển 12 skill tu tiên tiếng Việt, 7 skill kỹ thuật và thiết kế còn thiếu, cùng 7 bản có bổ sung hữu ích vào [thư mục skill của dự án](../../../.agents/skills/). Tệp `.agents/.gdignore` giúp Godot bỏ qua tài liệu và mã minh họa.
- 10 bản trùng toàn bộ nội dung dùng lại từ kho có sẵn. Sáu bản còn lại dùng lại hướng dẫn sẵn có về UI, hình ảnh, shader, hoạt ảnh, âm thanh và cây cảnh. Phần khác biệt chủ yếu liên quan đến vùng an toàn trên macOS, Three.js, nhập hoạt ảnh 3D, nén âm thanh và kiểm tra C#.
- Không thay thế skill đã có. Các ví dụ về luật chơi, máy chủ, thư viện và công cụ trong bộ hướng dẫn chỉ áp dụng khi phù hợp với dự án và yêu cầu.

## Nguồn và kiểm tra

Gói gốc gồm 30 skill tiếng Anh từ gamedev-skills và pbzona, cùng 12 skill tiếng Việt. Giữ [giấy phép Apache-2.0](licenses/gamedev-skills/LICENSE), [NOTICE](licenses/gamedev-skills/NOTICE) và [giấy phép MIT](licenses/pbzona/LICENSE). [SHA256SUMS.txt](SHA256SUMS.txt) ghi mã kiểm tra của các tệp cục bộ sau khi sắp xếp, dùng đường dẫn tương đối từ thư mục này.
