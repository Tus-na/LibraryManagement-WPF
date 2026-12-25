-- =====================================================================
-- LibraryManagementDB - Hệ thống Quản lý Thư viện (SQL Server)
-- =====================================================================

IF DB_ID(N'LibraryManagementDB') IS NULL
BEGIN
    CREATE DATABASE LibraryManagementDB;
END
GO

USE LibraryManagementDB;
GO

-- ==========================================
-- 1. NHÓM TÀI KHOẢN
-- ==========================================
CREATE TABLE NGUOIDUNG (
    MaNguoiDung INT IDENTITY(1,1) NOT NULL,
    TenDangNhap VARCHAR(50) NOT NULL,
    MatKhauHash VARCHAR(255) NOT NULL,
    HoTen NVARCHAR(100) NOT NULL,
    Email VARCHAR(100) NULL,
    SoDienThoai VARCHAR(15) NULL,
    VaiTro NVARCHAR(30) NOT NULL, -- Admin, ThuThu
    TrangThai BIT NOT NULL CONSTRAINT DF_NGUOIDUNG_TrangThai DEFAULT (1), -- 1: Hoạt động, 0: Khóa
    NgayTao DATETIME NOT NULL CONSTRAINT DF_NGUOIDUNG_NgayTao DEFAULT (GETDATE()),

    CONSTRAINT PK_NGUOIDUNG PRIMARY KEY (MaNguoiDung),
    CONSTRAINT UQ_NGUOIDUNG_TenDangNhap UNIQUE (TenDangNhap),
    CONSTRAINT CK_NGUOIDUNG_VaiTro CHECK (VaiTro IN (N'Admin', N'ThuThu'))
);
GO

-- ==========================================
-- 2. NHÓM KHO SÁCH
-- ==========================================
CREATE TABLE THELOAI (
    MaTheLoai INT IDENTITY(1,1) NOT NULL,
    TenTheLoai NVARCHAR(100) NOT NULL,
    MoTa NVARCHAR(255) NULL,

    CONSTRAINT PK_THELOAI PRIMARY KEY (MaTheLoai),
    CONSTRAINT UQ_THELOAI_TenTheLoai UNIQUE (TenTheLoai)
);
GO

CREATE TABLE NXB (
    MaNXB INT IDENTITY(1,1) NOT NULL,
    TenNXB NVARCHAR(150) NOT NULL,
    DiaChi NVARCHAR(255) NULL,
    SoDienThoai VARCHAR(15) NULL,

    CONSTRAINT PK_NXB PRIMARY KEY (MaNXB),
    CONSTRAINT UQ_NXB_TenNXB UNIQUE (TenNXB)
);
GO

CREATE TABLE TACGIA (
    MaTacGia INT IDENTITY(1,1) NOT NULL,
    TenTacGia NVARCHAR(100) NOT NULL,
    TieuSu NVARCHAR(500) NULL,

    CONSTRAINT PK_TACGIA PRIMARY KEY (MaTacGia)
);
GO

CREATE TABLE SACH (
    MaSach INT IDENTITY(1,1) NOT NULL,
    ISBN VARCHAR(20) NULL,
    TenSach NVARCHAR(255) NOT NULL,
    NamXuatBan INT NULL,
    GiaBia DECIMAL(12,2) NOT NULL CONSTRAINT DF_SACH_GiaBia DEFAULT (0),
    SoLuongTong INT NOT NULL CONSTRAINT DF_SACH_SoLuongTong DEFAULT (0), -- Tổng số lượng theo đầu sách
    SoLuongCon INT NOT NULL CONSTRAINT DF_SACH_SoLuongCon DEFAULT (0),   -- Số lượng còn lại trong kho
    ViTriKe NVARCHAR(50) NULL,
    HinhAnh NVARCHAR(255) NULL,
    MaTheLoai INT NOT NULL,
    MaNXB INT NOT NULL,

    CONSTRAINT PK_SACH PRIMARY KEY (MaSach),
    CONSTRAINT FK_SACH_THELOAI FOREIGN KEY (MaTheLoai) REFERENCES THELOAI(MaTheLoai),
    CONSTRAINT FK_SACH_NXB FOREIGN KEY (MaNXB) REFERENCES NXB(MaNXB),
    CONSTRAINT CK_SACH_GiaBia CHECK (GiaBia >= 0),
    CONSTRAINT CK_SACH_SoLuongTong CHECK (SoLuongTong >= 0),
    CONSTRAINT CK_SACH_SoLuongCon CHECK (SoLuongCon >= 0 AND SoLuongCon <= SoLuongTong)
);
GO

