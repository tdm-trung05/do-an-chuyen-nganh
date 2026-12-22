-- =====================================================================
-- HỆ THỐNG QUẢN LÝ VÀ KINH DOANH THIẾT BỊ ĐIỆN GIA DỤNG TRỰC TUYẾN
-- Cơ sở dữ liệu MySQL (InnoDB, utf8mb4) - chạy trên WampServer / phpMyAdmin
-- Dựa theo báo cáo đồ án: mục 3.1 (mô hình dữ liệu) và 3.4 (báo biểu)
--
-- Lưu ý: đơn mẫu #3 (chờ thanh toán) và báo giá mẫu #1 dùng ngày tương đối so với lúc import (NOW()), nên luôn còn hạn:
--   báo giá còn 14 ngày, đơn chờ thanh toán còn 23 giờ (hết hạn sẽ bị tự hủy như thường).
-- Dữ liệu mẫu: 20 sản phẩm (17 sản phẩm bán thẳng, trong đó 2 có giá khuyến mãi; 3 sản phẩm bán theo báo giá).
-- Cách dùng: phpMyAdmin -> tab Import -> chọn file này (hoặc dán vào tab SQL).
-- File tự tạo CSDL quanly_thietbidien. Yêu cầu MySQL 8.0.16+ (CHECK có hiệu lực).
-- Tài khoản mẫu: mật khẩu của tất cả là 123456 (bcrypt, tương thích password_verify của PHP)
-- =====================================================================

-- CẢNH BÁO: file này chỉ dành cho lần cài đầu tiên. Import vào CSDL đã có dữ liệu sẽ báo lỗi "table already exists"
-- chứ không xóa dữ liệu. Muốn cài lại từ đầu (MẤT TOÀN BỘ DỮ LIỆU), tự chạy dòng sau rồi import lại:
--   DROP DATABASE IF EXISTS quanly_thietbidien;
CREATE DATABASE IF NOT EXISTS quanly_thietbidien CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE quanly_thietbidien;
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;

-- ============================ 1. TẠO BẢNG ============================

CREATE TABLE VAITRO (
  MaVT  INT AUTO_INCREMENT PRIMARY KEY,
  TenVT VARCHAR(50) NOT NULL,
  CONSTRAINT UQ_VAITRO_TenVT UNIQUE (TenVT)
) ENGINE=InnoDB;

CREATE TABLE NGUOIDUNG (
  MaND             INT AUTO_INCREMENT PRIMARY KEY,
  HoTen            VARCHAR(100) NOT NULL,
  Email            VARCHAR(100) NOT NULL,
  SoDienThoai      VARCHAR(15)  NOT NULL,
  MatKhauBam       VARCHAR(255) NOT NULL,
  TrangThai        TINYINT(1)   NOT NULL DEFAULT 1,
  SoLanSaiLienTiep INT          NOT NULL DEFAULT 0,
  KhoaDen          DATETIME     NULL,
  MaVT             INT          NOT NULL,
  CONSTRAINT UQ_NGUOIDUNG_Email UNIQUE (Email),
  CONSTRAINT CK_NGUOIDUNG_SaiLienTiep CHECK (SoLanSaiLienTiep >= 0),
  CONSTRAINT FK_NGUOIDUNG_VAITRO FOREIGN KEY (MaVT) REFERENCES VAITRO(MaVT)
) ENGINE=InnoDB;

CREATE TABLE DIACHI (
  MaDC          INT AUTO_INCREMENT PRIMARY KEY,
  MaND          INT          NOT NULL,
  NguoiNhan     VARCHAR(100) NOT NULL,
  SoDienThoai   VARCHAR(15)  NOT NULL,
  DiaChiChiTiet VARCHAR(255) NOT NULL,
  MacDinh       TINYINT(1)   NOT NULL DEFAULT 0,
  CONSTRAINT FK_DIACHI_NGUOIDUNG FOREIGN KEY (MaND) REFERENCES NGUOIDUNG(MaND)
) ENGINE=InnoDB;

