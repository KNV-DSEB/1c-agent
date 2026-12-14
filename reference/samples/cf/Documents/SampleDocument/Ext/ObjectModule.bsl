Procedure Posting(Cancel, Mode)
	RegisterRecords.SampleAccumRegister.Write = True;
	For Each CurRowItems In Items Do
		Record = RegisterRecords.SampleAccumRegister.Add();
		Record.RecordType = AccumulationRecordType.Receipt;
		Record.Period = Date;
		Record.Item = CurRowItems.Item;
		Record.Quantity = CurRowItems.Amount;
	EndDo;

	RegisterRecords.SampleTurnoverRegister.Write = True;
	For Each CurRowItems In Items Do
		Record = RegisterRecords.SampleTurnoverRegister.Add();
		Record.Period = Date;
		Record.Item = CurRowItems.Item;
		Record.Amount = CurRowItems.Amount;
	EndDo;
EndProcedure
