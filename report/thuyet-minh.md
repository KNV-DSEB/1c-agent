---
title: "THUYẾT MINH GIẢI PHÁP QUẢN TRỊ CÔNG TY TNHH CÔNG NGHỆ XỬ LÝ NƯỚC SẠCH HẢI PHÒNG TRÊN NỀN TẢNG 1C:ENTERPRISE"
subtitle: "Đội [Tên đội] — Cuộc thi xây dựng giải pháp quản trị trên nền tảng 1C:Enterprise"
date: "Tháng 12/2026"
toc-title: "Mục lục"
---

# Hướng dẫn kiểm tra nhanh cho Ban tổ chức {.unnumbered}

Các mục 1 đến 7 của thuyết minh tương ứng lần lượt với nội dung 4.1 đến 4.7 trong đề bài.

## Nền tảng và cách khôi phục {.unnumbered}

| Mục | Nội dung |
|------------|----------------------------------------|
| Nền tảng | Dựng và kiểm tra trên 1C:Enterprise 8.3.27; cấu hình đặt chế độ tương thích 8.3.22 (đề yêu cầu 8.3.22 trở lên) |
| Giao diện | Thin client, managed forms; tên hiển thị tiếng Việt |
| Tên cấu hình | Quản trị Công nghệ Xử lý Nước sạch Hải Phòng |
| Quy mô cấu hình | 9 danh mục (Catalog), 7 chứng từ (Document), 2 Information register, 3 Accumulation register, 6 Enum, 2 Constant, 6 báo cáo, 10 vai trò, 5 phân hệ |
| Dữ liệu mẫu | Mỗi danh mục 5–25 phần tử, mỗi loại chứng từ 5–9 chứng từ, trải từ tháng 6 đến tháng 12/2026 |

Cách khôi phục file `.dt`:

1. Trong cửa sổ khởi động 1C:Enterprise, bấm **Add** (Thêm) → tạo cơ sở dữ liệu mới không có cấu hình (infobase trống, chế độ file).
2. Mở cơ sở dữ liệu vừa tạo ở chế độ **Designer** (Configurator).
3. Chọn menu **Administration → Load infobase** (Tải cơ sở dữ liệu), chọn file `.dt` của đội, đồng ý thay thế dữ liệu.
4. Đóng Designer, mở cơ sở dữ liệu ở chế độ **1C:Enterprise** (thin client), chọn tài khoản trong danh sách, để trống mật khẩu.

## Tài khoản đăng nhập (không mật khẩu) {.unnumbered}

| Tài khoản | Người dùng (hư cấu) | Vai trò trong hệ thống | Thấy phân hệ |
|-------------|-----------------------------|--------------------------|---------------------|
| Admin | Quản trị hệ thống | Toàn quyền, Quản trị hệ thống, Mở báo cáo và xử lý ngoài | Tất cả |
| GiamDoc | Trần Minh Đức – Giám đốc | Giám đốc, Duyệt báo giá | Kinh doanh, Kỹ thuật, Kho, Kế toán, Quản trị |
| KinhDoanh | Nguyễn Thị Lan – NV kinh doanh – CSKH | Kinh doanh | Kinh doanh |
| TruongKyThuat | Vũ Đình Khôi – Trưởng kỹ thuật | Trưởng kỹ thuật | Kỹ thuật |
| KyThuatVien | Đỗ Văn Nam – Kỹ thuật viên | Kỹ thuật viên | Kỹ thuật |
| ThuKho | Bùi Thị Mai – Thủ kho | Kho | Kho |
| KeToan | Đặng Thu Trang – Kế toán công nợ | Kế toán | Kế toán |

![Hình 1. Danh sách tài khoản khi đăng nhập, không có mật khẩu](screenshots/01-dang-nhap-danh-sach-tai-khoan.png){width=60%}

## Kịch bản kiểm tra trong 5 phút {.unnumbered}

Dữ liệu mẫu được dàn trải để báo cáo có kết quả khi mở trong tuần 15–22/12/2026. Mọi báo cáo lấy ngày hiện tại làm
ngày báo cáo mặc định; có thể đổi ngày trong phần cài đặt báo cáo. Trừ báo giá tạo ở bước 2, các thao tác thử dưới đây
đều bị hệ thống chặn nên không làm thay đổi dữ liệu.

| Bước | Tài khoản | Thao tác | Kết quả cần thấy |
|------------|-------------|----------------------------------------|----------------------------------------|
| 1 | KinhDoanh | Kinh doanh → Báo cáo → **Thiết bị sắp đến hạn thay lõi** | 5 lõi quá hạn hoặc sắp đến hạn của 4 khách; lõi PP của Chị Trần Thị Hoa quá hạn, tô đỏ |
| 2 | KinhDoanh | Kinh doanh → Báo giá → tạo báo giá mới cho một khách, thêm dòng *Máy lọc RO 9 lõi gia đình*, chiết khấu 15%, bấm Ghi | Giá tự điền theo bảng giá, ô giá không sửa được; trạng thái tự chuyển **Chờ duyệt**; không có nút Duyệt |
| 3 | KinhDoanh | Trên báo giá vừa ghi: **Tạo dựa trên → Đơn hàng** | Bị chặn: "Báo giá bị từ chối hoặc có chiết khấu vượt ngưỡng chưa được Giám đốc duyệt." |
| 4 | GiamDoc | Mở lại báo giá đó | Có nút **Duyệt** và **Từ chối**; bấm Duyệt thì nhân viên kinh doanh tạo được đơn hàng |
| 5 | ThuKho | Kho → Báo cáo → **Tồn kho và nhu cầu lõi 30 ngày** | Lõi than nén CTO tồn 0, nhu cầu 1, tô đỏ (thiếu hàng) |
| 6 | ThuKho | Kho → Phiếu nhập hàng → phiếu ngày 05/06/2026 → **Hủy ghi sổ** | Bị chặn: "Không đủ tồn kho: …, thiếu …" (hàng của phiếu này đã xuất) |
| 7 | TruongKyThuat | Kỹ thuật → Báo cáo → **Lịch bảo trì của kỹ thuật viên**; mở phiếu bảo trì Kế hoạch của Chị Trần Thị Hoa, bấm **Ghi sổ** | Lịch có 3 việc (16/12, 18/12, 28/12); ghi sổ bị chặn: "Chỉ ghi sổ phiếu bảo trì ở trạng thái Hoàn thành." |
| 8 | KeToan | Kế toán → Báo cáo → **Công nợ khách hàng theo chứng từ**; Kế toán → Biên bản lắp đặt – nghiệm thu → biên bản của Nhà hàng Hải sản Biển Xanh → **Tạo dựa trên → Phiếu thu**, tăng số tiền lên 50.000.000, bấm Ghi sổ | Báo cáo có 4 khoản còn nợ của 3 khách; phiếu thu bị chặn: "Thu vượt số còn nợ của chứng từ …" |
| 9 | GiamDoc | Quản trị → **Doanh thu theo mảng theo tháng**, **Công nợ theo tuổi nợ và xếp hạng khách** | Doanh thu tháng 6–12 chia 3 mảng có biểu đồ; công nợ có đủ 4 nhóm tuổi nợ, khách sắp giảm theo doanh thu |

Sau bước 3, 4 có thể đánh dấu xóa báo giá vừa tạo.

# Doanh nghiệp và bài toán

## Doanh nghiệp được chọn

Đội chọn một doanh nghiệp có thật và dựng giải pháp sát với cách doanh nghiệp này có thể vận hành. Đội không có số liệu
nội bộ của công ty, vì vậy thuyết minh tách rõ hai phần: thông tin công khai (dùng làm sự thật) và giả định của đội
(quy trình, quy mô, khối lượng nghiệp vụ). Dữ liệu trong file `.dt` là dữ liệu mô phỏng, không phải số liệu của công ty.
Tên khách hàng, nhà cung cấp, nhân viên đều hư cấu; model máy và lõi lọc đặt tên chung, không dùng nhãn hiệu thật.

**Thông tin công khai**

| Mục | Nội dung |
|------------|----------------------------------------|
| Tên | Công ty TNHH Công nghệ Xử lý Nước sạch Hải Phòng |
| Tên tiếng Anh | Hai Phong Clean Water Treatment Technology Limited Company |
| Mã số thuế | 0201110299 |
| Loại hình | Công ty TNHH một thành viên, hoạt động từ 01/09/2010 |
| Trụ sở | Số 84 Đại lộ Tôn Đức Thắng, phường An Hải, TP Hải Phòng |
| Ngành đăng ký | G46599 – Bán buôn máy móc, thiết bị và phụ tùng máy khác chưa được phân vào đâu |
| Quy mô lao động | Khoảng 20 người (theo trang danh bạ doanh nghiệp) |
| Khách tổ chức | Từng trúng gói thầu chỉ định cung cấp và lắp đặt đường ống nước vô trùng cho một bệnh viện tại Hải Phòng |
| Lưu ý | Không phải đơn vị cấp nước |

## Mô hình kinh doanh (giả định của đội)

Công ty phân phối thiết bị lọc nước và vật tư kèm theo, có ba mảng doanh thu:

- **Bán thiết bị:** máy lọc nước RO gia đình, máy lọc bán công nghiệp, hệ thống lọc tổng đầu nguồn, vật tư đường ống,
  phụ kiện.
- **Lắp đặt:** lắp đặt, chạy thử, nghiệm thu, bàn giao tại địa điểm của khách.
- **Bảo trì – thay lõi định kỳ:** thay lõi lọc theo chu kỳ của từng lõi, vệ sinh màng, kiểm tra chỉ số TDS.

Hai nhóm khách:

- **Hộ gia đình (B2C):** mua máy kèm lắp đặt, thanh toán khi bàn giao (tiền mặt cho kỹ thuật viên hoặc chuyển khoản).
- **Tổ chức (B2B):** nhà hàng – khách sạn, trường học, bệnh viện – phòng khám, nhà máy – khu công nghiệp. Có khảo sát,
  báo giá theo dự án, ký hợp đồng, thanh toán chuyển khoản theo hạn trong hợp đồng (thường 30 ngày sau nghiệm thu).
  Một dự án có thể lắp nhiều máy cùng model; mỗi máy được theo dõi lõi riêng.

