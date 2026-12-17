<?php
/** Hồ sơ cá nhân và đổi mật khẩu cho mọi nhân viên (QT, BH, TK). */
require_once __DIR__ . '/../includes/bootstrap.php';
$me  = admin_guard('dashboard');
$uid = (int) $me['MaND'];

$errInfo = '';
$errPw   = '';
$old     = ['ho_ten' => (string) $me['HoTen'], 'sdt' => (string) ($me['SoDienThoai'] ?? '')];

if (is_post()) {
    if (!csrf_verify()) {
        flash_set('danger', 'Phiên làm việc đã hết hạn. Vui lòng thử lại.');
        redirect(aurl('ho-so.php'));
    }
    $act = (string) ($_POST['hanh-dong'] ?? '');
    if ($act === 'thong-tin') {
        $old['ho_ten'] = trim((string) ($_POST['ho_ten'] ?? ''));
        $old['sdt']    = trim((string) ($_POST['sdt'] ?? ''));
        $phone = normalize_phone($old['sdt']);
        if ($old['ho_ten'] === '' || mb_strlen($old['ho_ten'], 'UTF-8') > 100) {
            $errInfo = 'Họ và tên không được để trống và tối đa 100 ký tự.';
        } elseif ($phone === '') {
            $errInfo = 'Số điện thoại không hợp lệ (ví dụ 0901234567).';
        } else {
            db_exec('UPDATE NGUOIDUNG SET HoTen = ?, SoDienThoai = ? WHERE MaND = ?', [$old['ho_ten'], $phone, $uid]);
            auth_user(true);
            flash_set('success', 'Đã cập nhật thông tin hồ sơ.');
            redirect(aurl('ho-so.php'));
        }
    } elseif ($act === 'mat-khau') {
        $cur  = (string) ($_POST['mk0'] ?? '');
        $n1   = (string) ($_POST['mk1'] ?? '');
        $n2   = (string) ($_POST['mk2'] ?? '');
        $hash = (string) db_val('SELECT MatKhauBam FROM NGUOIDUNG WHERE MaND = ?', [$uid]);
        if (!password_verify($cur, $hash)) {
            $errPw = 'Mật khẩu hiện tại không đúng.';
        } elseif (strlen($n1) < 8 || strlen($n1) > 72) {
            $errPw = 'Mật khẩu mới phải dài từ 8 đến 72 ký tự.';
        } elseif ($n1 !== $n2) {
            $errPw = 'Mật khẩu nhập lại không khớp.';
        } else {
            db_exec('UPDATE NGUOIDUNG SET MatKhauBam = ? WHERE MaND = ?', [password_hash($n1, PASSWORD_DEFAULT), $uid]);
            session_regenerate_id(true);
            unset($_SESSION['pwf']);
            auth_user(true);
            flash_set('success', 'Đã đổi mật khẩu thành công.');
            redirect(aurl('ho-so.php'));
        }
    }
}

admin_begin('Hồ sơ cá nhân', 'dashboard', 'Cập nhật họ tên, số điện thoại và đổi mật khẩu tài khoản nhân viên.');
?>
<div class="row g-3">
    <div class="col-lg-6">
        <section class="card-box h-100">
            <div class="head"><h2>Thông tin tài khoản</h2><span class="badge text-bg-dark"><?= e($me['TenVT']) ?></span></div>
            <div class="body">
                <?php if ($errInfo !== ''): ?><div class="alert alert-danger small"><?= e($errInfo) ?></div><?php endif; ?>
                <form method="post" class="row g-3" novalidate>
                    <?= csrf_field() ?>
                    <input type="hidden" name="hanh-dong" value="thong-tin">
                    <div class="col-12">
                        <label class="form-label" for="hs-em">Email đăng nhập</label>
                        <input id="hs-em" class="form-control" type="email" value="<?= e($me['Email']) ?>" readonly>
                    </div>
                    <div class="col-md-7">
                        <label class="form-label" for="hs-ht">Họ và tên</label>
                        <input id="hs-ht" name="ho_ten" class="form-control" type="text" maxlength="100" value="<?= e($old['ho_ten']) ?>" required>
                    </div>
                    <div class="col-md-5">
                        <label class="form-label" for="hs-dt">Số điện thoại</label>
                        <input id="hs-dt" name="sdt" class="form-control" type="tel" maxlength="15" value="<?= e($old['sdt']) ?>" required>
                    </div>
                    <div class="col-12"><button class="btn btn-ink" type="submit">Lưu thông tin</button></div>
                </form>
            </div>
        </section>
    </div>
    <div class="col-lg-6">
        <section class="card-box h-100">
            <div class="head"><h2>Đổi mật khẩu</h2></div>
            <div class="body">
                <?php if ($errPw !== ''): ?><div class="alert alert-danger small"><?= e($errPw) ?></div><?php endif; ?>
                <form method="post" class="row g-3" novalidate>
                    <?= csrf_field() ?>
                    <input type="hidden" name="hanh-dong" value="mat-khau">
                    <div class="col-12">
                        <label class="form-label" for="hs-m0">Mật khẩu hiện tại</label>
                        <input id="hs-m0" name="mk0" class="form-control" type="password" autocomplete="current-password" required>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label" for="hs-m1">Mật khẩu mới (từ 8 ký tự)</label>
                        <input id="hs-m1" name="mk1" class="form-control" type="password" minlength="8" maxlength="72" autocomplete="new-password" required>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label" for="hs-m2">Nhập lại mật khẩu mới</label>
                        <input id="hs-m2" name="mk2" class="form-control" type="password" minlength="8" maxlength="72" autocomplete="new-password" required>
                    </div>
                    <div class="col-12"><button class="btn btn-outline-ink" type="submit">Đổi mật khẩu</button></div>
                </form>
            </div>
        </section>
    </div>
</div>
<?php admin_end(); ?>
