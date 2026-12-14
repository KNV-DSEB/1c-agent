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
	AddCheck(Text, "Stock_PP_107", StockQuantity("Lõi PP 5 micron") = 107); // 110 nhập - 3 lần thay lõi (QT4)
	AddCheck(Text, "Stock_CTO_0", StockQuantity("Lõi than nén CTO") = 0);
	
	// R2: báo cáo tồn kho chạy được trên dữ liệu mẫu
	AddCheck(Text, "R2_Runs", R2Runs(Text));
	AddCheck(Text, "R2_CTO_Short", R2CtoShort(Text));
	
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
	AddCheck(Text, "SO_NoQuotation", OrderWithoutQuotationRejected());
	AddCheck(Text, "SO_RejectedQuote", OrderFromRejectedQuotationRejected());
	AddCheck(Text, "SO_LinesCopied", OrdersCopyQuotationLines());
	
	// QT3 phần 2: xuất kho, nghiệm thu, công nợ, doanh thu, mốc thay lõi
	AddCheck(Text, "GI_OverStock", GoodsIssueOverStockRejected());
	AddCheck(Text, "GI_SecondForOrder", SecondGoodsIssueRejected());
	AddCheck(Text, "IA_NoEquipment", AcceptanceWithoutCardRejected());
	AddCheck(Text, "IA_SplitUnits", AcceptanceSplitsUnits());
	AddCheck(Text, "FR_Hai_GAC_20Dec", HaiDueDate("Lõi than hoạt tính GAC") = Date(2026, 12, 20));
	AddCheck(Text, "CS_BienXanh_Open", BienXanhDebtIsOpen());
	AddCheck(Text, "Stock_RO9_5", StockQuantity("Máy lọc RO 9 lõi gia đình") = 5);
	AddCheck(Text, "Stock_5050_0", StockQuantity("Máy lọc RO bán công nghiệp 50 L/h") = 0);
	AddCheck(Text, "Sales_Jun_Positive", EquipmentSalesInJune() > 0);
	
	// Vai trò của lát: Kỹ thuật viên không ghi sổ biên bản, Trưởng kỹ thuật ghi sổ và hủy ghi sổ, Kinh doanh không thấy phiếu xuất,
	// Giám đốc sửa bảng giá, Kế toán không sửa phiếu nhập
	AcceptanceMeta = Metadata.Documents.InstallationAcceptance;
	AddCheck(Text, "Role_Technician_NoPostIA",
		Not AccessRight("InteractivePosting", AcceptanceMeta, Metadata.Roles.Technician)
		And AccessRight("Insert", AcceptanceMeta, Metadata.Roles.Technician));
	AddCheck(Text, "Role_TechLead_PostIA",
		AccessRight("InteractivePosting", AcceptanceMeta, Metadata.Roles.TechLead)
		And AccessRight("InteractiveUndoPosting", AcceptanceMeta, Metadata.Roles.TechLead));
	AddCheck(Text, "Role_Sales_NoGI",
		Not AccessRight("Read", Metadata.Documents.GoodsIssue, Metadata.Roles.Sales));
	AddCheck(Text, "Role_Director_EditPrices",
		AccessRight("Update", Metadata.InformationRegisters.ItemPrices, Metadata.Roles.Director));
	AddCheck(Text, "Role_Accountant_NoUpdateGR",
		Not AccessRight("Update", GoodsReceiptMeta, Metadata.Roles.Accountant));
	
	// QT4: phiếu bảo trì – thay lõi
	AddCheck(Text, "MO_PlannedNoPost", WriteFailsWith(
		DemoDataServer.NewMaintenance("HP-2026-0003", Date(2026, 12, 14, 11, 0, 0), "Planned", "Lõi PP 5 micron"),
		DocumentWriteMode.Posting, "Chỉ ghi sổ phiếu bảo trì ở trạng thái Hoàn thành"));
	AddCheck(Text, "MO_FilterNotInModel", WriteFailsWith(
		DemoDataServer.NewMaintenance("HP-2026-0005", Date(2026, 12, 14, 11, 0, 0), "Completed", "Lõi than hoạt tính GAC"),
		DocumentWriteMode.Posting, "lõi không thuộc cấu hình"));
	AddCheck(Text, "MO_BeforeAcceptance", WriteFailsWith(
		DemoDataServer.NewMaintenance("HP-2026-0001", Date(2026, 6, 1, 10, 0, 0), "Completed", "Lõi PP 5 micron"),
		DocumentWriteMode.Posting, "trước ngày nghiệm thu"));
	AddCheck(Text, "FR_Hai_PP_10Mar2027", HaiDueDate("Lõi PP 5 micron") = Date(2027, 3, 10));
	AddCheck(Text, "MO_Count_9", DocumentCount("MaintenanceOrder") = 9);
	AddCheck(Text, "MO_Posted_6", PostedMaintenanceCount() = 6);
	
	// Sửa theo đánh giá ngoài: một báo giá một đơn hàng, kỳ mốc lõi = ngày chứng từ, điểm vào build chỉ cho quản trị
	AddCheck(Text, "SO_SecondForQuote", SecondOrderForQuoteRejected());
	AddCheck(Text, "FR_Period_EqualsDocDate", HaiFilterPeriodsEqualDocDate());
	AddCheck(Text, "Build_EntryGuarded", BuildEntryGuarded());
	
	// QT5: phiếu thu, chặn thu vượt, chặn hủy ghi sổ khi đã thu, công nợ còn lại
	BienXanhDebt = DemoDataServer.AcceptanceRef("Nhà hàng Hải sản Biển Xanh");
	ReceiptDate = Date(2026, 12, 14, 16, 0, 0);
	AddCheck(Text, "CR_OverPay", WriteFailsWith(
		DemoDataServer.NewCashReceipt(BienXanhDebt, ReceiptDate, "Cash", BienXanhDebt.Total + 1),
		DocumentWriteMode.Posting, "Thu vượt số còn nợ"));
	AddCheck(Text, "CR_ZeroAmount", WriteFailsWith(
		DemoDataServer.NewCashReceipt(BienXanhDebt, ReceiptDate, "Cash", 0),
		DocumentWriteMode.Posting, "phải lớn hơn 0"));
	HaiAcceptance = DemoDataServer.AcceptanceRef("Anh Nguyễn Văn Hải");
	AddCheck(Text, "IA_UndoWithReceipt",
		PostingChangeBlocked(HaiAcceptance, DocumentWriteMode.UndoPosting, "Hủy ghi sổ phiếu thu trước"));
	AddCheck(Text, "IA_RepostWithReceipt",
		PostingChangeBlocked(HaiAcceptance, DocumentWriteMode.Posting, "Hủy ghi sổ phiếu thu trước khi sửa"));
	AddCheck(Text, "GR_UndoNegative", PostingChangeBlocked(GoodsReceiptRef(Date(2026, 6, 5, 8, 0, 0)),
		DocumentWriteMode.UndoPosting, "Không đủ tồn kho"));
	HoaSenAcceptance = DemoDataServer.AcceptanceRef("Trường Tiểu học Hoa Sen");
	HoaSenBalance = DebtBalance(HoaSenAcceptance);
	AddCheck(Text, "CS_HoaSen_IA_Half", HoaSenAcceptance.Total > 0
		And HoaSenBalance >= HoaSenAcceptance.Total / 2 - 0.5 And HoaSenBalance <= HoaSenAcceptance.Total / 2 + 0.5);
	AddCheck(Text, "CS_Open_4", OpenDebtCount() = 4);
	AddCheck(Text, "CR_Count_9", DocumentCount("CashReceipt") = 9);
	
	// R1, R6: báo cáo tác nghiệp (thiết bị đến hạn thay lõi, lịch bảo trì)
	AddCheck(Text, "R1_Rows_15Dec", R1Rows(Text, Date(2026, 12, 15), "R1_Rows_15Dec"));
	AddCheck(Text, "R1_Rows_22Dec", R1Rows(Text, Date(2026, 12, 22), "R1_Rows_22Dec"));
	AddCheck(Text, "R6_Rows_3", R6Rows(Text));
	AddCheck(Text, "R1_Rows_01Dec", R1Rows01Dec(Text));
	
	// R3, R4, R5: công nợ theo chứng từ, doanh thu theo mảng, tuổi nợ
	AddCheck(Text, "R3_Open_4", R3Rows(Text));
	AddCheck(Text, "R4_AllMonths", R4Months(Text, "R4_AllMonths", False));
	AddCheck(Text, "R4_Maintenance_From_Sep", R4Months(Text, "R4_Maintenance_From_Sep", True));
	AddCheck(Text, "R5_Buckets", R5Buckets(Text));
	AddCheck(Text, "R3_DaysOverdue_25Dec", R3DaysOverdue25Dec(Text));
	
	// QT5 Task 5: phiếu thu lùi ngày không được làm số dư hiện tại âm (08/2026 sau ngày nghiệm thu; 12:00 cùng ngày, trước phiếu thu 16:00)
	AddCheck(Text, "CR_BackdatedOverPay", WriteFailsWith(
		DemoDataServer.NewCashReceipt(HaiAcceptance, Date(2026, 8, 1, 16, 0, 0), "Cash", 1),
		DocumentWriteMode.Posting, "Thu vượt số còn nợ")
		And WriteFailsWith(
		DemoDataServer.NewCashReceipt(HaiAcceptance, Date(2026, 6, 20, 12, 0, 0), "Cash", 1),
		DocumentWriteMode.Posting, "Thu vượt số còn nợ"));
	
	// QT5 Task 5: quyền vai trò cho phiếu bảo trì, phiếu thu và 6 báo cáo (roles-matrix)
	MaintenanceMeta = Metadata.Documents.MaintenanceOrder;
	CashReceiptMeta = Metadata.Documents.CashReceipt;
	AddCheck(Text, "Role_TechLead_PostMO",
		AccessRight("InteractivePosting", MaintenanceMeta, Metadata.Roles.TechLead)
		And AccessRight("InteractiveUndoPosting", MaintenanceMeta, Metadata.Roles.TechLead)
		And AccessRight("Insert", MaintenanceMeta, Metadata.Roles.TechLead));
	AddCheck(Text, "Role_Technician_NoPostMO",
		Not AccessRight("InteractivePosting", MaintenanceMeta, Metadata.Roles.Technician)
		And AccessRight("Insert", MaintenanceMeta, Metadata.Roles.Technician));
	AddCheck(Text, "Role_Accountant_PostCR",
		AccessRight("InteractivePosting", CashReceiptMeta, Metadata.Roles.Accountant)
		And AccessRight("Insert", CashReceiptMeta, Metadata.Roles.Accountant));
	AddCheck(Text, "Role_Sales_NoCR",
		Not AccessRight("Read", CashReceiptMeta, Metadata.Roles.Sales)
		And AccessRight("Use", Metadata.Reports.FilterDueEquipment, Metadata.Roles.Sales)
		And AccessRight("View", Metadata.Reports.FilterDueEquipment, Metadata.Roles.Sales));
	AddCheck(Text, "Role_Warehouse_R6",
		AccessRight("Use", Metadata.Reports.TechnicianSchedule, Metadata.Roles.Warehouse)
		And AccessRight("View", Metadata.Reports.TechnicianSchedule, Metadata.Roles.Warehouse)
		And AccessRight("Read", MaintenanceMeta, Metadata.Roles.Warehouse));
	AddCheck(Text, "Role_Director_R5",
		AccessRight("Use", Metadata.Reports.DebtAgingAndTopCustomers, Metadata.Roles.Director)
		And AccessRight("View", Metadata.Reports.DebtAgingAndTopCustomers, Metadata.Roles.Director)
		And AccessRight("View", Metadata.Subsystems.Accounting, Metadata.Roles.Director));
	
	// Sửa theo duyệt tổng thể: số lượng/chiết khấu sai, lõi lặp, chuỗi xuất kho - nghiệm thu, ép khách hàng, tồn hiện tại
	NegativeIssue = Documents.GoodsIssue.CreateDocument();
	NegativeIssue.Fill(DemoDataServer.OrderRef("Anh Nguyễn Văn Hải"));
	NegativeIssue.Date = Date(2026, 12, 14, 12, 0, 0);
	NegativeIssue.Goods[0].Quantity = -1;
	AddCheck(Text, "GI_NegativeQty", WriteFailsWith(NegativeIssue, DocumentWriteMode.Posting, "số lượng phải lớn hơn 0"));
	AddCheck(Text, "MO_NegativeQty", WriteFailsWith(
		DemoDataServer.NewMaintenance("HP-2026-0003", Date(2026, 12, 14, 11, 0, 0), "Completed", "Lõi PP 5 micron:-1"),
		DocumentWriteMode.Posting, "số lượng phải lớn hơn 0"));
	AddCheck(Text, "MO_DuplicateFilter", WriteFailsWith(
		DemoDataServer.NewMaintenance("HP-2026-0001", Date(2026, 12, 14, 11, 0, 0), "Completed", "Lõi PP 5 micron;Lõi PP 5 micron"),
		DocumentWriteMode.Posting, "bị lặp"));
	AddCheck(Text, "Quote_DiscountOver100", WriteFailsWith(
		DemoDataServer.NewQuotation("Chị Phạm Thu Hằng", Date(2026, 12, 14, 9, 0, 0), "Máy lọc RO 9 lõi gia đình:1:150"),
		Undefined, "chiết khấu phải từ 0 đến 100"));
	
	HaiIssue = DemoDataServer.GoodsIssueRef("Anh Nguyễn Văn Hải");
	AddCheck(Text, "IA_FromUnpostedGI", AcceptanceFromUnpostedIssueRejected());
	AddCheck(Text, "GI_UndoWithAcceptance",
		PostingChangeBlocked(HaiIssue, DocumentWriteMode.UndoPosting, "Phiếu xuất kho đã có biên bản nghiệm thu"));
	AddCheck(Text, "GI_RepostWithAcceptance",
		PostingChangeBlocked(HaiIssue, DocumentWriteMode.Posting, "Phiếu xuất kho đã có biên bản nghiệm thu"));
	
	ForcedAcceptance = Documents.InstallationAcceptance.CreateDocument();
	ForcedAcceptance.Fill(HaiIssue);
	ForcedAcceptance.Date = Date(2026, 12, 14, 13, 0, 0);
	AddCheck(Text, "IA_CustomerForced", CustomerForcedFromBasis(ForcedAcceptance, HaiIssue.Customer));
	ForcedIssue = Documents.GoodsIssue.CreateDocument();
	ForcedIssue.Fill(DemoDataServer.OrderRef("Anh Nguyễn Văn Hải"));
	ForcedIssue.Date = Date(2026, 12, 14, 12, 0, 0);
	AddCheck(Text, "GI_CustomerForced", CustomerForcedFromBasis(ForcedIssue, HaiIssue.SalesOrder.Customer));
	ForcedOrder = DemoDataServer.NewMaintenance("HP-2026-0003", Date(2026, 12, 14, 11, 0, 0), "Planned", "Lõi PP 5 micron");
	AddCheck(Text, "MO_CustomerForced", CustomerForcedFromBasis(ForcedOrder, ForcedOrder.Equipment.Owner));
	
	AddCheck(Text, "GI_BackdatedOverStock", BackdatedIssueOverStockRejected());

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
// ReportDate (nếu có) đặt tham số ReportDate; Parameters (Structure Tên -> Giá trị) đặt thêm tham số khác.
// GroupFields (chuỗi "A,B") thay cấu trúc mặc định bằng các nhóm lồng nhau theo thứ tự đó (cho báo cáo có bảng chéo/biểu đồ).
Function ReportTable(ReportName, ReportDate = Undefined, Parameters = Undefined, GroupFields = Undefined)
	
	Schema = Reports[ReportName].GetTemplate("MainDataCompositionSchema");
	Settings = Schema.DefaultSettings;
	Values = ?(Parameters = Undefined, New Structure, Parameters);
	If ReportDate <> Undefined Then
		Values.Insert("ReportDate", ReportDate);
	EndIf;
	For Each Parameter In Values Do
		ParameterValue = Settings.DataParameters.FindParameterValue(New DataCompositionParameter(Parameter.Key));
		If ParameterValue = Undefined Then
			ParameterValue = Settings.DataParameters.Items.Add();
			ParameterValue.Parameter = New DataCompositionParameter(Parameter.Key);
		EndIf;
		ParameterValue.Use = True;
		ParameterValue.Value = Parameter.Value;
	EndDo;
	If GroupFields <> Undefined Then
		Settings.Structure.Clear();
		Settings.Selection.Items.Clear();
		For Each SchemaField In Schema.DataSets[0].Fields Do
			Settings.Selection.Items.Add(Type("DataCompositionSelectedField")).Field = New DataCompositionField(SchemaField.DataPath);
		EndDo;
		Parent = Settings;
		For Each FieldName In StrSplit(GroupFields, ",") Do
			Group = Parent.Structure.Add(Type("DataCompositionGroup"));
			Group.GroupFields.Items.Add(Type("DataCompositionGroupField")).Field = New DataCompositionField(FieldName);
			Group.Selection.Items.Add(Type("DataCompositionAutoSelectedField"));
			Parent = Group;
		EndDo;
	EndIf;
	Composer = New DataCompositionTemplateComposer;
	Template = Composer.Execute(Schema, Settings, , , Type("DataCompositionValueCollectionTemplateGenerator"));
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

