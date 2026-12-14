// Dữ liệu mẫu và tài khoản người dùng cho bài thi.
// Gọi khi build: 1cv8 ENTERPRISE ... /C "SeedDemoData;<file đếm>" (xem scripts/seed-data.ps1).
// Chỉ dùng hàm có trong Syntax Assistant của nền tảng.

#Region Public

// Nạp toàn bộ dữ liệu mẫu và tạo user. Thứ tự: Catalog -> Information register -> Document -> User.
Procedure FillAll() Export
	
	FillConstants();
	FillCatalogs();
	FillInformationRegisters();
	FillDocuments();
	CreateUsers();
	
EndProcedure

// Ghi số bản ghi của từng đối tượng và danh sách user ra file (build kiểm tra >= 5).
//
// Parameters:
//  FilePath - String - đường dẫn file kết quả trên máy chạy server (chế độ file: chính máy build).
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
	
	SelfCheckServer.RunChecks(Text);
	
	Text.Write(FilePath, TextEncoding.UTF8);
	
EndProcedure

// Hàng hóa theo tên; chưa có thì tạo phần tử trơn (seed tạo đủ thuộc tính trước nên chỉ dùng để tra).
Function ItemRef(Description) Export
	
	Return FindOrCreate(Catalogs.Items, Description);
	
EndFunction

// Nhân viên theo họ tên (tìm-hoặc-tạo).
Function EmployeeRef(Description) Export
	
	Return FindOrCreate(Catalogs.Employees, Description);
	
EndFunction

// Nhà cung cấp theo tên (tìm-hoặc-tạo).
Function SupplierRef(Description) Export
	
	Return FindOrCreate(Catalogs.Suppliers, Description);
	
EndFunction

// Khách hàng theo tên (tìm-hoặc-tạo).
Function CustomerRef(Description) Export
	
	Return FindOrCreate(Catalogs.Customers, Description);
	
EndFunction

// Máy lọc mới chưa ghi, chưa có cấu hình lõi: dùng cho kiểm tra ghi bị từ chối.
Function NewEquipment(Description) Export
	
	Item = Catalogs.Items.CreateItem();
	Item.Description = Description;
	Item.Parent = FindOrCreate(Catalogs.Items, "Máy gia đình", Undefined, True);
	Item.ItemType = Enums.ItemTypes.Equipment;
	Return Item;
	
EndFunction

// Giá bán của mặt hàng tại ngày (seed-plan "Items và giá"): đợt 1 từ 01/06/2026, đợt 2 từ 01/11/2026.
// Nguồn duy nhất của giá mẫu; nạp ItemPrices cũng dùng hàm này.
Function SalePrice(ItemDescription, OnDate) Export
	
	Rows = New Array;
	Rows.Add("Lõi PP 5 micron|120000|130000");
	Rows.Add("Lõi than hoạt tính GAC|180000|190000");
	Rows.Add("Lõi than nén CTO|200000|210000");
	Rows.Add("Màng RO 100 GPD|850000|890000");
	Rows.Add("Lõi khoáng đá|250000|250000");
	Rows.Add("Màng UF công nghiệp|1500000|1600000");
	Rows.Add("Máy lọc RO 9 lõi gia đình|7900000|8200000");
	Rows.Add("Máy lọc RO 10 lõi nóng lạnh|11500000|11900000");
	Rows.Add("Máy lọc RO 8 lõi để gầm|6500000|6700000");
	Rows.Add("Máy lọc RO bán công nghiệp 50 L/h|28000000|29000000");
	Rows.Add("Hệ thống lọc tổng đầu nguồn 1 m³/h|45000000|46500000");
	Rows.Add("Ống PE 6 mm|15000|15000");
	Rows.Add("Van khóa nước 21|50000|50000");
	Rows.Add("Bộ đường ống inox lắp đặt|1200000|1250000");
	Rows.Add("Bình áp 11 lít|450000|450000");
	Rows.Add("Lắp đặt máy gia đình|300000|300000");
	Rows.Add("Lắp đặt hệ thống công nghiệp|3000000|3000000");
	Rows.Add("Công thay lõi|100000|100000");
	Rows.Add("Vệ sinh màng RO|200000|200000");
	Rows.Add("Kiểm tra chỉ số TDS|50000|50000");
	For Each RowText In Rows Do
		Parts = StrSplit(RowText, "|");
		If Parts[0] = ItemDescription Then
			Return Number(?(OnDate >= Date(2026, 11, 1), Parts[2], Parts[1]));
		EndIf;
	EndDo;
	Raise StrTemplate("Không có giá bán của mặt hàng %1", ItemDescription);
	
EndFunction

// Phiếu nhập một dòng, chưa ghi: dùng cho kiểm tra ghi bị từ chối.
Function NewReceipt(ItemDescription, Quantity) Export
	
	Doc = Documents.GoodsReceipt.CreateDocument();
	Doc.Date = Date(2026, 12, 3, 8, 0, 0);
	Doc.Supplier = SupplierRef("Công ty CP Lõi Lọc Sao Mai");
	Row = Doc.Goods.Add();
	Row.Item = ItemRef(ItemDescription);
	Row.Quantity = Quantity;
	Row.Price = 1000;
	Return Doc;
	
EndFunction