Điểm khác biệt của mô hình là doanh thu bảo trì định kỳ. Mỗi thiết bị đã lắp có nhiều lõi, mỗi lõi một chu kỳ thay
riêng (lõi PP 3 tháng, lõi than hoạt tính 6 tháng, lõi khoáng 12 tháng, màng RO 24 tháng). Công ty chủ động gọi khách
khi lõi đến hạn. Giá bán niêm yết theo từng mặt hàng, đổi theo đợt; giá đã gồm thuế GTGT.

## Quy mô (giả định, nhất quán với khoảng 20 lao động)

| Chỉ tiêu | Giá trị giả định |
|------------------|----------------------------------------|
| Văn phòng – showroom, kho | 1 văn phòng – showroom và 1 kho tại trụ sở |
| Lao động | 20 người, 6 bộ phận |
| Người dùng hệ thống | 18 tài khoản (mọi người trừ phụ kho kiêm lái xe); trong `.dt` mẫu có 1 tài khoản cho mỗi vai trò công việc |
| Mã hàng | Khoảng 60 (15 model máy gia đình, 5 model bán công nghiệp/đầu nguồn, 25 loại lõi, 15 vật tư – phụ kiện) và khoảng 8 dịch vụ |
| Khách đang có thiết bị | Khoảng 1.200 hộ gia đình và 60 tổ chức, khoảng 1.400 thiết bị đang theo dõi thay lõi |
| Nhà cung cấp | Khoảng 8 |
| Khu vực phục vụ | 6 khu vực nội bộ trong TP Hải Phòng, dùng để chia tuyến cho kỹ thuật viên |

| Khối lượng nghiệp vụ mỗi tháng (giả định) | Số lượng |
|---------------------------------------------|---------------------------------------|
| Báo giá | Khoảng 60 |
| Đơn hàng | Khoảng 40 (35 B2C, 5 B2B) |
| Phiếu xuất kho, biên bản lắp đặt – nghiệm thu | Khoảng 40 mỗi loại |
| Phiếu bảo trì – thay lõi | Khoảng 180 (7 kỹ thuật viên, mỗi người 1–2 việc/ngày tính cả lắp đặt) |
| Phiếu thu | Khoảng 200 |
| Phiếu nhập hàng | Khoảng 8 |
| Doanh thu | Khoảng 1 tỷ đồng: thiết bị ~0,7 tỷ (35 máy gia đình × ~8 triệu + 5 dự án × ~80 triệu); lắp đặt ~0,15 tỷ; bảo trì – thay lõi ~0,15 tỷ (180 phiếu × ~0,8 triệu) |

Các con số tự khớp nhau: 40 lắp đặt và 180 bảo trì mỗi tháng chia cho 7 kỹ thuật viên trong khoảng 26 ngày công là
khoảng 1,2 việc mỗi người mỗi ngày.

## Cơ cấu tổ chức

| Bộ phận | Chức danh | Số người | Việc chính trên hệ thống |
|------------|-----------------------|------------|----------------------------------------|
| Ban giám đốc | Giám đốc | 1 | Ban hành bảng giá bán; duyệt báo giá có chiết khấu vượt ngưỡng; xem báo cáo quản trị |
| Phòng Kinh doanh | Trưởng phòng kinh doanh | 1 | Như nhân viên kinh doanh; theo dõi báo giá, đơn hàng của cả phòng |
| | NV kinh doanh dự án (B2B) | 2 | Khảo sát, lập báo giá, đơn hàng cho khách tổ chức |
| | NV kinh doanh – CSKH (B2C) | 2 | Lập báo giá, đơn hàng cho hộ gia đình; gọi khách có lõi sắp đến hạn để hẹn lịch |
| Bộ phận Kỹ thuật | Trưởng kỹ thuật | 1 | Phân công kỹ thuật viên; lập phiếu bảo trì kế hoạch; kiểm tra và ghi sổ biên bản nghiệm thu, phiếu bảo trì |
| | Kỹ thuật viên lắp đặt – bảo trì | 7 | Lập biên bản lắp đặt – nghiệm thu, tạo thẻ thiết bị đã lắp; cập nhật lõi thực thay trên phiếu bảo trì (không ghi sổ) |
| Kho | Thủ kho | 1 | Quản lý mã hàng; lập phiếu nhập, phiếu xuất; theo dõi tồn kho, nhu cầu lõi, lịch bảo trì để soạn lõi |
| | Phụ kho kiêm lái xe | 2 | Không dùng hệ thống (bốc xếp, giao hàng theo phiếu in) |
| Kế toán | Kế toán công nợ | 1 | Lập phiếu thu; theo dõi công nợ, hạn thanh toán; đối chiếu phiếu nhập với hóa đơn nhà cung cấp |
| | Thủ quỹ | 1 | Nhận tiền mặt kỹ thuật viên nộp; lập phiếu thu tiền mặt |
| Hành chính – IT | NV hành chính kiêm quản trị hệ thống | 1 | Quản trị người dùng, phân quyền, danh mục dùng chung |
| **Tổng** | | **20** | |

## Vấn đề quản trị cần giải quyết

Các vấn đề được đánh mã VD1–VD6 để đối chiếu ở mục 7 (Kết quả).

| Mã | Vấn đề hiện tại | Hậu quả |
|------------|----------------------------------------|----------------------------------------|
| VD1 | Lịch thay lõi của khoảng 1.400 thiết bị theo dõi bằng sổ tay và Excel; mỗi thiết bị nhiều lõi, mỗi lõi một chu kỳ khác nhau | Bỏ sót khách đến hạn, mất doanh thu bảo trì định kỳ; nước sau lọc kém chất lượng; khách chuyển sang đơn vị khác |
| VD2 | Tồn kho ghi tay, không biết lõi nào sắp cần nhiều | Xuất hàng không còn trong kho; thiếu lõi khi khách đến hạn, kỹ thuật viên phải đi hai lần |
| VD3 | Công nợ phân tán: B2B trả chậm theo hạn hợp đồng, B2C trả tiền mặt qua kỹ thuật viên | Không biết khách nào nợ, nợ từ chứng từ nào, quá hạn bao lâu; vốn bị chiếm dụng, thu trùng hoặc sót |
| VD4 | Giá bán đổi theo đợt nhưng nhân viên báo giá theo bảng in cũ; chiết khấu không ai kiểm soát | Báo giá sai giá hiện hành, giảm giá quá mức, lỗ ở đơn lớn |
| VD5 | Giám đốc không thấy cơ cấu doanh thu theo mảng và theo nhóm khách | Không đánh giá được mảng bảo trì có tăng hay không, không biết nên đầu tư vào nhóm khách nào |
| VD6 | Trưởng kỹ thuật phân lịch bảo trì bằng điện thoại, không có danh sách việc theo ngày | Trùng lịch, quên hoặc trễ hẹn; không biết kỹ thuật viên nào quá tải; kho không biết soạn lõi cho ai |

**Quy mô của VD1.** Với khoảng 1.400 thiết bị, riêng lõi PP (chu kỳ 3 tháng) đã có khoảng 1.400 / 3 ≈ 466 lượt đến hạn
mỗi tháng nếu mọi khách thay đúng hạn. Trong khi đó công ty chỉ thực hiện khoảng 180 phiếu bảo trì mỗi tháng. Như vậy hơn
một nửa số lượt đến hạn đang bị bỏ sót, chưa kể các lõi chu kỳ 6, 12, 24 tháng. Đây là nguồn doanh thu định kỳ mà giải
pháp hướng tới thu hồi.

# Các đối tượng quản lý

Mỗi loại dữ liệu được tổ chức bằng loại đối tượng phù hợp với bản chất của nó: danh sách tồn tại lâu dài là danh mục
(Catalog); sự kiện có ngày, số, người lập là chứng từ (Document); giá trị thay đổi theo thời gian là Information
register; số lượng hoặc tiền tăng giảm là Accumulation register; danh sách cố định mà code rẽ nhánh theo từng giá trị là
Enum; một tham số chung cho cả hệ thống là Constant. Tên trong ngoặc là tên đối tượng trong cấu hình.

## Danh mục (Catalog)

| Đối tượng | Thuộc tính chính | Vì sao tổ chức như vậy |
|------------------------------|----------------------------------------|----------------------------------------|
| Hàng hóa, dịch vụ (`Items`) | Phân cấp theo nhóm; Loại mặt hàng (Máy lọc / Lõi lọc / Vật tư / Dịch vụ), Đơn vị tính; bảng con **Cấu hình lõi** (lõi, chu kỳ thay theo tháng) cho model máy | Một danh mục chung cho hàng và dịch vụ vì bảng giá, báo giá, đơn hàng đều chứa cả hai, dùng một kiểu dữ liệu là đủ. Danh mục không chứa tồn kho hay giá: tồn nằm ở register Tồn kho, giá nằm ở register Giá bán |
| Đơn vị tính (`Units`) | Tên | Danh sách dùng chung: cái, bộ, chiếc, mét, lõi, lần |
| Khách hàng (`Customers`) | Loại khách, Nhóm khách, Khu vực phục vụ, Địa chỉ, Điện thoại, Số ngày được nợ, Nhân viên phụ trách | Danh sách khách lâu dài. Số ngày được nợ dùng tính hạn thanh toán; Nhân viên phụ trách dùng lọc báo cáo công nợ |
| Nhóm khách hàng (`CustomerSegments`) | Tên | Doanh nghiệp tự đặt và có thể thêm nhóm, nên là danh mục, không phải Enum |
| Khu vực phục vụ (`ServiceAreas`) | Tên | Phân vùng nội bộ để chia tuyến, có thể đổi |
| Nhà cung cấp (`Suppliers`) | Mã số thuế, Địa chỉ, Điện thoại | Danh sách đối tác nhập hàng |
| Nhân viên (`Employees`) | Bộ phận, Chức danh, Tên người dùng | Tên người dùng gắn nhân viên với tài khoản, để chứng từ mới tự điền người phụ trách là người đang đăng nhập |
| Bộ phận (`Departments`) | Tên | Danh sách 6 bộ phận |
| Thiết bị đã lắp (`InstalledEquipment`) | Chủ sở hữu là Khách hàng; Model, Số serial, Địa chỉ lắp, Ngày nghiệm thu | Mỗi máy tại khách tồn tại nhiều năm và có lịch sử thay lõi riêng, nên là một phần tử danh mục. Là danh mục cấp dưới của Khách hàng vì mỗi máy thuộc đúng một khách. Dự án nhiều máy: mỗi máy một thẻ |

## Chứng từ (Document)