// R2 ngày 15/12/2026: "Lõi than nén CTO" tồn 0, cần 1 trong 30 ngày tới, còn lại -1.
Function R2CtoShort(Text)
	
	Try
		Table = ReportTable("StockAndFilterDemand", Date(2026, 12, 15));
		CtoRow = Table.Find(DemoDataServer.ItemRef("Lõi than nén CTO"), "Item");
		Return CtoRow <> Undefined And CtoRow.Remaining = -1;
	Except
		Text.AddLine("Error" + Chars.Tab + "R2_CTO_Short" + Chars.Tab
			+ StrReplace(StrReplace(ErrorDescription(), Chars.LF, " "), Chars.CR, " "));
		Return False;
	EndTry;
	
EndFunction

// R1 tại ngày báo cáo: đúng 5 dòng, tập cặp (khách, lõi) khớp seed-plan. Lỗi chạy báo ra file thay vì treo build.
Function R1Rows(Text, ReportDate, CheckName)
	
	Try
		Table = ReportTable("FilterDueEquipment", ReportDate);
		Found = New Map;
		DetailRows = 0;
		For Each Row In Table Do
			If ValueIsFilled(Row.Filter) Then // bỏ dòng nhóm
				DetailRows = DetailRows + 1;
				Found.Insert(Row.Customer.Description + "|" + Row.Filter.Description, True);
			EndIf;
		EndDo;
		Expected = New Array;
		Expected.Add("Chị Trần Thị Hoa|Lõi PP 5 micron");
		Expected.Add("Anh Nguyễn Văn Hải|Lõi than hoạt tính GAC");
		Expected.Add("Anh Nguyễn Văn Hải|Lõi than nén CTO");
		Expected.Add("Phòng khám Đa khoa An Tâm|Lõi PP 5 micron");
		Expected.Add("Anh Lê Quang Vinh|Lõi PP 5 micron");
		If DetailRows <> 5 Or Found.Count() <> 5 Then
			Text.AddLine("Error" + Chars.Tab + CheckName + Chars.Tab + "Số dòng " + DetailRows);
			Return False;
		EndIf;
		For Each ExpectedPair In Expected Do
			If Found.Get(ExpectedPair) = Undefined Then
				Text.AddLine("Error" + Chars.Tab + CheckName + Chars.Tab + "Thiếu " + ExpectedPair);
				Return False;
			EndIf;
		EndDo;
		Return True;
	Except
		Text.AddLine("Error" + Chars.Tab + CheckName + Chars.Tab
			+ StrReplace(StrReplace(ErrorDescription(), Chars.LF, " "), Chars.CR, " "));
		Return False;
	EndTry;
	
