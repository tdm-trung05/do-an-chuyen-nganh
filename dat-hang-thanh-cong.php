<?php
/** Kết quả đặt hàng: hiện mã đơn, kèm thông tin chuyển khoản nếu chọn chuyển khoản. */
require_once __DIR__ . '/includes/bootstrap.php';
$me    = require_customer();   // chỉ khách hàng đã đăng nhập
$order = order_of_user((int) $me['MaND'], parse_order_id($_GET['ma'] ?? ''));
if ($order === null) {
    flash_set('warning', 'Không tìm thấy đơn hàng.');
    redirect(url('don-hang.php'));
}
$code     = order_code((int) $order['MaDH']);
$transfer = ($order['payment']['PhuongThuc'] ?? '') === 'Chuyển khoản';
page_begin('Đặt hàng thành công', ['Đặt hàng thành công' => null]);
?>
<div class="container py-5">
    <div class="panel text-center mx-auto" style="max-width:640px">
        <i class="bi bi-check-circle-fill text-success" style="font-size:3rem"></i>
        <h1 class="h3 mt-2">Đặt hàng thành công</h1>
        <p class="mb-1">Mã đơn của bạn</p>
        <p class="h4 mb-1"><?= e($code) ?></p>
        <p class="mb-3"><?= badge($order['TrangThai']) ?> · Tổng tiền <strong><?= money((int) $order['TongTien']) ?></strong> <span class="text-muted small">(đã gồm phí giao)</span></p>
        <?php if ($transfer): ?>
        <div class="mb-3">
            <?= render_bank_transfer_box($code, (int) $order['TongTien'], $order['HanThanhToan'] ?? null) ?>
        </div>
        <?php else: ?>
        <p class="text-muted small">Bạn thanh toán bằng tiền mặt khi nhận hàng. Nhân viên sẽ liên hệ xác nhận đơn.</p>
        <?php endif; ?>
        <div class="d-flex gap-2 justify-content-center">
            <a class="btn btn-ink" href="<?= url('don-hang-chi-tiet.php?ma=' . (int) $order['MaDH']) ?>">Xem đơn hàng</a>
            <a class="btn btn-outline-ink" href="<?= url('san-pham.php') ?>">Tiếp tục mua sắm</a>
        </div>
    </div>
</div>
<?php page_end(); ?>
