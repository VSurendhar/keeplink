// Builds the Play Store images (1080x1920) from ../screenshots.
// Run: node play_store/v1/store_listing/build.js
const fs = require('fs');
const os = require('os');
const path = require('path');
const { execFileSync } = require('child_process');

const CHROME = process.env.CHROME_PATH || 'C:/Program Files/Google/Chrome/Application/chrome.exe';
const OUT = __dirname;
const url = (p) => 'file:///' + path.resolve(OUT, p).replace(/\\/g, '/');

const SHOT_W = 720, SHOT_H = 1612;
const PHONE = { left: 240, top: 492, width: 600 };
const SCALE = PHONE.width / SHOT_W;

const shot = (name) => url(`../screenshots/${name}.png`);

const phone = (name) => `
  <div class="phone" style="left:${PHONE.left - 16}px;top:${PHONE.top - 16}px">
    <img src="${shot(name)}" style="width:${PHONE.width}px;height:${SHOT_H * SCALE}px">
    <i></i>
  </div>`;

// A piece of a screenshot, lifted out of the phone. [x, y, w, h] are screenshot pixels.
const lift = (name, [x, y, w, h], zoom, left, top, rotate = 0, radius = 22) => `
  <div class="lift" style="left:${left}px;top:${top}px;width:${w * zoom}px;height:${h * zoom}px;
    transform:rotate(${rotate}deg);border-radius:${radius}px;
    background-image:url('${shot(name)}');background-size:${SHOT_W * zoom}px auto;
    background-position:${-x * zoom}px ${-y * zoom}px"></div>`;

const tag = (text, left, top, color, rotate = 0) =>
  `<div class="tag" style="left:${left}px;top:${top}px;background:${color};transform:rotate(${rotate}deg)">${text}</div>`;

// Hand-drawn arrow: a curve from (x1,y1) to (x2,y2) bent towards (cx,cy).
const arrow = (x1, y1, cx, cy, x2, y2, color = '#2D2926') => {
  const a = Math.atan2(y2 - cy, x2 - cx);
  const head = (d) => `${x2 - 34 * Math.cos(a + d)},${y2 - 34 * Math.sin(a + d)}`;
  return `<svg class="arrow" width="1080" height="1920">
    <path d="M${x1} ${y1} Q${cx} ${cy} ${x2} ${y2} M${head(0.5)} L${x2},${y2} L${head(-0.5)}"
      fill="none" stroke="${color}" stroke-width="9" stroke-linecap="round" stroke-linejoin="round"/></svg>`;
};

const svg = (body, z = 0) =>
  `<svg style="position:absolute;left:0;top:0;z-index:${z}" width="1080" height="1920">${body}</svg>`;

// The thread that runs through all six images: it leaves each one at the
// height where it enters the next, so they join up when swiped.
const THREAD = [1560, 760, 1420, 700, 1380, 820, 1500];
const thread = (i, color) => {
  const a = THREAD[i], b = THREAD[i + 1];
  return svg(`<path d="M0 ${a} C360 ${a} 40 ${b - 260} 420 ${(a + b) / 2} S760 ${b} 1080 ${b}"
    fill="none" stroke="${color}" stroke-width="26" stroke-linecap="round"/>`);
};

// Two interlocked chain links.
const chain = (x, y, size, color, rotate) => svg(`
  <g transform="translate(${x} ${y}) rotate(${rotate}) scale(${size / 200})" fill="none" stroke="${color}" stroke-width="30">
    <rect x="-130" y="-52" width="164" height="104" rx="52"/>
    <rect x="-34" y="-52" width="164" height="104" rx="52"/>
  </g>`);

const bookmark = (x, y, w, color, rotate = 0, z = 0) => svg(`
  <path transform="translate(${x} ${y}) rotate(${rotate})" d="M0 0h${w}v${w * 1.9}l${-w / 2} ${-w * 0.42}L0 ${w * 1.9}z" fill="${color}"/>`, z);

