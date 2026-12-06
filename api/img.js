// /api/img?f=<uid>/<tên file> — phục vụ ảnh đính kèm từ Supabase Storage (bucket riêng tư). Cần cookie đăng nhập; chỉ đọc được ảnh của chính mình.
const auth = require('./_lib');
module.exports = async (req, res) => {
  if (req.method !== 'GET') return res.status(405).end();
  const S = await auth.session(req, res);
  if (!S) { res.setHeader('Cache-Control', 'no-store'); return res.status(401).end(); }
  try {
    const r = await auth.imgFetch(S.uid, String((req.query && req.query.f) || ''));
    if (!r) { res.setHeader('Cache-Control', 'no-store'); return res.status(404).end(); }
    const buf = Buffer.from(await r.arrayBuffer());
    res.setHeader('Content-Type', r.headers.get('content-type') || 'image/jpeg');
    res.setHeader('Cache-Control', 'private, max-age=31536000, immutable');   // tên file không bao giờ đổi nội dung
    res.setHeader('X-Content-Type-Options', 'nosniff');
    return res.status(200).send(buf);
  } catch (e) { res.setHeader('Cache-Control', 'no-store'); return res.status(502).end(); }
};
