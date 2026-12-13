---
description: Kiểm định toàn bộ giải pháp theo đề và checklist chấm điểm
---
Dùng subagent `qa-reviewer`. Đi qua toàn bộ `docs/checklist-cham-diem.md`, chạy `check_solution.py`, đọc log build mới nhất,
đối chiếu `report/thuyet-minh.md` với `src/cf`. Trả về bảng vấn đề theo mức (Chặn nộp / Trừ điểm / Nên sửa) và cập nhật
ô Đạt trong checklist cho những mục đã có bằng chứng. Liệt kê các kiểm tra cần đội làm bằng tay (đăng nhập từng user).
