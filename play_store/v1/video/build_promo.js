// Builds keep_links_promo.mp4 (1080x1920) from keep_links_demo.mp4 and voice/s0-s7.wav.
// Run: node play_store/v1/video/build_promo.js
const fs = require('fs'), os = require('os'), path = require('path');
const { execFileSync } = require('child_process');
const DIR = __dirname;
const CHROME = process.env.CHROME_PATH || 'C:/Program Files/Google/Chrome/Application/chrome.exe';
const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'kl-promo-'));
const t = (f) => path.join(tmp, f);
const fileUrl = (p) => 'file:///' + path.resolve(p).replace(/\\/g, '/');
const logo = fileUrl(path.join(DIR, '../../../assets/app_logo.png'));
const ffmpeg = (args) => execFileSync('ffmpeg', ['-loglevel', 'error', '-y', ...args], { stdio: ['pipe', 'pipe', 'inherit'] });
const seconds = (f) => +execFileSync('ffprobe', ['-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', f]);

// [from, to] are seconds in the screen recording; scenes without them are title cards.
const scenes = [
  { bg: '#B9DCCB', card: 'intro' },
  { bg: '#FFDD8C', title: 'Sort it <em>your way</em>', sub: 'Newest · Oldest · A to Z', from: 0, to: 5 },
  { bg: '#D5C7F4', title: 'Grid or list? <em>You pick!</em>', sub: 'One tap to switch', from: 5, to: 14.5 },
  { bg: '#FFC6A6', title: 'Folders <em>keep it tidy</em>', sub: 'Group links by topic', from: 14.5, to: 18.5 },
  { bg: '#F5C1C6', title: 'Oops? <em>No sweat!</em>', sub: 'Deleted links wait in Trash', from: 18.5, to: 24.1 },
  { bg: '#BBD2F3', title: 'Spot it. <em>Share it.</em>', sub: 'Straight from your browser', from: 24.1, to: 32.95 },
  { bg: '#BBD2F3', title: 'Name it. <em>Save it.</em>', sub: 'The link is already filled in', from: 32.95, to: 44.7 },
  { bg: '#B9DCCB', card: 'outro' },
];

const css = `<link href="https://fonts.googleapis.com/css2?family=Figtree:wght@600;800&display=block" rel="stylesheet">
<style>body{margin:0;width:1080px;height:1920px;overflow:hidden;position:relative;font-family:Figtree,'Segoe UI',sans-serif;color:#2D2926;text-align:center}
h1{margin:0;font-size:82px;line-height:1.1;font-weight:800;letter-spacing:-2px}em{font-style:normal;color:#895032}
p{margin:24px 0 0;font-size:42px;font-weight:600;opacity:.8}.box{position:absolute;left:40px;right:40px}
.logo{width:240px;height:240px;border-radius:60px;background:#FFB38E;box-shadow:0 30px 60px rgba(45,25,20,.25)}
.pill{display:inline-block;margin-top:70px;padding:30px 60px;border-radius:99px;background:#895032;color:#FFF8F5;font-size:44px;font-weight:800}</style>`;

// Renders HTML to a PNG; `clear` keeps the unpainted area transparent.
function render(name, html, clear) {
  const page = t(name + '.html'), raw = t(name + '_raw.png'), png = t(name + '.png');
  fs.writeFileSync(page, `<!DOCTYPE html><meta charset="utf-8">${css}<body>${html}</body>`);
  execFileSync(CHROME, ['--headless=new', '--disable-gpu', '--hide-scrollbars', '--force-device-scale-factor=1',
    '--allow-file-access-from-files', `--user-data-dir=${t('profile')}`, '--window-size=1080,2100',
    ...(clear ? ['--default-background-color=00000000'] : []),
    '--virtual-time-budget=6000', `--screenshot=${raw}`, fileUrl(page)], { stdio: 'ignore' });
  ffmpeg(['-i', raw, '-vf', 'crop=1080:1920:0:0', png]);
  return png;
}

