#Region EventHandlers

// Model máy phải có cấu hình lõi, chu kỳ > 0, mỗi lõi một dòng
Procedure FillCheckProcessing(Cancel, CheckedAttributes)
	
	If IsFolder Or ItemType <> Enums.ItemTypes.Equipment Then
		Return;
	EndIf;
	If FilterConfig.Count() = 0 Then
		PostingServer.ReportError("Model máy phải có ít nhất một lõi trong cấu hình lõi.", Cancel);
	EndIf;
	Seen = New Map;
	For Each Row In FilterConfig Do
		If Row.CycleMonths <= 0 Then
			PostingServer.ReportError(StrTemplate("Cấu hình lõi dòng %1: chu kỳ phải lớn hơn 0.", Row.LineNumber), Cancel);
		EndIf;
		// trùng lõi làm trùng khóa khi ghi FilterReplacements
		If Seen[Row.Filter] <> Undefined Then
			PostingServer.ReportError(StrTemplate("Cấu hình lõi dòng %1: lõi %2 bị lặp.", Row.LineNumber, Row.Filter), Cancel);
		EndIf;
		Seen.Insert(Row.Filter, True);
	EndDo;
	
EndProcedure

// Ghi từ code không tự kiểm tra điền: chạy lại FillCheckProcessing để chặn máy thiếu cấu hình lõi.
// Bỏ qua khi đánh dấu xóa, để mặt hàng cũ không hợp lệ vẫn xóa được.
Procedure BeforeWrite(Cancel)
	
	If DataExchange.Load Or IsFolder Or DeletionMark Then
		Return;
	EndIf;
	If Not CheckFilling() Then
		Cancel = True;
	EndIf;
	
EndProcedure

#EndRegion
