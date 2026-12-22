<?php
/** MH11 – Thêm / sửa sản phẩm: đổi danh mục nạp thông số tức thời không mất tệp ảnh, xem trước ảnh tải lên, quản lý/xóa ảnh phụ. */
require_once __DIR__ . '/../../includes/bootstrap.php';
admin_guard('san-pham');

$id = (int) (admin_int($_GET['ma'] ?? '') ?? 0);
$p  = $id > 0 ? admin_product($id) : null;
if ($id > 0 && $p === null) {
    flash_set('danger', 'Không tìm thấy sản phẩm.');
    redirect(aurl('san-pham/index.php'));
}
$cats   = admin_categories();
$series = admin_series_list();

$old = [
    'ma'   => $p ? (string) $p['MaHang'] : '',
    'ten'  => $p ? (string) $p['TenSP'] : '',
    'dm'   => $p ? (int) $p['MaDM'] : (int) (admin_int($_GET['dm'] ?? '') ?? ($cats[0]['MaDM'] ?? 0)),
    'dong' => $p ? (int) ($p['MaDong'] ?? 0) : 0,
    'mota' => $p ? (string) ($p['MoTa'] ?? '') : '',
    'gia'  => $p && $p['GiaNiemYet'] !== null ? (string) (int) $p['GiaNiemYet'] : '',
    'gb'   => $p && $p['GiaBan'] !== null ? (string) (int) $p['GiaBan'] : '',
    'bg'   => $p ? (int) $p['LienHeBaoGia'] === 1 : false,
    'bh'   => $p ? (string) (int) $p['ThoiGianBH'] : '12',
    'tt'   => $p ? (string) $p['TinhTrangKD'] : 'Đang kinh doanh',
    'hien' => $p ? (int) $p['TrangThai'] === 1 : true,
    'xx'   => $p ? (string) ($p['XuatXu'] ?? '') : '',
    'nam'  => $p ? (string) ($p['NamRaMat'] ?? '') : '',
    'pk'   => $p ? (string) ($p['PhuKien'] ?? '') : '',
    'vid'  => $p ? (string) ($p['VideoUrl'] ?? '') : '',
    'mtn'  => $p ? (string) ($p['MoTaNgan'] ?? '') : '',
    'htbh' => $p ? (string) ($p['HinhThucBH'] ?? '') : '',
    'cshm' => $p ? (string) ($p['ChinhSachHauMai'] ?? '') : '',
    'ts'   => [],
];

if (is_post()) {
    if (!$_POST && (int) ($_SERVER['CONTENT_LENGTH'] ?? 0) > 0) {
        flash_set('danger', 'Dữ liệu gửi lên quá lớn (ảnh tối đa 2 MB). Hãy chọn ảnh nhỏ hơn.');
        redirect(request_uri());
    }
    if (!csrf_verify()) {
        flash_set('danger', 'Phiên làm việc đã hết hạn. Vui lòng thử lại.');
        redirect(request_uri());
    }
    $act = (string) ($_POST['hanh-dong'] ?? 'luu');
    if ($id > 0 && ($act === 'anh-chinh' || $act === 'xoa-anh')) {
        $haId = (int) (admin_int($_POST['ma-ha'] ?? '') ?? 0);
        $res  = $act === 'anh-chinh' ? admin_product_image_set_primary($id, $haId) : admin_product_image_delete($id, $haId);
        flash_set($res['ok'] ? 'success' : 'danger', $res['msg']);
        redirect(aurl('san-pham/form.php?ma=' . $id));
    }

    $old = [
        'ma'   => trim((string) ($_POST['ma'] ?? '')),
        'ten'  => trim((string) ($_POST['ten'] ?? '')),
        'dm'   => (int) (admin_int($_POST['dm'] ?? '') ?? 0),
        'dong' => (int) (admin_int($_POST['dong'] ?? '') ?? 0),
        'mota' => trim((string) ($_POST['mota'] ?? '')),
        'gia'  => trim((string) ($_POST['gia'] ?? '')),
        'gb'   => trim((string) ($_POST['gb'] ?? '')),
        'bg'   => isset($_POST['bg']),
        'bh'   => trim((string) ($_POST['bh'] ?? '')),
        'tt'   => (string) ($_POST['tt'] ?? 'Đang kinh doanh'),
        'hien' => isset($_POST['hien']),
        'xx'   => trim((string) ($_POST['xx'] ?? '')),
        'nam'  => trim((string) ($_POST['nam'] ?? '')),
        'pk'   => trim((string) ($_POST['pk'] ?? '')),
        'vid'  => trim((string) ($_POST['vid'] ?? '')),
        'mtn'  => trim((string) ($_POST['mtn'] ?? '')),
        'htbh' => trim((string) ($_POST['htbh'] ?? '')),
        'cshm' => trim((string) ($_POST['cshm'] ?? '')),
        'ts'   => is_array($_POST['ts'] ?? null) ? $_POST['ts'] : [],
    ];
    if ($act === 'luu') {
        $res = admin_product_save($id, $old, $_FILES['anh'] ?? null);
        if ($res['ok']) {
            flash_set('success', $res['msg']);
            redirect(aurl('san-pham/form.php?ma=' . $res['id']));
        }
        flash_set('danger', $res['msg']);
    }
}

