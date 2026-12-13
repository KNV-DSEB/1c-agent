# Nguồn tham khảo

Agent ưu tiên tài liệu chính thức. Khi trích cú pháp, ghi nguồn vào commit hoặc comment.

## Tài liệu chính thức của 1C
- Tham số dòng lệnh Designer (batch mode), mục Configurations and extensions, Administrator Guide 8.3.23:
  https://kb.1ci.com/1C_Enterprise_Platform/Guides/Administrator_Guides/1C_Enterprise_8.3.23_Administrator_Guide/Appendix_7._The_parameters_of_the_command_line_to_launch_1C_Enterprise/7.4._Running_Designer_in_batch_mode/7.4.4._Configurations_and_extensions/
- Tổng quan Designer batch mode (dump/restore infobase, load/save configuration, update DB, kiểm tra cú pháp):
  https://kb.1ci.com/1C_Enterprise_Platform/1C_Enterprise_Platform_Overview/Administration_tools/Designer_batch_mode/
- Administrator Guide 8.3.22 (cùng nhánh phiên bản đề yêu cầu): https://kb.1ci.com/1C_Enterprise_Platform/Guides/Administrator_Guides/1C_Enterprise_8.3.22_Administrator_Guide/
- Hướng dẫn nhập môn "Hello, 1C": https://kb.1ci.com/1C_Enterprise_Platform/Tutorials/Hello__1C/1._Introduction/About_this_tutorial
- 1C:Developer Network (bài học, bản học tập, diễn đàn): https://1c-dn.com/library/tutorials/first_application_1c_enterprise_8_training_version/
- Practical Developer Guide (sách nhập môn kinh điển, bản tiếng Nga trên ITS): https://its.1c.ru/db/pubdevguide83
- Syntax Assistant trong Designer (Help → Syntax Assistant): **nguồn sự thật cho mọi hàm BSL**.

## Công cụ cộng đồng
- BSL Language Server (lint BSL, chế độ `--analyze`): https://1c-syntax.github.io/bsl-language-server/en/
- mcp-1c (MCP server đọc metadata, chạy truy vấn, tra cú pháp BSL; cần extension + HTTP service): https://github.com/feenlace/mcp-1c
- Bài giới thiệu bộ công cụ MCP cho cấu hình 1C (Infostart): https://infostart.ru/public/2866398/
- Ví dụ tự động hóa bằng dòng lệnh (Infostart, tiếng Nga): https://infostart.ru/1c/articles/1800212/
- Bài phân tích cấu trúc XML dump (Habr): https://habr.com/en/articles/535662
- vanessa-runner / OneScript (CI cho 1C, tùy chọn; repo này dùng PowerShell thuần để ít phụ thuộc).

## Ghi chú mức độ tin cậy
- Cú pháp lệnh trong `scripts/` theo tài liệu Designer batch mode. Một số khóa phụ (ví dụ `-Format`,
  `-updateConfigDumpInfo`) có thể khác giữa các bản: nếu Designer báo "unknown parameter", xem tài liệu bản đang cài.
- Giới hạn của bản học tập chưa được xác minh trong repo này.
