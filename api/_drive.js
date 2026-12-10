const crypto = require('crypto');
const env = k => String(process.env[k] || '').trim().replace(/^(['"])([\s\S]*)\1$/, '$2').trim();
const ready = () => !!(env('GDRIVE_CLIENT_ID') && env('GDRIVE_CLIENT_SECRET') && env('GDRIVE_REFRESH_TOKEN'));
const FOLDER = 'SoThuChi_Receipts', FILES = 'https://www.googleapis.com/drive/v3/files';
let tok = { v: '', exp: 0 }, dir = '';

async function token() {
  if (tok.exp > Date.now()) return tok.v;
  const r = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST', signal: AbortSignal.timeout(10000),
    body: new URLSearchParams({ client_id: env('GDRIVE_CLIENT_ID'), client_secret: env('GDRIVE_CLIENT_SECRET'), refresh_token: env('GDRIVE_REFRESH_TOKEN'), grant_type: 'refresh_token' })
  });
  const j = await r.json();
  if (!r.ok) throw new Error('Drive từ chối đăng nhập: ' + j.error);
  tok = { v: j.access_token, exp: Date.now() + (j.expires_in - 60) * 1000 };
  return tok.v;
}
async function call(url, opt = {}, ms = 20000) {
  return fetch(url, { ...opt, signal: AbortSignal.timeout(ms), headers: { ...opt.headers, Authorization: 'Bearer ' + await token() } });
}
async function list(q) {
  const r = await call(FILES + '?pageSize=1000&fields=files(id,size)&q=' + encodeURIComponent(q + ' and trashed=false'));
  if (!r.ok) throw new Error('Drive HTTP ' + r.status);
  return (await r.json()).files || [];
}
// Đọc hết mọi trang (Drive trả tối đa 1000 file mỗi trang)
async function listAll(q, fields) {
  const out = []; let pt = '';
  for (let i = 0; i < 30; i++) {
    const r = await call(FILES + '?pageSize=1000&fields=' + encodeURIComponent('nextPageToken,files(' + fields + ')') + '&q=' + encodeURIComponent(q + ' and trashed=false') + (pt ? '&pageToken=' + encodeURIComponent(pt) : ''));
    if (!r.ok) throw new Error('Drive HTTP ' + r.status);
    const j = await r.json();
    out.push(...(j.files || [])); pt = j.nextPageToken;
    if (!pt) break;
  }
  return out;
}
const mine = uid => "appProperties has { key='uid' and value='" + uid + "' }";
const find = async (uid, name) => (await list("name='" + name + "' and " + mine(uid)))[0];

async function folder() {
  if (env('GDRIVE_FOLDER_ID')) return env('GDRIVE_FOLDER_ID');
  if (dir) return dir;
  const old = (await list("name='" + FOLDER + "' and mimeType='application/vnd.google-apps.folder'"))[0];
  if (old) return (dir = old.id);
  const r = await call(FILES, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ name: FOLDER, mimeType: 'application/vnd.google-apps.folder' }) });
  if (!r.ok) throw new Error('Drive HTTP ' + r.status);
  return (dir = (await r.json()).id);
}
async function upload(uid, name, mime, buf) {
  const sep = 'stc' + crypto.randomBytes(12).toString('hex');
  const meta = JSON.stringify({ name, parents: [await folder()], appProperties: { uid } });
  const body = Buffer.concat([Buffer.from('--' + sep + '\r\nContent-Type: application/json; charset=UTF-8\r\n\r\n' + meta + '\r\n--' + sep + '\r\nContent-Type: ' + mime + '\r\n\r\n'), buf, Buffer.from('\r\n--' + sep + '--')]);
  return call('https://www.googleapis.com/upload/drive/v3/files?uploadType=multipart', { method: 'POST', headers: { 'Content-Type': 'multipart/related; boundary=' + sep }, body }, 45000);
}
async function get(uid, name) {
  const f = await find(uid, name);
  if (!f) return null;
  const r = await call(FILES + '/' + f.id + '?alt=media', {}, 30000);
  return r.ok ? r : null;
}
async function remove(uid, name) {
  const f = await find(uid, name);
  if (f) await call(FILES + '/' + f.id, { method: 'DELETE' });
}
async function usage(uid) {
  const a = await listAll(mine(uid), 'id,size');
  return { n: a.length, bytes: a.reduce((t, f) => t + (+f.size || 0), 0) };
}
const has = async (uid, name) => !!(await find(uid, name));
const files = uid => listAll(mine(uid), 'id,name,size,createdTime');
module.exports = { ready, upload, get, remove, usage, has, files };
