import fs from "node:fs/promises";
import path from "node:path";
import { Presentation, PresentationFile } from "@oai/artifact-tool";

const ROOT = path.resolve(import.meta.dirname, "..");
const OUT_DIR = path.join(ROOT, "docs", "presentation");
const BUILD_DIR = path.join(ROOT, ".presentation-build");
const PPTX = path.join(OUT_DIR, "GroupC_20251SEN209_DeJoie_RwandaHealthFacilityFinder_presentation.pptx");
const DRAFT_PPTX = path.join(BUILD_DIR, "presentation-draft.pptx");

const C = {
  bg: "#F4F8F7",
  white: "#FFFFFF",
  ink: "#173C38",
  body: "#425E59",
  teal: "#0B8072",
  teal2: "#59B7A8",
  pale: "#E5F2EF",
  orange: "#C66A2B",
  orangePale: "#FFF0E4",
  blue: "#0B73D1",
  line: "#C9DAD6",
  dark: "#102F2C",
};

const presentation = Presentation.create({ slideSize: { width: 1280, height: 720 } });

const ASSETS = {
  erd: new Uint8Array(await fs.readFile(path.join(ROOT, "docs", "design", "erd.png"))),
  process: new Uint8Array(await fs.readFile(path.join(ROOT, "docs", "business_process", "facility_review_process.png"))),
  apex: new Uint8Array(await fs.readFile(path.join(ROOT, "innovation", "screenshots", "apex_overview.png"))),
  pipeline: new Uint8Array(await fs.readFile(path.join(ROOT, "docs", "pipeline", "data_pipeline.png"))),
};

function addText(slide, text, left, top, width, height, options = {}) {
  const shape = slide.shapes.add({
    name: options.name,
    geometry: "textbox",
    position: { left, top, width, height },
    fill: "none",
    line: { style: "solid", fill: "none", width: 0 },
  });
  shape.text = text;
  shape.text.style = {
    fontFamily: "Arial",
    fontSize: options.fontSize || "18pt",
    bold: options.bold || false,
    color: options.color || C.body,
    alignment: options.alignment || "left",
  };
  return shape;
}

function addBox(slide, left, top, width, height, options = {}) {
  return slide.shapes.add({
    name: options.name,
    geometry: options.geometry || "roundRect",
    position: { left, top, width, height },
    fill: { type: "solid", color: options.fill || C.white },
    line: { style: "solid", fill: options.line || C.line, width: options.lineWidth ?? 1 },
  });
}

function addPill(slide, text, left, top, width, fill = C.pale, color = C.teal) {
  addBox(slide, left, top, width, 34, { fill, line: fill });
  addText(slide, text, left + 10, top + 6, width - 20, 24, { fontSize: "11pt", bold: true, color, alignment: "center" });
}

function addTitle(slide, number, title, subtitle = "") {
  slide.background.fill = C.bg;
  addText(slide, `PHASE 10  •  ${String(number).padStart(2, "0")}`, 58, 34, 300, 24, { fontSize: "10pt", bold: true, color: C.teal });
  addText(slide, title, 58, 62, 1110, 56, { fontSize: "30pt", bold: true, color: C.ink });
  if (subtitle) addText(slide, subtitle, 60, 120, 1080, 34, { fontSize: "14pt", color: C.body });
  addBox(slide, 58, 160, 1162, 3, { geometry: "rect", fill: C.teal, line: C.teal, lineWidth: 0 });
  addText(slide, String(number), 1175, 675, 40, 20, { fontSize: "10pt", color: C.body, alignment: "right" });
}

function addMetric(slide, value, label, left, top, color = C.teal, width = 235) {
  addBox(slide, left, top, width, 108, { fill: C.white, line: C.line });
  addText(slide, value, left + 18, top + 14, width - 36, 43, { fontSize: "27pt", bold: true, color });
  addText(slide, label, left + 18, top + 65, width - 36, 30, { fontSize: "12pt", color: C.body });
}

function addArrow(slide, left, top, width = 72) {
  addBox(slide, left, top, width, 38, { geometry: "rightArrow", fill: C.teal, line: C.teal, lineWidth: 0 });
}

function addNotes(slide, text) {
  slide.speakerNotes.text = text;
}

