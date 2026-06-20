#!/usr/bin/env node
// Put a local image onto the running Excalidraw canvas.
// 把一张本地图片放到正在运行的 Excalidraw 画布上。
//
// Usage: node add-image.mjs <imagePath> [--x N --y N --w N --h N --server URL]
//   no --x/--y : auto grid-layout by existing image count
//   no --w/--h : scale to longest side 360, keeping aspect ratio
//   --server   : canvas URL (default $CANVAS_URL or http://127.0.0.1:3000)
import fs from 'node:fs';
import path from 'node:path';

const args = process.argv.slice(2);
const file = args[0];
if (!file || file.startsWith('--')) {
  console.error('usage: node add-image.mjs <imagePath> [--x N --y N --w N --h N --server URL]');
  process.exit(1);
}
const opt = (name, def = null) => { const i = args.indexOf('--' + name); return i >= 0 ? args[i + 1] : def; };
const server = opt('server', process.env.CANVAS_URL || 'http://127.0.0.1:3000');

const buf = fs.readFileSync(file);
const ext = path.extname(file).toLowerCase();
const mime = (ext === '.jpg' || ext === '.jpeg') ? 'image/jpeg'
  : ext === '.webp' ? 'image/webp'
  : ext === '.gif' ? 'image/gif'
  : ext === '.svg' ? 'image/svg+xml'
  : 'image/png';
const dataURL = `data:${mime};base64,${buf.toString('base64')}`;

function pngSize(b) {
  if (b.length > 24 && b.readUInt32BE(0) === 0x89504e47) return { w: b.readUInt32BE(16), h: b.readUInt32BE(20) };
  return null;
}
const nat = pngSize(buf) || { w: 512, h: 512 };
let w = Number(opt('w', 0)) || 0;
let h = Number(opt('h', 0)) || 0;
if (!w && !h) { const max = 360; const s = Math.min(1, max / Math.max(nat.w, nat.h)); w = Math.round(nat.w * s); h = Math.round(nat.h * s); }
else if (w && !h) h = Math.round(w * nat.h / nat.w);
else if (h && !w) w = Math.round(h * nat.w / nat.h);

const rnd = () => Math.random().toString(36).slice(2, 12);
const id = 'el_' + rnd();
const fileId = 'file_' + rnd();
let x = opt('x', null), y = opt('y', null);

const main = async () => {
  if (x === null || y === null) {
    let n = 0;
    try { const j = await (await fetch(server + '/api/elements')).json(); n = (j.elements || []).filter(e => e.type === 'image').length; } catch {}
    const cols = 4, cw = 380, ch = 300;
    if (x === null) x = 40 + (n % cols) * cw;
    if (y === null) y = 40 + Math.floor(n / cols) * ch;
  }
  x = Number(x); y = Number(y);

  let r = await fetch(server + '/api/files', {
    method: 'POST', headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ files: [{ id: fileId, dataURL, mimeType: mime, created: Date.now() }] })
  });
  if (!r.ok) { console.error('upload file failed', r.status, await r.text()); process.exit(1); }

  r = await fetch(server + '/api/elements', {
    method: 'POST', headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ id, type: 'image', x, y, width: w, height: h, fileId, status: 'saved', scale: [1, 1] })
  });
  const jr = await r.json().catch(() => ({}));
  if (!r.ok || !jr.success) { console.error('create image element failed', r.status, JSON.stringify(jr)); process.exit(1); }
  console.log(JSON.stringify({ ok: true, id, fileId, x, y, w, h, file }));
};
main();
