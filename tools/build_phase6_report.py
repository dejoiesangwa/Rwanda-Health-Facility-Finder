from pathlib import Path
from io import BytesIO

from reportlab.lib import colors
from reportlab.lib.enums import TA_CENTER
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import ParagraphStyle, getSampleStyleSheet
from reportlab.lib.units import mm
from reportlab.platypus import (
    BaseDocTemplate,
    Frame,
    KeepTogether,
    PageBreak,
    Paragraph,
    PageTemplate,
    Spacer,
    Table,
    TableStyle,
)
from reportlab.pdfgen import canvas as pdf_canvas
from pypdf import PdfReader, PdfWriter
from pypdf._page import PageObject

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "docs" / "phase6_report.pdf"
BUILD_OUT = ROOT / ".pdf-build" / "phase6_report_base.pdf"
GREEN = colors.HexColor("#173C38")
TEAL = colors.HexColor("#0B8072")
ORANGE = colors.HexColor("#C66A2B")
PALE = colors.HexColor("#EAF3F1")
INK = colors.HexColor("#2D4642")


def header_footer(canvas, doc):
    canvas.saveState()
    width, height = A4
    canvas.setFillColor(GREEN)
    canvas.rect(0, height - 18 * mm, width, 18 * mm, fill=1, stroke=0)
    canvas.setFillColor(colors.white)
    canvas.setFont("Helvetica-Bold", 9)
    canvas.drawString(18 * mm, height - 11.5 * mm, "RWANDA HEALTH FACILITY FINDER")
    canvas.setFillColor(colors.HexColor("#607873"))
    canvas.setFont("Helvetica", 8)
    canvas.drawString(18 * mm, 11 * mm, "Phase VI — Security, Auditing and Database Access")
    canvas.drawRightString(width - 18 * mm, 11 * mm, f"Page {doc.page}")
    canvas.restoreState()


styles = getSampleStyleSheet()
styles.add(ParagraphStyle(name="CoverTitle", parent=styles["Title"], fontName="Helvetica-Bold", fontSize=28, leading=32, textColor=GREEN, alignment=TA_CENTER, spaceAfter=16))
styles.add(ParagraphStyle(name="CoverSub", parent=styles["Normal"], fontName="Helvetica", fontSize=13, leading=19, textColor=INK, alignment=TA_CENTER))
styles.add(ParagraphStyle(name="H1x", parent=styles["Heading1"], fontName="Helvetica-Bold", fontSize=19, leading=23, textColor=GREEN, spaceBefore=4, spaceAfter=9))
styles.add(ParagraphStyle(name="H2x", parent=styles["Heading2"], fontName="Helvetica-Bold", fontSize=13, leading=16, textColor=TEAL, spaceBefore=8, spaceAfter=5))
styles.add(ParagraphStyle(name="Bodyx", parent=styles["BodyText"], fontName="Helvetica", fontSize=10.2, leading=15, textColor=INK, spaceAfter=8))
styles.add(ParagraphStyle(name="Bulletx", parent=styles["BodyText"], fontName="Helvetica", fontSize=10, leading=14, leftIndent=14, firstLineIndent=-7, bulletIndent=3, textColor=INK, spaceAfter=4))
styles.add(ParagraphStyle(name="Callout", parent=styles["BodyText"], fontName="Helvetica-Bold", fontSize=12, leading=17, textColor=GREEN, backColor=PALE, borderColor=TEAL, borderWidth=0.8, borderPadding=10, spaceBefore=8, spaceAfter=12))
styles.add(ParagraphStyle(name="Small", parent=styles["BodyText"], fontName="Helvetica", fontSize=8.5, leading=12, textColor=colors.HexColor("#56706B")))


