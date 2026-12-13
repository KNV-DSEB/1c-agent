---
title: "THUYẾT MINH GIẢI PHÁP QUẢN TRỊ <TÊN DOANH NGHIỆP> TRÊN NỀN TẢNG 1C:ENTERPRISE"
subtitle: "Đội <Tên đội> — Cuộc thi <tên cuộc thi>"
date: "<ngày>"
---

# Hướng dẫn kiểm tra nhanh cho Ban tổ chức

- Nền tảng xây dựng: 1C:Enterprise <phiên bản, ≥ 8.3.22>.
- Khôi phục: tạo infobase trống → Designer → Administration → Load infobase → chọn file `.dt`.
- Tài khoản (không mật khẩu):

| Tài khoản | Vai trò | Bộ phận |
|---|---|---|
| Admin | Quản trị viên (FullRights) | IT |

- Kịch bản 5 phút: <các bước ngắn để thấy quy trình chính và báo cáo>.

# Doanh nghiệp và bài toán

## Giới thiệu doanh nghiệp
## Mô hình kinh doanh và quy mô
## Cơ cấu tổ chức
## Vấn đề quản trị cần giải quyết
<Bảng VD1..VDn từ docs/design/business-spec.md>

# Các đối tượng quản lý

<Cho từng nhóm: đối tượng 1C nào, thuộc tính chính, vì sao chọn Catalog/Document/Register/Enum. Nguồn: docs/design/metadata-plan.md>

## Danh mục (Catalog)
## Chứng từ (Document)
## Thanh ghi thông tin (Information register)
## Thanh ghi tích lũy (Accumulation register)
## Đối tượng khác

# Các quy trình nghiệp vụ

<Mỗi quy trình: bảng bước — ai — chứng từ — ghi sổ; sơ đồ; điều kiện kiểm soát. Nguồn: docs/design/processes.md>

# Các tính năng của giải pháp

<Theo từng bộ phận, mỗi tính năng có ảnh: ![Hình x. ...](screenshots/xx.png)>

# Hệ thống báo cáo

## Báo cáo tác nghiệp (cho nhân sự)
| Báo cáo | Dành cho | Trả lời câu hỏi |
|---|---|---|

## Báo cáo quản trị (cho lãnh đạo)
| Báo cáo | Dành cho | Trả lời câu hỏi |
|---|---|---|

# Phân quyền

<Ma trận quyền và danh sách tài khoản. Nguồn: docs/design/roles-matrix.md>

# Kết quả

| Vấn đề (mục 1) | Giải pháp trong hệ thống | Bằng chứng (tính năng/báo cáo, hình) |
|---|---|---|
| VD1 | | |
