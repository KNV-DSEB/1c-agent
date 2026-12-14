# Kế hoạch dữ liệu mẫu (mục 5.5)

> Bản sửa vòng 2, 2026-12-14. Dữ liệu nạp bằng code `DemoDataServer.FillAll()` khi build (`scripts/seed-data.ps1`),
> chạy dưới tài khoản Admin (`FullRights`), không nhập tay, nên `.dt` luôn tái tạo được. Tên người, khách, nhà cung
> cấp đều hư cấu; model máy và lõi đặt tên chung, không dùng nhãn hiệu thật.
>
> Thứ tự nạp: Constant → Catalog → IR `ItemPrices` → Document (ghi sổ theo thứ tự ngày giờ) → User.
>
> **Giờ chứng từ** (bắt buộc gán, để hai chứng từ cùng ngày không trùng thời điểm, nếu không kiểm tra số dư khi
> ghi sổ phiếu thu có thể báo sai ngẫu nhiên): phiếu nhập 08:00, báo giá 09:00, đơn hàng 09:30, phiếu xuất 08:30,
> biên bản nghiệm thu và phiếu bảo trì 10:00, phiếu thu 16:00.
> Nếu bản học tập giới hạn số dòng, giữ đúng tối thiểu: 5 phần tử mỗi Catalog, 5 chứng từ mỗi Document.

## Số bản ghi

| Đối tượng | Số bản ghi | Ghi chú |
|---|---|---|
| Catalog `Departments` | 6 | Ban giám đốc, Kinh doanh, Kỹ thuật, Kho, Kế toán, Hành chính – IT |
| Catalog `Employees` | 9 | Bảng dưới |
| Catalog `Units` | 6 | cái, bộ, chiếc, mét, lõi, lần |
| Catalog `ServiceAreas` | 6 | KV1 – Trung tâm, KV2 – Phía Đông, KV3 – Phía Tây, KV4 – Phía Bắc, KV5 – Ven biển, KV6 – Khu công nghiệp |
| Catalog `CustomerSegments` | 5 | Hộ gia đình, Nhà hàng – khách sạn, Trường học, Bệnh viện – phòng khám, Nhà máy – KCN |
| Catalog `Suppliers` | 5 | Công ty CP Thiết bị Lọc Nước Á Đông, Công ty TNHH Màng Lọc Việt, Công ty TNHH Vật tư Đường ống Bắc Bộ, Công ty CP Lõi Lọc Sao Mai, Công ty TNHH Nhập khẩu Thiết bị Nước Hoàn Cầu |
| Catalog `Customers` | 8 | Bảng dưới |
| Catalog `Items` | 5 nhóm + 20 phần tử | Bảng dưới |
| Catalog `InstalledEquipment` | 6 | Tạo trong code khi lập 6 biên bản nghiệm thu |
| IR `ItemPrices` | 40 | 20 mặt hàng × 2 đợt giá (01/06/2026, 01/11/2026) |
| Document `GoodsReceipt` | 5 | Ghi sổ |
| Document `Quotation` | 8 | 6 dẫn tới đơn hàng, 1 Từ chối, 1 Nháp |
| Document `SalesOrder` | 6 | |
| Document `GoodsIssue` | 6 | Ghi sổ |
| Document `InstallationAcceptance` | 6 | Ghi sổ |
| Document `MaintenanceOrder` | 9 | 6 Hoàn thành (ghi sổ), 3 Kế hoạch |
| Document `CashReceipt` | 9 | Ghi sổ |
| Constant | 2 | `DiscountApprovalThreshold` = 10; `DueWarningDays` = 14 |

## Employees

| Họ tên | Bộ phận | Chức danh | UserName |
|---|---|---|---|
| Trần Minh Đức | Ban giám đốc | Giám đốc | GiamDoc |
| Lê Thu Hà | Kinh doanh | Trưởng phòng kinh doanh | |
| Phạm Quốc Bảo | Kinh doanh | NV kinh doanh dự án | |
| Nguyễn Thị Lan | Kinh doanh | NV kinh doanh – CSKH | KinhDoanh |
| Vũ Đình Khôi | Kỹ thuật | Trưởng kỹ thuật | TruongKyThuat |
| Đỗ Văn Nam | Kỹ thuật | Kỹ thuật viên | KyThuatVien |
| Hoàng Văn Tùng | Kỹ thuật | Kỹ thuật viên | |
| Bùi Thị Mai | Kho | Thủ kho | ThuKho |
| Đặng Thu Trang | Kế toán | Kế toán công nợ | KeToan |

## Customers

