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
