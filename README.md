# Airline Ticketing Database (SQL Server)

A relational database for an airline ticket-sales system: customers and passengers, flights, aircraft and seats, tickets (domestic and international), baggage, payments and staff. Built for the **Database Systems** course at the University of Economics and Law (VNU-HCM), semester 2, 2025–2026.

![Entity-relationship diagram](docs/erd.png)

## What it covers

- **12 core tables + 1 reference table** designed from an ER/EER model and normalised to 3NF.
- **Supertype / subtype** for tickets: `VE` → `VE_NOI_DIA` (domestic: national ID, VAT) and `VE_QUOC_TE` (international: passport, visa, exchange rate).
- **Business rules in the data layer**: primary/foreign keys, CHECK and UNIQUE constraints, plus triggers for seat availability, overbooking, seat validity, baggage fees and customer statistics.
- **27 analytical queries** across four levels, from basic filters to subqueries, `ALL`, outer joins and a reporting view.

![Ticket subtypes (EER)](docs/eer-ticket-subtypes.png)

## Repository structure

```
sql/
  01_schema.sql      tables, keys, constraints, indexes
  02_triggers.sql    business-rule triggers
  03_seed_data.sql   fictional sample data (10 flights, 10 tickets, ...)
  04_queries.sql     queries in 4 levels + a view + trigger tests
docs/
  erd.png, eer-ticket-subtypes.png, app-booking-screen.png
```

## How to run

1. Open SQL Server Management Studio (SQL Server 2016 SP1 or later).
2. Run the scripts in order: `01_schema.sql` → `02_triggers.sql` → `03_seed_data.sql` → `04_queries.sql`.
3. Each query in `04_queries.sql` has a comment with the expected result on the sample data.

## Key business rules

| Rule | Where it is enforced |
|---|---|
| Arrival time must be after departure time | `CK_CHUYEN_BAY_ThoiGian` |
| Check-in cannot happen before booking | `CK_VE_Checkin` |
| A seat is held by at most one ticket per flight | unique index `UX_VE_ChuyenBay_Ghe` |
| A seat must exist on the flight's aircraft and match the ticket class | `trg_CheckSeat` |
| Available seats = aircraft capacity − tickets issued; no overbooking | `trg_InitFlightSeats`, `trg_ManageFlightSeats` |
| Carry-on max 7 kg; checked baggage above the class allowance costs 100,000 VND/kg | `trg_CalculateBaggageFee` + `HANG_GHE` |
| A domestic record only for a domestic ticket, and vice versa | `trg_CheckVeNoiDia`, `trg_CheckVeQuocTe` |
| Customer total spend and ticket count stay up to date | `trg_UpdateCustomerStats`, `trg_ManageFlightSeats` |
| Customer tier (Standard / Silver / Gold / Platinum) follows reward points | computed column `Hang_Khach_Hang` |

## Changes after course submission

This repository is a cleaned-up version of the submitted project. Compared with the original scripts:

- Unified table names (the insert script used names with spaces, such as `[KHACH HANG]`, that did not match the schema) and ordered inserts so foreign keys are satisfied.
- Fixed foreign keys: removed a self-referencing key on `VE`, pointed `THANH_TOAN.Ma_ve` to `VE`, and added the missing `VE → HANH_KHACH`, `VE → CHUYEN_BAY` keys.
- Made `Ngay_Checkin` and `So_Ghe` nullable, since both are only known at check-in.
- Added the `HANG_GHE` table and the triggers described in the project report.
- Corrected the sample data so it is internally consistent (seats exist on the aircraft, check-in after booking, passport numbers on international tickets, baggage fees and payment totals follow the rules).
- Removed the hard-coded database file path and duplicate view definitions.

The cleaned scripts were syntax-checked but not re-run on SQL Server after these changes. All sample data is fictional.

## Team

Group 3 — Database Systems, UEL (lecturer: Từ Thị Xuân Hiền)

Phạm Nguyễn Trà My · Vũ Sơn Trúc · Nguyễn Thị Nhã Yên · **Nguyễn Trần Đan Lê** · Lê Uyên Nhi · Diệp Yến Nhi

**My contribution (Nguyễn Trần Đan Lê):** wrote the original set of 20 queries across the four difficulty levels and the setup guide used by the team; prepared this cleaned repository, which extends the query set.

The team also built a PyQt6 desktop app on top of this database (code not included here):

![Booking screen of the PyQt6 app](docs/app-booking-screen.png)
