#Region Public

// Trạng thái báo giá sau khi ghi, hoặc Undefined nếu chuyển trạng thái bị cấm.
//
// Parameters:
//  OldStatus - EnumRef.QuotationStatuses - trạng thái đang lưu (Nháp với báo giá mới).
//  RequestedStatus - EnumRef.QuotationStatuses - trạng thái người dùng đặt trên báo giá.
//  NeedsApproval - Boolean - có dòng chiết khấu vượt ngưỡng.
//  IsApprover - Boolean - người ghi có quyền duyệt.
//
// Returns:
//  EnumRef.QuotationStatuses, Undefined - trạng thái mới.
Function NextStatus(OldStatus, RequestedStatus, NeedsApproval, IsApprover) Export

	If Not IsApprover Then
		// Chỉ Giám đốc đổi sang Đã duyệt / Từ chối
		If RequestedStatus <> OldStatus
			And (RequestedStatus = Enums.QuotationStatuses.Approved
				Or RequestedStatus = Enums.QuotationStatuses.Rejected) Then
			Return Undefined;
		EndIf;
		// Nhân viên sửa báo giá thì kết quả duyệt cũ mất hiệu lực
		Return ?(NeedsApproval, Enums.QuotationStatuses.PendingApproval, Enums.QuotationStatuses.Draft);
	EndIf;

	If Not ValueIsFilled(RequestedStatus) Or (RequestedStatus = Enums.QuotationStatuses.Draft And NeedsApproval) Then
		Return ?(NeedsApproval, Enums.QuotationStatuses.PendingApproval, Enums.QuotationStatuses.Draft);
	EndIf;
	Return RequestedStatus;

EndFunction

#EndRegion
