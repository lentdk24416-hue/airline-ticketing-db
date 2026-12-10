/* =====================================================================
   Airline Ticketing Database (QL_Ban_VMB) — 01. Schema
   Target: Microsoft SQL Server 2016 SP1+ (uses CREATE OR ALTER)
   Run order: 01_schema.sql -> 02_triggers.sql -> 03_seed_data.sql -> 04_queries.sql
   ===================================================================== */

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;   -- required for filtered unique indexes
GO

IF DB_ID(N'QL_Ban_VMB') IS NULL
    CREATE DATABASE QL_Ban_VMB;
GO
USE QL_Ban_VMB;
GO

/* ---------- Reference tables ---------- */

CREATE TABLE SAN_BAY (
    Ma_san_bay           varchar(20)   NOT NULL CONSTRAINT PK_SAN_BAY PRIMARY KEY,
    Ten_san_bay          nvarchar(150) NOT NULL,
    Ma_IATA              char(3)       NOT NULL CONSTRAINT UQ_SAN_BAY_IATA UNIQUE,
    Thanh_Pho            nvarchar(100) NOT NULL,
    Quoc_Gia             nvarchar(100) NOT NULL,
    Mui_Gio              nvarchar(50)  NOT NULL,
    Loai_San_Bay         nvarchar(50)  NOT NULL,
    Trang_Thai_Hoat_Dong nvarchar(30)  NOT NULL
);

CREATE TABLE MAY_BAY (
    Ma_May_Bay           varchar(20)   NOT NULL CONSTRAINT PK_MAY_BAY PRIMARY KEY,
    So_Dang_Ki           varchar(20)   NOT NULL CONSTRAINT UQ_MAY_BAY_SoDangKi UNIQUE,
    Loai_May_Bay         nvarchar(100) NOT NULL,
    Hang_San_Xuat        nvarchar(100) NOT NULL,
    Tong_So_Ghe          int           NOT NULL CONSTRAINT CK_MAY_BAY_TongSoGhe CHECK (Tong_So_Ghe > 0),
    Trang_Thai_Hoat_Dong nvarchar(30)  NOT NULL
);

-- Seat class: free baggage allowance and excess-baggage price per kg
CREATE TABLE HANG_GHE (
    Ten_Hang_Ghe      nvarchar(30)  NOT NULL CONSTRAINT PK_HANG_GHE PRIMARY KEY,
    Han_Muc_Mien_Phi  decimal(5,2)  NOT NULL,   -- kg of checked baggage included
    Don_Gia_Vuot_Kg   decimal(18,2) NOT NULL,   -- VND per excess kg
    CONSTRAINT CK_HANG_GHE_Ten CHECK (Ten_Hang_Ghe IN (N'Economy', N'Premium Economy', N'Business', N'First Class'))
);

CREATE TABLE GHE_NGOI (
    So_Ghe         varchar(10)  NOT NULL,
    Ma_May_Bay     varchar(20)  NOT NULL,
    Hang_Ghe       nvarchar(30) NOT NULL,
    Cot_Ghe        char(1)      NOT NULL,
    Hang_So        int          NOT NULL,
    Cau_Hinh_Ghe   nvarchar(50) NULL,
    Trang_Thai_Ghe nvarchar(30) NOT NULL,
    CONSTRAINT PK_GHE_NGOI PRIMARY KEY (So_Ghe, Ma_May_Bay),
    CONSTRAINT FK_GHE_NGOI_MAY_BAY  FOREIGN KEY (Ma_May_Bay) REFERENCES MAY_BAY (Ma_May_Bay),
    CONSTRAINT FK_GHE_NGOI_HANG_GHE FOREIGN KEY (Hang_Ghe)   REFERENCES HANG_GHE (Ten_Hang_Ghe)
);

