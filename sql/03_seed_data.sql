/* =====================================================================
   Airline Ticketing Database (QL_Ban_VMB) — 03. Sample data
   Fictional sample data for demonstration only. All names, ID numbers,
   phone numbers and e-mails are made up.
   Derived columns (So_Ghe_Trong, Phi_Vi_Pham, Tong_Ve_Da_Dat, Tong_Chi_Tieu)
   are also filled in by the triggers in 02_triggers.sql; the values below
   already match what the triggers produce, so the script works with or
   without the triggers installed.
   ===================================================================== */

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;   -- required for filtered unique indexes
GO
USE QL_Ban_VMB;
GO

INSERT INTO SAN_BAY (Ma_san_bay, Ten_san_bay, Ma_IATA, Thanh_Pho, Quoc_Gia, Mui_Gio, Loai_San_Bay, Trang_Thai_Hoat_Dong) VALUES
(N'SGN', N'Sân bay Tân Sơn Nhất', N'SGN', N'TP.HCM', N'Việt Nam', N'UTC+7', N'Quốc tế', N'Hoạt động'),
(N'HAN', N'Sân bay Nội Bài', N'HAN', N'Hà Nội', N'Việt Nam', N'UTC+7', N'Quốc tế', N'Hoạt động'),
(N'DAD', N'Sân bay Đà Nẵng', N'DAD', N'Đà Nẵng', N'Việt Nam', N'UTC+7', N'Quốc tế', N'Hoạt động'),
(N'ICN', N'Sân bay Incheon', N'ICN', N'Seoul', N'Hàn Quốc', N'UTC+9', N'Quốc tế', N'Hoạt động'),
(N'NRT', N'Sân bay Narita', N'NRT', N'Tokyo', N'Nhật Bản', N'UTC+9', N'Quốc tế', N'Hoạt động'),
(N'SIN', N'Sân bay Changi', N'SIN', N'Singapore', N'Singapore', N'UTC+8', N'Quốc tế', N'Hoạt động');

INSERT INTO MAY_BAY (Ma_May_Bay, So_Dang_Ki, Loai_May_Bay, Hang_San_Xuat, Tong_So_Ghe, Trang_Thai_Hoat_Dong) VALUES
(N'MB001', N'VN-A101', N'A321', N'Airbus', 180, N'Hoạt động'),
(N'MB002', N'VN-A202', N'A320', N'Airbus', 150, N'Hoạt động'),
(N'MB003', N'VN-B303', N'B737-800', N'Boeing', 189, N'Hoạt động'),
(N'MB004', N'VN-B404', N'B787-9', N'Boeing', 290, N'Hoạt động'),
(N'MB005', N'VN-A505', N'A350-900', N'Airbus', 305, N'Bảo trì');

INSERT INTO HANG_GHE (Ten_Hang_Ghe, Han_Muc_Mien_Phi, Don_Gia_Vuot_Kg) VALUES
(N'Economy', 20, 100000),
(N'Premium Economy', 25, 100000),
(N'Business', 30, 100000),
(N'First Class', 40, 100000);

