// _lib.js — toàn bộ phần dùng chung của /api, bản Supabase (thay Google Sheet / Apps Script / Kv.gs). Tên bắt đầu bằng "_" nên Vercel KHÔNG coi là API route.
//  1. Cấu hình + gọi Supabase (REST, Storage, Auth)   2. Cài đặt đồng bộ (cfg), chống trùng Telegram
//  3. Cookie đăng nhập + thiết bị tin cậy + lịch sử đăng nhập (mỗi người một dữ liệu riêng)   4. sync(): gọi hàm Postgres stc_sync   5. Ảnh đính kèm (Storage)   6. Kiểm tra giao dịch
//  7. WebAuthn   8. Đăng nhập (email + mật khẩu của Supabase Auth)   9. Sao lưu (chỉ khi người dùng yêu cầu)
// Không dùng thư viện ngoài: chỉ fetch tới Supabase.
const crypto = require('crypto');

// ===================== 1. CẤU HÌNH + GỌI SUPABASE =====================
const env = k => String(process.env[k] || '').trim().replace(/^(['"])([\s\S]*)\1$/, '$2').trim();   // bỏ dấu nháy / khoảng trắng thừa
const APP_KEY = env('APP_KEY');
const SB_URL = env('SUPABASE_URL').replace(/\/+$/, ''), SB_SVC = env('SUPABASE_SERVICE_ROLE_KEY'), SB_ANON = env('SUPABASE_ANON_KEY');
const configured = () => !!(SB_URL && SB_SVC && APP_KEY);   // nhiều người dùng: không ghim một chủ sổ nữa
const num = (k, d) => Number(env(k)) > 0 ? Number(env(k)) : d;
const UNT_H = num('APP_TTL_UNTRUSTED_H', 12), IDLE_H = num('APP_TTL_TRUSTED_H', 24), MAX_D = num('APP_TRUST_MAX_DAYS', 30);
const FAIL_MAX = 5, FAIL_WIN = 900 * 1000;   // sai mật khẩu liên tiếp từ một IP: khóa 15 phút (đếm ở bảng props nên không bị reset khi Vercel khởi động lại)
const TID_RE = /^[\w-]{8,32}$/, UID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/;
const NAME = 'stc_auth';
const enc = encodeURIComponent;

// Khóa dạng JWT (eyJ...) gửi cả apikey lẫn Authorization; khóa mới (sb_secret_...) chỉ gửi apikey.
const keyHdr = key => Object.assign({ apikey: key }, /^eyJ/.test(key) ? { Authorization: 'Bearer ' + key } : {});
async function sb(path, opt, ms, key) {   // trả về Response; hết giờ thì ném AbortError
  const ac = new AbortController(), tm = setTimeout(() => ac.abort(), ms || 12000);
  try { return await fetch(SB_URL + path, Object.assign({}, opt, { signal: ac.signal, headers: Object.assign(keyHdr(key || SB_SVC), opt && opt.headers) })); }
  finally { clearTimeout(tm); }
}
async function rest(method, path, body, prefer, ms) {   // PostgREST: trả về JSON, lỗi thì ném Error có .status / .code (P0001 = lỗi nghiệp vụ do hàm Postgres raise exception)
  const h = { 'Content-Type': 'application/json' }; if (prefer) h.Prefer = prefer;
  const r = await sb('/rest/v1/' + path, { method, headers: h, body: body === undefined ? undefined : JSON.stringify(body) }, ms);
  const txt = await r.text(); let j = null; try { j = txt ? JSON.parse(txt) : null; } catch (e) { }
  if (!r.ok) { const e = new Error((j && (j.message || j.error_description || j.error)) || ('HTTP ' + r.status)); e.status = r.status; e.code = j && j.code; throw e; }
  return j;
}
const netErr = e => e && e.name === 'AbortError' ? 'Supabase phản hồi quá chậm' : 'Không kết nối được Supabase';

// ===================== 2. CÀI ĐẶT ĐỒNG BỘ (cfg) + CHỐNG TRÙNG TELEGRAM =====================
// Phần đăng nhập / thiết bị / passkey KHÔNG còn nằm ở bảng props dùng chung: mỗi thứ có bảng riêng theo user_id (xem patch_multiuser.sql).
const DEV_MAX = 10, DEV_IDLE_MS = 30 * 86400000;
const CFG_MAX = 400000;
const CFG_KEYS = ['stcfg', 'stcx', 'tpl', 'goals', 'rvpref', 'lastAcc', 'snz', 'theme', 'sbc', 'fx', 'hidtabs', 'aicon'];   // phải khớp CS_KEYS trong app.js
const dbErr = e => e && e.status ? 'Cơ sở dữ liệu: ' + e.message : netErr(e);

// c = { get:true } hoặc { set:{ khóa:{ v, base } } }. Ghi khi: khóa chưa có, hoặc base khớp bản máy chủ, hoặc cùng nội dung; ngược lại báo xung đột để máy khách gộp 3 chiều.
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

// kv(op, extra) -> { ok, kv:1, ... } (giữ giao diện cũ cho store.js / telegram.js). Chỉ còn 2 thao tác.
async function kvRun(op, d) {
  const R = o => Object.assign({ ok: true, kv: 1 }, o), E = (err, user) => ({ ok: false, kv: 1, user: user ? 1 : 0, err });
  switch (op) {
    case 'cfg.sync': {
      const uid = String(d.uid || '');
      if (!UID_RE.test(uid)) return E('Thiếu mã người dùng', false);
      return R(await cfgSync(uid, d.cfg, !(d.cfg && d.cfg.get)));
    }
    case 'dedupe': {   // first=true: chưa ai gửi tin này trong 90 giây qua (chống trùng Telegram giữa nhiều thiết bị). Hàm tg_first tự dọn mục cũ.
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

// Cờ quản trị: đọc từ bảng profiles mỗi lần cần (cột is_admin), KHÔNG đưa vào cookie và không tin gì từ trình duyệt gửi lên.
async function isAdmin(uid) {
  if (!UID_RE.test(String(uid || ''))) return false;
  try { const a = await rest('GET', 'profiles?select=is_admin&user_id=eq.' + uid + '&limit=1'); return !!(a && a[0] && a[0].is_admin === true); }
  catch (e) { return false; }
}
// Tên hiển thị ('' nếu chưa đặt) và thông tin Auth (email) của một người dùng.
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
async function userInfo(uid) {   // { email } hoặc null
  try {
    const r = await sb('/auth/v1/admin/users/' + uid, { method: 'GET' }, 8000), j = await r.json();
    return r.ok && j && j.id ? { email: j.email || '' } : null;
  } catch (e) { return null; }
}

// ===================== 3. COOKIE ĐĂNG NHẬP + THIẾT BỊ TIN CẬY =====================
// Cookie HttpOnly: <iat_ms>.<exp_s>.<tid>.<uid>.<chữ ký HMAC>. tid = '-' (thiết bị KHÔNG tin cậy, mặc định) hoặc mã thiết bị tin cậy (có dòng trong bảng trusted_devices của đúng người dùng đó).
//  Không tin cậy: hết hạn cố định 12 giờ sau khi đăng nhập, không gia hạn.
//  Tin cậy: hạn trượt, mỗi lần dùng gia hạn thêm 24 giờ (hết hạn nếu 24 giờ không mở), tối đa 30 ngày kể từ lúc đăng nhập. Bỏ thiết bị khỏi danh sách = cookie đó mất hiệu lực (trong ~10 giây).
//  "Đăng xuất tất cả" = ghi mốc thời gian (profiles.revoked_at) của riêng người đó; cookie của người đó cấp trước mốc bị loại.
// Đổi APP_KEY hoặc SUPABASE_SERVICE_ROLE_KEY => mọi cookie cũ mất hiệu lực.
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

// Trạng thái xác thực CỦA TỪNG NGƯỜI: mốc "đăng xuất tất cả" + thiết bị tin cậy + tài khoản còn dùng được. Cache 10 giây trong bộ nhớ instance, theo uid.
// Lỗi đọc: giữ giá trị cũ, thử lại sau ~1 phút; chưa từng đọc được thì d = null (chấp nhận cookie tin cậy đã có chữ ký, không khóa nhầm).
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
    if (AS.size > 2000) for (const [k, v] of AS) if (now - v.t > 60000) AS.delete(k);   // giữ bộ nhớ gọn khi có nhiều người dùng
  }
  await p;
  return AS.get(uid);
}
const setState = (uid, f) => { const c = AS.get(uid) || { v: 0, d: null, u: true, t: 0 }; AS.set(uid, Object.assign({}, c, f(c), { t: Date.now() })); };
const revokedAt = async uid => (await state(uid)).v;
async function revokeAll(uid) {   // ghi mốc thu hồi của riêng người này
  const t = Date.now();
  try { await rest('POST', 'profiles?on_conflict=user_id', [{ user_id: uid, revoked_at: t }], 'resolution=merge-duplicates,return=minimal'); }
  catch (e) { return false; }
  setState(uid, () => ({ v: t })); return true;
}

// Trả về { iat, exp, tid, uid } nếu cookie hợp lệ, ngược lại null. Truyền res để tự gia hạn cookie của thiết bị tin cậy.
async function session(req, res) {
  if (!configured()) return null;   // thiếu cấu hình thì không ai hợp lệ
  const c = String(req.headers.cookie || '').split(/;\s*/).find(x => x.startsWith(NAME + '='));
  const a = c ? c.slice(NAME.length + 1).split('.') : [];
  if (a.length !== 5) return null;
  const p = a.slice(0, 4).join('.'), tid = a[2], uid = a[3];
  if (!UID_RE.test(uid) || !eq(a[4], sig(p))) return null;
  const iat = +a[0], exp = +a[1], now = Date.now();
  if (!(exp > now / 1000)) return null;
  const st = await state(uid);
  if (st.u === false) return null;   // tài khoản đã bị xóa / khóa
  if (!(iat >= st.v)) return null;   // người này đã bấm "đăng xuất tất cả" sau khi cookie được cấp
  if (tid === '-') return iat + UNT_H * 3600e3 > now ? { iat, exp, tid, uid } : null;
  if (!TID_RE.test(tid) || iat + MAX_D * 86400e3 <= now) return null;
  if (st.d && !st.d.has(tid)) return null;   // thiết bị đã bị bỏ khỏi danh sách tin cậy của người này
  if (res && exp - now / 1000 < IDLE_H * 1800) {   // còn dưới nửa hạn: gia hạn thêm 24 giờ (không vượt trần 30 ngày) và ghi "dùng lần cuối"
    res.setHeader('Set-Cookie', cookie(tid, iat, uid));
    devTouch(uid, tid, req);   // nền, không chặn
  }
  return { iat, exp, tid, uid };
}
const ok = async (req, res) => !!(await session(req, res));

// ---- Thiết bị tin cậy (bảng trusted_devices, theo user_id) ----
const devRow = o => ({ id: o.id, n: o.name || '', t: Date.parse(o.created_at) || 0, l: Date.parse(o.last_used) || 0, ip: o.ip || '' });
const deviceTrusted = async (uid, did) => { did = String(did || ''); if (!TID_RE.test(did) || !UID_RE.test(String(uid || ''))) return false; const d = (await state(uid)).d; return !!(d && d.has(did)); };
async function devAdd(req, uid) {   // { ok, id } hoặc { ok:false, err }
  const id = crypto.randomBytes(12).toString('base64url');
  try {
    await rest('DELETE', 'trusted_devices?user_id=eq.' + uid + '&last_used=lt.' + enc(new Date(Date.now() - DEV_IDLE_MS).toISOString()), undefined, 'return=minimal');   // dọn máy 30 ngày không dùng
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
async function devKeep(uid, keep) {   // chỉ giữ một thiết bị của NGƯỜI NÀY; thiết bị của người khác không bị đụng tới
  keep = String(keep || '-');
  try { await rest('DELETE', 'trusted_devices?user_id=eq.' + uid + '&id=neq.' + enc(keep), undefined, 'return=minimal'); } catch (e) { return false; }
  setState(uid, c => ({ d: new Set(TID_RE.test(keep) && c.d && c.d.has(keep) ? [keep] : []) }));
  return true;
}
function devTouch(uid, id, req) {
  rest('PATCH', 'trusted_devices?user_id=eq.' + uid + '&id=eq.' + enc(id), { last_used: new Date().toISOString(), ip: clientIp(req).slice(0, 60), name: devName(req).slice(0, 60) }, 'return=minimal').catch(() => { });
}

// IP thật của client. Trên Vercel, x-vercel-forwarded-for / x-real-ip do nền tảng đặt, client không giả được;
// x-forwarded-for phần đầu thì client tự thêm được nên chỉ dùng làm phương án cuối.
const clientIp = req => String(req.headers['x-vercel-forwarded-for'] || req.headers['x-real-ip'] || req.headers['x-forwarded-for'] || (req.socket && req.socket.remoteAddress) || 'x').split(',')[0].trim();

// ---- Lịch sử đăng nhập (bảng props: 40 lần thành công + 15 lần sai mật khẩu, tách riêng để kẻ đoán mò không đẩy mất lịch sử thật) ----
function devName(req) {
  const u = String(req.headers['user-agent'] || '');
  const os = /Windows/.test(u) ? 'Windows' : /iPhone|iPad/.test(u) ? 'iOS' : /Android/.test(u) ? 'Android' : /Mac OS X/.test(u) ? 'macOS' : /Linux/.test(u) ? 'Linux' : '';
  const br = /Edg\//.test(u) ? 'Edge' : /Firefox|FxiOS/.test(u) ? 'Firefox' : /CriOS|Chrome/.test(u) ? 'Chrome' : /Safari/.test(u) ? 'Safari' : 'Trình duyệt';
  return br + (os ? ' · ' + os : '');
}
// ---- Telegram của TỪNG người dùng: mỗi người tự cấu hình bot riêng (bảng tg_settings) ----
// Token được mã hóa AES-256-GCM bằng khóa lấy từ APP_KEY; bảng bật RLS không có policy nên trình duyệt không đọc được.
// Đổi APP_KEY => token đã lưu không giải mã được nữa (coi như chưa cấu hình), người dùng phải nhập lại token.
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
async function tgGet(uid) {   // { token, chat, bot } hoặc null nếu chưa cấu hình. Ném lỗi nếu không đọc được Supabase.
  if (!UID_RE.test(String(uid || ''))) return null;
  const a = await rest('GET', 'tg_settings?select=token_enc,chat_id,bot&user_id=eq.' + uid + '&limit=1');
  const r = a && a[0], token = r ? tgDec(r.token_enc) : '';
  return token && r.chat_id ? { token, chat: r.chat_id, bot: r.bot || '' } : null;
}
const tgSet = (uid, token, chat, bot) => rest('POST', 'tg_settings?on_conflict=user_id', [{ user_id: uid, token_enc: tgEnc(token), chat_id: String(chat), bot: String(bot || ''), updated_at: new Date().toISOString() }], 'resolution=merge-duplicates,return=minimal');
const tgDel = uid => rest('DELETE', 'tg_settings?user_id=eq.' + uid, undefined, 'return=minimal');
async function tgCall(token, method, payload, ms) {   // trả về JSON của Telegram ({ ok, result | description }); không bao giờ ném lỗi (và không để token lọt vào thông báo lỗi)
  const ac = new AbortController(), tm = setTimeout(() => ac.abort(), ms || 15000);
  try {
    const r = await fetch('https://api.telegram.org/bot' + token + '/' + method, { method: 'POST', signal: ac.signal, headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(payload || {}) });
    return await r.json();
  } catch (e) { return { ok: false, description: e && e.name === 'AbortError' ? 'Telegram phản hồi quá chậm' : 'Không gọi được Telegram' }; }
  finally { clearTimeout(tm); }
}
async function tgSend(uid, text, silent, ms) {   // { ok:true, none:true } nếu người dùng chưa cấu hình bot
  let s; try { s = await tgGet(uid); } catch (e) { return { ok: false, err: netErr(e) }; }
  if (!s) return { ok: true, none: true };
  const j = await tgCall(s.token, 'sendMessage', { chat_id: s.chat, text, disable_notification: !!silent }, ms);
  return j.ok ? { ok: true } : { ok: false, err: j.description || 'Telegram từ chối' };
}
// Cảnh báo đăng nhập gửi bằng bot của CHÍNH người đó (telegram.js cần cookie nên không dùng được ở đây). Không rõ người dùng / chưa cấu hình thì bỏ qua. Tắt hẳn: ALERT_LOGIN=0 trên Vercel.
async function tgAlert(uid, text, silent) {
  if (!uid || env('ALERT_LOGIN') === '0') return;
  try { await tgSend(uid, text, silent, 5000); } catch (e) { }
}
const vnTime = t => new Date(t).toLocaleString('vi-VN', { timeZone: 'Asia/Ho_Chi_Minh', hour12: false });
async function logLogin(req, method, good, lock, uid) {   // không bao giờ ném lỗi, không làm hỏng đăng nhập nếu Supabase lỗi. Trả { locked, wait } khi IP đang bị khóa, hoặc { n } = số lần sai còn hiệu lực. lock=true: áp giới hạn sai mật khẩu theo IP (đếm ở bảng login_events, hàm stc_log_login)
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
      // Có lịch sử mà chưa từng thấy đúng cặp (IP + trình duyệt) này => báo. Chưa có lịch sử thì không báo.
      const prev = j.prev || [];
      if (prev.length && !prev.some(p => p.ip === ip && p.d === d)) {
        const known = prev.some(p => p.d === d);
        alert = { silent: known, text: (known ? 'ℹ️ Đăng nhập từ IP mới' : '🚨 Đăng nhập từ thiết bị MỚI') + ' — Sổ Thu Chi\n' + d + '\nIP: ' + ip + '\nCách: ' + method + '\n🕒 ' + vnTime(now) + '\nKhông phải bạn? Vào Cài đặt → Đăng nhập và thiết bị → Thu hồi, rồi đổi mật khẩu.' };
      }
    } else {   // sai mật khẩu liên tiếp từ cùng một IP trong 15 phút: báo ở lần thứ 3 và lần thứ 5 (lần 5 là bị khóa)
      const n = j.n || 0;
      if (n === 3 || n === 5) alert = { silent: false, text: '⚠️ Sai mật khẩu ' + n + ' lần liên tiếp — Sổ Thu Chi\nIP: ' + ip + '\n' + d + (n >= 5 ? '\nIP này đã bị khóa 15 phút.' : '') + '\n🕒 ' + vnTime(now) };
    }
    if (alert) await tgAlert(uid, alert.text, alert.silent);
    return { n: j.n || 0 };
  } catch (e) { return {}; }
}
async function loginList(uid) {   // null = không đọc được từ Supabase. 40 lần thành công + 15 lần sai gần nhất, tách riêng để kẻ đoán mò không đẩy mất lịch sử thật
  try {
    const q = (okv, n) => rest('GET', 'login_events?select=created_at,ip,device,method,ok&user_id=eq.' + uid + '&hidden=eq.false&ok=eq.' + okv + '&order=created_at.desc&limit=' + n);
    const [a, b] = await Promise.all([q(true, 40), q(false, 15)]);
    return a.concat(b).map(x => ({ t: Date.parse(x.created_at) || 0, ip: x.ip || '', d: x.device || '', m: x.method || '', ok: x.ok ? 1 : 0 })).sort((x, y) => y.t - x.t);
  } catch (e) { return null; }
}
async function clearLogins(uid) {   // chỉ ẩn khỏi danh sách; bộ đếm khóa theo IP không bị ảnh hưởng
  try { await rest('PATCH', 'login_events?user_id=eq.' + uid + '&hidden=eq.false', { hidden: true }, 'return=minimal'); return true; } catch (e) { return false; }
}

// ===================== 4. SYNC: gọi hàm Postgres stc_sync =====================
// body = { ops, rev, fast, sid }. Hàm Postgres ghi nguyên tử (thay LockService) và trả về cùng định dạng Apps Script cũ, nên app.js dùng như trước.
// Lỗi nghiệp vụ (raise exception, mã P0001) -> { ok:false, reject:true, err } để app hiện thông báo NGAY và không thử lại; lỗi hạ tầng -> hubErr để app giữ lại và thử gửi lại.
async function sync(uid, body, ms) {
  try {
    const j = await rest('POST', 'rpc/stc_sync', { p_uid: uid, p_ops: body.ops || [], p_rev: body.rev || '', p_fast: !!body.fast, p_sid: body.sid || '' }, undefined, ms || 50000);
    if (j && Array.isArray(j.purged)) { if (j.purged.length) imgDeleteNotes(uid, j.purged).catch(() => { }); delete j.purged; }   // xóa vĩnh viễn: dọn file ảnh không còn ai dùng (nền, không chặn)
    return j;
  } catch (e) {
    if (e.code === 'P0001') return { ok: false, reject: true, err: e.message };   // [SỬA 3] reject:true để app.js không thử lại vô ích
    if (e.code === '42883' || e.code === 'PGRST202') return { ok: false, net: true, hubErr: true, err: 'Chưa có hàm stc_sync trong Supabase: hãy chạy supabase_schema.sql' };
    return { ok: false, net: true, hubErr: true, err: e.status ? 'Cơ sở dữ liệu: ' + e.message : netErr(e) };
  }
}

// ===================== 5. ẢNH ĐÍNH KÈM (Supabase Storage, bucket riêng tư "receipts") =====================
// Trong ghi chú, ảnh là đường dẫn của chính app: /api/img?f=<uid>/<tên file>. Máy chủ kiểm tra cookie rồi mới đọc từ Storage nên ảnh không công khai.
const IMG_RE = /\/api\/img\?f=[0-9a-f-]{36}\/[\w.-]+/g;
const IMG_MAX_B64 = 14e6;
const IMG_QUOTA_MB = num('IMG_QUOTA_MB', 100), IMG_QUOTA_FILES = num('IMG_QUOTA_FILES', 1000);   // hạn mức ảnh MỖI người dùng (gói Free chỉ có 1 GB Storage cho cả hệ thống)
async function imgUsage(uid) {   // { n, bytes } hoặc null nếu không đọc được (khi đó không chặn)
  try {
    const r = await sb('/storage/v1/object/list/receipts', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ prefix: uid, limit: IMG_QUOTA_FILES + 1, offset: 0 }) }, 10000);
    if (!r.ok) return null;
    const a = await r.json();
    return Array.isArray(a) ? { n: a.length, bytes: a.reduce((t, o) => t + (+(o && o.metadata && o.metadata.size) || 0), 0) } : null;
  } catch (e) { return null; }
}
async function imgUpload(uid, img) {
  if (!img || !img.data) throw new UErr('Thiếu dữ liệu ảnh');
  if (img.data.length > IMG_MAX_B64) throw new UErr('Ảnh quá lớn');
  const mime = /^image\/(jpeg|png|webp)$/.test(img.mime) ? img.mime : 'image/jpeg', ext = mime === 'image/png' ? 'png' : mime === 'image/webp' ? 'webp' : 'jpg';
  const base = String(img.name || 'anh').replace(/\.[^.]*$/, '').replace(/[^\w-]+/g, '_').slice(0, 40) || 'anh';
  const file = Date.now().toString(36) + '-' + crypto.randomBytes(4).toString('hex') + '-' + base + '.' + ext, buf = Buffer.from(img.data, 'base64');
  const use = await imgUsage(uid);
  if (use && (use.n >= IMG_QUOTA_FILES || use.bytes + buf.length > IMG_QUOTA_MB * 1048576)) throw new UErr('Đã đủ dung lượng ảnh (' + IMG_QUOTA_MB + ' MB mỗi người dùng), hãy xóa bớt giao dịch có ảnh cũ');
  const r = await sb('/storage/v1/object/receipts/' + uid + '/' + file, { method: 'POST', headers: { 'Content-Type': mime, 'x-upsert': 'false' }, body: buf }, 45000);
  if (!r.ok) { let m = ''; try { m = (await r.json()).message || ''; } catch (e) { } throw new UErr('Không lưu được ảnh (' + (m || 'HTTP ' + r.status) + '). Đã chạy supabase_schema.sql chưa?'); }
  return { ok: true, url: '/api/img?f=' + uid + '/' + file, name: file, size: buf.length };
}
async function imgFetch(uid, f) {   // f = "<uid>/<file>": chỉ đọc ảnh của chính mình
  if (!/^[0-9a-f-]{36}\/[\w.-]{1,150}$/.test(f) || f.split('/')[0] !== uid) return null;
  const r = await sb('/storage/v1/object/receipts/' + f, { method: 'GET' }, 30000);
  return r.ok ? r : null;
}
// [SỬA 4] Ảnh còn được giao dịch khác (vd bản "Nhân đôi") hoặc mục thùng rác khác DÙNG CỦA CHÍNH NGƯỜI NÀY thì KHÔNG xóa file.
// Hàm này chạy SAU khi stc_sync đã xóa dòng bị purge, nên kết quả không tự tính chính giao dịch vừa xóa. Lỗi truy vấn: giữ ảnh cho an toàn.
async function imgInUse(uid, p) {
  const q = enc('*' + p + '*');
  try {
    const a = await rest('GET', 'transactions?select=id&user_id=eq.' + uid + '&note=like.' + q + '&limit=1');
    if (a && a.length) return true;
    const b = await rest('GET', 'trash?select=seq&user_id=eq.' + uid + '&restored=eq.&note=like.' + q + '&limit=1');
    return !!(b && b.length);
  } catch (e) { return true; }
}
// Chỉ xóa file nằm trong thư mục của CHÍNH người dùng này (<uid>/<tên file>). Ghi chú là chữ người dùng tự nhập, nên link trỏ tới ảnh của
// người khác (hoặc có "..") bị bỏ qua: không ai xóa được ảnh của người khác bằng cách dán link vào ghi chú rồi xóa giao dịch.
async function imgDeleteNotes(uid, notes) {
  if (!UID_RE.test(String(uid || ''))) return;
  const own = uid + '/', all = new Set();
  (notes || []).forEach(n => (String(n).match(IMG_RE) || []).forEach(u => {
    const p = u.slice('/api/img?f='.length), name = p.slice(own.length);
    if (p.startsWith(own) && !p.includes('..') && /^\w[\w.-]{0,149}$/.test(name)) all.add(p);
  }));
  const paths = []; for (const p of all) if (!(await imgInUse(uid, p))) paths.push(p);
  if (paths.length) await sb('/storage/v1/object/receipts', { method: 'DELETE', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ prefixes: paths }) }, 20000);
}

