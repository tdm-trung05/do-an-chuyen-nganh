<?php
/** Quản lý dòng sản phẩm (Galion, Arteor, Mallia Senses...): hiển thị gọn gàng, đổi tên qua hộp thoại. */
require_once __DIR__ . '/../../includes/bootstrap.php';
admin_guard('dong-sp');

if (is_post()) {
    if (!csrf_verify()) {
        flash_set('danger', 'Phiên làm việc đã hết hạn. Vui lòng thử lại.');
    } else {
        $act = (string) ($_POST['hanh-dong'] ?? '');
        $sid = (int) (admin_int($_POST['id'] ?? '') ?? 0);
        if ($act === 'doi-ten') {
            $res = admin_series_rename($sid, (string) ($_POST['ten'] ?? ''));
        } elseif ($act === 'xoa') {
            $res = admin_series_delete($sid);
        } else {
            $res = admin_series_add((string) ($_POST['ten'] ?? ''));
        }
        flash_set($res['ok'] ? 'success' : 'danger', $res['msg']);
    }
    redirect(aurl('dong-san-pham/index.php'));
}

admin_begin('Dòng sản phẩm', 'dong-sp', 'Mỗi dòng có thể gắn catalogue riêng.');
$rows = [];
foreach (admin_series_list() as $s) {
    $sid = (int) $s['MaDong'];
    $actions = '<div class="d-inline-flex gap-1">'
        . '<button class="btn btn-sm btn-outline-ink" type="button" data-bs-toggle="modal" data-bs-target="#seriesModal" data-id="' . $sid . '" data-name="' . e($s['TenDong']) . '"><i class="bi bi-pencil"></i> Đổi tên</button>'
        . '<form method="post" class="d-inline" data-confirm="Xóa dòng sản phẩm ' . e($s['TenDong']) . '?">' . csrf_field()
        . '<input type="hidden" name="hanh-dong" value="xoa"><input type="hidden" name="id" value="' . $sid . '">'
        . '<button class="btn btn-sm btn-outline-danger" type="submit"><i class="bi bi-trash"></i></button></form>'
        . '</div>';
    $rows[] = [$sid, raw('<strong>' . e($s['TenDong']) . '</strong>'), (int) $s['Dem'], raw($actions)];
}
?>
<section class="card-box mb-3">
    <form method="post" class="table-toolbar">
        <?= csrf_field() ?>
        <input class="form-control" style="max-width:340px" type="text" name="ten" maxlength="100" placeholder="Tên dòng sản phẩm mới" aria-label="Tên dòng sản phẩm mới" required>
        <button class="btn btn-accent" type="submit"><i class="bi bi-plus-lg"></i> Thêm dòng sản phẩm</button>
    </form>
</section>
<section class="card-box"><?php data_table(['ID', 'Tên dòng sản phẩm', 'Số mã hàng', 'Thao tác'], $rows, ['right' => [2, 3]]); ?></section>

<div class="modal fade" id="seriesModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-sm">
        <form method="post" class="modal-content">
            <?= csrf_field() ?>
            <input type="hidden" name="hanh-dong" value="doi-ten">
            <input type="hidden" name="id" id="seriesId">
            <div class="modal-header"><h5 class="modal-title">Đổi tên dòng sản phẩm</h5><button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Đóng"></button></div>
            <div class="modal-body">
                <label class="form-label" for="seriesName">Tên dòng sản phẩm</label>
                <input id="seriesName" name="ten" class="form-control" type="text" maxlength="100" required>
            </div>
            <div class="modal-footer"><button class="btn btn-outline-ink" type="button" data-bs-dismiss="modal">Hủy</button><button class="btn btn-ink" type="submit">Lưu</button></div>
        </form>
    </div>
</div>
<script>
(function () {
  var m = document.getElementById('seriesModal');
  if (!m) return;
  m.addEventListener('show.bs.modal', function (ev) {
    var b = ev.relatedTarget;
    if (!b) return;
    document.getElementById('seriesId').value = b.getAttribute('data-id') || '';
    document.getElementById('seriesName').value = b.getAttribute('data-name') || '';
  });
})();
</script>
<?php admin_end(); ?>