| Chứng từ | Nội dung chính | Ghi sổ vào | Vì sao tổ chức như vậy |
|---------------------------------|----------------------------------------|---------------------------|----------------------------------------|
| Báo giá (`Quotation`) | Khách, người phụ trách, trạng thái, hiệu lực; dòng: mặt hàng, số lượng, giá (chỉ đọc), % chiết khấu, thành tiền | Không ghi sổ | Văn bản gửi khách có số, ngày; giữ giá tại ngày lập; có luồng duyệt chiết khấu |
| Đơn hàng (`SalesOrder`) | Báo giá gốc, số hợp đồng, số ngày được nợ, ngày hẹn lắp; dòng chép lại từ báo giá | Không ghi sổ | Đơn hàng là cam kết của khách, chưa làm thay đổi tồn kho, công nợ hay doanh thu. Số liệu chỉ thay đổi khi hàng thực sự ra kho và khi nghiệm thu |
| Phiếu nhập hàng (`GoodsReceipt`) | Nhà cung cấp, số hóa đơn; dòng: mặt hàng, số lượng, đơn giá nhập | Tồn kho (+) | Sự kiện hàng về có hóa đơn nhà cung cấp |
| Phiếu xuất kho (`GoodsIssue`) | Đơn hàng, khách, kỹ thuật viên nhận hàng; dòng hàng (không có dịch vụ) | Tồn kho (−) | Sự kiện hàng ra kho, giao kỹ thuật viên ký nhận |
| Biên bản lắp đặt – nghiệm thu (`InstallationAcceptance`) | Phiếu xuất, khách, kỹ thuật viên, hạn thanh toán; dòng: hàng, dịch vụ, số serial, thẻ thiết bị | Công nợ (+), Doanh số, Mốc thay lõi | Sự kiện bàn giao có chữ ký khách: phát sinh nợ, doanh thu và mốc lõi đầu tiên của máy |
| Phiếu bảo trì – thay lõi (`MaintenanceOrder`) | Thiết bị, khách, kỹ thuật viên, ngày hẹn, trạng thái (Kế hoạch / Hoàn thành / Hủy), TDS trước và sau, hạn thanh toán; dòng lõi và dịch vụ | Tồn kho (−), Công nợ (+), Doanh số, Mốc thay lõi; chỉ khi Hoàn thành | Một chứng từ đi qua hai giai đoạn: Kế hoạch (lên lịch, chưa ảnh hưởng số liệu) và Hoàn thành (ghi sổ theo ngày thực hiện) |
| Phiếu thu (`CashReceipt`) | Khách, chứng từ công nợ, hình thức (tiền mặt / chuyển khoản), số tiền | Công nợ (−) | Sự kiện thu tiền, có số chứng từ để đối chiếu sao kê |

## Information register

| Register | Chiều / Tài nguyên | Chu kỳ, cách ghi | Vì sao |
|--------------------------|-------------------------|----------------------------------------|----------------------------------------|
| Giá bán (`ItemPrices`) | Mặt hàng / Giá | Theo ngày; độc lập, Giám đốc nhập | Giá là giá trị thay đổi theo thời gian, cần trả lời "giá tại ngày X", không cộng dồn. Đổi giá bằng bản ghi mới với ngày hiệu lực mới nên lịch sử giá được giữ |
| Mốc thay lõi (`FilterReplacements`) | Thiết bị, Lõi / Hạn thay kế tiếp | Theo vị trí chứng từ ghi sổ; phụ thuộc chứng từ (biên bản nghiệm thu, phiếu bảo trì) | Trạng thái "lần thay cuối, hạn kế tiếp" của từng lõi thay đổi theo thời gian và được đọc bằng lát cắt cuối, không cộng dồn |

Mốc thay lõi dùng chu kỳ **theo vị trí chứng từ** thay vì theo ngày: biên bản nghiệm thu và phiếu bảo trì có thể ghi sổ
cùng một ngày cho cùng một máy. Nếu chu kỳ theo ngày thì hai bản ghi trùng kỳ và lát cắt cuối không phân biệt được bản
ghi nào sau. Theo vị trí chứng từ, bản ghi của chứng từ ghi sau luôn là mốc mới nhất. Vì register phụ thuộc chứng từ,
hủy ghi sổ chứng từ thì mốc lõi tự trở về mốc trước đó.

## Accumulation register

| Register | Loại | Chiều / Tài nguyên | Chứng từ ghi sổ | Vì sao |
|---------------------------|------------|---------------------------------|---------------------------------------|----------------------------------------|
| Tồn kho (`Stock`) | Số dư | Mặt hàng / Số lượng | Phiếu nhập (+), Phiếu xuất (−), Phiếu bảo trì (−) | Số lượng tăng giảm, cần số dư tại thời điểm và kiểm soát không âm. Một kho nên không có chiều kho |
| Công nợ khách hàng (`CustomerSettlements`) | Số dư | Khách, Chứng từ công nợ / Số tiền | Biên bản nghiệm thu (+), Phiếu bảo trì (+), Phiếu thu (−) | Tiền nợ tăng giảm. Theo dõi đến từng chứng từ phát sinh nợ thay vì chỉ theo khách, để biết nợ từ đâu, hạn khi nào, tính được tuổi nợ và không cho thu quá số còn nợ của chứng từ |
| Doanh số (`Sales`) | Doanh thu (Turnovers) | Mảng doanh thu, Khách, Mặt hàng / Số lượng, Số tiền | Biên bản nghiệm thu, Phiếu bảo trì | Doanh thu chỉ cần tổng phát sinh trong kỳ, không có số dư; báo cáo quản trị đọc trực tiếp theo mảng, tháng, khách |

Ma trận ghi sổ:

| Chứng từ | Tồn kho | Công nợ | Doanh số | Mốc thay lõi |
|--------------------|------------|------------|-------------------|---------------------------|
| Phiếu nhập hàng | + số lượng | — | — | — |
| Phiếu xuất kho | − số lượng | — | — | — |
| Biên bản lắp đặt – nghiệm thu | — | + tổng tiền | Hàng → Bán thiết bị; dịch vụ → Lắp đặt | Mỗi máy × mỗi lõi trong cấu hình: hạn = ngày nghiệm thu + chu kỳ |
| Phiếu bảo trì (Hoàn thành) | − lõi, vật tư | + tổng tiền | Bảo trì – thay lõi | Mỗi lõi đã thay: hạn = ngày thực hiện + chu kỳ |
| Phiếu thu | — | − số tiền | — | — |

## Đối tượng khác

| Loại | Đối tượng | Vì sao |
|---------------|----------------------------------------|----------------------------------------|
| Enum | Loại mặt hàng; Loại khách; Trạng thái báo giá (Nháp, Chờ duyệt, Đã duyệt, Từ chối); Trạng thái phiếu bảo trì (Kế hoạch, Hoàn thành, Hủy); Hình thức thanh toán; Mảng doanh thu (Bán thiết bị, Lắp đặt, Bảo trì – thay lõi) | Danh sách cố định, người dùng không thêm giá trị; code xử lý khác nhau theo từng giá trị (dịch vụ không nhập xuất kho, chỉ ghi sổ phiếu bảo trì khi Hoàn thành…) |
| Constant | Ngưỡng chiết khấu cần duyệt (mặc định 10%); Số ngày cảnh báo thay lõi (mặc định 14) | Một tham số chính sách cho cả hệ thống, ít thay đổi. Không cần biết ngưỡng tại một ngày trong quá khứ, vì báo giá đã duyệt giữ nguyên trạng thái của nó; do đó không cần Information register có kỳ |
| Xử lý (DataProcessor) | Tham số hệ thống | Form để Giám đốc sửa hai Constant trên giao diện |
| Báo cáo (Report) | 6 báo cáo dùng hệ thống tổng hợp dữ liệu (Data Composition System) | Xem mục 5 |
| Vai trò (Role) | 10 vai trò | Xem mục 6 |
| Phân hệ (Subsystem) | Kinh doanh, Kỹ thuật, Kho, Kế toán, Quản trị | Mỗi bộ phận thấy đúng phần việc của mình |

# Các quy trình nghiệp vụ

Năm quy trình dưới đây là quy trình giả định sát thực tế của đội. Mỗi quy trình gồm bảng bước (ai làm, làm gì, trên
chứng từ nào, ghi sổ vào đâu, vai trò trong hệ thống), sơ đồ và các điều kiện kiểm soát mà hệ thống thực hiện. Ký hiệu
cột Ghi sổ: (+) tăng, (−) giảm; "—" là không ghi sổ.

## QT1: Thiết lập danh mục và bảng giá bán

| Bước | Ai | Làm gì | Chứng từ / đối tượng | Ghi sổ | Vai trò |
|------------|------------|----------------------------------------|------------------------|-----------------|------------|
| 1 | Thủ kho | Khi có model hoặc loại lõi mới: tạo mã hàng; với model máy, khai báo cấu hình lõi (lõi nào, chu kỳ bao nhiêu tháng) theo tài liệu nhà sản xuất | Hàng hóa, dịch vụ (bảng Cấu hình lõi) | — | Kho |
| 2 | Giám đốc | Tạo hoặc sửa dịch vụ (lắp đặt, thay lõi, vệ sinh…) | Hàng hóa, dịch vụ (loại Dịch vụ) | — | Giám đốc |
| 3 | Giám đốc | Ban hành giá mới khi nhà cung cấp đổi giá hoặc có khuyến mãi: thêm bản ghi giá với ngày hiệu lực mới, không sửa bản ghi cũ | Giá bán | Ghi bản ghi (ngày hiệu lực, mặt hàng, giá) | Giám đốc |
| 4 | Giám đốc | Chỉnh ngưỡng chiết khấu cần duyệt, số ngày cảnh báo thay lõi | Tham số hệ thống | — | Giám đốc |
| 5 | NV kinh doanh | Tạo khách hàng: cá nhân/tổ chức, nhóm khách, khu vực, địa chỉ, số ngày được nợ (B2C 0, B2B theo hợp đồng), nhân viên phụ trách | Khách hàng | — | Kinh doanh |
| 6 | NV kinh doanh | Tra giá hiện hành khi tư vấn khách (chỉ đọc) | Giá bán | — | Kinh doanh |

![Hình 2. Sơ đồ QT1 – Thiết lập danh mục và bảng giá bán](diagrams/so-do-1.png){width=100%}

**Điều kiện kiểm soát:**