// ===================== 6. KIỂM TRA GIAO DỊCH =====================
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
  const cut = (v, n) => String(v == null ? '' : v).slice(0, n);   // Postgres lưu văn bản thuần: không cần chặn ký tự công thức như Google Sheet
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

// ===================== 7. WEBAUTHN (PASSKEY) =====================
class UErr extends Error { }   // lỗi cho người dùng thấy; lỗi khác chỉ báo chung chung
const b64 = b => Buffer.from(b).toString('base64url'), unb = s => Buffer.from(String(s || ''), 'base64url');
const sha = b => crypto.createHash('sha256').update(b).digest();
const parse = s => { try { return JSON.parse(s); } catch (e) { return null; } };
function site(req) {   // tên miền (rpId) và origin mà trình duyệt đang dùng
  const host = String(req.headers['x-forwarded-host'] || req.headers.host || '').split(',')[0].trim(), id = host.replace(/:\d+$/, '');
  const proto = /^(localhost|127\.0\.0\.1)$/.test(id) ? String(req.headers['x-forwarded-proto'] || 'http') : 'https';
  return { id, origin: proto + '://' + host };
}
const newChallenge = () => b64(crypto.randomBytes(32));
function readClient(req, cdB64, type) {   // kiểm clientDataJSON (loại, origin); challenge được tiêu thụ (dùng một lần) ở bước sau, trong kvRun
  const buf = unb(cdB64), S = site(req), cd = parse(buf.toString('utf8'));
  if (!cd || cd.type !== type || cd.origin !== S.origin || typeof cd.challenge !== 'string' || cd.challenge.length > 100) throw new UErr('Dữ liệu xác thực không hợp lệ');
  return { hash: sha(buf), S, ch: cd.challenge };
}
function pubKey(spki) { return crypto.createPublicKey({ key: spki, format: 'der', type: 'spki' }); }
const verifySig = (rec, data, sig) => { try { return crypto.verify(rec.a === -8 ? null : 'sha256', data, pubKey(unb(rec.k)), sig); } catch (e) { return false; } };

