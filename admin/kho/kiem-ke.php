<?php
/** MH13 / UC15 – Kiểm kê: lọc nhanh tức thời không làm mất số đếm đang nhập, xem lại chi tiết các phiếu kiểm kê trước đó. */
require_once __DIR__ . '/../../includes/bootstrap.php';
$staff = admin_guard('kiem-ke');

$posted = [];
if (is_post()) {
    if (!csrf_verify()) {
        flash_set('danger', 'Phiên làm việc đã hết hạn. Vui lòng thử lại.');
    } else {
        $lines = [];
        foreach ((array) ($_POST['sp'] ?? []) as $i => $sp) {
            $cell = static function (string $k) use ($i): string {
                $v = is_array($_POST[$k] ?? null) ? ($_POST[$k][$i] ?? '') : '';
                return is_scalar($v) ? (string) $v : '';
            };
            $lines[] = ['sp' => is_scalar($sp) ? (string) $sp : '', 'ht' => $cell('ht'), 'tt' => $cell('tt'), 'ly' => $cell('ly')];
        }
        $res = admin_stocktake_save((int) $staff['MaND'], $lines);
        flash_set($res['ok'] ? 'success' : 'danger', $res['msg']);
        if ($res['ok']) {
            redirect(aurl('kho/kiem-ke.php'));
        }
        foreach ($lines as $l) {
            $posted[(int) $l['sp']] = $l;
        }
    }
}

$stock = db_all('SELECT s.MaSP, s.MaHang, s.TenSP, t.SoLuongTon FROM SANPHAM s JOIN TONKHO t ON t.MaSP = s.MaSP ORDER BY s.MaHang');
$open  = admin_int($_GET['xem'] ?? '') ?? 0;

admin_begin('Kiểm kê và điều chỉnh tồn', 'kiem-ke', 'Nhập số lượng đếm thực tế. Lọc nhanh bên dưới không làm mất số đã nhập ở các dòng khác.');
?>
<div class="table-toolbar card-box mb-3 border">
    <div class="input-group" style="max-width:360px">
        <span class="input-group-text"><i class="bi bi-search"></i></span>
        <input type="search" id="stocktakeFilter" class="form-control" placeholder="Lọc nhanh theo tên hoặc mã hàng..." aria-label="Lọc nhanh sản phẩm kiểm kê">
    </div>
    <div class="form-check align-self-center ms-2">
        <input class="form-check-input" type="checkbox" id="onlyCounted">
        <label class="form-check-label small" for="onlyCounted">Chỉ hiện dòng đã nhập số đếm</label>
    </div>
    <span class="small text-muted align-self-center ms-auto" id="countSummary">Đang nhập: 0 sản phẩm</span>
</div>
<form method="post" id="stocktakeForm">
    <?= csrf_field() ?>
    <section class="card-box mb-3">
        <div class="table-responsive"><table class="table align-middle mb-0 data-table" id="countTable">
            <thead><tr><th>Mã hàng</th><th>Sản phẩm</th><th class="text-end">Tồn hệ thống</th><th style="width:140px">Đếm thực tế</th><th class="text-end">Chênh lệch</th><th style="min-width:200px">Lý do điều chỉnh</th></tr></thead>
            <tbody>
            <?php foreach ($stock as $s): $p = $posted[(int) $s['MaSP']] ?? ['tt' => '', 'ly' => '']; ?>
                <tr data-ht="<?= (int) $s['SoLuongTon'] ?>" data-search="<?= e(mb_strtolower($s['MaHang'] . ' ' . $s['TenSP'], 'UTF-8')) ?>">
                    <td class="fw-semibold"><?= e($s['MaHang']) ?><input type="hidden" name="sp[]" value="<?= (int) $s['MaSP'] ?>"><input type="hidden" name="ht[]" value="<?= (int) $s['SoLuongTon'] ?>"></td>
                    <td><?= e($s['TenSP']) ?></td>
                    <td class="text-end"><?= (int) $s['SoLuongTon'] ?></td>
                    <td><input class="form-control cnt" type="number" min="0" step="1" name="tt[]" value="<?= e($p['tt']) ?>" aria-label="Đếm thực tế của <?= e($s['MaHang']) ?>"></td>
                    <td class="text-end diff">–</td>
                    <td><input class="form-control reason" type="text" maxlength="255" name="ly[]" value="<?= e($p['ly']) ?>" placeholder="Bắt buộc nếu lệch" aria-label="Lý do lệch của <?= e($s['MaHang']) ?>"></td>
                </tr>
            <?php endforeach; ?>
            <?php if (!$stock): ?><tr><td colspan="6" class="text-center text-muted py-4">Không có sản phẩm nào.</td></tr><?php endif; ?>
            </tbody>
        </table></div>
    </section>
    <?php if ($stock): ?><div class="text-end mb-4"><button class="btn btn-ink" type="submit" onclick="return confirm('Lưu phiếu kiểm kê? Các sản phẩm lệch sẽ được điều chỉnh tồn theo số đếm.');">Lưu phiếu điều chỉnh</button></div><?php endif; ?>
