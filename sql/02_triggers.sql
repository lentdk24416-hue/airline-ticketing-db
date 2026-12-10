/* =====================================================================
   Airline Ticketing Database (QL_Ban_VMB) — 02. Triggers
   Business rules enforced at the data layer.
   ===================================================================== */

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;   -- required for filtered unique indexes
GO
USE QL_Ban_VMB;
GO

/* ---------------------------------------------------------------------
   1. Initialise available seats when a flight is created
      So_Ghe_Trong = aircraft capacity - tickets already issued
   --------------------------------------------------------------------- */
CREATE OR ALTER TRIGGER trg_InitFlightSeats
ON CHUYEN_BAY
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(Ma_May_Bay)
        UPDATE cb
        SET    So_Ghe_Trong = mb.Tong_So_Ghe
                            - (SELECT COUNT(*) FROM VE v WHERE v.Ma_Chuyen_Bay = cb.Ma_Chuyen_Bay)
        FROM   CHUYEN_BAY cb
        JOIN   inserted i  ON i.Ma_Chuyen_Bay = cb.Ma_Chuyen_Bay
        JOIN   MAY_BAY  mb ON mb.Ma_May_Bay   = cb.Ma_May_Bay;
END;
GO

/* ---------------------------------------------------------------------
   2. Keep available seats in sync when tickets are issued, cancelled
      or moved to another flight; block overbooking.
   --------------------------------------------------------------------- */
CREATE OR ALTER TRIGGER trg_ManageFlightSeats
ON VE
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH Affected AS (
        SELECT Ma_Chuyen_Bay FROM inserted
        UNION
        SELECT Ma_Chuyen_Bay FROM deleted
    )
    UPDATE cb
    SET    So_Ghe_Trong = mb.Tong_So_Ghe
                        - (SELECT COUNT(*) FROM VE v WHERE v.Ma_Chuyen_Bay = cb.Ma_Chuyen_Bay)
    FROM   CHUYEN_BAY cb
    JOIN   Affected a  ON a.Ma_Chuyen_Bay = cb.Ma_Chuyen_Bay
    JOIN   MAY_BAY  mb ON mb.Ma_May_Bay   = cb.Ma_May_Bay;

    IF EXISTS (SELECT 1 FROM CHUYEN_BAY WHERE So_Ghe_Trong < 0)
    BEGIN
        RAISERROR (N'Chuyến bay đã hết chỗ (overbooking).', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END

    -- keep the derived ticket count on the customer up to date
    ;WITH Cust AS (
        SELECT Ma_Khach_Hang FROM inserted
        UNION
        SELECT Ma_Khach_Hang FROM deleted
    )
    UPDATE kh
    SET    Tong_Ve_Da_Dat = (SELECT COUNT(*) FROM VE v WHERE v.Ma_Khach_Hang = kh.Ma_Khach_Hang)
    FROM   KHACH_HANG kh
    JOIN   Cust c ON c.Ma_Khach_Hang = kh.Ma_Khach_Hang;
END;
GO

/* ---------------------------------------------------------------------
   3. A seat must exist on the aircraft operating the flight and must
      match the ticket's seat class.
   --------------------------------------------------------------------- */
CREATE OR ALTER TRIGGER trg_CheckSeat
ON VE
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1
        FROM   inserted i
        JOIN   CHUYEN_BAY cb ON cb.Ma_Chuyen_Bay = i.Ma_Chuyen_Bay
        LEFT JOIN GHE_NGOI g ON g.Ma_May_Bay = cb.Ma_May_Bay AND g.So_Ghe = i.So_Ghe
        WHERE  i.So_Ghe IS NOT NULL
          AND (g.So_Ghe IS NULL OR g.Hang_Ghe <> i.Hang_Ghe)
    )
    BEGIN
        RAISERROR (N'Số ghế không tồn tại trên máy bay của chuyến này hoặc sai hạng ghế.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO

/* ---------------------------------------------------------------------
   4. Ticket subtypes: a domestic record only for a domestic ticket,
      an international record only for an international ticket.
   --------------------------------------------------------------------- */
CREATE OR ALTER TRIGGER trg_CheckVeNoiDia
ON VE_NOI_DIA
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted i JOIN VE v ON v.Ma_Ve = i.Ma_ve WHERE v.Loai_Ve <> N'Nội địa')
    BEGIN
        RAISERROR (N'Mã vé không phải vé nội địa.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO

CREATE OR ALTER TRIGGER trg_CheckVeQuocTe
ON VE_QUOC_TE
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted i JOIN VE v ON v.Ma_Ve = i.Ma_ve WHERE v.Loai_Ve <> N'Quốc tế')
    BEGIN
        RAISERROR (N'Mã vé không phải vé quốc tế.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO

/* ---------------------------------------------------------------------
   5. Baggage: carry-on max 7 kg; checked baggage pays for every kg
      above the free allowance of the ticket's seat class.
   --------------------------------------------------------------------- */
CREATE OR ALTER TRIGGER trg_CalculateBaggageFee
ON HANH_LY
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM inserted WHERE Loai_Hanh_Ly = N'Hành lý xách tay' AND Trong_Luong > 7)
    BEGIN
        RAISERROR (N'Hành lý xách tay không được vượt quá 7 kg, vui lòng chuyển sang ký gửi.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END

    UPDATE hl
    SET    Phi_Vi_Pham = CASE
                             WHEN hl.Loai_Hanh_Ly = N'Hành lý ký gửi' AND hl.Trong_Luong > hg.Han_Muc_Mien_Phi
                             THEN (hl.Trong_Luong - hg.Han_Muc_Mien_Phi) * hg.Don_Gia_Vuot_Kg
                             ELSE 0
                         END
    FROM   HANH_LY hl
    JOIN   inserted i ON i.Ma_Ve = hl.Ma_Ve AND i.So_Thu_Tu_Hanh_Ly = hl.So_Thu_Tu_Hanh_Ly
    JOIN   VE v       ON v.Ma_Ve = hl.Ma_Ve
    JOIN   HANG_GHE hg ON hg.Ten_Hang_Ghe = v.Hang_Ghe;
END;
GO

/* ---------------------------------------------------------------------
   6. Customer statistics: total spend = sum of completed payments.
      Calculated when the data changes, not every time it is read.
   --------------------------------------------------------------------- */
CREATE OR ALTER TRIGGER trg_UpdateCustomerStats
ON THANH_TOAN
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH Cust AS (
        SELECT v.Ma_Khach_Hang FROM inserted i JOIN VE v ON v.Ma_Ve = i.Ma_ve
        UNION
        SELECT v.Ma_Khach_Hang FROM deleted  d JOIN VE v ON v.Ma_Ve = d.Ma_ve
    )
    UPDATE kh
    SET    Tong_Chi_Tieu = ISNULL((
               SELECT SUM(tt.So_tien)
               FROM   THANH_TOAN tt
               JOIN   VE v ON v.Ma_Ve = tt.Ma_ve
               WHERE  v.Ma_Khach_Hang = kh.Ma_Khach_Hang
                 AND  tt.Trang_thai = N'Hoàn tất'), 0)
    FROM   KHACH_HANG kh
    JOIN   Cust c ON c.Ma_Khach_Hang = kh.Ma_Khach_Hang;
END;
GO
