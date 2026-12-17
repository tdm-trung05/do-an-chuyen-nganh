<?php
/** Loại thông số theo danh mục (bảng THONGSO): hiển thị sạch sẽ, sửa qua hộp thoại tránh mất dữ liệu khi chỉnh nhiều dòng. */
require_once __DIR__ . '/../../includes/bootstrap.php';
admin_guard('thong-so');

if (is_post()) {
    if (!csrf_verify()) {
        flash_set('danger', 'Phiên làm việc đã hết hạn. Vui lòng thử lại.');
    } else {
        $id  = (int) (admin_int($_POST['id'] ?? '') ?? 0);
        $act = (string) ($_POST['hanh-dong'] ?? '');
        if ($act === 'cap-nhat') {
            $res = admin_spec_update($id, (string) ($_POST['ten'] ?? ''), (string) ($_POST['don-vi'] ?? ''), (string) ($_POST['nhom'] ?? ''));
        } elseif ($act === 'xoa') {
            $res = admin_spec_delete($id);
        } else {
            $res = admin_spec_add((int) (admin_int($_POST['dm'] ?? '') ?? 0), (string) ($_POST['ten'] ?? ''), (string) ($_POST['don-vi'] ?? ''), (string) ($_POST['nhom'] ?? ''));
        }
        flash_set($res['ok'] ? 'success' : 'danger', $res['msg']);
    }
    redirect(aurl('thong-so/index.php'));
}

admin_begin('Thông số', 'thong-so', 'Mỗi danh mục có bộ thông số riêng, giá trị lưu theo từng sản phẩm.');
$cats = admin_categories();
$rows = [];
foreach (admin_spec_types() as $t) {
    $id = (int) $t['MaTS'];
    $actions = '<div class="d-inline-flex gap-1">'
        . '<button class="btn btn-sm btn-outline-ink" type="button" data-bs-toggle="modal" data-bs-target="#specModal" data-id="' . $id . '" data-name="' . e($t['TenTS']) . '" data-unit="' . e((string) $t['DonVi']) . '" data-group="' . e((string) $t['NhomTS']) . '" data-cat="' . e($t['TenDM']) . '"><i class="bi bi-pencil"></i> Sửa</button>'
        . '<form method="post" class="d-inline" data-confirm="Xóa thông số ' . e($t['TenTS']) . '?">' . csrf_field()
        . '<input type="hidden" name="hanh-dong" value="xoa"><input type="hidden" name="id" value="' . $id . '">'
        . '<button class="btn btn-sm btn-outline-danger" type="submit"><i class="bi bi-trash"></i></button></form>'
        . '</div>';
    $rows[] = [$id, raw('<strong>' . e($t['TenTS']) . '</strong>'), $t['DonVi'] ?: '—', $t['NhomTS'] ?: '—', $t['TenDM'], (int) $t['Dem'], raw($actions)];
}
?>
<section class="card-box mb-3">
    <form method="post" class="table-toolbar flex-wrap">
        <?= csrf_field() ?>
        <select class="form-select" style="max-width:220px" name="dm" required aria-label="Danh mục áp dụng"><option value="">— Danh mục áp dụng —</option>
            <?php foreach ($cats as $c): ?><option value="<?= (int) $c['MaDM'] ?>"><?= e(($c['Cha'] ? $c['Cha'] . ' › ' : '') . $c['TenDM']) ?></option><?php endforeach; ?></select>
        <input class="form-control" style="max-width:200px" name="ten" maxlength="100" placeholder="Tên thông số" required aria-label="Tên thông số">
        <input class="form-control" style="max-width:100px" name="don-vi" maxlength="20" placeholder="Đơn vị" aria-label="Đơn vị">
        <input class="form-control" style="max-width:200px" name="nhom" maxlength="50" placeholder="Nhóm (không bắt buộc)" aria-label="Nhóm">
        <button class="btn btn-accent" type="submit"><i class="bi bi-plus-lg"></i> Thêm thông số</button>
    </form>
</section>
<section class="card-box"><?php data_table(['ID', 'Tên thông số', 'Đơn vị', 'Nhóm thông số', 'Danh mục áp dụng', 'SP đã nhập', 'Thao tác'], $rows, ['right' => [5, 6]]); ?></section>

<div class="modal fade" id="specModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog">
        <form method="post" class="modal-content">
            <?= csrf_field() ?>
            <input type="hidden" name="hanh-dong" value="cap-nhat">
            <input type="hidden" name="id" id="specId">
            <div class="modal-header"><h5 class="modal-title">Sửa loại thông số</h5><button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Đóng"></button></div>
            <div class="modal-body row g-3">
                <div class="col-12 small text-muted">Danh mục áp dụng: <strong id="specCat"></strong></div>
                <div class="col-md-8"><label class="form-label" for="specName">Tên thông số</label><input id="specName" name="ten" class="form-control" maxlength="100" required></div>
                <div class="col-md-4"><label class="form-label" for="specUnit">Đơn vị</label><input id="specUnit" name="don-vi" class="form-control" maxlength="20"></div>
                <div class="col-12"><label class="form-label" for="specGroup">Nhóm thông số</label><input id="specGroup" name="nhom" class="form-control" maxlength="50"></div>
            </div>
            <div class="modal-footer"><button class="btn btn-outline-ink" type="button" data-bs-dismiss="modal">Hủy</button><button class="btn btn-ink" type="submit">Lưu thay đổi</button></div>
        </form>
    </div>
</div>
<script>
(function () {
  var m = document.getElementById('specModal');
  if (!m) return;
  m.addEventListener('show.bs.modal', function (ev) {
    var b = ev.relatedTarget;
    if (!b) return;
    document.getElementById('specId').value = b.getAttribute('data-id') || '';
    document.getElementById('specName').value = b.getAttribute('data-name') || '';
    document.getElementById('specUnit').value = b.getAttribute('data-unit') || '';
    document.getElementById('specGroup').value = b.getAttribute('data-group') || '';
    document.getElementById('specCat').textContent = b.getAttribute('data-cat') || '';
  });
})();
</script>
<?php admin_end(); ?>