// Báo giá chưa ghi: LinesText dạng "Mặt hàng:số lượng:chiết khấu %;..." (số lượng mặc định 1, chiết khấu mặc định 0).
// Người phụ trách là người phụ trách khách hàng; giá và trạng thái do Quotation.BeforeWrite tính.
Function NewQuotation(CustomerDescription, QuoteDate, LinesText) Export
	
	Customer = CustomerRef(CustomerDescription);
	Doc = Documents.Quotation.CreateDocument();
	Doc.Date = QuoteDate;
	Doc.Customer = Customer;
	Doc.Responsible = Customer.Manager;
	Doc.Status = Enums.QuotationStatuses.Draft;
	Doc.ValidUntil = BegOfDay(QuoteDate) + 30 * 86400;
	For Each LineText In StrSplit(LinesText, ";", False) Do
		Parts = StrSplit(LineText, ":");
		Row = Doc.Lines.Add();
		Row.Item = ItemRef(Parts[0]);
		Row.Quantity = ?(Parts.Count() > 1, Number(Parts[1]), 1);
		Row.DiscountPercent = ?(Parts.Count() > 2, Number(Parts[2]), 0);
	EndDo;
	Return Doc;
	
EndFunction

// Đơn hàng mới nhất của khách hàng theo tên; ref rỗng nếu chưa có.
Function OrderRef(CustomerDescription) Export
	
	Return LastDocumentRef("SalesOrder", CustomerDescription);
	
EndFunction

// Báo giá mới nhất của khách hàng theo tên; ref rỗng nếu chưa có.
Function QuotationRef(CustomerDescription) Export
	
	Return LastDocumentRef("Quotation", CustomerDescription);
	
EndFunction

// Phiếu xuất kho mới nhất của khách hàng theo tên; ref rỗng nếu chưa có.
Function GoodsIssueRef(CustomerDescription) Export
	
	Return LastDocumentRef("GoodsIssue", CustomerDescription);
	
EndFunction

// Biên bản nghiệm thu mới nhất của khách hàng theo tên; ref rỗng nếu chưa có.
Function AcceptanceRef(CustomerDescription) Export
	
	Return LastDocumentRef("InstallationAcceptance", CustomerDescription);
	
EndFunction

// Thẻ thiết bị theo số serial; ref rỗng nếu chưa có.
Function EquipmentRef(Serial) Export
	
	Query = New Query;
	Query.Text =
	"SELECT TOP 1
	|	Equipment.Ref AS Ref
	|FROM
	|	Catalog.InstalledEquipment AS Equipment
	|WHERE
	|	Equipment.SerialNumber = &Serial";
	Query.SetParameter("Serial", Serial);
	Selection = Query.Execute().Select();
	If Selection.Next() Then
		Return Selection.Ref;
	EndIf;
	Return Catalogs.InstalledEquipment.EmptyRef();
	
EndFunction

// Phiếu bảo trì chưa ghi cho thẻ thiết bị theo serial: Status = tên giá trị MaintenanceStatuses ("Planned", "Completed"),
// LinesText dạng "Mặt hàng:số lượng;..." (số lượng mặc định 1). Giá, tổng tiền, hạn thanh toán do BeforeWrite tính.
Function NewMaintenance(Serial, MaintenanceDate, Status, LinesText) Export
	
	Card = EquipmentRef(Serial);
	Doc = Documents.MaintenanceOrder.CreateDocument();
	Doc.Date = MaintenanceDate;
	Doc.Equipment = Card;
	Doc.Customer = Card.Owner;
	Doc.PlannedDate = BegOfDay(MaintenanceDate);
	Doc.Status = Enums.MaintenanceStatuses[Status];
	For Each LineText In StrSplit(LinesText, ";", False) Do
		Parts = StrSplit(LineText, ":");
		Row = Doc.Lines.Add();
		Row.Item = ItemRef(Parts[0]);
		Row.Quantity = ?(Parts.Count() > 1, Number(Parts[1]), 1);
	EndDo;
	Return Doc;
	
EndFunction

// Phiếu bảo trì của khách hàng theo tên, trong ngày MaintenanceDate (giờ bỏ qua); ref rỗng nếu chưa có.
Function MaintenanceRef(CustomerDescription, MaintenanceDate) Export
	
	Query = New Query;
	Query.Text =
	"SELECT TOP 1
	|	Docs.Ref AS Ref
	|FROM
	|	Document.MaintenanceOrder AS Docs
	|WHERE
	|	Docs.Customer = &Customer
	|	AND Docs.Date BETWEEN &Begin AND &End
	|
	|ORDER BY
	|	Docs.Date DESC";
	Query.SetParameter("Customer", CustomerRef(CustomerDescription));
	Query.SetParameter("Begin", BegOfDay(MaintenanceDate));
	Query.SetParameter("End", EndOfDay(MaintenanceDate));
	Selection = Query.Execute().Select();
	If Selection.Next() Then
		Return Selection.Ref;
	EndIf;
	Return Documents.MaintenanceOrder.EmptyRef();
	
EndFunction

