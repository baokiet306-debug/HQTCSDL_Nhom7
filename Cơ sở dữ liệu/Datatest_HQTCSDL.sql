use QL_SIEUTHIMINI_TIEMTAPHOA
go
DELETE FROM NHANVIEN;
DELETE FROM TAIKHOAN;
DELETE FROM LOAISANPHAM;
DELETE FROM NHACUNGCAP;
DELETE FROM SANPHAM where MASP = 'SP00011';
DELETE FROM KHACHHANG;
delete from CHITIETHDNHAP
select * from NHANVIEN
select * from TAIKHOAN
select * from EmployeeAudit
SELECT * FROM SANPHAM
select * from CHITIETHDNHAP
select * from KHACHHANG
select * from CHITIETHDBAN
select * from HDBAN
---------------------------------------------------------------------------------------
INSERT INTO TAIKHOAN (Username, Password, Email, MaRole)
VALUES
('admin',     '123',      'admin@store.com', 1),
('nhanvien1', 'abc123',   'nv1@gmail.com',   2),
('nhanvien2', 'qwerty',   'nv2@gmail.com',   2),
('nhanvien3', '12345678', 'nv3@gmail.com',   2),
('nhanvien4', 'password', 'nv4@gmail.com',   2);

INSERT INTO NHANVIEN (Username, Hoten, GioiTinh, Ngaysinh, Diachi, Sdt, Chucvu, Luong)
VALUES
('admin',     N'Nguyễn Hoàng Quản Trị', N'Nam', '1990-05-01', N'123 Lê Lợi',        '0901000011', N'Quản lý', 20000000),
('nhanvien1', N'Lê Thị Ngọc Mai',       N'Nữ',  '1999-09-21', N'45 Trần Hưng Đạo',  '0902223344', N'Bán hàng', 9000000),
('nhanvien2', N'Phạm Quốc Huy',         N'Nam', '1998-03-18', N'66 Võ Thị Sáu',     '0903334455', N'Kho',      8500000),
('nhanvien3', N'Trần Nhựt Minh',        N'Nam', '2000-02-11', N'77 Hai Bà Trưng',   '0904445566', N'Thu ngân', 9500000),
('nhanvien4', N'Huỳnh Mỹ Linh',         N'Nữ',  '2001-07-09', N'12 Nguyễn Văn Cừ',  '0905556677', N'Bán hàng', 9000000);

INSERT INTO TAIKHOAN (Username, Password, Email, MaRole)
VALUES
('baokiet',     '123',      'admin@store.com', 1)

INSERT INTO NHANVIEN (Username, Hoten, GioiTinh, Ngaysinh, Diachi, Sdt, Chucvu, Luong)
VALUES
('baokiet',  N'Nguyễn Hoàng Bảo Kiệt', N'Nam', '1990-05-01', N'123 Lê Lợi',        '0901000011', N'Quản lý', 20000000)