// 1 — Title
{
  const slide = presentation.slides.add();
  slide.background.fill = C.dark;
  addPill(slide, "DATABASE DEVELOPMENT WITH ORACLE PL/SQL", 66, 52, 420, "#1C4B46", "#BDE8DF");
  addText(slide, "Rwanda Health\nFacility Finder", 66, 130, 630, 190, { fontSize: "42pt", bold: true, color: C.white });
  addText(slide, "A small, explainable directory and data-quality review system built on 600 real Rwanda health-facility records.", 70, 342, 600, 96, { fontSize: "18pt", color: "#D5E7E3" });
  addText(slide, "Sangwa De Joie  •  20251SEN209  •  Group C\nOracle XE 21c / XEPDB1  •  APEX 24.2", 70, 538, 620, 76, { fontSize: "14pt", color: "#B9D3CE" });
  addBox(slide, 790, 92, 390, 500, { fill: "#174A44", line: "#2D6B63", lineWidth: 2 });
  addBox(slide, 855, 158, 258, 258, { geometry: "ellipse", fill: "#0E7166", line: "#59B7A8", lineWidth: 3 });
  addBox(slide, 962, 223, 46, 46, { geometry: "ellipse", fill: C.orange, line: C.orange, lineWidth: 0 });
  addBox(slide, 900, 315, 30, 30, { geometry: "ellipse", fill: C.white, line: C.white, lineWidth: 0 });
  addBox(slide, 1034, 326, 30, 30, { geometry: "ellipse", fill: C.white, line: C.white, lineWidth: 0 });
  addText(slide, "600", 875, 458, 220, 60, { fontSize: "35pt", bold: true, color: C.white, alignment: "center" });
  addText(slide, "verified project records", 850, 520, 270, 34, { fontSize: "13pt", color: "#C9E5DF", alignment: "center" });
  addNotes(slide, "Opening: introduce the project, student identity, Oracle PDB, and the single sentence purpose. Source: project README and live Oracle baseline.");
}

// 2 — Problem
{
  const slide = presentation.slides.add();
  addTitle(slide, 2, "The problem", "Public facility data is useful, but not automatically presentation-ready or easy to review.");
  const cards = [
    ["01", "Search friction", "A raw file is harder to search by facility name, type, province or district."],
    ["02", "Incomplete listings", "Some rows have missing names or coordinates and need a visible review process."],
    ["03", "Weak accountability", "Corrections need database rules and audit evidence, not silent spreadsheet edits."],
  ];
  cards.forEach(([n, h, b], i) => {
    const y = 198 + i * 132;
    addBox(slide, 62, y, 680, 108, { fill: C.white, line: C.line });
    addBox(slide, 82, y + 24, 58, 58, { geometry: "ellipse", fill: i === 2 ? C.orange : C.teal, line: "none", lineWidth: 0 });
    addText(slide, n, 89, y + 39, 44, 26, { fontSize: "13pt", bold: true, color: C.white, alignment: "center" });
    addText(slide, h, 165, y + 18, 520, 31, { fontSize: "18pt", bold: true, color: C.ink });
    addText(slide, b, 165, y + 53, 520, 42, { fontSize: "13pt", color: C.body });
  });
  addBox(slide, 790, 198, 390, 372, { fill: C.orangePale, line: "#E8B78F" });
  addText(slide, "Scope guardrails", 820, 226, 330, 38, { fontSize: "21pt", bold: true, color: C.orange });
  addText(slide, "✓ Facility directory only\n\n✓ Listing-quality reviews\n\n✓ Public, non-patient data\n\n✕ No medical diagnosis\n\n✕ No patient records", 824, 288, 320, 245, { fontSize: "16pt", color: C.ink });
  addNotes(slide, "Explain the problem in nontechnical terms. Stress that the system manages facility listings, not patients. Source: HDX dataset profile and project scope decisions.");
}

