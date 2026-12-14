#Region EventHandlers

// Khi build, script chạy ENTERPRISE với /C "SeedDemoData;<file>" hoặc /C "RecordCounts;<file>".
// Người dùng mở bình thường thì không có tham số này nên không ảnh hưởng.
Procedure OnStart()
	
	If StrStartsWith(LaunchParameter, "SeedDemoData") Or StrStartsWith(LaunchParameter, "RecordCounts") Then
		Parts = StrSplit(LaunchParameter, ";");
		// Lỗi lúc chạy thì ghi một dòng Error vào file đếm, không để hộp thoại lỗi treo build.
		Try
			If Parts[0] = "SeedDemoData" Then
				BuildServerCall.FillAll();
			EndIf;
			If Parts.Count() > 1 Then
				BuildServerCall.WriteRecordCounts(Parts[1]);
			EndIf;
		Except
			If Parts.Count() > 1 Then
				ErrorText = StrReplace(StrReplace(ErrorDescription(), Chars.LF, " "), Chars.CR, " ");
				Text = New TextDocument;
				Text.AddLine("Error" + Chars.Tab + "OnStart" + Chars.Tab + ErrorText);
				Text.Write(Parts[1], TextEncoding.UTF8);
			EndIf;
		EndTry;
		Exit(False);
	EndIf;
	
EndProcedure

#EndRegion
