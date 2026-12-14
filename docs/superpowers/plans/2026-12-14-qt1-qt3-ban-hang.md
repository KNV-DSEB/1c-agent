# Lát cắt QT1 + QT3 (Bảng giá, Bán hàng – lắp đặt) — Kế hoạch dựng

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Nối tiếp lát QT2: bảng giá theo ngày, khách hàng, báo giá có duyệt chiết khấu, đơn hàng, phiếu xuất kho,
biên bản nghiệm thu tạo thẻ thiết bị và ghi công nợ, doanh thu, mốc thay lõi; R2 có nhu cầu lõi; vai trò Kinh doanh,
Kỹ thuật, Giám đốc.

**Architecture:** Như lát QT2: clone từ `reference/samples/cf`, seed và tự kiểm khi build. Logic quyết định trạng thái
báo giá tách thành hàm thuần trong manager module để tự kiểm được cả nhánh "không có quyền duyệt" (seed chạy dưới
Admin có FullRights).

**Tech Stack:** 1C:Enterprise 8.3.27 học tập, compat 8.3.22, BSL English, managed forms, SKD; PowerShell, Python 3.11.

**Spec:** `docs/design/metadata-plan.md`, `docs/design/seed-plan.md`, `docs/design/roles-matrix.md`,
`docs/design/reports-plan.md`, `docs/design/processes.md` (QT1, QT3).

## Global Constraints

- Tên metadata tiếng Anh PascalCase; Synonym tiếng Việt có dấu; XML luôn clone rồi sửa (CLAUDE.md).
- `CompatibilityMode` `Version8_3_22`; `LineNumberLength` 5 (clone_object tự đặt, check_solution kiểm).
- `DescriptionLength`: `Customers` 100; `InstalledEquipment` 150; Catalog khác 50.
- Chứng từ ghi sổ: `BeforeWrite` gọi `CheckFilling()` khi `WriteMode = DocumentWriteMode.Posting` (bỏ qua khi
  `DataExchange.Load`) vì ghi sổ bằng code không tự chạy `FillCheckProcessing`; Post/Unpost in privileged mode;
  `RegisterRecords.X.Add()` + `RecordType` (Turnovers không có RecordType); `.Write = True`.
- `Filling(FillingData, FillingText, StandardProcessing)` — 3 tham số.
- Code theo các khối trong metadata-plan "Code"; lệch thì cập nhật khối đó trong cùng commit.
- Giờ chứng từ seed: phiếu nhập 08:00, báo giá 09:00, đơn hàng 09:30, phiếu xuất 08:30, nghiệm thu 10:00.
- Tự kiểm: mọi kiểm "phải bị chặn" dùng `WriteFailsWith` với cụm thông báo đúng; không để lại dữ liệu.
- check_solution: từ Task 2 không còn lỗi nào, chỉ cảnh báo.
- Commit trên `design/nuoc-sach-hp`, `-c user.name=KNV -c user.email=knv@local`, không push, không commit `dist/`.

## Review Focus

1. Nhân viên không có quyền duyệt sửa báo giá đã duyệt → về Chờ duyệt (Task 3, `Quote_EditResetsApproval`).
2. Báo giá chiết khấu vượt ngưỡng chưa duyệt → không ghi được đơn hàng (Task 3, `SO_BlockedByPending`).
3. Xuất quá tồn và xuất lần hai cho cùng đơn → bị chặn (Task 4, `GI_OverStock`, `GI_SecondForOrder`).
4. Đơn 2 máy cùng model → biên bản 2 dòng số lượng 1, tổng tiền khớp đơn (Task 4, `IA_SplitUnits`).
5. Mốc lõi đầu tiên đúng ngày: máy Anh Hải GAC hạn 20/12/2026 (Task 4, `FR_Hai_GAC_20Dec`).

---

### Task 1: Tách khung tự kiểm, hỗ trợ quyền cấp cấu hình

**Files:**
- Create: CommonModule `SelfCheckServer` (Server) — chuyển `AddCheck`, `WriteFails`, `WriteFailsWith`, `ReportTable`, `R2Runs`, `RunChecks`, `StockQuantity` từ `DemoDataServer` sang; hàm seed cần dùng (`ItemRef`, `EmployeeRef`, `SupplierRef`, `SalePrice`, `NewEquipment`, `NewReceipt`) đổi thành Export trong `DemoDataServer`
- Modify: `DemoDataServer.WriteRecordCounts` gọi `SelfCheckServer.RunChecks(Text)`; template mới `scripts/tools/templates/SelfCheckServer.bsl` (chỉ phần khung), `init_src.py` tạo module này
- Modify: `scripts/tools/set_role_rights.py` hỗ trợ `--object Configuration` (tên quyền kiểm theo khối Configuration của FullRights)

**Interfaces:** Produces `SelfCheckServer.RunChecks(Text)` và các hàm kiểm như cũ; các hàm seed trên là Export của `DemoDataServer`.