BUILD_OUT.parent.mkdir(parents=True, exist_ok=True)
doc = BaseDocTemplate(str(BUILD_OUT), pagesize=A4, leftMargin=18 * mm, rightMargin=18 * mm, topMargin=26 * mm, bottomMargin=20 * mm, title="Phase VI Report — Rwanda Health Facility Finder", author="Sangwa De Joie")
frame = Frame(
    doc.leftMargin,
    doc.bottomMargin,
    doc.width,
    doc.height,
    id="content",
    leftPadding=0,
    rightPadding=0,
    topPadding=0,
    bottomPadding=0,
)
# Draw the running furniture after the page content so table backgrounds can
# never cover it in PDF viewers or rasterizers.
doc.addPageTemplates([PageTemplate(id="all-pages", frames=[frame], onPageEnd=header_footer)])

story = [
    Spacer(1, 42 * mm),
    Paragraph("Phase VI Report", styles["CoverTitle"]),
    Paragraph("Security, Auditing and Database Access", styles["CoverTitle"]),
    Spacer(1, 8 * mm),
    Paragraph("Rwanda Health Facility Finder", styles["CoverSub"]),
    Spacer(1, 10 * mm),
]

identity = [
    ["Student", "Sangwa De Joie"],
    ["Student ID", "20251SEN209"],
    ["Group", "C"],
    ["Oracle PDB", "XEPDB1"],
    ["Execution platform", "Oracle XE 21c"],
]
table = Table(identity, colWidths=[42 * mm, 90 * mm], hAlign="CENTER")
table.setStyle(TableStyle([
    ("BACKGROUND", (0, 0), (0, -1), PALE),
    ("TEXTCOLOR", (0, 0), (0, -1), GREEN),
    ("FONTNAME", (0, 0), (0, -1), "Helvetica-Bold"),
    ("FONTNAME", (1, 0), (1, -1), "Helvetica"),
    ("FONTSIZE", (0, 0), (-1, -1), 10),
    ("GRID", (0, 0), (-1, -1), 0.5, colors.HexColor("#B8CDC8")),
    ("VALIGN", (0, 0), (-1, -1), "MIDDLE"),
    ("TOPPADDING", (0, 0), (-1, -1), 7),
    ("BOTTOMPADDING", (0, 0), (-1, -1), 7),
]))
story += [table, Spacer(1, 24 * mm), Paragraph("Database rules remain authoritative even when the project is demonstrated through Oracle APEX.", styles["Callout"]), PageBreak()]

story += [
    Paragraph("1. Executive summary", styles["H1x"]),
    Paragraph("Phase VI protects the facility directory through least-privilege roles, a secure PL/SQL facade, working-time and holiday restrictions, immutable audit evidence and injection-safe static SQL. Live Oracle execution confirmed that allowed operations follow the caller transaction while denied evidence survives rollback.", styles["Bodyx"]),
    Paragraph("2. Security objective", styles["H1x"]),
    Paragraph("Only approved application users may read directory views or execute the secure facade. Application users cannot modify core tables directly or call the core package around the policy layer.", styles["Bodyx"]),
    Paragraph("Access model", styles["H2x"]),
]
access = [
    ["Principal", "Approved access"],
    ["RHFF_OWNER", "Owns tables, views, packages and triggers"],
    ["RHFF_READ_ROLE", "Reads approved directory and analytical views"],
    ["RHFF_EDITOR_ROLE", "Executes the secure API and reads review/audit views"],
    ["RHFF_APP", "Receives roles; no direct DML on core tables"],
]
t = Table(access, colWidths=[42 * mm, 122 * mm], repeatRows=1)
t.setStyle(TableStyle([
    ("BACKGROUND", (0, 0), (-1, 0), GREEN),
    ("TEXTCOLOR", (0, 0), (-1, 0), colors.white),
    ("FONTNAME", (0, 0), (-1, 0), "Helvetica-Bold"),
    ("FONTNAME", (0, 1), (0, -1), "Helvetica-Bold"),
    ("FONTSIZE", (0, 0), (-1, -1), 9),
    ("GRID", (0, 0), (-1, -1), 0.5, colors.HexColor("#B8CDC8")),
    ("VALIGN", (0, 0), (-1, -1), "TOP"),
    ("ROWBACKGROUNDS", (0, 1), (-1, -1), [colors.white, PALE]),
    ("TOPPADDING", (0, 0), (-1, -1), 6),
    ("BOTTOMPADDING", (0, 0), (-1, -1), 6),
]))
story += [t, Spacer(1, 8 * mm), Paragraph("The application-facing schema can do only what its granted roles and the definer-rights secure package permit.", styles["Callout"]), PageBreak(), Spacer(1, 18 * mm)]