// Phiếu thu chưa ghi cho chứng từ công nợ (biên bản hoặc phiếu bảo trì): MethodName = tên giá trị PaymentMethods ("Cash", "BankTransfer").
Function NewCashReceipt(DebtDocument, ReceiptDate, MethodName, Amount) Export
	
	Doc = Documents.CashReceipt.CreateDocument();
	Doc.Fill(DebtDocument);
	Doc.Date = ReceiptDate;
	Doc.PaymentMethod = Enums.PaymentMethods[MethodName];
	Doc.Amount = Amount;
	Return Doc;
	
EndFunction

#EndRegion

#Region Private

// Chứng từ mới nhất của khách hàng (DocumentName có thuộc tính Customer); ref rỗng nếu chưa có.
Function LastDocumentRef(DocumentName, CustomerDescription)
	
	Query = New Query;
	Query.Text =
	"SELECT TOP 1
	|	Docs.Ref AS Ref
	|FROM
	|	Document." + DocumentName + " AS Docs
	|WHERE
	|	Docs.Customer = &Customer
	|
	|ORDER BY
	|	Docs.Date DESC";
	Query.SetParameter("Customer", CustomerRef(CustomerDescription));
	Selection = Query.Execute().Select();
	If Selection.Next() Then
		Return Selection.Ref;
	EndIf;
	Return Documents[DocumentName].EmptyRef();
	
EndFunction

Procedure AddCounts(Text, Collection, Kind)
	
	For Each MetadataObject In Collection Do
		Query = New Query("SELECT COUNT(*) AS Cnt FROM " + Kind + "." + MetadataObject.Name);
		Selection = Query.Execute().Select();
		Selection.Next();
		Text.AddLine(StrTemplate("%1.%2	%3", Kind, MetadataObject.Name, Format(Selection.Cnt, "NG=0")));
	EndDo;
	
EndProcedure

// Catalog: mỗi Catalog tối thiểu 05 phần tử (mục 5.5). Viết tìm-hoặc-tạo để chạy lại không nhân đôi.
Procedure FillCatalogs()
	
	For Each Name In StrSplit("Ban giám đốc;Kinh doanh;Kỹ thuật;Kho;Kế toán;Hành chính – IT", ";") Do
		FindOrCreate(Catalogs.Departments, Name);
	EndDo;
	For Each Name In StrSplit("cái;bộ;chiếc;mét;lõi;lần", ";") Do
		FindOrCreate(Catalogs.Units, Name);
	EndDo;
	For Each Name In StrSplit("Công ty CP Thiết bị Lọc Nước Á Đông;Công ty TNHH Màng Lọc Việt;"
		+ "Công ty TNHH Vật tư Đường ống Bắc Bộ;Công ty CP Lõi Lọc Sao Mai;"
		+ "Công ty TNHH Nhập khẩu Thiết bị Nước Hoàn Cầu", ";") Do
		SupplierRef(Name);
	EndDo;
	For Each Name In StrSplit("KV1 – Trung tâm;KV2 – Phía Đông;KV3 – Phía Tây;KV4 – Phía Bắc;KV5 – Ven biển;"
		+ "KV6 – Khu công nghiệp", ";") Do
		FindOrCreate(Catalogs.ServiceAreas, Name);
	EndDo;
	For Each Name In StrSplit("Hộ gia đình;Nhà hàng – khách sạn;Trường học;Bệnh viện – phòng khám;Nhà máy – KCN", ";") Do
		FindOrCreate(Catalogs.CustomerSegments, Name);
	EndDo;
	FillEmployees();
	FillItems();
	FillCustomers();
	
EndProcedure

// Tham số hệ thống (seed-plan, dòng Constant).
Procedure FillConstants()
	
	Constants.DiscountApprovalThreshold.Set(10);
	Constants.DueWarningDays.Set(14);
	
EndProcedure

// Khách hàng: Description | Loại | Nhóm | Khu vực | Số ngày được nợ | Phụ trách | Địa chỉ | Điện thoại (hư cấu).
Procedure FillCustomers()
	
	Rows = New Array;
	Rows.Add("Anh Nguyễn Văn Hải|Individual|Hộ gia đình|KV1 – Trung tâm|0|Nguyễn Thị Lan|"
		+ "Số 12 phố Điện Biên Phủ, quận Hồng Bàng, Hải Phòng|0900 000 001");
	Rows.Add("Chị Trần Thị Hoa|Individual|Hộ gia đình|KV2 – Phía Đông|0|Nguyễn Thị Lan|"
		+ "Số 45 đường Lê Hồng Phong, quận Hải An, Hải Phòng|0900 000 002");
	Rows.Add("Anh Lê Quang Vinh|Individual|Hộ gia đình|KV3 – Phía Tây|0|Nguyễn Thị Lan|"
		+ "Số 8 đường Nguyễn Văn Linh, quận Lê Chân, Hải Phòng|0900 000 003");
	Rows.Add("Chị Phạm Thu Hằng|Individual|Hộ gia đình|KV4 – Phía Bắc|0|Nguyễn Thị Lan|"
		+ "Số 27 đường Phạm Văn Đồng, quận Kiến An, Hải Phòng|0900 000 004");
	Rows.Add("Nhà hàng Hải sản Biển Xanh|Organization|Nhà hàng – khách sạn|KV5 – Ven biển|15|Phạm Quốc Bảo|"
		+ "Số 3 đường Đồ Sơn, quận Đồ Sơn, Hải Phòng|0900 000 005");
	Rows.Add("Trường Tiểu học Hoa Sen|Organization|Trường học|KV2 – Phía Đông|30|Phạm Quốc Bảo|"
		+ "Số 60 đường Lạch Tray, quận Ngô Quyền, Hải Phòng|0900 000 006");
	Rows.Add("Phòng khám Đa khoa An Tâm|Organization|Bệnh viện – phòng khám|KV1 – Trung tâm|30|Phạm Quốc Bảo|"
		+ "Số 19 phố Trần Phú, quận Ngô Quyền, Hải Phòng|0900 000 007");
	Rows.Add("Công ty TNHH May mặc Minh Phát|Organization|Nhà máy – KCN|KV6 – Khu công nghiệp|30|Phạm Quốc Bảo|"
		+ "Lô CN5, khu công nghiệp Đình Vũ, quận Hải An, Hải Phòng|0900 000 008");
	For Each RowText In Rows Do
		Parts = StrSplit(RowText, "|", True);
		Fields = New Structure;
		Fields.Insert("CustomerType", Enums.CustomerTypes[Parts[1]]);
		Fields.Insert("Segment", FindOrCreate(Catalogs.CustomerSegments, Parts[2]));
		Fields.Insert("ServiceArea", FindOrCreate(Catalogs.ServiceAreas, Parts[3]));
		Fields.Insert("PaymentTermDays", Number(Parts[4]));
		Fields.Insert("Manager", EmployeeRef(Parts[5]));
		Fields.Insert("Address", Parts[6]);
		Fields.Insert("Phone", Parts[7]);
		FindOrCreate(Catalogs.Customers, Parts[0], Fields);
	EndDo;
	
