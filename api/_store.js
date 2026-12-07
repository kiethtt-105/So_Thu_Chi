const auth = require('./_lib'), { cleanOps, doLogin } = auth;
const parse = s => { try { return JSON.parse(s); } catch (e) { return null; } };

module.exports = async (req, res) => {
  res.setHeader('Cache-Control', 'no-store');
  if (!auth.configured()) return res.status(200).json({ ok: false, hubErr: true, err: 'Chưa cấu hình SUPABASE_URL / SUPABASE_SERVICE_ROLE_KEY / APP_KEY trên Vercel' });
  try {
    if (req.method !== 'POST') return res.status(405).json({ ok: false, err: 'Method not allowed' });
    const sfs = req.headers['sec-fetch-site'];
    if (sfs && sfs !== 'same-origin' && sfs !== 'none') return res.status(403).json({ ok: false, err: 'Forbidden' });
    const body = typeof req.body === 'string' ? parse(req.body || '{}') || {} : (req.body || {});

    if (body.logout) { res.setHeader('Set-Cookie', auth.clear()); return res.status(200).json({ ok: true }); }
    if (body.login !== undefined) return await doLogin(req, res, body);
    if (body.signup) return await auth.doSignup(req, res, body);
    if (body.forgot) return await require('./_reset').forgot(req, res, body);
    if (body.reset) return await require('./_reset').reset(req, res, body);
    const S = await auth.session(req, res);
    if (!S) return res.status(401).json({ ok: false, auth: true, err: 'Chưa đăng nhập hoặc phiên đã hết hạn' });

    if (body.me) return res.status(200).json({ ok: true, uid: S.uid, name: await auth.userName(S.uid) });

    if (body.chpw) {
      try {
        const cur = String(body.cur || ''), nw = String(body.nw || '');
        if (nw.length < 8 || Buffer.byteLength(nw, 'utf8') > 72) return res.status(200).json({ ok: false, err: 'Mật khẩu mới cần từ 8 đến 72 ký tự' });
        if (nw === cur) return res.status(200).json({ ok: false, err: 'Mật khẩu mới phải khác mật khẩu hiện tại' });
        await auth.confirmPw(req, S, cur);
        const r = await auth.sb('/auth/v1/admin/users/' + S.uid, { method: 'PUT', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ password: nw }) }, 12000);
        if (!r.ok) {
          let e = null;
          try { e = await r.json(); } catch (x) { }
          const weak = /weak/i.test(String((e && (e.error_code || e.msg || e.message)) || ''));
          return res.status(200).json({ ok: false, err: weak ? 'Mật khẩu quá yếu, hãy chọn mật khẩu dài và khó đoán hơn' : 'Chưa đổi được mật khẩu, hãy thử lại' });
        }
        const done = await Promise.all([auth.revokeAll(S.uid), auth.devKeep(S.uid, S.tid)]);
        res.setHeader('Set-Cookie', auth.cookie(S.tid, 0, S.uid));
        await auth.tgSend(S.uid, '🔐 Mật khẩu Sổ Thu Chi vừa được đổi\n' + auth.devName(req) + '\nIP: ' + auth.clientIp(req) + '\nKhông phải bạn? Dùng "Quên mật khẩu" để lấy lại tài khoản.', false, 5000).catch(() => { });
        return res.status(200).json({ ok: true, msg: done.every(Boolean) ? 'Đã đổi mật khẩu. Các máy khác phải đăng nhập lại.' : 'Đã đổi mật khẩu nhưng chưa thu hồi hết đăng nhập trên máy khác.' });
      } catch (e) {
        if (e instanceof auth.UErr) return res.status(200).json({ ok: false, err: e.message });
        throw e;
      }
    }

    if (body.logoutAll) {
      if (!(await auth.revokeAll(S.uid))) return res.status(200).json({ ok: false, err: 'Không ghi được mốc thu hồi lên Supabase (đã chạy patch_multiuser.sql chưa?). Cách khác: đổi APP_KEY trên Vercel rồi Redeploy (đăng xuất mọi người).' });
      await auth.devKeep(S.uid, S.tid);
      res.setHeader('Set-Cookie', auth.cookie(S.tid, 0, S.uid));
      return res.status(200).json({ ok: true });
    }
    if (body.backupNow) return res.status(200).json(await auth.backup(S.uid).catch(e => ({ ok: false, err: String(e && e.message || e) })));
    if (body.img) {
      try { return res.status(200).json(await auth.imgUpload(S.uid, body.img)); }
      catch (e) { return res.status(200).json({ ok: false, err: e instanceof auth.UErr ? e.message : 'Không lưu được ảnh, hãy thử lại' }); }
    }
    if (body.cfg) {
      const c = body.cfg && typeof body.cfg === 'object' ? body.cfg : {};
      const j = await auth.kv('cfg.sync', { uid: S.uid, cfg: c.set ? { set: c.set } : { get: true } });
      return res.status(200).json(j.ok ? j : { ok: false, err: j.err || 'Không đồng bộ được cài đặt với Supabase' });
    }

    if (Array.isArray(body.ops) && body.ops.length) {
      const v = cleanOps(body.ops);
      if (v.err) return res.status(200).json({ ok: false, reject: true, err: 'Dữ liệu bị từ chối: ' + v.err });
      body.ops = v.ops;
    }
    const sid = typeof body.sid === 'string' ? body.sid.slice(0, 64) : '';
    return res.status(200).json(await auth.sync(S.uid, { ops: Array.isArray(body.ops) ? body.ops : [], rev: body.rev || '', fast: !!body.fast, sid }, 50000));
  } catch (e) {
    return res.status(200).json({ ok: false, hubErr: true, err: 'Máy chủ: ' + (e && e.message || e) });
  }
};
module.exports._cleanOps = cleanOps;
