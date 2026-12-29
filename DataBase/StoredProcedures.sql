USE QuanLySanBong;
GO
/* N1: Danh muc */
/* SanBong */
CREATE OR ALTER PROCEDURE usp_SanBong_DanhSach
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaSan, TenSan, LoaiSan, TrangThai, GhiChu
    FROM SanBong
    ORDER BY MaSan;
END;
GO

CREATE OR ALTER PROCEDURE usp_SanBong_Them
    @TenSan NVARCHAR(100),
    @LoaiSan NVARCHAR(50) = N'Sân 5 người',
    @GhiChu NVARCHAR(255) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM SanBong WHERE TenSan = @TenSan)
    BEGIN
        RAISERROR(N'Tên sân đã tồn tại.', 16, 1);
        RETURN;
    END;

    INSERT INTO SanBong (TenSan, LoaiSan, TrangThai, GhiChu)
    VALUES (@TenSan, @LoaiSan, N'Hoạt động', @GhiChu);
END;
GO

CREATE OR ALTER PROCEDURE usp_SanBong_Sua
    @MaSan INT,
    @TenSan NVARCHAR(100),
    @LoaiSan NVARCHAR(50),
    @GhiChu NVARCHAR(255) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM SanBong WHERE MaSan = @MaSan)
    BEGIN
        RAISERROR(N'Không tìm thấy sân bóng.', 16, 1);
        RETURN;
    END;

    IF EXISTS (SELECT 1 FROM SanBong WHERE TenSan = @TenSan AND MaSan <> @MaSan)
    BEGIN
        RAISERROR(N'Tên sân đã tồn tại.', 16, 1);
        RETURN;
    END;

    UPDATE SanBong
    SET TenSan = @TenSan, LoaiSan = @LoaiSan, GhiChu = @GhiChu
    WHERE MaSan = @MaSan;
END;
GO

CREATE OR ALTER PROCEDURE usp_SanBong_Xoa
    @MaSan INT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM ChiTietDat WHERE MaSan = @MaSan)
    BEGIN
        RAISERROR(N'Không thể xóa sân đã có lịch đặt.', 16, 1);
        RETURN;
    END;

    DELETE FROM SanBong WHERE MaSan = @MaSan;
END;
GO

CREATE OR ALTER PROCEDURE usp_SanBong_DoiTrangThai
    @MaSan INT,
    @TrangThaiMoi NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    IF @TrangThaiMoi NOT IN (N'Hoạt động', N'Bảo trì')
    BEGIN
        RAISERROR(N'Trạng thái sân không hợp lệ.', 16, 1);
        RETURN;
    END;

    IF @TrangThaiMoi = N'Bảo trì' AND EXISTS (
        SELECT 1
        FROM ChiTietDat
        WHERE MaSan = @MaSan
          AND TrangThaiBuoi = N'Đã đặt'
          AND NgayDa >= CAST(GETDATE() AS DATE)
    )
    BEGIN
        RAISERROR(N'Không thể chuyển sang Bảo trì vì sân còn buổi Đã đặt từ hôm nay trở đi.', 16, 1);
        RETURN;
    END;

    UPDATE SanBong
    SET TrangThai = @TrangThaiMoi
    WHERE MaSan = @MaSan;
END;
GO

/* KhungGio */
CREATE OR ALTER PROCEDURE usp_KhungGio_DanhSach
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaKhungGio, TenKhungGio, GioBatDau, GioKetThuc
    FROM KhungGio
    ORDER BY GioBatDau;
END;
GO

CREATE OR ALTER PROCEDURE usp_KhungGio_Sua
    @MaKhungGio INT,
    @TenKhungGio NVARCHAR(50),
    @GioBatDau TIME,
    @GioKetThuc TIME
AS
BEGIN
    SET NOCOUNT ON;
    IF @GioKetThuc <= @GioBatDau
    BEGIN
        RAISERROR(N'Giờ kết thúc phải sau giờ bắt đầu.', 16, 1);
        RETURN;
    END;

    IF EXISTS (SELECT 1 FROM ChiTietDat WHERE MaKhungGio = @MaKhungGio)
       AND EXISTS (SELECT 1 FROM KhungGio WHERE MaKhungGio = @MaKhungGio AND (GioBatDau <> @GioBatDau OR GioKetThuc <> @GioKetThuc))
    BEGIN
        RAISERROR(N'Ca đá đã có buổi đặt, không thể sửa giờ.', 16, 1);
        RETURN;
    END;

    UPDATE KhungGio
    SET TenKhungGio = @TenKhungGio, GioBatDau = @GioBatDau, GioKetThuc = @GioKetThuc
    WHERE MaKhungGio = @MaKhungGio;
