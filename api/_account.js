// /api/account — passkey (WebAuthn), mỗi người dùng một bộ passkey riêng (bảng passkeys + webauthn_challenges).
// Đăng nhập bằng passkey thành công => cấp đúng cookie như đăng nhập mật khẩu (auth.cookie()) cho chủ của passkey đó. Thêm / xem / xóa passkey cần đang đăng nhập và chỉ đụng tới passkey của chính mình.
// Đăng nhập bằng passkey dùng chế độ "discoverable": trình duyệt tự chọn passkey trên máy, máy chủ tìm chủ của passkey theo mã passkey (cred_id), không cần nhập email và không lộ email nào có passkey.
// Challenge dùng một lần, hạn 2 phút, xóa nguyên tử khi dùng. Phần mã hóa WebAuthn nằm trong _lib.js.
const crypto = require('crypto');
const auth = require('./_lib');
const { UErr, b64, unb, sha, parse, site, newChallenge, readClient, pubKey, verifySig, rest, enc } = auth;
const MAX = 10, ALGS = [-7, -8, -257];   // ES256, EdDSA, RS256
const ipOf = auth.clientIp;

const wrap = async fn => { try { return await fn(); } catch (e) { if (e instanceof UErr) throw e; throw new UErr(e && e.status ? 'Cơ sở dữ liệu: ' + e.message + ' (đã chạy patch_multiuser.sql chưa?)' : 'Không làm việc được với Supabase'); } };
const chPut = (c, kind, uid) => wrap(async () => {
  if (Math.random() < 0.05) rest('DELETE', 'webauthn_challenges?expires_at=lt.' + enc(new Date().toISOString()), undefined, 'return=minimal').catch(() => { });   // dọn thỉnh thoảng; cleanup_security() cũng dọn hằng ngày
  await rest('POST', 'webauthn_challenges', [{ challenge: c, kind, user_id: uid || null }], 'return=minimal');
});
// Dùng challenge: xóa và trả về dòng đã xóa trong MỘT câu lệnh nên hai yêu cầu cùng lúc không thể cùng dùng một challenge. null nếu không có / hết hạn / sai loại.
const chUse = (c, kind) => wrap(async () => {
  const a = await rest('DELETE', 'webauthn_challenges?challenge=eq.' + enc(String(c).slice(0, 100)) + '&kind=eq.' + kind + '&expires_at=gt.' + enc(new Date().toISOString()), undefined, 'return=representation');
  return a && a[0] || null;
});
const pkIds = uid => wrap(async () => (await rest('GET', 'passkeys?select=cred_id&user_id=eq.' + uid)).map(x => x.cred_id));

const rlMap = new Map();   // đếm yêu cầu authopts theo IP (trong bộ nhớ instance, chỉ làm chậm kẻ đoán mò)
let CNT = { n: 0, t: 0 };  // cache 20 giây: màn đăng nhập hỏi "has" mỗi lần mở

