"""Đối chiếu src/cf với yêu cầu kỹ thuật của đề (mục 5) và các lỗi XML hay gặp.

  python scripts/tools/check_solution.py            # kiểm cấu hình
  python scripts/tools/check_solution.py --counts dist/logs/record-counts.txt   # thêm kiểm dữ liệu mẫu và user

Mã thoát 1 nếu có LỖI (chặn build/nộp), 0 nếu chỉ có CẢNH BÁO.
"""
from __future__ import annotations

import argparse
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import md_common as mc  # noqa: E402

errors: list[str] = []
warnings: list[str] = []
ok: list[str] = []


def err(msg: str) -> None:
    errors.append(msg)


def warn(msg: str) -> None:
    warnings.append(msg)


def check_structure(cf: Path, objs: list[tuple[str, str]]) -> None:
    for md_type, name in objs:
        folder = mc.TYPE_DIRS.get(md_type)
        if folder and not (cf / folder / f"{name}.xml").exists():
            err(f"{md_type}.{name} khai báo trong Configuration.xml nhưng thiếu file {folder}/{name}.xml")
    declared = {(t, n) for t, n in objs}
    for md_type, folder in mc.TYPE_DIRS.items():
        d = cf / folder
        if not d.is_dir():
            continue
        for f in d.glob("*.xml"):
            if (md_type, f.stem) not in declared:
                err(f"{folder}/{f.name} tồn tại nhưng chưa khai báo <{md_type}>{f.stem}</{md_type}> trong Configuration.xml")


def check_uuids(cf: Path) -> None:
    seen: dict[str, Path] = {}
    dup = 0
    for f in cf.rglob("*.xml"):
        text, _ = mc.read_text(f)
        for m in mc.DEF_UUID_RE.finditer(text):
            u = (m.group("a") or m.group("b")).lower()
            if u in seen and dup < 20:
                err(f"UUID trùng {u}: {seen[u].relative_to(cf)} và {f.relative_to(cf)}")
                dup += 1
            seen.setdefault(u, f)
    if not dup:
        ok.append(f"Không có UUID trùng ({len(seen)} UUID)")


def check_line_number_length(cf: Path) -> None:
    if not mc.compat_below_8_3_27(cf):
        return
    for f in cf.rglob("*.xml"):
        for m in re.finditer(r"<LineNumberLength>(\d+)</LineNumberLength>", mc.read_text(f)[0]):
            if m.group(1) != "5":
                err(f"{f.relative_to(cf)}: LineNumberLength={m.group(1)}, compat < 8.3.27 chỉ nhận 5")


def check_leftovers(cf: Path) -> None:
    hits = defaultdict(set)
    for f in cf.rglob("*"):
        if f.is_file() and mc.is_text(f):
            for m in re.finditer(r"(?<![A-Za-z0-9_])Sample[A-Z]\w*", mc.read_text(f)[0]):
                hits[m.group(0)].add(str(f.relative_to(cf)))
    for name, files in sorted(hits.items()):
        err(f"Còn tham chiếu tới mẫu '{name}' trong: {', '.join(sorted(files)[:5])}")