- Giá phải lớn hơn 0. Chỉ Giám đốc (và quản trị viên) sửa được bảng giá và tham số hệ thống; các vai trò khác chỉ đọc.
- Đổi giá bằng bản ghi mới, nên báo giá cũ vẫn đúng giá tại ngày lập.
- Model máy phải có ít nhất một lõi trong cấu hình, chu kỳ lớn hơn 0 tháng, không trùng lõi.

## QT2: Nhập hàng từ nhà cung cấp

| Bước | Ai | Làm gì | Chứng từ / đối tượng | Ghi sổ | Vai trò |
|------------|------------|----------------------------------------|------------------------|------------|------------|
| 1 | Thủ kho | Đầu tuần xem tồn kho và số lõi sẽ đến hạn thay trong 30 ngày tới, lập danh sách đề xuất nhập | Báo cáo Tồn kho và nhu cầu lõi 30 ngày | — | Kho |
| 2 | Giám đốc | Duyệt đề xuất, đặt hàng với nhà cung cấp (ngoài hệ thống) | — | — | — |
| 3 | Thủ kho | Hàng về: kiểm đếm theo hóa đơn, lập và ghi sổ phiếu nhập (nhà cung cấp, số hóa đơn, mặt hàng, số lượng, đơn giá nhập) | Phiếu nhập hàng | Tồn kho (+) | Kho |
| 4 | Kế toán công nợ | Đối chiếu phiếu nhập với hóa đơn nhà cung cấp (chỉ xem) | Phiếu nhập hàng | — | Kế toán |

![Hình 3. Sơ đồ QT2 – Nhập hàng từ nhà cung cấp](diagrams/so-do-2.png){width=100%}

**Điều kiện kiểm soát:**

- Số lượng và đơn giá nhập lớn hơn 0; bắt buộc chọn nhà cung cấp.
- Dịch vụ không nhập kho được.
- Không hủy ghi sổ được phiếu nhập nếu sau khi bỏ phiếu đó tồn kho hiện tại của mặt hàng bị âm (hàng đã xuất).

## QT3: Bán hàng – lắp đặt (B2C và B2B)

| Bước | Ai | Làm gì | Chứng từ / đối tượng | Ghi sổ | Vai trò |
|------------|--------------|----------------------------------------|-------------------------------|---------------------|--------------|
| 1 | NV kinh doanh | Tiếp nhận nhu cầu (B2B: khảo sát nguồn nước). Lập báo giá: thiết bị, vật tư, dịch vụ lắp đặt; giá tự lấy theo bảng giá tại ngày báo giá; nhập % chiết khấu từng dòng | Báo giá | — | Kinh doanh |
| 2 | Hệ thống / Giám đốc | Có dòng chiết khấu vượt ngưỡng: báo giá tự chuyển Chờ duyệt; Giám đốc bấm Duyệt hoặc Từ chối. Nhân viên sửa báo giá đã duyệt thì báo giá quay về Chờ duyệt | Báo giá (trạng thái) | — | Giám đốc + Duyệt báo giá |
| 3 | NV kinh doanh | Khách đồng ý: tạo đơn hàng dựa trên báo giá. B2B ghi số hợp đồng, số ngày được nợ. Ghi ngày hẹn lắp | Đơn hàng (dựa trên Báo giá) | — | Kinh doanh |
| 4 | Thủ kho | Theo phân công của Trưởng kỹ thuật, tạo phiếu xuất dựa trên đơn hàng, soạn thiết bị và vật tư, giao kỹ thuật viên ký nhận | Phiếu xuất kho (dựa trên Đơn hàng) | Tồn kho (−) | Kho |
| 5 | Kỹ thuật viên | Lắp đặt tại khách, chạy thử, đo TDS; khách ký biên bản giấy | — | — | — |
| 6 | Kỹ thuật viên | Lập biên bản dựa trên phiếu xuất: dòng hàng và dịch vụ lấy từ đơn hàng, mỗi máy một dòng; nhập serial từng máy, bấm **Tạo thẻ thiết bị** | Biên bản lắp đặt – nghiệm thu (dựa trên Phiếu xuất kho); Thiết bị đã lắp | — (chưa ghi sổ) | Kỹ thuật viên |
| 7 | Trưởng kỹ thuật | Kiểm tra biên bản (serial, chữ ký khách) và ghi sổ. Hạn thanh toán = ngày nghiệm thu + số ngày được nợ trên đơn hàng | Biên bản lắp đặt – nghiệm thu | Công nợ (+); Doanh số (Bán thiết bị, Lắp đặt); Mốc thay lõi cho mỗi lõi của mỗi máy | Trưởng kỹ thuật |
| 8 | Kế toán công nợ | Xuất hóa đơn GTGT (ngoài hệ thống); khoản nợ hiện trên báo cáo công nợ, chuyển sang QT5 | Báo cáo Công nợ khách hàng theo chứng từ | — | Kế toán |

![Hình 4. Sơ đồ QT3 – Bán hàng – lắp đặt](diagrams/so-do-3.png){height=19cm}

**Điều kiện kiểm soát:**

- Giá trên báo giá do hệ thống tính lại mỗi lần ghi theo giá tại ngày báo giá; cột giá chỉ đọc. Chiết khấu mỗi dòng phải
  từ 0 đến 100%; số lượng lớn hơn 0.
- Báo giá có dòng chiết khấu vượt ngưỡng mà chưa ở trạng thái Đã duyệt, hoặc báo giá bị từ chối, thì không tạo được đơn
  hàng (kiểm tra cả khi tạo dựa trên và khi ghi đơn hàng). Chỉ người có vai trò Duyệt báo giá (hoặc quản trị viên)
  được chuyển trạng thái Đã duyệt / Từ chối. Nhân viên không có quyền duyệt ghi lại báo giá thì trạng thái được tính
  lại (Nháp hoặc Chờ duyệt). Dòng đơn hàng luôn được chép lại từ báo giá khi ghi.
- Mỗi báo giá chỉ có một đơn hàng.
- Phiếu xuất không ghi sổ được nếu số lượng xuất vượt tồn (báo mặt hàng và số thiếu). Kiểm tra cả tồn tại thời điểm
  phiếu và tồn hiện tại, nên phiếu lùi ngày cũng không làm tồn âm.
- Mỗi đơn hàng chỉ có một phiếu xuất đã ghi sổ; mỗi phiếu xuất chỉ có một biên bản nghiệm thu đã ghi sổ.
- Biên bản chỉ ghi sổ được khi phiếu xuất gốc đã ghi sổ. Phiếu xuất đã có biên bản nghiệm thu thì không hủy ghi sổ hay
  ghi sổ lại được (hủy biên bản trước).
- Khách hàng trên phiếu xuất và biên bản luôn lấy theo chứng từ gốc, không sửa tay.
- Biên bản: mỗi dòng máy có số lượng 1 và bắt buộc có thẻ thiết bị; ngày nghiệm thu không trước ngày phiếu xuất.
- Kỹ thuật viên lập và sửa được biên bản nhưng không ghi sổ được; chỉ Trưởng kỹ thuật ghi sổ.
- Không hủy ghi sổ được biên bản đã có phiếu thu đã ghi sổ (hủy phiếu thu trước).

## QT4: Bảo trì – thay lõi định kỳ

| Bước | Ai | Làm gì | Chứng từ / đối tượng | Ghi sổ | Vai trò |
|------------|---------------|----------------------------------------|-----------------------------|----------------------|------------|
| 1 | NV kinh doanh – CSKH | Đầu tuần mở báo cáo thiết bị có lõi quá hạn hoặc đến hạn trong số ngày cảnh báo, lọc theo khu vực; gọi khách hẹn ngày | Báo cáo Thiết bị sắp đến hạn thay lõi | — | Kinh doanh |
| 2 | Trưởng kỹ thuật | Lập phiếu bảo trì dựa trên thẻ thiết bị: hệ thống tự điền khách, các lõi đến hạn, giá theo bảng giá; ghi ngày hẹn, phân công kỹ thuật viên; trạng thái Kế hoạch | Phiếu bảo trì – thay lõi (dựa trên Thiết bị đã lắp) | — (chưa ghi sổ) | Trưởng kỹ thuật |
| 3 | Thủ kho | Xem lịch bảo trì, soạn lõi giao kỹ thuật viên | Báo cáo Lịch bảo trì của kỹ thuật viên | — | Kho |
| 4 | Kỹ thuật viên | Thay lõi, vệ sinh, đo TDS tại khách; khách ký; thu tiền mặt nếu là B2C. Về văn phòng cập nhật phiếu: lõi thực thay (xóa dòng khách không thay), công thay, TDS trước và sau | Phiếu bảo trì – thay lõi | — | Kỹ thuật viên |
| 5 | Trưởng kỹ thuật | Chuyển trạng thái Hoàn thành (ngày chứng từ tự đặt bằng ngày hẹn, sửa nếu làm ngày khác), ghi sổ | Phiếu bảo trì – thay lõi | Tồn kho (−) lõi, vật tư; Công nợ (+); Doanh số (Bảo trì); Mốc thay lõi cho mỗi lõi đã thay | Trưởng kỹ thuật |
| 6 | Kỹ thuật viên | Lõi đã soạn nhưng không dùng (khách hoãn) trả lại kho trong ngày; không cần chứng từ vì phiếu chỉ trừ tồn lõi thực thay | — | — | — |
| 7 | Kế toán / thủ quỹ | Thu tiền theo QT5 | — | — | Kế toán |

![Hình 5. Sơ đồ QT4 – Bảo trì – thay lõi định kỳ](diagrams/so-do-4.png){width=15cm}

**Điều kiện kiểm soát:**

- Chỉ ghi sổ khi trạng thái Hoàn thành. Phiếu Kế hoạch không ảnh hưởng tồn kho, công nợ, doanh thu, mốc thay lõi.
- Không ghi sổ được nếu lõi hoặc vật tư dùng vượt tồn kho (kiểm tra cả tồn tại ngày phiếu và tồn hiện tại).
- Lõi trên phiếu phải thuộc cấu hình lõi của model thiết bị, không lặp lõi; số lượng lớn hơn 0; ngày thực hiện không
  trước ngày nghiệm thu thiết bị.
- Giá lõi và công lấy theo bảng giá tại ngày thực hiện, không gõ tay. Khách hàng luôn là chủ của thiết bị.
- Kỹ thuật viên cập nhật được phiếu nhưng không ghi sổ được; chỉ Trưởng kỹ thuật ghi sổ.
- Không hủy ghi sổ được phiếu đã có phiếu thu đã ghi sổ.

