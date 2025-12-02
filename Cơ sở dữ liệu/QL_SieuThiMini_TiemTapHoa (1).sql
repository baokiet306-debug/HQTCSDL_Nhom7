USE master
GO
USE QL_SIEUTHIMINI_TIEMTAPHOA
GO
-- =======================================================
-- 1: TẠO DATABASE & TÀI KHOẢN LOGIN (CẤP SERVER)
-- =======================================================

CREATE DATABASE QL_SIEUTHIMINI_TIEMTAPHOA
GO

--TẠO TÀI KHOẢN NHÂN VIÊN
CREATE LOGIN user_qlns WITH PASSWORD = '123'; --nhân viên quản lý nhân sự
CREATE LOGIN user_qlk WITH PASSWORD = 'NVqlk123!'; --nhân viên quản lý kho
CREATE LOGIN user_qlkh WITH PASSWORD = 'NVqlkh123!'; --nhân viên quản lý khách hàng
CREATE LOGIN user_nvbh WITH PASSWORD = 'NVbh123!'; --nhân viên bán hàng

--TẠO TÀI KHOẢN QUẢN LÝ
CREATE LOGIN user_ql WITH PASSWORD = 'admin23!';

USE QL_SIEUTHIMINI_TIEMTAPHOA
GO

-- ==========================================
-- BẢNG CHÍNH
-- ==========================================
CREATE TABLE VAITRO (
    MAROLE INT NOT NULL,
    MOTA NVARCHAR(50),
    CONSTRAINT PK_VAITRO PRIMARY KEY(MAROLE)
);
GO

CREATE TABLE TAIKHOAN 
(
	USERNAME VARCHAR(20) NOT NULL,
	PASSWORD VARCHAR(100) NOT NULL,
	MAROLE INT NOT NULL,
	EMAIL VARCHAR(50) UNIQUE NOT NULL,
	
	CONSTRAINT PK_TAIKHOAN PRIMARY KEY(USERNAME),
	CONSTRAINT FK_TAIKHOAN_VAITRO FOREIGN KEY(MAROLE) REFERENCES VAITRO(MAROLE)
);
GO

CREATE TABLE NHANVIEN 
(
	HOTEN NVARCHAR(100) NOT NULL,
	NGAYSINH DATE,
	GioiTinh NVARCHAR(3) CHECK (GioiTinh IN ('Nam', N'Nữ')),
	DIACHI NVARCHAR(40),
	SDT VARCHAR(10) CHECK (LEN(SDT) = 10 AND SDT LIKE '[0-9]%'),
	CHUCVU NVARCHAR(10),
	LUONG MONEY,
	USERNAME VARCHAR(20) UNIQUE,

	CONSTRAINT PK_NHANVIEN PRIMARY KEY(USERNAME),
	CONSTRAINT FK_NHANVIEN_TAIKHOAN FOREIGN KEY(USERNAME) REFERENCES TAIKHOAN(USERNAME),
	CONSTRAINT CK_LUONG CHECK (LUONG >= 0)
);
GO

CREATE TABLE NHACUNGCAP 
(
	MANCC VARCHAR(10) NOT NULL,
	TENNCC NVARCHAR(30),
	DIACHI NVARCHAR(40),
	SDT VARCHAR(10) CHECK (LEN(SDT) = 10 AND SDT LIKE '[0-9]%'),
	EMAIL VARCHAR(30),

	CONSTRAINT PK_NHACUNGCAP PRIMARY KEY(MANCC)
);
GO

CREATE TABLE LOAISANPHAM 
(
	MALOAI VARCHAR(10) NOT NULL,
	TENLOAI NVARCHAR(20),
	
	CONSTRAINT PK_LOAISANPHAM PRIMARY KEY(MALOAI)
);
GO

CREATE TABLE SANPHAM
(
	MALOAI VARCHAR(10) NOT NULL,
	MASP VARCHAR(10) NOT NULL,
	TENSP NVARCHAR(100),
	NSX DATE,
	HSD DATE,
	DVT NVARCHAR(10),
	GIABAN DECIMAL(18,2),
	SOLUONG INT,
	MANCC VARCHAR(10) NOT NULL,
	GHICHU NVARCHAR(255),

	CONSTRAINT PK_MASP PRIMARY KEY(MASP),
	CONSTRAINT FK_MASP_LOAISANPHAM FOREIGN KEY(MALOAI) REFERENCES LOAISANPHAM(MALOAI),
	CONSTRAINT FK_MAS_NHACUNGCAP FOREIGN KEY(MANCC) REFERENCES NHACUNGCAP(MANCC)
);
GO

CREATE TABLE KHACHHANG 
(
	MAKH VARCHAR(10) NOT NULL,
	LOAIKH VARCHAR(6) NOT NULL CHECK (LOAIKH IN (N'Le', N'DaiLy')),
	HOTEN NVARCHAR(20),
	NGAYSINH DATE,
	SDT VARCHAR(10) CHECK (LEN(SDT) = 10 AND SDT LIKE '[0-9]%'),
	GioiTinh NVARCHAR(3) CHECK (GioiTinh IN ('Nam', N'Nữ')),
	DIACHI NVARCHAR(255),
	DIEMTICHLUY INT,

	CONSTRAINT PK_KHACHHANG PRIMARY KEY(MAKH)
);
GO

CREATE TABLE HDNHAP
(
	MAHDNHAP VARCHAR(10) NOT NULL,
	NGAYLAP DATETIME NOT NULL,
	USERNAME VARCHAR(20) ,
	MANCC VARCHAR(10) NOT NULL,
	GHICHU NVARCHAR(225),

	CONSTRAINT PK_HDNHAP PRIMARY KEY(MAHDNHAP),
	CONSTRAINT FK_HDNHAP_NHACC FOREIGN KEY(MANCC) REFERENCES NHACUNGCAP(MANCC),
	CONSTRAINT FK_HDNHAP_NHANVIEN FOREIGN KEY(USERNAME) REFERENCES NHANVIEN(USERNAME)
);
GO

