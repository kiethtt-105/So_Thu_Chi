// _lib.js — toàn bộ phần dùng chung của /api, bản Supabase (thay Google Sheet / Apps Script / Kv.gs). Tên bắt đầu bằng "_" nên Vercel KHÔNG coi là API route.
//  1. Cấu hình + gọi Supabase (REST, Storage, Auth)   2. Kho khóa-giá trị (bảng props, cfg): passkey, thiết bị tin cậy, lịch sử đăng nhập
//  3. Cookie đăng nhập + thiết bị tin cậy   4. sync(): gọi hàm Postgres stc_sync   5. Ảnh đính kèm (Storage)   6. Kiểm tra giao dịch
//  7. WebAuthn   8. Đăng nhập (email + mật khẩu của Supabase Auth)   9. Sao lưu (chỉ khi người dùng yêu cầu)
// Không dùng thư viện ngoài: chỉ fetch tới Supabase.
const crypto = require('crypto');

// ===================== 1. CẤU HÌNH + GỌI SUPABASE =====================
const env = k => String(process.env[k] || '').trim().replace(/^(['"])([\s\S]*)\1$/, '$2').trim();   // bỏ dấu nháy / khoảng trắng thừa
const APP_KEY = env('APP_KEY'), OWNER_ID = env('OWNER_ID');
const SB_URL = env('SUPABASE_URL').replace(/\/+$/, ''), SB_SVC = env('SUPABASE_SERVICE_ROLE_KEY'), SB_ANON = env('SUPABASE_ANON_KEY');
// [SỬA 1] OWNER_ID bắt buộc: bảng props dùng chung toàn hệ thống, nếu không ghim chủ sổ thì ai tự đăng ký được trên Supabase Auth sẽ vào được app.
const configured = () => !!(SB_URL && SB_SVC && APP_KEY && OWNER_ID);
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

// ===================== 2. KHO KHÓA-GIÁ TRỊ (props, cfg) — thay Kv.gs =====================
const propGet = async k => { const a = await rest('GET', 'props?select=v,t&k=eq.' + enc(k) + '&limit=1'); return a && a[0] || null; };
const propList = prefix => rest('GET', 'props?select=k,v,t&k=like.' + enc(prefix + '*'));
const propPut = (k, v, t) => rest('POST', 'props?on_conflict=k', [{ k, v: String(v), t: t || 0 }], 'resolution=merge-duplicates,return=minimal');
const propDel = k => rest('DELETE', 'props?k=eq.' + enc(k), undefined, 'return=minimal');
const jparse = s => { try { return JSON.parse(s); } catch (e) { return null; } };

const KV_MAX_OK = 40, KV_MAX_FAIL = 15, DEV_MAX = 10, DEV_IDLE_MS = 30 * 86400000;
const CFG_MAX = 400000;
const CFG_KEYS = ['stcfg', 'stcx', 'tpl', 'goals', 'rvpref', 'lastAcc', 'snz', 'theme', 'sbc', 'fx', 'hidtabs', 'aicon'];   // phải khớp CS_KEYS trong app.js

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

// Cùng giao diện với Kv.gs cũ: kv(op, extra) -> { ok, kv:1, ... }. Chỉ một chủ sổ nên không cần khóa.
async function kvRun(op, d) {
  const R = o => Object.assign({ ok: true, kv: 1 }, o), E = (err, user) => ({ ok: false, kv: 1, user: user ? 1 : 0, err });
  const s = (v, n) => String(v == null ? '' : v).slice(0, n || 200);
  const jget = async k => { const r = await propGet(k); return r ? jparse(r.v) : null; };
  const pkKey = id => 'PK_' + crypto.createHash('sha256').update(id).digest('base64url').slice(0, 32);
  const pkAll = async () => (await propList('PK_')).map(x => jparse(x.v)).filter(o => o && o.id);
  const devAll = async () => (await propList('DEV_')).map(x => jparse(x.v)).filter(o => o && o.id);
  const devOk = id => /^[\w-]{8,32}$/.test(id);
  const chPut = async (c, kind) => { const now = Date.now(); await rest('DELETE', 'props?k=like.' + enc('ch_*') + '&t=lt.' + now, undefined, 'return=minimal'); await propPut('ch_' + s(c, 100), kind, now + 120000); };
  const chUse = async (c, kind) => { const k = 'ch_' + s(c, 100), r = await propGet(k); if (!r) return false; await propDel(k); return r.v === kind && +r.t > Date.now(); };

  switch (op) {
    case 'rev.get': { const r = await propGet('REVOKED'); return R({ t: r ? +r.v || 0 : 0 }); }
    case 'rev.set': await propPut('REVOKED', String(Number(d.t) || Date.now())); return R({});
    case 'auth.state': {   // một lần gọi cho cả mốc thu hồi lẫn danh sách thiết bị tin cậy
      const rows = await rest('GET', 'props?select=k,v&or=' + enc('(k.eq.REVOKED,k.like.DEV_*)')), rv = rows.find(x => x.k === 'REVOKED');
      return R({ t: rv ? +rv.v || 0 : 0, d: rows.filter(x => x.k.startsWith('DEV_')).map(x => jparse(x.v)).filter(o => o && o.id).map(o => ({ id: o.id, l: o.l })) });
    }
    case 'log.list': return R({ list: (await jget('LH_OK')) || [], fails: (await jget('LH_FAIL')) || [] });
    case 'log.clear': await propDel('LH_OK'); await propDel('LH_FAIL'); return R({});
    case 'log.add': {
      const now = Date.now(), rec = { t: Number(d.rec && d.rec.t) || now, ip: s(d.rec && d.rec.ip, 60), d: s(d.rec && d.rec.d, 60), m: s(d.rec && d.rec.m, 30), ok: d.good ? 1 : 0 };
      const ok = (await jget('LH_OK')) || [], fail = (await jget('LH_FAIL')) || [], prev = ok.slice();
      const lim = Number(d.lim) || 0, win = Number(d.win) || 900000;
      const nf = fail.filter(x => x.ip === rec.ip && !x.c && now - x.t < win);   // sai mật khẩu còn hiệu lực (mới nhất trước); x.c = đã được xóa nợ bằng một lần đăng nhập đúng
      if (d.good && lim && nf.length >= lim) return R({ locked: true, wait: Math.max(1, Math.ceil((nf[lim - 1].t + win - now) / 1000)), prev: [], fails: fail.slice(0, KV_MAX_FAIL) });
      if (d.good) {
        ok.unshift(rec); await propPut('LH_OK', JSON.stringify(ok.slice(0, KV_MAX_OK)));
        if (nf.length) { fail.forEach(x => { if (x.ip === rec.ip) x.c = 1; }); await propPut('LH_FAIL', JSON.stringify(fail.slice(0, KV_MAX_FAIL))); }
      } else { fail.unshift(rec); await propPut('LH_FAIL', JSON.stringify(fail.slice(0, KV_MAX_FAIL))); }
      return R({ prev, fails: fail.slice(0, KV_MAX_FAIL), n: nf.length + (d.good ? 0 : 1) });
    }
    case 'pk.count': return R({ n: (await pkAll()).length });
    case 'pk.info': return R({ list: (await pkAll()).map(o => ({ id: o.id, n: o.n, t: o.t, l: o.l })) });
    case 'pk.opts': {
      const ids = (await pkAll()).map(o => o.id), max = Number(d.max) || 10;
      if (d.kind === 'get' && !ids.length) return E('Chưa có passkey nào được đăng ký', true);
      if (d.kind === 'reg' && ids.length >= max) return E('Tối đa ' + max + ' passkey, hãy xóa bớt', true);
      await chPut(d.c, d.kind === 'reg' ? 'reg' : 'get');
      return R({ ids });
    }
    case 'pk.prep': {   // đăng nhập: tiêu thụ challenge + trả về khóa của passkey
      if (!(await chUse(d.c, 'get'))) return E('Phiên xác thực đã hết hạn, hãy thử lại', true);
      return R({ rec: await jget(pkKey(s(d.id, 400))) });
    }
    case 'pk.save': {
      const id = s(d.id, 400), k = pkKey(id);
      if (!(await propGet(k))) return E('Passkey không hợp lệ', true);
      await propPut(k, JSON.stringify(Object.assign({}, d.rec, { id }))); return R({});
    }
    case 'pk.add': {
      if (!(await chUse(d.c, 'reg'))) return E('Phiên xác thực đã hết hạn, hãy thử lại', true);
      const id = s(d.id, 400), max = Number(d.max) || 10, js = JSON.stringify(Object.assign({}, d.rec, { id }));
      if (!id || js.length > 4000) return E('Passkey không hợp lệ', true);
      if ((await pkAll()).length >= max && !(await propGet(pkKey(id)))) return E('Tối đa ' + max + ' passkey, hãy xóa bớt', true);
      await propPut(pkKey(id), js); return R({});
    }
    case 'pk.del': await propDel(pkKey(s(d.id, 400))); return R({});
    case 'dev.list': return R({ list: (await devAll()).sort((a, b) => (b.l || 0) - (a.l || 0)) });
    case 'dev.add': {
      const rec = d.rec || {}, id = s(rec.id, 40);
      if (!devOk(id)) return E('Mã thiết bị không hợp lệ', true);
      const now = Date.now(), all = await devAll();
      for (const o of all) if (now - (o.l || o.t || 0) > DEV_IDLE_MS) await propDel('DEV_' + o.id);   // dọn thiết bị 30 ngày không dùng
      if (all.filter(o => o.id !== id && now - (o.l || o.t || 0) <= DEV_IDLE_MS).length >= DEV_MAX) return E('Tối đa ' + DEV_MAX + ' thiết bị tin cậy, hãy bỏ bớt', true);
      await propPut('DEV_' + id, JSON.stringify({ id, n: s(rec.n, 60), t: Number(rec.t) || now, l: Number(rec.l) || now, ip: s(rec.ip, 60) }));
      return R({});
    }
    case 'dev.touch': {
      const id = s(d.id, 40), o = devOk(id) ? await jget('DEV_' + id) : null;
      if (!o) return R({ gone: true });
      o.l = Date.now(); if (d.ip) o.ip = s(d.ip, 60); if (d.d) o.n = s(d.d, 60);
      await propPut('DEV_' + id, JSON.stringify(o)); return R({});
    }
    case 'dev.del': { const id = s(d.id, 40); if (devOk(id)) await propDel('DEV_' + id); return R({}); }
    case 'dev.keep': { const keep = s(d.id, 40); for (const o of await devAll()) if (o.id !== keep) await propDel('DEV_' + o.id); return R({}); }
    case 'cfg.sync': {
      const uid = d.uid || await ownerId();
      if (!uid) return E('Chưa có tài khoản chủ sổ', false);
      return R(await cfgSync(uid, d.cfg, !(d.cfg && d.cfg.get)));
    }
    case 'dedupe': {   // first=true: chưa ai gửi tin này trong 90 giây qua (chống trùng Telegram giữa nhiều thiết bị)
      const k = 'tg_' + s(d.key, 200), now = Date.now();
      await rest('DELETE', 'props?k=like.' + enc('tg_*') + '&t=lt.' + now, undefined, 'return=minimal');
      const ins = await rest('POST', 'props?on_conflict=k', [{ k, v: '1', t: now + 90000 }], 'resolution=ignore-duplicates,return=representation');
      return R({ first: Array.isArray(ins) && ins.length > 0 });
    }
    default: return E('Thao tác kv không hợp lệ: ' + op, false);
  }
}
async function kv(op, extra) {
  if (!configured()) return { ok: false, err: 'Chưa cấu hình SUPABASE_URL / SUPABASE_SERVICE_ROLE_KEY / APP_KEY / OWNER_ID' };
  try { return await kvRun(String(op).slice(0, 30), extra || {}); }
  catch (e) { return { ok: false, err: e && e.status ? 'Supabase báo lỗi: ' + e.message + ' (đã chạy supabase_schema.sql chưa?)' : netErr(e) }; }
}

// Chủ sổ = OWNER_ID (bắt buộc đặt trên Vercel). Nhánh tìm "người dùng duy nhất" chỉ còn là dự phòng, không bao giờ chạy khi configured() đúng.
let _owner = '';
async function ownerId() {
  if (OWNER_ID) return OWNER_ID;
  if (_owner) return _owner;
  try {
    const r = await sb('/auth/v1/admin/users?page=1&per_page=1'), j = await r.json(), u = j && j.users && j.users[0];
    if (u && u.id) _owner = u.id;
  } catch (e) { }
  return _owner;
}

// Cờ quản trị: đọc từ bảng profiles mỗi lần cần (cột is_admin), KHÔNG đưa vào cookie và không tin gì từ trình duyệt gửi lên.
async function isAdmin(uid) {
  if (!UID_RE.test(String(uid || ''))) return false;
  try { const a = await rest('GET', 'profiles?select=is_admin&user_id=eq.' + uid + '&limit=1'); return !!(a && a[0] && a[0].is_admin === true); }
  catch (e) { return false; }
}

// ===================== 3. COOKIE ĐĂNG NHẬP + THIẾT BỊ TIN CẬY =====================
// Cookie HttpOnly: <iat_ms>.<exp_s>.<tid>.<uid>.<chữ ký HMAC>. tid = '-' (thiết bị KHÔNG tin cậy, mặc định) hoặc mã thiết bị tin cậy (có mục DEV_<tid> trong bảng props).
//  Không tin cậy: hết hạn cố định 12 giờ sau khi đăng nhập, không gia hạn.
//  Tin cậy: hạn trượt, mỗi lần dùng gia hạn thêm 24 giờ (hết hạn nếu 24 giờ không mở), tối đa 30 ngày kể từ lúc đăng nhập. Bỏ thiết bị khỏi danh sách = cookie đó mất hiệu lực (trong ~10 giây).
//  "Đăng xuất tất cả" = ghi mốc thời gian (REVOKED); cookie cấp trước mốc đó bị loại.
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

// Trạng thái xác thực: mốc "đăng xuất tất cả" + danh sách thiết bị tin cậy. Cache 10 giây trong bộ nhớ instance.
// Lỗi: giữ giá trị cũ, thử lại sau ~1 phút; chưa từng đọc được thì d = null (chấp nhận cookie tin cậy đã có chữ ký, không khóa nhầm).
let rc = { v: 0, d: null, t: 0 }, pend = null;
async function state() {
  if (Date.now() - rc.t > 10000) {
    pend = pend || kv('auth.state', null).then(j => {
      rc = j.ok ? { v: +j.t || 0, d: new Set((j.d || []).map(x => x.id)), t: Date.now() } : { v: rc.v, d: rc.d, t: Date.now() + 50000 };
    }).finally(() => { pend = null; });
    await pend;
  }
  return rc;
}
const revokedAt = async () => (await state()).v;
async function revokeAll() {
  const t = Date.now(), j = await kv('rev.set', { t });
  if (!j.ok) return false;
  rc = { v: t, d: rc.d, t: Date.now() }; return true;
}

// Trả về { iat, exp, tid, uid } nếu cookie hợp lệ, ngược lại null. Truyền res để tự gia hạn cookie của thiết bị tin cậy.
async function session(req, res) {
  if (!configured()) return null;   // thiếu cấu hình (kể cả OWNER_ID) thì không ai hợp lệ
  const c = String(req.headers.cookie || '').split(/;\s*/).find(x => x.startsWith(NAME + '='));
  const a = c ? c.slice(NAME.length + 1).split('.') : [];
  if (a.length !== 5) return null;
  const p = a.slice(0, 4).join('.'), tid = a[2], uid = a[3];
  if (!UID_RE.test(uid) || !eq(a[4], sig(p))) return null;
  if (OWNER_ID && uid !== OWNER_ID) return null;
  const iat = +a[0], exp = +a[1], now = Date.now();
  if (!(exp > now / 1000)) return null;
  const st = await state();
  if (!(iat >= st.v)) return null;
  if (tid === '-') return iat + UNT_H * 3600e3 > now ? { iat, exp, tid, uid } : null;
  if (!TID_RE.test(tid) || iat + MAX_D * 86400e3 <= now) return null;
  if (st.d && !st.d.has(tid)) return null;   // thiết bị đã bị bỏ khỏi danh sách tin cậy
  if (res && exp - now / 1000 < IDLE_H * 1800) {   // còn dưới nửa hạn: gia hạn thêm 24 giờ (không vượt trần 30 ngày) và ghi "dùng lần cuối"
    res.setHeader('Set-Cookie', cookie(tid, iat, uid));
    await kv('dev.touch', { id: tid, ip: clientIp(req), d: devName(req) });
  }
  return { iat, exp, tid, uid };
}
const ok = async (req, res) => !!(await session(req, res));

// ---- Thiết bị tin cậy (bảng props: DEV_<id>) ----
const deviceTrusted = async did => { did = String(did || ''); if (!TID_RE.test(did)) return false; const d = (await state()).d; return !!(d && d.has(did)); };
async function devAdd(req) {   // { ok, id } hoặc { ok:false, err }
  const id = crypto.randomBytes(12).toString('base64url'), now = Date.now();
  const j = await kv('dev.add', { rec: { id, n: devName(req), t: now, l: now, ip: clientIp(req) } });
  if (!j.ok) return { ok: false, err: j.err };
  rc = { v: rc.v, d: new Set([...(rc.d || []), id]), t: Date.now() };
  return { ok: true, id };
}
async function devList() { const j = await kv('dev.list'); return j.ok ? (j.list || []) : null; }
async function devDel(id) { const j = await kv('dev.del', { id: String(id || '') }); if (j.ok && rc.d) { const d = new Set(rc.d); d.delete(id); rc = { v: rc.v, d, t: Date.now() }; } return !!j.ok; }
async function devKeep(id) { const j = await kv('dev.keep', { id: String(id || '-') }); if (j.ok) rc = { v: rc.v, d: new Set(TID_RE.test(String(id)) && rc.d && rc.d.has(id) ? [id] : []), t: Date.now() }; return !!j.ok; }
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
async function logLogin(req, method, good, lock, uid) {   // không bao giờ ném lỗi, không làm hỏng đăng nhập nếu Supabase lỗi. Trả { locked, wait } khi IP đang bị khóa, hoặc { n } = số lần sai còn hiệu lực. lock=true: áp giới hạn sai mật khẩu theo bảng props
  const now = Date.now(), ip = clientIp(req), d = devName(req);
  try {
    const j = await kv('log.add', { good: !!good, lim: lock ? FAIL_MAX : 0, win: FAIL_WIN, rec: { t: now, ip, d, m: method, ok: good ? 1 : 0 } });
    if (!j.ok) return {};
    if (j.locked) {
      await tgAlert(uid, '🚨 Nhập ĐÚNG mật khẩu nhưng IP đang bị khóa — Sổ Thu Chi\nIP: ' + ip + '\n' + d + '\n🕒 ' + vnTime(now) + '\nCó thể kẻ lạ đã đoán được mật khẩu: nên đổi APP_PASS.', false);
      return { locked: true, wait: j.wait || 900 };
    }
    let alert = null;
    if (good) {
      // Có lịch sử mà chưa từng thấy đúng cặp (IP + trình duyệt) này => báo. Chưa có lịch sử (mới bật tính năng) thì không báo.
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
async function loginList() {   // null = không đọc được từ Supabase
  const j = await kv('log.list');
  if (!j.ok) return null;
  return (j.list || []).concat(j.fails || []).sort((x, y) => y.t - x.t).slice(0, 60);
}
async function clearLogins() { return !!(await kv('log.clear')).ok; }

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
async function imgUpload(uid, img) {
  if (!img || !img.data) throw new UErr('Thiếu dữ liệu ảnh');
  if (img.data.length > IMG_MAX_B64) throw new UErr('Ảnh quá lớn');
  const mime = /^image\/(jpeg|png|webp)$/.test(img.mime) ? img.mime : 'image/jpeg', ext = mime === 'image/png' ? 'png' : mime === 'image/webp' ? 'webp' : 'jpg';
  const base = String(img.name || 'anh').replace(/\.[^.]*$/, '').replace(/[^\w-]+/g, '_').slice(0, 40) || 'anh';
  const file = Date.now().toString(36) + '-' + crypto.randomBytes(4).toString('hex') + '-' + base + '.' + ext, buf = Buffer.from(img.data, 'base64');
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

// ===================== 8. ĐĂNG NHẬP (email + mật khẩu của Supabase Auth) =====================
// Supabase Auth kiểm tra mật khẩu; máy chủ này cấp cookie riêng (HMAC) để giữ nguyên thiết bị tin cậy / thu hồi / passkey.
// Giới hạn thử sai tính ở bảng props (log.add): 5 lần sai trong 15 phút từ một IP thì khóa, kể cả khi sau đó nhập đúng.
// Bộ đếm trong bộ nhớ chỉ là lớp chặn nhanh, không phải nguồn sự thật nên không sao nếu Vercel khởi động lại.
// Thành công => cookie HttpOnly. Mặc định thiết bị KHÔNG tin cậy (hạn 12 giờ); gửi kèm did của thiết bị đã được tin cậy thì cấp cookie tin cậy.
// Trả về { uid } nếu đúng, null nếu sai email / mật khẩu, ném lỗi nếu không hỏi được Supabase.
async function verifyPassword(email, pw) {
  const r = await sb('/auth/v1/token?grant_type=password', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ email, password: pw }) }, 12000, SB_ANON || SB_SVC);
  let j = null; try { j = await r.json(); } catch (e) { }
  if (r.ok && j && j.user && j.user.id) return OWNER_ID && j.user.id !== OWNER_ID ? null : { uid: j.user.id };
  if (r.status === 400 || r.status === 401 || r.status === 422) return null;   // sai email / mật khẩu, hoặc tài khoản chưa xác nhận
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
  const did = String(body.did || '').slice(0, 40), trusted = await deviceTrusted(did);
  res.setHeader('Set-Cookie', cookie(trusted ? did : '-', 0, v.uid));
  return res.status(200).json({ ok: true, trusted });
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
  env, configured, kv, ok, session, cookie, clear, revokeAll, revokedAt, clientIp, devName, logLogin, loginList, clearLogins,
  deviceTrusted, devAdd, devList, devDel, devKeep, ownerId, isAdmin, FAIL_MAX, FAIL_WIN,
  // telegram theo từng người dùng
  tgGet, tgSet, tgDel, tgCall, tgSend,
  // dữ liệu / ảnh / kiểm tra / đăng nhập / sao lưu
  sync, imgUpload, imgFetch, imgDeleteNotes, IMG_RE, cleanOps, cleanRow, doLogin, verifyPassword, backup,
  // webauthn
  UErr, b64, unb, sha, parse, site, newChallenge, readClient, pubKey, verifySig
};
