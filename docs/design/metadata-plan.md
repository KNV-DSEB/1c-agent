# Kế hoạch metadata (→ PDF mục 4.2) — mỗi dòng có LÝ DO

> Bản sửa vòng 2, 2026-12-14. Nguồn nghiệp vụ: `business-spec.md`, `processes.md`. Báo cáo: `reports-plan.md`.
> Phân quyền: `roles-matrix.md`.
>
> **Cách dựng:** XML trong `src/cf`, nhân bản từ `reference/samples` bằng `scripts/tools/clone_object.py` (không viết
> tay từ số 0). Đối tượng nạp lỗi mãi (thường là form phức tạp, SKD) thì dựng tay trong Designer rồi chạy
> `scripts/dump-config.ps1` để lấy XML về. Build luôn bằng `scripts/build-all.ps1`. Ngôn ngữ script: English.
>
> **Thứ tự dựng** (luôn có bản chạy được nếu hết giờ): 1. Enum, Constant, Catalog → 2. Register → 3. `GoodsReceipt`,
> `GoodsIssue` (luồng kho) → 4. `InstallationAcceptance`, `CashReceipt` (doanh thu và tiền) → 5. `MaintenanceOrder` →
> 6. `Quotation`, `SalesOrder` → 7. Báo cáo → 8. Vai trò, người dùng → 9. `DemoDataServer` (dữ liệu mẫu) → 10. `.dt`.

## Tổng số

6 Enum, 2 Constant, 9 Catalog, 7 Document, 2 Information register, 3 Accumulation register, 6 Report, 3 Common module,
1 DataProcessor, 10 Role, 5 Subsystem.

## Thiết lập cấu hình (đặt ngay sau `init_src.py`)

| Thiết lập | Giá trị | Lý do |
|---|---|---|
| `CompatibilityMode` trong `src/cf/Configuration.xml` | `Version8_3_22` | Đề yêu cầu 8.3.22 trở lên; mẫu do bản 8.3.27 xuất ra mang `Version8_3_27`, máy chấm chạy 8.3.22–8.3.26 có thể không mở được. Mọi hàm dùng trong thiết kế đều có từ 8.3.22 trở xuống |
| `DescriptionLength` | `Items`, `Customers`, `Suppliers`: 100; `InstalledEquipment`: 150; các Catalog còn lại: 50 | Mẫu clone giữ 25 ký tự, sẽ cắt tên như "Hệ thống lọc tổng đầu nguồn 1 m³/h" |
| DataProcessor `SystemSettings` (Tham số hệ thống) | Xử lý có một form hai trường (`DiscountApprovalThreshold`, `DueWarningDays`), đọc/ghi Constant; đưa vào phân hệ `Management` | Constant không tự hiện thành lệnh trên giao diện; Giám đốc cần chỗ sửa tham số. Dùng DataProcessor thay Common form vì mẫu nền tảng của đội có sẵn khuôn DataProcessor kèm form và lệnh |
| Default roles | `FullRights`, `SystemAdministrator` | Theo webinar |

## Enum

Danh sách cố định, người dùng không thêm giá trị; code rẽ nhánh theo từng giá trị.

| Tên | Synonym | Giá trị | Dùng ở | Vì sao là Enum |
|---|---|---|---|---|
| `ItemTypes` | Loại mặt hàng | `Equipment` (Máy lọc), `Filter` (Lõi lọc), `Material` (Vật tư), `Service` (Dịch vụ) | `Items` | Code xử lý khác nhau theo loại (dịch vụ không nhập/xuất kho, máy cần thẻ thiết bị và cấu hình lõi) |
| `CustomerTypes` | Loại khách | `Individual` (Cá nhân/hộ gia đình), `Organization` (Tổ chức) | `Customers` | Hai loại cố định theo pháp lý |
| `QuotationStatuses` | Trạng thái báo giá | `Draft` (Nháp), `PendingApproval` (Chờ duyệt), `Approved` (Đã duyệt), `Rejected` (Từ chối) | `Quotation` | Luồng duyệt cố định, code kiểm tra từng trạng thái |
| `MaintenanceStatuses` | Trạng thái phiếu bảo trì | `Planned` (Kế hoạch), `Completed` (Hoàn thành), `Cancelled` (Hủy) | `MaintenanceOrder` | Chỉ ghi sổ khi Hoàn thành; R6 lọc Kế hoạch |
| `PaymentMethods` | Hình thức thanh toán | `Cash` (Tiền mặt), `BankTransfer` (Chuyển khoản) | `CashReceipt` | Hai hình thức cố định |
| `RevenueStreams` | Mảng doanh thu | `EquipmentSales` (Bán thiết bị), `Installation` (Lắp đặt), `Maintenance` (Bảo trì – thay lõi) | AR `Sales` | Ba mảng do mô hình kinh doanh quy định, là chiều của báo cáo R4 |

## Constant

Một giá trị thiết lập chung cho cả hệ thống, không cần lưu lịch sử thay đổi.

| Tên | Synonym | Kiểu | Giá trị mẫu | Dùng ở | Vì sao là Constant |
|---|---|---|---|---|---|
| `DiscountApprovalThreshold` | Ngưỡng chiết khấu cần duyệt (%) | Number(5,2) | 10 | `Quotation.BeforeWrite`, `SalesOrder` | Một tham số chính sách, Giám đốc chỉnh |
| `DueWarningDays` | Số ngày cảnh báo thay lõi | Number(3,0) | 14 | R1, `MaintenanceOrder.Filling` | Một tham số vận hành dùng chung cho báo cáo và chứng từ |

Chỉ `Director` và `FullRights` được sửa Constant; các vai trò khác chỉ đọc.

## Catalog

Danh sách đối tượng tồn tại lâu dài, được chọn trong chứng từ.

| Tên | Synonym | Phân cấp / Owner | Thuộc tính chính | Tabular section | Vì sao là Catalog |
|---|---|---|---|---|---|
| `Items` | Hàng hóa, dịch vụ | Phân cấp nhóm (Máy gia đình, Máy bán công nghiệp, Lõi lọc, Vật tư, Dịch vụ) | `ItemType` (Enum.ItemTypes), `Unit` (Catalog.Units) — chỉ cho phần tử | `FilterConfig`: `Filter` (Catalog.Items, lọc chọn `ItemType = Filter`), `CycleMonths` (Number 3,0) — chỉ điền cho máy | Danh mục mặt hàng. Gộp hàng và dịch vụ (như Nomenclature trong cấu hình chuẩn 1C) vì bảng giá, báo giá, đơn hàng đều chứa cả hai; một kiểu dữ liệu thì không phải dùng kiểu phức hợp. Không có thuộc tính tồn kho hay giá: tồn ở AR `Stock`, giá ở IR `ItemPrices` |
| `Units` | Đơn vị tính | — | (chỉ Description) | — | Danh sách đơn vị: cái, bộ, chiếc, mét, lõi, lần |
| `Customers` | Khách hàng | — | `CustomerType` (Enum), `Segment` (Catalog.CustomerSegments), `ServiceArea` (Catalog.ServiceAreas), `Address` (String 250), `Phone` (String 20), `PaymentTermDays` (Number 3,0), `Manager` (Catalog.Employees) | — | Danh sách khách lâu dài; `Manager` dùng lọc báo cáo công nợ theo nhân viên phụ trách |
| `CustomerSegments` | Nhóm khách hàng | — | — | — | Danh sách nhóm do doanh nghiệp tự đặt, có thể thêm (khác Enum): Hộ gia đình, Nhà hàng – khách sạn, Trường học, Bệnh viện – phòng khám, Nhà máy – KCN |
| `ServiceAreas` | Khu vực phục vụ | — | — | — | Phân vùng nội bộ có thể đổi: KV1 – Trung tâm … KV6 |
| `Suppliers` | Nhà cung cấp | — | `TaxCode` (String 14), `Address`, `Phone` | — | Danh sách đối tác nhập hàng |
| `Employees` | Nhân viên | — | `Department` (Catalog.Departments), `Position` (String 100), `UserName` (String 64, tên người dùng infobase) | — | Danh sách nhân sự; `UserName` để chứng từ mới tự điền người phụ trách là nhân viên đang đăng nhập (`ServiceServer.CurrentEmployee`) |
| `Departments` | Bộ phận | — | — | — | Danh sách bộ phận: Ban giám đốc, Kinh doanh, Kỹ thuật, Kho, Kế toán, Hành chính – IT |
| `InstalledEquipment` | Thiết bị đã lắp | Owner = `Customers` | `Model` (Catalog.Items, lọc chọn `ItemType = Equipment`), `SerialNumber` (String 50), `InstallAddress` (String 250), `AcceptanceDate` (Date) | — | Mỗi máy tại khách là một đối tượng tồn tại nhiều năm, có lịch sử thay lõi; catalog cấp dưới vì mỗi thiết bị thuộc đúng một khách. Tạo bằng nút trên form biên bản, mỗi máy một thẻ |