CREATE TABLE DONGSANPHAM (
  MaDong  INT AUTO_INCREMENT PRIMARY KEY,
  TenDong VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE DANHMUC (
  MaDM    INT AUTO_INCREMENT PRIMARY KEY,
  TenDM   VARCHAR(100) NOT NULL,
  MaDMCha INT NULL,
  CONSTRAINT FK_DANHMUC_Cha FOREIGN KEY (MaDMCha) REFERENCES DANHMUC(MaDM)
) ENGINE=InnoDB;

CREATE TABLE SANPHAM (
  MaSP            INT AUTO_INCREMENT PRIMARY KEY,
  MaHang          VARCHAR(50)  NOT NULL,
  TenSP           VARCHAR(200) NOT NULL,
  Slug            VARCHAR(220) NOT NULL,
  MaDM            INT NOT NULL,
  MaDong          INT NULL,
  XuatXu          VARCHAR(150) NULL,
  NamRaMat        SMALLINT NULL,
  GiaNhap         DECIMAL(18,0) NULL,
  GiaNiemYet      DECIMAL(18,0) NULL,
  GiaBan          DECIMAL(18,0) NULL,
  PhanTramGiam    DECIMAL(5,2) NOT NULL DEFAULT 0,
  DonViTinh       VARCHAR(20)  NOT NULL DEFAULT 'Cái',
  LienHeBaoGia    TINYINT(1) NOT NULL DEFAULT 0,
  TinhTrangKD     VARCHAR(20)  NOT NULL DEFAULT 'Đang kinh doanh',
  LuotXem         INT NOT NULL DEFAULT 0,
  DaBan           INT NOT NULL DEFAULT 0,
  PhuKien         TEXT NULL,
  VideoUrl        VARCHAR(255) NULL,
  MoTaNgan        VARCHAR(500) NULL,
  MoTa            TEXT NULL,
  ThoiGianBH      INT NOT NULL DEFAULT 0,
  HinhThucBH      VARCHAR(100) NULL,
  SoNgayDoiTra    INT NOT NULL DEFAULT 3,
  ChinhSachHauMai TEXT NULL,
  TrangThai       TINYINT(1) NOT NULL DEFAULT 1,
  CONSTRAINT UQ_SANPHAM_MaHang UNIQUE (MaHang),
  CONSTRAINT UQ_SANPHAM_Slug UNIQUE (Slug),
  CONSTRAINT CK_SANPHAM_GiaNhap CHECK (GiaNhap IS NULL OR GiaNhap >= 0),
  CONSTRAINT CK_SANPHAM_Gia CHECK (GiaNiemYet IS NULL OR GiaNiemYet >= 0),
  CONSTRAINT CK_SANPHAM_GiaBan CHECK (GiaBan IS NULL OR (GiaBan >= 0 AND (GiaNiemYet IS NULL OR GiaBan <= GiaNiemYet))),
  CONSTRAINT CK_SANPHAM_Giam CHECK (PhanTramGiam BETWEEN 0 AND 100),
  CONSTRAINT CK_SANPHAM_BanHang CHECK (LienHeBaoGia = 1 OR (GiaNiemYet IS NOT NULL AND GiaBan IS NOT NULL)),
  CONSTRAINT CK_SANPHAM_TinhTrangKD CHECK (TinhTrangKD IN ('Đang kinh doanh','Ngừng kinh doanh','Hàng sắp về')),
  CONSTRAINT CK_SANPHAM_LuotXem CHECK (LuotXem >= 0),
  CONSTRAINT CK_SANPHAM_DaBan CHECK (DaBan >= 0),
  CONSTRAINT CK_SANPHAM_BH CHECK (ThoiGianBH >= 0),
  CONSTRAINT CK_SANPHAM_DoiTra CHECK (SoNgayDoiTra >= 0),
  CONSTRAINT FK_SANPHAM_DANHMUC FOREIGN KEY (MaDM) REFERENCES DANHMUC(MaDM),
  CONSTRAINT FK_SANPHAM_DONGSANPHAM FOREIGN KEY (MaDong) REFERENCES DONGSANPHAM(MaDong),
  INDEX IX_SANPHAM_TenSP (TenSP)
) ENGINE=InnoDB;

CREATE TABLE SANPHAM_LIENQUAN (
  MaSP         INT NOT NULL,
  MaSPLienQuan INT NOT NULL,
  LoaiGoiY     VARCHAR(30) NOT NULL,
  PRIMARY KEY (MaSP, MaSPLienQuan),
  CONSTRAINT CK_SPLQ_Loai CHECK (LoaiGoiY IN ('Cùng phân khúc','Cùng dòng sản phẩm','Mua kèm')),
  CONSTRAINT FK_SPLQ_SANPHAM FOREIGN KEY (MaSP) REFERENCES SANPHAM(MaSP) ON DELETE CASCADE,
  CONSTRAINT FK_SPLQ_LIENQUAN FOREIGN KEY (MaSPLienQuan) REFERENCES SANPHAM(MaSP) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE THONGSO (
  MaTS  INT AUTO_INCREMENT PRIMARY KEY,
  TenTS VARCHAR(100) NOT NULL,
  DonVi VARCHAR(20) NULL,
  NhomTS VARCHAR(50) NULL,
  MaDM  INT NOT NULL,
  CONSTRAINT FK_THONGSO_DANHMUC FOREIGN KEY (MaDM) REFERENCES DANHMUC(MaDM)
) ENGINE=InnoDB;

CREATE TABLE CT_THONGSO (
  MaSP   INT NOT NULL,
  MaTS   INT NOT NULL,
  GiaTri VARCHAR(100) NOT NULL,
  PRIMARY KEY (MaSP, MaTS),
  CONSTRAINT FK_CTTS_SANPHAM FOREIGN KEY (MaSP) REFERENCES SANPHAM(MaSP) ON DELETE CASCADE,
  CONSTRAINT FK_CTTS_THONGSO FOREIGN KEY (MaTS) REFERENCES THONGSO(MaTS)
) ENGINE=InnoDB;

CREATE TABLE HINHANH (
  MaHA       INT AUTO_INCREMENT PRIMARY KEY,
  MaSP       INT NOT NULL,
  DuongDan   VARCHAR(255) NOT NULL,
  LaAnhChinh TINYINT(1) NOT NULL DEFAULT 0,
  CONSTRAINT FK_HINHANH_SANPHAM FOREIGN KEY (MaSP) REFERENCES SANPHAM(MaSP) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE TAILIEU (
  MaTL     INT AUTO_INCREMENT PRIMARY KEY,
  MaDong   INT NULL,
  MaSP     INT NULL,
  TenTL    VARCHAR(200) NOT NULL,
  DuongDan VARCHAR(255) NOT NULL,
  CONSTRAINT CK_TAILIEU_CoNguon CHECK (MaDong IS NOT NULL OR MaSP IS NOT NULL),
  CONSTRAINT FK_TAILIEU_DONGSANPHAM FOREIGN KEY (MaDong) REFERENCES DONGSANPHAM(MaDong),
  CONSTRAINT FK_TAILIEU_SANPHAM FOREIGN KEY (MaSP) REFERENCES SANPHAM(MaSP)
) ENGINE=InnoDB;

CREATE TABLE NHACUNGCAP (
  MaNCC       INT AUTO_INCREMENT PRIMARY KEY,
  TenNCC      VARCHAR(200) NOT NULL,
  SoDienThoai VARCHAR(15)  NULL,
  DiaChi      VARCHAR(255) NULL
) ENGINE=InnoDB;

CREATE TABLE PHIEUNHAP (
  MaPN     INT AUTO_INCREMENT PRIMARY KEY,
  MaNCC    INT NOT NULL,
  MaND     INT NOT NULL,
  NgayNhap DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  TongTien DECIMAL(18,0) NOT NULL DEFAULT 0,
  CONSTRAINT CK_PHIEUNHAP_Tong CHECK (TongTien >= 0),
  CONSTRAINT FK_PHIEUNHAP_NCC FOREIGN KEY (MaNCC) REFERENCES NHACUNGCAP(MaNCC),
  CONSTRAINT FK_PHIEUNHAP_NGUOIDUNG FOREIGN KEY (MaND) REFERENCES NGUOIDUNG(MaND)
) ENGINE=InnoDB;

CREATE TABLE CT_PHIEUNHAP (
  MaPN    INT NOT NULL,
  MaSP    INT NOT NULL,
  SoLuong INT NOT NULL,
  GiaNhap DECIMAL(18,0) NOT NULL,
  PRIMARY KEY (MaPN, MaSP),
  CONSTRAINT CK_CTPN_SoLuong CHECK (SoLuong > 0),
  CONSTRAINT CK_CTPN_Gia CHECK (GiaNhap >= 0),
  CONSTRAINT FK_CTPN_PHIEUNHAP FOREIGN KEY (MaPN) REFERENCES PHIEUNHAP(MaPN) ON DELETE CASCADE,
  CONSTRAINT FK_CTPN_SANPHAM FOREIGN KEY (MaSP) REFERENCES SANPHAM(MaSP)
) ENGINE=InnoDB;

CREATE TABLE TONKHO (
  MaSP          INT PRIMARY KEY,
  SoLuongTon    INT NOT NULL DEFAULT 0,
  NguongCanhBao INT NOT NULL DEFAULT 0,
  CONSTRAINT CK_TONKHO_Ton CHECK (SoLuongTon >= 0),
  CONSTRAINT CK_TONKHO_Nguong CHECK (NguongCanhBao >= 0),
  CONSTRAINT FK_TONKHO_SANPHAM FOREIGN KEY (MaSP) REFERENCES SANPHAM(MaSP) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE PHIEUKIEMKE (
  MaKK  INT AUTO_INCREMENT PRIMARY KEY,
  MaND  INT NOT NULL,
  NgayKK DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT FK_PHIEUKIEMKE_NGUOIDUNG FOREIGN KEY (MaND) REFERENCES NGUOIDUNG(MaND)
) ENGINE=InnoDB;

CREATE TABLE CT_PHIEUKIEMKE (
  MaKK           INT NOT NULL,
  MaSP           INT NOT NULL,
  SoLuongHeThong INT NOT NULL,
  SoLuongThucTe  INT NOT NULL,
  LyDo           VARCHAR(255) NULL,
  PRIMARY KEY (MaKK, MaSP),
  CONSTRAINT CK_CTKK_HeThong CHECK (SoLuongHeThong >= 0),
  CONSTRAINT CK_CTKK_ThucTe CHECK (SoLuongThucTe >= 0),
  CONSTRAINT CK_CTKK_LyDo CHECK (SoLuongHeThong = SoLuongThucTe OR (LyDo IS NOT NULL AND LyDo <> '')),
  CONSTRAINT FK_CTKK_PHIEUKIEMKE FOREIGN KEY (MaKK) REFERENCES PHIEUKIEMKE(MaKK) ON DELETE CASCADE,
  CONSTRAINT FK_CTKK_SANPHAM FOREIGN KEY (MaSP) REFERENCES SANPHAM(MaSP)
) ENGINE=InnoDB;

CREATE TABLE YEUTHICH (
  MaND     INT NOT NULL,
  MaSP     INT NOT NULL,
  NgayThem DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (MaND, MaSP),
  CONSTRAINT FK_YEUTHICH_NGUOIDUNG FOREIGN KEY (MaND) REFERENCES NGUOIDUNG(MaND),
  CONSTRAINT FK_YEUTHICH_SANPHAM FOREIGN KEY (MaSP) REFERENCES SANPHAM(MaSP) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE GIOHANG (
  MaGH INT AUTO_INCREMENT PRIMARY KEY,
  MaND INT NOT NULL,
  CONSTRAINT UQ_GIOHANG_MaND UNIQUE (MaND),
  CONSTRAINT FK_GIOHANG_NGUOIDUNG FOREIGN KEY (MaND) REFERENCES NGUOIDUNG(MaND)
) ENGINE=InnoDB;

CREATE TABLE CT_GIOHANG (
  MaGH    INT NOT NULL,
  MaSP    INT NOT NULL,
  SoLuong INT NOT NULL,
  DonGia  DECIMAL(18,0) NULL,
  PRIMARY KEY (MaGH, MaSP),
  CONSTRAINT CK_CTGH_SoLuong CHECK (SoLuong > 0),
  CONSTRAINT CK_CTGH_DonGia CHECK (DonGia IS NULL OR DonGia >= 0),
  CONSTRAINT FK_CTGH_GIOHANG FOREIGN KEY (MaGH) REFERENCES GIOHANG(MaGH) ON DELETE CASCADE,
  CONSTRAINT FK_CTGH_SANPHAM FOREIGN KEY (MaSP) REFERENCES SANPHAM(MaSP) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE DONHANG (
  MaDH            INT AUTO_INCREMENT PRIMARY KEY,
  MaND            INT NOT NULL,
  MaDC            INT NULL,
  NguoiNhan       VARCHAR(100) NOT NULL,
  SoDienThoaiNhan VARCHAR(15)  NOT NULL,
  DiaChiGiao      VARCHAR(255) NOT NULL,
  NgayDat         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  NgayHoanTat     DATETIME NULL,
  TrangThai       VARCHAR(20) NOT NULL,
  PhiGiao         DECIMAL(18,0) NOT NULL DEFAULT 0,
  TongTien        DECIMAL(18,0) NOT NULL DEFAULT 0,
  HanThanhToan    DATETIME NULL,
  CONSTRAINT CK_DONHANG_TrangThai CHECK (TrangThai IN
    ('Chờ thanh toán','Chờ xác nhận','Đã xác nhận','Đang giao','Hoàn tất','Đã hủy')),
  CONSTRAINT CK_DONHANG_Phi CHECK (PhiGiao >= 0),
  CONSTRAINT CK_DONHANG_Tong CHECK (TongTien >= 0),
  CONSTRAINT FK_DONHANG_NGUOIDUNG FOREIGN KEY (MaND) REFERENCES NGUOIDUNG(MaND),
  -- Khách xóa địa chỉ trong sổ thì đơn cũ vẫn giữ bản sao NguoiNhan/SoDienThoaiNhan/DiaChiGiao
  CONSTRAINT FK_DONHANG_DIACHI FOREIGN KEY (MaDC) REFERENCES DIACHI(MaDC) ON DELETE SET NULL,
  INDEX IX_DONHANG_TrangThai (TrangThai),
  INDEX IX_DONHANG_NgayDat (NgayDat)
) ENGINE=InnoDB;

CREATE TABLE CT_DONHANG (
  MaDH    INT NOT NULL,
  MaSP    INT NOT NULL,
  SoLuong INT NOT NULL,
  DonGia  DECIMAL(18,0) NOT NULL,
  PRIMARY KEY (MaDH, MaSP),
  CONSTRAINT CK_CTDH_SoLuong CHECK (SoLuong > 0),
  CONSTRAINT CK_CTDH_DonGia CHECK (DonGia >= 0),
  CONSTRAINT FK_CTDH_DONHANG FOREIGN KEY (MaDH) REFERENCES DONHANG(MaDH) ON DELETE CASCADE,
  CONSTRAINT FK_CTDH_SANPHAM FOREIGN KEY (MaSP) REFERENCES SANPHAM(MaSP)
) ENGINE=InnoDB;

CREATE TABLE THANHTOAN (
  MaTT       INT AUTO_INCREMENT PRIMARY KEY,
  MaDH       INT NOT NULL,
  PhuongThuc VARCHAR(30) NOT NULL,
  SoTien     DECIMAL(18,0) NOT NULL,
  TrangThai  VARCHAR(20) NOT NULL DEFAULT 'Chưa thanh toán',
  ThoiGian   DATETIME NULL,
  CONSTRAINT CK_THANHTOAN_PhuongThuc CHECK (PhuongThuc IN ('Thanh toán khi nhận hàng','Chuyển khoản')),
  CONSTRAINT CK_THANHTOAN_TrangThai CHECK (TrangThai IN ('Chưa thanh toán','Đã thanh toán')),
  CONSTRAINT CK_THANHTOAN_SoTien CHECK (SoTien >= 0),
  CONSTRAINT FK_THANHTOAN_DONHANG FOREIGN KEY (MaDH) REFERENCES DONHANG(MaDH) ON DELETE CASCADE
) ENGINE=InnoDB;

-- MaND = NULL nghĩa là hệ thống tự thực hiện (ví dụ tự hủy đơn quá hạn 24 giờ)
CREATE TABLE LICHSU_DONHANG (
  MaLS         INT AUTO_INCREMENT PRIMARY KEY,
  MaDH         INT NOT NULL,
  MaND         INT NULL,
  TrangThaiCu  VARCHAR(20) NULL,
  TrangThaiMoi VARCHAR(20) NOT NULL,
  ThoiGian     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  GhiChu       VARCHAR(255) NULL,
  CONSTRAINT FK_LSDH_DONHANG FOREIGN KEY (MaDH) REFERENCES DONHANG(MaDH) ON DELETE CASCADE,
  CONSTRAINT FK_LSDH_NGUOIDUNG FOREIGN KEY (MaND) REFERENCES NGUOIDUNG(MaND)
) ENGINE=InnoDB;

CREATE TABLE BAOGIA (
  MaBG        INT AUTO_INCREMENT PRIMARY KEY,
  MaND        INT NOT NULL,
  MaNVXuLy    INT NULL,
  MaDH        INT NULL,
  NgayGui     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  GhiChu      VARCHAR(255) NULL,
  TrangThai   VARCHAR(20) NOT NULL DEFAULT 'Mới',
  HanHieuLuc  DATETIME NULL,
  NgayTraLoi  DATETIME NULL,
  LyDoKhongBG VARCHAR(255) NULL,
  CONSTRAINT CK_BAOGIA_TrangThai CHECK (TrangThai IN
    ('Mới','Đã báo giá','Đã chấp nhận','Đã từ chối','Hết hạn','Không báo giá được')),
  CONSTRAINT FK_BAOGIA_KHACH FOREIGN KEY (MaND) REFERENCES NGUOIDUNG(MaND),
  CONSTRAINT FK_BAOGIA_NHANVIEN FOREIGN KEY (MaNVXuLy) REFERENCES NGUOIDUNG(MaND),
  CONSTRAINT FK_BAOGIA_DONHANG FOREIGN KEY (MaDH) REFERENCES DONHANG(MaDH)
) ENGINE=InnoDB;

CREATE TABLE CT_BAOGIA (
  MaBG      INT NOT NULL,
  MaSP      INT NOT NULL,
  SoLuong   INT NOT NULL,
  DonGiaBao DECIMAL(18,0) NULL,
  PRIMARY KEY (MaBG, MaSP),
  CONSTRAINT CK_CTBG_SoLuong CHECK (SoLuong > 0),
  CONSTRAINT CK_CTBG_Gia CHECK (DonGiaBao IS NULL OR DonGiaBao >= 0),
  CONSTRAINT FK_CTBG_BAOGIA FOREIGN KEY (MaBG) REFERENCES BAOGIA(MaBG) ON DELETE CASCADE,
  CONSTRAINT FK_CTBG_SANPHAM FOREIGN KEY (MaSP) REFERENCES SANPHAM(MaSP)
) ENGINE=InnoDB;

CREATE TABLE DANHGIA (
  MaDG   INT AUTO_INCREMENT PRIMARY KEY,
  MaND   INT NOT NULL,
  MaSP   INT NOT NULL,
  SoSao  TINYINT NOT NULL,
  NoiDung VARCHAR(500) NULL,
  HinhAnh VARCHAR(255) NULL,
  NgayDG DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PhanHoi VARCHAR(500) NULL,
  NgayPhanHoi DATETIME NULL,
  CONSTRAINT CK_DANHGIA_SoSao CHECK (SoSao BETWEEN 1 AND 5),
  CONSTRAINT UQ_DANHGIA_ND_SP UNIQUE (MaND, MaSP),
  CONSTRAINT FK_DANHGIA_NGUOIDUNG FOREIGN KEY (MaND) REFERENCES NGUOIDUNG(MaND),
  CONSTRAINT FK_DANHGIA_SANPHAM FOREIGN KEY (MaSP) REFERENCES SANPHAM(MaSP) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE BAOHANH (
  MaBH       INT AUTO_INCREMENT PRIMARY KEY,
  MaDH       INT NOT NULL,
  MaSP       INT NOT NULL,
  MaNVXuLy   INT NULL,
  LoaiYeuCau VARCHAR(20) NOT NULL,
  MoTa       TEXT NOT NULL,
  TrangThai  VARCHAR(20) NOT NULL DEFAULT 'Mới',
  NgayTao    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PhanHoi    VARCHAR(500) NULL,
  NgayXuLy   DATETIME NULL,
  CONSTRAINT CK_BAOHANH_Loai CHECK (LoaiYeuCau IN ('Bảo hành','Đổi trả')),
  CONSTRAINT CK_BAOHANH_TrangThai CHECK (TrangThai IN ('Mới','Đã bảo hành','Đã đổi sản phẩm','Từ chối')),
  CONSTRAINT CK_BAOHANH_PhanHoi CHECK (TrangThai <> 'Từ chối' OR (PhanHoi IS NOT NULL AND PhanHoi <> '')),
  CONSTRAINT FK_BAOHANH_DONHANG FOREIGN KEY (MaDH) REFERENCES DONHANG(MaDH),
  CONSTRAINT FK_BAOHANH_SANPHAM FOREIGN KEY (MaSP) REFERENCES SANPHAM(MaSP),
  CONSTRAINT FK_BAOHANH_NHANVIEN FOREIGN KEY (MaNVXuLy) REFERENCES NGUOIDUNG(MaND)
) ENGINE=InnoDB;

CREATE TABLE TINTUC (
  MaTin     INT AUTO_INCREMENT PRIMARY KEY,
  MaND      INT NOT NULL,
  TieuDe    VARCHAR(200) NOT NULL,
  NoiDung   TEXT NOT NULL,
  NgayDang  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  TrangThai TINYINT(1) NOT NULL DEFAULT 1,
  CONSTRAINT FK_TINTUC_NGUOIDUNG FOREIGN KEY (MaND) REFERENCES NGUOIDUNG(MaND)
) ENGINE=InnoDB;

-- Tin nhắn từ biểu mẫu Liên hệ (MH Liên hệ); MaND có giá trị nếu người gửi đã đăng nhập
CREATE TABLE LIENHE (
  MaLH        INT AUTO_INCREMENT PRIMARY KEY,
  MaND        INT NULL,
  HoTen       VARCHAR(100)  NOT NULL,
  SoDienThoai VARCHAR(15)   NULL,
  Email       VARCHAR(150)  NOT NULL,
  NoiDung     VARCHAR(1000) NOT NULL,
  NgayGui     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  DaXuLy      TINYINT(1) NOT NULL DEFAULT 0,
  CONSTRAINT FK_LIENHE_NGUOIDUNG FOREIGN KEY (MaND) REFERENCES NGUOIDUNG(MaND) ON DELETE SET NULL
) ENGINE=InnoDB;

-- Email đăng ký nhận tin và báo giá ở chân trang
CREATE TABLE NHANTIN (
  MaNT        INT AUTO_INCREMENT PRIMARY KEY,
  Email       VARCHAR(150) NOT NULL,
  NgayDangKy  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT UQ_NHANTIN_Email UNIQUE (Email)
) ENGINE=InnoDB;

-- ===================== 2. TRIGGER (quy tắc nhất quán) =====================
DELIMITER $$

-- Chỉ cho phép các chuyển trạng thái đơn hàng ở Bảng 2-3; tự ghi NgayHoanTat khi hoàn tất
CREATE TRIGGER trg_DONHANG_ChuyenTrangThai BEFORE UPDATE ON DONHANG
FOR EACH ROW
BEGIN
  IF NEW.TrangThai <> OLD.TrangThai THEN
    IF NOT (
         (OLD.TrangThai = 'Chờ thanh toán' AND NEW.TrangThai IN ('Chờ xác nhận','Đã hủy'))
      OR (OLD.TrangThai = 'Chờ xác nhận'   AND NEW.TrangThai IN ('Đã xác nhận','Đã hủy'))
      OR (OLD.TrangThai = 'Đã xác nhận'    AND NEW.TrangThai IN ('Đang giao','Đã hủy'))
      OR (OLD.TrangThai = 'Đang giao'      AND NEW.TrangThai = 'Hoàn tất')
    ) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Chuyen trang thai don hang khong hop le';
    END IF;
    IF NEW.TrangThai = 'Hoàn tất' AND NEW.NgayHoanTat IS NULL THEN
      SET NEW.NgayHoanTat = NOW();
    END IF;
    -- DaBan cộng thêm khi đơn chuyển sang Hoàn tất (chỉ dùng hiển thị, sắp xếp bán chạy)
    IF NEW.TrangThai = 'Hoàn tất' THEN
      UPDATE SANPHAM s JOIN CT_DONHANG c ON c.MaSP = s.MaSP
         SET s.DaBan = s.DaBan + c.SoLuong
       WHERE c.MaDH = NEW.MaDH;
    END IF;
  END IF;
END$$

-- Giỏ hàng lưu đơn giá bán hiện hành lúc khách thêm hoặc cập nhật sản phẩm (Bảng 3-28)
CREATE TRIGGER trg_CTGIOHANG_DonGia_Them BEFORE INSERT ON CT_GIOHANG
FOR EACH ROW
BEGIN
  SET NEW.DonGia = (SELECT GiaBan FROM SANPHAM WHERE MaSP = NEW.MaSP);
END$$

CREATE TRIGGER trg_CTGIOHANG_DonGia_Sua BEFORE UPDATE ON CT_GIOHANG
FOR EACH ROW
BEGIN
  SET NEW.DonGia = (SELECT GiaBan FROM SANPHAM WHERE MaSP = NEW.MaSP);
END$$

-- Một sản phẩm không được tự liên quan đến chính nó. Không dùng CHECK vì MySQL cấm CHECK trên cột có
-- khóa ngoại ON DELETE CASCADE (lỗi 3823).
CREATE TRIGGER trg_SPLQ_KhacNhau_Them BEFORE INSERT ON SANPHAM_LIENQUAN
FOR EACH ROW
BEGIN
  IF NEW.MaSP = NEW.MaSPLienQuan THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'San pham lien quan phai khac san pham goc';
  END IF;
END$$

CREATE TRIGGER trg_SPLQ_KhacNhau_Sua BEFORE UPDATE ON SANPHAM_LIENQUAN
FOR EACH ROW
BEGIN
  IF NEW.MaSP = NEW.MaSPLienQuan THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'San pham lien quan phai khac san pham goc';
  END IF;
END$$

-- ===================== 3. THỦ TỤC LƯU TRỮ =====================

-- Đặt hàng từ giỏ hàng: kiểm tra + khóa tồn kho + tạo đơn + trừ tồn trong MỘT giao dịch (UC05)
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

-- Hủy đơn: cộng lại tồn kho + ghi lịch sử (UC06, UC12). p_MaND = NULL là hệ thống tự hủy.
-- Khách hàng (MaVT = 1) chỉ hủy được đơn ở "Chờ thanh toán" hoặc "Chờ xác nhận".
CREATE PROCEDURE sp_HuyDon(IN p_MaDH INT, IN p_MaND INT, IN p_LyDo VARCHAR(255))
BEGIN
  DECLARE v_TT  VARCHAR(20);
  DECLARE v_VT  INT DEFAULT NULL;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

  START TRANSACTION;
  SELECT TrangThai INTO v_TT FROM DONHANG WHERE MaDH = p_MaDH FOR UPDATE;
  IF v_TT IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Khong tim thay don hang';
  END IF;
  IF v_TT NOT IN ('Chờ thanh toán','Chờ xác nhận','Đã xác nhận') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Don hang khong the huy o trang thai hien tai';
  END IF;
  IF p_MaND IS NOT NULL THEN
    SELECT MaVT INTO v_VT FROM NGUOIDUNG WHERE MaND = p_MaND;
    IF v_VT = 1 AND v_TT = 'Đã xác nhận' THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Khach hang phai lien he cua hang de huy don da xac nhan';
    END IF;
  END IF;

  UPDATE TONKHO t JOIN CT_DONHANG d ON d.MaSP = t.MaSP
     SET t.SoLuongTon = t.SoLuongTon + d.SoLuong
   WHERE d.MaDH = p_MaDH;

  UPDATE DONHANG SET TrangThai = 'Đã hủy' WHERE MaDH = p_MaDH;

  INSERT INTO LICHSU_DONHANG (MaDH, MaND, TrangThaiCu, TrangThaiMoi, ThoiGian, GhiChu)
  VALUES (p_MaDH, p_MaND, v_TT, 'Đã hủy', NOW(), p_LyDo);
  COMMIT;
END$$

-- Tự hủy các đơn chuyển khoản quá 24 giờ chưa thanh toán
CREATE PROCEDURE sp_HuyDonQuaHan()
BEGIN
  DECLARE v_id INT;
  vong: LOOP
    SET v_id = NULL;
    SELECT MaDH INTO v_id FROM DONHANG
     WHERE TrangThai = 'Chờ thanh toán' AND HanThanhToan < NOW() LIMIT 1;
    IF v_id IS NULL THEN LEAVE vong; END IF;
    CALL sp_HuyDon(v_id, NULL, 'Quá hạn thanh toán');
  END LOOP;
END$$

DELIMITER ;

-- ============================ 4. BÁO BIỂU (VIEW) ============================
-- Lọc theo kỳ: SELECT * FROM vw_BB01_DoanhThuNgay WHERE Ngay BETWEEN '2026-10-01' AND '2026-10-31';

CREATE VIEW vw_BB01_DoanhThuNgay AS
SELECT DATE(NgayHoanTat) AS Ngay, COUNT(*) AS SoDonHoanTat, SUM(TongTien) AS DoanhThu
  FROM DONHANG WHERE TrangThai = 'Hoàn tất'
 GROUP BY DATE(NgayHoanTat);

CREATE VIEW vw_BB01_DoanhThuThang AS
SELECT DATE_FORMAT(NgayHoanTat, '%Y-%m') AS Thang, COUNT(*) AS SoDonHoanTat, SUM(TongTien) AS DoanhThu
  FROM DONHANG WHERE TrangThai = 'Hoàn tất'
 GROUP BY DATE_FORMAT(NgayHoanTat, '%Y-%m');

-- BB02: tính trên mọi đơn hoàn tất; lọc kỳ thì thêm WHERE d.NgayHoanTat BETWEEN ... vào câu truy vấn trong PHP
CREATE VIEW vw_BB02_SanPhamBanChay AS
SELECT RANK() OVER (ORDER BY SUM(c.SoLuong) DESC) AS Hang,
       s.MaHang, s.TenSP,
       SUM(c.SoLuong) AS SoLuongBan,
       SUM(c.SoLuong * c.DonGia) AS TienHang
  FROM CT_DONHANG c
  JOIN DONHANG d ON d.MaDH = c.MaDH AND d.TrangThai = 'Hoàn tất'
  JOIN SANPHAM s ON s.MaSP = c.MaSP
 GROUP BY s.MaSP, s.MaHang, s.TenSP;

CREATE VIEW vw_BB03_TonKho AS
SELECT s.MaHang, s.TenSP, t.SoLuongTon, t.NguongCanhBao,
       CASE WHEN t.SoLuongTon < t.NguongCanhBao THEN 'Cảnh báo' ELSE 'Bình thường' END AS TinhTrang
  FROM TONKHO t JOIN SANPHAM s ON s.MaSP = t.MaSP;

CREATE VIEW vw_BB04_PhieuNhap AS
SELECT p.MaPN, p.NgayNhap, n.TenNCC AS NhaCungCap, u.HoTen AS NguoiLap, p.TongTien
  FROM PHIEUNHAP p
  JOIN NHACUNGCAP n ON n.MaNCC = p.MaNCC
  JOIN NGUOIDUNG u ON u.MaND = p.MaND;

-- Lọc kỳ theo NgayDat: SELECT TrangThai, SUM(SoDon) FROM vw_BB05_DonHangTheoTrangThai WHERE Ngay BETWEEN ... GROUP BY TrangThai;
CREATE VIEW vw_BB05_DonHangTheoTrangThai AS
SELECT DATE(NgayDat) AS Ngay, TrangThai, COUNT(*) AS SoDon
  FROM DONHANG GROUP BY DATE(NgayDat), TrangThai;

CREATE VIEW vw_BB06_BaoHanhDoiTra AS
SELECT DATE(NgayTao) AS Ngay, LoaiYeuCau, TrangThai, COUNT(*) AS SoYeuCau
  FROM BAOHANH GROUP BY DATE(NgayTao), LoaiYeuCau, TrangThai;

CREATE VIEW vw_BB07_BaoGia AS
SELECT DATE(NgayGui) AS Ngay,
       COUNT(*) AS SoYeuCau,
       SUM(TrangThai = 'Đã chấp nhận') AS SoDuocChapNhan,
       SUM(TrangThai = 'Hết hạn')      AS SoHetHan,
       SUM(TrangThai IN ('Mới','Đã báo giá','Đã từ chối','Không báo giá được')) AS SoConLai
  FROM BAOGIA GROUP BY DATE(NgayGui);

-- ============================ 5. DỮ LIỆU MẪU ============================
-- Lưu ý: mã hàng có đuôi "DEMO" và các giá/thông số là dữ liệu giả để chạy thử,
-- cần thay bằng dữ liệu thật (có sự cho phép) trước khi đưa vào sử dụng.

INSERT INTO VAITRO (TenVT) VALUES ('Khách hàng'),('Nhân viên bán hàng'),('Thủ kho'),('Quản trị viên');

INSERT INTO NGUOIDUNG (HoTen, Email, SoDienThoai, MatKhauBam, MaVT) VALUES
 ('Quản Trị Viên',     'admin@demo.vn',    '0900000001', '$2b$10$XZFJ0vzMiWvKMD2dS./l0eT4IotVIVfry22tVP4Xhn.KjD3IOlTRi', 4),
 ('Nhân Viên Bán Hàng','nhanvien@demo.vn', '0900000002', '$2b$10$XZFJ0vzMiWvKMD2dS./l0eT4IotVIVfry22tVP4Xhn.KjD3IOlTRi', 2),
 ('Thủ Kho',           'thukho@demo.vn',   '0900000003', '$2b$10$XZFJ0vzMiWvKMD2dS./l0eT4IotVIVfry22tVP4Xhn.KjD3IOlTRi', 3),
 ('Nguyễn Văn An',     'khach1@demo.vn',   '0900000004', '$2b$10$XZFJ0vzMiWvKMD2dS./l0eT4IotVIVfry22tVP4Xhn.KjD3IOlTRi', 1),
 ('Trần Thị Bình',     'khach2@demo.vn',   '0900000005', '$2b$10$XZFJ0vzMiWvKMD2dS./l0eT4IotVIVfry22tVP4Xhn.KjD3IOlTRi', 1);

INSERT INTO DIACHI (MaND, NguoiNhan, SoDienThoai, DiaChiChiTiet, MacDinh) VALUES
 (4, 'Nguyễn Văn An', '0900000004', '12 Nguyễn Văn Linh, Quận 7, TP. Hồ Chí Minh', 1),
 (4, 'Nguyễn Văn An', '0900000004', '45 Lê Lợi, Quận 1, TP. Hồ Chí Minh', 0),
 (5, 'Trần Thị Bình', '0900000005', '88 Trần Hưng Đạo, Quận 5, TP. Hồ Chí Minh', 1);

INSERT INTO DONGSANPHAM (TenDong) VALUES
 ('Galion'),('Mallia Senses'),('Arteor'),('Living Now'),('ELOÉ');

INSERT INTO DANHMUC (TenDM, MaDMCha) VALUES
 ('Công tắc - ổ cắm', NULL),   -- 1
 ('Ổ cắm', 1),                 -- 2
 ('Mặt công tắc', 1),          -- 3
 ('MCB', NULL),                -- 4
 ('Tủ điện', NULL),            -- 5
 ('Hộp âm sàn', NULL);         -- 6

INSERT INTO THONGSO (TenTS, DonVi, NhomTS, MaDM) VALUES
 ('Số chấu',NULL,'Tính năng và tiện ích',2),
 ('Dòng định mức','A','Thông số điện năng',2),
 ('Số module','module','Kích thước và vật liệu',3),
 ('Số cực','cực','Thông số điện năng',4),
 ('Dòng định mức','A','Thông số điện năng',4),
 ('Số module','module','Kích thước và vật liệu',5),
 ('Điện áp định mức','V','Thông số điện năng',2),
 ('Chất liệu',NULL,'Kích thước và vật liệu',3),
 ('Điện áp định mức','V','Thông số điện năng',4),
 ('Chất liệu',NULL,'Kích thước và vật liệu',6);

INSERT INTO SANPHAM (MaHang, TenSP, Slug, MaDM, MaDong, GiaNhap, GiaNiemYet, GiaBan, PhanTramGiam, DonViTinh, LienHeBaoGia, LuotXem, DaBan, PhuKien, MoTaNgan, MoTa, ThoiGianBH, HinhThucBH, SoNgayDoiTra, ChinhSachHauMai) VALUES
 ('282434-C','Ổ cắm đơn đa năng Galion 282434-C','o-cam-don-da-nang-galion-282434-c',2,1,30000,45000,45000,0,'Cái',0,120,5,'Vít, khung đỡ','Ổ cắm đa năng, dòng 16A, dòng Galion','Ổ cắm đơn đa năng dòng Galion, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('282434-C1','Ổ cắm đơn đa năng Galion 282434-C1','o-cam-don-da-nang-galion-282434-c1',2,1,30000,45000,45000,0,'Cái',0,85,0,'Vít, khung đỡ','Ổ cắm đa năng, dòng 16A, dòng Galion','Biến thể màu mặt C1 của ổ cắm đơn đa năng Galion. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('282434-C2','Ổ cắm đơn đa năng Galion 282434-C2','o-cam-don-da-nang-galion-282434-c2',2,1,30000,45000,45000,0,'Cái',0,60,0,'Vít, khung đỡ','Ổ cắm đa năng, dòng 16A, dòng Galion','Biến thể màu mặt C2 của ổ cắm đơn đa năng Galion. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('282434-C3','Ổ cắm đơn đa năng Galion 282434-C3','o-cam-don-da-nang-galion-282434-c3',2,1,30000,45000,45000,0,'Cái',0,54,0,'Vít, khung đỡ','Ổ cắm đa năng, dòng 16A, dòng Galion','Biến thể màu mặt C3 của ổ cắm đơn đa năng Galion. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('KA4804KM','Mặt công tắc Legrand Living Now 4 module (màu cát)','mat-cong-tac-living-now-4-module-ka4804km',3,4,80000,120000,120000,0,'Cái',0,210,2,'Khung đỡ, vít','Mặt 4 module, màu cát, dòng Living Now','Mặt công tắc 4 module dòng Living Now, màu cát. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('KA4804KG','Mặt công tắc Legrand Living Now 4 module (màu đen)','mat-cong-tac-living-now-4-module-ka4804kg',3,4,80000,120000,120000,0,'Cái',0,175,0,'Khung đỡ, vít','Mặt 4 module, màu đen, dòng Living Now','Mặt công tắc 4 module dòng Living Now, màu đen. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MCB-DEMO-1P-16A','Aptomat MCB 1 cực 16A (mẫu)','aptomat-mcb-1-cuc-16a-mau',4,NULL,38000,NULL,NULL,0,'Cái',1,95,0,NULL,'MCB 1 cực, 16A, bán theo báo giá','Aptomat MCB 1 cực 16A. Sản phẩm bán theo báo giá.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MCB-DEMO-2P-32A','Aptomat MCB 2 cực 32A (mẫu)','aptomat-mcb-2-cuc-32a-mau',4,NULL,120000,185000,185000,0,'Cái',0,140,0,NULL,'MCB 2 cực, 32A, cắt quá tải, ngắn mạch','Aptomat MCB 2 cực 32A. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('TUDIEN-DEMO-12M','Tủ điện âm tường 12 module (mẫu)','tu-dien-am-tuong-12-module-mau',5,NULL,380000,NULL,NULL,0,'Cái',1,70,0,NULL,'Tủ âm tường 12 module, bán theo báo giá','Tủ điện âm tường 12 module. Sản phẩm bán theo báo giá.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('TUDIEN-DEMO-18M','Tủ điện âm tường 18 module (mẫu)','tu-dien-am-tuong-18-module-mau',5,NULL,450000,650000,650000,0,'Cái',0,88,0,NULL,'Tủ âm tường 18 module, vỏ nhựa chống cháy','Tủ điện âm tường 18 module. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('AMSAN-DEMO-01','Hộp âm sàn (mẫu)','hop-am-san-mau',6,NULL,600000,890000,890000,0,'Bộ',0,46,0,'Nắp đậy, vít','Hộp âm sàn, lắp được ổ cắm điện và dữ liệu','Hộp âm sàn dùng cho văn phòng, nhà ở. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ARTEOR-DEMO-02','Ổ cắm đôi Arteor (mẫu)','o-cam-doi-arteor-mau',2,3,65000,98000,98000,0,'Cái',0,102,0,'Vít, khung đỡ','Ổ cắm đôi, 16A, dòng Arteor','Ổ cắm đôi dòng Arteor. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GALION-DEMO-CT1','Công tắc 1 chiều Galion (mẫu)','cong-tac-1-chieu-galion-mau',3,1,25000,38000,38000,0,'Cái',0,77,0,'Vít, khung đỡ','Công tắc 1 module, 1 chiều, dòng Galion','Công tắc 1 chiều dòng Galion. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ARTEOR-DEMO-CT2','Công tắc đôi Arteor (mẫu)','cong-tac-doi-arteor-mau',3,3,45000,65000,65000,0,'Cái',0,64,0,'Vít, khung đỡ','Công tắc 2 module, dòng Arteor','Công tắc đôi dòng Arteor. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MALLIA-DEMO-OC','Ổ cắm đơn Mallia Senses (mẫu)','o-cam-don-mallia-senses-mau',2,2,60000,95000,85000,10.53,'Cái',0,58,0,'Vít, khung đỡ','Ổ cắm đơn, 16A, dòng Mallia Senses, đang giảm giá','Ổ cắm đơn dòng Mallia Senses. Dữ liệu mẫu, có giá khuyến mãi.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELOE-DEMO-OC3','Ổ cắm 3 chấu ELOÉ (mẫu)','o-cam-3-chau-eloe-mau',2,5,50000,72000,72000,0,'Cái',0,49,0,'Vít, khung đỡ','Ổ cắm 3 chấu, 16A, dòng ELOÉ','Ổ cắm 3 chấu dòng ELOÉ. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MCB-DEMO-1P-10A','Aptomat MCB 1 cực 10A (mẫu)','aptomat-mcb-1-cuc-10a-mau',4,NULL,52000,78000,78000,0,'Cái',0,81,0,NULL,'MCB 1 cực, 10A, dùng cho mạch chiếu sáng','Aptomat MCB 1 cực 10A. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MCB-DEMO-3P-63A','Aptomat MCB 3 cực 63A (mẫu)','aptomat-mcb-3-cuc-63a-mau',4,NULL,NULL,NULL,NULL,0,'Cái',1,39,0,NULL,'MCB 3 cực, 63A, bán theo báo giá','Aptomat MCB 3 cực 63A. Sản phẩm bán theo báo giá.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('TUDIEN-DEMO-24M','Tủ điện âm tường 24 module (mẫu)','tu-dien-am-tuong-24-module-mau',5,NULL,900000,1400000,1250000,10.71,'Cái',0,52,0,NULL,'Tủ âm tường 24 module, đang giảm giá','Tủ điện âm tường 24 module. Dữ liệu mẫu, có giá khuyến mãi.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIVING-DEMO-KA2','Mặt công tắc Legrand Living Now 2 module (mẫu)','mat-cong-tac-living-now-2-module-mau',3,4,65000,95000,95000,0,'Cái',0,43,0,'Khung đỡ, vít','Mặt 2 module, dòng Living Now','Mặt công tắc 2 module dòng Living Now. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.');

INSERT INTO CT_THONGSO (MaSP, MaTS, GiaTri) VALUES
 (1,1,'2'),
 (1,2,'16'),
 (1,7,'250'),
 (2,1,'2'),
 (2,2,'16'),
 (2,7,'250'),
 (3,1,'2'),
 (3,2,'16'),
 (3,7,'250'),
 (4,1,'2'),
 (4,2,'16'),
 (4,7,'250'),
 (5,3,'4'),
 (5,8,'Nhựa PC'),
 (6,3,'4'),
 (6,8,'Nhựa PC'),
 (7,4,'1'),
 (7,5,'16'),
 (7,9,'230'),
 (8,4,'2'),
 (8,5,'32'),
 (8,9,'230'),
 (9,6,'12'),
 (10,6,'18'),
 (11,10,'Thép sơn tĩnh điện'),
 (12,1,'3'),
 (12,2,'16'),
 (12,7,'250'),
 (13,3,'1'),
 (13,8,'Nhựa PC'),
 (14,3,'2'),
 (14,8,'Nhựa PC'),
 (15,1,'3'),
 (15,2,'16'),
 (15,7,'250'),
 (16,1,'3'),
 (16,2,'16'),
 (16,7,'250'),
 (17,4,'1'),
 (17,5,'10'),
 (17,9,'230'),
 (18,4,'3'),
 (18,5,'63'),
 (18,9,'400'),
 (19,6,'24'),
 (20,3,'2'),
 (20,8,'Nhựa PC');

INSERT INTO HINHANH (MaSP, DuongDan, LaAnhChinh) VALUES
 (1,'uploads/products/282434-C.jpg',1),
 (2,'uploads/products/282434-C1.jpg',1),
 (3,'uploads/products/282434-C2.jpg',1),
 (5,'uploads/products/KA4804KM.jpg',1),
 (6,'uploads/products/KA4804KG.jpg',1),
 (8,'uploads/products/MCB-DEMO-2P-32A.jpg',1),
 (8,'uploads/products/MCB-DEMO-2P-32A-2.jpg',0),
 (10,'uploads/products/TUDIEN-DEMO-18M.jpg',1),
 (11,'uploads/products/AMSAN-DEMO-01.jpg',1),
 (12,'uploads/products/ARTEOR-DEMO-02.jpg',1),
 (13,'uploads/products/GALION-DEMO-CT1.jpg',1),
 (14,'uploads/products/ARTEOR-DEMO-CT2.jpg',1),
 (15,'uploads/products/MALLIA-DEMO-OC.jpg',1),
 (16,'uploads/products/ELOE-DEMO-OC3.jpg',1),
 (17,'uploads/products/MCB-DEMO-1P-10A.jpg',1),
 (19,'uploads/products/TUDIEN-DEMO-24M.jpg',1),
 (20,'uploads/products/LIVING-DEMO-KA2.jpg',1);

INSERT INTO TAILIEU (MaDong, MaSP, TenTL, DuongDan) VALUES
 (1, NULL, 'Catalogue dòng Galion',        'uploads/docs/catalogue-galion.pdf'),
 (2, NULL, 'Catalogue dòng Mallia Senses', 'uploads/docs/catalogue-mallia-senses.pdf'),
 (3, NULL, 'Catalogue dòng Arteor',        'uploads/docs/catalogue-arteor.pdf'),
 (4, NULL, 'Catalogue dòng Living Now',    'uploads/docs/catalogue-living-now.pdf'),
 (5, NULL, 'Catalogue dòng ELOÉ',          'uploads/docs/catalogue-eloe.pdf'),
 (NULL, 8, 'Thông số kỹ thuật MCB 2P 32A', 'uploads/docs/mcb-2p-32a.pdf'),
 (NULL, 10,'Bản vẽ kỹ thuật tủ điện 18 module', 'uploads/docs/tu-dien-18m.pdf'),
 (NULL, 18,'Thông số kỹ thuật MCB 3P 63A', 'uploads/docs/mcb-3p-63a.pdf');

INSERT INTO SANPHAM_LIENQUAN (MaSP, MaSPLienQuan, LoaiGoiY) VALUES
 (1,2,'Cùng dòng sản phẩm'),
 (1,3,'Cùng dòng sản phẩm'),
 (1,4,'Cùng dòng sản phẩm'),
 (1,12,'Cùng phân khúc'),
 (1,15,'Cùng phân khúc'),
 (1,13,'Mua kèm'),
 (2,1,'Cùng dòng sản phẩm'),
 (2,3,'Cùng dòng sản phẩm'),
 (3,1,'Cùng dòng sản phẩm'),
 (3,4,'Cùng dòng sản phẩm'),
 (4,1,'Cùng dòng sản phẩm'),
 (4,2,'Cùng dòng sản phẩm'),
 (5,6,'Cùng dòng sản phẩm'),
 (5,20,'Cùng dòng sản phẩm'),
 (5,1,'Mua kèm'),
 (6,5,'Cùng dòng sản phẩm'),
 (6,20,'Cùng dòng sản phẩm'),
 (6,14,'Cùng phân khúc'),
 (7,8,'Cùng phân khúc'),
 (7,17,'Cùng phân khúc'),
 (7,9,'Mua kèm'),
 (8,7,'Cùng phân khúc'),
 (8,17,'Cùng phân khúc'),
 (8,10,'Mua kèm'),
 (17,7,'Cùng phân khúc'),
 (17,8,'Cùng phân khúc'),
 (18,8,'Cùng phân khúc'),
 (9,10,'Cùng phân khúc'),
 (9,19,'Cùng phân khúc'),
 (10,9,'Cùng phân khúc'),
 (10,19,'Cùng phân khúc'),
 (10,8,'Mua kèm'),
 (19,10,'Cùng phân khúc'),
 (19,9,'Cùng phân khúc'),
 (11,1,'Mua kèm'),
 (12,14,'Cùng dòng sản phẩm'),
 (12,1,'Cùng phân khúc'),
 (13,14,'Cùng phân khúc'),
 (13,1,'Mua kèm'),
 (14,13,'Cùng phân khúc'),
 (14,12,'Cùng dòng sản phẩm'),
 (15,16,'Cùng phân khúc'),
 (15,1,'Cùng phân khúc'),
 (16,15,'Cùng phân khúc'),
 (16,1,'Cùng phân khúc'),
 (20,5,'Cùng dòng sản phẩm'),
 (20,6,'Cùng dòng sản phẩm');

INSERT INTO NHACUNGCAP (TenNCC, SoDienThoai, DiaChi) VALUES
 ('Công ty TNHH Phân phối Thiết bị Điện Mẫu A','0281234567','10 Võ Văn Kiệt, Quận 1, TP. Hồ Chí Minh'),
 ('Công ty CP Thiết bị Điện Mẫu B','0287654321','25 Nguyễn Thị Minh Khai, Quận 3, TP. Hồ Chí Minh');

INSERT INTO PHIEUNHAP (MaNCC, MaND, NgayNhap, TongTien) VALUES
 (1, 3, '2026-10-01 08:30:00', 14000000),
 (2, 3, '2026-10-15 09:00:00', 22200000),
 (1, 3, '2026-10-25 10:00:00', 26700000);

INSERT INTO CT_PHIEUNHAP (MaPN, MaSP, SoLuong, GiaNhap) VALUES
 (1,1,100,30000),(1,2,100,30000),(1,5,50,80000),(1,6,50,80000),
 (2,8,60,120000),(2,10,20,450000),(2,11,10,600000),
 (3,13,80,25000),(3,14,40,45000),(3,15,30,60000),(3,16,50,50000),
 (3,17,100,52000),(3,19,12,900000),(3,20,40,65000);

-- Tồn kho = nhập - bán (đơn chưa hủy) +/- kiểm kê; SP 3,4,7,9,12,18 lấy số tồn ban đầu
INSERT INTO TONKHO (MaSP, SoLuongTon, NguongCanhBao) VALUES
 (1,94,10),(2,97,10),(3,40,10),(4,30,10),(5,48,10),(6,50,10),
 (7,15,10),(8,56,10),(9,8,10),(10,19,5),(11,10,3),(12,25,10),
 (13,80,10),(14,40,10),(15,30,10),(16,50,10),(17,100,10),(18,12,5),(19,12,3),(20,40,10);

-- ===================== THÊM 300 SẢN PHẨM LEGRAND (dữ liệu mẫu) =====================
-- Phân bố: Ổ cắm 90, Mặt công tắc 110, MCB 50, Tủ điện 30, Hộp âm sàn 20
START TRANSACTION;

INSERT INTO SANPHAM (MaHang, TenSP, Slug, MaDM, MaDong, GiaNhap, GiaNiemYet, GiaBan, PhanTramGiam, DonViTinh, LienHeBaoGia, LuotXem, DaBan, PhuKien, MoTaNgan, MoTa, ThoiGianBH, HinhThucBH, SoNgayDoiTra, ChinhSachHauMai) VALUES
 ('ART-OC2-B','Ổ cắm đơn 2 chấu Arteor màu đen','o-cam-don-2-chau-arteor-mau-den',2,3,40000,61000,61000,0,'Cái',0,42,0,'Vít, khung đỡ','Ổ cắm đơn 2 chấu, 16A, dòng Arteor, màu đen','Ổ cắm đơn 2 chấu dòng Arteor của Legrand, màu đen, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-OC2-W','Ổ cắm đơn 2 chấu Arteor màu trắng','o-cam-don-2-chau-arteor-mau-trang',2,3,43000,61000,61000,0,'Cái',0,236,0,'Vít, khung đỡ','Ổ cắm đơn 2 chấu, 16A, dòng Arteor, màu trắng','Ổ cắm đơn 2 chấu dòng Arteor của Legrand, màu trắng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-OC2-Y','Ổ cắm đơn 2 chấu Arteor màu vàng đồng','o-cam-don-2-chau-arteor-mau-vang-dong',2,3,38000,61000,58000,4.92,'Cái',0,264,0,'Vít, khung đỡ','Ổ cắm đơn 2 chấu, 16A, dòng Arteor, màu vàng đồng','Ổ cắm đơn 2 chấu dòng Arteor của Legrand, màu vàng đồng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-OC3-B','Ổ cắm đơn 3 chấu Arteor màu đen','o-cam-don-3-chau-arteor-mau-den',2,3,56000,83000,83000,0,'Cái',0,41,0,'Vít, khung đỡ','Ổ cắm đơn 3 chấu, 16A, dòng Arteor, màu đen','Ổ cắm đơn 3 chấu dòng Arteor của Legrand, màu đen, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-OC3-W','Ổ cắm đơn 3 chấu Arteor màu trắng','o-cam-don-3-chau-arteor-mau-trang',2,3,57000,83000,83000,0,'Cái',0,239,0,'Vít, khung đỡ','Ổ cắm đơn 3 chấu, 16A, dòng Arteor, màu trắng','Ổ cắm đơn 3 chấu dòng Arteor của Legrand, màu trắng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-OC3-Y','Ổ cắm đơn 3 chấu Arteor màu vàng đồng','o-cam-don-3-chau-arteor-mau-vang-dong',2,3,52000,83000,83000,0,'Cái',0,253,0,'Vít, khung đỡ','Ổ cắm đơn 3 chấu, 16A, dòng Arteor, màu vàng đồng','Ổ cắm đơn 3 chấu dòng Arteor của Legrand, màu vàng đồng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-OCDN-W','Ổ cắm đơn đa năng Arteor màu trắng','o-cam-don-da-nang-arteor-mau-trang',2,3,52000,72000,61000,15.28,'Cái',0,189,0,'Vít, khung đỡ','Ổ cắm đơn đa năng, 16A, dòng Arteor, màu trắng','Ổ cắm đơn đa năng dòng Arteor của Legrand, màu trắng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-OCDN-Y','Ổ cắm đơn đa năng Arteor màu vàng đồng','o-cam-don-da-nang-arteor-mau-vang-dong',2,3,49000,72000,72000,0,'Cái',0,60,0,'Vít, khung đỡ','Ổ cắm đơn đa năng, 16A, dòng Arteor, màu vàng đồng','Ổ cắm đơn đa năng dòng Arteor của Legrand, màu vàng đồng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-OCUSB-S','Ổ cắm có cổng sạc USB Arteor màu bạc','o-cam-co-cong-sac-usb-arteor-mau-bac',2,3,271000,416000,416000,0,'Cái',0,34,0,'Vít, khung đỡ','Ổ cắm có cổng sạc USB, 16A, dòng Arteor, màu bạc','Ổ cắm có cổng sạc USB dòng Arteor của Legrand, màu bạc, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-OCUSB-Y','Ổ cắm có cổng sạc USB Arteor màu vàng đồng','o-cam-co-cong-sac-usb-arteor-mau-vang-dong',2,3,290000,416000,416000,0,'Cái',0,218,0,'Vít, khung đỡ','Ổ cắm có cổng sạc USB, 16A, dòng Arteor, màu vàng đồng','Ổ cắm có cổng sạc USB dòng Arteor của Legrand, màu vàng đồng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-OD2-S','Ổ cắm đôi 2 chấu Arteor màu bạc','o-cam-doi-2-chau-arteor-mau-bac',2,3,77000,115000,115000,0,'Cái',0,102,0,'Vít, khung đỡ','Ổ cắm đôi 2 chấu, 16A, dòng Arteor, màu bạc','Ổ cắm đôi 2 chấu dòng Arteor của Legrand, màu bạc, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-OD2-W','Ổ cắm đôi 2 chấu Arteor màu trắng','o-cam-doi-2-chau-arteor-mau-trang',2,3,73000,115000,115000,0,'Cái',0,229,0,'Vít, khung đỡ','Ổ cắm đôi 2 chấu, 16A, dòng Arteor, màu trắng','Ổ cắm đôi 2 chấu dòng Arteor của Legrand, màu trắng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-OD3-B','Ổ cắm đôi 3 chấu Arteor màu đen','o-cam-doi-3-chau-arteor-mau-den',2,3,96000,141000,141000,0,'Cái',0,45,0,'Vít, khung đỡ','Ổ cắm đôi 3 chấu, 16A, dòng Arteor, màu đen','Ổ cắm đôi 3 chấu dòng Arteor của Legrand, màu đen, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-OD3-Y','Ổ cắm đôi 3 chấu Arteor màu vàng đồng','o-cam-doi-3-chau-arteor-mau-vang-dong',2,3,100000,141000,141000,0,'Cái',0,140,0,'Vít, khung đỡ','Ổ cắm đôi 3 chấu, 16A, dòng Arteor, màu vàng đồng','Ổ cắm đôi 3 chấu dòng Arteor của Legrand, màu vàng đồng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-ORJ11-B','Ổ cắm điện thoại RJ11 Arteor màu đen','o-cam-dien-thoai-rj11-arteor-mau-den',2,3,65000,104000,104000,0,'Cái',0,289,0,'Vít, khung đỡ','Ổ cắm điện thoại RJ11, dòng Arteor, màu đen','Ổ cắm điện thoại RJ11 dòng Arteor của Legrand, màu đen, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-ORJ11-S','Ổ cắm điện thoại RJ11 Arteor màu bạc','o-cam-dien-thoai-rj11-arteor-mau-bac',2,3,74000,104000,104000,0,'Cái',0,278,0,'Vít, khung đỡ','Ổ cắm điện thoại RJ11, dòng Arteor, màu bạc','Ổ cắm điện thoại RJ11 dòng Arteor của Legrand, màu bạc, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-ORJ11-W','Ổ cắm điện thoại RJ11 Arteor màu trắng','o-cam-dien-thoai-rj11-arteor-mau-trang',2,3,74000,104000,104000,0,'Cái',0,137,0,'Vít, khung đỡ','Ổ cắm điện thoại RJ11, dòng Arteor, màu trắng','Ổ cắm điện thoại RJ11 dòng Arteor của Legrand, màu trắng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-ORJ11-Y','Ổ cắm điện thoại RJ11 Arteor màu vàng đồng','o-cam-dien-thoai-rj11-arteor-mau-vang-dong',2,3,69000,104000,104000,0,'Cái',0,227,0,'Vít, khung đỡ','Ổ cắm điện thoại RJ11, dòng Arteor, màu vàng đồng','Ổ cắm điện thoại RJ11 dòng Arteor của Legrand, màu vàng đồng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-ORJ45-B','Ổ cắm mạng RJ45 Cat6 Arteor màu đen','o-cam-mang-rj45-cat6-arteor-mau-den',2,3,118000,176000,176000,0,'Cái',0,65,0,'Vít, khung đỡ','Ổ cắm mạng RJ45 Cat6, dòng Arteor, màu đen','Ổ cắm mạng RJ45 Cat6 dòng Arteor của Legrand, màu đen, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-ORJ45-S','Ổ cắm mạng RJ45 Cat6 Arteor màu bạc','o-cam-mang-rj45-cat6-arteor-mau-bac',2,3,109000,176000,176000,0,'Cái',0,189,0,'Vít, khung đỡ','Ổ cắm mạng RJ45 Cat6, dòng Arteor, màu bạc','Ổ cắm mạng RJ45 Cat6 dòng Arteor của Legrand, màu bạc, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-ORJ45-W','Ổ cắm mạng RJ45 Cat6 Arteor màu trắng','o-cam-mang-rj45-cat6-arteor-mau-trang',2,3,110000,176000,167000,5.11,'Cái',0,96,0,'Vít, khung đỡ','Ổ cắm mạng RJ45 Cat6, dòng Arteor, màu trắng','Ổ cắm mạng RJ45 Cat6 dòng Arteor của Legrand, màu trắng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-ORJ45-Y','Ổ cắm mạng RJ45 Cat6 Arteor màu vàng đồng','o-cam-mang-rj45-cat6-arteor-mau-vang-dong',2,3,115000,176000,176000,0,'Cái',0,15,0,'Vít, khung đỡ','Ổ cắm mạng RJ45 Cat6, dòng Arteor, màu vàng đồng','Ổ cắm mạng RJ45 Cat6 dòng Arteor của Legrand, màu vàng đồng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-OTV-S','Ổ cắm TV Arteor màu bạc','o-cam-tv-arteor-mau-bac',2,3,60000,96000,96000,0,'Cái',0,82,0,'Vít, khung đỡ','Ổ cắm TV, dòng Arteor, màu bạc','Ổ cắm TV dòng Arteor của Legrand, màu bạc, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-OTV-W','Ổ cắm TV Arteor màu trắng','o-cam-tv-arteor-mau-trang',2,3,63000,96000,96000,0,'Cái',0,167,0,'Vít, khung đỡ','Ổ cắm TV, dòng Arteor, màu trắng','Ổ cắm TV dòng Arteor của Legrand, màu trắng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-OC2-G','Ổ cắm đơn 2 chấu ELOÉ màu xám','o-cam-don-2-chau-eloe-mau-xam',2,5,27000,42000,42000,0,'Cái',0,142,0,'Vít, khung đỡ','Ổ cắm đơn 2 chấu, 16A, dòng ELOÉ, màu xám','Ổ cắm đơn 2 chấu dòng ELOÉ của Legrand, màu xám, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-OC2-W','Ổ cắm đơn 2 chấu ELOÉ màu trắng','o-cam-don-2-chau-eloe-mau-trang',2,5,28000,42000,37000,11.9,'Cái',0,232,0,'Vít, khung đỡ','Ổ cắm đơn 2 chấu, 16A, dòng ELOÉ, màu trắng','Ổ cắm đơn 2 chấu dòng ELOÉ của Legrand, màu trắng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-OC2-Y','Ổ cắm đơn 2 chấu ELOÉ màu vàng','o-cam-don-2-chau-eloe-mau-vang',2,5,27000,42000,42000,0,'Cái',0,62,0,'Vít, khung đỡ','Ổ cắm đơn 2 chấu, 16A, dòng ELOÉ, màu vàng','Ổ cắm đơn 2 chấu dòng ELOÉ của Legrand, màu vàng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-OC3-W','Ổ cắm đơn 3 chấu ELOÉ màu trắng','o-cam-don-3-chau-eloe-mau-trang',2,5,38000,57000,57000,0,'Cái',0,125,0,'Vít, khung đỡ','Ổ cắm đơn 3 chấu, 16A, dòng ELOÉ, màu trắng','Ổ cắm đơn 3 chấu dòng ELOÉ của Legrand, màu trắng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-OC3-Y','Ổ cắm đơn 3 chấu ELOÉ màu vàng','o-cam-don-3-chau-eloe-mau-vang',2,5,39000,57000,57000,0,'Cái',0,196,0,'Vít, khung đỡ','Ổ cắm đơn 3 chấu, 16A, dòng ELOÉ, màu vàng','Ổ cắm đơn 3 chấu dòng ELOÉ của Legrand, màu vàng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-OCDN-G','Ổ cắm đơn đa năng ELOÉ màu xám','o-cam-don-da-nang-eloe-mau-xam',2,5,31000,50000,50000,0,'Cái',0,48,0,'Vít, khung đỡ','Ổ cắm đơn đa năng, 16A, dòng ELOÉ, màu xám','Ổ cắm đơn đa năng dòng ELOÉ của Legrand, màu xám, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-OCDN-W','Ổ cắm đơn đa năng ELOÉ màu trắng','o-cam-don-da-nang-eloe-mau-trang',2,5,32000,50000,50000,0,'Cái',0,220,0,'Vít, khung đỡ','Ổ cắm đơn đa năng, 16A, dòng ELOÉ, màu trắng','Ổ cắm đơn đa năng dòng ELOÉ của Legrand, màu trắng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-OCDN-Y','Ổ cắm đơn đa năng ELOÉ màu vàng','o-cam-don-da-nang-eloe-mau-vang',2,5,31000,50000,50000,0,'Cái',0,52,0,'Vít, khung đỡ','Ổ cắm đơn đa năng, 16A, dòng ELOÉ, màu vàng','Ổ cắm đơn đa năng dòng ELOÉ của Legrand, màu vàng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-OCUSB-G','Ổ cắm có cổng sạc USB ELOÉ màu xám','o-cam-co-cong-sac-usb-eloe-mau-xam',2,5,201000,286000,286000,0,'Cái',0,145,0,'Vít, khung đỡ','Ổ cắm có cổng sạc USB, 16A, dòng ELOÉ, màu xám','Ổ cắm có cổng sạc USB dòng ELOÉ của Legrand, màu xám, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-OCUSB-W','Ổ cắm có cổng sạc USB ELOÉ màu trắng','o-cam-co-cong-sac-usb-eloe-mau-trang',2,5,199000,286000,286000,0,'Cái',0,173,0,'Vít, khung đỡ','Ổ cắm có cổng sạc USB, 16A, dòng ELOÉ, màu trắng','Ổ cắm có cổng sạc USB dòng ELOÉ của Legrand, màu trắng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-OD3-Y','Ổ cắm đôi 3 chấu ELOÉ màu vàng','o-cam-doi-3-chau-eloe-mau-vang',2,5,67000,97000,97000,0,'Cái',0,228,0,'Vít, khung đỡ','Ổ cắm đôi 3 chấu, 16A, dòng ELOÉ, màu vàng','Ổ cắm đôi 3 chấu dòng ELOÉ của Legrand, màu vàng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-ORJ11-W','Ổ cắm điện thoại RJ11 ELOÉ màu trắng','o-cam-dien-thoai-rj11-eloe-mau-trang',2,5,46000,72000,72000,0,'Cái',0,169,0,'Vít, khung đỡ','Ổ cắm điện thoại RJ11, dòng ELOÉ, màu trắng','Ổ cắm điện thoại RJ11 dòng ELOÉ của Legrand, màu trắng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-ORJ11-Y','Ổ cắm điện thoại RJ11 ELOÉ màu vàng','o-cam-dien-thoai-rj11-eloe-mau-vang',2,5,50000,72000,72000,0,'Cái',0,129,0,'Vít, khung đỡ','Ổ cắm điện thoại RJ11, dòng ELOÉ, màu vàng','Ổ cắm điện thoại RJ11 dòng ELOÉ của Legrand, màu vàng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-ORJ45-G','Ổ cắm mạng RJ45 Cat6 ELOÉ màu xám','o-cam-mang-rj45-cat6-eloe-mau-xam',2,5,87000,121000,121000,0,'Cái',0,278,0,'Vít, khung đỡ','Ổ cắm mạng RJ45 Cat6, dòng ELOÉ, màu xám','Ổ cắm mạng RJ45 Cat6 dòng ELOÉ của Legrand, màu xám, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-ORJ45-Y','Ổ cắm mạng RJ45 Cat6 ELOÉ màu vàng','o-cam-mang-rj45-cat6-eloe-mau-vang',2,5,85000,121000,121000,0,'Cái',0,102,0,'Vít, khung đỡ','Ổ cắm mạng RJ45 Cat6, dòng ELOÉ, màu vàng','Ổ cắm mạng RJ45 Cat6 dòng ELOÉ của Legrand, màu vàng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-OTV-G','Ổ cắm TV ELOÉ màu xám','o-cam-tv-eloe-mau-xam',2,5,44000,66000,66000,0,'Cái',0,280,0,'Vít, khung đỡ','Ổ cắm TV, dòng ELOÉ, màu xám','Ổ cắm TV dòng ELOÉ của Legrand, màu xám, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-OTV-W','Ổ cắm TV ELOÉ màu trắng','o-cam-tv-eloe-mau-trang',2,5,41000,66000,66000,0,'Cái',0,224,0,'Vít, khung đỡ','Ổ cắm TV, dòng ELOÉ, màu trắng','Ổ cắm TV dòng ELOÉ của Legrand, màu trắng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-OTV-Y','Ổ cắm TV ELOÉ màu vàng','o-cam-tv-eloe-mau-vang',2,5,43000,66000,66000,0,'Cái',0,139,0,'Vít, khung đỡ','Ổ cắm TV, dòng ELOÉ, màu vàng','Ổ cắm TV dòng ELOÉ của Legrand, màu vàng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-OC2-K','Ổ cắm đơn 2 chấu Galion màu kem','o-cam-don-2-chau-galion-mau-kem',2,1,25000,38000,38000,0,'Cái',0,27,0,'Vít, khung đỡ','Ổ cắm đơn 2 chấu, 16A, dòng Galion, màu kem','Ổ cắm đơn 2 chấu dòng Galion của Legrand, màu kem, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-OC3-K','Ổ cắm đơn 3 chấu Galion màu kem','o-cam-don-3-chau-galion-mau-kem',2,1,34000,52000,52000,0,'Cái',0,294,0,'Vít, khung đỡ','Ổ cắm đơn 3 chấu, 16A, dòng Galion, màu kem','Ổ cắm đơn 3 chấu dòng Galion của Legrand, màu kem, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-OC3-W','Ổ cắm đơn 3 chấu Galion màu trắng','o-cam-don-3-chau-galion-mau-trang',2,1,34000,52000,52000,0,'Cái',0,138,0,'Vít, khung đỡ','Ổ cắm đơn 3 chấu, 16A, dòng Galion, màu trắng','Ổ cắm đơn 3 chấu dòng Galion của Legrand, màu trắng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-OCDN-G','Ổ cắm đơn đa năng Galion màu xám','o-cam-don-da-nang-galion-mau-xam',2,1,28000,45000,45000,0,'Cái',0,279,0,'Vít, khung đỡ','Ổ cắm đơn đa năng, 16A, dòng Galion, màu xám','Ổ cắm đơn đa năng dòng Galion của Legrand, màu xám, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-OCDN-W','Ổ cắm đơn đa năng Galion màu trắng','o-cam-don-da-nang-galion-mau-trang',2,1,31000,45000,45000,0,'Cái',0,245,0,'Vít, khung đỡ','Ổ cắm đơn đa năng, 16A, dòng Galion, màu trắng','Ổ cắm đơn đa năng dòng Galion của Legrand, màu trắng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-OCUSB-W','Ổ cắm có cổng sạc USB Galion màu trắng','o-cam-co-cong-sac-usb-galion-mau-trang',2,1,183000,260000,260000,0,'Cái',0,158,0,'Vít, khung đỡ','Ổ cắm có cổng sạc USB, 16A, dòng Galion, màu trắng','Ổ cắm có cổng sạc USB dòng Galion của Legrand, màu trắng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-OD2-G','Ổ cắm đôi 2 chấu Galion màu xám','o-cam-doi-2-chau-galion-mau-xam',2,1,52000,72000,72000,0,'Cái',0,221,0,'Vít, khung đỡ','Ổ cắm đôi 2 chấu, 16A, dòng Galion, màu xám','Ổ cắm đôi 2 chấu dòng Galion của Legrand, màu xám, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-OD2-K','Ổ cắm đôi 2 chấu Galion màu kem','o-cam-doi-2-chau-galion-mau-kem',2,1,49000,72000,72000,0,'Cái',0,143,0,'Vít, khung đỡ','Ổ cắm đôi 2 chấu, 16A, dòng Galion, màu kem','Ổ cắm đôi 2 chấu dòng Galion của Legrand, màu kem, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-OD3-K','Ổ cắm đôi 3 chấu Galion màu kem','o-cam-doi-3-chau-galion-mau-kem',2,1,61000,88000,88000,0,'Cái',0,116,0,'Vít, khung đỡ','Ổ cắm đôi 3 chấu, 16A, dòng Galion, màu kem','Ổ cắm đôi 3 chấu dòng Galion của Legrand, màu kem, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-ORJ11-K','Ổ cắm điện thoại RJ11 Galion màu kem','o-cam-dien-thoai-rj11-galion-mau-kem',2,1,45000,65000,65000,0,'Cái',0,236,0,'Vít, khung đỡ','Ổ cắm điện thoại RJ11, dòng Galion, màu kem','Ổ cắm điện thoại RJ11 dòng Galion của Legrand, màu kem, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-ORJ45-K','Ổ cắm mạng RJ45 Cat6 Galion màu kem','o-cam-mang-rj45-cat6-galion-mau-kem',2,1,72000,110000,110000,0,'Cái',0,93,0,'Vít, khung đỡ','Ổ cắm mạng RJ45 Cat6, dòng Galion, màu kem','Ổ cắm mạng RJ45 Cat6 dòng Galion của Legrand, màu kem, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-OTV-G','Ổ cắm TV Galion màu xám','o-cam-tv-galion-mau-xam',2,1,41000,60000,60000,0,'Cái',0,193,0,'Vít, khung đỡ','Ổ cắm TV, dòng Galion, màu xám','Ổ cắm TV dòng Galion của Legrand, màu xám, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-OTV-K','Ổ cắm TV Galion màu kem','o-cam-tv-galion-mau-kem',2,1,40000,60000,60000,0,'Cái',0,274,0,'Vít, khung đỡ','Ổ cắm TV, dòng Galion, màu kem','Ổ cắm TV dòng Galion của Legrand, màu kem, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-OTV-W','Ổ cắm TV Galion màu trắng','o-cam-tv-galion-mau-trang',2,1,41000,60000,54000,10.0,'Cái',0,168,0,'Vít, khung đỡ','Ổ cắm TV, dòng Galion, màu trắng','Ổ cắm TV dòng Galion của Legrand, màu trắng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-OC2-M','Ổ cắm đơn 2 chấu Living Now màu cát','o-cam-don-2-chau-living-now-mau-cat',2,4,30000,46000,46000,0,'Cái',0,145,0,'Vít, khung đỡ','Ổ cắm đơn 2 chấu, 16A, dòng Living Now, màu cát','Ổ cắm đơn 2 chấu dòng Living Now của Legrand, màu cát, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-OC2-W','Ổ cắm đơn 2 chấu Living Now màu trắng','o-cam-don-2-chau-living-now-mau-trang',2,4,30000,46000,46000,0,'Cái',0,169,0,'Vít, khung đỡ','Ổ cắm đơn 2 chấu, 16A, dòng Living Now, màu trắng','Ổ cắm đơn 2 chấu dòng Living Now của Legrand, màu trắng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-OC3-G','Ổ cắm đơn 3 chấu Living Now màu đen','o-cam-don-3-chau-living-now-mau-den',2,4,39000,62000,62000,0,'Cái',0,66,0,'Vít, khung đỡ','Ổ cắm đơn 3 chấu, 16A, dòng Living Now, màu đen','Ổ cắm đơn 3 chấu dòng Living Now của Legrand, màu đen, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-OCDN-G','Ổ cắm đơn đa năng Living Now màu đen','o-cam-don-da-nang-living-now-mau-den',2,4,39000,54000,54000,0,'Cái',0,136,0,'Vít, khung đỡ','Ổ cắm đơn đa năng, 16A, dòng Living Now, màu đen','Ổ cắm đơn đa năng dòng Living Now của Legrand, màu đen, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-OCDN-M','Ổ cắm đơn đa năng Living Now màu cát','o-cam-don-da-nang-living-now-mau-cat',2,4,37000,54000,54000,0,'Cái',0,10,0,'Vít, khung đỡ','Ổ cắm đơn đa năng, 16A, dòng Living Now, màu cát','Ổ cắm đơn đa năng dòng Living Now của Legrand, màu cát, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-OCDN-W','Ổ cắm đơn đa năng Living Now màu trắng','o-cam-don-da-nang-living-now-mau-trang',2,4,37000,54000,54000,0,'Cái',0,111,0,'Vít, khung đỡ','Ổ cắm đơn đa năng, 16A, dòng Living Now, màu trắng','Ổ cắm đơn đa năng dòng Living Now của Legrand, màu trắng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-OD2-M','Ổ cắm đôi 2 chấu Living Now màu cát','o-cam-doi-2-chau-living-now-mau-cat',2,4,59000,86000,86000,0,'Cái',0,182,0,'Vít, khung đỡ','Ổ cắm đôi 2 chấu, 16A, dòng Living Now, màu cát','Ổ cắm đôi 2 chấu dòng Living Now của Legrand, màu cát, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-OD3-W','Ổ cắm đôi 3 chấu Living Now màu trắng','o-cam-doi-3-chau-living-now-mau-trang',2,4,69000,106000,106000,0,'Cái',0,172,0,'Vít, khung đỡ','Ổ cắm đôi 3 chấu, 16A, dòng Living Now, màu trắng','Ổ cắm đôi 3 chấu dòng Living Now của Legrand, màu trắng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-ORJ11-M','Ổ cắm điện thoại RJ11 Living Now màu cát','o-cam-dien-thoai-rj11-living-now-mau-cat',2,4,51000,78000,78000,0,'Cái',0,72,0,'Vít, khung đỡ','Ổ cắm điện thoại RJ11, dòng Living Now, màu cát','Ổ cắm điện thoại RJ11 dòng Living Now của Legrand, màu cát, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-ORJ11-W','Ổ cắm điện thoại RJ11 Living Now màu trắng','o-cam-dien-thoai-rj11-living-now-mau-trang',2,4,50000,78000,78000,0,'Cái',0,182,0,'Vít, khung đỡ','Ổ cắm điện thoại RJ11, dòng Living Now, màu trắng','Ổ cắm điện thoại RJ11 dòng Living Now của Legrand, màu trắng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-ORJ45-G','Ổ cắm mạng RJ45 Cat6 Living Now màu đen','o-cam-mang-rj45-cat6-living-now-mau-den',2,4,93000,132000,116000,12.12,'Cái',0,217,0,'Vít, khung đỡ','Ổ cắm mạng RJ45 Cat6, dòng Living Now, màu đen','Ổ cắm mạng RJ45 Cat6 dòng Living Now của Legrand, màu đen, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-ORJ45-M','Ổ cắm mạng RJ45 Cat6 Living Now màu cát','o-cam-mang-rj45-cat6-living-now-mau-cat',2,4,85000,132000,132000,0,'Cái',0,227,0,'Vít, khung đỡ','Ổ cắm mạng RJ45 Cat6, dòng Living Now, màu cát','Ổ cắm mạng RJ45 Cat6 dòng Living Now của Legrand, màu cát, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-ORJ45-W','Ổ cắm mạng RJ45 Cat6 Living Now màu trắng','o-cam-mang-rj45-cat6-living-now-mau-trang',2,4,83000,132000,132000,0,'Cái',0,246,0,'Vít, khung đỡ','Ổ cắm mạng RJ45 Cat6, dòng Living Now, màu trắng','Ổ cắm mạng RJ45 Cat6 dòng Living Now của Legrand, màu trắng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-OTV-M','Ổ cắm TV Living Now màu cát','o-cam-tv-living-now-mau-cat',2,4,47000,72000,72000,0,'Cái',0,202,0,'Vít, khung đỡ','Ổ cắm TV, dòng Living Now, màu cát','Ổ cắm TV dòng Living Now của Legrand, màu cát, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-OTV-W','Ổ cắm TV Living Now màu trắng','o-cam-tv-living-now-mau-trang',2,4,49000,72000,61000,15.28,'Cái',0,64,0,'Vít, khung đỡ','Ổ cắm TV, dòng Living Now, màu trắng','Ổ cắm TV dòng Living Now của Legrand, màu trắng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-OC2-B','Ổ cắm đơn 2 chấu Mallia Senses màu đen mờ','o-cam-don-2-chau-mallia-senses-mau-den-mo',2,2,32000,49000,49000,0,'Cái',0,200,0,'Vít, khung đỡ','Ổ cắm đơn 2 chấu, 16A, dòng Mallia Senses, màu đen mờ','Ổ cắm đơn 2 chấu dòng Mallia Senses của Legrand, màu đen mờ, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-OC2-Y','Ổ cắm đơn 2 chấu Mallia Senses màu vàng đồng','o-cam-don-2-chau-mallia-senses-mau-vang-dong',2,2,33000,49000,49000,0,'Cái',0,230,0,'Vít, khung đỡ','Ổ cắm đơn 2 chấu, 16A, dòng Mallia Senses, màu vàng đồng','Ổ cắm đơn 2 chấu dòng Mallia Senses của Legrand, màu vàng đồng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-OC3-W','Ổ cắm đơn 3 chấu Mallia Senses màu trắng','o-cam-don-3-chau-mallia-senses-mau-trang',2,2,46000,68000,68000,0,'Cái',0,241,0,'Vít, khung đỡ','Ổ cắm đơn 3 chấu, 16A, dòng Mallia Senses, màu trắng','Ổ cắm đơn 3 chấu dòng Mallia Senses của Legrand, màu trắng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-OC3-Y','Ổ cắm đơn 3 chấu Mallia Senses màu vàng đồng','o-cam-don-3-chau-mallia-senses-mau-vang-dong',2,2,44000,68000,68000,0,'Cái',0,176,0,'Vít, khung đỡ','Ổ cắm đơn 3 chấu, 16A, dòng Mallia Senses, màu vàng đồng','Ổ cắm đơn 3 chấu dòng Mallia Senses của Legrand, màu vàng đồng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-OCDN-W','Ổ cắm đơn đa năng Mallia Senses màu trắng','o-cam-don-da-nang-mallia-senses-mau-trang',2,2,39000,58000,58000,0,'Cái',0,203,0,'Vít, khung đỡ','Ổ cắm đơn đa năng, 16A, dòng Mallia Senses, màu trắng','Ổ cắm đơn đa năng dòng Mallia Senses của Legrand, màu trắng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-OCDN-Y','Ổ cắm đơn đa năng Mallia Senses màu vàng đồng','o-cam-don-da-nang-mallia-senses-mau-vang-dong',2,2,41000,58000,58000,0,'Cái',0,193,0,'Vít, khung đỡ','Ổ cắm đơn đa năng, 16A, dòng Mallia Senses, màu vàng đồng','Ổ cắm đơn đa năng dòng Mallia Senses của Legrand, màu vàng đồng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-OCUSB-B','Ổ cắm có cổng sạc USB Mallia Senses màu đen mờ','o-cam-co-cong-sac-usb-mallia-senses-mau-den-mo',2,2,239000,338000,338000,0,'Cái',0,17,0,'Vít, khung đỡ','Ổ cắm có cổng sạc USB, 16A, dòng Mallia Senses, màu đen mờ','Ổ cắm có cổng sạc USB dòng Mallia Senses của Legrand, màu đen mờ, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-OCUSB-W','Ổ cắm có cổng sạc USB Mallia Senses màu trắng','o-cam-co-cong-sac-usb-mallia-senses-mau-trang',2,2,241000,338000,338000,0,'Cái',0,192,0,'Vít, khung đỡ','Ổ cắm có cổng sạc USB, 16A, dòng Mallia Senses, màu trắng','Ổ cắm có cổng sạc USB dòng Mallia Senses của Legrand, màu trắng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-OCUSB-Y','Ổ cắm có cổng sạc USB Mallia Senses màu vàng đồng','o-cam-co-cong-sac-usb-mallia-senses-mau-vang-dong',2,2,242000,338000,338000,0,'Cái',0,207,0,'Vít, khung đỡ','Ổ cắm có cổng sạc USB, 16A, dòng Mallia Senses, màu vàng đồng','Ổ cắm có cổng sạc USB dòng Mallia Senses của Legrand, màu vàng đồng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-OD2-W','Ổ cắm đôi 2 chấu Mallia Senses màu trắng','o-cam-doi-2-chau-mallia-senses-mau-trang',2,2,65000,94000,94000,0,'Cái',0,189,0,'Vít, khung đỡ','Ổ cắm đôi 2 chấu, 16A, dòng Mallia Senses, màu trắng','Ổ cắm đôi 2 chấu dòng Mallia Senses của Legrand, màu trắng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-OD3-B','Ổ cắm đôi 3 chấu Mallia Senses màu đen mờ','o-cam-doi-3-chau-mallia-senses-mau-den-mo',2,2,71000,114000,114000,0,'Cái',0,138,0,'Vít, khung đỡ','Ổ cắm đôi 3 chấu, 16A, dòng Mallia Senses, màu đen mờ','Ổ cắm đôi 3 chấu dòng Mallia Senses của Legrand, màu đen mờ, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-OD3-W','Ổ cắm đôi 3 chấu Mallia Senses màu trắng','o-cam-doi-3-chau-mallia-senses-mau-trang',2,2,74000,114000,114000,0,'Cái',0,255,0,'Vít, khung đỡ','Ổ cắm đôi 3 chấu, 16A, dòng Mallia Senses, màu trắng','Ổ cắm đôi 3 chấu dòng Mallia Senses của Legrand, màu trắng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-OD3-Y','Ổ cắm đôi 3 chấu Mallia Senses màu vàng đồng','o-cam-doi-3-chau-mallia-senses-mau-vang-dong',2,2,80000,114000,114000,0,'Cái',0,15,0,'Vít, khung đỡ','Ổ cắm đôi 3 chấu, 16A, dòng Mallia Senses, màu vàng đồng','Ổ cắm đôi 3 chấu dòng Mallia Senses của Legrand, màu vàng đồng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-ORJ11-B','Ổ cắm điện thoại RJ11 Mallia Senses màu đen mờ','o-cam-dien-thoai-rj11-mallia-senses-mau-den-mo',2,2,55000,84000,74000,11.9,'Cái',0,194,0,'Vít, khung đỡ','Ổ cắm điện thoại RJ11, dòng Mallia Senses, màu đen mờ','Ổ cắm điện thoại RJ11 dòng Mallia Senses của Legrand, màu đen mờ, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-ORJ11-Y','Ổ cắm điện thoại RJ11 Mallia Senses màu vàng đồng','o-cam-dien-thoai-rj11-mallia-senses-mau-vang-dong',2,2,57000,84000,84000,0,'Cái',0,221,0,'Vít, khung đỡ','Ổ cắm điện thoại RJ11, dòng Mallia Senses, màu vàng đồng','Ổ cắm điện thoại RJ11 dòng Mallia Senses của Legrand, màu vàng đồng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-ORJ45-B','Ổ cắm mạng RJ45 Cat6 Mallia Senses màu đen mờ','o-cam-mang-rj45-cat6-mallia-senses-mau-den-mo',2,2,97000,143000,143000,0,'Cái',0,248,0,'Vít, khung đỡ','Ổ cắm mạng RJ45 Cat6, dòng Mallia Senses, màu đen mờ','Ổ cắm mạng RJ45 Cat6 dòng Mallia Senses của Legrand, màu đen mờ, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-ORJ45-Y','Ổ cắm mạng RJ45 Cat6 Mallia Senses màu vàng đồng','o-cam-mang-rj45-cat6-mallia-senses-mau-vang-dong',2,2,90000,143000,143000,0,'Cái',0,32,0,'Vít, khung đỡ','Ổ cắm mạng RJ45 Cat6, dòng Mallia Senses, màu vàng đồng','Ổ cắm mạng RJ45 Cat6 dòng Mallia Senses của Legrand, màu vàng đồng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-OTV-B','Ổ cắm TV Mallia Senses màu đen mờ','o-cam-tv-mallia-senses-mau-den-mo',2,2,49000,78000,78000,0,'Cái',0,21,0,'Vít, khung đỡ','Ổ cắm TV, dòng Mallia Senses, màu đen mờ','Ổ cắm TV dòng Mallia Senses của Legrand, màu đen mờ, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-OTV-Y','Ổ cắm TV Mallia Senses màu vàng đồng','o-cam-tv-mallia-senses-mau-vang-dong',2,2,53000,78000,70000,10.26,'Cái',0,160,0,'Vít, khung đỡ','Ổ cắm TV, dòng Mallia Senses, màu vàng đồng','Ổ cắm TV dòng Mallia Senses của Legrand, màu vàng đồng, lắp âm tường. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-CT1-W','Công tắc 1 chiều Arteor màu trắng','cong-tac-1-chieu-arteor-mau-trang',3,3,32000,51000,51000,0,'Cái',0,286,0,'Khung đỡ, vít','Công tắc 1 chiều, 1 module, dòng Arteor, màu trắng','Công tắc 1 chiều dòng Arteor của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-CT1-Y','Công tắc 1 chiều Arteor màu vàng đồng','cong-tac-1-chieu-arteor-mau-vang-dong',3,3,34000,51000,51000,0,'Cái',0,288,0,'Khung đỡ, vít','Công tắc 1 chiều, 1 module, dòng Arteor, màu vàng đồng','Công tắc 1 chiều dòng Arteor của Legrand, màu vàng đồng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-CT2C-B','Công tắc 2 chiều Arteor màu đen','cong-tac-2-chieu-arteor-mau-den',3,3,48000,77000,77000,0,'Cái',0,37,0,'Khung đỡ, vít','Công tắc 2 chiều, 1 module, dòng Arteor, màu đen','Công tắc 2 chiều dòng Arteor của Legrand, màu đen. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-CTB1-B','Công tắc ba 1 chiều Arteor màu đen','cong-tac-ba-1-chieu-arteor-mau-den',3,3,93000,136000,136000,0,'Cái',0,69,0,'Khung đỡ, vít','Công tắc ba 1 chiều, 3 module, dòng Arteor, màu đen','Công tắc ba 1 chiều dòng Arteor của Legrand, màu đen. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-CTB1-S','Công tắc ba 1 chiều Arteor màu bạc','cong-tac-ba-1-chieu-arteor-mau-bac',3,3,94000,136000,136000,0,'Cái',0,179,0,'Khung đỡ, vít','Công tắc ba 1 chiều, 3 module, dòng Arteor, màu bạc','Công tắc ba 1 chiều dòng Arteor của Legrand, màu bạc. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-CTB1-Y','Công tắc ba 1 chiều Arteor màu vàng đồng','cong-tac-ba-1-chieu-arteor-mau-vang-dong',3,3,97000,136000,136000,0,'Cái',0,231,0,'Khung đỡ, vít','Công tắc ba 1 chiều, 3 module, dòng Arteor, màu vàng đồng','Công tắc ba 1 chiều dòng Arteor của Legrand, màu vàng đồng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-CTD1-S','Công tắc đôi 1 chiều Arteor màu bạc','cong-tac-doi-1-chieu-arteor-mau-bac',3,3,67000,93000,93000,0,'Cái',0,143,0,'Khung đỡ, vít','Công tắc đôi 1 chiều, 2 module, dòng Arteor, màu bạc','Công tắc đôi 1 chiều dòng Arteor của Legrand, màu bạc. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-CTD2-S','Công tắc đôi 2 chiều Arteor màu bạc','cong-tac-doi-2-chieu-arteor-mau-bac',3,3,84000,125000,125000,0,'Cái',0,206,0,'Khung đỡ, vít','Công tắc đôi 2 chiều, 2 module, dòng Arteor, màu bạc','Công tắc đôi 2 chiều dòng Arteor của Legrand, màu bạc. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-CTD2-W','Công tắc đôi 2 chiều Arteor màu trắng','cong-tac-doi-2-chieu-arteor-mau-trang',3,3,82000,125000,125000,0,'Cái',0,163,0,'Khung đỡ, vít','Công tắc đôi 2 chiều, 2 module, dòng Arteor, màu trắng','Công tắc đôi 2 chiều dòng Arteor của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-CTLED-B','Công tắc có đèn báo Arteor màu đen','cong-tac-co-den-bao-arteor-mau-den',3,3,71000,99000,99000,0,'Cái',0,141,0,'Khung đỡ, vít','Công tắc có đèn báo, 1 module, dòng Arteor, màu đen','Công tắc có đèn báo dòng Arteor của Legrand, màu đen. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-CTLED-W','Công tắc có đèn báo Arteor màu trắng','cong-tac-co-den-bao-arteor-mau-trang',3,3,61000,99000,99000,0,'Cái',0,11,0,'Khung đỡ, vít','Công tắc có đèn báo, 1 module, dòng Arteor, màu trắng','Công tắc có đèn báo dòng Arteor của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-CTT1-S','Công tắc bốn 1 chiều Arteor màu bạc','cong-tac-bon-1-chieu-arteor-mau-bac',3,3,114000,176000,176000,0,'Cái',0,115,0,'Khung đỡ, vít','Công tắc bốn 1 chiều, 4 module, dòng Arteor, màu bạc','Công tắc bốn 1 chiều dòng Arteor của Legrand, màu bạc. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-CTT1-W','Công tắc bốn 1 chiều Arteor màu trắng','cong-tac-bon-1-chieu-arteor-mau-trang',3,3,120000,176000,176000,0,'Cái',0,121,0,'Khung đỡ, vít','Công tắc bốn 1 chiều, 4 module, dòng Arteor, màu trắng','Công tắc bốn 1 chiều dòng Arteor của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-CTT1-Y','Công tắc bốn 1 chiều Arteor màu vàng đồng','cong-tac-bon-1-chieu-arteor-mau-vang-dong',3,3,123000,176000,176000,0,'Cái',0,39,0,'Khung đỡ, vít','Công tắc bốn 1 chiều, 4 module, dòng Arteor, màu vàng đồng','Công tắc bốn 1 chiều dòng Arteor của Legrand, màu vàng đồng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-DIM-B','Công tắc điều chỉnh độ sáng Arteor màu đen','cong-tac-dieu-chinh-do-sang-arteor-mau-den',3,3,408000,576000,576000,0,'Cái',0,49,0,'Khung đỡ, vít','Công tắc điều chỉnh độ sáng, 2 module, dòng Arteor, màu đen','Công tắc điều chỉnh độ sáng dòng Arteor của Legrand, màu đen. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-DIM-W','Công tắc điều chỉnh độ sáng Arteor màu trắng','cong-tac-dieu-chinh-do-sang-arteor-mau-trang',3,3,359000,576000,576000,0,'Cái',0,127,0,'Khung đỡ, vít','Công tắc điều chỉnh độ sáng, 2 module, dòng Arteor, màu trắng','Công tắc điều chỉnh độ sáng dòng Arteor của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-MCT2-S','Mặt công tắc 2 module Arteor màu bạc','mat-cong-tac-2-module-arteor-mau-bac',3,3,71000,112000,112000,0,'Cái',0,100,0,'Khung đỡ, vít','Mặt công tắc 2 module, 2 module, dòng Arteor, màu bạc','Mặt công tắc 2 module dòng Arteor của Legrand, màu bạc. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-MCT2-Y','Mặt công tắc 2 module Arteor màu vàng đồng','mat-cong-tac-2-module-arteor-mau-vang-dong',3,3,72000,112000,112000,0,'Cái',0,35,0,'Khung đỡ, vít','Mặt công tắc 2 module, 2 module, dòng Arteor, màu vàng đồng','Mặt công tắc 2 module dòng Arteor của Legrand, màu vàng đồng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-MCT3-B','Mặt công tắc 3 module Arteor màu đen','mat-cong-tac-3-module-arteor-mau-den',3,3,106000,152000,140000,7.89,'Cái',0,197,0,'Khung đỡ, vít','Mặt công tắc 3 module, 3 module, dòng Arteor, màu đen','Mặt công tắc 3 module dòng Arteor của Legrand, màu đen. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-MCT4-B','Mặt công tắc 4 module Arteor màu đen','mat-cong-tac-4-module-arteor-mau-den',3,3,131000,192000,192000,0,'Cái',0,286,0,'Khung đỡ, vít','Mặt công tắc 4 module, 4 module, dòng Arteor, màu đen','Mặt công tắc 4 module dòng Arteor của Legrand, màu đen. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-MCT4-W','Mặt công tắc 4 module Arteor màu trắng','mat-cong-tac-4-module-arteor-mau-trang',3,3,130000,192000,192000,0,'Cái',0,243,0,'Khung đỡ, vít','Mặt công tắc 4 module, 4 module, dòng Arteor, màu trắng','Mặt công tắc 4 module dòng Arteor của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-MCT4-Y','Mặt công tắc 4 module Arteor màu vàng đồng','mat-cong-tac-4-module-arteor-mau-vang-dong',3,3,134000,192000,192000,0,'Cái',0,62,0,'Khung đỡ, vít','Mặt công tắc 4 module, 4 module, dòng Arteor, màu vàng đồng','Mặt công tắc 4 module dòng Arteor của Legrand, màu vàng đồng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-MCT6-B','Mặt công tắc 6 module Arteor màu đen','mat-cong-tac-6-module-arteor-mau-den',3,3,168000,264000,264000,0,'Cái',0,284,0,'Khung đỡ, vít','Mặt công tắc 6 module, 6 module, dòng Arteor, màu đen','Mặt công tắc 6 module dòng Arteor của Legrand, màu đen. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-MCT6-W','Mặt công tắc 6 module Arteor màu trắng','mat-cong-tac-6-module-arteor-mau-trang',3,3,189000,264000,264000,0,'Cái',0,274,0,'Khung đỡ, vít','Mặt công tắc 6 module, 6 module, dòng Arteor, màu trắng','Mặt công tắc 6 module dòng Arteor của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-MT1-W','Mặt che trơn 1 module Arteor màu trắng','mat-che-tron-1-module-arteor-mau-trang',3,3,24000,35000,35000,0,'Cái',0,37,0,'Khung đỡ, vít','Mặt che trơn 1 module, 1 module, dòng Arteor, màu trắng','Mặt che trơn 1 module dòng Arteor của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-MT1-Y','Mặt che trơn 1 module Arteor màu vàng đồng','mat-che-tron-1-module-arteor-mau-vang-dong',3,3,22000,35000,35000,0,'Cái',0,158,0,'Khung đỡ, vít','Mặt che trơn 1 module, 1 module, dòng Arteor, màu vàng đồng','Mặt che trơn 1 module dòng Arteor của Legrand, màu vàng đồng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ART-NC-B','Nút nhấn chuông Arteor màu đen','nut-nhan-chuong-arteor-mau-den',3,3,59000,88000,88000,0,'Cái',0,74,0,'Khung đỡ, vít','Nút nhấn chuông, 1 module, dòng Arteor, màu đen','Nút nhấn chuông dòng Arteor của Legrand, màu đen. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-CT1-W','Công tắc 1 chiều ELOÉ màu trắng','cong-tac-1-chieu-eloe-mau-trang',3,5,22000,35000,35000,0,'Cái',0,65,0,'Khung đỡ, vít','Công tắc 1 chiều, 1 module, dòng ELOÉ, màu trắng','Công tắc 1 chiều dòng ELOÉ của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-CT1-Y','Công tắc 1 chiều ELOÉ màu vàng','cong-tac-1-chieu-eloe-mau-vang',3,5,22000,35000,31000,11.43,'Cái',0,224,0,'Khung đỡ, vít','Công tắc 1 chiều, 1 module, dòng ELOÉ, màu vàng','Công tắc 1 chiều dòng ELOÉ của Legrand, màu vàng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-CT2C-G','Công tắc 2 chiều ELOÉ màu xám','cong-tac-2-chieu-eloe-mau-xam',3,5,36000,53000,53000,0,'Cái',0,127,0,'Khung đỡ, vít','Công tắc 2 chiều, 1 module, dòng ELOÉ, màu xám','Công tắc 2 chiều dòng ELOÉ của Legrand, màu xám. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-CT2C-W','Công tắc 2 chiều ELOÉ màu trắng','cong-tac-2-chieu-eloe-mau-trang',3,5,38000,53000,53000,0,'Cái',0,69,0,'Khung đỡ, vít','Công tắc 2 chiều, 1 module, dòng ELOÉ, màu trắng','Công tắc 2 chiều dòng ELOÉ của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-CT2C-Y','Công tắc 2 chiều ELOÉ màu vàng','cong-tac-2-chieu-eloe-mau-vang',3,5,36000,53000,53000,0,'Cái',0,44,0,'Khung đỡ, vít','Công tắc 2 chiều, 1 module, dòng ELOÉ, màu vàng','Công tắc 2 chiều dòng ELOÉ của Legrand, màu vàng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-CTD1-Y','Công tắc đôi 1 chiều ELOÉ màu vàng','cong-tac-doi-1-chieu-eloe-mau-vang',3,5,42000,64000,64000,0,'Cái',0,63,0,'Khung đỡ, vít','Công tắc đôi 1 chiều, 2 module, dòng ELOÉ, màu vàng','Công tắc đôi 1 chiều dòng ELOÉ của Legrand, màu vàng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-CTD2-Y','Công tắc đôi 2 chiều ELOÉ màu vàng','cong-tac-doi-2-chieu-eloe-mau-vang',3,5,58000,86000,86000,0,'Cái',0,46,0,'Khung đỡ, vít','Công tắc đôi 2 chiều, 2 module, dòng ELOÉ, màu vàng','Công tắc đôi 2 chiều dòng ELOÉ của Legrand, màu vàng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-CTT1-W','Công tắc bốn 1 chiều ELOÉ màu trắng','cong-tac-bon-1-chieu-eloe-mau-trang',3,5,78000,121000,121000,0,'Cái',0,208,0,'Khung đỡ, vít','Công tắc bốn 1 chiều, 4 module, dòng ELOÉ, màu trắng','Công tắc bốn 1 chiều dòng ELOÉ của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-DIM-G','Công tắc điều chỉnh độ sáng ELOÉ màu xám','cong-tac-dieu-chinh-do-sang-eloe-mau-xam',3,5,251000,396000,396000,0,'Cái',0,28,0,'Khung đỡ, vít','Công tắc điều chỉnh độ sáng, 2 module, dòng ELOÉ, màu xám','Công tắc điều chỉnh độ sáng dòng ELOÉ của Legrand, màu xám. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-DIM-W','Công tắc điều chỉnh độ sáng ELOÉ màu trắng','cong-tac-dieu-chinh-do-sang-eloe-mau-trang',3,5,260000,396000,396000,0,'Cái',0,80,0,'Khung đỡ, vít','Công tắc điều chỉnh độ sáng, 2 module, dòng ELOÉ, màu trắng','Công tắc điều chỉnh độ sáng dòng ELOÉ của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-DIM-Y','Công tắc điều chỉnh độ sáng ELOÉ màu vàng','cong-tac-dieu-chinh-do-sang-eloe-mau-vang',3,5,264000,396000,396000,0,'Cái',0,235,0,'Khung đỡ, vít','Công tắc điều chỉnh độ sáng, 2 module, dòng ELOÉ, màu vàng','Công tắc điều chỉnh độ sáng dòng ELOÉ của Legrand, màu vàng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-MCT2-G','Mặt công tắc 2 module ELOÉ màu xám','mat-cong-tac-2-module-eloe-mau-xam',3,5,52000,77000,77000,0,'Cái',0,297,0,'Khung đỡ, vít','Mặt công tắc 2 module, 2 module, dòng ELOÉ, màu xám','Mặt công tắc 2 module dòng ELOÉ của Legrand, màu xám. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-MCT3-G','Mặt công tắc 3 module ELOÉ màu xám','mat-cong-tac-3-module-eloe-mau-xam',3,5,68000,105000,105000,0,'Cái',0,22,0,'Khung đỡ, vít','Mặt công tắc 3 module, 3 module, dòng ELOÉ, màu xám','Mặt công tắc 3 module dòng ELOÉ của Legrand, màu xám. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-MCT3-W','Mặt công tắc 3 module ELOÉ màu trắng','mat-cong-tac-3-module-eloe-mau-trang',3,5,74000,105000,105000,0,'Cái',0,156,0,'Khung đỡ, vít','Mặt công tắc 3 module, 3 module, dòng ELOÉ, màu trắng','Mặt công tắc 3 module dòng ELOÉ của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-MCT4-G','Mặt công tắc 4 module ELOÉ màu xám','mat-cong-tac-4-module-eloe-mau-xam',3,5,91000,132000,132000,0,'Cái',0,219,0,'Khung đỡ, vít','Mặt công tắc 4 module, 4 module, dòng ELOÉ, màu xám','Mặt công tắc 4 module dòng ELOÉ của Legrand, màu xám. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-MCT4-Y','Mặt công tắc 4 module ELOÉ màu vàng','mat-cong-tac-4-module-eloe-mau-vang',3,5,89000,132000,132000,0,'Cái',0,199,0,'Khung đỡ, vít','Mặt công tắc 4 module, 4 module, dòng ELOÉ, màu vàng','Mặt công tắc 4 module dòng ELOÉ của Legrand, màu vàng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-MCT6-G','Mặt công tắc 6 module ELOÉ màu xám','mat-cong-tac-6-module-eloe-mau-xam',3,5,128000,182000,182000,0,'Cái',0,295,0,'Khung đỡ, vít','Mặt công tắc 6 module, 6 module, dòng ELOÉ, màu xám','Mặt công tắc 6 module dòng ELOÉ của Legrand, màu xám. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-MT1-G','Mặt che trơn 1 module ELOÉ màu xám','mat-che-tron-1-module-eloe-mau-xam',3,5,16000,24000,24000,0,'Cái',0,235,0,'Khung đỡ, vít','Mặt che trơn 1 module, 1 module, dòng ELOÉ, màu xám','Mặt che trơn 1 module dòng ELOÉ của Legrand, màu xám. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-MT2-G','Mặt che trơn 2 module ELOÉ màu xám','mat-che-tron-2-module-eloe-mau-xam',3,5,24000,33000,33000,0,'Cái',0,107,0,'Khung đỡ, vít','Mặt che trơn 2 module, 2 module, dòng ELOÉ, màu xám','Mặt che trơn 2 module dòng ELOÉ của Legrand, màu xám. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-NC-G','Nút nhấn chuông ELOÉ màu xám','nut-nhan-chuong-eloe-mau-xam',3,5,41000,61000,61000,0,'Cái',0,36,0,'Khung đỡ, vít','Nút nhấn chuông, 1 module, dòng ELOÉ, màu xám','Nút nhấn chuông dòng ELOÉ của Legrand, màu xám. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-NC-W','Nút nhấn chuông ELOÉ màu trắng','nut-nhan-chuong-eloe-mau-trang',3,5,40000,61000,61000,0,'Cái',0,222,0,'Khung đỡ, vít','Nút nhấn chuông, 1 module, dòng ELOÉ, màu trắng','Nút nhấn chuông dòng ELOÉ của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('ELO-NC-Y','Nút nhấn chuông ELOÉ màu vàng','nut-nhan-chuong-eloe-mau-vang',3,5,43000,61000,52000,14.75,'Cái',0,169,0,'Khung đỡ, vít','Nút nhấn chuông, 1 module, dòng ELOÉ, màu vàng','Nút nhấn chuông dòng ELOÉ của Legrand, màu vàng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-CT1-W','Công tắc 1 chiều Galion màu trắng','cong-tac-1-chieu-galion-mau-trang',3,1,21000,32000,32000,0,'Cái',0,86,0,'Khung đỡ, vít','Công tắc 1 chiều, 1 module, dòng Galion, màu trắng','Công tắc 1 chiều dòng Galion của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-CT2C-G','Công tắc 2 chiều Galion màu xám','cong-tac-2-chieu-galion-mau-xam',3,1,34000,48000,48000,0,'Cái',0,146,0,'Khung đỡ, vít','Công tắc 2 chiều, 1 module, dòng Galion, màu xám','Công tắc 2 chiều dòng Galion của Legrand, màu xám. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-CT2C-W','Công tắc 2 chiều Galion màu trắng','cong-tac-2-chieu-galion-mau-trang',3,1,32000,48000,48000,0,'Cái',0,284,0,'Khung đỡ, vít','Công tắc 2 chiều, 1 module, dòng Galion, màu trắng','Công tắc 2 chiều dòng Galion của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-CTB1-W','Công tắc ba 1 chiều Galion màu trắng','cong-tac-ba-1-chieu-galion-mau-trang',3,1,61000,85000,72000,15.29,'Cái',0,94,0,'Khung đỡ, vít','Công tắc ba 1 chiều, 3 module, dòng Galion, màu trắng','Công tắc ba 1 chiều dòng Galion của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-CTD1-G','Công tắc đôi 1 chiều Galion màu xám','cong-tac-doi-1-chieu-galion-mau-xam',3,1,37000,58000,53000,8.62,'Cái',0,213,0,'Khung đỡ, vít','Công tắc đôi 1 chiều, 2 module, dòng Galion, màu xám','Công tắc đôi 1 chiều dòng Galion của Legrand, màu xám. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-CTD1-K','Công tắc đôi 1 chiều Galion màu kem','cong-tac-doi-1-chieu-galion-mau-kem',3,1,39000,58000,58000,0,'Cái',0,34,0,'Khung đỡ, vít','Công tắc đôi 1 chiều, 2 module, dòng Galion, màu kem','Công tắc đôi 1 chiều dòng Galion của Legrand, màu kem. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-CTD2-G','Công tắc đôi 2 chiều Galion màu xám','cong-tac-doi-2-chieu-galion-mau-xam',3,1,55000,78000,78000,0,'Cái',0,45,0,'Khung đỡ, vít','Công tắc đôi 2 chiều, 2 module, dòng Galion, màu xám','Công tắc đôi 2 chiều dòng Galion của Legrand, màu xám. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-CTLED-K','Công tắc có đèn báo Galion màu kem','cong-tac-co-den-bao-galion-mau-kem',3,1,44000,62000,62000,0,'Cái',0,242,0,'Khung đỡ, vít','Công tắc có đèn báo, 1 module, dòng Galion, màu kem','Công tắc có đèn báo dòng Galion của Legrand, màu kem. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-CTLED-W','Công tắc có đèn báo Galion màu trắng','cong-tac-co-den-bao-galion-mau-trang',3,1,42000,62000,62000,0,'Cái',0,221,0,'Khung đỡ, vít','Công tắc có đèn báo, 1 module, dòng Galion, màu trắng','Công tắc có đèn báo dòng Galion của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-CTT1-G','Công tắc bốn 1 chiều Galion màu xám','cong-tac-bon-1-chieu-galion-mau-xam',3,1,72000,110000,110000,0,'Cái',0,254,0,'Khung đỡ, vít','Công tắc bốn 1 chiều, 4 module, dòng Galion, màu xám','Công tắc bốn 1 chiều dòng Galion của Legrand, màu xám. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-DIM-G','Công tắc điều chỉnh độ sáng Galion màu xám','cong-tac-dieu-chinh-do-sang-galion-mau-xam',3,1,237000,360000,360000,0,'Cái',0,235,0,'Khung đỡ, vít','Công tắc điều chỉnh độ sáng, 2 module, dòng Galion, màu xám','Công tắc điều chỉnh độ sáng dòng Galion của Legrand, màu xám. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-DIM-K','Công tắc điều chỉnh độ sáng Galion màu kem','cong-tac-dieu-chinh-do-sang-galion-mau-kem',3,1,243000,360000,360000,0,'Cái',0,85,0,'Khung đỡ, vít','Công tắc điều chỉnh độ sáng, 2 module, dòng Galion, màu kem','Công tắc điều chỉnh độ sáng dòng Galion của Legrand, màu kem. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-DIM-W','Công tắc điều chỉnh độ sáng Galion màu trắng','cong-tac-dieu-chinh-do-sang-galion-mau-trang',3,1,243000,360000,360000,0,'Cái',0,10,0,'Khung đỡ, vít','Công tắc điều chỉnh độ sáng, 2 module, dòng Galion, màu trắng','Công tắc điều chỉnh độ sáng dòng Galion của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-MCT2-K','Mặt công tắc 2 module Galion màu kem','mat-cong-tac-2-module-galion-mau-kem',3,1,49000,70000,70000,0,'Cái',0,157,0,'Khung đỡ, vít','Mặt công tắc 2 module, 2 module, dòng Galion, màu kem','Mặt công tắc 2 module dòng Galion của Legrand, màu kem. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-MCT2-W','Mặt công tắc 2 module Galion màu trắng','mat-cong-tac-2-module-galion-mau-trang',3,1,44000,70000,60000,14.29,'Cái',0,58,0,'Khung đỡ, vít','Mặt công tắc 2 module, 2 module, dòng Galion, màu trắng','Mặt công tắc 2 module dòng Galion của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-MCT3-G','Mặt công tắc 3 module Galion màu xám','mat-cong-tac-3-module-galion-mau-xam',3,1,59000,95000,95000,0,'Cái',0,75,0,'Khung đỡ, vít','Mặt công tắc 3 module, 3 module, dòng Galion, màu xám','Mặt công tắc 3 module dòng Galion của Legrand, màu xám. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-MCT3-K','Mặt công tắc 3 module Galion màu kem','mat-cong-tac-3-module-galion-mau-kem',3,1,68000,95000,95000,0,'Cái',0,230,0,'Khung đỡ, vít','Mặt công tắc 3 module, 3 module, dòng Galion, màu kem','Mặt công tắc 3 module dòng Galion của Legrand, màu kem. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-MCT4-G','Mặt công tắc 4 module Galion màu xám','mat-cong-tac-4-module-galion-mau-xam',3,1,78000,120000,120000,0,'Cái',0,108,0,'Khung đỡ, vít','Mặt công tắc 4 module, 4 module, dòng Galion, màu xám','Mặt công tắc 4 module dòng Galion của Legrand, màu xám. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-MCT6-W','Mặt công tắc 6 module Galion màu trắng','mat-cong-tac-6-module-galion-mau-trang',3,1,108000,165000,165000,0,'Cái',0,148,0,'Khung đỡ, vít','Mặt công tắc 6 module, 6 module, dòng Galion, màu trắng','Mặt công tắc 6 module dòng Galion của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-MT1-G','Mặt che trơn 1 module Galion màu xám','mat-che-tron-1-module-galion-mau-xam',3,1,14000,22000,22000,0,'Cái',0,246,0,'Khung đỡ, vít','Mặt che trơn 1 module, 1 module, dòng Galion, màu xám','Mặt che trơn 1 module dòng Galion của Legrand, màu xám. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-MT1-K','Mặt che trơn 1 module Galion màu kem','mat-che-tron-1-module-galion-mau-kem',3,1,15000,22000,20000,9.09,'Cái',0,278,0,'Khung đỡ, vít','Mặt che trơn 1 module, 1 module, dòng Galion, màu kem','Mặt che trơn 1 module dòng Galion của Legrand, màu kem. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-MT1-W','Mặt che trơn 1 module Galion màu trắng','mat-che-tron-1-module-galion-mau-trang',3,1,15000,22000,22000,0,'Cái',0,87,0,'Khung đỡ, vít','Mặt che trơn 1 module, 1 module, dòng Galion, màu trắng','Mặt che trơn 1 module dòng Galion của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('GAL-MT2-K','Mặt che trơn 2 module Galion màu kem','mat-che-tron-2-module-galion-mau-kem',3,1,21000,30000,30000,0,'Cái',0,115,0,'Khung đỡ, vít','Mặt che trơn 2 module, 2 module, dòng Galion, màu kem','Mặt che trơn 2 module dòng Galion của Legrand, màu kem. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-CT1-M','Công tắc 1 chiều Living Now màu cát','cong-tac-1-chieu-living-now-mau-cat',3,4,26000,38000,38000,0,'Cái',0,174,0,'Khung đỡ, vít','Công tắc 1 chiều, 1 module, dòng Living Now, màu cát','Công tắc 1 chiều dòng Living Now của Legrand, màu cát. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-CT1-W','Công tắc 1 chiều Living Now màu trắng','cong-tac-1-chieu-living-now-mau-trang',3,4,24000,38000,38000,0,'Cái',0,91,0,'Khung đỡ, vít','Công tắc 1 chiều, 1 module, dòng Living Now, màu trắng','Công tắc 1 chiều dòng Living Now của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-CT2C-G','Công tắc 2 chiều Living Now màu đen','cong-tac-2-chieu-living-now-mau-den',3,4,38000,58000,58000,0,'Cái',0,161,0,'Khung đỡ, vít','Công tắc 2 chiều, 1 module, dòng Living Now, màu đen','Công tắc 2 chiều dòng Living Now của Legrand, màu đen. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-CT2C-W','Công tắc 2 chiều Living Now màu trắng','cong-tac-2-chieu-living-now-mau-trang',3,4,37000,58000,58000,0,'Cái',0,25,0,'Khung đỡ, vít','Công tắc 2 chiều, 1 module, dòng Living Now, màu trắng','Công tắc 2 chiều dòng Living Now của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-CTB1-M','Công tắc ba 1 chiều Living Now màu cát','cong-tac-ba-1-chieu-living-now-mau-cat',3,4,68000,102000,102000,0,'Cái',0,62,0,'Khung đỡ, vít','Công tắc ba 1 chiều, 3 module, dòng Living Now, màu cát','Công tắc ba 1 chiều dòng Living Now của Legrand, màu cát. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-CTD1-G','Công tắc đôi 1 chiều Living Now màu đen','cong-tac-doi-1-chieu-living-now-mau-den',3,4,48000,70000,63000,10.0,'Cái',0,108,0,'Khung đỡ, vít','Công tắc đôi 1 chiều, 2 module, dòng Living Now, màu đen','Công tắc đôi 1 chiều dòng Living Now của Legrand, màu đen. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-CTD1-M','Công tắc đôi 1 chiều Living Now màu cát','cong-tac-doi-1-chieu-living-now-mau-cat',3,4,49000,70000,70000,0,'Cái',0,248,0,'Khung đỡ, vít','Công tắc đôi 1 chiều, 2 module, dòng Living Now, màu cát','Công tắc đôi 1 chiều dòng Living Now của Legrand, màu cát. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-CTD2-W','Công tắc đôi 2 chiều Living Now màu trắng','cong-tac-doi-2-chieu-living-now-mau-trang',3,4,65000,94000,94000,0,'Cái',0,207,0,'Khung đỡ, vít','Công tắc đôi 2 chiều, 2 module, dòng Living Now, màu trắng','Công tắc đôi 2 chiều dòng Living Now của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-DIM-G','Công tắc điều chỉnh độ sáng Living Now màu đen','cong-tac-dieu-chinh-do-sang-living-now-mau-den',3,4,276000,432000,432000,0,'Cái',0,49,0,'Khung đỡ, vít','Công tắc điều chỉnh độ sáng, 2 module, dòng Living Now, màu đen','Công tắc điều chỉnh độ sáng dòng Living Now của Legrand, màu đen. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-MCT2-M','Mặt công tắc 2 module Living Now màu cát','mat-cong-tac-2-module-living-now-mau-cat',3,4,56000,84000,84000,0,'Cái',0,194,0,'Khung đỡ, vít','Mặt công tắc 2 module, 2 module, dòng Living Now, màu cát','Mặt công tắc 2 module dòng Living Now của Legrand, màu cát. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-MCT2-W','Mặt công tắc 2 module Living Now màu trắng','mat-cong-tac-2-module-living-now-mau-trang',3,4,59000,84000,84000,0,'Cái',0,210,0,'Khung đỡ, vít','Mặt công tắc 2 module, 2 module, dòng Living Now, màu trắng','Mặt công tắc 2 module dòng Living Now của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-MCT3-M','Mặt công tắc 3 module Living Now màu cát','mat-cong-tac-3-module-living-now-mau-cat',3,4,73000,114000,114000,0,'Cái',0,48,0,'Khung đỡ, vít','Mặt công tắc 3 module, 3 module, dòng Living Now, màu cát','Mặt công tắc 3 module dòng Living Now của Legrand, màu cát. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-MCT3-W','Mặt công tắc 3 module Living Now màu trắng','mat-cong-tac-3-module-living-now-mau-trang',3,4,73000,114000,114000,0,'Cái',0,15,0,'Khung đỡ, vít','Mặt công tắc 3 module, 3 module, dòng Living Now, màu trắng','Mặt công tắc 3 module dòng Living Now của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-MCT4-M','Mặt công tắc 4 module Living Now màu cát','mat-cong-tac-4-module-living-now-mau-cat',3,4,104000,144000,144000,0,'Cái',0,197,0,'Khung đỡ, vít','Mặt công tắc 4 module, 4 module, dòng Living Now, màu cát','Mặt công tắc 4 module dòng Living Now của Legrand, màu cát. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-MCT4-W','Mặt công tắc 4 module Living Now màu trắng','mat-cong-tac-4-module-living-now-mau-trang',3,4,95000,144000,144000,0,'Cái',0,57,0,'Khung đỡ, vít','Mặt công tắc 4 module, 4 module, dòng Living Now, màu trắng','Mặt công tắc 4 module dòng Living Now của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-MCT6-W','Mặt công tắc 6 module Living Now màu trắng','mat-cong-tac-6-module-living-now-mau-trang',3,4,137000,198000,198000,0,'Cái',0,151,0,'Khung đỡ, vít','Mặt công tắc 6 module, 6 module, dòng Living Now, màu trắng','Mặt công tắc 6 module dòng Living Now của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-MT1-G','Mặt che trơn 1 module Living Now màu đen','mat-che-tron-1-module-living-now-mau-den',3,4,18000,26000,26000,0,'Cái',0,292,0,'Khung đỡ, vít','Mặt che trơn 1 module, 1 module, dòng Living Now, màu đen','Mặt che trơn 1 module dòng Living Now của Legrand, màu đen. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-MT1-M','Mặt che trơn 1 module Living Now màu cát','mat-che-tron-1-module-living-now-mau-cat',3,4,19000,26000,26000,0,'Cái',0,122,0,'Khung đỡ, vít','Mặt che trơn 1 module, 1 module, dòng Living Now, màu cát','Mặt che trơn 1 module dòng Living Now của Legrand, màu cát. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-MT1-W','Mặt che trơn 1 module Living Now màu trắng','mat-che-tron-1-module-living-now-mau-trang',3,4,16000,26000,26000,0,'Cái',0,109,0,'Khung đỡ, vít','Mặt che trơn 1 module, 1 module, dòng Living Now, màu trắng','Mặt che trơn 1 module dòng Living Now của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-MT2-G','Mặt che trơn 2 module Living Now màu đen','mat-che-tron-2-module-living-now-mau-den',3,4,25000,36000,36000,0,'Cái',0,184,0,'Khung đỡ, vít','Mặt che trơn 2 module, 2 module, dòng Living Now, màu đen','Mặt che trơn 2 module dòng Living Now của Legrand, màu đen. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-MT2-M','Mặt che trơn 2 module Living Now màu cát','mat-che-tron-2-module-living-now-mau-cat',3,4,24000,36000,34000,5.56,'Cái',0,141,0,'Khung đỡ, vít','Mặt che trơn 2 module, 2 module, dòng Living Now, màu cát','Mặt che trơn 2 module dòng Living Now của Legrand, màu cát. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('LIV-MT2-W','Mặt che trơn 2 module Living Now màu trắng','mat-che-tron-2-module-living-now-mau-trang',3,4,25000,36000,36000,0,'Cái',0,57,0,'Khung đỡ, vít','Mặt che trơn 2 module, 2 module, dòng Living Now, màu trắng','Mặt che trơn 2 module dòng Living Now của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-CT1-W','Công tắc 1 chiều Mallia Senses màu trắng','cong-tac-1-chieu-mallia-senses-mau-trang',3,2,29000,42000,39000,7.14,'Cái',0,165,0,'Khung đỡ, vít','Công tắc 1 chiều, 1 module, dòng Mallia Senses, màu trắng','Công tắc 1 chiều dòng Mallia Senses của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-CT2C-W','Công tắc 2 chiều Mallia Senses màu trắng','cong-tac-2-chieu-mallia-senses-mau-trang',3,2,44000,62000,62000,0,'Cái',0,285,0,'Khung đỡ, vít','Công tắc 2 chiều, 1 module, dòng Mallia Senses, màu trắng','Công tắc 2 chiều dòng Mallia Senses của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-CTB1-B','Công tắc ba 1 chiều Mallia Senses màu đen mờ','cong-tac-ba-1-chieu-mallia-senses-mau-den-mo',3,2,69000,110000,110000,0,'Cái',0,297,0,'Khung đỡ, vít','Công tắc ba 1 chiều, 3 module, dòng Mallia Senses, màu đen mờ','Công tắc ba 1 chiều dòng Mallia Senses của Legrand, màu đen mờ. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-CTD2-B','Công tắc đôi 2 chiều Mallia Senses màu đen mờ','cong-tac-doi-2-chieu-mallia-senses-mau-den-mo',3,2,69000,101000,101000,0,'Cái',0,66,0,'Khung đỡ, vít','Công tắc đôi 2 chiều, 2 module, dòng Mallia Senses, màu đen mờ','Công tắc đôi 2 chiều dòng Mallia Senses của Legrand, màu đen mờ. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-CTD2-Y','Công tắc đôi 2 chiều Mallia Senses màu vàng đồng','cong-tac-doi-2-chieu-mallia-senses-mau-vang-dong',3,2,71000,101000,101000,0,'Cái',0,288,0,'Khung đỡ, vít','Công tắc đôi 2 chiều, 2 module, dòng Mallia Senses, màu vàng đồng','Công tắc đôi 2 chiều dòng Mallia Senses của Legrand, màu vàng đồng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-CTT1-W','Công tắc bốn 1 chiều Mallia Senses màu trắng','cong-tac-bon-1-chieu-mallia-senses-mau-trang',3,2,94000,143000,143000,0,'Cái',0,47,0,'Khung đỡ, vít','Công tắc bốn 1 chiều, 4 module, dòng Mallia Senses, màu trắng','Công tắc bốn 1 chiều dòng Mallia Senses của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-DIM-B','Công tắc điều chỉnh độ sáng Mallia Senses màu đen mờ','cong-tac-dieu-chinh-do-sang-mallia-senses-mau-den-mo',3,2,312000,468000,398000,14.96,'Cái',0,125,0,'Khung đỡ, vít','Công tắc điều chỉnh độ sáng, 2 module, dòng Mallia Senses, màu đen mờ','Công tắc điều chỉnh độ sáng dòng Mallia Senses của Legrand, màu đen mờ. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-MCT2-B','Mặt công tắc 2 module Mallia Senses màu đen mờ','mat-cong-tac-2-module-mallia-senses-mau-den-mo',3,2,60000,91000,91000,0,'Cái',0,247,0,'Khung đỡ, vít','Mặt công tắc 2 module, 2 module, dòng Mallia Senses, màu đen mờ','Mặt công tắc 2 module dòng Mallia Senses của Legrand, màu đen mờ. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-MCT2-W','Mặt công tắc 2 module Mallia Senses màu trắng','mat-cong-tac-2-module-mallia-senses-mau-trang',3,2,57000,91000,91000,0,'Cái',0,295,0,'Khung đỡ, vít','Mặt công tắc 2 module, 2 module, dòng Mallia Senses, màu trắng','Mặt công tắc 2 module dòng Mallia Senses của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-MCT2-Y','Mặt công tắc 2 module Mallia Senses màu vàng đồng','mat-cong-tac-2-module-mallia-senses-mau-vang-dong',3,2,65000,91000,84000,7.69,'Cái',0,188,0,'Khung đỡ, vít','Mặt công tắc 2 module, 2 module, dòng Mallia Senses, màu vàng đồng','Mặt công tắc 2 module dòng Mallia Senses của Legrand, màu vàng đồng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-MCT3-B','Mặt công tắc 3 module Mallia Senses màu đen mờ','mat-cong-tac-3-module-mallia-senses-mau-den-mo',3,2,84000,124000,124000,0,'Cái',0,80,0,'Khung đỡ, vít','Mặt công tắc 3 module, 3 module, dòng Mallia Senses, màu đen mờ','Mặt công tắc 3 module dòng Mallia Senses của Legrand, màu đen mờ. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-MCT4-Y','Mặt công tắc 4 module Mallia Senses màu vàng đồng','mat-cong-tac-4-module-mallia-senses-mau-vang-dong',3,2,111000,156000,156000,0,'Cái',0,97,0,'Khung đỡ, vít','Mặt công tắc 4 module, 4 module, dòng Mallia Senses, màu vàng đồng','Mặt công tắc 4 module dòng Mallia Senses của Legrand, màu vàng đồng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-MCT6-W','Mặt công tắc 6 module Mallia Senses màu trắng','mat-cong-tac-6-module-mallia-senses-mau-trang',3,2,140000,214000,214000,0,'Cái',0,86,0,'Khung đỡ, vít','Mặt công tắc 6 module, 6 module, dòng Mallia Senses, màu trắng','Mặt công tắc 6 module dòng Mallia Senses của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-MCT6-Y','Mặt công tắc 6 module Mallia Senses màu vàng đồng','mat-cong-tac-6-module-mallia-senses-mau-vang-dong',3,2,147000,214000,214000,0,'Cái',0,109,0,'Khung đỡ, vít','Mặt công tắc 6 module, 6 module, dòng Mallia Senses, màu vàng đồng','Mặt công tắc 6 module dòng Mallia Senses của Legrand, màu vàng đồng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-MT1-W','Mặt che trơn 1 module Mallia Senses màu trắng','mat-che-tron-1-module-mallia-senses-mau-trang',3,2,19000,29000,29000,0,'Cái',0,292,0,'Khung đỡ, vít','Mặt che trơn 1 module, 1 module, dòng Mallia Senses, màu trắng','Mặt che trơn 1 module dòng Mallia Senses của Legrand, màu trắng. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('MAL-MT2-B','Mặt che trơn 2 module Mallia Senses màu đen mờ','mat-che-tron-2-module-mallia-senses-mau-den-mo',3,2,26000,39000,39000,0,'Cái',0,139,0,'Khung đỡ, vít','Mặt che trơn 2 module, 2 module, dòng Mallia Senses, màu đen mờ','Mặt che trơn 2 module dòng Mallia Senses của Legrand, màu đen mờ. Dữ liệu mẫu.',12,'Bảo hành điện tử',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('RX3-1P-6A','Aptomat MCB 1 cực 6A Legrand RX3 4.5kA','aptomat-mcb-1-cuc-6a-legrand-rx3-4-5ka',4,NULL,35000,50000,50000,0,'Cái',0,71,0,NULL,'MCB 1 cực, 6A, dòng cắt 4.5kA','Aptomat MCB 1 cực 6A series RX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('DX3-1P-10A','Aptomat MCB 1 cực 10A Legrand DX3 6kA','aptomat-mcb-1-cuc-10a-legrand-dx3-6ka',4,NULL,46000,65000,65000,0,'Cái',0,209,0,NULL,'MCB 1 cực, 10A, dòng cắt 6kA','Aptomat MCB 1 cực 10A series DX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('RX3-1P-10A','Aptomat MCB 1 cực 10A Legrand RX3 4.5kA','aptomat-mcb-1-cuc-10a-legrand-rx3-4-5ka',4,NULL,36000,52000,52000,0,'Cái',0,138,0,NULL,'MCB 1 cực, 10A, dòng cắt 4.5kA','Aptomat MCB 1 cực 10A series RX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('DX3-1P-20A','Aptomat MCB 1 cực 20A Legrand DX3 6kA','aptomat-mcb-1-cuc-20a-legrand-dx3-6ka',4,NULL,51000,75000,75000,0,'Cái',0,251,0,NULL,'MCB 1 cực, 20A, dòng cắt 6kA','Aptomat MCB 1 cực 20A series DX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('DX3-1P-32A','Aptomat MCB 1 cực 32A Legrand DX3 6kA','aptomat-mcb-1-cuc-32a-legrand-dx3-6ka',4,NULL,66000,94000,94000,0,'Cái',0,195,0,NULL,'MCB 1 cực, 32A, dòng cắt 6kA','Aptomat MCB 1 cực 32A series DX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('DX3-1P-40A','Aptomat MCB 1 cực 40A Legrand DX3 6kA','aptomat-mcb-1-cuc-40a-legrand-dx3-6ka',4,NULL,80000,119000,119000,0,'Cái',0,107,0,NULL,'MCB 1 cực, 40A, dòng cắt 6kA','Aptomat MCB 1 cực 40A series DX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('DX3-1P-50A','Aptomat MCB 1 cực 50A Legrand DX3 6kA','aptomat-mcb-1-cuc-50a-legrand-dx3-6ka',4,NULL,97000,138000,138000,0,'Cái',0,106,0,NULL,'MCB 1 cực, 50A, dòng cắt 6kA','Aptomat MCB 1 cực 50A series DX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('RX3-1P-50A','Aptomat MCB 1 cực 50A Legrand RX3 4.5kA','aptomat-mcb-1-cuc-50a-legrand-rx3-4-5ka',4,NULL,74000,110000,110000,0,'Cái',0,101,0,NULL,'MCB 1 cực, 50A, dòng cắt 4.5kA','Aptomat MCB 1 cực 50A series RX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('DX3-1P-63A','Aptomat MCB 1 cực 63A Legrand DX3 6kA','aptomat-mcb-1-cuc-63a-legrand-dx3-6ka',4,NULL,109000,156000,156000,0,'Cái',0,194,0,NULL,'MCB 1 cực, 63A, dòng cắt 6kA','Aptomat MCB 1 cực 63A series DX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('RX3-1P-63A','Aptomat MCB 1 cực 63A Legrand RX3 4.5kA','aptomat-mcb-1-cuc-63a-legrand-rx3-4-5ka',4,NULL,88000,125000,125000,0,'Cái',0,252,0,NULL,'MCB 1 cực, 63A, dòng cắt 4.5kA','Aptomat MCB 1 cực 63A series RX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('DX3-2P-6A','Aptomat MCB 2 cực 6A Legrand DX3 6kA','aptomat-mcb-2-cuc-6a-legrand-dx3-6ka',4,NULL,94000,131000,131000,0,'Cái',0,43,0,NULL,'MCB 2 cực, 6A, dòng cắt 6kA','Aptomat MCB 2 cực 6A series DX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('RX3-2P-6A','Aptomat MCB 2 cực 6A Legrand RX3 4.5kA','aptomat-mcb-2-cuc-6a-legrand-rx3-4-5ka',4,NULL,66000,105000,105000,0,'Cái',0,79,0,NULL,'MCB 2 cực, 6A, dòng cắt 4.5kA','Aptomat MCB 2 cực 6A series RX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('DX3-2P-10A','Aptomat MCB 2 cực 10A Legrand DX3 6kA','aptomat-mcb-2-cuc-10a-legrand-dx3-6ka',4,NULL,87000,136000,136000,0,'Cái',0,156,0,NULL,'MCB 2 cực, 10A, dòng cắt 6kA','Aptomat MCB 2 cực 10A series DX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('RX3-2P-10A','Aptomat MCB 2 cực 10A Legrand RX3 4.5kA','aptomat-mcb-2-cuc-10a-legrand-rx3-4-5ka',4,NULL,72000,109000,109000,0,'Cái',0,283,0,NULL,'MCB 2 cực, 10A, dòng cắt 4.5kA','Aptomat MCB 2 cực 10A series RX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('DX3-2P-16A','Aptomat MCB 2 cực 16A Legrand DX3 6kA','aptomat-mcb-2-cuc-16a-legrand-dx3-6ka',4,NULL,103000,144000,144000,0,'Cái',0,35,0,NULL,'MCB 2 cực, 16A, dòng cắt 6kA','Aptomat MCB 2 cực 16A series DX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('RX3-2P-16A','Aptomat MCB 2 cực 16A Legrand RX3 4.5kA','aptomat-mcb-2-cuc-16a-legrand-rx3-4-5ka',4,NULL,73000,116000,99000,14.66,'Cái',0,294,0,NULL,'MCB 2 cực, 16A, dòng cắt 4.5kA','Aptomat MCB 2 cực 16A series RX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('DX3-2P-20A','Aptomat MCB 2 cực 20A Legrand DX3 6kA','aptomat-mcb-2-cuc-20a-legrand-dx3-6ka',4,NULL,108000,158000,158000,0,'Cái',0,186,0,NULL,'MCB 2 cực, 20A, dòng cắt 6kA','Aptomat MCB 2 cực 20A series DX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('DX3-2P-25A','Aptomat MCB 2 cực 25A Legrand DX3 6kA','aptomat-mcb-2-cuc-25a-legrand-dx3-6ka',4,NULL,126000,178000,178000,0,'Cái',0,125,0,NULL,'MCB 2 cực, 25A, dòng cắt 6kA','Aptomat MCB 2 cực 25A series DX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('RX3-2P-25A','Aptomat MCB 2 cực 25A Legrand RX3 4.5kA','aptomat-mcb-2-cuc-25a-legrand-rx3-4-5ka',4,NULL,95000,143000,143000,0,'Cái',0,151,0,NULL,'MCB 2 cực, 25A, dòng cắt 4.5kA','Aptomat MCB 2 cực 25A series RX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('RX3-2P-32A','Aptomat MCB 2 cực 32A Legrand RX3 4.5kA','aptomat-mcb-2-cuc-32a-legrand-rx3-4-5ka',4,NULL,108000,158000,158000,0,'Cái',0,252,0,NULL,'MCB 2 cực, 32A, dòng cắt 4.5kA','Aptomat MCB 2 cực 32A series RX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('DX3-2P-40A','Aptomat MCB 2 cực 40A Legrand DX3 6kA','aptomat-mcb-2-cuc-40a-legrand-dx3-6ka',4,NULL,171000,249000,229000,8.03,'Cái',0,27,0,NULL,'MCB 2 cực, 40A, dòng cắt 6kA','Aptomat MCB 2 cực 40A series DX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('DX3-2P-50A','Aptomat MCB 2 cực 50A Legrand DX3 6kA','aptomat-mcb-2-cuc-50a-legrand-dx3-6ka',4,NULL,181000,289000,289000,0,'Cái',0,166,0,NULL,'MCB 2 cực, 50A, dòng cắt 6kA','Aptomat MCB 2 cực 50A series DX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('RX3-2P-50A','Aptomat MCB 2 cực 50A Legrand RX3 4.5kA','aptomat-mcb-2-cuc-50a-legrand-rx3-4-5ka',4,NULL,150000,231000,219000,5.19,'Cái',0,87,0,NULL,'MCB 2 cực, 50A, dòng cắt 4.5kA','Aptomat MCB 2 cực 50A series RX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('RX3-3P-10A','Aptomat MCB 3 cực 10A Legrand RX3 4.5kA','aptomat-mcb-3-cuc-10a-legrand-rx3-4-5ka',4,NULL,118000,172000,146000,15.12,'Cái',0,147,0,NULL,'MCB 3 cực, 10A, dòng cắt 4.5kA','Aptomat MCB 3 cực 10A series RX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('RX3-3P-16A','Aptomat MCB 3 cực 16A Legrand RX3 4.5kA','aptomat-mcb-3-cuc-16a-legrand-rx3-4-5ka',4,NULL,118000,182000,182000,0,'Cái',0,242,0,NULL,'MCB 3 cực, 16A, dòng cắt 4.5kA','Aptomat MCB 3 cực 16A series RX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('DX3-3P-20A','Aptomat MCB 3 cực 20A Legrand DX3 6kA','aptomat-mcb-3-cuc-20a-legrand-dx3-6ka',4,NULL,172000,248000,248000,0,'Cái',0,211,0,NULL,'MCB 3 cực, 20A, dòng cắt 6kA','Aptomat MCB 3 cực 20A series DX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('RX3-3P-20A','Aptomat MCB 3 cực 20A Legrand RX3 4.5kA','aptomat-mcb-3-cuc-20a-legrand-rx3-4-5ka',4,NULL,135000,198000,198000,0,'Cái',0,62,0,NULL,'MCB 3 cực, 20A, dòng cắt 4.5kA','Aptomat MCB 3 cực 20A series RX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('DX3-3P-25A','Aptomat MCB 3 cực 25A Legrand DX3 6kA','aptomat-mcb-3-cuc-25a-legrand-dx3-6ka',4,NULL,180000,280000,280000,0,'Cái',0,116,0,NULL,'MCB 3 cực, 25A, dòng cắt 6kA','Aptomat MCB 3 cực 25A series DX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('RX3-3P-25A','Aptomat MCB 3 cực 25A Legrand RX3 4.5kA','aptomat-mcb-3-cuc-25a-legrand-rx3-4-5ka',4,NULL,151000,224000,224000,0,'Cái',0,167,0,NULL,'MCB 3 cực, 25A, dòng cắt 4.5kA','Aptomat MCB 3 cực 25A series RX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('DX3-3P-32A','Aptomat MCB 3 cực 32A Legrand DX3 6kA','aptomat-mcb-3-cuc-32a-legrand-dx3-6ka',4,NULL,204000,309000,309000,0,'Cái',0,73,0,NULL,'MCB 3 cực, 32A, dòng cắt 6kA','Aptomat MCB 3 cực 32A series DX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('RX3-3P-32A','Aptomat MCB 3 cực 32A Legrand RX3 4.5kA','aptomat-mcb-3-cuc-32a-legrand-rx3-4-5ka',4,NULL,154000,248000,236000,4.84,'Cái',0,142,0,NULL,'MCB 3 cực, 32A, dòng cắt 4.5kA','Aptomat MCB 3 cực 32A series RX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('DX3-3P-40A','Aptomat MCB 3 cực 40A Legrand DX3 6kA','aptomat-mcb-3-cuc-40a-legrand-dx3-6ka',4,NULL,247000,392000,392000,0,'Cái',0,222,0,NULL,'MCB 3 cực, 40A, dòng cắt 6kA','Aptomat MCB 3 cực 40A series DX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('RX3-3P-40A','Aptomat MCB 3 cực 40A Legrand RX3 4.5kA','aptomat-mcb-3-cuc-40a-legrand-rx3-4-5ka',4,NULL,200000,314000,314000,0,'Cái',0,46,0,NULL,'MCB 3 cực, 40A, dòng cắt 4.5kA','Aptomat MCB 3 cực 40A series RX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('RX3-3P-50A','Aptomat MCB 3 cực 50A Legrand RX3 4.5kA','aptomat-mcb-3-cuc-50a-legrand-rx3-4-5ka',4,NULL,NULL,NULL,NULL,0,'Cái',1,255,0,NULL,'MCB 3 cực, 50A, dòng cắt 4.5kA, bán theo báo giá','Aptomat MCB 3 cực 50A series RX3, bảo vệ quá tải và ngắn mạch. Sản phẩm bán theo báo giá.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('DX3-3P-63A','Aptomat MCB 3 cực 63A Legrand DX3 6kA','aptomat-mcb-3-cuc-63a-legrand-dx3-6ka',4,NULL,NULL,NULL,NULL,0,'Cái',1,171,0,NULL,'MCB 3 cực, 63A, dòng cắt 6kA, bán theo báo giá','Aptomat MCB 3 cực 63A series DX3, bảo vệ quá tải và ngắn mạch. Sản phẩm bán theo báo giá.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('RX3-3P-63A','Aptomat MCB 3 cực 63A Legrand RX3 4.5kA','aptomat-mcb-3-cuc-63a-legrand-rx3-4-5ka',4,NULL,NULL,NULL,NULL,0,'Cái',1,155,0,NULL,'MCB 3 cực, 63A, dòng cắt 4.5kA, bán theo báo giá','Aptomat MCB 3 cực 63A series RX3, bảo vệ quá tải và ngắn mạch. Sản phẩm bán theo báo giá.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('DX3-4P-6A','Aptomat MCB 4 cực 6A Legrand DX3 6kA','aptomat-mcb-4-cuc-6a-legrand-dx3-6ka',4,NULL,169000,269000,269000,0,'Cái',0,162,0,NULL,'MCB 4 cực, 6A, dòng cắt 6kA','Aptomat MCB 4 cực 6A series DX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('RX3-4P-6A','Aptomat MCB 4 cực 6A Legrand RX3 4.5kA','aptomat-mcb-4-cuc-6a-legrand-rx3-4-5ka',4,NULL,149000,215000,215000,0,'Cái',0,77,0,NULL,'MCB 4 cực, 6A, dòng cắt 4.5kA','Aptomat MCB 4 cực 6A series RX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('RX3-4P-10A','Aptomat MCB 4 cực 10A Legrand RX3 4.5kA','aptomat-mcb-4-cuc-10a-legrand-rx3-4-5ka',4,NULL,158000,224000,190000,15.18,'Cái',0,34,0,NULL,'MCB 4 cực, 10A, dòng cắt 4.5kA','Aptomat MCB 4 cực 10A series RX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('RX3-4P-16A','Aptomat MCB 4 cực 16A Legrand RX3 4.5kA','aptomat-mcb-4-cuc-16a-legrand-rx3-4-5ka',4,NULL,166000,236000,236000,0,'Cái',0,44,0,NULL,'MCB 4 cực, 16A, dòng cắt 4.5kA','Aptomat MCB 4 cực 16A series RX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('DX3-4P-20A','Aptomat MCB 4 cực 20A Legrand DX3 6kA','aptomat-mcb-4-cuc-20a-legrand-dx3-6ka',4,NULL,222000,322000,322000,0,'Cái',0,159,0,NULL,'MCB 4 cực, 20A, dòng cắt 6kA','Aptomat MCB 4 cực 20A series DX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('RX3-4P-20A','Aptomat MCB 4 cực 20A Legrand RX3 4.5kA','aptomat-mcb-4-cuc-20a-legrand-rx3-4-5ka',4,NULL,168000,258000,258000,0,'Cái',0,232,0,NULL,'MCB 4 cực, 20A, dòng cắt 4.5kA','Aptomat MCB 4 cực 20A series RX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('DX3-4P-25A','Aptomat MCB 4 cực 25A Legrand DX3 6kA','aptomat-mcb-4-cuc-25a-legrand-dx3-6ka',4,NULL,231000,366000,366000,0,'Cái',0,56,0,NULL,'MCB 4 cực, 25A, dòng cắt 6kA','Aptomat MCB 4 cực 25A series DX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('DX3-4P-32A','Aptomat MCB 4 cực 32A Legrand DX3 6kA','aptomat-mcb-4-cuc-32a-legrand-dx3-6ka',4,NULL,253000,403000,355000,11.91,'Cái',0,113,0,NULL,'MCB 4 cực, 32A, dòng cắt 6kA','Aptomat MCB 4 cực 32A series DX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('RX3-4P-32A','Aptomat MCB 4 cực 32A Legrand RX3 4.5kA','aptomat-mcb-4-cuc-32a-legrand-rx3-4-5ka',4,NULL,220000,322000,322000,0,'Cái',0,113,0,NULL,'MCB 4 cực, 32A, dòng cắt 4.5kA','Aptomat MCB 4 cực 32A series RX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('RX3-4P-40A','Aptomat MCB 4 cực 40A Legrand RX3 4.5kA','aptomat-mcb-4-cuc-40a-legrand-rx3-4-5ka',4,NULL,267000,408000,408000,0,'Cái',0,286,0,NULL,'MCB 4 cực, 40A, dòng cắt 4.5kA','Aptomat MCB 4 cực 40A series RX3, bảo vệ quá tải và ngắn mạch. Dữ liệu mẫu.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('DX3-4P-50A','Aptomat MCB 4 cực 50A Legrand DX3 6kA','aptomat-mcb-4-cuc-50a-legrand-dx3-6ka',4,NULL,NULL,NULL,NULL,0,'Cái',1,15,0,NULL,'MCB 4 cực, 50A, dòng cắt 6kA, bán theo báo giá','Aptomat MCB 4 cực 50A series DX3, bảo vệ quá tải và ngắn mạch. Sản phẩm bán theo báo giá.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('RX3-4P-50A','Aptomat MCB 4 cực 50A Legrand RX3 4.5kA','aptomat-mcb-4-cuc-50a-legrand-rx3-4-5ka',4,NULL,NULL,NULL,NULL,0,'Cái',1,25,0,NULL,'MCB 4 cực, 50A, dòng cắt 4.5kA, bán theo báo giá','Aptomat MCB 4 cực 50A series RX3, bảo vệ quá tải và ngắn mạch. Sản phẩm bán theo báo giá.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('DX3-4P-63A','Aptomat MCB 4 cực 63A Legrand DX3 6kA','aptomat-mcb-4-cuc-63a-legrand-dx3-6ka',4,NULL,NULL,NULL,NULL,0,'Cái',1,171,0,NULL,'MCB 4 cực, 63A, dòng cắt 6kA, bán theo báo giá','Aptomat MCB 4 cực 63A series DX3, bảo vệ quá tải và ngắn mạch. Sản phẩm bán theo báo giá.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('RX3-4P-63A','Aptomat MCB 4 cực 63A Legrand RX3 4.5kA','aptomat-mcb-4-cuc-63a-legrand-rx3-4-5ka',4,NULL,NULL,NULL,NULL,0,'Cái',1,113,0,NULL,'MCB 4 cực, 63A, dòng cắt 4.5kA, bán theo báo giá','Aptomat MCB 4 cực 63A series RX3, bảo vệ quá tải và ngắn mạch. Sản phẩm bán theo báo giá.',24,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('TD-4M-N-M','Tủ điện nổi 4 module vỏ kim loại Legrand','tu-dien-noi-4-module-vo-kim-loai-legrand',5,NULL,249000,378000,378000,0,'Cái',0,24,0,NULL,'Tủ điện nổi 4 module, vỏ kim loại','Tủ điện nổi 4 module vỏ kim loại của Legrand. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('TD-4M-N-P','Tủ điện nổi 4 module vỏ nhựa Legrand','tu-dien-noi-4-module-vo-nhua-legrand',5,NULL,201000,302000,302000,0,'Cái',0,173,0,NULL,'Tủ điện nổi 4 module, vỏ nhựa','Tủ điện nổi 4 module vỏ nhựa của Legrand. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('TD-4M-AT-M','Tủ điện âm tường 4 module vỏ kim loại Legrand','tu-dien-am-tuong-4-module-vo-kim-loai-legrand',5,NULL,298000,424000,390000,8.02,'Cái',0,58,0,NULL,'Tủ điện âm tường 4 module, vỏ kim loại','Tủ điện âm tường 4 module vỏ kim loại của Legrand. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('TD-4M-AT-P','Tủ điện âm tường 4 module vỏ nhựa Legrand','tu-dien-am-tuong-4-module-vo-nhua-legrand',5,NULL,208000,332000,332000,0,'Cái',0,139,0,NULL,'Tủ điện âm tường 4 module, vỏ nhựa','Tủ điện âm tường 4 module vỏ nhựa của Legrand. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('TD-6M-N-M','Tủ điện nổi 6 module vỏ kim loại Legrand','tu-dien-noi-6-module-vo-kim-loai-legrand',5,NULL,319000,492000,492000,0,'Cái',0,265,0,NULL,'Tủ điện nổi 6 module, vỏ kim loại','Tủ điện nổi 6 module vỏ kim loại của Legrand. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('TD-6M-N-P','Tủ điện nổi 6 module vỏ nhựa Legrand','tu-dien-noi-6-module-vo-nhua-legrand',5,NULL,262000,378000,378000,0,'Cái',0,276,0,NULL,'Tủ điện nổi 6 module, vỏ nhựa','Tủ điện nổi 6 module vỏ nhựa của Legrand. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('TD-6M-AT-M','Tủ điện âm tường 6 module vỏ kim loại Legrand','tu-dien-am-tuong-6-module-vo-kim-loai-legrand',5,NULL,361000,560000,560000,0,'Cái',0,220,0,NULL,'Tủ điện âm tường 6 module, vỏ kim loại','Tủ điện âm tường 6 module vỏ kim loại của Legrand. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('TD-6M-AT-P','Tủ điện âm tường 6 module vỏ nhựa Legrand','tu-dien-am-tuong-6-module-vo-nhua-legrand',5,NULL,280000,424000,424000,0,'Cái',0,181,0,NULL,'Tủ điện âm tường 6 module, vỏ nhựa','Tủ điện âm tường 6 module vỏ nhựa của Legrand. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('TD-8M-N-P','Tủ điện nổi 8 module vỏ nhựa Legrand','tu-dien-noi-8-module-vo-nhua-legrand',5,NULL,296000,454000,454000,0,'Cái',0,286,0,NULL,'Tủ điện nổi 8 module, vỏ nhựa','Tủ điện nổi 8 module vỏ nhựa của Legrand. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('TD-8M-AT-P','Tủ điện âm tường 8 module vỏ nhựa Legrand','tu-dien-am-tuong-8-module-vo-nhua-legrand',5,NULL,351000,515000,515000,0,'Cái',0,122,0,NULL,'Tủ điện âm tường 8 module, vỏ nhựa','Tủ điện âm tường 8 module vỏ nhựa của Legrand. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('TD-12M-N-M','Tủ điện nổi 12 module vỏ kim loại Legrand','tu-dien-noi-12-module-vo-kim-loai-legrand',5,NULL,600000,834000,767000,8.03,'Cái',0,31,0,NULL,'Tủ điện nổi 12 module, vỏ kim loại','Tủ điện nổi 12 module vỏ kim loại của Legrand. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('TD-12M-N-P','Tủ điện nổi 12 module vỏ nhựa Legrand','tu-dien-noi-12-module-vo-nhua-legrand',5,NULL,435000,606000,606000,0,'Cái',0,193,0,NULL,'Tủ điện nổi 12 module, vỏ nhựa','Tủ điện nổi 12 module vỏ nhựa của Legrand. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('TD-12M-AT-M','Tủ điện âm tường 12 module vỏ kim loại Legrand','tu-dien-am-tuong-12-module-vo-kim-loai-legrand',5,NULL,624000,971000,971000,0,'Cái',0,262,0,NULL,'Tủ điện âm tường 12 module, vỏ kim loại','Tủ điện âm tường 12 module vỏ kim loại của Legrand. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('TD-12M-AT-P','Tủ điện âm tường 12 module vỏ nhựa Legrand','tu-dien-am-tuong-12-module-vo-nhua-legrand',5,NULL,455000,697000,697000,0,'Cái',0,260,0,NULL,'Tủ điện âm tường 12 module, vỏ nhựa','Tủ điện âm tường 12 module vỏ nhựa của Legrand. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('TD-18M-N-M','Tủ điện nổi 18 module vỏ kim loại Legrand','tu-dien-noi-18-module-vo-kim-loai-legrand',5,NULL,756000,1176000,1176000,0,'Cái',0,229,0,NULL,'Tủ điện nổi 18 module, vỏ kim loại','Tủ điện nổi 18 module vỏ kim loại của Legrand. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('TD-18M-N-P','Tủ điện nổi 18 module vỏ nhựa Legrand','tu-dien-noi-18-module-vo-nhua-legrand',5,NULL,571000,834000,751000,9.95,'Cái',0,41,0,NULL,'Tủ điện nổi 18 module, vỏ nhựa','Tủ điện nổi 18 module vỏ nhựa của Legrand. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('TD-18M-AT-M','Tủ điện âm tường 18 module vỏ kim loại Legrand','tu-dien-am-tuong-18-module-vo-kim-loai-legrand',5,NULL,941000,1381000,1381000,0,'Cái',0,185,0,NULL,'Tủ điện âm tường 18 module, vỏ kim loại','Tủ điện âm tường 18 module vỏ kim loại của Legrand. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('TD-18M-AT-P','Tủ điện âm tường 18 module vỏ nhựa Legrand','tu-dien-am-tuong-18-module-vo-nhua-legrand',5,NULL,655000,971000,971000,0,'Cái',0,195,0,NULL,'Tủ điện âm tường 18 module, vỏ nhựa','Tủ điện âm tường 18 module vỏ nhựa của Legrand. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('TD-24M-N-M','Tủ điện nổi 24 module vỏ kim loại Legrand','tu-dien-noi-24-module-vo-kim-loai-legrand',5,NULL,1046000,1518000,1518000,0,'Cái',0,113,0,NULL,'Tủ điện nổi 24 module, vỏ kim loại','Tủ điện nổi 24 module vỏ kim loại của Legrand. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('TD-24M-N-P','Tủ điện nổi 24 module vỏ nhựa Legrand','tu-dien-noi-24-module-vo-nhua-legrand',5,NULL,756000,1062000,1062000,0,'Cái',0,287,0,NULL,'Tủ điện nổi 24 module, vỏ nhựa','Tủ điện nổi 24 module vỏ nhựa của Legrand. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('TD-24M-AT-M','Tủ điện âm tường 24 module vỏ kim loại Legrand','tu-dien-am-tuong-24-module-vo-kim-loai-legrand',5,NULL,1202000,1792000,1792000,0,'Cái',0,140,0,NULL,'Tủ điện âm tường 24 module, vỏ kim loại','Tủ điện âm tường 24 module vỏ kim loại của Legrand. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('TD-24M-AT-P','Tủ điện âm tường 24 module vỏ nhựa Legrand','tu-dien-am-tuong-24-module-vo-nhua-legrand',5,NULL,874000,1244000,1057000,15.03,'Cái',0,294,0,NULL,'Tủ điện âm tường 24 module, vỏ nhựa','Tủ điện âm tường 24 module vỏ nhựa của Legrand. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('TD-36M-N-M','Tủ điện nổi 36 module vỏ kim loại Legrand','tu-dien-noi-36-module-vo-kim-loai-legrand',5,NULL,NULL,NULL,NULL,0,'Cái',1,278,0,NULL,'Tủ điện nổi 36 module, vỏ kim loại, bán theo báo giá','Tủ điện nổi 36 module vỏ kim loại của Legrand. Sản phẩm bán theo báo giá.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('TD-36M-N-P','Tủ điện nổi 36 module vỏ nhựa Legrand','tu-dien-noi-36-module-vo-nhua-legrand',5,NULL,960000,1518000,1518000,0,'Cái',0,186,0,NULL,'Tủ điện nổi 36 module, vỏ nhựa','Tủ điện nổi 36 module vỏ nhựa của Legrand. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('TD-36M-AT-M','Tủ điện âm tường 36 module vỏ kim loại Legrand','tu-dien-am-tuong-36-module-vo-kim-loai-legrand',5,NULL,NULL,NULL,NULL,0,'Cái',1,216,0,NULL,'Tủ điện âm tường 36 module, vỏ kim loại, bán theo báo giá','Tủ điện âm tường 36 module vỏ kim loại của Legrand. Sản phẩm bán theo báo giá.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('TD-36M-AT-P','Tủ điện âm tường 36 module vỏ nhựa Legrand','tu-dien-am-tuong-36-module-vo-nhua-legrand',5,NULL,1221000,1792000,1792000,0,'Cái',0,285,0,NULL,'Tủ điện âm tường 36 module, vỏ nhựa','Tủ điện âm tường 36 module vỏ nhựa của Legrand. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('TD-48M-N-M','Tủ điện nổi 48 module vỏ kim loại Legrand','tu-dien-noi-48-module-vo-kim-loai-legrand',5,NULL,NULL,NULL,NULL,0,'Cái',1,51,0,NULL,'Tủ điện nổi 48 module, vỏ kim loại, bán theo báo giá','Tủ điện nổi 48 module vỏ kim loại của Legrand. Sản phẩm bán theo báo giá.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('TD-48M-N-P','Tủ điện nổi 48 module vỏ nhựa Legrand','tu-dien-noi-48-module-vo-nhua-legrand',5,NULL,1335000,1974000,1974000,0,'Cái',0,20,0,NULL,'Tủ điện nổi 48 module, vỏ nhựa','Tủ điện nổi 48 module vỏ nhựa của Legrand. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('TD-48M-AT-M','Tủ điện âm tường 48 module vỏ kim loại Legrand','tu-dien-am-tuong-48-module-vo-kim-loai-legrand',5,NULL,NULL,NULL,NULL,0,'Cái',1,231,0,NULL,'Tủ điện âm tường 48 module, vỏ kim loại, bán theo báo giá','Tủ điện âm tường 48 module vỏ kim loại của Legrand. Sản phẩm bán theo báo giá.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('TD-48M-AT-P','Tủ điện âm tường 48 module vỏ nhựa Legrand','tu-dien-am-tuong-48-module-vo-nhua-legrand',5,NULL,1656000,2339000,2339000,0,'Cái',0,248,0,NULL,'Tủ điện âm tường 48 module, vỏ nhựa','Tủ điện âm tường 48 module vỏ nhựa của Legrand. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('AS-2M-T-NHUA','Hộp âm sàn tròn 2 module nắp nhựa Legrand','hop-am-san-tron-2-module-nap-nhua-legrand',6,NULL,472000,740000,681000,7.97,'Bộ',0,36,0,'Nắp đậy, vít','Hộp âm sàn tròn, 2 module, nắp nhựa','Hộp âm sàn tròn 2 module, nắp nhựa, dùng cho văn phòng và nhà ở. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('AS-2M-T-INOX','Hộp âm sàn tròn 2 module nắp thép không gỉ Legrand','hop-am-san-tron-2-module-nap-thep-khong-gi-legrand',6,NULL,594000,890000,890000,0,'Bộ',0,30,0,'Nắp đậy, vít','Hộp âm sàn tròn, 2 module, nắp thép không gỉ','Hộp âm sàn tròn 2 module, nắp thép không gỉ, dùng cho văn phòng và nhà ở. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('AS-2M-T-DONG','Hộp âm sàn tròn 2 module nắp đồng Legrand','hop-am-san-tron-2-module-nap-dong-legrand',6,NULL,591000,890000,890000,0,'Bộ',0,251,0,'Nắp đậy, vít','Hộp âm sàn tròn, 2 module, nắp đồng','Hộp âm sàn tròn 2 module, nắp đồng, dùng cho văn phòng và nhà ở. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('AS-2M-V-NHUA','Hộp âm sàn vuông 2 module nắp nhựa Legrand','hop-am-san-vuong-2-module-nap-nhua-legrand',6,NULL,461000,740000,740000,0,'Bộ',0,84,0,'Nắp đậy, vít','Hộp âm sàn vuông, 2 module, nắp nhựa','Hộp âm sàn vuông 2 module, nắp nhựa, dùng cho văn phòng và nhà ở. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('AS-2M-V-INOX','Hộp âm sàn vuông 2 module nắp thép không gỉ Legrand','hop-am-san-vuong-2-module-nap-thep-khong-gi-legrand',6,NULL,562000,890000,846000,4.94,'Bộ',0,252,0,'Nắp đậy, vít','Hộp âm sàn vuông, 2 module, nắp thép không gỉ','Hộp âm sàn vuông 2 module, nắp thép không gỉ, dùng cho văn phòng và nhà ở. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('AS-2M-V-DONG','Hộp âm sàn vuông 2 module nắp đồng Legrand','hop-am-san-vuong-2-module-nap-dong-legrand',6,NULL,593000,890000,890000,0,'Bộ',0,216,0,'Nắp đậy, vít','Hộp âm sàn vuông, 2 module, nắp đồng','Hộp âm sàn vuông 2 module, nắp đồng, dùng cho văn phòng và nhà ở. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('AS-3M-T-NHUA','Hộp âm sàn tròn 3 module nắp nhựa Legrand','hop-am-san-tron-3-module-nap-nhua-legrand',6,NULL,645000,960000,960000,0,'Bộ',0,71,0,'Nắp đậy, vít','Hộp âm sàn tròn, 3 module, nắp nhựa','Hộp âm sàn tròn 3 module, nắp nhựa, dùng cho văn phòng và nhà ở. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('AS-3M-T-DONG','Hộp âm sàn tròn 3 module nắp đồng Legrand','hop-am-san-tron-3-module-nap-dong-legrand',6,NULL,699000,1110000,1110000,0,'Bộ',0,192,0,'Nắp đậy, vít','Hộp âm sàn tròn, 3 module, nắp đồng','Hộp âm sàn tròn 3 module, nắp đồng, dùng cho văn phòng và nhà ở. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('AS-3M-V-NHUA','Hộp âm sàn vuông 3 module nắp nhựa Legrand','hop-am-san-vuong-3-module-nap-nhua-legrand',6,NULL,625000,960000,960000,0,'Bộ',0,72,0,'Nắp đậy, vít','Hộp âm sàn vuông, 3 module, nắp nhựa','Hộp âm sàn vuông 3 module, nắp nhựa, dùng cho văn phòng và nhà ở. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('AS-3M-V-INOX','Hộp âm sàn vuông 3 module nắp thép không gỉ Legrand','hop-am-san-vuong-3-module-nap-thep-khong-gi-legrand',6,NULL,773000,1110000,1054000,5.05,'Bộ',0,145,0,'Nắp đậy, vít','Hộp âm sàn vuông, 3 module, nắp thép không gỉ','Hộp âm sàn vuông 3 module, nắp thép không gỉ, dùng cho văn phòng và nhà ở. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('AS-3M-V-DONG','Hộp âm sàn vuông 3 module nắp đồng Legrand','hop-am-san-vuong-3-module-nap-dong-legrand',6,NULL,739000,1110000,1110000,0,'Bộ',0,70,0,'Nắp đậy, vít','Hộp âm sàn vuông, 3 module, nắp đồng','Hộp âm sàn vuông 3 module, nắp đồng, dùng cho văn phòng và nhà ở. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('AS-4M-T-NHUA','Hộp âm sàn tròn 4 module nắp nhựa Legrand','hop-am-san-tron-4-module-nap-nhua-legrand',6,NULL,808000,1180000,1180000,0,'Bộ',0,134,0,'Nắp đậy, vít','Hộp âm sàn tròn, 4 module, nắp nhựa','Hộp âm sàn tròn 4 module, nắp nhựa, dùng cho văn phòng và nhà ở. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('AS-4M-T-INOX','Hộp âm sàn tròn 4 module nắp thép không gỉ Legrand','hop-am-san-tron-4-module-nap-thep-khong-gi-legrand',6,NULL,850000,1330000,1330000,0,'Bộ',0,226,0,'Nắp đậy, vít','Hộp âm sàn tròn, 4 module, nắp thép không gỉ','Hộp âm sàn tròn 4 module, nắp thép không gỉ, dùng cho văn phòng và nhà ở. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('AS-4M-V-NHUA','Hộp âm sàn vuông 4 module nắp nhựa Legrand','hop-am-san-vuong-4-module-nap-nhua-legrand',6,NULL,833000,1180000,1180000,0,'Bộ',0,125,0,'Nắp đậy, vít','Hộp âm sàn vuông, 4 module, nắp nhựa','Hộp âm sàn vuông 4 module, nắp nhựa, dùng cho văn phòng và nhà ở. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('AS-4M-V-INOX','Hộp âm sàn vuông 4 module nắp thép không gỉ Legrand','hop-am-san-vuong-4-module-nap-thep-khong-gi-legrand',6,NULL,849000,1330000,1330000,0,'Bộ',0,116,0,'Nắp đậy, vít','Hộp âm sàn vuông, 4 module, nắp thép không gỉ','Hộp âm sàn vuông 4 module, nắp thép không gỉ, dùng cho văn phòng và nhà ở. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('AS-4M-V-DONG','Hộp âm sàn vuông 4 module nắp đồng Legrand','hop-am-san-vuong-4-module-nap-dong-legrand',6,NULL,844000,1330000,1224000,7.97,'Bộ',0,152,0,'Nắp đậy, vít','Hộp âm sàn vuông, 4 module, nắp đồng','Hộp âm sàn vuông 4 module, nắp đồng, dùng cho văn phòng và nhà ở. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('AS-6M-T-NHUA','Hộp âm sàn tròn 6 module nắp nhựa Legrand','hop-am-san-tron-6-module-nap-nhua-legrand',6,NULL,1143000,1620000,1620000,0,'Bộ',0,119,0,'Nắp đậy, vít','Hộp âm sàn tròn, 6 module, nắp nhựa','Hộp âm sàn tròn 6 module, nắp nhựa, dùng cho văn phòng và nhà ở. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('AS-6M-T-DONG','Hộp âm sàn tròn 6 module nắp đồng Legrand','hop-am-san-tron-6-module-nap-dong-legrand',6,NULL,1238000,1770000,1504000,15.03,'Bộ',0,245,0,'Nắp đậy, vít','Hộp âm sàn tròn, 6 module, nắp đồng','Hộp âm sàn tròn 6 module, nắp đồng, dùng cho văn phòng và nhà ở. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('AS-6M-V-NHUA','Hộp âm sàn vuông 6 module nắp nhựa Legrand','hop-am-san-vuong-6-module-nap-nhua-legrand',6,NULL,1158000,1620000,1620000,0,'Bộ',0,14,0,'Nắp đậy, vít','Hộp âm sàn vuông, 6 module, nắp nhựa','Hộp âm sàn vuông 6 module, nắp nhựa, dùng cho văn phòng và nhà ở. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.'),
 ('AS-6M-V-INOX','Hộp âm sàn vuông 6 module nắp thép không gỉ Legrand','hop-am-san-vuong-6-module-nap-thep-khong-gi-legrand',6,NULL,1172000,1770000,1558000,11.98,'Bộ',0,72,0,'Nắp đậy, vít','Hộp âm sàn vuông, 6 module, nắp thép không gỉ','Hộp âm sàn vuông 6 module, nắp thép không gỉ, dùng cho văn phòng và nhà ở. Dữ liệu mẫu.',12,'Bảo hành tại trung tâm hãng',3,'Đổi trả trong 3 ngày nếu lỗi do nhà sản xuất, giao hàng toàn quốc.');

INSERT INTO CT_THONGSO (MaSP, MaTS, GiaTri)
SELECT s.MaSP, v.MaTS, v.GiaTri FROM SANPHAM s JOIN (
  SELECT 'ART-OC2-B' AS MaHang, 1 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'ART-OC2-B' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'ART-OC2-B' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'ART-OC2-W' AS MaHang, 1 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'ART-OC2-W' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'ART-OC2-W' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'ART-OC2-Y' AS MaHang, 1 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'ART-OC2-Y' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'ART-OC2-Y' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'ART-OC3-B' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'ART-OC3-B' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'ART-OC3-B' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'ART-OC3-W' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'ART-OC3-W' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'ART-OC3-W' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'ART-OC3-Y' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'ART-OC3-Y' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'ART-OC3-Y' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'ART-OCDN-W' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'ART-OCDN-W' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'ART-OCDN-W' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'ART-OCDN-Y' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'ART-OCDN-Y' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'ART-OCDN-Y' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'ART-OCUSB-S' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'ART-OCUSB-S' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'ART-OCUSB-S' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'ART-OCUSB-Y' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'ART-OCUSB-Y' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'ART-OCUSB-Y' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'ART-OD2-S' AS MaHang, 1 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'ART-OD2-S' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'ART-OD2-S' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'ART-OD2-W' AS MaHang, 1 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'ART-OD2-W' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'ART-OD2-W' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'ART-OD3-B' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'ART-OD3-B' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'ART-OD3-B' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'ART-OD3-Y' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'ART-OD3-Y' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'ART-OD3-Y' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'ELO-OC2-G' AS MaHang, 1 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'ELO-OC2-G' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'ELO-OC2-G' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'ELO-OC2-W' AS MaHang, 1 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'ELO-OC2-W' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'ELO-OC2-W' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'ELO-OC2-Y' AS MaHang, 1 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'ELO-OC2-Y' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'ELO-OC2-Y' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'ELO-OC3-W' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'ELO-OC3-W' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'ELO-OC3-W' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'ELO-OC3-Y' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'ELO-OC3-Y' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'ELO-OC3-Y' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'ELO-OCDN-G' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'ELO-OCDN-G' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'ELO-OCDN-G' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'ELO-OCDN-W' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'ELO-OCDN-W' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'ELO-OCDN-W' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'ELO-OCDN-Y' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'ELO-OCDN-Y' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'ELO-OCDN-Y' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'ELO-OCUSB-G' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'ELO-OCUSB-G' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'ELO-OCUSB-G' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'ELO-OCUSB-W' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'ELO-OCUSB-W' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'ELO-OCUSB-W' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'ELO-OD3-Y' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'ELO-OD3-Y' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'ELO-OD3-Y' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'GAL-OC2-K' AS MaHang, 1 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'GAL-OC2-K' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'GAL-OC2-K' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'GAL-OC3-K' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'GAL-OC3-K' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'GAL-OC3-K' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'GAL-OC3-W' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'GAL-OC3-W' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'GAL-OC3-W' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'GAL-OCDN-G' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'GAL-OCDN-G' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'GAL-OCDN-G' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'GAL-OCDN-W' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'GAL-OCDN-W' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'GAL-OCDN-W' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'GAL-OCUSB-W' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'GAL-OCUSB-W' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'GAL-OCUSB-W' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'GAL-OD2-G' AS MaHang, 1 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'GAL-OD2-G' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'GAL-OD2-G' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'GAL-OD2-K' AS MaHang, 1 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'GAL-OD2-K' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'GAL-OD2-K' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'GAL-OD3-K' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'GAL-OD3-K' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'GAL-OD3-K' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'LIV-OC2-M' AS MaHang, 1 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'LIV-OC2-M' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'LIV-OC2-M' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'LIV-OC2-W' AS MaHang, 1 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'LIV-OC2-W' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'LIV-OC2-W' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'LIV-OC3-G' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'LIV-OC3-G' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'LIV-OC3-G' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'LIV-OCDN-G' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'LIV-OCDN-G' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'LIV-OCDN-G' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'LIV-OCDN-M' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'LIV-OCDN-M' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'LIV-OCDN-M' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'LIV-OCDN-W' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'LIV-OCDN-W' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'LIV-OCDN-W' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'LIV-OD2-M' AS MaHang, 1 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'LIV-OD2-M' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'LIV-OD2-M' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'LIV-OD3-W' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'LIV-OD3-W' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'LIV-OD3-W' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'MAL-OC2-B' AS MaHang, 1 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'MAL-OC2-B' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'MAL-OC2-B' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'MAL-OC2-Y' AS MaHang, 1 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'MAL-OC2-Y' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'MAL-OC2-Y' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'MAL-OC3-W' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'MAL-OC3-W' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'MAL-OC3-W' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'MAL-OC3-Y' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'MAL-OC3-Y' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'MAL-OC3-Y' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'MAL-OCDN-W' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'MAL-OCDN-W' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'MAL-OCDN-W' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'MAL-OCDN-Y' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'MAL-OCDN-Y' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'MAL-OCDN-Y' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'MAL-OCUSB-B' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'MAL-OCUSB-B' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'MAL-OCUSB-B' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'MAL-OCUSB-W' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'MAL-OCUSB-W' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'MAL-OCUSB-W' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'MAL-OCUSB-Y' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'MAL-OCUSB-Y' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'MAL-OCUSB-Y' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'MAL-OD2-W' AS MaHang, 1 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'MAL-OD2-W' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'MAL-OD2-W' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'MAL-OD3-B' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'MAL-OD3-B' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'MAL-OD3-B' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'MAL-OD3-W' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'MAL-OD3-W' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'MAL-OD3-W' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'MAL-OD3-Y' AS MaHang, 1 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'MAL-OD3-Y' AS MaHang, 2 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'MAL-OD3-Y' AS MaHang, 7 AS MaTS, '250' AS GiaTri
 UNION ALL
  SELECT 'ART-CT1-W' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'ART-CT1-W' AS MaHang, 8 AS MaTS, 'Kim loại mạ' AS GiaTri
 UNION ALL
  SELECT 'ART-CT1-Y' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'ART-CT1-Y' AS MaHang, 8 AS MaTS, 'Kim loại mạ' AS GiaTri
 UNION ALL
  SELECT 'ART-CT2C-B' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'ART-CT2C-B' AS MaHang, 8 AS MaTS, 'Kim loại mạ' AS GiaTri
 UNION ALL
  SELECT 'ART-CTB1-B' AS MaHang, 3 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'ART-CTB1-B' AS MaHang, 8 AS MaTS, 'Kim loại mạ' AS GiaTri
 UNION ALL
  SELECT 'ART-CTB1-S' AS MaHang, 3 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'ART-CTB1-S' AS MaHang, 8 AS MaTS, 'Kim loại mạ' AS GiaTri
 UNION ALL
  SELECT 'ART-CTB1-Y' AS MaHang, 3 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'ART-CTB1-Y' AS MaHang, 8 AS MaTS, 'Kim loại mạ' AS GiaTri
 UNION ALL
  SELECT 'ART-CTD1-S' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'ART-CTD1-S' AS MaHang, 8 AS MaTS, 'Kim loại mạ' AS GiaTri
 UNION ALL
  SELECT 'ART-CTD2-S' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'ART-CTD2-S' AS MaHang, 8 AS MaTS, 'Kim loại mạ' AS GiaTri
 UNION ALL
  SELECT 'ART-CTD2-W' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'ART-CTD2-W' AS MaHang, 8 AS MaTS, 'Kim loại mạ' AS GiaTri
 UNION ALL
  SELECT 'ART-CTLED-B' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'ART-CTLED-B' AS MaHang, 8 AS MaTS, 'Kim loại mạ' AS GiaTri
 UNION ALL
  SELECT 'ART-CTLED-W' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'ART-CTLED-W' AS MaHang, 8 AS MaTS, 'Kim loại mạ' AS GiaTri
 UNION ALL
  SELECT 'ART-CTT1-S' AS MaHang, 3 AS MaTS, '4' AS GiaTri
 UNION ALL
  SELECT 'ART-CTT1-S' AS MaHang, 8 AS MaTS, 'Kim loại mạ' AS GiaTri
 UNION ALL
  SELECT 'ART-CTT1-W' AS MaHang, 3 AS MaTS, '4' AS GiaTri
 UNION ALL
  SELECT 'ART-CTT1-W' AS MaHang, 8 AS MaTS, 'Kim loại mạ' AS GiaTri
 UNION ALL
  SELECT 'ART-CTT1-Y' AS MaHang, 3 AS MaTS, '4' AS GiaTri
 UNION ALL
  SELECT 'ART-CTT1-Y' AS MaHang, 8 AS MaTS, 'Kim loại mạ' AS GiaTri
 UNION ALL
  SELECT 'ART-DIM-B' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'ART-DIM-B' AS MaHang, 8 AS MaTS, 'Kim loại mạ' AS GiaTri
 UNION ALL
  SELECT 'ART-DIM-W' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'ART-DIM-W' AS MaHang, 8 AS MaTS, 'Kim loại mạ' AS GiaTri
 UNION ALL
  SELECT 'ART-MCT2-S' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'ART-MCT2-S' AS MaHang, 8 AS MaTS, 'Kim loại mạ' AS GiaTri
 UNION ALL
  SELECT 'ART-MCT2-Y' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'ART-MCT2-Y' AS MaHang, 8 AS MaTS, 'Kim loại mạ' AS GiaTri
 UNION ALL
  SELECT 'ART-MCT3-B' AS MaHang, 3 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'ART-MCT3-B' AS MaHang, 8 AS MaTS, 'Kim loại mạ' AS GiaTri
 UNION ALL
  SELECT 'ART-MCT4-B' AS MaHang, 3 AS MaTS, '4' AS GiaTri
 UNION ALL
  SELECT 'ART-MCT4-B' AS MaHang, 8 AS MaTS, 'Kim loại mạ' AS GiaTri
 UNION ALL
  SELECT 'ART-MCT4-W' AS MaHang, 3 AS MaTS, '4' AS GiaTri
 UNION ALL
  SELECT 'ART-MCT4-W' AS MaHang, 8 AS MaTS, 'Kim loại mạ' AS GiaTri
 UNION ALL
  SELECT 'ART-MCT4-Y' AS MaHang, 3 AS MaTS, '4' AS GiaTri
 UNION ALL
  SELECT 'ART-MCT4-Y' AS MaHang, 8 AS MaTS, 'Kim loại mạ' AS GiaTri
 UNION ALL
  SELECT 'ART-MCT6-B' AS MaHang, 3 AS MaTS, '6' AS GiaTri
 UNION ALL
  SELECT 'ART-MCT6-B' AS MaHang, 8 AS MaTS, 'Kim loại mạ' AS GiaTri
 UNION ALL
  SELECT 'ART-MCT6-W' AS MaHang, 3 AS MaTS, '6' AS GiaTri
 UNION ALL
  SELECT 'ART-MCT6-W' AS MaHang, 8 AS MaTS, 'Kim loại mạ' AS GiaTri
 UNION ALL
  SELECT 'ART-MT1-W' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'ART-MT1-W' AS MaHang, 8 AS MaTS, 'Kim loại mạ' AS GiaTri
 UNION ALL
  SELECT 'ART-MT1-Y' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'ART-MT1-Y' AS MaHang, 8 AS MaTS, 'Kim loại mạ' AS GiaTri
 UNION ALL
  SELECT 'ART-NC-B' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'ART-NC-B' AS MaHang, 8 AS MaTS, 'Kim loại mạ' AS GiaTri
 UNION ALL
  SELECT 'ELO-CT1-W' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'ELO-CT1-W' AS MaHang, 8 AS MaTS, 'Nhựa ABS' AS GiaTri
 UNION ALL
  SELECT 'ELO-CT1-Y' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'ELO-CT1-Y' AS MaHang, 8 AS MaTS, 'Nhựa ABS' AS GiaTri
 UNION ALL
  SELECT 'ELO-CT2C-G' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'ELO-CT2C-G' AS MaHang, 8 AS MaTS, 'Nhựa ABS' AS GiaTri
 UNION ALL
  SELECT 'ELO-CT2C-W' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'ELO-CT2C-W' AS MaHang, 8 AS MaTS, 'Nhựa ABS' AS GiaTri
 UNION ALL
  SELECT 'ELO-CT2C-Y' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'ELO-CT2C-Y' AS MaHang, 8 AS MaTS, 'Nhựa ABS' AS GiaTri
 UNION ALL
  SELECT 'ELO-CTD1-Y' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'ELO-CTD1-Y' AS MaHang, 8 AS MaTS, 'Nhựa ABS' AS GiaTri
 UNION ALL
  SELECT 'ELO-CTD2-Y' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'ELO-CTD2-Y' AS MaHang, 8 AS MaTS, 'Nhựa ABS' AS GiaTri
 UNION ALL
  SELECT 'ELO-CTT1-W' AS MaHang, 3 AS MaTS, '4' AS GiaTri
 UNION ALL
  SELECT 'ELO-CTT1-W' AS MaHang, 8 AS MaTS, 'Nhựa ABS' AS GiaTri
 UNION ALL
  SELECT 'ELO-DIM-G' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'ELO-DIM-G' AS MaHang, 8 AS MaTS, 'Nhựa ABS' AS GiaTri
 UNION ALL
  SELECT 'ELO-DIM-W' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'ELO-DIM-W' AS MaHang, 8 AS MaTS, 'Nhựa ABS' AS GiaTri
 UNION ALL
  SELECT 'ELO-DIM-Y' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'ELO-DIM-Y' AS MaHang, 8 AS MaTS, 'Nhựa ABS' AS GiaTri
 UNION ALL
  SELECT 'ELO-MCT2-G' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'ELO-MCT2-G' AS MaHang, 8 AS MaTS, 'Nhựa ABS' AS GiaTri
 UNION ALL
  SELECT 'ELO-MCT3-G' AS MaHang, 3 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'ELO-MCT3-G' AS MaHang, 8 AS MaTS, 'Nhựa ABS' AS GiaTri
 UNION ALL
  SELECT 'ELO-MCT3-W' AS MaHang, 3 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'ELO-MCT3-W' AS MaHang, 8 AS MaTS, 'Nhựa ABS' AS GiaTri
 UNION ALL
  SELECT 'ELO-MCT4-G' AS MaHang, 3 AS MaTS, '4' AS GiaTri
 UNION ALL
  SELECT 'ELO-MCT4-G' AS MaHang, 8 AS MaTS, 'Nhựa ABS' AS GiaTri
 UNION ALL
  SELECT 'ELO-MCT4-Y' AS MaHang, 3 AS MaTS, '4' AS GiaTri
 UNION ALL
  SELECT 'ELO-MCT4-Y' AS MaHang, 8 AS MaTS, 'Nhựa ABS' AS GiaTri
 UNION ALL
  SELECT 'ELO-MCT6-G' AS MaHang, 3 AS MaTS, '6' AS GiaTri
 UNION ALL
  SELECT 'ELO-MCT6-G' AS MaHang, 8 AS MaTS, 'Nhựa ABS' AS GiaTri
 UNION ALL
  SELECT 'ELO-MT1-G' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'ELO-MT1-G' AS MaHang, 8 AS MaTS, 'Nhựa ABS' AS GiaTri
 UNION ALL
  SELECT 'ELO-MT2-G' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'ELO-MT2-G' AS MaHang, 8 AS MaTS, 'Nhựa ABS' AS GiaTri
 UNION ALL
  SELECT 'ELO-NC-G' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'ELO-NC-G' AS MaHang, 8 AS MaTS, 'Nhựa ABS' AS GiaTri
 UNION ALL
  SELECT 'ELO-NC-W' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'ELO-NC-W' AS MaHang, 8 AS MaTS, 'Nhựa ABS' AS GiaTri
 UNION ALL
  SELECT 'ELO-NC-Y' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'ELO-NC-Y' AS MaHang, 8 AS MaTS, 'Nhựa ABS' AS GiaTri
 UNION ALL
  SELECT 'GAL-CT1-W' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'GAL-CT1-W' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'GAL-CT2C-G' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'GAL-CT2C-G' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'GAL-CT2C-W' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'GAL-CT2C-W' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'GAL-CTB1-W' AS MaHang, 3 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'GAL-CTB1-W' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'GAL-CTD1-G' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'GAL-CTD1-G' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'GAL-CTD1-K' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'GAL-CTD1-K' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'GAL-CTD2-G' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'GAL-CTD2-G' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'GAL-CTLED-K' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'GAL-CTLED-K' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'GAL-CTLED-W' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'GAL-CTLED-W' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'GAL-CTT1-G' AS MaHang, 3 AS MaTS, '4' AS GiaTri
 UNION ALL
  SELECT 'GAL-CTT1-G' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'GAL-DIM-G' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'GAL-DIM-G' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'GAL-DIM-K' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'GAL-DIM-K' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'GAL-DIM-W' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'GAL-DIM-W' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'GAL-MCT2-K' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'GAL-MCT2-K' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'GAL-MCT2-W' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'GAL-MCT2-W' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'GAL-MCT3-G' AS MaHang, 3 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'GAL-MCT3-G' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'GAL-MCT3-K' AS MaHang, 3 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'GAL-MCT3-K' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'GAL-MCT4-G' AS MaHang, 3 AS MaTS, '4' AS GiaTri
 UNION ALL
  SELECT 'GAL-MCT4-G' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'GAL-MCT6-W' AS MaHang, 3 AS MaTS, '6' AS GiaTri
 UNION ALL
  SELECT 'GAL-MCT6-W' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'GAL-MT1-G' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'GAL-MT1-G' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'GAL-MT1-K' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'GAL-MT1-K' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'GAL-MT1-W' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'GAL-MT1-W' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'GAL-MT2-K' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'GAL-MT2-K' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'LIV-CT1-M' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'LIV-CT1-M' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'LIV-CT1-W' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'LIV-CT1-W' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'LIV-CT2C-G' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'LIV-CT2C-G' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'LIV-CT2C-W' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'LIV-CT2C-W' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'LIV-CTB1-M' AS MaHang, 3 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'LIV-CTB1-M' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'LIV-CTD1-G' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'LIV-CTD1-G' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'LIV-CTD1-M' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'LIV-CTD1-M' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'LIV-CTD2-W' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'LIV-CTD2-W' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'LIV-DIM-G' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'LIV-DIM-G' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'LIV-MCT2-M' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'LIV-MCT2-M' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'LIV-MCT2-W' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'LIV-MCT2-W' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'LIV-MCT3-M' AS MaHang, 3 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'LIV-MCT3-M' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'LIV-MCT3-W' AS MaHang, 3 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'LIV-MCT3-W' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'LIV-MCT4-M' AS MaHang, 3 AS MaTS, '4' AS GiaTri
 UNION ALL
  SELECT 'LIV-MCT4-M' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'LIV-MCT4-W' AS MaHang, 3 AS MaTS, '4' AS GiaTri
 UNION ALL
  SELECT 'LIV-MCT4-W' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'LIV-MCT6-W' AS MaHang, 3 AS MaTS, '6' AS GiaTri
 UNION ALL
  SELECT 'LIV-MCT6-W' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'LIV-MT1-G' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'LIV-MT1-G' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'LIV-MT1-M' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'LIV-MT1-M' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'LIV-MT1-W' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'LIV-MT1-W' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'LIV-MT2-G' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'LIV-MT2-G' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'LIV-MT2-M' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'LIV-MT2-M' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'LIV-MT2-W' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'LIV-MT2-W' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'MAL-CT1-W' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'MAL-CT1-W' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'MAL-CT2C-W' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'MAL-CT2C-W' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'MAL-CTB1-B' AS MaHang, 3 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'MAL-CTB1-B' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'MAL-CTD2-B' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'MAL-CTD2-B' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'MAL-CTD2-Y' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'MAL-CTD2-Y' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'MAL-CTT1-W' AS MaHang, 3 AS MaTS, '4' AS GiaTri
 UNION ALL
  SELECT 'MAL-CTT1-W' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'MAL-DIM-B' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'MAL-DIM-B' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'MAL-MCT2-B' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'MAL-MCT2-B' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'MAL-MCT2-W' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'MAL-MCT2-W' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'MAL-MCT2-Y' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'MAL-MCT2-Y' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'MAL-MCT3-B' AS MaHang, 3 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'MAL-MCT3-B' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'MAL-MCT4-Y' AS MaHang, 3 AS MaTS, '4' AS GiaTri
 UNION ALL
  SELECT 'MAL-MCT4-Y' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'MAL-MCT6-W' AS MaHang, 3 AS MaTS, '6' AS GiaTri
 UNION ALL
  SELECT 'MAL-MCT6-W' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'MAL-MCT6-Y' AS MaHang, 3 AS MaTS, '6' AS GiaTri
 UNION ALL
  SELECT 'MAL-MCT6-Y' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'MAL-MT1-W' AS MaHang, 3 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'MAL-MT1-W' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'MAL-MT2-B' AS MaHang, 3 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'MAL-MT2-B' AS MaHang, 8 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'RX3-1P-6A' AS MaHang, 4 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'RX3-1P-6A' AS MaHang, 5 AS MaTS, '6' AS GiaTri
 UNION ALL
  SELECT 'RX3-1P-6A' AS MaHang, 9 AS MaTS, '230' AS GiaTri
 UNION ALL
  SELECT 'DX3-1P-10A' AS MaHang, 4 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'DX3-1P-10A' AS MaHang, 5 AS MaTS, '10' AS GiaTri
 UNION ALL
  SELECT 'DX3-1P-10A' AS MaHang, 9 AS MaTS, '230' AS GiaTri
 UNION ALL
  SELECT 'RX3-1P-10A' AS MaHang, 4 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'RX3-1P-10A' AS MaHang, 5 AS MaTS, '10' AS GiaTri
 UNION ALL
  SELECT 'RX3-1P-10A' AS MaHang, 9 AS MaTS, '230' AS GiaTri
 UNION ALL
  SELECT 'DX3-1P-20A' AS MaHang, 4 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'DX3-1P-20A' AS MaHang, 5 AS MaTS, '20' AS GiaTri
 UNION ALL
  SELECT 'DX3-1P-20A' AS MaHang, 9 AS MaTS, '230' AS GiaTri
 UNION ALL
  SELECT 'DX3-1P-32A' AS MaHang, 4 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'DX3-1P-32A' AS MaHang, 5 AS MaTS, '32' AS GiaTri
 UNION ALL
  SELECT 'DX3-1P-32A' AS MaHang, 9 AS MaTS, '230' AS GiaTri
 UNION ALL
  SELECT 'DX3-1P-40A' AS MaHang, 4 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'DX3-1P-40A' AS MaHang, 5 AS MaTS, '40' AS GiaTri
 UNION ALL
  SELECT 'DX3-1P-40A' AS MaHang, 9 AS MaTS, '230' AS GiaTri
 UNION ALL
  SELECT 'DX3-1P-50A' AS MaHang, 4 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'DX3-1P-50A' AS MaHang, 5 AS MaTS, '50' AS GiaTri
 UNION ALL
  SELECT 'DX3-1P-50A' AS MaHang, 9 AS MaTS, '230' AS GiaTri
 UNION ALL
  SELECT 'RX3-1P-50A' AS MaHang, 4 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'RX3-1P-50A' AS MaHang, 5 AS MaTS, '50' AS GiaTri
 UNION ALL
  SELECT 'RX3-1P-50A' AS MaHang, 9 AS MaTS, '230' AS GiaTri
 UNION ALL
  SELECT 'DX3-1P-63A' AS MaHang, 4 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'DX3-1P-63A' AS MaHang, 5 AS MaTS, '63' AS GiaTri
 UNION ALL
  SELECT 'DX3-1P-63A' AS MaHang, 9 AS MaTS, '230' AS GiaTri
 UNION ALL
  SELECT 'RX3-1P-63A' AS MaHang, 4 AS MaTS, '1' AS GiaTri
 UNION ALL
  SELECT 'RX3-1P-63A' AS MaHang, 5 AS MaTS, '63' AS GiaTri
 UNION ALL
  SELECT 'RX3-1P-63A' AS MaHang, 9 AS MaTS, '230' AS GiaTri
 UNION ALL
  SELECT 'DX3-2P-6A' AS MaHang, 4 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'DX3-2P-6A' AS MaHang, 5 AS MaTS, '6' AS GiaTri
 UNION ALL
  SELECT 'DX3-2P-6A' AS MaHang, 9 AS MaTS, '230' AS GiaTri
 UNION ALL
  SELECT 'RX3-2P-6A' AS MaHang, 4 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'RX3-2P-6A' AS MaHang, 5 AS MaTS, '6' AS GiaTri
 UNION ALL
  SELECT 'RX3-2P-6A' AS MaHang, 9 AS MaTS, '230' AS GiaTri
 UNION ALL
  SELECT 'DX3-2P-10A' AS MaHang, 4 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'DX3-2P-10A' AS MaHang, 5 AS MaTS, '10' AS GiaTri
 UNION ALL
  SELECT 'DX3-2P-10A' AS MaHang, 9 AS MaTS, '230' AS GiaTri
 UNION ALL
  SELECT 'RX3-2P-10A' AS MaHang, 4 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'RX3-2P-10A' AS MaHang, 5 AS MaTS, '10' AS GiaTri
 UNION ALL
  SELECT 'RX3-2P-10A' AS MaHang, 9 AS MaTS, '230' AS GiaTri
 UNION ALL
  SELECT 'DX3-2P-16A' AS MaHang, 4 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'DX3-2P-16A' AS MaHang, 5 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'DX3-2P-16A' AS MaHang, 9 AS MaTS, '230' AS GiaTri
 UNION ALL
  SELECT 'RX3-2P-16A' AS MaHang, 4 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'RX3-2P-16A' AS MaHang, 5 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'RX3-2P-16A' AS MaHang, 9 AS MaTS, '230' AS GiaTri
 UNION ALL
  SELECT 'DX3-2P-20A' AS MaHang, 4 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'DX3-2P-20A' AS MaHang, 5 AS MaTS, '20' AS GiaTri
 UNION ALL
  SELECT 'DX3-2P-20A' AS MaHang, 9 AS MaTS, '230' AS GiaTri
 UNION ALL
  SELECT 'DX3-2P-25A' AS MaHang, 4 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'DX3-2P-25A' AS MaHang, 5 AS MaTS, '25' AS GiaTri
 UNION ALL
  SELECT 'DX3-2P-25A' AS MaHang, 9 AS MaTS, '230' AS GiaTri
 UNION ALL
  SELECT 'RX3-2P-25A' AS MaHang, 4 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'RX3-2P-25A' AS MaHang, 5 AS MaTS, '25' AS GiaTri
 UNION ALL
  SELECT 'RX3-2P-25A' AS MaHang, 9 AS MaTS, '230' AS GiaTri
 UNION ALL
  SELECT 'RX3-2P-32A' AS MaHang, 4 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'RX3-2P-32A' AS MaHang, 5 AS MaTS, '32' AS GiaTri
 UNION ALL
  SELECT 'RX3-2P-32A' AS MaHang, 9 AS MaTS, '230' AS GiaTri
 UNION ALL
  SELECT 'DX3-2P-40A' AS MaHang, 4 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'DX3-2P-40A' AS MaHang, 5 AS MaTS, '40' AS GiaTri
 UNION ALL
  SELECT 'DX3-2P-40A' AS MaHang, 9 AS MaTS, '230' AS GiaTri
 UNION ALL
  SELECT 'DX3-2P-50A' AS MaHang, 4 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'DX3-2P-50A' AS MaHang, 5 AS MaTS, '50' AS GiaTri
 UNION ALL
  SELECT 'DX3-2P-50A' AS MaHang, 9 AS MaTS, '230' AS GiaTri
 UNION ALL
  SELECT 'RX3-2P-50A' AS MaHang, 4 AS MaTS, '2' AS GiaTri
 UNION ALL
  SELECT 'RX3-2P-50A' AS MaHang, 5 AS MaTS, '50' AS GiaTri
 UNION ALL
  SELECT 'RX3-2P-50A' AS MaHang, 9 AS MaTS, '230' AS GiaTri
 UNION ALL
  SELECT 'RX3-3P-10A' AS MaHang, 4 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'RX3-3P-10A' AS MaHang, 5 AS MaTS, '10' AS GiaTri
 UNION ALL
  SELECT 'RX3-3P-10A' AS MaHang, 9 AS MaTS, '400' AS GiaTri
 UNION ALL
  SELECT 'RX3-3P-16A' AS MaHang, 4 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'RX3-3P-16A' AS MaHang, 5 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'RX3-3P-16A' AS MaHang, 9 AS MaTS, '400' AS GiaTri
 UNION ALL
  SELECT 'DX3-3P-20A' AS MaHang, 4 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'DX3-3P-20A' AS MaHang, 5 AS MaTS, '20' AS GiaTri
 UNION ALL
  SELECT 'DX3-3P-20A' AS MaHang, 9 AS MaTS, '400' AS GiaTri
 UNION ALL
  SELECT 'RX3-3P-20A' AS MaHang, 4 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'RX3-3P-20A' AS MaHang, 5 AS MaTS, '20' AS GiaTri
 UNION ALL
  SELECT 'RX3-3P-20A' AS MaHang, 9 AS MaTS, '400' AS GiaTri
 UNION ALL
  SELECT 'DX3-3P-25A' AS MaHang, 4 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'DX3-3P-25A' AS MaHang, 5 AS MaTS, '25' AS GiaTri
 UNION ALL
  SELECT 'DX3-3P-25A' AS MaHang, 9 AS MaTS, '400' AS GiaTri
 UNION ALL
  SELECT 'RX3-3P-25A' AS MaHang, 4 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'RX3-3P-25A' AS MaHang, 5 AS MaTS, '25' AS GiaTri
 UNION ALL
  SELECT 'RX3-3P-25A' AS MaHang, 9 AS MaTS, '400' AS GiaTri
 UNION ALL
  SELECT 'DX3-3P-32A' AS MaHang, 4 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'DX3-3P-32A' AS MaHang, 5 AS MaTS, '32' AS GiaTri
 UNION ALL
  SELECT 'DX3-3P-32A' AS MaHang, 9 AS MaTS, '400' AS GiaTri
 UNION ALL
  SELECT 'RX3-3P-32A' AS MaHang, 4 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'RX3-3P-32A' AS MaHang, 5 AS MaTS, '32' AS GiaTri
 UNION ALL
  SELECT 'RX3-3P-32A' AS MaHang, 9 AS MaTS, '400' AS GiaTri
 UNION ALL
  SELECT 'DX3-3P-40A' AS MaHang, 4 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'DX3-3P-40A' AS MaHang, 5 AS MaTS, '40' AS GiaTri
 UNION ALL
  SELECT 'DX3-3P-40A' AS MaHang, 9 AS MaTS, '400' AS GiaTri
 UNION ALL
  SELECT 'RX3-3P-40A' AS MaHang, 4 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'RX3-3P-40A' AS MaHang, 5 AS MaTS, '40' AS GiaTri
 UNION ALL
  SELECT 'RX3-3P-40A' AS MaHang, 9 AS MaTS, '400' AS GiaTri
 UNION ALL
  SELECT 'RX3-3P-50A' AS MaHang, 4 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'RX3-3P-50A' AS MaHang, 5 AS MaTS, '50' AS GiaTri
 UNION ALL
  SELECT 'RX3-3P-50A' AS MaHang, 9 AS MaTS, '400' AS GiaTri
 UNION ALL
  SELECT 'DX3-3P-63A' AS MaHang, 4 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'DX3-3P-63A' AS MaHang, 5 AS MaTS, '63' AS GiaTri
 UNION ALL
  SELECT 'DX3-3P-63A' AS MaHang, 9 AS MaTS, '400' AS GiaTri
 UNION ALL
  SELECT 'RX3-3P-63A' AS MaHang, 4 AS MaTS, '3' AS GiaTri
 UNION ALL
  SELECT 'RX3-3P-63A' AS MaHang, 5 AS MaTS, '63' AS GiaTri
 UNION ALL
  SELECT 'RX3-3P-63A' AS MaHang, 9 AS MaTS, '400' AS GiaTri
 UNION ALL
  SELECT 'DX3-4P-6A' AS MaHang, 4 AS MaTS, '4' AS GiaTri
 UNION ALL
  SELECT 'DX3-4P-6A' AS MaHang, 5 AS MaTS, '6' AS GiaTri
 UNION ALL
  SELECT 'DX3-4P-6A' AS MaHang, 9 AS MaTS, '400' AS GiaTri
 UNION ALL
  SELECT 'RX3-4P-6A' AS MaHang, 4 AS MaTS, '4' AS GiaTri
 UNION ALL
  SELECT 'RX3-4P-6A' AS MaHang, 5 AS MaTS, '6' AS GiaTri
 UNION ALL
  SELECT 'RX3-4P-6A' AS MaHang, 9 AS MaTS, '400' AS GiaTri
 UNION ALL
  SELECT 'RX3-4P-10A' AS MaHang, 4 AS MaTS, '4' AS GiaTri
 UNION ALL
  SELECT 'RX3-4P-10A' AS MaHang, 5 AS MaTS, '10' AS GiaTri
 UNION ALL
  SELECT 'RX3-4P-10A' AS MaHang, 9 AS MaTS, '400' AS GiaTri
 UNION ALL
  SELECT 'RX3-4P-16A' AS MaHang, 4 AS MaTS, '4' AS GiaTri
 UNION ALL
  SELECT 'RX3-4P-16A' AS MaHang, 5 AS MaTS, '16' AS GiaTri
 UNION ALL
  SELECT 'RX3-4P-16A' AS MaHang, 9 AS MaTS, '400' AS GiaTri
 UNION ALL
  SELECT 'DX3-4P-20A' AS MaHang, 4 AS MaTS, '4' AS GiaTri
 UNION ALL
  SELECT 'DX3-4P-20A' AS MaHang, 5 AS MaTS, '20' AS GiaTri
 UNION ALL
  SELECT 'DX3-4P-20A' AS MaHang, 9 AS MaTS, '400' AS GiaTri
 UNION ALL
  SELECT 'RX3-4P-20A' AS MaHang, 4 AS MaTS, '4' AS GiaTri
 UNION ALL
  SELECT 'RX3-4P-20A' AS MaHang, 5 AS MaTS, '20' AS GiaTri
 UNION ALL
  SELECT 'RX3-4P-20A' AS MaHang, 9 AS MaTS, '400' AS GiaTri
 UNION ALL
  SELECT 'DX3-4P-25A' AS MaHang, 4 AS MaTS, '4' AS GiaTri
 UNION ALL
  SELECT 'DX3-4P-25A' AS MaHang, 5 AS MaTS, '25' AS GiaTri
 UNION ALL
  SELECT 'DX3-4P-25A' AS MaHang, 9 AS MaTS, '400' AS GiaTri
 UNION ALL
  SELECT 'DX3-4P-32A' AS MaHang, 4 AS MaTS, '4' AS GiaTri
 UNION ALL
  SELECT 'DX3-4P-32A' AS MaHang, 5 AS MaTS, '32' AS GiaTri
 UNION ALL
  SELECT 'DX3-4P-32A' AS MaHang, 9 AS MaTS, '400' AS GiaTri
 UNION ALL
  SELECT 'RX3-4P-32A' AS MaHang, 4 AS MaTS, '4' AS GiaTri
 UNION ALL
  SELECT 'RX3-4P-32A' AS MaHang, 5 AS MaTS, '32' AS GiaTri
 UNION ALL
  SELECT 'RX3-4P-32A' AS MaHang, 9 AS MaTS, '400' AS GiaTri
 UNION ALL
  SELECT 'RX3-4P-40A' AS MaHang, 4 AS MaTS, '4' AS GiaTri
 UNION ALL
  SELECT 'RX3-4P-40A' AS MaHang, 5 AS MaTS, '40' AS GiaTri
 UNION ALL
  SELECT 'RX3-4P-40A' AS MaHang, 9 AS MaTS, '400' AS GiaTri
 UNION ALL
  SELECT 'DX3-4P-50A' AS MaHang, 4 AS MaTS, '4' AS GiaTri
 UNION ALL
  SELECT 'DX3-4P-50A' AS MaHang, 5 AS MaTS, '50' AS GiaTri
 UNION ALL
  SELECT 'DX3-4P-50A' AS MaHang, 9 AS MaTS, '400' AS GiaTri
 UNION ALL
  SELECT 'RX3-4P-50A' AS MaHang, 4 AS MaTS, '4' AS GiaTri
 UNION ALL
  SELECT 'RX3-4P-50A' AS MaHang, 5 AS MaTS, '50' AS GiaTri
 UNION ALL
  SELECT 'RX3-4P-50A' AS MaHang, 9 AS MaTS, '400' AS GiaTri
 UNION ALL
  SELECT 'DX3-4P-63A' AS MaHang, 4 AS MaTS, '4' AS GiaTri
 UNION ALL
  SELECT 'DX3-4P-63A' AS MaHang, 5 AS MaTS, '63' AS GiaTri
 UNION ALL
  SELECT 'DX3-4P-63A' AS MaHang, 9 AS MaTS, '400' AS GiaTri
 UNION ALL
  SELECT 'RX3-4P-63A' AS MaHang, 4 AS MaTS, '4' AS GiaTri
 UNION ALL
  SELECT 'RX3-4P-63A' AS MaHang, 5 AS MaTS, '63' AS GiaTri
 UNION ALL
  SELECT 'RX3-4P-63A' AS MaHang, 9 AS MaTS, '400' AS GiaTri
 UNION ALL
  SELECT 'TD-4M-N-M' AS MaHang, 6 AS MaTS, '4' AS GiaTri
 UNION ALL
  SELECT 'TD-4M-N-P' AS MaHang, 6 AS MaTS, '4' AS GiaTri
 UNION ALL
  SELECT 'TD-4M-AT-M' AS MaHang, 6 AS MaTS, '4' AS GiaTri
 UNION ALL
  SELECT 'TD-4M-AT-P' AS MaHang, 6 AS MaTS, '4' AS GiaTri
 UNION ALL
  SELECT 'TD-6M-N-M' AS MaHang, 6 AS MaTS, '6' AS GiaTri
 UNION ALL
  SELECT 'TD-6M-N-P' AS MaHang, 6 AS MaTS, '6' AS GiaTri
 UNION ALL
  SELECT 'TD-6M-AT-M' AS MaHang, 6 AS MaTS, '6' AS GiaTri
 UNION ALL
  SELECT 'TD-6M-AT-P' AS MaHang, 6 AS MaTS, '6' AS GiaTri
 UNION ALL
  SELECT 'TD-8M-N-P' AS MaHang, 6 AS MaTS, '8' AS GiaTri
 UNION ALL
  SELECT 'TD-8M-AT-P' AS MaHang, 6 AS MaTS, '8' AS GiaTri
 UNION ALL
  SELECT 'TD-12M-N-M' AS MaHang, 6 AS MaTS, '12' AS GiaTri
 UNION ALL
  SELECT 'TD-12M-N-P' AS MaHang, 6 AS MaTS, '12' AS GiaTri
 UNION ALL
  SELECT 'TD-12M-AT-M' AS MaHang, 6 AS MaTS, '12' AS GiaTri
 UNION ALL
  SELECT 'TD-12M-AT-P' AS MaHang, 6 AS MaTS, '12' AS GiaTri
 UNION ALL
  SELECT 'TD-18M-N-M' AS MaHang, 6 AS MaTS, '18' AS GiaTri
 UNION ALL
  SELECT 'TD-18M-N-P' AS MaHang, 6 AS MaTS, '18' AS GiaTri
 UNION ALL
  SELECT 'TD-18M-AT-M' AS MaHang, 6 AS MaTS, '18' AS GiaTri
 UNION ALL
  SELECT 'TD-18M-AT-P' AS MaHang, 6 AS MaTS, '18' AS GiaTri
 UNION ALL
  SELECT 'TD-24M-N-M' AS MaHang, 6 AS MaTS, '24' AS GiaTri
 UNION ALL
  SELECT 'TD-24M-N-P' AS MaHang, 6 AS MaTS, '24' AS GiaTri
 UNION ALL
  SELECT 'TD-24M-AT-M' AS MaHang, 6 AS MaTS, '24' AS GiaTri
 UNION ALL
  SELECT 'TD-24M-AT-P' AS MaHang, 6 AS MaTS, '24' AS GiaTri
 UNION ALL
  SELECT 'TD-36M-N-M' AS MaHang, 6 AS MaTS, '36' AS GiaTri
 UNION ALL
  SELECT 'TD-36M-N-P' AS MaHang, 6 AS MaTS, '36' AS GiaTri
 UNION ALL
  SELECT 'TD-36M-AT-M' AS MaHang, 6 AS MaTS, '36' AS GiaTri
 UNION ALL
  SELECT 'TD-36M-AT-P' AS MaHang, 6 AS MaTS, '36' AS GiaTri
 UNION ALL
  SELECT 'TD-48M-N-M' AS MaHang, 6 AS MaTS, '48' AS GiaTri
 UNION ALL
  SELECT 'TD-48M-N-P' AS MaHang, 6 AS MaTS, '48' AS GiaTri
 UNION ALL
  SELECT 'TD-48M-AT-M' AS MaHang, 6 AS MaTS, '48' AS GiaTri
 UNION ALL
  SELECT 'TD-48M-AT-P' AS MaHang, 6 AS MaTS, '48' AS GiaTri
 UNION ALL
  SELECT 'AS-2M-T-NHUA' AS MaHang, 10 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'AS-2M-T-INOX' AS MaHang, 10 AS MaTS, 'Thép không gỉ' AS GiaTri
 UNION ALL
  SELECT 'AS-2M-T-DONG' AS MaHang, 10 AS MaTS, 'Đồng' AS GiaTri
 UNION ALL
  SELECT 'AS-2M-V-NHUA' AS MaHang, 10 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'AS-2M-V-INOX' AS MaHang, 10 AS MaTS, 'Thép không gỉ' AS GiaTri
 UNION ALL
  SELECT 'AS-2M-V-DONG' AS MaHang, 10 AS MaTS, 'Đồng' AS GiaTri
 UNION ALL
  SELECT 'AS-3M-T-NHUA' AS MaHang, 10 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'AS-3M-T-DONG' AS MaHang, 10 AS MaTS, 'Đồng' AS GiaTri
 UNION ALL
  SELECT 'AS-3M-V-NHUA' AS MaHang, 10 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'AS-3M-V-INOX' AS MaHang, 10 AS MaTS, 'Thép không gỉ' AS GiaTri
 UNION ALL
  SELECT 'AS-3M-V-DONG' AS MaHang, 10 AS MaTS, 'Đồng' AS GiaTri
 UNION ALL
  SELECT 'AS-4M-T-NHUA' AS MaHang, 10 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'AS-4M-T-INOX' AS MaHang, 10 AS MaTS, 'Thép không gỉ' AS GiaTri
 UNION ALL
  SELECT 'AS-4M-V-NHUA' AS MaHang, 10 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'AS-4M-V-INOX' AS MaHang, 10 AS MaTS, 'Thép không gỉ' AS GiaTri
 UNION ALL
  SELECT 'AS-4M-V-DONG' AS MaHang, 10 AS MaTS, 'Đồng' AS GiaTri
 UNION ALL
  SELECT 'AS-6M-T-NHUA' AS MaHang, 10 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'AS-6M-T-DONG' AS MaHang, 10 AS MaTS, 'Đồng' AS GiaTri
 UNION ALL
  SELECT 'AS-6M-V-NHUA' AS MaHang, 10 AS MaTS, 'Nhựa PC' AS GiaTri
 UNION ALL
  SELECT 'AS-6M-V-INOX' AS MaHang, 10 AS MaTS, 'Thép không gỉ' AS GiaTri
) v ON v.MaHang = s.MaHang;

INSERT INTO HINHANH (MaSP, DuongDan, LaAnhChinh)
SELECT MaSP, CONCAT('uploads/products/', MaHang, '.jpg'), 1 FROM SANPHAM
 WHERE MaHang IN (
'ART-OC2-B','ART-OC2-W','ART-OC2-Y','ART-OC3-B','ART-OC3-W','ART-OC3-Y','ART-OCDN-W','ART-OCDN-Y','ART-OCUSB-S','ART-OCUSB-Y','ART-OD2-S','ART-OD2-W','ART-OD3-B','ART-OD3-Y','ART-ORJ11-B','ART-ORJ11-S','ART-ORJ11-W','ART-ORJ11-Y','ART-ORJ45-B','ART-ORJ45-S','ART-ORJ45-W','ART-ORJ45-Y','ART-OTV-S','ART-OTV-W','ELO-OC2-G','ELO-OC2-W','ELO-OC2-Y','ELO-OC3-W','ELO-OC3-Y','ELO-OCDN-G','ELO-OCDN-W','ELO-OCDN-Y','ELO-OCUSB-G','ELO-OCUSB-W','ELO-OD3-Y','ELO-ORJ11-W','ELO-ORJ11-Y','ELO-ORJ45-G','ELO-ORJ45-Y','ELO-OTV-G','ELO-OTV-W','ELO-OTV-Y','GAL-OC2-K','GAL-OC3-K','GAL-OC3-W','GAL-OCDN-G','GAL-OCDN-W','GAL-OCUSB-W','GAL-OD2-G','GAL-OD2-K','GAL-OD3-K','GAL-ORJ11-K','GAL-ORJ45-K','GAL-OTV-G','GAL-OTV-K','GAL-OTV-W','LIV-OC2-M','LIV-OC2-W','LIV-OC3-G','LIV-OCDN-G','LIV-OCDN-M','LIV-OCDN-W','LIV-OD2-M','LIV-OD3-W','LIV-ORJ11-M','LIV-ORJ11-W','LIV-ORJ45-G','LIV-ORJ45-M','LIV-ORJ45-W','LIV-OTV-M','LIV-OTV-W','MAL-OC2-B','MAL-OC2-Y','MAL-OC3-W','MAL-OC3-Y','MAL-OCDN-W','MAL-OCDN-Y','MAL-OCUSB-B','MAL-OCUSB-W','MAL-OCUSB-Y','MAL-OD2-W','MAL-OD3-B','MAL-OD3-W','MAL-OD3-Y','MAL-ORJ11-B','MAL-ORJ11-Y','MAL-ORJ45-B','MAL-ORJ45-Y','MAL-OTV-B','MAL-OTV-Y','ART-CT1-W','ART-CT1-Y','ART-CT2C-B','ART-CTB1-B','ART-CTB1-S','ART-CTB1-Y','ART-CTD1-S','ART-CTD2-S','ART-CTD2-W','ART-CTLED-B','ART-CTLED-W','ART-CTT1-S','ART-CTT1-W','ART-CTT1-Y','ART-DIM-B','ART-DIM-W','ART-MCT2-S','ART-MCT2-Y','ART-MCT3-B','ART-MCT4-B','ART-MCT4-W','ART-MCT4-Y','ART-MCT6-B','ART-MCT6-W','ART-MT1-W','ART-MT1-Y','ART-NC-B','ELO-CT1-W','ELO-CT1-Y','ELO-CT2C-G','ELO-CT2C-W','ELO-CT2C-Y','ELO-CTD1-Y','ELO-CTD2-Y','ELO-CTT1-W','ELO-DIM-G','ELO-DIM-W','ELO-DIM-Y','ELO-MCT2-G','ELO-MCT3-G','ELO-MCT3-W','ELO-MCT4-G','ELO-MCT4-Y','ELO-MCT6-G','ELO-MT1-G','ELO-MT2-G','ELO-NC-G','ELO-NC-W','ELO-NC-Y','GAL-CT1-W','GAL-CT2C-G','GAL-CT2C-W','GAL-CTB1-W','GAL-CTD1-G','GAL-CTD1-K','GAL-CTD2-G','GAL-CTLED-K','GAL-CTLED-W','GAL-CTT1-G','GAL-DIM-G','GAL-DIM-K','GAL-DIM-W','GAL-MCT2-K','GAL-MCT2-W','GAL-MCT3-G','GAL-MCT3-K','GAL-MCT4-G','GAL-MCT6-W','GAL-MT1-G','GAL-MT1-K','GAL-MT1-W','GAL-MT2-K','LIV-CT1-M','LIV-CT1-W','LIV-CT2C-G','LIV-CT2C-W','LIV-CTB1-M','LIV-CTD1-G','LIV-CTD1-M','LIV-CTD2-W','LIV-DIM-G','LIV-MCT2-M','LIV-MCT2-W','LIV-MCT3-M','LIV-MCT3-W','LIV-MCT4-M','LIV-MCT4-W','LIV-MCT6-W','LIV-MT1-G','LIV-MT1-M','LIV-MT1-W','LIV-MT2-G','LIV-MT2-M','LIV-MT2-W','MAL-CT1-W','MAL-CT2C-W','MAL-CTB1-B','MAL-CTD2-B','MAL-CTD2-Y','MAL-CTT1-W','MAL-DIM-B','MAL-MCT2-B','MAL-MCT2-W','MAL-MCT2-Y','MAL-MCT3-B','MAL-MCT4-Y','MAL-MCT6-W','MAL-MCT6-Y','MAL-MT1-W','MAL-MT2-B','RX3-1P-6A','DX3-1P-10A','RX3-1P-10A','DX3-1P-20A','DX3-1P-32A','DX3-1P-40A','DX3-1P-50A','RX3-1P-50A','DX3-1P-63A','RX3-1P-63A','DX3-2P-6A','RX3-2P-6A','DX3-2P-10A','RX3-2P-10A','DX3-2P-16A','RX3-2P-16A','DX3-2P-20A','DX3-2P-25A','RX3-2P-25A','RX3-2P-32A','DX3-2P-40A','DX3-2P-50A','RX3-2P-50A','RX3-3P-10A','RX3-3P-16A','DX3-3P-20A','RX3-3P-20A','DX3-3P-25A','RX3-3P-25A','DX3-3P-32A','RX3-3P-32A','DX3-3P-40A','RX3-3P-40A','RX3-3P-50A','DX3-3P-63A','RX3-3P-63A','DX3-4P-6A','RX3-4P-6A','RX3-4P-10A','RX3-4P-16A','DX3-4P-20A','RX3-4P-20A','DX3-4P-25A','DX3-4P-32A','RX3-4P-32A','RX3-4P-40A','DX3-4P-50A','RX3-4P-50A','DX3-4P-63A','RX3-4P-63A','TD-4M-N-M','TD-4M-N-P','TD-4M-AT-M','TD-4M-AT-P','TD-6M-N-M','TD-6M-N-P','TD-6M-AT-M','TD-6M-AT-P','TD-8M-N-P','TD-8M-AT-P','TD-12M-N-M','TD-12M-N-P','TD-12M-AT-M','TD-12M-AT-P','TD-18M-N-M','TD-18M-N-P','TD-18M-AT-M','TD-18M-AT-P','TD-24M-N-M','TD-24M-N-P','TD-24M-AT-M','TD-24M-AT-P','TD-36M-N-M','TD-36M-N-P','TD-36M-AT-M','TD-36M-AT-P','TD-48M-N-M','TD-48M-N-P','TD-48M-AT-M','TD-48M-AT-P','AS-2M-T-NHUA','AS-2M-T-INOX','AS-2M-T-DONG','AS-2M-V-NHUA','AS-2M-V-INOX','AS-2M-V-DONG','AS-3M-T-NHUA','AS-3M-T-DONG','AS-3M-V-NHUA','AS-3M-V-INOX','AS-3M-V-DONG','AS-4M-T-NHUA','AS-4M-T-INOX','AS-4M-V-NHUA','AS-4M-V-INOX','AS-4M-V-DONG','AS-6M-T-NHUA','AS-6M-T-DONG','AS-6M-V-NHUA','AS-6M-V-INOX');

INSERT INTO TONKHO (MaSP, SoLuongTon, NguongCanhBao) VALUES
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-OC2-B'),24,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-OC2-W'),150,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-OC2-Y'),136,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-OC3-B'),104,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-OC3-W'),59,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-OC3-Y'),115,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-OCDN-W'),48,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-OCDN-Y'),65,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-OCUSB-S'),92,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-OCUSB-Y'),60,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-OD2-S'),93,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-OD2-W'),125,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-OD3-B'),88,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-OD3-Y'),123,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-ORJ11-B'),126,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-ORJ11-S'),125,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-ORJ11-W'),66,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-ORJ11-Y'),37,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-ORJ45-B'),116,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-ORJ45-S'),111,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-ORJ45-W'),109,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-ORJ45-Y'),70,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-OTV-S'),140,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-OTV-W'),82,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-OC2-G'),96,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-OC2-W'),76,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-OC2-Y'),99,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-OC3-W'),37,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-OC3-Y'),64,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-OCDN-G'),83,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-OCDN-W'),62,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-OCDN-Y'),35,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-OCUSB-G'),132,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-OCUSB-W'),60,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-OD3-Y'),71,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-ORJ11-W'),72,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-ORJ11-Y'),94,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-ORJ45-G'),119,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-ORJ45-Y'),134,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-OTV-G'),131,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-OTV-W'),25,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-OTV-Y'),85,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-OC2-K'),89,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-OC3-K'),38,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-OC3-W'),26,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-OCDN-G'),85,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-OCDN-W'),133,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-OCUSB-W'),101,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-OD2-G'),32,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-OD2-K'),114,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-OD3-K'),149,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-ORJ11-K'),145,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-ORJ45-K'),125,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-OTV-G'),95,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-OTV-K'),122,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-OTV-W'),38,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-OC2-M'),45,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-OC2-W'),86,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-OC3-G'),45,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-OCDN-G'),29,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-OCDN-M'),148,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-OCDN-W'),48,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-OD2-M'),78,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-OD3-W'),98,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-ORJ11-M'),96,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-ORJ11-W'),72,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-ORJ45-G'),82,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-ORJ45-M'),84,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-ORJ45-W'),18,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-OTV-M'),87,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-OTV-W'),58,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-OC2-B'),85,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-OC2-Y'),138,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-OC3-W'),86,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-OC3-Y'),132,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-OCDN-W'),147,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-OCDN-Y'),34,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-OCUSB-B'),47,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-OCUSB-W'),83,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-OCUSB-Y'),83,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-OD2-W'),116,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-OD3-B'),17,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-OD3-W'),60,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-OD3-Y'),115,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-ORJ11-B'),38,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-ORJ11-Y'),109,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-ORJ45-B'),118,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-ORJ45-Y'),16,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-OTV-B'),15,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-OTV-Y'),32,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-CT1-W'),29,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-CT1-Y'),19,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-CT2C-B'),25,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-CTB1-B'),95,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-CTB1-S'),48,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-CTB1-Y'),19,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-CTD1-S'),20,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-CTD2-S'),140,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-CTD2-W'),28,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-CTLED-B'),19,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-CTLED-W'),42,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-CTT1-S'),128,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-CTT1-W'),28,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-CTT1-Y'),65,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-DIM-B'),54,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-DIM-W'),141,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-MCT2-S'),66,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-MCT2-Y'),71,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-MCT3-B'),24,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-MCT4-B'),110,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-MCT4-W'),130,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-MCT4-Y'),23,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-MCT6-B'),66,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-MCT6-W'),24,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-MT1-W'),94,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-MT1-Y'),149,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ART-NC-B'),143,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-CT1-W'),137,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-CT1-Y'),129,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-CT2C-G'),150,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-CT2C-W'),39,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-CT2C-Y'),122,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-CTD1-Y'),117,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-CTD2-Y'),34,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-CTT1-W'),41,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-DIM-G'),93,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-DIM-W'),117,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-DIM-Y'),76,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-MCT2-G'),106,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-MCT3-G'),36,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-MCT3-W'),35,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-MCT4-G'),16,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-MCT4-Y'),62,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-MCT6-G'),22,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-MT1-G'),77,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-MT2-G'),145,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-NC-G'),76,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-NC-W'),24,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'ELO-NC-Y'),27,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-CT1-W'),93,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-CT2C-G'),16,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-CT2C-W'),67,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-CTB1-W'),15,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-CTD1-G'),16,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-CTD1-K'),94,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-CTD2-G'),57,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-CTLED-K'),114,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-CTLED-W'),65,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-CTT1-G'),128,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-DIM-G'),37,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-DIM-K'),125,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-DIM-W'),141,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-MCT2-K'),40,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-MCT2-W'),101,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-MCT3-G'),104,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-MCT3-K'),60,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-MCT4-G'),77,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-MCT6-W'),26,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-MT1-G'),35,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-MT1-K'),50,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-MT1-W'),122,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'GAL-MT2-K'),127,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-CT1-M'),25,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-CT1-W'),145,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-CT2C-G'),38,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-CT2C-W'),53,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-CTB1-M'),130,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-CTD1-G'),136,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-CTD1-M'),20,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-CTD2-W'),101,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-DIM-G'),142,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-MCT2-M'),59,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-MCT2-W'),58,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-MCT3-M'),67,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-MCT3-W'),145,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-MCT4-M'),32,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-MCT4-W'),63,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-MCT6-W'),65,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-MT1-G'),140,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-MT1-M'),30,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-MT1-W'),47,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-MT2-G'),139,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-MT2-M'),40,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'LIV-MT2-W'),146,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-CT1-W'),122,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-CT2C-W'),46,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-CTB1-B'),109,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-CTD2-B'),45,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-CTD2-Y'),49,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-CTT1-W'),42,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-DIM-B'),89,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-MCT2-B'),140,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-MCT2-W'),20,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-MCT2-Y'),118,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-MCT3-B'),135,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-MCT4-Y'),102,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-MCT6-W'),95,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-MCT6-Y'),81,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-MT1-W'),95,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'MAL-MT2-B'),29,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'RX3-1P-6A'),123,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'DX3-1P-10A'),116,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'RX3-1P-10A'),73,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'DX3-1P-20A'),99,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'DX3-1P-32A'),39,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'DX3-1P-40A'),116,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'DX3-1P-50A'),142,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'RX3-1P-50A'),121,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'DX3-1P-63A'),147,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'RX3-1P-63A'),52,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'DX3-2P-6A'),96,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'RX3-2P-6A'),133,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'DX3-2P-10A'),65,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'RX3-2P-10A'),80,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'DX3-2P-16A'),38,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'RX3-2P-16A'),50,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'DX3-2P-20A'),83,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'DX3-2P-25A'),45,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'RX3-2P-25A'),131,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'RX3-2P-32A'),56,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'DX3-2P-40A'),111,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'DX3-2P-50A'),82,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'RX3-2P-50A'),72,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'RX3-3P-10A'),119,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'RX3-3P-16A'),116,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'DX3-3P-20A'),53,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'RX3-3P-20A'),147,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'DX3-3P-25A'),58,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'RX3-3P-25A'),21,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'DX3-3P-32A'),59,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'RX3-3P-32A'),18,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'DX3-3P-40A'),150,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'RX3-3P-40A'),49,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'RX3-3P-50A'),94,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'DX3-3P-63A'),54,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'RX3-3P-63A'),54,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'DX3-4P-6A'),21,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'RX3-4P-6A'),90,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'RX3-4P-10A'),49,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'RX3-4P-16A'),118,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'DX3-4P-20A'),56,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'RX3-4P-20A'),148,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'DX3-4P-25A'),72,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'DX3-4P-32A'),134,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'RX3-4P-32A'),21,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'RX3-4P-40A'),108,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'DX3-4P-50A'),26,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'RX3-4P-50A'),112,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'DX3-4P-63A'),30,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'RX3-4P-63A'),45,10),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'TD-4M-N-M'),148,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'TD-4M-N-P'),130,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'TD-4M-AT-M'),17,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'TD-4M-AT-P'),91,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'TD-6M-N-M'),46,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'TD-6M-N-P'),95,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'TD-6M-AT-M'),45,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'TD-6M-AT-P'),133,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'TD-8M-N-P'),28,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'TD-8M-AT-P'),41,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'TD-12M-N-M'),74,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'TD-12M-N-P'),74,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'TD-12M-AT-M'),51,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'TD-12M-AT-P'),102,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'TD-18M-N-M'),60,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'TD-18M-N-P'),113,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'TD-18M-AT-M'),108,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'TD-18M-AT-P'),126,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'TD-24M-N-M'),64,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'TD-24M-N-P'),135,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'TD-24M-AT-M'),149,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'TD-24M-AT-P'),50,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'TD-36M-N-M'),134,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'TD-36M-N-P'),116,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'TD-36M-AT-M'),23,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'TD-36M-AT-P'),145,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'TD-48M-N-M'),49,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'TD-48M-N-P'),39,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'TD-48M-AT-M'),118,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'TD-48M-AT-P'),42,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'AS-2M-T-NHUA'),59,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'AS-2M-T-INOX'),39,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'AS-2M-T-DONG'),63,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'AS-2M-V-NHUA'),150,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'AS-2M-V-INOX'),103,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'AS-2M-V-DONG'),117,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'AS-3M-T-NHUA'),30,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'AS-3M-T-DONG'),131,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'AS-3M-V-NHUA'),25,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'AS-3M-V-INOX'),20,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'AS-3M-V-DONG'),57,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'AS-4M-T-NHUA'),47,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'AS-4M-T-INOX'),69,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'AS-4M-V-NHUA'),118,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'AS-4M-V-INOX'),115,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'AS-4M-V-DONG'),100,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'AS-6M-T-NHUA'),67,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'AS-6M-T-DONG'),81,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'AS-6M-V-NHUA'),71,5),
 ((SELECT MaSP FROM SANPHAM WHERE MaHang = 'AS-6M-V-INOX'),47,5);

