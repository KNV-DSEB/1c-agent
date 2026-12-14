# Kế hoạch báo cáo (→ PDF mục 4.5)

> Bản sửa vòng 2, 2026-12-14. Mỗi báo cáo là Report + Data Composition Schema (SKD), có tham số `ReportDate` với
> biểu thức `CurrentDate()` để BTC mở ngày nào cũng ra đúng.

| Mã | Tên báo cáo | Nhóm | Dành cho (vai trò) | Câu hỏi trả lời | Nguồn dữ liệu | Tham số/lọc | Dạng hiển thị |
|---|---|---|---|---|---|---|---|
| R1 | Thiết bị sắp đến hạn thay lõi | Tác nghiệp | `Sales`, `Technician`, `TechLead`, `Director` | Khách nào, máy nào, lõi nào quá hạn hoặc đến hạn trong số ngày cảnh báo, ở khu vực nào? | IR `FilterReplacements.SliceLast` + Constant `DueWarningDays` | `ReportDate`; lọc `ServiceArea` | Bảng nhóm Khu vực → Khách; tô đỏ `DaysLeft < 0` |
| R2 | Tồn kho và nhu cầu lõi 30 ngày | Tác nghiệp | `Warehouse`, `Technician`, `TechLead`, `Director` | Kho còn bao nhiêu, 30 ngày tới cần bao nhiêu lõi, thiếu bao nhiêu? | AR `Stock.Balance` + IR `FilterReplacements.SliceLast` | `ReportDate` | Bảng; tô đỏ `Remaining < 0` |
| R3 | Công nợ khách hàng theo chứng từ | Tác nghiệp | `Accountant`, `Sales`, `Director` | Khách nào còn nợ, nợ từ chứng từ nào, hạn khi nào, quá hạn bao nhiêu ngày? | AR `CustomerSettlements.Balance` | `ReportDate`; lọc `Manager` (nhân viên phụ trách), `Customer` | Bảng nhóm Khách → Chứng từ; tô đỏ `DaysOverdue > 0` |
| R6 | Lịch bảo trì của kỹ thuật viên | Tác nghiệp | `Technician`, `TechLead`, `Warehouse`, `Director` | Ngày nào, kỹ thuật viên nào đi bảo trì khách nào, khu vực nào, cần soạn lõi gì? | Document `MaintenanceOrder` (Planned) | lọc `Technician` | Bảng nhóm Ngày → Kỹ thuật viên; tô đỏ việc đã quá ngày hẹn mà chưa hoàn thành (trễ) |
| R4 | Doanh thu theo mảng theo tháng | Quản trị | `Director` | Doanh thu bán thiết bị, lắp đặt, bảo trì từng tháng thế nào, nhóm khách nào đóng góp nhiều? | AR `Sales.Turnovers` (Month) | `BeginOfPeriod`, `EndOfPeriod` (mặc định năm hiện tại) | Bảng chéo Tháng × Mảng + biểu đồ cột chồng (trục Tháng, series Mảng) |
| R5 | Công nợ theo tuổi nợ và xếp hạng khách | Quản trị | `Director` | Bao nhiêu tiền quá hạn theo từng nhóm tuổi nợ, khách nào mang lại doanh thu lớn nhất và đang nợ bao nhiêu? | AR `CustomerSettlements.Balance` + AR `Sales.Turnovers` | `ReportDate`, `BeginOfPeriod`, `EndOfPeriod` | Bảng khách sắp giảm theo doanh thu, cột theo nhóm tuổi nợ |

Đã kiểm khi nạp SKD (nền tảng 8.3.27, build sạch, tự kiểm PASS): biểu thức `CurrentDate()` của tham số chạy được;
`DATEADD` nhận đối số thứ ba là trường `C.Value`; nối chéo bằng dấu phẩy với bảng `Constant.DueWarningDays` chạy được
(không cần truy vấn lồng). Tên bảng là `Constant.DueWarningDays`, không phải `Constants`.

Đủ hai nhóm của đề (mục 5.3): 4 tác nghiệp (Kinh doanh, Kỹ thuật, Kho, Kế toán mỗi bộ phận có ít nhất 1), 2 quản trị
cho Giám đốc. Dữ liệu mẫu (`seed-plan.md`) làm mỗi báo cáo có dòng ý nghĩa trong tuần chấm 15–22/12/2026.

## Truy vấn

### R1

```
SELECT
	FR.Equipment.Owner AS Customer,
	FR.Equipment.Owner.ServiceArea AS ServiceArea,
	FR.Equipment AS Equipment,
	FR.Filter AS Filter,
	FR.Period AS LastReplacement,
	FR.NextDueDate AS NextDueDate,
	DATEDIFF(&ReportDate, FR.NextDueDate, DAY) AS DaysLeft
FROM
	InformationRegister.FilterReplacements.SliceLast(ENDOFPERIOD(&ReportDate, DAY), ) AS FR,
	Constant.DueWarningDays AS C
WHERE
	FR.NextDueDate <= DATEADD(&ReportDate, DAY, C.Value)
```