CREATE TABLE CHITIETHDNHAP
(
	MAHDNHAP VARCHAR(10) NOT NULL,
	MASP VARCHAR(10) NOT NULL,
	SOLUONGTCT INT NOT NULL,
	SOLUONGTN INT NOT NULL,
	DONGIANHAP DECIMAL(18,2) NOT NULL,
	THANHTIENN AS (SOLUONGTN * DONGIANHAP) PERSISTED,
	GHICHU NVARCHAR(225),

	CONSTRAINT PK_CHITIETHDNHAP PRIMARY KEY(MAHDNHAP, MASP),
	CONSTRAINT PK_CHITIETHDNHAP_SANPHAM FOREIGN KEY(MASP) REFERENCES SANPHAM(MASP),
	CONSTRAINT FK_CHITIETHDNHAP_HDNHAP FOREIGN KEY(MAHDNHAP) REFERENCES HDNHAP(MAHDNHAP),

	CONSTRAINT CK_SOLUONGTN CHECK (SOLUONGTN >= 0)
);
GO

CREATE TABLE HDBAN 
(
	MAHD VARCHAR(10) NOT NULL,
	NGAYLAP DATE NOT NULL,
	USERNAME VARCHAR(20),
	GHICHU NVARCHAR(225),
	MAKH VARCHAR(10),
    TONGTIEN DECIMAL(18,2),

	CONSTRAINT PK_HDBAN PRIMARY KEY(MAHD),
	CONSTRAINT FK_HDBAN_NHANVIEN FOREIGN KEY(USERNAME) REFERENCES NHANVIEN(USERNAME),
	CONSTRAINT FK_HDBAN_KHACHHANG FOREIGN KEY(MAKH) REFERENCES KHACHHANG(MAKH)
);
GO

CREATE TABLE CHITIETHDBAN 
(
	MAHD VARCHAR(10) NOT NULL,
	MASP VARCHAR(10) NOT NULL,
	SOLUONG INT,
	DONGIA DECIMAL(18,2),
	THANHTIEN AS (SOLUONG * DONGIA)   PERSISTED,

	CONSTRAINT PK_CHITIETHDBAN PRIMARY KEY(MAHD, MASP),
	CONSTRAINT FK_CHITIETHDBAN FOREIGN KEY(MAHD) REFERENCES HDBAN(MAHD),
	CONSTRAINT FK_CHITIETHDBAN_SANPHAM FOREIGN KEY(MASP) REFERENCES SANPHAM(MASP),

	CONSTRAINT CK_DONGIA CHECK (DONGIA >= 0)
);
GO

CREATE TABLE CONGNO 
(
    MACONGNO VARCHAR(20) NOT NULL,
    MAHD_BAN VARCHAR(10) NULL,
    MAHD_NHAP VARCHAR(10) NULL,
    LOAICONGNO NVARCHAR(10) NOT NULL CHECK (LOAICONGNO IN (N'Phải thu', N'Phải trả')),
    MAKH VARCHAR(10) NULL, -- nếu Phải thu
    MANCC VARCHAR(10) NULL,-- nếu Phải trả
    NGAYPHATSINH DATE NOT NULL DEFAULT GETDATE(),
    SOTIENPHAITRA MONEY NOT NULL,
    DATHANHTOAN MONEY NOT NULL DEFAULT 0 CHECK (DATHANHTOAN >= 0),
    CONLAI AS (SOTIENPHAITRA - DATHANHTOAN) PERSISTED,
    HANTRA DATE NULL,
    TRANGTHAI NVARCHAR(50) DEFAULT N'Chưa thanh toán',
    GHICHU NVARCHAR(500),

    CONSTRAINT PK_CONGNO PRIMARY KEY(MACONGNO),
    CONSTRAINT FK_CONGNO_KHACHHANG FOREIGN KEY (MAKH) REFERENCES KHACHHANG(MAKH),
    CONSTRAINT FK_CONGNO_NHACUNGCAP FOREIGN KEY (MANCC) REFERENCES NHACUNGCAP(MANCC),
    CONSTRAINT FK_CONGNO_HDBAN FOREIGN KEY (MAHD_BAN) REFERENCES HDBAN(MAHD),
    CONSTRAINT FK_CONGNO_HDNHAP FOREIGN KEY (MAHD_NHAP) REFERENCES HDNHAP(MAHDNHAP),
    CONSTRAINT CK_DATHANHTOAN CHECK (DATHANHTOAN >= 0)
);
GO

CREATE TABLE PHIEUTHANHTOAN (
    MAPTT VARCHAR(20),
    MACONGNO VARCHAR(20) NOT NULL,
    SOTIENTRA MONEY NOT NULL,
    NGAYTRA DATE NOT NULL DEFAULT GETDATE(),
    GHICHU NVARCHAR(100),

    CONSTRAINT PK_PHIEUTHANHTOAN PRIMARY KEY(MAPTT),
    CONSTRAINT FK_PHIEUTHANHTOAN_CONGNO FOREIGN KEY(MACONGNO) REFERENCES CONGNO(MACONGNO)
);
GO

INSERT INTO LOAISANPHAM
VALUES
    ('LSP001', N'SỮA'),
    ('LSP002', N'MÌ GÓI'),
    ('LSP003', 'KEM')
GO

INSERT INTO VAITRO
VALUES 
    ('1', 'quanly'),
    ('2', 'nhanvien')
GO

INSERT INTO NHACUNGCAP(MANCC, TENNCC)
VALUES 
    ('NCC01', 'VINAMILK'),
    ('NCC02', 'ACECOOK')
GO

