"""Khởi tạo src/cf từ mẫu đã xuất (reference/samples/cf).

- Chép toàn bộ mẫu sang src/cf, đổi tên cấu hình SampleConfig -> --name, đặt Synonym.
- Tạo common module DemoDataServer (nạp dữ liệu mẫu, tạo user, đếm bản ghi), BuildServerCall (điểm vào build có kiểm quyền), SelfCheckServer (khung tự kiểm,
  chỉ Server) và module ứng dụng có hook build.
- Xóa mọi đối tượng Sample* (giữ Language và Role FullRights), dọn tham chiếu trong Rights.xml, Subsystem, Configuration.xml.

  python scripts/tools/init_src.py --name EnglishCenter --synonym "Quản lý trung tâm Anh ngữ"
"""
from __future__ import annotations

import argparse
import re
import shutil
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import md_common as mc  # noqa: E402
from clone_object import clone  # noqa: E402

TEMPLATES = Path(__file__).resolve().parent / "templates"
SAMPLE_PREFIX = re.compile(r"(?<![A-Za-z0-9_])Sample[A-Z]\w*")


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--name", required=True, help="Tên kỹ thuật cấu hình, ví dụ EnglishCenter")
    ap.add_argument("--synonym", required=True, help="Tên hiển thị tiếng Việt")
    ap.add_argument("--force", action="store_true", help="Ghi đè src/cf đang có")
    a = ap.parse_args()

    if not (mc.SAMPLES / "Configuration.xml").exists():
        raise SystemExit("Chưa có reference/samples/cf. Làm theo docs/cai-dat-1c.md mục 3 trước.")
    if (mc.SRC / "Configuration.xml").exists() and not a.force:
        raise SystemExit("src/cf đã có cấu hình. Dùng --force nếu thật sự muốn tạo lại (mất thay đổi chưa commit).")
    if mc.SRC.exists():
        for p in mc.SRC.iterdir():
            if p.name == "README.md":
                continue
            shutil.rmtree(p) if p.is_dir() else p.unlink()
    # ConfigDumpInfo.xml của mẫu còn tên Sample*; src/cf không giữ file này (.gitignore, dump-config.ps1)
    shutil.copytree(mc.SAMPLES, mc.SRC, dirs_exist_ok=True, ignore=shutil.ignore_patterns("ConfigDumpInfo.xml"))

    old_cfg = mc.config_name(mc.SRC) or "SampleConfig"
    # đổi tên cấu hình ở mọi nơi
    rx = mc.word_re(old_cfg)
    for f in mc.SRC.rglob("*"):
        if f.is_file() and mc.is_text(f):
            t, bom = mc.read_text(f)
            t2 = rx.sub(a.name, t)
            if f.name == "Configuration.xml" and f.parent == mc.SRC:
                t2 = mc.set_synonym(t2, a.synonym)
            if t2 != t:
                mc.write_text(f, t2, bom)

    # DemoDataServer từ SampleCommonModule
    if (mc.SAMPLES / "CommonModules" / "SampleCommonModule.xml").exists():
        clone("CommonModule", "SampleCommonModule", "DemoDataServer", "Dữ liệu mẫu (máy chủ)", mc.SAMPLES, mc.SRC,
              quiet=True)
        mod = mc.SRC / "CommonModules" / "DemoDataServer" / "Ext" / "Module.bsl"
        mc.write_text(mod, crlf((TEMPLATES / "DemoDataServer.bsl").read_text(encoding="utf-8")))
        # DemoDataServer không gọi được từ client; điểm vào build là BuildServerCall (ServerCall, kiểm quyền quản trị)
        meta = mc.SRC / "CommonModules" / "DemoDataServer.xml"
        text, mbom = mc.read_text(meta)
        mc.write_text(meta, text.replace("<ServerCall>true</ServerCall>", "<ServerCall>false</ServerCall>"), mbom)
        clone("CommonModule", "SampleCommonModule", "BuildServerCall", "Điểm vào build (máy chủ)", mc.SAMPLES, mc.SRC,
              quiet=True)
        mod = mc.SRC / "CommonModules" / "BuildServerCall" / "Ext" / "Module.bsl"
        mc.write_text(mod, crlf((TEMPLATES / "BuildServerCall.bsl").read_text(encoding="utf-8")))
        # SelfCheckServer: chỉ gọi từ code máy chủ (DemoDataServer), không cần ServerCall
        clone("CommonModule", "SampleCommonModule", "SelfCheckServer", "Tự kiểm (máy chủ)", mc.SAMPLES, mc.SRC,
              quiet=True)
        meta = mc.SRC / "CommonModules" / "SelfCheckServer.xml"
        text, bom = mc.read_text(meta)
        mc.write_text(meta, text.replace("<ServerCall>true</ServerCall>", "<ServerCall>false</ServerCall>"), bom)
        mod = mc.SRC / "CommonModules" / "SelfCheckServer" / "Ext" / "Module.bsl"
        mc.write_text(mod, crlf((TEMPLATES / "SelfCheckServer.bsl").read_text(encoding="utf-8")))
    else:
        print("Cảnh báo: mẫu không có SampleCommonModule, chưa tạo được DemoDataServer và SelfCheckServer.")
    app = mc.SRC / "Ext" / "ManagedApplicationModule.bsl"
    if not app.exists() or "SeedDemoData" not in mc.read_text(app)[0]:
        mc.write_text(app, crlf((TEMPLATES / "ManagedApplicationModule.bsl").read_text(encoding="utf-8")))

    # xóa đối tượng Sample*
    removed = []
    for md_type, name in mc.config_child_objects(mc.SRC):
        if md_type == "Language" or not name.startswith("Sample"):
            continue
        for f in mc.object_files(mc.SRC, md_type, name):
            f.unlink()
        d = mc.SRC / mc.TYPE_DIRS.get(md_type, md_type) / name
        if d.is_dir():
            shutil.rmtree(d)
        mc.remove_child_object(mc.SRC, md_type, name)
        removed.append(f"{md_type}.{name}")
    clean_references(mc.SRC)
    # xóa thư mục loại rỗng
    for d in sorted(mc.SRC.rglob("*"), reverse=True):
        if d.is_dir() and not any(d.iterdir()):
            d.rmdir()

    print(f"Đã khởi tạo src/cf: cấu hình {a.name} ({a.synonym}).")
    print("Đã bỏ đối tượng mẫu: " + (", ".join(removed) or "(không có)"))
    print("Tiếp theo: clone_object.py cho từng đối tượng thật, rồi check_solution.py và scripts/load-config.ps1")


def crlf(text: str) -> str:
    return text.replace("\r\n", "\n").replace("\n", "\r\n")


def clean_references(cf: Path) -> None:
    """Bỏ khối quyền và mục tham chiếu tới đối tượng Sample* còn sót."""
    for f in cf.rglob("*.xml"):
        t, bom = mc.read_text(f)
        orig = t
        if f.name == "Rights.xml":
            t = mc.RIGHTS_OBJ_RE.sub(lambda m: "" if SAMPLE_PREFIX.search(m.group("n")) else m.group(0), t)
        t = re.sub(r"[ \t]*<xr:Item xsi:type=\"xr:MDObjectRef\">[^<]*\bSample[A-Z]\w*[^<]*</xr:Item>\r*\n?", "", t)
        if t != orig:
            mc.write_text(f, t, bom)


if __name__ == "__main__":
    main()