- [ ] **Step 1:** Di chuyển, build. Expected: đúng 13 Check PASS như trước, check_solution không thêm lỗi.
- [ ] **Step 2:** Chạy `set_role_rights.py --object Configuration` lại cho `SystemAdministrator` và `InteractiveOpenExtReportsAndDataProcessors` với đúng danh sách hiện có → `git diff` Rights.xml rỗng.
- [ ] **Step 3:** Commit `"Tách SelfCheckServer; set_role_rights hỗ trợ quyền cấp cấu hình"`.

### Task 2: QT1 — tham số, bảng giá, khách hàng

**Files:**
- Create: Constant `DiscountApprovalThreshold` (Number 5,2), `DueWarningDays` (Number 3,0); CommonForm `ConstantsForm` (form tham số hai trường); IR `ItemPrices` (clone `SampleInfoRegister`: Day, Independent, dimension `Item`, resource `Price` 15,2 FillChecking ShowError); Enum `CustomerTypes`; Catalog `CustomerSegments`, `ServiceAreas`, `Customers` (thuộc tính đúng metadata-plan, `Manager` → Employees); Subsystem `SalesArea` ("Kinh doanh"): Customers, CustomerSegments, ItemPrices; `Management` thêm ItemPrices, ConstantsForm, ServiceAreas
- Modify: `ServiceServer` thêm `GetPrice(Item, PriceDate)` đúng metadata-plan
- Modify: seed — Constants (10, 14), `ItemPrices` 40 bản ghi từ `SalePrice` (Period 01/06/2026 và 01/11/2026), CustomerSegments 5, ServiceAreas 6, Customers 8 đúng seed-plan

**Interfaces:** Produces `ServiceServer.GetPrice(Item, PriceDate) -> Number`; `DemoDataServer.CustomerRef(Description)` Export.

- [ ] **Step 1:** Kiểm trước: `Price_PP_Jun_120000` (`GetPrice(PP, 2026-06-15)` = 120000), `Price_PP_Nov_130000` (`2026-11-05` = 130000), `Price_None_0` (`GetPrice(PP, 2026-05-01)` = 0), `Const_Threshold_10`, `Customers_8`. Build → FAIL.
- [ ] **Step 2:** Làm; build. Expected: 5 Check mới PASS; `InformationRegister.ItemPrices 40`; check_solution không còn lỗi "Information register".
- [ ] **Step 3:** Commit `"QT1: tham số, bảng giá theo ngày, khách hàng"`.

### Task 3: QT3 phần 1 — báo giá có duyệt, đơn hàng

**Files:**
- Create: Enum `QuotationStatuses`; Document `Quotation` (Posting Deny; header, TS `Lines` đúng metadata-plan; cột Price/Amount, trường Status chỉ đọc; lệnh Approve/Reject) + ObjectModule + form module đúng metadata-plan; Document `SalesOrder` (Posting Deny; `Quotation` ShowError; BasedOn Quotation; bảng `Lines` trên form chỉ đọc) + ObjectModule; Role `ApproveQuotations` (không quyền đối tượng)
- Create: `Documents/Quotation/Ext/ManagerModule.bsl` — `Function NextStatus(OldStatus, RequestedStatus, NeedsApproval, IsApprover) Export` trả trạng thái mới, hoặc `Undefined` nếu chuyển trạng thái bị cấm; `Quotation.BeforeWrite` dùng hàm này (cập nhật khối metadata-plan)
- Modify: subsystem `SalesArea` thêm Quotation, SalesOrder; seed 8 báo giá + 6 đơn hàng theo seed-plan (An Tâm CK 12% Đã duyệt, Minh Phát CK 20% Từ chối, Chị Hằng Nháp)

**Interfaces:** Consumes `ServiceServer.GetPrice`, `CustomerRef`. Produces `Documents.Quotation.NextStatus(...)`; `DemoDataServer.OrderRef(CustomerDescription)` Export.

- [ ] **Step 1:** Kiểm trước:
  - `Quote_PriceAuto` (báo giá ngày 2026-06-15, dòng PP số lượng 2 → sau Write: Price 120000, Amount 240000; giao dịch rollback),
  - `Quote_EditResetsApproval` (`NextStatus(Approved, Approved, True, False)` = PendingApproval),
  - `Quote_NonApproverCannotApprove` (`NextStatus(Draft, Approved, True, False)` = Undefined),
  - `Quote_ApproverPending` (`NextStatus(Draft, Draft, True, True)` = PendingApproval),
  - `SO_BlockedByPending` (đơn hàng trỏ báo giá CK 15% ở Chờ duyệt → `WriteFailsWith(..., "chưa được Giám đốc duyệt")`),
  - `Quote_Count_8`, `SO_Count_6`. Build → FAIL.
- [ ] **Step 2:** Làm; build. Expected: Check mới PASS; `Document.Quotation 8`, `Document.SalesOrder 6`.
- [ ] **Step 3:** Commit `"QT3: báo giá có duyệt chiết khấu, đơn hàng"`.

### Task 4: QT3 phần 2 — xuất kho, nghiệm thu, công nợ, doanh thu, mốc lõi

