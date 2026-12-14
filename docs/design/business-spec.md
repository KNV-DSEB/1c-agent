# Đặc tả doanh nghiệp và bài toán (→ PDF mục 4.1)

> Trạng thái: **ĐÃ CHỐT 2026-12-14**, bản sửa vòng 2 (bản của đội + phản biện kỹ thuật). Các file đi kèm:
> `processes.md` (quy trình), `metadata-plan.md` (đối tượng và code), `reports-plan.md`, `roles-matrix.md`,
> `seed-plan.md`, `test-scenarios.md`.
>
> Hướng tiếp cận: doanh nghiệp **có thật**, giải pháp **dựng sát thực tế**. Đội không có số liệu nội bộ của công ty.
> Quy trình, quy mô, khối lượng nghiệp vụ dưới đây là **giả định hợp lý của đội**. Dữ liệu mẫu trong `.dt` là
> **mô phỏng**, không phải số liệu của công ty. Tài liệu không ghi tên người đại diện, số điện thoại hay thông tin cá nhân.

## A1. Doanh nghiệp

### Thông tin công khai (chỉ dùng đúng những điểm này làm "sự thật")

| Mục | Nội dung |
|---|---|
| Tên | Công ty TNHH Công nghệ Xử lý Nước sạch Hải Phòng |
| Tên tiếng Anh | Hai Phong Clean Water Treatment Technology Limited Company |
| Mã số thuế | 0201110299 |
| Loại hình | Công ty TNHH một thành viên, hoạt động từ 01/09/2010, đang hoạt động |
| Trụ sở | Số 84 Đại lộ Tôn Đức Thắng, phường An Hải, TP Hải Phòng (nguồn cũ ghi xã An Đồng, huyện An Dương; thay đổi do sắp xếp đơn vị hành chính) |
| Ngành đăng ký | G46599 – Bán buôn máy móc, thiết bị và phụ tùng máy khác chưa được phân vào đâu |
| Quy mô lao động | Khoảng 20 người (theo trang danh bạ doanh nghiệp) |
| Khách tổ chức | Từng trúng gói thầu chỉ định cung cấp và lắp đặt đường ống nước vô trùng cho một bệnh viện tại Hải Phòng |
| Lưu ý | Không phải đơn vị cấp nước (không có trong danh sách tổ chức cung cấp nước sạch của TP Hải Phòng năm 2025) |

### Giả định của đội

**Lĩnh vực, sản phẩm/dịch vụ:** phân phối thiết bị lọc nước và vật tư kèm theo, với ba mảng doanh thu:

- **Bán thiết bị:** máy lọc nước RO gia đình, máy lọc bán công nghiệp, hệ thống lọc tổng đầu nguồn, vật tư đường ống, phụ kiện.
- **Lắp đặt:** lắp đặt, chạy thử, nghiệm thu, bàn giao tại địa điểm của khách.
- **Bảo trì – thay lõi định kỳ:** thay lõi lọc theo chu kỳ của từng lõi, vệ sinh, kiểm tra chỉ số TDS.

**Mô hình kinh doanh:**

- **B2C:** hộ gia đình tại Hải Phòng. Mua máy kèm lắp đặt, thanh toán khi bàn giao (tiền mặt cho kỹ thuật viên hoặc chuyển khoản).
- **B2B:** nhà hàng – khách sạn, trường học, bệnh viện – phòng khám, nhà máy – khu công nghiệp. Có khảo sát và báo giá
  theo dự án, ký hợp đồng, thanh toán chuyển khoản theo hạn trong hợp đồng (thường 30 ngày sau nghiệm thu).
  Một dự án có thể lắp nhiều máy cùng model; mỗi máy được theo dõi lõi riêng.
- **Điểm khác biệt:** doanh thu bảo trì định kỳ. Mỗi thiết bị đã lắp có nhiều lõi, mỗi lõi một chu kỳ thay riêng
  (ví dụ lõi PP 3 tháng, lõi than hoạt tính 6 tháng, lõi khoáng 12 tháng, màng RO 24 tháng). Công ty chủ động gọi
  khách khi lõi đến hạn.
- Giá bán niêm yết theo từng mặt hàng/dịch vụ, đổi theo đợt (giá nhập từ nhà cung cấp đổi, khuyến mãi). Giá đã gồm thuế GTGT.

