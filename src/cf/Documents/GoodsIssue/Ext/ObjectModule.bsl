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

// Ghi sổ từ code không tự kiểm tra điền: chạy lại để chặn phiếu thiếu đơn hàng, dòng hàng
Procedure BeforeWrite(Cancel, WriteMode, PostingMode)

	If DataExchange.Load Then
		Return;
	EndIf;
	If WriteMode = DocumentWriteMode.Posting And Not CheckFilling() Then
		Cancel = True;
	EndIf;

EndProcedure

// Ghi giảm tồn, chặn tồn âm, mỗi đơn hàng một phiếu xuất đã ghi sổ
Procedure Posting(Cancel, PostingMode)

	If PostingServer.OtherPostedExists("GoodsIssue", "SalesOrder", SalesOrder, Ref) Then
		PostingServer.ReportError("Đơn hàng này đã có phiếu xuất kho được ghi sổ.", Cancel);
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

EndProcedure

#EndRegion
