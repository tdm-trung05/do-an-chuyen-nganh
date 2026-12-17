/**
 * main.js – khu khách hàng.
 * - Thêm vào giỏ, Mua ngay, Yêu thích bằng AJAX (hỗ trợ cả khách chưa đăng nhập)
 * - Cập nhật số lượng & xóa dòng giỏ hàng trực tiếp bằng AJAX (không tải lại trang)
 * - Sao chép nhanh thông tin chuyển khoản (data-copy)
 * - Nút mắt hiện/ẩn mật khẩu tự động cho mọi ô mật khẩu
 * - Hộp "Xem nhanh" nạp nội dung từ xem-nhanh.php
 */
(function () {
  'use strict';

  var metaCsrf = document.querySelector('meta[name="csrf-token"]');
  var metaBase = document.querySelector('meta[name="base-url"]');
  var CSRF = metaCsrf ? metaCsrf.content : '';
  var BASE = metaBase ? metaBase.content : '';

  /* ------------------------------ Thông báo nhỏ ------------------------------ */
  function toast(message, type) {
    var holder = document.getElementById('toastHolder');
    if (!holder) {
      holder = document.createElement('div');
      holder.id = 'toastHolder';
      holder.className = 'toast-container position-fixed bottom-0 end-0 p-3';
      holder.style.zIndex = 1090;
      document.body.appendChild(holder);
    }
    var el = document.createElement('div');
    el.className = 'toast align-items-center border-0 text-bg-' + (type === 'danger' ? 'danger' : 'dark');
    el.setAttribute('role', 'status');
    el.setAttribute('aria-live', 'polite');
    var inner = document.createElement('div');
    inner.className = 'd-flex';
    var body = document.createElement('div');
    body.className = 'toast-body';
    body.textContent = message;
    var close = document.createElement('button');
    close.type = 'button';
    close.className = 'btn-close btn-close-white me-2 m-auto';
    close.setAttribute('data-bs-dismiss', 'toast');
    close.setAttribute('aria-label', 'Đóng');
    inner.appendChild(body);
    inner.appendChild(close);
    el.appendChild(inner);
    holder.appendChild(el);
    if (window.bootstrap && bootstrap.Toast) {
      var t = new bootstrap.Toast(el, { delay: 3500 });
      el.addEventListener('hidden.bs.toast', function () { el.remove(); });
      t.show();
    } else {
      setTimeout(function () { el.remove(); }, 3500);
    }
  }

  /* ------------------------------ Gọi máy chủ ------------------------------- */
  function post(data) {
    var fd = new FormData();
    Object.keys(data).forEach(function (k) {
      var v = data[k];
      if (Array.isArray(v)) { v.forEach(function (x) { fd.append(k + '[]', x); }); } else { fd.append(k, v); }
    });
    fd.append('_csrf', CSRF);
    fd.append('quay-lai', window.location.pathname + window.location.search);
    return fetch(BASE + '/gio-hang-xu-ly.php', {
      method: 'POST',
      body: fd,
      credentials: 'same-origin',
      headers: { 'X-Requested-With': 'fetch', 'Accept': 'application/json' }
    }).then(function (res) {
      return res.json().catch(function () { return { ok: false, msg: 'Máy chủ trả về dữ liệu không hợp lệ.' }; })
        .then(function (json) { json.status = res.status; return json; });
    });
  }

  function setBadge(selector, n) {
    document.querySelectorAll(selector).forEach(function (el) {
      el.textContent = n;
      el.hidden = !(n > 0);
      var link = el.closest('a[data-label]');
      if (link) { link.setAttribute('aria-label', link.getAttribute('data-label') + (n > 0 ? ' (' + n + ')' : '')); }
    });
  }

  function handleLoginRedirect(json) {
    if (json.status === 401 && json.login) {
      window.location.href = json.login;
      return true;
    }
    return false;
  }

  function updateInCartNote(itemQty) {
    if (typeof itemQty !== 'number') { return; }
    var note = document.getElementById('inCartNote');
    var qtyEl = document.getElementById('inCartQty');
    var spacer = document.getElementById('inCartSpacer');
    if (note && qtyEl) {
      qtyEl.textContent = itemQty;
      note.classList.toggle('d-none', !(itemQty > 0));
      if (spacer) { spacer.classList.toggle('d-none', itemQty > 0); }
    }
  }

  /* ----------------------- Thêm vào giỏ & Mua ngay -------------------------- */
  document.addEventListener('click', function (ev) {
    var btn = ev.target.closest('[data-add-to-cart], [data-buy-now]');
    if (!btn || btn.disabled) { return; }
    ev.preventDefault();
    var isBuyNow = btn.hasAttribute('data-buy-now');
    var scope = btn.closest('[data-qty-scope]');
    var input = scope ? scope.querySelector('.qty-input input') : null;
    var qty = input ? parseInt(input.value, 10) : 1;
    if (!qty || qty < 1) { qty = 1; }
    btn.disabled = true;
    post({ action: 'them', id: btn.getAttribute('data-product-id'), so_luong: qty })
      .then(function (json) {
        if (handleLoginRedirect(json)) { return; }
        if (typeof json.count === 'number') { setBadge('.cart-count', json.count); }
        if (json.ok) {
          updateInCartNote(json.itemQty);
          if (isBuyNow) {
            window.location.href = BASE + '/gio-hang.php';
            return;
          }
        }
        toast(json.msg || (json.ok ? 'Đã thêm vào giỏ hàng.' : 'Không thêm được vào giỏ hàng.'), json.ok ? 'ok' : 'danger');
      })
      .catch(function () { toast('Không kết nối được máy chủ. Vui lòng thử lại.', 'danger'); })
      .then(function () { btn.disabled = false; });
  });

  /* ------------------------------- Yêu thích -------------------------------- */
  document.addEventListener('click', function (ev) {
    var btn = ev.target.closest('[data-wish]');
    if (!btn) { return; }
    ev.preventDefault();
    btn.disabled = true;
    post({ action: 'yeu-thich', id: btn.getAttribute('data-product-id') })
      .then(function (json) {
        if (handleLoginRedirect(json)) { return; }
        if (!json.ok) { toast(json.msg || 'Không cập nhật được yêu thích.', 'danger'); return; }
        if (typeof json.wishCount === 'number') { setBadge('.wish-count', json.wishCount); }
        document.querySelectorAll('[data-wish][data-product-id="' + btn.getAttribute('data-product-id') + '"]').forEach(function (b) {
          var icon = b.querySelector('i');
          if (icon) { icon.className = 'bi ' + (json.added ? 'bi-heart-fill' : 'bi-heart'); }
          b.setAttribute('aria-pressed', json.added ? 'true' : 'false');
          b.title = json.added ? 'Bỏ yêu thích' : 'Thêm vào yêu thích';
        });
        if (!json.added && btn.hasAttribute('data-remove-card')) {
          var col = btn.closest('[class*="col-"]');
          if (col) { col.remove(); }
          if (!document.querySelector('[data-wish][data-remove-card]')) {
            var empty = document.getElementById('wishEmpty');
            if (empty) { empty.classList.remove('d-none'); }
          }
        }
        toast(json.msg, 'ok');
      })
      .catch(function () { toast('Không kết nối được máy chủ. Vui lòng thử lại.', 'danger'); })
      .then(function () { btn.disabled = false; });
  });

  /* ------------------------- Nút tăng/giảm số lượng ------------------------- */
  document.addEventListener('click', function (ev) {
    var b = ev.target.closest('.qty-input button');
    if (!b) { return; }
    var wrap = b.closest('.qty-input');
    var input = wrap.querySelector('input');
    var step = b.getAttribute('data-step') ? parseInt(b.getAttribute('data-step'), 10) : (b.textContent.trim() === '+' ? 1 : -1);
    var min = parseInt(input.getAttribute('data-min') || '1', 10);
    var max = parseInt(input.getAttribute('data-max') || '999', 10);
    var v = (parseInt(input.value, 10) || min) + step;
    input.value = Math.max(min, Math.min(max, v));
    input.dispatchEvent(new Event('change', { bubbles: true }));
  });
  document.addEventListener('change', function (ev) {
    var input = ev.target.closest('.qty-input input');
    if (!input) { return; }
    var min = parseInt(input.getAttribute('data-min') || '1', 10);
    var max = parseInt(input.getAttribute('data-max') || '999', 10);
    var v = parseInt(input.value, 10);
    input.value = isNaN(v) ? min : Math.max(min, Math.min(max, v));
  });

  /* -------- Giỏ hàng: số lượng, ô chọn sản phẩm, xóa (lưu bằng AJAX, không tải lại trang) -------- */
  var cartForm = document.getElementById('cartForm');
  if (cartForm) {
    var cartTimer = null;
    var cartSaving = false;
    var cartQueued = false;      // có thay đổi mới trong lúc đang lưu -> lưu lại sau
    var cartDirty = false;       // có thay đổi chưa gửi lên máy chủ
    var cartStatus = document.getElementById('cartStatus');
    var selectAll = cartForm.querySelector('[data-cart-select-all]');
    var removeSelBtn = document.getElementById('cartRemoveSelected');

    function rowChecks() { return Array.prototype.slice.call(cartForm.querySelectorAll('[data-cart-select]')); }

    // Đồng bộ ô "Chọn tất cả", số sản phẩm đã chọn và nút "Xóa mục đã chọn" theo các ô đang tích
    function syncSelectionUi() {
      var checks = rowChecks();
      var n = checks.filter(function (c) { return c.checked; }).length;
      if (selectAll) {
        selectAll.checked = checks.length > 0 && n === checks.length;
        selectAll.indeterminate = n > 0 && n < checks.length;
      }
      if (removeSelBtn) { removeSelBtn.disabled = n === 0; }
      var cnt = document.getElementById('cartItemCount');
      if (cnt) { cnt.textContent = checks.length; }
      var selEl = document.getElementById('cartSelCount');
      if (selEl) { selEl.textContent = n; }
      return n;
    }

    function setCheckout(chkBtn, enabled) {
      if (!chkBtn) { return; }
      chkBtn.classList.toggle('disabled', !enabled);
      if (enabled) {
        chkBtn.removeAttribute('aria-disabled');
        chkBtn.removeAttribute('tabindex');
      } else {
        chkBtn.setAttribute('aria-disabled', 'true');
        chkBtn.setAttribute('tabindex', '-1');
      }
    }

    function applyCartResponse(json) {
      if (typeof json.count === 'number') { setBadge('.cart-count', json.count); }
      if (!json.cart) { return; }
      if (json.cart.empty) {
        cartForm.remove();
        var emptyBox = document.getElementById('cartEmpty');
        if (emptyBox) { emptyBox.classList.remove('d-none'); }
        return;
      }
      var items = json.cart.items || {};
      cartForm.querySelectorAll('tr[data-cart-row]').forEach(function (tr) {
        var pid = tr.getAttribute('data-cart-row');
        if (!Object.prototype.hasOwnProperty.call(items, pid)) {
          tr.remove();
          return;
        }
        var info = items[pid];
        var inp = tr.querySelector('.qty-input input');
        if (inp) { inp.value = info.qty; inp.defaultValue = String(info.qty); }
        var chk = tr.querySelector('[data-cart-select]');
        if (chk && !cartDirty) { chk.checked = !!info.selected; }   // đang có thay đổi chưa gửi thì giữ nguyên ô người dùng vừa tích
        var lineEl = tr.querySelector('.cart-line-total');
        if (lineEl) { lineEl.textContent = info.line_fmt; }
        var probEl = tr.querySelector('.cart-line-problem');
        if (probEl) {
          probEl.textContent = info.problem || '';
          probEl.classList.toggle('d-none', !info.problem);
        }
      });
      var subEl = document.getElementById('cartSubtotal');
      var totEl = document.getElementById('cartGrandTotal');
      var probAlert = document.getElementById('cartProblemAlert');
      if (subEl) { subEl.textContent = json.cart.subtotal_fmt; }
      if (totEl) { totEl.textContent = json.cart.total_fmt; }
      if (probAlert) { probAlert.classList.toggle('d-none', !json.cart.hasProblem); }
      var n = syncSelectionUi();
      setCheckout(document.getElementById('cartCheckoutBtn'), n > 0 && !json.cart.hasProblem);
    }

    function saveCartAjax() {
      if (cartSaving) { cartQueued = true; return Promise.resolve(); }
      cartSaving = true;
      cartDirty = false;
      if (cartStatus) { cartStatus.textContent = 'Đang cập nhật giỏ hàng…'; }
      var fd = new FormData(cartForm);
      var actionUrl = cartForm.getAttribute('action') || (BASE + '/gio-hang-xu-ly.php');
      return fetch(actionUrl, {
        method: 'POST',
        body: fd,
        credentials: 'same-origin',
        headers: { 'X-Requested-With': 'fetch', 'Accept': 'application/json' }
      })
        .then(function (r) { return r.json(); })
        .then(function (json) {
          applyCartResponse(json);
          if (cartStatus) { cartStatus.textContent = 'Đã cập nhật giỏ hàng.'; }
          if (!json.ok || (json.msg && json.msg.indexOf('giới hạn') !== -1)) {
            toast(json.msg, json.ok ? 'ok' : 'danger');
          }
        })
        .catch(function () {
          cartDirty = true;
          toast('Không cập nhật được giỏ hàng. Vui lòng thử lại.', 'danger');
        })
        .then(function () {
          cartSaving = false;
          if (cartQueued) { cartQueued = false; return saveCartAjax(); }
        });
    }

    function scheduleSave() {
      cartDirty = true;
      clearTimeout(cartTimer);
      cartTimer = setTimeout(saveCartAjax, 350);
    }

    cartForm.addEventListener('change', function (ev) {
      var t = ev.target;
      if (t.closest('[data-cart-select-all]')) {            // tích/bỏ tích tất cả
        rowChecks().forEach(function (c) { c.checked = t.checked; });
        syncSelectionUi();
        scheduleSave();
        return;
      }
      if (t.closest('[data-cart-select]')) {                // tích/bỏ tích một sản phẩm
        syncSelectionUi();
        scheduleSave();
        return;
      }
      if (t.closest('.qty-input input')) { scheduleSave(); }
    });

    cartForm.addEventListener('submit', function (ev) {
      ev.preventDefault();
      clearTimeout(cartTimer);
      saveCartAjax();
    });

    cartForm.addEventListener('click', function (ev) {
      var rm = ev.target.closest('[data-cart-remove]');
      if (rm) {
        ev.preventDefault();
        var name = rm.getAttribute('data-product-name') || 'sản phẩm này';
        if (!window.confirm('Xóa “' + name + '” khỏi giỏ hàng?')) { return; }
        rm.disabled = true;
        post({ action: 'xoa', id: rm.getAttribute('data-cart-remove') })
          .then(function (json) {
            applyCartResponse(json);
            toast(json.msg || 'Đã xóa khỏi giỏ hàng.', json.ok ? 'ok' : 'danger');
          })
          .catch(function () { toast('Không kết nối được máy chủ.', 'danger'); })
          .then(function () { rm.disabled = false; });
        return;
      }
      var rmSel = ev.target.closest('[data-cart-remove-selected]');
      if (rmSel) {                                          // xóa các sản phẩm đang tích chọn
        ev.preventDefault();
        var ids = rowChecks().filter(function (c) { return c.checked; }).map(function (c) { return c.value; });
        if (!ids.length) { toast('Hãy tích chọn ít nhất một sản phẩm để xóa.', 'danger'); return; }
        if (!window.confirm('Xóa ' + ids.length + ' sản phẩm đã chọn khỏi giỏ hàng?')) { return; }
        clearTimeout(cartTimer);
        rmSel.disabled = true;
        post({ action: 'xoa-chon', chon: ids })
          .then(function (json) {
            cartDirty = false;
            applyCartResponse(json);
            toast(json.msg || 'Đã xóa các sản phẩm đã chọn.', json.ok ? 'ok' : 'danger');
          })
          .catch(function () { toast('Không kết nối được máy chủ.', 'danger'); })
          .then(function () { syncSelectionUi(); });
      }
    });

    document.addEventListener('click', function (ev) {
      var go = ev.target.closest('[data-checkout]');
      if (!go) { return; }
      if (go.classList.contains('disabled')) { ev.preventDefault(); return; }
      var dirty = cartDirty || Array.prototype.some.call(cartForm.querySelectorAll('.qty-input input'), function (i) { return i.value !== i.defaultValue; });
      if (dirty || cartSaving) {
        ev.preventDefault();
        clearTimeout(cartTimer);
        saveCartAjax().then(function () {
          if (!go.classList.contains('disabled')) { window.location.href = go.href; }
        });
      }
    });

    syncSelectionUi();
  }

  /* ------------------------ Sao chép nhanh (data-copy) ---------------------- */
  document.addEventListener('click', function (ev) {
    var btn = ev.target.closest('[data-copy]');
    if (!btn) { return; }
    var text = btn.getAttribute('data-copy') || '';
    if (!text) { return; }
    if (navigator.clipboard && navigator.clipboard.writeText) {
      navigator.clipboard.writeText(text).then(function () { toast('Đã sao chép: ' + text, 'ok'); });
    } else {
      var ta = document.createElement('textarea');
      ta.value = text;
      document.body.appendChild(ta);
      ta.select();
      document.execCommand('copy');
      ta.remove();
      toast('Đã sao chép: ' + text, 'ok');
    }
  });

  /* ------------------ Nút mắt hiện/ẩn mật khẩu cho ô password --------------- */
  function enhancePasswordInputs() {
    document.querySelectorAll('input[type="password"]:not([data-pw-enhanced])').forEach(function (inp) {
      inp.setAttribute('data-pw-enhanced', '1');
      if (inp.closest('.input-group')) { return; }
      var wrap = document.createElement('div');
      wrap.className = 'input-group';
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
      // Đưa invalid-feedback vào trong input-group để Bootstrap hiển thị đúng
      var next = wrap.nextElementSibling;
      if (next && next.classList.contains('invalid-feedback')) {
        wrap.appendChild(btn);
        wrap.appendChild(next);
      } else {
        wrap.appendChild(btn);
      }
    });
  }
  if (document.readyState === 'loading') { document.addEventListener('DOMContentLoaded', enhancePasswordInputs); } else { enhancePasswordInputs(); }

  /* ------------------------------- Xem nhanh -------------------------------- */
  var qv = document.getElementById('quickViewModal');
  if (qv) {
    qv.addEventListener('show.bs.modal', function (ev) {
      var trigger = ev.relatedTarget;
      var id = trigger ? trigger.getAttribute('data-product-id') : null;
      var body = document.getElementById('quickViewBody');
      if (!id || !body) { return; }
      body.innerHTML = '<div class="text-center text-muted py-5">Đang tải…</div>';
      fetch(BASE + '/xem-nhanh.php?id=' + encodeURIComponent(id), { credentials: 'same-origin', headers: { 'X-Requested-With': 'fetch' } })
        .then(function (res) { if (!res.ok) { throw new Error('http'); } return res.text(); })
        .then(function (html) { body.innerHTML = html; })
        .catch(function () { body.innerHTML = '<div class="text-center text-danger py-5">Không tải được sản phẩm.</div>'; });
    });
  }

  /* --------------------- Ảnh nhỏ trên trang chi tiết sản phẩm ---------------- */
  document.addEventListener('click', function (ev) {
    var t = ev.target.closest('[data-gallery-thumb]');
    if (!t) { return; }
    var main = document.getElementById('galleryMain');
    if (main) { main.src = t.getAttribute('data-gallery-thumb'); }
    document.querySelectorAll('[data-gallery-thumb]').forEach(function (b) { b.classList.toggle('active', b === t); });
  });

  /* Liên kết "n đánh giá" mở tab đánh giá */
  document.addEventListener('click', function (ev) {
    var a = ev.target.closest('[data-open-tab]');
    if (!a || !window.bootstrap) { return; }
    var btn = document.querySelector('[data-bs-target="' + a.getAttribute('data-open-tab') + '"]');
    if (btn) { ev.preventDefault(); bootstrap.Tab.getOrCreateInstance(btn).show(); btn.scrollIntoView({ behavior: 'smooth', block: 'center' }); }
  });

  /* Mở tab theo #hash trên URL */
  function openTabFromHash() {
    var h = window.location.hash;
    if (!h || h.length < 2 || !window.bootstrap || !bootstrap.Tab) { return; }
    var btn = null;
    document.querySelectorAll('[data-bs-target]').forEach(function (b) {
      if (!btn && b.getAttribute('data-bs-target') === h && b.getAttribute('data-bs-toggle') === 'tab') { btn = b; }
    });
    if (btn) {
      bootstrap.Tab.getOrCreateInstance(btn).show();
      btn.scrollIntoView({ block: 'center' });
    }
  }
  if (document.readyState === 'complete') { openTabFromHash(); } else { window.addEventListener('load', openTabFromHash); }
  window.addEventListener('hashchange', openTabFromHash);

  /* ---- Form có lỗi: cuộn tới ô lỗi đầu tiên ---- */
  function focusFirstError() {
    var target = document.querySelector('form .is-invalid') || document.getElementById('formErrors');
    if (!target) { return; }
    target.scrollIntoView({ block: 'center' });
    if (typeof target.focus === 'function') { target.focus({ preventScroll: true }); }
  }
  if (document.readyState === 'loading') { document.addEventListener('DOMContentLoaded', focusFirstError); } else { focusFirstError(); }

  /* ------------------------ Thanh trượt lọc giá (san-pham.php) ------------------------
   * Hai núm kéo đồng bộ với hai ô gia_tu / gia_den. Núm ở đầu/cuối thanh = không giới hạn (ô để trống). */
  (function () {
    var box = document.querySelector('[data-price-slider]');
    if (!box) { return; }
    var form = box.closest('form');
    var inFrom = form.querySelector('[name="gia_tu"]');
    var inTo = form.querySelector('[name="gia_den"]');
    var rFrom = box.querySelector('[data-price-from]');
    var rTo = box.querySelector('[data-price-to]');
    var fill = box.querySelector('[data-price-fill]');
    var label = box.querySelector('[data-price-label]');
    var MIN = parseInt(box.getAttribute('data-min'), 10);
    var MAX = parseInt(box.getAttribute('data-max'), 10);
    var STEP = parseInt(box.getAttribute('data-step'), 10) || 1;
    function fmt(n) { return Number(n).toLocaleString('vi-VN') + ' ₫'; }
    function digits(v) { var d = String(v || '').replace(/\D+/g, ''); return d === '' ? null : parseInt(d, 10); }
    function clamp(n) { return Math.max(MIN, Math.min(MAX, n)); }

    function paint() {
      var a = parseInt(rFrom.value, 10), b = parseInt(rTo.value, 10);
      var span = MAX - MIN || 1;
      fill.style.left = ((a - MIN) / span * 100) + '%';
      fill.style.right = ((MAX - b) / span * 100) + '%';
      label.textContent = fmt(a) + ' – ' + fmt(b);
    }
    // Kéo thanh trượt -> ghi vào ô nhập (đầu/cuối thanh thì để trống)
    function fromSlider(ev) {
      var a = parseInt(rFrom.value, 10), b = parseInt(rTo.value, 10);
      if (a > b) { if (ev && ev.target === rFrom) { a = b; rFrom.value = a; } else { b = a; rTo.value = b; } }
      inFrom.value = a <= MIN ? '' : String(a);
      inTo.value = b >= MAX ? '' : String(b);
      paint();
    }
    // Gõ vào ô nhập -> kéo thanh trượt theo
    function fromInputs() {
      var a = digits(inFrom.value), b = digits(inTo.value);
      a = a === null ? MIN : clamp(a);
      b = b === null ? MAX : clamp(b);
      if (a > b) { var t = a; a = b; b = t; }
      rFrom.value = a; rTo.value = b;
      paint();
    }
    rFrom.addEventListener('input', fromSlider);
    rTo.addEventListener('input', fromSlider);
    inFrom.addEventListener('input', fromInputs);
    inTo.addEventListener('input', fromInputs);
    // Núm "Từ" nằm trên khi hai núm chồng nhau ở mức cao nhất, tránh kẹt không kéo xuống được
    rFrom.style.zIndex = 2;
    rTo.addEventListener('input', function () { rFrom.style.zIndex = parseInt(rTo.value, 10) <= MIN + STEP ? 3 : 2; });
    box.classList.remove('d-none');   // chỉ hiện khi có JS; không có JS vẫn dùng được hai ô nhập
    fromInputs();
  })();

  /* --------------------- Xác nhận trước thao tác nguy hiểm ------------------- */
  document.addEventListener('submit', function (ev) {
    var msg = ev.target.getAttribute('data-confirm');
    if (msg && !window.confirm(msg)) { ev.preventDefault(); }
  });
})();
