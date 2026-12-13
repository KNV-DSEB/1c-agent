---
name: 1c-reports-dcs
description: Thiết kế báo cáo 1C bằng Data Composition Schema (SKD) - chọn bảng ảo register, viết truy vấn, phân nhóm báo cáo tác nghiệp và quản trị, dựng Report từ mẫu. Dùng khi tạo hoặc sửa báo cáo.
---

# Báo cáo bằng SKD

## Hai nhóm bắt buộc (mục 5.3)

| Nhóm | Người dùng | Đặc điểm | Ví dụ |
|---|---|---|---|
| Tác nghiệp | nhân sự bộ phận | danh sách chi tiết, cần làm gì hôm nay, lọc theo người/bộ phận | Học viên nợ quá hạn; Tồn kho dưới mức tối thiểu; Lịch hẹn trong ngày |
| Quản trị | lãnh đạo | tổng hợp, so sánh kỳ, xu hướng, cơ cấu, KPI | Doanh thu theo tháng × cơ sở; Tỷ lệ chuyển đổi theo nguồn; Top 10 khách |

## Chọn nguồn dữ liệu

- Số dư tại thời điểm: `AccumulationRegister.X.Balance(&Date, <điều kiện>)` → trường `<Resource>Balance`.
- Phát sinh trong kỳ: `AccumulationRegister.X.Turnovers(&BeginOfPeriod, &EndOfPeriod, Month, <điều kiện>)` → `<Resource>Turnover`
  (Balance register còn có `<Resource>Receipt`, `<Resource>Expense`).
- Đầu kỳ, phát sinh, cuối kỳ: `BalanceAndTurnovers(...)`.
- Giá trị hiện hành của Information register: `InformationRegister.X.SliceLast(&Date, )`.
- Danh sách chứng từ: bảng `Document.X` (lọc `Posted = TRUE`).

Trong SKD, khai báo `&BeginOfPeriod`, `&EndOfPeriod` là tham số; dùng `{WHERE ...}` hoặc để người dùng lọc qua Settings.

## Ví dụ truy vấn báo cáo quản trị

```
SELECT
	Turnovers.Branch AS Branch,
	Turnovers.Course AS Course,
	Turnovers.Period AS Period,
	Turnovers.AmountTurnover AS Revenue
FROM
	AccumulationRegister.Sales.Turnovers(&BeginOfPeriod, &EndOfPeriod, Month, ) AS Turnovers
```
Settings: bảng chéo (Rows = Branch, Course; Columns = Period), thêm biểu đồ cột theo Period.

## Dựng Report

1. `python scripts/tools/clone_object.py --type Report --sample SampleReport --name RevenueByMonth --synonym "Doanh thu theo tháng"`
2. Sửa `Reports/RevenueByMonth/Templates/MainDataCompositionSchema/Ext/Template.xml`:
   - `<dataSet>` → `<query>`: thay text truy vấn (escape `&` thành `&amp;`, `<` thành `&lt;`).
   - `<field>` cho từng cột (dataPath, field, title tiếng Việt).
   - `<totalField>` cho cột tổng.
   - `<parameter>` cho kỳ.
   - `<settingsVariant>`: cấu trúc nhóm, lựa chọn trường.
3. Nếu XML quá rối hoặc nạp lỗi: dựng SKD bằng trình thiết kế trong Designer (Open data composition schema), rồi
   `scripts/dump-config.ps1` để lấy XML về. Ghi lại cách làm trong commit.
4. Gắn report vào Subsystem của người dùng và cấp quyền `Use`, `View` trong Role.
5. Kiểm tra trên dữ liệu mẫu: ≥5 dòng ý nghĩa; báo cáo quản trị có ≥ 2 kỳ để so sánh.

## Ghi vào reports-plan.md và PDF

Mỗi báo cáo: Dành cho ai · Trả lời câu hỏi gì · Dùng khi nào · Ảnh chụp (đăng nhập bằng user của vai trò đó).
