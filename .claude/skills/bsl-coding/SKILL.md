---
name: bsl-coding
description: Mẫu code BSL (1C:Enterprise 8.3, biến thể English) đúng tài liệu nền tảng - ghi sổ chứng từ, kiểm soát số dư, tạo dựa trên, form, truy vấn, nạp dữ liệu mẫu, tạo user, chạy tự động khi build. Dùng trước khi viết hoặc review bất kỳ module .bsl nào.
---

# Viết BSL đúng chuẩn

Nguồn sự thật: Syntax Assistant của nền tảng đã cài (Designer → Help → Syntax Assistant). Mẫu dưới đây dùng biến thể
**English**. Nếu đội chọn biến thể Russian, dịch từ khóa tương ứng, không trộn.

## 1. Ghi sổ chứng từ (ObjectModule của Document)

```bsl
#Region EventHandlers

// Ghi sổ: tăng công nợ học viên theo hóa đơn
Procedure Posting(Cancel, PostingMode)

	RegisterRecords.TuitionDebts.Write = True;
	For Each Row In Items Do
		Record = RegisterRecords.TuitionDebts.Add();
		Record.RecordType = AccumulationRecordType.Receipt;
		Record.Period = Date;
		Record.Student = Student;
		Record.Course = Row.Course;
		Record.Amount = Row.Amount;
	EndDo;

EndProcedure

#EndRegion
```

Ghi giảm: `AccumulationRecordType.Expense`. Register loại Turnovers không có RecordType.

## 2. Kiểm soát không âm (xuất kho, thu tiền vượt nợ)

```bsl
Procedure Posting(Cancel, PostingMode)

	// Khóa dữ liệu theo các chiều sẽ ghi
	Lock = New DataLock;
	LockItem = Lock.Add("AccumulationRegister.Stock");
	LockItem.Mode = DataLockMode.Exclusive;
	LockItem.DataSource = Items;
	LockItem.UseFromDataSource("Item", "Item");
	LockItem.SetValue("Warehouse", Warehouse);
	Lock.Lock();

	RegisterRecords.Stock.Write = True;
	For Each Row In Items Do
		Record = RegisterRecords.Stock.Add();
		Record.RecordType = AccumulationRecordType.Expense;
		Record.Period = Date;
		Record.Warehouse = Warehouse;
		Record.Item = Row.Item;
		Record.Quantity = Row.Quantity;
	EndDo;
	RegisterRecords.Write();

	// Kiểm tra số dư sau khi ghi
	Query = New Query;
	Query.Text =
	"SELECT
	|	StockBalance.Item AS Item,
	|	StockBalance.QuantityBalance AS QuantityBalance
	|FROM
	|	AccumulationRegister.Stock.Balance(
	|			&Boundary,
	|			Warehouse = &Warehouse
	|				AND Item IN (&Items)) AS StockBalance
	|WHERE
	|	StockBalance.QuantityBalance < 0";
	Query.SetParameter("Boundary", New Boundary(PointInTime(), BoundaryType.Including));
	Query.SetParameter("Warehouse", Warehouse);
	Query.SetParameter("Items", Items.UnloadColumn("Item"));
	Selection = Query.Execute().Select();
	While Selection.Next() Do
		UserMessage = New UserMessage;
		UserMessage.Text = StrTemplate("Không đủ tồn: %1, thiếu %2", Selection.Item, -Selection.QuantityBalance);
		UserMessage.Message();
		Cancel = True;
	EndDo;

EndProcedure
```

## 3. Tạo dựa trên (Filling) — nối quy trình

Bật `BasedOn` trong metadata của chứng từ đích, rồi trong ObjectModule:

```bsl
Procedure Filling(FillingData, FillingText, StandardProcessing)

	If TypeOf(FillingData) = Type("DocumentRef.Enrollment") Then
		Student = FillingData.Student;
		For Each SourceRow In FillingData.Courses Do
			NewRow = Items.Add();
			NewRow.Course = SourceRow.Course;
			NewRow.Amount = SourceRow.Amount;
		EndDo;
		BasisDocument = FillingData;
	EndIf;

EndProcedure
```

