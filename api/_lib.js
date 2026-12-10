const crypto = require('crypto');

const env = k => String(process.env[k] || '').trim().replace(/^(['"])([\s\S]*)\1$/, '$2').trim();
const APP_KEY = env('APP_KEY');
const SB_URL = env('SUPABASE_URL').replace(/\/+$/, ''), SB_SVC = env('SUPABASE_SERVICE_ROLE_KEY'), SB_ANON = env('SUPABASE_ANON_KEY');
const configured = () => !!(SB_URL && SB_SVC && APP_KEY);
const num = (k, d) => Number(env(k)) > 0 ? Number(env(k)) : d;
const UNT_H = num('APP_TTL_UNTRUSTED_H', 12), IDLE_H = num('APP_TTL_TRUSTED_H', 24), MAX_D = num('APP_TRUST_MAX_DAYS', 30);
const FAIL_MAX = 5, FAIL_WIN = 900 * 1000;
const TID_RE = /^[\w-]{8,32}$/, UID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/;
const NAME = 'stc_auth';
const enc = encodeURIComponent;

const keyHdr = key => Object.assign({ apikey: key }, /^eyJ/.test(key) ? { Authorization: 'Bearer ' + key } : {});
async function sb(path, opt, ms, key) {
  const ac = new AbortController(), tm = setTimeout(() => ac.abort(), ms || 12000);
  try { return await fetch(SB_URL + path, Object.assign({}, opt, { signal: ac.signal, headers: Object.assign(keyHdr(key || SB_SVC), opt && opt.headers) })); }
  finally { clearTimeout(tm); }
}
async function rest(method, path, body, prefer, ms) {
  const h = { 'Content-Type': 'application/json' }; if (prefer) h.Prefer = prefer;
  const r = await sb('/rest/v1/' + path, { method, headers: h, body: body === undefined ? undefined : JSON.stringify(body) }, ms);
  const txt = await r.text(); let j = null; try { j = txt ? JSON.parse(txt) : null; } catch (e) { }
  if (!r.ok) { const e = new Error((j && (j.message || j.error_description || j.error)) || ('HTTP ' + r.status)); e.status = r.status; e.code = j && j.code; throw e; }
  return j;
}
const netErr = e => e && e.name === 'AbortError' ? 'Supabase phản hồi quá chậm' : 'Không kết nối được Supabase';

const DEV_MAX = 10, DEV_IDLE_MS = 30 * 86400000;
const CFG_MAX = 400000;
const CFG_KEYS = ['stcfg', 'stcx', 'tpl', 'goals', 'rvpref', 'lastAcc', 'snz', 'theme', 'sbc', 'fx', 'hidtabs', 'aicon'];
const dbErr = e => e && e.status ? 'Cơ sở dữ liệu: ' + e.message : netErr(e);

async function cfgSync(uid, c, write) {
  const rows = await rest('GET', 'cfg?select=k,t,v&user_id=eq.' + uid), cur = {};
  rows.forEach(r => { if (CFG_KEYS.includes(r.k)) cur[r.k] = { t: +r.t, v: r.v }; });
  const saved = [], conflict = [], bad = [], set = (c && c.set) || {}, up = [], del = [];
  if (write) Object.keys(set).forEach(k => {
    if (!CFG_KEYS.includes(k)) { bad.push(k); return; }
    const x = set[k] || {}, v = x.v == null ? null : String(x.v), base = +x.base || 0, r = cur[k];
    if (v !== null && v.length > CFG_MAX) { bad.push(k); return; }
    if (!r) { if (v !== null) { cur[k] = { t: Date.now(), v }; up.push(k); } saved.push(k); return; }
    if (r.t === base || (v !== null && r.v === v)) {
      if (v === null) { delete cur[k]; del.push(k); }
      else if (r.v !== v) { cur[k] = { t: Math.max(Date.now(), r.t + 1), v }; up.push(k); }
      saved.push(k);
    } else conflict.push(k);
  });
  if (up.length) await rest('POST', 'cfg?on_conflict=user_id,k', up.map(k => ({ user_id: uid, k, t: cur[k].t, v: cur[k].v })), 'resolution=merge-duplicates,return=minimal');
  if (del.length) await rest('DELETE', 'cfg?user_id=eq.' + uid + '&k=in.(' + del.map(enc).join(',') + ')', undefined, 'return=minimal');
  let crev = 0; Object.keys(cur).forEach(k => { crev = Math.max(crev, cur[k].t); });
  return { cfg: cur, saved, conflict, bad, crev };
}

async function kvRun(op, d) {
  const R = o => Object.assign({ ok: true, kv: 1 }, o), E = (err, user) => ({ ok: false, kv: 1, user: user ? 1 : 0, err });
  switch (op) {
    case 'cfg.sync': {
      const uid = String(d.uid || '');
      if (!UID_RE.test(uid)) return E('Thiếu mã người dùng', false);
      return R(await cfgSync(uid, d.cfg, !(d.cfg && d.cfg.get)));
    }
    case 'dedupe': {
      const first = await rest('POST', 'rpc/tg_first', { p_key: String(d.key == null ? '' : d.key).slice(0, 200) });
      return R({ first: first === true });
    }
    default: return E('Thao tác kv không hợp lệ: ' + op, false);
  }
}
async function kv(op, extra) {
  if (!configured()) return { ok: false, err: 'Chưa cấu hình SUPABASE_URL / SUPABASE_SERVICE_ROLE_KEY / APP_KEY trên Vercel' };
  try { return await kvRun(String(op).slice(0, 30), extra || {}); }
  catch (e) { return { ok: false, err: e && e.status ? 'Supabase báo lỗi: ' + e.message + ' (đã chạy patch_multiuser.sql chưa?)' : netErr(e) }; }
}

async function isAdmin(uid) {
  if (!UID_RE.test(String(uid || ''))) return false;
  try { const a = await rest('GET', 'profiles?select=is_admin&user_id=eq.' + uid + '&limit=1'); return !!(a && a[0] && a[0].is_admin === true); }
  catch (e) { return false; }
}
async function userName(uid) {
  if (!UID_RE.test(String(uid || ''))) return '';
  try {
    const a = await rest('GET', 'profiles?select=display_name&user_id=eq.' + uid + '&limit=1');
    const n = a && a[0] && String(a[0].display_name || '').trim();
    if (n) return n;
    const u = await userInfo(uid);
    return u ? String(u.email || '').split('@')[0] : '';
  } catch (e) { return ''; }
}
async function userInfo(uid) {
  try {
    const r = await sb('/auth/v1/admin/users/' + uid, { method: 'GET' }, 8000), j = await r.json();
    return r.ok && j && j.id ? { email: j.email || '' } : null;
  } catch (e) { return null; }
}

const hash = s => crypto.createHash('sha256').update(String(s)).digest();
const sig = p => crypto.createHmac('sha256', hash('stc-auth|' + APP_KEY + '|' + SB_SVC)).update(p).digest('base64url');
const eq = (a, b) => crypto.timingSafeEqual(hash(a), hash(b));
const FLAGS = '; Path=/api; HttpOnly; Secure; SameSite=Strict';
const clear = () => NAME + '=' + FLAGS + '; Max-Age=0';
function cookie(tid, iat, uid) {
  const now = Date.now(); iat = +iat || now; tid = TID_RE.test(String(tid || '')) ? tid : '-';
  if (!UID_RE.test(String(uid || ''))) throw new Error('Thiếu mã người dùng khi cấp cookie');
  const exp = tid === '-' ? Math.floor(iat / 1000) + UNT_H * 3600 : Math.min(Math.floor(now / 1000) + IDLE_H * 3600, Math.floor(iat / 1000) + MAX_D * 86400);
  const p = iat + '.' + exp + '.' + tid + '.' + uid;
  return NAME + '=' + p + '.' + sig(p) + FLAGS + '; Max-Age=' + Math.max(0, exp - Math.floor(now / 1000));
}

const AS = new Map(), ASP = new Map();
async function state(uid) {
  const now = Date.now(), c = AS.get(uid);
  if (c && now - c.t <= 10000) return c;
  let p = ASP.get(uid);
  if (!p) {
    p = rest('POST', 'rpc/stc_auth_state', { p_uid: uid }, undefined, 8000).then(j => {
      AS.set(uid, { v: +j.v || 0, d: new Set(j.d || []), u: j.u !== false, t: Date.now() });
    }).catch(() => {
      const o = AS.get(uid);
      AS.set(uid, { v: o ? o.v : 0, d: o ? o.d : null, u: o ? o.u : true, t: Date.now() + 50000 });
    }).finally(() => ASP.delete(uid));
    ASP.set(uid, p);
    if (AS.size > 2000) for (const [k, v] of AS) if (now - v.t > 60000) AS.delete(k);
  }
  await p;
  return AS.get(uid);
}
const setState = (uid, f) => { const c = AS.get(uid) || { v: 0, d: null, u: true, t: 0 }; AS.set(uid, Object.assign({}, c, f(c), { t: Date.now() })); };
const revokedAt = async uid => (await state(uid)).v;
async function revokeAll(uid) {
  const t = Date.now();
  try { await rest('POST', 'profiles?on_conflict=user_id', [{ user_id: uid, revoked_at: t }], 'resolution=merge-duplicates,return=minimal'); }
  catch (e) { return false; }
  setState(uid, () => ({ v: t })); return true;
}

async function session(req, res) {
  if (!configured()) return null;
  const c = String(req.headers.cookie || '').split(/;\s*/).find(x => x.startsWith(NAME + '='));
  const a = c ? c.slice(NAME.length + 1).split('.') : [];
  if (a.length !== 5) return null;
  const p = a.slice(0, 4).join('.'), tid = a[2], uid = a[3];
  if (!UID_RE.test(uid) || !eq(a[4], sig(p))) return null;
  const iat = +a[0], exp = +a[1], now = Date.now();
  if (!(exp > now / 1000)) return null;
  const st = await state(uid);
  if (st.u === false) return null;
  if (!(iat >= st.v)) return null;
  if (tid === '-') return iat + UNT_H * 3600e3 > now ? { iat, exp, tid, uid } : null;
  if (!TID_RE.test(tid) || iat + MAX_D * 86400e3 <= now) return null;
  if (st.d && !st.d.has(tid)) return null;
  if (res && exp - now / 1000 < IDLE_H * 1800) {
    res.setHeader('Set-Cookie', cookie(tid, iat, uid));
    devTouch(uid, tid, req);
  }
  return { iat, exp, tid, uid };
}
const ok = async (req, res) => !!(await session(req, res));

const devRow = o => ({ id: o.id, n: o.name || '', t: Date.parse(o.created_at) || 0, l: Date.parse(o.last_used) || 0, ip: o.ip || '' });
const deviceTrusted = async (uid, did) => { did = String(did || ''); if (!TID_RE.test(did) || !UID_RE.test(String(uid || ''))) return false; const d = (await state(uid)).d; return !!(d && d.has(did)); };
async function devAdd(req, uid) {
  const id = crypto.randomBytes(12).toString('base64url');
  try {
    await rest('DELETE', 'trusted_devices?user_id=eq.' + uid + '&last_used=lt.' + enc(new Date(Date.now() - DEV_IDLE_MS).toISOString()), undefined, 'return=minimal');
    const a = await rest('GET', 'trusted_devices?select=id&user_id=eq.' + uid);
    if (a.length >= DEV_MAX) return { ok: false, err: 'Tối đa ' + DEV_MAX + ' thiết bị tin cậy, hãy bỏ bớt' };
    await rest('POST', 'trusted_devices', [{ user_id: uid, id, name: devName(req).slice(0, 60), ip: clientIp(req).slice(0, 60) }], 'return=minimal');
  } catch (e) { return { ok: false, err: dbErr(e) }; }
  setState(uid, c => ({ d: new Set([...(c.d || []), id]) }));
  return { ok: true, id };
}
async function devList(uid) { try { return (await rest('GET', 'trusted_devices?select=id,name,ip,created_at,last_used&user_id=eq.' + uid + '&order=last_used.desc')).map(devRow); } catch (e) { return null; } }
async function devDel(uid, id) {
  id = String(id || '');
  try { await rest('DELETE', 'trusted_devices?user_id=eq.' + uid + '&id=eq.' + enc(id), undefined, 'return=minimal'); } catch (e) { return false; }
  setState(uid, c => { if (!c.d) return {}; const d = new Set(c.d); d.delete(id); return { d }; });
  return true;
}
async function devKeep(uid, keep) {
  keep = String(keep || '-');
  try { await rest('DELETE', 'trusted_devices?user_id=eq.' + uid + '&id=neq.' + enc(keep), undefined, 'return=minimal'); } catch (e) { return false; }
  setState(uid, c => ({ d: new Set(TID_RE.test(keep) && c.d && c.d.has(keep) ? [keep] : []) }));
  return true;
}
function devTouch(uid, id, req) {
  rest('PATCH', 'trusted_devices?user_id=eq.' + uid + '&id=eq.' + enc(id), { last_used: new Date().toISOString(), ip: clientIp(req).slice(0, 60), name: devName(req).slice(0, 60) }, 'return=minimal').catch(() => { });
}

const clientIp = req => String(req.headers['x-vercel-forwarded-for'] || req.headers['x-real-ip'] || req.headers['x-forwarded-for'] || (req.socket && req.socket.remoteAddress) || 'x').split(',')[0].trim();

function devName(req) {
  const u = String(req.headers['user-agent'] || '');
  const os = /Windows/.test(u) ? 'Windows' : /iPhone|iPad/.test(u) ? 'iOS' : /Android/.test(u) ? 'Android' : /Mac OS X/.test(u) ? 'macOS' : /Linux/.test(u) ? 'Linux' : '';
  const br = /Edg\//.test(u) ? 'Edge' : /Firefox|FxiOS/.test(u) ? 'Firefox' : /CriOS|Chrome/.test(u) ? 'Chrome' : /Safari/.test(u) ? 'Safari' : 'Trình duyệt';
  return br + (os ? ' · ' + os : '');
}
const tgKey = () => hash('stc-tg|' + APP_KEY);
function tgEnc(s) {
  const iv = crypto.randomBytes(12), c = crypto.createCipheriv('aes-256-gcm', tgKey(), iv);
  const e = Buffer.concat([c.update(String(s), 'utf8'), c.final()]);
  return [iv, c.getAuthTag(), e].map(b => b.toString('base64url')).join('.');
}
function tgDec(s) {
  try {
    const [iv, tag, e] = String(s).split('.').map(x => Buffer.from(x, 'base64url'));
    const d = crypto.createDecipheriv('aes-256-gcm', tgKey(), iv); d.setAuthTag(tag);
    return Buffer.concat([d.update(e), d.final()]).toString('utf8');
  } catch (e) { return ''; }
}
async function tgGet(uid) {
  if (!UID_RE.test(String(uid || ''))) return null;
  const a = await rest('GET', 'tg_settings?select=token_enc,chat_id,bot&user_id=eq.' + uid + '&limit=1');
  const r = a && a[0], token = r ? tgDec(r.token_enc) : '';
  return token && r.chat_id ? { token, chat: r.chat_id, bot: r.bot || '' } : null;
}
const tgSet = (uid, token, chat, bot) => rest('POST', 'tg_settings?on_conflict=user_id', [{ user_id: uid, token_enc: tgEnc(token), chat_id: String(chat), bot: String(bot || ''), updated_at: new Date().toISOString() }], 'resolution=merge-duplicates,return=minimal');
const tgDel = uid => rest('DELETE', 'tg_settings?user_id=eq.' + uid, undefined, 'return=minimal');
async function tgCall(token, method, payload, ms) {
  const ac = new AbortController(), tm = setTimeout(() => ac.abort(), ms || 15000);
  try {
    const r = await fetch('https://api.telegram.org/bot' + token + '/' + method, { method: 'POST', signal: ac.signal, headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(payload || {}) });
    return await r.json();
  } catch (e) { return { ok: false, description: e && e.name === 'AbortError' ? 'Telegram phản hồi quá chậm' : 'Không gọi được Telegram' }; }
  finally { clearTimeout(tm); }
}
async function tgSend(uid, text, silent, ms) {
  let s; try { s = await tgGet(uid); } catch (e) { return { ok: false, err: netErr(e) }; }
  if (!s) return { ok: true, none: true };
  const j = await tgCall(s.token, 'sendMessage', { chat_id: s.chat, text, disable_notification: !!silent }, ms);
  return j.ok ? { ok: true } : { ok: false, err: j.description || 'Telegram từ chối' };
}
async function tgAlert(uid, text, silent) {
  if (!uid || env('ALERT_LOGIN') === '0') return;
  try { await tgSend(uid, text, silent, 5000); } catch (e) { }
}
const vnTime = t => new Date(t).toLocaleString('vi-VN', { timeZone: 'Asia/Ho_Chi_Minh', hour12: false });
async function logLogin(req, method, good, lock, uid) {
  const now = Date.now(), ip = clientIp(req), d = devName(req);
  try {
    const j = await rest('POST', 'rpc/stc_log_login', { p_uid: UID_RE.test(String(uid || '')) ? uid : null, p_ip: ip, p_dev: d, p_method: method, p_ok: !!good, p_lim: lock ? FAIL_MAX : 0, p_win_s: Math.round(FAIL_WIN / 1000) });
    if (!j) return {};
    if (j.locked) {
      await tgAlert(uid, '🚨 Nhập ĐÚNG mật khẩu nhưng IP đang bị khóa — Sổ Thu Chi\nIP: ' + ip + '\n' + d + '\n🕒 ' + vnTime(now) + '\nCó thể kẻ lạ đang đoán mật khẩu của bạn: nên đổi mật khẩu.', false);
      return { locked: true, wait: j.wait || 900 };
    }
    let alert = null;
    if (good) {
      const prev = j.prev || [];
      if (prev.length && !prev.some(p => p.ip === ip && p.d === d)) {
        const known = prev.some(p => p.d === d);
        alert = { silent: known, text: (known ? 'ℹ️ Đăng nhập từ IP mới' : '🚨 Đăng nhập từ thiết bị MỚI') + ' — Sổ Thu Chi\n' + d + '\nIP: ' + ip + '\nCách: ' + method + '\n🕒 ' + vnTime(now) + '\nKhông phải bạn? Vào Cài đặt → Đăng nhập và thiết bị → Thu hồi, rồi đổi mật khẩu.' };
      }
    } else {
      const n = j.n || 0;
      if (n === 3 || n === 5) alert = { silent: false, text: '⚠️ Sai mật khẩu ' + n + ' lần liên tiếp — Sổ Thu Chi\nIP: ' + ip + '\n' + d + (n >= 5 ? '\nIP này đã bị khóa 15 phút.' : '') + '\n🕒 ' + vnTime(now) };
    }
    if (alert) await tgAlert(uid, alert.text, alert.silent);
    return { n: j.n || 0 };
  } catch (e) { return {}; }
}
async function loginList(uid) {
  try {
    const q = (okv, n) => rest('GET', 'login_events?select=created_at,ip,device,method,ok&user_id=eq.' + uid + '&hidden=eq.false&ok=eq.' + okv + '&order=created_at.desc&limit=' + n);
    const [a, b] = await Promise.all([q(true, 40), q(false, 15)]);
    return a.concat(b).map(x => ({ t: Date.parse(x.created_at) || 0, ip: x.ip || '', d: x.device || '', m: x.method || '', ok: x.ok ? 1 : 0 })).sort((x, y) => y.t - x.t);
  } catch (e) { return null; }
}
async function clearLogins(uid) {
  try { await rest('PATCH', 'login_events?user_id=eq.' + uid + '&hidden=eq.false', { hidden: true }, 'return=minimal'); return true; } catch (e) { return false; }
}

async function sync(uid, body, ms) {
  try {
    const j = await rest('POST', 'rpc/stc_sync', { p_uid: uid, p_ops: body.ops || [], p_rev: body.rev || '', p_fast: !!body.fast, p_sid: body.sid || '' }, undefined, ms || 50000);
    if (j && Array.isArray(j.purged)) {   // phải await: trên Vercel hàm bị đóng băng ngay sau khi trả lời, việc xóa chạy nền sẽ bị cắt
      const p = j.purged; delete j.purged;
      if (p.length) await imgDeleteNotes(uid, p).catch(e => console.error('imgDelete:', e && e.message));
    }
    return j;
  } catch (e) {
    if (e.code === 'P0001') return { ok: false, reject: true, err: e.message };
    if (e.code === '42883' || e.code === 'PGRST202') return { ok: false, net: true, hubErr: true, err: 'Chưa có hàm stc_sync trong Supabase: hãy chạy supabase_schema.sql' };
    return { ok: false, net: true, hubErr: true, err: e.status ? 'Cơ sở dữ liệu: ' + e.message : netErr(e) };
  }
}

// ===== Gửi email qua SMTP (trước đây là _mail.js) =====
const mailer = (() => {
const module = { exports: {} };
// Gửi email qua SMTP (TLS, cổng 465), không dùng thư viện ngoài.
// Biến môi trường: SMTP_USER, SMTP_PASS (bắt buộc); SMTP_HOST (mặc định smtp.gmail.com), SMTP_PORT (465), MAIL_FROM (mặc định = SMTP_USER).
const tls = require('tls');
const crypto = require('crypto');

const cfg = () => ({ host: env('SMTP_HOST') || 'smtp.gmail.com', port: Number(env('SMTP_PORT')) || 465, user: env('SMTP_USER'), pass: env('SMTP_PASS'), from: env('MAIL_FROM') || env('SMTP_USER') });
const mailReady = () => { const c = cfg(); return !!(c.user && c.pass); };
const b64 = s => Buffer.from(String(s), 'utf8').toString('base64');
const addr = s => { s = String(s); if (!/^[^\s<>@,;]+@[^\s<>@,;]+$/.test(s)) throw new Error('Địa chỉ email không hợp lệ'); return s; };   // chặn chèn lệnh SMTP

function sendMail(to, subject, text) {
  const c = cfg(), from = addr(c.from); to = addr(to);
  const msg = [
    'From: =?UTF-8?B?' + b64('Sổ Thu Chi') + '?= <' + from + '>',
    'To: <' + to + '>',
    'Subject: =?UTF-8?B?' + b64(subject) + '?=',
    'Date: ' + new Date().toUTCString(),
    'Message-ID: <' + crypto.randomBytes(16).toString('hex') + '@' + from.split('@')[1] + '>',
    'MIME-Version: 1.0',
    'Content-Type: text/plain; charset=utf-8',
    'Content-Transfer-Encoding: base64',
    '',
    b64(text).replace(/.{76}/g, '$&\r\n')
  ].join('\r\n');
  // [lệnh gửi đi, mã trả lời mong đợi]
  const steps = [[null, 220], ['EHLO so-thu-chi', 250], ['AUTH PLAIN ' + b64('\0' + c.user + '\0' + c.pass.replace(/\s+/g, '')), 235],
    ['MAIL FROM:<' + from + '>', 250], ['RCPT TO:<' + to + '>', 250], ['DATA', 354], [msg + '\r\n.', 250]];
  return new Promise((ok, fail) => {
    let i = 0, buf = '', done = false;
    const sock = tls.connect({ host: c.host, port: c.port, servername: c.host });
    const end = err => { if (done) return; done = true; clearTimeout(timer); if (err) { sock.destroy(); fail(err); } else { sock.end('QUIT\r\n'); ok(); } };
    const timer = setTimeout(() => end(new Error('SMTP quá thời gian chờ')), 12000);
    sock.setEncoding('utf8');
    sock.on('error', end);
    sock.on('close', () => end(new Error('SMTP đóng kết nối')));
    sock.on('data', d => {
      buf += d;
      let m;
      while (!done && (m = buf.match(/^(?:\d{3}-[^\n]*\n)*(\d{3})(?: [^\n]*)?\n/))) {
        buf = buf.slice(m[0].length);
        if (+m[1] !== steps[i][1]) return end(new Error('SMTP trả mã ' + m[1] + ' ở bước ' + i));   // không đưa mật khẩu vào log
        if (++i >= steps.length) return end();
        sock.write(steps[i][0] + '\r\n');
      }
    });
  });
}
module.exports = { sendMail, mailReady };
return module.exports;
})();
const { sendMail, mailReady } = mailer;

// ===== Google Drive (trước đây là _drive.js) =====
const drive = (() => {
const module = { exports: {} };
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
return module.exports;
})();
const IMG_RE = /\/api\/img\?f=[0-9a-f-]{36}\/[\w.-]+/g;
const IMG_MAX_B64 = 2e6;   // client đã nén ~300 KB; Vercel cũng chặn body > 4,5 MB
const IMG_QUOTA_MB = num('IMG_QUOTA_MB', 100), IMG_QUOTA_FILES = num('IMG_QUOTA_FILES', 1000);
const IMG_ORPHAN_MS = 3 * 86400000;   // ảnh đã tải lên nhưng không giao dịch nào dùng, quá 3 ngày thì dọn (job offline có thể chờ lâu mới lưu giao dịch)
// Đoán loại ảnh từ byte đầu file, không tin mime do client gửi
const imgSniff = b => b.length > 12 && b[0] === 0xFF && b[1] === 0xD8 && b[2] === 0xFF ? 'image/jpeg'
  : b.length > 12 && b.subarray(0, 8).equals(Buffer.from([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])) ? 'image/png'
  : b.length > 12 && b.toString('latin1', 0, 4) === 'RIFF' && b.toString('latin1', 8, 12) === 'WEBP' ? 'image/webp' : '';
const imgOkName = n => /^\w[\w.-]{0,149}$/.test(n);
// Danh sách file ảnh của một người dùng: [{ name, size, t }] hoặc null nếu không đọc được
async function imgList(uid) {
  try {
    if (drive.ready()) return (await drive.files(uid)).map(f => ({ name: f.name, size: +f.size || 0, t: Date.parse(f.createdTime) || 0 }));
    const out = [];
    for (let off = 0; off < 20000; off += 1000) {
      const r = await sb('/storage/v1/object/list/receipts', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ prefix: uid, limit: 1000, offset: off }) }, 10000);
      if (!r.ok) return null;
      const a = await r.json();
      if (!Array.isArray(a)) return null;
      a.forEach(o => { if (o && o.name) out.push({ name: o.name, size: +(o.metadata && o.metadata.size) || 0, t: Date.parse(o.created_at) || 0 }); });
      if (a.length < 1000) break;
    }
    return out;
  } catch (e) { return null; }
}
async function imgUsage(uid) {
  const a = await imgList(uid);
  return a ? { n: a.length, bytes: a.reduce((t, f) => t + f.size, 0) } : null;
}
async function imgInUse(uid, p) {
  const q = enc('*' + p + '*');
  try {
    const a = await rest('GET', 'transactions?select=id&user_id=eq.' + uid + '&note=like.' + q + '&limit=1');
    if (a && a.length) return true;
    const b = await rest('GET', 'trash?select=seq&user_id=eq.' + uid + '&restored=eq.&note=like.' + q + '&limit=1');
    return !!(b && b.length);
  } catch (e) { return true; }   // không chắc thì giữ ảnh
}
async function imgRemove(uid, paths) {
  if (!paths.length) return;
  const own = uid + '/';
  if (drive.ready()) for (const p of paths) await drive.remove(uid, p.slice(own.length)).catch(e => console.error('drive:', e.message));
  await sb('/storage/v1/object/receipts', { method: 'DELETE', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ prefixes: paths }) }, 20000);
}
// Dọn ảnh mồ côi: job bị hủy / bị từ chối sau khi đã tải ảnh, hoặc ảnh bị gỡ khỏi giao dịch lúc sửa.
// Chỉ xóa khi chắc chắn: file đủ cũ, không còn link trong giao dịch / thùng rác, và kiểm tra lại từng file trước khi xóa.
async function imgSweep(uid) {
  if (!UID_RE.test(String(uid || ''))) return 0;
  const all = await imgList(uid);
  if (!all) return 0;
  const old = all.filter(f => f.t && Date.now() - f.t > IMG_ORPHAN_MS && imgOkName(f.name));
  if (!old.length) return 0;
  const used = new Set(), q = enc('*/api/img?f=*');
  const take = a => (a || []).forEach(x => (String(x.note || '').match(IMG_RE) || []).forEach(u => used.add(u.slice('/api/img?f='.length))));
  const page = async path => { for (let o = 0; o < 50000; o += 1000) { const a = await rest('GET', path + '&limit=1000&offset=' + o); take(a); if (!a || a.length < 1000) break; } };
  try {
    await page('transactions?select=note&user_id=eq.' + uid + '&note=like.' + q);
    await page('trash?select=note&user_id=eq.' + uid + '&restored=eq.&note=like.' + q);
  } catch (e) { return 0; }   // đọc không đủ thì không xóa gì
  const paths = [];
  for (const f of old) {
    if (paths.length >= 200) break;
    const p = uid + '/' + f.name;
    if (!used.has(p) && !(await imgInUse(uid, p))) paths.push(p);
  }
  await imgRemove(uid, paths);
  return paths.length;
}
// Tên file = tên gợi nhớ từ client + 16 ký tự băm nội dung: gửi lại cùng một ảnh (mất mạng, thử lại) ra đúng tên cũ, không sinh file thừa.
async function imgUpload(uid, img) {
  if (!img || typeof img.data !== 'string' || !img.data) throw new UErr('Thiếu dữ liệu ảnh');
  if (img.data.length > IMG_MAX_B64) throw new UErr('Ảnh quá lớn');
  const buf = Buffer.from(img.data, 'base64'), mime = imgSniff(buf);
  if (!mime) throw new UErr('Tệp không phải ảnh JPG, PNG hoặc WebP');
  const ext = mime === 'image/png' ? 'png' : mime === 'image/webp' ? 'webp' : 'jpg';
  const base = String(img.name || 'anh').replace(/\.[^.]*$/, '').replace(/[^\w-]+/g, '_').slice(0, 40) || 'anh';
  const file = base + '-' + crypto.createHash('sha256').update(buf).digest('hex').slice(0, 16) + '.' + ext;
  const res = { ok: true, url: '/api/img?f=' + uid + '/' + file, name: file, size: buf.length };
  if (drive.ready() && await drive.has(uid, file).catch(() => false)) return res;   // đã có (lần gửi trước thành công nhưng mất phản hồi)
  const full = u => u && (u.n >= IMG_QUOTA_FILES || u.bytes + buf.length > IMG_QUOTA_MB * 1048576);
  let use = await imgUsage(uid);
  if (full(use) || (use && use.n > 50 && Math.random() < 0.03)) {
    await Promise.race([imgSweep(uid).catch(() => 0), new Promise(r => setTimeout(r, 8000))]);
    if (full(use)) use = await imgUsage(uid);
  }
  if (full(use)) throw new UErr('Đã đủ dung lượng ảnh (' + IMG_QUOTA_MB + ' MB mỗi người dùng), hãy xóa bớt giao dịch có ảnh cũ');
  const r = drive.ready() ? await drive.upload(uid, file, mime, buf) : await sb('/storage/v1/object/receipts/' + uid + '/' + file, { method: 'POST', headers: { 'Content-Type': mime, 'x-upsert': 'false' }, body: buf }, 45000);
  if (!r.ok) {
    let j = null; try { j = await r.json(); } catch (e) { }
    if (r.status === 409 || (j && (+j.statusCode === 409 || /duplicate|already exists/i.test(String(j.error || j.message || ''))))) return res;   // đã có file này
    throw new UErr('Không lưu được ảnh (' + ((j && (j.message || (j.error && j.error.message || j.error))) || 'HTTP ' + r.status) + ')');
  }
  return res;
}
async function imgFetch(uid, f) {
  if (!/^[0-9a-f-]{36}\/[\w.-]{1,150}$/.test(f) || f.split('/')[0] !== uid) return null;
  if (drive.ready()) { const d = await drive.get(uid, f.slice(uid.length + 1)); if (d) return d; }
  const r = await sb('/storage/v1/object/receipts/' + f, { method: 'GET' }, 30000);
  return r.ok ? r : null;
}
async function imgDeleteNotes(uid, notes) {
  if (!UID_RE.test(String(uid || ''))) return;
  const own = uid + '/', all = new Set();
  (notes || []).forEach(n => (String(n).match(IMG_RE) || []).forEach(u => {
    const p = u.slice('/api/img?f='.length), name = p.slice(own.length);
    if (p.startsWith(own) && !p.includes('..') && imgOkName(name)) all.add(p);
  }));
  const paths = []; for (const p of all) if (!(await imgInUse(uid, p))) paths.push(p);
  await imgRemove(uid, paths);
}