story += [
    Paragraph("3. Business controls", styles["H1x"]),
    Paragraph("The secure API checks Africa/Kigali local time. Restricted changes are allowed only Monday through Friday from 08:00 through 17:00 and are denied on active HOLIDAY dates. An owner-only test clock makes schedule and holiday tests deterministic without changing the computer clock.", styles["Bodyx"]),
    Paragraph("Secure modification flow", styles["H2x"]),
]
flow = [
    ["1", "APEX or SQL caller submits typed parameters"],
    ["2", "PKG_SECURE_FACILITY_API checks the working schedule and HOLIDAY"],
    ["3", "PKG_FACILITY_DIRECTORY validates IDs, values and status"],
    ["4", "Oracle changes business data when the rules pass"],
    ["5", "AUDIT_LOG records an ALLOWED or DENIED outcome"],
]
ft = Table(flow, colWidths=[12 * mm, 150 * mm])
ft.setStyle(TableStyle([
    ("BACKGROUND", (0, 0), (0, -1), TEAL),
    ("TEXTCOLOR", (0, 0), (0, -1), colors.white),
    ("FONTNAME", (0, 0), (0, -1), "Helvetica-Bold"),
    ("ALIGN", (0, 0), (0, -1), "CENTER"),
    ("FONTNAME", (1, 0), (1, -1), "Helvetica"),
    ("FONTSIZE", (0, 0), (-1, -1), 9.5),
    ("GRID", (0, 0), (-1, -1), 0.5, colors.HexColor("#B8CDC8")),
    ("TOPPADDING", (0, 0), (-1, -1), 7),
    ("BOTTOMPADDING", (0, 0), (-1, -1), 7),
]))
story += [ft, Spacer(1, 7 * mm), Paragraph("4. Auditing and triggers", styles["H1x"]), Paragraph("Allowed events are inserted in the caller transaction. A caller rollback also rolls back those allowed changes. Denied events use an autonomous transaction, so the attempt remains visible after the caller rolls back. TRG_AUDIT_LOG_IMMUTABLE rejects updates and deletes.", styles["Bodyx"]), Paragraph("A compound trigger audits multirow HOLIDAY changes without querying the mutating table row by row. Both trigger designs keep the controls inside Oracle.", styles["Bodyx"]), PageBreak()]

story += [
    Paragraph("5. SQL injection control", styles["H1x"]),
    Paragraph("The implementation uses typed procedure parameters, static SQL and APEX bind variables. No business procedure concatenates user values into executable SQL. A regression test passes a value containing an apostrophe and SQL comment text; Oracle stores it as data.", styles["Bodyx"]),
    Paragraph("6. Live test evidence", styles["H1x"]),
]
for item in [
    "Schedule and holiday denial tests passed.",
    "Autonomous denied-audit tests passed.",
    "Trigger immutability and compound-trigger tests passed.",
    "SQL injection value test passed.",
    "RHFF_APP table denial and secure-facade tests passed.",
    "The integrated baseline remained 600 facilities, 554 coordinate pairs, 27 missing names and 73 open reviews.",
]:
    story.append(Paragraph("• " + item, styles["Bulletx"]))