## Document

Sự kiện nghiệp vụ có ngày, số, người lập.

| Tên | Synonym | Header | Tabular section | Ghi sổ vào | Tạo dựa trên | Vì sao là Document |
|---|---|---|---|---|---|---|
| `GoodsReceipt` | Phiếu nhập hàng | `Supplier` (bắt buộc), `SupplierInvoiceNo` (String 30), `Responsible` (Employees) | `Goods`: `Item`, `Quantity` (15,3), `Price` (15,2), `Amount` (15,2, tính khi ghi) | `Stock` (+) | — | Sự kiện hàng về, có hóa đơn NCC |
| `Quotation` | Báo giá | `Customer`, `Responsible`, `Status` (QuotationStatuses), `ValidUntil` (Date), `Total` | `Lines`: `Item`, `Quantity`, `Price` (chỉ đọc), `DiscountPercent` (5,2), `Amount` (chỉ đọc) | Không (Posting = Deny) | — | Văn bản gửi khách có số, ngày; giữ giá tại ngày lập; có luồng duyệt |
| `SalesOrder` | Đơn hàng | `Quotation` (bắt buộc), `Customer`, `ContractNo` (String 30), `PaymentTermDays` (3,0), `PlannedInstallDate` (Date), `Responsible`, `Total` | `Lines`: như `Quotation` (luôn chép lại từ báo giá khi ghi) | Không (Posting = Deny) | `Quotation` | Cam kết bán của khách; nguồn của phiếu xuất và hạn thanh toán |
| `GoodsIssue` | Phiếu xuất kho | `SalesOrder`, `Customer`, `Technician` (Employees) | `Goods`: `Item`, `Quantity` | `Stock` (−) | `SalesOrder` | Sự kiện hàng ra kho, giao kỹ thuật viên ký nhận |
| `InstallationAcceptance` | Biên bản lắp đặt – nghiệm thu | `GoodsIssue`, `Customer`, `Technician`, `PaymentDueDate` (Date), `Total` | `Lines`: `Item`, `Quantity`, `Price`, `DiscountPercent`, `Amount`, `SerialNumber` (String 50), `Equipment` (Catalog.InstalledEquipment) | `CustomerSettlements` (+), `Sales`, `FilterReplacements` | `GoodsIssue` | Sự kiện bàn giao có chữ ký khách; phát sinh nợ và doanh thu |
| `MaintenanceOrder` | Phiếu bảo trì – thay lõi | `Equipment` (bắt buộc), `Customer`, `Technician`, `PlannedDate` (Date), `Status` (MaintenanceStatuses), `TDSBefore`, `TDSAfter` (Number 5,0), `PaymentDueDate`, `Total` | `Lines`: `Item`, `Quantity`, `Price` (chỉ đọc, theo bảng giá), `Amount` (chỉ đọc) | `Stock` (−), `CustomerSettlements` (+), `Sales`, `FilterReplacements` — chỉ khi Completed | Catalog `InstalledEquipment` | Sự kiện bảo trì tại khách; có giai đoạn kế hoạch (R6) và hoàn thành (ghi sổ) |
| `CashReceipt` | Phiếu thu | `Customer` (lấy theo chứng từ nợ), `DebtDocument` (DocumentRef.InstallationAcceptance, DocumentRef.MaintenanceOrder), `PaymentMethod`, `Amount` | — | `CustomerSettlements` (−) | `InstallationAcceptance`, `MaintenanceOrder` | Sự kiện thu tiền, có số chứng từ đối chiếu sao kê |

Trên tab Rights của 5 chứng từ ghi sổ: bật **Post in privileged mode** và **Unpost in privileged mode**, nên không vai
trò nào cần quyền ghi register.

## Information register

| Tên | Synonym | Periodicity | Write mode | Dimension | Resource | Vì sao là Information register |
|---|---|---|---|---|---|---|
| `ItemPrices` | Giá bán | Day | Independent (Giám đốc nhập tay) | `Item` (Catalog.Items) | `Price` (15,2, kiểm tra điền: lỗi nếu 0) | Giá là giá trị thay đổi theo thời gian, cần lát cắt "giá tại ngày X"; không cộng dồn |
| `FilterReplacements` | Mốc thay lõi | RecorderPosition | Subordinate to recorder (`InstallationAcceptance`, `MaintenanceOrder`) | `Equipment` (Catalog.InstalledEquipment), `Filter` (Catalog.Items) | `NextDueDate` (Date) | Trạng thái "lần thay cuối, hạn kế tiếp" của từng lõi thay đổi theo thời gian, đọc bằng lát cắt cuối; không cộng dồn. Theo vị trí recorder vì nghiệm thu và bảo trì có thể cùng một ngày: theo ngày thì lát cắt cuối không phân biệt được bản ghi nào sau |

## Accumulation register

| Tên | Synonym | Loại | Dimension | Resource | Chứng từ ghi sổ (+/−) | Vì sao |
|---|---|---|---|---|---|---|
| `Stock` | Tồn kho | Balance | `Item` | `Quantity` (15,3) | `GoodsReceipt` (+), `GoodsIssue` (−), `MaintenanceOrder` (−) | Số lượng tăng giảm, cần số dư tại thời điểm và kiểm soát không âm |
| `CustomerSettlements` | Công nợ khách hàng | Balance | `Customer`, `DebtDocument` (DocumentRef.InstallationAcceptance, DocumentRef.MaintenanceOrder) | `Amount` (15,2) | `InstallationAcceptance` (+), `MaintenanceOrder` (+), `CashReceipt` (−) | Tiền nợ tăng giảm; số dư theo từng chứng từ để biết nợ từ đâu, hạn khi nào, không thu quá |
| `Sales` | Doanh số | Turnovers | `RevenueStream` (Enum), `Customer`, `Item` | `Quantity` (15,3), `Amount` (15,2) | `InstallationAcceptance`, `MaintenanceOrder` | Doanh thu chỉ cần tổng phát sinh trong kỳ, không có số dư; báo cáo R4/R5 đọc nhanh theo mảng, tháng, khách |

## Ma trận ghi sổ

| Chứng từ | Stock | CustomerSettlements | Sales | FilterReplacements |
|---|---|---|---|---|
| `GoodsReceipt` | + số lượng (hủy ghi sổ: chặn nếu tồn âm) | — | — | — |
| `GoodsIssue` | − số lượng (chặn âm) | — | — | — |
| `InstallationAcceptance` | — | + tổng tiền, theo chính chứng từ | Mỗi dòng: hàng → `EquipmentSales`, dịch vụ → `Installation` | Mỗi máy × mỗi lõi trong `FilterConfig`: `NextDueDate` = ngày nghiệm thu + chu kỳ |
| `MaintenanceOrder` (Completed) | − lõi/vật tư (chặn âm) | + tổng tiền | Mỗi dòng → `Maintenance` | Mỗi lõi đã thay: `NextDueDate` = ngày thực hiện + chu kỳ |
| `CashReceipt` | — | − số tiền (chặn thu quá) | — | — |
| (`ItemPrices`) | Director nhập tay, không qua chứng từ | | | |

## Common module

| Tên | Cờ | Nội dung |
|---|---|---|
| `ServiceServer` | Server, Server call | `GetPrice(Item, PriceDate)`, `CurrentEmployee()` |
| `PostingServer` | Server | `ReportError`, `LockStock`, `CheckStock`, `OtherPostedExists`, `HasPostedReceipts` |
| `DemoDataServer` | Server | Nạp dữ liệu mẫu, tạo user, đếm bản ghi khi build (`seed-plan.md`); không gọi được từ client |
| `BuildServerCall` | Server, Server call | Điểm vào build: `FillAll`, `WriteRecordCounts`; kiểm `AccessRight("Administration", Metadata)` rồi gọi `DemoDataServer`. `ManagedApplicationModule` chỉ gọi module này |

