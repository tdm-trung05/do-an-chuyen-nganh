<?php
/** MH17 – Yêu cầu báo giá: chọn sản phẩm bằng ô tìm kiếm gợi ý (gõ mã hàng hoặc tên) và số lượng, thêm dòng linh hoạt, gửi yêu cầu, xem và trả lời báo giá đã nhận. */
require_once __DIR__ . '/includes/bootstrap.php';
$me  = require_customer();
$uid = (int) $me['MaND'];

$products  = quote_pick_products();
$preSp     = (int) ($_GET['sp'] ?? 0);
$addresses = user_addresses($uid);

$formError = '';
$oldNote   = '';
$oldRows   = $preSp > 0 ? [['sp' => $preSp, 'sl' => 1], ['sp' => 0, 'sl' => 1], ['sp' => 0, 'sl' => 1]] : [['sp' => 0, 'sl' => 1], ['sp' => 0, 'sl' => 1], ['sp' => 0, 'sl' => 1]];

if (is_post()) {
    if (!csrf_verify()) {
        $formError = 'Phiên làm việc đã hết hạn. Vui lòng thử lại.';
    } elseif (($_POST['hanh_dong'] ?? '') === 'tra-loi') {
        $qid = (int) ($_POST['ma'] ?? 0);
        if (($_POST['ket_qua'] ?? '') === 'chap-nhan') {
            $addrChoice = trim((string) ($_POST['dia_chi'] ?? '0'));
            $addressId  = (int) $addrChoice;
            // Cho phép nhập địa chỉ mới ngay tại phiếu báo giá nếu khách chưa có sổ địa chỉ hoặc chọn "+ Địa chỉ mới"
            if ($addrChoice === 'moi' || !$addresses) {
                $nn    = trim((string) ($_POST['nn'] ?? ''));
                $sdt   = normalize_phone((string) ($_POST['sdt'] ?? ''));
                $dc    = trim((string) ($_POST['dc'] ?? ''));
                if (mb_strlen($nn, 'UTF-8') < 2 || mb_strlen($nn, 'UTF-8') > 100) {
                    flash_set('danger', 'Hãy nhập tên người nhận (2–100 ký tự).');
                    redirect(url('bao-gia.php#da-nhan'));
                }
                if ($sdt === '') {
                    flash_set('danger', 'Số điện thoại người nhận không hợp lệ.');
                    redirect(url('bao-gia.php#da-nhan'));
                }
                if (mb_strlen($dc, 'UTF-8') < 8 || mb_strlen($dc, 'UTF-8') > 255) {
                    flash_set('danger', 'Hãy nhập địa chỉ giao hàng chi tiết (từ 8 đến 255 ký tự).');
                    redirect(url('bao-gia.php#da-nhan'));
                }
                db_exec(
                    'INSERT INTO DIACHI (MaND, NguoiNhan, SoDienThoai, DiaChiChiTiet, MacDinh) VALUES (?, ?, ?, ?, ?)',
                    [$uid, $nn, $sdt, $dc, $addresses ? 0 : 1]
                );
                $addressId = (int) db()->lastInsertId();
            }
            $res = quote_accept($uid, $qid, $addressId, ($_POST['pttt'] ?? '') === 'ck' ? 'Chuyển khoản' : 'Thanh toán khi nhận hàng');
            if ($res['ok']) {
                flash_set('success', $res['msg']);
                redirect(url('dat-hang-thanh-cong.php?ma=' . $res['id']));
            }
        } else {
            $res = quote_reject($uid, $qid);
        }
        flash_set($res['ok'] ? 'success' : 'danger', $res['msg']);
        redirect(url('bao-gia.php#da-nhan'));
    } else {
        $oldNote = trim((string) ($_POST['ghi_chu'] ?? ''));
        $lines   = [];
        $postedRows = [];
        $spArr = (array) ($_POST['sp'] ?? []);
        $slArr = (array) ($_POST['sl'] ?? []);
        foreach ($spArr as $i => $pid) {
            $pidInt = is_scalar($pid) ? (int) $pid : 0;
            $qtyInt = isset($slArr[$i]) && is_scalar($slArr[$i]) ? max(1, (int) $slArr[$i]) : 1;
            $postedRows[] = ['sp' => $pidInt, 'sl' => $qtyInt];
            if ($pidInt > 0) {
                $lines[$pidInt] = ($lines[$pidInt] ?? 0) + $qtyInt;
            }
        }
        if ($postedRows) {
            $oldRows = $postedRows;
        }
        $res = quote_create($uid, $lines, $oldNote);
        if ($res['ok']) {
            flash_set('success', $res['msg']);
            redirect(url('bao-gia.php#da-nhan'));   // chuyển sang tab "Báo giá đã nhận" để khách thấy ngay phiếu vừa gửi
        }
        $formError = $res['msg'];
    }
}