**Files:**
- Create: Enum `RevenueStreams`; Catalog `InstalledEquipment` (Owner Customers); IR `FilterReplacements` (RecorderPosition, subordinate to recorder `InstallationAcceptance`; `MaintenanceOrder` thêm ở lát sau); AR `CustomerSettlements` (Balance; `DebtDocument` kiểu DocumentRef.InstallationAcceptance, thêm MaintenanceOrder ở lát sau), AR `Sales` (Turnovers; RevenueStream, Customer, Item; Quantity, Amount); Document `GoodsIssue` (BasedOn SalesOrder), `InstallationAcceptance` (BasedOn GoodsIssue; TS có `SerialNumber`, `Equipment`) + ObjectModule + form module nút "Tạo thẻ thiết bị", đúng metadata-plan
- Modify: `PostingServer` thêm `OtherPostedExists`. `HasPostedReceipts` và các nhánh kiểm phiếu thu trong `InstallationAcceptance` để lát QT5 (khi có CashReceipt) — ghi `// TODO(QT5)` tại chỗ
- Modify: subsystem `Warehouse` thêm SalesOrder (xem), GoodsIssue; tạo subsystem `Technical` ("Kỹ thuật"): InstalledEquipment, GoodsIssue (xem), InstallationAcceptance, R2; seed 6 phiếu xuất + 6 biên bản (thẻ thiết bị serial `HP-2026-0001`…) đúng seed-plan (KTV Nam/Tùng xen kẽ), ghi sổ theo ngày

**Interfaces:** Consumes `OrderRef`, `ItemRef`, `CustomerRef`. Produces `AccumulationRegisters.CustomerSettlements`, `Sales`, `InformationRegisters.FilterReplacements`; `DemoDataServer.AcceptanceRef(CustomerDescription)`, `EquipmentRef(Serial)` Export.

- [ ] **Step 1:** Kiểm trước:
  - `GI_OverStock` (phiếu xuất 10 máy RO 9 lõi → "Không đủ tồn kho"),
  - `GI_SecondForOrder` (phiếu xuất thứ hai cho đơn Anh Hải → "đã có phiếu xuất kho"),
  - `IA_NoEquipment` (biên bản có dòng máy chưa có thẻ → "chưa có thẻ thiết bị"),
  - `IA_SplitUnits` (trong giao dịch rollback: đơn 2 máy RO 9 lõi → phiếu xuất → `Fill` biên bản → 2 dòng số lượng 1, tổng Amount = Amount dòng đơn),
  - `FR_Hai_GAC_20Dec` (lát cắt cuối máy Anh Hải, lõi GAC → NextDueDate = 20/12/2026),
  - `CS_BienXanh_Open` (số dư CustomerSettlements của biên bản Biển Xanh = Total),
  - `Stock_RO9_5`, `Stock_5050_0`,
  - `Sales_Jun_Positive` (doanh thu `EquipmentSales` tháng 6 > 0). Build → FAIL.
- [ ] **Step 2:** Làm; build. Expected: Check mới PASS; GoodsIssue 6, InstallationAcceptance 6, InstalledEquipment 6.
- [ ] **Step 3:** Commit `"QT3: xuất kho, nghiệm thu, công nợ, doanh thu, mốc thay lõi"`.

### Task 5: R2 đầy đủ, vai trò và tài khoản của lát

**Files:**
- Modify: Report `StockAndFilterDemand` — thêm `Demand30`, `Remaining` đúng truy vấn R2 của reports-plan; tô đỏ `Remaining < 0`
- Create: Role `Sales`, `Technician`, `TechLead`, `Director` (clone SampleRole, setForNewObjects=false); quyền cho mọi đối tượng hiện có đúng roles-matrix (`set_role_rights.py`, cả `--object Configuration`); `Warehouse`, `Accountant` bổ sung quyền cho đối tượng mới đúng roles-matrix; `ApproveQuotations` không quyền đối tượng; `sync_full_rights.py`
- Modify: users GiamDoc (`Director;ApproveQuotations`), KinhDoanh (`Sales`), TruongKyThuat (`TechLead`), KyThuatVien (`Technician`) đúng `data/seed/users.csv`

- [ ] **Step 1:** Kiểm trước: `R2_CTO_Short` (dòng CTO `Remaining` = −1 khi ReportDate = 2026-12-15), `Role_Technician_NoPostIA`, `Role_TechLead_PostIA` (InteractivePosting và InteractiveUndoPosting), `Role_Sales_NoGI` (không Read GoodsIssue), `Role_Director_EditPrices` (Update ItemPrices), `Role_Accountant_NoUpdateGR`. Build → FAIL.
- [ ] **Step 2:** Làm; build. Expected: mọi Check PASS; 7 user NO_PASSWORD phủ 10 vai trò; check_solution không lỗi.
- [ ] **Step 3 (người làm, gom cuối):** KinhDoanh lập báo giá CK 15% (T4–T6), GiamDoc duyệt (T7), KyThuatVien lập biên bản (T8, T16, T21), ThuKho tạo phiếu xuất từ đơn hàng (T20).
- [ ] **Step 4:** Commit `"QT1/QT3: R2 nhu cầu lõi, vai trò Kinh doanh, Kỹ thuật, Giám đốc"`.
