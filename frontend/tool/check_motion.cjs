const { chromium } = require('../../.agents/skills/reanimate/scripts/node_modules/playwright');
const fs = require('node:fs');
const path = require('node:path');
const root = path.resolve('.reanimate/polpharma/check');
const base = process.env.CIVICOS_MOTION_URL || 'http://127.0.0.1:8765/motion/';
(async()=>{
 const browser=await chromium.launch({headless:true,executablePath:'/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'});
 for(const width of [1440,390]){
  const dir=path.join(root,String(width));fs.mkdirSync(dir,{recursive:true});
  const page=await browser.newPage({viewport:{width,height:900},deviceScaleFactor:1});
  await page.goto(base,{waitUntil:'networkidle'});await page.waitForTimeout(2000);
  const max=await page.evaluate(()=>document.documentElement.scrollHeight-innerHeight);
  for(let i=0;i<14;i++)for(const [name,fraction] of [['section',0.15],['transition',0.75]]){
   const phase=Math.min(13.99,i+fraction);
   const anchors=[0,1200,3500,4500,8200,10100,12900,17600,18500,20400,21300,22300,23229,24165,25063];
   const n=Math.floor(phase),y=anchors[n]+(anchors[Math.min(14,n+1)]-anchors[n])*(phase-n);
   await page.evaluate(y=>scrollTo(0,y),y/25225*max);
   await page.waitForTimeout(180);
   await page.screenshot({path:path.join(dir,`${String(i*2+(name==='transition'?1:0)).padStart(3,'0')}.png`)});
  }
  console.log(width,'captured 28 frames');await page.close();
 }
 await browser.close();
})().catch(e=>{console.error(e);process.exitCode=1});
