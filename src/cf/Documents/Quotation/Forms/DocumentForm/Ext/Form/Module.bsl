#Region FormEventHandlers

// Lệnh Duyệt/Từ chối chỉ hiện với người có quyền duyệt
&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	
	CanApprove = IsInRole("ApproveQuotations") Or IsInRole("FullRights");
	Items.FormApprove.Visible = CanApprove;
	Items.FormReject.Visible = CanApprove;
	
EndProcedure

#EndRegion

#Region FormTableItemsEventHandlersLines

// Đổi mặt hàng: tính lại dòng
&AtClient
Procedure LinesItemOnChange(Item)
	
	RecalculateRowAtServer(Items.Lines.CurrentRow);
	
EndProcedure

// Đổi số lượng: tính lại dòng
&AtClient
Procedure LinesQuantityOnChange(Item)
	
	RecalculateRowAtServer(Items.Lines.CurrentRow);
	
EndProcedure

// Đổi chiết khấu: tính lại dòng
&AtClient
Procedure LinesDiscountPercentOnChange(Item)
	
	RecalculateRowAtServer(Items.Lines.CurrentRow);
	
EndProcedure

#EndRegion

#Region FormCommandsEventHandlers

// Giám đốc duyệt báo giá
&AtClient
Procedure Approve(Command)
	
	Object.Status = PredefinedValue("Enum.QuotationStatuses.Approved");
	Write();
	
EndProcedure

// Giám đốc từ chối báo giá
&AtClient
Procedure Reject(Command)
	
	Object.Status = PredefinedValue("Enum.QuotationStatuses.Rejected");
	Write();
	
EndProcedure

#EndRegion

#Region Private

// Giá theo ngày báo giá và thành tiền của một dòng
&AtServer
Procedure RecalculateRowAtServer(RowID)
	
	Row = Object.Lines.FindByID(RowID);
	PriceDate = ?(ValueIsFilled(Object.Date), Object.Date, CurrentSessionDate());
	Row.Price = ServiceServer.GetPrice(Row.Item, PriceDate);
	Row.Amount = Round(Row.Quantity * Row.Price * (100 - Row.DiscountPercent) / 100, 0);
	Object.Total = Object.Lines.Total("Amount");
	
EndProcedure

#EndRegion