def check_requirements(cf: Path, objs: list[tuple[str, str]]) -> None:
    c = Counter(t for t, _ in objs)
    names = defaultdict(list)
    for t, n in objs:
        names[t].append(n)
    summary = ", ".join(f"{t}: {c[t]}" for t in ["Catalog", "Document", "Enum", "InformationRegister",
                                                 "AccumulationRegister", "Report", "Role", "Subsystem"])
    ok.append("Số đối tượng — " + summary)
    if c["Catalog"] < 1:
        err("Chưa có Catalog nào")
    if c["Document"] < 1:
        err("Chưa có Document nào")
    if c["InformationRegister"] < 1:
        err("Mục 5.1: cần ít nhất 1 Information register")
    if c["AccumulationRegister"] < 1:
        err("Mục 5.1: cần ít nhất 1 Accumulation register")
    if c["Role"] < 2:
        err("Mục 5.4: cần ít nhất 2 vai trò (Quản trị viên + vai trò bộ phận)")
    if c["Report"] < 2:
        err("Mục 5.3: cần ít nhất 2 báo cáo (tác nghiệp và quản trị)")
    if "FullRights" not in names["Role"]:
        warn("Không có Role FullRights (vai trò Quản trị viên). Nếu đặt tên khác, cập nhật CLAUDE.md.")
    else:
        rp = cf / "Roles" / "FullRights" / "Ext" / "Rights.xml"
        if rp.exists():
            t = mc.read_text(rp)[0]
            if not re.search(r"<name>Administration</name>\s*<value>true</value>", t):
                err("Role FullRights chưa có quyền Administration = true")
            have = {m.group("n").strip() for m in mc.RIGHTS_OBJ_RE.finditer(t)}
            missing = [f"{tp}.{n}" for tp, n in objs
                       if tp in ("Catalog", "Document", "InformationRegister", "AccumulationRegister", "Report",
                                 "DataProcessor", "Constant", "DocumentJournal") and f"{tp}.{n}" not in have]
            if missing:
                warn("FullRights chưa có khối quyền cho: " + ", ".join(missing[:10]) +
                     " → chạy python scripts/tools/sync_full_rights.py")

    # Accumulation register phải được ghi sổ bởi chứng từ
    doc_texts = {n: mc.read_text(cf / "Documents" / f"{n}.xml")[0] for n in names["Document"]
                 if (cf / "Documents" / f"{n}.xml").exists()}
    for reg in names["AccumulationRegister"]:
        if not any(f"AccumulationRegister.{reg}<" in t for t in doc_texts.values()):
            err(f"AccumulationRegister.{reg} không có Document nào khai báo ghi sổ (RegisterRecords)")
    # Document ghi sổ phải có Posting và .Write = True
    for n, t in doc_texts.items():
        if "<Posting>Allow</Posting>" not in t:
            continue
        mod = cf / "Documents" / n / "Ext" / "ObjectModule.bsl"
        code = mc.read_text(mod)[0] if mod.exists() else ""
        if not re.search(r"Procedure\s+Posting\s*\(|Процедура\s+ОбработкаПроведения\s*\(", code):
            err(f"Document.{n} cho phép ghi sổ nhưng ObjectModule chưa có thủ tục Posting")
        elif not re.search(r"\.Write\s*=\s*True|\.Записывать\s*=\s*Истина", code):
            warn(f"Document.{n}: thủ tục Posting chưa đặt RegisterRecords.<X>.Write = True")
    # Catalog không được dùng ở đâu
    all_text = "\n".join(mc.read_text(f)[0] for f in cf.rglob("*") if f.is_file() and mc.is_text(f)
                         and "Catalogs" not in f.parts)
    for n in names["Catalog"]:
        if not re.search(rf"CatalogRef\.{n}\b|Catalogs\.{n}\b|Catalog\.{n}\b", all_text):
            warn(f"Catalog.{n} không được đối tượng nào khác tham chiếu (có phải đối tượng 'cho có'?)")
    # hook build
    if "DemoDataServer" not in names["CommonModule"]:
        err("Thiếu CommonModule DemoDataServer (nạp dữ liệu mẫu, tạo user). Chạy init_src.py hoặc tạo từ mẫu.")
    app = cf / "Ext" / "ManagedApplicationModule.bsl"
    if not app.exists() or "SeedDemoData" not in mc.read_text(app)[0]:
        err("Ext/ManagedApplicationModule.bsl chưa xử lý tham số khởi động SeedDemoData (xem skill bsl-coding mục 8)")
    # BOM
    no_bom = [f.relative_to(cf) for f in cf.rglob("*.bsl") if not f.read_bytes().startswith(b"\xef\xbb\xbf")]
    if no_bom:
        warn(f"{len(no_bom)} file .bsl không có BOM UTF-8, ví dụ {no_bom[0]}")