EndFunction

// R6: đúng 3 phiếu Kế hoạch (16/12 Chị Hoa, 18/12 An Tâm, 28/12 Anh Vinh).
Function R6Rows(Text)
	
	Try
		Rows = 0;
		For Each Row In ReportTable("TechnicianSchedule") Do
			If ValueIsFilled(Row.Document) Then // bỏ dòng nhóm
				Rows = Rows + 1;
			EndIf;
		EndDo;
		Return Rows = 3;
	Except
		Text.AddLine("Error" + Chars.Tab + "R6_Rows_3" + Chars.Tab
			+ StrReplace(StrReplace(ErrorDescription(), Chars.LF, " "), Chars.CR, " "));
		Return False;
	EndTry;
	
EndFunction

// R1 tại 01/12/2026: chỉ còn 1 dòng (Chị Hoa, Lõi PP 5 micron, hạn 28/11); hạn 20/12 và 25/12 ngoài cửa sổ cảnh báo.
// FAIL nếu ngày báo cáo bị bỏ qua (khi đó ra 5 dòng như ngày build).
Function R1Rows01Dec(Text)
	
	Try
		DetailRows = 0;
		Match = False;
		For Each Row In ReportTable("FilterDueEquipment", Date(2026, 12, 1)) Do
			If ValueIsFilled(Row.Filter) Then // bỏ dòng nhóm
				DetailRows = DetailRows + 1;
				Match = (Row.Customer.Description = "Chị Trần Thị Hoa" And Row.Filter.Description = "Lõi PP 5 micron");
			EndIf;
		EndDo;
		If DetailRows = 1 And Match Then
			Return True;
		EndIf;
		Text.AddLine("Error" + Chars.Tab + "R1_Rows_01Dec" + Chars.Tab + "Số dòng " + DetailRows);
		Return False;
	Except
		Text.AddLine("Error" + Chars.Tab + "R1_Rows_01Dec" + Chars.Tab
			+ StrReplace(StrReplace(ErrorDescription(), Chars.LF, " "), Chars.CR, " "));
		Return False;
	EndTry;
	