Số ngày cảnh báo đọc thẳng từ Constant `DueWarningDays` (bảng `Constant.DueWarningDays`, trường `Value`), nên Giám đốc đổi
tham số là báo cáo đổi theo. Mốc `ENDOFPERIOD(&ReportDate, DAY)` để bản ghi thay lõi cùng ngày báo cáo được tính.

### R2

```
SELECT
	Items.Ref AS Item,
	ISNULL(S.QuantityBalance, 0) AS InStock,
	ISNULL(D.Demand, 0) AS Demand30,
	ISNULL(S.QuantityBalance, 0) - ISNULL(D.Demand, 0) AS Remaining
FROM
	Catalog.Items AS Items
		LEFT JOIN AccumulationRegister.Stock.Balance(ENDOFPERIOD(&ReportDate, DAY), ) AS S
		ON S.Item = Items.Ref
		LEFT JOIN (SELECT
			FR.Filter AS Filter,
			COUNT(*) AS Demand
		FROM
			InformationRegister.FilterReplacements.SliceLast(ENDOFPERIOD(&ReportDate, DAY), ) AS FR
		WHERE
			FR.NextDueDate <= DATEADD(&ReportDate, DAY, 30)
		GROUP BY
			FR.Filter) AS D
		ON D.Filter = Items.Ref
WHERE
	NOT Items.IsFolder
	AND Items.ItemType <> VALUE(Enum.ItemTypes.Service)
```

### R3

```
SELECT
	CS.Customer AS Customer,
	CS.Customer.Manager AS Manager,
	CS.DebtDocument AS DebtDocument,
	CS.DebtDocument.PaymentDueDate AS DueDate,
	CS.AmountBalance AS Outstanding,
	CASE
		WHEN CS.DebtDocument.PaymentDueDate < BEGINOFPERIOD(&ReportDate, DAY)
			THEN DATEDIFF(CS.DebtDocument.PaymentDueDate, BEGINOFPERIOD(&ReportDate, DAY), DAY)
		ELSE 0
	END AS DaysOverdue
FROM
	AccumulationRegister.CustomerSettlements.Balance(ENDOFPERIOD(&ReportDate, DAY), ) AS CS
WHERE
	CS.AmountBalance > 0
```

`WHERE CS.AmountBalance > 0` bỏ chứng từ đã thu đủ (số dư 0). Mốc số dư `ENDOFPERIOD(&ReportDate, DAY)` để phiếu thu trong ngày báo cáo được tính.
`CS.DebtDocument.PaymentDueDate` đọc được vì cả hai loại chứng từ nợ đều có thuộc tính cùng tên. So sánh với đầu ngày
báo cáo (`BEGINOFPERIOD`) để khoản đến hạn đúng hôm nay chưa tính là quá hạn.

### R4

```
SELECT
	S.Period AS Month,
	S.RevenueStream AS RevenueStream,
	S.Customer.Segment AS Segment,
	S.AmountTurnover AS Revenue
FROM
	AccumulationRegister.Sales.Turnovers(&BeginOfPeriod, ENDOFPERIOD(&EndOfPeriod, DAY), Month, ) AS S
```

### R5

Một bộ dữ liệu: mỗi khách một dòng, doanh thu kỳ và số còn nợ chia theo nhóm tuổi nợ. Sắp giảm theo `Revenue`.

```
SELECT
	Customers.Ref AS Customer,
	ISNULL(R.Revenue, 0) AS Revenue,
	ISNULL(D.Outstanding, 0) AS Outstanding,
	ISNULL(D.NotDue, 0) AS NotDue,
	ISNULL(D.Overdue1To30, 0) AS Overdue1To30,
	ISNULL(D.Overdue31To60, 0) AS Overdue31To60,
	ISNULL(D.OverdueOver60, 0) AS OverdueOver60
FROM
	Catalog.Customers AS Customers
		LEFT JOIN (SELECT
			S.Customer AS Customer,
			SUM(S.AmountTurnover) AS Revenue
		FROM
			AccumulationRegister.Sales.Turnovers(&BeginOfPeriod, &EndOfPeriod, , ) AS S
		GROUP BY
			S.Customer) AS R
		ON R.Customer = Customers.Ref
		LEFT JOIN (SELECT
			CS.Customer AS Customer,
			SUM(CS.AmountBalance) AS Outstanding,
			SUM(CASE WHEN CS.DebtDocument.PaymentDueDate >= BEGINOFPERIOD(&ReportDate, DAY) THEN CS.AmountBalance ELSE 0 END) AS NotDue,
			SUM(CASE WHEN CS.DebtDocument.PaymentDueDate < BEGINOFPERIOD(&ReportDate, DAY)
					AND DATEDIFF(CS.DebtDocument.PaymentDueDate, BEGINOFPERIOD(&ReportDate, DAY), DAY) <= 30 THEN CS.AmountBalance ELSE 0 END) AS Overdue1To30,
			SUM(CASE WHEN DATEDIFF(CS.DebtDocument.PaymentDueDate, BEGINOFPERIOD(&ReportDate, DAY), DAY) BETWEEN 31 AND 60 THEN CS.AmountBalance ELSE 0 END) AS Overdue31To60,
			SUM(CASE WHEN DATEDIFF(CS.DebtDocument.PaymentDueDate, BEGINOFPERIOD(&ReportDate, DAY), DAY) > 60 THEN CS.AmountBalance ELSE 0 END) AS OverdueOver60
		FROM
			AccumulationRegister.CustomerSettlements.Balance(&ReportDate, ) AS CS
		GROUP BY
			CS.Customer) AS D
		ON D.Customer = Customers.Ref
WHERE
	(ISNULL(R.Revenue, 0) > 0 OR ISNULL(D.Outstanding, 0) <> 0)
```

