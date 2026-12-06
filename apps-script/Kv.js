// ===== 13_Kv (file Kv.gs) — kho dữ liệu cho phần đăng nhập (thay Redis của Vercel) =====
// Vercel gọi vào doPost với { key, kv: { op, ... } }. Dữ liệu nằm trong Script Properties (bền) và Cache (ngắn hạn, 120 giây).
//  REVOKED  : mốc "thu hồi đăng nhập trên máy khác" (ms)
//  LH_OK / LH_FAIL : lịch sử đăng nhập thành công (40 mục) / sai mật khẩu (15 mục)
//  PK_<hash>: mỗi passkey một mục {id,k,a,c,n,t,l}
//  DEV_<id> : mỗi thiết bị tin cậy một mục {id,n,t,l,ip}  (cookie của thiết bị tin cậy mang <id>; xóa mục = thu hồi thiết bị đó)
//  Tab _CauHinh (ẩn, TAB.cfg): cài đặt đồng bộ giữa các máy (sổ nợ, định kỳ, thẻ, nhắc nhở...). Mỗi khóa tách thành các khúc ≤ 40.000 ký tự
//  cache ch_<challenge>: challenge WebAuthn dùng một lần
const KV_MAX_OK = 40, KV_MAX_FAIL = 15, DEV_MAX = 10, DEV_IDLE_MS = 30 * 86400000;
const CFG_CHUNK = 40000, CFG_MAX = 400000;
const CFG_KEYS = ['stcfg', 'stcx', 'tpl', 'goals', 'rvpref', 'lastAcc', 'snz', 'theme', 'sbc', 'fx', 'hidtabs', 'aicon'];   // phải khớp CS_KEYS trong app.js

function cfgSheet_() {   // tab hệ thống ẩn TAB.cfg (khai báo ở 00_Config, tạo trong ensureSystemTabs, cùng kiểu với _CongThuc)
  let sh = opt(TAB.cfg);
  if (!sh) {
    const old = opt('CauHinh');   // tên cũ (bản trước): đổi tên, giữ dữ liệu
    if (old) { sh = old; sh.setName(TAB.cfg); }
    else {
      sh = ss().insertSheet(TAB.cfg);
      sh.getRange(1, 1, 1, 5).setValues([['key', 't', 'i', 'n', 'value']]).setFontWeight('bold');
      sh.setFrozenRows(1);
    }
    sh.getRange(1, 5, sh.getMaxRows(), 1).setNumberFormat('@');   // ép văn bản: '1', '0', '{...}' không bị Sheets đổi kiểu
    try { sh.hideSheet(); } catch (e) { }
    try { sh.protect().setWarningOnly(true).setDescription('Tab hệ thống của Sổ Thu Chi: không sửa tay'); } catch (e) { }
  }
  return sh;
}
function cfgRead_() {   // { khóa: {t, v} }
  const sh = cfgSheet_(), n = sh.getLastRow(), M = {}, out = {};
  if (n < 2) return out;
  sh.getRange(2, 1, n - 1, 5).getValues().forEach(r => {
    const k = String(r[0] || ''); if (!k) return;
    const o = M[k] || (M[k] = { t: 0, n: +r[3] || 1, p: [] });
    o.t = Math.max(o.t, +r[1] || 0); o.p[+r[2] || 0] = String(r[4] == null ? '' : r[4]);
  });
  Object.keys(M).forEach(k => {
    const o = M[k]; let full = o.p.length === o.n;
    for (let i = 0; full && i < o.n; i++) if (o.p[i] === undefined) full = false;
    if (full && CFG_KEYS.indexOf(k) >= 0) out[k] = { t: o.t, v: o.p.join('') };
  });
  return out;
}
function cfgWrite_(cur) {
  const sh = cfgSheet_(), rows = [];
  Object.keys(cur).forEach(k => {
    const v = String(cur[k].v), n = Math.max(1, Math.ceil(v.length / CFG_CHUNK));
    for (let i = 0; i < n; i++) rows.push([k, cur[k].t, i, n, v.slice(i * CFG_CHUNK, (i + 1) * CFG_CHUNK)]);
  });
  const last = sh.getLastRow();
  if (last > 1) sh.getRange(2, 1, last - 1, 5).clearContent();
  if (sh.getMaxRows() < rows.length + 1) sh.insertRowsAfter(sh.getMaxRows(), rows.length + 1 - sh.getMaxRows());
  if (rows.length) { sh.getRange(2, 5, rows.length, 1).setNumberFormat('@'); sh.getRange(2, 1, rows.length, 5).setValues(rows); }
}
// c = { get:true } hoặc { set:{ khóa:{ v, base } } }. Ghi khi: khóa chưa có, hoặc base khớp bản máy chủ, hoặc cùng nội dung; ngược lại báo xung đột để máy khách gộp 3 chiều.
function cfgSync_(c, write) {
  const cur = cfgRead_(), saved = [], conflict = [], bad = [], set = (c && c.set) || {};
  let changed = false;
  if (write) Object.keys(set).forEach(k => {
    if (CFG_KEYS.indexOf(k) < 0) { bad.push(k); return; }
    const x = set[k] || {}, v = x.v == null ? null : String(x.v), base = +x.base || 0, r = cur[k];
    if (v !== null && v.length > CFG_MAX) { bad.push(k); return; }
    if (!r) { if (v !== null) { cur[k] = { t: Date.now(), v }; changed = true; } saved.push(k); return; }
    if (r.t === base || (v !== null && r.v === v) || (v === null && !r)) {
      if (v === null) { delete cur[k]; changed = true; }
      else if (r.v !== v) { cur[k] = { t: Math.max(Date.now(), r.t + 1), v }; changed = true; }
      saved.push(k);
    } else conflict.push(k);
  });
  if (changed) cfgWrite_(cur);
  let crev = 0; Object.keys(cur).forEach(k => { crev = Math.max(crev, cur[k].t); });
  return { cfg: cur, saved, conflict, bad, crev };
}