def check_reports_plan(root: Path) -> None:
    p = root / "docs" / "design" / "reports-plan.md"
    if not p.exists():
        return
    t = p.read_text(encoding="utf-8")
    rows = [r for r in t.splitlines() if re.match(r"\| (BC|R\d)", r) and r.count("|") > 4]
    filled = [r for r in rows if r.split("|")[2].strip()]
    tn = sum("Tác nghiệp" in r for r in filled)
    qt = sum("Quản trị" in r for r in filled)
    if not filled:
        warn("docs/design/reports-plan.md chưa điền")
    else:
        if tn < 1:
            err("reports-plan.md: chưa có báo cáo nhóm Tác nghiệp")
        if qt < 1:
            err("reports-plan.md: chưa có báo cáo nhóm Quản trị")
        ok.append(f"Kế hoạch báo cáo: {tn} tác nghiệp, {qt} quản trị")


def check_counts(path: Path, objs: list[tuple[str, str]]) -> None:
    if not path.exists():
        warn(f"Chưa có {path} (chạy scripts/seed-data.ps1) nên chưa kiểm được dữ liệu mẫu")
        return
    raw = path.read_bytes()
    text = raw.decode("utf-8-sig", errors="replace")
    roles_with_user = set()
    users = 0
    checks_pass = 0
    for line in text.splitlines():
        parts = line.split("\t")
        if parts[0] == "Error":
            err("Lỗi chạy tự kiểm " + " ".join(parts[1:]))
            continue
        if parts[0] == "Check":
            status = parts[2].strip() if len(parts) >= 3 else ""
            name = parts[1] if len(parts) >= 2 else "?"
            if status == "FAIL":
                err(f"Tự kiểm {name} FAIL")
            elif status == "PASS":
                checks_pass += 1
            else:
                err(f"Tự kiểm {name}: trạng thái lạ")
            continue
        if parts[0] == "User" and len(parts) >= 4:
            users += 1
            roles_with_user.update(r for r in parts[2].split(",") if r)
            if parts[3].strip() == "HAS_PASSWORD":
                err(f"Mục 5.4: user {parts[1]} đang có mật khẩu (đề yêu cầu không mật khẩu)")
            continue
        if len(parts) == 2 and "." in parts[0]:
            kind = parts[0].split(".")[0]
            try:
                n = int(parts[1].replace(" ", "").replace(" ", ""))
            except ValueError:
                continue
            if kind in ("Catalog", "Document") and n < 5:
                err(f"Mục 5.5: {parts[0]} chỉ có {n} bản ghi (cần ≥ 5)")
            elif kind.endswith("Register") and n == 0:
                warn(f"{parts[0]} chưa có bản ghi nào: báo cáo dựa trên nó sẽ trống")
    if not re.search(r"^Check\tSmoke\t", text, re.M):
        err("File đếm không có dòng Check Smoke: tự kiểm chưa chạy xong")
    for t, n in objs:
        if t == "Role" and n not in roles_with_user:
            err(f"Mục 5.4: vai trò {n} chưa có tài khoản người dùng nào")
    ok.append(f"Dữ liệu mẫu: đã đọc {path.name}, {users} user, {checks_pass} tự kiểm PASS")


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--src", default=str(mc.SRC))
    ap.add_argument("--counts", default=str(mc.ROOT / "dist" / "logs" / "record-counts.txt"))
    a = ap.parse_args()
    cf = Path(a.src)
    if not (cf / "Configuration.xml").exists():
        print(f"LỖI: chưa có {cf / 'Configuration.xml'}. Chạy scripts/tools/init_src.py trước.")
        sys.exit(1)
    objs = mc.config_child_objects(cf)
    check_structure(cf, objs)
    check_uuids(cf)
    check_leftovers(cf)
    check_line_number_length(cf)
    check_requirements(cf, objs)
    check_reports_plan(mc.ROOT)
    check_counts(Path(a.counts), objs)

    for m in ok:
        print(f"OK       {m}")
    for m in warnings:
        print(f"CẢNH BÁO {m}")
    for m in errors:
        print(f"LỖI      {m}")
    print(f"\nTổng: {len(errors)} lỗi, {len(warnings)} cảnh báo")
    sys.exit(1 if errors else 0)


if __name__ == "__main__":
    main()