CREATE TABLE CHUYEN_BAY (
    Ma_Chuyen_Bay  varchar(20)  NOT NULL CONSTRAINT PK_CHUYEN_BAY PRIMARY KEY,
    So_Hieu        varchar(20)  NOT NULL,
    Ma_san_bay_di  varchar(20)  NOT NULL,
    Ma_san_bay_den varchar(20)  NOT NULL,
    Thoi_Gian_Di   datetime     NOT NULL,
    Thoi_Gian_Den  datetime     NOT NULL,
    Ma_May_Bay     varchar(20)  NOT NULL,
    Trang_Thai     nvarchar(30) NOT NULL,
    So_Ghe_Trong   int          NOT NULL CONSTRAINT DF_CHUYEN_BAY_SoGheTrong DEFAULT (0),  -- maintained by triggers
    CONSTRAINT FK_CHUYEN_BAY_MAY_BAY FOREIGN KEY (Ma_May_Bay)     REFERENCES MAY_BAY (Ma_May_Bay),
    CONSTRAINT FK_CHUYEN_BAY_SB_DI   FOREIGN KEY (Ma_san_bay_di)  REFERENCES SAN_BAY (Ma_san_bay),
    CONSTRAINT FK_CHUYEN_BAY_SB_DEN  FOREIGN KEY (Ma_san_bay_den) REFERENCES SAN_BAY (Ma_san_bay),
    CONSTRAINT CK_CHUYEN_BAY_ThoiGian CHECK (Thoi_Gian_Den > Thoi_Gian_Di),
    CONSTRAINT CK_CHUYEN_BAY_SanBay   CHECK (Ma_san_bay_di <> Ma_san_bay_den)
);

/* ---------- People ---------- */

CREATE TABLE HANH_KHACH (                       -- the person who flies
    Ma_hanh_khach      varchar(20)   NOT NULL CONSTRAINT PK_HANH_KHACH PRIMARY KEY,
    Ho_Ten             nvarchar(100) NOT NULL,
    Ngay_Sinh          date          NOT NULL,
    Gioi_Tinh          nvarchar(10)  NOT NULL,
    CCCD_hoac_Ho_Chieu varchar(20)   NOT NULL CONSTRAINT UQ_HANH_KHACH_GiayTo UNIQUE,
    Quoc_Tich          nvarchar(50)  NOT NULL,
    Email              varchar(100)  NOT NULL CONSTRAINT UQ_HANH_KHACH_Email UNIQUE,
    Dia_Chi            nvarchar(200) NULL
);

CREATE TABLE KHACH_HANG (                       -- the account that books and pays
    Ma_Khach_Hang   varchar(20)   NOT NULL CONSTRAINT PK_KHACH_HANG PRIMARY KEY,
    Ho_Ten          nvarchar(100) NOT NULL,
    Email           varchar(100)  NULL,
    SDT             varchar(15)   NULL,
    Ngay_Sinh       date          NOT NULL,
    Gioi_Tinh       nvarchar(10)  NOT NULL,
    Quoc_Tich       nvarchar(50)  NOT NULL,
    So_Ho_Chieu     varchar(20)   NULL,
    Han_Ho_Chieu    date          NULL,
    So_Can_Cuoc     varchar(20)   NULL,         -- NULL for foreign customers
    Trang_Thai_TK   nvarchar(30)  NOT NULL,
    Ngay_Dang_Ki    date          NOT NULL,
    Diem_Thuong     int           NOT NULL CONSTRAINT DF_KHACH_HANG_Diem DEFAULT (0),
    Hang_Khach_Hang AS (CASE WHEN Diem_Thuong >= 100000 THEN N'Platinum'
                             WHEN Diem_Thuong >= 50000  THEN N'Gold'
                             WHEN Diem_Thuong >= 10000  THEN N'Silver'
                             ELSE N'Standard' END),          -- derived tier
    Dia_Chi         nvarchar(200) NULL,
    Tong_Ve_Da_Dat  int           NOT NULL CONSTRAINT DF_KHACH_HANG_TongVe DEFAULT (0),     -- maintained by triggers
    Tong_Chi_Tieu   decimal(18,2) NOT NULL CONSTRAINT DF_KHACH_HANG_ChiTieu DEFAULT (0)     -- maintained by triggers
);
-- UNIQUE but allowing many NULLs (a plain UNIQUE constraint allows only one NULL in SQL Server)
CREATE UNIQUE INDEX UX_KHACH_HANG_Email ON KHACH_HANG (Email)       WHERE Email IS NOT NULL;
CREATE UNIQUE INDEX UX_KHACH_HANG_SDT   ON KHACH_HANG (SDT)         WHERE SDT IS NOT NULL;
CREATE UNIQUE INDEX UX_KHACH_HANG_CCCD  ON KHACH_HANG (So_Can_Cuoc) WHERE So_Can_Cuoc IS NOT NULL;

