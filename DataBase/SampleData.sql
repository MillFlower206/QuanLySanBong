USE QuanLySanBong;
GO

/* 1. TaiKhoan: 1 chu san, 2 nhan vien (1 tai khoan khoa) */
INSERT INTO TaiKhoan (TenDangNhap, MatKhauHash, HoTen, SoDienThoai, VaiTro, TrangThai) VALUES
('chusan', '01012000', N'Nguyễn Văn Chủ', '0901000001', N'Chủ sân', N'Hoạt động'),
('nv01',   '15052002', N'Trần Thị Lan',   '0901000002', N'Nhân viên quầy', N'Hoạt động'),
('nv02',   '20102001', N'Lê Văn Cũ',      '0901000003', N'Nhân viên quầy', N'Khóa');
GO

/* 2. SanBong: 5 san (1 san Bao tri) */
INSERT INTO SanBong (TenSan, LoaiSan, TrangThai, GhiChu) VALUES
(N'Sân 1', N'Sân 5 người', N'Hoạt động', NULL),
(N'Sân 2', N'Sân 5 người', N'Hoạt động', NULL),
(N'Sân 3', N'Sân 7 người', N'Hoạt động', NULL),
(N'Sân 4', N'Sân 7 người', N'Hoạt động', NULL),
(N'Sân 5', N'Sân 5 người', N'Bảo trì',   N'Đang thay cỏ nhân tạo');
GO

/* 3. KhungGio: 6 ca */
INSERT INTO KhungGio (TenKhungGio, GioBatDau, GioKetThuc) VALUES
(N'Ca 1', '06:00', '07:30'),
(N'Ca 2', '07:30', '09:00'),
(N'Ca 3', '15:00', '16:30'),
(N'Ca 4', '16:30', '18:00'),
(N'Ca 5', '18:00', '19:30'),
(N'Ca 6', '19:30', '21:00');
GO

/* 4. BangGia: 6 ca x 2 loai ngay */
INSERT INTO BangGia (MaKhungGio, LoaiNgay, DonGia) VALUES
(1, N'Ngày thường', 200000), (1, N'Cuối tuần', 250000),
(2, N'Ngày thường', 200000), (2, N'Cuối tuần', 250000),
(3, N'Ngày thường', 250000), (3, N'Cuối tuần', 300000),
(4, N'Ngày thường', 300000), (4, N'Cuối tuần', 350000),
(5, N'Ngày thường', 350000), (5, N'Cuối tuần', 400000),
(6, N'Ngày thường', 300000), (6, N'Cuối tuần', 350000);
GO

/* 5. KhachHang: 8 khach */
INSERT INTO KhachHang (HoTen, TenDoiBong, SoDienThoai) VALUES
(N'Nguyễn Đức Mạnh',   N'FC LTMT1',     '0912000001'),
(N'Triệu Đình Hòa',    N'FC Đêm Khuya', '0912000002'),
(N'Đinh Văn Hiệp',     N'FC Sáng Sớm',  '0912000003'),
(N'Nguyễn Tuấn Phong', N'FC Gió Đông',  '0912000004'),
(N'Phạm Minh Quân',    NULL,            '0912000005'),
(N'Hoàng Anh Tuấn',    N'FC Thủ Đô',    '0912000006'),
(N'Vũ Quốc Bảo',       NULL,            '0912000007'),
(N'Đỗ Thành Nam',      N'FC Sinh Viên', '0912000008');
GO

/* 6. PhieuDat & ChiTietDat */
DECLARE @Today DATE = CAST(GETDATE() AS DATE);
DECLARE @P1 INT, @P2 INT, @P3 INT;

/* Phieu 1: Đat co dinh 4 buoi (coc 500.000đ đe test tru coc dan) */
EXEC usp_PhieuDat_Them @MaKH = 1, @MaTK = 2, @LoaiDat = N'Đặt cố định', @TienCoc = 500000, @MaPhieuDat = @P1 OUTPUT;
EXEC usp_ChiTietDat_Them @P1, 1, 4, @Today;
EXEC usp_ChiTietDat_Them @P1, 1, 4, @Today + 7;
EXEC usp_ChiTietDat_Them @P1, 1, 4, @Today + 14;
EXEC usp_ChiTietDat_Them @P1, 1, 4, @Today + 21;

/* Xac nhan buoi đau da va thanh toan */
DECLARE @CTD1 INT = (SELECT TOP 1 MaCTD FROM ChiTietDat WHERE MaPhieuDat = @P1 ORDER BY NgayDa);
EXEC usp_ChiTietDat_XacNhanDaDa @CTD1;
EXEC usp_HoaDon_ThanhToan @CTD1, 2, N'Chuyển khoản';

/* Phieu 2: Dat le hom nay, da nhung chua thanh toan (no) */
EXEC usp_PhieuDat_Them @MaKH = 2, @MaTK = 2, @LoaiDat = N'Đặt lẻ', @TienCoc = 0, @MaPhieuDat = @P2 OUTPUT;
EXEC usp_ChiTietDat_Them @P2, 2, 3, @Today;
DECLARE @CTD2 INT = (SELECT TOP 1 MaCTD FROM ChiTietDat WHERE MaPhieuDat = @P2);
EXEC usp_ChiTietDat_XacNhanDaDa @CTD2;

/* Phieu 3: Dat le roi huy buoi */
EXEC usp_PhieuDat_Them @MaKH = 3, @MaTK = 2, @LoaiDat = N'Đặt lẻ', @TienCoc = 0, @MaPhieuDat = @P3 OUTPUT;
EXEC usp_ChiTietDat_Them @P3, 3, 5, @Today + 1;
DECLARE @CTD3 INT = (SELECT TOP 1 MaCTD FROM ChiTietDat WHERE MaPhieuDat = @P3);
EXEC usp_ChiTietDat_Huy @CTD3;
GO