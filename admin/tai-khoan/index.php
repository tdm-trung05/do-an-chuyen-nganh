<?php
/** MH16 – Tài khoản và phân quyền: bảng gọn gàng, thao tác đổi vai trò / đặt lại mật khẩu mở hộp thoại riêng (tránh rối bảng và tránh trình duyệt tự điền nhầm mật khẩu). */
require_once __DIR__ . '/../../includes/bootstrap.php';
$me = admin_guard('tai-khoan');

if (is_post()) {
    if (!csrf_verify()) {
        flash_set('danger', 'Phiên làm việc đã hết hạn. Vui lòng thử lại.');
    } else {
        $id = (int) (admin_int($_POST['id'] ?? '') ?? 0);
        switch ($_POST['hanh-dong'] ?? 'khoa') {
            case 'tao':
                $res = admin_user_create((string) ($_POST['ho-ten'] ?? ''), (string) ($_POST['email'] ?? ''), (string) ($_POST['sdt'] ?? ''), (string) ($_POST['vai-tro'] ?? ''), (string) ($_POST['mat-khau'] ?? ''));
                break;
            case 'doi-vai-tro':
                $res = admin_user_set_role($id, (string) ($_POST['vai-tro'] ?? ''), (int) $me['MaND']);
                break;
            case 'dat-lai-mk':
                $res = admin_user_reset_password($id, (string) ($_POST['mat-khau'] ?? ''));
                break;
            default:
                $res = admin_user_toggle($id, (int) $me['MaND']);
        }
        flash_set($res['ok'] ? 'success' : 'danger', $res['msg']);
    }
    redirect(request_uri());
}

$q     = trim((string) ($_GET['q'] ?? ''));
$roles = admin_role_names();
$role  = (string) ($_GET['tt'] ?? '');
$role  = in_array($role, $roles, true) ? $role : '';
$list  = admin_users($q, $role, max(1, (int) ($_GET['trang'] ?? 1)));

admin_begin('Tài khoản, phân quyền', 'tai-khoan', 'Tạo tài khoản, đổi vai trò, đặt lại mật khẩu, khóa hoặc mở khóa.',
    '<button class="btn btn-accent" type="button" data-bs-toggle="modal" data-bs-target="#createUserModal"><i class="bi bi-person-plus"></i> Tạo tài khoản</button>');

$rows = [];
foreach ($list['rows'] as $u) {
    $active = (int) $u['TrangThai'] === 1;
    $mid    = (int) $u['MaND'];
    if ($mid === (int) $me['MaND']) {
        $action = '<span class="text-muted small me-2">Đang đăng nhập</span>'
                . '<a class="btn btn-sm btn-outline-ink" href="' . e(aurl('ho-so.php')) . '"><i class="bi bi-key"></i> Hồ sơ &amp; đổi MK</a>';
    } else {
        $action = '<div class="d-inline-flex flex-wrap gap-1 justify-content-end">'
            . '<button type="button" class="btn btn-sm btn-outline-ink" data-bs-toggle="modal" data-bs-target="#roleModal" data-uid="' . $mid . '" data-uname="' . e($u['HoTen']) . '" data-urole="' . e($u['TenVT']) . '">Đổi vai trò</button>'
            . '<button type="button" class="btn btn-sm btn-outline-ink" data-bs-toggle="modal" data-bs-target="#resetPwModal" data-uid="' . $mid . '" data-uname="' . e($u['HoTen']) . '">Đặt lại MK</button>'
            . '<form method="post" class="d-inline" data-confirm="' . ($active ? 'Khóa' : 'Mở khóa') . ' tài khoản ' . e($u['HoTen']) . '?">' . csrf_field()
            . '<input type="hidden" name="id" value="' . $mid . '"><button class="btn btn-sm ' . ($active ? 'btn-outline-danger' : 'btn-outline-success') . '" type="submit">' . ($active ? 'Khóa' : 'Mở khóa') . '</button></form>'
            . '</div>';
    }
    $rows[] = [$u['HoTen'], $u['Email'], $u['TenVT'], raw(badge($active ? 'Hoạt động' : 'Bị khóa')), raw($action)];
}
$perms = [
    ['Xem sản phẩm, tìm kiếm', 1, 1, 1, 1], ['Đặt hàng, yêu thích, báo giá, bảo hành', 1, 0, 0, 0],
    ['Xử lý đơn, báo giá, bảo hành', 0, 1, 0, 1], ['Nhập kho, kiểm kê', 0, 0, 1, 1],
    ['Quản lý hàng hóa, tin tức', 0, 0, 0, 1], ['Tài khoản, phân quyền', 0, 0, 0, 1],
    ['Báo cáo BB01–02 (doanh thu, bán chạy)', 0, 0, 0, 1], ['Báo cáo BB03–04 (tồn kho, phiếu nhập)', 0, 0, 1, 1],
    ['Báo cáo BB05–07 (đơn hàng, bảo hành, báo giá)', 0, 1, 0, 1],
];
?>
<section class="card-box mb-3">
    <?php admin_filter_form('Tìm theo tên hoặc email', $q, $roles, $role); ?>
    <?php if (!$rows): ?>
    <div class="body text-center text-muted py-4">Không có tài khoản nào khớp bộ lọc.</div>
    <?php else: ?>
    <?php data_table(['Họ tên', 'Email', 'Vai trò', 'Trạng thái', 'Thao tác'], $rows, ['right' => [4]]); ?>
    <?php endif; ?>
    <div class="card-foot d-flex justify-content-between align-items-center flex-wrap gap-2">
        <small class="text-muted"><?= (int) $list['total'] ?> tài khoản</small>
        <?php pagination($list['page'], $list['pages']); ?>
    </div>