-- =======================================================
-- 4: TẠO USER (Kết nối Login vào Database này)
-- =======================================================
CREATE USER user_qlns FOR LOGIN user_qlns;
CREATE USER user_qlk FOR LOGIN user_qlk;
CREATE USER user_qlkh FOR LOGIN user_qlkh;
CREATE USER user_nvbh FOR LOGIN user_nvbh;
CREATE USER user_ql FOR LOGIN user_ql;
GO

-- =======================================================
-- 5: TẠO CÁC NHÓM QUYỀN (ROLE) CHUYÊN BIỆT
-- =======================================================

-- 1. Nhóm Bán Hàng
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'Role_BanHang')
    CREATE ROLE Role_BanHang;

-- 2. Nhóm Quản Lý Nhân Sự (HR)
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'Role_NhanSu')
    CREATE ROLE Role_NhanSu;

-- 3. Nhóm Quản Lý Khách Hàng (CRM)
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'Role_KhachHang')
    CREATE ROLE Role_KhachHang;

-- 4. Nhóm Quản Lý Kho
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'Role_Kho')
    CREATE ROLE Role_Kho;

-- =======================================================
-- 6: CẤP QUYỀN CHO TỪNG NHÓM
-- =======================================================

-- -------------------------------------------------------
-- A. QUYỀN CHO NHÂN VIÊN BÁN HÀNG (Role_BanHang)
-- Yêu cầu: Thêm HDBAN, CHITIETHDBAN | Xem SANPHAM, LOAISANPHAM
-- -------------------------------------------------------
-- Quyền xem danh mục sản phẩm để bán
GRANT SELECT ON SANPHAM TO Role_BanHang;
GRANT SELECT ON LOAISANPHAM TO Role_BanHang;

-- Quyền thao tác trên hóa đơn bán
GRANT SELECT, INSERT ON HDBAN TO Role_BanHang;
GRANT SELECT, INSERT ON CHITIETHDBAN TO Role_BanHang;

-- Cần quyền xem khách hàng để chọn người mua
GRANT SELECT ON KHACHHANG TO Role_BanHang;

-- Chặn mọi thao tác DML (INSERT, UPDATE, DELETE) trên các bảng không liên quan
DENY INSERT, UPDATE, DELETE ON SANPHAM TO Role_BanHang;
DENY INSERT, UPDATE, DELETE ON NHANVIEN TO Role_BanHang;
DENY INSERT, UPDATE, DELETE ON TAIKHOAN TO Role_BanHang;
DENY INSERT, UPDATE, DELETE ON HDNHAP TO Role_BanHang;
DENY INSERT, UPDATE, DELETE ON CHITIETHDNHAP TO Role_BanHang;
DENY INSERT, UPDATE, DELETE ON NHACUNGCAP TO Role_BanHang;
DENY INSERT, UPDATE, DELETE ON CONGNO TO Role_BanHang;
DENY INSERT, UPDATE, DELETE ON PHIEUTHANHTOAN TO Role_BanHang;

-- Chặn SELECT trên các bảng không cần thiết
DENY SELECT ON NHANVIEN TO Role_BanHang;
DENY SELECT ON TAIKHOAN TO Role_BanHang;
DENY SELECT ON CONGNO TO Role_BanHang;
DENY SELECT ON PHIEUTHANHTOAN TO Role_BanHang;
DENY SELECT ON HDNHAP TO Role_BanHang;
DENY SELECT ON CHITIETHDNHAP TO Role_BanHang;

-- -------------------------------------------------------
-- B. QUYỀN CHO QUẢN LÝ NHÂN SỰ (Role_NhanSu)
-- Yêu cầu: Thêm, Sửa, Xóa TAIKHOAN, NHANVIEN
-- -------------------------------------------------------
GRANT SELECT, INSERT, UPDATE, DELETE ON NHANVIEN TO Role_NhanSu;
GRANT SELECT, INSERT, UPDATE, DELETE ON TAIKHOAN TO Role_NhanSu;
GRANT SELECT ON VAITRO TO Role_NhanSu; -- Cần xem vai trò để gán cho nhân viên

-- Chặn mọi thao tác DML trên các bảng không liên quan
DENY INSERT, UPDATE, DELETE ON SANPHAM TO Role_NhanSu;
DENY INSERT, UPDATE, DELETE ON KHACHHANG TO Role_NhanSu;
DENY INSERT, UPDATE, DELETE ON HDBAN TO Role_NhanSu;
DENY INSERT, UPDATE, DELETE ON HDNHAP TO Role_NhanSu;
DENY INSERT, UPDATE, DELETE ON CONGNO TO Role_NhanSu;

-- Chặn SELECT trên các bảng không liên quan đến HR
DENY SELECT ON SANPHAM TO Role_NhanSu;
DENY SELECT ON HDBAN TO Role_NhanSu;
DENY SELECT ON CHITIETHDBAN TO Role_NhanSu;
DENY SELECT ON HDNHAP TO Role_NhanSu;
DENY SELECT ON CHITIETHDNHAP TO Role_NhanSu;
DENY SELECT ON CONGNO TO Role_NhanSu;
DENY SELECT ON PHIEUTHANHTOAN TO Role_NhanSu;

-- -------------------------------------------------------
-- C. QUYỀN CHO QUẢN LÝ KHÁCH HÀNG (Role_KhachHang)
-- Yêu cầu: Thêm, Sửa, Xóa KHACHHANG
-- -------------------------------------------------------
GRANT SELECT, INSERT, UPDATE, DELETE ON KHACHHANG TO Role_KhachHang;
-- Cần xem hóa đơn để biết lịch sử mua hàng của khách (chỉ xem)
GRANT SELECT ON HDBAN TO Role_KhachHang;

