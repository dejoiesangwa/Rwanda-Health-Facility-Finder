import fs from "node:fs/promises";
import path from "node:path";
import { pathToFileURL } from "node:url";

const ROOT = path.resolve(import.meta.dirname, "..");
const SKILL_DIR = "C:\\Users\\mahor\\.codex\\plugins\\cache\\openai-primary-runtime\\presentations\\26.1209.11451\\skills\\presentations";
const RUNTIME_PYTHON = "C:\\Users\\mahor\\.cache\\codex-runtimes\\codex-primary-runtime\\dependencies\\python\\python.exe";
process.env.RUNTIME_NODE_MODULES = "C:\\Users\\mahor\\.cache\\codex-runtimes\\codex-primary-runtime\\dependencies\\node\\node_modules";
const FINAL_PPTX = path.join(
  ROOT,
  "docs",
  "presentation",
  "GroupC_20251SEN209_DeJoie_RwandaHealthFacilityFinder_presentation.pptx",
);
const stagingDir = path.join(ROOT, ".codex-finalizer");
const candidatePath = path.join(stagingDir, "candidate.pptx");
const validatedPath = path.join(ROOT, "docs", "presentation", ".validated-presentation.pptx");
const receiptPath = path.join(stagingDir, `${path.basename(FINAL_PPTX)}.validation.json`);

const { finalizePresentation } = await import(
  pathToFileURL(path.join(SKILL_DIR, "container_tools", "artifact_tool_utils.mjs")).href
);

await fs.mkdir(stagingDir, { recursive: true });
await fs.copyFile(FINAL_PPTX, candidatePath);
await fs.rm(validatedPath, { force: true });
await fs.rm(receiptPath, { force: true });

const requirements = {
  explicitTotalSlideCount: 10,
  maxTotalSlideCount: 10,
  requiredNativeTableOwnerSlides: [],
  requiredNativeChartOwnerSlides: [],
};

const result = await finalizePresentation({
  ...requirements,
  workspaceDir: ROOT,
  candidatePath,
  finalPath: validatedPath,
  pythonExecutable: RUNTIME_PYTHON,
  integrityValidatorPath: path.join(SKILL_DIR, "container_tools", "inspect_presentation_package_integrity.py"),
  layoutValidatorPath: path.join(SKILL_DIR, "container_tools", "inspect_presentation_layout_geometry.py"),
  layoutArgs: [
    "--expected-slide-size-emu",
    "12192000,6858000",
    "--validate-bullet-geometry",
  ],
  requiredNativeTableOwnerSlides: [],
  fontPolicy: { basis: "design", families: ["Arial"] },
  verifyArtifactToolImport: true,
  receiptPath,
});

await fs.copyFile(validatedPath, FINAL_PPTX);
await fs.rm(validatedPath, { force: true });

console.log(JSON.stringify(result, null, 2));