EndFunction

// R3 tại 25/12/2026: biên bản Biển Xanh (hạn 10/12) quá hạn 15 ngày. FAIL nếu ngày báo cáo bị bỏ qua.
Function R3DaysOverdue25Dec(Text)
	
	Try
		For Each Row In ReportTable("CustomerDebts", Date(2026, 12, 25)) Do
			If ValueIsFilled(Row.DebtDocument) And Row.Customer.Description = "Nhà hàng Hải sản Biển Xanh" Then
				If Row.DaysOverdue = 15 Then
					Return True;
				EndIf;
				Text.AddLine("Error" + Chars.Tab + "R3_DaysOverdue_25Dec" + Chars.Tab + "DaysOverdue " + Row.DaysOverdue);
				Return False;
			EndIf;
		EndDo;
		Text.AddLine("Error" + Chars.Tab + "R3_DaysOverdue_25Dec" + Chars.Tab + "Không thấy dòng Biển Xanh");
		Return False;
	Except
		Text.AddLine("Error" + Chars.Tab + "R3_DaysOverdue_25Dec" + Chars.Tab
			+ StrReplace(StrReplace(ErrorDescription(), Chars.LF, " "), Chars.CR, " "));
		Return False;
	EndTry;
	
EndFunction

// R3 tại 15/12/2026: đúng 4 dòng còn nợ; Trường Hoa Sen 2 dòng, Biển Xanh 1, An Tâm 1.
Function R3Rows(Text)
	
	Try
		Count = New Map;
		DetailRows = 0;
		For Each Row In ReportTable("CustomerDebts", Date(2026, 12, 15)) Do
			If ValueIsFilled(Row.DebtDocument) Then // bỏ dòng nhóm khách
				DetailRows = DetailRows + 1;
				Name = Row.Customer.Description;
				Count.Insert(Name, ?(Count.Get(Name) = Undefined, 0, Count.Get(Name)) + 1);
			EndIf;
		EndDo;
		If DetailRows = 4 And Count.Count() = 3 And Count.Get("Trường Tiểu học Hoa Sen") = 2
			And Count.Get("Nhà hàng Hải sản Biển Xanh") = 1 And Count.Get("Phòng khám Đa khoa An Tâm") = 1 Then
			Return True;
		EndIf;
		Text.AddLine("Error" + Chars.Tab + "R3_Open_4" + Chars.Tab + "Số dòng " + DetailRows + ", khách " + Count.Count());
		Return False;
	Except
		Text.AddLine("Error" + Chars.Tab + "R3_Open_4" + Chars.Tab
			+ StrReplace(StrReplace(ErrorDescription(), Chars.LF, " "), Chars.CR, " "));
		Return False;
	EndTry;
	
