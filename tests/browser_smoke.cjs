const assert = require("node:assert/strict");
const fs = require("node:fs/promises");
const path = require("node:path");
const { chromium } = require("playwright");

const game = new URL(process.argv[2] || "http://127.0.0.1:4173/web/");
const testAddress = new URL("?test", game).href;
const screenshots = process.env.BROWSER_SCREENSHOTS || "build/browser-screenshots";
const width = 384;
const height = 216;

async function openGame(page) {
  const errors = [];
  page.on("pageerror", (error) => errors.push(error.message));
  page.on("console", (message) => {
    if (message.type() === "error") errors.push(message.text());
  });
  const wasmResponse = page.waitForResponse(new URL("index.wasm", game).href, { timeout: 60_000 });
  await page.goto(testAddress);
  const wasm = await wasmResponse;
  assert.ok(wasm.ok(), "The game loads its WASM from the repository subdirectory");
  assert.match(wasm.headers()["content-type"] || "", /application\/wasm/);
  await page.locator("#status[hidden]").waitFor({ state: "attached", timeout: 90_000 });
  assert.equal(await page.evaluate(() => window.crossOriginIsolated), false);
  const canvas = page.locator("#canvas");
  await canvas.focus();
  await page.waitForTimeout(2600);
  return { canvas, errors };
}

// Points are given on the 384 x 216 art grid.
async function press(page, canvas, x, y) {
  const bounds = await canvas.boundingBox();
  const at = [bounds.x + bounds.width * x / width, bounds.y + bounds.height * y / height];
  if (await page.evaluate(() => navigator.maxTouchPoints > 0)) await page.touchscreen.tap(...at);
  else await page.mouse.click(...at);
  await page.waitForTimeout(450);
}

// A test address offers chapters from the title; the first free walk is Day One at home.
async function walkFreely(page, canvas) {
  await press(page, canvas, 132, 166);
  await press(page, canvas, 150, 88);
  await page.waitForTimeout(3800);
}

async function checkCanvas(page, canvas) {
  const size = await canvas.evaluate((element) => ({
    width: element.width,
    height: element.height,
    display: element.getBoundingClientRect().toJSON(),
    rendering: getComputedStyle(element).imageRendering,
    touchAction: getComputedStyle(element).touchAction,
  }));
  assert.equal(size.rendering, "pixelated");
  assert.equal(size.touchAction, "none");
  assert.equal(size.width % width, 0, "Canvas uses a whole number of device pixels per art pixel");
  assert.equal(size.width / width, size.height / height, "Aspect ratio matches the art grid");
  assert.ok(size.display.left >= 0 && size.display.top >= 0);
  assert.ok(size.display.right <= page.viewportSize().width + 1);
  assert.ok(size.display.bottom <= page.viewportSize().height + 1);
}

async function frame(page, canvas) {
  const bounds = await canvas.boundingBox();
  // Compare the bedroom around the player's feet, between the top bar and the controls.
  return page.screenshot({
    scale: "css",
    clip: {
      x: Math.ceil(bounds.x + 0.22 * bounds.width),
      y: Math.ceil(bounds.y + 0.46 * bounds.height),
      width: Math.floor(bounds.width * 0.63),
      height: Math.floor(bounds.height * 0.29),
    },
  });
}

async function fractionChanged(page, previous, next) {
  return page.evaluate(async ([a, b]) => {
    async function pixels(encoded) {
      const bytes = Uint8Array.from(atob(encoded), (character) => character.charCodeAt(0));
      const bitmap = await createImageBitmap(new Blob([bytes], { type: "image/png" }));
      const buffer = new OffscreenCanvas(bitmap.width, bitmap.height);
      const context = buffer.getContext("2d");
      context.drawImage(bitmap, 0, 0);
      return context.getImageData(0, 0, bitmap.width, bitmap.height).data;
    }
    const before = await pixels(a);
    const after = await pixels(b);
    let changed = 0;
    for (let index = 0; index < before.length; index += 4) {
      if (
        Math.abs(before[index] - after[index]) > 8 ||
        Math.abs(before[index + 1] - after[index + 1]) > 8 ||
        Math.abs(before[index + 2] - after[index + 2]) > 8
      ) changed++;
    }
    return changed * 4 / before.length;
  }, [previous.toString("base64"), next.toString("base64")]);
}

async function checkMotion(page, canvas, hold, release, control) {
  const initial = await frame(page, canvas);
  await hold();
  await page.waitForTimeout(750);
  await release();
  await page.waitForTimeout(220);
  const after = await frame(page, canvas);
  await page.waitForTimeout(650);
  const settled = await frame(page, canvas);
  const moved = await fractionChanged(page, initial, after);
  const idle = await fractionChanged(page, after, settled);
  assert.ok(moved > 0.003 && moved > idle * 1.7, `${control} moves the view and then stops (moved ${moved.toFixed(3)}, idle ${idle.toFixed(3)})`);
  console.log(`${control}: movement changed ${(moved * 100).toFixed(1)}% of the frame, settling changed ${(idle * 100).toFixed(1)}%.`);
}