**Quy mô (giả định, nhất quán với khoảng 20 lao động):**

| Chỉ tiêu | Giá trị giả định |
|---|---|
| Văn phòng – showroom | 1, tại trụ sở |
| Kho | 1 kho hàng tại trụ sở (không có kho chi nhánh) |
| Lao động | 20 người, 6 bộ phận (bảng A2) |
| Người dùng hệ thống | 18 tài khoản (mọi người trừ phụ kho kiêm lái xe). Trong `.dt` mẫu tạo 1 tài khoản cho mỗi vai trò công việc |
| Mã hàng đang kinh doanh | Khoảng 60 (15 model máy gia đình, 5 model bán công nghiệp/đầu nguồn, 25 loại lõi, 15 vật tư – phụ kiện) |
| Dịch vụ | Khoảng 8 (lắp đặt máy gia đình, lắp đặt hệ thống công nghiệp, thay lõi, vệ sinh màng RO, kiểm tra TDS…) |
| Khách đang có thiết bị | Khoảng 1.200 hộ gia đình và 60 tổ chức, khoảng 1.400 thiết bị đang theo dõi thay lõi |
| Nhà cung cấp | Khoảng 8 (nhà sản xuất, nhà nhập khẩu máy lọc và lõi lọc trong nước) |
| Khu vực phục vụ | 6 khu vực nội bộ trong TP Hải Phòng, dùng để chia tuyến cho kỹ thuật viên |

| Khối lượng nghiệp vụ / tháng (giả định) | Số lượng |
|---|---|
| Báo giá | Khoảng 60 |
| Đơn hàng (35 B2C, 5 B2B) | Khoảng 40 |
| Phiếu xuất kho bán hàng | Khoảng 40 |
| Biên bản lắp đặt – nghiệm thu | Khoảng 40 |
| Phiếu bảo trì – thay lõi | Khoảng 180 (7 kỹ thuật viên, mỗi người 1–2 việc/ngày tính cả lắp đặt) |
| Phiếu thu | Khoảng 200 |
| Phiếu nhập hàng | Khoảng 8 |
| Doanh thu | Khoảng 1 tỷ đồng (thiết bị ~0,7 tỷ: 35 máy gia đình × ~8 triệu + 5 dự án × ~80 triệu; lắp đặt ~0,15 tỷ; bảo trì – thay lõi ~0,15 tỷ: 180 phiếu × ~0,8 triệu) |

Nền tảng dùng cho bài thi là 1C:Enterprise bản học tập 8.3.27 (đề yêu cầu 8.3.22 trở lên). Dữ liệu mẫu chỉ mô phỏng
một phần nhỏ khối lượng trên (5–10 chứng từ mỗi loại, trải từ tháng 6 đến tháng 12/2026), đủ để báo cáo có xu hướng
và so sánh.

## A2. Cơ cấu tổ chức

| Bộ phận | Chức danh | Số người | Việc chính trên hệ thống |
|---|---|---|---|
| Ban giám đốc | Giám đốc | 1 | Ban hành bảng giá bán; duyệt báo giá có chiết khấu vượt ngưỡng; xem báo cáo quản trị (doanh thu theo mảng, công nợ quá hạn, khách lớn) |
| Phòng Kinh doanh | Trưởng phòng kinh doanh | 1 | Như nhân viên kinh doanh; theo dõi báo giá, đơn hàng của cả phòng |
| | Nhân viên kinh doanh dự án (B2B) | 2 | Khảo sát, lập báo giá, đơn hàng/hợp đồng cho khách tổ chức |
| | Nhân viên kinh doanh – CSKH (B2C) | 2 | Lập báo giá, đơn hàng cho hộ gia đình; gọi khách có lõi sắp đến hạn để hẹn lịch |
| Bộ phận Kỹ thuật | Trưởng kỹ thuật | 1 | Phân công kỹ thuật viên; lập phiếu bảo trì kế hoạch; kiểm tra và ghi sổ biên bản nghiệm thu, phiếu bảo trì |
| | Kỹ thuật viên lắp đặt – bảo trì | 7 | Lập biên bản lắp đặt – nghiệm thu, tạo thẻ thiết bị đã lắp; cập nhật lõi thực thay trên phiếu bảo trì (không ghi sổ) |
| Kho | Thủ kho | 1 | Quản lý mã hàng; lập phiếu nhập hàng, phiếu xuất kho; theo dõi tồn kho, nhu cầu lõi, lịch bảo trì để soạn lõi |
| | Phụ kho kiêm lái xe giao nhận | 2 | Không dùng hệ thống (bốc xếp, giao hàng theo phiếu in) |
| Kế toán | Kế toán công nợ | 1 | Lập phiếu thu; theo dõi công nợ, hạn thanh toán; đối chiếu phiếu nhập với hóa đơn nhà cung cấp |
| | Thủ quỹ | 1 | Nhận tiền mặt kỹ thuật viên nộp; lập phiếu thu tiền mặt |
| Hành chính – IT | Nhân viên hành chính kiêm quản trị hệ thống | 1 | Quản trị người dùng, phân quyền, danh mục dùng chung |
| **Tổng** | | **20** | |

