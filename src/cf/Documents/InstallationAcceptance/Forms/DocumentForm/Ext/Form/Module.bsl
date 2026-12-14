#Region FormCommandsEventHandlers

// Tạo thẻ thiết bị cho các dòng máy đã có serial
&AtClient
Procedure CreateEquipmentCards(Command)
	
	CreateEquipmentCardsAtServer();
	
EndProcedure

#EndRegion

#Region Private

// Mỗi dòng máy có serial mà chưa có thẻ: tạo thẻ thuộc khách, gán vào dòng (logic ở module đối tượng)
&AtServer
Procedure CreateEquipmentCardsAtServer()
	
	DocumentObject = FormAttributeToValue("Object");
	DocumentObject.CreateEquipmentCards();
	ValueToFormAttribute(DocumentObject, "Object");
	Modified = True;
	
EndProcedure

#EndRegion
