---
description: Build đầy đủ từ số 0 ra file .dt và tóm tắt kết quả
---
1. Chạy `python scripts/tools/check_solution.py`. Có lỗi mức LỖI → sửa trước (hoặc hỏi đội).
2. Chạy `powershell -ExecutionPolicy Bypass -File scripts/build-all.ps1`.
3. Đọc `dist/logs/*.log` và `dist/logs/record-counts.txt`.
4. Báo cáo ngắn: thành công/thất bại ở bước nào, nguyên nhân, đối tượng < 5 bản ghi, đường dẫn file `.dt`.
