/*
    VehicleRentalDB - date aware vehicle availability

    The two original triggers on dbo.Bookings changed a vehicle's IsAvailable flag the
    moment a booking row was inserted or deleted, without looking at the dates. A booking
    for next month therefore removed the vehicle from today's available list, and a
    returned booking only freed it if the row was deleted.

    This replaces them with three triggers that recompute availability from the calendar:
    a vehicle is unavailable only while an Ongoing booking covers today. An UPDATE
    trigger is included so editing a booking's dates or marking it Completed takes effect
    straight away.

    Safe to run more than once.
*/

IF OBJECT_ID(N'dbo.trg_AfterInsertBooking', N'TR') IS NOT NULL
    DROP TRIGGER [dbo].[trg_AfterInsertBooking];
GO
IF OBJECT_ID(N'dbo.trg_AfterUpdateBooking', N'TR') IS NOT NULL
    DROP TRIGGER [dbo].[trg_AfterUpdateBooking];
GO
IF OBJECT_ID(N'dbo.trg_AfterDeleteBooking', N'TR') IS NOT NULL
    DROP TRIGGER [dbo].[trg_AfterDeleteBooking];
GO

/*  Availability follows the calendar, not the booking row.

    A vehicle is unavailable only while a booking that is still Ongoing covers today.
    A booking for next month no longer removes the vehicle from today's available list,
    and a returned booking frees the vehicle as soon as the booking is marked Completed.
*/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TRIGGER trg_AfterInsertBooking ON dbo.Bookings
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE v
    SET v.IsAvailable = CASE WHEN EXISTS (
            SELECT 1
            FROM dbo.Bookings b
            WHERE b.VehicleID = v.VehicleID
              AND ISNULL(b.Status, N'Ongoing') = N'Ongoing'
              AND CAST(SYSDATETIME() AS date) BETWEEN b.StartDate AND b.EndDate)
        THEN 0 ELSE 1 END
    FROM dbo.Vehicles v
    WHERE v.VehicleID IN (SELECT VehicleID FROM inserted);
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TRIGGER trg_AfterUpdateBooking ON dbo.Bookings
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE v
    SET v.IsAvailable = CASE WHEN EXISTS (
            SELECT 1
            FROM dbo.Bookings b
            WHERE b.VehicleID = v.VehicleID
              AND ISNULL(b.Status, N'Ongoing') = N'Ongoing'
              AND CAST(SYSDATETIME() AS date) BETWEEN b.StartDate AND b.EndDate)
        THEN 0 ELSE 1 END
    FROM dbo.Vehicles v
    WHERE v.VehicleID IN (SELECT VehicleID FROM inserted UNION SELECT VehicleID FROM deleted);
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TRIGGER trg_AfterDeleteBooking ON dbo.Bookings
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE v
    SET v.IsAvailable = CASE WHEN EXISTS (
            SELECT 1
            FROM dbo.Bookings b
            WHERE b.VehicleID = v.VehicleID
              AND ISNULL(b.Status, N'Ongoing') = N'Ongoing'
              AND CAST(SYSDATETIME() AS date) BETWEEN b.StartDate AND b.EndDate)
        THEN 0 ELSE 1 END
    FROM dbo.Vehicles v
    WHERE v.VehicleID IN (SELECT VehicleID FROM deleted);
END
GO