const TX_TYPES = new Set(['Chi', 'Thu', 'Chuyển khoản', 'Điều chỉnh']);
const DATE_RE = /^\d{4}-\d{2}-\d{2}$/;
const MAX_OPS = 500, MAX_AMT = 1e12;
function cleanRow(r) {
  if (!r || typeof r !== 'object' || Array.isArray(r)) return { err: 'Giao dịch không hợp lệ' };
  const id = String(r.id == null ? '' : r.id);
  if (!id || id.length > 64) return { err: 'Mã giao dịch không hợp lệ' };
  if (!TX_TYPES.has(r.type)) return { err: 'Loại giao dịch không hợp lệ' };
  if (!DATE_RE.test(String(r.date || ''))) return { err: 'Ngày giao dịch không hợp lệ (cần dạng YYYY-MM-DD)' };
  if (typeof r.amount !== 'number' && !(typeof r.amount === 'string' && r.amount.trim())) return { err: 'Thiếu số tiền' };
  const a = Number(r.amount);
  if (!isFinite(a) || Math.abs(a) > MAX_AMT) return { err: 'Số tiền không hợp lệ' };
  if (Math.abs(a - Math.round(a)) > 1e-6) return { err: 'Số tiền phải là số nguyên (không dùng dấu thập phân)' };
  const amount = Math.round(a);
  if (amount === 0) return { err: 'Số tiền phải khác 0' };
  if (amount < 0 && r.type !== 'Điều chỉnh') return { err: 'Số tiền phải lớn hơn 0' };
  const acc = String(r.acc == null ? '' : r.acc).trim(), to = String(r.accTo == null ? '' : r.accTo).trim();
  if (!acc || acc.length > 100) return { err: 'Thiếu tài khoản' };
  if (r.type === 'Chuyển khoản') {
    if (!to) return { err: 'Chuyển khoản thiếu tài khoản nhận' };
    if (to === acc) return { err: 'Tài khoản nguồn và nhận phải khác nhau' };
  }
  const cut = (v, n) => String(v == null ? '' : v).slice(0, n);
  const out = { amount };
  if ('note' in r) out.note = cut(r.note, 2000);
  if ('cat' in r) out.cat = cut(r.cat, 100);
  if ('sub' in r) out.sub = cut(r.sub, 100);
  return { row: Object.assign({}, r, out) };
}
function cleanOps(ops) {
  if (ops.length > MAX_OPS) return { err: 'Quá nhiều thao tác trong một lần gửi' };
  const out = [];
  for (const x of ops) {
    if (x && x.op === 'tx.save') {
      const c = cleanRow(x.row);
      if (c.err) return { err: c.err };
      out.push(Object.assign({}, x, { row: c.row }));
    } else if (x && (x.op === 'tx.del' || x.op === 'tx.purge') && typeof x.id !== 'string' && typeof x.id !== 'number') return { err: 'Thiếu mã giao dịch cần xóa' };
    else out.push(x);
  }
  return { ops: out };
}

