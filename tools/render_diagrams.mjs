import fs from "node:fs/promises";
import path from "node:path";
import sharp from "sharp";

const root = process.cwd();
const diagrams = [
  ["docs/pipeline/data_pipeline.svg", "docs/pipeline/data_pipeline.png", 1600],
  ["docs/business_process/facility_review_process.svg", "docs/business_process/facility_review_process.png", 1600],
  ["docs/design/erd.svg", "docs/design/erd.png", 1600],
];

for (const [source, target, width] of diagrams) {
  const sourcePath = path.join(root, source);
  const targetPath = path.join(root, target);
  await fs.mkdir(path.dirname(targetPath), { recursive: true });
  await sharp(sourcePath).resize({ width }).png({ compressionLevel: 9 }).toFile(targetPath);
  console.log(`rendered ${target}`);
}