Lõi giao kỹ thuật viên chỉ trừ kho khi phiếu bảo trì được ghi sổ. Đây là lựa chọn có chủ ý để không phải lập phiếu trả
lõi khi khách hoãn; đổi lại, tồn kho trong ngày có độ trễ đến khi Trưởng kỹ thuật ghi sổ phiếu.

## QT5: Thu tiền và theo dõi công nợ

| Bước | Ai | Làm gì | Chứng từ / đối tượng | Ghi sổ | Vai trò |
|------------|---------------|----------------------------------------|--------------------------------------|------------|--------------|
| 1 | Kế toán công nợ | Hằng ngày mở báo cáo công nợ: số còn nợ theo khách và theo chứng từ, hạn thanh toán, số ngày quá hạn | Báo cáo Công nợ khách hàng theo chứng từ | — | Kế toán |
| 2 | Kỹ thuật viên (B2C) | Cuối ngày nộp tiền mặt đã thu cho thủ quỹ, kèm biên bản/phiếu bảo trì có chữ ký | — | — | — |
| 3 | Kế toán / thủ quỹ | Lập phiếu thu dựa trên biên bản nghiệm thu hoặc phiếu bảo trì: tự điền khách, chứng từ công nợ, số còn nợ; chọn tiền mặt hoặc chuyển khoản; cho phép thu một phần | Phiếu thu (dựa trên Biên bản hoặc Phiếu bảo trì) | Công nợ (−) | Kế toán |
| 4 | Kế toán công nợ | Cuối tuần gửi danh sách khoản quá hạn cho Kinh doanh; Kinh doanh xem báo cáo công nợ, lọc theo nhân viên phụ trách để đôn đốc | Báo cáo Công nợ khách hàng theo chứng từ | — | Kế toán, Kinh doanh (xem) |
| 5 | Giám đốc | Cuối tháng xem công nợ theo tuổi nợ, xếp hạng khách, doanh thu theo mảng; quyết định chính sách bán chịu | Báo cáo Công nợ theo tuổi nợ và xếp hạng khách; Doanh thu theo mảng theo tháng | — | Giám đốc |

![Hình 6. Sơ đồ QT5 – Thu tiền và theo dõi công nợ](diagrams/so-do-5.png){width=100%}

**Điều kiện kiểm soát:**

- Số tiền thu lớn hơn 0 và không vượt số còn nợ của chứng từ được chọn. Kiểm tra cả số dư tại thời điểm phiếu thu và
  số dư hiện tại, nên phiếu thu lùi ngày cũng không thu vượt được.
- Khách trên phiếu thu luôn lấy theo chứng từ công nợ, không sửa tay.
- Chỉ Kế toán (và quản trị viên) lập, ghi sổ phiếu thu. Kinh doanh chỉ xem báo cáo công nợ.
- Hạn thanh toán lấy từ chứng từ phát sinh nợ; khoản quá hạn là khoản còn nợ có hạn thanh toán trước ngày báo cáo
  (khoản đến hạn đúng ngày báo cáo chưa tính là quá hạn).

# Các tính năng của giải pháp

Tính năng được trình bày theo bộ phận sử dụng. Mỗi tính năng có ảnh chụp từ cơ sở dữ liệu trong file `.dt`. Với các
kiểm soát, ảnh chụp thông báo hệ thống đưa ra khi thao tác bị chặn.

## Kinh doanh

**Danh mục khách hàng.** Nhân viên kinh doanh tạo khách với loại khách, nhóm khách, khu vực phục vụ, số ngày được nợ và
nhân viên phụ trách. Số ngày được nợ được chép sang đơn hàng để tính hạn thanh toán.

![Hình 7. Thẻ khách hàng tổ chức với số ngày được nợ và nhân viên phụ trách](screenshots/07-khach-hang.png){width=100%}

**Báo giá tự lấy giá theo bảng giá.** Khi chọn mặt hàng, hệ thống tự điền giá tại ngày báo giá; cột giá và thành tiền
chỉ đọc. Người phụ trách tự điền là nhân viên đang đăng nhập.

![Hình 8. Báo giá: giá tự điền theo bảng giá, ô giá không sửa được](screenshots/08-bao-gia-gia-tu-dong.png){width=100%}

**Luồng duyệt chiết khấu.** Báo giá có dòng chiết khấu vượt ngưỡng (mặc định 10%) tự chuyển trạng thái Chờ duyệt khi
ghi. Nhân viên kinh doanh không thấy nút Duyệt/Từ chối và không tạo được đơn hàng từ báo giá đó.

![Hình 9. Báo giá chiết khấu 15% tự chuyển Chờ duyệt, nhân viên kinh doanh không có nút Duyệt](screenshots/09-bao-gia-cho-duyet-kinh-doanh.png){width=100%}

![Hình 10. Tạo đơn hàng từ báo giá chưa duyệt bị chặn](screenshots/10-chan-don-hang-chua-duyet.png){width=100%}

Thông báo: "Báo giá bị từ chối hoặc có chiết khấu vượt ngưỡng chưa được Giám đốc duyệt."

Giám đốc mở cùng báo giá thì thấy hai nút **Duyệt** và **Từ chối**. Sau khi Giám đốc duyệt, nhân viên tạo được đơn hàng.

![Hình 11. Form báo giá khi Giám đốc đăng nhập: có nút Duyệt và Từ chối](screenshots/11-bao-gia-giam-doc-duyet.png){width=100%}

Nếu nhân viên sửa lại báo giá đã duyệt (ví dụ nâng chiết khấu) thì trạng thái quay về Chờ duyệt, kết quả duyệt cũ mất
hiệu lực. Nhân viên cũng không tự đặt được trạng thái Đã duyệt.

![Hình 12. Báo giá đã duyệt bị nhân viên sửa chiết khấu quay về Chờ duyệt](screenshots/12-bao-gia-sua-sau-duyet.png){width=100%}

Đoạn mã tiêu biểu của luồng duyệt: trước khi ghi báo giá, hệ thống tính lại giá, xác định báo giá có cần duyệt không và
tính trạng thái mới. Hàm `NextStatus` trong module quản lý của Báo giá trả về `Undefined` khi người không có quyền duyệt
cố chuyển sang Đã duyệt / Từ chối, và trả về Chờ duyệt (hoặc Nháp) mỗi khi nhân viên ghi lại báo giá.

```bsl
// Module đối tượng Báo giá, sự kiện BeforeWrite (trích)
Threshold = Constants.DiscountApprovalThreshold.Get();
NeedsApproval = False;
For Each Row In Lines Do
	Row.Price = ServiceServer.GetPrice(Row.Item, PriceDate); // giá tại ngày báo giá, không nhập tay
	Row.Amount = Round(Row.Quantity * Row.Price * (100 - Row.DiscountPercent) / 100, 0);
	If Row.DiscountPercent > Threshold Then
		NeedsApproval = True;
	EndIf;
EndDo;
// Ref.Status là giá trị đang lưu trong CSDL (trước lần ghi này)
OldStatus = ?(IsNew(), Enums.QuotationStatuses.Draft, Ref.Status);
IsApprover = IsInRole("ApproveQuotations") Or IsInRole("FullRights");
NewStatus = Documents.Quotation.NextStatus(OldStatus, Status, NeedsApproval, IsApprover);
If NewStatus = Undefined Then
	PostingServer.ReportError("Chỉ Giám đốc được duyệt hoặc từ chối báo giá.", Cancel);
	Return;
EndIf;
Status = NewStatus;
```

Nút Duyệt/Từ chối trên form chỉ hiện với người có vai trò Duyệt báo giá (`IsInRole("ApproveQuotations")` trong
`OnCreateAtServer`). Ẩn nút chỉ là tiện ích giao diện; kiểm soát thật nằm ở sự kiện ghi của đối tượng như trên, nên
không lách được bằng cách sửa trạng thái trực tiếp.

**Các kiểm soát khác trên báo giá và đơn hàng.** Mỗi báo giá chỉ có một đơn hàng; chiết khấu ngoài khoảng 0–100% bị chặn.

![Hình 13. Tạo đơn hàng thứ hai từ cùng một báo giá bị chặn](screenshots/13-chan-don-hang-thu-hai.png){width=100%}

Thông báo: "Báo giá này đã có đơn hàng."

![Hình 14. Chiết khấu ngoài khoảng 0–100% bị chặn](screenshots/14-chiet-khau-ngoai-khoang.png){width=100%}

Thông báo: "Dòng 1: chiết khấu phải từ 0 đến 100%."

**Báo giá cũ giữ giá tại ngày lập.** Khi Giám đốc ban hành giá mới, báo giá lập trước ngày hiệu lực vẫn giữ giá cũ khi
mở và ghi lại, vì giá luôn lấy theo ngày của báo giá.

![Hình 15. Báo giá ngày 15/06/2026 vẫn giữ giá cũ sau khi có giá mới](screenshots/15-bao-gia-giu-gia-cu.png){width=100%}

## Kho

**Mã hàng và cấu hình lõi.** Với model máy, Thủ kho khai báo các lõi và chu kỳ thay (tháng). Cấu hình này là căn cứ để
hệ thống tính hạn thay lõi khi nghiệm thu và khi bảo trì. Model máy không có lõi, chu kỳ bằng 0 hoặc trùng lõi thì không
ghi được.

![Hình 16. Model Máy lọc RO 9 lõi gia đình với cấu hình 5 lõi và chu kỳ thay](screenshots/16-mat-hang-cau-hinh-loi.png){width=100%}

**Phiếu nhập hàng.** Ghi sổ làm tăng tồn kho. Dòng dịch vụ hoặc số lượng, đơn giá bằng 0 bị chặn.

![Hình 17. Phiếu nhập có dòng dịch vụ bị chặn](screenshots/17-phieu-nhap-chan-dich-vu.png){width=100%}

Thông báo: "Dòng 1: dịch vụ không nhập kho."

**Phiếu xuất kho tạo dựa trên đơn hàng.** Thủ kho chọn đơn hàng trong phân hệ Kho, chọn Tạo dựa trên → Phiếu xuất kho;
dòng hàng tự điền (bỏ dịch vụ), khách lấy theo đơn hàng.

![Hình 18. Phiếu xuất kho tạo dựa trên đơn hàng](screenshots/18-phieu-xuat-tao-dua-tren.png){width=100%}

**Chặn xuất vượt tồn.** Ghi sổ phiếu xuất vượt tồn bị chặn, thông báo nêu mặt hàng và số thiếu.