COMMIT;


INSERT INTO PHIEUKIEMKE (MaND, NgayKK) VALUES (3, '2026-11-01 17:00:00');
INSERT INTO CT_PHIEUKIEMKE (MaKK, MaSP, SoLuongHeThong, SoLuongThucTe, LyDo) VALUES
 (1,1,95,94,'Hỏng 1 cái khi vận chuyển'),
 (1,2,97,97,NULL);

INSERT INTO YEUTHICH (MaND, MaSP, NgayThem) VALUES (4,6,'2026-10-02 20:00:00'),(5,1,'2026-10-03 21:15:00');

INSERT INTO GIOHANG (MaND) VALUES (4),(5);
INSERT INTO CT_GIOHANG (MaGH, MaSP, SoLuong) VALUES (1,8,2),(1,12,1);

INSERT INTO DONHANG (MaND, MaDC, NguoiNhan, SoDienThoaiNhan, DiaChiGiao, NgayDat, NgayHoanTat, TrangThai, PhiGiao, TongTien, HanThanhToan) VALUES
 (4,1,'Nguyễn Văn An','0900000004','12 Nguyễn Văn Linh, Quận 7, TP. Hồ Chí Minh','2026-10-05 09:30:00','2026-10-08 15:00:00','Hoàn tất',30000,495000,NULL),
 (5,3,'Trần Thị Bình','0900000005','88 Trần Hưng Đạo, Quận 5, TP. Hồ Chí Minh','2026-11-03 14:00:00',NULL,'Đang giao',30000,770000,'2026-11-04 14:00:00'),
 (4,1,'Nguyễn Văn An','0900000004','12 Nguyễn Văn Linh, Quận 7, TP. Hồ Chí Minh',NOW() - INTERVAL 1 HOUR,NULL,'Chờ thanh toán',30000,680000,NOW() + INTERVAL 23 HOUR),
 (5,3,'Trần Thị Bình','0900000005','88 Trần Hưng Đạo, Quận 5, TP. Hồ Chí Minh','2026-10-20 10:00:00',NULL,'Đã hủy',30000,150000,NULL),
 (4,2,'Nguyễn Văn An','0900000004','45 Lê Lợi, Quận 1, TP. Hồ Chí Minh','2026-11-09 16:20:00',NULL,'Chờ xác nhận',30000,263000,NULL);

