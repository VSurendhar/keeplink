// Builds the Play Store feature graphic (1024x500).
// Run: node play_store/v1/feature_graphic/build.js
const fs = require('fs');
const os = require('os');
const path = require('path');
const { execFileSync } = require('child_process');

const CHROME = process.env.CHROME_PATH || 'C:/Program Files/Google/Chrome/Application/chrome.exe';
const url = (p) => 'file:///' + path.resolve(__dirname, p).replace(/\\/g, '/');

const chain = (x, y, size, rotate) => `
  <g transform="translate(${x} ${y}) rotate(${rotate}) scale(${size / 200})" fill="none" stroke="#FFCBB0" stroke-width="30">
    <rect x="-130" y="-52" width="164" height="104" rx="52"/>
    <rect x="-34" y="-52" width="164" height="104" rx="52"/>
  </g>`;

const phone = (shot, left, top, rotate) => `
  <div class="phone" style="left:${left}px;top:${top}px;transform:rotate(${rotate}deg)">
    <img src="${url(`../screenshots/${shot}.png`)}">
  </div>`;

const page = `<!DOCTYPE html><meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Figtree:wght@500;800&display=block" rel="stylesheet">
<style>
  body{margin:0;width:1024px;height:500px;overflow:hidden;position:relative;
    font-family:Figtree,'Segoe UI',sans-serif;background:#FFCBB0;color:#2D2926}
  svg{position:absolute;left:0;top:0}
  header{position:absolute;left:64px;top:0;height:500px;display:flex;flex-direction:column;justify-content:center}
  .brand{display:flex;align-items:center;gap:16px;font-size:44px;font-weight:800;color:#895032;margin-bottom:24px}
  .brand img{width:72px;height:72px;border-radius:18px;box-shadow:0 0 0 3px #fff,0 8px 20px rgba(45,25,20,.18)}
  h1{margin:0;font-size:60px;line-height:1.08;font-weight:800;letter-spacing:-1.5px}
  em{font-style:normal;color:#895032}
  p{margin:16px 0 0;font-size:24px;font-weight:500;opacity:.8}
  .phone{position:absolute;padding:8px;background:#141211;border-radius:36px;
    box-shadow:0 20px 44px rgba(45,25,20,.38),inset 0 0 0 2px #4a4542}
  .phone img{display:block;width:230px;border-radius:28px}
</style>
<body>
  <svg width="1024" height="500"><circle cx="800" cy="300" r="290" fill="#FFCBB0"/>
    <path d="M0 440 C240 440 340 500 500 400 S800 60 1024 110" fill="none" stroke="#FFCBB0" stroke-width="16"/>
    ${chain(985, 440, 120, -38)}${chain(40, 30, 100, 28)}
  </svg>
  <header>
    <div class="brand"><img src="${url('../app_icon/app_logo.png')}">Keep Links</div>
    <h1>Every link<br>worth <em>keeping</em></h1>
    <p>Save, organise and find your links</p>
  </header>
  ${phone('04_folders', 538, 108, -8)}
  ${phone('01_home_thumbnail', 732, 40, 6)}
</body>`;

const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'keep-links-feature-'));
const html = path.join(tmp, 'feature.html');
const raw = path.join(tmp, 'feature.png');
fs.writeFileSync(html, page);
// The window is taller than the graphic, then cropped, so browser chrome can't shorten it.
execFileSync(CHROME, [
  '--headless=new', '--disable-gpu', '--hide-scrollbars', '--force-device-scale-factor=1',
  '--allow-file-access-from-files', `--user-data-dir=${path.join(tmp, 'profile')}`,
  '--window-size=1024,700', '--virtual-time-budget=8000', `--screenshot=${raw}`,
  'file:///' + html.replace(/\\/g, '/'),
], { stdio: 'ignore' });
execFileSync('ffmpeg', ['-loglevel', 'error', '-y', '-i', raw, '-vf', 'crop=1024:500:0:0',
  '-pix_fmt', 'rgb24', path.join(__dirname, 'feature_graphic.png')]);
fs.rmSync(tmp, { recursive: true, force: true });
console.log('feature_graphic.png');