### Vai trò trong hệ thống (10 vai trò)

| Vai trò (tên metadata) | Người dùng | Tóm tắt quyền |
|---|---|---|
| Kinh doanh (`Sales`) | Trưởng phòng KD, NV kinh doanh | Khách hàng, Báo giá, Đơn hàng; xem bảng giá, thiết bị đến hạn thay lõi, công nợ (không lập phiếu thu) |
| Kỹ thuật viên (`Technician`) | Kỹ thuật viên | Lập, sửa Biên bản nghiệm thu, Phiếu bảo trì, thẻ Thiết bị đã lắp; không ghi sổ; xem đơn hàng, phiếu xuất kho, tồn kho (báo cáo R2) |
| Trưởng kỹ thuật (`TechLead`) | Trưởng kỹ thuật | Như Kỹ thuật viên, thêm quyền ghi sổ và hủy ghi sổ Biên bản nghiệm thu, Phiếu bảo trì; lập phiếu bảo trì kế hoạch |
| Kho (`Warehouse`) | Thủ kho | Hàng hóa, Nhà cung cấp, Phiếu nhập hàng, Phiếu xuất kho; xem phiếu bảo trì và lịch bảo trì (R6) để soạn lõi |
| Kế toán (`Accountant`) | Kế toán công nợ, thủ quỹ | Phiếu thu; xem chứng từ phát sinh công nợ, phiếu nhập; báo cáo công nợ |
| Giám đốc (`Director`) | Giám đốc | Xem toàn bộ; sửa bảng giá, dịch vụ, tham số hệ thống; báo cáo quản trị |
| Duyệt báo giá (`ApproveQuotations`) | Giám đốc | Vai trò "cờ": không cấp quyền đối tượng, chỉ cho phép chuyển báo giá sang Đã duyệt/Từ chối (kiểm tra bằng `IsInRole`) |
| Toàn quyền (`FullRights`, tương ứng FullAccess) | Hành chính – IT | Toàn quyền trên mọi đối tượng, có quyền Administration |
| Quản trị hệ thống (`SystemAdministrator`) | Hành chính – IT | Quyền quản trị cấp hệ thống: Administration, DataAdministration, cập nhật cấu hình CSDL, chế độ độc quyền, người dùng đang hoạt động, nhật ký |
| Mở báo cáo/xử lý ngoài (`InteractiveOpenExtReportsAndDataProcessors`) | Hành chính – IT | Chỉ quyền mở tương tác báo cáo và xử lý ngoài (file .erf/.epf) |

Ba vai trò cuối theo yêu cầu webinar của BTC (đội đã xác nhận 2026-12-14). Vai trò mặc định của cấu hình
(Default roles): `FullRights`, `SystemAdministrator`.

**Nguyên tắc phân quyền:** mặc định mọi thứ bị cấm; không vai trò nào có quyền xóa trực tiếp (chỉ đánh dấu xóa);
không vai trò nào ghi trực tiếp vào register (chứng từ ghi sổ và hủy ghi sổ ở chế độ đặc quyền); mỗi vai trò có
quyền View với phân hệ của mình.

## A3. Vấn đề quản trị cần giải quyết

Đánh số để đối chiếu ở mục Kết quả (4.7) của PDF.