## Subsystem (giao diện theo bộ phận)

| Subsystem | Synonym | Đối tượng hiển thị | Vai trò có View |
|---|---|---|---|
| `SalesArea` | Kinh doanh | `Customers`, `CustomerSegments`, `Quotation`, `SalesOrder`, `ItemPrices` (xem), `InstalledEquipment` (xem), R1, R3 | `Sales`, `Director` |
| `Technical` | Kỹ thuật | `InstalledEquipment`, `GoodsIssue` (xem, để tạo biên bản dựa trên), `InstallationAcceptance`, `MaintenanceOrder`, R1, R2, R6 | `Technician`, `TechLead`, `Director` |
| `Warehouse` | Kho | `Items`, `Units`, `Suppliers`, `SalesOrder` (xem, để tạo phiếu xuất dựa trên), `GoodsReceipt`, `GoodsIssue`, `MaintenanceOrder` (xem), R2, R6 | `Warehouse`, `Director` |
| `Accounting` | Kế toán | `InstallationAcceptance`, `MaintenanceOrder` (xem, để tạo phiếu thu dựa trên), `GoodsReceipt` (xem, đối chiếu hóa đơn NCC), `CashReceipt`, R3 | `Accountant`, `Director` |
| `Management` | Quản trị | `ItemPrices`, `SystemSettings`, R4, R5, `Employees`, `Departments`, `ServiceAreas` | `Director` |

Mỗi bước "tạo dựa trên" trong quy trình cần chứng từ gốc nằm trong phân hệ của người lập (đã kiểm theo QT2–QT5).
Thiếu quyền View với phân hệ thì người dùng có quyền trên đối tượng nhưng không thấy trên giao diện, nên tick đủ cho
từng vai trò. `FullRights` thấy tất cả. Tên `Sales` (Role và AccumulationRegister), `Warehouse` (Role và Subsystem)
trùng giữa các loại đối tượng là hợp lệ; trong PDF luôn ghi kèm loại đối tượng.

## Code (đầu vào cho `bsl-developer`)

Quy ước: `#Region`, mỗi thủ tục một dòng chú thích tiếng Việt. Ghi sổ dùng `Add()` + `RecordType` như mẫu do nền tảng
8.3.27 xuất ra (`reference/samples/cf/Documents/SampleDocument`). Các điểm có ghi `TODO` cần kiểm trong Syntax
Assistant hoặc bằng `check-config.ps1`.

### ServiceServer (Server, Server call)

```bsl
#Region Public

// Giá bán của mặt hàng tại ngày; 0 nếu chưa có giá
Function GetPrice(Item, PriceDate) Export
	Values = InformationRegisters.ItemPrices.GetLast(PriceDate, New Structure("Item", Item));
	Return Values.Price;
EndFunction

// Nhân viên gắn với người dùng đang đăng nhập (Employees.UserName); ref rỗng nếu không có
Function CurrentEmployee() Export
	If IsBlankString(UserName()) Then
		Return Catalogs.Employees.EmptyRef();
	EndIf;
	Return Catalogs.Employees.FindByAttribute("UserName", UserName());
EndFunction

#EndRegion
```

### PostingServer (Server)

```bsl
#Region Public

// Báo lỗi cho người dùng và đặt Cancel
Procedure ReportError(Text, Cancel) Export
	UserMsg = New UserMessage;
	UserMsg.Text = Text;
	UserMsg.Message();
	Cancel = True;
EndProcedure

// Khóa Stock theo các mặt hàng đến hết giao dịch
Procedure LockStock(ItemsArray) Export
	Lock = New DataLock;
	For Each Item In ItemsArray Do
		LockItem = Lock.Add("AccumulationRegister.Stock");
		LockItem.Mode = DataLockMode.Exclusive;
		LockItem.SetValue("Item", Item);
	EndDo;
	Lock.Lock();
EndProcedure

// Báo lỗi với mỗi mặt hàng có tồn âm tại Boundary (Undefined = số dư hiện tại)
Procedure CheckStock(Boundary, ItemsArray, Cancel) Export
	Query = New Query;
	Query.Text =
	"SELECT
	|	StockBalance.Item AS Item,
	|	StockBalance.QuantityBalance AS QuantityBalance
	|FROM
	|	AccumulationRegister.Stock.Balance(&Boundary, Item IN (&Items)) AS StockBalance
	|WHERE
	|	StockBalance.QuantityBalance < 0";
	Query.SetParameter("Boundary", Boundary);
	Query.SetParameter("Items", ItemsArray);
	Selection = Query.Execute().Select();
	While Selection.Next() Do
		ReportError(StrTemplate("Không đủ tồn kho: %1, thiếu %2.", Selection.Item, -Selection.QuantityBalance), Cancel);
	EndDo;
EndProcedure

// Đã có chứng từ khác cùng loại, cùng chứng từ gốc, đã ghi sổ hay chưa
Function OtherPostedExists(DocumentName, BasisField, Basis, Ref) Export
	Query = New Query;
	Query.Text = StrTemplate(
	"SELECT TOP 1
	|	D.Ref AS Ref
	|FROM
	|	Document.%1 AS D
	|WHERE
	|	D.%2 = &Basis
	|	AND D.Posted
	|	AND D.Ref <> &Ref", DocumentName, BasisField);
	Query.SetParameter("Basis", Basis);
	Query.SetParameter("Ref", Ref);
	Return Not Query.Execute().IsEmpty();
EndFunction

// Chứng từ công nợ đã có phiếu thu đã ghi sổ hay chưa
Function HasPostedReceipts(DebtDocument) Export
	Query = New Query;
	Query.Text =
	"SELECT TOP 1
	|	CR.Ref AS Ref
	|FROM
	|	Document.CashReceipt AS CR
	|WHERE
	|	CR.DebtDocument = &DebtDocument
	|	AND CR.Posted";
	Query.SetParameter("DebtDocument", DebtDocument);
	Return Not Query.Execute().IsEmpty();
EndFunction

// Phiếu xuất kho đã có biên bản nghiệm thu đã ghi sổ hay chưa
Function HasPostedAcceptance(GoodsIssue) Export
	Query = New Query;
	Query.Text =
	"SELECT TOP 1
	|	IA.Ref AS Ref
	|FROM
	|	Document.InstallationAcceptance AS IA
	|WHERE
	|	IA.GoodsIssue = &GoodsIssue
	|	AND IA.Posted";
	Query.SetParameter("GoodsIssue", GoodsIssue);
	Return Not Query.Execute().IsEmpty();
EndFunction

#EndRegion
```

### Items — Object module

```bsl
#Region EventHandlers

// Model máy phải có cấu hình lõi, chu kỳ > 0, mỗi lõi một dòng
Procedure FillCheckProcessing(Cancel, CheckedAttributes)
	If IsFolder Or ItemType <> Enums.ItemTypes.Equipment Then
		Return;
	EndIf;
	If FilterConfig.Count() = 0 Then
		PostingServer.ReportError("Model máy phải có ít nhất một lõi trong cấu hình lõi.", Cancel);
	EndIf;
	Seen = New Map;
	For Each Row In FilterConfig Do
		If Row.CycleMonths <= 0 Then
			PostingServer.ReportError(StrTemplate("Cấu hình lõi dòng %1: chu kỳ phải lớn hơn 0.", Row.LineNumber), Cancel);
		EndIf;
		// trùng lõi làm trùng khóa khi ghi FilterReplacements
		If Seen[Row.Filter] <> Undefined Then
			PostingServer.ReportError(StrTemplate("Cấu hình lõi dòng %1: lõi %2 bị lặp.", Row.LineNumber, Row.Filter), Cancel);
		EndIf;
		Seen.Insert(Row.Filter, True);
	EndDo;
EndProcedure

// Ghi từ code không tự kiểm tra điền: chạy lại kiểm tra để chặn máy thiếu cấu hình lõi.
// Bỏ qua khi đánh dấu xóa, để mặt hàng cũ không hợp lệ vẫn xóa được.
Procedure BeforeWrite(Cancel)
	If DataExchange.Load Or IsFolder Or DeletionMark Then
		Return;
	EndIf;
	If Not CheckFilling() Then
		Cancel = True;
	EndIf;
EndProcedure

#EndRegion
```

