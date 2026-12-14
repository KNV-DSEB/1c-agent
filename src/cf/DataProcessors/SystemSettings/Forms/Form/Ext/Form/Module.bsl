#Region EventHandlers

// Đọc giá trị hiện tại của hai tham số từ Constant lên form.
&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	
	DiscountThreshold = Constants.DiscountApprovalThreshold.Get();
	WarningDays = Constants.DueWarningDays.Get();
	
EndProcedure

// Lệnh "Lưu": ghi hai tham số vào Constant.
&AtClient
Procedure Save(Command)
	
	If SaveAtServer() Then
		ShowMessageBox(, "Đã lưu tham số hệ thống.");
	EndIf;
	
EndProcedure

#EndRegion

#Region Private

// Ghi giá trị trên form vào Constant (chạy trên server); giá trị ngoài miền hợp lệ thì báo và không ghi.
// Returns:
//  Boolean - True nếu đã ghi.
&AtServer
Function SaveAtServer()
	
	If DiscountThreshold < 0 Or DiscountThreshold > 100 Then
		UserMsg = New UserMessage;
		UserMsg.Text = "Ngưỡng chiết khấu phải nằm trong khoảng từ 0 đến 100 (%).";
		UserMsg.Message();
		Return False;
	EndIf;
	If WarningDays < 0 Then
		UserMsg = New UserMessage;
		UserMsg.Text = "Số ngày cảnh báo thay lõi không được âm.";
		UserMsg.Message();
		Return False;
	EndIf;
	Constants.DiscountApprovalThreshold.Set(DiscountThreshold);
	Constants.DueWarningDays.Set(WarningDays);
	Return True;
	
EndFunction

#EndRegion