INSERT INTO CT_DONHANG (MaDH, MaSP, SoLuong, DonGia) VALUES
 (1,1,5,45000),(1,5,2,120000),
 (2,8,4,185000),
 (3,10,1,650000),
 (4,6,1,120000),
 (5,2,3,45000),(5,12,1,98000);

INSERT INTO THANHTOAN (MaDH, PhuongThuc, SoTien, TrangThai, ThoiGian) VALUES
 (1,'Thanh toán khi nhận hàng',495000,'Đã thanh toán','2026-10-08 15:00:00'),
 (2,'Chuyển khoản',770000,'Đã thanh toán','2026-11-03 15:10:00'),
 (3,'Chuyển khoản',680000,'Chưa thanh toán',NULL),
 (4,'Thanh toán khi nhận hàng',150000,'Chưa thanh toán',NULL),
 (5,'Thanh toán khi nhận hàng',263000,'Chưa thanh toán',NULL);

INSERT INTO LICHSU_DONHANG (MaDH, MaND, TrangThaiCu, TrangThaiMoi, ThoiGian, GhiChu) VALUES
 (1,4,NULL,'Chờ xác nhận','2026-10-05 09:30:00','Tạo đơn'),
 (1,2,'Chờ xác nhận','Đã xác nhận','2026-10-05 10:00:00',NULL),
 (1,2,'Đã xác nhận','Đang giao','2026-10-06 08:00:00',NULL),
 (1,2,'Đang giao','Hoàn tất','2026-10-08 15:00:00',NULL),
 (2,5,NULL,'Chờ thanh toán','2026-11-03 14:00:00','Tạo đơn'),
 (2,2,'Chờ thanh toán','Chờ xác nhận','2026-11-03 15:10:00','Đã đối chiếu tiền chuyển khoản'),
 (2,2,'Chờ xác nhận','Đã xác nhận','2026-11-03 15:30:00',NULL),
 (2,2,'Đã xác nhận','Đang giao','2026-11-04 09:00:00',NULL),
 (3,4,NULL,'Chờ thanh toán',NOW() - INTERVAL 1 HOUR,'Tạo đơn'),
 (4,5,NULL,'Chờ xác nhận','2026-10-20 10:00:00','Tạo đơn'),
 (4,5,'Chờ xác nhận','Đã hủy','2026-10-20 11:00:00','Khách đổi ý'),
 (5,4,NULL,'Chờ xác nhận','2026-11-09 16:20:00','Tạo đơn');