// 3 — Solution
{
  const slide = presentation.slides.add();
  addTitle(slide, 3, "The solution", "Visitors search; editors review; Oracle PL/SQL decides what is valid, allowed and auditable.");
  const blocks = [
    [86, C.pale, C.teal, "Visitor", "Search the directory\nView known public details"],
    [468, "#E8F1FC", C.blue, "Oracle APEX", "Five-page live interface\nBind-safe report filters"],
    [850, C.orangePale, C.orange, "Oracle PL/SQL", "Validate changes\nEnforce policy and audit"],
  ];
  blocks.forEach(([x, fill, accent, head, body]) => {
    addBox(slide, x, 230, 300, 230, { fill, line: accent, lineWidth: 2 });
    addBox(slide, x + 24, 254, 58, 58, { geometry: "ellipse", fill: accent, line: accent, lineWidth: 0 });
    addText(slide, head, x + 24, 332, 250, 36, { fontSize: "21pt", bold: true, color: C.ink });
    addText(slide, body, x + 24, 382, 250, 60, { fontSize: "14pt", color: C.body });
  });
  addArrow(slide, 390, 326, 68);
  addArrow(slide, 772, 326, 68);
  addBox(slide, 212, 512, 858, 90, { fill: C.dark, line: C.dark, lineWidth: 0 });
  addText(slide, "Design rule: the UI can request a change, but the database remains authoritative.", 250, 536, 780, 40, { fontSize: "19pt", bold: true, color: C.white, alignment: "center" });
  addNotes(slide, "Describe the three layers. Oracle APEX is the innovation and demonstration surface; all business rules remain in PL/SQL. Source: architecture and innovation documentation.");
}

// 4 — Data and design
{
  const slide = presentation.slides.add();
  addTitle(slide, 4, "Data and database design", "A deterministic 600-row extract from the real HDX Rwanda Healthsites dataset, normalized to 3NF.");
  addMetric(slide, "1,359", "source rows", 62, 198, C.teal);
  addMetric(slide, "600", "loaded project rows", 62, 324, C.orange);
  addMetric(slide, "0", "rejected staging rows", 62, 450, C.blue);
  addText(slide, "Core entities", 326, 198, 230, 30, { fontSize: "17pt", bold: true, color: C.ink });
  addText(slide, "Province → District → Facility\nFacility Type → Facility\nFacility → Listing Review\nReview Reason → Listing Review\nAll changes → Audit Log", 328, 242, 260, 180, { fontSize: "14pt", color: C.body });
  slide.images.add({ blob: ASSETS.erd, contentType: "image/png", alt: "Rwanda Health Facility Finder entity relationship diagram", fit: "contain", position: { left: 600, top: 188, width: 590, height: 430 } });
  addText(slide, "Source: HDX Rwanda Healthsites • ODbL 1.0", 62, 628, 650, 26, { fontSize: "11pt", color: C.body });
  addNotes(slide, "Show the real-data source, exact record counts, and the simplified ERD. Explain normalization using province and district as examples. Source: dataset card, data dictionary and live reconciliation.");
}

// 5 — Business process
{
  const slide = presentation.slides.add();
  addTitle(slide, 5, "Business process and swimlane", "One visible workflow connects visitor search, editor review and Oracle enforcement.");
  slide.images.add({ blob: ASSETS.process, contentType: "image/png", alt: "Facility search and listing review swimlane", fit: "contain", position: { left: 54, top: 176, width: 1170, height: 470 } });
  addText(slide, "Every allowed or denied editor action produces database evidence.", 305, 650, 670, 30, { fontSize: "14pt", bold: true, color: C.teal, alignment: "center" });
  addNotes(slide, "Walk left-to-right through the swimlane: visitor search; editor flags, corrects and closes; Oracle checks policy, validates data and writes audit. Source: business process diagram.");
}