-- Chặn mọi thao tác DML trên các bảng không liên quan
DENY INSERT, UPDATE, DELETE ON SANPHAM TO Role_KhachHang;
DENY INSERT, UPDATE, DELETE ON NHANVIEN TO Role_KhachHang;
DENY INSERT, UPDATE, DELETE ON TAIKHOAN TO Role_KhachHang;
DENY INSERT, UPDATE, DELETE ON HDNHAP TO Role_KhachHang;
DENY INSERT, UPDATE, DELETE ON CONGNO TO Role_KhachHang;
DENY INSERT, UPDATE, DELETE ON PHIEUTHANHTOAN TO Role_KhachHang;

-- Chặn SELECT trên các bảng không liên quan
DENY SELECT ON NHANVIEN TO Role_KhachHang;
DENY SELECT ON TAIKHOAN TO Role_KhachHang;
DENY SELECT ON HDNHAP TO Role_KhachHang;
DENY SELECT ON CHITIETHDNHAP TO Role_KhachHang;
DENY SELECT ON CONGNO TO Role_KhachHang;
DENY SELECT ON PHIEUTHANHTOAN TO Role_KhachHang;

-- -------------------------------------------------------
-- D. QUYỀN CHO QUẢN LÝ KHO (Role_Kho)
-- Yêu cầu: Xem, Sửa, Xóa SANPHAM, HDNHAP, CHITIETHDNHAP
-- -------------------------------------------------------
-- Quyền thao tác hoàn toàn với hàng hóa và nhập kho
GRANT SELECT, INSERT, UPDATE, DELETE ON SANPHAM TO Role_Kho;
GRANT SELECT, INSERT, UPDATE, DELETE ON HDNHAP TO Role_Kho;
GRANT SELECT, INSERT, UPDATE, DELETE ON CHITIETHDNHAP TO Role_Kho;

-- Quyền xem các bảng phụ trợ để nhập liệu (Nhà cung cấp, Loại SP)
GRANT SELECT, INSERT, UPDATE ON LOAISANPHAM TO Role_Kho;
GRANT SELECT, INSERT, UPDATE ON NHACUNGCAP TO Role_Kho;

-- Chặn mọi thao tác DML trên các bảng không liên quan
DENY INSERT, UPDATE, DELETE ON NHANVIEN TO Role_Kho;
DENY INSERT, UPDATE, DELETE ON TAIKHOAN TO Role_Kho;
DENY INSERT, UPDATE, DELETE ON KHACHHANG TO Role_Kho;
DENY INSERT, UPDATE, DELETE ON HDBAN TO Role_Kho;
DENY INSERT, UPDATE, DELETE ON CHITIETHDBAN TO Role_Kho;

-- Chặn SELECT trên các bảng không liên quan đến Kho
DENY SELECT ON NHANVIEN TO Role_Kho;
DENY SELECT ON TAIKHOAN TO Role_Kho;
DENY SELECT ON HDBAN TO Role_Kho;
DENY SELECT ON CHITIETHDBAN TO Role_Kho;
DENY SELECT ON CONGNO TO Role_Kho;
DENY SELECT ON PHIEUTHANHTOAN TO Role_Kho;

-- =======================================================
-- 7. GÁN USER VÀO ROLE (ADD MEMBER)
-- =======================================================
ALTER ROLE Role_BanHang ADD MEMBER user_nvbh;
-- ... (Các lệnh ALTER ROLE khác) ...
ALTER ROLE Role_NhanSu ADD MEMBER user_qlns;
ALTER ROLE Role_KhachHang ADD MEMBER user_qlkh;
ALTER ROLE Role_Kho ADD MEMBER user_qlk;
ALTER ROLE db_owner ADD MEMBER user_ql;
GO

-- =============================
-- 3. SEQUENCE (nếu cần)
-- =============================
IF NOT EXISTS (SELECT * FROM sys.sequences WHERE name = 'seq_MACONGNO')
BEGIN
    CREATE SEQUENCE seq_MACONGNO
      AS BIGINT
      START WITH 1
      INCREMENT BY 1
      NO CACHE;
END;
GO

-- ==========================================
-- TRIGGER
-- ==========================================
-- 1 Tăng tồn khi nhập
CREATE TRIGGER trg_UpdateSoLuongNhap
ON CHITIETHDNHAP
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE SP
    SET SP.SOLUONG = SP.SOLUONG + I.SOLUONGTN
    FROM SANPHAM SP
    JOIN INSERTED I ON SP.MASP = I.MASP;
END;
GO

-- 2 Giảm tồn khi bán
CREATE TRIGGER trg_UpdateSoLuongBan
ON CHITIETHDBAN
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE SP
    SET SP.SOLUONG = SP.SOLUONG - I.SOLUONG
    FROM SANPHAM SP
    JOIN INSERTED I ON SP.MASP = I.MASP;
END;
GO

-- 3 Xử lý khi UPDATE chi tiết nhập
CREATE TRIGGER trg_UpdateSoLuongNhap_Update
ON CHITIETHDNHAP
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE SP
    SET SP.SOLUONG = SP.SOLUONG - D.SOLUONGTN + I.SOLUONGTN
    FROM SANPHAM SP
    JOIN DELETED D ON SP.MASP = D.MASP
    JOIN INSERTED I ON SP.MASP = I.MASP;
END;
GO

-- 4 Xử lý khi UPDATE chi tiết bán
CREATE TRIGGER trg_UpdateSoLuongBan_Update
ON CHITIETHDBAN
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE SP
    SET SP.SOLUONG = SP.SOLUONG + D.SOLUONG - I.SOLUONG
    FROM SANPHAM SP
    JOIN DELETED D ON SP.MASP = D.MASP
    JOIN INSERTED I ON SP.MASP = I.MASP;
END;
GO

-- 5 Xử lý khi DELETE chi tiết nhập
CREATE TRIGGER trg_UpdateSoLuongNhap_Delete
ON CHITIETHDNHAP
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE SP
    SET SP.SOLUONG = SP.SOLUONG - D.SOLUONGTN
    FROM SANPHAM SP
    JOIN DELETED D ON SP.MASP = D.MASP;
END;
GO

