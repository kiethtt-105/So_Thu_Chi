// reset.js — màn "Quên mật khẩu": bước 1 gửi mã về email, bước 2 nhập mã và mật khẩu mới.
(function () {
  const $ = s => document.querySelector(s), login = $('#login'), sf = $('#sf'), to = $('#tosu');
  if (!login || !sf || !to) return;
  to.insertAdjacentHTML('beforebegin', '<button type="button" class="lnk" id="torp">Quên mật khẩu?</button>');
  sf.insertAdjacentHTML('afterend', '<form id="pr_rf" autocomplete="off" novalidate><h1>Quên mật khẩu</h1><p>Nhập email để nhận mã đặt lại.</p>' +
    '<input id="pr_re" type="email" autocomplete="username" inputmode="email" placeholder="Email" aria-label="Email">' +
    '<div id="pr_r2" hidden><input id="pr_rc" type="text" inputmode="numeric" autocomplete="one-time-code" maxlength="8" placeholder="Mã 8 số" aria-label="Mã 8 số">' +
    '<input id="pr_rp" type="password" autocomplete="new-password" placeholder="Mật khẩu mới (ít nhất 8 ký tự)" aria-label="Mật khẩu mới"></div>' +
    '<div id="pr_rerr" role="alert"></div><button class="go" id="pr_rb">Gửi mã</button>' +
    '<button type="button" class="lnk" id="rpback">Quay lại đăng nhập</button></form>');
  const rf = $('#pr_rf'), msg = $('#pr_rerr'), btn = $('#pr_rb');
  let step = 1, busy = false;
  const setStep = n => { step = n; $('#pr_r2').hidden = n === 1; $('#pr_re').readOnly = n === 2; btn.textContent = n === 1 ? 'Gửi mã' : 'Đổi mật khẩu'; };
  const show = on => { login.classList.toggle('pwreset', on); setStep(1); msg.textContent = ''; $('#pr_rc').value = $('#pr_rp').value = ''; if (on) { $('#pr_re').value = $('#em').value; $('#pr_re').focus(); } };
  $('#torp').onclick = () => show(true);
  $('#rpback').onclick = () => show(false);
  rf.onsubmit = async ev => {
    ev.preventDefault();
    if (busy) return;
    const email = $('#pr_re').value.trim(), code = $('#pr_rc').value.trim(), password = $('#pr_rp').value;
    msg.textContent = '';
    if (!email) { msg.textContent = 'Nhập email'; return; }
    if (step === 2 && password.length < 8) { msg.textContent = 'Mật khẩu cần ít nhất 8 ký tự'; return; }
    busy = true; btn.disabled = true;
    try {
      const r = await fetch(STORE, { method: 'POST', credentials: 'same-origin', body: JSON.stringify(step === 1 ? { forgot: 1, email } : { reset: 1, email, code, password }) });
      const j = await r.json();
      if (!j.ok) msg.textContent = j.err || 'Không thực hiện được';
      else if (step === 1) { setStep(2); msg.textContent = j.msg; $('#pr_rc').focus(); }
      else { try { localStorage.removeItem('pk'); } catch (e) { } document.documentElement.classList.remove('pkh'); show(false); $('#em').value = email; $('#lerr').textContent = j.msg; $('#pw').focus(); }
    } catch (e) { msg.textContent = 'Không kết nối được máy chủ'; }
    finally { busy = false; btn.disabled = false; }
  };
})();
