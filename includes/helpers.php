<?php
/** Các hàm hỗ trợ dùng chung (chưa có nghiệp vụ, chỉ phục vụ hiển thị). */

/** Mã hóa ký tự khi xuất ra trang (chống XSS). */
function e($value): string
{
    return htmlspecialchars((string) $value, ENT_QUOTES, 'UTF-8');
}

/** Đường dẫn tuyệt đối trong website: url('san-pham.php') */
function url(string $path = ''): string
{
    return BASE_URL . '/' . ltrim($path, '/');
}

/** Đường dẫn tới tài nguyên tĩnh: asset('css/style.css') */
function asset(string $path): string
{
    $rel  = ltrim($path, '/');
    $file = dirname(__DIR__) . '/assets/' . $rel;
    // Thêm ?v=<thời điểm sửa file> để trình duyệt luôn tải bản CSS/JS mới sau khi cập nhật code
    $ver  = is_file($file) ? '?v=' . filemtime($file) : '';
    return BASE_URL . '/assets/' . $rel . $ver;
}

/** Định dạng tiền Việt: 125000 => 125.000 ₫ ; null => Liên hệ báo giá */
function money($amount): string
{
    if ($amount === null) {
        return 'Liên hệ báo giá';
    }
    return number_format((float) $amount, 0, ',', '.') . ' ₫';
}

/** Khung hướng dẫn chuyển khoản kèm nút sao chép nhanh STK, số tiền, nội dung (dùng ở đặt hàng thành công & chi tiết đơn). */
function render_bank_transfer_box(string $orderCode, int $amount, ?string $deadline = null): string
{
    $bankName    = defined('BANK_NAME') ? BANK_NAME : '[tên ngân hàng]';
    $bankAccount = defined('BANK_ACCOUNT') ? BANK_ACCOUNT : '[số tài khoản]';
    $bankHolder  = defined('BANK_HOLDER') ? BANK_HOLDER : '[tên chủ tài khoản]';
    $copyBtn = static function (string $val, string $label): string {
        if ($val === '' || $val[0] === '[') {
            return '';
        }
        return ' <button type="button" class="btn btn-sm btn-outline-ink py-0 px-2 ms-1" data-copy="' . e($val) . '" title="Sao chép ' . e($label) . '"><i class="bi bi-copy"></i> Sao chép</button>';
    };
    $html = '<div class="text-start bg-light border rounded p-3">'
          . '<div class="fw-semibold mb-2"><i class="bi bi-bank"></i> Thông tin chuyển khoản</div>'
          . '<ul class="list-unstyled mb-0 small d-grid gap-1">'
          . '<li>Ngân hàng: <strong>' . e($bankName) . '</strong></li>'
          . '<li>Số tài khoản: <strong>' . e($bankAccount) . '</strong>' . $copyBtn($bankAccount, 'số tài khoản') . '</li>'
          . '<li>Chủ tài khoản: <strong>' . e($bankHolder) . '</strong></li>'
          . '<li>Số tiền: <strong class="price">' . e(money($amount)) . '</strong>' . $copyBtn((string) $amount, 'số tiền') . '</li>'
          . '<li>Nội dung chuyển khoản: <strong>' . e($orderCode) . '</strong>' . $copyBtn($orderCode, 'nội dung chuyển khoản') . '</li>'
          . '</ul>';
    if (!empty($deadline)) {
        $html .= '<p class="small text-danger mt-2 mb-0"><i class="bi bi-clock"></i> Vui lòng chuyển khoản trước <strong>'
               . e(date('H:i d/m/Y', strtotime($deadline))) . '</strong>; sau thời hạn này đơn sẽ tự hủy.</p>';
    }
    $html .= '</div>';
    return $html;
}