module.exports = async (req, res) => {
  res.setHeader('Cache-Control', 'no-store');
  const send = (c, b) => res.status(c).json(b);
  if (req.method !== 'POST') return send(405, { ok: false, err: 'Method not allowed' });
  const sfs = req.headers['sec-fetch-site'];
  if (sfs && sfs !== 'same-origin' && sfs !== 'none') return send(403, { ok: false, err: 'Forbidden' });
  let b = {};
  try { b = typeof req.body === 'string' ? JSON.parse(req.body || '{}') : (req.body || {}); } catch (e) { return send(400, { ok: false, err: 'Dữ liệu không hợp lệ' }); }
  const act = String(b.act || '');
  const PUBLIC = ['has', 'authopts', 'authverify'], PRIVATE = ['info', 'regopts', 'regverify', 'pkdel'];
  if (!PUBLIC.includes(act) && !PRIVATE.includes(act)) return send(400, { ok: false, err: 'Yêu cầu không hợp lệ' });
  let S = null;
  if (PRIVATE.includes(act)) { S = await auth.session(req, res); if (!S) return send(401, { ok: false, auth: true, err: 'Chưa đăng nhập hoặc phiên đã hết hạn' }); }
  try {
    const cred = b.cred || {}, r = cred.response || {};
    switch (act) {
      case 'has': {   // có passkey nào trong hệ thống không (không tiết lộ của ai). Giao diện chủ yếu dựa vào cờ lưu trên máy.
        if (Date.now() - CNT.t > 20000) CNT = { n: (await wrap(() => rest('GET', 'passkeys?select=cred_id&limit=1'))).length, t: Date.now() };
        return send(200, { ok: true, has: CNT.n > 0 });
      }
      case 'authopts': {
        const ip = ipOf(req), now = Date.now();
        for (const [k, v] of rlMap) if (v.exp < now) rlMap.delete(k);
        const q = rlMap.get(ip) || { n: 0, exp: now + 300000 };
        q.n++; rlMap.set(ip, q);
        if (q.n > 30) return send(429, { ok: false, err: 'Thử quá nhiều lần, hãy đợi vài phút' });
        const c = newChallenge();
        await chPut(c, 'get', null);
        return send(200, { ok: true, challenge: c, rpId: site(req).id, allow: [] });   // allow rỗng = trình duyệt tự tìm passkey của site này
      }
      case 'authverify': {
        const cid = String(cred.id || '');
        if (!cid || cid.length > 400) throw new UErr('Passkey không hợp lệ');
        const { hash, S: SI, ch } = readClient(req, r.clientDataJSON, 'webauthn.get');
        if (!(await chUse(ch, 'get'))) throw new UErr('Phiên xác thực đã hết hạn, hãy thử lại');
        const row = (await wrap(() => rest('GET', 'passkeys?select=user_id,public_key,alg,counter&cred_id=eq.' + enc(cid) + '&limit=1')))[0];
        if (!row) throw new UErr('Passkey không hợp lệ');
        const rec = { k: row.public_key, a: row.alg, c: Number(row.counter) || 0 }, uid = row.user_id;
        const ad = unb(r.authenticatorData);
        if (ad.length < 37 || !crypto.timingSafeEqual(ad.subarray(0, 32), sha(SI.id))) throw new UErr('Sai tên miền');
        if (!(ad[32] & 1) || !(ad[32] & 4)) throw new UErr('Cần xác minh bằng vân tay / khuôn mặt / mã PIN');
        const cnt = ad.readUInt32BE(33);
        if (!verifySig(rec, Buffer.concat([ad, hash]), unb(r.signature)) || ((cnt || rec.c) && cnt <= rec.c)) throw new UErr('Passkey không hợp lệ');
        const st = await wrap(() => rest('POST', 'rpc/stc_auth_state', { p_uid: uid }));
        if (st && st.u === false) throw new UErr('Tài khoản không khả dụng');
        await Promise.all([
          wrap(() => rest('PATCH', 'passkeys?cred_id=eq.' + enc(cid), { counter: cnt, last_used: new Date().toISOString() }, 'return=minimal')),
          auth.logLogin(req, 'Passkey', true, false, uid)   // ghi lịch sử lỗi thì vẫn cho đăng nhập
        ]);
        const did = String(b.did || '').slice(0, 40), trusted = await auth.deviceTrusted(uid, did);
        res.setHeader('Set-Cookie', auth.cookie(trusted ? did : '-', 0, uid));   // giống đăng nhập mật khẩu: mặc định không tin cậy
        return send(200, { ok: true, trusted, uid, name: await auth.userName(uid) });
      }
      case 'info': {
        const a = await wrap(() => rest('GET', 'passkeys?select=cred_id,name,created_at,last_used&user_id=eq.' + S.uid));
        const list = a.map(x => ({ id: x.cred_id, n: x.name || '', t: Date.parse(x.created_at) || 0, l: Date.parse(x.last_used) || 0 }));
        return send(200, { ok: true, passkeys: list.sort((p, q) => q.t - p.t) });
      }
      case 'regopts': {
        const ids = await pkIds(S.uid);
        if (ids.length >= MAX) throw new UErr('Tối đa ' + MAX + ' passkey, hãy xóa bớt');
        const c = newChallenge(), info = await auth.userInfo(S.uid), label = (info && info.email) || ('so-thu-chi-' + S.uid.slice(0, 8));
        await chPut(c, 'reg', S.uid);
        return send(200, {
          ok: true, challenge: c, rp: { name: 'Sổ Thu Chi', id: site(req).id },
          user: { id: b64(S.uid), name: label, displayName: (await auth.userName(S.uid)) || label },   // mã người dùng WebAuthn = uid: mỗi người một passkey riêng, không ghi đè nhau trên cùng thiết bị
          params: ALGS.map(alg => ({ type: 'public-key', alg })),
          sel: { residentKey: 'required', requireResidentKey: true, userVerification: 'required' }, exclude: ids
        });
      }
      case 'regverify': {
        const { ch } = readClient(req, r.clientDataJSON, 'webauthn.create');
        const row = await chUse(ch, 'reg');
        if (!row || row.user_id !== S.uid) throw new UErr('Phiên xác thực đã hết hạn, hãy thử lại');
        const cid = String(cred.id || ''), alg = +cred.alg;
        if (!cid || cid.length > 400 || !ALGS.includes(alg)) throw new UErr('Passkey không hợp lệ');
        const spki = unb(cred.publicKey);
        try { const t = pubKey(spki).asymmetricKeyType; if (t !== { '-7': 'ec', '-8': 'ed25519', '-257': 'rsa' }[alg]) throw new Error('alg'); } catch (e) { throw new UErr('Khóa passkey không hợp lệ'); }
        if ((await pkIds(S.uid)).length >= MAX) throw new UErr('Tối đa ' + MAX + ' passkey, hãy xóa bớt');
        try { await rest('POST', 'passkeys', [{ user_id: S.uid, cred_id: cid, public_key: b64(spki), alg, counter: 0, name: auth.devName(req).slice(0, 60) }], 'return=minimal'); }
        catch (e) { if (e && e.status === 409) throw new UErr('Passkey này đã được đăng ký'); throw e; }
        CNT.t = 0;
        await auth.tgSend(S.uid, '🔑 Một passkey mới vừa được thêm vào Sổ Thu Chi\n' + auth.devName(req) + '\nIP: ' + ipOf(req) + '\nKhông phải bạn? Xóa passkey này và đổi mật khẩu.', false, 5000).catch(() => { });
        return send(200, { ok: true });
      }
      case 'pkdel': {
        const id = String(b.id || '');
        if (!id || id.length > 400) throw new UErr('Mã passkey không hợp lệ');
        await wrap(() => rest('DELETE', 'passkeys?user_id=eq.' + S.uid + '&cred_id=eq.' + enc(id), undefined, 'return=minimal'));   // chỉ xóa được passkey của chính mình
        CNT.t = 0;
        return send(200, { ok: true });
      }
    }
  } catch (e) {
    if (e instanceof UErr) return send(400, { ok: false, err: e.message });
    return send(500, { ok: false, err: 'Lỗi máy chủ, hãy thử lại' });
  }
};