function kv_(d) {
  const P = PropertiesService.getScriptProperties(), C = CacheService.getScriptCache();
  const R = o => Object.assign({ ok: true, kv: 1 }, o), E = (err, user) => ({ ok: false, kv: 1, user: user ? 1 : 0, err });
  const s = (v, n) => String(v == null ? '' : v).slice(0, n || 200);
  const jget = k => { try { return JSON.parse(P.getProperty(k) || 'null'); } catch (e) { return null; } };
  const pkKey = id => 'PK_' + Utilities.base64EncodeWebSafe(Utilities.computeDigest(Utilities.DigestAlgorithm.SHA_256, id)).slice(0, 32);
  const pkAll = () => { const all = P.getProperties(), L = []; Object.keys(all).forEach(k => { if (k.indexOf('PK_') === 0) { try { const o = JSON.parse(all[k]); if (o && o.id) L.push(o); } catch (e) { } } }); return L; };
  const chPut = (c, kind) => C.put('ch_' + s(c, 100), kind, 120);
  const chUse = (c, kind) => { const k = 'ch_' + s(c, 100), v = C.get(k); if (!v) return false; C.remove(k); return v === kind; };
  const op = s(d && d.op, 30);

  if (op === 'rev.get') return R({ t: +(P.getProperty('REVOKED') || 0) });
  if (op === 'log.list') return R({ list: jget('LH_OK') || [], fails: jget('LH_FAIL') || [] });
  if (op === 'pk.count') return R({ n: pkAll().length });
  const devAll = () => { const all = P.getProperties(), L = []; Object.keys(all).forEach(k => { if (k.indexOf('DEV_') === 0) { try { const o = JSON.parse(all[k]); if (o && o.id) L.push(o); } catch (e) { } } }); return L; };
  const devOk = id => /^[\w-]{8,32}$/.test(id);
  if (op === 'auth.state') return R({ t: +(P.getProperty('REVOKED') || 0), d: devAll().map(o => ({ id: o.id, l: o.l })) });   // một lần gọi cho cả mốc thu hồi lẫn danh sách thiết bị tin cậy
  if (op === 'dev.list') return R({ list: devAll().sort((a, b) => (b.l || 0) - (a.l || 0)) });
  if (op === 'cfg.sync' && d.cfg && d.cfg.get) return R(cfgSync_(d.cfg, false));
  if (op === 'pk.info') return R({ list: pkAll().map(o => ({ id: o.id, n: o.n, t: o.t, l: o.l })) });

  const lock = LockService.getScriptLock();
  if (!lock.tryLock(10000)) return E('Hệ thống đang bận, hãy thử lại', true);
  try {
    switch (op) {
      case 'rev.set': P.setProperty('REVOKED', String(Number(d.t) || Date.now())); return R({});
      case 'log.add': {
        const now = Date.now(), rec = { t: Number(d.rec && d.rec.t) || now, ip: s(d.rec && d.rec.ip, 60), d: s(d.rec && d.rec.d, 60), m: s(d.rec && d.rec.m, 30), ok: d.good ? 1 : 0 };
        const ok = jget('LH_OK') || [], fail = jget('LH_FAIL') || [], prev = ok.slice();
        const lim = Number(d.lim) || 0, win = Number(d.win) || 900000;
        const nf = fail.filter(x => x.ip === rec.ip && !x.c && now - x.t < win);   // sai mật khẩu còn hiệu lực (mới nhất trước); x.c = đã được xóa nợ bằng một lần đăng nhập đúng
        if (d.good && lim && nf.length >= lim) return R({ locked: true, wait: Math.max(1, Math.ceil((nf[lim - 1].t + win - now) / 1000)), prev: [], fails: fail.slice(0, KV_MAX_FAIL) });
        if (d.good) {
          ok.unshift(rec); P.setProperty('LH_OK', JSON.stringify(ok.slice(0, KV_MAX_OK)));
          if (nf.length) { fail.forEach(x => { if (x.ip === rec.ip) x.c = 1; }); P.setProperty('LH_FAIL', JSON.stringify(fail.slice(0, KV_MAX_FAIL))); }
        } else { fail.unshift(rec); P.setProperty('LH_FAIL', JSON.stringify(fail.slice(0, KV_MAX_FAIL))); }
        return R({ prev, fails: fail.slice(0, KV_MAX_FAIL), n: nf.length + (d.good ? 0 : 1) });
      }
      case 'log.clear': P.deleteProperty('LH_OK'); P.deleteProperty('LH_FAIL'); return R({});
      case 'pk.opts': {
        const ids = pkAll().map(o => o.id), max = Number(d.max) || 10;
        if (d.kind === 'get' && !ids.length) return E('Chưa có passkey nào được đăng ký', true);
        if (d.kind === 'reg' && ids.length >= max) return E('Tối đa ' + max + ' passkey, hãy xóa bớt', true);
        chPut(d.c, d.kind === 'reg' ? 'reg' : 'get');
        return R({ ids });
      }
      case 'pk.prep': {   // đăng nhập: tiêu thụ challenge + trả về khóa của passkey
        if (!chUse(d.c, 'get')) return E('Phiên xác thực đã hết hạn, hãy thử lại', true);
        return R({ rec: jget(pkKey(s(d.id, 400))) });
      }
      case 'pk.save': {
        const id = s(d.id, 400), k = pkKey(id);
        if (!P.getProperty(k)) return E('Passkey không hợp lệ', true);
        P.setProperty(k, JSON.stringify(Object.assign({}, d.rec, { id }))); return R({});
      }
      case 'pk.add': {
        if (!chUse(d.c, 'reg')) return E('Phiên xác thực đã hết hạn, hãy thử lại', true);
        const id = s(d.id, 400), max = Number(d.max) || 10, js = JSON.stringify(Object.assign({}, d.rec, { id }));
        if (!id || js.length > 4000) return E('Passkey không hợp lệ', true);
        if (pkAll().length >= max && !P.getProperty(pkKey(id))) return E('Tối đa ' + max + ' passkey, hãy xóa bớt', true);
        P.setProperty(pkKey(id), js); return R({});
      }
      case 'cfg.sync': return R(cfgSync_(d.cfg, true));
      case 'dev.add': {
        const rec = d.rec || {}, id = s(rec.id, 40);
        if (!devOk(id)) return E('Mã thiết bị không hợp lệ', true);
        const now = Date.now();
        devAll().forEach(o => { if (now - (o.l || o.t || 0) > DEV_IDLE_MS) P.deleteProperty('DEV_' + o.id); });   // dọn thiết bị 30 ngày không dùng
        if (devAll().filter(o => o.id !== id).length >= DEV_MAX) return E('Tối đa ' + DEV_MAX + ' thiết bị tin cậy, hãy bỏ bớt', true);
        P.setProperty('DEV_' + id, JSON.stringify({ id, n: s(rec.n, 60), t: Number(rec.t) || now, l: Number(rec.l) || now, ip: s(rec.ip, 60) }));
        return R({});
      }
      case 'dev.touch': {
        const id = s(d.id, 40), o = devOk(id) ? jget('DEV_' + id) : null;
        if (!o) return R({ gone: true });
        o.l = Date.now(); if (d.ip) o.ip = s(d.ip, 60); if (d.d) o.n = s(d.d, 60);
        P.setProperty('DEV_' + id, JSON.stringify(o)); return R({});
      }
      case 'dev.del': { const id = s(d.id, 40); if (devOk(id)) P.deleteProperty('DEV_' + id); return R({}); }
      case 'dev.keep': { const keep = s(d.id, 40); devAll().forEach(o => { if (o.id !== keep) P.deleteProperty('DEV_' + o.id); }); return R({}); }
      case 'pk.del': P.deleteProperty(pkKey(s(d.id, 400))); return R({});
      default: return E('Thao tác kv không hợp lệ: ' + op, false);
    }
  } finally { lock.releaseLock(); }
}