| Mã | Vấn đề hiện tại | Hậu quả | Giải pháp giải quyết bằng |
|---|---|---|---|
| VD1 | Lịch thay lõi của khoảng 1.400 thiết bị theo dõi bằng sổ tay và Excel; mỗi thiết bị nhiều lõi, mỗi lõi chu kỳ khác nhau | Bỏ sót khách đến hạn, mất doanh thu bảo trì định kỳ; nước sau lọc kém chất lượng; khách chuyển sang đơn vị khác | Thẻ Thiết bị đã lắp cho từng máy tại khách (dự án nhiều máy: mỗi máy một thẻ); Information register `FilterReplacements` lưu mốc thay lõi theo thiết bị × lõi, ghi tự động khi nghiệm thu và khi bảo trì; báo cáo R1 Thiết bị sắp đến hạn thay lõi theo khu vực; Phiếu bảo trì tạo dựa trên thiết bị, tự điền các lõi đến hạn |
| VD2 | Tồn kho ghi tay, không biết lõi nào sắp cần nhiều | Xuất hàng không còn trong kho; thiếu lõi khi khách đến hạn, kỹ thuật viên phải đi hai lần | Accumulation register `Stock`; chặn ghi sổ phiếu xuất kho, phiếu bảo trì khi vượt tồn và chặn hủy phiếu nhập làm tồn âm; báo cáo R2 Tồn kho và nhu cầu lõi 30 ngày tới |
| VD3 | Công nợ phân tán: B2B trả chậm theo hạn hợp đồng, B2C trả tiền mặt qua kỹ thuật viên | Không biết khách nào nợ, nợ từ chứng từ nào, quá hạn bao lâu; vốn bị chiếm dụng, thu trùng hoặc sót | Accumulation register `CustomerSettlements` theo khách × chứng từ phát sinh nợ; Phiếu thu tạo dựa trên biên bản nghiệm thu/phiếu bảo trì, không cho thu quá số còn nợ; không cho hủy chứng từ đã có phiếu thu; báo cáo R3 Công nợ khách hàng và R5 Công nợ theo tuổi nợ và xếp hạng khách |
| VD4 | Giá bán đổi theo đợt nhưng nhân viên tự báo giá theo bảng in cũ; chiết khấu không ai kiểm soát | Báo giá sai giá hiện hành, giảm giá quá mức, lỗ ở đơn lớn | Information register `ItemPrices` theo ngày hiệu lực, chỉ Giám đốc sửa; báo giá tự lấy giá tại ngày báo giá, nhân viên không sửa được giá; báo giá có dòng chiết khấu vượt ngưỡng (Constant, mặc định 10%) phải được Giám đốc duyệt mới tạo được đơn hàng; nhân viên sửa báo giá đã duyệt thì báo giá quay về chờ duyệt |
| VD5 | Giám đốc không thấy cơ cấu doanh thu theo mảng và theo nhóm khách | Không đánh giá được mảng bảo trì định kỳ có tăng hay không, không biết nên đầu tư vào nhóm khách nào | Accumulation register `Sales` (doanh số) ghi theo mảng doanh thu; báo cáo quản trị R4 Doanh thu theo mảng theo tháng và nhóm khách; R5 xếp hạng khách theo doanh thu |
| VD6 | Trưởng kỹ thuật phân lịch bảo trì bằng điện thoại, không có danh sách việc theo ngày | Trùng lịch, quên hoặc trễ hẹn với khách, không biết kỹ thuật viên nào đang quá tải; kho không biết soạn lõi cho ai | Phiếu bảo trì trạng thái Kế hoạch có ngày hẹn và kỹ thuật viên; báo cáo R6 Lịch bảo trì của kỹ thuật viên (tô đỏ việc trễ) cho Kỹ thuật và Kho |

## A4. Hệ thống báo cáo

Chi tiết truy vấn ở `reports-plan.md`.

