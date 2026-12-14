#Region EventHandlers

// Người phụ trách mặc định là nhân viên đang đăng nhập; báo giá mới ở trạng thái Nháp
Procedure Filling(FillingData, FillingText, StandardProcessing)

	If Not ValueIsFilled(Responsible) Then
		Responsible = ServiceServer.CurrentEmployee();
	EndIf;
	If Not ValueIsFilled(Status) Then
		Status = Enums.QuotationStatuses.Draft;
	EndIf;

EndProcedure

// Số lượng > 0, chiết khấu từ 0 đến 100%
Procedure FillCheckProcessing(Cancel, CheckedAttributes)

	For Each Row In Lines Do
		If Row.Quantity <= 0 Then
			PostingServer.ReportError(StrTemplate("Dòng %1: số lượng phải lớn hơn 0.", Row.LineNumber), Cancel);
		EndIf;
		If Row.DiscountPercent < 0 Or Row.DiscountPercent > 100 Then
			PostingServer.ReportError(StrTemplate("Dòng %1: chiết khấu phải từ 0 đến %2.", Row.LineNumber, "100%"), Cancel);
		EndIf;
	EndDo;

EndProcedure

// Tính lại giá theo ngày báo giá; kiểm soát trạng thái duyệt.
// Write() từ code không tự chạy FillCheckProcessing nên chạy lại kiểm tra ở đây (trừ báo giá đã đánh dấu xóa).
Procedure BeforeWrite(Cancel, WriteMode, PostingMode)

	If DataExchange.Load Then
		Return;
	EndIf;
	If Not DeletionMark And Not CheckFilling() Then
		Cancel = True;
		Return;
	EndIf;

	PriceDate = ?(ValueIsFilled(Date), Date, CurrentSessionDate());
	Threshold = Constants.DiscountApprovalThreshold.Get();
	NeedsApproval = False;
	For Each Row In Lines Do
		Row.Price = ServiceServer.GetPrice(Row.Item, PriceDate); // giá tại ngày báo giá, không nhập tay
		Row.Amount = Round(Row.Quantity * Row.Price * (100 - Row.DiscountPercent) / 100, 0);
		If Row.DiscountPercent > Threshold Then
			NeedsApproval = True;
		EndIf;
	EndDo;
	Total = Lines.Total("Amount");

	// Ref.Status là giá trị đang lưu trong CSDL (trước lần ghi này)
	OldStatus = ?(IsNew(), Enums.QuotationStatuses.Draft, Ref.Status);
	IsApprover = IsInRole("ApproveQuotations") Or IsInRole("FullRights");
	NewStatus = Documents.Quotation.NextStatus(OldStatus, Status, NeedsApproval, IsApprover);
	If NewStatus = Undefined Then
		PostingServer.ReportError("Chỉ Giám đốc được duyệt hoặc từ chối báo giá.", Cancel);
		Return;
	EndIf;
	Status = NewStatus;

EndProcedure

#EndRegion
