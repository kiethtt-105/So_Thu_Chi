// scripts/migrate.js — chuyển dữ liệu từ bản sao lưu JSON của Sổ Thu Chi (Google Sheet) sang Supabase.
// ĐẶT Ở THƯ MỤC scripts/ (KHÔNG để trong api/: Vercel sẽ coi là một API route và deploy lỗi).
// Chạy trên máy bạn (Node 18+), KHÔNG chạy trên Vercel. Khóa service_role chỉ nằm trong biến môi trường của terminal, không gửi vào chat.
//   Kiểm tra trước (không cần mạng, không ghi gì):  node scripts/migrate.js backup.json --dry
//   Chuyển thật:  SUPABASE_URL=... SUPABASE_SERVICE_ROLE_KEY=... node scripts/migrate.js backup.json
//   Chạy lại khi sổ trên Supabase đã có dữ liệu:    thêm --force (XÓA dữ liệu sổ hiện có trên Supabase rồi nạp lại)
// Chủ sổ: lấy người dùng duy nhất trong Supabase Auth, hoặc đặt OWNER_ID=<uuid>.
const fs = require('fs');
const args = process.argv.slice(2), file = args.find(a => !a.startsWith('--')), DRY = args.includes('--dry'), FORCE = args.includes('--force');
if (!file) { console.error('Cách dùng: node scripts/migrate.js <file-sao-luu.json> [--dry] [--force]'); process.exit(1); }
const env = k => String(process.env[k] || '').trim().replace(/^(['"])([\s\S]*)\1$/, '$2').trim();
const URL_ = env('SUPABASE_URL').replace(/\/+$/, ''), KEY = env('SUPABASE_SERVICE_ROLE_KEY');

const TYPES = ['Chi', 'Thu', 'Chuyển khoản', 'Điều chỉnh'], ACC_TYPES = ['Tiền mặt', 'Ngân hàng', 'Thẻ tín dụng', 'Ví điện tử', 'Tiết kiệm', 'Giữ Hộ'];
// Giới hạn mà các hàm Postgres (stc_acc_save / stc_cat_save / stc_lim_set) áp khi THÊM MỚI qua app. migrate.js ghi thẳng nên không bị chặn,
// nhưng nếu nạp vượt mức thì sau đó app sẽ không cho thêm mới cho tới khi bạn xóa bớt.
const LIMITS = { acc: 20, cat: 100, lim: 200 };
const str = v => v == null ? '' : String(v).trim(), int = v => { const n = Number(v); return Number.isFinite(n) && Math.abs(n - Math.round(n)) < 1e-6 ? Math.round(n) : null; };
const newId = () => 'm' + Math.random().toString(36).slice(2, 11);

// ---------- đọc + làm sạch ----------
let raw; try { raw = JSON.parse(fs.readFileSync(file, 'utf8')); } catch (e) { console.error('Không đọc được file JSON:', e.message); process.exit(1); }
if (!raw || raw.app !== 'so-thu-chi') { console.error('Đây không phải bản sao lưu của Sổ Thu Chi (thiếu "app":"so-thu-chi").'); process.exit(1); }
const skipped = [], skip = (what, why, o) => skipped.push(what + ': ' + why + ' ' + JSON.stringify(o).slice(0, 120));

const acc = [], seenAcc = new Set();
(raw.acc || []).forEach(a => { const name = str(a.name), type = str(a.type);
  if (!name) return skip('Tài khoản', 'thiếu tên', a); if (seenAcc.has(name)) return skip('Tài khoản', 'trùng tên', a);
  if (type && !ACC_TYPES.includes(type)) return skip('Tài khoản', 'loại lạ', a);
  seenAcc.add(name); acc.push({ name, type, open_bal: int(a.open) || 0, skip: !!a.skip }); });

const cat = [], seenCat = new Set();
(raw.cat || []).forEach(c => { const t = str(c.t), p = str(c.p), n = str(c.c);
  if ((t !== 'Chi' && t !== 'Thu') || !p || !n) return skip('Hạng mục', 'không hợp lệ', c);
  if (seenCat.has(t + '|' + n)) return skip('Hạng mục', 'trùng tên hạng mục con', c);
  seenCat.add(t + '|' + n); cat.push({ t, p, c: n }); });

const lim = [], seenLim = new Set();
(raw.lim || []).forEach(l => { const per = str(l.per), c = str(l.cat), v = int(l.v);
  if (!['Ngày', 'Tháng'].includes(per) || !v || v <= 0) return skip('Hạn mức', 'không hợp lệ', l);
  if (seenLim.has(per + '|' + c)) return skip('Hạn mức', 'trùng', l);
  seenLim.add(per + '|' + c); lim.push({ per, cat: c, v }); });

const tx = [], seenTx = new Set(); let fixedIds = 0;
(raw.tx || []).forEach(t => {
  const type = str(t.type), date = str(t.date).slice(0, 10), amount = int(t.amount);
  if (!TYPES.includes(type)) return skip('Giao dịch', 'loại lạ', t);
  if (!/^\d{4}-\d{2}-\d{2}$/.test(date) || isNaN(Date.parse(date))) return skip('Giao dịch', 'ngày không hợp lệ', t);
  if (amount === null) return skip('Giao dịch', 'số tiền không phải số nguyên', t);
  let id = str(t.id); if (!id || id[0] === '@' || seenTx.has(id)) { id = newId(); fixedIds++; }
  seenTx.add(id);
  tx.push({ id, date, type, amount, acc: str(t.acc), acc_to: str(t.accTo), cat: str(t.cat), sub: str(t.sub), note: String(t.note == null ? '' : t.note), at: str(t.at) }); });

const trash = [];
(raw.trash || []).forEach(r => { if (!str(r.at) || !['gd', 'tk', 'dm'].includes(r.k)) return skip('Thùng rác', 'không hợp lệ', r);
  trash.push({ at: str(r.at), k: r.k, id: str(r.id), date: str(r.date), type: str(r.type), amount: int(r.amount) || 0, acc: str(r.acc), acc_to: str(r.accTo), cat: str(r.cat), sub: str(r.sub), note: String(r.note == null ? '' : r.note) }); });

const CFG_KEYS = ['stcfg', 'stcx', 'tpl', 'goals', 'rvpref', 'lastAcc', 'snz', 'theme', 'sbc', 'fx', 'hidtabs', 'aicon'];
const cfg = Object.keys(raw.cfg || {}).filter(k => CFG_KEYS.includes(k) && raw.cfg[k] != null).map(k => ({ k, v: String(raw.cfg[k]) }));

const driveImgs = tx.filter(t => /drive\.google\.com\/file\/d\//.test(t.note)).length;
const warn = [];
tx.forEach(t => { if (t.acc && !seenAcc.has(t.acc)) warn.push('giao dịch ' + t.id + ' dùng tài khoản không có trong danh sách: "' + t.acc + '"'); });
if (acc.length > LIMITS.acc) warn.push('có ' + acc.length + ' tài khoản, vượt giới hạn ' + LIMITS.acc + ' của app: vẫn nạp được, nhưng sau đó app sẽ không cho thêm tài khoản mới cho tới khi bạn xóa bớt');
if (cat.length > LIMITS.cat) warn.push('có ' + cat.length + ' hạng mục, vượt giới hạn ' + LIMITS.cat + ' của app: vẫn nạp được, nhưng sau đó app sẽ không cho thêm hạng mục mới cho tới khi bạn xóa bớt');
if (lim.length > LIMITS.lim) warn.push('có ' + lim.length + ' hạn mức, vượt giới hạn ' + LIMITS.lim + ' của app: vẫn nạp được, nhưng sau đó app sẽ không cho thêm hạn mức mới cho tới khi bạn xóa bớt');
console.log('Từ file: ' + (raw.tx || []).length + ' giao dịch, ' + (raw.acc || []).length + ' tài khoản, ' + (raw.cat || []).length + ' hạng mục, ' + (raw.lim || []).length + ' hạn mức, ' + (raw.trash || []).length + ' mục thùng rác, ' + Object.keys(raw.cfg || {}).length + ' cài đặt.');
console.log('Sẽ nạp : ' + tx.length + ' giao dịch, ' + acc.length + ' tài khoản, ' + cat.length + ' hạng mục, ' + lim.length + ' hạn mức, ' + trash.length + ' thùng rác, ' + cfg.length + ' cài đặt.');
if (fixedIds) console.log('Đã cấp mã mới cho ' + fixedIds + ' giao dịch thiếu / trùng mã.');
if (driveImgs) console.log(driveImgs + ' giao dịch có ảnh ở Google Drive: giữ nguyên link, app vẫn hiện được khi bạn đăng nhập Google trên trình duyệt.');
if (skipped.length) { console.log('\nBỎ QUA ' + skipped.length + ' dòng không hợp lệ:'); skipped.slice(0, 30).forEach(s => console.log(' - ' + s)); if (skipped.length > 30) console.log(' … và ' + (skipped.length - 30) + ' dòng nữa'); }
if (warn.length) { console.log('\nCảnh báo (' + warn.length + ', vẫn nạp):'); warn.slice(0, 10).forEach(s => console.log(' - ' + s)); if (warn.length > 10) console.log(' … và ' + (warn.length - 10) + ' cảnh báo nữa'); }
if (DRY) { console.log('\n--dry: chưa ghi gì lên Supabase.'); process.exit(0); }

// ---------- ghi lên Supabase ----------
if (!URL_ || !KEY) { console.error('\nThiếu SUPABASE_URL hoặc SUPABASE_SERVICE_ROLE_KEY trong biến môi trường.'); process.exit(1); }
const H = Object.assign({ 'Content-Type': 'application/json' }, { apikey: KEY }, /^eyJ/.test(KEY) ? { Authorization: 'Bearer ' + KEY } : {});
async function api(method, path, body, prefer) {
  const r = await fetch(URL_ + path, { method, headers: Object.assign({}, H, prefer ? { Prefer: prefer } : {}), body: body === undefined ? undefined : JSON.stringify(body) });
  const t = await r.text(); let j = null; try { j = t ? JSON.parse(t) : null; } catch (e) { }
  if (!r.ok) throw new Error(method + ' ' + path.split('?')[0] + ' → ' + r.status + ' ' + ((j && (j.message || j.msg || j.error_description)) || t.slice(0, 200)));
  return j;
}
const insert = async (table, rows) => { for (let i = 0; i < rows.length; i += 500) await api('POST', '/rest/v1/' + table, rows.slice(i, i + 500), 'return=minimal'); };
(async () => {
  let uid = env('OWNER_ID');
  if (!uid) { const j = await api('GET', '/auth/v1/admin/users?page=1&per_page=2'), us = (j && j.users) || [];
    if (us.length !== 1) throw new Error(us.length ? 'Có nhiều hơn 1 người dùng trong Supabase Auth: hãy đặt OWNER_ID=<uuid của bạn>' : 'Chưa có người dùng nào trong Supabase Auth (Authentication → Users → Add user)');
    uid = us[0].id; console.log('\nChủ sổ: ' + us[0].email + ' (' + uid + ')'); }
  const has = await api('GET', '/rest/v1/transactions?select=id&user_id=eq.' + uid + '&limit=1');
  const hasAcc = await api('GET', '/rest/v1/accounts?select=name&user_id=eq.' + uid + '&limit=1');
  if ((has.length || hasAcc.length) && !FORCE) throw new Error('Sổ trên Supabase đã có dữ liệu. Thêm --force nếu muốn XÓA hết rồi nạp lại.');
  if (FORCE) { for (const t of ['transactions', 'trash', 'limits', 'categories', 'accounts', 'cfg']) await api('DELETE', '/rest/v1/' + t + '?user_id=eq.' + uid, undefined, 'return=minimal'); console.log('Đã xóa dữ liệu cũ trên Supabase.'); }
  const U = rows => rows.map(r => Object.assign({ user_id: uid }, r));
  const now = Date.now();
  await insert('accounts', U(acc)); await insert('categories', U(cat)); await insert('limits', U(lim));
  await insert('transactions', U(tx.slice().reverse()));    // đảo ngược để thứ tự trong cùng ngày + cùng giờ giữ như Sheet
  await insert('trash', U(trash.slice().reverse()));        // thùng rác: mới nhất ở đầu file nên nạp ngược
  await insert('cfg', U(cfg.map(c => ({ k: c.k, v: c.v, t: now }))));
  await api('POST', '/rest/v1/profiles?on_conflict=user_id', [{ user_id: uid, rev: 1 }], 'resolution=merge-duplicates,return=minimal');
  // kiểm tra lại
  const cnt = async t => { const r = await fetch(URL_ + '/rest/v1/' + t + '?select=user_id&user_id=eq.' + uid, { headers: Object.assign({}, H, { Prefer: 'count=exact', Range: '0-0' }) }); return +(r.headers.get('content-range') || '').split('/')[1]; };
  const got = { transactions: await cnt('transactions'), accounts: await cnt('accounts'), categories: await cnt('categories'), limits: await cnt('limits'), trash: await cnt('trash') };
  console.log('\nTrên Supabase giờ có:', JSON.stringify(got));
  const ok = got.transactions === tx.length && got.accounts === acc.length && got.categories === cat.length && got.limits === lim.length && got.trash === trash.length;
  console.log(ok ? 'KHỚP với file sao lưu. Xong.' : 'LỆCH so với số dự kiến — đừng chuyển sang dùng, gửi mình nguyên đoạn log này.');
  process.exit(ok ? 0 : 2);
})().catch(e => { console.error('\nLỖI:', e.message); process.exit(1); });
