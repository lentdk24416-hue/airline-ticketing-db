/* =====================================================================
   Airline Ticketing Database (QL_Ban_VMB) — 04. Analytical queries
   Four levels of difficulty, from basic filtering to subqueries and views.
   Expected results refer to the sample data in 03_seed_data.sql.
   ===================================================================== */

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;   -- required for filtered unique indexes
GO
USE QL_Ban_VMB;
GO

/* =====================================================================
   LEVEL 1 — Basic queries (SELECT, WHERE, ORDER BY)
   ===================================================================== */

-- 1.1 List all flights with route and departure time
SELECT Ma_Chuyen_Bay, Ma_san_bay_di, Ma_san_bay_den, Thoi_Gian_Di
FROM   CHUYEN_BAY
ORDER BY Thoi_Gian_Di;

-- 1.2 Customers whose name contains "Nguyễn"            -> KH001, KH008
SELECT Ma_Khach_Hang, Ho_Ten, Email, SDT
FROM   KHACH_HANG
WHERE  Ho_Ten LIKE N'%Nguyễn%';

-- 1.3 Flights departing from Tan Son Nhat (SGN)         -> CB001, CB005, CB007
SELECT Ma_Chuyen_Bay, Ma_san_bay_di, Thoi_Gian_Di
FROM   CHUYEN_BAY
WHERE  Ma_san_bay_di = 'SGN';

-- 1.4 Economy tickets
SELECT Ma_Ve, Hang_Ghe, Gia_Co_ban
FROM   VE
WHERE  Hang_Ghe = N'Economy';

-- 1.5 Flights that still have seats available
SELECT Ma_Chuyen_Bay, So_Hieu, So_Ghe_Trong
FROM   CHUYEN_BAY
WHERE  So_Ghe_Trong > 0;

-- 1.6 Tickets sorted by base fare, highest first         -> VE005 first (7,000,000)
SELECT Ma_Ve, Loai_Ve, Gia_Co_ban
FROM   VE
ORDER BY Gia_Co_ban DESC;

-- 1.7 Flights departing on 1 June 2026                   -> CB001
SELECT *
FROM   CHUYEN_BAY
WHERE  CAST(Thoi_Gian_Di AS date) = '20260601';

/* =====================================================================
   LEVEL 2 — Grouping and aggregation (COUNT, SUM, AVG, GROUP BY, TOP)
   ===================================================================== */

-- 2.1 Total number of customers                          -> 10
SELECT COUNT(Ma_Khach_Hang) AS Tong_So_Khach_Hang
FROM   KHACH_HANG;

-- 2.2 Number of departing flights per airport            -> HAN and SGN: 3 each
SELECT Ma_san_bay_di, COUNT(Ma_Chuyen_Bay) AS So_Chuyen_Bay
FROM   CHUYEN_BAY
GROUP BY Ma_san_bay_di
ORDER BY So_Chuyen_Bay DESC;

-- 2.3 Total ticket revenue (base fare + taxes and fees)
SELECT SUM(Gia_Co_ban + Thue_Phi) AS Doanh_Thu_Ve
FROM   VE;

-- 2.4 Average base fare of domestic tickets
SELECT AVG(v.Gia_Co_ban) AS Gia_Ve_Noi_Dia_Trung_Binh
FROM   VE v
JOIN   VE_NOI_DIA n ON n.Ma_ve = v.Ma_Ve;

-- 2.5 Average base fare by seat class
SELECT Hang_Ghe, AVG(Gia_Co_ban) AS Gia_Trung_Binh
FROM   VE
GROUP BY Hang_Ghe;

-- 2.6 Amount collected by payment method
SELECT Hinh_thuc_thanh_toan, SUM(So_tien) AS Tong_Tien
FROM   THANH_TOAN
GROUP BY Hinh_thuc_thanh_toan;

-- 2.7 Flight with the most available seats
SELECT TOP 1 WITH TIES Ma_Chuyen_Bay, So_Ghe_Trong
FROM   CHUYEN_BAY
ORDER BY So_Ghe_Trong DESC;

/* =====================================================================
   LEVEL 3 — Joining several tables
   ===================================================================== */

-- 3.1 Ticket details with the booking customer and the passenger
SELECT v.Ma_Ve, kh.Ho_Ten AS Khach_Dat_Ve, hk.Ho_Ten AS Hanh_Khach, v.Ma_Chuyen_Bay, v.So_Ghe
FROM   VE v
JOIN   KHACH_HANG kh ON kh.Ma_Khach_Hang = v.Ma_Khach_Hang
JOIN   HANH_KHACH hk ON hk.Ma_hanh_khach = v.Ma_Hanh_Khach;

-- 3.2 Passenger list of flight CB001                     -> Nguyễn Minh Anh
SELECT hk.Ho_Ten, v.Ma_Chuyen_Bay, v.So_Ghe
FROM   HANH_KHACH hk
JOIN   VE v ON v.Ma_Hanh_Khach = hk.Ma_hanh_khach
WHERE  v.Ma_Chuyen_Bay = 'CB001';

-- 3.3 Aircraft type operating flight CB002               -> A320
SELECT cb.Ma_Chuyen_Bay, mb.Loai_May_Bay
FROM   CHUYEN_BAY cb
JOIN   MAY_BAY mb ON mb.Ma_May_Bay = cb.Ma_May_Bay
WHERE  cb.Ma_Chuyen_Bay = 'CB002';

