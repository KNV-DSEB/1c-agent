// Dữ liệu mẫu và tài khoản người dùng cho bài thi.
// Gọi khi build: 1cv8 ENTERPRISE ... /C "SeedDemoData;<file đếm>" (xem scripts/seed-data.ps1).
// Chỉ dùng hàm có trong Syntax Assistant của nền tảng.

#Region Public

// Nạp toàn bộ dữ liệu mẫu và tạo user. Thứ tự: Catalog -> Information register -> Document -> User.
Procedure FillAll() Export
	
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
	
	RunChecks(Text);
	
	Text.Write(FilePath, TextEncoding.UTF8);
	
EndProcedure

#EndRegion

#Region Private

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
	FillEmployees();
	FillItems();
	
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

// Hàng hóa theo tên; chưa có thì tạo phần tử trơn (seed tạo đủ thuộc tính trước nên chỉ dùng để tra).
Function ItemRef(Description)
	
	Return FindOrCreate(Catalogs.Items, Description);
	
EndFunction

// Nhân viên theo họ tên (tìm-hoặc-tạo).
Function EmployeeRef(Description)
	
	Return FindOrCreate(Catalogs.Employees, Description);
	
EndFunction

// Nhà cung cấp theo tên (tìm-hoặc-tạo).
Function SupplierRef(Description)
	
	Return FindOrCreate(Catalogs.Suppliers, Description);
	
EndFunction

// Máy lọc mới chưa ghi, chưa có cấu hình lõi: dùng cho kiểm tra ghi bị từ chối.
Function NewEquipment(Description)
	
	Item = Catalogs.Items.CreateItem();
	Item.Description = Description;
	Item.Parent = FindOrCreate(Catalogs.Items, "Máy gia đình", Undefined, True);
	Item.ItemType = Enums.ItemTypes.Equipment;
	Return Item;
	
EndFunction

// Information register: giá, định mức, trạng thái theo thời gian.
Procedure FillInformationRegisters()
	
	// TODO (data-seeder)
	
EndProcedure

// Document: mỗi Document tối thiểu 05 chứng từ, ghi sổ theo thứ tự ngày.
Procedure FillDocuments()
	
	FillGoodsReceipts();
	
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

// Giá bán của mặt hàng tại ngày (seed-plan "Items và giá"): đợt 1 từ 01/06/2026, đợt 2 từ 01/11/2026.
// Nguồn duy nhất của giá mẫu; nạp ItemPrices cũng dùng hàm này.
Function SalePrice(ItemDescription, OnDate)
	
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

// Số dư tồn kho hiện tại của mặt hàng (đọc từ bảng ảo Balance).
Function StockQuantity(ItemDescription)
	
	Query = New Query;
	Query.Text =
	"SELECT
	|	ISNULL(SUM(StockBalance.QuantityBalance), 0) AS Quantity
	|FROM
	|	AccumulationRegister.Stock.Balance(, Item = &Item) AS StockBalance";
	Query.SetParameter("Item", ItemRef(ItemDescription));
	Selection = Query.Execute().Select();
	Selection.Next();
	Return Selection.Quantity;
	
EndFunction

// Phiếu nhập một dòng, chưa ghi: dùng cho kiểm tra ghi bị từ chối.
Function NewReceipt(ItemDescription, Quantity)
	
	Doc = Documents.GoodsReceipt.CreateDocument();
	Doc.Date = Date(2026, 12, 3, 8, 0, 0);
	Doc.Supplier = SupplierRef("Công ty CP Lõi Lọc Sao Mai");
	Row = Doc.Goods.Add();
	Row.Item = ItemRef(ItemDescription);
	Row.Quantity = Quantity;
	Row.Price = 1000;
	Return Doc;
	
EndFunction

// Tài khoản không mật khẩu, mỗi vai trò ít nhất một tài khoản (mục 5.4). Admin tạo đầu tiên.
Procedure CreateUsers()
	
	CreateUser("Admin", "Quản trị hệ thống", "FullRights;SystemAdministrator;InteractiveOpenExtReportsAndDataProcessors");
	CreateUser("ThuKho", "Bùi Thị Mai (Thủ kho)", "Warehouse");
	CreateUser("KeToan", "Đặng Thu Trang (Kế toán)", "Accountant");
	// TODO: GiamDoc, KinhDoanh, TruongKyThuat, KyThuatVien khi các vai trò Director, Sales, TechLead, Technician có (QT sau)
	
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

// Thêm dòng kết quả tự kiểm: Check<TAB>Name<TAB>PASS|FAIL.
Procedure AddCheck(Text, Name, Passed)
	
	Text.AddLine(StrTemplate("Check	%1	%2", Name, ?(Passed, "PASS", "FAIL")));
	
EndProcedure

// Ghi thử trong giao dịch rồi luôn hủy. Trả về True nếu ghi bị từ chối (ngoại lệ).
Function WriteFails(Object, WriteMode = Undefined)
	
	Failed = False;
	BeginTransaction();
	Try
		If WriteMode = Undefined Then
			Object.Write();
		Else
			Object.Write(WriteMode);
		EndIf;
	Except
		Failed = True;
	EndTry;
	If TransactionActive() Then
		RollbackTransaction();
	EndIf;
	Return Failed;
	
EndFunction

