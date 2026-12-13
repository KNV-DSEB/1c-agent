# Cài 1C:Enterprise và chuẩn bị mẫu XML

## 1. Chọn bản nền tảng

Đề yêu cầu **8.3.22 trở lên**. Có ba nguồn thường gặp:

1. **Bản do BTC cung cấp** (nếu có): ưu tiên, vì BTC sẽ mở `.dt` bằng bản tương đương. Hỏi BTC phiên bản chính xác.
2. **Bản học tập (training version) miễn phí** của 1C: tải từ 1C:Developer Network (https://1c-dn.com, mục Developer
   tools / Free trial) hoặc trang tải bản học tập của 1C. Bản học tập cài vào `C:\Program Files\1cv8t\` và chạy file
   `1cv8t.exe`.
   - Bản học tập có giới hạn (số bản ghi, chế độ chạy, một số chức năng quản trị). Mình **chưa xác minh được** danh sách
     giới hạn của bản mới nhất và việc bản này có cho chạy Designer ở chế độ dòng lệnh và xuất `.dt` hay không.
     Chạy `scripts/00-check-env.ps1` để thử thực tế. Nếu dòng lệnh bị chặn, vẫn làm được bằng tay:
     Configurator → Administration → Load configuration from files / Dump infobase.
   - Kiểm tra số phiên bản sau khi cài phải ≥ 8.3.22.
3. **Bản thương mại** (công ty/trường có license).

## 2. Cài đặt

1. Cài nền tảng (chọn thành phần 1C:Enterprise + Designer; ngôn ngữ giao diện có thể chọn English/Vietnamese nếu có).
2. Mở `scripts/config.ps1`, kiểm tra `$Platform` (để trống thì script tự tìm bản mới nhất trong `Program Files\1cv8*`).
3. Chạy: `powershell -ExecutionPolicy Bypass -File scripts/00-check-env.ps1`

## 3. Tạo infobase mẫu và xuất mẫu XML (làm một lần, ~20 phút)

Agent cần mẫu XML **thật** của chính phiên bản bạn cài để nhân bản, vì định dạng XML thay đổi theo phiên bản.

1. Tạo infobase trống dạng file, ví dụ `D:\1c\sample-ib` (1C Launcher → Add → Create new infobase → without configuration).
2. Mở bằng Designer. Trong cây cấu hình, tạo bằng tay đúng các đối tượng sau (tên chính xác, viết liền):

| Loại | Tên | Gợi ý cấu hình |
|---|---|---|
| Configuration | `SampleConfig` | Properties: Script variant = English; Default run mode = Managed application; thêm Language `Vietnamese` (code `vi`) và đặt làm Default language |
| Subsystem | `SampleSubsystem` | Synonym "Phân hệ mẫu" |
| Catalog | `SampleCatalog` | 1 thuộc tính String `SampleAttr`, 1 tabular section `SampleTable` có 1 cột Number; tạo form item + list form (Form wizard) |
| Catalog | `SampleHierCatalog` | Hierarchical = true (nhóm và phần tử) |
| Enum | `SampleEnum` | 2 giá trị `Value1`, `Value2` |
| Document | `SampleDocument` | thuộc tính tham chiếu `CatalogRef.SampleCatalog`; tabular section `Items` có cột tham chiếu + Number(15,2); Posting = Allow; Register records: hai register dưới; tạo form + đoạn `Posting` bằng Register records wizard |
| InformationRegister | `SampleInfoRegister` | Periodicity = Day; dimension `Item` (CatalogRef.SampleCatalog); resource `Price` Number(15,2) |
| AccumulationRegister | `SampleAccumRegister` | Register type = Balance; dimension `Item`; resource `Quantity` Number(15,3) |
| AccumulationRegister | `SampleTurnoverRegister` | Register type = Turnovers; dimension `Item`; resource `Amount` |
| Report | `SampleReport` | Main data composition schema có 1 query đọc `SampleAccumRegister.Balance`, 1 setting dạng bảng |
| CommonModule | `SampleCommonModule` | Server = true, Server call = true; 1 hàm rỗng |
| Role | `SampleRole` | Ở cấp cấu hình tích: Thin client, Main window mode normal, Output, Save user data (để user bộ phận mở được ứng dụng); cho Read/View trên SampleCatalog, Read/Insert/Posting trên SampleDocument |
| Role | `FullRights` | Đặt **Set rights for new objects** và tích tất cả quyền, gồm Administration |
| Constant | `SampleConstant` | String |
| DataProcessor | `SampleDataProcessor` | 1 form với 1 nút |

3. Lưu cấu hình (F7 Update database configuration).
4. Xuất mẫu: `powershell -ExecutionPolicy Bypass -File scripts/export-samples.ps1 -SampleIB "D:\1c\sample-ib"`
   → tạo `reference/samples/cf/`. Commit thư mục này.

Từ giờ agent nhân bản các mẫu này cho đối tượng thật của giải pháp.

## 4. Công cụ phụ trợ (khuyến nghị)

- **Python 3.10+** (cho `scripts/tools/`).
- **Git** (repo đã `git init`).
- **Java 17+** và **BSL Language Server** (`bsl-language-server.jar` từ
  https://github.com/1c-syntax/bsl-language-server/releases/latest, đặt vào `tools/`) để lint BSL.
- **pandoc** (https://pandoc.org) + Microsoft Word hoặc LibreOffice để xuất PDF.
- VS Code + extension "Language 1C (BSL)" để đọc code dễ hơn (tùy chọn).
- Tùy chọn nâng cao: MCP server `mcp-1c` (https://github.com/feenlace/mcp-1c) cho phép agent đọc metadata và chạy truy
  vấn trên infobase đang chạy. Cần cài extension vào infobase và publish HTTP service qua IIS/Apache, nên chỉ làm khi đã
  quen. Mẫu cấu hình ở `.mcp.json.example`.
