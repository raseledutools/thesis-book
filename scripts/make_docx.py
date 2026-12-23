"""Build two Word files from main.pdf.

thesis-exact.docx    : every page as a full-page image; looks like the PDF, not editable.
thesis-editable.docx : pdf2docx conversion; editable, layout is only approximate.
"""
import io
import fitz  # PyMuPDF
from docx import Document
from docx.shared import Pt
from pdf2docx import Converter

SRC = "main.pdf"

pdf = fitz.open(SRC)
doc = Document()
normal = doc.styles["Normal"]
normal.font.size = Pt(1)
normal.paragraph_format.space_before = Pt(0)
normal.paragraph_format.space_after = Pt(0)
normal.paragraph_format.line_spacing = 1.0

par = None
for i, page in enumerate(pdf):
    if i:
        doc.add_section()
        brk = doc.paragraphs[-1]  # empty paragraph carrying the previous section break
        par._p.get_or_add_pPr().append(brk._p.pPr.sectPr)  # keep it on the picture's paragraph
        brk._p.getparent().remove(brk._p)
    sec = doc.sections[-1]
    w, h = page.rect.width, page.rect.height
    sec.page_width, sec.page_height = Pt(w), Pt(h)
    for side in ("left_margin", "right_margin", "top_margin", "bottom_margin",
                 "header_distance", "footer_distance"):
        setattr(sec, side, Pt(0))
    img = io.BytesIO(page.get_pixmap(dpi=200).tobytes("png"))
    par = doc.add_paragraph()
    # slightly under full height so Word does not spill onto a blank page
    par.add_run().add_picture(img, height=Pt(h - 4))
doc.save("thesis-exact.docx")

cv = Converter(SRC)
cv.convert("thesis-editable.docx")
cv.close()
