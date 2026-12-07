// Gửi email qua SMTP (TLS, cổng 465), không dùng thư viện ngoài.
// Biến môi trường: SMTP_USER, SMTP_PASS (bắt buộc); SMTP_HOST (mặc định smtp.gmail.com), SMTP_PORT (465), MAIL_FROM (mặc định = SMTP_USER).
const tls = require('tls');
const crypto = require('crypto');
const { env } = require('./_lib');

const cfg = () => ({ host: env('SMTP_HOST') || 'smtp.gmail.com', port: Number(env('SMTP_PORT')) || 465, user: env('SMTP_USER'), pass: env('SMTP_PASS'), from: env('MAIL_FROM') || env('SMTP_USER') });
const mailReady = () => { const c = cfg(); return !!(c.user && c.pass); };
const b64 = s => Buffer.from(String(s), 'utf8').toString('base64');
const addr = s => { s = String(s); if (!/^[^\s<>@,;]+@[^\s<>@,;]+$/.test(s)) throw new Error('Địa chỉ email không hợp lệ'); return s; };   // chặn chèn lệnh SMTP

function sendMail(to, subject, text) {
  const c = cfg(), from = addr(c.from); to = addr(to);
  const msg = [
    'From: =?UTF-8?B?' + b64('Sổ Thu Chi') + '?= <' + from + '>',
    'To: <' + to + '>',
    'Subject: =?UTF-8?B?' + b64(subject) + '?=',
    'Date: ' + new Date().toUTCString(),
    'Message-ID: <' + crypto.randomBytes(16).toString('hex') + '@' + from.split('@')[1] + '>',
    'MIME-Version: 1.0',
    'Content-Type: text/plain; charset=utf-8',
    'Content-Transfer-Encoding: base64',
    '',
    b64(text).replace(/.{76}/g, '$&\r\n')
  ].join('\r\n');
  // [lệnh gửi đi, mã trả lời mong đợi]
  const steps = [[null, 220], ['EHLO so-thu-chi', 250], ['AUTH PLAIN ' + b64('\0' + c.user + '\0' + c.pass.replace(/\s+/g, '')), 235],
    ['MAIL FROM:<' + from + '>', 250], ['RCPT TO:<' + to + '>', 250], ['DATA', 354], [msg + '\r\n.', 250]];
  return new Promise((ok, fail) => {
    let i = 0, buf = '', done = false;
    const sock = tls.connect({ host: c.host, port: c.port, servername: c.host });
    const end = err => { if (done) return; done = true; clearTimeout(timer); if (err) { sock.destroy(); fail(err); } else { sock.end('QUIT\r\n'); ok(); } };
    const timer = setTimeout(() => end(new Error('SMTP quá thời gian chờ')), 12000);
    sock.setEncoding('utf8');
    sock.on('error', end);
    sock.on('close', () => end(new Error('SMTP đóng kết nối')));
    sock.on('data', d => {
      buf += d;
      let m;
      while (!done && (m = buf.match(/^(?:\d{3}-[^\n]*\n)*(\d{3})(?: [^\n]*)?\n/))) {
        buf = buf.slice(m[0].length);
        if (+m[1] !== steps[i][1]) return end(new Error('SMTP trả mã ' + m[1] + ' ở bước ' + i));   // không đưa mật khẩu vào log
        if (++i >= steps.length) return end();
        sock.write(steps[i][0] + '\r\n');
      }
    });
  });
}
module.exports = { sendMail, mailReady };