// The bed mat is just above where the walk ends. Step up to it, trying to use it each time,
// until the words open at the bottom of the screen.
async function checkUse(page, canvas, use, stepUp, control) {
  const bounds = await canvas.boundingBox();
  const words = () => page.screenshot({
    scale: "css",
    clip: { x: bounds.x + bounds.width * 0.3, y: bounds.y + bounds.height * 0.76, width: bounds.width * 0.4, height: bounds.height * 0.18 },
  });
  let changed = 0;
  for (let step = 0; step < 7 && changed <= 0.6; step++) {
    if (step > 0) await stepUp();
    await page.waitForTimeout(250);
    const before = await words();
    await page.screenshot({ path: path.join(screenshots, `${control.replaceAll(" ", "-").toLowerCase()}-prompt.png`), scale: "css" });
    await use();
    await page.waitForTimeout(700);
    changed = await fractionChanged(page, before, await words());
  }
  await page.screenshot({ path: path.join(screenshots, `${control.replaceAll(" ", "-").toLowerCase()}.png`), scale: "css" });
  assert.ok(changed > 0.6, `${control} uses what is nearby (changed ${changed.toFixed(3)})`);
  console.log(`${control}: opened the words at the bottom of the screen.`);
}

async function checkDesktop(browser) {
  const page = await browser.newPage({ viewport: { width: 1152, height: 648 } });
  try {
    const { canvas, errors } = await openGame(page);
    await checkCanvas(page, canvas);
    await page.screenshot({ path: path.join(screenshots, "title.png") });
    await walkFreely(page, canvas);
    await page.screenshot({ path: path.join(screenshots, "desktop.png") });
    await checkMotion(
      page, canvas,
      () => page.keyboard.down("ArrowLeft"),
      () => page.keyboard.up("ArrowLeft"),
      "Desktop arrow key",
    );
    const stepUp = () => page.keyboard.press("ArrowUp", { delay: 100 });
    await checkUse(page, canvas, () => page.keyboard.press("e", { delay: 60 }), stepUp, "Desktop E key");
    for (let turn = 0; turn < 4; turn++) {
      await page.keyboard.press("e", { delay: 60 });
      await page.waitForTimeout(500);
    }
    await page.keyboard.press("ArrowDown", { delay: 60 });
    await checkUse(page, canvas, () => page.keyboard.press("Space", { delay: 60 }), stepUp, "Desktop Space key");
    await page.setViewportSize({ width: 320, height: 180 });
    await page.waitForTimeout(350);
    await checkCanvas(page, canvas);
    assert.deepEqual(errors, [], "Desktop runtime console is clean");
  } finally {
    await page.context().close();
  }
}

async function checkMobile(browser) {
  const context = await browser.newContext({
    viewport: { width: 844, height: 390 },
    deviceScaleFactor: 3,
    hasTouch: true,
    isMobile: true,
  });
  try {
    const page = await context.newPage();
    const { canvas, errors } = await openGame(page);
    await checkCanvas(page, canvas);
    await press(page, canvas, 132, 103);
    await page.waitForTimeout(3500);
    for (let tap = 0; tap < 9; tap++) await press(page, canvas, 190, 180);
    await page.screenshot({ path: path.join(screenshots, "mobile-prologue.png"), scale: "css" });
    await page.reload();
    await page.locator("#status[hidden]").waitFor({ state: "attached", timeout: 90_000 });
    await page.waitForTimeout(2600);
    await walkFreely(page, canvas);
    await page.screenshot({ path: path.join(screenshots, "mobile-landscape.png"), scale: "css" });
    const bounds = await canvas.boundingBox();
    const left = {
      x: bounds.x + bounds.width * 26 / width,
      y: bounds.y + bounds.height * 174 / height,
      id: 1,
    };
    const secondFinger = {
      x: bounds.x + bounds.width * 250 / width,
      y: bounds.y + bounds.height * 120 / height,
      id: 2,
    };
    const input = await context.newCDPSession(page);
    await checkMotion(
      page, canvas,
      async () => {
        await input.send("Input.dispatchTouchEvent", { type: "touchStart", touchPoints: [left] });
        await input.send("Input.dispatchTouchEvent", { type: "touchStart", touchPoints: [left, secondFinger] });
      },
      () => input.send("Input.dispatchTouchEvent", { type: "touchEnd", touchPoints: [] }),
      "Mobile touch with a second finger down",
    );
    const up = { x: bounds.x + bounds.width * 32 / width, y: bounds.y + bounds.height * 158 / height, id: 1 };
    await checkUse(page, canvas, () => press(page, canvas, 350, 176), async () => {
      await input.send("Input.dispatchTouchEvent", { type: "touchStart", touchPoints: [up] });
      await page.waitForTimeout(100);
      await input.send("Input.dispatchTouchEvent", { type: "touchEnd", touchPoints: [] });
    }, "Mobile round button");
    assert.deepEqual(await page.evaluate(() => [scrollX, scrollY]), [0, 0]);

    await page.setViewportSize({ width: 390, height: 844 });
    await page.waitForTimeout(350);
    await checkCanvas(page, canvas);
    await page.screenshot({ path: path.join(screenshots, "mobile-portrait.png"), scale: "css" });
    assert.deepEqual(errors, [], "Mobile runtime console is clean");
  } finally {
    await context.close();
  }
}

async function main() {
  await fs.mkdir(screenshots, { recursive: true });
  const browser = await chromium.launch({
    executablePath: process.env.CHROMIUM_EXECUTABLE || undefined,
    args: ["--use-angle=swiftshader", "--enable-unsafe-swiftshader"],
  });
  try {
    await checkDesktop(browser);
    await checkMobile(browser);
    console.log("Web load, desktop input, mobile multi-touch, release and portrait resize passed.");
  } finally {
    await browser.close();
  }
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