### GoodsReceipt — Object module

`Supplier`, `Goods` đặt Fill checking = Show error.

```bsl
#Region EventHandlers

// Người phụ trách mặc định là nhân viên đang đăng nhập
Procedure Filling(FillingData, FillingText, StandardProcessing)
	If Not ValueIsFilled(Responsible) Then
		Responsible = ServiceServer.CurrentEmployee();
	EndIf;
EndProcedure

// Dịch vụ không nhập kho; số lượng, đơn giá > 0
Procedure FillCheckProcessing(Cancel, CheckedAttributes)
	For Each Row In Goods Do
		If Row.Item.ItemType = Enums.ItemTypes.Service Then
			PostingServer.ReportError(StrTemplate("Dòng %1: dịch vụ không nhập kho.", Row.LineNumber), Cancel);
		EndIf;
		If Row.Quantity <= 0 Or Row.Price <= 0 Then
			PostingServer.ReportError(StrTemplate("Dòng %1: số lượng và đơn giá phải lớn hơn 0.", Row.LineNumber), Cancel);
		EndIf;
	EndDo;
EndProcedure

// Thành tiền từng dòng. Ghi sổ từ code không tự kiểm tra điền nên chạy lại kiểm tra để chặn dịch vụ, số lượng 0
Procedure BeforeWrite(Cancel, WriteMode, PostingMode)
	If DataExchange.Load Then
		Return;
	EndIf;
	For Each Row In Goods Do
		Row.Amount = Row.Quantity * Row.Price;
	EndDo;
	If WriteMode = DocumentWriteMode.Posting And Not CheckFilling() Then
		Cancel = True;
	EndIf;
EndProcedure

// Ghi tăng tồn kho; ghi sổ lại sau khi sửa giảm số lượng thì không cho tồn âm
Procedure Posting(Cancel, PostingMode)
	ItemsArray = Goods.UnloadColumn("Item");
	PostingServer.LockStock(ItemsArray);
	RegisterRecords.Stock.Write = True;
	For Each Row In Goods Do
		Record = RegisterRecords.Stock.Add();
		Record.RecordType = AccumulationRecordType.Receipt;
		Record.Period = Date;
		Record.Item = Row.Item;
		Record.Quantity = Row.Quantity;
	EndDo;
	RegisterRecords.Write();
	PostingServer.CheckStock(Undefined, ItemsArray, Cancel);
EndProcedure

// Hủy ghi sổ: không cho tồn kho âm sau khi bỏ phiếu nhập
Procedure UndoPosting(Cancel)
	ItemsArray = Goods.UnloadColumn("Item");
	PostingServer.LockStock(ItemsArray);
	RegisterRecords.Stock.Write = True;
	RegisterRecords.Stock.Clear();
	RegisterRecords.Write();
	PostingServer.CheckStock(Undefined, ItemsArray, Cancel);
EndProcedure

#EndRegion
```

### GoodsIssue — Object module

Trên form, `Customer` chỉ đọc (luôn lấy từ đơn hàng). Hủy ghi sổ và ghi sổ lại bị chặn khi đã có biên bản nghiệm thu đã ghi sổ.

```bsl
#Region EventHandlers

// Tạo dựa trên đơn hàng: chép dòng hàng, bỏ dịch vụ
Procedure Filling(FillingData, FillingText, StandardProcessing)
	If TypeOf(FillingData) <> Type("DocumentRef.SalesOrder") Then
		Return;
	EndIf;
	SalesOrder = FillingData;
	Customer = FillingData.Customer;
	For Each Row In FillingData.Lines Do
		If Row.Item.ItemType <> Enums.ItemTypes.Service Then
			NewRow = Goods.Add();
			NewRow.Item = Row.Item;
			NewRow.Quantity = Row.Quantity;
		EndIf;
	EndDo;
EndProcedure

// Số lượng mỗi dòng phải lớn hơn 0
Procedure FillCheckProcessing(Cancel, CheckedAttributes)
	For Each Row In Goods Do
		If Row.Quantity <= 0 Then
			PostingServer.ReportError(StrTemplate("Dòng %1: số lượng phải lớn hơn 0.", Row.LineNumber), Cancel);
		EndIf;
	EndDo;
EndProcedure

// Khách luôn lấy theo đơn hàng.
// Ghi sổ từ code không tự kiểm tra điền: chạy lại để chặn phiếu thiếu đơn hàng, dòng hàng
Procedure BeforeWrite(Cancel, WriteMode, PostingMode)
	If DataExchange.Load Then
		Return;
	EndIf;
	If ValueIsFilled(SalesOrder) Then
		Customer = SalesOrder.Customer;
	EndIf;
	If WriteMode = DocumentWriteMode.Posting And Not CheckFilling() Then
		Cancel = True;
	EndIf;
EndProcedure

// Ghi giảm tồn, chặn tồn âm (tại mốc và hiện tại), mỗi đơn hàng một phiếu xuất đã ghi sổ
Procedure Posting(Cancel, PostingMode)
	If PostingServer.OtherPostedExists("GoodsIssue", "SalesOrder", SalesOrder, Ref) Then
		PostingServer.ReportError("Đơn hàng này đã có phiếu xuất kho được ghi sổ.", Cancel);
		Return;
	EndIf;
	// ghi sổ lại phiếu đã có biên bản nghiệm thu làm lệch doanh thu và công nợ đã ghi
	If PostingServer.HasPostedAcceptance(Ref) Then
		PostingServer.ReportError("Phiếu xuất kho đã có biên bản nghiệm thu. Hủy ghi sổ biên bản trước.", Cancel);
		Return;
	EndIf;

	ItemsArray = Goods.UnloadColumn("Item");
	PostingServer.LockStock(ItemsArray);

	RegisterRecords.Stock.Write = True;
	For Each Row In Goods Do
		Record = RegisterRecords.Stock.Add();
		Record.RecordType = AccumulationRecordType.Expense;
		Record.Period = Date;
		Record.Item = Row.Item;
		Record.Quantity = Row.Quantity;
	EndDo;
	RegisterRecords.Write();

	PostingServer.CheckStock(New Boundary(PointInTime(), BoundaryType.Including), ItemsArray, Cancel);
	// phiếu lùi ngày: tồn tại mốc còn đủ nhưng các phiếu xuất sau đó làm tồn hiện tại âm
	If Not Cancel Then
		PostingServer.CheckStock(Undefined, ItemsArray, Cancel);
	EndIf;
EndProcedure

// Hủy ghi sổ: chặn khi đã có biên bản nghiệm thu
Procedure UndoPosting(Cancel)
	If PostingServer.HasPostedAcceptance(Ref) Then
		PostingServer.ReportError("Phiếu xuất kho đã có biên bản nghiệm thu. Hủy ghi sổ biên bản trước.", Cancel);
	EndIf;
EndProcedure

#EndRegion
```

### InstallationAcceptance — Object module

Trên form, `Customer` và cột `Item`, `Quantity` của `Lines` chỉ đọc (chỉ sửa được `SerialNumber`), bảng `Lines` không thêm/xóa dòng (`ChangeRowSet = false`). Chỉ lập biên bản từ phiếu xuất đã ghi sổ.

