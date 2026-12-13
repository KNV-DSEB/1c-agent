# Đề bài: Xây dựng giải pháp quản trị trên nền tảng 1C:Enterprise

(Chép nguyên văn từ đề thi đội nhận được.)

## 1. Mục tiêu
Mỗi đội thi tự chọn một doanh nghiệp (có thật hoặc xây dựng sát thực tế) và xây dựng trên nền tảng 1C:Enterprise một giải pháp giúp doanh nghiệp đó quản lý hoạt động của mình. Giải pháp phải chạy được, có dữ liệu mẫu và được trình bày rõ ràng.

## 2. Đề tài
BTC không giới hạn lĩnh vực, mô hình kinh doanh hay quy mô doanh nghiệp.
Các đội tự quyết định: doanh nghiệp làm gì, quy mô ra sao (số bộ phận, số người dùng, khối lượng nghiệp vụ) và bài toán quản trị cần giải quyết.
Đề tài cần phù hợp với thực tế: quy trình nghiệp vụ, cách tổ chức dữ liệu và vai trò người dùng phải giống cách một doanh nghiệp thực sự vận hành.

## 3. Sản phẩm nộp
Mỗi đội nộp 02 file:

| STT | Sản phẩm | Yêu cầu |
|---|---|---|
| 1 | File .dt | Bản sao lưu cơ sở dữ liệu chứa giải pháp của đội, có dữ liệu mẫu theo mục 5.5. Được xây dựng trên nền tảng 1C:Enterprise 8.3.22 trở lên. |
| 2 | File PDF thuyết minh | Trình bày giải pháp, gồm các nội dung ở mục 4. |

## 4. Nội dung bắt buộc trong file PDF
1. Doanh nghiệp và bài toán: đề tài, mô hình kinh doanh, quy mô, cơ cấu tổ chức và vấn đề quản trị mà giải pháp cần giải quyết.
2. Các đối tượng quản lý: doanh nghiệp quản lý những gì (ví dụ: nhân viên, khách hàng, hàng hóa, hợp đồng, chứng từ…) và vì sao mỗi thứ được tổ chức như vậy trong giải pháp.
3. Các quy trình nghiệp vụ: từng quy trình diễn ra từ đầu đến cuối như thế nào, ai thực hiện, trên chứng từ nào. Nên có sơ đồ hoặc mô tả từng bước.
4. Các tính năng của giải pháp: những gì người dùng làm được trên hệ thống. Nên kèm ảnh chụp màn hình.
5. Hệ thống báo cáo: mỗi báo cáo dành cho ai, trả lời câu hỏi gì.
6. Phân quyền: các vai trò người dùng và quyền của từng vai trò.
7. Kết quả: Mô tả về kết quả mà giải pháp đã giải quyết được đối với các vấn đề quản trị đã đề cập ở mục 4.1.

## 5. Yêu cầu kỹ thuật
### 5.1. Sử dụng đối tượng hợp lý
Mỗi loại dữ liệu phải được tổ chức bằng đối tượng phù hợp với bản chất của nó. Ví dụ: dùng Catalog để quản lý danh sách, dùng Document để quản lý chứng từ. Các đối tượng khác của nền tảng được sử dụng khi bài toán thực sự cần.
Giải pháp cần sử dụng ít nhất 1 Information register và 1 Accumulation register và vận dụng chính xác các đối tượng này.

### 5.2. Quy trình và tính năng đúng như mô tả
Mọi quy trình nghiệp vụ và tính năng nêu trong PDF phải có trong file .dt và hoạt động đúng như đã mô tả. Tính năng chỉ có trong PDF mà không có trong sản phẩm sẽ không được tính.

### 5.3. Hệ thống báo cáo
Giải pháp phải có đầy đủ hai nhóm báo cáo:
- Báo cáo cho nhân sự (tác nghiệp): phục vụ công việc hằng ngày của người dùng bộ phận.
- Báo cáo cho lãnh đạo (quản trị): phục vụ theo dõi, tổng hợp và ra quyết định.

### 5.4. Phân quyền người dùng
Thiết lập tối thiểu 02 vai trò:
- Quản trị viên: toàn quyền trên hệ thống.
- Người dùng bộ phận: chỉ có quyền phù hợp với công việc của bộ phận.

Số lượng vai trò được đánh giá theo mô hình bài toán: doanh nghiệp càng nhiều bộ phận, chức danh khác nhau thì càng cần phân quyền chi tiết.
Mỗi vai trò cần có ít nhất một tài khoản người dùng tương ứng trong file .dt. Các tài khoản không đặt mật khẩu để BTC đăng nhập kiểm tra.

### 5.5. Dữ liệu mẫu
Mỗi đối tượng dữ liệu trong giải pháp phải có tối thiểu 05 bản ghi mẫu, cụ thể:
- Mỗi Catalog: tối thiểu 05 phần tử.
- Mỗi Document: tối thiểu 05 chứng từ.

Dữ liệu mẫu phải đủ để các báo cáo hiển thị được kết quả có ý nghĩa.

## 6. Cách chấm điểm và lưu ý
Bài thi được tính điểm khi thực hiện được các yêu cầu kỹ thuật ở mục 5.
Bài thi có thể bị trừ điểm khi:
- Xây dựng đối tượng không phù hợp với nghiệp vụ thực tế;
- Viết mã nguồn không đúng với tài liệu của nền tảng 1C:Enterprise.

Trước khi quyết định trừ điểm, BTC sẽ trao đổi với đội thi để xác nhận và làm rõ.
