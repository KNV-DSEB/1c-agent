---
description: Đánh giá và chốt doanh nghiệp cho bài thi, rồi viết business-spec.md và processes.md
argument-hint: "[phương án 1|2|3 hoặc mô tả doanh nghiệp của đội]"
---
Dùng subagent `business-analyst`.

Đầu vào của đội: $ARGUMENTS

1. Nếu đầu vào trống: so sánh 3 phương án trong `docs/goi-y-doanh-nghiep.md` theo 6 tiêu chí, nêu khuyến nghị, rồi hỏi đội chọn. DỪNG.
2. Nếu đội đã chọn: ghi quyết định (kèm ngày) vào cuối `docs/goi-y-doanh-nghiep.md`, viết `docs/design/business-spec.md`
   và `docs/design/processes.md` (bảng 5 cột trước, sơ đồ Mermaid sau).
3. Tóm tắt cho đội: bộ phận, vai trò dự kiến, các vấn đề quản trị VD1..VDn, các quy trình. Hỏi đội xác nhận trước khi sang `/thiet-ke`.