```bsl
#Region EventHandlers

// Tạo dựa trên phiếu xuất: dòng lấy từ đơn hàng (giá, chiết khấu đã chốt); mỗi máy một dòng số lượng 1
Procedure Filling(FillingData, FillingText, StandardProcessing)
	If TypeOf(FillingData) <> Type("DocumentRef.GoodsIssue") Then
		Return;
	EndIf;
	GoodsIssue = FillingData;
	Customer = FillingData.Customer;
	Technician = FillingData.Technician;
	For Each Row In FillingData.SalesOrder.Lines Do
		If Row.Item.ItemType = Enums.ItemTypes.Equipment And Row.Quantity > 1 Then
			// số lượng lẻ (2,5): tách theo phần nguyên, dòng cuối nhận phần dư để tổng luôn khớp đơn hàng
			UnitCount = Int(Row.Quantity);
			UnitAmount = Round(Row.Amount / UnitCount, 0);
			For N = 1 To UnitCount Do
				NewRow = Lines.Add();
				FillPropertyValues(NewRow, Row, "Item, Price, DiscountPercent");
				NewRow.Quantity = 1;
				// dòng cuối nhận phần lẻ do làm tròn để tổng khớp đơn hàng
				NewRow.Amount = ?(N >= UnitCount, Row.Amount - UnitAmount * (UnitCount - 1), UnitAmount);
			EndDo;
		Else
			NewRow = Lines.Add();
			FillPropertyValues(NewRow, Row, "Item, Quantity, Price, DiscountPercent, Amount");
		EndIf;
	EndDo;
EndProcedure

// Khách luôn lấy theo phiếu xuất. Tổng tiền và hạn thanh toán = ngày nghiệm thu + số ngày được nợ trên đơn hàng.
// Ghi sổ từ code không tự kiểm tra điền nên chạy lại kiểm tra để chặn dòng máy thiếu thẻ thiết bị.
Procedure BeforeWrite(Cancel, WriteMode, PostingMode)
	If DataExchange.Load Then
		Return;
	EndIf;
	Total = Lines.Total("Amount");
	If ValueIsFilled(GoodsIssue) Then
		Customer = GoodsIssue.Customer;
	EndIf;
	If ValueIsFilled(GoodsIssue) And ValueIsFilled(GoodsIssue.SalesOrder) Then
		PaymentDueDate = BegOfDay(Date) + GoodsIssue.SalesOrder.PaymentTermDays * 86400;
	EndIf;
	If WriteMode = DocumentWriteMode.Posting And Not CheckFilling() Then
		Cancel = True;
	EndIf;
EndProcedure

// Phiếu xuất đã ghi sổ, ngày không trước phiếu xuất; mỗi dòng máy: số lượng 1 và có thẻ thiết bị
Procedure FillCheckProcessing(Cancel, CheckedAttributes)
	If ValueIsFilled(GoodsIssue) And Not GoodsIssue.Posted Then
		PostingServer.ReportError("Phiếu xuất kho chưa được ghi sổ.", Cancel);
	EndIf;
	If ValueIsFilled(GoodsIssue) And Date < GoodsIssue.Date Then
		PostingServer.ReportError("Ngày nghiệm thu không được trước ngày phiếu xuất kho.", Cancel);
	EndIf;
	For Each Row In Lines Do
		If Row.Item.ItemType <> Enums.ItemTypes.Equipment Then
			Continue;
		EndIf;
		If Row.Quantity <> 1 Then
			PostingServer.ReportError(StrTemplate("Dòng %1: mỗi máy một dòng, số lượng 1.", Row.LineNumber), Cancel);
		EndIf;
		If Not ValueIsFilled(Row.Equipment) Then
			PostingServer.ReportError(StrTemplate("Dòng %1: chưa có thẻ thiết bị đã lắp (serial).", Row.LineNumber), Cancel);
		EndIf;
	EndDo;
EndProcedure

// Ghi nợ, doanh thu theo mảng, mốc lõi đầu tiên của từng máy
Procedure Posting(Cancel, PostingMode)
	If PostingServer.OtherPostedExists("InstallationAcceptance", "GoodsIssue", GoodsIssue, Ref) Then
		PostingServer.ReportError("Phiếu xuất kho này đã có biên bản nghiệm thu được ghi sổ.", Cancel);
		Return;
	EndIf;
	// ghi sổ lại biên bản đã thu tiền có thể làm công nợ âm
	If PostingServer.HasPostedReceipts(Ref) Then
		PostingServer.ReportError("Biên bản đã có phiếu thu. Hủy ghi sổ phiếu thu trước khi sửa.", Cancel);
		Return;
	EndIf;

	RegisterRecords.CustomerSettlements.Write = True;
	Record = RegisterRecords.CustomerSettlements.Add();
	Record.RecordType = AccumulationRecordType.Receipt;
	Record.Period = Date;
	Record.Customer = Customer;
	Record.DebtDocument = Ref;
	Record.Amount = Total;

	RegisterRecords.Sales.Write = True;
	For Each Row In Lines Do
		Record = RegisterRecords.Sales.Add();
		Record.Period = Date;
		Record.RevenueStream = ?(Row.Item.ItemType = Enums.ItemTypes.Service,
			Enums.RevenueStreams.Installation, Enums.RevenueStreams.EquipmentSales);
		Record.Customer = Customer;
		Record.Item = Row.Item;
		Record.Quantity = Row.Quantity;
		Record.Amount = Row.Amount;
	EndDo;

	RegisterRecords.FilterReplacements.Write = True;
	For Each Row In Lines Do
		If Not ValueIsFilled(Row.Equipment) Then
			Continue;
		EndIf;
		For Each Config In Row.Item.FilterConfig Do
			Record = RegisterRecords.FilterReplacements.Add();
			Record.Period = Date; // bắt buộc: Period không tự điền khi ghi từ RegisterRecords (lỗi "Period cannot be empty")
			Record.Equipment = Row.Equipment;
			Record.Filter = Config.Filter;
			Record.NextDueDate = AddMonth(BegOfDay(Date), Config.CycleMonths);
		EndDo;
	EndDo;
EndProcedure

// Hủy ghi sổ: chặn khi đã có phiếu thu
Procedure UndoPosting(Cancel)
	If PostingServer.HasPostedReceipts(Ref) Then
		PostingServer.ReportError("Biên bản đã có phiếu thu. Hủy ghi sổ phiếu thu trước.", Cancel);
	EndIf;
EndProcedure

#EndRegion

#Region Public

// Mỗi dòng máy có serial mà chưa có thẻ: tạo thẻ thuộc khách, gán vào dòng (form và dữ liệu mẫu cùng dùng)
Procedure CreateEquipmentCards() Export
	For Each Row In Lines Do
		If Row.Item.ItemType <> Enums.ItemTypes.Equipment
			Or ValueIsFilled(Row.Equipment) Or IsBlankString(Row.SerialNumber) Then
			Continue;
		EndIf;
		Card = Catalogs.InstalledEquipment.CreateItem();
		Card.Owner = Customer;
		Card.Description = StrTemplate("%1 – %2", Row.Item, Row.SerialNumber);
		Card.Model = Row.Item;
		Card.SerialNumber = Row.SerialNumber;
		Card.InstallAddress = Customer.Address;
		Card.AcceptanceDate = BegOfDay(Date);
		Card.Write();
		Row.Equipment = Card.Ref;
	EndDo;
EndProcedure

#EndRegion
```

### InstallationAcceptance — Form module (nút "Tạo thẻ thiết bị")

Kỹ thuật viên nhập `SerialNumber` cho từng dòng máy rồi bấm nút; server tạo thẻ cho mọi dòng máy chưa có thẻ.

```bsl
#Region FormCommandsEventHandlers

// Tạo thẻ thiết bị cho các dòng máy đã có serial
&AtClient
Procedure CreateEquipmentCards(Command)
	CreateEquipmentCardsAtServer();
EndProcedure

#EndRegion

#Region Private

// Mỗi dòng máy có serial mà chưa có thẻ: tạo thẻ thuộc khách, gán vào dòng (logic ở module đối tượng)
&AtServer
Procedure CreateEquipmentCardsAtServer()
	DocumentObject = FormAttributeToValue("Object");
	DocumentObject.CreateEquipmentCards();
	ValueToFormAttribute(DocumentObject, "Object");
	Modified = True;
EndProcedure

#EndRegion
```

### MaintenanceOrder — Object module

Trên form, `Customer` chỉ đọc (luôn lấy từ chủ thiết bị).

`Equipment` và `Customer` đặt Fill checking = Show error (`Customer` luôn lấy từ chủ thiết bị trong `BeforeWrite`).

