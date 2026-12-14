#Region Public

// Nhân viên gắn với người dùng đang đăng nhập (Employees.UserName); ref rỗng nếu không có
Function CurrentEmployee() Export
	
	Return Catalogs.Employees.FindByAttribute("UserName", UserName());
	
EndFunction

#EndRegion
