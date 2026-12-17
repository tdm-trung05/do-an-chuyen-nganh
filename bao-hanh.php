<?php
/** MH09 – Yêu cầu bảo hành, đổi trả: chọn sẵn từ chi tiết đơn, hiện rõ thời hạn bảo hành/đổi trả trước khi gửi, giữ nội dung mô tả khi báo lỗi. */
require_once __DIR__ . '/includes/bootstrap.php';
$me  = require_customer();
$uid = (int) $me['MaND'];

$preDh = (int) ($_GET['dh'] ?? 0);
$preSp = (int) ($_GET['sp'] ?? 0);
$old   = [
    'dong' => ($preDh > 0 && $preSp > 0) ? ($preDh . ':' . $preSp) : '',
    'loai' => 'Bảo hành',
    'mota' => '',
];
$formError = '';

if (is_post()) {
    $old['dong'] = (string) ($_POST['dong'] ?? '');
    $old['loai'] = (string) ($_POST['loai'] ?? 'Bảo hành');
    $old['mota'] = trim((string) ($_POST['mota'] ?? ''));
    if (!csrf_verify()) {
        $formError = 'Phiên làm việc đã hết hạn. Vui lòng thử lại.';
    } else {
        $pick = explode(':', $old['dong']);
        $res  = warranty_create(
            $uid,
            (int) ($pick[0] ?? 0),
            (int) ($pick[1] ?? 0),
            $old['loai'],
            $old['mota']
        );
        if ($res['ok']) {
            flash_set('success', $res['msg']);
            redirect(url('bao-hanh.php'));
        }
        $formError = $res['msg'];
    }
}

$rawItems = warranty_eligible_items($uid);
$now      = new DateTimeImmutable('now');
$items    = [];
foreach ($rawItems as $it) {
    $done      = new DateTimeImmutable($it['NgayHoanTat']);
    $bhMonths  = (int) $it['ThoiGianBH'];
    $dtDays    = (int) $it['SoNgayDoiTra'];
    $bhLimit   = $done->modify('+' . $bhMonths . ' months');
    $dtLimit   = $done->modify('+' . $dtDays . ' days');
    $bhOk      = $bhMonths > 0 && $now <= $bhLimit;
    $dtOk      = $dtDays > 0 && $now <= $dtLimit;
    $it['key']     = (int) $it['MaDH'] . ':' . (int) $it['MaSP'];
    $it['bh_ok']   = $bhOk;
    $it['dt_ok']   = $dtOk;
    $it['bh_text'] = $bhMonths <= 0 ? 'Không áp dụng BH' : ($bhOk ? 'Còn BH đến ' . $bhLimit->format('d/m/Y') : 'Hết hạn BH từ ' . $bhLimit->format('d/m/Y'));
    $it['dt_text'] = $dtDays <= 0 ? 'Không đổi trả' : ($dtOk ? 'Đổi trả đến ' . $dtLimit->format('d/m/Y') : 'Hết hạn đổi trả (' . $dtLimit->format('d/m/Y') . ')');
    $items[] = $it;
}
if ($old['dong'] === '' && $items) {
    $old['dong'] = $items[0]['key'];
}

