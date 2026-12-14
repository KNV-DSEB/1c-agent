// Tự kiểm của giải pháp: chạy khi build, kết quả ghi vào file đếm (Check<TAB>Tên<TAB>PASS|FAIL).
// Gọi từ DemoDataServer.WriteRecordCounts. Mỗi task thêm kiểm vào RunChecks.

#Region Public

// Các kiểm tra tự động của giải pháp; mỗi task thêm kiểm vào đây. Kết quả vào file đếm.
Procedure RunChecks(Text) Export
	
	AddCheck(Text, "Smoke", True);
	
	// Items: máy lọc phải có cấu hình lõi, không lặp lõi; tên dài không bị cắt
	Equipment = DemoDataServer.NewEquipment("Kiểm tra: máy không có lõi");
	AddCheck(Text, "Items_NoConfig", WriteFailsWith(Equipment, Undefined, "ít nhất một lõi"));
	Equipment = DemoDataServer.NewEquipment("Kiểm tra: máy lặp lõi");
	FilterPP = DemoDataServer.ItemRef("Lõi PP 5 micron");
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
		WriteFailsWith(DemoDataServer.NewReceipt("Lắp đặt máy gia đình", 1), DocumentWriteMode.Posting, "dịch vụ không nhập kho"));
	AddCheck(Text, "GR_ZeroRejected",
		WriteFailsWith(DemoDataServer.NewReceipt("Lõi PP 5 micron", 0), DocumentWriteMode.Posting, "phải lớn hơn 0"));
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
	
	// QT1: bảng giá theo ngày, tham số hệ thống, khách hàng
	PP = DemoDataServer.ItemRef("Lõi PP 5 micron");
	AddCheck(Text, "Price_PP_Jun_120000", ServiceServer.GetPrice(PP, Date(2026, 6, 15)) = 120000);
	AddCheck(Text, "Price_PP_Nov_130000", ServiceServer.GetPrice(PP, Date(2026, 11, 5)) = 130000);
	AddCheck(Text, "Price_None_0", ServiceServer.GetPrice(PP, Date(2026, 5, 1)) = 0);
	AddCheck(Text, "Const_Threshold_10", Constants.DiscountApprovalThreshold.Get() = 10
		And Constants.DueWarningDays.Get() = 14);
	AddCheck(Text, "Customers_8", CustomerCount() = 8);
	
	// QT3: báo giá có duyệt chiết khấu, đơn hàng
	Statuses = Enums.QuotationStatuses;
	AddCheck(Text, "Quote_PriceAuto", QuotePriceAuto());
	AddCheck(Text, "Quote_EditResetsApproval",
		Documents.Quotation.NextStatus(Statuses.Approved, Statuses.Approved, True, False) = Statuses.PendingApproval);
	AddCheck(Text, "Quote_NonApproverCannotApprove",
		Documents.Quotation.NextStatus(Statuses.Draft, Statuses.Approved, True, False) = Undefined);
	AddCheck(Text, "Quote_ApproverPending",
		Documents.Quotation.NextStatus(Statuses.Draft, Statuses.Draft, True, True) = Statuses.PendingApproval);
	AddCheck(Text, "SO_BlockedByPending", OrderBlockedByPendingQuotation());
	AddCheck(Text, "Quote_Count_8", DocumentCount("Quotation") = 8);
	AddCheck(Text, "SO_Count_6", DocumentCount("SalesOrder") = 6);

EndProcedure

#EndRegion

#Region Private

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
		CtoRow = Table.Find(DemoDataServer.ItemRef("Lõi than nén CTO"), "Item");
		Return Table.Count() >= 15 And CtoRow <> Undefined And CtoRow.InStock = 0;
	Except
		Text.AddLine("Error" + Chars.Tab + "R2_Runs" + Chars.Tab
			+ StrReplace(StrReplace(ErrorDescription(), Chars.LF, " "), Chars.CR, " "));
		Return False;
	EndTry;
	
EndFunction

// Số khách hàng đã nạp.
Function CustomerCount()
	
	Query = New Query("SELECT COUNT(*) AS Cnt FROM Catalog.Customers");
	Selection = Query.Execute().Select();
	Selection.Next();
	Return Selection.Cnt;
	
EndFunction

// Số chứng từ đã ghi của một loại (tên tài liệu trong metadata).
Function DocumentCount(DocumentName)
	
	Query = New Query("SELECT COUNT(*) AS Cnt FROM Document." + DocumentName);
	Selection = Query.Execute().Select();
	Selection.Next();
	Return Selection.Cnt;
	
EndFunction

// Báo giá ngày 15/06/2026, dòng Lõi PP 5 micron số lượng 2: ghi xong giá tự lấy 120000, thành tiền 240000. Giao dịch luôn hủy.
Function QuotePriceAuto()
	
	Doc = DemoDataServer.NewQuotation("Anh Nguyễn Văn Hải", Date(2026, 6, 15, 9, 0, 0), "Lõi PP 5 micron:2:0");
	Passed = False;
	BeginTransaction();
	Try
		Doc.Write();
		Passed = Doc.Lines[0].Price = 120000 And Doc.Lines[0].Amount = 240000 And Doc.Total = 240000;
	Except
		Passed = False;
	EndTry;
	If TransactionActive() Then
		RollbackTransaction();
	EndIf;
	Return Passed;
	
EndFunction

// Đơn hàng trỏ tới báo giá chiết khấu 15% còn Chờ duyệt bị chặn. Báo giá tạm chỉ tồn tại trong giao dịch bị hủy.
Function OrderBlockedByPendingQuotation()
	
	Passed = False;
	BeginTransaction();
	Try
		Quote = DemoDataServer.NewQuotation("Chị Phạm Thu Hằng", Date(2026, 12, 6, 9, 0, 0), "Máy lọc RO 9 lõi gia đình:1:15");
		Quote.Write();
		Order = Documents.SalesOrder.CreateDocument();
		Order.Date = Date(2026, 12, 6, 9, 30, 0);
		Order.Quotation = Quote.Ref;
		Passed = Quote.Status = Enums.QuotationStatuses.PendingApproval
			And WriteFailsWith(Order, Undefined, "chưa được Giám đốc duyệt");
	Except
		Passed = False;
	EndTry;
	If TransactionActive() Then
		RollbackTransaction();
	EndIf;
	Return Passed;
	
EndFunction

// Số dư tồn kho hiện tại của mặt hàng (đọc từ bảng ảo Balance).
Function StockQuantity(ItemDescription)
	
	Query = New Query;
	Query.Text =
	"SELECT
	|	ISNULL(SUM(StockBalance.QuantityBalance), 0) AS Quantity
	|FROM
	|	AccumulationRegister.Stock.Balance(, Item = &Item) AS StockBalance";
	Query.SetParameter("Item", DemoDataServer.ItemRef(ItemDescription));
	Selection = Query.Execute().Select();
	Selection.Next();
	Return Selection.Quantity;
	
EndFunction

#EndRegion
