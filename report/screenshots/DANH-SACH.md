# Danh sách ảnh cần chụp cho thuyết minh

Quy ước chung:

- Chụp trên cơ sở dữ liệu khôi phục từ file `.dt` vừa dựng, đăng nhập bằng đúng tài khoản ghi trong bảng (không mật khẩu).
- Ngày máy nên nằm trong khoảng 15–22/12/2026 để báo cáo ra đúng số liệu mô tả trong mục 7 của thuyết minh. Nếu chụp
  trước ngày đó, đặt **Ngày báo cáo = 15/12/2026** trong cài đặt báo cáo.
- Lưu PNG vào thư mục này, đúng tên file trong cột đầu (thuyết minh đã chèn sẵn theo tên này). Cắt bớt viền thừa, giữ
  thanh tiêu đề form và vùng thông báo.
- Ảnh có thông báo lỗi: chụp khi thông báo còn hiện (vùng thông báo cuối form hoặc cửa sổ cảnh báo).
- Các ảnh thử nghiệm (T…) tạo chứng từ thử. Chụp xong thì **dựng lại cơ sở dữ liệu từ đầu** trước khi xuất `.dt` nộp,
  để file nộp không chứa chứng từ thử.
- Mã T1–T30 là mã kịch bản thử trong tài liệu kịch bản kiểm thử của đội.
- Sau khi chụp đủ: đánh dấu cột "Đã chụp", chạy lại lệnh xuất PDF và xem lại bố cục.

Sơ đồ quy trình (Hình 2–6) đã có sẵn trong `report/diagrams/so-do-1.png` … `so-do-5.png`, không cần chụp.

