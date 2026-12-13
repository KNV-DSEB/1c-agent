# src/cf — cấu hình 1C dạng XML (nguồn sự thật)

Tạo lần đầu: `python scripts/tools/init_src.py --name <TenCauHinh> --synonym "<Tên tiếng Việt>"` (cần `reference/samples/cf`).
Định dạng: Designer `/DumpConfigToFiles -Format Hierarchical`. Quy tắc: `.claude/skills/1c-metadata-xml/SKILL.md`.
Sau khi sửa trong Designer: `scripts/dump-config.ps1`.
