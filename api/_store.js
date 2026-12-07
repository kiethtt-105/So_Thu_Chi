// /api/store (xử lý trong api/store.js, file này chỉ là phần thân) — cổng chính giữa thiết bị và Supabase (Postgres), nhiều người dùng: mọi dữ liệu được lọc theo uid lấy từ cookie, không bao giờ từ body.
// File này chỉ định tuyến; toàn bộ logic dùng chung nằm ở _lib.js (không phải route); ghi dữ liệu nằm ở hàm Postgres stc_sync (supabase_schema.sql).
// Cùng định dạng request/response với Apps Script cũ nên app.js dùng như trước.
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
    if (body.signup) return await auth.doSignup(req, res, body);   // đăng ký tài khoản mới (có giới hạn theo IP và tổng số người)
    if (body.forgot) return await require('./_reset').forgot(req, res, body);   // gửi mã đặt lại mật khẩu
    if (body.reset) return await require('./_reset').reset(req, res, body);
    const S = await auth.session(req, res);
    if (!S) return res.status(401).json({ ok: false, auth: true, err: 'Chưa đăng nhập hoặc phiên đã hết hạn' });

    if (body.me) return res.status(200).json({ ok: true, uid: S.uid, name: await auth.userName(S.uid) });   // máy khách dùng để biết đang là ai (đổi người dùng thì xóa bản lưu cũ trên máy)

    if (body.logoutAll) {   // ghi mốc thu hồi của RIÊNG người này; cấp lại cookie cho máy này (iat mới >= mốc) nên máy này vẫn đăng nhập
      if (!(await auth.revokeAll(S.uid))) return res.status(200).json({ ok: false, err: 'Không ghi được mốc thu hồi lên Supabase (đã chạy patch_multiuser.sql chưa?). Cách khác: đổi APP_KEY trên Vercel rồi Redeploy (đăng xuất mọi người).' });
      await auth.devKeep(S.uid, S.tid);
      res.setHeader('Set-Cookie', auth.cookie(S.tid, 0, S.uid));
      return res.status(200).json({ ok: true });
    }
    // Sao lưu theo yêu cầu: trả { ok, name, n, at, data } để app tự tải xuống thành file. Máy chủ không lưu bản sao nào (không cron, không Storage).
    if (body.backupNow) return res.status(200).json(await auth.backup(S.uid).catch(e => ({ ok: false, err: String(e && e.message || e) })));
    if (body.img) {
      try { return res.status(200).json(await auth.imgUpload(S.uid, body.img)); }
      catch (e) { return res.status(200).json({ ok: false, err: e instanceof auth.UErr ? e.message : 'Không lưu được ảnh, hãy thử lại' }); }
    }
    if (body.cfg) {   // cài đặt đồng bộ giữa các máy: lưu ở bảng cfg của Supabase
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
