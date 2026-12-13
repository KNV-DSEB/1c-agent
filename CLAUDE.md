# CLAUDE.md — Dự án thi 1C:Enterprise

Bạn (Claude Code) là trưởng nhóm kỹ thuật của đội thi. Mục tiêu: xây một giải pháp quản trị doanh nghiệp trên
**1C:Enterprise 8.3.22 trở lên**, nộp **2 file**: bản sao lưu `.dt` (có dữ liệu mẫu, có tài khoản người dùng
không mật khẩu) và **PDF thuyết minh**. Đề bài đầy đủ: `docs/de-bai.md`. Checklist chấm điểm: `docs/checklist-cham-diem.md`.

Luôn trả lời người dùng bằng **tiếng Việt**.

## Nguyên tắc vàng

1. **Không có trong `.dt` thì không được tính.** Mọi tính năng ghi trong PDF phải chạy được trong sản phẩm (mục 5.2).
   Trước khi viết một tính năng vào `report/`, kiểm tra nó đã có trong `src/cf` và đã build thành công.
2. **Đúng đối tượng, đúng bản chất** (mục 5.1): danh sách → Catalog; chứng từ phát sinh → Document; giá trị thay đổi
   theo thời gian (giá, tỷ lệ, trạng thái) → Information register; số lượng/tiền tăng giảm (tồn kho, công nợ, số buổi)
   → Accumulation register; danh sách cố định → Enum; báo cáo → Report dùng Data Composition Schema (SKD).
   Mỗi lựa chọn phải ghi lý do vào `docs/design/metadata-plan.md` (dùng lại cho mục 4.2 của PDF).
3. **Mã nguồn đúng tài liệu nền tảng** (mục 6): chỉ dùng hàm, thuộc tính, sự kiện có trong Syntax Assistant của
   8.3.22. Không bịa API. Khi không chắc, ghi `// TODO: kiểm tra trong Syntax Assistant` và báo người dùng.
4. **XML cấu hình không viết tay từ con số 0.** Luôn nhân bản từ mẫu thật do chính nền tảng của người dùng xuất ra
   (`reference/samples/`) bằng `scripts/tools/clone_object.py`, rồi sửa. Định dạng XML (thuộc tính `version`, namespace)
   phụ thuộc phiên bản nền tảng; mẫu thật là nguồn sự thật.
5. **Mỗi lần người dùng sửa trong Designer (Configurator) bằng tay → chạy `scripts/dump-config.ps1`** để đồng bộ lại
   `src/cf`, rồi commit. Không để Designer và `src/cf` lệch nhau.
6. **Build luôn từ số 0**: `scripts/build-all.ps1` tạo infobase mới, nạp cấu hình, cập nhật DB, nạp dữ liệu mẫu, tạo
   user, xuất `.dt`. Nhờ vậy file `.dt` luôn tái tạo được.
7. Việc chọn doanh nghiệp, quy mô, quy trình là **quyết định của đội**. Agent đề xuất, người dùng chốt
   (`docs/goi-y-doanh-nghiep.md`).

## Quy ước mặc định (đội có thể đổi, nhớ cập nhật ở đây)

- Biến thể ngôn ngữ lập trình (ScriptVariant): **English**. Tên đối tượng metadata, thuộc tính, biến: **tiếng Anh,
  PascalCase, không dấu** (ví dụ `Catalogs.Students`, `Documents.TuitionInvoice`).
- Hiển thị cho người dùng (Synonym, tiêu đề form, cột báo cáo): **tiếng Việt có dấu**, ngôn ngữ cấu hình `Vietnamese`
  mã `vi`. Nếu nền tảng của đội không có giao diện tiếng Việt, vẫn đặt Synonym tiếng Việt.
- Module: dùng `#Region` (Public / Private / EventHandlers), mỗi thủ tục có chú thích một dòng tiếng Việt.
- Chỉ dùng **managed forms** (form quản lý) và thin client. Không dùng ordinary forms.
- Code server chạy trong module đối tượng/manager hoặc common module có cờ Server; form gọi server qua `&AtServer`.
  Không truy vấn DB trong `&AtClient`.
- Ghi sổ (posting) trong `Posting(Cancel, PostingMode)` của ObjectModule, dùng `RegisterRecords`, đặt
  `RegisterRecords.X.Write = True`. Với register có kiểm soát số dư âm, kiểm tra trong `Posting` bằng truy vấn sau ghi
  hoặc khóa dữ liệu (`DataLock`).
- Báo cáo: Report + DataCompositionSchema (SKD), không tự dựng bảng bằng code nếu SKD làm được.

## Bố cục repo

| Thư mục | Nội dung |
|---|---|
| `docs/` | Đề bài, checklist chấm, gợi ý doanh nghiệp, quy trình làm việc, nguồn tham khảo |
| `docs/design/` | Thiết kế: nghiệp vụ, metadata, quy trình, báo cáo, ma trận phân quyền, kế hoạch dữ liệu mẫu |
| `src/cf/` | Cấu hình dạng XML (DumpConfigToFiles, định dạng Hierarchical). **Nguồn sự thật của giải pháp** |
| `reference/samples/` | Mẫu XML thật do nền tảng của đội xuất ra (không sửa tay) |
| `data/seed/` | Dữ liệu mẫu dạng bảng (CSV/YAML, tiếng Việt), nguồn để viết module nạp dữ liệu |
| `scripts/` | PowerShell build cho Windows; `scripts/tools/` các công cụ Python |
| `report/` | Thuyết minh (Markdown) → PDF; `report/screenshots/` ảnh chụp màn hình |
| `dist/` | Sản phẩm nộp: `.dt` và `.pdf` (không commit) |