EndFunction

// R4 kỳ 01/06-31/12/2026, nhóm Tháng x Mảng. Maintenance = False: mỗi tháng 6..12 có doanh thu > 0.
// Maintenance = True: mảng Bảo trì > 0 ở tháng 9..12 và không có ở tháng 6..8.
Function R4Months(Text, CheckName, Maintenance)
	
	Try
		Parameters = New Structure("BeginOfPeriod, EndOfPeriod", Date(2026, 6, 1), Date(2026, 12, 31));
		Months = New Map;
		For Each Row In ReportTable("RevenueByStream", Undefined, Parameters, "Month,RevenueStream") Do
			If ValueIsFilled(Row.RevenueStream) And Row.Revenue > 0
				And (Not Maintenance Or Row.RevenueStream = Enums.RevenueStreams.Maintenance) Then
				Months.Insert(Month(Row.Month), True);
			EndIf;
		EndDo;
		For MonthNumber = 6 To 12 Do
			Expected = ?(Maintenance, MonthNumber >= 9, True);
			If (Months.Get(MonthNumber) <> Undefined) <> Expected Then
				Text.AddLine("Error" + Chars.Tab + CheckName + Chars.Tab + "Tháng " + MonthNumber);
				Return False;
			EndIf;
		EndDo;
		Return True;
	Except
		Text.AddLine("Error" + Chars.Tab + CheckName + Chars.Tab
			+ StrReplace(StrReplace(ErrorDescription(), Chars.LF, " "), Chars.CR, " "));
		Return False;
	EndTry;
	
EndFunction

