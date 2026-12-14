#Region Public

// Giá bán của mặt hàng tại ngày; 0 nếu chưa có giá
Function GetPrice(Item, PriceDate) Export
	
	Values = InformationRegisters.ItemPrices.GetLast(PriceDate, New Structure("Item", Item));
	Return Values.Price;
	
EndFunction

// Nhân viên gắn với người dùng đang đăng nhập (Employees.UserName); ref rỗng nếu không có
Function CurrentEmployee() Export
	
	If IsBlankString(UserName()) Then
		Return Catalogs.Employees.EmptyRef();
	EndIf;

	Return Catalogs.Employees.FindByAttribute("UserName", UserName());
	
EndFunction

#EndRegion
