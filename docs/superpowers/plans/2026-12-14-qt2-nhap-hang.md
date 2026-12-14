# Lát cắt QT2 (Nhập hàng) — Kế hoạch dựng

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Dựng `src/cf` từ số 0 đến một `.dt` chạy được cho QT2: thủ kho khai báo mã hàng, lập và ghi sổ phiếu nhập,
xem tồn kho; kế toán xem phiếu nhập.

**Architecture:** Cấu hình XML trong `src/cf`, mọi đối tượng nhân bản từ `reference/samples/cf` bằng
`scripts/tools/clone_object.py` rồi sửa. Dữ liệu mẫu và tài khoản nạp bằng `DemoDataServer` khi build. "Test" của 1C là
`scripts/build-all.ps1` + `check_solution.py` + các dòng tự kiểm `Check` do `DemoDataServer` ghi vào
`dist/logs/record-counts.txt` (chạy trong giao dịch rồi rollback, không để lại dữ liệu).

**Tech Stack:** 1C:Enterprise 8.3.27 bản học tập (`1cv8t.exe`), XML định dạng 2.20, BSL biến thể English, managed
forms, thin client, SKD; PowerShell, Python 3.11 không thư viện ngoài.

**Spec:** `docs/design/metadata-plan.md` (đối tượng, code), `docs/design/seed-plan.md` (dữ liệu),
`docs/design/roles-matrix.md` (quyền), `docs/design/reports-plan.md` (R2), `docs/design/processes.md` (QT2).

## Global Constraints

- Tên metadata tiếng Anh PascalCase; Synonym tiếng Việt có dấu (CLAUDE.md).
- XML không viết tay từ số 0: luôn `clone_object.py` từ mẫu rồi sửa (CLAUDE.md nguyên tắc 4).
- `CompatibilityMode` = `Version8_3_22` trong `src/cf/Configuration.xml` (metadata-plan, Thiết lập cấu hình).
- `DescriptionLength`: `Items`, `Suppliers` 100; các Catalog khác của lát này 50.
- Module dùng `#Region`, mỗi thủ tục một dòng chú thích tiếng Việt; không truy vấn DB ở `&AtClient`.
- Ghi sổ dùng `RegisterRecords.X.Add()` + `RecordType`, đặt `.Write = True`; tab Rights của chứng từ ghi sổ bật
  Post/Unpost in privileged mode.
- Tài khoản không mật khẩu, `ShowInList = True`; mỗi vai trò có ít nhất 1 tài khoản.
- Không commit `dist/`, infobase, `.dt`. Commit trên nhánh `design/nuoc-sach-hp`, tác giả
  `-c user.name=KNV -c user.email=knv@local`, không push.
- Build lỗi: đọc `dist/logs/*.log`; đối tượng nạp lỗi mãi thì dựng tay trong Designer rồi `scripts/dump-config.ps1`.

## Review Focus

1. Phiếu nhập có dòng dịch vụ hoặc số lượng/đơn giá ≤ 0 → không ghi sổ được, báo đúng số dòng (Task 3, `GR_ServiceRejected`, `GR_ZeroRejected`).
2. Tên dài như "Hệ thống lọc tổng đầu nguồn 1 m³/h" lưu đủ, không bị cắt (Task 2, `Items_LongName`).
3. Model máy không có cấu hình lõi, hoặc lặp lõi → không ghi được mã hàng (Task 2, `Items_NoConfig`, `Items_DupFilter`).
4. Tồn kho sau 5 phiếu nhập đúng từng mặt hàng; CTO = 0 (Task 3, `Stock_PP_110`, `Stock_CTO_0`, `Stock_RO9_6`).
5. Thủ kho đăng nhập thấy phân hệ Kho, có nút Ghi sổ phiếu nhập; kế toán chỉ xem (Task 5, kiểm tay bằng ThuKho/KeToan).

---

### Task 1: Khởi tạo cấu hình và khung tự kiểm

