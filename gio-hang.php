<?php
/** MH05 – Giỏ hàng: chỉnh số lượng, chọn sản phẩm muốn mua hoặc xóa, sang bước thanh toán. */
require_once __DIR__ . '/includes/bootstrap.php';
$me = auth_user();
if ($me !== null && $me['role'] !== 'KH') {
    flash_set('warning', 'Bạn đang đăng nhập bằng tài khoản nhân viên. Hãy dùng tài khoản khách hàng để mua hàng.');
    redirect(url('index.php'));
}
$uid   = $me !== null ? (int) $me['MaND'] : null;
$items = cart_items($uid);
$off      = cart_unselected_ids();      // sản phẩm khách đã bỏ tích (mặc định chọn tất cả)
$picked   = cart_pick($items);          // các dòng đang được chọn để mua
$selCount = count($picked);
$subtotal = 0;
$hasProblem = false;
foreach ($picked as $row) {             // tiền và lỗi chỉ tính trên các sản phẩm đã chọn
    $subtotal += $row['line'];
    if ($row['problem'] !== '') { $hasProblem = true; }
}
$canCheckout = $selCount > 0 && !$hasProblem;
page_begin('Giỏ hàng', ['Giỏ hàng' => null]);
?>
<div class="container">
    <?php page_title('Giỏ hàng', $me === null ? 'Bạn đang dùng giỏ hàng tạm; khi bấm Thanh toán hệ thống sẽ gộp vào tài khoản của bạn.' : ''); ?>
    <div class="panel text-center<?= $items ? ' d-none' : '' ?>" id="cartEmpty">
        <i class="bi bi-cart3" style="font-size:2.5rem"></i>
        <p class="mt-2 mb-3">Giỏ hàng của bạn đang trống.</p>
        <a class="btn btn-ink" href="<?= url('san-pham.php') ?>">Xem sản phẩm</a>
    </div>
    <?php if ($items): ?>
    <form action="<?= url('gio-hang-xu-ly.php') ?>" method="post" id="cartForm">
        <?= csrf_field() ?>
        <input type="hidden" name="action" value="cap-nhat">
        <input type="hidden" name="chon_gui" value="1">
        <!-- Nút mặc định khi nhấn Enter trong ô số lượng (tránh kích hoạt nút xóa đầu tiên) -->
        <button type="submit" class="visually-hidden" tabindex="-1" aria-hidden="true">Cập nhật</button>
        <div class="visually-hidden" id="cartStatus" role="status" aria-live="polite"></div>
        <div class="row g-4">
            <div class="col-lg-8">
                <div class="alert alert-warning small<?= $hasProblem ? '' : ' d-none' ?>" id="cartProblemAlert" role="alert">Một số sản phẩm đã chọn không đặt hàng được (xem ghi chú đỏ bên dưới). Hãy chỉnh số lượng, bỏ tích hoặc xóa chúng khỏi giỏ để thanh toán.</div>
                <div class="cart-toolbar d-flex justify-content-between align-items-center gap-2 mb-2">
                    <div class="form-check mb-0">
                        <input class="form-check-input" type="checkbox" id="cartSelectAll" data-cart-select-all<?= $selCount === count($items) ? ' checked' : '' ?>>
                        <label class="form-check-label" for="cartSelectAll">Chọn tất cả (<span id="cartItemCount"><?= count($items) ?></span>)</label>
                    </div>
                    <button type="submit" name="xoa_chon" value="1" class="btn btn-sm btn-outline-danger" id="cartRemoveSelected" data-cart-remove-selected<?= $selCount === 0 ? ' disabled' : '' ?>><i class="bi bi-trash"></i> Xóa mục đã chọn</button>
                </div>
                <div class="panel p-0 table-responsive">
                    <table class="table cart-table mb-0">
                        <thead><tr><th class="cart-col-select"><span class="visually-hidden">Chọn mua</span></th><th>Sản phẩm</th><th class="text-end">Đơn giá</th><th class="text-center">Số lượng</th><th class="text-end">Thành tiền</th><th></th></tr></thead>
                        <tbody>
                            <?php foreach ($items as $row): $p = $row['product']; ?>
                            <tr data-cart-row="<?= (int) $p['id'] ?>">
                                <td class="cart-col-select"><input class="form-check-input" type="checkbox" name="chon[]" value="<?= (int) $p['id'] ?>" data-cart-select aria-label="Chọn mua <?= e($p['name']) ?>"<?= in_array((int) $p['id'], $off, true) ? '' : ' checked' ?>></td>
                                <td>
                                    <div class="d-flex align-items-center gap-3">
                                        <img class="cart-item-img" src="<?= e($p['image']) ?>" alt="">
                                        <div>
                                            <a class="fw-semibold" href="<?= url('san-pham-chi-tiet.php?id=' . $p['id']) ?>"><?= e($p['name']) ?></a>
                                            <div class="small text-muted">Mã hàng: <?= e($p['code']) ?></div>
                                            <div class="small text-danger cart-line-problem<?= $row['problem'] !== '' ? '' : ' d-none' ?>"><?= e($row['problem']) ?></div>
                                        </div>
                                    </div>
                                </td>
                                <td class="text-end"><?= money($p['price']) ?></td>
                                <td class="text-center"><div class="qty-input"><button type="button" class="btn" aria-label="Giảm">−</button><input type="text" inputmode="numeric" name="so_luong[<?= $p['id'] ?>]" value="<?= (int) $row['qty'] ?>" data-max="<?= max(1, (int) $p['stock']) ?>" aria-label="Số lượng <?= e($p['name']) ?>"><button type="button" class="btn" aria-label="Tăng">+</button></div></td>
                                <td class="text-end fw-semibold cart-line-total"><?= money($row['line']) ?></td>
                                <td class="text-end"><button class="btn btn-icon" type="submit" name="xoa" value="<?= $p['id'] ?>" data-cart-remove="<?= $p['id'] ?>" data-product-name="<?= e($p['name']) ?>" title="Xóa khỏi giỏ" aria-label="Xóa <?= e($p['name']) ?> khỏi giỏ"><i class="bi bi-trash"></i></button></td>
                            </tr>
                            <?php endforeach; ?>
                        </tbody>
                    </table>
                </div>
                <div class="d-flex justify-content-between align-items-center mt-3">
                    <a href="<?= url('san-pham.php') ?>"><i class="bi bi-arrow-left"></i> Tiếp tục xem sản phẩm</a>
                    <noscript><button class="btn btn-outline-ink" type="submit" id="cartUpdateBtn">Cập nhật giỏ hàng</button></noscript>
                </div>
            </div>
            <div class="col-lg-4">
                <div class="panel summary-box">
                    <h2 class="panel-title">Tóm tắt đơn hàng</h2>
                    <div class="summary-row"><span>Tạm tính (<span id="cartSelCount"><?= $selCount ?></span> sản phẩm đã chọn)</span><span id="cartSubtotal"><?= money($subtotal) ?></span></div>
                    <div class="summary-row"><span>Phí giao hàng</span><span><?= money((int) SHIPPING_FEE) ?></span></div>
                    <div class="summary-row total"><span>Tổng cộng</span><span class="price" id="cartGrandTotal"><?= money($selCount > 0 ? $subtotal + (int) SHIPPING_FEE : 0) ?></span></div>
                    <a class="btn btn-accent w-100 mt-3<?= $canCheckout ? '' : ' disabled' ?>" id="cartCheckoutBtn" href="<?= url('thanh-toan.php') ?>"<?= $canCheckout ? '' : ' aria-disabled="true" tabindex="-1"' ?> data-checkout><?= $me === null ? 'Đăng nhập & Thanh toán' : 'Thanh toán' ?></a>
                    <p class="small text-muted mt-3 mb-0">Chỉ các sản phẩm được tích chọn mới được thanh toán, sản phẩm còn lại vẫn giữ trong giỏ. Sản phẩm “Liên hệ báo giá” không thêm vào giỏ được, hãy dùng <a href="<?= url('bao-gia.php') ?>">yêu cầu báo giá</a>.</p>
                </div>
            </div>
        </div>
    </form>
    <?php endif; ?>
</div>
<?php page_end(); ?>