// ===================== 8. ĐĂNG NHẬP + ĐĂNG KÝ (email + mật khẩu của Supabase Auth) =====================
// Supabase Auth kiểm tra mật khẩu; máy chủ này cấp cookie riêng (HMAC, có uid) để giữ nguyên thiết bị tin cậy / thu hồi / passkey.
// Giới hạn thử sai: 5 lần sai trong 15 phút từ một IP thì khóa IP đó (đếm ở bảng login_events), kể cả khi sau đó nhập đúng.
// Bộ đếm trong bộ nhớ chỉ là lớp chặn nhanh, không phải nguồn sự thật nên không sao nếu Vercel khởi động lại.
// Thành công => cookie HttpOnly. Mặc định thiết bị KHÔNG tin cậy (hạn 12 giờ); gửi kèm did của thiết bị đã được tin cậy CỦA CHÍNH NGƯỜI NÀY thì cấp cookie tin cậy.
// Trả về { uid, name } nếu đúng, null nếu sai email / mật khẩu, ném lỗi nếu không hỏi được Supabase.
async function verifyPassword(email, pw) {
  const r = await sb('/auth/v1/token?grant_type=password', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ email, password: pw }) }, 12000, SB_ANON || SB_SVC);
  let j = null; try { j = await r.json(); } catch (e) { }
  if (r.ok && j && j.user && j.user.id) return { uid: j.user.id };
  if (r.status === 400 || r.status === 401 || r.status === 422) return null;   // sai email / mật khẩu, hoặc tài khoản chưa xác nhận / bị khóa
  throw new Error('Supabase Auth HTTP ' + r.status);
}
// Chỉ để gửi cảnh báo "sai mật khẩu liên tiếp" về bot Telegram của đúng chủ tài khoản (phản hồi cho người nhập sai vẫn y hệt nhau). Lỗi thì trả null.
async function uidByEmail(email) {
  try { const r = await rest('POST', 'rpc/stc_uid_by_email', { p_email: email }); return UID_RE.test(String(r)) ? String(r) : null; }
  catch (e) { return null; }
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
  if (r && r.locked) {   // đúng mật khẩu nhưng IP đã sai quá nhiều lần: vẫn từ chối
    memFail.set(ip, { n: FAIL_MAX, exp: Date.now() + r.wait * 1000 });
    return res.status(429).json({ ok: false, wait: r.wait, err: 'Thử sai quá nhiều lần' });
  }
  memFail.delete(ip);
  const did = String(body.did || '').slice(0, 40), trusted = await deviceTrusted(v.uid, did);
  res.setHeader('Set-Cookie', cookie(trusted ? did : '-', 0, v.uid));
  return res.status(200).json({ ok: true, trusted, uid: v.uid, name: await userName(v.uid) });
}

