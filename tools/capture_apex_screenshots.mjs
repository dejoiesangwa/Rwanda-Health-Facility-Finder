import fs from "node:fs/promises";
import path from "node:path";
import { chromium } from "playwright";

const root = path.resolve(import.meta.dirname, "..");
const outputDir = path.join(root, "innovation", "screenshots");
const finalDir = path.join(root, "screenshots");
const user = process.env.RHFF_APEX_USER;
const password = process.env.RHFF_APEX_PASSWORD;
const baseUrl = process.env.RHFF_APEX_URL || "http://127.0.0.1:8181/ords/f?p=102:1";

if (!user || !password) {
  throw new Error("RHFF_APEX_USER and RHFF_APEX_PASSWORD are required");
}

await fs.mkdir(outputDir, { recursive: true });
await fs.mkdir(finalDir, { recursive: true });

const browser = await chromium.launch({
  headless: true,
  executablePath: "C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe",
});

try {
  const page = await browser.newPage({ viewport: { width: 1440, height: 900 }, deviceScaleFactor: 1 });
  page.setDefaultTimeout(60_000);
  console.log(`Opening ${baseUrl}`);
  await page.goto(baseUrl, { waitUntil: "commit", timeout: 60_000 });
  console.log(`Committed ${page.url()}`);

  await page.locator("#P9999_USERNAME").waitFor({ state: "visible", timeout: 60_000 });
  console.log("Login form visible");
  await page.locator("#P9999_USERNAME").fill(user);
  await page.locator("#P9999_PASSWORD").fill(password);
  const buttons = await page.locator("button, input[type=submit]").evaluateAll((items) =>
    items.map((item) => ({ id: item.id, text: item.textContent?.trim(), value: item.value }))
  );
  console.log(`Login controls: ${JSON.stringify(buttons)}`);
  const loginButton = page.getByRole("button", { name: /sign in|login/i }).first();
  await loginButton.click();
  try {
    await page.waitForURL((url) => /[?&]p=102:(1|OVERVIEW):/i.test(url.toString()), { timeout: 60_000 });
  } catch (error) {
    console.log(`Login result URL: ${page.url()}`);
    console.log(`Login result text: ${(await page.locator("body").innerText()).slice(0, 1200)}`);
    throw error;
  }
  console.log(`Login completed at ${page.url()}`);
  await page.waitForLoadState("networkidle", { timeout: 120_000 }).catch(() => {});

  const requiredTitle = page.getByText("Verified Project Results", { exact: true });
  await requiredTitle.waitFor({ state: "visible", timeout: 120_000 });

  async function capture(name) {
    const target = path.join(outputDir, name);
    await page.screenshot({ path: target, fullPage: true });
    await fs.copyFile(target, path.join(finalDir, name));
    console.log(`${name}: ${await page.title()} | ${page.url()}`);
  }

  await capture("apex_overview.png");

  const sessionId = new URL(page.url()).searchParams.get("p")?.split(":")[2];
  if (!sessionId) throw new Error(`Could not extract APEX session from ${page.url()}`);
  const appPage = (pageId) => `http://127.0.0.1:8181/ords/f?p=102:${pageId}:${sessionId}:::::`;

  await page.goto(appPage(2), { waitUntil: "commit", timeout: 60_000 });
  await page.getByText("Search Rwanda Health Facilities", { exact: true }).waitFor({ state: "visible" });
  await page.waitForLoadState("networkidle", { timeout: 120_000 }).catch(() => {});
  await capture("apex_facility_directory.png");

  await page.goto(appPage(4), { waitUntil: "commit", timeout: 60_000 });
  await page.getByText("Listing Quality Reviews", { exact: true }).waitFor({ state: "visible" });
  await page.waitForLoadState("networkidle", { timeout: 120_000 }).catch(() => {});
  await capture("apex_review_queue.png");

  await page.goto(appPage(5), { waitUntil: "commit", timeout: 60_000 });
  await page.getByText("Allowed and Denied Database Actions", { exact: true }).waitFor({ state: "visible" });
  await page.waitForLoadState("networkidle", { timeout: 120_000 }).catch(() => {});
  await capture("apex_audit_evidence.png");
} finally {
  await browser.close();
}
