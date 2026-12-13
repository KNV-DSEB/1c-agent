# Kế hoạch metadata (→ PDF mục 4.2) — mỗi dòng phải có LÝ DO

Quy tắc chọn loại đối tượng: xem `.claude/agents/metadata-architect.md`.

## Catalog
| Tên kỹ thuật | Synonym (vi) | Phân cấp | Thuộc tính chính | Tabular section | Vì sao là Catalog |
|---|---|---|---|---|---|

## Enum
| Tên | Synonym | Giá trị | Vì sao là Enum |
|---|---|---|---|

## Document
| Tên | Synonym | Thuộc tính đầu | Tabular section | Ghi sổ vào | Tạo dựa trên | Vì sao là Document |
|---|---|---|---|---|---|---|

## Information register
| Tên | Synonym | Periodicity | Write mode (Independent/Recorder) | Dimension | Resource | Vì sao là Information register |
|---|---|---|---|---|---|---|

## Accumulation register
| Tên | Synonym | Loại (Balance/Turnovers) | Dimension | Resource | Chứng từ ghi sổ (+/-) | Vì sao |
|---|---|---|---|---|---|---|

## Khác (Constant, CommonModule, DataProcessor, Subsystem, DocumentJournal…)
| Loại | Tên | Mục đích |
|---|---|---|
| CommonModule | DemoDataServer | Nạp dữ liệu mẫu, tạo user (chạy khi build) |
| CommonModule | ServiceServer | Hàm dùng chung phía server |
| Role | FullRights | Quản trị viên |

## Subsystem (giao diện theo bộ phận)
| Subsystem | Đối tượng hiển thị | Vai trò thấy |
|---|---|---|