CREATE TABLE NHAN_VIEN (
    Ma_NV     varchar(10)   NOT NULL CONSTRAINT PK_NHAN_VIEN PRIMARY KEY,
    Ho_ten    nvarchar(100) NOT NULL,
    Ngay_Sinh date          NOT NULL,
    Chuc_vu   nvarchar(50)  NOT NULL,
    SDT       varchar(15)   NOT NULL CONSTRAINT UQ_NHAN_VIEN_SDT UNIQUE,
    Email     nvarchar(100) NOT NULL CONSTRAINT UQ_NHAN_VIEN_Email UNIQUE
);

/* ---------- Tickets (supertype / subtypes) ---------- */

CREATE TABLE VE (
    Ma_Ve          varchar(20)   NOT NULL CONSTRAINT PK_VE PRIMARY KEY,
    Loai_Ve        nvarchar(20)  NOT NULL,
    Hang_Ghe       nvarchar(30)  NOT NULL,
    Gia_Co_ban     decimal(18,2) NOT NULL,
    Thue_Phi       decimal(18,2) NOT NULL,
    Ngay_Dat_ve    datetime      NOT NULL,
    Ngay_Checkin   datetime      NULL,          -- NULL until the passenger checks in
    Ma_Khach_Hang  varchar(20)   NOT NULL,
    Ma_Hanh_Khach  varchar(20)   NOT NULL,
    Ma_Chuyen_Bay  varchar(20)   NOT NULL,
    So_Ghe         varchar(10)   NULL,          -- assigned at check-in
    CONSTRAINT FK_VE_KHACH_HANG FOREIGN KEY (Ma_Khach_Hang) REFERENCES KHACH_HANG (Ma_Khach_Hang),
    CONSTRAINT FK_VE_HANH_KHACH FOREIGN KEY (Ma_Hanh_Khach) REFERENCES HANH_KHACH (Ma_hanh_khach),
    CONSTRAINT FK_VE_CHUYEN_BAY FOREIGN KEY (Ma_Chuyen_Bay) REFERENCES CHUYEN_BAY (Ma_Chuyen_Bay),
    CONSTRAINT FK_VE_HANG_GHE   FOREIGN KEY (Hang_Ghe)      REFERENCES HANG_GHE (Ten_Hang_Ghe),
    CONSTRAINT CK_VE_LoaiVe   CHECK (Loai_Ve IN (N'Nội địa', N'Quốc tế')),
    CONSTRAINT CK_VE_GiaCoBan CHECK (Gia_Co_ban > 0),
    CONSTRAINT CK_VE_ThuePhi  CHECK (Thue_Phi >= 0),
    CONSTRAINT CK_VE_Checkin  CHECK (Ngay_Checkin IS NULL OR Ngay_Checkin >= Ngay_Dat_ve)
);
-- One seat can be held by only one ticket on the same flight
CREATE UNIQUE INDEX UX_VE_ChuyenBay_Ghe ON VE (Ma_Chuyen_Bay, So_Ghe) WHERE So_Ghe IS NOT NULL;