![Hình 19. Phiếu xuất vượt tồn bị chặn](screenshots/19-chan-xuat-vuot-ton.png){width=100%}

Thông báo: "Không đủ tồn kho: Máy lọc RO 9 lõi gia đình, thiếu …"

Đoạn mã tiêu biểu: khi ghi sổ phiếu xuất, hệ thống khóa số dư của các mặt hàng, ghi bút toán giảm tồn, rồi đọc lại số dư
sau khi ghi. Nếu có mặt hàng âm thì báo lỗi và hủy giao dịch. Cách kiểm tra sau khi ghi kết hợp khóa dữ liệu bảo đảm hai
người ghi sổ đồng thời không cùng lấy một số tồn.

```bsl
// Module đối tượng Phiếu xuất kho, sự kiện Posting (trích)
ItemsArray = Goods.UnloadColumn("Item");
PostingServer.LockStock(ItemsArray); // DataLock Exclusive trên register Tồn kho theo mặt hàng

RegisterRecords.Stock.Write = True;
For Each Row In Goods Do
	Record = RegisterRecords.Stock.Add();
	Record.RecordType = AccumulationRecordType.Expense;
	Record.Period = Date;
	Record.Item = Row.Item;
	Record.Quantity = Row.Quantity;
EndDo;
RegisterRecords.Write();

// số dư tại thời điểm của chứng từ (tính cả chính nó)
PostingServer.CheckStock(New Boundary(PointInTime(), BoundaryType.Including), ItemsArray, Cancel);
// phiếu lùi ngày: tồn tại mốc còn đủ nhưng các phiếu xuất sau đó làm tồn hiện tại âm
If Not Cancel Then
	PostingServer.CheckStock(Undefined, ItemsArray, Cancel);
EndIf;
```

Thủ tục `CheckStock` truy vấn `AccumulationRegister.Stock.Balance` tại mốc truyền vào, lấy các mặt hàng có số dư âm
và báo "Không đủ tồn kho: <mặt hàng>, thiếu <số lượng>." kèm `Cancel = True`.

**Một đơn hàng một phiếu xuất; không hủy phiếu nhập làm tồn âm.**

![Hình 20. Ghi sổ phiếu xuất thứ hai cho cùng đơn hàng bị chặn](screenshots/20-chan-phieu-xuat-thu-hai.png){width=100%}

Thông báo: "Đơn hàng này đã có phiếu xuất kho được ghi sổ."

![Hình 21. Hủy ghi sổ phiếu nhập ngày 05/06/2026 (hàng đã xuất) bị chặn](screenshots/21-chan-huy-phieu-nhap.png){width=100%}

Thông báo: "Không đủ tồn kho: <mặt hàng>, thiếu <số lượng>." cho từng mặt hàng sẽ bị âm.

## Kỹ thuật

**Biên bản lắp đặt – nghiệm thu và thẻ thiết bị.** Kỹ thuật viên tạo biên bản dựa trên phiếu xuất (trong phân hệ Kỹ
thuật). Dòng hàng và dịch vụ lấy từ đơn hàng với giá, chiết khấu đã chốt; đơn có nhiều máy cùng model được tách mỗi máy
một dòng số lượng 1. Kỹ thuật viên nhập serial từng máy và bấm **Tạo thẻ thiết bị**: hệ thống tạo thẻ Thiết bị đã lắp
cho mọi dòng máy chưa có thẻ.

![Hình 22. Biên bản lắp đặt – nghiệm thu với cột serial và nút Tạo thẻ thiết bị](screenshots/22-bien-ban-tao-the-thiet-bi.png){width=100%}

**Kỹ thuật viên lập, Trưởng kỹ thuật ghi sổ.** Tài khoản Kỹ thuật viên ghi được biên bản và phiếu bảo trì ở dạng chưa
ghi sổ, không có nút Ghi sổ.

![Hình 23. Biên bản khi Kỹ thuật viên đăng nhập: không có nút Ghi sổ](screenshots/23-ktv-khong-ghi-so.png){width=100%}

![Hình 24. Ghi sổ biên bản có dòng máy chưa có thẻ thiết bị bị chặn](screenshots/24-chan-bien-ban-thieu-the.png){width=100%}

Thông báo: "Dòng 1: chưa có thẻ thiết bị đã lắp (serial)."

**Thẻ thiết bị đã lắp.** Mỗi thẻ thuộc một khách hàng, có model, serial, địa chỉ lắp, ngày nghiệm thu. Từ danh sách
thiết bị, Trưởng kỹ thuật lập phiếu bảo trì.

![Hình 25. Danh sách Thiết bị đã lắp theo khách hàng](screenshots/25-thiet-bi-da-lap.png){width=100%}

**Phiếu bảo trì tự điền lõi đến hạn.** Tạo dựa trên thẻ thiết bị, hệ thống đọc mốc thay lõi gần nhất của máy và tự
điền các lõi quá hạn hoặc đến hạn trong số ngày cảnh báo, kèm giá theo bảng giá. Phiếu mới ở trạng thái Kế hoạch.

![Hình 26. Phiếu bảo trì tạo dựa trên thẻ thiết bị, lõi đến hạn tự điền](screenshots/26-phieu-bao-tri-tu-dien.png){width=100%}

![Hình 27. Ghi sổ phiếu bảo trì đang ở trạng thái Kế hoạch bị chặn](screenshots/27-chan-ghi-so-ke-hoach.png){width=100%}

Thông báo: "Chỉ ghi sổ phiếu bảo trì ở trạng thái Hoàn thành."

![Hình 28. Phiếu bảo trì có lõi không thuộc cấu hình của model bị chặn](screenshots/28-chan-loi-sai-model.png){width=100%}

Thông báo: "Dòng N: lõi không thuộc cấu hình của model …"

**Hoàn thành và ghi sổ theo ngày thực hiện.** Khi Trưởng kỹ thuật chuyển phiếu sang Hoàn thành, ngày chứng từ tự đặt
bằng ngày hẹn (sửa được nếu làm ngày khác). Ghi sổ trừ tồn lõi, ghi nợ, ghi doanh thu mảng Bảo trì và ghi mốc mới cho
từng lõi đã thay; báo cáo thiết bị đến hạn cập nhật ngay.

![Hình 29. Phiếu bảo trì Hoàn thành được Trưởng kỹ thuật ghi sổ](screenshots/29-phieu-bao-tri-hoan-thanh.png){width=100%}

**Không hủy chứng từ làm sai số liệu.** Biên bản hoặc phiếu bảo trì đã có phiếu thu không hủy ghi sổ được; phiếu xuất
đã có biên bản nghiệm thu không hủy ghi sổ được.

![Hình 30. Hủy ghi sổ biên bản đã có phiếu thu bị chặn](screenshots/30-chan-huy-bien-ban-da-thu.png){width=100%}

Thông báo: "Biên bản đã có phiếu thu. Hủy ghi sổ phiếu thu trước."

![Hình 31. Hủy ghi sổ phiếu xuất đã có biên bản nghiệm thu bị chặn](screenshots/31-chan-huy-phieu-xuat-da-nghiem-thu.png){width=100%}

Thông báo: "Phiếu xuất kho đã có biên bản nghiệm thu. Hủy ghi sổ biên bản trước."

## Kế toán

**Phiếu thu tạo dựa trên chứng từ công nợ.** Trong phân hệ Kế toán, kế toán chọn biên bản nghiệm thu hoặc phiếu bảo trì
và tạo phiếu thu dựa trên đó. Khách và chứng từ công nợ tự điền, số tiền mặc định bằng số còn nợ; có thể thu một phần.

![Hình 32. Phiếu thu tạo dựa trên biên bản nghiệm thu, số tiền bằng số còn nợ](screenshots/32-phieu-thu-tao-dua-tren.png){width=100%}

**Chặn thu vượt.** Phiếu thu lớn hơn số còn nợ bị chặn khi ghi sổ, kể cả khi lùi ngày phiếu thu về thời điểm trước một
phiếu thu khác.

![Hình 33. Phiếu thu lớn hơn số còn nợ bị chặn](screenshots/33-chan-thu-vuot.png){width=100%}

![Hình 34. Phiếu thu lùi ngày cho khoản đã thu đủ bị chặn](screenshots/34-chan-thu-lui-ngay.png){width=100%}

Thông báo: "Thu vượt số còn nợ của chứng từ <chứng từ> là <số tiền>."

## Giám đốc

**Bảng giá bán theo ngày hiệu lực.** Giám đốc thêm bản ghi giá mới với ngày hiệu lực; dữ liệu mẫu có hai đợt giá
(01/06/2026 và 01/11/2026) cho 20 mặt hàng. Các vai trò khác chỉ xem.

![Hình 35. Bảng giá bán với hai đợt giá](screenshots/35-bang-gia.png){width=100%}

**Tham số hệ thống.** Form chỉnh ngưỡng chiết khấu cần duyệt (0–100%) và số ngày cảnh báo thay lõi (không âm).

![Hình 36. Form Tham số hệ thống](screenshots/36-tham-so-he-thong.png){width=70%}

**Kiểm thử tự động.** Ngoài các thao tác thử bằng tay ở trên, 86 kiểm tra tự động chạy mỗi lần dựng lại cơ sở dữ liệu
(số bản ghi, giá theo ngày, luồng duyệt, chặn vượt tồn, chặn thu vượt, chặn hủy ghi sổ, quyền của từng vai trò, kết quả
từng báo cáo tại các ngày trong tuần chấm). Lần dựng cuối cùng cả 86 kiểm tra đều đạt.

# Hệ thống báo cáo

Sáu báo cáo đều dựng bằng hệ thống tổng hợp dữ liệu (Data Composition System) và đọc từ register, không tự dựng bảng
bằng code. Tham số **Ngày báo cáo** mặc định là đầu ngày hiện tại, người dùng đổi được trong cài đặt báo cáo. Mỗi báo
cáo nằm trong phân hệ của bộ phận sử dụng.

## Báo cáo tác nghiệp (cho nhân sự)

