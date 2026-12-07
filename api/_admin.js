// API quản trị — /api/store?r=admin (POST). CHỈ tài khoản profiles.is_admin = true.
// act: stats | users | lock | unlock | revoke | pkclear | logins
// Cố ý KHÔNG có thao tác xóa user / đọc dữ liệu thu chi của user khác.
const auth = require('./_lib');
const { rest, sb, enc, UErr } = auth;
const UID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

async function users() {
  const r = await sb('/auth/v1/admin/users?page=1&per_page=200', { method: 'GET' }, 12000), j = await r.json();
  if (!r.ok) throw new UErr('Không đọc được danh sách người dùng');
  const [prof, pks] = await Promise.all([
    rest('GET', 'profiles?select=user_id,display_name,is_admin,created_at'),
    rest('GET', 'passkeys?select=user_id')
  ]);
  const P = new Map(prof.map(p => [p.user_id, p])), K = new Map();
  for (const k of pks) K.set(k.user_id, (K.get(k.user_id) || 0) + 1);
  return (j.users || []).map(u => ({
    id: u.id, email: u.email || '', name: (P.get(u.id) || {}).display_name || '', admin: !!(P.get(u.id) || {}).is_admin,
    created: u.created_at, last: u.last_sign_in_at, locked: !!(u.banned_until && Date.parse(u.banned_until) > Date.now()), passkeys: K.get(u.id) || 0
  }));
}

module.exports = async (req, res) => {
  res.setHeader('Cache-Control', 'no-store');
  const send = (c, b) => res.status(c).json(b);
  if (req.method !== 'POST') return send(405, { ok: false, err: 'Method not allowed' });
  const sfs = req.headers['sec-fetch-site'];
  if (sfs && sfs !== 'same-origin' && sfs !== 'none') return send(403, { ok: false, err: 'Forbidden' });
  const S = await auth.session(req, res);
  if (!S) return send(401, { ok: false, auth: true, err: 'Chưa đăng nhập hoặc phiên đã hết hạn' });
  if (!(await auth.isAdmin(S.uid))) return send(403, { ok: false, err: 'Không có quyền' });   // luôn kiểm tra ở server
  let b = {};
  try { b = typeof req.body === 'string' ? JSON.parse(req.body || '{}') : (req.body || {}); } catch (e) { return send(400, { ok: false, err: 'Dữ liệu không hợp lệ' }); }
  const act = String(b.act || ''), uid = String(b.uid || '');
  try {
    switch (act) {
      case 'users': return send(200, { ok: true, users: await users() });
      case 'stats': {
        const u = await users(), day = Date.now() - 864e5;
        return send(200, { ok: true, total: u.length, locked: u.filter(x => x.locked).length, active24h: u.filter(x => Date.parse(x.last) > day).length, new7d: u.filter(x => Date.parse(x.created) > Date.now() - 7 * 864e5).length, admins: u.filter(x => x.admin).length });
      }
      case 'logins': {
        const q = 'login_events?select=user_id,ok,method,ip,device,created_at&order=created_at.desc&limit=100' + (UID_RE.test(uid) ? '&user_id=eq.' + uid : '');
        return send(200, { ok: true, events: await rest('GET', q) });
      }
      case 'lock': case 'unlock': case 'revoke': case 'pkclear': {
        if (!UID_RE.test(uid)) throw new UErr('Mã người dùng không hợp lệ');
        if (uid === S.uid && act !== 'revoke') throw new UErr('Không thể tự khóa / xóa passkey của chính mình ở đây');
        if (act === 'lock' || act === 'unlock') {
          const r = await sb('/auth/v1/admin/users/' + uid, { method: 'PUT', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ ban_duration: act === 'lock' ? '876000h' : 'none' }) }, 12000);
          if (!r.ok) throw new UErr('Supabase từ chối thao tác');
          if (act === 'lock') await auth.revokeAll(uid);
        } else if (act === 'revoke') { if (!(await auth.revokeAll(uid))) throw new UErr('Không thu hồi được phiên'); }
        else await rest('DELETE', 'passkeys?user_id=eq.' + uid, undefined, 'return=minimal');
        await rest('POST', 'login_events', [{ user_id: S.uid, ok: true, method: 'Admin: ' + act + ' ' + uid.slice(0, 8), ip: auth.clientIp(req), device: auth.devName(req) }], 'return=minimal').catch(() => { });
        return send(200, { ok: true });
      }
      default: return send(400, { ok: false, err: 'Yêu cầu không hợp lệ' });
    }
  } catch (e) {
    if (e instanceof UErr) return send(400, { ok: false, err: e.message });
    console.error('admin:', e && e.message);
    return send(500, { ok: false, err: 'Lỗi máy chủ, hãy thử lại' });
  }
};