/** Trả về class Bootstrap cho nhãn trạng thái. */
function badge_class(string $status): string
{
    $map = [
        // Đơn hàng (mục 2.3.1.2)
        'Chờ thanh toán' => 'text-bg-warning',
        'Chờ xác nhận'   => 'text-bg-secondary',
        'Đã xác nhận'    => 'text-bg-info',
        'Đang giao'      => 'text-bg-primary',
        'Hoàn tất'       => 'text-bg-success',
        'Đã hủy'         => 'text-bg-danger',
        // Báo giá (BAOGIA.TrangThai) và bảo hành, đổi trả (BAOHANH.TrangThai)
        'Mới'                => 'text-bg-secondary',
        'Đã báo giá'         => 'text-bg-info',
        'Đã chấp nhận'       => 'text-bg-success',
        'Đã từ chối'         => 'text-bg-danger',
        'Hết hạn'            => 'text-bg-dark',
        'Không báo giá được' => 'text-bg-warning',
        'Đã bảo hành'        => 'text-bg-success',
        'Đã đổi sản phẩm'    => 'text-bg-success',
        'Từ chối'            => 'text-bg-danger',
        // Tin nhắn liên hệ
        'Chưa xử lý'     => 'text-bg-warning',
        'Đã xử lý'       => 'text-bg-success',
        // Đánh giá sản phẩm
        'Chưa phản hồi'  => 'text-bg-warning',
        'Đã phản hồi'    => 'text-bg-success',
        // Chung
        'Đang bán'       => 'text-bg-success',
        'Đã ẩn'          => 'text-bg-secondary',
        'Hoạt động'      => 'text-bg-success',
        'Bị khóa'        => 'text-bg-danger',
        'Đã đăng'        => 'text-bg-success',
        'Nháp'           => 'text-bg-secondary',
        'Sắp hết'        => 'text-bg-warning',
        'Còn hàng'       => 'text-bg-success',
        'Hết hàng'       => 'text-bg-danger',
    ];
    return $map[$status] ?? 'text-bg-light';
}

/** Hiển thị nhãn trạng thái. */
function badge(string $status): string
{
    return '<span class="badge ' . badge_class($status) . '">' . e($status) . '</span>';
}

/** Hiển thị số sao (đánh giá), ví dụ stars(4) */
function stars(int $n): string
{
    $out = '<span class="stars" aria-label="' . $n . ' trên 5 sao">';
    for ($i = 1; $i <= 5; $i++) {
        $out .= '<i class="bi ' . ($i <= $n ? 'bi-star-fill' : 'bi-star') . '"></i>';
    }
    return $out . '</span>';
}

/** Gắn class active cho mục menu đang mở. */
function is_active(string $current, string $key): string
{
    return $current === $key ? ' active' : '';
}

/** Lớp CSS cho ô nhập: thêm is-invalid khi ô đó có lỗi. */
function field_class(array $errors, string $key): string
{
    return 'form-control' . (isset($errors[$key]) ? ' is-invalid' : '');
}

/** Thông báo lỗi ngay dưới ô nhập (đặt liền sau thẻ input để Bootstrap hiện ra). */
function field_error(array $errors, string $key): string
{
    return isset($errors[$key]) ? '<div class="invalid-feedback" id="err-' . e($key) . '">' . e($errors[$key]) . '</div>' : '';
}

/** Thuộc tính trợ năng cho ô đang lỗi: báo "không hợp lệ" và trỏ tới câu giải thích. */
function field_attrs(array $errors, string $key): string
{
    return isset($errors[$key]) ? ' aria-invalid="true" aria-describedby="err-' . e($key) . '"' : '';
}

/**
 * Khung tóm tắt lỗi ở đầu form. $anchors: [khóa lỗi => id ô nhập] để mỗi dòng là liên kết nhảy tới ô đó.
 * Khung có id="formErrors" để assets/js/main.js đưa người dùng tới đúng chỗ khi trang tải lại.
 */
function error_summary(array $errors, array $anchors = []): string
{
    if (!$errors) {
        return '';
    }
    $out = '<div class="alert alert-danger small" role="alert" id="formErrors" tabindex="-1">'
         . '<strong>Chưa gửi được, hãy kiểm tra lại:</strong><ul class="mb-0 mt-1 ps-3">';
    foreach ($errors as $key => $msg) {
        $text = e($msg);
        if (isset($anchors[$key])) {
            $text = '<a class="alert-link" href="#' . e($anchors[$key]) . '">' . $text . '</a>';
        }
        $out .= '<li>' . $text . '</li>';
    }
    return $out . '</ul></div>';
}