EndProcedure

// Nhân viên: Description | Bộ phận | Chức danh | UserName (khớp tài khoản infobase).
Procedure FillEmployees()
	
	Rows = New Array;
	Rows.Add("Trần Minh Đức|Ban giám đốc|Giám đốc|GiamDoc");
	Rows.Add("Lê Thu Hà|Kinh doanh|Trưởng phòng kinh doanh|");
	Rows.Add("Phạm Quốc Bảo|Kinh doanh|NV kinh doanh dự án|");
	Rows.Add("Nguyễn Thị Lan|Kinh doanh|NV kinh doanh – CSKH|KinhDoanh");
	Rows.Add("Vũ Đình Khôi|Kỹ thuật|Trưởng kỹ thuật|TruongKyThuat");
	Rows.Add("Đỗ Văn Nam|Kỹ thuật|Kỹ thuật viên|KyThuatVien");
	Rows.Add("Hoàng Văn Tùng|Kỹ thuật|Kỹ thuật viên|");
	Rows.Add("Bùi Thị Mai|Kho|Thủ kho|ThuKho");
	Rows.Add("Đặng Thu Trang|Kế toán|Kế toán công nợ|KeToan");
	For Each RowText In Rows Do
		Parts = StrSplit(RowText, "|", True);
		Fields = New Structure;
		Fields.Insert("Department", FindOrCreate(Catalogs.Departments, Parts[1]));
		Fields.Insert("Position", Parts[2]);
		Fields.Insert("UserName", Parts[3]);
		FindOrCreate(Catalogs.Employees, Parts[0], Fields);
	EndDo;
	
EndProcedure

