// /api/telegram — mỗi người dùng tự cấu hình bot Telegram RIÊNG (token + chat id), lưu ở bảng tg_settings (token mã hóa, trình duyệt không đọc lại được).
//  act = 'status' : { ok, configured, bot, chat }            (chat đã che bớt)
//  act = 'save'   : { token, chat? } kiểm tra token (getMe); bỏ trống chat thì tự dò (người dùng phải bấm Start với bot trước); gửi tin thử; thành công mới lưu.
//                   Bỏ trống token = giữ token cũ, chỉ đổi chat.
//  act = 'test'   : gửi tin thử bằng cấu hình đã lưu
//  act = 'clear'  : xóa cấu hình
//  act = 'send' (hoặc không có act): gửi thông báo { text, dk, nodup, silent } như cũ. Chưa cấu hình thì trả { ok:true, none:true } (không báo lỗi, không gửi gì).
const auth = require('./_lib');
const crypto = require('crypto');

const TOKEN_RE = /^\d{6,15}:[\w-]{30,60}$/, CHAT_RE = /^(-?\d{1,20}|@\w{5,64})$/;
const mask = c => /^-?\d+$/.test(c) ? '•••' + c.slice(-3) : c;

// Nhiều thiết bị cùng mở sẽ cùng gửi một thông báo: chỉ cho tin ĐẦU TIÊN đi trong 90 giây (tính riêng từng người dùng).
// Bỏ qua các dòng số dư (💰) và giờ tạo (🕒) vì mỗi máy tính ra hơi khác nhau.
// Không hỏi được Supabase: chống trùng trong bộ nhớ của instance. Tốt nhất có thể, không bền giữa các lần khởi động.
const memTg = new Map();
function memFirst(key) {
  const now = Date.now();
  for (const [k, t] of memTg) if (now - t > 90000) memTg.delete(k);
  if (memTg.has(key)) return false;
  memTg.set(key, now);
  return true;
}
// Hỏi Supabase (bảng props, kv 'dedupe') xem tin này đã được gửi trong 90 giây qua chưa. Trả về true/false, hoặc null nếu không hỏi được.
async function dbFirst(key) {
  const j = await auth.kv('dedupe', { key });
  return j && j.ok && typeof j.first === 'boolean' ? j.first : null;
}
async function firstOf(uid, text, dk) {
  const norm = text.split('\n').filter(l => !/^(💰|🕒)/u.test(l.trim())).join('\n');
  // Có dk (khóa theo nội dung giao dịch): dedupe theo dk + tiêu đề, nên hai khoản khác nhau cùng chữ vẫn được gửi. Không có: theo nội dung như cũ.
  const base = dk ? 'k|' + dk + '|' + text.split('\n')[0] : norm;
  const key = 'stc:tgd:' + uid + ':' + crypto.createHash('sha1').update(base).digest('hex');   // có uid: hai người dùng gửi tin giống hệt nhau không nuốt lẫn nhau
  const g = await dbFirst(key);   // Supabase: dùng chung cho mọi instance Vercel
  return g !== null ? g : memFirst(key);
}

