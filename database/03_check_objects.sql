/*
    VehicleRentalDB - object check

    Read-only. Lists what the application needs and what it finds in the selected
    database, so a missing object shows up here instead of as a runtime error:

      1. stored procedures the code calls that are not in the database
      2. stored procedures that do not start with SET NOCOUNT ON
      3. user names stored more than once, which would make sign-in ambiguous
      4. the procedure the application no longer uses

    Nothing is created, altered or dropped.
*/

DECLARE @Required TABLE (Name sysname PRIMARY KEY);

INSERT INTO @Required (Name) VALUES
    (N'SP_Bookings_AddNew'),
    (N'SP_Bookings_Delete'),
    (N'SP_Bookings_Find'),
    (N'SP_Bookings_Update'),
    (N'SP_Bookings_UpdateStatus'),
    (N'SP_Customers_AddNew'),
    (N'SP_Customers_Delete'),
    (N'SP_Customers_Find'),
    (N'SP_Customers_GetAll'),
    (N'SP_Customers_Update'),
    (N'SP_Documents_AddNew'),
    (N'SP_Documents_Delete'),
    (N'SP_Documents_Find'),
    (N'SP_Documents_GetAll'),
    (N'SP_Documents_Update'),
    (N'SP_FuelTypes_AddNew'),
    (N'SP_FuelTypes_Delete'),
    (N'SP_FuelTypes_Find'),
    (N'SP_FuelTypes_FindByName'),
    (N'SP_FuelTypes_GetAll'),
    (N'SP_FuelTypes_Update'),
    (N'SP_Maintenances_AddNew'),
    (N'SP_Maintenances_Delete'),
    (N'SP_Maintenances_Find'),
    (N'SP_Maintenances_GetAll'),
    (N'SP_Maintenances_GetAllByVehicleID'),
    (N'SP_Maintenances_Update'),
    (N'SP_Maintenances_UpdateStatus'),
    (N'SP_Payments_AddNew'),
    (N'SP_Payments_Delete'),
    (N'SP_Payments_DeleteByBookingID'),
    (N'SP_Payments_Find'),
    (N'SP_Payments_FindByBookingID'),
    (N'SP_Payments_GetAll'),
    (N'SP_Payments_Update'),
    (N'SP_Payments_UpdateByReturnID'),
    (N'SP_Payments_UpdateReturnID'),
    (N'SP_Returns_AddNew'),
    (N'SP_Returns_Delete'),
    (N'SP_Returns_Find'),
    (N'SP_Returns_GetAll'),
    (N'SP_Returns_Update'),
    (N'SP_Users_AddNew'),
    (N'SP_Users_Delete'),
    (N'SP_Users_Find'),
    (N'SP_Users_GetAll'),
    (N'SP_Users_Update'),
    (N'SP_VehicleCategories_AddNew'),
    (N'SP_VehicleCategories_Delete'),
    (N'SP_VehicleCategories_Find'),
    (N'SP_VehicleCategories_FindByName'),
    (N'SP_VehicleCategories_GetAll'),
    (N'SP_VehicleCategories_Update'),
    (N'SP_Vehicles_AddNew'),
    (N'SP_Vehicles_Delete'),
    (N'SP_Vehicles_Find'),
    (N'SP_Vehicles_FindIfAvailable'),
    (N'SP_Vehicles_GetAllVehicleReservationsByVehicleID'),
    (N'SP_Vehicles_GetAvailableVehicles'),
    (N'SP_Vehicles_Update'),
    (N'SP_Vehicles_UpdateAfterReturn'),
    (N'SP_Vehicles_UpdateAvailability'),
    (N'SP_viewBookings_GetAll'),
    (N'SP_viewBookings_GetAllByCustomer'),
    (N'SP_viewVehicles_GetAll'),
    (N'SP_viewVehicles_GetAllAvailable');

SELECT R.Name AS [Missing stored procedure]
FROM @Required AS R
WHERE OBJECT_ID(N'dbo.' + R.Name, N'P') IS NULL
ORDER BY R.Name;

SELECT OBJECT_NAME(object_id) AS [Procedure without SET NOCOUNT ON]
FROM sys.sql_modules
WHERE definition NOT LIKE '%SET NOCOUNT ON%'
ORDER BY 1;

SELECT Username, COUNT(*) AS [Accounts]
FROM dbo.Users
GROUP BY Username
HAVING COUNT(*) > 1;

SELECT name AS [Procedure the application no longer calls]
FROM sys.objects
WHERE type = N'P' AND name = N'SP_Users_FindByUsernameAndPassword';
GO