const shape = (c, l, tp, w, h, r, rot = 0) =>
  `<div style="position:absolute;left:${l}px;top:${tp}px;width:${w}px;height:${h}px;border-radius:${r}px;background:${c};transform:rotate(${rot}deg)"></div>`;
const confetti = shape('#fff', -60, 640, 210, 70, 35, -35) + shape('#fff', 930, 1180, 210, 70, 35, 40) +
  shape('rgba(137,80,50,.25)', 940, 560, 80, 80, 40) + shape('rgba(137,80,50,.25)', 70, 1560, 110, 110, 24, 18);

const W = 600, H = 1342, X = 240, Y = 500;
const mask = t('mask.png');
ffmpeg(['-i', render('m', `<div style="position:absolute;inset:0;background:#000"></div>
  <div style="position:absolute;left:0;top:0;width:${W}px;height:${H}px;border-radius:56px;background:#fff"></div>`), '-vf', `crop=${W}:${H}:0:0,format=gray`, mask]);

const parts = [], cues = [];
let clock = 0;
scenes.forEach((s, i) => {
  const voice = path.join(DIR, 'voice', `s${i}.wav`);
  const clip = s.card ? 0 : s.to - s.from;
  const d = Math.ceil(Math.max(clip, seconds(voice) + 0.7) * 30) / 30;
  const out = t(`scene${i}.mp4`);
  const base = `<div style="position:absolute;inset:0;background:${s.bg}"></div>${confetti}`;
  // Captions drop in from above with a little overshoot.
  const pop = `y='if(lt(t,0.55),-90*(1-t/0.55)*cos(7*t),0)'`;
  const layer = (png) => ['-loop', '1', '-framerate', '30', '-t', `${d}`, '-i', png];
  if (s.card) {
    const bg = render(`bg${i}`, base);
    const body = s.card === 'intro'
      ? `<div class="box" style="top:520px"><img class="logo" src="${logo}"><h1 style="margin-top:60px;font-size:128px">Keep Links</h1>
         <p style="font-size:54px">Every link worth keeping,<br>in one happy place.</p><div class="pill">Save · Sort · Find</div></div>`
      : `<div class="box" style="top:420px"><img class="logo" src="${logo}"><h1 style="margin-top:60px;font-size:112px">Keep Links</h1>
         <p style="font-size:54px">Save it now, find it later!</p><h1 style="margin-top:110px">More updates<br><em>coming soon!</em></h1>
         <div class="pill">Install and stay connected</div></div>`;
    ffmpeg([...layer(bg), ...layer(render(`fg${i}`, body, true)), '-filter_complex',
      `[1]format=rgba,fade=t=in:st=0:d=0.3:alpha=1[f];[0][f]overlay=0:${pop},format=yuv420p`, '-r', '30', '-c:v', 'libx264', '-crf', '18', out]);
  } else {
    const bg = render(`bg${i}`, base + `<div style="position:absolute;left:${X - 16}px;top:${Y - 16}px;width:${W + 32}px;height:${H + 32}px;border-radius:72px;background:#141211;box-shadow:0 44px 90px rgba(45,25,20,.38)"></div>`);
    const caption = render(`fg${i}`, `<div class="box" style="top:130px"><h1>${s.title}</h1><p>${s.sub}</p></div>`, true);
    ffmpeg([...layer(bg), '-ss', `${s.from}`, '-t', `${clip}`, '-i', path.join(DIR, 'keep_links_demo.mp4'),
      '-loop', '1', '-i', mask, ...layer(caption), '-filter_complex',
      `[1:v]fps=30,scale=${W}:${H},tpad=stop_mode=clone:stop_duration=${d},trim=duration=${d},format=rgba[v];` +
      `[2:v]format=gray[m];[v][m]alphamerge[r];[0][r]overlay=${X}:${Y}:shortest=0[a];` +
      `[3]format=rgba,fade=t=in:st=0:d=0.3:alpha=1[f];[a][f]overlay=0:${pop},format=yuv420p`,
      '-t', `${d}`, '-r', '30', '-c:v', 'libx264', '-crf', '18', out]);
  }
  parts.push(out);
  cues.push({ voice, at: clock + 0.3 });
  clock += d;
  console.log(`scene ${i}: ${d.toFixed(1)}s`);
});