-- 6 Xử lý khi DELETE chi tiết bán
CREATE TRIGGER trg_UpdateSoLuongBan_Delete
ON CHITIETHDBAN
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE SP
    SET SP.SOLUONG = SP.SOLUONG + D.SOLUONG
    FROM SANPHAM SP
    JOIN DELETED D ON SP.MASP = D.MASP;
END;
GO

--CREATE SEQUENCE seq_MACONGNO  
--    AS INT  
--    START WITH 1  
--    INCREMENT BY 1;

-- ==========================================
-- TRIGGER: 7 Công nợ phát sinh từ nhập hàng
-- ==========================================
DROP TRIGGER IF EXISTS trg_InsertCongNo_FromNhapHang;
GO

CREATE TRIGGER trg_InsertCongNo_FromNhapHang
ON CHITIETHDNHAP
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH DistinctHoaDon AS (
        SELECT DISTINCT MAHDNHAP FROM inserted
    ),
    TongTien AS (
        SELECT 
            MAHDNHAP,
            SUM(ISNULL(SOLUONGTN, 0) * ISNULL(DONGIANHAP, 0)) AS TONGTIEN
        FROM CHITIETHDNHAP
        WHERE MAHDNHAP IN (SELECT MAHDNHAP FROM DistinctHoaDon)
        GROUP BY MAHDNHAP
    )
    INSERT INTO CONGNO (
        MACONGNO,
        MAHD_NHAP,
        LOAICONGNO,
        MANCC,
        NGAYPHATSINH,
        SOTIENPHAITRA,
        DATHANHTOAN,
        HANTRA,
        TRANGTHAI,
        GHICHU
    )
    SELECT
        'CN' + RIGHT('00000' + CAST(NEXT VALUE FOR seq_MACONGNO AS VARCHAR), 5),
        t.MAHDNHAP,
        N'Phải trả',
        h.MANCC,
        h.NGAYLAP,
        t.TONGTIEN,
        0,
        DATEADD(DAY, 14, h.NGAYLAP),
        N'Chưa thanh toán',
        N'Công nợ phát sinh từ nhập hàng'
    FROM TongTien t
    JOIN HDNHAP h ON t.MAHDNHAP = h.MAHDNHAP
    WHERE NOT EXISTS (
        SELECT 1 FROM CONGNO c 
        WHERE c.MAHD_NHAP = t.MAHDNHAP
          AND c.LOAICONGNO = N'Phải trả'
    );
END;
GO

-- 8 tự động thêm công nợ khi nhập chi tiết hd bán
CREATE TRIGGER trg_InsertCongNo_FromBanHang
ON CHITIETHDBAN
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    -- Tính tổng tiền từ chi tiết bán
    ;WITH TongTien AS (
        SELECT 
            i.MAHD,
            SUM(ISNULL(i.SOLUONG,0) * ISNULL(i.DONGIA,0)) AS TONGTIEN
        FROM inserted i
        GROUP BY i.MAHD
    )
    INSERT INTO CONGNO (
        MACONGNO, 
        MAHD_BAN, 
        LOAICONGNO, 
        MAKH, 
        NGAYPHATSINH, 
        SOTIENPHAITRA, 
        DATHANHTOAN, 
        HANTRA, 
        TRANGTHAI, 
        GHICHU
    )
    SELECT
        'CN' + RIGHT('00000' + CAST(NEXT VALUE FOR seq_MACONGNO AS VARCHAR), 5),
        t.MAHD,
        N'Phải thu',
        hb.MAKH,
        hb.NGAYLAP,
        t.TONGTIEN,
        0,
        DATEADD(DAY, 7, hb.NGAYLAP),
        N'Chưa thanh toán',
        N'Công nợ phát sinh từ bán hàng'
    FROM TongTien t
    INNER JOIN HDBAN hb ON hb.MAHD = t.MAHD;
END;
GO

-- ==========================================
-- VIEW
-- ==========================================
-- Tồn kho
CREATE VIEW V_TONKHO AS 
SELECT 
    sp.MASP, 
    sp.MALOAI, 
    sp.TENSP, 
    sp.NSX, 
    sp.HSD, 
    sp.DVT, 
    sp.GIABAN, 
    sp.MANCC, 
    ISNULL(NHAP.SOLUONGNHAP, 0) AS SOLUONGNHAP, 
    ISNULL(BAN.SOLUONGBAN, 0) AS SOLUONGBAN, 
    ISNULL(NHAP.SOLUONGNHAP, 0) - ISNULL(BAN.SOLUONGBAN, 0) AS SOLUONGTON 
FROM SANPHAM sp 
LEFT JOIN (
    SELECT MASP, SUM(SOLUONGTN) AS SoLuongNhap 
    FROM CHITIETHDNHAP GROUP BY MASP
) NHAP ON sp.MASP = NHAP.MASP 
LEFT JOIN (
    SELECT MASP, SUM(SOLUONG) AS SoLuongBan 
    FROM CHITIETHDBAN GROUP BY MASP
) BAN ON sp.MASP = BAN.MASP;
GO

-- Công nợ phải thu
CREATE VIEW V_CONGNO_PHAITHU AS
SELECT 
    cn.MACONGNO,
    cn.MAHD_BAN AS MAHD,
    cn.MAKH,
    kh.HOTEN AS TENKHACHHANG,
    cn.NGAYPHATSINH,
    cn.SOTIENPHAITRA,
    cn.DATHANHTOAN,
    cn.CONLAI,
    cn.HANTRA,
    cn.TRANGTHAI,
    cn.GHICHU
FROM CONGNO cn
JOIN KHACHHANG kh ON cn.MAKH = kh.MAKH
WHERE cn.LOAICONGNO = N'Phải thu';
GO

