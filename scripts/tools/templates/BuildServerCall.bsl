#Region Public

// Điểm vào build (script gọi từ ManagedApplicationModule): chỉ quản trị viên được nạp dữ liệu mẫu.
// Nạp dữ liệu mẫu và tạo user. Gọi một lần khi build.
Procedure FillAll() Export
	
	CheckAdministrator();
	DemoDataServer.FillAll();
	
EndProcedure

// Ghi số bản ghi và kết quả tự kiểm ra file; chỉ quản trị viên.
Procedure WriteRecordCounts(FilePath) Export
	
	CheckAdministrator();
	DemoDataServer.WriteRecordCounts(FilePath);
	
EndProcedure

#EndRegion

#Region Private

// Chặn người không có quyền quản trị (infobase chưa có user thì mọi quyền đều có).
Procedure CheckAdministrator()
	
	If Not AccessRight("Administration", Metadata) Then
		Raise "Chỉ quản trị viên được nạp dữ liệu mẫu.";
	EndIf;
	
EndProcedure

#EndRegion