| Khách | Loại | Nhóm | Khu vực | Số ngày được nợ | Phụ trách |
|---|---|---|---|---|---|
| Anh Nguyễn Văn Hải | Cá nhân | Hộ gia đình | KV1 | 0 | Nguyễn Thị Lan |
| Chị Trần Thị Hoa | Cá nhân | Hộ gia đình | KV2 | 0 | Nguyễn Thị Lan |
| Anh Lê Quang Vinh | Cá nhân | Hộ gia đình | KV3 | 0 | Nguyễn Thị Lan |
| Chị Phạm Thu Hằng | Cá nhân | Hộ gia đình | KV4 | 0 | Nguyễn Thị Lan |
| Nhà hàng Hải sản Biển Xanh | Tổ chức | Nhà hàng – khách sạn | KV5 | 15 | Phạm Quốc Bảo |
| Trường Tiểu học Hoa Sen | Tổ chức | Trường học | KV2 | 30 | Phạm Quốc Bảo |
| Phòng khám Đa khoa An Tâm | Tổ chức | Bệnh viện – phòng khám | KV1 | 30 | Phạm Quốc Bảo |
| Công ty TNHH May mặc Minh Phát | Tổ chức | Nhà máy – KCN | KV6 | 30 | Phạm Quốc Bảo |

## Items và giá

| Nhóm | Mặt hàng | Loại | ĐVT | Giá đợt 1 (từ 01/06) | Giá đợt 2 (từ 01/11) | Cấu hình lõi (lõi – tháng) |
|---|---|---|---|---|---|---|
| Lõi lọc | Lõi PP 5 micron | Filter | lõi | 120.000 | 130.000 | |
| Lõi lọc | Lõi than hoạt tính GAC | Filter | lõi | 180.000 | 190.000 | |
| Lõi lọc | Lõi than nén CTO | Filter | lõi | 200.000 | 210.000 | |
| Lõi lọc | Màng RO 100 GPD | Filter | lõi | 850.000 | 890.000 | |
| Lõi lọc | Lõi khoáng đá | Filter | lõi | 250.000 | 250.000 | |
| Lõi lọc | Màng UF công nghiệp | Filter | lõi | 1.500.000 | 1.600.000 | |
| Máy gia đình | Máy lọc RO 9 lõi gia đình | Equipment | cái | 7.900.000 | 8.200.000 | PP 3, GAC 6, CTO 6, RO 24, Khoáng 12 |
| Máy gia đình | Máy lọc RO 10 lõi nóng lạnh | Equipment | cái | 11.500.000 | 11.900.000 | PP 3, GAC 6, CTO 6, RO 24, Khoáng 12 |
| Máy gia đình | Máy lọc RO 8 lõi để gầm | Equipment | cái | 6.500.000 | 6.700.000 | PP 3, CTO 6, RO 24, Khoáng 12 |
| Máy bán công nghiệp | Máy lọc RO bán công nghiệp 50 L/h | Equipment | cái | 28.000.000 | 29.000.000 | PP 3, GAC 6, RO 24 |
| Máy bán công nghiệp | Hệ thống lọc tổng đầu nguồn 1 m³/h | Equipment | bộ | 45.000.000 | 46.500.000 | PP 3, GAC 6, UF 12 |
| Vật tư | Ống PE 6 mm | Material | mét | 15.000 | 15.000 | |
| Vật tư | Van khóa nước 21 | Material | chiếc | 50.000 | 50.000 | |
| Vật tư | Bộ đường ống inox lắp đặt | Material | bộ | 1.200.000 | 1.250.000 | |
| Vật tư | Bình áp 11 lít | Material | chiếc | 450.000 | 450.000 | |
| Dịch vụ | Lắp đặt máy gia đình | Service | lần | 300.000 | 300.000 | |
| Dịch vụ | Lắp đặt hệ thống công nghiệp | Service | lần | 3.000.000 | 3.000.000 | |
| Dịch vụ | Công thay lõi | Service | lần | 100.000 | 100.000 | |
| Dịch vụ | Vệ sinh màng RO | Service | lần | 200.000 | 200.000 | |
| Dịch vụ | Kiểm tra chỉ số TDS | Service | lần | 50.000 | 50.000 | |

Đơn giá nhập trên phiếu nhập ≈ 65% giá bán đợt đang hiệu lực.

## Chuỗi chứng từ (năm 2026, ghi sổ theo thứ tự ngày)

### Nhập hàng

| Ngày | Chứng từ | Nội dung |
|---|---|---|
| 05/06 | GoodsReceipt 1 | 6 RO 9 lõi, 3 RO 10 lõi, 3 RO 8 lõi, 2 máy 50 L/h, 1 hệ thống đầu nguồn; mỗi loại lõi 20 trừ CTO; ống PE 200 m, van 50, bộ ống inox 5, bình áp 10 |
| 10/07 | GoodsReceipt 2 | PP 30, GAC 20 |
| 15/09 | GoodsReceipt 3 | RO 10 |
| 05/11 | GoodsReceipt 4 | PP 30, GAC 20 |
| 02/12 | GoodsReceipt 5 | PP 30, GAC 20 |

### Bán hàng – lắp đặt (Quotation → SalesOrder → GoodsIssue → InstallationAcceptance)

