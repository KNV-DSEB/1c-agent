"""Nhân bản một đối tượng metadata từ mẫu thật (reference/samples/cf) sang src/cf.

- Sinh UUID mới cho mọi UUID định nghĩa (uuid="", TypeId, ValueId) và thay nhất quán trong các file của đối tượng.
- Đổi tên mẫu -> tên mới (theo ranh giới từ) trong mọi file của đối tượng.
- Đặt Synonym, khai báo vào Configuration.xml, tùy chọn thêm vào Subsystem.

Ví dụ:
  python scripts/tools/clone_object.py --type Catalog --sample SampleCatalog --name Students --synonym "Học viên" --subsystem Academic
  python scripts/tools/clone_object.py --type Catalog --sample Students --from-src --name Teachers --synonym "Giáo viên"
"""
from __future__ import annotations

import argparse
import re
import shutil
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import md_common as mc  # noqa: E402

NAME_OK = re.compile(r"^[A-Za-z][A-Za-z0-9_]*$")


def clone(md_type: str, sample: str, name: str, synonym: str | None, src_cf: Path, dest_cf: Path,
          subsystem: str | None = None, quiet: bool = False) -> list[Path]:
    if md_type not in mc.TYPE_DIRS:
        raise SystemExit(f"Loại không hỗ trợ: {md_type}. Hỗ trợ: {', '.join(mc.TYPE_DIRS)}")
    if not NAME_OK.match(name):
        raise SystemExit(f"Tên '{name}' không hợp lệ: chỉ chữ Latin, số, _, bắt đầu bằng chữ")
    folder = mc.TYPE_DIRS[md_type]
    src_main = src_cf / folder / f"{sample}.xml"
    if not src_main.exists():
        raise SystemExit(f"Không thấy mẫu {src_main}. Đã xuất mẫu chưa? (scripts/export-samples.ps1)")
    dest_main = dest_cf / folder / f"{name}.xml"
    if dest_main.exists():
        raise SystemExit(f"Đã tồn tại {dest_main}. Chọn tên khác hoặc xóa trước.")
    if not (dest_cf / "Configuration.xml").exists():
        raise SystemExit(f"Chưa có {dest_cf / 'Configuration.xml'}. Chạy init_src.py trước.")

    files = mc.object_files(src_cf, md_type, sample)
    texts: dict[Path, tuple[str, bool]] = {}
    binaries: list[Path] = []
    for f in files:
        if mc.is_text(f):
            texts[f] = mc.read_text(f)
        else:
            binaries.append(f)

    # bảng thay UUID
    mapping: dict[str, str] = {}
    for text, _ in texts.values():
        for m in mc.DEF_UUID_RE.finditer(text):
            old = (m.group("a") or m.group("b")).lower()
            mapping.setdefault(old, mc.new_uuid())

    rename = mc.word_re(sample)
    src_cfg, dest_cfg = mc.config_name(src_cf), mc.config_name(dest_cf)
    cfg_rename = mc.word_re(f"Configuration.{src_cfg}") if src_cfg and dest_cfg and src_cfg != dest_cfg else None
    compat_low = mc.compat_below_8_3_27(dest_cf)
    written = []
    for f, (text, bom) in texts.items():
        rel = f.relative_to(src_cf)
        new_rel = Path(*[name if part == sample else (f"{name}.xml" if part == f"{sample}.xml" else part)
                         for part in rel.parts])
        text = mc.UUID_RE.sub(lambda m: mapping.get(m.group(0).lower(), m.group(0)), text)
        text = rename.sub(name, text)
        if cfg_rename:
            text = cfg_rename.sub(f"Configuration.{dest_cfg}", text)
        if compat_low:  # mẫu 8.3.27 ghi 9; compat < 8.3.27 chỉ nhận 5
            text = re.sub(r"<LineNumberLength>\d+</LineNumberLength>", "<LineNumberLength>5</LineNumberLength>", text)
        if f == src_main and md_type == "Subsystem":
            text = re.sub(r"<Content>.*?</Content>", "<Content/>", text, flags=re.S)
        if f == src_main and synonym:
            text = mc.set_synonym(text, synonym)
        out = dest_cf / new_rel
        mc.write_text(out, text, bom)
        written.append(out)
    for f in binaries:
        rel = f.relative_to(src_cf)
        new_rel = Path(*[name if part == sample else part for part in rel.parts])
        out = dest_cf / new_rel
        out.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(f, out)
        written.append(out)

    mc.add_child_object(dest_cf, md_type, name)
    if subsystem:
        add_to_subsystem(dest_cf, subsystem, f"{md_type}.{name}")

    if not quiet:
        print(f"Đã tạo {md_type}.{name} ({len(written)} file), {len(mapping)} UUID mới.")
        leftovers = sorted({m.group(0) for f in written if mc.is_text(f)
                            for m in re.finditer(r"\bSample\w+", mc.read_text(f)[0])})
        if leftovers:
            print("Cần sửa tham chiếu còn trỏ tới mẫu: " + ", ".join(leftovers))
    return written


def add_to_subsystem(cf: Path, subsystem: str, full_name: str) -> None:
    path = cf / "Subsystems" / f"{subsystem}.xml"
    if not path.exists():
        print(f"Cảnh báo: không thấy Subsystem {subsystem}, bỏ qua bước thêm vào phân hệ.")
        return
    text, bom = mc.read_text(path)
    item = f'<xr:Item xsi:type="xr:MDObjectRef">{full_name}</xr:Item>'
    if item in text:
        return
    if "<Content/>" in text:
        text = text.replace("<Content/>", f"<Content>{item}</Content>", 1)
    elif "</Content>" in text:
        text = text.replace("</Content>", f"{item}</Content>", 1)
    else:
        print(f"Cảnh báo: Subsystem {subsystem} không có thẻ <Content>, thêm bằng tay.")
        return
    mc.write_text(path, text, bom)


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--type", required=True, help="Catalog, Document, InformationRegister, AccumulationRegister, Report, ...")
    ap.add_argument("--sample", required=True, help="Tên đối tượng mẫu, ví dụ SampleCatalog")
    ap.add_argument("--name", required=True, help="Tên kỹ thuật mới (tiếng Anh, PascalCase)")
    ap.add_argument("--synonym", help="Tên hiển thị tiếng Việt")
    ap.add_argument("--subsystem", help="Thêm vào Subsystem này")
    ap.add_argument("--from-src", action="store_true", help="Lấy mẫu từ src/cf thay vì reference/samples/cf")
    a = ap.parse_args()
    clone(a.type, a.sample, a.name, a.synonym, mc.SRC if a.from_src else mc.SAMPLES, mc.SRC, a.subsystem)


if __name__ == "__main__":
    main()
