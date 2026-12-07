const auth = require('./_lib');

module.exports = async (req, res) => {
  res.setHeader('Cache-Control', 'no-store');
  const send = (c, b) => res.status(c).json(b);
  if (req.method !== 'POST') return send(405, { ok: false, err: 'Method not allowed' });
  const sfs = req.headers['sec-fetch-site'];
  if (sfs && sfs !== 'same-origin' && sfs !== 'none') return send(403, { ok: false, err: 'Forbidden' });
  const S = await auth.session(req, res);
  if (!S) return send(401, { ok: false, auth: true, err: 'Chưa đăng nhập hoặc phiên đã hết hạn' });
  let b = {};
  try { b = typeof req.body === 'string' ? JSON.parse(req.body || '{}') : (req.body || {}); } catch (e) { return send(400, { ok: false, err: 'Dữ liệu không hợp lệ' }); }
  const NO_KV = 'Không đọc/ghi được Supabase. Hãy chạy patch_multiuser.sql và kiểm tra biến môi trường trên Vercel';
  try {
    switch (String(b.act || '')) {
      case 'history': {
        const list = await auth.loginList(S.uid);
        if (list === null) return send(200, { ok: false, err: NO_KV });
        const me = { ip: auth.clientIp(req), d: auth.devName(req) };
        return send(200, { ok: true, me, rev: await auth.revokedAt(S.uid), list });
      }
      case 'clearHistory':
        return send(200, (await auth.clearLogins(S.uid)) ? { ok: true } : { ok: false, err: NO_KV });
      case 'revokeOthers': {
        if (b.pk) {
          await auth.confirmPw(req, S, b.pw);
          try { await auth.rest('DELETE', 'passkeys?user_id=eq.' + S.uid, undefined, 'return=minimal'); }
          catch (e) { return send(200, { ok: false, err: NO_KV }); }
        }
        if (!(await auth.revokeAll(S.uid))) return send(200, { ok: false, err: NO_KV });
        await auth.devKeep(S.uid, S.tid);
        res.setHeader('Set-Cookie', auth.cookie(S.tid, 0, S.uid));
        return send(200, { ok: true });
      }
      case 'devices': {
        const list = await auth.devList(S.uid);
        if (list === null) return send(200, { ok: false, err: NO_KV });
        return send(200, { ok: true, me: S.tid, list });
      }
      case 'trust': {
        if (S.tid !== '-') return send(200, { ok: true, id: S.tid });
        const j = await auth.devAdd(req, S.uid);
        if (!j.ok) return send(200, { ok: false, err: j.err || NO_KV });
        res.setHeader('Set-Cookie', auth.cookie(j.id, S.iat, S.uid));
        return send(200, { ok: true, id: j.id });
      }
      case 'untrust': {
        const id = String(b.id || S.tid);
        if (id === '-') return send(200, { ok: true });
        if (!(await auth.devDel(S.uid, id))) return send(200, { ok: false, err: NO_KV });
        if (id === S.tid) res.setHeader('Set-Cookie', auth.cookie('-', 0, S.uid));
        return send(200, { ok: true });
      }
      default: return send(400, { ok: false, err: 'Yêu cầu không hợp lệ' });
    }
  } catch (e) {
    if (e instanceof auth.UErr) return send(200, { ok: false, err: e.message });
    return send(500, { ok: false, err: 'Lỗi máy chủ, hãy thử lại' });
  }
};