| Khách | Báo giá | Xuất kho | Nghiệm thu | Hàng, dịch vụ | Thu tiền |
|---|---|---|---|---|---|
| Anh Hải | 15/06 | 19/06 (KTV Nam) | 20/06 | RO 9 lõi + Lắp đặt máy gia đình | Thu đủ 20/06 (tiền mặt) |
| Trường Hoa Sen | 10/07 | 14/07 (KTV Tùng) | 15/07 (hạn 14/08) | Máy 50 L/h + Bộ đường ống inox + Lắp đặt hệ thống công nghiệp | Thu 50% ngày 20/08 (chuyển khoản), còn lại để quá hạn |
| Chị Hoa | 20/08 | 27/08 (KTV Nam) | 28/08 | RO 10 lõi + Lắp đặt máy gia đình | Thu đủ 28/08 |
| Phòng khám An Tâm | 15/09, CK 12% dòng hệ thống, Giám đốc duyệt | 19/09 (KTV Tùng) | 20/09 (hạn 20/10) | Hệ thống đầu nguồn + Lắp đặt hệ thống công nghiệp | Thu đủ 15/10 (chuyển khoản) |
| Anh Vinh | 20/09 | 24/09 (KTV Nam) | 25/09 | RO 8 lõi + Lắp đặt máy gia đình | Thu đủ 25/09 |
| Nhà hàng Biển Xanh | 20/11 | 24/11 (KTV Tùng) | 25/11 (hạn 10/12) | Máy 50 L/h + Lắp đặt hệ thống công nghiệp | Chưa thu (quá hạn từ 10/12) |
| Nhà máy Minh Phát | 01/12, hệ thống đầu nguồn CK 20% | — | — | Giám đốc từ chối | — |
| Chị Hằng | 05/12, RO 9 lõi | — | — | Nháp, chưa chốt | — |

Mỗi biên bản tạo 1 thẻ thiết bị (serial dạng `HP-2026-0001`…), nên `InstalledEquipment` có 6 thẻ.

### Bảo trì (MaintenanceOrder)

| Ngày | Khách | Trạng thái | Nội dung | Thu tiền |
|---|---|---|---|---|
| 20/09 | Anh Hải | Hoàn thành | Thay PP (đúng hạn) + Công thay lõi | Thu đủ 20/09 |
| 15/10 | Trường Hoa Sen | Hoàn thành | Thay PP + Công thay lõi (hạn 14/11) | Chưa thu → nhóm 31–60 ngày |
| 15/11 | Anh Hải | Hoàn thành | Vệ sinh màng RO + Kiểm tra TDS | Thu đủ 15/11 |
| 05/12 | Phòng khám An Tâm | Hoàn thành | Kiểm tra TDS (hạn 04/01/2027) | Chưa thu → nhóm chưa đến hạn |
| 10/12 | Anh Hải | Hoàn thành | Thay PP lần 2 (khách yêu cầu thay sớm) + Công thay lõi | Thu đủ 10/12 |
| 12/12 | Chị Hoa | Hoàn thành | Kiểm tra TDS (không thay PP, để R1 còn lõi quá hạn) | Thu đủ 12/12 |
| hẹn 16/12 | Chị Hoa | Kế hoạch | Thay PP, KTV Nam | — |
| hẹn 18/12 | Phòng khám An Tâm | Kế hoạch | Thay PP, KTV Tùng | — |
| hẹn 28/12 | Anh Vinh | Kế hoạch | Thay PP, KTV Tùng | — |

Lõi CTO cố ý không nhập (nhà cung cấp hết hàng), để R2 có một dòng thiếu hàng: tồn 0, nhu cầu 1 (máy của Anh Hải
đến hạn 20/12).

Tổng 9 phiếu thu.

## Kết quả mong đợi khi BTC mở ngày 15–22/12/2026

| Báo cáo | Kết quả |
|---|---|
| R1 | 5 dòng: Chị Hoa – PP (quá hạn từ 28/11); Anh Hải – GAC, CTO (đến hạn 20/12); Phòng khám An Tâm – PP (20/12); Anh Vinh – PP (25/12). Lõi chưa đến hạn (Trường Hoa Sen, Biển Xanh, PP của Anh Hải) không hiện |
| R2 | Tồn từng mặt hàng; nhu cầu 30 ngày tới: PP 3–4, GAC 1–2, CTO 1; CTO tô đỏ (tồn 0, thiếu 1) |
| R3 | 4 khoản còn nợ: Trường Hoa Sen (biên bản, còn 50%; phiếu bảo trì 15/10), Biển Xanh, Phòng khám An Tâm (phiếu bảo trì 05/12) |
| R4 | Tháng 6–12 đều có doanh thu: Bán thiết bị và Lắp đặt ở tháng 6, 7, 8, 9, 11; Bảo trì từ tháng 9 đến 12 |
| R5 | Đủ 4 nhóm tuổi nợ: trên 60 ngày (Hoa Sen, biên bản), 31–60 (Hoa Sen, bảo trì), 1–30 (Biển Xanh), chưa đến hạn (An Tâm, bảo trì); khách sắp giảm theo doanh thu |
| R6 | 3 việc: 16/12 Chị Hoa (KTV Nam), 18/12 Phòng khám An Tâm (KTV Tùng), 28/12 Anh Vinh (KTV Tùng); việc đã qua ngày hẹn hiện tô đỏ là trễ |

## Tài khoản

Theo `data/seed/users.csv` và `roles-matrix.md`: 7 tài khoản không mật khẩu, phủ đủ 10 vai trò.
