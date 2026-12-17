<?php
/**
 * Xử lý thao tác giỏ hàng và yêu thích (chỉ nhận POST + CSRF).
 *   action=them        id, so_luong      thêm vào giỏ (cộng dồn)
 *   action=cap-nhat    so_luong[id]=n    đặt lại số lượng nhiều dòng và ghi nhớ các dòng được tích chọn chon[] (trang giỏ hàng)
 *   action=xoa-chon    chon[]=id         xóa các dòng đang được tích chọn
 *   action=xoa         id                xóa một dòng (hoặc nút name="xoa" value="id")
 *   action=yeu-thich   id                bật/tắt yêu thích
 * Gọi bằng AJAX (header X-Requested-With: fetch) thì trả JSON; gọi bằng form thường thì chuyển hướng kèm thông báo.
 */
require_once __DIR__ . '/includes/bootstrap.php';
no_cache_headers();

$ajax = ($_SERVER['HTTP_X_REQUESTED_WITH'] ?? '') === 'fetch';

/** Kết thúc: JSON cho AJAX, chuyển hướng cho form thường. */
function cart_respond(bool $ajax, int $status, array $payload, string $fallback): void
{
    if ($ajax) {
        http_response_code($status);
        header('Content-Type: application/json; charset=utf-8');
        echo json_encode($payload, JSON_UNESCAPED_UNICODE);
        exit;
    }
    if (!empty($payload['msg'])) {
        flash_set(!empty($payload['ok']) ? 'success' : 'danger', $payload['msg']);
    }
    redirect($fallback);
}

/** Địa chỉ quay lại: chỉ nhận đường dẫn nội bộ của website (dùng lại safe_next trong includes/auth.php). */
function cart_back(string $default): string
{
    return safe_next($default);
}

if (!is_post()) {
    redirect(url('gio-hang.php'));
}
$back = cart_back(url('gio-hang.php'));

if (!csrf_verify()) {
    cart_respond($ajax, 419, ['ok' => false, 'msg' => 'Phiên làm việc đã hết hạn. Hãy tải lại trang rồi thử lại.'], $back);
}

$u = auth_user();
if ($u !== null && $u['role'] !== 'KH') {
    cart_respond($ajax, 403, ['ok' => false, 'msg' => 'Tài khoản nhân viên không dùng được giỏ hàng. Hãy đăng nhập bằng tài khoản khách hàng.'], $back);
}
$uid = $u !== null ? (int) $u['MaND'] : null;

$action = (string) ($_POST['action'] ?? '');
$id     = (int) ($_POST['id'] ?? 0);
if (isset($_POST['xoa'])) {          // nút xóa trong form giỏ hàng: <button name="xoa" value="mã">
    $action = 'xoa';
    $id     = (int) $_POST['xoa'];
} elseif (isset($_POST['xoa_chon'])) {   // nút "Xóa mục đã chọn" khi không có JavaScript
    $action = 'xoa-chon';
}

$result = ['ok' => false, 'msg' => 'Yêu cầu không hợp lệ.'];
switch ($action) {
    case 'them':
        $result = cart_add($uid, $id, (int) ($_POST['so_luong'] ?? 1));
        break;
    case 'cap-nhat':
        $qtys = $_POST['so_luong'] ?? [];
        $notes = [];
        $infoNotes = [];
        if (is_array($qtys)) {
            foreach ($qtys as $pid => $q) {
                $r = cart_set($uid, (int) $pid, (int) $q);
                if (!$r['ok']) {
                    $notes[] = $r['msg'];
                } elseif (strpos($r['msg'], 'giới hạn') !== false) {
                    $infoNotes[] = $r['msg'];
                }
            }
        }
        // Ghi nhớ sản phẩm nào đang tích chọn (form luôn gửi đủ so_luong[] của mọi dòng và chon[] của các dòng đã tích)
        if (isset($_POST['chon_gui']) && is_array($qtys)) {
            cart_save_selection(array_keys($qtys), (array) ($_POST['chon'] ?? []));
        }
        $msg = $infoNotes ? implode(' ', array_unique($infoNotes)) : 'Đã cập nhật giỏ hàng.';
        $result = $notes ? ['ok' => false, 'msg' => implode(' ', array_unique($notes))] : ['ok' => true, 'msg' => $msg];
        break;
    case 'xoa-chon':
        $ids = array_values(array_unique(array_filter(array_map('intval', (array) ($_POST['chon'] ?? [])), static fn($i) => $i > 0)));
        if (!$ids) {
            $result = ['ok' => false, 'msg' => 'Hãy tích chọn ít nhất một sản phẩm để xóa.'];
            break;
        }
        $removed = 0;
        foreach ($ids as $pid) {
            if (cart_remove($uid, $pid)['ok']) {
                $removed++;
            }
        }
        $result = ['ok' => $removed > 0, 'msg' => $removed > 0 ? 'Đã xóa ' . $removed . ' sản phẩm khỏi giỏ hàng.' : 'Không xóa được sản phẩm đã chọn.'];
        break;
    case 'xoa':
        $result = cart_remove($uid, $id);
        break;
    case 'yeu-thich':
        $r = wish_toggle($uid, $id);
        $result = ['ok' => $r['ok'], 'msg' => $r['msg'], 'added' => $r['added'], 'wishCount' => count(wish_ids(true))];
        break;
}

$result['count'] = cart_count(true);
if (in_array($action, ['cap-nhat', 'xoa', 'xoa-chon'], true)) {
    $items      = cart_items($uid);
    $off        = cart_unselected_ids();     // sản phẩm bỏ tích
    $subtotal   = 0;                          // chỉ tính các sản phẩm đang tích chọn
    $hasProblem = false;                      // chỉ xét lỗi của các sản phẩm đang tích chọn
    $selCount   = 0;
    $lines      = [];
    foreach ($items as $row) {
        $pid      = (int) $row['product']['id'];
        $selected = !in_array($pid, $off, true);
        if ($selected) {
            $selCount++;
            $subtotal += $row['line'];
            if ($row['problem'] !== '') {
                $hasProblem = true;
            }
        }
        $lines[$pid] = [
            'qty'      => (int) $row['qty'],
            'line_fmt' => money($row['line']),
            'problem'  => $row['problem'],
            'selected' => $selected,
        ];
    }
    $result['cart'] = [
        'empty'        => empty($items),
        'items'        => $lines,
        'selCount'     => $selCount,
        'subtotal_fmt' => money($subtotal),
        'total_fmt'    => money($selCount > 0 ? $subtotal + (int) SHIPPING_FEE : 0),
        'hasProblem'   => $hasProblem,
    ];
}
$fallback = $action === 'yeu-thich' ? $back : ($action === 'them' ? $back : url('gio-hang.php'));
cart_respond($ajax, $result['ok'] ? 200 : 422, $result, $fallback);
