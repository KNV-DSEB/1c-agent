#Region EventHandlers

// Tạo dựa trên biên bản/phiếu bảo trì: số tiền mặc định = số còn nợ
Procedure Filling(FillingData, FillingText, StandardProcessing)
	
	If TypeOf(FillingData) <> Type("DocumentRef.InstallationAcceptance")
		And TypeOf(FillingData) <> Type("DocumentRef.MaintenanceOrder") Then
		Return;
	EndIf;
	DebtDocument = FillingData;
	Customer = FillingData.Customer;
	Query = New Query;
	Query.Text =
	"SELECT
	|	CS.AmountBalance AS AmountBalance
	|FROM
	|	AccumulationRegister.CustomerSettlements.Balance(, DebtDocument = &DebtDocument) AS CS";
	Query.SetParameter("DebtDocument", DebtDocument);
	Selection = Query.Execute().Select();
	Amount = ?(Selection.Next(), Selection.AmountBalance, 0);
	
EndProcedure

// Khách luôn lấy theo chứng từ công nợ. Ghi sổ từ code không tự kiểm tra điền nên chạy lại kiểm tra
Procedure BeforeWrite(Cancel, WriteMode, PostingMode)
	
	If DataExchange.Load Then
		Return;
	EndIf;
	If ValueIsFilled(DebtDocument) Then
		Customer = DebtDocument.Customer;
	EndIf;
	If WriteMode = DocumentWriteMode.Posting And Not CheckFilling() Then
		Cancel = True;
	EndIf;
	
EndProcedure

// Ghi giảm nợ, chặn thu quá số còn nợ
Procedure Posting(Cancel, PostingMode)
	
	If Amount <= 0 Then
		PostingServer.ReportError("Số tiền thu phải lớn hơn 0.", Cancel);
		Return;
	EndIf;
	
	LockSet = New DataLock;
	LockItem = LockSet.Add("AccumulationRegister.CustomerSettlements");
	LockItem.Mode = DataLockMode.Exclusive;
	LockItem.SetValue("DebtDocument", DebtDocument);
	LockSet.Lock();
	
	RegisterRecords.CustomerSettlements.Write = True;
	Record = RegisterRecords.CustomerSettlements.Add();
	Record.RecordType = AccumulationRecordType.Expense;
	Record.Period = Date;
	Record.Customer = Customer;
	Record.DebtDocument = DebtDocument;
	Record.Amount = Amount;
	RegisterRecords.Write();
	
	Query = New Query;
	Query.Text =
	"SELECT
	|	CS.AmountBalance AS AmountBalance
	|FROM
	|	AccumulationRegister.CustomerSettlements.Balance(&Boundary, DebtDocument = &DebtDocument) AS CS
	|WHERE
	|	CS.AmountBalance < 0";
	Query.SetParameter("Boundary", New Boundary(PointInTime(), BoundaryType.Including));
	Query.SetParameter("DebtDocument", DebtDocument);
	Selection = Query.Execute().Select();
	If Selection.Next() Then
		PostingServer.ReportError(StrTemplate("Thu vượt số còn nợ của chứng từ %1 là %2.",
			DebtDocument, -Selection.AmountBalance), Cancel);
		Return;
	EndIf;
	
	// Phiếu thu lùi ngày: số dư tại mốc của phiếu còn đủ nhưng các phiếu thu sau đó làm số dư hiện tại âm
	Query.Text =
	"SELECT
	|	CS.AmountBalance AS AmountBalance
	|FROM
	|	AccumulationRegister.CustomerSettlements.Balance(, DebtDocument = &DebtDocument) AS CS
	|WHERE
	|	CS.AmountBalance < 0";
	Selection = Query.Execute().Select();
	If Selection.Next() Then
		PostingServer.ReportError(StrTemplate("Thu vượt số còn nợ của chứng từ %1 là %2.",
			DebtDocument, -Selection.AmountBalance), Cancel);
	EndIf;
	
EndProcedure

#EndRegion
