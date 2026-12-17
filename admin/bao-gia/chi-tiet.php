<?php
/** MH14 / UC18 – Trả lời yêu cầu báo giá: hiện giá tham khảo & tồn kho, tự tính tổng tiền, giữ nguyên số vừa nhập khi báo lỗi. */
require_once __DIR__ . '/../../includes/bootstrap.php';
$me = admin_guard('bao-gia');

$id    = (int) (admin_int($_GET['ma'] ?? $_POST['ma'] ?? '') ?? 0);
$quote = $id > 0 ? admin_quote($id) : null;
if ($quote === null) {
    flash_set('danger', 'Không tìm thấy yêu cầu báo giá.');
    redirect(aurl('bao-gia/index.php'));
}

$open       = $quote['TrangThai'] === 'Mới';
$postedGia  = [];
$postedHan  = date('Y-m-d', strtotime('+14 days'));
$postedLyDo = '';

if (is_post()) {
    $postedGia  = is_array($_POST['gia'] ?? null) ? $_POST['gia'] : [];
    $postedHan  = (string) ($_POST['han'] ?? $postedHan);
    $postedLyDo = trim((string) ($_POST['ly-do'] ?? ''));
    if (!csrf_verify()) {
        flash_set('danger', 'Phiên làm việc đã hết hạn. Vui lòng thử lại.');
    } elseif (($_POST['hanh-dong'] ?? '') === 'khong-bao-gia') {
        $res = admin_quote_decline($id, (int) $me['MaND'], $postedLyDo);
        if ($res['ok']) {
            flash_set('success', $res['msg']);
            redirect(aurl('bao-gia/chi-tiet.php?ma=' . $id));
        }
        flash_set('danger', $res['msg']);
    } else {
        // Cho phép gõ dấu chấm/phẩy phân cách nghìn khi nhập đơn giá báo
        $cleanPrices = [];
        foreach ($postedGia as $spId => $rawP) {
            $parsed = admin_money($rawP);
            $cleanPrices[$spId] = $parsed !== null ? (string) $parsed : '';
        }
        $res = admin_quote_reply($id, (int) $me['MaND'], $cleanPrices, $postedHan);
        if ($res['ok']) {
            flash_set('success', $res['msg']);
            redirect(aurl('bao-gia/chi-tiet.php?ma=' . $id));
        }
        flash_set('danger', $res['msg']);
    }
}

admin_begin('Báo giá ' . quote_code($id), 'bao-gia',
    $quote['HoTen'] . ' · ' . $quote['Email'] . ($quote['SoDienThoai'] ? ' · ' . $quote['SoDienThoai'] : '') . ' · gửi ngày ' . date('d/m/Y', strtotime($quote['NgayGui'])),
    '<a class="btn btn-outline-ink" href="' . e(aurl('bao-gia/index.php')) . '"><i class="bi bi-arrow-left"></i> Danh sách</a>');