-- Cho phép nhiều sách chưa có ISBN (NULL), nhưng các ISBN khác NULL phải duy nhất
CREATE UNIQUE INDEX UX_SACH_ISBN
ON SACH(ISBN)
WHERE ISBN IS NOT NULL;
GO

-- Một cuốn sách có thể có nhiều tác giả
CREATE TABLE SACH_TACGIA (
    MaSach INT NOT NULL,
    MaTacGia INT NOT NULL,

    CONSTRAINT PK_SACH_TACGIA PRIMARY KEY (MaSach, MaTacGia),
    CONSTRAINT FK_SACH_TACGIA_SACH FOREIGN KEY (MaSach) REFERENCES SACH(MaSach),
    CONSTRAINT FK_SACH_TACGIA_TACGIA FOREIGN KEY (MaTacGia) REFERENCES TACGIA(MaTacGia)
);
GO

-- ==========================================
-- 3. NHÓM ĐỘC GIẢ
-- ==========================================
CREATE TABLE DOCGIA (
    MaDocGia INT IDENTITY(1,1) NOT NULL,
    HoTen NVARCHAR(100) NOT NULL,
    NgaySinh DATE NULL,
    GioiTinh NVARCHAR(10) NULL,
    CCCD VARCHAR(20) NULL,
    SoDienThoai VARCHAR(15) NULL,
    Email VARCHAR(100) NULL,
    DiaChi NVARCHAR(255) NULL,

    CONSTRAINT PK_DOCGIA PRIMARY KEY (MaDocGia)
);
GO

-- Cho phép nhiều độc giả chưa cập nhật CCCD (NULL), nhưng các CCCD khác NULL phải duy nhất
CREATE UNIQUE INDEX UX_DOCGIA_CCCD
ON DOCGIA(CCCD)
WHERE CCCD IS NOT NULL;
GO

CREATE TABLE THETHUVIEN (
    MaThe VARCHAR(30) NOT NULL,
    MaDocGia INT NOT NULL,
    NgayCap DATE NOT NULL CONSTRAINT DF_THETHUVIEN_NgayCap DEFAULT (CAST(GETDATE() AS DATE)),
    NgayHetHan DATE NOT NULL,
    TrangThai NVARCHAR(20) NOT NULL CONSTRAINT DF_THETHUVIEN_TrangThai DEFAULT (N'HoatDong'), -- HoatDong, Khoa, HetHan

    CONSTRAINT PK_THETHUVIEN PRIMARY KEY (MaThe),
    CONSTRAINT UQ_THETHUVIEN_MaDocGia UNIQUE (MaDocGia),
    CONSTRAINT FK_THETHUVIEN_DOCGIA FOREIGN KEY (MaDocGia) REFERENCES DOCGIA(MaDocGia),
    CONSTRAINT CK_THETHUVIEN_NgayHetHan CHECK (NgayHetHan >= NgayCap),
    CONSTRAINT CK_THETHUVIEN_TrangThai CHECK (TrangThai IN (N'HoatDong', N'Khoa', N'HetHan'))
);
GO

