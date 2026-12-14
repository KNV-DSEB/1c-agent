"""Đảm bảo vai trò Quản trị viên (mặc định FullRights) có đủ quyền trên MỌI đối tượng trong src/cf.

Khuôn quyền theo từng loại đối tượng được lấy từ Role FullRights trong reference/samples/cf (đã tích hết quyền
bằng Designer), nên tên quyền luôn đúng với phiên bản nền tảng.

  python scripts/tools/sync_full_rights.py [--role FullRights]
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import md_common as mc  # noqa: E402


def rights_templates(role: str = "FullRights") -> dict[str, str]:
    """{Loại: khối <object> mẫu với tên đối tượng mẫu thay bằng {NAME}}; loại "Configuration" là quyền cấp cấu hình"""
    path = mc.SAMPLES / "Roles" / role / "Ext" / "Rights.xml"
    if not path.exists():
        raise SystemExit(f"Không thấy {path}. Mẫu cần có Role {role} tích toàn bộ quyền.")
    text, _ = mc.read_text(path)
    out: dict[str, str] = {}
    for m in mc.RIGHTS_OBJ_RE.finditer(text):
        full = m.group("n").strip()
        parts = full.split(".")
        if len(parts) != 2:
            continue  # bỏ quyền cấp thuộc tính/bảng con
        md_type, name = parts
        if md_type in out:
            continue
        out[md_type] = m.group(0).replace(f"<name>{full}</name>", "<name>{NAME}</name>", 1)
    return out


def ensure_block(rights_path: Path, full_name: str, block: str) -> bool:
    text, bom = mc.read_text(rights_path)
    existing = {m.group("n").strip(): m for m in mc.RIGHTS_OBJ_RE.finditer(text)}
    if full_name in existing:
        m = existing[full_name]
        text = text[: m.start()] + block + text[m.end():]
        mc.write_text(rights_path, text, bom)
        return False
    idx = text.rfind("</Rights>")
    if idx < 0:
        raise SystemExit(f"{rights_path} không có </Rights>")
    if not block.endswith("\n"):
        block += "\r\n"
    text = text[:idx] + block + text[idx:]
    mc.write_text(rights_path, text, bom)
    return True


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--role", default="FullRights")
    a = ap.parse_args()
    templates = rights_templates("FullRights")
    rights = mc.SRC / "Roles" / a.role / "Ext" / "Rights.xml"
    if not rights.exists():
        raise SystemExit(f"Không thấy {rights}")
    added = 0
    for md_type, name in mc.config_child_objects(mc.SRC):
        tpl = templates.get(md_type)
        if not tpl:
            continue
        if ensure_block(rights, f"{md_type}.{name}", tpl.replace("{NAME}", f"{md_type}.{name}")):
            added += 1
    print(f"Role {a.role}: thêm {added} khối quyền; các loại có khuôn: {', '.join(sorted(templates))}")


if __name__ == "__main__":
    main()