$dm    = (int) $old['dm'];
$specs = $dm > 0 ? admin_specs_for($dm, $id) : [];
foreach ($specs as &$sp) {
    if (isset($old['ts'][$sp['MaTS']]) && is_scalar($old['ts'][$sp['MaTS']])) {
        $sp['GiaTri'] = (string) $old['ts'][$sp['MaTS']];
    }
}
unset($sp);

// Bản đồ toàn bộ loại thông số theo danh mục để JS chuyển tức thời không cần reload trang (không làm mất tệp ảnh vừa chọn)
$allSpecMap = [];
foreach (db_all('SELECT t.MaTS, t.TenTS, t.DonVi, t.MaDM, c.GiaTri FROM THONGSO t LEFT JOIN CT_THONGSO c ON c.MaTS = t.MaTS AND c.MaSP = ? ORDER BY t.MaTS', [$id]) as $row) {
    $tsId = (int) $row['MaTS'];
    $val  = isset($old['ts'][$tsId]) && is_scalar($old['ts'][$tsId]) ? (string) $old['ts'][$tsId] : (string) ($row['GiaTri'] ?? '');
    $allSpecMap[(int) $row['MaDM']][] = [
        'id'    => $tsId,
        'label' => $row['TenTS'] . ($row['DonVi'] ? ' (' . $row['DonVi'] . ')' : ''),
        'val'   => $val,
    ];
}
$gallery = admin_product_images($id);

