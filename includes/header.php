<?php
/**
 * Đầu trang khách hàng: thanh tiện ích, logo, ô tìm theo tên/mã hàng (giữ lại từ khóa đang tìm),
 * yêu thích – báo giá – giỏ hàng – tài khoản, menu danh mục nhiều tầng (bấm thẳng vào danh mục cha được, mở mega-menu khi rê chuột hoặc bấm mũi tên),
 * và menu điện thoại đầy đủ danh mục con, dòng sản phẩm, tra cứu đơn & bảo hành.
 */
$cartCount     = cart_count();
$wishCount     = count(wish_ids());
$navCategories = shop_categories();
$navSeries     = shop_series();
$searchKeyword = trim((string) ($_GET['q'] ?? ''));
$navCatId = (int) ($GLOBALS['navCategoryId'] ?? 0);
$navIsCur = static function (array $c) use ($navCatId): bool {
    return $navCatId > 0 && ($navCatId === (int) $c['id'] || in_array($navCatId, array_map('intval', array_column($c['children'], 'id')), true));
};
?>
<header class="site-header">
    <div class="utility-bar d-none d-md-block">
        <div class="container d-flex justify-content-between align-items-center">
            <div class="d-flex gap-4">
                <span><i class="bi bi-telephone"></i> Hotline: <strong><?= e(SITE_HOTLINE) ?></strong></span>
                <?php if (SITE_ZALO !== ''): ?><span><i class="bi bi-chat-dots"></i> Zalo: <?= e(SITE_ZALO) ?></span><?php endif; ?>
                <span><i class="bi bi-envelope"></i> <?= e(SITE_EMAIL) ?></span>
            </div>
            <div class="d-flex gap-4">
                <a href="<?= url('don-hang.php') ?>"><i class="bi bi-truck"></i> Tra cứu đơn hàng</a>
                <a href="<?= url('bao-hanh.php') ?>"><i class="bi bi-patch-check"></i> Bảo hành – đổi trả</a>
                <a href="<?= url('chinh-sach.php') ?>">Chính sách</a>
            </div>
        </div>
    </div>

    <div class="main-bar">
        <div class="container d-flex align-items-center gap-3">
            <button class="btn btn-icon d-lg-none" type="button" data-bs-toggle="offcanvas" data-bs-target="#mobileNav" aria-label="Mở menu">
                <i class="bi bi-list fs-4"></i>
            </button>

            <a class="brand" href="<?= url('index.php') ?>" aria-label="<?= e(SITE_NAME) ?> – trang chủ">
                <img src="<?= asset('images/logo.svg') ?>" width="40" height="40" alt="">
                <span class="brand-text"><strong><?= e(SITE_NAME) ?></strong><small><?= e(SITE_TAGLINE) ?></small></span>
            </a>

            <form class="search-form flex-grow-1 d-none d-md-flex" action="<?= url('san-pham.php') ?>" method="get" role="search">
                <i class="bi bi-search"></i>
                <input type="search" name="q" value="<?= e($searchKeyword) ?>" class="form-control" placeholder="Tìm theo tên hoặc mã hàng, ví dụ 282434-C" aria-label="Tìm sản phẩm">
                <button class="btn btn-accent" type="submit">Tìm</button>
            </form>

            <nav class="header-actions ms-auto" aria-label="Tiện ích">
                <a class="action" href="<?= url('yeu-thich.php') ?>" title="Yêu thích" data-label="Yêu thích" aria-label="Yêu thích<?= $wishCount > 0 ? ' (' . (int) $wishCount . ')' : '' ?>">
                    <i class="bi bi-heart"></i><span class="count wish-count"<?= $wishCount > 0 ? '' : ' hidden' ?>><?= (int) $wishCount ?></span><span class="label d-none d-xl-block">Yêu thích</span>
                </a>
                <a class="action d-none d-sm-flex" href="<?= url('bao-gia.php') ?>" title="Yêu cầu báo giá" aria-label="Yêu cầu báo giá">
                    <i class="bi bi-file-earmark-text"></i><span class="label d-none d-xl-block">Báo giá</span>
                </a>
                <a class="action" href="<?= url('gio-hang.php') ?>" title="Giỏ hàng" data-label="Giỏ hàng" aria-label="Giỏ hàng<?= $cartCount > 0 ? ' (' . (int) $cartCount . ')' : '' ?>">
                    <i class="bi bi-cart3"></i><span class="count cart-count"<?= $cartCount > 0 ? '' : ' hidden' ?>><?= (int) $cartCount ?></span><span class="label d-none d-xl-block">Giỏ hàng</span>
                </a>
                <?php $hdrUser = auth_user(); ?>
                <div class="dropdown">
                    <a class="action" href="#" role="button" data-bs-toggle="dropdown" aria-expanded="false" aria-label="<?= $hdrUser ? e($hdrUser['HoTen']) : 'Tài khoản' ?>">
                        <i class="bi bi-person-circle"></i><span class="label d-none d-xl-block"><?= $hdrUser ? e(mb_strimwidth($hdrUser['HoTen'], 0, 14, '…', 'UTF-8')) : 'Tài khoản' ?></span>
                    </a>
                    <ul class="dropdown-menu dropdown-menu-end">
                        <?php if ($hdrUser === null): ?>
                        <li><a class="dropdown-item" href="<?= url('dang-nhap.php') ?>">Đăng nhập</a></li>
                        <li><a class="dropdown-item" href="<?= url('dang-ky.php') ?>">Đăng ký</a></li>
                        <?php else: ?>
                        <li><span class="dropdown-item-text lh-sm"><strong><?= e($hdrUser['HoTen']) ?></strong><br><small class="text-muted"><?= e($hdrUser['Email']) ?></small></span></li>
                        <li><hr class="dropdown-divider"></li>
                        <?php if ($hdrUser['role'] === 'KH'): ?>
                        <li><a class="dropdown-item" href="<?= url('tai-khoan.php') ?>">Thông tin cá nhân</a></li>
                        <li><a class="dropdown-item" href="<?= url('don-hang.php') ?>">Đơn hàng của tôi</a></li>
                        <li><a class="dropdown-item" href="<?= url('bao-gia.php#da-nhan') ?>">Báo giá đã nhận</a></li>
                        <li><a class="dropdown-item" href="<?= url('bao-hanh.php') ?>">Bảo hành, đổi trả</a></li>
                        <?php else: ?>
                        <li><a class="dropdown-item" href="<?= aurl('index.php') ?>">Vào khu quản trị</a></li>
                        <li><a class="dropdown-item" href="<?= aurl('ho-so.php') ?>">Hồ sơ &amp; đổi mật khẩu</a></li>
                        <?php endif; ?>
                        <li><hr class="dropdown-divider"></li>
                        <li>
                            <form method="post" action="<?= url('dang-xuat.php') ?>">
                                <?= csrf_field() ?>
                                <button class="dropdown-item" type="submit"><i class="bi bi-box-arrow-right"></i> Đăng xuất</button>
                            </form>
                        </li>
                        <?php endif; ?>
                    </ul>
                </div>
            </nav>
        </div>
    </div>

    <!-- Ô tìm kiếm trên điện thoại: luôn hiện và giữ lại từ khóa đang tìm -->
    <div class="mobile-search d-md-none">
        <div class="container">
            <form class="search-form" action="<?= url('san-pham.php') ?>" method="get" role="search">
                <i class="bi bi-search"></i>
                <input type="search" name="q" value="<?= e($searchKeyword) ?>" class="form-control" placeholder="Tên hoặc mã hàng" aria-label="Tìm sản phẩm">
                <button class="btn btn-accent" type="submit">Tìm</button>
            </form>
        </div>
    </div>

    <!-- Menu danh mục nhiều tầng -->
    <nav class="category-nav d-none d-lg-block" aria-label="Danh mục sản phẩm">
        <div class="container">
            <ul class="nav">
                <?php foreach ($navCategories as $c):
                    $catSeries = $c['series'] ?? [];
                    $isMega    = (bool) ($catSeries || $c['children']);
                    $curCls    = $navIsCur($c) ? ' active' : '';
                    $curAttr   = $curCls !== '' ? ' aria-current="page"' : '';
                ?>
                <?php if ($isMega): ?>
                <li class="nav-item dropdown mega d-flex align-items-center">
                    <a class="nav-link pe-1<?= $curCls ?>"<?= $curAttr ?> href="<?= url('san-pham.php?danh-muc=' . $c['id']) ?>"><?= e($c['name']) ?></a>
                    <button type="button" class="nav-link ps-1 pe-2 dropdown-toggle dropdown-toggle-split border-0 bg-transparent<?= $curCls ?>" data-bs-toggle="dropdown" data-bs-auto-close="outside" aria-expanded="false" aria-label="Mở danh mục con của <?= e($c['name']) ?>"></button>
                    <div class="dropdown-menu mega-menu">
                        <a class="mega-all" href="<?= url('san-pham.php?danh-muc=' . $c['id']) ?>">Xem tất cả <?= e($c['name']) ?> (<?= (int) $c['count'] ?>)</a>
                        <div class="row g-4">
                            <?php if ($c['children']): ?>
                            <div class="col-md-6">
                                <h6>Phân loại</h6>
                                <ul class="list-unstyled mb-0">
                                    <?php foreach ($c['children'] as $ch): ?>
                                    <li><a href="<?= url('san-pham.php?danh-muc=' . $ch['id']) ?>"><?= e($ch['name']) ?> <span class="text-muted small">(<?= (int) $ch['count'] ?>)</span></a></li>
                                    <?php endforeach; ?>
                                </ul>
                            </div>
                            <?php endif; ?>
                            <?php if ($catSeries): ?>
                            <div class="col-md-6">
                                <h6>Dòng sản phẩm</h6>
                                <ul class="list-unstyled mb-0">
                                    <?php foreach ($catSeries as $s): ?>
                                    <li><a href="<?= url('san-pham.php?danh-muc=' . $c['id'] . '&dong[]=' . (int) $s['id']) ?>"><?= e($s['name']) ?></a></li>
                                    <?php endforeach; ?>
                                </ul>
                            </div>
                            <?php endif; ?>
                        </div>
                    </div>
                </li>
                <?php else: ?>
                <li class="nav-item"><a class="nav-link<?= $curCls ?>"<?= $curAttr ?> href="<?= url('san-pham.php?danh-muc=' . $c['id']) ?>"><?= e($c['name']) ?></a></li>
                <?php endif; ?>
                <?php endforeach; ?>
                <li class="nav-item"><a class="nav-link<?= is_active($navKey ?? '', 'bao-gia') ?>" href="<?= url('bao-gia.php') ?>">Yêu cầu báo giá</a></li>
                <li class="nav-item"><a class="nav-link<?= is_active($navKey ?? '', 'tin-tuc') ?>" href="<?= url('tin-tuc.php') ?>">Tin tức</a></li>
                <li class="nav-item"><a class="nav-link<?= is_active($navKey ?? '', 'gioi-thieu') ?>" href="<?= url('gioi-thieu.php') ?>">Giới thiệu</a></li>
                <li class="nav-item"><a class="nav-link<?= is_active($navKey ?? '', 'lien-he') ?>" href="<?= url('lien-he.php') ?>">Liên hệ</a></li>
            </ul>
        </div>
    </nav>

    <!-- Menu trên điện thoại: đầy đủ danh mục con, dòng sản phẩm và tiện ích tra cứu -->
    <div class="offcanvas offcanvas-start" tabindex="-1" id="mobileNav" aria-labelledby="mobileNavLabel">
        <div class="offcanvas-header border-bottom">
            <h5 class="offcanvas-title" id="mobileNavLabel"><?= e(SITE_NAME) ?></h5>
            <button type="button" class="btn-close" data-bs-dismiss="offcanvas" aria-label="Đóng"></button>
        </div>
        <div class="offcanvas-body">
            <div class="small fw-bold text-uppercase text-muted mb-1">Danh mục sản phẩm</div>
            <ul class="list-unstyled mobile-menu mb-3">
                <li><a href="<?= url('san-pham.php') ?>"><i class="bi bi-grid"></i> Tất cả sản phẩm</a></li>
                <?php foreach ($navCategories as $c): ?>
                <li>
                    <a href="<?= url('san-pham.php?danh-muc=' . $c['id']) ?>"><i class="bi <?= e($c['icon']) ?>"></i> <?= e($c['name']) ?> <span class="ms-auto small text-muted">(<?= (int) $c['count'] ?>)</span></a>
                    <?php if ($c['children']): ?>
                    <ul class="list-unstyled ps-4 pb-2 border-bottom">
                        <?php foreach ($c['children'] as $ch): ?>
                        <li><a class="py-1 border-0 small text-muted" href="<?= url('san-pham.php?danh-muc=' . $ch['id']) ?>">› <?= e($ch['name']) ?> (<?= (int) $ch['count'] ?>)</a></li>
                        <?php endforeach; ?>
                    </ul>
                    <?php endif; ?>
                </li>
                <?php endforeach; ?>
            </ul>

            <?php if ($navSeries): ?>
            <div class="small fw-bold text-uppercase text-muted mb-2">Dòng sản phẩm</div>
            <div class="mb-3">
                <?php foreach ($navSeries as $s): ?>
                <a class="series-chip py-1 px-2 small" href="<?= url('san-pham.php?dong[]=' . (int) $s['id']) ?>"><?= e($s['name']) ?></a>
                <?php endforeach; ?>
            </div>
            <?php endif; ?>

            <div class="small fw-bold text-uppercase text-muted mb-1">Dịch vụ &amp; Hỗ trợ</div>
            <ul class="list-unstyled mobile-menu mb-0">
                <li><a href="<?= url('bao-gia.php') ?>"><i class="bi bi-file-earmark-text"></i> Yêu cầu báo giá</a></li>
                <li><a href="<?= url('don-hang.php') ?>"><i class="bi bi-truck"></i> Tra cứu đơn hàng</a></li>
                <li><a href="<?= url('bao-hanh.php') ?>"><i class="bi bi-patch-check"></i> Bảo hành – đổi trả</a></li>
                <li><a href="<?= url('yeu-thich.php') ?>"><i class="bi bi-heart"></i> Sản phẩm yêu thích</a></li>
                <li><a href="<?= url('tin-tuc.php') ?>"><i class="bi bi-newspaper"></i> Tin tức</a></li>
                <li><a href="<?= url('chinh-sach.php') ?>"><i class="bi bi-shield-check"></i> Chính sách mua hàng</a></li>
                <li><a href="<?= url('gioi-thieu.php') ?>"><i class="bi bi-info-circle"></i> Giới thiệu</a></li>
                <li><a href="<?= url('lien-he.php') ?>"><i class="bi bi-geo-alt"></i> Liên hệ (<?= e(SITE_HOTLINE) ?>)</a></li>
                <li><a href="<?= $hdrUser === null ? url('dang-nhap.php') : ($hdrUser['role'] === 'KH' ? url('tai-khoan.php') : aurl('index.php')) ?>"><i class="bi bi-person-circle"></i> <?= $hdrUser === null ? 'Đăng nhập / Đăng ký' : e($hdrUser['HoTen']) ?></a></li>
            </ul>
        </div>
    </div>
</header>