END;
GO

/* BangGia */
CREATE OR ALTER PROCEDURE usp_BangGia_DanhSach
AS
BEGIN
    SET NOCOUNT ON;
    SELECT bg.MaBangGia, bg.MaKhungGio, kg.TenKhungGio, bg.LoaiNgay, bg.DonGia
    FROM BangGia bg
    JOIN KhungGio kg ON bg.MaKhungGio = kg.MaKhungGio
    ORDER BY kg.GioBatDau, bg.LoaiNgay;
END;
GO

CREATE OR ALTER PROCEDURE usp_BangGia_Luu
    @MaKhungGio INT,
    @LoaiNgay NVARCHAR(30),
    @DonGia DECIMAL(12,0)
AS
BEGIN
    SET NOCOUNT ON;
    IF @DonGia <= 0
    BEGIN
        RAISERROR(N'Đơn giá phải lớn hơn 0.', 16, 1);
        RETURN;
    END;

    IF EXISTS (SELECT 1 FROM BangGia WHERE MaKhungGio = @MaKhungGio AND LoaiNgay = @LoaiNgay)
        UPDATE BangGia SET DonGia = @DonGia WHERE MaKhungGio = @MaKhungGio AND LoaiNgay = @LoaiNgay;
    ELSE
        INSERT INTO BangGia (MaKhungGio, LoaiNgay, DonGia) VALUES (@MaKhungGio, @LoaiNgay, @DonGia);
END;
GO

/* N2: User */

CREATE OR ALTER PROCEDURE usp_TaiKhoan_DangNhap
    @TenDangNhap VARCHAR(50),
    @MatKhauHash CHAR(64)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaTK, HoTen, VaiTro
    FROM TaiKhoan
    WHERE TenDangNhap = @TenDangNhap
      AND MatKhauHash = @MatKhauHash
      AND TrangThai = N'Hoạt động';
END;
GO

CREATE OR ALTER PROCEDURE usp_TaiKhoan_DoiMatKhau
    @MaTK INT,
    @MatKhauCuHash CHAR(64),
    @MatKhauMoiHash CHAR(64)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE TaiKhoan
    SET MatKhauHash = @MatKhauMoiHash
    WHERE MaTK = @MaTK AND MatKhauHash = @MatKhauCuHash;

    IF @@ROWCOUNT = 0
        RAISERROR(N'Mật khẩu cũ không đúng.', 16, 1);
END;
GO

/* N3: Dat san va thanh toan */

CREATE OR ALTER PROCEDURE usp_PhieuDat_Them
    @MaKH INT,
    @MaTK INT,
    @LoaiDat NVARCHAR(30),
    @TienCoc DECIMAL(12,0) = 0,
    @MaPhieuDat INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    IF @LoaiDat NOT IN (N'Đặt lẻ', N'Đặt cố định')
    BEGIN
        RAISERROR(N'Loại đặt không hợp lệ.', 16, 1);
        RETURN;
    END;

    IF @TienCoc < 0
    BEGIN
        RAISERROR(N'Tiền cọc không được âm.', 16, 1);
        RETURN;
    END;

    INSERT INTO PhieuDat (MaKH, MaTK, LoaiDat, TienCoc, TrangThai)
    VALUES (@MaKH, @MaTK, @LoaiDat, @TienCoc, N'Đang hiệu lực');

    SET @MaPhieuDat = SCOPE_IDENTITY();
END;
GO

CREATE OR ALTER PROCEDURE usp_ChiTietDat_Them
    @MaPhieuDat INT,
    @MaSan INT,
    @MaKhungGio INT,
    @NgayDa DATE