admin_begin($p ? 'Sản phẩm ' . $p['MaHang'] : 'Thêm sản phẩm', 'san-pham', 'Mã hàng của nhà sản xuất, ví dụ 282434-C. Sản phẩm mới có tồn kho 0, hãy lập phiếu nhập để có hàng bán.');
?>
<form method="post" enctype="multipart/form-data" id="productForm" novalidate>
<?= csrf_field() ?>
<input type="hidden" name="hanh-dong" id="hanhDong" value="luu">
<div class="row g-3">
    <div class="col-lg-8">
        <section class="card-box mb-3"><div class="head"><h2>Thông tin chung</h2></div><div class="body row g-3">
            <div class="col-md-4"><label class="form-label" for="ma">Mã hàng <span class="req">*</span></label><input id="ma" name="ma" class="form-control" type="text" maxlength="50" required value="<?= e($old['ma']) ?>"></div>
            <div class="col-md-8"><label class="form-label" for="ten">Tên sản phẩm <span class="req">*</span></label><input id="ten" name="ten" class="form-control" type="text" maxlength="200" required value="<?= e($old['ten']) ?>"></div>
            <div class="col-md-6"><label class="form-label" for="dm">Danh mục</label>
                <select id="dm" name="dm" class="form-select">
                    <?php foreach ($cats as $c): ?><option value="<?= (int) $c['MaDM'] ?>"<?= (int) $c['MaDM'] === $dm ? ' selected' : '' ?>><?= e(($c['Cha'] ? $c['Cha'] . ' › ' : '') . $c['TenDM']) ?></option><?php endforeach; ?>
                </select>
                <div class="form-text">Bộ thông số bên dưới tự động cập nhật theo danh mục mà không tải lại trang.</div></div>
            <div class="col-md-6"><label class="form-label" for="dong">Dòng sản phẩm</label>
                <select id="dong" name="dong" class="form-select"><option value="0">Không có</option><?php foreach ($series as $s): ?><option value="<?= (int) $s['MaDong'] ?>"<?= (int) $old['dong'] === (int) $s['MaDong'] ? ' selected' : '' ?>><?= e($s['TenDong']) ?></option><?php endforeach; ?></select></div>
            <div class="col-12"><label class="form-label" for="mtn">Mô tả ngắn</label><input id="mtn" name="mtn" class="form-control" type="text" maxlength="500" value="<?= e($old['mtn']) ?>"></div>
            <div class="col-12"><label class="form-label" for="mota">Mô tả chi tiết</label><textarea id="mota" name="mota" class="form-control" rows="5"><?= e($old['mota']) ?></textarea></div>
        </div></section>
        <section class="card-box mb-3"><div class="head"><h2>Thông tin bổ sung</h2><small class="text-muted">Không bắt buộc</small></div><div class="body row g-3">
            <div class="col-md-8"><label class="form-label" for="xx">Xuất xứ</label><input id="xx" name="xx" class="form-control" type="text" maxlength="150" value="<?= e($old['xx']) ?>"></div>
            <div class="col-md-4"><label class="form-label" for="nam">Năm ra mắt</label><input id="nam" name="nam" class="form-control" type="text" inputmode="numeric" maxlength="4" value="<?= e($old['nam']) ?>"></div>
            <div class="col-12"><label class="form-label" for="pk">Phụ kiện đi kèm</label><input id="pk" name="pk" class="form-control" type="text" maxlength="1000" value="<?= e($old['pk']) ?>"></div>
            <div class="col-12"><label class="form-label" for="vid">Đường dẫn video giới thiệu</label><input id="vid" name="vid" class="form-control" type="url" maxlength="255" placeholder="https://" value="<?= e($old['vid']) ?>"></div>
            <div class="col-12"><label class="form-label" for="htbh">Hình thức bảo hành</label><input id="htbh" name="htbh" class="form-control" type="text" maxlength="100" value="<?= e($old['htbh']) ?>"></div>
            <div class="col-12"><label class="form-label" for="cshm">Chính sách hậu mãi</label><textarea id="cshm" name="cshm" class="form-control" rows="3" maxlength="2000"><?= e($old['cshm']) ?></textarea></div>
        </div></section>
        <section class="card-box mb-3"><div class="head"><h2>Thông số kỹ thuật</h2><small class="text-muted">Để trống thông số nào thì không hiện ở trang sản phẩm</small></div><div class="body" id="specContainer">
            <?php if (!$specs): ?><p class="text-muted mb-0" id="specEmptyMsg">Danh mục này chưa có loại thông số nào.</p><?php endif; ?>
            <div class="row g-3" id="specFields">
                <?php foreach ($specs as $sp): ?>
                <div class="col-md-6"><label class="form-label" for="ts<?= (int) $sp['MaTS'] ?>"><?= e($sp['TenTS'] . ($sp['DonVi'] ? ' (' . $sp['DonVi'] . ')' : '')) ?></label><input id="ts<?= (int) $sp['MaTS'] ?>" name="ts[<?= (int) $sp['MaTS'] ?>]" class="form-control" type="text" maxlength="100" value="<?= e((string) ($sp['GiaTri'] ?? '')) ?>"></div>
                <?php endforeach; ?>
            </div>
        </div></section>
    </div>
    <div class="col-lg-4">
        <section class="card-box mb-3"><div class="head"><h2>Hình ảnh sản phẩm</h2></div><div class="body">
            <?php if ($gallery): ?>
            <div class="row g-2 mb-3">
                <?php foreach ($gallery as $img): $isMain = (int) $img['LaAnhChinh'] === 1; ?>
                <div class="col-6">
                    <div class="border rounded p-2 text-center h-100 d-flex flex-column justify-content-between<?= $isMain ? ' border-dark' : '' ?>">
                        <div>
                            <img class="img-fluid rounded mb-1" src="<?= e(product_image($img['DuongDan'])) ?>" alt="" style="max-height:110px;object-fit:contain">
                            <?php if ($isMain): ?><div><span class="badge text-bg-dark">Ảnh chính</span></div><?php endif; ?>
                        </div>
                        <div class="d-flex justify-content-center gap-1 mt-2">
                            <?php if (!$isMain): ?>
                            <button type="submit" form="imgActionForm" class="btn btn-sm btn-outline-ink py-0 px-2" onclick="document.getElementById('imgAct').value='anh-chinh';document.getElementById('imgId').value='<?= (int) $img['MaHA'] ?>';" title="Đặt làm ảnh chính">Chính</button>
                            <?php endif; ?>
                            <button type="submit" form="imgActionForm" class="btn btn-sm btn-outline-danger py-0 px-2" onclick="if(!confirm('Xóa ảnh này khỏi sản phẩm?')) return false; document.getElementById('imgAct').value='xoa-anh';document.getElementById('imgId').value='<?= (int) $img['MaHA'] ?>';" title="Xóa ảnh"><i class="bi bi-trash"></i></button>
                        </div>
                    </div>
                </div>
                <?php endforeach; ?>
            </div>
            <?php endif; ?>
            <img id="uploadPreview" class="img-fluid rounded border mb-2 d-none" alt="Xem trước ảnh mới" style="max-height:160px">
            <label class="form-label" for="anh"><?= $gallery ? 'Tải thêm ảnh mới (sẽ làm ảnh chính)' : 'Chọn ảnh chính' ?></label>
            <input id="anh" name="anh" class="form-control" type="file" accept="image/jpeg,image/png,image/webp">
            <div class="form-text">JPG, PNG hoặc WebP, tối đa 2 MB, mỗi cạnh từ 100 đến 6000 điểm ảnh.</div>
        </div></section>
        <section class="card-box mb-3"><div class="head"><h2>Giá và bảo hành</h2></div><div class="body">
            <div class="form-check form-switch mb-3"><input class="form-check-input" type="checkbox" role="switch" id="bg" name="bg" value="1"<?= $old['bg'] ? ' checked' : '' ?>><label class="form-check-label" for="bg">Liên hệ báo giá (chưa niêm yết)</label></div>
            <div id="priceBox">
                <div class="mb-3"><label class="form-label" for="gia">Giá niêm yết (₫)</label><input id="gia" name="gia" class="form-control" type="text" inputmode="numeric" value="<?= e($old['gia']) ?>"></div>
                <div class="mb-3"><label class="form-label" for="gb">Giá bán (₫)</label><input id="gb" name="gb" class="form-control" type="text" inputmode="numeric" value="<?= e($old['gb']) ?>"><div class="form-text">Để trống thì bằng giá niêm yết; không được cao hơn giá niêm yết.</div></div>
            </div>
            <div class="mb-0"><label class="form-label" for="bh">Thời hạn bảo hành (tháng)</label><input id="bh" name="bh" class="form-control" type="text" inputmode="numeric" value="<?= e($old['bh']) ?>"></div>
        </div></section>
        <section class="card-box mb-3"><div class="head"><h2>Trạng thái</h2></div><div class="body">
            <div class="mb-3"><label class="form-label" for="tt">Tình trạng kinh doanh</label>
                <select id="tt" name="tt" class="form-select"><?php foreach (['Đang kinh doanh', 'Ngừng kinh doanh', 'Hàng sắp về'] as $t): ?><option<?= $old['tt'] === $t ? ' selected' : '' ?>><?= e($t) ?></option><?php endforeach; ?></select></div>
            <div class="form-check form-switch"><input class="form-check-input" type="checkbox" role="switch" id="hien" name="hien" value="1"<?= $old['hien'] ? ' checked' : '' ?>><label class="form-check-label" for="hien">Hiện trên website (tắt là ẩn sản phẩm)</label></div>
        </div></section>
    </div>
