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