// R5 tại 15/12/2026: cả bốn nhóm tuổi nợ đều có tổng > 0.
Function R5Buckets(Text)
	
	Try
		Parameters = New Structure("BeginOfPeriod, EndOfPeriod", Date(2026, 1, 1), Date(2026, 12, 31));
		Totals = New Structure("NotDue, Overdue1To30, Overdue31To60, OverdueOver60", 0, 0, 0, 0);
		For Each Row In ReportTable("DebtAgingAndTopCustomers", Date(2026, 12, 15), Parameters) Do
			If ValueIsFilled(Row.Customer) Then // bỏ dòng tổng chung
				Totals.NotDue = Totals.NotDue + Row.NotDue;
				Totals.Overdue1To30 = Totals.Overdue1To30 + Row.Overdue1To30;
				Totals.Overdue31To60 = Totals.Overdue31To60 + Row.Overdue31To60;
				Totals.OverdueOver60 = Totals.OverdueOver60 + Row.OverdueOver60;
			EndIf;
		EndDo;
		Failed = False;
		For Each Total In Totals Do
			If Total.Value <= 0 Then
				Text.AddLine("Error" + Chars.Tab + "R5_Buckets" + Chars.Tab + "Nhóm " + Total.Key + " = " + Total.Value);
				Failed = True;
			EndIf;
		EndDo;
		Return Not Failed;
	Except
		Text.AddLine("Error" + Chars.Tab + "R5_Buckets" + Chars.Tab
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

// Đơn hàng mới không có báo giá bị từ chối (thông báo nhắc trường Báo giá).
Function OrderWithoutQuotationRejected()
	
	Order = Documents.SalesOrder.CreateDocument();
	Order.Date = Date(2026, 12, 14, 9, 30, 0);
	Order.Customer = DemoDataServer.CustomerRef("Chị Phạm Thu Hằng");
	Return WriteFailsWith(Order, Undefined, "Báo giá") Or WriteFailsWith(Order, Undefined, "Quotation");
	
EndFunction

// Đơn hàng lập tay từ báo giá Từ chối (Minh Phát) bị chặn.
Function OrderFromRejectedQuotationRejected()
	
	Order = Documents.SalesOrder.CreateDocument();
	Order.Date = Date(2026, 12, 14, 9, 30, 0);
	Order.Quotation = DemoDataServer.QuotationRef("Công ty TNHH May mặc Minh Phát");
	Return WriteFailsWith(Order, Undefined, "bị từ chối");
	
EndFunction

// Mọi đơn hàng có số dòng và tổng tiền bằng báo giá gốc.
Function OrdersCopyQuotationLines()
	
	Query = New Query("SELECT Orders.Ref AS Ref FROM Document.SalesOrder AS Orders");
	Selection = Query.Execute().Select();
	Checked = 0;
	While Selection.Next() Do
		Order = Selection.Ref;
		Quote = Order.Quotation;
		If Order.Lines.Count() <> Quote.Lines.Count() Or Order.Lines.Count() = 0 Or Order.Total <> Quote.Total Then
			Return False;
		EndIf;
		Checked = Checked + 1;
	EndDo;
	Return Checked > 0;
	
EndFunction

// Đơn hàng tạm của khách (báo giá 09:00, đơn 09:30 ngày 14/12/2026). Người gọi phải bọc trong giao dịch rồi hủy.
Function TransientOrder(CustomerDescription, LinesText)
	
	Quote = DemoDataServer.NewQuotation(CustomerDescription, Date(2026, 12, 14, 9, 0, 0), LinesText);
	Quote.Write();
	Order = Documents.SalesOrder.CreateDocument();
	Order.Fill(Quote.Ref);
	Order.Date = Date(2026, 12, 14, 9, 30, 0);
	Order.Write();
	Return Order.Ref;
	
EndFunction

// Phiếu xuất 10 máy RO 9 lõi (tồn 5) bị chặn "Không đủ tồn kho". Đơn hàng tạm chỉ tồn tại trong giao dịch bị hủy.
Function GoodsIssueOverStockRejected()
	
	Passed = False;
	BeginTransaction();
	Try
		Issue = Documents.GoodsIssue.CreateDocument();
		Issue.Fill(TransientOrder("Chị Phạm Thu Hằng", "Máy lọc RO 9 lõi gia đình:10:0"));
		Issue.Date = Date(2026, 12, 14, 12, 0, 0);
		Passed = WriteFailsWith(Issue, DocumentWriteMode.Posting, "Không đủ tồn kho");
	Except
		Passed = False;
	EndTry;
	If TransactionActive() Then
		RollbackTransaction();
	EndIf;
	Return Passed;
	
EndFunction

// Phiếu xuất thứ hai cho đơn hàng của Anh Hải (đã có phiếu xuất ghi sổ) bị chặn.
Function SecondGoodsIssueRejected()
	
	Issue = Documents.GoodsIssue.CreateDocument();
	Issue.Fill(DemoDataServer.OrderRef("Anh Nguyễn Văn Hải"));
	Issue.Date = Date(2026, 12, 14, 12, 0, 0);
	Return WriteFailsWith(Issue, DocumentWriteMode.Posting, "đã có phiếu xuất kho");
	
EndFunction

// Biên bản có dòng máy chưa tạo thẻ thiết bị bị chặn khi ghi sổ.
Function AcceptanceWithoutCardRejected()
	
	Acceptance = Documents.InstallationAcceptance.CreateDocument();
	Acceptance.Fill(DemoDataServer.GoodsIssueRef("Anh Nguyễn Văn Hải"));
	Acceptance.Date = Date(2026, 12, 14, 10, 0, 0);
	Return WriteFailsWith(Acceptance, DocumentWriteMode.Posting, "chưa có thẻ thiết bị");
	
EndFunction

// Đơn 2 máy RO 9 lõi chiết khấu 5%: biên bản tạo dựa trên phiếu xuất có 2 dòng số lượng 1, tổng tiền bằng đơn hàng.
// Mọi chứng từ tạm nằm trong giao dịch bị hủy.
Function AcceptanceSplitsUnits()
	
	Passed = False;
	BeginTransaction();
	Try
		Order = TransientOrder("Chị Phạm Thu Hằng", "Máy lọc RO 9 lõi gia đình:2:5");
		Issue = Documents.GoodsIssue.CreateDocument();
		Issue.Fill(Order);
		Issue.Date = Date(2026, 12, 14, 12, 0, 0);
		Issue.Write(DocumentWriteMode.Posting);
		Acceptance = Documents.InstallationAcceptance.CreateDocument();
		Acceptance.Fill(Issue.Ref);
		Passed = Acceptance.Lines.Count() = 2 And Acceptance.Lines[0].Quantity = 1 And Acceptance.Lines[1].Quantity = 1
			And Acceptance.Lines.Total("Amount") = Order.Total And Order.Total > 0;
	Except
		Passed = False;
	EndTry;
	If TransactionActive() Then
		RollbackTransaction();
	EndIf;
	Return Passed;
	
EndFunction

// Đơn hàng thứ hai cho báo giá của Anh Hải (đã có đơn hàng) bị chặn.
Function SecondOrderForQuoteRejected()
	
	Order = Documents.SalesOrder.CreateDocument();
	Order.Date = Date(2026, 12, 14, 9, 30, 0);
	Order.Fill(DemoDataServer.QuotationRef("Anh Nguyễn Văn Hải"));
	Return WriteFailsWith(Order, Undefined, "đã có đơn hàng");
	
EndFunction

// Mọi bản ghi mốc lõi của biên bản Anh Hải có Period = ngày biên bản (20/06/2026 10:00). Code phải gán Period (nền tảng không tự điền).
Function HaiFilterPeriodsEqualDocDate()
	
	Query = New Query;
	Query.Text =
	"SELECT
	|	FR.Period AS Period
	|FROM
	|	InformationRegister.FilterReplacements AS FR
	|WHERE
	|	FR.Recorder = &Recorder";
	Query.SetParameter("Recorder", DemoDataServer.AcceptanceRef("Anh Nguyễn Văn Hải"));
	Selection = Query.Execute().Select();
	If Selection.Count() = 0 Then
		Return False;
	EndIf;
	While Selection.Next() Do
		If Selection.Period <> Date(2026, 6, 20, 10, 0, 0) Then
			Return False;
		EndIf;
	EndDo;
	Return True;
	
EndFunction

// Biên bản tạo dựa trên phiếu xuất chưa ghi sổ (serial và thẻ thiết bị đầy đủ) bị chặn khi ghi sổ. Mọi chứng từ tạm nằm trong giao dịch bị hủy.
Function AcceptanceFromUnpostedIssueRejected()
	
	Passed = False;
	BeginTransaction();
	Try
		Issue = Documents.GoodsIssue.CreateDocument();
		Issue.Fill(TransientOrder("Chị Phạm Thu Hằng", "Máy lọc RO 9 lõi gia đình:1:0"));
		Issue.Date = Date(2026, 12, 14, 12, 0, 0);
		Issue.Write();
		Acceptance = Documents.InstallationAcceptance.CreateDocument();
		Acceptance.Fill(Issue.Ref);
		Acceptance.Date = Date(2026, 12, 14, 13, 0, 0);
		Acceptance.Lines[0].SerialNumber = "KT-CHECK-0001";
		Acceptance.CreateEquipmentCards();
		Passed = WriteFailsWith(Acceptance, DocumentWriteMode.Posting, "Phiếu xuất kho chưa được ghi sổ");
	Except
		Passed = False;
	EndTry;
	If TransactionActive() Then
		RollbackTransaction();
	EndIf;
	Return Passed;
	
EndFunction

// Gán khách khác rồi ghi: sau ghi, khách phải bằng khách của chứng từ gốc (Expected). Giao dịch luôn hủy.
Function CustomerForcedFromBasis(Doc, Expected)
	
	Passed = False;
	BeginTransaction();
	Try
		Doc.Customer = DemoDataServer.CustomerRef("Chị Phạm Thu Hằng");
		Doc.Write();
		Passed = ValueIsFilled(Expected) And Doc.Customer = Expected And Expected <> DemoDataServer.CustomerRef("Chị Phạm Thu Hằng");
	Except
		Passed = False;
	EndTry;
	If TransactionActive() Then
		RollbackTransaction();
	EndIf;
	Return Passed;
	
EndFunction

// Phiếu xuất lùi ngày 10/06/2026 (tồn tại mốc còn 2 máy 50 L/h, về sau về 0) bị chặn vì tồn hiện tại âm. Giao dịch luôn hủy.
Function BackdatedIssueOverStockRejected()
	
	Passed = False;
	BeginTransaction();
	Try
		Issue = Documents.GoodsIssue.CreateDocument();
		Issue.Fill(TransientOrder("Chị Phạm Thu Hằng", "Máy lọc RO bán công nghiệp 50 L/h:1:0"));
		Issue.Date = Date(2026, 6, 10, 12, 0, 0);
		Passed = WriteFailsWith(Issue, DocumentWriteMode.Posting, "Không đủ tồn kho");
	Except
		Passed = False;
	EndTry;
	If TransactionActive() Then
		RollbackTransaction();
	EndIf;
	Return Passed;
	
EndFunction

// Dữ liệu mẫu không gọi được từ client; điểm vào build gọi được từ client nhưng có kiểm quyền quản trị.
Function BuildEntryGuarded()
	
	EntryModule = Metadata.CommonModules.Find("BuildServerCall");
	Return EntryModule <> Undefined And EntryModule.ServerCall
		And Not Metadata.CommonModules.DemoDataServer.ServerCall;
	
EndFunction

// Hạn thay kế tiếp của một lõi trên máy của Anh Hải (lát cắt cuối); Undefined nếu chưa có bản ghi.
Function HaiDueDate(FilterDescription)
	
	Query = New Query;
	Query.Text =
	"SELECT
	|	FR.NextDueDate AS NextDueDate
	|FROM
	|	InformationRegister.FilterReplacements.SliceLast(, Equipment = &Equipment AND Filter = &Filter) AS FR";
	Query.SetParameter("Equipment", DemoDataServer.EquipmentRef("HP-2026-0001"));
	Query.SetParameter("Filter", DemoDataServer.ItemRef(FilterDescription));
	Selection = Query.Execute().Select();
	If Selection.Next() Then
		Return Selection.NextDueDate;
	EndIf;
	Return Undefined;
	
EndFunction

// Số phiếu bảo trì đã ghi sổ.
Function PostedMaintenanceCount()
	
	Query = New Query("SELECT COUNT(*) AS Cnt FROM Document.MaintenanceOrder AS Docs WHERE Docs.Posted");
	Selection = Query.Execute().Select();
	Selection.Next();
	Return Selection.Cnt;
	
EndFunction

// Biên bản Biển Xanh còn nợ nguyên số tiền (số dư CustomerSettlements = Total > 0).
Function BienXanhDebtIsOpen()
	
	Acceptance = DemoDataServer.AcceptanceRef("Nhà hàng Hải sản Biển Xanh");
	Query = New Query;
	Query.Text =
	"SELECT
	|	ISNULL(SUM(CS.AmountBalance), 0) AS AmountBalance
	|FROM
	|	AccumulationRegister.CustomerSettlements.Balance(, DebtDocument = &DebtDocument) AS CS";
	Query.SetParameter("DebtDocument", Acceptance);
	Selection = Query.Execute().Select();
	Selection.Next();
	Return Not Acceptance.IsEmpty() And Acceptance.Total > 0 And Selection.AmountBalance = Acceptance.Total;
	
EndFunction

// Doanh thu bán thiết bị trong tháng 6/2026 (Turnovers của Sales).
Function EquipmentSalesInJune()
	
	Query = New Query;
	Query.Text =
	"SELECT
	|	ISNULL(SUM(Sales.AmountTurnover), 0) AS Amount
	|FROM
	|	AccumulationRegister.Sales.Turnovers(&Begin, &End, , RevenueStream = &Stream) AS Sales";
	Query.SetParameter("Begin", Date(2026, 6, 1));
	Query.SetParameter("End", EndOfDay(Date(2026, 6, 30)));
	Query.SetParameter("Stream", Enums.RevenueStreams.EquipmentSales);
	Selection = Query.Execute().Select();
	Selection.Next();
	Return Selection.Amount;
	
EndFunction

// Thử ghi sổ lại hoặc hủy ghi sổ chứng từ đã có trong giao dịch luôn hủy. True nếu có thông báo/lỗi chứa ExpectedText
// (khối chặn báo lỗi ngay đầu thủ tục nên không đổi dữ liệu). Cancel không ném ngoại lệ cũng tính.
Function PostingChangeBlocked(DocumentRef, WriteMode, ExpectedText)
	
	GetUserMessages(True); // xóa thông báo còn tồn từ kiểm tra trước
	ErrorText = "";
	BeginTransaction();
	Try
		DocumentObject = DocumentRef.GetObject();
		DocumentObject.Write(WriteMode);
	Except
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
	Return Found;
	
EndFunction

// Phiếu nhập hàng theo ngày giờ chứng từ; ref rỗng nếu không có.
Function GoodsReceiptRef(ReceiptDate)
	
	Query = New Query;
	Query.Text =
	"SELECT TOP 1
	|	Docs.Ref AS Ref
	|FROM
	|	Document.GoodsReceipt AS Docs
	|WHERE
	|	Docs.Date = &Date";
	Query.SetParameter("Date", ReceiptDate);
	Selection = Query.Execute().Select();
	If Selection.Next() Then
		Return Selection.Ref;
	EndIf;
	Return Documents.GoodsReceipt.EmptyRef();
	
EndFunction

// Số dư công nợ hiện tại của một chứng từ nợ (0 nếu không có dòng).
Function DebtBalance(DebtDocument)
	
	Query = New Query;
	Query.Text =
	"SELECT
	|	ISNULL(SUM(CS.AmountBalance), 0) AS AmountBalance
	|FROM
	|	AccumulationRegister.CustomerSettlements.Balance(, DebtDocument = &DebtDocument) AS CS";
	Query.SetParameter("DebtDocument", DebtDocument);
	Selection = Query.Execute().Select();
	Selection.Next();
	Return Selection.AmountBalance;
	
EndFunction

// Số chứng từ còn nợ (số dư công nợ > 0). Chọn DebtDocument để bảng ảo giữ chiều này, không gộp thành một dòng.
Function OpenDebtCount()
	
	Query = New Query;
	Query.Text =
	"SELECT
	|	CS.DebtDocument AS DebtDocument
	|FROM
	|	AccumulationRegister.CustomerSettlements.Balance(, ) AS CS
	|WHERE
	|	CS.AmountBalance > 0";
	Return Query.Execute().Select().Count();
	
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
