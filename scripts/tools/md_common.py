"""Tiện ích dùng chung cho cấu hình 1C dạng XML (định dạng Hierarchical).

Không phụ thuộc thư viện ngoài. Giữ nguyên BOM và kiểu xuống dòng của file gốc.
"""
from __future__ import annotations

import re
import sys
import uuid
from pathlib import Path

# In tiếng Việt an toàn trên console Windows
for _s in (sys.stdout, sys.stderr):
    try:
        _s.reconfigure(encoding="utf-8")
    except (AttributeError, ValueError):
        pass

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "src" / "cf"
SAMPLES = ROOT / "reference" / "samples" / "cf"

# Loại đối tượng -> thư mục trong dump
TYPE_DIRS = {
    "Language": "Languages",
    "Subsystem": "Subsystems",
    "StyleItem": "StyleItems",
    "CommonPicture": "CommonPictures",
    "SessionParameter": "SessionParameters",
    "Role": "Roles",
    "CommonTemplate": "CommonTemplates",
    "FilterCriterion": "FilterCriteria",
    "CommonModule": "CommonModules",
    "CommonAttribute": "CommonAttributes",
    "ExchangePlan": "ExchangePlans",
    "EventSubscription": "EventSubscriptions",
    "ScheduledJob": "ScheduledJobs",
    "FunctionalOption": "FunctionalOptions",
    "DefinedType": "DefinedTypes",
    "CommonCommand": "CommonCommands",
    "CommandGroup": "CommandGroups",
    "Constant": "Constants",
    "CommonForm": "CommonForms",
    "Catalog": "Catalogs",
    "Document": "Documents",
    "DocumentNumerator": "DocumentNumerators",
    "Sequence": "Sequences",
    "DocumentJournal": "DocumentJournals",
    "Enum": "Enums",
    "Report": "Reports",
    "DataProcessor": "DataProcessors",
    "InformationRegister": "InformationRegisters",
    "AccumulationRegister": "AccumulationRegisters",
    "AccountingRegister": "AccountingRegisters",
    "CalculationRegister": "CalculationRegisters",
    "ChartOfCharacteristicTypes": "ChartsOfCharacteristicTypes",
    "ChartOfAccounts": "ChartsOfAccounts",
    "ChartOfCalculationTypes": "ChartsOfCalculationTypes",
    "BusinessProcess": "BusinessProcesses",
    "Task": "Tasks",
}
# Thứ tự gần đúng của <ChildObjects> trong Configuration.xml (dùng khi chèn loại chưa có).
ORDER = list(TYPE_DIRS.keys())

UUID_RE = re.compile(r"[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}")
# UUID "định nghĩa" (phải duy nhất). <xr:ClassId> là hằng số của nền tảng nên không nằm ở đây.
DEF_UUID_RE = re.compile(
    r'(?:\buuid="(?P<a>[0-9a-fA-F-]{36})")|(?:<xr:(?:TypeId|ValueId)>(?P<b>[0-9a-fA-F-]{36})</xr:(?:TypeId|ValueId)>)'
)
CHILD_RE = re.compile(r"<ChildObjects>(.*?)</ChildObjects>", re.S)
CHILD_ITEM_RE = re.compile(r"<(?P<t>\w+)>(?P<n>[^<]+)</(?P=t)>")


def new_uuid() -> str:
    return str(uuid.uuid4())


def read_text(path: Path) -> tuple[str, bool]:
    raw = path.read_bytes()
    bom = raw.startswith(b"\xef\xbb\xbf")
    text = raw[3:].decode("utf-8") if bom else raw.decode("utf-8")
    return text, bom


def write_text(path: Path, text: str, bom: bool = True) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    data = text.encode("utf-8")
    path.write_bytes((b"\xef\xbb\xbf" if bom else b"") + data)


def word_re(name: str) -> re.Pattern:
    return re.compile(r"(?<![A-Za-z0-9_])" + re.escape(name) + r"(?![A-Za-z0-9_])")


def config_child_objects(cf: Path) -> list[tuple[str, str]]:
    """Danh sách (loại, tên) ở cấp 1 khai báo trong Configuration.xml."""
    text, _ = read_text(cf / "Configuration.xml")
    m = CHILD_RE.search(text)
    if not m:
        return []
    return [(i.group("t"), i.group("n").strip()) for i in CHILD_ITEM_RE.finditer(m.group(1))]