INSERT INTO GHE_NGOI (So_Ghe, Ma_May_Bay, Hang_Ghe, Cot_Ghe, Hang_So, Cau_Hinh_Ghe, Trang_Thai_Ghe) VALUES
(N'F01', N'MB001', N'First Class', N'A', 1, N'1-2-1', N'Trống'),
(N'F02', N'MB001', N'First Class', N'B', 1, N'1-2-1', N'Trống'),
(N'B01', N'MB001', N'Business', N'A', 2, N'2-2', N'Trống'),
(N'B02', N'MB001', N'Business', N'B', 2, N'2-2', N'Trống'),
(N'P01', N'MB001', N'Premium Economy', N'A', 5, N'2-3-2', N'Trống'),
(N'P02', N'MB001', N'Premium Economy', N'B', 5, N'2-3-2', N'Trống'),
(N'E01', N'MB001', N'Economy', N'A', 10, N'3-3', N'Trống'),
(N'E02', N'MB001', N'Economy', N'B', 10, N'3-3', N'Trống'),
(N'F01', N'MB002', N'First Class', N'A', 1, N'1-2-1', N'Trống'),
(N'F02', N'MB002', N'First Class', N'B', 1, N'1-2-1', N'Trống'),
(N'B01', N'MB002', N'Business', N'A', 2, N'2-2', N'Trống'),
(N'B02', N'MB002', N'Business', N'B', 2, N'2-2', N'Trống'),
(N'P01', N'MB002', N'Premium Economy', N'A', 5, N'2-3-2', N'Trống'),
(N'P02', N'MB002', N'Premium Economy', N'B', 5, N'2-3-2', N'Trống'),
(N'E01', N'MB002', N'Economy', N'A', 10, N'3-3', N'Trống'),
(N'E02', N'MB002', N'Economy', N'B', 10, N'3-3', N'Trống'),
(N'F01', N'MB003', N'First Class', N'A', 1, N'1-2-1', N'Trống'),
(N'F02', N'MB003', N'First Class', N'B', 1, N'1-2-1', N'Trống'),
(N'B01', N'MB003', N'Business', N'A', 2, N'2-2', N'Trống'),
(N'B02', N'MB003', N'Business', N'B', 2, N'2-2', N'Trống'),
(N'P01', N'MB003', N'Premium Economy', N'A', 5, N'2-3-2', N'Trống'),
(N'P02', N'MB003', N'Premium Economy', N'B', 5, N'2-3-2', N'Trống'),
(N'E01', N'MB003', N'Economy', N'A', 10, N'3-3', N'Trống'),
(N'E02', N'MB003', N'Economy', N'B', 10, N'3-3', N'Trống'),
(N'F01', N'MB004', N'First Class', N'A', 1, N'1-2-1', N'Trống'),
(N'F02', N'MB004', N'First Class', N'B', 1, N'1-2-1', N'Trống'),
(N'B01', N'MB004', N'Business', N'A', 2, N'2-2', N'Trống'),
(N'B02', N'MB004', N'Business', N'B', 2, N'2-2', N'Trống'),
(N'P01', N'MB004', N'Premium Economy', N'A', 5, N'2-3-2', N'Trống'),
(N'P02', N'MB004', N'Premium Economy', N'B', 5, N'2-3-2', N'Trống'),
(N'E01', N'MB004', N'Economy', N'A', 10, N'3-3', N'Trống'),
(N'E02', N'MB004', N'Economy', N'B', 10, N'3-3', N'Trống'),
(N'F01', N'MB005', N'First Class', N'A', 1, N'1-2-1', N'Trống'),
(N'F02', N'MB005', N'First Class', N'B', 1, N'1-2-1', N'Trống'),
(N'B01', N'MB005', N'Business', N'A', 2, N'2-2', N'Trống'),
(N'B02', N'MB005', N'Business', N'B', 2, N'2-2', N'Trống'),
(N'P01', N'MB005', N'Premium Economy', N'A', 5, N'2-3-2', N'Trống'),
(N'P02', N'MB005', N'Premium Economy', N'B', 5, N'2-3-2', N'Trống'),
(N'E01', N'MB005', N'Economy', N'A', 10, N'3-3', N'Trống'),
(N'E02', N'MB005', N'Economy', N'B', 10, N'3-3', N'Trống');