$quotes    = quotes_of_user($uid);
$addresses = user_addresses($uid);

// Danh sách sản phẩm cho ô tìm kiếm gợi ý (nạp một lần dưới dạng JSON, không lặp lại trong từng dòng)
$quoteData = [];
$quoteLabel = [];
foreach ($products as $p) {
    $quoteData[] = [
        'id'    => (int) $p['MaSP'],
        'code'  => (string) $p['MaHang'],
        'name'  => (string) $p['TenSP'],
        'cat'   => (string) ($p['TenDM'] ?? ''),
        'quote' => (int) $p['LienHeBaoGia'] === 1,
    ];
    $quoteLabel[(int) $p['MaSP']] = $p['MaHang'] . ' – ' . $p['TenSP'];
}
$comboRow = static function (int $pid, int $qty, string $ariaName) use ($quoteLabel): string {
    $label = $pid > 0 ? ($quoteLabel[$pid] ?? '') : '';
    $pid   = $label !== '' ? $pid : 0;
    return '<tr>'
        . '<td><div class="quote-combo">'
        . '<input type="hidden" name="sp[]" value="' . $pid . '">'
        . '<input type="text" class="form-control quote-combo-input" role="combobox" aria-autocomplete="list" aria-expanded="false" aria-controls="quoteComboList" autocomplete="off" placeholder="Gõ mã hàng hoặc tên sản phẩm…" value="' . e($label) . '" aria-label="' . e($ariaName) . '">'
        . '<button type="button" class="quote-combo-clear" aria-label="Bỏ chọn sản phẩm"' . ($label === '' ? ' hidden' : '') . '><i class="bi bi-x-lg"></i></button>'
        . '</div></td>'
        . '<td><input class="form-control" type="number" name="sl[]" min="1" max="9999" value="' . $qty . '" aria-label="Số lượng"></td>'
        . '<td class="text-end"><button type="button" class="btn btn-icon del-quote-row" title="Xóa dòng" aria-label="Xóa dòng"><i class="bi bi-trash"></i></button></td>'
        . '</tr>';
};
page_begin('Yêu cầu báo giá', ['Yêu cầu báo giá' => null], 'bao-gia');
?>
<div class="container">
    <?php page_title('Yêu cầu báo giá', 'Dành cho sản phẩm chưa niêm yết giá hoặc đơn số lượng lớn cho công trình.'); ?>
    <ul class="nav nav-tabs mb-3" role="tablist">
        <li class="nav-item"><button class="nav-link active" data-bs-toggle="tab" data-bs-target="#gui-moi" type="button" role="tab">Gửi yêu cầu mới</button></li>
        <li class="nav-item"><button class="nav-link" data-bs-toggle="tab" data-bs-target="#da-nhan" type="button" role="tab">Báo giá đã nhận (<?= count($quotes) ?>)</button></li>
    </ul>
    <div class="tab-content">
        <div class="tab-pane fade show active" id="gui-moi" role="tabpanel">
            <?php if ($formError !== ''): ?>
            <div class="alert alert-danger small" role="alert" id="formErrors" tabindex="-1"><?= e($formError) ?></div>
            <?php endif; ?>
            <form action="<?= e(url('bao-gia.php')) ?>" method="post" class="row g-4" id="quoteForm">
                <?= csrf_field() ?>
                <div class="col-lg-8">
                    <section class="panel p-0">
                        <div class="p-3 border-bottom d-flex flex-wrap justify-content-between align-items-center gap-2">
                            <div class="small text-muted"><i class="bi bi-search me-1"></i>Gõ mã hàng hoặc tên (không cần dấu) vào ô <strong>Sản phẩm</strong> để tìm nhanh, rồi chọn trong danh sách gợi ý.</div>
                            <button type="button" class="btn btn-sm btn-outline-ink" id="addQuoteRow"><i class="bi bi-plus-lg"></i> Thêm dòng sản phẩm</button>
                        </div>
                        <div class="table-responsive">
                            <table class="table align-middle mb-0">
                                <thead><tr><th>Sản phẩm</th><th style="width:130px">Số lượng</th><th style="width:52px"></th></tr></thead>
                                <tbody id="quoteLines">
                                    <?php foreach ($oldRows as $idx => $row): ?>
                                    <?= $comboRow((int) $row['sp'], (int) $row['sl'], 'Sản phẩm ' . ($idx + 1)) ?>
                                    <?php endforeach; ?>
                                </tbody>
                            </table>
                        </div>
                        <div class="p-3 border-top small text-muted">Bấm <strong>+ Thêm dòng sản phẩm</strong> nếu công trình có nhiều hạng mục. Dòng để trống sẽ được bỏ qua; chọn trùng sản phẩm thì số lượng tự cộng gộp.</div>
                    </section>
                </div>
                <div class="col-lg-4">
                    <section class="panel">
                        <h2 class="panel-title">Thông tin công trình</h2>
                        <div class="mb-3"><label class="form-label" for="cg">Ghi chú công trình</label><textarea id="cg" name="ghi_chu" class="form-control" rows="4" maxlength="255" placeholder="Địa điểm, tiến độ, yêu cầu đặc biệt"><?= e($oldNote) ?></textarea></div>
                        <button class="btn btn-accent w-100" type="submit">Gửi yêu cầu báo giá</button>
                        <p class="small text-muted mt-2 mb-0">Nhân viên sẽ nhập đơn giá và gửi lại trong tab <strong>Báo giá đã nhận</strong> của bạn.</p>
                    </section>
                </div>
            </form>
            <template id="quoteRowTpl"><?= $comboRow(0, 1, 'Sản phẩm') ?></template>
            <noscript><div class="alert alert-warning small mt-3">Cần bật JavaScript để tìm và chọn sản phẩm trong form này.</div></noscript>
            <script type="application/json" id="quoteProducts"><?= json_encode($quoteData, JSON_UNESCAPED_UNICODE | JSON_HEX_TAG | JSON_HEX_AMP | JSON_HEX_APOS | JSON_HEX_QUOT) ?></script>
            <ul class="quote-combo-list" id="quoteComboList" role="listbox" aria-label="Gợi ý sản phẩm" hidden></ul>
        </div>
        <div class="tab-pane fade" id="da-nhan" role="tabpanel">
            <?php if (!$quotes): ?>
            <div class="panel text-muted">Bạn chưa gửi yêu cầu báo giá nào.</div>
            <?php endif; ?>
            <?php foreach ($quotes as $q):
                $qItems  = quote_items((int) $q['MaBG']);
                $hasAllPrices = $qItems !== [];
                $goodsTotal   = 0;
                foreach ($qItems as $it) {
                    if ($it['DonGiaBao'] === null) {
                        $hasAllPrices = false;
                    } else {
                        $goodsTotal += (int) $it['SoLuong'] * (int) $it['DonGiaBao'];
                    }
                }
            ?>
            <section class="panel p-0 mb-3">
                <div class="p-3 d-flex flex-wrap justify-content-between align-items-center gap-2">
                    <div>
                        <span class="fw-semibold"><?= e(quote_code((int) $q['MaBG'])) ?></span>
                        <span class="text-muted small ms-2">gửi <?= e(date('d/m/Y', strtotime($q['NgayGui']))) ?> · <?= (int) $q['SoSP'] ?> sản phẩm<?= $q['HanHieuLuc'] ? ' · hiệu lực đến ' . e(date('d/m/Y', strtotime($q['HanHieuLuc']))) : '' ?></span>
                    </div>
                    <div><?= badge($q['TrangThai']) ?><?php if ($q['MaDH']): ?> <a class="small ms-1 fw-semibold" href="<?= e(url('don-hang-chi-tiet.php?ma=' . (int) $q['MaDH'])) ?>"><?= e(order_code((int) $q['MaDH'])) ?></a><?php endif; ?></div>
                </div>
                <?php if (!empty($q['GhiChu'])): ?><div class="px-3 pb-2 small text-muted">Ghi chú gửi: <?= e($q['GhiChu']) ?></div><?php endif; ?>
                <?php if ($q['LyDoKhongBG']): ?><div class="px-3 pb-2 small text-danger">Lý do không báo giá: <?= e($q['LyDoKhongBG']) ?></div><?php endif; ?>
                <div class="table-responsive border-top">
                    <table class="table align-middle mb-0 small">
                        <thead><tr><th>Mã hàng</th><th>Sản phẩm</th><th class="text-end">SL</th><th class="text-end">Đơn giá báo</th><th class="text-end">Thành tiền</th></tr></thead>
                        <tbody><?php foreach ($qItems as $it): ?>
                            <tr>
                                <td><?= e($it['MaHang']) ?></td>
                                <td><?= e($it['TenSP']) ?></td>
                                <td class="text-end"><?= (int) $it['SoLuong'] ?></td>
                                <td class="text-end"><?= $it['DonGiaBao'] === null ? '<span class="text-muted">Chờ báo giá</span>' : e(money($it['DonGiaBao'])) ?></td>
                                <td class="text-end"><?= $it['DonGiaBao'] === null ? '—' : e(money((int) $it['SoLuong'] * (int) $it['DonGiaBao'])) ?></td>
                            </tr>
                        <?php endforeach; ?></tbody>
                        <?php if ($hasAllPrices): ?>
                        <tfoot class="bg-light">
                            <tr><td colspan="4" class="text-end text-muted">Tiền hàng</td><td class="text-end fw-semibold"><?= e(money($goodsTotal)) ?></td></tr>
                            <tr><td colspan="4" class="text-end text-muted">Phí giao hàng dự kiến</td><td class="text-end"><?= e(money((int) SHIPPING_FEE)) ?></td></tr>
                            <tr><th colspan="4" class="text-end">Tổng thanh toán</th><th class="text-end price"><?= e(money($goodsTotal + (int) SHIPPING_FEE)) ?></th></tr>
                        </tfoot>
                        <?php endif; ?>
                    </table>
                </div>
                <?php if ($q['TrangThai'] === 'Đã báo giá'): ?>
                <form class="p-3 border-top quote-reply-form" action="<?= e(url('bao-gia.php')) ?>" method="post">
                    <?= csrf_field() ?>
                    <input type="hidden" name="hanh_dong" value="tra-loi">
                    <input type="hidden" name="ma" value="<?= (int) $q['MaBG'] ?>">
                    <div class="row g-2 mb-2">
                        <div class="col-md-7">
                            <label class="form-label small mb-1" for="dc<?= (int) $q['MaBG'] ?>">Giao đến</label>
                            <select class="form-select form-select-sm quote-addr-select" id="dc<?= (int) $q['MaBG'] ?>" name="dia_chi" data-target="newAddr<?= (int) $q['MaBG'] ?>">
                                <?php foreach ($addresses as $a): ?><option value="<?= (int) $a['MaDC'] ?>"><?= e($a['NguoiNhan']) ?> · <?= e($a['SoDienThoai']) ?> – <?= e($a['DiaChiChiTiet']) ?></option><?php endforeach; ?>
                                <option value="moi"<?= !$addresses ? ' selected' : '' ?>>+ Giao đến địa chỉ mới</option>
                            </select>
                        </div>
                        <div class="col-md-5">
                            <label class="form-label small mb-1" for="tt<?= (int) $q['MaBG'] ?>">Thanh toán</label>
                            <select class="form-select form-select-sm" id="tt<?= (int) $q['MaBG'] ?>" name="pttt">
                                <option value="cod">Khi nhận hàng</option>
                                <option value="ck">Chuyển khoản (giữ <?= (int) PAYMENT_HOLD_HOURS ?> giờ)</option>
                            </select>
                        </div>
                    </div>
                    <div id="newAddr<?= (int) $q['MaBG'] ?>" class="row g-2 mb-2 p-2 bg-light rounded border"<?= $addresses ? ' hidden' : '' ?>>
                        <div class="col-md-6"><label class="form-label small mb-1">Người nhận <span class="req">*</span></label><input type="text" name="nn" class="form-control form-control-sm" maxlength="100" value="<?= e($me['HoTen']) ?>"></div>
                        <div class="col-md-6"><label class="form-label small mb-1">Số điện thoại <span class="req">*</span></label><input type="tel" name="sdt" class="form-control form-control-sm" maxlength="15" value="<?= e($me['SoDienThoai'] ?? '') ?>"></div>
                        <div class="col-12"><label class="form-label small mb-1">Địa chỉ giao chi tiết <span class="req">*</span></label><input type="text" name="dc" class="form-control form-control-sm" maxlength="255" placeholder="Số nhà, đường, phường/xã, quận/huyện, tỉnh/thành"></div>
                    </div>
                    <p class="small text-muted mb-2">Chấp nhận sẽ tạo đơn hàng tổng cộng <strong><?= e(money($goodsTotal + (int) SHIPPING_FEE)) ?></strong> theo đúng đơn giá đã báo và trừ tồn kho.</p>
                    <div class="d-flex gap-2">
                        <button class="btn btn-sm btn-ink" type="submit" name="ket_qua" value="chap-nhan">Chấp nhận và đặt hàng</button>
                        <button class="btn btn-sm btn-outline-danger" type="submit" name="ket_qua" value="tu-choi" onclick="return confirm('Bạn chắc chắn muốn từ chối báo giá <?= e(quote_code((int) $q['MaBG'])) ?>? Thao tác này không thể hoàn tác.');">Từ chối báo giá</button>
                    </div>
                </form>
                <?php endif; ?>
            </section>
            <?php endforeach; ?>
        </div>
    </div>