| Mã | Báo cáo | Loại | Người dùng | Trả lời câu hỏi | Giải quyết |
|---|---|---|---|---|---|
| R1 | Thiết bị sắp đến hạn thay lõi | Tác nghiệp | Kinh doanh – CSKH, Kỹ thuật | Khách nào, máy nào, lõi nào quá hạn hoặc đến hạn trong số ngày cảnh báo (mặc định 14), ở khu vực nào? | VD1 |
| R2 | Tồn kho và nhu cầu lõi 30 ngày tới | Tác nghiệp | Kho, Kỹ thuật | Kho còn bao nhiêu, 30 ngày tới cần bao nhiêu lõi mỗi loại, thiếu bao nhiêu? | VD2 |
| R3 | Công nợ khách hàng theo chứng từ | Tác nghiệp | Kế toán, Kinh doanh (xem, lọc theo nhân viên phụ trách) | Khách nào còn nợ, nợ từ chứng từ nào, hạn khi nào, quá hạn bao nhiêu ngày? | VD3 |
| R6 | Lịch bảo trì của kỹ thuật viên | Tác nghiệp | Kỹ thuật, Kho | Ngày nào, kỹ thuật viên nào đi bảo trì khách nào, khu vực nào, việc nào đang trễ? | VD6 |
| R4 | Doanh thu theo mảng theo tháng (có biểu đồ) | Quản trị | Giám đốc | Doanh thu bán thiết bị, lắp đặt, bảo trì từng tháng thế nào, nhóm khách nào đóng góp nhiều? | VD5 |
| R5 | Công nợ theo tuổi nợ và xếp hạng khách | Quản trị | Giám đốc | Bao nhiêu tiền đang quá hạn theo từng nhóm tuổi nợ, khách nào mang lại doanh thu lớn nhất và đang nợ bao nhiêu? | VD3, VD5 |

## A5. Phạm vi

**Trong phạm vi:**

- Danh mục: hàng hóa và dịch vụ (một danh mục Items, phân loại máy lọc / lõi lọc / vật tư / dịch vụ; model máy có
  cấu hình lõi và chu kỳ thay), đơn vị tính, khách hàng, nhóm khách hàng, khu vực phục vụ, thiết bị đã lắp tại khách,
  nhà cung cấp, nhân viên, bộ phận.
- Bảng giá bán theo ngày hiệu lực.
- Bán hàng – lắp đặt: Báo giá → Đơn hàng → Phiếu xuất kho → Biên bản lắp đặt – nghiệm thu.
- Bảo trì – thay lõi định kỳ: theo dõi mốc thay lõi từng thiết bị, phiếu bảo trì kế hoạch → hoàn thành.
- Nhập hàng từ nhà cung cấp, tồn kho số lượng một kho, chặn xuất quá tồn.
- Công nợ khách hàng theo chứng từ, hạn thanh toán, phiếu thu tiền mặt/chuyển khoản.
- 6 báo cáo (4 tác nghiệp, 2 quản trị), 10 vai trò, mỗi vai trò có ít nhất 1 tài khoản không mật khẩu.
- Quy mô đối tượng: 6 Enum, 2 Constant, 9 Catalog, 7 Document, 5 register (2 Information, 3 Accumulation),
  6 báo cáo, 10 vai trò, 5 phân hệ.

**Ngoài phạm vi** (nói rõ để BTC không chấm thiếu):

- Kế toán tài chính: sổ cái, hệ thống tài khoản, thuế, hóa đơn điện tử GTGT (kế toán xuất hóa đơn trên phần mềm hóa
  đơn riêng). Giá trong hệ thống là giá đã gồm thuế.
- Giá vốn, lãi gộp. Phiếu nhập ghi đơn giá nhập để tham khảo, tồn kho chỉ theo dõi số lượng.
- Mua hàng: đề xuất và đơn đặt hàng nhà cung cấp (Giám đốc đặt qua điện thoại/email), công nợ và thanh toán cho nhà
  cung cấp.
- Nhiều kho, tồn kho trên xe kỹ thuật viên, quản lý serial/lô trong kho (serial chỉ ghi khi lắp đặt tại khách).
- Bán lẻ lõi tại quầy cho khách tự thay; trả hàng, đổi hàng; bảo hành sửa chữa sự cố.
- Hợp đồng bảo trì trọn gói thu phí cố định theo năm (bảo trì tính phí theo từng lần thực hiện).
- Một phiếu thu cho nhiều chứng từ công nợ: mỗi phiếu thu trả cho một chứng từ (khách chuyển một lần cho nhiều chứng
  từ thì kế toán lập nhiều phiếu thu).