INSERT INTO BAOGIA (MaND, MaNVXuLy, MaDH, NgayGui, GhiChu, TrangThai, HanHieuLuc, NgayTraLoi, LyDoKhongBG) VALUES
 (4,2,NULL,'2026-11-05 09:00:00','Công trình nhà phố 3 tầng','Đã báo giá',TIMESTAMP(CURDATE() + INTERVAL 14 DAY, '23:59:00'),NOW() - INTERVAL 1 DAY,NULL),
 (5,NULL,NULL,'2026-11-09 11:00:00','Cần gấp cho căn hộ','Mới',NULL,NULL,NULL),
 (5,2,NULL,'2026-10-12 14:00:00',NULL,'Không báo giá được',NULL,'2026-10-13 09:00:00','Mã hàng hiện chưa có nguồn cung');

INSERT INTO CT_BAOGIA (MaBG, MaSP, SoLuong, DonGiaBao) VALUES
 (1,7,10,55000),(1,9,2,480000),
 (2,7,20,NULL),
 (3,9,1,NULL);

INSERT INTO DANHGIA (MaND, MaSP, SoSao, NoiDung, HinhAnh, NgayDG, PhanHoi, NgayPhanHoi) VALUES
 (4,1,5,'Hàng đúng mô tả, giao nhanh',NULL,'2026-10-10 19:00:00','Cảm ơn bạn đã ủng hộ cửa hàng.','2026-10-11 08:30:00'),
 (4,5,4,NULL,NULL,'2026-10-10 19:05:00',NULL,NULL);