```bsl
#Region EventHandlers

// Tạo dựa trên thẻ thiết bị: tự điền các lõi quá hạn hoặc đến hạn trong số ngày cảnh báo
Procedure Filling(FillingData, FillingText, StandardProcessing)
	If Not ValueIsFilled(Status) Then
		Status = Enums.MaintenanceStatuses.Planned;
	EndIf;
	If TypeOf(FillingData) <> Type("CatalogRef.InstalledEquipment") Then
		Return;
	EndIf;
	Equipment = FillingData;
	Customer = FillingData.Owner;
	PlannedDate = BegOfDay(CurrentSessionDate());
	Query = New Query;
	Query.Text =
	"SELECT
	|	FR.Filter AS Filter
	|FROM
	|	InformationRegister.FilterReplacements.SliceLast(, Equipment = &Equipment) AS FR
	|WHERE
	|	FR.NextDueDate <= &Horizon";
	Query.SetParameter("Equipment", Equipment);
	Query.SetParameter("Horizon", CurrentSessionDate() + Constants.DueWarningDays.Get() * 86400);
	Selection = Query.Execute().Select();
	While Selection.Next() Do
		NewRow = Lines.Add();
		NewRow.Item = Selection.Filter;
		NewRow.Quantity = 1;
		NewRow.Price = ServiceServer.GetPrice(Selection.Filter, PlannedDate);
		NewRow.Amount = NewRow.Price;
	EndDo;
EndProcedure

// Giá theo bảng giá tại ngày thực hiện (không gõ tay), tổng tiền, hạn thanh toán; chỉ ghi sổ khi Hoàn thành.
// Ghi sổ từ code không tự kiểm tra điền nên chạy lại kiểm tra để chặn lõi sai cấu hình và ngày trước nghiệm thu.
Procedure BeforeWrite(Cancel, WriteMode, PostingMode)
	If DataExchange.Load Then
		Return;
	EndIf;
	If ValueIsFilled(Equipment) Then
		Customer = Equipment.Owner; // khách luôn là chủ thiết bị, tránh ghi nợ nhầm khách
	EndIf;
	PriceDate = ?(ValueIsFilled(Date), Date, CurrentSessionDate());
	For Each Row In Lines Do
		Row.Price = ServiceServer.GetPrice(Row.Item, PriceDate);
		Row.Amount = Row.Quantity * Row.Price;
	EndDo;
	Total = Lines.Total("Amount");
	PaymentDueDate = BegOfDay(Date) + Customer.PaymentTermDays * 86400;
	If WriteMode = DocumentWriteMode.Posting Then
		If Status <> Enums.MaintenanceStatuses.Completed Then
			PostingServer.ReportError("Chỉ ghi sổ phiếu bảo trì ở trạng thái Hoàn thành.", Cancel);
		ElsIf Not CheckFilling() Then
			Cancel = True;
		EndIf;
	EndIf;
EndProcedure

// Số lượng > 0, lõi không lặp; lõi phải thuộc cấu hình của model; ngày không trước ngày nghiệm thu
Procedure FillCheckProcessing(Cancel, CheckedAttributes)
	SeenFilters = New Map;
	For Each Row In Lines Do
		If Row.Quantity <= 0 Then
			PostingServer.ReportError(StrTemplate("Dòng %1: số lượng phải lớn hơn 0.", Row.LineNumber), Cancel);
		EndIf;
		If Row.Item.ItemType = Enums.ItemTypes.Filter Then
			If SeenFilters.Get(Row.Item) <> Undefined Then
				PostingServer.ReportError(StrTemplate("Dòng %1: lõi %2 bị lặp.", Row.LineNumber, Row.Item), Cancel);
			EndIf;
			SeenFilters.Insert(Row.Item, True);
		EndIf;
	EndDo;
	If Not ValueIsFilled(Equipment) Then
		Return; // kiểm tra điền chuẩn của Equipment báo lỗi
	EndIf;
	Model = Equipment.Model;
	ConfigTable = Model.FilterConfig.Unload();
	For Each Row In Lines Do
		If Row.Item.ItemType = Enums.ItemTypes.Filter
			And ConfigTable.Find(Row.Item, "Filter") = Undefined Then
			PostingServer.ReportError(StrTemplate("Dòng %1: lõi không thuộc cấu hình của model %2.", Row.LineNumber, Model), Cancel);
		EndIf;
	EndDo;
	If BegOfDay(Date) < BegOfDay(Equipment.AcceptanceDate) Then
		PostingServer.ReportError("Ngày thực hiện không được trước ngày nghiệm thu thiết bị.", Cancel);
	EndIf;
EndProcedure

// Ghi giảm tồn lõi/vật tư, ghi nợ, doanh thu mảng Bảo trì, mốc lõi mới
Procedure Posting(Cancel, PostingMode)
	// ghi sổ lại phiếu đã thu tiền có thể làm công nợ âm
	If PostingServer.HasPostedReceipts(Ref) Then
		PostingServer.ReportError("Phiếu bảo trì đã có phiếu thu. Hủy ghi sổ phiếu thu trước khi sửa.", Cancel);
		Return;
	EndIf;
	ItemsArray = New Array;
	For Each Row In Lines Do
		If Row.Item.ItemType <> Enums.ItemTypes.Service Then
			ItemsArray.Add(Row.Item);
		EndIf;
	EndDo;
	PostingServer.LockStock(ItemsArray);

	RegisterRecords.Stock.Write = True;
	RegisterRecords.Sales.Write = True;
	RegisterRecords.FilterReplacements.Write = True;
	RegisterRecords.CustomerSettlements.Write = True;

	ConfigTable = Equipment.Model.FilterConfig.Unload();
	For Each Row In Lines Do
		If Row.Item.ItemType <> Enums.ItemTypes.Service Then
			Record = RegisterRecords.Stock.Add();
			Record.RecordType = AccumulationRecordType.Expense;
			Record.Period = Date;
			Record.Item = Row.Item;
			Record.Quantity = Row.Quantity;
		EndIf;

		Record = RegisterRecords.Sales.Add();
		Record.Period = Date;
		Record.RevenueStream = Enums.RevenueStreams.Maintenance;
		Record.Customer = Customer;
		Record.Item = Row.Item;
		Record.Quantity = Row.Quantity;
		Record.Amount = Row.Amount;

		Config = ConfigTable.Find(Row.Item, "Filter");
		If Row.Item.ItemType = Enums.ItemTypes.Filter And Config <> Undefined Then
			Record = RegisterRecords.FilterReplacements.Add();
			Record.Period = Date; // bắt buộc: Period không tự điền khi ghi từ RegisterRecords (lỗi "Period cannot be empty")
			Record.Equipment = Equipment;
			Record.Filter = Row.Item;
			Record.NextDueDate = AddMonth(BegOfDay(Date), Config.CycleMonths);
		EndIf;
	EndDo;

	Record = RegisterRecords.CustomerSettlements.Add();
	Record.RecordType = AccumulationRecordType.Receipt;
	Record.Period = Date;
	Record.Customer = Customer;
	Record.DebtDocument = Ref;
	Record.Amount = Total;

	RegisterRecords.Write();
	PostingServer.CheckStock(New Boundary(PointInTime(), BoundaryType.Including), ItemsArray, Cancel);
	// phiếu lùi ngày: tồn tại mốc còn đủ nhưng các phiếu xuất sau đó làm tồn hiện tại âm
	If Not Cancel Then
		PostingServer.CheckStock(Undefined, ItemsArray, Cancel);
	EndIf;
EndProcedure

// Hủy ghi sổ: chặn khi đã có phiếu thu
Procedure UndoPosting(Cancel)
	If PostingServer.HasPostedReceipts(Ref) Then
		PostingServer.ReportError("Phiếu bảo trì đã có phiếu thu. Hủy ghi sổ phiếu thu trước.", Cancel);
	EndIf;
EndProcedure

#EndRegion
```

### MaintenanceOrder — Form module

```bsl
#Region FormHeaderItemsEventHandlers

// Chuyển Hoàn thành: ngày chứng từ = ngày hẹn (Trưởng KT sửa nếu làm ngày khác), để ghi sổ đúng ngày thực hiện
&AtClient
Procedure StatusOnChange(Item)
	If Object.Status = PredefinedValue("Enum.MaintenanceStatuses.Completed")
		And ValueIsFilled(Object.PlannedDate) Then
		Object.Date = Object.PlannedDate;
	EndIf;
EndProcedure

#EndRegion
```

