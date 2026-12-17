/**
 * admin.js – khu quản trị.
 * - Mở/đóng menu trên điện thoại (nền mờ, Esc, aria-expanded)
 * - Hộp xác nhận trước thao tác ẩn/xóa/khóa (data-confirm trên form)
 * - Nút mắt hiện/ẩn mật khẩu cho mọi ô password trong khu quản trị
 */
(function () {
  'use strict';

  var toggle = document.getElementById('sidebarToggle');
  var sidebar = document.getElementById('adminSidebar');
  if (toggle && sidebar) {
    var backdrop = document.createElement('div');
    backdrop.className = 'admin-backdrop';
    document.body.appendChild(backdrop);
    toggle.setAttribute('aria-controls', 'adminSidebar');
    toggle.setAttribute('aria-expanded', 'false');

    function setOpen(open) {
      sidebar.classList.toggle('open', open);
      backdrop.classList.toggle('show', open);
      toggle.setAttribute('aria-expanded', open ? 'true' : 'false');
      if (!open) { toggle.focus(); }
    }
    toggle.addEventListener('click', function () { setOpen(!sidebar.classList.contains('open')); });
    backdrop.addEventListener('click', function () { setOpen(false); });
    document.addEventListener('keydown', function (ev) {
      if (ev.key === 'Escape' && sidebar.classList.contains('open')) { setOpen(false); }
    });
  }

  /* Xác nhận trước thao tác ẩn/xóa/khóa */
  document.addEventListener('submit', function (ev) {
    var msg = ev.target.getAttribute('data-confirm');
    if (msg && !window.confirm(msg)) { ev.preventDefault(); }
  });

  /* Nút mắt hiện/ẩn mật khẩu */
  function enhanceAdminPasswords() {
    document.querySelectorAll('input[type="password"]:not([data-pw-enhanced])').forEach(function (inp) {
      inp.setAttribute('data-pw-enhanced', '1');
      if (inp.closest('.input-group')) { return; }
      var wrap = document.createElement('div');
      wrap.className = 'input-group';
      if (inp.classList.contains('form-control-sm')) { wrap.classList.add('input-group-sm'); }
      inp.parentNode.insertBefore(wrap, inp);
      wrap.appendChild(inp);
      var btn = document.createElement('button');
      btn.type = 'button';
      btn.className = 'btn btn-outline-secondary px-2';
      btn.setAttribute('aria-label', 'Hiện mật khẩu');
      btn.title = 'Hiện / ẩn mật khẩu';
      btn.innerHTML = '<i class="bi bi-eye"></i>';
      btn.addEventListener('click', function () {
        var show = inp.type === 'password';
        inp.type = show ? 'text' : 'password';
        btn.setAttribute('aria-label', show ? 'Ẩn mật khẩu' : 'Hiện mật khẩu');
        btn.innerHTML = '<i class="bi ' + (show ? 'bi-eye-slash' : 'bi-eye') + '"></i>';
      });
      wrap.appendChild(btn);
    });
  }
  if (document.readyState === 'loading') { document.addEventListener('DOMContentLoaded', enhanceAdminPasswords); } else { enhanceAdminPasswords(); }
})();
