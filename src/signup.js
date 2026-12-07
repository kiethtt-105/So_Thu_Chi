// signup.js — màn đăng ký tài khoản mới. Dùng chung các hàm của app.js (STORE, afterAuth, toast...).
(function () {
  const $ = s => document.querySelector(s), login = $('#login'), sf = $('#sf');
  if (!login || !sf) return;
  const show = on => { login.classList.toggle('su', on); const e = $('#serr'); if (e) e.textContent = ''; const f = on ? $('#sn') : $('#em'); if (f) f.focus(); };
  document.addEventListener('click', e => {
    if (e.target.closest('#tosu')) { e.preventDefault(); show(true); }
    else if (e.target.closest('#tosi')) { e.preventDefault(); show(false); }
  });
  let busy = false;
  sf.onsubmit = async ev => {
    ev.preventDefault();
    if (busy) return;
    const er = $('#serr'), name = $('#sn').value.trim(), email = $('#se').value.trim(), pw = $('#sp').value, pw2 = $('#sp2').value;
    er.textContent = '';
    if (!email) { er.textContent = 'Nhập email'; return; }
    if (pw.length < 8) { er.textContent = 'Mật khẩu cần ít nhất 8 ký tự'; return; }
    if (pw !== pw2) { er.textContent = 'Hai mật khẩu chưa giống nhau'; return; }
    if (!STORE) { er.textContent = 'Thiếu file config.js'; return; }
    busy = true;
    const b = $('#sb'), t0 = b.textContent; b.disabled = true; b.textContent = 'Đang tạo tài khoản…';
    try {
      const r = await fetch(STORE, { method: 'POST', credentials: 'same-origin', body: JSON.stringify({ signup: 1, name, email, password: pw, website: $('#sw').value }) });
      let j; try { j = await r.json(); } catch (e) { j = { ok: false, err: 'Máy chủ trả lỗi ' + r.status }; }
      if (j.ok) {
        afterAuth(j, () => { try { localStorage.em = email; localStorage.sess = Date.now(); localStorage.removeItem('trust'); localStorage.removeItem('did'); } catch (e) { } if (typeof touch === 'function') touch(); });
        $('#sp').value = $('#sp2').value = '';
        return;
      }
      er.textContent = j.err || 'Không đăng ký được';
    } catch (e) { er.textContent = 'Không kết nối được máy chủ'; }
    finally { busy = false; b.disabled = false; b.textContent = t0; }
  };
})();
