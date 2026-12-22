const assert=require('node:assert/strict');
const fs=require('node:fs/promises');
const {chromium}=require('playwright');
(async()=>{
 const browser=await chromium.launch({executablePath:process.env.CHROMIUM_EXECUTABLE||undefined,args:['--use-angle=swiftshader','--enable-unsafe-swiftshader']});
 const context=await browser.newContext({viewport:{width:844,height:390},deviceScaleFactor:3,isMobile:true,hasTouch:true});
 const page=await context.newPage();const errors=[];
 page.on('pageerror',e=>errors.push(e.message));page.on('console',m=>{if(m.type()==='error')errors.push(m.text())});
 const cdp=await context.newCDPSession(page);
 const state=()=>page.evaluate(()=>window.__redIslandQA);
 async function ready(){await page.locator('#status[hidden]').waitFor({state:'attached',timeout:90000});await page.waitForFunction(()=>!!window.__redIslandQA);await page.locator('#canvas').focus()}
 async function point(x,y){const b=await page.locator('#canvas').boundingBox();return {id:1,x:b.x+b.width*x/384,y:b.y+b.height*y/216}}
 async function tap(x,y){await cdp.send('Input.dispatchTouchEvent',{type:'touchStart',touchPoints:[await point(x,y)]});await cdp.send('Input.dispatchTouchEvent',{type:'touchEnd',touchPoints:[]})}
 async function swipe(amount){await cdp.send('Input.dispatchTouchEvent',{type:'touchStart',touchPoints:[await point(170,140)]});await cdp.send('Input.dispatchTouchEvent',{type:'touchMove',touchPoints:[await point(170,140-amount)]});await cdp.send('Input.dispatchTouchEvent',{type:'touchEnd',touchPoints:[]});await page.waitForTimeout(80)}
 async function row(id){await page.waitForTimeout(260);for(let i=0;i<12;i++){const q=await state();const index=q.rows.findIndex(r=>r.id===id);assert.ok(index>=0,`Row ${id} exists in ${q.panel_title}`);const y=48+index*39-q.panel_scroll+17;if(y<55){await swipe(-85);continue}if(y>177){await swipe(85);continue}await tap(120,y);await page.waitForTimeout(100);return}throw Error('Could not reach menu row '+id)}
 async function menu(){await page.waitForTimeout(280);await tap(345,16);await page.waitForFunction(()=>window.__redIslandQA.mode==='panel')}
 async function close(){await page.waitForTimeout(280);await tap(340,28);await page.waitForFunction(()=>window.__redIslandQA.mode==='')}
 async function shot(name){await page.screenshot({path:`build/browser-screenshots/v003/${name}.png`,scale:'css'})}
 async function keyUntil(key,fn){await page.keyboard.down(key);await page.waitForFunction(fn);await page.keyboard.up(key)}
 async function devMenu(){await page.keyboard.press('F8');await page.waitForFunction(()=>window.__redIslandQA.mode==='panel')}
 await fs.mkdir('build/browser-screenshots/v003',{recursive:true});
 await page.goto('http://127.0.0.1:4173/story-qa/');await ready();await page.keyboard.press('0');await page.waitForTimeout(200);
 assert.equal((await state()).zone,'dates_sleep');assert.equal((await state()).version,'0.0.3');await shot('01-home-morning');
 await keyUntil('ArrowUp',()=>window.__redIslandQA.at[1]<=95);
 await keyUntil('ArrowRight',()=>window.__redIslandQA.at[0]>=239);
 await page.waitForTimeout(180);assert.equal((await state()).nearest,'mandoos');
 await tap(350,176);await page.waitForFunction(()=>window.__redIslandQA.mode==='storage');await page.waitForTimeout(250);
 assert.ok((await state()).chest.includes('mandoos_open'));const paused=(await state()).minutes;await page.waitForTimeout(200);assert.equal((await state()).minutes,paused);await shot('02-empty-mandoos');await close();
 await menu();await row('save');await shot('03-save-slots');await row('write:1');await page.waitForFunction(()=>window.__redIslandQA.mode==='');
 const manual=(await state()).save1;assert.ok(manual>=420);
 // Enter through the actual mobile gesture, not a test shortcut.
 for(let i=0;i<5;i++){await tap(190,207);await page.waitForTimeout(70)}
 await page.waitForFunction(()=>window.__redIslandQA.mode==='panel');await row('dev:enter');
 await row('dev:checkpoints');await row('dev:preset:gathering');await page.waitForFunction(()=>window.__redIslandQA.dev && window.__redIslandQA.mode==='');
 await shot('04-named-cast');
 await tap(350,176);await page.waitForFunction(()=>window.__redIslandQA.mode==='dialogue');assert.equal((await state()).speaker,'Aisha');
 const speakers=['Aisha','Rashid (Pearl diver)','Salem (Fisherman)','Rashid (Pearl diver)','Saeed','Rashid (Pearl diver)','Hamad (Elder)'];
 for(let i=0;i<7;i++){assert.equal((await state()).speaker,speakers[i]);await page.waitForFunction(()=>window.__redIslandQA.wait===0);if(i===1)await shot('05-rashid-dialogue');await tap(170,174);await page.waitForTimeout(70)}
 await page.waitForFunction(()=>window.__redIslandQA.mode==='');await devMenu();await row('dev:time');await row('dev:hour:20');await page.waitForFunction(()=>window.__redIslandQA.mode==='');await shot('06-night-shore');
 await devMenu();await row('dev:travel');await row('dev:go:dates_sleep');await page.waitForFunction(()=>window.__redIslandQA.mode==='');await shot('07-home-night');
 await keyUntil('ArrowLeft',()=>window.__redIslandQA.at[0]<=145);await keyUntil('ArrowUp',()=>window.__redIslandQA.at[1]<=111);
 await page.waitForTimeout(150);assert.equal((await state()).nearest,'bed');await tap(350,176);await page.waitForFunction(()=>window.__redIslandQA.mode==='panel');assert.equal((await state()).panel_title,'Rest until you wake?');
 const beforeSleep=(await state()).minutes;await row('confirm');await page.waitForFunction(()=>window.__redIslandQA.sleep_night!==-999 && !window.__redIslandQA.transition);assert.ok((await state()).minutes-beforeSleep>=180);
 await devMenu();await row('dev:exit');await page.waitForFunction(()=>!window.__redIslandQA.dev && window.__redIslandQA.mode==='');assert.equal((await state()).save1,manual);assert.equal((await state()).zone,'dates_sleep');assert.ok((await state()).minutes<600,'Normal clock restored after testing');
 await menu();await row('load');await row('load:1');await row('confirm');await page.waitForFunction(()=>window.__redIslandQA.mode==='');
 for(const slot of ['2','3']){await menu();await row('save');await row('write:'+slot);await page.waitForFunction(()=>window.__redIslandQA.mode==='')}
 assert.ok((await state()).save2>=420 && (await state()).save3>=420);
 // Explicitly enable persistence for this QA fixture, then test the actual Web filesystem.
 await page.keyboard.press('0');await page.waitForTimeout(1800);await page.reload();await ready();await page.keyboard.press('0');await page.waitForTimeout(200);assert.equal((await state()).save1,manual);assert.ok((await state()).save2>=420 && (await state()).save3>=420);assert.equal((await state()).zone,'dates_sleep');
 await menu();await row('delete');await row('delete:1');await row('cancel');assert.equal((await state()).save1,manual);await row('delete');await row('delete:1');await row('confirm');assert.equal((await state()).save1,-1);assert.ok((await state()).save2>=420);await close();
 await page.setViewportSize({width:390,height:844});await page.waitForTimeout(350);await shot('08-portrait-clock');
 assert.deepEqual(errors,[]);await browser.close();
 console.log('Phone-emulated foundation passed: home, mandoos, named cast, clock pause, night lighting, sleep, mobile developer gesture, isolated checkpoints, three save slots, confirmed deletion, actual reload and portrait HUD.');
})().catch(e=>{console.error(e);process.exit(1)});
