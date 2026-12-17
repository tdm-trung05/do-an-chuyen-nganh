-- Cập nhật thủ tục sp_DatHang để đặt hàng CHỈ các sản phẩm được tích chọn trong giỏ.
-- Chạy file này MỘT LẦN trên cơ sở dữ liệu đang dùng (phpMyAdmin > chọn CSDL > tab SQL > dán nội dung > Thực hiện).
-- Dữ liệu hiện có không bị ảnh hưởng. CSDL tạo mới từ schema.sql đã có sẵn bản này.

DROP PROCEDURE IF EXISTS sp_DatHang;

DELIMITER $$

CREATE PROCEDURE sp_DatHang(
  IN  p_MaND       INT,
  IN  p_MaDC       INT,
  IN  p_PhuongThuc VARCHAR(30),   -- 'Thanh toán khi nhận hàng' hoặc 'Chuyển khoản'
  IN  p_PhiGiao    DECIMAL(18,0),
  IN  p_GiuGio     INT,            -- số giờ giữ đơn chuyển khoản (PAYMENT_HOLD_HOURS trong config)
  IN  p_DanhSach   VARCHAR(2000),  -- mã sản phẩm được chọn mua, cách nhau bởi dấu phẩy; NULL hoặc rỗng = cả giỏ
  OUT p_MaDH       INT)