| Báo cáo | Dành cho | Trả lời câu hỏi | Nguồn dữ liệu | Tham số, hiển thị |
|----------------------------|----------------------------|----------------------------------------|----------------------------------------|----------------------------------------|
| Thiết bị sắp đến hạn thay lõi | Kinh doanh – CSKH, Kỹ thuật | Khách nào, máy nào, lõi nào quá hạn hoặc đến hạn trong số ngày cảnh báo (mặc định 14), ở khu vực nào? | Lát cắt cuối của Mốc thay lõi; Constant Số ngày cảnh báo | Ngày báo cáo; lọc khu vực. Nhóm Khu vực → Khách; lõi quá hạn tô đỏ |
| Tồn kho và nhu cầu lõi 30 ngày | Kho, Kỹ thuật | Kho còn bao nhiêu, 30 ngày tới cần bao nhiêu lõi mỗi loại, thiếu bao nhiêu? | Số dư Tồn kho; lát cắt cuối Mốc thay lõi | Ngày báo cáo. Dòng thiếu hàng tô đỏ |
| Công nợ khách hàng theo chứng từ | Kế toán; Kinh doanh (xem, lọc theo nhân viên phụ trách) | Khách nào còn nợ, nợ từ chứng từ nào, hạn khi nào, quá hạn bao nhiêu ngày? | Số dư Công nợ khách hàng; hạn thanh toán trên chứng từ nợ | Ngày báo cáo; lọc nhân viên phụ trách, khách. Nhóm Khách → Chứng từ; khoản quá hạn tô đỏ |
| Lịch bảo trì của kỹ thuật viên | Kỹ thuật, Kho | Ngày nào, kỹ thuật viên nào đi bảo trì khách nào, khu vực nào, việc nào đang trễ? | Phiếu bảo trì trạng thái Kế hoạch | Lọc kỹ thuật viên. Nhóm Ngày → Kỹ thuật viên; việc đã qua ngày hẹn mà chưa hoàn thành tô đỏ |

![Hình 37. Báo cáo Thiết bị sắp đến hạn thay lõi](screenshots/37-r1-thiet-bi-den-han.png){width=100%}

![Hình 38. Báo cáo Tồn kho và nhu cầu lõi 30 ngày (lõi CTO thiếu hàng)](screenshots/38-r2-ton-kho-nhu-cau-loi.png){width=100%}

![Hình 39. Báo cáo Công nợ khách hàng theo chứng từ](screenshots/39-r3-cong-no-theo-chung-tu.png){width=100%}

![Hình 40. Báo cáo Lịch bảo trì của kỹ thuật viên](screenshots/40-r6-lich-bao-tri.png){width=100%}

## Báo cáo quản trị (cho lãnh đạo)

| Báo cáo | Dành cho | Trả lời câu hỏi | Nguồn dữ liệu | Tham số, hiển thị |
|-----------------------------|------------|----------------------------------------|---------------------------------------|----------------------------------------|
| Doanh thu theo mảng theo tháng | Giám đốc | Doanh thu bán thiết bị, lắp đặt, bảo trì từng tháng thế nào; nhóm khách nào đóng góp nhiều? | Doanh thu (Turnovers) register Doanh số theo tháng | Từ ngày (mặc định 01/01 năm nay), đến ngày (mặc định hôm nay). Bảng Tháng × Mảng và biểu đồ cột chồng |
| Công nợ theo tuổi nợ và xếp hạng khách | Giám đốc | Bao nhiêu tiền đang quá hạn theo từng nhóm tuổi nợ (chưa đến hạn, 1–30, 31–60, trên 60 ngày); khách nào mang lại doanh thu lớn nhất và đang nợ bao nhiêu? | Số dư Công nợ khách hàng; doanh thu register Doanh số | Ngày báo cáo, kỳ doanh thu. Mỗi khách một dòng, sắp giảm theo doanh thu |

![Hình 41. Báo cáo Doanh thu theo mảng theo tháng, có biểu đồ](screenshots/41-r4-doanh-thu-theo-mang.png){width=100%}

![Hình 42. Báo cáo Công nợ theo tuổi nợ và xếp hạng khách](screenshots/42-r5-tuoi-no-xep-hang-khach.png){width=100%}

# Phân quyền

## Vai trò

Hệ thống có 10 vai trò: 6 vai trò công việc theo chức danh, 1 vai trò "cờ" cho việc duyệt và 3 vai trò quản trị.

| Vai trò | Người dùng | Tóm tắt quyền |
|----------------|------------------|----------------------------------------|
| Kinh doanh | Trưởng phòng, NV kinh doanh | Khách hàng, Báo giá, Đơn hàng; xem bảng giá, thiết bị, biên bản, phiếu bảo trì, công nợ (không lập phiếu thu) |
| Kỹ thuật viên | Kỹ thuật viên | Lập, sửa Biên bản nghiệm thu, Phiếu bảo trì, Thiết bị đã lắp; không ghi sổ; xem đơn hàng, phiếu xuất, tồn kho |
| Trưởng kỹ thuật | Trưởng kỹ thuật | Như Kỹ thuật viên, thêm ghi sổ và hủy ghi sổ Biên bản nghiệm thu, Phiếu bảo trì |
| Kho | Thủ kho | Hàng hóa, Đơn vị tính, Nhà cung cấp, Phiếu nhập, Phiếu xuất (lập và ghi sổ); xem đơn hàng, phiếu bảo trì, lịch bảo trì |
| Kế toán | Kế toán công nợ, thủ quỹ | Phiếu thu (lập và ghi sổ); xem biên bản, phiếu bảo trì, phiếu nhập, công nợ |
| Giám đốc | Giám đốc | Xem toàn bộ; sửa bảng giá, dịch vụ, khách hàng, tham số hệ thống; báo cáo quản trị |
| Duyệt báo giá | Giám đốc | Không cấp quyền trên đối tượng; chỉ cho phép chuyển báo giá sang Đã duyệt / Từ chối và hiện nút Duyệt, Từ chối |
| Toàn quyền | Hành chính – IT | Quản trị viên theo mục 5.4 của đề: toàn quyền trên mọi đối tượng, có quyền Administration |
| Quản trị hệ thống | Hành chính – IT | Quyền quản trị cấp hệ thống (người dùng, cập nhật cấu hình, chế độ độc quyền, nhật ký), không có quyền dữ liệu nghiệp vụ |
| Mở báo cáo và xử lý ngoài | Hành chính – IT | Chỉ quyền mở báo cáo và xử lý ngoài (file .erf, .epf) |

## Ma trận quyền của vai trò công việc

Ký hiệu: **X** = xem; **L** = lập, sửa, đánh dấu xóa; **G** = ghi sổ và hủy ghi sổ; — = không có quyền (không thấy).

| Đối tượng | Kinh doanh | Kỹ thuật viên | Trưởng KT | Kho | Kế toán | Giám đốc |
|------------------------|---------------|-----------------|-------------|-------------|------------|------------|
| Khách hàng, nhóm khách, khu vực | L | X | X | X | X | L |
| Hàng hóa, dịch vụ, đơn vị tính, nhà cung cấp | X | X | X | L | X | L |
| Nhân viên, bộ phận | X | X | X | X | X | X |
| Thiết bị đã lắp | X | L | L | X | X | X |
| Bảng giá bán | X | X | X | X | X | L |
| Báo giá | L | X | X | — | — | X, duyệt |
| Đơn hàng | L | X | X | X | — | X, sửa |
| Phiếu nhập hàng | — | — | — | L G | X | X |
| Phiếu xuất kho | — | X | X | L G | — | X |
| Biên bản lắp đặt – nghiệm thu | X | L | L G | — | X | X |
| Phiếu bảo trì – thay lõi | X | L | L G | X | X | X |
| Phiếu thu | — | — | — | — | L G | X |
| Tham số hệ thống | — | — | — | — | — | Sửa |
| Báo cáo | Đến hạn thay lõi; Công nợ theo chứng từ | Đến hạn thay lõi; Tồn kho và nhu cầu lõi; Lịch bảo trì | Như Kỹ thuật viên | Tồn kho và nhu cầu lõi; Lịch bảo trì | Công nợ theo chứng từ | Cả 6 báo cáo |
| Phân hệ | Kinh doanh | Kỹ thuật | Kỹ thuật | Kho | Kế toán | Cả 5 phân hệ |

## Nguyên tắc phân quyền

- **Mặc định cấm:** vai trò chỉ có quyền được cấp rõ; đối tượng không thuộc phần việc thì không hiện trên giao diện.
- **Không xóa trực tiếp:** không vai trò công việc nào có quyền xóa tương tác; người dùng chỉ đánh dấu xóa, dữ liệu
  được giữ để đối chiếu.
- **Ghi sổ ở chế độ đặc quyền:** năm chứng từ ghi sổ được đặt ghi sổ và hủy ghi sổ ở chế độ đặc quyền, nên không vai trò
  nào cần quyền ghi trực tiếp vào register. Tồn kho, công nợ, doanh thu, mốc thay lõi chỉ thay đổi qua chứng từ.
- **Tách người lập và người ghi sổ:** Kỹ thuật viên lập biên bản và phiếu bảo trì; chỉ Trưởng kỹ thuật ghi sổ sau khi
  kiểm tra serial, chữ ký khách, lõi thực thay.
- **Vai trò duyệt tách riêng:** quyền duyệt báo giá là vai trò Duyệt báo giá, gán cho Giám đốc. Code kiểm tra vai trò
  này khi ghi báo giá, nên có thể giao quyền duyệt cho người khác mà không phải cấp thêm quyền đối tượng.
- **Thấy đủ chứng từ gốc:** mỗi bước "tạo dựa trên" trong quy trình có chứng từ gốc nằm trong phân hệ của người lập
  (Kho thấy đơn hàng, Kỹ thuật thấy phiếu xuất và thiết bị, Kế toán thấy biên bản và phiếu bảo trì).
- Việc giới hạn theo bản ghi (ví dụ nhân viên chỉ thấy khách mình phụ trách) không làm; thay vào đó báo cáo công nợ lọc
  được theo nhân viên phụ trách (xem mục Phạm vi và giới hạn).

## Tài khoản người dùng

Mỗi vai trò có ít nhất một tài khoản; 7 tài khoản phủ đủ 10 vai trò. Không tài khoản nào có mật khẩu; tất cả hiện trong
danh sách chọn khi đăng nhập. Tài khoản gắn với nhân viên nên chứng từ mới tự điền người phụ trách.

