<?php
/** Liên hệ: hotline, Zalo, email, địa chỉ, biểu mẫu. */
require_once __DIR__ . '/includes/bootstrap.php';

$errors = [];
$old = ['ht' => '', 'dt' => '', 'em' => '', 'nd' => ''];
$u = auth_user();
if ($u) {
    $old['ht'] = (string) ($u['HoTen'] ?? '');
    $old['em'] = (string) ($u['Email'] ?? '');
    $old['dt'] = (string) ($u['SoDienThoai'] ?? '');
}
if (is_post()) {
    foreach ($old as $k => $_) {
        $old[$k] = trim((string) ($_POST[$k] ?? ''));
    }
    if (!csrf_verify()) {
        $errors['_'] = 'Phiên làm việc đã hết hạn. Vui lòng thử lại.';
    } else {
        $r = contact_send($u ? (int) $u['MaND'] : null, $old['ht'], $old['dt'], $old['em'], $old['nd']);
        if ($r['ok']) {
            flash_set('success', 'Đã gửi tin nhắn. Chúng tôi sẽ phản hồi qua email hoặc điện thoại sớm nhất.');
            redirect(url('lien-he.php'));
        }
        $errors = $r['errors'];
    }
}
page_begin('Liên hệ', ['Liên hệ' => null], 'lien-he');
?>
<div class="container">
    <?php page_title('Liên hệ', 'Gọi hotline, nhắn Zalo hoặc gửi biểu mẫu bên dưới.'); ?>
    <div class="row g-4">
        <div class="col-lg-5">
            <section class="panel">
                <h2 class="panel-title">Thông tin liên hệ</h2>
                <ul class="list-unstyled mb-0">
                    <li class="mb-2"><i class="bi bi-telephone"></i> Hotline: <strong><?= e(SITE_HOTLINE) ?></strong></li>
                    <?php if (SITE_SUPPORT !== ''): ?><li class="mb-2"><i class="bi bi-wrench-adjustable"></i> Hỗ trợ kỹ thuật: <strong><?= e(SITE_SUPPORT) ?></strong></li><?php endif; ?>
                    <?php if (SITE_ZALO !== ''): ?><li class="mb-2"><i class="bi bi-chat-dots"></i> Zalo: <strong><?= e(SITE_ZALO) ?></strong></li><?php endif; ?>
                    <li class="mb-2"><i class="bi bi-envelope"></i> <?= e(SITE_EMAIL) ?></li>
                    <li><i class="bi bi-geo-alt"></i> <?= e(SITE_ADDRESS) ?></li>
                </ul>
            </section>
            <section class="panel mt-3">
                <h2 class="panel-title"><i class="bi bi-geo-alt-fill text-danger"></i> Cửa hàng &amp; Giờ làm việc</h2>
                <p class="small mb-2"><strong><?= e(SITE_NAME) ?></strong> – <?= e(SITE_ADDRESS) ?></p>
                <p class="small text-muted mb-3"><i class="bi bi-clock"></i> Thứ Hai – Thứ Bảy: 08:00 – 18:00 (Chủ Nhật nghỉ)</p>
                <a class="btn btn-outline-ink btn-sm w-100" href="https://www.google.com/maps/search/?api=1&amp;query=<?= rawurlencode(SITE_NAME . ' ' . SITE_ADDRESS) ?>" target="_blank" rel="noopener noreferrer"><i class="bi bi-map"></i> Mở chỉ đường trên Google Maps</a>
            </section>
        </div>
        <div class="col-lg-7">
            <section class="panel">
                <h2 class="panel-title">Gửi tin nhắn</h2>
                <?= error_summary($errors, ['ht' => 'ht', 'dt' => 'dt', 'em' => 'em', 'nd' => 'nd']) ?>
                <form action="<?= url('lien-he.php') ?>" method="post" class="row g-3" novalidate>
                    <?= csrf_field() ?>
                    <p class="col-12 small text-muted mb-0">Ô có dấu <span class="req" aria-hidden="true">*</span> là bắt buộc.</p>
                    <div class="col-md-6"><label class="form-label" for="ht">Họ và tên<span class="req" aria-hidden="true"> *</span></label><input id="ht" name="ht" class="<?= field_class($errors, 'ht') ?>" type="text" maxlength="100" value="<?= e($old['ht']) ?>" autocomplete="name" required<?= field_attrs($errors, 'ht') ?>><?= field_error($errors, 'ht') ?></div>
                    <div class="col-md-6"><label class="form-label" for="dt">Số điện thoại</label><input id="dt" name="dt" class="<?= field_class($errors, 'dt') ?>" type="tel" maxlength="15" value="<?= e($old['dt']) ?>" autocomplete="tel"<?= field_attrs($errors, 'dt') ?>><?= field_error($errors, 'dt') ?></div>
                    <div class="col-12"><label class="form-label" for="em">Email<span class="req" aria-hidden="true"> *</span></label><input id="em" name="em" class="<?= field_class($errors, 'em') ?>" type="email" maxlength="150" value="<?= e($old['em']) ?>" autocomplete="email" required<?= field_attrs($errors, 'em') ?>><?= field_error($errors, 'em') ?></div>
                    <div class="col-12"><label class="form-label" for="nd">Nội dung<span class="req" aria-hidden="true"> *</span></label><textarea id="nd" name="nd" class="<?= field_class($errors, 'nd') ?>" rows="5" maxlength="1000" required<?= field_attrs($errors, 'nd') ?>><?= e($old['nd']) ?></textarea><?= field_error($errors, 'nd') ?></div>
                    <div class="col-12"><button class="btn btn-ink" type="submit">Gửi tin nhắn</button></div>
                </form>
            </section>
        </div>
    </div>
</div>
<?php page_end(); ?>