CREATE TABLE VE_NOI_DIA (
    Ma_ve               varchar(20)   NOT NULL CONSTRAINT PK_VE_NOI_DIA PRIMARY KEY,
    Thue_VAT_noi_dia    decimal(5,3)  NOT NULL,
    So_CCCD             varchar(12)   NOT NULL,
    Noi_cap             nvarchar(100) NOT NULL,
    Ngay_het_han_CCCD   date          NOT NULL,
    Phi_dich_vu_san_bay decimal(10,2) NOT NULL,
    CONSTRAINT FK_VE_NOI_DIA_VE FOREIGN KEY (Ma_ve) REFERENCES VE (Ma_Ve) ON DELETE CASCADE
);

CREATE TABLE VE_QUOC_TE (
    Ma_ve                   varchar(20)   NOT NULL CONSTRAINT PK_VE_QUOC_TE PRIMARY KEY,
    So_ho_chieu             varchar(20)   NOT NULL,
    Ngay_het_han_ho_chieu   date          NOT NULL,
    Quoc_gia_cap            nvarchar(100) NOT NULL,
    Thong_tin_visa          nvarchar(200) NOT NULL,
    Phi_an_ninh_quoc_te     decimal(18,2) NOT NULL,
    Loai_tien_te_thanh_toan varchar(10)   NOT NULL,
    Ty_gia_ap_dung          decimal(18,4) NOT NULL,
    CONSTRAINT FK_VE_QUOC_TE_VE FOREIGN KEY (Ma_ve) REFERENCES VE (Ma_Ve) ON DELETE CASCADE
);

/* ---------- Baggage and payment ---------- */

CREATE TABLE HANH_LY (                          -- weak entity: identified through its ticket
    So_Thu_Tu_Hanh_Ly int           NOT NULL,
    Ma_Ve             varchar(20)   NOT NULL,
    Loai_Hanh_Ly      nvarchar(50)  NOT NULL,
    Trong_Luong       decimal(5,2)  NOT NULL,
    Phi_Vi_Pham       decimal(18,2) NOT NULL CONSTRAINT DF_HANH_LY_Phi DEFAULT (0),   -- calculated by trigger
    CONSTRAINT PK_HANH_LY PRIMARY KEY (Ma_Ve, So_Thu_Tu_Hanh_Ly),
    CONSTRAINT FK_HANH_LY_VE FOREIGN KEY (Ma_Ve) REFERENCES VE (Ma_Ve) ON DELETE CASCADE,
    CONSTRAINT CK_HANH_LY_TrongLuong CHECK (Trong_Luong > 0),
    CONSTRAINT CK_HANH_LY_Loai CHECK (Loai_Hanh_Ly IN (N'Hành lý ký gửi', N'Hành lý xách tay'))
);

CREATE TABLE THANH_TOAN (
    Ma_giao_dich         varchar(20)   NOT NULL CONSTRAINT PK_THANH_TOAN PRIMARY KEY,
    Ma_ve                varchar(20)   NOT NULL CONSTRAINT UQ_THANH_TOAN_Ve UNIQUE,   -- one successful payment per ticket
    Hinh_thuc_thanh_toan nvarchar(50)  NOT NULL,
    Ngay_thanh_toan      datetime      NOT NULL,
    So_tien              decimal(18,2) NOT NULL CONSTRAINT CK_THANH_TOAN_SoTien CHECK (So_tien > 0),
    Trang_thai           nvarchar(30)  NOT NULL,
    Ma_NV                varchar(10)   NOT NULL,
    CONSTRAINT FK_THANH_TOAN_VE        FOREIGN KEY (Ma_ve) REFERENCES VE (Ma_Ve),
    CONSTRAINT FK_THANH_TOAN_NHAN_VIEN FOREIGN KEY (Ma_NV) REFERENCES NHAN_VIEN (Ma_NV)
);
GO