module.exports = async (req, res) => {
  res.setHeader('Cache-Control', 'no-store');
  const send = (c, b) => res.status(c).json(b);
  if (req.method !== 'POST') return send(405, { ok: false, err: 'Method not allowed' });
  const sfs = req.headers['sec-fetch-site'];
  if (sfs && sfs !== 'same-origin' && sfs !== 'none') return send(403, { ok: false, err: 'Forbidden' });   // chặn gọi từ trang web khác
  const S = await auth.session(req, res);   // cookie đăng nhập: uid lấy từ đây, không bao giờ lấy từ body
  if (!S) return send(401, { ok: false, err: 'Chưa đăng nhập hoặc phiên đã hết hạn' });
  let body = {};
  try { body = typeof req.body === 'string' ? JSON.parse(req.body || '{}') : (req.body || {}); } catch (e) { return send(400, { ok: false, err: 'Dữ liệu không hợp lệ' }); }
  const act = String(body.act || 'send');
  try {
    switch (act) {
      case 'status': {
        const s = await auth.tgGet(S.uid);
        return send(200, { ok: true, configured: !!s, bot: s ? s.bot : '', chat: s ? mask(s.chat) : '' });
      }
      case 'save': {
        const old = await auth.tgGet(S.uid);
        let token = String(body.token || '').trim(), chat = String(body.chat || '').trim();
        if (!token && old) token = old.token;
        if (!TOKEN_RE.test(token)) return send(400, { ok: false, err: 'Token bot không hợp lệ (dạng 123456789:AA…). Tạo bot và lấy token từ @BotFather trong Telegram' });
        if (chat && !CHAT_RE.test(chat)) return send(400, { ok: false, err: 'Chat ID không hợp lệ (là một dãy số, nhóm thì bắt đầu bằng dấu -)' });
        const me = await auth.tgCall(token, 'getMe');
        if (!me.ok) return send(400, { ok: false, err: 'Token không đúng: ' + (me.description || 'Telegram từ chối') });
        const bot = me.result && me.result.username ? '@' + me.result.username : '';
        if (!chat && old && old.token === token) chat = old.chat;
        if (!chat) {   // tự dò chat id từ tin nhắn riêng gần nhất gửi cho bot
          const up = await auth.tgCall(token, 'getUpdates', { limit: 20, timeout: 0, allowed_updates: ['message'] });
          if (!up.ok) return send(400, { ok: false, err: /webhook/i.test(up.description || '') ? 'Bot đang gắn webhook nên không tự dò được Chat ID, hãy nhập Chat ID thủ công' : (up.description || 'Không đọc được tin nhắn của bot') });
          const m = (up.result || []).map(u => u.message).filter(x => x && x.chat && x.chat.type === 'private').pop();
          if (!m) return send(400, { ok: false, err: 'Chưa thấy tin nhắn nào gửi cho bot. Hãy mở ' + (bot || 'bot') + ' trong Telegram, bấm Start (hoặc gửi /start) rồi lưu lại' });
          chat = String(m.chat.id);
        }
        const t = await auth.tgCall(token, 'sendMessage', { chat_id: chat, text: '✅ Sổ Thu Chi đã kết nối với bot này. Từ giờ thông báo sẽ gửi vào đây.' });
        if (!t.ok) return send(400, { ok: false, err: 'Gửi tin thử thất bại: ' + (t.description || 'Telegram từ chối') });   // chưa lưu gì
        await auth.tgSet(S.uid, token, chat, bot);
        return send(200, { ok: true, configured: true, bot, chat: mask(chat) });
      }
      case 'test': {
        const r = await auth.tgSend(S.uid, '🔔 Tin thử từ Sổ Thu Chi', false);
        if (r.none) return send(200, { ok: false, none: true, err: 'Chưa cấu hình Telegram' });
        return send(r.ok ? 200 : 502, r);
      }
      case 'clear': {
        await auth.tgDel(S.uid);
        return send(200, { ok: true, configured: false });
      }
      case 'send': {
        const text = String(body.text || '').slice(0, 4000);
        if (!text) return send(400, { ok: false, err: 'Thiếu nội dung' });
        const s = await auth.tgGet(S.uid);
        if (!s) return send(200, { ok: true, none: true });   // người dùng chưa cấu hình bot: bỏ qua, không phải lỗi
        if (!body.nodup && !(await firstOf(S.uid, text, String(body.dk || '').slice(0, 600)))) return send(200, { ok: true, dup: true });
        const j = await auth.tgCall(s.token, 'sendMessage', { chat_id: s.chat, text, disable_notification: !!body.silent });
        return send(j.ok ? 200 : 502, { ok: !!j.ok, err: j.ok ? '' : (j.description || 'Telegram từ chối') });
      }
      default: return send(400, { ok: false, err: 'Yêu cầu không hợp lệ' });
    }
  } catch (e) {
    return send(500, { ok: false, err: 'Không đọc/ghi được cấu hình Telegram. Đã chạy patch_multiuser.sql chưa?' });
  }
};