class UErr extends Error { }
const b64 = b => Buffer.from(b).toString('base64url'), unb = s => Buffer.from(String(s || ''), 'base64url');
const sha = b => crypto.createHash('sha256').update(b).digest();
const parse = s => { try { return JSON.parse(s); } catch (e) { return null; } };
function site(req) {
  const host = String(req.headers['x-forwarded-host'] || req.headers.host || '').split(',')[0].trim(), id = host.replace(/:\d+$/, '');
  const proto = /^(localhost|127\.0\.0\.1)$/.test(id) ? String(req.headers['x-forwarded-proto'] || 'http') : 'https';
  return { id, origin: proto + '://' + host };
}
const newChallenge = () => b64(crypto.randomBytes(32));
function readClient(req, cdB64, type) {
  const buf = unb(cdB64), S = site(req), cd = parse(buf.toString('utf8'));
  if (!cd || cd.type !== type || cd.origin !== S.origin || cd.crossOrigin === true || typeof cd.challenge !== 'string' || cd.challenge.length > 100) throw new UErr('Dữ liệu xác thực không hợp lệ');
  return { hash: sha(buf), S, ch: cd.challenge };
}
function pubKey(spki) { return crypto.createPublicKey({ key: spki, format: 'der', type: 'spki' }); }
const verifySig = (rec, data, sig) => { try { return crypto.verify(rec.a === -8 ? null : 'sha256', data, pubKey(unb(rec.k)), sig); } catch (e) { return false; } };

