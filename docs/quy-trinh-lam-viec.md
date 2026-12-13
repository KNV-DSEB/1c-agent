# Quy trình làm việc với đội agent

Mỗi giai đoạn kết thúc bằng một **cổng kiểm tra**. Không sang giai đoạn sau khi cổng chưa qua.

| Giai đoạn | Slash command | Agent chính | Đầu ra | Cổng kiểm tra |
|---|---|---|---|---|
| 0. Môi trường | — | (bạn) | 1C cài xong, `00-check-env.ps1` xanh, có `reference/samples/` | Mẫu XML đã xuất từ nền tảng của đội |
| 1. Chọn doanh nghiệp | `/chon-doanh-nghiep` | business-analyst | `docs/design/business-spec.md`, `processes.md` | Đội chốt doanh nghiệp, quy mô, bộ phận, 3–5 vấn đề quản trị |
| 2. Thiết kế | `/thiet-ke` | metadata-architect, report-designer, roles-security | `metadata-plan.md`, `reports-plan.md`, `roles-matrix.md`, `seed-plan.md` | qa-reviewer duyệt thiết kế theo checklist B, D, E |
| 3. Xây dựng | `/xay-dung <đối tượng>` | metadata-architect → bsl-developer | XML + BSL trong `src/cf` | `check_solution.py` sạch, `load-config.ps1` thành công |
| 4. Dữ liệu + user | (trong `/xay-dung`) | data-seeder, roles-security | `data/seed/*`, module `DemoDataServer` | `record-counts.txt` đủ ≥5 mỗi Catalog/Document |
| 5. Build + kiểm thử | `/build`, `/kiem-tra` | qa-reviewer | `dist/*.dt`, biên bản kiểm thử | Checklist A–F đạt; đăng nhập từng user thử kịch bản |
| 6. Thuyết minh | `/thuyet-minh` | doc-writer | `report/thuyet-minh.md`, ảnh chụp | Checklist G đạt; mọi tính năng trong PDF có ảnh từ `.dt` |
| 7. Đóng gói | `/dong-goi` | qa-reviewer | `dist/<Doi>_<Ten>.dt`, `.pdf` | `verify-dt.ps1` khôi phục được vào IB trống |

## Xây dựng theo lát cắt dọc (khuyến nghị)

Đừng dựng hết Catalog rồi mới đến Document. Làm **một quy trình trọn vẹn** trước:
Catalog cần cho quy trình → Document → ghi sổ vào register → báo cáo đọc register → vai trò → dữ liệu mẫu → build.
Khi lát đầu chạy được, lặp lại cho quy trình tiếp theo. Nhờ vậy lúc nào cũng có một `.dt` nộp được.

## Vòng lặp chuẩn khi thêm một đối tượng

1. `metadata-architect` nhân bản từ mẫu: `python scripts/tools/clone_object.py ...`
2. Sửa thuộc tính, tabular section, form trong XML (sinh UUID bằng `new_uuid.py`).
3. `bsl-developer` viết module.
4. `python scripts/tools/check_solution.py` → `scripts/load-config.ps1` → `scripts/check-config.ps1`.
5. Lỗi → đọc `dist/logs/` → sửa → lặp lại. Mở Designer xem trực quan nếu cần.
6. `git commit` khi build xanh.

## Phần việc chỉ người làm được

- Cài nền tảng 1C, tạo infobase mẫu và xuất mẫu XML lần đầu (xem `docs/cai-dat-1c.md`).
- Chụp màn hình cho PDF (agent chỉ dẫn từng ảnh cần chụp).
- Đăng nhập thử từng tài khoản và xác nhận quyền.
- Chốt doanh nghiệp, đọc lại PDF, nộp bài.