### R6

```
SELECT
	Customers.Ref AS Customer,
	ISNULL(R.Revenue, 0) AS Revenue,
	ISNULL(D.Outstanding, 0) AS Outstanding,
	ISNULL(D.NotDue, 0) AS NotDue,
	ISNULL(D.Overdue1To30, 0) AS Overdue1To30,
	ISNULL(D.Overdue31To60, 0) AS Overdue31To60,
	ISNULL(D.OverdueOver60, 0) AS OverdueOver60
FROM
	Catalog.Customers AS Customers
		LEFT JOIN (SELECT
			S.Customer AS Customer,
			SUM(S.AmountTurnover) AS Revenue
		FROM
			AccumulationRegister.Sales.Turnovers(&BeginOfPeriod, ENDOFPERIOD(&EndOfPeriod, DAY), , ) AS S
		GROUP BY
			S.Customer) AS R
		ON R.Customer = Customers.Ref
		LEFT JOIN (SELECT
			CS.Customer AS Customer,
			SUM(CS.AmountBalance) AS Outstanding,
			SUM(CASE WHEN CS.DebtDocument.PaymentDueDate >= BEGINOFPERIOD(&ReportDate, DAY) THEN CS.AmountBalance ELSE 0 END) AS NotDue,
			SUM(CASE WHEN CS.DebtDocument.PaymentDueDate < BEGINOFPERIOD(&ReportDate, DAY)
					AND DATEDIFF(CS.DebtDocument.PaymentDueDate, BEGINOFPERIOD(&ReportDate, DAY), DAY) <= 30 THEN CS.AmountBalance ELSE 0 END) AS Overdue1To30,
			SUM(CASE WHEN DATEDIFF(CS.DebtDocument.PaymentDueDate, BEGINOFPERIOD(&ReportDate, DAY), DAY) BETWEEN 31 AND 60 THEN CS.AmountBalance ELSE 0 END) AS Overdue31To60,
			SUM(CASE WHEN DATEDIFF(CS.DebtDocument.PaymentDueDate, BEGINOFPERIOD(&ReportDate, DAY), DAY) > 60 THEN CS.AmountBalance ELSE 0 END) AS OverdueOver60
		FROM
			AccumulationRegister.CustomerSettlements.Balance(ENDOFPERIOD(&ReportDate, DAY), ) AS CS
		GROUP BY
			CS.Customer) AS D
		ON D.Customer = Customers.Ref
WHERE
	(ISNULL(R.Revenue, 0) > 0 OR ISNULL(D.Outstanding, 0) <> 0)
```

Cột `IsLate` (trễ hẹn) so `PlannedDate` với đầu ngày `&ReportDate` (mặc định `CurrentDate()`); báo cáo tô đỏ khi `IsLate = TRUE`.
Không lọc theo ngày: kỹ thuật viên lọc `Technician` trong cài đặt người dùng.

## Quyền đọc cần cho từng báo cáo

Báo cáo chạy dưới quyền người mở, nên vai trò phải có Read trên mọi bảng truy vấn đọc (đã đưa vào `roles-matrix.md`):

| Báo cáo | Cần Read |
|---|---|
| R1 | `FilterReplacements`, Constant `DueWarningDays`, `InstalledEquipment`, `Customers`, `ServiceAreas`, `Items` |
| R2 | `Items`, `Stock`, `FilterReplacements` |
| R3 | `CustomerSettlements`, `Customers`, `Employees`, `InstallationAcceptance`, `MaintenanceOrder` |
| R4 | `Sales`, `Customers`, `CustomerSegments` |
| R5 | `Customers`, `Sales`, `CustomerSettlements`, `InstallationAcceptance`, `MaintenanceOrder` |
| R6 | `MaintenanceOrder`, `Employees`, `Customers`, `ServiceAreas`, `InstalledEquipment` |