-- Công nợ phải trả
CREATE VIEW V_CONGNO_PHAITRA AS
SELECT 
    cn.MACONGNO,
    cn.MAHD_NHAP AS MAHD,
    cn.MANCC,
    ncc.TENNCC AS TENNHACUNGCAP,
    cn.NGAYPHATSINH,
    cn.SOTIENPHAITRA,
    cn.DATHANHTOAN,
    cn.CONLAI,
    cn.HANTRA,
    cn.TRANGTHAI,
    cn.GHICHU
FROM CONGNO cn
JOIN NHACUNGCAP ncc ON cn.MANCC = ncc.MANCC
WHERE cn.LOAICONGNO = N'Phải trả';
GO

--Tài khoản và nhân viên
CREATE VIEW V_NHANVIEN_TAIKHOAN AS
SELECT 
    NV.USERNAME,
    NV.HOTEN,
	NV.GioiTinh,
	NV.NGAYSINH,
	NV.DIACHI,
    NV.CHUCVU,
	NV.SDT,
	TK.EMAIL
FROM NHANVIEN NV
JOIN TAIKHOAN TK ON NV.USERNAME = TK.USERNAME;
GO

--Bảng ảo thống kê doanh thu
CREATE VIEW VIEW_ThongKeDoanhThu
AS
SELECT 
    CAST(h.NGAYLAP AS DATE) AS Ngay,
    ISNULL(SUM(ct.SOLUONG * ct.DONGIA), 0) AS DoanhThu,
    ISNULL((
        SELECT SUM(ctn.SOLUONGTN * ctn.DONGIANHAP)
        FROM HDNHAP n
        JOIN CHITIETHDNHAP ctn ON n.MAHDNHAP = ctn.MAHDNHAP
        WHERE CAST(n.NGAYLAP AS DATE) = CAST(h.NGAYLAP AS DATE)
    ), 0) AS ChiPhi,
    ISNULL(SUM(ct.SOLUONG * ct.DONGIA), 0) 
      - ISNULL((
        SELECT SUM(ctn.SOLUONGTN * ctn.DONGIANHAP)
        FROM HDNHAP n
        JOIN CHITIETHDNHAP ctn ON n.MAHDNHAP = ctn.MAHDNHAP
        WHERE CAST(n.NGAYLAP AS DATE) = CAST(h.NGAYLAP AS DATE)
    ), 0) AS LoiNhuan
FROM HDBAN h
LEFT JOIN CHITIETHDBAN ct ON h.MAHD = ct.MAHD
GROUP BY CAST(h.NGAYLAP AS DATE);
GO

--XÓA BẢNG
--DROP TABLE CHITIETHDBAN
--DROP TABLE CHITIETHDNHAP
--DROP TABLE HDNHAP
--DROP TABLE SANPHAM
--DROP TABLE LOAISANPHAM
--DROP TABLE NHACUNGCAP
--DROP TABLE PHIEUTHANHTOAN
--DROP TABLE CONGNO
--DROP TABLE HDBAN
--DROP TABLE KHACHHANG
--DROP TABLE NHANVIEN
--DROP TABLE TAIKHOAN
--DROP TABLE VAITRO

--XÓA BẢNG ẢO
--drop view V_CONGNO
--drop view V_NHANVIEN_TAIKHOAN

--select * from V_CONGNO_PHAITHU
--select * from V_CONGNO_PHAITRA
--select * from VIEW_ThongKeDoanhThu
--select * from CHITIETHDBAN
--select * from HDBAN
--select * from CHITIETHDNHAP
--select * from HDNHAP
--select * from SANPHAM
--select * from CONGNO
--select * from KHACHHANG
--delete CONGNO
--delete HDBAN
--delete HDNHAP
--delete CHITIETHDBAN
--delete CHITIETHDNHAP

-- ==========================================
-- FUNCTION
-- ==========================================
--Tính tổng chi tiêu của khách hàng
CREATE FUNCTION fn_TongChiTieuKhachHang(@MaKH NVARCHAR(20))
RETURNS DECIMAL(18,2)
AS
BEGIN
    DECLARE @TongChiTieu DECIMAL(18,2)
    SELECT @TongChiTieu = SUM(hd.TONGTIEN)
    FROM HDBAN hd
    WHERE hd.MAKH = @MaKH
    RETURN ISNULL(@TongChiTieu, 0)
END;
GO

--Kiểm tra 
--SELECT dbo.fn_TongChiTieuKhachHang('KH01') AS TongChiTieu;

-- Tính tuổi nhân viên
CREATE FUNCTION FN_TinhTuoi(@NgaySinh DATE)
RETURNS INT
AS
BEGIN
    RETURN DATEDIFF(YEAR, @NgaySinh, GETDATE())
END;
GO

--Kiểm tra
--SELECT dbo.FN_TinhTuoi('2004-10-30') AS Tuoi;


-- ==========================================
-- STORED PROCEDURE
-- ==========================================
-- Lấy danh sách hóa đơn theo khách hàng
CREATE PROCEDURE SP_LayHDBanTheoKH
    @MAKH VARCHAR(10)
AS
BEGIN
    SELECT * FROM HDBAN WHERE MAKH = @MAKH;
END;
GO

-- Tìm kiếm sản phẩm theo mã
CREATE PROCEDURE sp_TimKiemSanPham
    @TuKhoa NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON
    SELECT SP.MASP, SP.TENSP, LSP.MALOAI, SP.SOLUONG, SP.NSX, SP.GIABAN, SP.HSD, SP.DVT, SP.MANCC, SP.GHICHU
    FROM SANPHAM SP
    JOIN LOAISANPHAM LSP ON SP.MALOAI = LSP.MALOAI
    WHERE SP.MASP LIKE '%' + @TuKhoa + '%'
END
GO

--Kiểm tra
--EXEC sp_TimKiemSanPham @TuKhoa = 'SP00003'

