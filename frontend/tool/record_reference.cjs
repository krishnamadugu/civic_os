// Record the reference homepage at 1440×900 with pauses and pointer probes.
// Run: node frontend/tool/record_reference.cjs
const { chromium } = require('../../.agents/skills/reanimate/scripts/node_modules/playwright');
const fs = require('node:fs');
const path = require('node:path');
const out = path.resolve(process.env.RECORD_OUT || '.reanimate/polpharma/ref');
fs.mkdirSync(out, { recursive: true });
const sleep = ms => new Promise(resolve => setTimeout(resolve, ms));
(async () => {
  const browser = await chromium.launch({ headless: true, executablePath: '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome' });
  const context = await browser.newContext({
    viewport: { width: 1440, height: 900 }, deviceScaleFactor: 1,
    recordVideo: { dir: out, size: { width: 1440, height: 900 } },
  });
  const page = await context.newPage();
  const start = Date.now();
  const log = [];
  await page.goto(process.env.RECORD_URL || 'https://www.polpharmabiologics.com/', { waitUntil: 'domcontentloaded', timeout: 60000 });
  await sleep(10000);
  const reject = page.getByText('Reject All', { exact: true });
  if (await reject.count()) await reject.last().click({ timeout: 2000 }).catch(() => {});
  async function sweep() {
    await page.mouse.move(100, 360);
    await page.mouse.move(1280, 360, { steps: 28 });
  }
  async function drag() {
    await page.mouse.move(690, 460);
    await page.mouse.down();
    await page.mouse.move(790, 490, { steps: 12 });
    await page.mouse.up();
  }
  async function stop(i) {
    const metrics = await page.evaluate(() => ({ y: scrollY, height: document.documentElement.scrollHeight, viewport: innerHeight }));
    const row = { stop: i, elapsedSeconds: +((Date.now() - start) / 1000).toFixed(2), ...metrics };
    log.push(row);
    console.log(JSON.stringify(row));
    await page.screenshot({ path: path.join(out, `stop-${String(i).padStart(2,'0')}.png`) });
    await sleep(4000);
    await sweep();
    await drag();
  }
  await sweep();
  await stop(0);
  let previous = -1;
  for (let i = 1; i <= 80; i++) {
    await page.mouse.wheel(0, 780);
    await sleep(550);
    await stop(i);
    const m = log.at(-1);
    if (m.y <= previous + 2 || m.y + m.viewport >= m.height - 2) break;
    previous = m.y;
  }
  fs.writeFileSync(path.join(out, 'stops.json'), JSON.stringify(log, null, 2));
  const video = await page.video();
  await context.close();
  const videoPath = await video.path();
  fs.copyFileSync(videoPath, path.join(out, 'video.webm'));
  await browser.close();
  console.log(`recorded ${log.length} stops; ${log.at(-1).y + log.at(-1).viewport >= log.at(-1).height ? 'bottom reached' : 'bottom uncertain'}`);
})().catch(e => { console.error(e); process.exitCode = 1; });
