/**
 * Reproducible UI screenshot generator for MedAidConnect.
 *
 * Uses headless Microsoft Edge / Google Chrome via Chrome DevTools Protocol
 * (native Node 22+ fetch & WebSocket — zero extra dependencies required).
 *
 * Usage:
 *   WEB_URL=http://127.0.0.1:3000 API_URL=http://127.0.0.1:8000/api node docs/capture_screenshots.mjs
 */

import { spawn } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const OUT_DIR = path.join(__dirname, 'images');
const WEB_URL = (process.env.WEB_URL || 'http://127.0.0.1:3000').replace(/\/+$/, '');
const API_URL = (process.env.API_URL || 'http://127.0.0.1:8000/api').replace(/\/+$/, '');
const DEMO_USERNAME = process.env.DEMO_USERNAME || 'vipin_donor';
const DEMO_PASSWORD = process.env.DEMO_PASSWORD || 'team@7';

function findBrowser() {
  if (process.env.BROWSER_PATH && fs.existsSync(process.env.BROWSER_PATH)) {
    return process.env.BROWSER_PATH;
  }
  const candidates = [
    'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe',
    'C:\\Program Files (x86)\\Google\\Chrome\\Application\\chrome.exe',
    'C:\\Program Files\\BraveSoftware\\Brave-Browser\\Application\\brave.exe',
    'C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe',
    'C:\\Program Files\\Microsoft\\Edge\\Application\\msedge.exe',
    '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
    '/Applications/Brave Browser.app/Contents/MacOS/Brave Browser',
    '/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge',
    '/usr/bin/google-chrome',
    '/usr/bin/chromium',
    '/usr/bin/chromium-browser',
    '/usr/bin/brave-browser',
  ];
  for (const candidate of candidates) {
    if (fs.existsSync(candidate)) {
      return candidate;
    }
  }
  throw new Error('No Chromium/Edge/Chrome browser binary found. Set BROWSER_PATH.');
}

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

class CDPClient {
  constructor(wsUrl) {
    this.ws = new WebSocket(wsUrl);
    this.nextId = 1;
    this.pending = new Map();
  }

  async connect() {
    await new Promise((resolve, reject) => {
      this.ws.addEventListener('open', resolve, { once: true });
      this.ws.addEventListener('error', reject, { once: true });
    });
    this.ws.addEventListener('message', (event) => {
      const msg = JSON.parse(String(event.data));
      if (msg.id && this.pending.has(msg.id)) {
        const { resolve, reject } = this.pending.get(msg.id);
        this.pending.delete(msg.id);
        if (msg.error) reject(new Error(msg.error.message));
        else resolve(msg.result);
      }
    });
  }

  send(method, params = {}) {
    const id = this.nextId++;
    return new Promise((resolve, reject) => {
      this.pending.set(id, { resolve, reject });
      this.ws.send(JSON.stringify({ id, method, params }));
    });
  }

  close() {
    this.ws.close();
  }
}

async function waitForDevTools(port) {
  for (let i = 0; i < 40; i++) {
    try {
      const res = await fetch(`http://127.0.0.1:${port}/json/list`);
      if (res.ok) {
        const targets = await res.json();
        const page = targets.find((t) => t.type === 'page' && t.webSocketDebuggerUrl);
        if (page) return page.webSocketDebuggerUrl;
      }
    } catch {
      // Browser still starting
    }
    await sleep(250);
  }
  throw new Error('Timed out waiting for headless browser DevTools target.');
}

async function waitForHttp(url, label) {
  for (let i = 0; i < 60; i++) {
    try {
      const res = await fetch(url);
      if (res.status < 500) return;
    } catch {
      // Server still booting
    }
    await sleep(500);
  }
  throw new Error(`Timed out waiting for ${label} at ${url}`);
}

async function main() {
  await waitForHttp(WEB_URL, 'Next.js frontend');
  await waitForHttp(`${API_URL}/pool/status/`, 'Django backend');
  fs.mkdirSync(OUT_DIR, { recursive: true });
  const browserPath = findBrowser();
  const port = 9229;
  const userDataDir = fs.mkdtempSync(path.join(os.tmpdir(), 'mac-shots-'));

  const browser = spawn(
    browserPath,
    [
      '--headless=new',
      `--remote-debugging-port=${port}`,
      `--user-data-dir=${userDataDir}`,
      '--no-first-run',
      '--no-default-browser-check',
      '--disable-gpu',
      '--window-size=1440,900',
      'about:blank',
    ],
    { stdio: 'ignore' }
  );

  try {
    const wsUrl = await waitForDevTools(port);
    const cdp = new CDPClient(wsUrl);
    await cdp.connect();
    await cdp.send('Page.enable');
    await cdp.send('Runtime.enable');
    await cdp.send('Emulation.setDeviceMetricsOverride', {
      width: 1440,
      height: 900,
      deviceScaleFactor: 1,
      mobile: false,
    });

    const capture = async (route, filename, waitMs = 2500) => {
      await cdp.send('Page.navigate', { url: `${WEB_URL}${route}` });
      await sleep(waitMs);
      const { data } = await cdp.send('Page.captureScreenshot', { format: 'png' });
      const outPath = path.join(OUT_DIR, filename);
      fs.writeFileSync(outPath, Buffer.from(data, 'base64'));
      console.log(`Captured ${outPath}`);
    };

    await capture('/', 'home-landing.png', 3000);
    await capture('/emergencies', 'emergencies-feed.png', 2800);
    await capture('/about', 'about-platform.png', 2200);

    // Authenticate against live API to capture Donor Dashboard view
    const loginRes = await fetch(`${API_URL}/login/`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ username: DEMO_USERNAME, password: DEMO_PASSWORD }),
    });
    if (loginRes.ok) {
      const tokens = await loginRes.json();
      const profileRes = await fetch(`${API_URL}/profile/`, {
        headers: { Authorization: `Bearer ${tokens.access}` },
      });
      const profile = profileRes.ok ? await profileRes.json() : { username: DEMO_USERNAME, role: 'DONOR' };

      await cdp.send('Page.navigate', { url: `${WEB_URL}/` });
      await sleep(1000);
      await cdp.send('Runtime.evaluate', {
        expression: `
          localStorage.setItem('mac_access_token', ${JSON.stringify(tokens.access)});
          localStorage.setItem('mac_refresh_token', ${JSON.stringify(tokens.refresh)});
          localStorage.setItem('mac_user', ${JSON.stringify(JSON.stringify(profile))});
        `,
      });
      await capture('/dashboard/donor', 'donor-dashboard.png', 3000);
    } else {
      console.warn(`Skipping authenticated dashboard screenshot (login returned ${loginRes.status}).`);
    }

    cdp.close();
  } finally {
    browser.kill('SIGTERM');
    fs.rmSync(userDataDir, { recursive: true, force: true });
  }
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
