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
