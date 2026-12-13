---
description: Chuẩn bị bản nộp cuối cùng (.dt + .pdf) và kiểm tra khôi phục
---
1. `/kiem-tra`: không còn vấn đề mức "Chặn nộp".
2. `scripts/build-all.ps1` từ số 0, rồi `scripts/verify-dt.ps1` (khôi phục `.dt` vào infobase trống và đếm lại bản ghi).
3. `scripts/export-pdf.ps1`.
4. Liệt kê 2 file trong `dist/` (tên, dung lượng, phiên bản nền tảng). Nhắc đội tự đăng nhập thử mọi tài khoản trên bản khôi phục
   và tự nộp bài. Không gửi file đi đâu.
