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
	
	SaveAtServer();
	ShowMessageBox(, "Đã lưu tham số hệ thống.");
	
EndProcedure

#EndRegion

#Region Private

// Ghi giá trị trên form vào Constant (chạy trên server).
&AtServer
Procedure SaveAtServer()
	
	Constants.DiscountApprovalThreshold.Set(DiscountThreshold);
	Constants.DueWarningDays.Set(WarningDays);
	
EndProcedure

#EndRegion