--Xóa sản phẩm
CREATE PROCEDURE sp_XoaSanPham
    @MaSP VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Kiểm tra sản phẩm có tồn tại
        IF NOT EXISTS (SELECT 1 FROM SANPHAM WHERE MASP = @MaSP)
        BEGIN
            PRINT N'Sản phẩm không tồn tại!';
            ROLLBACK TRANSACTION;
            RETURN;
        END;

        -- Xóa chi tiết hóa đơn bán liên quan
        DELETE FROM CHITIETHDBAN
        WHERE MASP = @MaSP;

        -- Xóa chi tiết hóa đơn nhập liên quan
        DELETE FROM CHITIETHDNHAP
        WHERE MASP = @MaSP;

        -- Xóa các công nợ liên quan đến hóa đơn chứa sản phẩm này (nếu có)
        DELETE CN
        FROM CONGNO CN
        WHERE CN.MAHD_BAN IN (SELECT MAHD FROM HDBAN WHERE MAHD IN (
                                    SELECT DISTINCT MAHD FROM CHITIETHDBAN WHERE MASP = @MaSP))
           OR CN.MAHD_NHAP IN (SELECT MAHDNHAP FROM HDNHAP WHERE MAHDNHAP IN (
                                    SELECT DISTINCT MAHDNHAP FROM CHITIETHDNHAP WHERE MASP = @MaSP));

        -- Xóa tồn kho (nếu có View hoặc bảng TONKHO riêng thì bổ sung ở đây)
        -- Ví dụ:
        -- DELETE FROM TONKHO WHERE MASP = @MaSP;

        -- Cuối cùng xóa sản phẩm
        DELETE FROM SANPHAM WHERE MASP = @MaSP;

        COMMIT TRANSACTION;
        PRINT N'Đã xóa sản phẩm ' + @MaSP + N' và toàn bộ dữ liệu liên quan thành công.';
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        PRINT N'Lỗi khi xóa sản phẩm: ' + ERROR_MESSAGE();
    END CATCH
END;
GO

--Kiểm tra
--EXEC sp_XoaSanPham @MaSP = 'SP00004'

--lệnh kiểm tra các quyền được/cấm của nhóm
--EXEC sp_helprotect NULL, 'Role_Kho';
--EXEC sp_helprotect NULL, 'Role_KhachHang';
--EXEC sp_helprotect NULL, 'Role_NhanSu';
--EXEC sp_helprotect NULL, 'Role_BanHang';

-- ==========================================
-- CURSOR
-- ==========================================
-- CURSOR 1: Cập nhật tổng tiền hóa đơn bán
DECLARE @MaHD NVARCHAR(20);
DECLARE @TongTien DECIMAL(18,2);

DECLARE cur_CapNhatTongTien CURSOR FOR
SELECT MAHD FROM HDBAN;

OPEN cur_CapNhatTongTien;
FETCH NEXT FROM cur_CapNhatTongTien INTO @MaHD;

WHILE @@FETCH_STATUS = 0
BEGIN
    SELECT @TongTien = SUM(THANHTIEN)
    FROM CHITIETHDBAN
    WHERE MAHD = @MaHD;

    UPDATE HDBAN
    SET TONGTIEN = ISNULL(@TongTien, 0)
    WHERE MAHD = @MaHD;

    FETCH NEXT FROM cur_CapNhatTongTien INTO @MaHD;
END;

CLOSE cur_CapNhatTongTien;
DEALLOCATE cur_CapNhatTongTien;
GO

-- CURSOR 2: Cập nhật trạng thái công nợ khách hàng
DECLARE @MaKH NVARCHAR(20);
DECLARE @No DECIMAL(18,2);
DECLARE @Tra DECIMAL(18,2);
DECLARE @TrangThai NVARCHAR(50);

DECLARE cur_CapNhatCongNo CURSOR FOR
SELECT MAKH, SOTIENPHAITRA, CONLAI FROM CONGNO;

OPEN cur_CapNhatCongNo;
FETCH NEXT FROM cur_CapNhatCongNo INTO @MaKH, @No, @Tra;

WHILE @@FETCH_STATUS = 0
BEGIN
    IF @Tra >= @No
        SET @TrangThai = N'Đã thanh toán';
    ELSE
        SET @TrangThai = N'Còn nợ';

    UPDATE CONGNO
    SET TRANGTHAI = @TrangThai
    WHERE MAKH = @MaKH;

    FETCH NEXT FROM cur_CapNhatCongNo INTO @MaKH, @No, @Tra;
END;

CLOSE cur_CapNhatCongNo;
DEALLOCATE cur_CapNhatCongNo;
GO

-- ==========================================
-- TRANSACTION
-- ==========================================
-- TRANSACTION 1: Thanh toán công nợ khách hàng
--BEGIN TRY
--    BEGIN TRANSACTION ThanhToanCongNo;

--    --DECLARE @MaCongNo NVARCHAR(20) = 'CN001';se
--    --DECLARE @SoTienTra MONEY = 100000;
--    --DECLARE @MaPhieu NVARCHAR(10) = 'PTT005';
--    --DECLARE @GhiChu NVARCHAR(100) = N'Thanh toán đợt 1';
--    --DECLARE @NgayTra DATE = GETDATE();

--    -- Thêm phiếu thanh toán
--    INSERT INTO PHIEUTHANHTOAN (MAPTT, MACONGNO, SOTIENTRA, NGAYTRA, GHICHU)
--    VALUES (@MaPhieu, @MaCongNo, @SoTienTra, @NgayTra, @GhiChu);

--    -- Cập nhật tổng số tiền đã trả trong bảng CONGNO
--    UPDATE CONGNO
--    SET DATHANHTOAN = ISNULL(DATHANHTOAN, 0) + @SoTienTra
--    WHERE MACONGNO = @MaCongNo;

--    -- Cập nhật trạng thái công nợ
--    UPDATE CONGNO
--    SET TRANGTHAI = CASE 
--                        WHEN DATHANHTOAN >= SOTIENPHAITRA THEN N'Đã thanh toán'
--                        ELSE N'Còn nợ'
--                    END
--    WHERE MACONGNO = @MaCongNo;