INSERT INTO LOAISANPHAM (MALOAI, TENLOAI) VALUES
('L01', N'Thực Phẩm Khô'),
('L02', N'Nước Giải Khát'),
('L03', N'Hóa Mỹ Phẩm'),
('L04', N'Đồ Dùng Gia Đình'),
('L05', N'Dược Phẩm'),
('L06', N'Đồ Điện Tử'),
('L07', N'Thời Trang'),
('L08', N'Văn Phòng Phẩm'),
('L09', N'Thực Phẩm Đông Lạnh'),
('L10', N'Rau Củ Quả');
GO
INSERT INTO NHACUNGCAP (MANCC, TENNCC, DIACHI, SDT, EMAIL) VALUES
('NCC001', N'Công ty Thực phẩm X', N'100 Đinh Tiên Hoàng', '0901112233', 'thucphamx@mail.com'),
('NCC002', N'Công ty Đồ uống Y', N'200 Đồng Khởi', '0902223344', 'douongy@mail.com'),
('NCC003', N'Hóa Mỹ Phẩm Z', N'300 Nam Kỳ Khởi Nghĩa', '0903334455', 'hoamyphamz@mail.com'),
('NCC004', N'Nông Sản Sạch A', N'400 Pasteur', '0904445566', 'nongsanA@mail.com'),
('NCC005', N'Thiết Bị Điện B', N'500 Lý Tự Trọng', '0905556677', 'thietbidienB@mail.com'),
('NCC006', N'Công ty Bao Bì C', N'600 Lê Duẩn', '0906667788', 'baobic@mail.com'),
('NCC007', N'Dược Phẩm D', N'700 Sương Nguyệt Ánh', '0907778899', 'duocphamd@mail.com'),
('NCC008', N'Công ty May Mặc E', N'800 Bến Vân Đồn', '0908889900', 'maymacke@mail.com'),
('NCC009', N'Văn Phòng Phẩm F', N'900 Tôn Đức Thắng', '0909990011', 'vppf@mail.com'),
('NCC010', N'Công ty Nước Giải Khát G', N'1000 Võ Văn Kiệt', '0900001122', 'nuocgiaikhatg@mail.com');
GO
INSERT INTO SANPHAM (MALOAI, MASP, TENSP, NSX, HSD, DVT, GIABAN, SOLUONG, MANCC, GHICHU) VALUES
('L01', 'SP001', N'Mì Gói Tôm Chua Cay', '2025-11-01', '2026-05-01', N'Gói', 5000.00, 500, 'NCC001', N'Thùng 30 gói'),
('L02', 'SP002', N'Coca Cola Lon 330ml', '2025-10-15', '2026-04-15', 'Lon', 10000.00, 300, 'NCC002', N'Thùng 24 lon'),
('L03', 'SP003', N'Dầu Gội X-Men', '2025-09-20', '2027-09-20', 'Chai', 85000.00, 150, 'NCC003', N'Chai 650ml'),
('L04', 'SP004', N'Nước Rửa Chén Mỹ Hảo', '2025-08-10', '2027-08-10', 'Chai', 25000.00, 200, 'NCC003', N'Can 4kg'),
('L10', 'SP005', N'Cà Chua Đà Lạt', '2025-11-28', '2025-12-10', 'Kg', 30000.00, 100, 'NCC004', N'Hàng tươi'),
('L01', 'SP006', N'Gạo Tẻ Thơm', '2025-10-01', '2026-04-01', 'Kg', 20000.00, 800, 'NCC001', N'Bao 10kg'),
('L02', 'SP007', N'Nước Suối Lavie 500ml', '2025-11-05', '2027-11-05', 'Chai', 6000.00, 1000, 'NCC010', N'Thùng 24 chai'),
('L05', 'SP008', N'Khẩu Trang Y Tế 4 Lớp', '2025-11-15', '2028-11-15', 'Hộp', 50000.00, 400, 'NCC007', N'Hộp 50 cái'),
('L08', 'SP009', N'Giấy A4 Double A', '2025-10-10', NULL, 'Ram', 75000.00, 50, 'NCC009', N'Định lượng 70gsm'),
('L09', 'SP010', N'Thịt Bò Úc Đông Lạnh', '2025-11-25', '2026-05-25', 'Kg', 250000.00, 50, 'NCC001', N'Thịt thăn');
GO
INSERT INTO KHACHHANG (MAKH, LOAIKH, HOTEN, NGAYSINH, SDT, GioiTinh, DIACHI, DIEMTICHLUY) VALUES
('KH001', N'Le', N'Nguyễn Thị M', '1999-02-15', '0908123456', N'Nữ', N'Quận 1, TP HCM', 150),
('KH002', N'DaiLy', N'Trần Văn N', '1985-05-20', '0918234567', 'Nam', N'Thủ Đức, TP HCM', 500),
('KH003', N'Le', N'Lê Thị P', '1990-11-10', '0988345678', N'Nữ', N'Quận 7, TP HCM', 50),
('KH004', N'DaiLy', N'Phạm Văn Q', '1978-01-01', '0978456789', 'Nam', N'Bình Thạnh, TP HCM', 1200),
('KH005', N'Le', N'Huỳnh Thị R', '1993-08-28', '0968567890', N'Nữ', N'Quận 3, TP HCM', 0),
('KH006', N'Le', N'Đỗ Văn S', '1996-03-12', '0938678901', 'Nam', N'Quận 10, TP HCM', 200),
('KH007', N'DaiLy', N'Bùi Thị T', '1982-12-05', '0909789012', N'Nữ', N'Biên Hòa, Đồng Nai', 750),
('KH008', N'Le', N'Cao Văn U', '1991-07-07', '0919890123', 'Nam', N'Quận 2, TP HCM', 30),
('KH009', N'Le', N'Dương Thị V', '1994-04-04', '0988901234', N'Nữ', N'Quận 5, TP HCM', 100),
('KH010', N'DaiLy', N'Võ Văn W', '1975-06-25', '0977012345', 'Nam', N'Long An', 900);
GO