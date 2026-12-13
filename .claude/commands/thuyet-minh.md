---
description: Viết hoặc cập nhật thuyết minh PDF (đủ 7 mục phần 4) và xuất PDF
---
Dùng subagent `doc-writer`.
1. Cập nhật `report/thuyet-minh.md` từ `docs/design/*` và `src/cf` hiện tại; chỉ mô tả tính năng đã có trong build.
2. Cập nhật `report/screenshots/DANH-SACH.md`: ảnh nào còn thiếu, chụp ở màn hình nào, đăng nhập user nào.
3. Chạy `scripts/export-pdf.ps1`, báo đường dẫn PDF và các ảnh còn thiếu.