-- 3.4 Full route of each flight with airport names
SELECT cb.Ma_Chuyen_Bay, di.Ten_san_bay AS San_Bay_Di, den.Ten_san_bay AS San_Bay_Den, cb.Thoi_Gian_Di
FROM   CHUYEN_BAY cb
JOIN   SAN_BAY di  ON di.Ma_san_bay  = cb.Ma_san_bay_di
JOIN   SAN_BAY den ON den.Ma_san_bay = cb.Ma_san_bay_den;

/* =====================================================================
   LEVEL 4 — Advanced: subqueries, ALL, NOT IN, outer joins, views
   ===================================================================== */

-- 4.1 Customers with 3 or more tickets (none in the sample data: each customer holds 1 ticket)
SELECT Ma_Khach_Hang, COUNT(Ma_Ve) AS So_Ve
FROM   VE
GROUP BY Ma_Khach_Hang
HAVING COUNT(Ma_Ve) >= 3;

-- 4.2 Tickets priced above the average base fare         -> VE002, VE005, VE007 (average = 2,825,000)
SELECT Ma_Ve, Ma_Chuyen_Bay, Gia_Co_ban
FROM   VE
WHERE  Gia_Co_ban > (SELECT AVG(Gia_Co_ban) FROM VE);

-- 4.3 Customers who have never booked a ticket           -> none in the sample data
SELECT Ma_Khach_Hang, Ho_Ten
FROM   KHACH_HANG
WHERE  Ma_Khach_Hang NOT IN (SELECT Ma_Khach_Hang FROM VE);

-- 4.4 Tickets without any baggage record                 -> none in the sample data
SELECT v.Ma_Ve
FROM   VE v
LEFT JOIN HANH_LY h ON h.Ma_Ve = v.Ma_Ve
WHERE  h.Ma_Ve IS NULL;

-- 4.5 Flight(s) with the most tickets sold
SELECT Ma_Chuyen_Bay, COUNT(Ma_Ve) AS Tong_Ve
FROM   VE
GROUP BY Ma_Chuyen_Bay
HAVING COUNT(Ma_Ve) >= ALL (SELECT COUNT(Ma_Ve) FROM VE GROUP BY Ma_Chuyen_Bay);

-- 4.6 Customer who spent the most                        -> KH005 (7,500,000)
SELECT Ma_Khach_Hang, SUM(Gia_Co_ban + Thue_Phi) AS Tong_Tien
FROM   VE
GROUP BY Ma_Khach_Hang
HAVING SUM(Gia_Co_ban + Thue_Phi) >= ALL (SELECT SUM(Gia_Co_ban + Thue_Phi) FROM VE GROUP BY Ma_Khach_Hang);

-- 4.7 Busiest airport (departures + arrivals)            -> SGN (7)
SELECT TOP 1 WITH TIES sb.Ma_san_bay, sb.Ten_san_bay, COUNT(cb.Ma_Chuyen_Bay) AS Tong_Luot
FROM   SAN_BAY sb
JOIN   CHUYEN_BAY cb ON sb.Ma_san_bay IN (cb.Ma_san_bay_di, cb.Ma_san_bay_den)
GROUP BY sb.Ma_san_bay, sb.Ten_san_bay
ORDER BY Tong_Luot DESC;

-- 4.8 Passengers who paid an excess-baggage fee          -> VE004, VE009
SELECT v.Ma_Ve, hk.Ho_Ten, v.Hang_Ghe, h.Trong_Luong, h.Phi_Vi_Pham
FROM   HANH_LY h
JOIN   VE v          ON v.Ma_Ve = h.Ma_Ve
JOIN   HANH_KHACH hk ON hk.Ma_hanh_khach = v.Ma_Hanh_Khach
WHERE  h.Phi_Vi_Pham > 0;
GO

-- 4.9 View: monthly ticket revenue for 2025 (by booking date)
CREATE OR ALTER VIEW View_DoanhThu_2025 AS
SELECT MONTH(Ngay_Dat_ve)          AS Thang,
       COUNT(*)                    AS So_Ve_Ban,
       SUM(Gia_Co_ban + Thue_Phi)  AS Tong_Doanh_Thu
FROM   VE
WHERE  YEAR(Ngay_Dat_ve) = 2025
GROUP BY MONTH(Ngay_Dat_ve);
GO

SELECT * FROM View_DoanhThu_2025 ORDER BY Thang;
GO

/* =====================================================================
   Trigger tests (run one at a time; each should raise an error)
   ===================================================================== */
-- Carry-on bag over 7 kg is rejected:
-- INSERT INTO HANH_LY (So_Thu_Tu_Hanh_Ly, Ma_Ve, Loai_Hanh_Ly, Trong_Luong) VALUES (2, 'VE001', N'Hành lý xách tay', 9);

-- Seat that does not exist on the aircraft is rejected:
-- UPDATE VE SET So_Ghe = 'Z99' WHERE Ma_Ve = 'VE001';

-- Domestic detail row for an international ticket is rejected:
-- INSERT INTO VE_NOI_DIA VALUES ('VE005', 0.10, '079201234567', N'Cục Cảnh sát QLHC về TTXH', '20350514', 150000);
