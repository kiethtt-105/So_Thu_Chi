const crypto = require('crypto');
const auth = require('./_lib');
const { sendMail, mailReady } = require('./_mail');
const { env, rest, sb, clientIp } = auth;

const SENT = 'Nếu email có tài khoản, mã đặt lại đã được gửi. Kiểm tra cả mục Spam.';
const codeHash = (uid, code) => crypto.createHmac('sha256', 'stc-reset|' + env('APP_KEY')).update(uid + '|' + code).digest('base64url');

const mem = new Map();
function tooMany(key, max) {
  const now = Date.now();
  for (const [k, v] of mem) if (v.exp < now) mem.delete(k);
  const q = mem.get(key) || { n: 0, exp: now + 900e3 };
  q.n++; mem.set(key, q);
  return q.n > max;
}
const readEmail = body => { const e = String(body.email || '').trim().toLowerCase(); return e.length <= 200 && /^[^\s<>@,;]+@[^\s<>@,;]+\.[^\s<>@,;]+$/.test(e) ? e : ''; };

async function activeUid(email) {
  const uid = await auth.uidByEmail(email);
  if (!uid) return null;
  const st = await rest('POST', 'rpc/stc_auth_state', { p_uid: uid });
  return st && st.u === false ? null : uid;
}

async function forgot(req, res, body) {
  const send = (c, b) => res.status(c).json(b);
  if (!mailReady()) return send(200, { ok: false, err: 'Máy chủ chưa cấu hình gửi email' });
  const email = readEmail(body);
  if (!email) return send(200, { ok: false, err: 'Email không hợp lệ' });
  if (tooMany('f|' + clientIp(req), 5)) return send(429, { ok: false, err: 'Thử quá nhiều lần, hãy đợi vài phút' });
  const wait = new Promise(r => setTimeout(r, 1500));
  try {
    const uid = await activeUid(email);
    if (uid) {
      const code = String(crypto.randomInt(0, 1e8)).padStart(8, '0');
      if (await rest('POST', 'rpc/stc_reset_issue', { p_uid: uid, p_hash: codeHash(uid, code) }) === true)
        await sendMail(email, 'Mã đặt lại mật khẩu Sổ Thu Chi', 'Mã đặt lại mật khẩu của bạn: ' + code + '\n\nMã có hạn 15 phút và chỉ dùng được một lần.\nNếu bạn không yêu cầu, hãy bỏ qua email này.').catch(async e => { await rest('POST', 'rpc/stc_reset_cancel', { p_uid: uid }).catch(() => { }); throw e; });
    }
  } catch (e) {
    console.error('forgot:', e && e.message);
    return send(200, { ok: false, err: 'Chưa gửi được email, hãy thử lại sau' });
  }
  await wait;
  return send(200, { ok: true, msg: SENT });
}

async function reset(req, res, body) {
  const send = (c, b) => res.status(c).json(b);
  const email = readEmail(body), code = String(body.code || '').replace(/\s+/g, ''), pw = String(body.password || '');
  const BAD = 'Mã không đúng hoặc đã hết hạn';
  if (!email || !/^\d{8}$/.test(code)) return send(200, { ok: false, err: BAD });
  if (pw.length < 8 || Buffer.byteLength(pw, 'utf8') > 72) return send(200, { ok: false, err: 'Mật khẩu cần từ 8 đến 72 ký tự' });
  if (tooMany('r|' + clientIp(req), 10)) return send(429, { ok: false, err: 'Thử quá nhiều lần, hãy đợi vài phút' });
  try {
    const uid = await activeUid(email);
    if (!uid || await rest('POST', 'rpc/stc_reset_check', { p_uid: uid, p_hash: codeHash(uid, code) }) !== true) return send(200, { ok: false, err: BAD });
    const r = await sb('/auth/v1/admin/users/' + uid, { method: 'PUT', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ password: pw }) }, 12000);
    if (!r.ok) {
      let e = null;
      try { e = await r.json(); } catch (x) { }
      const weak = /weak/i.test(String((e && (e.error_code || e.msg || e.message)) || ''));
      return send(200, { ok: false, err: weak ? 'Mật khẩu quá yếu, hãy chọn mật khẩu dài và khó đoán hơn' : 'Chưa đổi được mật khẩu, hãy thử lại' });
    }
    for (let i = 0; i < 2; i++) { try { await rest('POST', 'rpc/stc_reset_done', { p_uid: uid }); break; } catch (e) { if (i) console.error('reset_done:', e && e.message); } }   // vô hiệu mã, thử lại 1 lần
    const done = await Promise.all([
      auth.revokeAll(uid),
      auth.devKeep(uid, '-'),
      rest('DELETE', 'passkeys?user_id=eq.' + uid, undefined, 'return=minimal').then(() => true, () => false)
    ]);
    await auth.logLogin(req, 'Đặt lại mật khẩu', true, false, uid);
    await auth.tgSend(uid, '🔐 Mật khẩu Sổ Thu Chi vừa được đặt lại qua email\nIP: ' + clientIp(req) + '\n' + auth.devName(req), false, 5000).catch(() => { });
    return send(200, { ok: true, msg: done.every(Boolean) ? 'Đã đổi mật khẩu. Hãy đăng nhập lại.' : 'Đã đổi mật khẩu nhưng chưa thu hồi hết phiên / passkey. Đăng nhập rồi kiểm tra mục Bảo mật.' });
  } catch (e) {
    console.error('reset:', e && e.message);
    return send(200, { ok: false, err: 'Chưa đặt lại được, hãy thử lại sau' });
  }
}
module.exports = { forgot, reset };