async function verifyPassword(email, pw) {
  const r = await sb('/auth/v1/token?grant_type=password', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ email, password: pw }) }, 12000, SB_ANON || SB_SVC);
  let j = null; try { j = await r.json(); } catch (e) { }
  if (r.ok && j && j.user && j.user.id) return { uid: j.user.id };
  if (r.status === 400 || r.status === 401 || r.status === 422) return null;
  throw new Error('Supabase Auth HTTP ' + r.status);
}
async function uidByEmail(email) {
  try { const r = await rest('POST', 'rpc/stc_uid_by_email', { p_email: email }); return UID_RE.test(String(r)) ? String(r) : null; }
  catch (e) { return null; }
}
async function confirmPw(req, S, pw) {
  pw = String(pw || '').slice(0, 200);
  if (!pw) throw new UErr('Nhập mật khẩu để xác nhận');
  const ip = clientIp(req);
  let nf;
  try { nf = await rest('GET', 'login_events?select=created_at&ip=eq.' + enc(ip) + '&ok=eq.false&cleared=eq.false&created_at=gt.' + enc(new Date(Date.now() - FAIL_WIN).toISOString()) + '&limit=' + FAIL_MAX); }
  catch (e) { throw new UErr(dbErr(e)); }
  if (nf.length >= FAIL_MAX) throw new UErr('Thử sai quá nhiều lần, hãy đợi vài phút');
  const info = await userInfo(S.uid);
  if (!info || !info.email) throw new UErr('Không xác nhận được mật khẩu, hãy thử lại');
  let v;
  try { v = await verifyPassword(String(info.email).trim().toLowerCase(), pw); }
  catch (e) { throw new UErr(netErr(e)); }
  if (!v || v.uid !== S.uid) {
    const r = await logLogin(req, 'Sai mật khẩu', false, true, S.uid);
    throw new UErr(r && r.n >= FAIL_MAX ? 'Thử sai quá nhiều lần, hãy đợi vài phút' : 'Sai mật khẩu');
  }
}
const memFail = new Map();
async function doLogin(req, res, body) {
  const ip = clientIp(req), now = Date.now();
  for (const [k, v] of memFail) if (v.exp < now) memFail.delete(k);
  const m = memFail.get(ip);
  if (m && m.n >= FAIL_MAX) return res.status(429).json({ ok: false, wait: Math.ceil((m.exp - now) / 1000), err: 'Thử sai quá nhiều lần' });
  const email = String(body.email || '').trim().toLowerCase().slice(0, 200), pw = String(body.login || '').slice(0, 200);
  let v = null;
  try { v = email && pw && /^[^\s@]+@[^\s@]+$/.test(email) ? await verifyPassword(email, pw) : null; }
  catch (e) { return res.status(200).json({ ok: false, net: true, err: netErr(e) }); }
  if (!v) {
    if (m) m.n++; else memFail.set(ip, { n: 1, exp: now + FAIL_WIN });
    const fuid = email ? await uidByEmail(email) : null;
    const [r] = await Promise.all([logLogin(req, 'Sai mật khẩu', false, true, fuid), new Promise(r => setTimeout(r, 500))]);
    if (r && r.n >= FAIL_MAX) memFail.set(ip, { n: FAIL_MAX, exp: Date.now() + FAIL_WIN });
    return res.status(200).json({ ok: false, err: 'Sai mật khẩu' });
  }
  const r = await logLogin(req, 'Mật khẩu', true, true, v.uid);
  if (r && r.locked) {
    memFail.set(ip, { n: FAIL_MAX, exp: Date.now() + r.wait * 1000 });
    return res.status(429).json({ ok: false, wait: r.wait, err: 'Thử sai quá nhiều lần' });
  }
  memFail.delete(ip);
  const did = String(body.did || '').slice(0, 40), trusted = await deviceTrusted(v.uid, did);
  res.setHeader('Set-Cookie', cookie(trusted ? did : '-', 0, v.uid));
  return res.status(200).json({ ok: true, trusted, uid: v.uid, name: await userName(v.uid) });
}