// Hàng hóa: nhóm, rồi lõi lọc (trước), rồi máy kèm cấu hình lõi. Giá nằm ở ItemPrices, không ở đây.
Procedure FillItems()
	
	Groups = New Map;
	For Each Name In StrSplit("Lõi lọc;Máy gia đình;Máy bán công nghiệp;Vật tư;Dịch vụ", ";") Do
		Groups.Insert(Name, FindOrCreate(Catalogs.Items, Name, Undefined, True));
	EndDo;
	
	// Nhóm | Mặt hàng | Loại | ĐVT | Cấu hình lõi (viết tắt lõi + chu kỳ tháng)
	Rows = New Array;
	Rows.Add("Lõi lọc|Lõi PP 5 micron|Filter|lõi|");
	Rows.Add("Lõi lọc|Lõi than hoạt tính GAC|Filter|lõi|");
	Rows.Add("Lõi lọc|Lõi than nén CTO|Filter|lõi|");
	Rows.Add("Lõi lọc|Màng RO 100 GPD|Filter|lõi|");
	Rows.Add("Lõi lọc|Lõi khoáng đá|Filter|lõi|");
	Rows.Add("Lõi lọc|Màng UF công nghiệp|Filter|lõi|");
	Rows.Add("Vật tư|Ống PE 6 mm|Material|mét|");
	Rows.Add("Vật tư|Van khóa nước 21|Material|chiếc|");
	Rows.Add("Vật tư|Bộ đường ống inox lắp đặt|Material|bộ|");
	Rows.Add("Vật tư|Bình áp 11 lít|Material|chiếc|");
	Rows.Add("Dịch vụ|Lắp đặt máy gia đình|Service|lần|");
	Rows.Add("Dịch vụ|Lắp đặt hệ thống công nghiệp|Service|lần|");
	Rows.Add("Dịch vụ|Công thay lõi|Service|lần|");
	Rows.Add("Dịch vụ|Vệ sinh màng RO|Service|lần|");
	Rows.Add("Dịch vụ|Kiểm tra chỉ số TDS|Service|lần|");
	Rows.Add("Máy gia đình|Máy lọc RO 9 lõi gia đình|Equipment|cái|PP 3, GAC 6, CTO 6, RO 24, Khoáng 12");
	Rows.Add("Máy gia đình|Máy lọc RO 10 lõi nóng lạnh|Equipment|cái|PP 3, GAC 6, CTO 6, RO 24, Khoáng 12");
	Rows.Add("Máy gia đình|Máy lọc RO 8 lõi để gầm|Equipment|cái|PP 3, CTO 6, RO 24, Khoáng 12");
	Rows.Add("Máy bán công nghiệp|Máy lọc RO bán công nghiệp 50 L/h|Equipment|cái|PP 3, GAC 6, RO 24");
	Rows.Add("Máy bán công nghiệp|Hệ thống lọc tổng đầu nguồn 1 m³/h|Equipment|bộ|PP 3, GAC 6, UF 12");
	
	FilterNames = New Map;
	FilterNames.Insert("PP", "Lõi PP 5 micron");
	FilterNames.Insert("GAC", "Lõi than hoạt tính GAC");
	FilterNames.Insert("CTO", "Lõi than nén CTO");
	FilterNames.Insert("RO", "Màng RO 100 GPD");
	FilterNames.Insert("Khoáng", "Lõi khoáng đá");
	FilterNames.Insert("UF", "Màng UF công nghiệp");
	
	For Each RowText In Rows Do
		Parts = StrSplit(RowText, "|", True);
		If Not Catalogs.Items.FindByDescription(Parts[1], True).IsEmpty() Then
			Continue;
		EndIf;
		Item = Catalogs.Items.CreateItem();
		Item.Description = Parts[1];
		Item.Parent = Groups[Parts[0]];
		Item.ItemType = Enums.ItemTypes[Parts[2]];
		Item.Unit = FindOrCreate(Catalogs.Units, Parts[3]);
		For Each Entry In StrSplit(Parts[4], ",", False) Do
			Pair = StrSplit(TrimAll(Entry), " ", False);
			Row = Item.FilterConfig.Add();
			Row.Filter = ItemRef(FilterNames[Pair[0]]);
			Row.CycleMonths = Number(Pair[1]);
		EndDo;
		Item.Write();
	EndDo;
	
EndProcedure

// Tìm theo Description, chưa có thì tạo (Fields: Structure thuộc tính điền khi tạo mới).
Function FindOrCreate(Manager, Description, Fields = Undefined, IsFolder = False)
	
	Ref = Manager.FindByDescription(Description, True);
	If Not Ref.IsEmpty() Then
		Return Ref;
	EndIf;
	Object = ?(IsFolder, Manager.CreateFolder(), Manager.CreateItem());
	Object.Description = Description;
	If Fields <> Undefined Then
		FillPropertyValues(Object, Fields);
	EndIf;
	Object.Write();
	Return Object.Ref;
	
EndFunction

// Information register: giá, định mức, trạng thái theo thời gian.
Procedure FillInformationRegisters()
	
	FillItemPrices();
	
EndProcedure

// Giá bán: mỗi mặt hàng (không phải nhóm) hai đợt giá, 01/06/2026 và 01/11/2026, lấy từ SalePrice.
Procedure FillItemPrices()
	
	Query = New Query("SELECT Items.Ref AS Ref, Items.Description AS Description FROM Catalog.Items AS Items WHERE NOT Items.IsFolder");
	Selection = Query.Execute().Select();
	While Selection.Next() Do
		RecordSet = InformationRegisters.ItemPrices.CreateRecordSet();
		RecordSet.Filter.Item.Set(Selection.Ref);
		For Each PeriodStart In StrSplit("2026-06-01;2026-11-01", ";") Do
			Parts = StrSplit(PeriodStart, "-");
			Record = RecordSet.Add();
			Record.Period = Date(Number(Parts[0]), Number(Parts[1]), Number(Parts[2]));
			Record.Item = Selection.Ref;
			Record.Price = SalePrice(Selection.Description, Record.Period);
		EndDo;
		RecordSet.Write();
	EndDo;
	
EndProcedure

// Document: mỗi Document tối thiểu 05 chứng từ, ghi sổ theo thứ tự ngày.
Procedure FillDocuments()
	
	FillGoodsReceipts();
	FillQuotationsAndOrders();
	FillIssuesAndAcceptances();
	FillMaintenanceOrders();
	FillCashReceipts();
	
EndProcedure