-- ==========================================
-- 4. NHÓM MƯỢN / TRẢ
-- ==========================================
CREATE TABLE PHIEUMUON (
    MaPhieuMuon INT IDENTITY(1,1) NOT NULL,
    MaThe VARCHAR(30) NOT NULL,
    MaNguoiDung INT NOT NULL, -- Người lập phiếu
    NgayMuon DATETIME NOT NULL CONSTRAINT DF_PHIEUMUON_NgayMuon DEFAULT (GETDATE()),
    HanTra DATE NOT NULL,
    TrangThai NVARCHAR(20) NOT NULL CONSTRAINT DF_PHIEUMUON_TrangThai DEFAULT (N'DangMuon'), -- DangMuon, DaTra, QuaHan
    GhiChu NVARCHAR(255) NULL,

    CONSTRAINT PK_PHIEUMUON PRIMARY KEY (MaPhieuMuon),
    CONSTRAINT FK_PHIEUMUON_THETHUVIEN FOREIGN KEY (MaThe) REFERENCES THETHUVIEN(MaThe),
    CONSTRAINT FK_PHIEUMUON_NGUOIDUNG FOREIGN KEY (MaNguoiDung) REFERENCES NGUOIDUNG(MaNguoiDung),
    CONSTRAINT CK_PHIEUMUON_TrangThai CHECK (TrangThai IN (N'DangMuon', N'DaTra', N'QuaHan'))
);
GO

-- Hỗ trợ trả lẻ từng đầu sách theo TrangThai và NgayTraThucTe
CREATE TABLE CHITIET_PHIEUMUON (
    MaPhieuMuon INT NOT NULL,
    MaSach INT NOT NULL,
    NgayTraThucTe DATETIME NULL, -- NULL nếu chưa trả
    TrangThai NVARCHAR(20) NOT NULL CONSTRAINT DF_CHITIET_PHIEUMUON_TrangThai DEFAULT (N'DangMuon'), -- DangMuon, DaTra, HuHong, Mat

    CONSTRAINT PK_CHITIET_PHIEUMUON PRIMARY KEY (MaPhieuMuon, MaSach),
    CONSTRAINT FK_CHITIET_PHIEUMUON_PHIEUMUON FOREIGN KEY (MaPhieuMuon) REFERENCES PHIEUMUON(MaPhieuMuon),
    CONSTRAINT FK_CHITIET_PHIEUMUON_SACH FOREIGN KEY (MaSach) REFERENCES SACH(MaSach),
    CONSTRAINT CK_CHITIET_PHIEUMUON_TrangThai CHECK (TrangThai IN (N'DangMuon', N'DaTra', N'HuHong', N'Mat'))
);
GO

-- ==========================================
-- 5. NHÓM TIỀN PHẠT
-- ==========================================
CREATE TABLE PHIEUPHAT (
    MaPhieuPhat INT IDENTITY(1,1) NOT NULL,
    MaPhieuMuon INT NOT NULL,
    MaSach INT NOT NULL,
    MaNguoiDung INT NOT NULL, -- Người xử lý phạt
    LyDo NVARCHAR(30) NOT NULL, -- TraTre, HuHong, MatSach
    SoTienPhat DECIMAL(12,2) NOT NULL CONSTRAINT DF_PHIEUPHAT_SoTienPhat DEFAULT (0),
    NgayLap DATETIME NOT NULL CONSTRAINT DF_PHIEUPHAT_NgayLap DEFAULT (GETDATE()),
    DaThanhToan BIT NOT NULL CONSTRAINT DF_PHIEUPHAT_DaThanhToan DEFAULT (0), -- 1: Đã đóng, 0: Chưa đóng

    CONSTRAINT PK_PHIEUPHAT PRIMARY KEY (MaPhieuPhat),
    CONSTRAINT FK_PHIEUPHAT_NGUOIDUNG FOREIGN KEY (MaNguoiDung) REFERENCES NGUOIDUNG(MaNguoiDung),
    CONSTRAINT FK_PHIEUPHAT_CHITIET_PHIEUMUON FOREIGN KEY (MaPhieuMuon, MaSach)
        REFERENCES CHITIET_PHIEUMUON(MaPhieuMuon, MaSach),
    CONSTRAINT CK_PHIEUPHAT_LyDo CHECK (LyDo IN (N'TraTre', N'HuHong', N'MatSach')),
    CONSTRAINT CK_PHIEUPHAT_SoTienPhat CHECK (SoTienPhat >= 0)
);
GO
