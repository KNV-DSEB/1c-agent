# Kịch bản kiểm thử (đăng nhập bằng từng user trên .dt build từ số 0)

> Bản sửa vòng 2, 2026-12-14. Chạy trước khi xuất `.dt`; chụp màn hình cho PDF (`report/screenshots/`). Ghi kết quả
> thực tế và đánh dấu Đạt. Sau khi thử xong, build lại từ số 0 để `.dt` nộp không chứa chứng từ thử.

| Mã | User | Bước thao tác | Kết quả mong đợi | Kết quả thực tế | Đạt |
|---|---|---|---|---|---|
| T1 | ThuKho | Phiếu nhập hàng có dòng dịch vụ hoặc số lượng 0, bấm Ghi sổ | Không ghi được, báo đúng dòng lỗi | | |
| T2 | ThuKho | Phiếu xuất kho 10 máy RO 9 lõi khi kho còn ít hơn | Bị chặn, báo mặt hàng và số thiếu | | |
| T3 | ThuKho | Tạo phiếu xuất thứ hai cho cùng một đơn hàng, ghi sổ | Bị chặn | | |
| T4 | KinhDoanh | Lập báo giá, chọn mặt hàng | Giá tự điền theo ngày báo giá, ô giá không sửa được; người phụ trách tự điền Nguyễn Thị Lan | | |
| T5 | KinhDoanh | Báo giá chiết khấu 15%, ghi | Trạng thái tự thành "Chờ duyệt"; ô trạng thái khóa; không có lệnh Duyệt/Từ chối | | |
| T6 | KinhDoanh | Tạo đơn hàng từ báo giá chiết khấu 15% chưa duyệt | Bị chặn | | |
| T7 | GiamDoc → KinhDoanh | Giám đốc bấm Duyệt; Kinh doanh tạo lại đơn hàng | Tạo được | | |
| T8 | KyThuatVien | Lập Biên bản lắp đặt – nghiệm thu, ghi | Ghi được bản nháp; không có lệnh Ghi sổ (không có quyền) | | |
| T9 | TruongKyThuat | Ghi sổ Biên bản lắp đặt – nghiệm thu thiếu thẻ thiết bị cho dòng máy | Bị chặn | | |
| T10 | TruongKyThuat | Ghi sổ Phiếu bảo trì – thay lõi đang "Kế hoạch" | Bị chặn | | |
| T11 | TruongKyThuat | Phiếu bảo trì – thay lõi có lõi không thuộc model | Bị chặn | | |
| T12 | KeToan | Phiếu thu lớn hơn số còn nợ | Bị chặn, báo số vượt | | |
| T13 | GiamDoc | Thêm giá mới từ ngày hôm nay, mở và ghi lại báo giá cũ | Báo giá cũ vẫn giữ giá tại ngày lập | | |
| T14 | Từng user | Mở các báo cáo của vai trò mình; phân hệ chỉ hiện đúng phần việc của mình | Mở được, có số liệu; báo cáo và phân hệ không thuộc vai trò không hiện. KinhDoanh: R1 Thiết bị sắp đến hạn thay lõi, R3 Công nợ khách hàng theo chứng từ; KyThuatVien, TruongKyThuat: R1, R2 Tồn kho và nhu cầu lõi 30 ngày, R6 Lịch bảo trì của kỹ thuật viên; ThuKho: R2, R6; KeToan: R3; GiamDoc: R1–R6 (thêm R4 Doanh thu theo mảng theo tháng, R5 Công nợ theo tuổi nợ và xếp hạng khách) | | |
| T15 | GiamDoc → KinhDoanh | Giám đốc duyệt báo giá CK 12%; Kinh doanh sửa CK lên 30% rồi ghi | Báo giá quay về "Chờ duyệt"; tạo đơn hàng bị chặn | | |
| T16 | KyThuatVien | Đơn hàng 2 máy cùng model → tạo Biên bản lắp đặt – nghiệm thu dựa trên Phiếu xuất kho | Biên bản có 2 dòng máy, mỗi dòng số lượng 1; nhập 2 serial, bấm "Tạo thẻ thiết bị" → 2 thẻ | | |
| T17 | TruongKyThuat | Hủy ghi sổ Biên bản lắp đặt – nghiệm thu đã có phiếu thu | Bị chặn, báo hủy phiếu thu trước | | |
| T18 | ThuKho | Hủy ghi sổ Phiếu nhập hàng 05/06 (hàng đã xuất) | Bị chặn, báo mặt hàng bị âm | | |
| T19 | TruongKyThuat | Phiếu bảo trì – thay lõi Kế hoạch hẹn ngày X → chuyển Hoàn thành, ghi sổ | Ngày chứng từ = ngày X; R1 tính hạn lõi mới từ ngày X | | |
| T20 | ThuKho | Phân hệ Kho → danh sách Đơn hàng → chọn đơn → Tạo dựa trên → Phiếu xuất kho | Tạo được, dòng hàng tự điền (không có dịch vụ) | | |
| T21 | KyThuatVien | Phân hệ Kỹ thuật → danh sách Phiếu xuất kho → Tạo dựa trên → Biên bản nghiệm thu | Tạo được, dòng lấy từ đơn hàng | | |
| T22 | KeToan | Phân hệ Kế toán → danh sách Biên bản lắp đặt – nghiệm thu → Tạo dựa trên → Phiếu thu | Tạo được, số tiền = số còn nợ | | |
| T23 | KyThuatVien | Phân hệ Kỹ thuật → Thiết bị đã lắp → Tạo dựa trên → Phiếu bảo trì – thay lõi, ghi bản nháp | Tạo và ghi được; các lõi đến hạn tự điền; không có lệnh Ghi sổ | | |
| T24 | TruongKyThuat | Mở phiếu bảo trì Hoàn thành, bấm Ghi sổ rồi Hủy ghi sổ | Ghi sổ và hủy ghi sổ được; R1 cập nhật hạn lõi | | |
| T25 | KeToan | Phân hệ Kế toán → Phiếu bảo trì – thay lõi (xem) → Tạo dựa trên → Phiếu thu, Ghi sổ | Ghi sổ được; số tiền = số còn nợ; không thấy Báo giá, Đơn hàng, Phiếu xuất kho | | |
| T26 | KinhDoanh | Tìm Phiếu thu; mở R1 và R3 | Không thấy Phiếu thu trong phân hệ; R1 và R3 mở được | | |
| T27 | ThuKho | Mở R6 Lịch bảo trì của kỹ thuật viên; thử tạo Phiếu bảo trì – thay lõi | R6 mở được và có số liệu; chỉ xem phiếu bảo trì, không có lệnh tạo | | |
| T28 | GiamDoc | Mở 5 phân hệ, R1–R6, Tham số hệ thống; đổi số ngày cảnh báo | Thấy đủ; sửa được hằng số; không có lệnh xóa vĩnh viễn ở bất kỳ danh sách nào | | |
| T29 | KeToan | Phiếu thu 1 đồng cho biên bản của Anh Hải (đã thu đủ 20/06), lùi ngày về giữa 20/06 và 01/08 | Bị chặn, báo "Thu vượt số còn nợ" | | |
| T30 | Admin | Đăng nhập (không mật khẩu); xem Quản trị → Người dùng, Hiển thị trong danh sách chọn | 7 tài khoản đều thấy trong danh sách đăng nhập, không có mật khẩu | | |

## Checklist nộp bài

1. `scripts/check-config.ps1`: CheckModules và CheckConfig không lỗi.
2. Chạy đủ T1–T30 bằng đúng user, chụp màn hình.
3. `scripts/build-all.ps1` dựng lại từ số 0 → `dist/*.dt`. Khôi phục thử vào infobase trống (`scripts/verify-dt.ps1`).
4. `dist/logs/record-counts.txt`: mỗi Catalog ≥ 5, mỗi Document ≥ 5, mọi user `NO_PASSWORD`.
5. PDF thuyết minh đặt tên theo tên đội; mỗi file tối đa 100 MB.
6. PDF đủ 7 mục: 4.1 (`business-spec.md` A1–A3), 4.2 (`metadata-plan.md`), 4.3 (`processes.md`, sơ đồ), 4.4 (tính
   năng + ảnh), 4.5 (`reports-plan.md` + ảnh báo cáo), 4.6 (`roles-matrix.md`), 4.7 (đối chiếu VD1–VD6 với tính năng
   và báo cáo đã chạy).
7. Chỉ ghi trong PDF những tính năng đã chạy được trong `.dt`.
