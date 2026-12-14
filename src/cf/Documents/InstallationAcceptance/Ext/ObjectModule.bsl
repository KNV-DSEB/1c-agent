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
			For Counter = 1 To UnitCount Do
				NewRow = Lines.Add();
				FillPropertyValues(NewRow, Row, "Item, Price, DiscountPercent");
				NewRow.Quantity = 1;
				// dòng cuối nhận phần lẻ do làm tròn để tổng khớp đơn hàng
				NewRow.Amount = ?(Counter >= UnitCount, Row.Amount - UnitAmount * (UnitCount - 1), UnitAmount);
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