**Files:**
- Create (bằng tool): `src/cf/**` qua `python scripts/tools/init_src.py --name HPCleanWater --synonym "Quản trị Công nghệ Xử lý Nước sạch Hải Phòng"`
- Modify: `src/cf/Configuration.xml` (`CompatibilityMode` → `Version8_3_22`)
- Modify: `src/cf/CommonModules/DemoDataServer/Ext/Module.bsl` và `scripts/tools/templates/DemoDataServer.bsl` (cùng thay đổi, để `init_src` lần sau giữ được)
- Modify: `scripts/tools/check_solution.py` (`check_counts` đọc dòng `Check`)

**Interfaces:**
- Produces (trong `DemoDataServer`, Private):
  - `AddCheck(Text, Name, Passed)` — thêm dòng `Check<TAB>Name<TAB>PASS|FAIL` vào `TextDocument`.
  - `WriteFails(Object, WriteMode) -> Boolean` — `BeginTransaction()`, thử `Object.Write(WriteMode)`; ghi bị từ chối
    (exception) → `True`; luôn `RollbackTransaction()` nếu còn giao dịch.
  - `RunChecks(Text)` — gọi từ `WriteRecordCounts` trước khi ghi file; mỗi task sau thêm kiểm vào đây.
  - `CreateUser(Name, FullName, RoleNames)` — `RoleNames` là chuỗi phân cách `;` như `data/seed/users.csv`.

- [ ] **Step 1:** `check_solution.py`: trong `check_counts`, dòng có `parts[0] == "Check"` và `parts[2].strip() == "FAIL"` → `err(f"Tự kiểm {parts[1]} FAIL")`; đếm số PASS vào dòng `ok`.
- [ ] **Step 2:** `RunChecks` chỉ có `AddCheck(Text, "Smoke_ShouldFail", False)`. Chạy `powershell -ExecutionPolicy Bypass -File scripts/build-all.ps1`. Expected: build chạy hết, `check_solution` báo `Tự kiểm Smoke_ShouldFail FAIL`.
- [ ] **Step 3:** Đổi thành `AddCheck(Text, "Smoke", True)`; `CreateUsers` tạo `Admin` với `"FullRights"`. Build lại. Expected: `check_solution` không lỗi; `record-counts.txt` có `Check	Smoke	PASS` và `User	Admin	FullRights	NO_PASSWORD`.
- [ ] **Step 4:** Commit `"Khởi tạo cấu hình HPCleanWater, chế độ tương thích 8.3.22, khung tự kiểm"`.

### Task 2: Danh mục cho QT2

**Files:** (clone từ `SampleEnum`, `SampleCatalog`, `SampleHierCatalog`, `SampleSubsystem`)
- Create: Enum `ItemTypes` — `Equipment` (Máy lọc), `Filter` (Lõi lọc), `Material` (Vật tư), `Service` (Dịch vụ)
- Create: Catalog `Units`, `Departments`, `Employees`, `Suppliers`, `Items` — thuộc tính đúng bảng Catalog của metadata-plan; `Items` phân cấp nhóm, `ItemType`/`Unit` chỉ cho phần tử, TS `FilterConfig(Filter: CatalogRef.Items, CycleMonths: Number 3,0)`
- Create: `src/cf/Catalogs/Items/Ext/ObjectModule.bsl` — `FillCheckProcessing` như metadata-plan (có cấu hình lõi, chu kỳ > 0, không lặp lõi)
- Create: Subsystem `Warehouse` ("Kho"): `Items`, `Units`, `Suppliers`; Subsystem `Management` ("Quản trị"): `Employees`, `Departments`
- Modify: `DemoDataServer.FillCatalogs()` theo seed-plan (Departments 6, Employees 9 có `UserName`, Units 6, Suppliers 5, Items 5 nhóm + 20 phần tử kèm FilterConfig)

**Interfaces:**
- Consumes: Task 1 (`AddCheck`, `WriteFails`, `RunChecks`).
- Produces (trong `DemoDataServer`, Private, tìm-hoặc-tạo theo Description): `ItemRef(Description)`, `EmployeeRef(Description)`, `SupplierRef(Description)`.