const folder = (x, y, w, color, rotate) => svg(`
  <g transform="translate(${x} ${y}) rotate(${rotate})" fill="${color}">
    <rect width="${w * 0.46}" height="${w * 0.22}" rx="28"/>
    <rect y="${w * 0.1}" width="${w}" height="${w * 0.72}" rx="40"/>
  </g>`);

const dots = (x, y, cols, rows, color) => svg(Array.from({ length: cols * rows }, (_, i) =>
  `<circle cx="${x + (i % cols) * 34}" cy="${y + Math.floor(i / cols) * 34}" r="6" fill="${color}"/>`).join(''));

const bars = (x, y, widths, color) => svg(widths.map((w, i) =>
  `<rect x="${x}" y="${y + i * 52}" width="${w}" height="28" rx="14" fill="${color}"/>`).join(''));

const INK = '#2D2926';
const APRICOT = '#FFD9C6', COCOA = '#895032', PEACH = '#FFB38E', BROWN = '#895032', MINT = '#CDEBC5', LILAC = '#E2D4FB', SUN = '#FFD66B';

// A highlight: the piece of the screen, enlarged over its own spot in the phone.
const zoomIn = (name, [x, y, w, h], times, radius) => {
  const zoom = SCALE * times;
  const left = PHONE.left + (x + w / 2) * SCALE - (w * zoom) / 2;
  const top = PHONE.top + (y + h / 2) * SCALE - (h * zoom) / 2;
  return lift(name, [x, y, w, h], zoom, left, top, 0, radius);
};

// One background per slide, each clearly darker than the app's cream screens,
// with a deeper shade of it for the shapes.
const slides = [
  {
    file: '01_home', bg: '#B9DCCB', shade: '#86BCA3',
    head: `<div class="brand"><img src="${url('../../../assets/app_logo.png')}">Keep Links</div>
           <h1>Every link worth <em>keeping</em></h1>`,
    back: (c) => chain(975, 510, 200, c, -38) + chain(80, 1770, 220, c, 28),
    screen: '01_home_thumbnail',
    front: () => '',
  },
  {
    file: '02_share', bg: '#BBD2F3', shade: '#86A9DF',
    head: `<h1>Save links <em>straight</em><br>from any app</h1><p>Tap Share, then pick Keep Links</p>`,
    back: (c) => bookmark(925, 600, 96, c, 12) + bookmark(80, 900, 80, '#fff', -12),
    screen: '06_share_from_chrome',
    front: () => tag('Tap here', 790, 1350, '#fff', -4) + arrow(880, 1445, 820, 1600, 615, 1620, INK),
  },
  {
    file: '03_folders', bg: '#FFC6A6', shade: '#F29E73',
    head: `<h1>Group them into<br><em>folders</em></h1><p>Weekend reads, recipes, work and more</p>`,
    back: (c) => folder(875, 560, 290, c, 10) + folder(-130, 1500, 310, '#fff', -10),
    screen: '04_folders',
    front: (n) => zoomIn(n, [374, 284, 318, 318], 1.16, 30),
  },
  {
    file: '04_views', bg: '#D5C7F4', shade: '#AE98E4',
    head: `<h1>Grid or list,<br><em>you choose</em></h1>`,
    back: (c) => [0, 1].map((r) => [0, 1].map((col) =>
        svg(`<rect x="${34 + col * 90}" y="${680 + r * 90}" width="74" height="74" rx="18" fill="${r === col ? c : '#fff'}"/>`)).join('')).join('') +
      bars(890, 1400, [160, 120, 160], c),
    screen: '02_home_list',
    front: (n) => zoomIn(n, [574, 324, 118, 63], 2, 28),
  },
  {
    file: '05_sort', bg: '#FFDD8C', shade: '#EDB63C',
    head: `<h1>Sort it <em>your way</em></h1><p>By date or by title</p>`,
    back: (c) => bars(880, 640, [70, 120, 170], c) + bars(40, 1500, [170, 120, 70], '#fff'),
    screen: '03_sort_options',
    front: (n) => zoomIn(n, [167, 408, 393, 420], 1.15, 28),
  },
  {
    file: '06_trash', bg: '#F5C1C6', shade: '#E28F98',
    head: `<h1>Deleted by mistake?<br><em>Bring it back</em></h1>`,
    back: (c) => svg(`<g fill="none" stroke="${c}" stroke-width="30" stroke-linecap="round">
        <path d="M1001 520a90 90 0 1 1-34-70"/><path d="M975 392l-4 62-60-8" stroke-linejoin="round"/></g>`),
    screen: '05_trash',
    front: (n) => zoomIn(n, [28, 324, 664, 193], 1.22, 34),
  },
];