def add_child_object(cf: Path, md_type: str, name: str) -> bool:
    """Khai báo <Type>Name</Type> trong <ChildObjects>. Trả về False nếu đã có."""
    path = cf / "Configuration.xml"
    text, bom = read_text(path)
    if (md_type, name) in config_child_objects(cf):
        return False
    m = CHILD_RE.search(text)
    if not m:
        raise SystemExit("Không tìm thấy <ChildObjects> trong Configuration.xml")
    body = m.group(1)
    items = list(CHILD_ITEM_RE.finditer(body))
    nl = "\r\n" if "\r\n" in text else "\n"
    indent = "\t\t\t"
    if items:
        line_start = body.rfind("\n", 0, items[0].start()) + 1
        indent = body[line_start:items[0].start()]
    new_line = f"{indent}<{md_type}>{name}</{md_type}>"
    rank = ORDER.index(md_type) if md_type in ORDER else len(ORDER)
    insert_at = None
    same = [i for i in items if i.group("t") == md_type]
    if same:
        insert_at = same[-1].end()
        piece = nl + new_line
    else:
        later = [i for i in items if (ORDER.index(i.group("t")) if i.group("t") in ORDER else len(ORDER)) > rank]
        if later:
            first = later[0]
            ls = body.rfind("\n", 0, first.start()) + 1
            insert_at = ls
            piece = new_line + nl
        elif items:
            insert_at = items[-1].end()
            piece = nl + new_line
        else:
            insert_at = 0
            piece = nl + new_line + nl + "\t\t"
    new_body = body[:insert_at] + piece + body[insert_at:]
    text = text[: m.start(1)] + new_body + text[m.end(1):]
    write_text(path, text, bom)
    return True


def remove_child_object(cf: Path, md_type: str, name: str) -> None:
    path = cf / "Configuration.xml"
    text, bom = read_text(path)
    text = re.sub(r"[ \t]*<" + md_type + ">" + re.escape(name) + "</" + md_type + r">\r*\n?", "", text)
    write_text(path, text, bom)


def object_files(cf: Path, md_type: str, name: str) -> list[Path]:
    folder = cf / TYPE_DIRS[md_type]
    files = []
    main = folder / f"{name}.xml"
    if main.exists():
        files.append(main)
    sub = folder / name
    if sub.is_dir():
        files.extend(p for p in sub.rglob("*") if p.is_file())
    return files


def is_text(path: Path) -> bool:
    return path.suffix.lower() in {".xml", ".bsl", ".txt", ".html", ".htm"}


def set_synonym(text: str, synonym: str, lang: str | None = None) -> str:
    """Đặt Synonym đầu tiên trong <Properties> (Synonym của chính đối tượng)."""
    m = re.search(r"<Properties>.*?<Synonym>(.*?)</Synonym>", text, re.S)
    if not m:
        m2 = re.search(r"<Properties>.*?<Synonym/>", text, re.S)
        if not m2:
            return text
        lang = lang or "vi"
        rep = (f"<Synonym><v8:item><v8:lang>{lang}</v8:lang><v8:content>{xml_escape(synonym)}"
               f"</v8:content></v8:item></Synonym>")
        s = m2.end() - len("<Synonym/>")
        return text[:s] + rep + text[m2.end():]
    inner = m.group(1)
    if lang is None:
        inner_new = re.sub(r"<v8:content>.*?</v8:content>", f"<v8:content>{xml_escape(synonym)}</v8:content>",
                           inner, flags=re.S)
    else:
        inner_new = re.sub(r"(<v8:lang>" + re.escape(lang) + r"</v8:lang>\s*<v8:content>).*?(</v8:content>)",
                           lambda mm: mm.group(1) + xml_escape(synonym) + mm.group(2), inner, flags=re.S)
    return text[: m.start(1)] + inner_new + text[m.end(1):]


def xml_escape(s: str) -> str:
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def config_name(cf: Path) -> str | None:
    p = cf / "Configuration.xml"
    if not p.exists():
        return None
    text, _ = read_text(p)
    m = re.search(r"<Configuration\b.*?<Properties>.*?<Name>([^<]+)</Name>", text, re.S)
    return m.group(1).strip() if m else None


def compat_below_8_3_27(cf: Path) -> bool:
    """True khi CompatibilityMode của cấu hình thấp hơn Version8_3_27 (khi đó LineNumberLength phải là 5)."""
    p = cf / "Configuration.xml"
    if not p.exists():
        return False
    m = re.search(r"<CompatibilityMode>Version8_3_(\d+)</CompatibilityMode>", read_text(p)[0])
    return bool(m) and int(m.group(1)) < 27


RIGHTS_OBJ_RE = re.compile(r"[ \t]*<object>\s*<name>(?P<n>[^<]+)</name>.*?</object>\r*\n?", re.S)