</form>
<?php $recent = admin_stocktakes(); if ($recent): ?>
<section class="card-box">
    <div class="head"><h2>Phiếu kiểm kê gần đây</h2><small class="text-muted">Bấm vào mã phiếu để xem chi tiết từng sản phẩm đã đếm</small></div>
    <div class="table-responsive"><table class="table align-middle data-table mb-0">
        <thead><tr><th>Mã phiếu</th><th>Ngày kiểm</th><th>Người lập</th><th class="text-end">Số SP đã kiểm</th><th class="text-end">Số SP lệch</th></tr></thead>
        <tbody>
        <?php foreach ($recent as $k):
            $kkId   = (int) $k['MaKK'];
            $isOpen = $open === $kkId;
            $code   = 'KK' . str_pad((string) $kkId, 5, '0', STR_PAD_LEFT);
        ?>
            <tr>
                <td><a class="fw-semibold" href="<?= e(request_uri_with(['xem' => $isOpen ? null : $kkId])) ?>"><?= e($code) ?> <i class="bi bi-chevron-<?= $isOpen ? 'up' : 'down' ?> small"></i></a></td>
                <td><?= e(date('d/m/Y H:i', strtotime($k['NgayKK']))) ?></td>
                <td><?= e($k['HoTen']) ?></td>
                <td class="text-end"><?= (int) $k['SoSP'] ?></td>
                <td class="text-end"><?= (int) $k['SoLech'] > 0 ? '<span class="text-danger fw-semibold">' . (int) $k['SoLech'] . '</span>' : '0' ?></td>
            </tr>
            <?php if ($isOpen): ?>
            <tr><td colspan="5" class="bg-light">
                <table class="table table-sm mb-0">
                    <thead><tr><th>Mã hàng</th><th>Sản phẩm</th><th class="text-end">Tồn hệ thống</th><th class="text-end">Thực tế</th><th class="text-end">Lệch</th><th>Lý do</th></tr></thead>
                    <tbody>
                    <?php foreach (admin_stocktake_items($kkId) as $it):
                        $d = (int) $it['SoLuongThucTe'] - (int) $it['SoLuongHeThong'];
                    ?>
                        <tr>
                            <td><?= e($it['MaHang']) ?></td>
                            <td><?= e($it['TenSP']) ?></td>
                            <td class="text-end"><?= (int) $it['SoLuongHeThong'] ?></td>
                            <td class="text-end"><?= (int) $it['SoLuongThucTe'] ?></td>
                            <td class="text-end<?= $d !== 0 ? ' text-danger fw-semibold' : '' ?>"><?= $d > 0 ? '+' . $d : (string) $d ?></td>
                            <td><?= e($it['LyDo'] ?? '—') ?></td>
                        </tr>
                    <?php endforeach; ?>
                    </tbody>
                </table>
            </td></tr>
            <?php endif; ?>
        <?php endforeach; ?>
        </tbody>
    </table></div>
</section>
<?php endif; ?>
<script>
(function () {
  var rows = Array.prototype.slice.call(document.querySelectorAll('#countTable tbody tr[data-ht]'));
  var filterInput = document.getElementById('stocktakeFilter');
  var onlyCounted = document.getElementById('onlyCounted');
  var summary = document.getElementById('countSummary');

  function updateSummary() {
    var counted = 0, diffCount = 0;
    rows.forEach(function (tr) {
      var ht = parseInt(tr.dataset.ht, 10);
      var v = tr.querySelector('.cnt').value;
      if (v !== '') {
        counted++;
        if (parseInt(v, 10) !== ht) { diffCount++; }
      }
    });
    if (summary) {
      summary.textContent = 'Đang nhập: ' + counted + ' sản phẩm' + (diffCount > 0 ? ' (' + diffCount + ' mã lệch)' : '');
    }
  }

  function applyFilter() {
    var kw = filterInput ? filterInput.value.trim().toLowerCase() : '';
    var only = onlyCounted ? onlyCounted.checked : false;
    rows.forEach(function (tr) {
      var hasVal = tr.querySelector('.cnt').value !== '';
      var matchKw = kw === '' || (tr.getAttribute('data-search') || '').indexOf(kw) !== -1;
      tr.hidden = !matchKw || (only && !hasVal);
    });
  }

  rows.forEach(function (tr) {
    var ht = parseInt(tr.dataset.ht, 10), cnt = tr.querySelector('.cnt'), diff = tr.querySelector('.diff'), reason = tr.querySelector('.reason');
    function upd() {
      if (cnt.value === '') { diff.textContent = '–'; diff.className = 'text-end diff'; reason.required = false; updateSummary(); return; }
      var d = parseInt(cnt.value, 10) - ht;
      diff.textContent = d === 0 ? '0' : (d > 0 ? '+' + d : '−' + Math.abs(d));
      diff.className = 'text-end diff' + (d !== 0 ? ' text-danger fw-semibold' : '');
      reason.required = d !== 0;
      updateSummary();
    }
    cnt.addEventListener('input', upd);
    upd();
  });
  if (filterInput) { filterInput.addEventListener('input', applyFilter); }
  if (onlyCounted) { onlyCounted.addEventListener('change', applyFilter); }
})();
</script>
<?php admin_end(); ?>