BEGIN
  DECLARE v_MaGH   INT;
  DECLARE v_Thieu  VARCHAR(500) DEFAULT NULL;
  DECLARE v_Hang   DECIMAL(18,0);
  DECLARE v_Tong   DECIMAL(18,0);
  DECLARE v_Nguoi  VARCHAR(100);
  DECLARE v_Sdt    VARCHAR(15);
  DECLARE v_DiaChi VARCHAR(255);
  DECLARE v_TT     VARCHAR(20);
  DECLARE v_Han    DATETIME DEFAULT NULL;
  DECLARE v_Msg    VARCHAR(200);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

  START TRANSACTION;

  SELECT MaGH INTO v_MaGH FROM GIOHANG WHERE MaND = p_MaND;
  IF v_MaGH IS NULL OR NOT EXISTS (SELECT 1 FROM CT_GIOHANG c WHERE c.MaGH = v_MaGH AND (p_DanhSach IS NULL OR p_DanhSach = '' OR FIND_IN_SET(c.MaSP, p_DanhSach) > 0)) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Gio hang trong';
  END IF;

  SELECT NguoiNhan, SoDienThoai, DiaChiChiTiet INTO v_Nguoi, v_Sdt, v_DiaChi
    FROM DIACHI WHERE MaDC = p_MaDC AND MaND = p_MaND;
  IF v_Nguoi IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Dia chi giao hang khong hop le';
  END IF;

  -- Khóa dòng tồn kho của các sản phẩm trong giỏ (chống âm tồn khi đặt đồng thời)
  SELECT COUNT(*) INTO v_Hang
    FROM CT_GIOHANG c JOIN TONKHO t ON t.MaSP = c.MaSP
   WHERE c.MaGH = v_MaGH AND (p_DanhSach IS NULL OR p_DanhSach = '' OR FIND_IN_SET(c.MaSP, p_DanhSach) > 0) FOR UPDATE;

  IF EXISTS (SELECT 1 FROM CT_GIOHANG c JOIN SANPHAM s ON s.MaSP = c.MaSP
              WHERE c.MaGH = v_MaGH AND (p_DanhSach IS NULL OR p_DanhSach = '' OR FIND_IN_SET(c.MaSP, p_DanhSach) > 0) AND (s.LienHeBaoGia = 1 OR s.TrangThai = 0 OR s.TinhTrangKD <> 'Đang kinh doanh')) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Gio hang co san pham chua niem yet gia hoac da an';
  END IF;

  SELECT LEFT(GROUP_CONCAT(s.TenSP SEPARATOR ', '), 90) INTO v_Thieu
    FROM CT_GIOHANG c
    JOIN SANPHAM s ON s.MaSP = c.MaSP
    JOIN TONKHO  t ON t.MaSP = c.MaSP
   WHERE c.MaGH = v_MaGH AND (p_DanhSach IS NULL OR p_DanhSach = '' OR FIND_IN_SET(c.MaSP, p_DanhSach) > 0) AND t.SoLuongTon < c.SoLuong
     FOR UPDATE OF t;   -- đọc có khóa: SELECT thường ở REPEATABLE READ sẽ đọc snapshot cũ (trước khi đơn khác commit)
  IF v_Thieu IS NOT NULL THEN
    SET v_Msg = CONCAT('Khong du ton kho: ', v_Thieu);
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_Msg;
  END IF;

  -- Giá đổi sau khi khách thêm vào giỏ: cập nhật giá mới trong giỏ, báo khách kiểm tra lại (UC05, luồng 6b)
  IF EXISTS (SELECT 1 FROM CT_GIOHANG c JOIN SANPHAM s ON s.MaSP = c.MaSP
              WHERE c.MaGH = v_MaGH AND (p_DanhSach IS NULL OR p_DanhSach = '' OR FIND_IN_SET(c.MaSP, p_DanhSach) > 0) AND (c.DonGia IS NULL OR c.DonGia <> s.GiaBan)) THEN
    UPDATE CT_GIOHANG c JOIN SANPHAM s ON s.MaSP = c.MaSP
       SET c.DonGia = s.GiaBan WHERE c.MaGH = v_MaGH AND (p_DanhSach IS NULL OR p_DanhSach = '' OR FIND_IN_SET(c.MaSP, p_DanhSach) > 0);
    COMMIT;
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Gia san pham da thay doi, vui long kiem tra lai gio hang';
  END IF;

  SELECT SUM(c.SoLuong * s.GiaBan) INTO v_Hang
    FROM CT_GIOHANG c JOIN SANPHAM s ON s.MaSP = c.MaSP WHERE c.MaGH = v_MaGH AND (p_DanhSach IS NULL OR p_DanhSach = '' OR FIND_IN_SET(c.MaSP, p_DanhSach) > 0)
     FOR SHARE OF s;   -- giá mới nhất, khớp với DonGia ghi vào CT_DONHANG bên dưới
  SET v_Tong = v_Hang + p_PhiGiao;

  IF p_PhuongThuc = 'Chuyển khoản' THEN
    SET v_TT = 'Chờ thanh toán';
    SET v_Han = NOW() + INTERVAL p_GiuGio HOUR;
  ELSE
    SET v_TT = 'Chờ xác nhận';
  END IF;

  INSERT INTO DONHANG (MaND, MaDC, NguoiNhan, SoDienThoaiNhan, DiaChiGiao, NgayDat,
                       TrangThai, PhiGiao, TongTien, HanThanhToan)
  VALUES (p_MaND, p_MaDC, v_Nguoi, v_Sdt, v_DiaChi, NOW(), v_TT, p_PhiGiao, v_Tong, v_Han);
  SET p_MaDH = LAST_INSERT_ID();

  INSERT INTO CT_DONHANG (MaDH, MaSP, SoLuong, DonGia)
  SELECT p_MaDH, c.MaSP, c.SoLuong, s.GiaBan
    FROM CT_GIOHANG c JOIN SANPHAM s ON s.MaSP = c.MaSP WHERE c.MaGH = v_MaGH AND (p_DanhSach IS NULL OR p_DanhSach = '' OR FIND_IN_SET(c.MaSP, p_DanhSach) > 0);

  UPDATE TONKHO t JOIN CT_GIOHANG c ON c.MaSP = t.MaSP
     SET t.SoLuongTon = t.SoLuongTon - c.SoLuong
   WHERE c.MaGH = v_MaGH AND (p_DanhSach IS NULL OR p_DanhSach = '' OR FIND_IN_SET(c.MaSP, p_DanhSach) > 0);

  INSERT INTO THANHTOAN (MaDH, PhuongThuc, SoTien, TrangThai, ThoiGian)
  VALUES (p_MaDH, p_PhuongThuc, v_Tong, 'Chưa thanh toán', NULL);

  INSERT INTO LICHSU_DONHANG (MaDH, MaND, TrangThaiCu, TrangThaiMoi, ThoiGian, GhiChu)
  VALUES (p_MaDH, p_MaND, NULL, v_TT, NOW(), 'Tạo đơn');

  DELETE c FROM CT_GIOHANG c WHERE c.MaGH = v_MaGH AND (p_DanhSach IS NULL OR p_DanhSach = '' OR FIND_IN_SET(c.MaSP, p_DanhSach) > 0);

  COMMIT;
END$$

DELIMITER ;