| Tài khoản | Họ tên hiển thị | Vai trò | Nhân viên gắn |
|-------------|-------------------------|------------------------|-----------------|
| Admin | Quản trị hệ thống | Toàn quyền, Quản trị hệ thống, Mở báo cáo và xử lý ngoài | — |
| GiamDoc | Trần Minh Đức (Giám đốc) | Giám đốc, Duyệt báo giá | Trần Minh Đức |
| KinhDoanh | Nguyễn Thị Lan (Kinh doanh) | Kinh doanh | Nguyễn Thị Lan |
| TruongKyThuat | Vũ Đình Khôi (Trưởng kỹ thuật) | Trưởng kỹ thuật | Vũ Đình Khôi |
| KyThuatVien | Đỗ Văn Nam (Kỹ thuật viên) | Kỹ thuật viên | Đỗ Văn Nam |
| ThuKho | Bùi Thị Mai (Thủ kho) | Kho | Bùi Thị Mai |
| KeToan | Đặng Thu Trang (Kế toán) | Kế toán | Đặng Thu Trang |

![Hình 43. Danh sách người dùng (đăng nhập Admin): 7 tài khoản, không mật khẩu](screenshots/43-admin-danh-sach-nguoi-dung.png){width=100%}

## Giao diện theo vai trò

![Hình 44. Giao diện của tài khoản KinhDoanh: chỉ phân hệ Kinh doanh](screenshots/44-phan-he-kinh-doanh.png){width=100%}

![Hình 45. Giao diện của tài khoản KyThuatVien: phân hệ Kỹ thuật](screenshots/45-phan-he-ky-thuat.png){width=100%}

![Hình 46. Giao diện của tài khoản ThuKho: phân hệ Kho](screenshots/46-phan-he-kho.png){width=100%}

![Hình 47. Giao diện của tài khoản KeToan: phân hệ Kế toán](screenshots/47-phan-he-ke-toan.png){width=100%}

![Hình 48. Giao diện của tài khoản GiamDoc: 5 phân hệ, gồm Quản trị](screenshots/48-phan-he-giam-doc.png){width=100%}

# Kết quả

## Đối chiếu vấn đề và giải pháp

Bảng dưới đối chiếu từng vấn đề ở mục 1 với tính năng, đối tượng giải quyết và báo cáo chứng minh. Số liệu trong cột
cuối là kết quả trên dữ liệu mẫu khi mở báo cáo trong tuần 15–22/12/2026.

| Vấn đề | Giải pháp trong hệ thống | Bằng chứng trên dữ liệu mẫu |
|----------------|----------------------------------|--------------------------------------------------|
| VD1. Bỏ sót lịch thay lõi | Thẻ Thiết bị đã lắp cho từng máy; register Mốc thay lõi theo thiết bị × lõi, ghi tự động khi nghiệm thu và khi bảo trì; phiếu bảo trì tạo dựa trên thẻ, tự điền lõi đến hạn (Hình 22, 25, 26, 29) | Báo cáo Thiết bị sắp đến hạn thay lõi (Hình 37) ra 5 dòng: Chị Trần Thị Hoa – lõi PP quá hạn từ 28/11 (khách hẹn thay lõi sau, phiếu bảo trì 12/12 chỉ kiểm tra TDS); Anh Nguyễn Văn Hải – lõi GAC và CTO đến hạn 20/12; Phòng khám An Tâm – lõi PP đến hạn 20/12; Anh Lê Quang Vinh – lõi PP đến hạn 25/12. Lõi PP của Anh Hải vừa thay 10/12 (hạn mới 10/03/2027) không hiện |
| VD2. Thiếu hàng, xuất quá tồn | Register Tồn kho; chặn ghi sổ phiếu xuất và phiếu bảo trì vượt tồn, kể cả lùi ngày; chặn hủy phiếu nhập làm tồn âm (Hình 19, 21) | Báo cáo Tồn kho và nhu cầu lõi 30 ngày (Hình 38): lõi PP tồn 107, nhu cầu 3–4; lõi than nén CTO tồn 0, nhu cầu 1 (máy của Anh Hải đến hạn 20/12), tô đỏ thiếu 1 – nhà cung cấp đang hết hàng, thủ kho thấy trước để đặt hàng |
| VD3. Công nợ phân tán | Register Công nợ theo khách × chứng từ; phiếu thu tạo dựa trên chứng từ nợ, chặn thu vượt (kể cả lùi ngày); chặn hủy chứng từ đã có phiếu thu (Hình 32–34, 30) | Báo cáo Công nợ theo chứng từ (Hình 39): 4 khoản còn nợ của 3 khách – Trường Tiểu học Hoa Sen (biên bản 15/07 còn 16.100.000 sau khi thu 50%; phiếu bảo trì 15/10: 220.000), Nhà hàng Biển Xanh (biên bản 25/11: 32.000.000, hạn 10/12), Phòng khám An Tâm (phiếu bảo trì 05/12: 50.000). Báo cáo Công nợ theo tuổi nợ (Hình 42) có đủ 4 nhóm: trên 60 ngày (Hoa Sen, biên bản), 31–60 (Hoa Sen, bảo trì), 1–30 (Biển Xanh), chưa đến hạn (An Tâm) |
| VD4. Sai giá, chiết khấu không kiểm soát | Register Giá bán theo ngày hiệu lực, chỉ Giám đốc sửa; báo giá tự lấy giá, ô giá chỉ đọc; chiết khấu vượt ngưỡng (Constant, 10%) phải được duyệt mới tạo được đơn hàng; sửa sau duyệt thì quay về Chờ duyệt (Hình 8–15) | 8 báo giá mẫu: báo giá Phòng khám An Tâm chiết khấu 12% được Giám đốc duyệt rồi mới có đơn hàng; báo giá Nhà máy Minh Phát chiết khấu 20% bị từ chối, không có đơn hàng; báo giá Chị Phạm Thu Hằng còn Nháp. Giá lõi PP 120.000 từ 01/06 và 130.000 từ 01/11: phiếu bảo trì thay lõi PP ngày 20/09 và 15/10 tính 120.000, ngày 10/12 tính 130.000 |
| VD5. Không thấy cơ cấu doanh thu | Register Doanh số theo mảng, khách, mặt hàng; báo cáo quản trị theo tháng và nhóm khách; xếp hạng khách theo doanh thu (Hình 41, 42) | Báo cáo Doanh thu theo mảng (Hình 41): tháng 6–12 đều có doanh thu; bán thiết bị và lắp đặt ở tháng 6, 7, 8, 9, 11; mảng bảo trì có từ tháng 9 đến 12 (tháng 10 chỉ có doanh thu bảo trì). Xếp hạng khách: Phòng khám An Tâm, Trường Hoa Sen, Nhà hàng Biển Xanh dẫn đầu – nhóm tổ chức đóng góp phần lớn doanh thu dù ít khách |
| VD6. Phân lịch bằng điện thoại | Phiếu bảo trì trạng thái Kế hoạch có ngày hẹn và kỹ thuật viên; báo cáo lịch cho Kỹ thuật và Kho, tô đỏ việc trễ (Hình 26, 40) | Báo cáo Lịch bảo trì (Hình 40): 3 việc – 16/12 Chị Trần Thị Hoa (KTV Đỗ Văn Nam), 18/12 Phòng khám An Tâm (KTV Hoàng Văn Tùng), 28/12 Anh Lê Quang Vinh (KTV Hoàng Văn Tùng); mở sau ngày hẹn mà phiếu chưa hoàn thành thì dòng đó tô đỏ. Thủ kho dùng cùng báo cáo để soạn lõi PP |

Tóm lại, mỗi vấn đề ở mục 1 có ít nhất một đối tượng dữ liệu, một kiểm soát trong chứng từ và một báo cáo cho người phụ
trách. Tất cả các tính năng và kiểm soát nêu trên đều có trong file `.dt` và được kiểm tra lại mỗi lần dựng cơ sở dữ
liệu (86 kiểm tra tự động, đều đạt ở lần dựng cuối).

## Phạm vi và giới hạn

Giải pháp tập trung vào bán hàng – lắp đặt, bảo trì định kỳ, kho và công nợ khách hàng. Các nội dung sau **không** nằm
trong phạm vi và không được mô tả như tính năng:

- Kế toán tài chính: sổ cái, hệ thống tài khoản, thuế, hóa đơn điện tử GTGT (xuất trên phần mềm hóa đơn riêng). Giá
  trong hệ thống là giá đã gồm thuế.
- Giá vốn, lãi gộp. Phiếu nhập ghi đơn giá nhập để tham khảo, tồn kho chỉ theo dõi số lượng.
- Mua hàng: đề xuất và đơn đặt hàng nhà cung cấp, công nợ và thanh toán cho nhà cung cấp.
- Nhiều kho, tồn kho trên xe kỹ thuật viên, quản lý serial/lô trong kho (serial chỉ ghi khi lắp đặt tại khách).
- Bán lẻ lõi tại quầy; trả hàng, đổi hàng; bảo hành sửa chữa sự cố.
- Hợp đồng bảo trì trọn gói thu phí cố định theo năm (bảo trì tính phí theo từng lần).
- Một phiếu thu cho nhiều chứng từ công nợ: mỗi phiếu thu trả cho một chứng từ.
- Tạm ứng, đặt cọc trước khi lắp đặt cho dự án B2B: giải pháp giả định thu toàn bộ sau nghiệm thu theo hợp đồng.
- Quỹ tiền mặt và tài khoản ngân hàng (theo dõi trên phần mềm kế toán); giải pháp chỉ theo dõi công nợ khách hàng, nên
  không trả lời câu hỏi "quỹ hiện còn bao nhiêu".
- Hồ sơ đấu thầu, quản lý dự án thi công nhiều giai đoạn; lương, chấm công, hoa hồng.
- Nhắc khách qua SMS/Zalo/email, xếp lịch theo giờ, tối ưu tuyến đường; ứng dụng di động, web client.
- Giới hạn truy cập theo bản ghi (mỗi nhân viên chỉ thấy khách mình phụ trách); thay bằng lọc báo cáo theo nhân viên
  phụ trách.

Một số giới hạn có chủ ý trong các kiểm soát:

- Hủy ghi sổ phiếu nhập kiểm tra theo tồn kho hiện tại, không kiểm tra tồn âm ở từng thời điểm trung gian trong quá khứ.
- Lõi giao kỹ thuật viên chỉ trừ kho khi phiếu bảo trì được ghi sổ, nên tồn kho trong ngày có độ trễ.
- Dữ liệu mẫu chỉ mô phỏng một phần nhỏ khối lượng nghiệp vụ (5–9 chứng từ mỗi loại), đủ để mỗi báo cáo có kết quả
  có ý nghĩa và có so sánh theo thời gian.