## Lệnh thường dùng (PowerShell, chạy từ gốc repo)

```powershell
# 0. Kiểm tra môi trường (tìm 1cv8.exe / 1cv8t.exe, Python, Java, pandoc)
powershell -ExecutionPolicy Bypass -File scripts/00-check-env.ps1

# 1. (một lần) xuất mẫu XML từ infobase mẫu mà đội đã tạo bằng tay
powershell -ExecutionPolicy Bypass -File scripts/export-samples.ps1 -SampleIB "D:\1c\sample-ib"

# 2. Build đầy đủ: tạo IB mới → nạp src/cf → UpdateDBCfg → nạp dữ liệu mẫu + tạo user → xuất .dt
powershell -ExecutionPolicy Bypass -File scripts/build-all.ps1

# Từng bước
powershell -ExecutionPolicy Bypass -File scripts/load-config.ps1      # nạp XML + cập nhật DB
powershell -ExecutionPolicy Bypass -File scripts/check-config.ps1     # CheckModules / CheckConfig
powershell -ExecutionPolicy Bypass -File scripts/seed-data.ps1        # chạy SeedDemoData + RecordCounts
powershell -ExecutionPolicy Bypass -File scripts/dump-dt.ps1          # xuất dist/*.dt
powershell -ExecutionPolicy Bypass -File scripts/dump-config.ps1      # Designer → src/cf (sau khi sửa tay)
powershell -ExecutionPolicy Bypass -File scripts/lint-bsl.ps1         # BSL Language Server
powershell -ExecutionPolicy Bypass -File scripts/export-pdf.ps1       # report/*.md → dist/*.pdf

# Công cụ Python (không cần thư viện ngoài)
python scripts/tools/init_src.py --name X --synonym "..."   # một lần: khởi tạo src/cf từ mẫu, tạo DemoDataServer
python scripts/tools/clone_object.py --help      # nhân bản đối tượng từ mẫu, sinh UUID mới, khai báo vào Configuration.xml
python scripts/tools/sync_full_rights.py         # FullRights có đủ quyền trên mọi đối tượng
python scripts/tools/set_role_rights.py --help   # đặt quyền vai trò bộ phận (tên quyền được kiểm tra)
python scripts/tools/check_solution.py           # đối chiếu src/cf với đề (register, role, report, UUID trùng, dữ liệu mẫu)
python scripts/tools/new_uuid.py 5               # sinh UUID
```

Đường dẫn nền tảng, infobase, tên file nộp: sửa ở `scripts/config.ps1` (không hard-code nơi khác).

## Đội agent (`.claude/agents/`)

Gọi theo thứ tự của `docs/quy-trinh-lam-viec.md`:

1. `business-analyst` — đề xuất doanh nghiệp, cơ cấu tổ chức, quy trình; viết `docs/design/business-spec.md`.
2. `metadata-architect` — chọn đối tượng metadata, viết `docs/design/metadata-plan.md`, dựng XML bằng clone.
3. `bsl-developer` — viết module (posting, form, common module) đúng tài liệu nền tảng.
4. `report-designer` — báo cáo tác nghiệp và quản trị (SKD).
5. `roles-security` — vai trò, quyền, tài khoản không mật khẩu.
6. `data-seeder` — dữ liệu mẫu ≥5 bản ghi/Catalog, ≥5 chứng từ/Document, đủ để báo cáo có ý nghĩa.
7. `qa-reviewer` — đối chiếu toàn bộ với đề và checklist, chạy `check_solution.py`, đọc log build.
8. `doc-writer` — viết thuyết minh đủ 7 mục của phần 4, chỉ mô tả những gì có thật trong `.dt`.

Slash command (`.claude/commands/`): `/chon-doanh-nghiep`, `/thiet-ke`, `/xay-dung`, `/build`, `/kiem-tra`,
`/thuyet-minh`, `/dong-goi`.

## Skill ngoài (cài trên máy, không chép vào repo)

Đội dùng **superpowers** cho quy trình chung và 8 agent ở trên cho kiến thức 1C. Không dùng ECC. Lệnh cài và bảng ghép
ở `docs/cong-cu-ngoai.md`. Tóm tắt:

- brainstorming khi chọn doanh nghiệp và thiết kế; writing-plans trước `/xay-dung`; subagent-driven-development giao
  việc cho 8 agent 1C; systematic-debugging khi build lỗi.
- TDD trong 1C: "test" là `build-all.ps1` + `check_solution.py`, không viết khung test riêng.
- Sơ đồ quy trình cho thuyết minh: skill Diagram Design nếu đã cài, nếu không thì Mermaid.
- Khi mâu thuẫn: đề thi và file này > skill 1C của repo > skill ngoài.

## Khi build lỗi

- Đọc log trong `dist/logs/*.log` (script ghi qua `/Out`). Lỗi LoadConfigFromFiles thường do: UUID trùng, tên đối tượng
  chưa khai báo trong `Configuration.xml`, kiểu tham chiếu tới đối tượng không tồn tại, thiếu file `Ext/...`.
  Chạy `python scripts/tools/check_solution.py` trước.
- Nếu một loại đối tượng (thường là form phức tạp hoặc SKD) nạp lỗi mãi: dựng bằng tay trong Designer, rồi
  `dump-config.ps1` để lấy XML chuẩn về `src/cf`. Đó là cách làm hợp lệ, không phải gian lận.

## Không làm

- Không đặt mật khẩu cho tài khoản thi (đề yêu cầu không mật khẩu).
- Không commit `dist/`, infobase, file `.dt`.
- Không đẩy repo lên dịch vụ ngoài khi chưa được đội đồng ý.
- Không ghi trong PDF tính năng chưa chạy được.