// 6 — PL/SQL
{
  const slide = presentation.slides.add();
  addTitle(slide, 6, "PL/SQL is the main implementation", "Packages keep the logic small, typed and easy to demonstrate.");
  const cards = [
    [62, 204, "PKG_FACILITY_DIRECTORY", "Typed procedures for review and facility operations", C.teal],
    [62, 350, "PKG_SECURE_FACILITY_API", "Definer-rights facade with schedule and holiday checks", C.orange],
    [62, 496, "PKG_FACILITY_ANALYTICS", "Cursors, BULK COLLECT, FORALL and summary logic", C.blue],
  ];
  cards.forEach(([x, y, h, b, color]) => {
    addBox(slide, x, y, 540, 116, { fill: C.white, line: color, lineWidth: 2 });
    addBox(slide, x + 18, y + 20, 10, 76, { geometry: "rect", fill: color, line: color, lineWidth: 0 });
    addText(slide, h, x + 48, y + 18, 462, 31, { fontSize: "16pt", bold: true, color: C.ink });
    addText(slide, b, x + 48, y + 58, 450, 42, { fontSize: "13pt", color: C.body });
  });
  addBox(slide, 670, 204, 520, 408, { fill: C.dark, line: C.dark, lineWidth: 0 });
  addText(slide, "What the examiner can inspect", 710, 234, 440, 38, { fontSize: "21pt", bold: true, color: C.white });
  addText(slide, "• Procedures with IN parameters\n• Functions returning calculated values\n• Explicit cursors and exceptions\n• BULK COLLECT and FORALL\n• Window analytics\n• Static SQL with bind variables", 714, 298, 420, 230, { fontSize: "16pt", color: "#D8E9E5" });
  addPill(slide, "Business rules stay inside Oracle", 744, 558, 370, "#20544E", "#D1ECE6");
  addNotes(slide, "Open the package specifications during the live demo. Explain why typed parameters and static SQL reduce mistakes and injection risk. Source: sql/04_plsql and sql/05_security.");
}

// 7 — Security and audit
{
  const slide = presentation.slides.add();
  addTitle(slide, 7, "Triggers, security and audit", "Least privilege plus immutable evidence makes the demonstration trustworthy.");
  addBox(slide, 62, 198, 340, 190, { fill: C.pale, line: C.teal, lineWidth: 2 });
  addText(slide, "Allowed path", 88, 224, 280, 35, { fontSize: "21pt", bold: true, color: C.teal });
  addText(slide, "Working day + working time\nValid typed values\nBusiness change and audit commit together", 90, 278, 270, 82, { fontSize: "14pt", color: C.ink });
  addBox(slide, 438, 198, 340, 190, { fill: C.orangePale, line: C.orange, lineWidth: 2 });
  addText(slide, "Denied path", 464, 224, 280, 35, { fontSize: "21pt", bold: true, color: C.orange });
  addText(slide, "Weekend or holiday\nDirect table DML\nDenied evidence survives caller rollback", 466, 278, 270, 82, { fontSize: "14pt", color: C.ink });
  addBox(slide, 814, 198, 376, 190, { fill: "#E8F1FC", line: C.blue, lineWidth: 2 });
  addText(slide, "Trigger protection", 840, 224, 320, 35, { fontSize: "21pt", bold: true, color: C.blue });
  addText(slide, "Immutable AUDIT_LOG\nCompound HOLIDAY audit\nNo mutating-table error", 842, 278, 300, 82, { fontSize: "14pt", color: C.ink });
  addBox(slide, 62, 438, 1128, 148, { fill: C.dark, line: C.dark, lineWidth: 0 });
  addText(slide, "Verified demonstrations", 88, 460, 300, 30, { fontSize: "17pt", bold: true, color: C.white });
  addText(slide, "✓ RHFF_APP cannot modify core tables directly     ✓ Injection string is stored as data\n✓ Audit update/delete is rejected                    ✓ Denied OPEN_REVIEW is still visible after rollback", 90, 506, 1040, 60, { fontSize: "15pt", color: "#D8E9E5" });
  addNotes(slide, "Demonstrate a denied action and immediately query VW_AUDIT_ACTIVITY. Explain autonomous transaction only for denied evidence. Source: Phase VI report and live tests 09–13.");
}

// 8 — Innovation / live demo
{
  const slide = presentation.slides.add();
  addTitle(slide, 8, "Innovation: a live Oracle APEX interface", "The interface is connected to the secured Oracle views; it does not replace the PL/SQL rules.");
  addBox(slide, 52, 184, 820, 454, { fill: C.white, line: C.line, lineWidth: 2 });
  slide.images.add({ blob: ASSETS.apex, contentType: "image/png", alt: "Live Oracle APEX overview showing 600 facilities, 554 coordinates, 27 missing names and 73 reviews", fit: "contain", position: { left: 64, top: 196, width: 796, height: 430 } });
  addPill(slide, "LIVE EVIDENCE", 920, 194, 210, "#E8F1FC", C.blue);
  addText(slide, "Oracle APEX\n24.2", 914, 252, 250, 62, { fontSize: "19pt", bold: true, color: C.ink });
  addText(slide, "• APEX-account sign-in\n• Five focused pages\n• Searchable reports\n• Secured Oracle views\n• No secrets in Git", 916, 330, 260, 175, { fontSize: "15pt", color: C.body });
  addBox(slide, 902, 550, 284, 70, { fill: C.dark, line: C.dark, lineWidth: 0 });
  addText(slide, "UI requests → PL/SQL decides", 916, 572, 255, 28, { fontSize: "13pt", bold: true, color: C.white, alignment: "center" });
  addNotes(slide, "Live demo: sign in, show Overview, search Facility Directory, open Review Queue, then Audit Evidence. Source: live APEX application 102 and genuine export innovation/source/f102.sql.");
}

