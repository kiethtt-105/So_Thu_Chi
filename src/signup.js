(function () {
  const $ = s => document.querySelector(s), login = $('#login'), sf = $('#sf');
  if (!login || !sf) return;
  $('#serr').insertAdjacentHTML('beforebegin', '<input id="su_code" type="text" inputmode="numeric" autocomplete="one-time-code" maxlength="8" placeholder="Mã 8 số trong email" aria-label="Mã xác minh" hidden>');
  const codeBox = $('#su_code');
  $('#tosi').insertAdjacentHTML('beforebegin', '<button type="button" class="lnk" id="su_rs" hidden></button>');
  const rs = $('#su_rs');
  let cd = 0, timer = 0;
  const paint = () => { rs.disabled = cd > 0; rs.textContent = cd > 0 ? 'Gửi lại mã (' + cd + ')' : 'Gửi lại mã'; };
  const stopCd = () => { clearInterval(timer); cd = 0; paint(); };
  const startCd = () => { clearInterval(timer); cd = 62; paint(); timer = setInterval(() => { cd--; paint(); if (cd <= 0) clearInterval(timer); }, 1000); };
  const needCode = on => { codeBox.hidden = !on; rs.hidden = !on; if (!on) { codeBox.value = ''; stopCd(); } $('#sb').textContent = on ? 'Xác minh và tạo tài khoản' : 'Gửi mã xác minh'; };
  needCode(false);
  $('#se').addEventListener('input', () => needCode(false));
  const show = on => { needCode(false); login.classList.toggle('su', on); const e = $('#serr'); if (e) e.textContent = ''; const f = on ? $('#sn') : $('#em'); if (f) f.focus(); };
  document.addEventListener('click', e => {
    if (e.target.closest('#tosu')) { e.preventDefault(); show(true); }
    else if (e.target.closest('#tosi')) { e.preventDefault(); show(false); }
  });
  let busy = false;
  const submit = async resend => {
    if (busy) return;
    const er = $('#serr'), name = $('#sn').value.trim(), email = $('#se').value.trim(), pw = $('#sp').value, pw2 = $('#sp2').value;
    er.textContent = '';
    if (!email) { er.textContent = 'Nhập email'; return; }
    if (pw.length < 8) { er.textContent = 'Mật khẩu cần ít nhất 8 ký tự'; return; }
    if (pw !== pw2) { er.textContent = 'Hai mật khẩu chưa giống nhau'; return; }
    if (!STORE) { er.textContent = 'Thiếu file config.js'; return; }
    const code = resend || codeBox.hidden ? '' : codeBox.value.trim();
    if (!resend && !codeBox.hidden && !/^\d{8}$/.test(code)) { er.textContent = 'Nhập mã 8 số trong email'; return; }
    busy = true;
    const b = $('#sb'); b.disabled = true; rs.disabled = true; b.textContent = code ? 'Đang tạo tài khoản…' : 'Đang gửi mã…';
    try {
      const r = await fetch(STORE, { method: 'POST', credentials: 'same-origin', body: JSON.stringify({ signup: 1, name, email, password: pw, code, website: $('#sw').value }) });
      let j; try { j = await r.json(); } catch (e) { j = { ok: false, err: 'Máy chủ trả lỗi ' + r.status }; }
      if (j.ok) {
        afterAuth(j, () => { try { localStorage.em = email; localStorage.sess = Date.now(); localStorage.removeItem('trust'); localStorage.removeItem('did'); } catch (e) { } if (typeof touch === 'function') touch(); });
        $('#sp').value = $('#sp2').value = '';
        return;
      }
      needCode(!!j.needCode || (!!code && !!j.net));
      if (j.needCode && j.msg) startCd();
      if (j.needCode && !code) codeBox.focus();
      er.textContent = j.err || j.msg || 'Không đăng ký được';
    } catch (e) { er.textContent = 'Không kết nối được máy chủ'; }
    finally { busy = false; b.disabled = false; needCode(!codeBox.hidden); paint(); }
  };
  sf.onsubmit = ev => { ev.preventDefault(); submit(false); };
  rs.onclick = () => submit(true);

  let gate = null, madeAt = 0;
  const OPT = ['Tiền mặt', 'Ngân hàng', 'Thẻ tín dụng', 'Ví điện tử', 'Tiết kiệm'];
  function walletGate() {
    if (gate || Date.now() - madeAt < 10000 || typeof S === 'undefined' || !S.synced || S.acc.length || S.busy) return;
    const app = $('#app'); if (!app || app.classList.contains('hide')) return;
    gate = document.createElement('div'); gate.id = 'wg'; gate.setAttribute('role', 'dialog'); gate.setAttribute('aria-modal', 'true'); gate.setAttribute('aria-labelledby', 'wgt');
    gate.innerHTML = '<form class="box" autocomplete="off"><h3 id="wgt">Tạo ví đầu tiên</h3><p>Cần ít nhất một ví / túi để ghi thu chi. Bạn có thể thêm hoặc sửa sau ở mục Tài khoản.</p>' +
      '<input id="gn" type="text" maxlength="40" value="Tiền mặt" placeholder="Tên ví (vd: Tiền mặt, Vietcombank)" aria-label="Tên ví">' +
      '<select id="gt" class="wsel" aria-label="Loại ví">' + OPT.map(x => '<option>' + x + '</option>').join('') + '</select>' +
      '<input id="go" type="text" inputmode="text" placeholder="Số dư hiện có (vd: 500k, 1.5tr; bỏ trống = 0)" aria-label="Số dư ban đầu">' +
      '<div class="err" id="gerr" role="alert"></div><button class="go" id="gb">Tạo ví</button><button type="button" class="out" id="gx">Đăng xuất</button></form>';
    document.body.appendChild(gate);
    const g = id => gate.querySelector(id), er = g('#gerr');
    setTimeout(() => { try { g('#gn').select(); } catch (e) { } }, 50);
    g('#gx').onclick = async () => { try { await fetch(STORE, { method: 'POST', credentials: 'same-origin', body: JSON.stringify({ logout: 1 }) }); } catch (e) { } location.reload(); };
    let busy = false;
    gate.querySelector('form').onsubmit = async ev => {
      ev.preventDefault(); if (busy) return;
      const nm = g('#gn').value.trim().replace(/\s+/g, ' '), raw = g('#go').value.trim(), open = raw ? amtVal(raw) : 0;
      er.textContent = '';
      if (!nm) { er.textContent = 'Hãy đặt tên cho ví'; return; }
      if (open === null) { er.textContent = 'Số dư chưa hợp lệ (vd: 500k, 1.5tr)'; return; }
      busy = true; const b = g('#gb'); b.disabled = true; b.textContent = 'Đang tạo…';
      try {
        const r = await commit([{ op: 'acc.save', acc: { name: nm, type: g('#gt').value, open }, old: null }], { ok: 'Đã tạo ví đầu tiên' });
        if (r && r.ok) { madeAt = Date.now(); gate.remove(); gate = null; try { render(); } catch (e) { } return; }
        er.textContent = (r && r.err) || 'Chưa tạo được ví, hãy thử lại';
      } catch (e) { er.textContent = 'Chưa tạo được ví, hãy thử lại'; }
      busy = false; b.disabled = false; b.textContent = 'Tạo ví';
    };
  }
  setInterval(walletGate, 800);
})();
