# Repo AI agent cho cuộc thi 1C:Enterprise

Repo này để mở bằng **Claude Code** và cùng đội agent xây giải pháp quản trị trên **1C:Enterprise 8.3.22+**, ra hai
file nộp: `.dt` (có dữ liệu mẫu, tài khoản không mật khẩu) và PDF thuyết minh. Hướng dẫn cho agent nằm ở `CLAUDE.md`.

## Bắt đầu (Windows)

1. **Giải nén** repo, ví dụ vào `D:\1c-agent`. Repo đã `git init` sẵn.
2. **Cài phần mềm**
   - Nền tảng 1C:Enterprise ≥ 8.3.22 (bản BTC cấp, bản học tập miễn phí hoặc bản thương mại): xem `docs/cai-dat-1c.md`.
   - Python 3.10+, Git, pandoc. Tùy chọn: Java 17+ và `bsl-language-server.jar` (đặt vào `tools/`).
3. **Kiểm tra môi trường** trong PowerShell tại thư mục repo:
   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts/00-check-env.ps1
   ```
4. **Tạo mẫu XML một lần** (~20 phút, làm tay trong Designer): `docs/cai-dat-1c.md` mục 3, rồi
   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts/export-samples.ps1 -SampleIB "D:\1c\sample-ib"
   ```
5. **Mở Claude Code** tại thư mục repo (`cd D:\1c-agent` rồi `claude`, hoặc mở thư mục trong VS Code có Claude Code).
   Lần đầu, cài superpowers (và skill sơ đồ nếu muốn) theo `docs/cong-cu-ngoai.md`.
6. **Làm theo các lệnh** (gõ trong Claude Code):
   | Lệnh | Việc |
   |---|---|
   | `/chon-doanh-nghiep` | so sánh 3 gợi ý trong `docs/goi-y-doanh-nghiep.md`, đội chốt |
   | `/thiet-ke` | metadata, báo cáo, phân quyền, dữ liệu mẫu |
   | `/xay-dung QT1` | dựng một quy trình trọn vẹn trong `src/cf`, build đến khi xanh |
   | `/build` | build từ số 0 ra `dist/*.dt` |
   | `/kiem-tra` | đối chiếu với đề và `docs/checklist-cham-diem.md` |
   | `/thuyet-minh` | viết `report/thuyet-minh.md`, xuất PDF |
   | `/dong-goi` | build, khôi phục thử `.dt`, xuất PDF lần cuối |

## Cách repo hoạt động

```
Thiết kế (docs/design) → XML + BSL (src/cf) → build-all.ps1:
   tạo infobase mới → LoadConfigFromFiles + UpdateDBCfg → CheckModules/CheckConfig
   → chạy 1C với /C SeedDemoData (nạp dữ liệu mẫu, tạo user, đếm bản ghi) → DumpIB ra dist/*.dt
```

- Cấu hình được giữ dạng XML trong git, nên agent đọc/sửa được và mỗi lần build đều tái tạo `.dt` từ số 0.
- XML không viết tay từ đầu: agent nhân bản từ mẫu do chính nền tảng của bạn xuất ra (`scripts/tools/clone_object.py`),
  nên khớp định dạng phiên bản bạn cài.
- Khi một phần quá khó viết bằng XML (form phức tạp, sơ đồ báo cáo SKD), cứ dựng bằng Designer rồi chạy
  `scripts/dump-config.ps1` để đưa về `src/cf`.

## Những việc chỉ bạn làm được

Cài 1C và tạo mẫu XML lần đầu, chụp màn hình cho PDF, đăng nhập thử từng tài khoản, chốt doanh nghiệp và nộp bài.

## Lưu ý

- Script PowerShell chỉ thao tác trong thư mục repo (`dist/`), không gửi gì ra ngoài.
- Chưa xác minh được bản học tập 1C có cho chạy Designer bằng dòng lệnh và xuất `.dt` hay không: `00-check-env.ps1` sẽ
  thử. Nếu không, các bước vẫn làm được bằng menu trong Designer.
- Các script chưa được chạy trên máy Windows có 1C (repo được dựng ở môi trường không có 1C). Lần build đầu có thể cần
  chỉnh nhỏ: dán lỗi trong `dist/logs/` cho Claude Code để sửa.
