// /api/store — cổng DUY NHẤT của backend (1 serverless function thay cho 6: store, account, sessions, telegram, img, scan).
// Các đường dẫn cũ /api/account, /api/sessions, /api/telegram, /api/img, /api/scan vẫn dùng như trước: vercel.json viết lại chúng thành /api/store?r=<tên>.
// Cookie đăng nhập có Path=/api nên vẫn hợp lệ ở mọi đường dẫn đó. Các file _*.js trong api/ KHÔNG phải route (Vercel bỏ qua tên bắt đầu bằng "_").
const HANDLERS = {
  account: require('./_account'),
  sessions: require('./_sessions'),
  telegram: require('./_telegram'),
  img: require('./_img'),
  scan: require('./_scan'),
  admin: require('./_admin')
};
const main = require('./_store');

module.exports = async (req, res) => {
  const r = req.query && req.query.r;
  if (r === undefined) return main(req, res);
  const h = typeof r === 'string' && Object.prototype.hasOwnProperty.call(HANDLERS, r) ? HANDLERS[r] : null;
  if (!h) { res.setHeader('Cache-Control', 'no-store'); return res.status(404).json({ ok: false, err: 'Không có đường dẫn này' }); }
  return h(req, res);
};
module.exports._cleanOps = main._cleanOps;