INSERT INTO BAOHANH (MaDH, MaSP, MaNVXuLy, LoaiYeuCau, MoTa, TrangThai, NgayTao, PhanHoi, NgayXuLy) VALUES
 (1,5,NULL,'Bảo hành','Mặt công tắc bị nứt góc sau khi lắp','Mới','2026-11-08 10:00:00',NULL,NULL),
 (1,1,2,'Đổi trả','Ổ cắm không vừa phích','Từ chối','2026-11-09 09:00:00','Quá thời hạn đổi trả 3 ngày kể từ ngày hoàn tất','2026-11-09 11:00:00');

INSERT INTO TINTUC (MaND, TieuDe, NoiDung, NgayDang) VALUES
 (1,'Chọn aptomat đúng dòng định mức cho gia đình','Bài viết mẫu về cách chọn aptomat theo công suất sử dụng.','2026-10-01 08:00:00'),
 (1,'Khai trương cửa hàng thiết bị điện trực tuyến','Bài viết mẫu giới thiệu website.','2026-10-02 08:00:00');

-- ===================== 6. TÙY CHỌN: tự hủy đơn quá hạn mỗi 5 phút =====================
-- Đặt ở cuối tệp để nếu tài khoản MySQL không có quyền EVENT (hosting dùng chung) thì chỉ riêng câu này báo lỗi,
-- các bảng, view và dữ liệu mẫu phía trên đã được tạo xong. Cần event_scheduler = ON (mặc định MySQL 8).
-- Bỏ qua cũng được: các trang đơn hàng và thanh toán vẫn tự gọi sp_HuyDonQuaHan khi được mở.
CREATE EVENT IF NOT EXISTS ev_HuyDonQuaHan
  ON SCHEDULE EVERY 5 MINUTE
  DO CALL sp_HuyDonQuaHan();