INSERT INTO CHUYEN_BAY (Ma_Chuyen_Bay, So_Hieu, Ma_san_bay_di, Ma_san_bay_den, Thoi_Gian_Di, Thoi_Gian_Den, Ma_May_Bay, Trang_Thai, So_Ghe_Trong) VALUES
(N'CB001', N'VN101', N'SGN', N'HAN', '2026-06-01T08:00:00', '2026-06-01T10:00:00', N'MB001', N'Đúng giờ', 179),
(N'CB002', N'VN202', N'HAN', N'DAD', '2026-06-02T09:00:00', '2026-06-02T11:30:00', N'MB002', N'Đúng giờ', 149),
(N'CB003', N'VN303', N'DAD', N'SGN', '2026-06-03T14:00:00', '2026-06-03T15:30:00', N'MB003', N'Trễ', 188),
(N'CB004', N'VN404', N'HAN', N'SGN', '2026-06-04T16:00:00', '2026-06-04T18:00:00', N'MB004', N'Đúng giờ', 289),
(N'CB005', N'VN505', N'SGN', N'ICN', '2026-06-05T23:00:00', '2026-06-06T05:30:00', N'MB001', N'Đúng giờ', 179),
(N'CB006', N'VN606', N'HAN', N'NRT', '2026-06-06T00:30:00', '2026-06-06T07:00:00', N'MB002', N'Đúng giờ', 149),
(N'CB007', N'VN707', N'SGN', N'SIN', '2026-06-07T13:00:00', '2026-06-07T16:00:00', N'MB003', N'Trễ', 188),
(N'CB008', N'VN808', N'ICN', N'SGN', '2026-06-08T16:00:00', '2026-06-08T22:30:00', N'MB004', N'Đúng giờ', 289),
(N'CB009', N'VN909', N'NRT', N'HAN', '2026-06-09T21:00:00', '2026-06-10T03:30:00', N'MB004', N'Đúng giờ', 289),
(N'CB010', N'VN110', N'SIN', N'SGN', '2026-06-10T10:00:00', '2026-06-10T13:00:00', N'MB002', N'Đúng giờ', 149);

INSERT INTO HANH_KHACH (Ma_hanh_khach, Ho_Ten, Ngay_Sinh, Gioi_Tinh, CCCD_hoac_Ho_Chieu, Quoc_Tich, Email, Dia_Chi) VALUES
(N'HK001', N'Nguyễn Minh Anh', '20010514', N'Nữ', N'079201234567', N'Việt Nam', N'minhanh01@gmail.com', N'Dĩ An, Bình Dương'),
(N'HK002', N'Trần Quốc Bảo', '19991122', N'Nam', N'079209876543', N'Việt Nam', N'quocbao99@gmail.com', N'Thủ Đức, TP.HCM'),
(N'HK003', N'Lê Thị Thanh Hương', '20030308', N'Nữ', N'079212345678', N'Việt Nam', N'thanhhuong03@gmail.com', N'Sóc Trăng'),
(N'HK004', N'Phạm Gia Huy', '19980719', N'Nam', N'P1234567', N'Hoa Kỳ', N'gia.huy98@yahoo.com', N'California, USA'),
(N'HK005', N'Võ Hoàng Nam', '20020930', N'Nam', N'079298765432', N'Việt Nam', N'hoangnam02@gmail.com', N'Biên Hòa, Đồng Nai'),
(N'HK006', N'Đặng Thị Mỹ Linh', '20040112', N'Nữ', N'079234567890', N'Việt Nam', N'mylinh04@gmail.com', N'Quận 1, TP.HCM'),
(N'HK007', N'Bùi Thanh Tùng', '19970625', N'Nam', N'C9876543', N'Canada', N'thanhtung97@gmail.com', N'Toronto, Canada'),
(N'HK008', N'Nguyễn Thảo Vy', '20051202', N'Nữ', N'079256789012', N'Việt Nam', N'thaovy05@gmail.com', N'Dĩ An, Bình Dương'),
(N'HK009', N'Hoàng Đức Phúc', '20000417', N'Nam', N'079267890123', N'Việt Nam', N'ducphuc00@gmail.com', N'Cần Thơ'),
(N'HK010', N'Trương Ngọc Ánh', '20010809', N'Nữ', N'B7654321', N'Úc', N'ngocanh01@gmail.com', N'Sydney, Australia');

