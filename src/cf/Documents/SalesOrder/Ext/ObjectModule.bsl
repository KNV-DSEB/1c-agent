#Region EventHandlers

// Tạo dựa trên báo giá; chặn báo giá bị từ chối hoặc chưa duyệt chiết khấu
Procedure Filling(FillingData, FillingText, StandardProcessing)

	If Not ValueIsFilled(Responsible) Then
		Responsible = ServiceServer.CurrentEmployee();
	EndIf;
	If TypeOf(FillingData) <> Type("DocumentRef.Quotation") Then
		Return;
	EndIf;
	If Not QuotationAllowed(FillingData) Then
		Raise "Báo giá bị từ chối hoặc có chiết khấu vượt ngưỡng chưa được Giám đốc duyệt.";
	EndIf;
	Quotation = FillingData;
	Customer = FillingData.Customer;
	PaymentTermDays = FillingData.Customer.PaymentTermDays;
	Lines.Load(FillingData.Lines.Unload());
	Total = FillingData.Total;

EndProcedure

// Dòng và tổng tiền luôn chép từ báo giá, không sửa riêng trên đơn.
// Write() từ code không tự chạy FillCheckProcessing nên chạy lại kiểm tra ở đây để chặn cả ghi từ code.
Procedure BeforeWrite(Cancel, WriteMode, PostingMode)

	If DataExchange.Load Then
		Return;
	EndIf;
	If ValueIsFilled(Quotation) Then
		Customer = Quotation.Customer;
		Lines.Load(Quotation.Lines.Unload());
		Total = Quotation.Total;
	EndIf;
	If Not DeletionMark And Not CheckFilling() Then
		Cancel = True;
	EndIf;

EndProcedure

// Không lách bằng cách lập đơn tay rồi chọn báo giá chưa duyệt
Procedure FillCheckProcessing(Cancel, CheckedAttributes)

	If ValueIsFilled(Quotation) And Not QuotationAllowed(Quotation) Then
		PostingServer.ReportError("Báo giá bị từ chối hoặc có chiết khấu vượt ngưỡng chưa được Giám đốc duyệt.", Cancel);
	EndIf;
	If ValueIsFilled(Quotation) And OtherOrderExists() Then
		PostingServer.ReportError("Báo giá này đã có đơn hàng.", Cancel);
	EndIf;

EndProcedure

#EndRegion

#Region Private

// Đã có đơn hàng khác (không đánh dấu xóa) cho cùng báo giá
Function OtherOrderExists()

	Query = New Query;
	Query.Text =
	"SELECT TOP 1
	|	Orders.Ref AS Ref
	|FROM
	|	Document.SalesOrder AS Orders
	|WHERE
	|	Orders.Quotation = &Quotation
	|	AND NOT Orders.DeletionMark
	|	AND Orders.Ref <> &Ref";
	Query.SetParameter("Quotation", Quotation);
	Query.SetParameter("Ref", Ref);
	Return Not Query.Execute().IsEmpty();

EndFunction

// Báo giá dùng được để lập đơn: không bị từ chối; có chiết khấu vượt ngưỡng thì phải đã duyệt
Function QuotationAllowed(QuotationRef)

	If QuotationRef.Status = Enums.QuotationStatuses.Rejected Then
		Return False;
	EndIf;
	If QuotationRef.Status = Enums.QuotationStatuses.Approved Then
		Return True;
	EndIf;
	Threshold = Constants.DiscountApprovalThreshold.Get();
	For Each Row In QuotationRef.Lines Do
		If Row.DiscountPercent > Threshold Then
			Return False;
		EndIf;
	EndDo;
	Return True;

EndFunction

#EndRegion
