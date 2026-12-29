CREATE DATABASE	QuanLySanBong;
GO

USE QuanLySanBong;
GO

/* 1. TaiKhoan */
CREATE TABLE TaiKhoan (
    MaTK INT IDENTITY(1,1) NOT NULL,
    TenDangNhap VARCHAR(50) NOT NULL,
    MatKhauHash CHAR(64) NOT NULL,
    HoTen NVARCHAR(100) NOT NULL,
    SoDienThoai VARCHAR(15) NOT NULL,
    VaiTro NVARCHAR(30) NOT NULL,
    TrangThai NVARCHAR(30) NOT NULL CONSTRAINT DF_TaiKhoan_TrangThai DEFAULT N'Hoạt động',

    CONSTRAINT PK_TaiKhoan PRIMARY KEY (MaTK),
    CONSTRAINT UQ_TaiKhoan_TenDangNhap UNIQUE (TenDangNhap),
    CONSTRAINT UQ_TaiKhoan_SoDienThoai UNIQUE (SoDienThoai),
    CONSTRAINT CK_TaiKhoan_VaiTro CHECK (VaiTro IN (N'Chủ sân', N'Nhân viên quầy')),
    CONSTRAINT CK_TaiKhoan_TrangThai CHECK (TrangThai IN (N'Hoạt động', N'Khóa'))
);
GO

/* 2. KhachHang */
CREATE TABLE KhachHang (
    MaKH INT IDENTITY(1,1) NOT NULL,
    HoTen NVARCHAR(100) NOT NULL,
    TenDoiBong NVARCHAR(100) NULL,
    SoDienThoai VARCHAR(15) NOT NULL,
    GhiChu NVARCHAR(255) NULL,

    CONSTRAINT PK_KhachHang PRIMARY KEY (MaKH),
    CONSTRAINT UQ_KhachHang_SoDienThoai UNIQUE (SoDienThoai)
);
GO

/* 3. SanBong */
CREATE TABLE SanBong (
    MaSan INT IDENTITY(1,1) NOT NULL,
    TenSan NVARCHAR(100) NOT NULL,
    LoaiSan NVARCHAR(50) NOT NULL CONSTRAINT DF_SanBong_LoaiSan DEFAULT N'Sân 5 người',
    TrangThai NVARCHAR(50) NOT NULL CONSTRAINT DF_SanBong_TrangThai DEFAULT N'Hoạt động',
    GhiChu NVARCHAR(255) NULL,

    CONSTRAINT PK_SanBong PRIMARY KEY (MaSan),
    CONSTRAINT UQ_SanBong_TenSan UNIQUE (TenSan),
    CONSTRAINT CK_SanBong_TrangThai CHECK (TrangThai IN (N'Hoạt động', N'Bảo trì'))
);
GO

/* 4. KhungGio */
CREATE TABLE KhungGio (
    MaKhungGio INT IDENTITY(1,1) NOT NULL,
    TenKhungGio NVARCHAR(50) NOT NULL,
    GioBatDau TIME NOT NULL,
    GioKetThuc TIME NOT NULL,

    CONSTRAINT PK_KhungGio PRIMARY KEY (MaKhungGio),
    CONSTRAINT UQ_KhungGio_TenKhungGio UNIQUE (TenKhungGio),
    CONSTRAINT CK_KhungGio_Gio CHECK (GioKetThuc > GioBatDau)
);
GO

/* 5. BangGia */
CREATE TABLE BangGia (
    MaBangGia INT IDENTITY(1,1) NOT NULL,
    MaKhungGio INT NOT NULL,
    LoaiNgay NVARCHAR(30) NOT NULL,
    DonGia DECIMAL(12,0) NOT NULL,

    CONSTRAINT PK_BangGia PRIMARY KEY (MaBangGia),
    CONSTRAINT FK_BangGia_KhungGio FOREIGN KEY (MaKhungGio) REFERENCES KhungGio(MaKhungGio),
    CONSTRAINT UQ_BangGia_CaLoaiNgay UNIQUE (MaKhungGio, LoaiNgay),
    CONSTRAINT CK_BangGia_LoaiNgay CHECK (LoaiNgay IN (N'Ngày thường', N'Cuối tuần')),
    CONSTRAINT CK_BangGia_DonGia CHECK (DonGia > 0)
);
GO