INSERT INTO KHACH_HANG (Ma_Khach_Hang, Ho_Ten, Email, SDT, Ngay_Sinh, Gioi_Tinh, Quoc_Tich, So_Ho_Chieu, Han_Ho_Chieu, So_Can_Cuoc, Trang_Thai_TK, Ngay_Dang_Ki, Diem_Thuong, Dia_Chi, Tong_Ve_Da_Dat, Tong_Chi_Tieu) VALUES
(N'KH001', N'Nguyễn Minh Anh', N'minhanh@gmail.com', N'0901234567', '20010514', N'Nữ', N'Việt Nam', N'C1023456', '20300514', N'079201234567', N'Hoạt động', '20240110', 12000, N'Dĩ An, Bình Dương', 1, 1650000),
(N'KH002', N'Trần Quốc Bảo', N'quocbao@gmail.com', N'0912345678', '19991122', N'Nam', N'Việt Nam', N'P2345678', '20310620', N'079209876543', N'Hoạt động', '20231205', 35000, N'Thủ Đức, TP.HCM', 1, 4800000),
(N'KH003', N'Lê Thanh Hương', N'huong@gmail.com', N'0923456789', '20030308', N'Nữ', N'Việt Nam', N'P3456789', '20290308', N'079212345678', N'Hoạt động', '20240218', 8000, N'Sóc Trăng', 1, 2700000),
(N'KH004', N'Phạm Gia Huy', N'huy@gmail.com', N'0934567890', '19980719', N'Nam', N'Hoa Kỳ', N'P1234567', '20320719', NULL, N'Hoạt động', '20220901', 120000, N'California, USA', 1, 1750000),
(N'KH005', N'Võ Hoàng Nam', N'nam@gmail.com', N'0945678901', '20020930', N'Nam', N'Việt Nam', N'P5678901', '20310930', N'079298765432', N'Hoạt động', '20240312', 15000, N'Biên Hòa, Đồng Nai', 1, 7500000),
(N'KH006', N'Đặng Mỹ Linh', N'linh@gmail.com', N'0956789012', '20040112', N'Nữ', N'Việt Nam', N'P6789012', '20330112', N'079234567890', N'Tạm khóa', '20231120', 4000, N'Quận 1, TP.HCM', 1, 1420000),
(N'KH007', N'Bùi Thanh Tùng', N'tung@gmail.com', N'0967890123', '19970625', N'Nam', N'Canada', N'C9876543', '20330625', NULL, N'Hoạt động', '20210515', 48000, N'Toronto, Canada', 1, 4500000),
(N'KH008', N'Nguyễn Thảo Vy', N'vy@gmail.com', N'0978901234', '20051202', N'Nữ', N'Việt Nam', N'P8901234', '20341202', N'079256789012', N'Hoạt động', '20240401', 9000, N'Dĩ An, Bình Dương', 1, 1750000),
(N'KH009', N'Hoàng Đức Phúc', N'phuc@gmail.com', N'0989012345', '20000417', N'Nam', N'Việt Nam', N'P9012345', '20300417', N'079267890123', N'Hoạt động', '20220810', 25000, N'Cần Thơ', 1, 3020000),
(N'KH010', N'Trương Ngọc Ánh', N'anh@gmail.com', N'0990123456', '20010809', N'Nữ', N'Úc', N'B7654321', '20310809', NULL, N'Hoạt động', '20230322', 52000, N'Sydney, Australia', 1, 1700000);

