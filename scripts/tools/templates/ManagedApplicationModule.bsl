#Region EventHandlers

// Khi build, script chạy ENTERPRISE với /C "SeedDemoData;<file>" hoặc /C "RecordCounts;<file>".
// Người dùng mở bình thường thì không có tham số này nên không ảnh hưởng.
Procedure OnStart()
	
	If StrStartsWith(LaunchParameter, "SeedDemoData") Or StrStartsWith(LaunchParameter, "RecordCounts") Then
		Parts = StrSplit(LaunchParameter, ";");
		If Parts[0] = "SeedDemoData" Then
			DemoDataServer.FillAll();
		EndIf;
		If Parts.Count() > 1 Then
			DemoDataServer.WriteRecordCounts(Parts[1]);
		EndIf;
		Exit(False);
	EndIf;
	
EndProcedure

#EndRegion