// 9 — Results and pipeline
{
  const slide = presentation.slides.add();
  addTitle(slide, 9, "Results and reproducible pipeline", "The same eight stages can rebuild, test and explain the project.");
  addMetric(slide, "600", "facilities", 62, 188, C.teal, 223);
  addMetric(slide, "554", "coordinate pairs", 296, 188, C.blue, 223);
  addMetric(slide, "27", "missing names", 530, 188, C.orange, 223);
  addMetric(slide, "73", "open reviews", 764, 188, C.teal, 223);
  addMetric(slide, "0", "rejected rows", 998, 188, C.blue, 223);
  slide.images.add({ blob: ASSETS.pipeline, contentType: "image/png", alt: "Eight-stage RHFF data pipeline", fit: "contain", position: { left: 55, top: 322, width: 1170, height: 326 } });
  addNotes(slide, "Point to each pipeline stage: source, design, Oracle setup, Python load, PL/SQL, security, APEX and evidence. Source: pipeline diagram and live integrated-state verification.");
}

// 10 — Conclusion
{
  const slide = presentation.slides.add();
  addTitle(slide, 10, "Conclusion and future work", "The project is small enough to explain, but complete enough to prove the required database concepts.");
  addBox(slide, 62, 198, 530, 340, { fill: C.white, line: C.teal, lineWidth: 2 });
  addText(slide, "What is complete", 90, 226, 450, 40, { fontSize: "22pt", bold: true, color: C.teal });
  addText(slide, "✓ Real Rwanda dataset\n\n✓ Normalized Oracle schema\n\n✓ Packages, functions, cursors and bulk SQL\n\n✓ Security, triggers and immutable audit\n\n✓ Live APEX innovation and reproducible evidence", 92, 286, 450, 214, { fontSize: "15pt", color: C.ink });
  addBox(slide, 626, 198, 562, 340, { fill: C.orangePale, line: C.orange, lineWidth: 2 });
  addText(slide, "Future work", 654, 226, 470, 40, { fontSize: "22pt", bold: true, color: C.orange });
  addText(slide, "• Add a verified, regularly updated source\n\n• Improve the map page with native spatial layers\n\n• Add centralized identity and backups\n\n• Keep patient data explicitly out of scope", 656, 286, 470, 190, { fontSize: "16pt", color: C.ink });
  addBox(slide, 174, 580, 930, 74, { fill: C.dark, line: C.dark, lineWidth: 0 });
  addText(slide, "A clear directory, a controlled review process, and Oracle evidence for every important action.", 208, 590, 860, 52, { fontSize: "17pt", bold: true, color: C.white, alignment: "center" });
  addNotes(slide, "Close with the achieved outcome, the limits, and one realistic future improvement. Invite questions, then keep the live SQL and APEX tabs ready.");
}

await fs.mkdir(OUT_DIR, { recursive: true });
await fs.mkdir(BUILD_DIR, { recursive: true });

for (const [index, slide] of presentation.slides.items.entries()) {
  const stem = `slide-${String(index + 1).padStart(2, "0")}`;
  const png = await presentation.export({ slide, format: "png", scale: 1 });
  await fs.writeFile(path.join(BUILD_DIR, `${stem}.png`), new Uint8Array(await png.arrayBuffer()));
}

const pptx = await PresentationFile.exportPptx(presentation);
await fs.rm(DRAFT_PPTX, { force: true });
await pptx.save(DRAFT_PPTX);
await fs.copyFile(DRAFT_PPTX, PPTX);
console.log(`${PPTX}: ${presentation.slides.items.length} slides`);