// Phiếu nhập hàng (seed-plan "Nhập hàng"): ngày | nhà cung cấp | số hóa đơn | mặt hàng:số lượng;...
Procedure FillGoodsReceipts()
	
	Equipment = "Máy lọc RO 9 lõi gia đình:6;Máy lọc RO 10 lõi nóng lạnh:3;Máy lọc RO 8 lõi để gầm:3;"
		+ "Máy lọc RO bán công nghiệp 50 L/h:2;Hệ thống lọc tổng đầu nguồn 1 m³/h:1;";
	Filters = "Lõi PP 5 micron:20;Lõi than hoạt tính GAC:20;Màng RO 100 GPD:20;Lõi khoáng đá:20;Màng UF công nghiệp:20;";
	Materials = "Ống PE 6 mm:200;Van khóa nước 21:50;Bộ đường ống inox lắp đặt:5;Bình áp 11 lít:10";
	Distributor = "Công ty CP Thiết bị Lọc Nước Á Đông";
	FilterMaker = "Công ty CP Lõi Lọc Sao Mai";
	
	Receipts = New Array;
	Receipts.Add(New Structure("Date, Supplier, Invoice, Lines", Date(2026, 6, 5, 8, 0, 0), Distributor, "HĐ-0001",
		Equipment + Filters + Materials));
	Receipts.Add(New Structure("Date, Supplier, Invoice, Lines", Date(2026, 7, 10, 8, 0, 0), FilterMaker, "HĐ-0002",
		"Lõi PP 5 micron:30;Lõi than hoạt tính GAC:20"));
	Receipts.Add(New Structure("Date, Supplier, Invoice, Lines", Date(2026, 9, 15, 8, 0, 0),
		"Công ty TNHH Màng Lọc Việt", "HĐ-0003", "Màng RO 100 GPD:10"));
	Receipts.Add(New Structure("Date, Supplier, Invoice, Lines", Date(2026, 11, 5, 8, 0, 0), FilterMaker, "HĐ-0004",
		"Lõi PP 5 micron:30;Lõi than hoạt tính GAC:20"));
	Receipts.Add(New Structure("Date, Supplier, Invoice, Lines", Date(2026, 12, 2, 8, 0, 0), FilterMaker, "HĐ-0005",
		"Lõi PP 5 micron:30;Lõi than hoạt tính GAC:20"));
	
	For Each Receipt In Receipts Do
		Doc = Documents.GoodsReceipt.CreateDocument();
		Doc.Date = Receipt.Date;
		Doc.Supplier = SupplierRef(Receipt.Supplier);
		Doc.SupplierInvoiceNo = Receipt.Invoice;
		Doc.Responsible = EmployeeRef("Bùi Thị Mai");
		For Each LineText In StrSplit(Receipt.Lines, ";", False) Do
			Parts = StrSplit(LineText, ":");
			Row = Doc.Goods.Add();
			Row.Item = ItemRef(Parts[0]);
			Row.Quantity = Number(Parts[1]);
			// đơn giá nhập = 65% giá bán đợt đang hiệu lực, làm tròn nghìn
			Row.Price = Round(SalePrice(Parts[0], Receipt.Date) * 0.65, -3);
		EndDo;
		Doc.Write(DocumentWriteMode.Posting);
	EndDo;
	
EndProcedure

// Báo giá và đơn hàng (seed-plan "Bán hàng – lắp đặt"), ghi theo thứ tự ngày; báo giá 09:00, đơn hàng 09:30.
// Khách | Ngày báo giá | Dòng "Mặt hàng:số lượng:CK %" | Trạng thái cuối | Số hợp đồng | Ngày hẹn lắp (rỗng = chưa lập đơn).
// Người duyệt: phiên nạp dữ liệu chạy khi IB chưa có user nên đủ quyền; Quotation.BeforeWrite tự đặt Chờ duyệt khi CK vượt ngưỡng.
Procedure FillQuotationsAndOrders()
	
	Rows = New Array;
	Rows.Add("Anh Nguyễn Văn Hải|2026-06-15|Máy lọc RO 9 lõi gia đình;Lắp đặt máy gia đình|Draft||2026-06-20");
	Rows.Add("Trường Tiểu học Hoa Sen|2026-07-10|Máy lọc RO bán công nghiệp 50 L/h;Bộ đường ống inox lắp đặt;"
		+ "Lắp đặt hệ thống công nghiệp|Draft|HĐ-2026/01|2026-07-15");
	Rows.Add("Chị Trần Thị Hoa|2026-08-20|Máy lọc RO 10 lõi nóng lạnh;Lắp đặt máy gia đình|Draft||2026-08-28");
	Rows.Add("Phòng khám Đa khoa An Tâm|2026-09-15|Hệ thống lọc tổng đầu nguồn 1 m³/h:1:12;Lắp đặt hệ thống công nghiệp|Approved|"
		+ "HĐ-2026/02|2026-09-20");
	Rows.Add("Anh Lê Quang Vinh|2026-09-20|Máy lọc RO 8 lõi để gầm;Lắp đặt máy gia đình|Draft||2026-09-25");
	Rows.Add("Nhà hàng Hải sản Biển Xanh|2026-11-20|Máy lọc RO bán công nghiệp 50 L/h;Lắp đặt hệ thống công nghiệp|Draft|"
		+ "HĐ-2026/03|2026-11-25");
	Rows.Add("Công ty TNHH May mặc Minh Phát|2026-12-01|Hệ thống lọc tổng đầu nguồn 1 m³/h:1:20|Rejected||");
	Rows.Add("Chị Phạm Thu Hằng|2026-12-05|Máy lọc RO 9 lõi gia đình|Draft||");
	
	For Each RowText In Rows Do
		Parts = StrSplit(RowText, "|", True);
		Quote = NewQuotation(Parts[0], DateFromText(Parts[1], 9, 0), Parts[2]);
		Quote.Write();
		If Parts[3] <> "Draft" Then
			Quote.Status = Enums.QuotationStatuses[Parts[3]];
			Quote.Write();
		EndIf;
		If IsBlankString(Parts[5]) Then
			Continue;
		EndIf;
		Order = Documents.SalesOrder.CreateDocument();
		Order.Fill(Quote.Ref);
		Order.Date = DateFromText(Parts[1], 9, 30);
		Order.Responsible = Quote.Responsible;
		Order.ContractNo = Parts[4];
		Order.PlannedInstallDate = DateFromText(Parts[5], 0, 0);
		Order.Write();
	EndDo;
	
