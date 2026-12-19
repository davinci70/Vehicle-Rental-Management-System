/*
    VehicleRentalDB - indexes

    Adds the indexes the application's queries rely on: the sign-in lookup by
    username, the payment lookups by booking and by date, and the lists that join
    bookings and maintenance records to their vehicle or customer.

    Every statement is guarded, so the script is safe to run more than once and
    skips anything that does not exist in the selected database.
*/

IF COL_LENGTH('dbo.Users', 'Username') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Users_Username' AND object_id = OBJECT_ID(N'dbo.Users'))
BEGIN
    CREATE INDEX IX_Users_Username ON dbo.Users (Username);
    PRINT 'Created IX_Users_Username.';
END
ELSE
    PRINT 'Skipped IX_Users_Username.';

IF COL_LENGTH('dbo.Payments', 'BookingID') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Payments_BookingID' AND object_id = OBJECT_ID(N'dbo.Payments'))
BEGIN
    CREATE INDEX IX_Payments_BookingID ON dbo.Payments (BookingID);
    PRINT 'Created IX_Payments_BookingID.';
END
ELSE
    PRINT 'Skipped IX_Payments_BookingID.';

IF COL_LENGTH('dbo.Payments', 'PaymentDate') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Payments_PaymentDate' AND object_id = OBJECT_ID(N'dbo.Payments'))
BEGIN
    CREATE INDEX IX_Payments_PaymentDate ON dbo.Payments (PaymentDate);
    PRINT 'Created IX_Payments_PaymentDate.';
END
ELSE
    PRINT 'Skipped IX_Payments_PaymentDate.';

IF COL_LENGTH('dbo.Bookings', 'VehicleID') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Bookings_VehicleID' AND object_id = OBJECT_ID(N'dbo.Bookings'))
BEGIN
    CREATE INDEX IX_Bookings_VehicleID ON dbo.Bookings (VehicleID);
    PRINT 'Created IX_Bookings_VehicleID.';
END
ELSE
    PRINT 'Skipped IX_Bookings_VehicleID.';

IF COL_LENGTH('dbo.Bookings', 'CustomerID') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Bookings_CustomerID' AND object_id = OBJECT_ID(N'dbo.Bookings'))
BEGIN
    CREATE INDEX IX_Bookings_CustomerID ON dbo.Bookings (CustomerID);
    PRINT 'Created IX_Bookings_CustomerID.';
END
ELSE
    PRINT 'Skipped IX_Bookings_CustomerID.';

IF COL_LENGTH('dbo.Maintenances', 'VehicleID') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Maintenances_VehicleID' AND object_id = OBJECT_ID(N'dbo.Maintenances'))
BEGIN
    CREATE INDEX IX_Maintenances_VehicleID ON dbo.Maintenances (VehicleID);
    PRINT 'Created IX_Maintenances_VehicleID.';
END
ELSE
    PRINT 'Skipped IX_Maintenances_VehicleID.';
GO