// Đăng ký 2 bước: (1) chưa có code => gửi mã 8 số về email; (2) đúng mã => tạo tài khoản bằng Admin API (email đã xác minh) rồi đăng nhập luôn.
// Cần chạy patch_signup_verify.sql và cấu hình SMTP_USER / SMTP_PASS.
// Chống lạm dụng: ô ẩn (honeypot), tối đa SIGNUP_PER_IP_H lần thử / IP / giờ (mặc định 3), tối đa MAX_USERS người dùng (mặc định 200). Đóng hẳn đăng ký: SIGNUP=0 trên Vercel.
// Nhớ TẮT "Allow new users to sign up" ở Supabase Auth, nếu không ai có anon key vẫn gọi thẳng /auth/v1/signup để né các giới hạn trên.
const memSign = new Map();
async function doSignup(req, res, body) {
  const send = (c, b) => res.status(c).json(b);
  if (env('SIGNUP') === '0') return send(403, { ok: false, err: 'Hiện chưa mở đăng ký tài khoản mới' });
  if (String(body.website || '').trim()) return send(200, { ok: false, err: 'Yêu cầu không hợp lệ' });   // ô ẩn: người thật không điền
  const email = String(body.email || '').trim().toLowerCase(), pw = String(body.password || ''), name = String(body.name || '').trim().replace(/\s+/g, ' ').slice(0, 40);
  if (!email || email.length > 200 || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) return send(200, { ok: false, err: 'Email không hợp lệ' });
  if (pw.length < 8) return send(200, { ok: false, err: 'Mật khẩu cần ít nhất 8 ký tự' });
  if (pw.length > 200) return send(200, { ok: false, err: 'Mật khẩu quá dài (tối đa 200 ký tự)' });
  const ip = clientIp(req), now = Date.now();
  for (const [k, v] of memSign) if (v.exp < now) memSign.delete(k);
  const q = memSign.get(ip) || { n: 0, exp: now + 3600e3 };
  q.n++; memSign.set(ip, q);
  const perIp = num('SIGNUP_PER_IP_H', 3), code = String(body.code || '').replace(/\s+/g, '');
  if (q.n > perIp * 5) return send(429, { ok: false, err: 'Đăng ký quá nhiều lần từ mạng này, hãy thử lại sau' });   // lớp chặn nhanh trong bộ nhớ; nguồn sự thật là hàm stc_signup_gate
  const { sendMail, mailReady } = require('./_mail');   // nạp tại chỗ để tránh require vòng
  if (!mailReady()) return send(200, { ok: false, err: 'Máy chủ chưa cấu hình gửi email' });
  const codeHash = c => crypto.createHmac('sha256', 'stc-signup|' + APP_KEY).update(email + '|' + c).digest('base64url');
  try {
    // Bước 2 chỉ kiểm tra tổng số người dùng: giới hạn theo IP đã tính ở bước gửi mã
    const gate = await rest('POST', 'rpc/stc_signup_gate', { p_ip: ip, p_per_ip: code ? 1000000 : perIp, p_max_users: num('MAX_USERS', 200) });
    if (gate === 'full') return send(200, { ok: false, err: 'Hệ thống đã đủ số người dùng cho phép' });
    if (gate !== 'ok') return send(429, { ok: false, err: 'Đăng ký quá nhiều lần từ mạng này, hãy thử lại sau 1 giờ' });
    if (!code) {
      await logLogin(req, 'Đăng ký', true, false, null);   // ghi mỗi LẦN GỬI MÃ để giới hạn theo IP có tác dụng
      if (await uidByEmail(email)) return send(200, { ok: false, err: 'Email này đã có tài khoản, hãy đăng nhập' });
      const c = String(crypto.randomInt(0, 1e8)).padStart(8, '0');
      if (await rest('POST', 'rpc/stc_signup_issue', { p_email: email, p_hash: codeHash(c) }) !== true) return send(200, { ok: false, needCode: true, err: 'Mã vừa được gửi hoặc đã gửi quá nhiều lần, hãy kiểm tra email hay đợi một lúc' });
      await sendMail(email, 'Mã xác minh Sổ Thu Chi', 'Mã xác minh đăng ký của bạn: ' + c + '\n\nMã có hạn 15 phút.\nNếu bạn không đăng ký, hãy bỏ qua email này.');
      return send(200, { ok: false, needCode: true, msg: 'Đã gửi mã 8 số tới ' + email + '. Kiểm tra cả mục Spam.' });
    }
    if (!/^\d{8}$/.test(code) || await rest('POST', 'rpc/stc_signup_use', { p_email: email, p_hash: codeHash(code) }) !== true) return send(200, { ok: false, needCode: true, err: 'Mã không đúng hoặc đã hết hạn' });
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
    if (/weak|password/i.test(code + ' ' + msg)) return send(200, { ok: false, err: 'Mật khẩu quá yếu, hãy chọn mật khẩu dài và khó đoán hơn' });
    return send(200, { ok: false, err: 'Chưa tạo được tài khoản, hãy thử lại sau' });
  }
  const uid = String(j.id);
  try { await rest('POST', 'profiles?on_conflict=user_id', [{ user_id: uid, display_name: display }], 'resolution=merge-duplicates,return=minimal'); } catch (e) { }   // lỗi thì tên lấy từ email, sổ vẫn dùng được
  await logLogin(req, 'Tạo tài khoản', true, false, uid);
  res.setHeader('Set-Cookie', cookie('-', 0, uid));
  return send(200, { ok: true, trusted: false, uid, name: display });
}

