// Dữ liệu mẫu và tài khoản người dùng cho bài thi.
// Gọi khi build: 1cv8 ENTERPRISE ... /C "SeedDemoData;<file đếm>" (xem scripts/seed-data.ps1).
// Chỉ dùng hàm có trong Syntax Assistant của nền tảng.

#Region Public

// Nạp toàn bộ dữ liệu mẫu và tạo user. Thứ tự: Catalog -> Information register -> Document -> User.
Procedure FillAll() Export
	
	FillCatalogs();
	FillInformationRegisters();
	FillDocuments();
	CreateUsers();
	
EndProcedure

// Ghi số bản ghi của từng đối tượng và danh sách user ra file (build kiểm tra >= 5).
//
// Parameters:
//  FilePath - String - đường dẫn file kết quả trên máy chạy server (chế độ file: chính máy build).
Procedure WriteRecordCounts(FilePath) Export
	
	Text = New TextDocument;
	AddCounts(Text, Metadata.Catalogs, "Catalog");
	AddCounts(Text, Metadata.Documents, "Document");
	AddCounts(Text, Metadata.InformationRegisters, "InformationRegister");
	AddCounts(Text, Metadata.AccumulationRegisters, "AccumulationRegister");
	
	For Each User In InfoBaseUsers.GetUsers() Do
		RoleNames = New Array;
		For Each Role In User.Roles Do
			RoleNames.Add(Role.Name);
		EndDo;
		Text.AddLine(StrTemplate("User	%1	%2	%3", User.Name, StrConcat(RoleNames, ","),
			?(User.PasswordIsSet, "HAS_PASSWORD", "NO_PASSWORD")));
	EndDo;
	
	RunChecks(Text);
	
	Text.Write(FilePath, TextEncoding.UTF8);
	
EndProcedure

#EndRegion

#Region Private

Procedure AddCounts(Text, Collection, Kind)
	
	For Each MetadataObject In Collection Do
		Query = New Query("SELECT COUNT(*) AS Cnt FROM " + Kind + "." + MetadataObject.Name);
		Selection = Query.Execute().Select();
		Selection.Next();
		Text.AddLine(StrTemplate("%1.%2	%3", Kind, MetadataObject.Name, Format(Selection.Cnt, "NG=0")));
	EndDo;
	
EndProcedure

// Catalog: mỗi Catalog tối thiểu 05 phần tử (mục 5.5). Viết tìm-hoặc-tạo để chạy lại không nhân đôi.
Procedure FillCatalogs()
	
	// TODO (data-seeder): thêm dữ liệu theo data/seed/*.csv
	
EndProcedure

// Information register: giá, định mức, trạng thái theo thời gian.
Procedure FillInformationRegisters()
	
	// TODO (data-seeder)
	
EndProcedure

// Document: mỗi Document tối thiểu 05 chứng từ, ghi sổ theo thứ tự ngày.
Procedure FillDocuments()
	
	// TODO (data-seeder): Doc.Write(DocumentWriteMode.Posting);
	
EndProcedure

// Tài khoản không mật khẩu, mỗi vai trò ít nhất một tài khoản (mục 5.4). Admin tạo đầu tiên.
Procedure CreateUsers()
	
	CreateUser("Admin", "Quản trị hệ thống", "FullRights");
	// TODO (roles-security): thêm user theo data/seed/users.csv
	
EndProcedure

// Tạo hoặc cập nhật tài khoản không mật khẩu.
//
// Parameters:
//  Name - String - tên đăng nhập.
//  FullName - String - tên đầy đủ.
//  RoleNames - String - tên các vai trò, phân cách bằng ";" (như data/seed/users.csv).
Procedure CreateUser(Name, FullName, RoleNames)
	
	User = InfoBaseUsers.FindByName(Name);
	If User = Undefined Then
		User = InfoBaseUsers.CreateUser();
	EndIf;
	User.Name = Name;
	User.FullName = FullName;
	User.StandardAuthentication = True;
	User.ShowInList = True;
	User.Roles.Clear();
	For Each RoleName In StrSplit(RoleNames, ";", False) Do
		Role = Metadata.Roles.Find(TrimAll(RoleName));
		If Role = Undefined Then
			Raise StrTemplate("Không tìm thấy vai trò %1 khi tạo user %2", RoleName, Name);
		EndIf;
		User.Roles.Add(Role);
	EndDo;
	User.Write();
	
EndProcedure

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

// Các kiểm tra tự động của giải pháp; mỗi task thêm kiểm vào đây. Kết quả vào file đếm.
Procedure RunChecks(Text)
	
	AddCheck(Text, "Smoke", True);
	
EndProcedure

#EndRegion