const memSign = new Map();
async function doSignup(req, res, body) {
  const send = (c, b) => res.status(c).json(b);
  if (env('SIGNUP') === '0') return send(403, { ok: false, err: 'Hiện chưa mở đăng ký tài khoản mới' });
  if (String(body.website || '').trim()) return send(200, { ok: false, err: 'Yêu cầu không hợp lệ' });
  const email = String(body.email || '').trim().toLowerCase(), pw = String(body.password || ''), name = String(body.name || '').trim().replace(/\s+/g, ' ').slice(0, 40);
  if (!email || email.length > 200 || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) return send(200, { ok: false, err: 'Email không hợp lệ' });
  if (pw.length < 8) return send(200, { ok: false, err: 'Mật khẩu cần ít nhất 8 ký tự' });
  if (Buffer.byteLength(pw, 'utf8') > 72) return send(200, { ok: false, err: 'Mật khẩu quá dài (tối đa 72 ký tự)' });
  const ip = clientIp(req), now = Date.now();
  for (const [k, v] of memSign) if (v.exp < now) memSign.delete(k);
  const q = memSign.get(ip) || { n: 0, exp: now + 3600e3 };
  q.n++; memSign.set(ip, q);
  const perIp = num('SIGNUP_PER_IP_H', 3), code = String(body.code || '').replace(/\s+/g, '');
  if (q.n > perIp * 5) return send(429, { ok: false, err: 'Đăng ký quá nhiều lần từ mạng này, hãy thử lại sau' });
  if (!mailReady()) return send(200, { ok: false, err: 'Máy chủ chưa cấu hình gửi email' });
  const codeHash = c => crypto.createHmac('sha256', 'stc-signup|' + APP_KEY).update(email + '|' + c).digest('base64url');
  try {
    const gate = await rest('POST', 'rpc/stc_signup_gate', { p_ip: ip, p_per_ip: code ? 1000000 : perIp, p_max_users: num('MAX_USERS', 200) });
    if (gate === 'full') return send(200, { ok: false, err: 'Hệ thống đã đủ số người dùng cho phép' });
    if (gate !== 'ok') return send(429, { ok: false, err: 'Đăng ký quá nhiều lần từ mạng này, hãy thử lại sau 1 giờ' });
    if (!code) {
      await logLogin(req, 'Đăng ký', true, false, null);
      if (await uidByEmail(email)) return send(200, { ok: false, err: 'Email này đã có tài khoản, hãy đăng nhập' });
      const c = String(crypto.randomInt(0, 1e8)).padStart(8, '0');
      if (await rest('POST', 'rpc/stc_signup_issue', { p_email: email, p_hash: codeHash(c) }) !== true) return send(200, { ok: false, needCode: true, err: 'Mã vừa được gửi hoặc đã gửi quá nhiều lần, hãy kiểm tra email hay đợi một lúc' });
      await sendMail(email, 'Mã xác minh Sổ Thu Chi', 'Mã xác minh đăng ký của bạn: ' + c + '\n\nMã có hạn 15 phút.\nNếu bạn không đăng ký, hãy bỏ qua email này.').catch(async e => { await rest('POST', 'rpc/stc_signup_cancel', { p_email: email }).catch(() => { }); throw e; });
      return send(200, { ok: false, needCode: true, msg: 'Đã gửi mã 8 số tới ' + email + '. Kiểm tra cả mục Spam.' });
    }
    if (!/^\d{8}$/.test(code) || await rest('POST', 'rpc/stc_signup_check', { p_email: email, p_hash: codeHash(code) }) !== true) return send(200, { ok: false, needCode: true, err: 'Mã không đúng hoặc đã hết hạn' });
  } catch (e) {
    console.error('signup:', e && e.message);
    return send(200, { ok: false, net: true, err: 'Chưa xác minh được email, hãy thử lại sau' });
  }
  const display = name || email.split('@')[0];
  let r, j = null;
  try {
    r = await sb('/auth/v1/admin/users', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ email, password: pw, email_confirm: true, user_metadata: { display_name: display } }) }, 12000);
    try { j = await r.json(); } catch (e) { }
  } catch (e) { return send(200, { ok: false, net: true, err: netErr(e) }); }
  if (!r.ok || !j || !j.id) {
    const msg = String((j && (j.msg || j.message || j.error_description)) || ''), code = String((j && j.error_code) || '');
    if (r.status === 422 && (/exist|already|registered/i.test(code + ' ' + msg))) return send(200, { ok: false, err: 'Email này đã có tài khoản, hãy đăng nhập' });
    if (/weak|password/i.test(code + ' ' + msg)) return send(200, { ok: false, needCode: true, err: 'Mật khẩu quá yếu, hãy chọn mật khẩu dài và khó đoán hơn' });
    return send(200, { ok: false, needCode: true, err: 'Chưa tạo được tài khoản, hãy thử lại sau' });
  }
  const uid = String(j.id);
  await rest('POST', 'rpc/stc_signup_done', { p_email: email }).catch(() => { });
  try { await rest('POST', 'profiles?on_conflict=user_id', [{ user_id: uid, display_name: display }], 'resolution=merge-duplicates,return=minimal'); } catch (e) { }
  await rest('POST', 'rpc/stc_seed_defaults', { p_uid: uid }).catch(() => { }); // danh mục mặc định, không phụ thuộc trigger DB
  await logLogin(req, 'Tạo tài khoản', true, false, uid);
  res.setHeader('Set-Cookie', cookie('-', 0, uid));
  return send(200, { ok: true, trusted: false, uid, name: display });
}