</section>

<section class="card-box">
    <div class="head"><h2>Bảng quyền theo vai trò</h2></div>
    <div class="table-responsive"><table class="table align-middle mb-0 data-table perm-table">
        <thead><tr><th>Chức năng</th><th>Khách hàng</th><th>Nhân viên bán hàng</th><th>Thủ kho</th><th>Quản trị viên</th></tr></thead>
        <tbody><?php foreach ($perms as $p): ?><tr><td><?= e($p[0]) ?></td><?php for ($i = 1; $i <= 4; $i++): ?><td><i class="bi <?= $p[$i] ? 'bi-check-circle-fill text-success' : 'bi-dash text-muted' ?>"></i></td><?php endfor; ?></tr><?php endforeach; ?></tbody>
    </table></div>
</section>

<!-- Modal Tạo tài khoản mới -->
<div class="modal fade" id="createUserModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog">
        <form method="post" class="modal-content">
            <?= csrf_field() ?><input type="hidden" name="hanh-dong" value="tao">
            <div class="modal-header"><h5 class="modal-title">Tạo tài khoản mới</h5><button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Đóng"></button></div>
            <div class="modal-body row g-3">
                <div class="col-12"><label class="form-label" for="tk-ten">Họ và tên</label><input id="tk-ten" name="ho-ten" class="form-control" maxlength="100" required></div>
                <div class="col-md-7"><label class="form-label" for="tk-email">Email</label><input id="tk-email" name="email" type="email" class="form-control" maxlength="100" required></div>
                <div class="col-md-5"><label class="form-label" for="tk-sdt">Số điện thoại</label><input id="tk-sdt" name="sdt" type="tel" class="form-control" maxlength="15" required></div>
                <div class="col-md-6"><label class="form-label" for="tk-vt">Vai trò</label><select id="tk-vt" name="vai-tro" class="form-select"><?php foreach ($roles as $r): ?><option><?= e($r) ?></option><?php endforeach; ?></select></div>
                <div class="col-md-6"><label class="form-label" for="tk-mk">Mật khẩu (từ 8 ký tự)</label><input id="tk-mk" name="mat-khau" type="password" class="form-control" minlength="8" maxlength="72" autocomplete="new-password" required></div>
            </div>
            <div class="modal-footer"><button class="btn btn-outline-ink" type="button" data-bs-dismiss="modal">Hủy</button><button class="btn btn-ink" type="submit">Tạo tài khoản</button></div>
        </form>
    </div>
</div>

<!-- Modal Đổi vai trò -->
<div class="modal fade" id="roleModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-sm">
        <form method="post" class="modal-content">
            <?= csrf_field() ?><input type="hidden" name="hanh-dong" value="doi-vai-tro"><input type="hidden" name="id" id="roleUid">
            <div class="modal-header"><h5 class="modal-title">Đổi vai trò</h5><button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Đóng"></button></div>
            <div class="modal-body">
                <p class="small text-muted mb-2">Tài khoản: <strong id="roleUname"></strong></p>
                <label class="form-label" for="roleSelect">Vai trò mới</label>
                <select id="roleSelect" name="vai-tro" class="form-select"><?php foreach ($roles as $r): ?><option value="<?= e($r) ?>"><?= e($r) ?></option><?php endforeach; ?></select>
            </div>
            <div class="modal-footer"><button class="btn btn-outline-ink" type="button" data-bs-dismiss="modal">Hủy</button><button class="btn btn-ink" type="submit">Lưu vai trò</button></div>
        </form>
    </div>
</div>

<!-- Modal Đặt lại mật khẩu -->
<div class="modal fade" id="resetPwModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-sm">
        <form method="post" class="modal-content">
            <?= csrf_field() ?><input type="hidden" name="hanh-dong" value="dat-lai-mk"><input type="hidden" name="id" id="pwUid">
            <div class="modal-header"><h5 class="modal-title">Đặt lại mật khẩu</h5><button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Đóng"></button></div>
            <div class="modal-body">
                <p class="small text-muted mb-2">Tài khoản: <strong id="pwUname"></strong></p>
                <label class="form-label" for="pwNew">Mật khẩu mới (từ 8 ký tự)</label>
                <input id="pwNew" type="password" name="mat-khau" class="form-control" minlength="8" maxlength="72" autocomplete="new-password" required>
            </div>
            <div class="modal-footer"><button class="btn btn-outline-ink" type="button" data-bs-dismiss="modal">Hủy</button><button class="btn btn-ink" type="submit">Đặt lại</button></div>
        </form>
    </div>
</div>

<script>
(function () {
  var roleModal = document.getElementById('roleModal');
  if (roleModal) {
    roleModal.addEventListener('show.bs.modal', function (ev) {
      var b = ev.relatedTarget;
      if (!b) return;
      document.getElementById('roleUid').value = b.getAttribute('data-uid') || '';
      document.getElementById('roleUname').textContent = b.getAttribute('data-uname') || '';
      document.getElementById('roleSelect').value = b.getAttribute('data-urole') || '';
    });
  }
  var pwModal = document.getElementById('resetPwModal');
  if (pwModal) {
    pwModal.addEventListener('show.bs.modal', function (ev) {
      var b = ev.relatedTarget;
      if (!b) return;
      document.getElementById('pwUid').value = b.getAttribute('data-uid') || '';
      document.getElementById('pwUname').textContent = b.getAttribute('data-uname') || '';
      document.getElementById('pwNew').value = '';
    });
  }
})();
</script>
<?php admin_end(); ?>
