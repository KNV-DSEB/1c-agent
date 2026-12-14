// Tự kiểm của giải pháp: chạy khi build, kết quả ghi vào file đếm (Check<TAB>Tên<TAB>PASS|FAIL).
// Gọi từ DemoDataServer.WriteRecordCounts. Mỗi task thêm kiểm vào RunChecks.

#Region Public

// Các kiểm tra tự động của giải pháp; mỗi task thêm kiểm vào đây. Kết quả vào file đếm.
Procedure RunChecks(Text) Export
	
	AddCheck(Text, "Smoke", True);
	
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
Function ReportTable(ReportName)
	
	Schema = Reports[ReportName].GetTemplate("MainDataCompositionSchema");
	Composer = New DataCompositionTemplateComposer;
	Template = Composer.Execute(Schema, Schema.DefaultSettings, , , Type("DataCompositionValueCollectionTemplateGenerator"));
	Processor = New DataCompositionProcessor;
	Processor.Initialize(Template);
	Table = New ValueTable;
	Output = New DataCompositionResultValueCollectionOutputProcessor;
	Output.SetObject(Table);
	Output.Output(Processor);
	Return Table;
	
EndFunction

#EndRegion