?>
<form method="post" id="adminQuoteForm">
<?= csrf_field() ?>
<input type="hidden" name="ma" value="<?= (int) $id ?>">
<div class="row g-3">
    <div class="col-lg-8">
        <section class="card-box">
            <div class="head"><h2>Các dòng sản phẩm</h2><?= badge($quote['TrangThai']) ?></div>
            <div class="table-responsive"><table class="table align-middle mb-0 data-table" id="quoteReplyTable">
                <thead>
                    <tr>
                        <th>Sản phẩm</th>
                        <th>Giá tham khảo &amp; tồn</th>
                        <th class="text-end">SL</th>
                        <th style="width:170px">Đơn giá báo (₫)</th>
                        <th class="text-end">Thành tiền</th>
                    </tr>
                </thead>
                <tbody>
                    <?php
                    $savedTotal = 0;
                    foreach ($quote['items'] as $it):
                        $spId = (int) $it['MaSP'];
                        $val  = array_key_exists($spId, $postedGia) && is_scalar($postedGia[$spId])
                            ? (string) $postedGia[$spId]
                            : ($it['DonGiaBao'] !== null ? (string) (int) $it['DonGiaBao'] : ($it['GiaBan'] !== null ? (string) (int) $it['GiaBan'] : ''));
                        $ton  = (int) $it['Ton'];
                        $qty  = (int) $it['SoLuong'];
                        if ($it['DonGiaBao'] !== null) {
                            $savedTotal += $qty * (int) $it['DonGiaBao'];
                        }
                    ?>
                    <tr data-qty="<?= $qty ?>">
                        <td>
                            <strong><?= e($it['MaHang']) ?></strong>
                            <div class="small text-muted"><?= e($it['TenSP']) ?></div>
                        </td>
                        <td class="small">
                            <div>Giá nhập: <strong><?= $it['GiaNhap'] !== null ? e(money($it['GiaNhap'])) : '—' ?></strong></div>
                            <div>Giá bán lẻ: <strong><?= $it['GiaBan'] !== null ? e(money($it['GiaBan'])) : 'Theo báo giá' ?></strong></div>
                            <div class="<?= $ton < $qty ? 'text-danger fw-semibold' : 'text-muted' ?>">Tồn kho: <?= $ton ?><?= $ton < $qty ? ' (thiếu ' . ($qty - $ton) . ')' : '' ?></div>
                        </td>
                        <td class="text-end fw-semibold"><?= $qty ?></td>
                        <td>
                            <?php if ($open): ?>
                            <input class="form-control form-control-sm quote-price-input" type="text" inputmode="numeric" name="gia[<?= $spId ?>]" aria-label="Đơn giá báo <?= e($it['MaHang']) ?>" value="<?= e($val) ?>" placeholder="Nhập đơn giá" required>
                            <?php else: ?>
                            <?= $it['DonGiaBao'] === null ? '—' : e(money($it['DonGiaBao'])) ?>
                            <?php endif; ?>
                        </td>
                        <td class="text-end fw-semibold quote-line-sum"><?= !$open && $it['DonGiaBao'] !== null ? e(money($qty * (int) $it['DonGiaBao'])) : '0 ₫' ?></td>
                    </tr>
                    <?php endforeach; ?>
                </tbody>
            </table></div>
            <div class="card-foot text-end">
                Tổng tiền hàng báo giá: <strong class="price" id="quoteTotalSum"><?= !$open && $savedTotal > 0 ? e(money($savedTotal)) : '0 ₫' ?></strong>
                <span class="small text-muted ms-2">(chưa gồm phí giao <?= e(money((int) SHIPPING_FEE)) ?>)</span>
            </div>
        </section>
    </div>
    <div class="col-lg-4">
        <section class="card-box mb-3"><div class="head"><h2>Ghi chú của khách</h2></div><div class="body small"><?= $quote['GhiChu'] ? e($quote['GhiChu']) : '<span class="text-muted">Không có ghi chú.</span>' ?></div></section>
        <?php if ($open): ?>
        <section class="card-box mb-3"><div class="head"><h2>Gửi báo giá</h2></div><div class="body">
            <label class="form-label" for="hh">Hiệu lực đến hết ngày</label>
            <input id="hh" name="han" class="form-control mb-3" type="date" min="<?= e(date('Y-m-d')) ?>" value="<?= e($postedHan) ?>" required>
            <button class="btn btn-ink w-100" type="submit">Gửi báo giá cho khách</button>
        </div></section>
        <section class="card-box"><div class="head"><h2>Không báo giá được</h2></div><div class="body">
            <label class="form-label" for="ld">Lý do (khách sẽ thấy)</label>
            <input id="ld" name="ly-do" form="f-khong-bg" class="form-control mb-3" type="text" maxlength="255" value="<?= e($postedLyDo) ?>" placeholder="Ví dụ: Mã hàng tạm hết nguồn cung" required>
            <button class="btn btn-outline-danger w-100" type="submit" form="f-khong-bg" onclick="return confirm('Xác nhận báo không báo giá được yêu cầu này?');">Báo không báo giá được</button>
        </div></section>
        <?php else: ?>
        <section class="card-box"><div class="head"><h2>Kết quả xử lý</h2></div><div class="body small">
            <div>Nhân viên xử lý: <?= e($quote['NhanVien'] ?? '—') ?></div>
            <?php if ($quote['NgayTraLoi']): ?><div>Trả lời lúc: <?= e(date('d/m/Y H:i', strtotime($quote['NgayTraLoi']))) ?></div><?php endif; ?>
            <?php if ($quote['HanHieuLuc']): ?><div>Hiệu lực đến: <?= e(date('d/m/Y', strtotime($quote['HanHieuLuc']))) ?></div><?php endif; ?>
            <?php if ($quote['LyDoKhongBG']): ?><div>Lý do: <?= e($quote['LyDoKhongBG']) ?></div><?php endif; ?>
        </div></section>
        <?php endif; ?>
    </div>
</div>
</form>
<form id="f-khong-bg" method="post">
    <?= csrf_field() ?>
    <input type="hidden" name="ma" value="<?= (int) $id ?>">
    <input type="hidden" name="hanh-dong" value="khong-bao-gia">
</form>
<?php if ($open): ?>
<script>
(function () {
  var tbl = document.getElementById('quoteReplyTable');
  var totalEl = document.getElementById('quoteTotalSum');
  if (!tbl || !totalEl) { return; }
  function parseMoney(s) {
    var d = String(s || '').replace(/[\s.,₫đ]/g, '');
    return /^\d+$/.test(d) ? parseInt(d, 10) : 0;
  }
  function fmt(n) { return n.toLocaleString('vi-VN') + ' ₫'; }
  function recalc() {
    var grand = 0;
    tbl.querySelectorAll('tbody tr[data-qty]').forEach(function (tr) {
      var qty = parseInt(tr.getAttribute('data-qty'), 10) || 0;
      var inp = tr.querySelector('.quote-price-input');
      var p = inp ? parseMoney(inp.value) : 0;
      var line = qty * p;
      var cell = tr.querySelector('.quote-line-sum');
      if (cell) { cell.textContent = p > 0 ? fmt(line) : '—'; }
      grand += line;
    });
    totalEl.textContent = fmt(grand);
  }
  tbl.addEventListener('input', recalc);
  recalc();
})();
</script>
<?php endif; ?>
<?php admin_end(); ?>