story += [
    Spacer(1, 5 * mm),
    Paragraph("7. Performance and trace", styles["H1x"]),
    Paragraph("Trace scripts enable SQL Trace with bind capture disabled, then disable it cleanly. The facility-name search used IDX_FACILITY_NAME_UPPER through an INDEX RANGE SCAN. Oracle reported plan hash 3238952664.", styles["Bodyx"]),
]
metrics = [["Metric", "Verified value"], ["Facilities", "600"], ["Coordinate pairs", "554"], ["Missing names", "27"], ["Open reviews", "73"], ["Rejected staging rows", "0"], ["Plan hash", "3238952664"]]
mt = Table(metrics, colWidths=[85 * mm, 55 * mm], repeatRows=1, hAlign="LEFT")
mt.setStyle(TableStyle([
    ("BACKGROUND", (0, 0), (-1, 0), ORANGE),
    ("TEXTCOLOR", (0, 0), (-1, 0), colors.white),
    ("FONTNAME", (0, 0), (-1, 0), "Helvetica-Bold"),
    ("FONTNAME", (0, 1), (0, -1), "Helvetica-Bold"),
    ("FONTSIZE", (0, 0), (-1, -1), 9.5),
    ("GRID", (0, 0), (-1, -1), 0.5, colors.HexColor("#D7C3AE")),
    ("ROWBACKGROUNDS", (0, 1), (-1, -1), [colors.white, colors.HexColor("#FFF5EA")]),
    ("TOPPADDING", (0, 0), (-1, -1), 6),
    ("BOTTOMPADDING", (0, 0), (-1, -1), 6),
]))
story += [mt, PageBreak(), Paragraph("8. Limitations and conclusion", styles["H1x"]), Paragraph("The controls protect an academic prototype on one local PDB. A production deployment would add centralized identity, encrypted network connections, backup procedures and operational monitoring. The submitted design still demonstrates the required PL/SQL security concepts in a small, explainable system.", styles["Bodyx"]), Paragraph("The central design decision is simple: the UI may request a change, but Oracle PL/SQL decides whether that change is valid, allowed and auditable.", styles["Callout"]), Paragraph("Repository evidence", styles["H2x"]), Paragraph("Security source: sql/05_security/. Tests: sql/07_tests/09 through 13. Live execution: docs/09_integration/live_execution_record.md. Audit demonstration: queries/audit_log_queries.sql.", styles["Small"])]

doc.build(story)

# Merge a final furniture layer onto every page.  This avoids a ReportLab edge
# case in which a page created after a complex table can visually obscure the
# running header even though it remains in the PDF text layer.
reader = PdfReader(str(BUILD_OUT))
writer = PdfWriter()
for page_number, page in enumerate(reader.pages, start=1):
    packet = BytesIO()
    overlay = pdf_canvas.Canvas(packet, pagesize=A4)
    overlay.setFillColor(GREEN)
    overlay.rect(0, A4[1] - 18 * mm, A4[0], 18 * mm, fill=1, stroke=0)
    overlay.setFillColor(colors.white)
    overlay.setFont("Helvetica-Bold", 9)
    overlay.drawString(18 * mm, A4[1] - 11.5 * mm, "RWANDA HEALTH FACILITY FINDER")
    overlay.setFillColor(colors.HexColor("#607873"))
    overlay.setFont("Helvetica", 8)
    overlay.drawString(18 * mm, 11 * mm, "Phase VI — Security, Auditing and Database Access")
    overlay.drawRightString(A4[0] - 18 * mm, 11 * mm, f"Page {page_number}")
    overlay.save()
    packet.seek(0)
    final_page = PageObject.create_blank_page(width=A4[0], height=A4[1])
    final_page.merge_page(page)
    final_page.merge_page(PdfReader(packet).pages[0])
    writer.add_page(final_page)
writer.add_metadata({
    "/Title": "Phase VI Report — Rwanda Health Facility Finder",
    "/Author": "Sangwa De Joie",
})
with OUT.open("wb") as handle:
    writer.write(handle)
print(OUT)