EndProcedure

// Phiếu xuất kho 08:30 và biên bản nghiệm thu 10:00 cho từng đơn hàng (seed-plan "Bán hàng – lắp đặt"), ghi sổ theo thứ tự ngày.
// Khách | Ngày xuất kho | Kỹ thuật viên | Ngày nghiệm thu. Serial thiết bị HP-2026-0001... theo thứ tự ngày nghiệm thu.
Procedure FillIssuesAndAcceptances()
	
	Rows = New Array;
	Rows.Add("Anh Nguyễn Văn Hải|2026-06-19|Đỗ Văn Nam|2026-06-20");
	Rows.Add("Trường Tiểu học Hoa Sen|2026-07-14|Hoàng Văn Tùng|2026-07-15");
	Rows.Add("Chị Trần Thị Hoa|2026-08-27|Đỗ Văn Nam|2026-08-28");
	Rows.Add("Phòng khám Đa khoa An Tâm|2026-09-19|Hoàng Văn Tùng|2026-09-20");
	Rows.Add("Anh Lê Quang Vinh|2026-09-24|Đỗ Văn Nam|2026-09-25");
	Rows.Add("Nhà hàng Hải sản Biển Xanh|2026-11-24|Hoàng Văn Tùng|2026-11-25");
	
	SerialNumber = 0;
	For Each RowText In Rows Do
		Parts = StrSplit(RowText, "|", True);
		Issue = Documents.GoodsIssue.CreateDocument();
		Issue.Fill(OrderRef(Parts[0]));
		Issue.Date = DateFromText(Parts[1], 8, 30);
		Issue.Technician = EmployeeRef(Parts[2]);
		Issue.Write(DocumentWriteMode.Posting);
		
		Acceptance = Documents.InstallationAcceptance.CreateDocument();
		Acceptance.Fill(Issue.Ref);
		Acceptance.Date = DateFromText(Parts[3], 10, 0);
		For Each Row In Acceptance.Lines Do
			If Row.Item.ItemType = Enums.ItemTypes.Equipment Then
				SerialNumber = SerialNumber + 1;
				Row.SerialNumber = "HP-2026-" + Right("000" + Format(SerialNumber, "NG=0"), 4);
			EndIf;
		EndDo;
		Acceptance.CreateEquipmentCards();
		Acceptance.Write(DocumentWriteMode.Posting);
	EndDo;
	
EndProcedure

// Phiếu bảo trì 10:00 (seed-plan "Bảo trì"), ghi theo thứ tự ngày: Hoàn thành thì ghi sổ, Kế hoạch thì chỉ lưu.
// Serial thẻ thiết bị | Ngày (Hoàn thành: ngày thực hiện; Kế hoạch: ngày hẹn) | Trạng thái | Kỹ thuật viên | Dòng "Mặt hàng:số lượng" | TDS trước | TDS sau.
// Phiếu Kế hoạch lập ngày 14/12/2026 (ngày BTC chuẩn bị lịch), chưa có chỉ số TDS.
Procedure FillMaintenanceOrders()
	
	Rows = New Array;
	Rows.Add("HP-2026-0001|2026-09-20|Completed|Đỗ Văn Nam|Lõi PP 5 micron;Công thay lõi|98|9"); // Anh Hải
	Rows.Add("HP-2026-0002|2026-10-15|Completed|Hoàng Văn Tùng|Lõi PP 5 micron;Công thay lõi|112|12"); // Trường Hoa Sen
	Rows.Add("HP-2026-0001|2026-11-15|Completed|Đỗ Văn Nam|Vệ sinh màng RO;Kiểm tra chỉ số TDS|105|8"); // Anh Hải
	Rows.Add("HP-2026-0004|2026-12-05|Completed|Hoàng Văn Tùng|Kiểm tra chỉ số TDS|88|7"); // Phòng khám An Tâm
	Rows.Add("HP-2026-0001|2026-12-10|Completed|Đỗ Văn Nam|Lõi PP 5 micron;Công thay lõi|92|6"); // Anh Hải, thay PP sớm
	Rows.Add("HP-2026-0003|2026-12-12|Completed|Đỗ Văn Nam|Kiểm tra chỉ số TDS|118|10"); // Chị Hoa, không thay PP
	Rows.Add("HP-2026-0003|2026-12-16|Planned|Đỗ Văn Nam|Lõi PP 5 micron||"); // Chị Hoa
	Rows.Add("HP-2026-0004|2026-12-18|Planned|Hoàng Văn Tùng|Lõi PP 5 micron||"); // Phòng khám An Tâm
	Rows.Add("HP-2026-0005|2026-12-28|Planned|Hoàng Văn Tùng|Lõi PP 5 micron||"); // Anh Vinh
	
	For Each RowText In Rows Do
		Parts = StrSplit(RowText, "|", True);
		IsCompleted = (Parts[2] = "Completed");
		Doc = NewMaintenance(Parts[0], DateFromText(?(IsCompleted, Parts[1], "2026-12-14"), 10, 0), Parts[2], Parts[4]);
		Doc.PlannedDate = DateFromText(Parts[1], 0, 0);
		Doc.Technician = EmployeeRef(Parts[3]);
		If IsCompleted Then
			Doc.TDSBefore = Number(Parts[5]);
			Doc.TDSAfter = Number(Parts[6]);
			Doc.Write(DocumentWriteMode.Posting);
		Else
			Doc.Write();
		EndIf;
	EndDo;
	