AS
BEGIN
    SET NOCOUNT ON;

    IF @NgayDa < CAST(GETDATE() AS DATE)
    BEGIN
        RAISERROR(N'Không thể đặt sân cho ngày đã qua.', 16, 1);
        RETURN;
    END;

    DECLARE @TrangThaiSan NVARCHAR(50), @TenSan NVARCHAR(100), @TenCa NVARCHAR(50);
    SELECT @TrangThaiSan = TrangThai, @TenSan = TenSan FROM SanBong WHERE MaSan = @MaSan;
    IF @TrangThaiSan IS NULL
    BEGIN
        RAISERROR(N'Sân bóng không tồn tại.', 16, 1);
        RETURN;
    END;
    IF @TrangThaiSan <> N'Hoạt động'
    BEGIN
        RAISERROR(N'Sân đang Bảo trì, không thể đặt.', 16, 1);
        RETURN;
    END;

    SELECT @TenCa = TenKhungGio FROM KhungGio WHERE MaKhungGio = @MaKhungGio;
    IF @TenCa IS NULL
    BEGIN
        RAISERROR(N'Khung giờ không tồn tại.', 16, 1);
        RETURN;
    END;

    IF EXISTS (
        SELECT 1 FROM ChiTietDat
        WHERE MaSan = @MaSan
          AND MaKhungGio = @MaKhungGio
          AND NgayDa = @NgayDa
          AND TrangThaiBuoi <> N'Đã hủy'
    )
    BEGIN
        DECLARE @NgayStr VARCHAR(10) = CONVERT(VARCHAR(10), @NgayDa, 103);
        RAISERROR(N'Sân %s ca %s ngày %s đã có người đặt.', 16, 1, @TenSan, @TenCa, @NgayStr);
        RETURN;
    END;

    /* Xac dinh ngay cuoi tuan , khong phu thuoc @@DATEFIRST) */
    DECLARE @Thu INT = (DATEDIFF(DAY, '19000101', @NgayDa) % 7 + 7) % 7; -- 0=T2 ... 5=T7, 6=CN
    DECLARE @LoaiNgay NVARCHAR(30) = CASE WHEN @Thu IN (5, 6) THEN N'Cuối tuần' ELSE N'Ngày thường' END;

    DECLARE @DonGia DECIMAL(12,0);
    SELECT @DonGia = DonGia FROM BangGia WHERE MaKhungGio = @MaKhungGio AND LoaiNgay = @LoaiNgay;

    IF @DonGia IS NULL
    BEGIN
        RAISERROR(N'Chưa cấu hình đơn giá cho ca và loại ngày này.', 16, 1);
        RETURN;
    END;

    INSERT INTO ChiTietDat (MaPhieuDat, MaSan, MaKhungGio, NgayDa, DonGia, TrangThaiBuoi)
    VALUES (@MaPhieuDat, @MaSan, @MaKhungGio, @NgayDa, @DonGia, N'Đã đặt');
END;
GO

CREATE OR ALTER PROCEDURE usp_ChiTietDat_XacNhanDaDa
    @MaCTD INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE ChiTietDat
    SET TrangThaiBuoi = N'Đã đá'
    WHERE MaCTD = @MaCTD
      AND TrangThaiBuoi = N'Đã đặt'
      AND NgayDa <= CAST(GETDATE() AS DATE);

    IF @@ROWCOUNT = 0
        RAISERROR(N'Chỉ xác nhận đã đá cho buổi đang Đã đặt và ngày đá không sau hôm nay.', 16, 1);
END;
GO

CREATE OR ALTER PROCEDURE usp_ChiTietDat_Huy
    @MaCTD INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE ChiTietDat
    SET TrangThaiBuoi = N'Đã hủy'
    WHERE MaCTD = @MaCTD
      AND TrangThaiBuoi = N'Đã đặt';

    IF @@ROWCOUNT = 0
        RAISERROR(N'Chỉ có thể hủy buổi đang ở trạng thái Đã đặt.', 16, 1);
END;
GO