async function backup(uid) {
  if (!UID_RE.test(String(uid || ''))) return { ok: false, err: 'Chưa đăng nhập' };
  const j = await sync(uid, { ops: [], rev: '' }, 30000);
  if (!j.ok) return { ok: false, err: j.err || 'Không đọc được dữ liệu' };
  const cj = await kv('cfg.sync', { uid, cfg: { get: true } });
  if (!cj.ok) return { ok: false, err: 'Không đọc được cài đặt: ' + (cj.err || 'lỗi không rõ') };
  const cfg = {}; Object.keys(cj.cfg || {}).forEach(k => { cfg[k] = cj.cfg[k].v; });
  const data = { app: 'so-thu-chi', v: 1, at: new Date().toISOString(), rev: String(j.rev || ''), tx: j.tx || [], acc: j.acc || [], cat: j.cat || [], lim: j.lim || [], trash: j.trash || [], cfg };
  const day = new Date(Date.now() + 7 * 3600e3).toISOString().slice(0, 10);
  return { ok: true, name: 'stc-' + day + '.json', n: data.tx.length, at: data.at, data };
}

module.exports = {
  env, configured, kv, sb, rest, enc, ok, session, cookie, clear, revokeAll, revokedAt, clientIp, devName, logLogin, loginList, clearLogins,
  deviceTrusted, devAdd, devList, devDel, devKeep, isAdmin, userName, userInfo, FAIL_MAX, FAIL_WIN,
  tgGet, tgSet, tgDel, tgCall, tgSend,
  sync, imgUpload, imgFetch, imgDeleteNotes, imgSweep, IMG_RE, cleanOps, cleanRow, doLogin, doSignup, verifyPassword, confirmPw, uidByEmail, backup,
  UErr, b64, unb, sha, parse, site, newChallenge, readClient, pubKey, verifySig,
  sendMail, mailReady
};