// Như WriteFails, nhưng chỉ True khi ghi bị từ chối VÀ thông báo/lỗi chứa ExpectedText.
// Ghi bị hủy qua Cancel (không ném ngoại lệ) cũng tính là bị từ chối.
Function WriteFailsWith(Object, WriteMode, ExpectedText)
	
	GetUserMessages(True); // xóa thông báo còn tồn từ kiểm tra trước
	Failed = False;
	ErrorText = "";
	WasNew = Object.IsNew();
	BeginTransaction();
	Try
		If WriteMode = Undefined Then
			Object.Write();
		Else
			Object.Write(WriteMode);
		EndIf;
		If WasNew And Object.IsNew() Then
			Failed = True;
		EndIf;
	Except
		Failed = True;
		ErrorText = ErrorDescription();
	EndTry;
	If TransactionActive() Then
		RollbackTransaction();
	EndIf;
	Found = StrFind(ErrorText, ExpectedText) > 0;
	For Each UserMessage In GetUserMessages(True) Do
		If StrFind(UserMessage.Text, ExpectedText) > 0 Then
			Found = True;
		EndIf;
	EndDo;
	Return Failed And Found;
	
EndFunction

// Chạy SKD chính của báo cáo với cài đặt mặc định, trả về ValueTable (mỗi dòng là một bản ghi chi tiết).
Function ReportTable(ReportName)
	
	Schema = Reports[ReportName].GetTemplate("MainDataCompositionSchema");
	Composer = New DataCompositionTemplateComposer;
	Template = Composer.Execute(Schema, Schema.DefaultSettings, , , Type("DataCompositionValueCollectionTemplateGenerator"));
	Processor = New DataCompositionProcessor;
	Processor.Initialize(Template);
	Table = New ValueTable;
	Output = New DataCompositionResultValueCollectionOutputProcessor;
	Output.SetObject(Table);
	Output.Output(Processor);
	Return Table;
	
EndFunction

// R2 chạy được: >= 15 mặt hàng không phải dịch vụ; "Lõi than nén CTO" tồn 0. Lỗi chạy báo ra file thay vì treo build.
Function R2Runs(Text)
	
	Try
		Table = ReportTable("StockAndFilterDemand");
		CtoRow = Table.Find(ItemRef("Lõi than nén CTO"), "Item");
		Return Table.Count() >= 15 And CtoRow <> Undefined And CtoRow.InStock = 0;
	Except
		Text.AddLine("Error" + Chars.Tab + "R2_Runs" + Chars.Tab
			+ StrReplace(StrReplace(ErrorDescription(), Chars.LF, " "), Chars.CR, " "));
		Return False;
	EndTry;
	
EndFunction

// Các kiểm tra tự động của giải pháp; mỗi task thêm kiểm vào đây. Kết quả vào file đếm.
Procedure RunChecks(Text)
	
	AddCheck(Text, "Smoke", True);
	
	// Items: máy lọc phải có cấu hình lõi, không lặp lõi; tên dài không bị cắt
	Equipment = NewEquipment("Kiểm tra: máy không có lõi");
	AddCheck(Text, "Items_NoConfig", WriteFailsWith(Equipment, Undefined, "ít nhất một lõi"));
	Equipment = NewEquipment("Kiểm tra: máy lặp lõi");
	FilterPP = ItemRef("Lõi PP 5 micron");
	For Counter = 1 To 2 Do
		Row = Equipment.FilterConfig.Add();
		Row.Filter = FilterPP;
		Row.CycleMonths = 3;
	EndDo;
	AddCheck(Text, "Items_DupFilter", WriteFailsWith(Equipment, Undefined, "bị lặp"));
	AddCheck(Text, "Items_LongName",
		Not Catalogs.Items.FindByDescription("Hệ thống lọc tổng đầu nguồn 1 m³/h").IsEmpty());
	
	// GoodsReceipt: dịch vụ và số lượng 0 bị chặn; tồn kho theo seed-plan (CTO cố ý không nhập)
	AddCheck(Text, "GR_ServiceRejected",
		WriteFailsWith(NewReceipt("Lắp đặt máy gia đình", 1), DocumentWriteMode.Posting, "dịch vụ không nhập kho"));
	AddCheck(Text, "GR_ZeroRejected",
		WriteFailsWith(NewReceipt("Lõi PP 5 micron", 0), DocumentWriteMode.Posting, "phải lớn hơn 0"));
	AddCheck(Text, "Stock_PP_110", StockQuantity("Lõi PP 5 micron") = 110);
	AddCheck(Text, "Stock_CTO_0", StockQuantity("Lõi than nén CTO") = 0);
	AddCheck(Text, "Stock_RO9_6", StockQuantity("Máy lọc RO 9 lõi gia đình") = 6);
		
		// R2: báo cáo tồn kho chạy được trên dữ liệu mẫu
		AddCheck(Text, "R2_Runs", R2Runs(Text));
	
	// Roles: tài khoản không mật khẩu; Kho ghi sổ được phiếu nhập, Kế toán chỉ đọc
	NoPassword = True;
	For Each User In InfoBaseUsers.GetUsers() Do
		If User.PasswordIsSet Then
			NoPassword = False;
		EndIf;
	EndDo;
	AddCheck(Text, "Roles_UsersNoPassword", NoPassword);
	GoodsReceiptMeta = Metadata.Documents.GoodsReceipt;
	AddCheck(Text, "Role_Warehouse_PostGR",
		AccessRight("InteractivePosting", GoodsReceiptMeta, Metadata.Roles.Warehouse));
	AddCheck(Text, "Role_Accountant_NoPostGR",
		Not AccessRight("InteractivePosting", GoodsReceiptMeta, Metadata.Roles.Accountant)
		And AccessRight("Read", GoodsReceiptMeta, Metadata.Roles.Accountant));
	
EndProcedure

#EndRegion