- [ ] **Step 1:** Thêm vào `RunChecks`: `Items_NoConfig` (máy lọc không có FilterConfig → `WriteFails` = True), `Items_DupFilter` (FilterConfig lặp lõi PP → True), `Items_LongName` (`Catalogs.Items.FindByDescription("Hệ thống lọc tổng đầu nguồn 1 m³/h")` không rỗng). Build. Expected: FAIL (đối tượng chưa có).
- [ ] **Step 2:** Clone và sửa XML; đặt `DescriptionLength`; viết `Items` ObjectModule và `FillCatalogs`.
- [ ] **Step 3:** `python scripts/tools/check_solution.py` sạch; `build-all.ps1`. Expected: 3 Check PASS; `Catalog.Items 25`, `Catalog.Employees 9`, mọi Catalog ≥ 5.
- [ ] **Step 4:** Commit `"QT2: danh mục hàng hóa, đơn vị, nhà cung cấp, nhân viên, bộ phận"`.

### Task 3: Tồn kho và phiếu nhập

**Files:**
- Create: AccumulationRegister `Stock` (clone `SampleAccumRegister`): Balance, dimension `Item` (CatalogRef.Items), resource `Quantity` 15,3
- Create: Document `GoodsReceipt` (clone `SampleDocument`): header `Supplier` (Fill checking = Show error), `SupplierInvoiceNo` String 30, `Responsible` (CatalogRef.Employees); TS `Goods(Item, Quantity 15,3, Price 15,2, Amount 15,2)` (Fill checking = Show error); RegisterRecords = `Stock`; privileged post/unpost; vào subsystem `Warehouse`
- Create: CommonModule `PostingServer` (Server) — `ReportError`, `LockStock`, `CheckStock` đúng metadata-plan (`OtherPostedExists`, `HasPostedReceipts` thêm ở lát QT3)
- Create: CommonModule `ServiceServer` (Server, ServerCall) — chỉ `CurrentEmployee()` (`GetPrice` thêm khi có `ItemPrices`)
- Create: `src/cf/Documents/GoodsReceipt/Ext/ObjectModule.bsl` — `Filling`, `FillCheckProcessing`, `BeforeWrite`, `Posting`, `UndoPosting` đúng metadata-plan
- Modify: `DemoDataServer.FillDocuments()` — 5 phiếu nhập theo seed-plan (ngày + 08:00; CTO không nhập; đơn giá = 65% giá đợt đang hiệu lực, làm tròn nghìn; ghi sổ `DocumentWriteMode.Posting`)

**Interfaces:**
- Consumes: Task 2 (`ItemRef`, `SupplierRef`, `EmployeeRef`, `Enums.ItemTypes`).
- Produces: `PostingServer.ReportError(Text, Cancel)`, `PostingServer.LockStock(ItemsArray)`, `PostingServer.CheckStock(Boundary, ItemsArray, Cancel)`, `ServiceServer.CurrentEmployee() -> CatalogRef.Employees`; `AccumulationRegisters.Stock`.

- [ ] **Step 1:** Thêm vào `RunChecks`: `GR_ServiceRejected` (phiếu có dòng "Lắp đặt máy gia đình", ghi sổ → `WriteFails` True), `GR_ZeroRejected` (dòng số lượng 0 → True), `Stock_PP_110` (số dư "Lõi PP 5 micron" = 110), `Stock_CTO_0` ("Lõi than nén CTO" = 0), `Stock_RO9_6` ("Máy lọc RO 9 lõi gia đình" = 6). Build. Expected: FAIL.
- [ ] **Step 2:** Clone và sửa XML, viết module và `FillDocuments`.
- [ ] **Step 3:** `check_solution.py` sạch; `build-all.ps1`. Expected: 5 Check mới PASS; `Document.GoodsReceipt 5`; `AccumulationRegister.Stock` > 0.
- [ ] **Step 4:** Commit `"QT2: tồn kho và phiếu nhập hàng, chặn dịch vụ và số lượng 0"`.