EndProcedure

// Phiếu thu 16:00 (seed-plan "Thu tiền"), ghi sổ theo thứ tự ngày; khách cá nhân thu tiền mặt, tổ chức chuyển khoản.
// Khách | Loại chứng từ nợ (IA = biên bản nghiệm thu, MO = phiếu bảo trì) | Ngày chứng từ nợ | Ngày thu | Hình thức | % tổng tiền thu.
// Chưa thu: Biển Xanh (biên bản), Hoa Sen (bảo trì 15/10), An Tâm (bảo trì 05/12); Hoa Sen biên bản thu 50%.
Procedure FillCashReceipts()
	
	Rows = New Array;
	Rows.Add("Anh Nguyễn Văn Hải|IA|2026-06-20|2026-06-20|Cash|100");
	Rows.Add("Trường Tiểu học Hoa Sen|IA|2026-07-15|2026-08-20|BankTransfer|50");
	Rows.Add("Chị Trần Thị Hoa|IA|2026-08-28|2026-08-28|Cash|100");
	Rows.Add("Anh Nguyễn Văn Hải|MO|2026-09-20|2026-09-20|Cash|100");
	Rows.Add("Anh Lê Quang Vinh|IA|2026-09-25|2026-09-25|Cash|100");
	Rows.Add("Phòng khám Đa khoa An Tâm|IA|2026-09-20|2026-10-15|BankTransfer|100");
	Rows.Add("Anh Nguyễn Văn Hải|MO|2026-11-15|2026-11-15|Cash|100");
	Rows.Add("Anh Nguyễn Văn Hải|MO|2026-12-10|2026-12-10|Cash|100");
	Rows.Add("Chị Trần Thị Hoa|MO|2026-12-12|2026-12-12|Cash|100");
	
	For Each RowText In Rows Do
		Parts = StrSplit(RowText, "|", True);
		DebtDocument = ?(Parts[1] = "IA", AcceptanceRef(Parts[0]),
			MaintenanceRef(Parts[0], DateFromText(Parts[2], 0, 0)));
		Amount = Round(DebtDocument.Total * Number(Parts[5]) / 100, 0);
		Doc = NewCashReceipt(DebtDocument, DateFromText(Parts[3], 16, 0), Parts[4], Amount);
		Doc.Write(DocumentWriteMode.Posting);
	EndDo;
	
EndProcedure

// Ngày giờ từ chuỗi "yyyy-mm-dd".
Function DateFromText(DateText, Hour, Minute)
	
	Parts = StrSplit(DateText, "-");
	Return Date(Number(Parts[0]), Number(Parts[1]), Number(Parts[2]), Hour, Minute, 0);
	
EndFunction

// Tài khoản không mật khẩu, mỗi vai trò ít nhất một tài khoản (mục 5.4). Admin tạo đầu tiên.
Procedure CreateUsers()
	
	CreateUser("Admin", "Quản trị hệ thống", "FullRights;SystemAdministrator;InteractiveOpenExtReportsAndDataProcessors");
	CreateUser("GiamDoc", "Trần Minh Đức (Giám đốc)", "Director;ApproveQuotations");
	CreateUser("KinhDoanh", "Nguyễn Thị Lan (Kinh doanh)", "Sales");
	CreateUser("TruongKyThuat", "Vũ Đình Khôi (Trưởng kỹ thuật)", "TechLead");
	CreateUser("KyThuatVien", "Đỗ Văn Nam (Kỹ thuật viên)", "Technician");
	CreateUser("ThuKho", "Bùi Thị Mai (Thủ kho)", "Warehouse");
	CreateUser("KeToan", "Đặng Thu Trang (Kế toán)", "Accountant");
	
EndProcedure

// Tạo hoặc cập nhật tài khoản không mật khẩu.
//
// Parameters:
//  Name - String - tên đăng nhập.
//  FullName - String - tên đầy đủ.
//  RoleNames - String - tên các vai trò, phân cách bằng ";" (như data/seed/users.csv).
Procedure CreateUser(Name, FullName, RoleNames)
	
	User = InfoBaseUsers.FindByName(Name);
	If User = Undefined Then
		User = InfoBaseUsers.CreateUser();
	EndIf;
	User.Name = Name;
	User.FullName = FullName;
	User.StandardAuthentication = True;
	User.ShowInList = True;
	User.Roles.Clear();
	For Each RoleName In StrSplit(RoleNames, ";", False) Do
		Role = Metadata.Roles.Find(TrimAll(RoleName));
		If Role = Undefined Then
			Raise StrTemplate("Không tìm thấy vai trò %1 khi tạo user %2", RoleName, Name);
		EndIf;
		User.Roles.Add(Role);
	EndDo;
	User.Write();
	
EndProcedure

#EndRegion