CREATE OR ALTER PROCEDURE usp_PhieuDat_Huy
    @MaPhieuDat INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRAN;

        UPDATE PhieuDat
        SET TrangThai = N'Đã hủy'
        WHERE MaPhieuDat = @MaPhieuDat AND TrangThai = N'Đang hiệu lực';

        IF @@ROWCOUNT = 0
        BEGIN
            RAISERROR(N'Phiếu đặt không tồn tại hoặc đã bị hủy.', 16, 1);
            ROLLBACK TRAN;
            RETURN;
        END;

        UPDATE ChiTietDat
        SET TrangThaiBuoi = N'Đã hủy'
        WHERE MaPhieuDat = @MaPhieuDat AND TrangThaiBuoi = N'Đã đặt';

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;
        THROW;
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE usp_HoaDon_ThanhToan
    @MaCTD INT,
    @MaTK INT,
    @PhuongThucTT NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    IF @PhuongThucTT NOT IN (N'Tiền mặt', N'Chuyển khoản')
    BEGIN
        RAISERROR(N'Phương thức thanh toán không hợp lệ.', 16, 1);
        RETURN;
    END;

    DECLARE @MaPhieuDat INT, @DonGia DECIMAL(12,0), @TrangThaiBuoi NVARCHAR(30);
    SELECT @MaPhieuDat = MaPhieuDat, @DonGia = DonGia, @TrangThaiBuoi = TrangThaiBuoi
    FROM ChiTietDat WHERE MaCTD = @MaCTD;

    IF @TrangThaiBuoi IS NULL
    BEGIN
        RAISERROR(N'Buổi đặt không tồn tại.', 16, 1);
        RETURN;
    END;

    IF @TrangThaiBuoi <> N'Đã đá'
    BEGIN
        RAISERROR(N'Chỉ lập hóa đơn cho buổi đã đá.', 16, 1);
        RETURN;
    END;

    IF EXISTS (SELECT 1 FROM HoaDon WHERE MaCTD = @MaCTD)
    BEGIN
        RAISERROR(N'Buổi này đã được thanh toán.', 16, 1);
        RETURN;
    END;

    /* Tinh coc va tru tien */
    DECLARE @TienCoc DECIMAL(12,0), @DaTru DECIMAL(12,0), @CocConLai DECIMAL(12,0), @TienCocTru DECIMAL(12,0);
    SELECT @TienCoc = TienCoc FROM PhieuDat WHERE MaPhieuDat = @MaPhieuDat;
    SELECT @DaTru = ISNULL(SUM(hd.TienCocTru), 0)
    FROM HoaDon hd
    JOIN ChiTietDat ct ON hd.MaCTD = ct.MaCTD
    WHERE ct.MaPhieuDat = @MaPhieuDat;

    SET @CocConLai = CASE WHEN @TienCoc - @DaTru > 0 THEN @TienCoc - @DaTru ELSE 0 END;
    SET @TienCocTru = CASE WHEN @CocConLai < @DonGia THEN @CocConLai ELSE @DonGia END;

    INSERT INTO HoaDon (MaCTD, MaTK, TienCocTru, PhuongThucTT)
    VALUES (@MaCTD, @MaTK, @TienCocTru, @PhuongThucTT);
END;
GO

/* N4: Tra Cuu */

CREATE OR ALTER PROCEDURE usp_LichSan_TheoNgay
    @Ngay DATE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT s.MaSan, s.TenSan, s.TrangThai AS TrangThaiSan,
           kg.MaKhungGio, kg.TenKhungGio, kg.GioBatDau, kg.GioKetThuc,
           ct.MaCTD, ct.TrangThaiBuoi, kh.HoTen AS TenKhach, kh.SoDienThoai
    FROM SanBong s
    CROSS JOIN KhungGio kg
    LEFT JOIN ChiTietDat ct ON s.MaSan = ct.MaSan AND kg.MaKhungGio = ct.MaKhungGio
                            AND ct.NgayDa = @Ngay AND ct.TrangThaiBuoi <> N'Đã hủy'
    LEFT JOIN PhieuDat pd ON ct.MaPhieuDat = pd.MaPhieuDat
    LEFT JOIN KhachHang kh ON pd.MaKH = kh.MaKH
    ORDER BY s.MaSan, kg.GioBatDau;
END;
GO