INSERT INTO NHAN_VIEN (Ma_NV, Ho_ten, Ngay_Sinh, Chuc_vu, SDT, Email) VALUES
(N'NV001', N'Võ Thanh Tùng', '19870415', N'Quản lý', N'0901111111', N'thanhtung@airline.com'),
(N'NV002', N'Đặng Khánh Vy', '19940922', N'Nhân viên bán vé', N'0902222222', N'khanhvy@airline.com'),
(N'NV003', N'Hồ Gia Huy', '19920130', N'Phi công', N'0903333333', N'giahuy@airline.com'),
(N'NV004', N'Bùi Ngọc Trâm', '19960718', N'Tiếp viên hàng không', N'0904444444', N'ngoctram@airline.com'),
(N'NV005', N'Phan Đức Long', '19851205', N'Phi công', N'0905555555', N'duclong@airline.com'),
(N'NV006', N'Lý Minh Châu', '19930610', N'Nhân viên kỹ thuật', N'0906666666', N'minhchau@airline.com'),
(N'NV007', N'Tô Nhật Nam', '19910214', N'Nhân viên bán vé', N'0907777777', N'nhatnam@airline.com'),
(N'NV008', N'Cao Hữu Phúc', '19891028', N'Nhân viên điều hành bay', N'0908888888', N'huuphuc@airline.com'),
(N'NV009', N'Trịnh Mỹ Linh', '19970309', N'Tiếp viên hàng không', N'0909999999', N'mylinh@airline.com'),
(N'NV010', N'Ngô Anh Khoa', '19900801', N'Nhân viên chăm sóc khách hàng', N'0910000000', N'anhkhoa@airline.com');

INSERT INTO VE (Ma_Ve, Loai_Ve, Hang_Ghe, Gia_Co_ban, Thue_Phi, Ngay_Dat_ve, Ngay_Checkin, Ma_Khach_Hang, Ma_Hanh_Khach, Ma_Chuyen_Bay, So_Ghe) VALUES
(N'VE001', N'Nội địa', N'Economy', 1500000, 150000, '2025-06-01T00:00:00', '2026-06-01T06:00:00', N'KH001', N'HK001', N'CB001', N'E01'),
(N'VE002', N'Nội địa', N'Business', 4500000, 300000, '2025-06-02T00:00:00', '2026-06-02T07:00:00', N'KH002', N'HK002', N'CB002', N'B02'),
(N'VE003', N'Nội địa', N'Premium Economy', 2500000, 200000, '2025-06-03T00:00:00', '2026-06-03T12:00:00', N'KH003', N'HK003', N'CB003', N'P01'),
(N'VE004', N'Nội địa', N'Economy', 1400000, 150000, '2025-06-04T00:00:00', '2026-06-04T14:00:00', N'KH004', N'HK005', N'CB004', N'E01'),
(N'VE005', N'Quốc tế', N'First Class', 7000000, 500000, '2025-06-05T00:00:00', '2026-06-05T21:00:00', N'KH005', N'HK004', N'CB005', N'F01'),
(N'VE006', N'Quốc tế', N'Economy', 1300000, 120000, '2025-06-06T00:00:00', '2026-06-05T22:30:00', N'KH006', N'HK006', N'CB006', N'E01'),
(N'VE007', N'Quốc tế', N'Business', 4200000, 300000, '2025-06-07T00:00:00', '2026-06-07T11:00:00', N'KH007', N'HK007', N'CB007', N'B01'),
(N'VE008', N'Quốc tế', N'Economy', 1600000, 150000, '2025-06-08T00:00:00', '2026-06-08T14:00:00', N'KH008', N'HK008', N'CB008', N'E02'),
(N'VE009', N'Quốc tế', N'Premium Economy', 2700000, 220000, '2025-06-09T00:00:00', '2026-06-09T19:00:00', N'KH009', N'HK009', N'CB009', N'P01'),
(N'VE010', N'Quốc tế', N'Economy', 1550000, 150000, '2025-06-10T00:00:00', '2026-06-10T08:00:00', N'KH010', N'HK010', N'CB010', N'E02');

INSERT INTO VE_NOI_DIA (Ma_ve, Thue_VAT_noi_dia, So_CCCD, Noi_cap, Ngay_het_han_CCCD, Phi_dich_vu_san_bay) VALUES
(N'VE001', 0.1, N'079201234567', N'Cục Cảnh sát QLHC về TTXH', '20350514', 150000),
(N'VE002', 0.1, N'079209876543', N'Cục Cảnh sát QLHC về TTXH', '20341122', 150000),
(N'VE003', 0.1, N'079212345678', N'Cục Cảnh sát QLHC về TTXH', '20360308', 150000),
(N'VE004', 0.1, N'079298765432', N'Cục Cảnh sát QLHC về TTXH', '20330930', 150000);

