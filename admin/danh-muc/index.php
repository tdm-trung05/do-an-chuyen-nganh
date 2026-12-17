<?php
/** Quản lý danh mục (hai cấp): bảng hiển thị sạch sẽ, sửa qua hộp thoại tránh mất thay đổi khi sửa nhầm nhiều dòng. */
require_once __DIR__ . '/../../includes/bootstrap.php';
admin_guard('danh-muc');

if (is_post()) {
    if (!csrf_verify()) {
        flash_set('danger', 'Phiên làm việc đã hết hạn. Vui lòng thử lại.');
    } else {
        $id  = (int) (admin_int($_POST['id'] ?? '') ?? 0);
        $act = (string) ($_POST['hanh-dong'] ?? '');
        if ($act === 'cap-nhat' || $act === 'doi-ten') {
            $res = admin_category_update($id, (string) ($_POST['ten'] ?? ''), (int) (admin_int($_POST['cha'] ?? '') ?? 0));
        } elseif ($act === 'xoa') {
            $res = admin_category_delete($id);
        } else {
            $res = admin_category_add((string) ($_POST['ten'] ?? ''), (int) (admin_int($_POST['cha'] ?? '') ?? 0));
        }
        flash_set($res['ok'] ? 'success' : 'danger', $res['msg']);
    }
    redirect(aurl('danh-muc/index.php'));
}

$cats  = admin_categories();
$roots = array_filter($cats, static fn($c) => $c['MaDMCha'] === null);
admin_begin('Danh mục', 'danh-muc', 'Nhóm sản phẩm, có thể chia thành danh mục con (tối đa hai cấp).', '<button class="btn btn-accent" type="button" data-bs-toggle="modal" data-bs-target="#catModal" data-mode="add"><i class="bi bi-plus-lg"></i> Thêm danh mục</button>');

$rows = [];
foreach ($cats as $c) {
    $id      = (int) $c['MaDM'];
    $parentId = $c['MaDMCha'] === null ? 0 : (int) $c['MaDMCha'];
    $nameHtml = $c['Cha'] ? '<span class="text-muted ms-3">↳</span> ' . e($c['TenDM']) : '<strong>' . e($c['TenDM']) . '</strong>';
    $actions  = '<div class="d-inline-flex gap-1">'
        . '<button class="btn btn-sm btn-outline-ink" type="button" data-bs-toggle="modal" data-bs-target="#catModal" data-mode="edit" data-id="' . $id . '" data-name="' . e($c['TenDM']) . '" data-parent="' . $parentId . '"><i class="bi bi-pencil"></i> Sửa</button>'
        . '<form method="post" class="d-inline" data-confirm="Xóa danh mục ' . e($c['TenDM']) . '?">' . csrf_field()
        . '<input type="hidden" name="hanh-dong" value="xoa"><input type="hidden" name="id" value="' . $id . '">'
        . '<button class="btn btn-sm btn-outline-danger" type="submit"' . ((int) $c['Dem'] > 0 ? ' title="Danh mục đang có sản phẩm"' : '') . '><i class="bi bi-trash"></i></button></form>'
        . '</div>';
    $rows[] = [$id, raw($nameHtml), $c['Cha'] ?: '— (Danh mục gốc)', (int) $c['Dem'], raw($actions)];
}
?>
<section class="card-box"><?php data_table(['ID', 'Tên danh mục', 'Danh mục cha', 'Số sản phẩm', 'Thao tác'], $rows, ['right' => [3, 4]]); ?></section>

<div class="modal fade" id="catModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog">
        <form method="post" class="modal-content">
            <?= csrf_field() ?>
            <input type="hidden" name="hanh-dong" id="catAct" value="them">
            <input type="hidden" name="id" id="catId" value="0">
            <div class="modal-header"><h5 class="modal-title" id="catModalTitle">Thêm danh mục</h5><button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Đóng"></button></div>
            <div class="modal-body">
                <div class="mb-3"><label class="form-label" for="catName">Tên danh mục</label><input id="catName" name="ten" class="form-control" type="text" maxlength="100" required></div>
                <div>
                    <label class="form-label" for="catParent">Danh mục cha</label>
                    <select id="catParent" name="cha" class="form-select">
                        <option value="0">Không có (danh mục gốc)</option>
                        <?php foreach ($roots as $r): ?><option value="<?= (int) $r['MaDM'] ?>"><?= e($r['TenDM']) ?></option><?php endforeach; ?>
                    </select>
                </div>
            </div>
            <div class="modal-footer"><button class="btn btn-outline-ink" type="button" data-bs-dismiss="modal">Hủy</button><button class="btn btn-ink" type="submit">Lưu</button></div>
        </form>
    </div>
</div>
<script>
(function () {
  var m = document.getElementById('catModal');
  if (!m) return;
  m.addEventListener('show.bs.modal', function (ev) {
    var b = ev.relatedTarget;
    var edit = b && b.getAttribute('data-mode') === 'edit';
    var id = edit ? (b.getAttribute('data-id') || '0') : '0';
    document.getElementById('catModalTitle').textContent = edit ? 'Sửa danh mục' : 'Thêm danh mục';
    document.getElementById('catAct').value = edit ? 'cap-nhat' : 'them';
    document.getElementById('catId').value = id;
    document.getElementById('catName').value = edit ? (b.getAttribute('data-name') || '') : '';
    var sel = document.getElementById('catParent');
    Array.prototype.forEach.call(sel.options, function (opt) { opt.disabled = edit && opt.value === id; });
    sel.value = edit ? (b.getAttribute('data-parent') || '0') : '0';
  });
})();
</script>
<?php admin_end(); ?>