## 4. Kiểm tra điền dữ liệu

Ưu tiên thuộc tính `FillChecking = ShowError` trong metadata. Kiểm tra phức tạp:

```bsl
Procedure FillCheckProcessing(Cancel, CheckedAttributes)
	If EndDate < StartDate Then
		UserMessage = New UserMessage;
		UserMessage.Text = "Ngày kết thúc phải sau ngày bắt đầu";
		UserMessage.Field = "EndDate";
		UserMessage.SetData(ThisObject);
		UserMessage.Message();
		Cancel = True;
	EndIf;
EndProcedure
```

## 5. Form (managed)

```bsl
&AtClient
Procedure ItemsQuantityOnChange(Item)
	CurrentRow = Items.Items.CurrentData;
	CurrentRow.Amount = CurrentRow.Quantity * CurrentRow.Price;
	CalculateTotal();
EndProcedure

&AtClient
Procedure CalculateTotal()
	Object.TotalAmount = Object.Items.Total("Amount");
EndProcedure

&AtServer
Procedure FillPricesAtServer()
	// đọc giá mới nhất từ Information register
	Query = New Query(
	"SELECT Prices.Course AS Course, Prices.Price AS Price
	|FROM InformationRegister.TuitionPrices.SliceLast(&Date, ) AS Prices");
	Query.SetParameter("Date", Object.Date);
	// ...
EndProcedure
```

Quy tắc: client chỉ xử lý giao diện; truy vấn trong `&AtServer`/`&AtServerNoContext` hoặc common module Server + ServerCall.

## 6. Đọc Information register

```bsl
// Giá tại một ngày
Filter = New Structure("Course", Course);
Values = InformationRegisters.TuitionPrices.GetLast(Date, Filter);
Price = Values.Price;
```

## 7. Nạp dữ liệu mẫu (CommonModule `DemoDataServer`: chỉ Server, không ServerCall)

```bsl
#Region Public

// Nạp toàn bộ dữ liệu mẫu và tạo user. Gọi một lần khi build.
Procedure FillAll() Export
	FillCatalogs();
	FillInformationRegisters();
	FillDocuments();
	CreateUsers();
EndProcedure

// Ghi số bản ghi từng đối tượng ra file để build kiểm tra (>= 5)
Procedure WriteRecordCounts(FilePath) Export
	Text = New TextDocument;
	AddCounts(Text, Metadata.Catalogs, "Catalog");
	AddCounts(Text, Metadata.Documents, "Document");
	AddCounts(Text, Metadata.InformationRegisters, "InformationRegister");
	AddCounts(Text, Metadata.AccumulationRegisters, "AccumulationRegister");
	For Each User In InfoBaseUsers.GetUsers() Do
		RoleNames = New Array;
		For Each Role In User.Roles Do
			RoleNames.Add(Role.Name);
		EndDo;
		Text.AddLine(StrTemplate("User	%1	%2	%3", User.Name, StrConcat(RoleNames, ","),
			?(User.PasswordIsSet, "HAS_PASSWORD", "NO_PASSWORD")));
	EndDo;
	Text.Write(FilePath, TextEncoding.UTF8);
EndProcedure

#EndRegion

#Region Private

Procedure AddCounts(Text, Collection, Kind)
	For Each MetadataObject In Collection Do
		Query = New Query("SELECT COUNT(*) AS Cnt FROM " + Kind + "." + MetadataObject.Name);
		Selection = Query.Execute().Select();
		Selection.Next();
		Text.AddLine(StrTemplate("%1.%2	%3", Kind, MetadataObject.Name, Selection.Cnt));
	EndDo;
EndProcedure

Function CatalogItem(Description, Code = "") 
	// mẫu tìm-hoặc-tạo; nhân bản cho từng Catalog
	Ref = Catalogs.Students.FindByDescription(Description, True);
	If Not Ref.IsEmpty() Then
		Return Ref;
	EndIf;
	NewItem = Catalogs.Students.CreateItem();
	NewItem.Description = Description;
	NewItem.Write();
	Return NewItem.Ref;
EndFunction

Procedure FillInformationRegisters()
	RecordManager = InformationRegisters.TuitionPrices.CreateRecordManager();
	RecordManager.Period = Date(2026, 9, 1);
	RecordManager.Course = Catalogs.Courses.FindByDescription("IELTS 6.5+");
	RecordManager.Price = 12000000;
	RecordManager.Write();
EndProcedure

Procedure FillDocuments()
	Doc = Documents.TuitionInvoice.CreateDocument();
	Doc.Date = Date(2026, 9, 5, 9, 30, 0);
	Doc.Student = Catalogs.Students.FindByDescription("Nguyễn Minh Anh");
	// ... điền tabular section
	Doc.Write(DocumentWriteMode.Posting);
EndProcedure

// Tạo tài khoản không mật khẩu. Admin (FullRights) phải tạo đầu tiên.
Procedure CreateUsers()
	CreateUser("Admin", "Quản trị hệ thống", "FullRights");
	CreateUser("TuVan", "Nguyễn Thu Hà (Tư vấn)", "Consultant");
	// ...
EndProcedure

Procedure CreateUser(Name, FullName, RoleName)
	User = InfoBaseUsers.FindByName(Name);
	If User = Undefined Then
		User = InfoBaseUsers.CreateUser();
	EndIf;
	User.Name = Name;
	User.FullName = FullName;
	User.StandardAuthentication = True;
	User.ShowInList = True;
	User.Roles.Clear();
	User.Roles.Add(Metadata.Roles.Find(RoleName));
	User.Write();
EndProcedure

#EndRegion
```