| STT | File | Màn hình / đường vào | Tài khoản | Dữ liệu, thao tác trước khi chụp | Hình, mục | Đã chụp |
|---|---|---|---|---|---|---|
| 1 | 01-dang-nhap-danh-sach-tai-khoan.png | Cửa sổ đăng nhập khi mở cơ sở dữ liệu | (chưa đăng nhập) | Mở 1C:Enterprise, mở danh sách chọn người dùng để thấy 7 tài khoản (T30) | Hình 1, Hướng dẫn BTC | Chưa |
| 2 | 07-khach-hang.png | Kinh doanh → Khách hàng → mở *Trường Tiểu học Hoa Sen* | KinhDoanh | Không sửa gì; thấy Loại khách, Nhóm, Khu vực, Số ngày được nợ 30, Nhân viên phụ trách | Hình 7, mục 4 – Kinh doanh | Chưa |
| 3 | 08-bao-gia-gia-tu-dong.png | Kinh doanh → Báo giá → Tạo | KinhDoanh | Chọn khách *Chị Phạm Thu Hằng*, thêm dòng *Máy lọc RO 9 lõi gia đình* số lượng 1; giá tự điền 8.200.000, ô giá xám (không sửa); Người phụ trách = Nguyễn Thị Lan (T4) | Hình 8 | Chưa |
| 4 | 09-bao-gia-cho-duyet-kinh-doanh.png | Báo giá vừa lập ở ảnh 3 | KinhDoanh | Nhập chiết khấu 15%, bấm Ghi; trạng thái tự thành *Chờ duyệt*; trên thanh lệnh không có nút Duyệt/Từ chối (T5) | Hình 9 | Chưa |
| 5 | 10-chan-don-hang-chua-duyet.png | Báo giá ảnh 4 → Tạo dựa trên → Đơn hàng | KinhDoanh | Chụp thông báo "Báo giá bị từ chối hoặc có chiết khấu vượt ngưỡng chưa được Giám đốc duyệt." (T6) | Hình 10 | Chưa |
| 6 | 11-bao-gia-giam-doc-duyet.png | Kinh doanh → Báo giá → mở báo giá ảnh 4 | GiamDoc | Thấy nút **Duyệt** và **Từ chối** trên thanh lệnh; chụp trước khi bấm. Sau đó bấm Duyệt (T7) | Hình 11 | Chưa |
| 7 | 12-bao-gia-sua-sau-duyet.png | Báo giá đã duyệt ở ảnh 6 | KinhDoanh | Sửa chiết khấu lên 30%, bấm Ghi; trạng thái quay về *Chờ duyệt* (T15) | Hình 12 | Chưa |
| 8 | 13-chan-don-hang-thu-hai.png | Kinh doanh → Báo giá → báo giá *Anh Nguyễn Văn Hải* 15/06/2026 → Tạo dựa trên → Đơn hàng → Ghi | KinhDoanh | Báo giá này đã có đơn hàng; chụp thông báo "Báo giá này đã có đơn hàng." | Hình 13 | Chưa |
| 9 | 14-chiet-khau-ngoai-khoang.png | Báo giá mới bất kỳ | KinhDoanh | Nhập chiết khấu 120% ở dòng 1, bấm Ghi; chụp "Dòng 1: chiết khấu phải từ 0 đến 100%." | Hình 14 | Chưa |
| 10 | 15-bao-gia-giu-gia-cu.png | Quản trị → Giá bán → thêm bản ghi; sau đó Kinh doanh → Báo giá *Anh Nguyễn Văn Hải* 15/06/2026 | GiamDoc | Thêm giá *Máy lọc RO 9 lõi gia đình* = 8.500.000 từ ngày hôm nay; mở báo giá 15/06, bấm Ghi; giá vẫn 7.900.000 (T13) | Hình 15 | Chưa |
| 11 | 16-mat-hang-cau-hinh-loi.png | Kho → Hàng hóa, dịch vụ → *Máy lọc RO 9 lõi gia đình* | ThuKho | Mở thẻ, để hiện bảng Cấu hình lõi (PP 3, GAC 6, CTO 6, RO 24, Khoáng 12) | Hình 16, mục 4 – Kho | Chưa |
| 12 | 17-phieu-nhap-chan-dich-vu.png | Kho → Phiếu nhập hàng → Tạo | ThuKho | Chọn nhà cung cấp, dòng 1 = *Công thay lõi* số lượng 1 đơn giá 1.000, bấm Ghi sổ; chụp "Dòng 1: dịch vụ không nhập kho." (T1) | Hình 17 | Chưa |
| 13 | 18-phieu-xuat-tao-dua-tren.png | Kho → Đơn hàng → chọn đơn mới (ảnh 19 tạo) → Tạo dựa trên → Phiếu xuất kho | ThuKho | Chụp phiếu xuất vừa tự điền dòng hàng, không có dòng dịch vụ (T20) | Hình 18 | Chưa |
| 14 | 19-chan-xuat-vuot-ton.png | Phiếu xuất của ảnh 13 | KinhDoanh tạo đơn, ThuKho chụp | Trước đó: KinhDoanh lập báo giá *Máy lọc RO 9 lõi gia đình* số lượng 10 (không chiết khấu) → Tạo đơn hàng. ThuKho tạo phiếu xuất từ đơn đó, bấm Ghi sổ (tồn chỉ còn 5); chụp "Không đủ tồn kho: Máy lọc RO 9 lõi gia đình, thiếu 5." (T2) | Hình 19 | Chưa |
| 15 | 20-chan-phieu-xuat-thu-hai.png | Kho → Đơn hàng → đơn *Anh Nguyễn Văn Hải* → Tạo dựa trên → Phiếu xuất kho → Ghi sổ | ThuKho | Chụp "Đơn hàng này đã có phiếu xuất kho được ghi sổ." (T3) | Hình 20 | Chưa |
| 16 | 21-chan-huy-phieu-nhap.png | Kho → Phiếu nhập hàng → phiếu 05/06/2026 → Hủy ghi sổ | ThuKho | Chụp thông báo "Không đủ tồn kho: …, thiếu …" (T18) | Hình 21 | Chưa |
| 17 | 22-bien-ban-tao-the-thiet-bi.png | Kỹ thuật → Phiếu xuất kho → phiếu mới (đơn 2 máy) → Tạo dựa trên → Biên bản lắp đặt – nghiệm thu | KinhDoanh/ThuKho chuẩn bị, KyThuatVien chụp | Trước đó: báo giá *Máy lọc RO 8 lõi để gầm* số lượng 2 + *Lắp đặt máy gia đình* → đơn hàng → phiếu xuất (ThuKho ghi sổ). KTV tạo biên bản: 2 dòng máy số lượng 1; nhập serial HP-TEST-01, HP-TEST-02; bấm **Tạo thẻ thiết bị**; chụp khi cột Thiết bị đã có 2 thẻ (T16, T21) | Hình 22, mục 4 – Kỹ thuật | Chưa |
| 18 | 23-ktv-khong-ghi-so.png | Biên bản ở ảnh 17 sau khi bấm Ghi | KyThuatVien | Thanh lệnh chỉ có Ghi và Ghi và đóng, không có Ghi sổ (T8) | Hình 23 | Chưa |
| 19 | 24-chan-bien-ban-thieu-the.png | Kỹ thuật → Biên bản lắp đặt – nghiệm thu → biên bản mới tạo từ phiếu xuất khác (chưa tạo thẻ) → Ghi sổ | TruongKyThuat | Không bấm Tạo thẻ thiết bị; bấm Ghi sổ; chụp "Dòng 1: chưa có thẻ thiết bị đã lắp (serial)." (T9) | Hình 24 | Chưa |
| 20 | 25-thiet-bi-da-lap.png | Kỹ thuật → Thiết bị đã lắp (danh sách) | TruongKyThuat | Danh sách 6 thẻ HP-2026-0001…0006 kèm chủ sở hữu | Hình 25 | Chưa |
| 21 | 26-phieu-bao-tri-tu-dien.png | Kỹ thuật → Thiết bị đã lắp → thẻ HP-2026-0001 (Anh Nguyễn Văn Hải) → Tạo dựa trên → Phiếu bảo trì – thay lõi | KyThuatVien | Phiếu tự điền lõi GAC và CTO (đến hạn 20/12), giá theo bảng giá, trạng thái Kế hoạch; bấm Ghi (T23) | Hình 26 | Chưa |
| 22 | 27-chan-ghi-so-ke-hoach.png | Kỹ thuật → Phiếu bảo trì – thay lõi → phiếu Kế hoạch *Chị Trần Thị Hoa* hẹn 16/12 → Ghi sổ | TruongKyThuat | Chụp "Chỉ ghi sổ phiếu bảo trì ở trạng thái Hoàn thành." (T10) | Hình 27 | Chưa |
| 23 | 28-chan-loi-sai-model.png | Phiếu bảo trì ở ảnh 21 | TruongKyThuat | Thêm dòng *Màng UF công nghiệp* (không thuộc model RO 9 lõi), chuyển Hoàn thành, Ghi sổ; chụp "Dòng N: lõi không thuộc cấu hình của model …" (T11) | Hình 28 | Chưa |
| 24 | 29-phieu-bao-tri-hoan-thanh.png | Phiếu bảo trì ở ảnh 21, xóa dòng UF | TruongKyThuat | Chuyển trạng thái Hoàn thành (ngày chứng từ tự bằng ngày hẹn), nhập TDS trước/sau, Ghi sổ thành công; chụp form đã ghi sổ (T19, T24). Lưu ý: lõi CTO tồn 0 nên cần xóa dòng CTO trước khi ghi sổ, hoặc chụp luôn thông báo thiếu tồn CTO như ảnh bổ sung | Hình 29 | Chưa |
| 25 | 30-chan-huy-bien-ban-da-thu.png | Kỹ thuật → Biên bản lắp đặt – nghiệm thu → biên bản *Anh Nguyễn Văn Hải* 20/06 → Hủy ghi sổ | TruongKyThuat | Chụp "Biên bản đã có phiếu thu. Hủy ghi sổ phiếu thu trước." (T17) | Hình 30 | Chưa |
| 26 | 31-chan-huy-phieu-xuat-da-nghiem-thu.png | Kho → Phiếu xuất kho → phiếu *Anh Nguyễn Văn Hải* 19/06 → Hủy ghi sổ | ThuKho | Chụp "Phiếu xuất kho đã có biên bản nghiệm thu. Hủy ghi sổ biên bản trước." | Hình 31 | Chưa |
| 27 | 32-phieu-thu-tao-dua-tren.png | Kế toán → Biên bản lắp đặt – nghiệm thu → biên bản *Nhà hàng Hải sản Biển Xanh* 25/11 → Tạo dựa trên → Phiếu thu | KeToan | Phiếu tự điền khách, chứng từ công nợ, số tiền 32.000.000 (T22); chụp trước khi ghi | Hình 32, mục 4 – Kế toán | Chưa |
| 28 | 33-chan-thu-vuot.png | Phiếu thu ở ảnh 27 | KeToan | Sửa số tiền 50.000.000, Ghi sổ; chụp "Thu vượt số còn nợ của chứng từ … là 18.000.000." (T12) | Hình 33 | Chưa |
| 29 | 34-chan-thu-lui-ngay.png | Kế toán → Biên bản → *Anh Nguyễn Văn Hải* 20/06 → Tạo dựa trên → Phiếu thu | KeToan | Số tiền 1, ngày 01/07/2026, Ghi sổ; chụp "Thu vượt số còn nợ …" (T29) | Hình 34 | Chưa |
| 30 | 35-bang-gia.png | Quản trị → Giá bán | GiamDoc | Danh sách bản ghi giá, thấy 2 đợt 01/06/2026 và 01/11/2026 | Hình 35, mục 4 – Giám đốc | Chưa |
| 31 | 36-tham-so-he-thong.png | Quản trị → Tham số hệ thống | GiamDoc | Form hai trường: Ngưỡng chiết khấu cần duyệt 10, Số ngày cảnh báo thay lõi 14 (T28) | Hình 36 | Chưa |
| 32 | 37-r1-thiet-bi-den-han.png | Kinh doanh → Báo cáo → Thiết bị sắp đến hạn thay lõi → Tạo | KinhDoanh | Ngày báo cáo 15/12/2026 (hoặc hôm nay trong tuần chấm); thấy 5 dòng, dòng Chị Trần Thị Hoa tô đỏ | Hình 37, mục 5 | Chưa |
| 33 | 38-r2-ton-kho-nhu-cau-loi.png | Kho → Báo cáo → Tồn kho và nhu cầu lõi 30 ngày → Tạo | ThuKho | Dòng Lõi than nén CTO: tồn 0, nhu cầu 1, tô đỏ | Hình 38 | Chưa |
| 34 | 39-r3-cong-no-theo-chung-tu.png | Kế toán → Báo cáo → Công nợ khách hàng theo chứng từ → Tạo | KeToan | 4 khoản của 3 khách; khoản quá hạn tô đỏ | Hình 39 | Chưa |
| 35 | 40-r6-lich-bao-tri.png | Kỹ thuật → Báo cáo → Lịch bảo trì của kỹ thuật viên → Tạo | TruongKyThuat | 3 việc 16/12, 18/12, 28/12 (nếu chụp sau 16/12 thì dòng 16/12 tô đỏ) | Hình 40 | Chưa |
| 36 | 41-r4-doanh-thu-theo-mang.png | Quản trị → Doanh thu theo mảng theo tháng → Tạo | GiamDoc | Kỳ mặc định (01/01 → hôm nay); chụp cả bảng và biểu đồ cột chồng | Hình 41 | Chưa |
| 37 | 42-r5-tuoi-no-xep-hang-khach.png | Quản trị → Công nợ theo tuổi nợ và xếp hạng khách → Tạo | GiamDoc | Ngày báo cáo 15/12/2026; thấy đủ 4 cột nhóm tuổi nợ có số, khách sắp giảm theo doanh thu | Hình 42 | Chưa |
| 38 | 43-admin-danh-sach-nguoi-dung.png | Quản trị (Administration) → Người dùng (Users) | Admin | Danh sách 7 tài khoản; mở 1 tài khoản để thấy không có mật khẩu và đã bật hiển thị trong danh sách chọn (T30) | Hình 43, mục 6 | Chưa |
| 39 | 44-phan-he-kinh-doanh.png | Màn hình chính sau đăng nhập | KinhDoanh | Chỉ có phân hệ Kinh doanh; không có Phiếu thu (T14, T26) | Hình 44 | Chưa |
| 40 | 45-phan-he-ky-thuat.png | Màn hình chính sau đăng nhập | KyThuatVien | Phân hệ Kỹ thuật với các danh sách và 3 báo cáo (T14) | Hình 45 | Chưa |
| 41 | 46-phan-he-kho.png | Màn hình chính sau đăng nhập | ThuKho | Phân hệ Kho; có Đơn hàng (xem), Phiếu bảo trì (xem), 2 báo cáo (T14, T27) | Hình 46 | Chưa |
| 42 | 47-phan-he-ke-toan.png | Màn hình chính sau đăng nhập | KeToan | Phân hệ Kế toán; không thấy Báo giá, Đơn hàng, Phiếu xuất kho (T14, T25) | Hình 47 | Chưa |
| 43 | 48-phan-he-giam-doc.png | Màn hình chính sau đăng nhập, mở phân hệ Quản trị | GiamDoc | Thấy đủ 5 phân hệ, phân hệ Quản trị có R4, R5, Giá bán, Tham số hệ thống (T28) | Hình 48 | Chưa |

Tổng: 43 ảnh chụp màn hình cần chụp (chưa có ảnh nào) và 5 sơ đồ đã có.