CREATE OR ALTER PROCEDURE usp_PhieuDat_TimKiem
    @TuKhoa NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT pd.MaPhieuDat, kh.HoTen, kh.SoDienThoai, pd.LoaiDat, pd.NgayLap, pd.TienCoc,
           ISNULL(SUM(CASE WHEN ct.TrangThaiBuoi <> N'Đã hủy' THEN ct.DonGia ELSE 0 END), 0) AS TongTien,
           CASE
               WHEN pd.TrangThai = N'Đã hủy' THEN N'Đã hủy'
               WHEN SUM(CASE WHEN ct.TrangThaiBuoi = N'Đã đặt' THEN 1 ELSE 0 END) = 0 THEN N'Hoàn thành'
               ELSE N'Đang hiệu lực'
           END AS TrangThaiHienThi
    FROM PhieuDat pd
    JOIN KhachHang kh ON pd.MaKH = kh.MaKH
    LEFT JOIN ChiTietDat ct ON pd.MaPhieuDat = ct.MaPhieuDat
    WHERE @TuKhoa IS NULL OR kh.SoDienThoai LIKE '%' + @TuKhoa + '%' OR kh.HoTen LIKE N'%' + @TuKhoa + '%'
    GROUP BY pd.MaPhieuDat, kh.HoTen, kh.SoDienThoai, pd.LoaiDat, pd.NgayLap, pd.TienCoc, pd.TrangThai
    ORDER BY pd.MaPhieuDat DESC;
END;
GO

CREATE OR ALTER PROCEDURE usp_CongNo_DanhSach
AS
BEGIN
    SET NOCOUNT ON;
    SELECT ct.MaCTD, ct.MaPhieuDat, kh.HoTen, kh.SoDienThoai, s.TenSan, kg.TenKhungGio, ct.NgayDa, ct.DonGia
    FROM ChiTietDat ct
    JOIN PhieuDat pd ON ct.MaPhieuDat = pd.MaPhieuDat
    JOIN KhachHang kh ON pd.MaKH = kh.MaKH
    JOIN SanBong s ON ct.MaSan = s.MaSan
    JOIN KhungGio kg ON ct.MaKhungGio = kg.MaKhungGio
    LEFT JOIN HoaDon hd ON ct.MaCTD = hd.MaCTD
    WHERE ct.TrangThaiBuoi = N'Đã đá' AND hd.MaHoaDon IS NULL
    ORDER BY ct.NgayDa;
END;
GO

CREATE OR ALTER PROCEDURE usp_HoaDon_LayChiTiet
    @MaHoaDon INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT hd.MaHoaDon, hd.NgayThanhToan, hd.PhuongThucTT,
           kh.HoTen AS TenKhach, kh.SoDienThoai, tk.HoTen AS NguoiThu,
           s.TenSan, kg.TenKhungGio, ct.NgayDa,
           ct.DonGia AS TienSan, hd.TienCocTru, (ct.DonGia - hd.TienCocTru) AS SoTienThuThem
    FROM HoaDon hd
    JOIN ChiTietDat ct ON hd.MaCTD = ct.MaCTD
    JOIN PhieuDat pd ON ct.MaPhieuDat = pd.MaPhieuDat
    JOIN KhachHang kh ON pd.MaKH = kh.MaKH
    JOIN SanBong s ON ct.MaSan = s.MaSan
    JOIN KhungGio kg ON ct.MaKhungGio = kg.MaKhungGio
    JOIN TaiKhoan tk ON hd.MaTK = tk.MaTK
    WHERE hd.MaHoaDon = @MaHoaDon;
END;
GO

/* N5: Thong Ke */

CREATE OR ALTER PROCEDURE usp_ThongKe_DoanhThu
    @TuNgay DATE,
    @DenNgay DATE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST(hd.NgayThanhToan AS DATE) AS Ngay, tk.HoTen AS NguoiThu,
           COUNT(hd.MaHoaDon) AS SoHoaDon,
           SUM(ct.DonGia) AS TongTienSan,
           SUM(hd.TienCocTru) AS TongCocTru,
           SUM(ct.DonGia - hd.TienCocTru) AS TongThuThem
    FROM HoaDon hd
    JOIN ChiTietDat ct ON hd.MaCTD = ct.MaCTD
    JOIN TaiKhoan tk ON hd.MaTK = tk.MaTK
    WHERE CAST(hd.NgayThanhToan AS DATE) BETWEEN @TuNgay AND @DenNgay
    GROUP BY CAST(hd.NgayThanhToan AS DATE), tk.HoTen
    ORDER BY Ngay;
END;
GO