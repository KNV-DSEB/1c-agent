# Checklist chấm điểm (bám mục 4, 5, 6 của đề)

Đánh dấu `[x]` khi đã **kiểm chứng trên infobase build từ số 0** (không phải chỉ có trong thiết kế).
Cột "Cách kiểm" cho biết lệnh hoặc thao tác để kiểm.

## A. Sản phẩm nộp (mục 3)

| # | Yêu cầu | Cách kiểm | Đạt |
|---|---|---|---|
| A1 | File `.dt` khôi phục được trên nền tảng 8.3.22+ | `scripts/dump-dt.ps1` rồi thử `/RestoreIB` vào IB trống (`scripts/verify-dt.ps1`) | [ ] |
| A2 | Ghi rõ phiên bản nền tảng đã dùng (≥ 8.3.22) | `00-check-env.ps1` in phiên bản; ghi vào PDF mục 1 | [ ] |
| A3 | File PDF thuyết minh | `scripts/export-pdf.ps1` → `dist/*.pdf` | [ ] |

## B. Đối tượng (mục 5.1)

| # | Yêu cầu | Cách kiểm | Đạt |
|---|---|---|---|
| B1 | Danh sách dùng Catalog, chứng từ dùng Document | Đọc `docs/design/metadata-plan.md`, mỗi đối tượng có lý do | [ ] |
| B2 | ≥ 1 Information register, dùng đúng bản chất (giá trị theo thời gian/theo chiều, không phải số dư) | `check_solution.py` + review | [ ] |
| B3 | ≥ 1 Accumulation register, dùng đúng (Balance cho tồn/công nợ, Turnovers cho doanh số), có chứng từ ghi sổ | `check_solution.py` + review | [ ] |
| B4 | Register có ghi sổ bởi chứng từ (Recorder) khi nghiệp vụ là phát sinh | `RegisterRecords` trong ObjectModule | [ ] |
| B5 | Enum cho danh sách cố định; Constant cho thiết lập chung (nếu cần) | review | [ ] |
| B6 | Không có đối tượng "cho có" (mỗi đối tượng được dùng trong quy trình hoặc báo cáo) | `check_solution.py` cảnh báo đối tượng không được tham chiếu | [ ] |

## C. Quy trình và tính năng (mục 5.2)

| # | Yêu cầu | Cách kiểm | Đạt |
|---|---|---|---|
| C1 | Mỗi quy trình trong PDF có trong `.dt`, chạy được từ đầu đến cuối | Kịch bản thử trong `docs/design/test-scenarios.md`, chạy tay bằng từng user | [ ] |
| C2 | Mỗi tính năng trong PDF có ảnh chụp từ `.dt` thật | `report/screenshots/` | [ ] |
| C3 | Ghi sổ/hủy ghi sổ chứng từ chạy đúng, kiểm soát lỗi (ví dụ không xuất quá tồn) | thử tay + log | [ ] |
| C4 | `CheckModules` và `CheckConfig` không lỗi | `scripts/check-config.ps1` | [ ] |
| C5 | BSL LS không có lỗi mức Error | `scripts/lint-bsl.ps1` | [ ] |

## D. Báo cáo (mục 5.3)

| # | Yêu cầu | Cách kiểm | Đạt |
|---|---|---|---|
| D1 | ≥ 1 báo cáo **tác nghiệp** cho nhân sự bộ phận (mỗi bộ phận chính nên có 1) | `docs/design/reports-plan.md` | [ ] |
| D2 | ≥ 1 báo cáo **quản trị** cho lãnh đạo (tổng hợp, xu hướng, so sánh) | `docs/design/reports-plan.md` | [ ] |
| D3 | Mỗi báo cáo ghi rõ: dành cho ai, trả lời câu hỏi gì | PDF mục 5 | [ ] |
| D4 | Báo cáo hiện kết quả có ý nghĩa trên dữ liệu mẫu (không trống, có so sánh) | mở từng báo cáo bằng user tương ứng | [ ] |
| D5 | Báo cáo được gắn vào subsystem/vai trò đúng người dùng | review roles | [ ] |

## E. Phân quyền (mục 5.4)

| # | Yêu cầu | Cách kiểm | Đạt |
|---|---|---|---|
| E1 | Vai trò Quản trị viên toàn quyền (có quyền Administration) | `Roles/FullRights` | [ ] |
| E2 | ≥ 1 vai trò bộ phận, quyền vừa đủ cho công việc | `docs/design/roles-matrix.md` | [ ] |
| E3 | Số vai trò tương xứng số bộ phận/chức danh trong mô hình | review | [ ] |
| E4 | Mỗi vai trò có ≥ 1 tài khoản, **không mật khẩu**, hiển thị trong danh sách chọn | `RecordCounts` in ra danh sách user | [ ] |
| E5 | Đăng nhập bằng từng tài khoản: chỉ thấy đúng phần việc | thử tay | [ ] |

## F. Dữ liệu mẫu (mục 5.5)

| # | Yêu cầu | Cách kiểm | Đạt |
|---|---|---|---|
| F1 | Mỗi Catalog ≥ 5 phần tử | `dist/logs/record-counts.txt` | [ ] |
| F2 | Mỗi Document ≥ 5 chứng từ (đã ghi sổ nếu là chứng từ ghi sổ) | `dist/logs/record-counts.txt` | [ ] |
| F3 | Information register / Accumulation register có bản ghi | `dist/logs/record-counts.txt` | [ ] |
| F4 | Dữ liệu trải theo thời gian, nhiều đối tượng, để báo cáo có xu hướng và so sánh | review | [ ] |
| F5 | Dữ liệu tiếng Việt, sát thực tế (tên, giá, số lượng hợp lý) | review | [ ] |

## G. PDF thuyết minh (mục 4) — đủ 7 phần

| # | Phần | Nguồn trong repo | Đạt |
|---|---|---|---|
| G1 | 4.1 Doanh nghiệp và bài toán | `docs/design/business-spec.md` | [ ] |
| G2 | 4.2 Đối tượng quản lý + vì sao tổ chức như vậy | `docs/design/metadata-plan.md` | [ ] |
| G3 | 4.3 Quy trình nghiệp vụ: từng bước, ai làm, chứng từ nào, có sơ đồ | `docs/design/processes.md` | [ ] |
| G4 | 4.4 Tính năng + ảnh chụp màn hình | `report/screenshots/` | [ ] |
| G5 | 4.5 Hệ thống báo cáo: cho ai, trả lời câu hỏi gì | `docs/design/reports-plan.md` | [ ] |
| G6 | 4.6 Phân quyền | `docs/design/roles-matrix.md` | [ ] |
| G7 | 4.7 Kết quả, đối chiếu từng vấn đề ở 4.1 | bảng "vấn đề → tính năng/báo cáo giải quyết" | [ ] |

## H. Rủi ro trừ điểm (mục 6)

- [ ] Không có đối tượng sai bản chất (ví dụ: dùng Catalog để lưu phiếu thu; dùng Information register để tính tồn kho).
- [ ] Không có code dùng hàm không có trong tài liệu nền tảng; không gọi DB ở client.
- [ ] Đội giải thích được mọi lựa chọn (BTC sẽ hỏi lại trước khi trừ điểm): mỗi lựa chọn có lý do trong `metadata-plan.md`.