--    COMMIT TRANSACTION ThanhToanCongNo;
--    PRINT N'Thanh toán công nợ và lập phiếu thanh toán thành công.';
--END TRY
--BEGIN CATCH
--    ROLLBACK TRANSACTION ThanhToanCongNo;
--    PRINT N'Lỗi khi thanh toán công nợ. Giao dịch đã rollback.';
--END CATCH;
use QL_SIEUTHIMINI_TIEMTAPHOA
select * from PHIEUTHANHTOAN

--biển transaction thành procedure để tái sử dụng nhiều lần
CREATE PROCEDURE sp_ThanhToanCongNo
    @MaCongNo NVARCHAR(20),
    @SoTienTra MONEY,
    @MaPhieu NVARCHAR(10),
    @GhiChu NVARCHAR(100) = N'',
    @NgayTra DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @NgayTra IS NULL
        SET @NgayTra = GETDATE();

    BEGIN TRY
        BEGIN TRANSACTION ThanhToanCongNo;

        -- Thêm phiếu thanh toán
        INSERT INTO PHIEUTHANHTOAN (MAPTT, MACONGNO, SOTIENTRA, NGAYTRA, GHICHU)
        VALUES (@MaPhieu, @MaCongNo, @SoTienTra, @NgayTra, @GhiChu);

        -- Chỉ cập nhật công nợ hiện có
        UPDATE CONGNO
        SET 
            DATHANHTOAN = ISNULL(DATHANHTOAN, 0) + @SoTienTra,
            TRANGTHAI = CASE 
                            WHEN ISNULL(DATHANHTOAN, 0) + @SoTienTra >= SOTIENPHAITRA 
                            THEN N'Đã thanh toán'
                            ELSE N'Còn nợ'
                        END
        WHERE MACONGNO = @MaCongNo;

        COMMIT TRANSACTION ThanhToanCongNo;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION ThanhToanCongNo;
        THROW;
    END CATCH
END;
GO

PRINT'SCRIPT ĐÃ ĐƯỢC TẠO';
GO

--Procedure thêm tài khoản
CREATE OR ALTER PROCEDURE sp_ThemNhanVien
    @MANV NVARCHAR(20),
    @HOTEN NVARCHAR(100),
    @NGAYSINH DATE,
    @GIOITINH NVARCHAR(3),
    @DIACHI NVARCHAR(40),
    @CHUCVU NVARCHAR(10),
    @SDT VARCHAR(10),
    @EMAIL NVARCHAR(50),
    @PASSWORD NVARCHAR(100),
    @ROLE NVARCHAR(20)   -- 'QuanLy' hoặc 'NhanVien'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRAN;

        DECLARE @MAROLE INT;

        -- Xác định mã vai trò theo ROLE text
        IF @ROLE = 'QuanLy'
            SET @MAROLE = 1;
        ELSE IF @ROLE = 'NhanVien'
            SET @MAROLE = 2;
        ELSE
            THROW 50001, N'Giá trị ROLE không hợp lệ. Chỉ chấp nhận QuanLy hoặc NhanVien.', 1;

        -- Kiểm tra email đã tồn tại chưa
        IF EXISTS (SELECT 1 FROM TAIKHOAN WHERE EMAIL = @EMAIL)
            THROW 50002, N'Email đã tồn tại trong hệ thống.', 1;

        -- Kiểm tra username đã tồn tại chưa
        IF EXISTS (SELECT 1 FROM TAIKHOAN WHERE USERNAME = @MANV)
            THROW 50003, N'Tên đăng nhập đã tồn tại trong hệ thống.', 1;

        -- 1️⃣ Thêm tài khoản (TAIKHOAN)
        INSERT INTO TAIKHOAN (USERNAME, PASSWORD, MAROLE, EMAIL)
        VALUES (@MANV, @PASSWORD, @MAROLE, @EMAIL);

        -- 2️⃣ Thêm nhân viên (NHANVIEN)
        INSERT INTO NHANVIEN (USERNAME, HOTEN, NGAYSINH, GioiTinh, DIACHI, SDT, CHUCVU)
        VALUES (@MANV, @HOTEN, @NGAYSINH, @GIOITINH, @DIACHI, @SDT, @CHUCVU);

        COMMIT TRAN;
        PRINT N'✅ Đã thêm nhân viên và gán quyền thành công.';
    END TRY
    BEGIN CATCH
        ROLLBACK TRAN;
        DECLARE @Err NVARCHAR(4000) = ERROR_MESSAGE();
        PRINT N'❌ Lỗi khi thêm nhân viên: ' + @Err;
        THROW;
    END CATCH
END
GO

--EXEC sp_ThanhToanCongNo 
--    @MaCongNo = 'CN001',
--    @SoTienTra = 150000,
--    @MaPhieu = 'PTT010',
--    @GhiChu = N'Thanh toán đợt 1';

--DROP TRIGGER IF EXISTS TRG_Validate_CongNo;
--GO
--DROP TRIGGER IF EXISTS trg_CapNhatCongNo;
--GO
--DROP TRIGGER IF EXISTS trg_UpdateCongNo;
--GO
--DROP TRIGGER IF EXISTS trg_CongNo_AutoInsert;
--GO
--DROP TRIGGER IF EXISTS trg_AfterNhap_AddCongNo;
--GO

-- Thanh toán 500,000 cho khoản nợ CN002 (500,000)
EXEC sp_ThanhToanCongNo 
    @MaCongNo = 'CN002',
    @SoTienTra = 500000, 
    @MaPhieu = 'PT002', 
    @GhiChu = N'Thanh toán hết',
    @NgayTra = NULL; -- Để mặc định ngày hiện tại


use QL_SIEUTHIMINI_TIEMTAPHOA
