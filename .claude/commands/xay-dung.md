---
description: Xây một lát cắt (một quy trình hoặc một đối tượng) trong src/cf, build và sửa đến khi xanh
argument-hint: "<tên quy trình QTx hoặc đối tượng>"
---
Mục tiêu lát cắt: $ARGUMENTS

Điều kiện: `reference/samples/cf/Configuration.xml` tồn tại (chưa có → hướng dẫn đội làm `docs/cai-dat-1c.md` mục 3, dừng).
Nếu `src/cf/Configuration.xml` chưa có → chạy `python scripts/tools/init_src.py --name <Tên> --synonym "<Tên tiếng Việt>"` trước.

Trình tự:
1. `metadata-architect`: tạo/sửa các đối tượng cần cho lát cắt bằng `clone_object.py`, sửa XML.
2. `bsl-developer`: module đối tượng, ghi sổ, form, common module.
3. `report-designer`: báo cáo thuộc lát cắt (nếu có).
4. `roles-security`: cập nhật quyền (`set_role_rights.py`, `sync_full_rights.py`).
5. `data-seeder`: bổ sung dữ liệu mẫu và code trong `DemoDataServer`.
6. Chạy `python scripts/tools/check_solution.py`, rồi `scripts/build-all.ps1`. Đọc log, sửa, lặp đến khi xanh.
7. Cập nhật `docs/design/*` nếu thiết kế thay đổi. Đề xuất commit với thông điệp ngắn tiếng Việt.
