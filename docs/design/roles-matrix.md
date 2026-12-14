# Ma trận phân quyền (→ PDF mục 4.6)

> Bản sửa vòng 2, 2026-12-14. 10 vai trò. Nguyên tắc: mặc định mọi thứ bị cấm; không vai trò nào có Interactive delete
> (chỉ đánh dấu xóa); không vai trò nào có quyền ghi register (5 chứng từ ghi sổ và hủy ghi sổ ở chế độ đặc quyền);
> mỗi vai trò có View với phân hệ của mình. "Xem" ở register = Read (cần để báo cáo chạy).

Ký hiệu (tên quyền đúng như trong mẫu `reference/samples/cf/Roles/FullRights`):

- **R** = Read, View.
- **IU** với Catalog/Document = Insert, Update, InteractiveInsert, Edit, InteractiveSetDeletionMark,
  InteractiveClearDeletionMark, InputByString. **IU** với Information register = Update, Edit (register không có
  quyền Insert).
- **U** = Update, Edit.
- **P** = Posting, UndoPosting, InteractivePosting, InteractivePostingRegular, InteractiveUndoPosting,
  InteractiveChangeOfPosted (thiếu các quyền Interactive* thì không có nút Ghi sổ).
- — = không có.

## Vai trò công việc

| Đối tượng \ Vai trò | Sales | Technician | TechLead | Warehouse | Accountant | Director |
|---|---|---|---|---|---|---|
| Customers, CustomerSegments, ServiceAreas | R IU | R | R | R | R | R IU |
| Items, Units, Suppliers | R | R | R | R IU | R | R IU |
| Employees, Departments | R | R | R | R | R | R |
| InstalledEquipment | R | R IU | R IU | R | R | R |
| IR ItemPrices | R | R | R | R | R | R IU |
| Quotation | R IU | R | R | — | — | R U (duyệt) |
| SalesOrder | R IU | R | R | R | — | R U |
| GoodsReceipt | — | — | — | R IU P | R | R |
| GoodsIssue | — | R | R | R IU P | — | R |
| InstallationAcceptance | R | R IU | R IU P | — | R | R |
| MaintenanceOrder | R | R IU | R IU P | R | R | R |
| CashReceipt | — | — | — | — | R IU P | R |
| AR Stock | — | R | R | R | — | R |
| IR FilterReplacements | R | R | R | R | — | R |
| AR CustomerSettlements | R | — | — | — | R | R |
| AR Sales | — | — | — | — | — | R |
| Constants | R | R | R | R | R | R U |
| Báo cáo | R1, R3 | R1, R2, R6 | R1, R2, R6 | R2, R6 | R3 | R1–R6 |
| Phân hệ (View) | Kinh doanh | Kỹ thuật | Kỹ thuật | Kho | Kế toán | Tất cả 5 |
| SystemSettings (xử lý) | — | — | — | — | — | R U |

Cách đọc hàng "SystemSettings (xử lý)" = "R U" của Giám đốc: xử lý `SystemSettings` được quyền Use, View (xử lý không có
Read/Update); phần "U" nằm ở hai hằng số `DiscountApprovalThreshold` và `DueWarningDays`, Giám đốc có Read, View, Update,
Edit (hàng Constants "R U"). Vai trò công việc khác chỉ Read, View trên hằng số.

Đường vào giao diện cho mỗi bước "tạo dựa trên" (chứng từ gốc nằm trong phân hệ của người lập, xem `metadata-plan.md`):
Kho thấy `SalesOrder` → tạo `GoodsIssue`; Kỹ thuật thấy `GoodsIssue` → tạo `InstallationAcceptance`, thấy
`InstalledEquipment` → tạo `MaintenanceOrder`; Kế toán thấy `InstallationAcceptance`, `MaintenanceOrder` → tạo
`CashReceipt`. Kỹ thuật viên xem tồn kho qua R2.

Quyền cấp cấu hình của mọi vai trò công việc: ThinClient, MainWindowModeNormal, Output, SaveUserData.

Ghi chú quyền đọc phục vụ code chạy không đặc quyền (`Filling`, `BeforeWrite`, `FillCheckProcessing`):

- Technician/TechLead đọc `GoodsIssue`, `SalesOrder` (lập biên bản), `FilterReplacements`, `ItemPrices`, Constant (lập
  phiếu bảo trì).
- Sales đọc `ItemPrices`, Constant (báo giá tính giá và ngưỡng duyệt).
- Accountant đọc `CustomerSettlements`, `InstallationAcceptance`, `MaintenanceOrder` (phiếu thu tự điền số còn nợ).
- Warehouse đọc `SalesOrder` (phiếu xuất dựa trên đơn hàng), `MaintenanceOrder`, `InstalledEquipment` (R6, soạn lõi).
- `UndoPosting` chạy ở chế độ đặc quyền, nên TechLead không cần Read `CashReceipt` để kiểm tra phiếu thu.

## Vai trò cờ và vai trò quản trị

| Vai trò | Quyền | Ghi chú |
|---|---|---|
| `ApproveQuotations` | Không có quyền đối tượng | Code kiểm tra `IsInRole("ApproveQuotations")` để cho chuyển báo giá sang Đã duyệt/Từ chối và hiện lệnh Duyệt/Từ chối |
| `FullRights` (FullAccess) | Toàn quyền trên mọi đối tượng (`sync_full_rights.py`), mọi quyền cấp cấu hình gồm Administration | Quản trị viên của đề (mục 5.4) |
| `SystemAdministrator` | Cấp cấu hình: Administration, DataAdministration, UpdateDataBaseConfiguration, ExclusiveMode, ActiveUsers, EventLog, ThinClient, MainWindowModeNormal, Output, SaveUserData | Theo webinar; không có quyền dữ liệu nghiệp vụ |
| `InteractiveOpenExtReportsAndDataProcessors` | Cấp cấu hình: InteractiveOpenExtDataProcessors, InteractiveOpenExtReports | Theo webinar; tên quyền đã đối chiếu với mẫu `reference/samples/cf/Roles/FullRights` |

Vai trò mặc định của cấu hình (Default roles): `FullRights`, `SystemAdministrator`.

## Tài khoản (không mật khẩu, bật "Hiển thị trong danh sách chọn")

Nguồn cho build: `data/seed/users.csv`. Mỗi vai trò có ít nhất 1 tài khoản (đề mục 5.4).

| Tên đăng nhập | Họ tên hiển thị | Vai trò | Gắn nhân viên (`Employees.UserName`) |
|---|---|---|---|
| Admin | Quản trị hệ thống | FullRights, SystemAdministrator, InteractiveOpenExtReportsAndDataProcessors | — |
| GiamDoc | Trần Minh Đức (Giám đốc) | Director, ApproveQuotations | Trần Minh Đức |
| KinhDoanh | Nguyễn Thị Lan (Kinh doanh) | Sales | Nguyễn Thị Lan |
| TruongKyThuat | Vũ Đình Khôi (Trưởng kỹ thuật) | TechLead | Vũ Đình Khôi |
| KyThuatVien | Đỗ Văn Nam (Kỹ thuật viên) | Technician | Đỗ Văn Nam |
| ThuKho | Bùi Thị Mai (Thủ kho) | Warehouse | Bùi Thị Mai |
| KeToan | Đặng Thu Trang (Kế toán) | Accountant | Đặng Thu Trang |

Không gán `Password`. Build kiểm tra `NO_PASSWORD` cho từng tài khoản trong `dist/logs/record-counts.txt`.