$sent = warranty_of_user($uid);
page_begin('Bảo hành, đổi trả', ['Tài khoản' => 'tai-khoan.php', 'Bảo hành, đổi trả' => null]);
?>
<div class="container">
    <?php page_title('Bảo hành, đổi trả', 'Chỉ nhận yêu cầu cho đơn đã hoàn tất và còn trong thời hạn.'); ?>
    <div class="row g-4">
        <div class="col-lg-3"><?php account_nav('bao-hanh'); ?></div>
        <div class="col-lg-9">
            <section class="panel">
                <h2 class="panel-title">Gửi yêu cầu mới</h2>
                <?php if (!$items): ?>
                <p class="text-muted mb-0">Bạn chưa có đơn hàng nào đã hoàn tất nên chưa gửi được yêu cầu.</p>
                <?php else: ?>
                <?php if ($formError !== ''): ?>
                <div class="alert alert-danger small" role="alert" id="formErrors" tabindex="-1"><?= e($formError) ?></div>
                <?php endif; ?>
                <form action="<?= e(url('bao-hanh.php')) ?>" method="post" class="row g-3" id="warrantyForm">
                    <?= csrf_field() ?>
                    <div class="col-md-6">
                        <label class="form-label" for="dong">Sản phẩm trong đơn đã hoàn tất</label>
                        <select id="dong" name="dong" class="form-select" required>
                            <?php foreach ($items as $it): ?>
                            <option value="<?= e($it['key']) ?>"
                                    data-bh-ok="<?= $it['bh_ok'] ? '1' : '0' ?>"
                                    data-dt-ok="<?= $it['dt_ok'] ? '1' : '0' ?>"
                                    data-bh-text="<?= e($it['bh_text']) ?>"
                                    data-dt-text="<?= e($it['dt_text']) ?>"
                                    <?= $old['dong'] === $it['key'] ? 'selected' : '' ?>>
                                <?= e(order_code((int) $it['MaDH'])) ?> (<?= e(date('d/m/Y', strtotime($it['NgayHoanTat']))) ?>) – <?= e($it['TenSP']) ?> [<?= e($it['MaHang']) ?>]
                            </option>
                            <?php endforeach; ?>
                        </select>
                        <div class="small mt-2 p-2 rounded bg-light border" id="warrantyDeadlineHint"></div>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label d-block">Loại yêu cầu</label>
                        <div class="form-check form-check-inline">
                            <input class="form-check-input" type="radio" name="loai" id="l1" value="Bảo hành"<?= $old['loai'] !== 'Đổi trả' ? ' checked' : '' ?>>
                            <label class="form-check-label" for="l1">Bảo hành</label>
                        </div>
                        <div class="form-check form-check-inline">
                            <input class="form-check-input" type="radio" name="loai" id="l2" value="Đổi trả"<?= $old['loai'] === 'Đổi trả' ? ' checked' : '' ?>>
                            <label class="form-check-label" for="l2">Đổi trả (hàng lỗi khi nhận)</label>
                        </div>
                        <div class="alert alert-info small mt-2 mb-0"><i class="bi bi-info-circle"></i> Thời hạn tính từ ngày đơn hoàn tất. Hàng lỗi khi nhận được đổi trả trong <?= e(return_days_text()) ?>.</div>
                    </div>
                    <div class="col-12">
                        <label class="form-label" for="mota">Mô tả tình trạng lỗi <span class="req" aria-hidden="true">*</span></label>
                        <textarea id="mota" name="mota" class="form-control" rows="3" maxlength="2000" placeholder="Mô tả biểu hiện lỗi để nhân viên kỹ thuật kiểm tra nhanh hơn..." required><?= e($old['mota']) ?></textarea>
                    </div>
                    <div class="col-12"><button class="btn btn-ink" type="submit" id="warrantySubmitBtn">Gửi yêu cầu</button></div>
                </form>
                <?php endif; ?>
            </section>
            <section class="panel p-0 table-responsive">
                <div class="p-3 pb-0"><h2 class="panel-title">Yêu cầu đã gửi</h2></div>
                <?php if (!$sent): ?>
                <p class="text-muted p-3 mb-0">Bạn chưa gửi yêu cầu nào.</p>
                <?php else: ?>
                <table class="table align-middle mb-0">
                    <thead><tr><th>Mã</th><th>Đơn hàng</th><th>Sản phẩm &amp; mô tả lỗi</th><th>Loại</th><th>Ngày gửi</th><th>Trạng thái</th></tr></thead>
                    <tbody><?php foreach ($sent as $w): ?>
                        <tr>
                            <td class="fw-semibold"><?= e(warranty_code((int) $w['MaBH'])) ?></td>
                            <td><a href="<?= e(url('don-hang-chi-tiet.php?ma=' . (int) $w['MaDH'])) ?>"><?= e(order_code((int) $w['MaDH'])) ?></a></td>
                            <td>
                                <div><?= e($w['TenSP']) ?></div>
                                <?php if (!empty($w['MoTa'])): ?><div class="small text-muted">Mô tả: <?= e($w['MoTa']) ?></div><?php endif; ?>
                            </td>
                            <td><?= e($w['LoaiYeuCau']) ?></td>
                            <td><?= e(date('d/m/Y', strtotime($w['NgayTao']))) ?></td>
                            <td><?= badge($w['TrangThai']) ?><?php if ($w['PhanHoi']): ?><div class="small text-muted mt-1">Phản hồi: <?= e($w['PhanHoi']) ?></div><?php endif; ?></td>
                        </tr>
                    <?php endforeach; ?></tbody>
                </table>
                <?php endif; ?>
            </section>
        </div>
    </div>
</div>
<script>
(function () {
  var sel = document.getElementById('dong');
  var hint = document.getElementById('warrantyDeadlineHint');
  var rBh = document.getElementById('l1');
  var rDt = document.getElementById('l2');
  var btn = document.getElementById('warrantySubmitBtn');
  if (!sel || !hint || !rBh || !rDt) { return; }
  function sync() {
    var opt = sel.options[sel.selectedIndex];
    if (!opt) { return; }
    var bhOk = opt.getAttribute('data-bh-ok') === '1';
    var dtOk = opt.getAttribute('data-dt-ok') === '1';
    var bhTxt = opt.getAttribute('data-bh-text') || '';
    var dtTxt = opt.getAttribute('data-dt-text') || '';
    hint.innerHTML = '';
    var d1 = document.createElement('div');
    d1.className = bhOk ? 'text-success' : 'text-danger';
    d1.textContent = '• Bảo hành: ' + bhTxt;
    var d2 = document.createElement('div');
    d2.className = dtOk ? 'text-success' : 'text-muted';
    d2.textContent = '• Đổi trả: ' + dtTxt;
    hint.appendChild(d1);
    hint.appendChild(d2);
    if (!dtOk && rDt.checked && bhOk) { rBh.checked = true; }
    if (btn) {
      var curOk = rDt.checked ? dtOk : bhOk;
      btn.disabled = !curOk;
    }
  }
  sel.addEventListener('change', sync);
  rBh.addEventListener('change', sync);
  rDt.addEventListener('change', sync);
  sync();
})();
</script>
<?php page_end(); ?>