### Task 4: Báo cáo R2 bản đầu (tồn kho)

**Files:**
- Đọc trước: skill `1c-reports-dcs`
- Create: Report `StockAndFilterDemand` (clone `SampleReport`, Synonym "Tồn kho và nhu cầu lõi 30 ngày") — SKD một bộ dữ liệu: `Item`, `InStock` = `ISNULL(S.QuantityBalance, 0)` từ `Catalog.Items` LEFT JOIN `AccumulationRegister.Stock.Balance(&ReportDate, )`, lọc `NOT Items.IsFolder` và `ItemType <> VALUE(Enum.ItemTypes.Service)`; tham số `ReportDate` (thử biểu thức `CurrentDate()`, lỗi thì StandardBeginningDate = Today); tô đỏ `InStock = 0`; vào subsystem `Warehouse`

**Interfaces:**
- Consumes: Task 3 (`Stock`). Lát QT3 thêm cột `Demand30`, `Remaining` khi có `FilterReplacements`.

- [ ] **Step 1:** Thêm `R2_Runs` vào `RunChecks`: chạy SKD của báo cáo bằng `DataCompositionTemplateComposer` + `DataCompositionProcessor` ra `ValueTable` (`DataCompositionResultValueCollectionOutputProcessor`); kỳ vọng ≥ 15 dòng và dòng "Lõi than nén CTO" có `InStock = 0`. Build. Expected: FAIL.
- [ ] **Step 2:** Clone report, sửa `Templates/MainDataCompositionSchema/Ext/Template.xml` và settings.
- [ ] **Step 3:** Build. Expected: `R2_Runs` PASS.
- [ ] **Step 4:** Commit `"QT2: báo cáo R2 tồn kho (bản đầu)"`.

### Task 5: Vai trò, phân hệ, tài khoản của lát QT2

**Files:**
- Create: Role `Warehouse`, `Accountant`, `SystemAdministrator`, `InteractiveOpenExtReportsAndDataProcessors` (clone `SampleRole`); quyền cấp cấu hình theo roles-matrix
- Create: Subsystem `Accounting` ("Kế toán"): `GoodsReceipt` (xem)
- Modify: quyền bằng `set_role_rights.py` đúng roles-matrix cho các đối tượng đã có — Warehouse: Items/Units/Suppliers R+IU, Employees/Departments R, GoodsReceipt R+IU+P, Stock R, Report R2 View/Use, Subsystem Warehouse View; Accountant: Items/Units/Suppliers/Employees/Departments R, GoodsReceipt R, Subsystem Accounting View; rồi `python scripts/tools/sync_full_rights.py`
- Modify: `src/cf/Configuration.xml` Default roles = `FullRights`, `SystemAdministrator`
- Modify: `DemoDataServer.CreateUsers()` — `Admin` (`FullRights;SystemAdministrator;InteractiveOpenExtReportsAndDataProcessors`), `ThuKho` (`Warehouse`), `KeToan` (`Accountant`) theo `data/seed/users.csv`

**Interfaces:**
- Consumes: Task 1 `CreateUser(Name, FullName, RoleNames)`.

- [ ] **Step 1:** Thêm 4 vai trò trước, chưa tạo user; build. Expected: `check_solution` báo lỗi mục 5.4 cho các vai trò chưa có tài khoản.
- [ ] **Step 2:** Đặt quyền, tạo user. Build. Expected: `check_solution` sạch; `record-counts.txt` có 3 user `NO_PASSWORD`, phủ đủ 6 vai trò.
- [ ] **Step 3 (người làm):** Mở `dist/ib` bằng thin client: `ThuKho` thấy phân hệ Kho, lập phiếu nhập có dòng dịch vụ → bị chặn (T1), ghi sổ phiếu hợp lệ được, mở R2; `KeToan` chỉ xem phiếu nhập, không có nút Ghi sổ. Ghi kết quả vào `docs/design/test-scenarios.md`.
- [ ] **Step 4:** Commit `"QT2: vai trò Kho, Kế toán, quản trị; tài khoản ThuKho, KeToan"`.
