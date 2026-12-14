#Region FormHeaderItemsEventHandlers

// Chuyển Hoàn thành: ngày chứng từ = ngày hẹn (Trưởng KT sửa nếu làm ngày khác), để ghi sổ đúng ngày thực hiện
&AtClient
Procedure StatusOnChange(Item)

	If Object.Status = PredefinedValue("Enum.MaintenanceStatuses.Completed")
		And ValueIsFilled(Object.PlannedDate) Then
		Object.Date = Object.PlannedDate;
	EndIf;

EndProcedure

#EndRegion