- Hồ sơ đấu thầu, quản lý dự án thi công nhiều giai đoạn.
- Tạm ứng, đặt cọc trước khi lắp đặt cho dự án B2B (thu toàn bộ sau nghiệm thu theo hợp đồng).
- Quỹ tiền mặt, tài khoản ngân hàng (theo dõi trên phần mềm kế toán; giải pháp chỉ theo dõi công nợ khách hàng).
- Lương, chấm công, hoa hồng nhân viên.
- Nhắc khách qua SMS/Zalo/email, xếp lịch theo giờ, tối ưu tuyến đường; ứng dụng di động, web client (chỉ dùng thin
  client, managed forms).
- Giới hạn truy cập theo bản ghi (RLS), ví dụ mỗi nhân viên kinh doanh chỉ thấy khách mình phụ trách. Trong giải
  pháp, khách hàng có trường Nhân viên phụ trách và báo cáo công nợ lọc được theo trường này.

## A6. Ghi chú về dữ liệu mẫu

- Dùng tên khách hàng, nhà cung cấp, nhân viên hư cấu, không dùng tên tổ chức có thật (kể cả bệnh viện nêu trong thông
  tin công khai) để tránh hiểu nhầm là giao dịch thật. Model máy và lõi đặt tên chung (ví dụ "Máy lọc RO 9 lõi gia
  đình"), không dùng nhãn hiệu thật.
- Mốc thay lõi được rải để trong tuần BTC chấm (15–22/12/2026) báo cáo R1 có cả lõi đã quá hạn và lõi sắp đến hạn;
  lõi chưa đến hạn thì không hiện. Báo cáo lấy ngày hiện tại làm mặc định.
- Công nợ được rải để R5 có đủ 4 nhóm tuổi nợ (chưa đến hạn, 1–30, 31–60, trên 60 ngày).
- Khu vực phục vụ là phân vùng nội bộ (ví dụ "KV1 – Trung tâm"), không phụ thuộc tên quận/huyện cũ.
- Dữ liệu mẫu nạp bằng code (`DemoDataServer`) khi build, nên `.dt` luôn tái tạo được (chi tiết `seed-plan.md`).

## A7. Thay đổi so với các bản trước

**Vòng 1 (bản của đội, so với bản đầu trong repo):**

1. Tách vai trò Kỹ thuật thành `Technician` (lập, không ghi sổ) và `TechLead` (ghi sổ), cho khớp quy trình "KTV lập,
   Trưởng KT kiểm tra và ghi sổ". Thêm vai trò cờ `ApproveQuotations` cho việc duyệt chiết khấu.
2. Thêm Enum (loại mặt hàng, loại khách, trạng thái báo giá, trạng thái phiếu bảo trì, hình thức thanh toán, mảng
   doanh thu) và Constant (ngưỡng chiết khấu cần duyệt, số ngày cảnh báo).
3. Thêm Accumulation register `Sales` (kiểu doanh số) cho báo cáo R4, thay vì đọc doanh thu từ bảng chi tiết chứng từ.
   Bỏ câu "giữ trần 4 register" (đề không giới hạn).
4. Gộp Products + Services thành Catalog `Items` có thuộc tính `ItemType`. Bảng giá, báo giá, đơn hàng chỉ cần một
   kiểu dữ liệu.
5. `FilterReplacements` dùng periodicity "theo vị trí recorder" để nghiệm thu và bảo trì cùng ngày vẫn lấy đúng mốc cuối.
6. Cả Biên bản nghiệm thu và Phiếu bảo trì có thuộc tính `PaymentDueDate`, báo cáo công nợ đọc hạn thanh toán trực
   tiếp qua chứng từ công nợ.
7. Thẻ thiết bị đã lắp tạo bằng nút trên form biên bản, không tạo tự động khi ghi sổ.
8. "Kinh doanh xem công nợ khách mình phụ trách" đổi thành lọc báo cáo theo nhân viên phụ trách (RLS ghi rõ là ngoài
   phạm vi), để PDF chỉ nêu những gì chạy được trong `.dt`.
9. Thêm VD6 và báo cáo R6 Lịch việc kỹ thuật viên.

**Vòng 2 (phản biện kỹ thuật, 2026-12-14):**

1. Sửa chữ ký `Filling(FillingData, FillingText, StandardProcessing)` ở 5 chứng từ (bản trước thiếu `FillingText`).
2. Bịt lỗ hổng duyệt: nhân viên không có quyền duyệt sửa báo giá thì trạng thái luôn tính lại, báo giá đã duyệt
   bị sửa chiết khấu sẽ quay về Chờ duyệt.
3. Dự án nhiều máy: biên bản tách mỗi máy thành một dòng số lượng 1, mỗi dòng một thẻ thiết bị; tạo thẻ hàng loạt
   từ cột Số serial bằng nút trên form.
4. Phiếu bảo trì ghi sổ theo ngày thực hiện: khi chuyển Hoàn thành, ngày chứng từ đặt bằng ngày hẹn (Trưởng KT sửa
   nếu khác).
5. Chặn hủy ghi sổ làm sai số liệu: biên bản/phiếu bảo trì đã có phiếu thu; phiếu nhập làm tồn âm.
6. Bỏ chiều `Employee` của register `Sales` (bản trước ghi kỹ thuật viên cho cả doanh thu bán máy, sai bản chất,
   không báo cáo nào dùng).
7. Kho được xem R6 (QT4 bước 3); Kinh doanh thấy bảng giá trong phân hệ Kinh doanh (QT1 bước 6).
8. Bỏ Constant `CompanyName` (không đối tượng nào dùng); R1 đọc số ngày cảnh báo trực tiếp từ Constant `DueWarningDays`.
9. `Employees.UserName` được dùng thật: chứng từ mới tự điền người phụ trách là nhân viên đang đăng nhập.
10. Thêm 2 vai trò theo webinar (`SystemAdministrator`, `InteractiveOpenExtReportsAndDataProcessors`); `FullRights`
    là vai trò toàn quyền (FullAccess). Tổng 10 vai trò.
11. R5 gộp thành một truy vấn (khách × nhóm tuổi nợ × doanh thu), sắp giảm theo doanh thu.
12. Dữ liệu mẫu: nghiệm thu Chị Hoa 28/08 (tháng 8 có doanh thu), Anh Vinh 25/09 (R1 đủ 5 dòng), Phòng khám An Tâm
    thêm dịch vụ lắp đặt công nghiệp, hai khoản nợ để R5 đủ 4 nhóm tuổi nợ.
13. Cách dựng theo quy trình repo: XML trong `src/cf`, dữ liệu mẫu nạp bằng code, `build-all.ps1` dựng từ số 0
    (sửa tay trong Designer thì chạy `dump-config.ps1`).
14. Ghi sổ dùng `Add()` + `RecordType` như mẫu do nền tảng 8.3.27 xuất ra, thay cho `AddReceipt()/AddExpense()`
    chưa kiểm chứng; biến `Message` đổi thành `UserMsg` (tránh trùng tên phương thức `Message()`).

**Vòng 3 (qa-reviewer duyệt thiết kế, 2026-12-14):**

1. Phân hệ có đủ chứng từ gốc cho mỗi bước "tạo dựa trên" (Kho thấy đơn hàng, Kỹ thuật thấy phiếu xuất, Kế toán thấy
   biên bản/phiếu bảo trì/phiếu nhập); Kỹ thuật được xem R2.
2. Quyền ghi sổ gồm đủ các quyền Interactive* (nếu thiếu thì không có nút Ghi sổ).
3. Chế độ tương thích `Version8_3_22`; độ dài tên Catalog 50–150 ký tự; form tham số hệ thống cho Giám đốc.
4. Chặn ghi sổ lại chứng từ đã có phiếu thu; ghi sổ lại phiếu nhập không được làm tồn âm; phiếu bảo trì lấy giá theo
   bảng giá (không gõ tay); cấu hình lõi không được trùng lõi.
5. Công nợ so sánh hạn với đầu ngày báo cáo (khoản đến hạn hôm nay chưa tính quá hạn).
6. VD6/R6 thu hẹp thành lịch bảo trì (lắp đặt hẹn theo đơn hàng, ngoài báo cáo); R6 tô đỏ việc trễ.
7. Dữ liệu mẫu: gán giờ chứng từ; lõi CTO không nhập để R2 có dòng thiếu hàng; thêm lịch bảo trì 28/12.
