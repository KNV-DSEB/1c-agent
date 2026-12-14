---
name: 1c-metadata-xml
description: Quy tắc làm việc với cấu hình 1C:Enterprise 8.3 dạng XML (DumpConfigToFiles/LoadConfigFromFiles, định dạng Hierarchical) trong src/cf. Dùng trước khi tạo, sửa, đổi tên hay xóa bất kỳ đối tượng metadata nào.
---

# Cấu hình 1C dạng XML

## Cấu trúc thư mục (Hierarchical)

```
src/cf/
  Configuration.xml                 # thuộc tính cấu hình + <ChildObjects> liệt kê MỌI đối tượng cấp 1
  Ext/ManagedApplicationModule.bsl  # module ứng dụng (OnStart...)
  Languages/Vietnamese.xml
  Subsystems/<Tên>.xml              # <Content> liệt kê đối tượng thuộc phân hệ
  Catalogs/<Tên>.xml                # định nghĩa: Properties, Attribute, TabularSection, Form, Template, Command
  Catalogs/<Tên>/Ext/ObjectModule.bsl
  Catalogs/<Tên>/Ext/ManagerModule.bsl
  Catalogs/<Tên>/Forms/<Form>.xml
  Catalogs/<Tên>/Forms/<Form>/Ext/Form.xml
  Catalogs/<Tên>/Forms/<Form>/Ext/Form/Module.bsl
  Documents/..., Enums/..., InformationRegisters/..., AccumulationRegisters/..., Reports/..., DataProcessors/...
  Reports/<Tên>/Templates/MainDataCompositionSchema.xml
  Reports/<Tên>/Templates/MainDataCompositionSchema/Ext/Template.xml   # schema SKD
  CommonModules/<Tên>.xml + CommonModules/<Tên>/Ext/Module.bsl
  Roles/<Tên>.xml + Roles/<Tên>/Ext/Rights.xml
```

Tên thư mục và tag chính xác phải lấy theo `reference/samples/cf` của đội (xuất từ chính phiên bản đã cài).
**Nếu skill này và mẫu khác nhau, mẫu đúng.**

## Quy tắc bất biến

1. **Mọi đối tượng cấp 1 phải có dòng trong `Configuration.xml` → `<ChildObjects>`**, ví dụ `<Catalog>Students</Catalog>`.
   Thiếu → LoadConfigFromFiles báo lỗi hoặc bỏ qua.
2. **UUID không bao giờ trùng.** Mỗi `uuid="..."`, `<xr:TypeId>`, `<xr:ValueId>` là duy nhất. Sinh bằng
   `python scripts/tools/new_uuid.py`. Không chép UUID từ đối tượng khác. Riêng `<xr:ClassId>` là hằng số của nền tảng: giữ nguyên.
3. **Tên kỹ thuật**: chữ Latin, số, `_`, bắt đầu bằng chữ; PascalCase tiếng Anh. Tên này xuất hiện trong: tên file/thư mục,
   `<Name>`, `GeneratedType name="CatalogObject.X"`, đường dẫn form `Catalog.X.Form.ItemForm`, tham chiếu kiểu
   `cfg:CatalogRef.X`, `Rights.xml`, `Subsystem Content`, code BSL. Đổi tên = đổi ở tất cả nơi đó (dùng `clone_object.py`
   hoặc tìm–thay có ranh giới từ).
4. **Synonym tiếng Việt** đặt trong `<Synonym><v8:item><v8:lang>vi</v8:lang><v8:content>Học viên</v8:content></v8:item></Synonym>`.
   Mã ngôn ngữ phải trùng ngôn ngữ đã khai báo trong `Languages/`.
5. File `.bsl` và `.xml`: UTF-8 có BOM, xuống dòng CRLF giống mẫu (công cụ clone giữ nguyên).
6. Kiểu dữ liệu: `xs:string` + `<v8:StringQualifiers><v8:Length>100</v8:Length>...`, `xs:decimal` +
   `<v8:NumberQualifiers><v8:Digits>15</v8:Digits><v8:FractionDigits>2</v8:FractionDigits>...`, `xs:dateTime` +
   `DateQualifiers`, `xs:boolean`, tham chiếu `cfg:CatalogRef.X` / `cfg:DocumentRef.X` / `cfg:EnumRef.X`. Chép khối kiểu
   từ một thuộc tính mẫu có cùng loại.