### CashReceipt — Object module

```bsl
#Region EventHandlers

// Tạo dựa trên biên bản/phiếu bảo trì: số tiền mặc định = số còn nợ
Procedure Filling(FillingData, FillingText, StandardProcessing)
	If TypeOf(FillingData) <> Type("DocumentRef.InstallationAcceptance")
		And TypeOf(FillingData) <> Type("DocumentRef.MaintenanceOrder") Then
		Return;
	EndIf;
	DebtDocument = FillingData;
	Customer = FillingData.Customer;
	Query = New Query;
	Query.Text =
	"SELECT
	|	CS.AmountBalance AS AmountBalance
	|FROM
	|	AccumulationRegister.CustomerSettlements.Balance(, DebtDocument = &DebtDocument) AS CS";
	Query.SetParameter("DebtDocument", DebtDocument);
	Selection = Query.Execute().Select();
	Amount = ?(Selection.Next(), Selection.AmountBalance, 0);
EndProcedure

// Khách luôn lấy theo chứng từ công nợ. Ghi sổ từ code không tự kiểm tra điền nên chạy lại kiểm tra
Procedure BeforeWrite(Cancel, WriteMode, PostingMode)
	If DataExchange.Load Then
		Return;
	EndIf;
	If ValueIsFilled(DebtDocument) Then
		Customer = DebtDocument.Customer;
	EndIf;
	If WriteMode = DocumentWriteMode.Posting And Not CheckFilling() Then
		Cancel = True;
	EndIf;
EndProcedure

// Ghi giảm nợ, chặn thu quá số còn nợ
Procedure Posting(Cancel, PostingMode)
	If Amount <= 0 Then
		PostingServer.ReportError("Số tiền thu phải lớn hơn 0.", Cancel);
		Return;
	EndIf;

	LockSet = New DataLock;
	LockItem = LockSet.Add("AccumulationRegister.CustomerSettlements");
	LockItem.Mode = DataLockMode.Exclusive;
	LockItem.SetValue("DebtDocument", DebtDocument);
	LockSet.Lock();

	RegisterRecords.CustomerSettlements.Write = True;
	Record = RegisterRecords.CustomerSettlements.Add();
	Record.RecordType = AccumulationRecordType.Expense;
	Record.Period = Date;
	Record.Customer = Customer;
	Record.DebtDocument = DebtDocument;
	Record.Amount = Amount;
	RegisterRecords.Write();

	Query = New Query;
	Query.Text =
	"SELECT
	|	CS.AmountBalance AS AmountBalance
	|FROM
	|	AccumulationRegister.CustomerSettlements.Balance(&Boundary, DebtDocument = &DebtDocument) AS CS
	|WHERE
	|	CS.AmountBalance < 0";
	Query.SetParameter("Boundary", New Boundary(PointInTime(), BoundaryType.Including));
	Query.SetParameter("DebtDocument", DebtDocument);
	Selection = Query.Execute().Select();
	If Selection.Next() Then
		PostingServer.ReportError(StrTemplate("Thu vượt số còn nợ của chứng từ %1 là %2.",
			DebtDocument, -Selection.AmountBalance), Cancel);
		Return;
	EndIf;

	// Phiếu thu lùi ngày: số dư tại mốc của phiếu còn đủ nhưng các phiếu thu sau đó làm số dư hiện tại âm
	Query.Text =
	"SELECT
	|	CS.AmountBalance AS AmountBalance
	|FROM
	|	AccumulationRegister.CustomerSettlements.Balance(, DebtDocument = &DebtDocument) AS CS
	|WHERE
	|	CS.AmountBalance < 0";
	Selection = Query.Execute().Select();
	If Selection.Next() Then
		PostingServer.ReportError(StrTemplate("Thu vượt số còn nợ của chứng từ %1 là %2.",
			DebtDocument, -Selection.AmountBalance), Cancel);
	EndIf;
EndProcedure

#EndRegion
```

### Quotation — Object module

Posting = Deny. Quyết định trạng thái nằm trong hàm của Manager module (`NextStatus`, bên dưới) để kiểm tra tự động được.

```bsl
#Region EventHandlers

// Người phụ trách mặc định là nhân viên đang đăng nhập; báo giá mới ở trạng thái Nháp
Procedure Filling(FillingData, FillingText, StandardProcessing)
	If Not ValueIsFilled(Responsible) Then
		Responsible = ServiceServer.CurrentEmployee();
	EndIf;
	If Not ValueIsFilled(Status) Then
		Status = Enums.QuotationStatuses.Draft;
	EndIf;
EndProcedure

// Số lượng > 0, chiết khấu từ 0 đến 100%
Procedure FillCheckProcessing(Cancel, CheckedAttributes)
	For Each Row In Lines Do
		If Row.Quantity <= 0 Then
			PostingServer.ReportError(StrTemplate("Dòng %1: số lượng phải lớn hơn 0.", Row.LineNumber), Cancel);
		EndIf;
		If Row.DiscountPercent < 0 Or Row.DiscountPercent > 100 Then
			PostingServer.ReportError(StrTemplate("Dòng %1: chiết khấu phải từ 0 đến %2.", Row.LineNumber, "100%"), Cancel);
		EndIf;
	EndDo;
EndProcedure

// Tính lại giá theo ngày báo giá; kiểm soát trạng thái duyệt.
// Write() từ code không tự chạy FillCheckProcessing nên chạy lại kiểm tra ở đây (trừ báo giá đã đánh dấu xóa).
Procedure BeforeWrite(Cancel, WriteMode, PostingMode)
	If DataExchange.Load Then
		Return;
	EndIf;
	If Not DeletionMark And Not CheckFilling() Then
		Cancel = True;
		Return;
	EndIf;
	PriceDate = ?(ValueIsFilled(Date), Date, CurrentSessionDate());
	Threshold = Constants.DiscountApprovalThreshold.Get();
	NeedsApproval = False;
	For Each Row In Lines Do
		Row.Price = ServiceServer.GetPrice(Row.Item, PriceDate); // giá tại ngày báo giá, không nhập tay
		Row.Amount = Round(Row.Quantity * Row.Price * (100 - Row.DiscountPercent) / 100, 0);
		If Row.DiscountPercent > Threshold Then
			NeedsApproval = True;
		EndIf;
	EndDo;
	Total = Lines.Total("Amount");

	// Ref.Status là giá trị đang lưu trong CSDL (trước lần ghi này)
	OldStatus = ?(IsNew(), Enums.QuotationStatuses.Draft, Ref.Status);
	IsApprover = IsInRole("ApproveQuotations") Or IsInRole("FullRights");
	NewStatus = Documents.Quotation.NextStatus(OldStatus, Status, NeedsApproval, IsApprover);
	If NewStatus = Undefined Then
		PostingServer.ReportError("Chỉ Giám đốc được duyệt hoặc từ chối báo giá.", Cancel);
		Return;
	EndIf;
	Status = NewStatus;
EndProcedure

#EndRegion
```

### Quotation — Manager module

```bsl
#Region Public

// Trạng thái báo giá sau khi ghi, hoặc Undefined nếu chuyển trạng thái bị cấm.
Function NextStatus(OldStatus, RequestedStatus, NeedsApproval, IsApprover) Export
	If Not IsApprover Then
		// Chỉ Giám đốc đổi sang Đã duyệt / Từ chối
		If RequestedStatus <> OldStatus
			And (RequestedStatus = Enums.QuotationStatuses.Approved
				Or RequestedStatus = Enums.QuotationStatuses.Rejected) Then
			Return Undefined;
		EndIf;
		// Nhân viên sửa báo giá thì kết quả duyệt cũ mất hiệu lực
		Return ?(NeedsApproval, Enums.QuotationStatuses.PendingApproval, Enums.QuotationStatuses.Draft);
	EndIf;
	If Not ValueIsFilled(RequestedStatus) Or (RequestedStatus = Enums.QuotationStatuses.Draft And NeedsApproval) Then
		Return ?(NeedsApproval, Enums.QuotationStatuses.PendingApproval, Enums.QuotationStatuses.Draft);
	EndIf;
	Return RequestedStatus;
EndFunction

#EndRegion
```

### Quotation — Form module