Không gán `User.Password` (đề yêu cầu không mật khẩu).

`DemoDataServer` chỉ Server (không ServerCall) nên client không gọi trực tiếp được. Điểm vào duy nhất là CommonModule
`BuildServerCall` (Server + ServerCall): `FillAll`, `WriteRecordCounts`, mỗi thủ tục kiểm `AccessRight("Administration", Metadata)`
rồi mới gọi `DemoDataServer`.

Tự kiểm (`Check<TAB>Tên<TAB>PASS|FAIL`) nằm ở CommonModule `SelfCheckServer`, thủ tục `RunChecks`; `DemoDataServer.WriteRecordCounts` gọi nó. Thêm kiểm mới vào đó, không vào `DemoDataServer`.

## 8. Chạy tự động khi build (Ext/ManagedApplicationModule.bsl)

Build gọi `1cv8 ENTERPRISE ... /C "SeedDemoData;<đường dẫn file đếm>"` hoặc `/C "RecordCounts;<file>"`.
`OnStart` gọi `BuildServerCall` (đã kiểm `AccessRight("Administration", Metadata)`), không gọi `DemoDataServer` trực tiếp.

```bsl
Procedure OnStart()
	If StrStartsWith(LaunchParameter, "SeedDemoData") Or StrStartsWith(LaunchParameter, "RecordCounts") Then
		Parts = StrSplit(LaunchParameter, ";");
		If Parts[0] = "SeedDemoData" Then
			BuildServerCall.FillAll();
		EndIf;
		If Parts.Count() > 1 Then
			BuildServerCall.WriteRecordCounts(Parts[1]);
		EndIf;
		Exit(False);
	EndIf;
EndProcedure
```

## 9. Những lỗi bị trừ điểm hay gặp

- Gọi `Catalogs.X...`, `Query` ở `&AtClient` → sai kiến trúc client/server.
- Quên `RegisterRecords.X.Write = True` → chứng từ ghi sổ nhưng register trống.
- Tính tồn kho bằng cách cộng chứng từ thay vì đọc `Balance` của Accumulation register.
- Dùng Information register để lưu đại lượng cộng dồn.
- Lặp `Selection` lồng nhau thay vì một truy vấn có JOIN.
- Hàm không tồn tại (hàm của thư viện BSP như `CommonClientServer.MessageToUser` khi cấu hình không có BSP).