</div>
<button class="btn btn-ink" type="submit"><i class="bi bi-check-lg"></i> <?= $p ? 'Lưu thay đổi' : 'Thêm sản phẩm' ?></button>
<a class="btn btn-outline-ink" href="<?= e(aurl('san-pham/index.php')) ?>"><i class="bi bi-arrow-left"></i> Danh sách</a>
</form>
<?php if ($id > 0): ?>
<form id="imgActionForm" method="post">
    <?= csrf_field() ?>
    <input type="hidden" name="hanh-dong" id="imgAct" value="">
    <input type="hidden" name="ma-ha" id="imgId" value="">
</form>
<?php endif; ?>
<script>
(function () {
    var sw = document.getElementById('bg'), box = document.getElementById('priceBox');
    function syncPrice() { box.hidden = sw.checked; }
    sw.addEventListener('change', syncPrice);
    syncPrice();

    // Nạp thông số theo danh mục ngay trên trình duyệt, giữ các giá trị đã gõ và không làm mất ảnh đã chọn
    var specMap = <?= json_encode($allSpecMap, JSON_UNESCAPED_UNICODE | JSON_HEX_TAG | JSON_HEX_AMP | JSON_HEX_APOS | JSON_HEX_QUOT) ?>;
    var typedValues = {};
    var dmSel = document.getElementById('dm');
    var specFields = document.getElementById('specFields');
    var specContainer = document.getElementById('specContainer');
    function rememberCurrentSpecs() {
        if (!specFields) { return; }
        specFields.querySelectorAll('input[name^="ts["]').forEach(function (inp) {
            typedValues[inp.name] = inp.value;
        });
    }
    rememberCurrentSpecs();
    if (dmSel && specFields && specContainer) {
        dmSel.addEventListener('change', function () {
            rememberCurrentSpecs();
            var list = specMap[dmSel.value] || [];
            specFields.innerHTML = '';
            var emptyEl = document.getElementById('specEmptyMsg');
            if (!list.length) {
                if (!emptyEl) {
                    emptyEl = document.createElement('p');
                    emptyEl.id = 'specEmptyMsg';
                    emptyEl.className = 'text-muted mb-0';
                    emptyEl.textContent = 'Danh mục này chưa có loại thông số nào.';
                    specContainer.insertBefore(emptyEl, specFields);
                }
                return;
            }
            if (emptyEl) { emptyEl.remove(); }
            list.forEach(function (sp) {
                var col = document.createElement('div');
                col.className = 'col-md-6';
                var lbl = document.createElement('label');
                lbl.className = 'form-label';
                lbl.htmlFor = 'ts' + sp.id;
                lbl.textContent = sp.label;
                var inp = document.createElement('input');
                inp.id = 'ts' + sp.id;
                inp.name = 'ts[' + sp.id + ']';
                inp.className = 'form-control';
                inp.type = 'text';
                inp.maxLength = 100;
                inp.value = Object.prototype.hasOwnProperty.call(typedValues, inp.name) ? typedValues[inp.name] : sp.val;
                col.appendChild(lbl);
                col.appendChild(inp);
                specFields.appendChild(col);
            });
        });
    }

    // Xem trước ảnh ngay khi chọn tệp
    var fileInput = document.getElementById('anh');
    var preview = document.getElementById('uploadPreview');
    if (fileInput && preview) {
        fileInput.addEventListener('change', function () {
            var f = fileInput.files && fileInput.files[0];
            if (!f) { preview.classList.add('d-none'); return; }
            preview.src = URL.createObjectURL(f);
            preview.classList.remove('d-none');
        });
    }
})();
</script>
<?php admin_end(); ?>