Cột `Price`, `Amount` và trường `Status` đặt Read only; đổi trạng thái duyệt qua 2 lệnh `Approve`, `Reject` (nút `FormApprove`, `FormReject`).

```bsl
#Region FormEventHandlers

// Lệnh Duyệt/Từ chối chỉ hiện với người có quyền duyệt
&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	CanApprove = IsInRole("ApproveQuotations") Or IsInRole("FullRights");
	Items.FormApprove.Visible = CanApprove;
	Items.FormReject.Visible = CanApprove;
EndProcedure

#EndRegion

#Region FormTableItemsEventHandlersLines

// Đổi mặt hàng, số lượng, chiết khấu: tính lại dòng
&AtClient
Procedure LinesItemOnChange(Item)
	RecalculateRowAtServer(Items.Lines.CurrentRow);
EndProcedure

&AtClient
Procedure LinesQuantityOnChange(Item)
	RecalculateRowAtServer(Items.Lines.CurrentRow);
EndProcedure

&AtClient
Procedure LinesDiscountPercentOnChange(Item)
	RecalculateRowAtServer(Items.Lines.CurrentRow);
EndProcedure

#EndRegion

#Region FormCommandsEventHandlers

// Giám đốc duyệt báo giá
&AtClient
Procedure Approve(Command)
	Object.Status = PredefinedValue("Enum.QuotationStatuses.Approved");
	Write();
EndProcedure

// Giám đốc từ chối báo giá
&AtClient
Procedure Reject(Command)
	Object.Status = PredefinedValue("Enum.QuotationStatuses.Rejected");
	Write();
EndProcedure

#EndRegion

#Region Private

// Giá theo ngày báo giá và thành tiền của một dòng
&AtServer
Procedure RecalculateRowAtServer(RowID)
	Row = Object.Lines.FindByID(RowID);
	PriceDate = ?(ValueIsFilled(Object.Date), Object.Date, CurrentSessionDate());
	Row.Price = ServiceServer.GetPrice(Row.Item, PriceDate);
	Row.Amount = Round(Row.Quantity * Row.Price * (100 - Row.DiscountPercent) / 100, 0);
	Object.Total = Object.Lines.Total("Amount");
EndProcedure

#EndRegion
```

### SalesOrder — Object module

`Quotation` đặt Fill checking = Show error. Bảng `Lines` trên form chỉ đọc.

```bsl
#Region EventHandlers

// Tạo dựa trên báo giá; chặn báo giá bị từ chối hoặc chưa duyệt chiết khấu
Procedure Filling(FillingData, FillingText, StandardProcessing)
	If Not ValueIsFilled(Responsible) Then
		Responsible = ServiceServer.CurrentEmployee();
	EndIf;
	If TypeOf(FillingData) <> Type("DocumentRef.Quotation") Then
		Return;
	EndIf;
	If Not QuotationAllowed(FillingData) Then
		Raise "Báo giá bị từ chối hoặc có chiết khấu vượt ngưỡng chưa được Giám đốc duyệt.";
	EndIf;
	Quotation = FillingData;
	Customer = FillingData.Customer;
	PaymentTermDays = FillingData.Customer.PaymentTermDays;
	Lines.Load(FillingData.Lines.Unload());
	Total = FillingData.Total;
EndProcedure

// Dòng và tổng tiền luôn chép từ báo giá, không sửa riêng trên đơn.
// Write() từ code không tự chạy FillCheckProcessing nên chạy lại kiểm tra ở đây để chặn cả ghi từ code.
Procedure BeforeWrite(Cancel, WriteMode, PostingMode)
	If DataExchange.Load Then
		Return;
	EndIf;
	If ValueIsFilled(Quotation) Then
		Customer = Quotation.Customer;
		Lines.Load(Quotation.Lines.Unload());
		Total = Quotation.Total;
	EndIf;
	If Not DeletionMark And Not CheckFilling() Then
		Cancel = True;
	EndIf;
EndProcedure

// Không lách bằng cách lập đơn tay rồi chọn báo giá chưa duyệt
Procedure FillCheckProcessing(Cancel, CheckedAttributes)
	If ValueIsFilled(Quotation) And Not QuotationAllowed(Quotation) Then
		PostingServer.ReportError("Báo giá bị từ chối hoặc có chiết khấu vượt ngưỡng chưa được Giám đốc duyệt.", Cancel);
	EndIf;
	If ValueIsFilled(Quotation) And OtherOrderExists() Then
		PostingServer.ReportError("Báo giá này đã có đơn hàng.", Cancel);
	EndIf;
EndProcedure

#EndRegion

#Region Private

// Đã có đơn hàng khác (không đánh dấu xóa) cho cùng báo giá
Function OtherOrderExists()
	Query = New Query;
	Query.Text =
	"SELECT TOP 1
	|	Orders.Ref AS Ref
	|FROM
	|	Document.SalesOrder AS Orders
	|WHERE
	|	Orders.Quotation = &Quotation
	|	AND NOT Orders.DeletionMark
	|	AND Orders.Ref <> &Ref";
	Query.SetParameter("Quotation", Quotation);
	Query.SetParameter("Ref", Ref);
	Return Not Query.Execute().IsEmpty();
EndFunction

// Báo giá dùng được để lập đơn: không bị từ chối; có chiết khấu vượt ngưỡng thì phải đã duyệt
Function QuotationAllowed(QuotationRef)
	If QuotationRef.Status = Enums.QuotationStatuses.Rejected Then
		Return False;
	EndIf;
	If QuotationRef.Status = Enums.QuotationStatuses.Approved Then
		Return True;
	EndIf;
	Threshold = Constants.DiscountApprovalThreshold.Get();
	For Each Row In QuotationRef.Lines Do
		If Row.DiscountPercent > Threshold Then
			Return False;
		EndIf;
	EndDo;
	Return True;
EndFunction

#EndRegion
```

## Điểm cần kiểm khi dựng

- Báo giá đã bị Từ chối: nhân viên sửa và ghi lại thì báo giá về Nháp/Chờ duyệt, tức là được nộp lại (chủ đích, đội
  có thể đổi thành khóa báo giá đã từ chối).

- `Record.Period` của `FilterReplacements` (periodicity RecorderPosition, phụ thuộc recorder): phải gán `Period = Date` trong code. Đã thử bỏ dòng này trên nền tảng 8.3.27 (compat 8.3.22): `RegisterRecords.Write` báo "Period cannot be empty", tức nền tảng không tự điền Period từ recorder. Kiểm tự động `FR_Period_EqualsDocDate` xác nhận Period = ngày biên bản; lát cắt cuối đọc đúng (`FR_Hai_GAC_20Dec`, `FR_Hai_PP_10Mar2027`).
- Một báo giá một đơn hàng: `SalesOrder.FillCheckProcessing` chặn khi đã có đơn khác (không đánh dấu xóa) cùng `Quotation`; `BeforeWrite` luôn chạy `CheckFilling()` nên cả ghi từ code cũng bị chặn (kiểm tự động `SO_SecondForQuote`).
- Điểm vào build: `DemoDataServer` không còn Server call; client chỉ gọi được `BuildServerCall`, module này kiểm quyền Administration (kiểm tự động `Build_EntryGuarded`).
- Hủy ghi sổ phiếu nhập kiểm theo số dư hiện tại (có chủ ý): không cho hủy khi tồn đã xuất hết phần của phiếu đó.
- Phiếu bảo trì chuyển Hoàn thành đặt ngày 00:00 của ngày hẹn; nhiều phiếu cùng ngày ghi sổ theo vị trí chứng từ (thời điểm, rồi thứ tự ghi), đúng với register theo vị trí recorder.
- `Filling` có được gọi khi tạo mới tương tác không có chứng từ gốc (để tự điền `Responsible`); nếu không, chuyển phần
  điền `Responsible` sang `OnCreateAtServer` của form.
- `RegisterRecords.Stock.Clear()` + `Write()` trong `UndoPosting` xóa đúng bản ghi của chứng từ trước khi kiểm tồn.
- Quyền đọc ở các sự kiện không đặc quyền (`Filling`, `BeforeWrite`, `FillCheckProcessing`): đã đối chiếu với
  `roles-matrix.md` (ví dụ Kỹ thuật viên đọc được `SalesOrder` để lập biên bản).
