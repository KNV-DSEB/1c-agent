# Chạy bằng python.exe đi kèm LibreOffice: docx -> pdf, cập nhật mục lục trước khi xuất
# (soffice --convert-to không cập nhật trường mục lục nên PDF có mục lục rỗng).
# Dùng: "C:\Program Files\LibreOffice\program\python.exe" lo_pdf_with_toc.py <docx> <pdf>
import os
import subprocess
import sys
import time

import uno
from com.sun.star.beans import PropertyValue


def prop(name, value):
    p = PropertyValue()
    p.Name, p.Value = name, value
    return p


def url(path):
    return uno.systemPathToFileUrl(os.path.abspath(path))


def main(docx, pdf):
    soffice = os.path.join(os.path.dirname(sys.executable), "soffice.exe")
    pipe = "lo_pdf_toc_%d" % os.getpid()
    proc = subprocess.Popen([soffice, "--headless", "--invisible", "--norestore",
                             "--accept=pipe,name=%s;urp;" % pipe])
    try:
        resolver = uno.getComponentContext().ServiceManager.createInstanceWithContext(
            "com.sun.star.bridge.UnoUrlResolver", uno.getComponentContext())
        ctx = None
        for _ in range(60):  # đợi soffice mở pipe, tối đa ~30 giây
            try:
                ctx = resolver.resolve("uno:pipe,name=%s;urp;StarOffice.ComponentContext" % pipe)
                break
            except Exception:
                time.sleep(0.5)
        if ctx is None:
            raise RuntimeError("Không kết nối được LibreOffice")
        desktop = ctx.ServiceManager.createInstanceWithContext("com.sun.star.frame.Desktop", ctx)
        doc = desktop.loadComponentFromURL(url(docx), "_blank", 0, (prop("Hidden", True),))
        indexes = doc.getDocumentIndexes()
        for i in range(indexes.getCount()):
            indexes.getByIndex(i).update()
        doc.refresh()
        # cập nhật lần hai: số trang trong mục lục đổi sau khi mục lục chiếm chỗ
        for i in range(indexes.getCount()):
            indexes.getByIndex(i).update()
        count = indexes.getCount()
        doc.storeToURL(url(pdf), (prop("FilterName", "writer_pdf_Export"),))
        doc.close(True)
        print("TOC updated: %d; PDF: %s" % (count, pdf))
    finally:
        try:
            desktop.terminate()
        except Exception:
            pass
        time.sleep(1)
        if proc.poll() is None:
            proc.kill()


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
