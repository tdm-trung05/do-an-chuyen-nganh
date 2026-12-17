<?php
/**
 * Bộ lọc danh sách sản phẩm: danh mục (giữ lại các bộ lọc khác đang chọn), dòng, khoảng giá, tình trạng.
 */
function filter_sidebar(array $f = []): void
{
    $cats    = shop_categories();
    $series  = shop_series();
    $curCat  = (int) ($f['danh-muc'] ?? 0);
    $selDong = int_list($f['dong'] ?? []);
    [$bMin, $bMax, $bStep] = shop_price_bounds();                       // khoảng giá của cửa hàng, dùng cho thanh trượt
    $curFrom = max($bMin, min($bMax, parse_price_input($f['gia_tu'] ?? '') ?? $bMin));   // khoảng đang lọc
    $curTo   = max($bMin, min($bMax, parse_price_input($f['gia_den'] ?? '') ?? $bMax));
    // Tạo liên kết chọn danh mục nhưng vẫn giữ từ khóa, dòng sản phẩm, khoảng giá, tình trạng, sắp xếp đang chọn
    $catHref = static function (int $catId) use ($f): string {
        $q = [];
        if (!empty($f['q'])) { $q['q'] = (string) $f['q']; }
        if ($catId > 0) { $q['danh-muc'] = $catId; }
        $dong = int_list($f['dong'] ?? []);
        if ($dong) { $q['dong'] = $dong; }
        if (($f['gia_tu'] ?? '') !== '') { $q['gia_tu'] = (string) $f['gia_tu']; }
        if (($f['gia_den'] ?? '') !== '') { $q['gia_den'] = (string) $f['gia_den']; }
        if (!empty($f['con_hang'])) { $q['con_hang'] = 1; }
        if (!empty($f['bao_gia'])) { $q['bao_gia'] = 1; }
        if (!empty($f['sort']) && $f['sort'] !== 'moi') { $q['sort'] = (string) $f['sort']; }
        return url('san-pham.php' . ($q ? '?' . http_build_query($q) : ''));
    };
    ?>
    <aside class="filter-panel" aria-label="Bộ lọc sản phẩm">
        <form action="<?= url('san-pham.php') ?>" method="get">
            <?php if (!empty($f['q'])): ?><input type="hidden" name="q" value="<?= e((string) $f['q']) ?>"><?php endif; ?>
            <?php if (!empty($f['sort'])): ?><input type="hidden" name="sort" value="<?= e((string) $f['sort']) ?>"><?php endif; ?>
            <section class="filter-group">
                <h6>Danh mục</h6>
                <ul class="list-unstyled mb-0">
                    <li><a href="<?= e($catHref(0)) ?>"<?= $curCat === 0 ? ' class="fw-bold"' : '' ?>>Tất cả</a></li>
                    <?php foreach ($cats as $c): ?>
                    <li>
                        <a href="<?= e($catHref((int) $c['id'])) ?>"<?= $curCat === $c['id'] ? ' class="fw-bold"' : '' ?>><?= e($c['name']) ?> <span class="text-muted">(<?= (int) $c['count'] ?>)</span></a>
                        <?php if ($c['children'] && ($curCat === $c['id'] || in_array($curCat, array_column($c['children'], 'id'), true))): ?>
                        <ul class="list-unstyled ms-3">
                            <?php foreach ($c['children'] as $ch): ?>
                            <li><a href="<?= e($catHref((int) $ch['id'])) ?>"<?= $curCat === $ch['id'] ? ' class="fw-bold"' : '' ?>><?= e($ch['name']) ?> <span class="text-muted">(<?= (int) $ch['count'] ?>)</span></a></li>
                            <?php endforeach; ?>
                        </ul>
                        <?php endif; ?>
                    </li>
                    <?php endforeach; ?>
                </ul>
                <?php if ($curCat > 0): ?><input type="hidden" name="danh-muc" value="<?= $curCat ?>"><?php endif; ?>
            </section>
            <section class="filter-group">
                <h6>Dòng sản phẩm</h6>
                <?php foreach ($series as $s): ?>
                <div class="form-check"><input class="form-check-input" type="checkbox" name="dong[]" value="<?= (int) $s['id'] ?>" id="dong<?= (int) $s['id'] ?>"<?= in_array($s['id'], $selDong, true) ? ' checked' : '' ?>><label class="form-check-label" for="dong<?= (int) $s['id'] ?>"><?= e($s['name']) ?></label></div>
                <?php endforeach; ?>
            </section>
            <section class="filter-group">
                <h6>Khoảng giá (₫)</h6>
                <div class="price-slider mb-2" data-price-slider data-min="<?= $bMin ?>" data-max="<?= $bMax ?>" data-step="<?= $bStep ?>">
                    <div class="price-slider-label small mb-1" data-price-label aria-live="polite"></div>
                    <div class="price-slider-track">
                        <div class="price-slider-fill" data-price-fill></div>
                        <input type="range" data-price-from min="<?= $bMin ?>" max="<?= $bMax ?>" step="<?= $bStep ?>" value="<?= $curFrom ?>" aria-label="Giá thấp nhất">
                        <input type="range" data-price-to min="<?= $bMin ?>" max="<?= $bMax ?>" step="<?= $bStep ?>" value="<?= $curTo ?>" aria-label="Giá cao nhất">
                    </div>
                </div>
                <div class="d-flex align-items-center gap-2">
                    <input type="text" inputmode="numeric" class="form-control form-control-sm" name="gia_tu" placeholder="Từ (vd 45.000)" value="<?= e((string) ($f['gia_tu'] ?? '')) ?>" aria-label="Giá từ">
                    <span>–</span>
                    <input type="text" inputmode="numeric" class="form-control form-control-sm" name="gia_den" placeholder="Đến" value="<?= e((string) ($f['gia_den'] ?? '')) ?>" aria-label="Giá đến">
                </div>
            </section>
            <section class="filter-group">
                <h6>Tình trạng</h6>
                <div class="form-check"><input class="form-check-input" type="checkbox" name="con_hang" value="1" id="conHang"<?= !empty($f['con_hang']) ? ' checked' : '' ?>><label class="form-check-label" for="conHang">Chỉ hiện hàng còn</label></div>
                <div class="form-check"><input class="form-check-input" type="checkbox" name="bao_gia" value="1" id="baoGia"<?= !empty($f['bao_gia']) ? ' checked' : '' ?>><label class="form-check-label" for="baoGia">Sản phẩm cần báo giá</label></div>
            </section>
            <div class="d-grid gap-2">
                <button class="btn btn-ink" type="submit">Áp dụng bộ lọc</button>
                <a class="btn btn-link" href="<?= url('san-pham.php') ?>">Xóa toàn bộ lọc</a>
            </div>
        </form>
    </aside>
    <?php
}
