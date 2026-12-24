// Runs only against the explicit developer QA export described by visual_story.gd.
const assert = require('node:assert/strict');
const fs = require('node:fs/promises');
const {chromium} = require('playwright');
const url = process.argv[2] || 'http://127.0.0.1:4173/story-qa/';
(async()=>{
 const browser=await chromium.launch({executablePath:process.env.CHROMIUM_EXECUTABLE || undefined,args:['--use-angle=swiftshader','--enable-unsafe-swiftshader']});
 const context=await browser.newContext({viewport:{width:844,height:390},deviceScaleFactor:3,hasTouch:true,isMobile:true});
 const page=await context.newPage(); const errors=[];
 page.on('pageerror',e=>errors.push(e.message));
 page.on('console',m=>{if(m.type()==='error')errors.push(m.text())});
 const wait=async()=>{await page.locator('#status[hidden]').waitFor({state:'attached',timeout:90000});await page.waitForFunction(()=>!!window.__redIslandQA);await page.locator('#canvas').focus()};
 const state=()=>page.evaluate(()=>window.__redIslandQA);
 const cdp=await context.newCDPSession(page);
 async function point(x,y,id=1){const b=await page.locator('#canvas').boundingBox();return {id,x:b.x+b.width*x/384,y:b.y+b.height*y/216}}
 async function tap(x,y){await cdp.send('Input.dispatchTouchEvent',{type:'touchStart',touchPoints:[await point(x,y)]});await cdp.send('Input.dispatchTouchEvent',{type:'touchEnd',touchPoints:[]})}
 async function shot(name){await page.screenshot({path:`build/browser-screenshots/red-island/${name}.png`,scale:'css'})}
 await fs.mkdir('build/browser-screenshots/red-island',{recursive:true});
 await page.goto(url);await wait();
 await page.keyboard.press('1');await page.waitForTimeout(350);await shot('01-empty-village');
 await page.keyboard.press('2');await page.waitForFunction(()=>window.__redIslandQA.actors===10);await page.waitForTimeout(300);await shot('02-gathering');
 await tap(350,176);await page.waitForFunction(()=>window.__redIslandQA.mode==='dialogue');
 assert.equal((await state()).line,0);
 const at=(await state()).at;
 await page.keyboard.down('ArrowRight');await page.waitForTimeout(250);await page.keyboard.up('ArrowRight');
 assert.deepEqual((await state()).at,at,'Dialogue locks movement');
 await shot('03-conversation');
 for(let i=0;i<7;i++){
  assert.equal((await state()).line,i);
  if(i===5){await tap(170,174);assert.equal((await state()).line,5,'Silence holds before advancing')}
  await page.waitForFunction(()=>window.__redIslandQA.wait===0 && window.__redIslandQA.reveal===-1);
  if(i%2)await page.keyboard.press('Space');else await tap(170,174);
  await page.waitForTimeout(70);
 }
 await page.waitForFunction(()=>window.__redIslandQA.mode==='');
 assert.equal((await state()).completed,true);
 assert.equal((await state()).pad,true,'Movement pad restored on phone');
 await page.keyboard.press('5');await page.waitForFunction(()=>window.__redIslandQA.actors===3);await page.waitForTimeout(450);await shot('04-aftermath');
 await page.keyboard.press('e');await page.waitForFunction(()=>window.__redIslandQA.mode==='dialogue');
 for(let i=0;i<2;i++){
  await page.waitForFunction(()=>window.__redIslandQA.wait===0 && window.__redIslandQA.reveal===-1);
  await tap(170,174);
 }
 await page.waitForFunction(()=>window.__redIslandQA.mode==='');
 assert.ok((await state()).entries.includes('salem_account'));
 await page.keyboard.down('ArrowDown');await page.waitForFunction(()=>window.__redIslandQA.at[1]>=607);await page.keyboard.up('ArrowDown');
 await page.keyboard.down('ArrowLeft');await page.waitForFunction(()=>window.__redIslandQA.at[0]<=650);await page.keyboard.up('ArrowLeft');await page.waitForTimeout(200);
 assert.equal((await state()).nearest,'npc:waiting_woman');
 await tap(350,176);await page.waitForFunction(()=>window.__redIslandQA.mode==='dialogue');await page.waitForFunction(()=>window.__redIslandQA.wait===0 && window.__redIslandQA.reveal===-1);await page.keyboard.press('e');await page.waitForTimeout(450);
 const entries=(await state()).entries;
 assert.deepEqual(entries,['shore_gathering','returned_sailor','salem_account','waiting_return']);
 await tap(45,16);await page.waitForFunction(()=>window.__redIslandQA.mode==='notebook');await page.waitForTimeout(300);await shot('05-notebook');
 await tap(325,190);await page.waitForTimeout(150);assert.ok((await state()).scroll>100,'Jump to latest memory');
 await tap(54,190);await page.waitForTimeout(150);assert.equal((await state()).scroll,0,'Jump to earliest memory');
 const stopped=(await state()).at;await page.keyboard.down('ArrowLeft');await page.waitForTimeout(200);await page.keyboard.up('ArrowLeft');assert.deepEqual((await state()).at,stopped);
 await cdp.send('Input.dispatchTouchEvent',{type:'touchStart',touchPoints:[await point(170,170)]});
 await cdp.send('Input.dispatchTouchEvent',{type:'touchMove',touchPoints:[await point(170,90)]});
 await cdp.send('Input.dispatchTouchEvent',{type:'touchEnd',touchPoints:[]});
 await page.waitForTimeout(150);assert.ok((await state()).scroll>0,'Touch scrolls notebook');await shot('06-notebook-scrolled');
 await page.keyboard.press('j');await page.waitForFunction(()=>window.__redIslandQA.mode==='');await page.waitForTimeout(250);
 await page.keyboard.press('j');await page.waitForFunction(()=>window.__redIslandQA.mode==='notebook');await page.waitForTimeout(300);await tap(340,28);await page.waitForFunction(()=>window.__redIslandQA.mode==='');
 await page.keyboard.press('0');await page.waitForTimeout(1600);await page.reload();await wait();
 assert.deepEqual((await state()).entries,entries,'Actual browser reload preserves observations');assert.equal((await state()).completed,true);
 await page.setViewportSize({width:390,height:844});await page.waitForTimeout(300);await tap(45,16);await page.waitForTimeout(300);await shot('07-notebook-portrait');
 assert.deepEqual(errors,[],'Browser runtime console remains clean');
 await browser.close();
 console.log('Browser-emulated phone passed: conversation and pauses, control locking/restoration, follow-ups, chronological notebook, touch scrolling, J, portrait and actual reload persistence.');
})().catch(e=>{console.error(e);process.exit(1)});
