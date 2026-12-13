import {chromium} from 'playwright-core';
import assert from 'node:assert/strict';
const browser=await chromium.launch({channel:'msedge',headless:true});
try {
 const p=await browser.newPage();
 p.on('pageerror', e=>console.error(e.message));
 await p.goto(new URL('../.build/extension-preview/index.html',import.meta.url).href);
 await p.waitForFunction(()=>window.__aemeathExtension?.status().ready);
 await p.waitForFunction(()=>window.__aemeathExtension.status().completed);
 const state=await p.evaluate(()=>window.__aemeathExtension.status());
 console.log(state);
 assert.ok(state.wallpaper && !state.overlay);
 await p.focus('textarea');
 await p.keyboard.press('Control+Alt+b');
 await p.waitForFunction(()=>window.__aemeathExtension.status().phase==='settings');
 await p.keyboard.press('Escape');
 await p.waitForFunction(()=>!window.__aemeathExtension.status().overlay);
 assert.equal(await p.evaluate(()=>document.activeElement.tagName),'TEXTAREA');
 await p.click('#restore');
 assert.equal(await p.evaluate(()=>document.documentElement.hasAttribute('data-aemeath-skin')),false);
 console.log('Settings, Esc, focus, restore passed');
} finally {await browser.close()}