const page = (s, i) => `<!DOCTYPE html><meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Figtree:wght@500;700;800&display=block" rel="stylesheet">
<style>
  body{margin:0;width:1080px;height:1920px;overflow:hidden;position:relative;
    font-family:Figtree,'Segoe UI',sans-serif;background:${s.bg};color:${INK}}
  header{z-index:2;position:absolute;left:0;right:0;top:0;height:460px;display:flex;flex-direction:column;
    justify-content:center;align-items:center;text-align:center}
  h1{margin:0;font-size:86px;line-height:1.08;font-weight:800;letter-spacing:-2px}
  em{font-style:normal;color:${BROWN}}
  p{margin:22px 0 0;font-size:40px;font-weight:500;opacity:.8}
  .brand{display:flex;align-items:center;gap:20px;font-size:52px;font-weight:800;color:${BROWN};margin-bottom:28px}
  .brand img{width:88px;height:88px;border-radius:22px;background:${PEACH}}
  .phone{position:absolute;z-index:1;padding:16px;background:#141211;border-radius:72px;
    box-shadow:0 44px 90px rgba(45,25,20,.38),inset 0 0 0 3px #4a4542}
  .phone img{display:block;border-radius:56px}
  .phone i{position:absolute;top:32px;left:50%;width:26px;height:26px;margin-left:-13px;border-radius:50%;background:#141211}
  .lift{position:absolute;z-index:2;box-shadow:0 30px 70px rgba(45,20,5,.4);border:6px solid #fff;background-repeat:no-repeat}
  .tag{position:absolute;z-index:3;padding:14px 28px;font-size:44px;font-weight:700;color:${INK};border-radius:14px;
    box-shadow:0 12px 28px rgba(45,20,5,.22);white-space:nowrap}
  .arrow{position:absolute;z-index:3;left:0;top:0}
</style>
<body>${thread(i, 'rgba(255,255,255,.7)')}${s.back(s.shade)}<header>${s.head}</header>${phone(s.screen)}${s.front(s.screen)}</body>`;

const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'keep-links-store-'));
for (const [i, s] of slides.entries()) {
  const html = path.join(tmp, `${s.file}.html`);
  const raw = path.join(tmp, `${s.file}.png`);
  fs.writeFileSync(html, page(s, i));
  // The window is taller than the slide, then cropped, so browser chrome can't shorten it.
  execFileSync(CHROME, [
    '--headless=new', '--disable-gpu', '--hide-scrollbars', '--force-device-scale-factor=1',
    '--allow-file-access-from-files', `--user-data-dir=${path.join(tmp, 'profile')}`,
    '--window-size=1080,2100', '--virtual-time-budget=8000', `--screenshot=${raw}`,
    'file:///' + html.replace(/\\/g, '/'),
  ], { stdio: 'ignore' });
  execFileSync('ffmpeg', ['-loglevel', 'error', '-y', '-i', raw, '-vf', 'crop=1080:1920:0:0',
    '-pix_fmt', 'rgb24', path.join(OUT, `${s.file}.png`)]);
  console.log(`${s.file}.png`);
}
fs.rmSync(tmp, { recursive: true, force: true });
