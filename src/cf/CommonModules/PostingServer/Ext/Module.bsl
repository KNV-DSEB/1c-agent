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

// Đã có chứng từ khác cùng loại, cùng chứng từ gốc, đã ghi sổ hay chưa
Function OtherPostedExists(DocumentName, BasisField, Basis, Ref) Export
	
	Query = New Query;
	Query.Text = StrTemplate(
	"SELECT TOP 1
	|	D.Ref AS Ref
	|FROM
	|	Document.%1 AS D
	|WHERE
	|	D.%2 = &Basis
	|	AND D.Posted
	|	AND D.Ref <> &Ref", DocumentName, BasisField);
	Query.SetParameter("Basis", Basis);
	Query.SetParameter("Ref", Ref);
	Return Not Query.Execute().IsEmpty();
	
EndFunction

// Chứng từ công nợ đã có phiếu thu đã ghi sổ hay chưa
Function HasPostedReceipts(DebtDocument) Export
	
	Query = New Query;
	Query.Text =
	"SELECT TOP 1
	|	CR.Ref AS Ref
	|FROM
	|	Document.CashReceipt AS CR
	|WHERE
	|	CR.DebtDocument = &DebtDocument
	|	AND CR.Posted";
	Query.SetParameter("DebtDocument", DebtDocument);
	Return Not Query.Execute().IsEmpty();
	
EndFunction

// Phiếu xuất kho đã có biên bản nghiệm thu đã ghi sổ hay chưa
Function HasPostedAcceptance(GoodsIssue) Export
	
	Query = New Query;
	Query.Text =
	"SELECT TOP 1
	|	IA.Ref AS Ref
	|FROM
	|	Document.InstallationAcceptance AS IA
	|WHERE
	|	IA.GoodsIssue = &GoodsIssue
	|	AND IA.Posted";
	Query.SetParameter("GoodsIssue", GoodsIssue);
	Return Not Query.Execute().IsEmpty();
	
EndFunction

#EndRegion
