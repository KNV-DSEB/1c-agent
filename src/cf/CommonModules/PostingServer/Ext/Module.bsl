#Region Public

// Báo lỗi cho người dùng và đặt Cancel
Procedure ReportError(Text, Cancel) Export
	
	UserMsg = New UserMessage;
	UserMsg.Text = Text;
	UserMsg.Message();
	Cancel = True;
	
EndProcedure

// Khóa Stock theo các mặt hàng đến hết giao dịch
Procedure LockStock(ItemsArray) Export
	
	Lock = New DataLock;
	For Each Item In ItemsArray Do
		LockItem = Lock.Add("AccumulationRegister.Stock");
		LockItem.Mode = DataLockMode.Exclusive;
		LockItem.SetValue("Item", Item);
	EndDo;
	Lock.Lock();
	
EndProcedure

// Báo lỗi với mỗi mặt hàng có tồn âm tại Boundary (Undefined = số dư hiện tại)
Procedure CheckStock(Boundary, ItemsArray, Cancel) Export
	
	Query = New Query;
	Query.Text =
	"SELECT
	|	StockBalance.Item AS Item,
	|	StockBalance.QuantityBalance AS QuantityBalance
	|FROM
	|	AccumulationRegister.Stock.Balance(&Boundary, Item IN (&Items)) AS StockBalance
	|WHERE
	|	StockBalance.QuantityBalance < 0";
	Query.SetParameter("Boundary", Boundary);
	Query.SetParameter("Items", ItemsArray);
	Selection = Query.Execute().Select();
	While Selection.Next() Do
		ReportError(StrTemplate("Không đủ tồn kho: %1, thiếu %2.", Selection.Item, -Selection.QuantityBalance), Cancel);
	EndDo;
	
EndProcedure

#EndRegion