INSERT INTO VE_QUOC_TE (Ma_ve, So_ho_chieu, Ngay_het_han_ho_chieu, Quoc_gia_cap, Thong_tin_visa, Phi_an_ninh_quoc_te, Loai_tien_te_thanh_toan, Ty_gia_ap_dung) VALUES
(N'VE005', N'P1234567', '20320719', N'Hoa Kỳ', N'K-ETA Hàn Quốc', 50, N'USD', 26000),
(N'VE006', N'P6789012', '20330112', N'Việt Nam', N'Visa Nhật Bản', 60, N'USD', 26000),
(N'VE007', N'C9876543', '20330625', N'Canada', N'Miễn thị thực Singapore', 55, N'USD', 26000),
(N'VE008', N'P8901234', '20341202', N'Việt Nam', N'Không yêu cầu (công dân Việt Nam về nước)', 50, N'USD', 26000),
(N'VE009', N'P9012345', '20300417', N'Việt Nam', N'Không yêu cầu (công dân Việt Nam về nước)', 60, N'USD', 26000),
(N'VE010', N'B7654321', '20310809', N'Úc', N'E-visa Việt Nam', 55, N'USD', 26000);

INSERT INTO HANH_LY (So_Thu_Tu_Hanh_Ly, Ma_Ve, Loai_Hanh_Ly, Trong_Luong, Phi_Vi_Pham) VALUES
(1, N'VE001', N'Hành lý ký gửi', 20, 0),
(1, N'VE002', N'Hành lý ký gửi', 25, 0),
(1, N'VE003', N'Hành lý xách tay', 7, 0),
(1, N'VE004', N'Hành lý ký gửi', 22, 200000),
(1, N'VE005', N'Hành lý ký gửi', 30, 0),
(1, N'VE006', N'Hành lý xách tay', 7, 0),
(1, N'VE007', N'Hành lý ký gửi', 23, 0),
(1, N'VE008', N'Hành lý xách tay', 7, 0),
(1, N'VE009', N'Hành lý ký gửi', 26, 100000),
(1, N'VE010', N'Hành lý ký gửi', 20, 0);

INSERT INTO THANH_TOAN (Ma_giao_dich, Ma_ve, Hinh_thuc_thanh_toan, Ngay_thanh_toan, So_tien, Trang_thai, Ma_NV) VALUES
(N'GD001', N'VE001', N'Thẻ tín dụng', '2025-06-01T09:00:00', 1650000, N'Hoàn tất', N'NV002'),
(N'GD002', N'VE002', N'Chuyển khoản', '2025-06-02T10:15:00', 4800000, N'Hoàn tất', N'NV007'),
(N'GD003', N'VE003', N'Thẻ tín dụng', '2025-06-03T11:20:00', 2700000, N'Hoàn tất', N'NV002'),
(N'GD004', N'VE004', N'Tiền mặt', '2025-06-04T13:30:00', 1750000, N'Hoàn tất', N'NV007'),
(N'GD005', N'VE005', N'Chuyển khoản', '2025-06-05T14:00:00', 7500000, N'Hoàn tất', N'NV002'),
(N'GD006', N'VE006', N'Thẻ tín dụng', '2025-06-06T15:10:00', 1420000, N'Hoàn tất', N'NV007'),
(N'GD007', N'VE007', N'Chuyển khoản', '2025-06-07T16:25:00', 4500000, N'Hoàn tất', N'NV010'),
(N'GD008', N'VE008', N'Thẻ tín dụng', '2025-06-08T17:40:00', 1750000, N'Hoàn tất', N'NV002'),
(N'GD009', N'VE009', N'Chuyển khoản', '2025-06-09T18:00:00', 3020000, N'Hoàn tất', N'NV007'),
(N'GD010', N'VE010', N'Tiền mặt', '2025-06-10T19:15:00', 1700000, N'Hoàn tất', N'NV010');

GO