7. Tham chiếu tới đối tượng chưa tồn tại → lỗi nạp. Tạo đối tượng được tham chiếu trước.
8. Không sửa `reference/samples/`. Không để lại tham chiếu `Sample*` trong `src/cf` (check_solution báo).
9. Tabular section: `<LineNumberLength>` phải bằng **5** khi CompatibilityMode ≤ 8.3.26 (mẫu 8.3.27 ghi 9 → LoadConfigFromFiles báo lỗi).

## Công cụ

```bash
python scripts/tools/init_src.py --name EnglishCenter --synonym "Quản lý trung tâm Anh ngữ"   # khởi tạo src/cf từ mẫu
python scripts/tools/clone_object.py --type Catalog --sample SampleCatalog --name Students --synonym "Học viên" --subsystem Academic
python scripts/tools/clone_object.py --type Document --sample SampleDocument --name TuitionInvoice --synonym "Hóa đơn học phí"
python scripts/tools/clone_object.py --type InformationRegister --sample SampleInfoRegister --name TuitionPrices --synonym "Bảng giá học phí"
python scripts/tools/clone_object.py --type AccumulationRegister --sample SampleAccumRegister --name TuitionDebts --synonym "Công nợ học phí"
python scripts/tools/new_uuid.py 3
python scripts/tools/sync_full_rights.py                 # cấp đủ quyền cho FullRights trên mọi đối tượng
python scripts/tools/set_role_rights.py --role Accountant --object Document.TuitionInvoice --rights Read,View,Insert,Update,Posting,InteractivePosting
python scripts/tools/check_solution.py
```

Sau khi clone từ `SampleDocument`, các tham chiếu tới `SampleCatalog`, `SampleAccumRegister` trong đối tượng mới vẫn còn:
sửa chúng sang đối tượng thật (check_solution liệt kê từng chỗ).

## Thêm thuộc tính vào đối tượng

1. Mở `Catalogs/X.xml`, chép nguyên một khối `<Attribute uuid="...">...</Attribute>` có sẵn.
2. Thay `uuid`, `<Name>`, `<Synonym>`, khối `<Type>`. Giữ các thuộc tính khác như mẫu (Indexing, FillChecking...).
3. Nếu thuộc tính cần hiện trên form: thêm phần tử vào `Forms/ItemForm/Ext/Form.xml` (chép một `<InputField>` có sẵn,
   đổi `name`, `id` (số nguyên chưa dùng trong form đó), `<DataPath>Object.TênThuộcTính</DataPath>`).
   Form phức tạp → để người dùng dùng Form wizard trong Designer rồi `dump-config.ps1`.

## Register

- Information register: `<WriteMode>` Independent hoặc RecorderSubordinate; `<InformationRegisterPeriodicity>` Day/Month/...;
  dimension, resource như mẫu. Chứng từ ghi vào register phụ thuộc recorder phải khai báo register trong `<RegisterRecords>` của Document.
- Accumulation register: `<RegisterType>` Balance hoặc Turnovers. Document ghi sổ khai báo
  `<RegisterRecords><xr:Item xsi:type="xr:MDObjectRef">AccumulationRegister.X</xr:Item></RegisterRecords>` và `<Posting>Allow</Posting>`.

## Khi LoadConfigFromFiles lỗi

1. Đọc `dist/logs/load-config.log`: thường chỉ ra file và dòng.
2. `check_solution.py` (UUID trùng, thiếu khai báo, tham chiếu Sample).
3. So sánh với đối tượng mẫu cùng loại (`diff`).
4. Vẫn lỗi: dựng/sửa đối tượng đó trong Designer, `dump-config.ps1`, xem XML chuẩn mà nền tảng sinh ra, học lại.