// An original, bouncy four-chord loop: kick, claps, hats, bass and plucks at 124 bpm.
function music(file, length) {
  const R = 44100, beat = 60 / 124, n = Math.ceil(length * R), a = new Float32Array(n);
  let seed = 7;
  const noise = () => ((seed = (seed * 16807) % 2147483647) / 1073741823.5) - 1;
  const add = (at, dur, fn) => { const s = Math.round(at * R); for (let i = 0; i < dur * R && s + i < n; i++) a[s + i] += fn(i / R); };
  const hz = (m) => 440 * 2 ** ((m - 69) / 12);
  const chords = [[60, 64, 67, 72], [55, 59, 62, 67], [57, 60, 64, 69], [53, 57, 60, 65]];
  for (let b = 0; b * beat < length; b++) {
    const at = b * beat, chord = chords[Math.floor(b / 4) % 4];
    add(at, 0.22, (x) => 0.55 * Math.sin(2 * Math.PI * (48 * x + 4.5 * (1 - Math.exp(-x * 30)))) * Math.exp(-x * 16));
    if (b % 2) add(at, 0.14, (x) => 0.16 * noise() * Math.exp(-x * 34));
    add(at + beat / 2, 0.05, (x) => 0.09 * noise() * Math.exp(-x * 90));
    for (const k of [0, 1]) add(at + k * beat / 2, beat / 2, (x) => 0.22 * Math.sin(2 * Math.PI * hz(chord[0] - 24) * x) * Math.exp(-x * 7));
    [0, 1].forEach((k) => {
      const f = hz(chord[[0, 2, 1, 3, 2, 3, 1, 2][(b * 2 + k) % 8]] + 12);
      add(at + k * beat / 2, 0.4, (x) => 0.13 * (Math.sin(2 * Math.PI * f * x) + 0.35 * Math.sin(4 * Math.PI * f * x)) * Math.exp(-x * 11) * Math.min(1, x * 400));
    });
  }
  const pcm = Buffer.alloc(n * 2);
  for (let i = 0; i < n; i++) pcm.writeInt16LE(Math.round(Math.max(-1, Math.min(1, a[i])) * 32000), i * 2);
  fs.writeFileSync(t('music.raw'), pcm);
  ffmpeg(['-f', 's16le', '-ar', `${R}`, '-ac', '1', '-i', t('music.raw'), file]);
}
music(t('music.wav'), clock);

fs.writeFileSync(t('list.txt'), parts.map((p) => `file '${p.replace(/\\/g, '/')}'`).join('\n'));
ffmpeg(['-f', 'concat', '-safe', '0', '-i', t('list.txt'), '-c', 'copy', t('video.mp4')]);

// Voice lines at their scene starts; the music dips while the voice speaks.
const inputs = cues.flatMap((c) => ['-i', c.voice]);
const delayed = cues.map((c, i) => `[${i + 2}]aresample=44100,adelay=${Math.round(c.at * 1000)}:all=1[v${i}]`).join(';');
ffmpeg(['-i', t('video.mp4'), '-i', t('music.wav'), ...inputs, '-filter_complex',
  `${delayed};${cues.map((_, i) => `[v${i}]`).join('')}amix=inputs=${cues.length}:normalize=0,apad,atrim=duration=${clock},asplit[say][key];` +
  `[1]volume=0.32[bed];[bed][key]sidechaincompress=threshold=0.03:ratio=6:attack=20:release=350[duck];` +
  `[duck][say]amix=inputs=2:normalize=0,afade=t=out:st=${clock - 1.5}:d=1.5,loudnorm=I=-14:TP=-1.5[a]`,
  '-map', '0:v', '-map', '[a]', '-c:v', 'copy', '-c:a', 'aac', '-b:a', '192k', '-ar', '44100', '-movflags', '+faststart', '-shortest',
  path.join(DIR, 'keep_links_promo.mp4')]);
fs.rmSync(tmp, { recursive: true, force: true });
console.log(`keep_links_promo.mp4 ${clock.toFixed(1)}s`);
