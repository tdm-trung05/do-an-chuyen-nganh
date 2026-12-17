<?php
/**
 * Social Contact Dock: cụm nút liên hệ nhanh cố định ở mép phải màn hình.
 * Gồm Gọi điện (hotline), Zalo, Messenger. Nút nào chưa cấu hình trong config/config.php thì tự ẩn.
 *   SITE_HOTLINE   -> tel:
 *   SITE_ZALO      -> https://zalo.me/<số>
 *   SITE_MESSENGER -> https://m.me/<tên người dùng hoặc ID trang>
 */

/** Chỉ giữ chữ số của số điện thoại; +84xxxxxxxxx đổi về 0xxxxxxxxx để dùng chung một định dạng. */
function dock_digits(string $raw): string
{
    $d = preg_replace('/[^\d+]/', '', $raw);
    if (strpos($d, '+84') === 0) {
        $d = '0' . substr($d, 3);
    }
    return preg_replace('/\D/', '', $d);
}

/** Các kênh liên hệ đang bật: [khóa, nhãn, đường dẫn, thuộc tính mở tab mới]. */
function contact_dock_items(): array
{
    $items = [];

    $tel = defined('SITE_HOTLINE') ? dock_digits((string) SITE_HOTLINE) : '';
    if ($tel !== '') {
        $items[] = ['phone', 'Gọi ' . SITE_HOTLINE, 'tel:' . $tel, false];
    }

    $zalo = defined('SITE_ZALO') ? dock_digits((string) SITE_ZALO) : '';
    if ($zalo !== '') {
        $items[] = ['zalo', 'Chat Zalo', 'https://zalo.me/' . $zalo, true];
    }

    $mess = defined('SITE_MESSENGER') ? trim((string) SITE_MESSENGER) : '';
    $mess = preg_replace('#^https?://(www\.)?(m\.me|messenger\.com/t|facebook\.com)/#i', '', $mess);
    $mess = trim((string) $mess, "/ \t");
    if ($mess !== '' && preg_match('/^[A-Za-z0-9.\-_]+$/', $mess)) {
        $items[] = ['messenger', 'Chat Messenger', 'https://m.me/' . $mess, true];
    }

    return $items;
}

/** In thanh liên hệ nhanh; không in gì nếu chưa có kênh nào. */
function contact_dock(): void
{
    $items = contact_dock_items();
    if (!$items) {
        return;
    }
    echo '<nav class="contact-dock" aria-label="Liên hệ nhanh">';
    foreach ($items as [$key, $label, $href, $blank]) {
        echo '<a class="dock-btn dock-' . e($key) . '" href="' . e($href) . '"'
           . ($blank ? ' target="_blank" rel="noopener noreferrer"' : '')
           . ' aria-label="' . e($label) . '">';
        if ($key === 'phone') {
            echo '<i class="bi bi-telephone-fill" aria-hidden="true"></i>';
        } elseif ($key === 'messenger') {
            echo '<i class="bi bi-messenger" aria-hidden="true"></i>';
        } else {
            echo '<svg class="dock-zalo-icon" viewBox="0 0 48 48" width="28" height="28" aria-hidden="true" focusable="false">'
               . '<path fill="#fff" d="M17 9h14c5.5 0 10 4.2 10 9.5v6C41 30.800 36.500 35 31 35H21l-8.500 5.500c-.7.4-1.500-.1-1.400-.9L11.600 33C8.900 31.200 7 28.300 7 25v-6.500C7 13.200 11.500 9 17 9z"/>'
               . '<text x="24" y="27" text-anchor="middle" font-family="Arial,Helvetica,sans-serif" font-size="11.500" font-weight="800" fill="#0068ff">Zalo</text>'
               . '</svg>';
        }
        echo '<span class="dock-label" aria-hidden="true">' . e($label) . '</span></a>';
    }
    echo '</nav>';
}