/* 6. PhieuDat (Master) */
CREATE TABLE PhieuDat (
    MaPhieuDat INT IDENTITY(1,1) NOT NULL,
    MaKH INT NOT NULL,
    MaTK INT NOT NULL,
    LoaiDat NVARCHAR(30) NOT NULL,
    NgayLap DATETIME NOT NULL CONSTRAINT DF_PhieuDat_NgayLap DEFAULT GETDATE(),
    TienCoc DECIMAL(12,0) NOT NULL CONSTRAINT DF_PhieuDat_TienCoc DEFAULT 0,
    TrangThai NVARCHAR(30) NOT NULL CONSTRAINT DF_PhieuDat_TrangThai DEFAULT N'Đang hiệu lực',

    CONSTRAINT PK_PhieuDat PRIMARY KEY (MaPhieuDat),
    CONSTRAINT FK_PhieuDat_KhachHang FOREIGN KEY (MaKH) REFERENCES KhachHang(MaKH),
    CONSTRAINT FK_PhieuDat_TaiKhoan FOREIGN KEY (MaTK) REFERENCES TaiKhoan(MaTK),
    CONSTRAINT CK_PhieuDat_LoaiDat CHECK (LoaiDat IN (N'Đặt lẻ', N'Đặt cố định')),
    CONSTRAINT CK_PhieuDat_TienCoc CHECK (TienCoc >= 0),
    CONSTRAINT CK_PhieuDat_TrangThai CHECK (TrangThai IN (N'Đang hiệu lực', N'Đã hủy'))
);
GO

/* 7. ChiTietDat (Detail) */
CREATE TABLE ChiTietDat (
    MaCTD INT IDENTITY(1,1) NOT NULL,
    MaPhieuDat INT NOT NULL,
    MaSan INT NOT NULL,
    MaKhungGio INT NOT NULL,
    NgayDa DATE NOT NULL,
    DonGia DECIMAL(12,0) NOT NULL,
    TrangThaiBuoi NVARCHAR(30) NOT NULL CONSTRAINT DF_ChiTietDat_TrangThaiBuoi DEFAULT N'Đã đặt',

    CONSTRAINT PK_ChiTietDat PRIMARY KEY (MaCTD),
    CONSTRAINT FK_ChiTietDat_PhieuDat FOREIGN KEY (MaPhieuDat) REFERENCES PhieuDat(MaPhieuDat),
    CONSTRAINT FK_ChiTietDat_SanBong FOREIGN KEY (MaSan) REFERENCES SanBong(MaSan),
    CONSTRAINT FK_ChiTietDat_KhungGio FOREIGN KEY (MaKhungGio) REFERENCES KhungGio(MaKhungGio),
    CONSTRAINT CK_ChiTietDat_DonGia CHECK (DonGia > 0),
    CONSTRAINT CK_ChiTietDat_TrangThaiBuoi CHECK (TrangThaiBuoi IN (N'Đã đặt', N'Đã đá', N'Đã hủy'))
);
GO

/* Loc : chan trung san - ca - ngay voi cac buoi chua huy */
CREATE UNIQUE INDEX UQ_ChiTietDat_ChongTrungLich
ON ChiTietDat (MaSan, MaKhungGio, NgayDa)
WHERE TrangThaiBuoi <> N'Đã hủy';
GO

/* 8. HoaDon */
CREATE TABLE HoaDon (
    MaHoaDon INT IDENTITY(1,1) NOT NULL,
    MaCTD INT NOT NULL,
    MaTK INT NOT NULL,
    NgayThanhToan DATETIME NOT NULL CONSTRAINT DF_HoaDon_NgayThanhToan DEFAULT GETDATE(),
    TienCocTru DECIMAL(12,0) NOT NULL CONSTRAINT DF_HoaDon_TienCocTru DEFAULT 0,
    PhuongThucTT NVARCHAR(50) NOT NULL,

    CONSTRAINT PK_HoaDon PRIMARY KEY (MaHoaDon),
    CONSTRAINT FK_HoaDon_ChiTietDat FOREIGN KEY (MaCTD) REFERENCES ChiTietDat(MaCTD),
    CONSTRAINT UQ_HoaDon_MaCTD UNIQUE (MaCTD),
    CONSTRAINT FK_HoaDon_TaiKhoan FOREIGN KEY (MaTK) REFERENCES TaiKhoan(MaTK),
    CONSTRAINT CK_HoaDon_TienCocTru CHECK (TienCocTru >= 0),
    CONSTRAINT CK_HoaDon_PhuongThucTT CHECK (PhuongThucTT IN (N'Tiền mặt', N'Chuyển khoản'))
);
GO