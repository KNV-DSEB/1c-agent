"""Đặt quyền của một vai trò trên một đối tượng (ghi vào src/cf/Roles/<Role>/Ext/Rights.xml).

Tên quyền được kiểm tra với khuôn của Role FullRights trong mẫu, nên không thể gõ nhầm tên quyền.

  python scripts/tools/set_role_rights.py --role Accountant --object Document.TuitionInvoice --rights Read,View,Insert,Update,Posting,InteractivePosting
  python scripts/tools/set_role_rights.py --role Accountant --object Catalog.Students --rights Read,View
  python scripts/tools/set_role_rights.py --role Accountant --list-rights Document
  python scripts/tools/set_role_rights.py --role Accountant --object Configuration --rights ThinClient,Output,SaveUserData
  python scripts/tools/set_role_rights.py --role Accountant --list-rights Configuration   # quyền cấp cấu hình
  python scripts/tools/set_role_rights.py --role Accountant --reset     # xóa mọi quyền đối tượng (giữ quyền cấp cấu hình)
"""
from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import md_common as mc  # noqa: E402
from sync_full_rights import ensure_block, rights_templates  # noqa: E402

RIGHT_RE = re.compile(r"[ \t]*<right>\s*<name>(?P<n>[^<]+)</name>\s*<value>(?P<v>[^<]+)</value>.*?</right>\r*\n?", re.S)


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--role", required=True)
    ap.add_argument("--object", help="Ví dụ Catalog.Students; Configuration = quyền cấp cấu hình")
    ap.add_argument("--rights", help="Danh sách quyền, phân cách bằng dấu phẩy")
    ap.add_argument("--list-rights", metavar="TYPE", help="In các quyền hợp lệ của một loại đối tượng")
    ap.add_argument("--reset", action="store_true")
    a = ap.parse_args()

    templates = rights_templates("FullRights")
    if a.list_rights:
        tpl = templates.get(a.list_rights)
        if not tpl:
            raise SystemExit(f"Mẫu FullRights không có khuôn cho loại {a.list_rights}")
        print(", ".join(m.group("n") for m in RIGHT_RE.finditer(tpl)))
        return

    path = mc.SRC / "Roles" / a.role / "Ext" / "Rights.xml"
    if not path.exists():
        raise SystemExit(f"Không thấy {path}. Tạo role trước: clone_object.py --type Role --sample SampleRole --name {a.role}")

    if a.reset:
        text, bom = mc.read_text(path)
        text = mc.RIGHTS_OBJ_RE.sub(lambda m: m.group(0) if m.group("n").startswith("Configuration.") else "", text)
        mc.write_text(path, text, bom)
        print(f"Đã xóa quyền đối tượng của {a.role} (giữ quyền cấp cấu hình).")
        if not a.object:
            return

    if not (a.object and a.rights):
        raise SystemExit("Cần --object và --rights")
    md_type = a.object.split(".")[0]
    tpl = templates.get(md_type)
    if not tpl:
        raise SystemExit(f"Mẫu FullRights không có khuôn cho loại {md_type}")
    if a.object == "Configuration":
        cfg_name = mc.config_name(mc.SRC)
        if not cfg_name:
            raise SystemExit("Không đọc được tên cấu hình từ src/cf/Configuration.xml; chạy init_src.py trước")
        a.object = f"Configuration.{cfg_name}"  # khối quyền cấp cấu hình mang tên cấu hình
    elif md_type == "Configuration" or "." not in a.object:
        raise SystemExit(f"Tên đối tượng '{a.object}' không hợp lệ; quyền cấp cấu hình dùng --object Configuration")
    elif (md_type, a.object.split(".", 1)[1]) not in mc.config_child_objects(mc.SRC):
        raise SystemExit(f"{a.object} chưa khai báo trong src/cf/Configuration.xml")
    valid = [m.group("n") for m in RIGHT_RE.finditer(tpl)]
    wanted = [r.strip() for r in a.rights.split(",") if r.strip()]
    bad = [r for r in wanted if r not in valid]
    if bad:
        raise SystemExit(f"Quyền không hợp lệ cho {md_type}: {', '.join(bad)}. Hợp lệ: {', '.join(valid)}")
    block = tpl.replace("{NAME}", a.object)
    block = RIGHT_RE.sub(lambda m: m.group(0) if m.group("n") in wanted else "", block)
    ensure_block(path, a.object, block)
    print(f"{a.role}: {a.object} = {', '.join(wanted)}")


if __name__ == "__main__":
    main()
