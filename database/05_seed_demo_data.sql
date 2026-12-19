/*
    VehicleRentalDB - demo data

    Inserts enough to sign in and use the application: one administrator, three vehicle
    categories, three fuel types, three vehicles and two customers. Each block only
    inserts when its table is empty, so running it twice changes nothing.

    Demo sign-in: admin / Admin@123
*/

IF NOT EXISTS (SELECT 1 FROM dbo.Users)
BEGIN
    INSERT INTO dbo.Users (FullName, PhoneNumber, Username, Password, Address, status, ImagePath)
    VALUES (N'System Administrator', N'01000000000', N'admin',
            N'PBKDF2$SHA256$100000$nO8GFKWEwTRQ2rf+vUrYjQ==$9VffhB3j+A7iDxzE5tFq//ETcIQvF8fX+Hv6ccDdIDs=',
            N'Cairo', 1, NULL);
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.VehicleCategories)
BEGIN
    INSERT INTO dbo.VehicleCategories (CategoryName) VALUES (N'Sedan'), (N'SUV'), (N'Van');
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.FuelTypes)
BEGIN
    INSERT INTO dbo.FuelTypes (FuelType) VALUES (N'Petrol'), (N'Diesel'), (N'Hybrid');
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Vehicles)
BEGIN
    INSERT INTO dbo.Vehicles (Make, Model, [Year], Milage, FuelTypeID, PlateNumber, VehicleCategoryID, PricePerDay, IsAvailable, ImagePath)
    SELECT N'Toyota', N'Corolla', 2022, 45000, F.ID, N'CAI-1001', C.CategoryID, 1200, 1, NULL
    FROM dbo.FuelTypes F CROSS JOIN dbo.VehicleCategories C
    WHERE F.FuelType = N'Petrol' AND C.CategoryName = N'Sedan';

    INSERT INTO dbo.Vehicles (Make, Model, [Year], Milage, FuelTypeID, PlateNumber, VehicleCategoryID, PricePerDay, IsAvailable, ImagePath)
    SELECT N'Hyundai', N'Tucson', 2023, 22000, F.ID, N'CAI-1002', C.CategoryID, 1800, 1, NULL
    FROM dbo.FuelTypes F CROSS JOIN dbo.VehicleCategories C
    WHERE F.FuelType = N'Petrol' AND C.CategoryName = N'SUV';

    INSERT INTO dbo.Vehicles (Make, Model, [Year], Milage, FuelTypeID, PlateNumber, VehicleCategoryID, PricePerDay, IsAvailable, ImagePath)
    SELECT N'Toyota', N'Hiace', 2021, 98000, F.ID, N'CAI-1003', C.CategoryID, 2000, 1, NULL
    FROM dbo.FuelTypes F CROSS JOIN dbo.VehicleCategories C
    WHERE F.FuelType = N'Diesel' AND C.CategoryName = N'Van';
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Customers)
BEGIN
    INSERT INTO dbo.Customers (Name, PhoneNumber, Email, Address, DateOfBirth, Gender, LicenseNumber, ImagePath)
    VALUES (N'Ahmed Hassan', N'01100000001', N'ahmed.hassan@example.com', N'Nasr City, Cairo', '1994-05-12', 0, N'LIC-2001', NULL),
           (N'Mona Saleh', N'01100000002', N'mona.saleh@example.com', N'Dokki, Giza', '1997-11-03', 1, N'LIC-2002', NULL);
END
GO
