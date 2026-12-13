# data/seed — dữ liệu mẫu

Mỗi file CSV (UTF-8, phân cách dấu phẩy, dòng đầu là tiêu đề) là nguồn để agent `data-seeder` viết code trong
`src/cf/CommonModules/DemoDataServer/Ext/Module.bsl`. Đặt tên file theo đối tượng: `Catalog.Students.csv`,
`Document.TuitionInvoice.csv`, `InformationRegister.TuitionPrices.csv`...

Yêu cầu đề (mục 5.5): mỗi Catalog ≥ 5 phần tử, mỗi Document ≥ 5 chứng từ, đủ để báo cáo có ý nghĩa.
Build kiểm tra bằng `dist/logs/record-counts.txt`.
