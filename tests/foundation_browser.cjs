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
 async function shot(name){await page.screenshot({path:`build/browser-screenshots/v0010/${name}.png`,scale:'css'})}
 async function keyUntil(key,fn,arg){await page.keyboard.down(key);try{await page.waitForFunction(fn,arg)}finally{await page.keyboard.up(key)}}
 async function devMenu(){await page.keyboard.press('F8');await page.waitForFunction(()=>window.__redIslandQA.mode==='panel')}
 await fs.mkdir('build/browser-screenshots/v0010',{recursive:true});
 await page.goto('http://127.0.0.1:4173/story-qa/');await ready();await page.keyboard.press('0');await page.waitForTimeout(200);
 assert.equal((await state()).zone,'dates_sleep');assert.equal((await state()).version,'0.0.10');await shot('01-home-morning');
 await keyUntil('ArrowUp',()=>window.__redIslandQA.at[1]<=95);
 await keyUntil('ArrowRight',()=>window.__redIslandQA.at[0]>=239);
 await page.waitForTimeout(180);assert.equal((await state()).nearest,'mandoos');
 await tap(350,176);await page.waitForFunction(()=>window.__redIslandQA.mode==='storage');await page.waitForTimeout(250);
 assert.ok((await state()).chest.includes('mandoos_open'));const paused=(await state()).minutes;await page.waitForTimeout(200);assert.equal((await state()).minutes,paused);await shot('02-empty-mandoos');await close();
 await menu();assert.ok(!(await state()).rows.some(r=>r.id==='save'||r.id==='load'));await row('settings');
 await row('typewriter');assert.equal((await state()).typewriter,false);await shot('03-settings');await close();
 // Enter testing from the open floor so browser frame pacing cannot leave the old save against the chest.
 await keyUntil('ArrowDown',()=>window.__redIslandQA.at[1]>=114);
 await page.keyboard.press('0');await page.waitForTimeout(300);
 const saved=(await state()).autosave;assert.ok(saved>=420);
 // Enter through the actual mobile gesture, not a test shortcut.
 for(let i=0;i<5;i++){await tap(190,207);await page.waitForTimeout(70)}
 await page.waitForFunction(()=>window.__redIslandQA.mode==='panel');await row('dev:enter');
 await row('dev:checkpoints');await row('dev:preset:gathering');await page.waitForFunction(()=>window.__redIslandQA.dev && window.__redIslandQA.mode==='');
 await shot('04-named-cast');
 await tap(350,176);await page.waitForFunction(()=>window.__redIslandQA.mode==='dialogue');assert.equal((await state()).speaker,'Aisha');
 const speakers=['Aisha','Rashed (Pearl diver)','Salem (Fisherman)','Rashed (Pearl diver)','Saeed','Rashed (Pearl diver)','Hamad (Elder)'];
 for(let i=0;i<7;i++){assert.equal((await state()).speaker,speakers[i]);await page.waitForFunction(()=>window.__redIslandQA.wait===0);if(i===1)await shot('05-rashed-dialogue');await tap(170,174);await page.waitForTimeout(70)}
 await page.waitForFunction(()=>window.__redIslandQA.mode==='');await devMenu();await row('dev:time');await row('dev:hour:20');await page.waitForFunction(()=>window.__redIslandQA.mode==='');await shot('06-night-shore');
 await devMenu();await row('dev:travel');await row('dev:go:dates_sleep');await page.waitForFunction(()=>window.__redIslandQA.mode==='');await shot('07-home-night');
 await keyUntil('ArrowLeft',()=>window.__redIslandQA.at[0]<=145);await keyUntil('ArrowUp',()=>window.__redIslandQA.at[1]<=111);
 await page.waitForTimeout(150);assert.equal((await state()).nearest,'bed');await tap(350,176);await page.waitForFunction(()=>window.__redIslandQA.mode==='panel');assert.equal((await state()).panel_title,'Rest until you wake?');
 const beforeSleep=(await state()).minutes;await row('confirm');await page.waitForFunction(()=>window.__redIslandQA.sleep_night!==-999 && !window.__redIslandQA.transition);assert.ok((await state()).minutes-beforeSleep>=180);
 await devMenu();await row('dev:exit');await page.waitForFunction(()=>!window.__redIslandQA.dev && window.__redIslandQA.mode==='');
 assert.equal((await state()).autosave,saved,'Developer actions leave normal autosave unchanged');
 assert.equal((await state()).zone,'dates_sleep');assert.ok((await state()).minutes<600);
 // Seed a normal completed gathering, then walk across the invisible threshold.
 await page.keyboard.press('5');await page.keyboard.press('7');
 await keyUntil('ArrowRight',()=>window.__redIslandQA.zone==='endless_sea');
 await page.waitForFunction(()=>!window.__redIslandQA.transition);await shot('08-endless-sea');
 const entryTime=(await state()).minutes;
 await page.waitForTimeout(350);assert.equal((await state()).minutes,entryTime);
 // Reloading before the return recovers on the dock with the encounter still available.
 await page.waitForTimeout(1500);await page.reload();await ready();
 assert.equal((await state()).zone,'village');assert.ok((await state()).at[0]<725);assert.equal((await state()).sea_done,false);
 assert.equal((await state()).typewriter,false,'Settings survive reload independently');
 await page.keyboard.press('0');
 await keyUntil('ArrowRight',()=>window.__redIslandQA.zone==='endless_sea');
 await page.waitForFunction(()=>!window.__redIslandQA.transition);
 await keyUntil('ArrowLeft',()=>window.__redIslandQA.zone==='village');
 await page.waitForFunction(()=>!window.__redIslandQA.transition);
 assert.equal((await state()).sea_done,true);assert.ok((await state()).entries.includes('endless_sea_swimmers'));
 await waitForDurableSave(['endless_sea_swimmers']);await page.reload();await ready();
 assert.equal((await state()).sea_done,true);assert.ok((await state()).entries.includes('endless_sea_swimmers'));
 await menu();await row('restart');await row('confirm');await page.waitForFunction(()=>window.__redIslandQA.zone==='dates_sleep');
 assert.deepEqual((await state()).entries,[]);assert.equal((await state()).typewriter,false,'Restart preserves settings');
 await page.keyboard.press('0');
 // The positions below are the QA fixture. Borrowing and digging go through the same touch input as normal play.
 await page.keyboard.press('F2');await page.waitForFunction(()=>window.__redIslandQA.zone==='village');await shot('09-fisher-sign-outside');
 await page.keyboard.press('F4');await page.waitForFunction(()=>window.__redIslandQA.nearest==='alya_savings');await shot('10-three-stones-before-shovel');
 await tap(350,176);assert.ok(!(await state()).entries.includes('alya_savings'));
 await page.keyboard.press('F3');await page.waitForFunction(()=>window.__redIslandQA.zone==='weaver');await shot('11-shovel-from-courtyard-entrance');
 await keyUntil('ArrowLeft',()=>window.__redIslandQA.nearest==='shovel');await page.waitForTimeout(400);await tap(350,176);
 await page.waitForFunction(()=>window.__redIslandQA.entries.includes('borrowed_shovel'));
 for (const [key,id,image] of [['F4','alya_savings','12-three-stones'],['F5','sailor_bundle','13-diving-cord'],['F6','shell_fossil','14-fossil'],['F7','living_coral','15-shoreline-coral']]){
  await page.keyboard.press(key);await page.waitForFunction(id=>window.__redIslandQA.nearest===id,id);
  await page.waitForTimeout(400);await shot(image);
  await tap(350,176);
  await page.waitForFunction(id=>window.__redIslandQA.entries.includes(id) && window.__redIslandQA.mode==='',id);
 }
 const buriedEntries=['borrowed_shovel','alya_savings','sailor_bundle','shell_fossil','living_coral'];
 await waitForDurableSave(buriedEntries);
 await page.reload();await ready();
 assert.deepEqual((await state()).entries,buriedEntries,'Excavation memories survive a real browser reload in order');
 await menu();await row('restart');await row('confirm');await page.waitForFunction(()=>window.__redIslandQA.zone==='dates_sleep');
 await page.keyboard.press('F10');
 await page.waitForFunction(()=>window.__redIslandQA.nearest==='pearl_cache');
 await shot('16-shell-cache');
 await page.keyboard.press('0');
 await page.keyboard.press('F9');
 await page.waitForFunction(()=>window.__redIslandQA.nearest==='final_enter');
 await page.waitForTimeout(350);await tap(350,176);await row('confirm');
 await page.waitForFunction(()=>window.__redIslandQA.zone==='final_sea' && !window.__redIslandQA.transition);
 await waitForDurableSave(['final_sea_visit']);
 await page.reload();await ready();await page.keyboard.press('0');
 assert.equal((await state()).zone,'final_sea','Final sea has a real reload checkpoint');
 assert.ok(!(await state()).entries.includes('final_choice'));
 await shot('17-final-sea');
 for(const id of ['final_juma','final_bilal','final_majid','final_handoff']){
  await keyUntil('ArrowRight',target=>window.__redIslandQA.nearest===target || window.__redIslandQA.at[0]>=340,id);
  await page.waitForTimeout(400);await tap(350,176);
 }
 await page.waitForFunction(()=>window.__redIslandQA.mode==='dialogue');
 for(let i=0;i<3;i++){
  await page.waitForTimeout(380);await tap(170,174);
 }
 await page.waitForFunction(()=>window.__redIslandQA.entries.includes('final_context'));
 await page.waitForFunction(()=>window.__redIslandQA.interaction_ready);
 await tap(350,176);await page.waitForFunction(()=>window.__redIslandQA.mode==='panel');await row('cancel');
 await page.waitForFunction(()=>window.__redIslandQA.mode==='');
 assert.ok(!(await state()).entries.includes('final_choice'));
 await page.waitForFunction(()=>window.__redIslandQA.interaction_ready);
 await tap(350,176);await page.waitForFunction(()=>window.__redIslandQA.mode==='panel');await row('confirm');
 await page.waitForFunction(()=>window.__redIslandQA.entries.includes('final_choice') && !window.__redIslandQA.transition);
 await waitForDurableSave(['final_choice']);
 await page.reload();await ready();await page.keyboard.press('0');
 assert.equal((await state()).zone,'final_sea');
 assert.equal((await state()).entries.filter(id=>id==='final_choice').length,1);
 await keyUntil('ArrowLeft',()=>window.__redIslandQA.ending_frame || window.__redIslandQA.at[0]<=89);
 await page.waitForFunction(()=>window.__redIslandQA.ending_frame);
 await page.waitForTimeout(1150);await shot('18-transformation');
 await page.keyboard.press('Space');
 await page.waitForFunction(()=>window.__redIslandQA.panel_title.includes('The Last Pearl'));
 await shot('19-credits');await close();
 await page.waitForFunction(()=>window.__redIslandQA.pad);
 await waitForDurableSave(['last_shore']);
 await page.reload();await ready();
 assert.equal((await state()).zone,'village');
 assert.equal((await state()).ending_frame,false);
 assert.equal((await state()).entries.filter(id=>id==='last_shore').length,1);
 await page.setViewportSize({width:390,height:844});await page.waitForTimeout(350);await shot('08-portrait-clock');
 assert.deepEqual(errors,[]);await browser.close();
 console.log('Phone-emulated foundation and finale passed: home, mandoos, named cast, clock pause, night lighting, sleep, mobile developer gesture, isolated checkpoints, autosave, settings, Endless Sea recovery, excavation and reload, confirmed restart and portrait HUD.');

 // A Godot file write returns before IndexedDB flushes. Wait for the durable
 // snapshot before reloading, rather than relying on a fixed browser delay.
 function durableSaveContains(ids){return page.evaluate(async ids=>{
  const database=(await indexedDB.databases()).find(({name})=>name==='/userfs');
  if(!database)return false;
  return new Promise(resolve=>{
   const open=indexedDB.open(database.name);
   open.onerror=()=>resolve(false);
   open.onsuccess=()=>{
    const db=open.result;
    const tx=db.transaction('FILE_DATA','readonly');
    const files=tx.objectStore('FILE_DATA');
    const keys=files.getAllKeys();
    keys.onsuccess=()=>{
     const key=keys.result.find(path=>String(path).endsWith('/red_island_autosave_v4.json'));
     if(!key){db.close();resolve(false);return;}
     const request=files.get(key);
     request.onsuccess=()=>{
      db.close();
      try{
       const save=JSON.parse(new TextDecoder().decode(request.result.contents));
       resolve(save.version===4 && ids.every(id=>save.entries?.some(entry=>entry.id===id)));
      }catch{resolve(false);}
     };
     request.onerror=()=>{db.close();resolve(false);};
    };
    keys.onerror=()=>{db.close();resolve(false);};
   };
  });
 },ids);}
 // waitForFunction can resolve on the promise itself before its boolean result.
 async function waitForDurableSave(ids){
  const deadline = Date.now() + 15000;
  while (!(await durableSaveContains(ids))) {
   assert.ok(Date.now() < deadline,`IndexedDB did not commit discoveries: ${ids.join(', ')}`);
   await new Promise(resolve=>setTimeout(resolve,200));
  }
 }
})().catch(e=>{console.error(e);process.exit(1)});