// ===================== 9. SAO LƯU (chỉ khi người dùng yêu cầu — máy chủ KHÔNG lưu bản sao nào) =====================
// Đọc toàn bộ dữ liệu của người dùng rồi trả về cho trình duyệt tự tải xuống thành file .json (cùng định dạng migrate.js nạp lại được).
// Không ghi vào Storage / bảng nào, không có cron. uid là người đang đăng nhập (store.js truyền S.uid); không còn nhánh "mặc định chủ sổ".
async function backup(uid) {
  if (!UID_RE.test(String(uid || ''))) return { ok: false, err: 'Chưa đăng nhập' };
  const j = await sync(uid, { ops: [], rev: '' }, 30000);
  if (!j.ok) return { ok: false, err: j.err || 'Không đọc được dữ liệu' };
  const cj = await kv('cfg.sync', { uid, cfg: { get: true } });   // sổ nợ, định kỳ, thẻ, nhắc nhở...
  if (!cj.ok) return { ok: false, err: 'Không đọc được cài đặt: ' + (cj.err || 'lỗi không rõ') };   // file này là bản sao DUY NHẤT của người dùng nên không được thiếu phần cài đặt mà vẫn báo thành công
  const cfg = {}; Object.keys(cj.cfg || {}).forEach(k => { cfg[k] = cj.cfg[k].v; });
  const data = { app: 'so-thu-chi', v: 1, at: new Date().toISOString(), rev: String(j.rev || ''), tx: j.tx || [], acc: j.acc || [], cat: j.cat || [], lim: j.lim || [], trash: j.trash || [], cfg };
  const day = new Date(Date.now() + 7 * 3600e3).toISOString().slice(0, 10);
  return { ok: true, name: 'stc-' + day + '.json', n: data.tx.length, at: data.at, data };
}

module.exports = {
  // cấu hình / xác thực
  env, configured, kv, sb, rest, enc, ok, session, cookie, clear, revokeAll, revokedAt, clientIp, devName, logLogin, loginList, clearLogins,
  deviceTrusted, devAdd, devList, devDel, devKeep, isAdmin, userName, userInfo, FAIL_MAX, FAIL_WIN,
  // telegram theo từng người dùng
  tgGet, tgSet, tgDel, tgCall, tgSend,
  // dữ liệu / ảnh / kiểm tra / đăng nhập / đăng ký / sao lưu
  sync, imgUpload, imgFetch, imgDeleteNotes, IMG_RE, cleanOps, cleanRow, doLogin, doSignup, verifyPassword, uidByEmail, backup,
  // webauthn
  UErr, b64, unb, sha, parse, site, newChallenge, readClient, pubKey, verifySig
};