</div>
<script>
(function () {
  var tbody = document.getElementById('quoteLines');
  var tpl = document.getElementById('quoteRowTpl');
  var addBtn = document.getElementById('addQuoteRow');
  var dataEl = document.getElementById('quoteProducts');
  var list = document.getElementById('quoteComboList');
  var products = [];
  try { products = JSON.parse(dataEl ? dataEl.textContent : '[]'); } catch (e) { products = []; }

  /* ---------- Ô chọn sản phẩm có tìm kiếm gợi ý ---------- */
  function norm(s) { return String(s).toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/đ/g, 'd'); }
  var byId = {};
  products.forEach(function (p) {
    p.k = norm(p.code + ' ' + p.name + ' ' + (p.cat || ''));   // gõ không dấu vẫn tìm được
    p.c = norm(p.code);
    p.n = norm(p.name);
    byId[p.id] = p;
  });
  function labelOf(p) { return p.code + ' – ' + p.name; }

  var MAX_SHOW = 40;
  var active = null;      // {wrap, input, hidden, clear} của ô đang mở
  var typed = false;      // true khi người dùng đang gõ (lọc theo chữ gõ), false khi mới bấm vào ô
  var shown = [];         // các mục đang hiển thị: {p, li, taken}
  var cursor = -1;

  if (list) { document.body.appendChild(list); }

  function parts(el) {
    var wrap = el.closest('.quote-combo');
    return { wrap: wrap, input: wrap.querySelector('.quote-combo-input'), hidden: wrap.querySelector('input[type="hidden"]'), clear: wrap.querySelector('.quote-combo-clear') };
  }
  function takenIds(exceptHidden) {   // sản phẩm đã chọn ở các dòng khác
    var ids = {};
    tbody.querySelectorAll('.quote-combo input[type="hidden"]').forEach(function (h) {
      if (h !== exceptHidden && h.value !== '0' && h.value !== '') { ids[h.value] = true; }
    });
    return ids;
  }
  function search(q) {
    var toks = norm(q).split(/\s+/).filter(Boolean);
    var out = [];
    products.forEach(function (p) {
      for (var i = 0; i < toks.length; i++) { if (p.k.indexOf(toks[i]) === -1) { return; } }
      var score = 3;
      if (toks.length) {
        if (p.c.indexOf(toks[0]) === 0) { score = 0; }
        else if (p.n.indexOf(toks[0]) === 0) { score = 1; }
        else if (p.c.indexOf(toks[0]) !== -1) { score = 2; }
      }
      out.push({ p: p, s: score });
    });
    out.sort(function (a, b) { return a.s - b.s; });   // cùng điểm giữ thứ tự gốc (hàng cần báo giá xếp trước)
    return out.map(function (o) { return o.p; });
  }

  function position() {
    if (!active || list.hidden) { return; }
    var r = active.input.getBoundingClientRect();
    var below = window.innerHeight - r.bottom - 12;
    var above = r.top - 12;
    var up = below < 200 && above > below;
    var w = Math.max(r.width, 300);
    list.style.width = w + 'px';
    list.style.left = Math.max(8, Math.min(r.left, window.innerWidth - w - 8)) + 'px';
    list.style.maxHeight = Math.max(140, Math.min(340, up ? above : below)) + 'px';
    if (up) { list.style.top = 'auto'; list.style.bottom = (window.innerHeight - r.top + 4) + 'px'; }
    else { list.style.bottom = 'auto'; list.style.top = (r.bottom + 4) + 'px'; }
  }

  function setCursor(i, scroll) {
    if (cursor >= 0 && shown[cursor]) { shown[cursor].li.setAttribute('aria-selected', 'false'); }
    cursor = i;
    if (i >= 0 && shown[i]) {
      var li = shown[i].li;
      li.setAttribute('aria-selected', 'true');
      if (active) { active.input.setAttribute('aria-activedescendant', li.id); }
      if (scroll) {
        if (li.offsetTop < list.scrollTop) { list.scrollTop = li.offsetTop; }
        else if (li.offsetTop + li.offsetHeight > list.scrollTop + list.clientHeight) { list.scrollTop = li.offsetTop + li.offsetHeight - list.clientHeight; }
      }
    } else if (active) {
      active.input.removeAttribute('aria-activedescendant');
    }
  }

  function render() {
    if (!active) { return; }
    var taken = takenIds(active.hidden);
    var found = search(typed ? active.input.value : '');
    list.textContent = '';
    shown = [];
    if (!found.length) {
      var none = document.createElement('li');
      none.className = 'quote-combo-note';
      none.setAttribute('role', 'presentation');
      none.textContent = 'Không tìm thấy sản phẩm phù hợp. Thử gõ mã hàng hoặc một phần tên.';
      list.appendChild(none);
    }
    found.slice(0, MAX_SHOW).forEach(function (p, i) {
      var li = document.createElement('li');
      var isTaken = !!taken[p.id];
      li.id = 'quoteOpt-' + p.id;
      li.className = 'quote-combo-item' + (isTaken ? ' is-taken' : '');
      li.setAttribute('role', 'option');
      li.setAttribute('aria-selected', 'false');
      if (isTaken) { li.setAttribute('aria-disabled', 'true'); }
      var top = document.createElement('span');
      top.className = 'quote-combo-main';
      var code = document.createElement('strong');
      code.textContent = p.code;
      top.appendChild(code);
      top.appendChild(document.createTextNode(' – ' + p.name));
      li.appendChild(top);
      var meta = [];
      if (p.cat) { meta.push(p.cat); }
      if (p.quote) { meta.push('Cần báo giá'); }
      if (isTaken) { meta.push('đã chọn ở dòng khác'); }
      if (meta.length) {
        var sub = document.createElement('span');
        sub.className = 'quote-combo-meta';
        sub.textContent = meta.join(' · ');
        li.appendChild(sub);
      }
      li.addEventListener('mousedown', function (ev) { ev.preventDefault(); if (!isTaken) { choose(p, true); } });
      li.addEventListener('mousemove', function () { if (!isTaken && cursor !== i) { setCursor(i, false); } });
      list.appendChild(li);
      shown.push({ p: p, li: li, taken: isTaken });
    });
    if (found.length > MAX_SHOW) {
      var more = document.createElement('li');
      more.className = 'quote-combo-note';
      more.setAttribute('role', 'presentation');
      more.textContent = 'Còn ' + (found.length - MAX_SHOW) + ' sản phẩm khác, gõ thêm để lọc.';
      list.appendChild(more);
    }
    list.scrollTop = 0;
    var first = -1;
    if (typed) { for (var k = 0; k < shown.length; k++) { if (!shown[k].taken) { first = k; break; } } }   // đang gõ: gợi ý đầu tiên được tô sẵn, bấm Enter là chọn
    cursor = -1;
    setCursor(first, false);
    list.hidden = false;
    active.input.setAttribute('aria-expanded', 'true');
    position();
  }

  function openFor(el) {
    var c = parts(el);
    if (active && active.input !== c.input) { closeList(); }
    active = c;
    render();
  }
  function closeList() {
    if (!list) { return; }
    list.hidden = true;
    if (active) {
      active.input.setAttribute('aria-expanded', 'false');
      active.input.removeAttribute('aria-activedescendant');
    }
    active = null;
    shown = [];
    cursor = -1;
  }
  function choose(p, jump) {
    var c = active;
    if (!c) { return; }
    c.hidden.value = p.id;
    c.input.value = labelOf(p);
    c.clear.hidden = false;
    typed = false;
    closeList();
    if (jump) {   // chọn xong chuyển luôn sang ô số lượng
      var qty = c.wrap.closest('tr').querySelector('input[type="number"]');
      if (qty) { qty.focus(); qty.select(); }
    }
  }
  function resetCombo(c) {
    c.hidden.value = '0';
    c.input.value = '';
    c.clear.hidden = true;
  }

  if (tbody && list) {
    tbody.addEventListener('focusin', function (ev) {
      var inp = ev.target.closest('.quote-combo-input');
      if (!inp) { return; }
      typed = false;
      openFor(inp);
      setTimeout(function () { if (document.activeElement === inp) { inp.select(); } }, 0);   // bôi đen để gõ là thay thế luôn
    });
    tbody.addEventListener('mousedown', function (ev) {   // bấm lại vào ô đang focus mà danh sách đã đóng -> mở lại
      var inp = ev.target.closest('.quote-combo-input');
      if (inp && document.activeElement === inp && list.hidden) { typed = false; openFor(inp); }
    });
    tbody.addEventListener('input', function (ev) {
      var inp = ev.target.closest('.quote-combo-input');
      if (!inp) { return; }
      var c = parts(inp);
      c.hidden.value = '0';                // đã sửa chữ -> phải chọn lại trong danh sách
      c.clear.hidden = inp.value === '';
      typed = true;
      active = c;
      render();
    });
    tbody.addEventListener('keydown', function (ev) {
      var inp = ev.target.closest('.quote-combo-input');
      if (!inp) { return; }
      var open = !list.hidden && active && active.input === inp;
      if (ev.key === 'ArrowDown' || ev.key === 'ArrowUp') {
        ev.preventDefault();
        if (!open) { typed = false; openFor(inp); return; }
        var dir = ev.key === 'ArrowDown' ? 1 : -1;
        var i = cursor;
        for (var n = 0; n < shown.length; n++) {
          i = (i + dir + shown.length) % shown.length;
          if (!shown[i].taken) { setCursor(i, true); break; }
        }
      } else if (ev.key === 'Enter') {
        if (open) {
          ev.preventDefault();             // không gửi form khi đang chọn sản phẩm
          if (cursor >= 0 && shown[cursor] && !shown[cursor].taken) { choose(shown[cursor].p, true); }
        }
      } else if (ev.key === 'Escape') {
        if (open) { ev.preventDefault(); closeList(); }
      } else if (ev.key === 'Tab') {
        closeList();
      }
    });
    tbody.addEventListener('focusout', function (ev) {
      var inp = ev.target.closest('.quote-combo-input');
      if (!inp) { return; }
      var c = parts(inp);
      var wasActive = active && active.input === inp;
      if (wasActive) { closeList(); }
      typed = false;
      if (c.hidden.value !== '0' && byId[c.hidden.value]) {
        inp.value = labelOf(byId[c.hidden.value]);   // khôi phục nhãn nếu đang sửa dở
      } else {
        var t = norm(inp.value.trim());
        var taken = takenIds(c.hidden);
        var exact = t === '' ? null : products.filter(function (p) { return p.c === t && !taken[p.id]; })[0];   // gõ đúng mã hàng thì tự chọn
        if (exact) { c.hidden.value = exact.id; inp.value = labelOf(exact); c.clear.hidden = false; }
        else { resetCombo(c); }
      }
    });
    tbody.addEventListener('click', function (ev) {
      var clr = ev.target.closest('.quote-combo-clear');
      if (clr) {
        var c = parts(clr);
        resetCombo(c);
        c.input.focus();
        return;
      }
      var del = ev.target.closest('.del-quote-row');
      if (!del) { return; }
      var rows = tbody.querySelectorAll('tr');
      if (rows.length > 1) {
        del.closest('tr').remove();
      } else {
        resetCombo(parts(rows[0].querySelector('.quote-combo-input')));
        rows[0].querySelector('input[type="number"]').value = '1';
      }
    });
    window.addEventListener('resize', position);
    window.addEventListener('scroll', position, true);
  }
  if (tbody && tpl && addBtn) {
    addBtn.addEventListener('click', function () {
      var node = tpl.content.firstElementChild.cloneNode(true);
      tbody.appendChild(node);
      var inp = node.querySelector('.quote-combo-input');
      if (inp) { inp.setAttribute('aria-label', 'Sản phẩm ' + tbody.querySelectorAll('tr').length); inp.focus(); }
    });
  }

  document.querySelectorAll('.quote-addr-select').forEach(function (sel) {
    var box = document.getElementById(sel.getAttribute('data-target'));
    if (!box) { return; }
    function sync() { box.hidden = sel.value !== 'moi'; }
    sel.addEventListener('change', sync);
    sync();
  });
})();
</script>
<?php page_end(); ?>
