/*
    VehicleRentalDB - full schema

    Creates the database and every object the application needs: tables, primary and
    foreign keys, indexes, views, functions, stored procedures and triggers. Generated
    from a working database, so it matches the code in this repository.

    The two objects that used to compare a password inside SQL are deliberately not
    included; sign-in verifies the PBKDF2 hash in code.

    Run it once on a SQL Server instance, then run the other scripts in this folder in
    the order given in the README.
*/

IF DB_ID(N'VehicleRentalDB') IS NULL
    CREATE DATABASE [VehicleRentalDB];
GO
USE [VehicleRentalDB];
GO
ALTER DATABASE [VehicleRentalDB] SET COMPATIBILITY_LEVEL = 160
GO
IF (1 = FULLTEXTSERVICEPROPERTY('IsFullTextInstalled'))
begin
EXEC [VehicleRentalDB].[dbo].[sp_fulltext_database] @action = 'enable'
end
GO
ALTER DATABASE [VehicleRentalDB] SET ANSI_NULL_DEFAULT OFF 
GO
ALTER DATABASE [VehicleRentalDB] SET ANSI_NULLS OFF 
GO
ALTER DATABASE [VehicleRentalDB] SET ANSI_PADDING OFF 
GO
ALTER DATABASE [VehicleRentalDB] SET ANSI_WARNINGS OFF 
GO
ALTER DATABASE [VehicleRentalDB] SET ARITHABORT OFF 
GO
ALTER DATABASE [VehicleRentalDB] SET AUTO_CLOSE OFF 
GO
ALTER DATABASE [VehicleRentalDB] SET AUTO_SHRINK OFF 
GO
ALTER DATABASE [VehicleRentalDB] SET AUTO_UPDATE_STATISTICS ON 
GO
ALTER DATABASE [VehicleRentalDB] SET CURSOR_CLOSE_ON_COMMIT OFF 
GO
ALTER DATABASE [VehicleRentalDB] SET CURSOR_DEFAULT  GLOBAL 
GO
ALTER DATABASE [VehicleRentalDB] SET CONCAT_NULL_YIELDS_NULL OFF 
GO
ALTER DATABASE [VehicleRentalDB] SET NUMERIC_ROUNDABORT OFF 
GO
ALTER DATABASE [VehicleRentalDB] SET QUOTED_IDENTIFIER OFF 
GO
ALTER DATABASE [VehicleRentalDB] SET RECURSIVE_TRIGGERS OFF 
GO
ALTER DATABASE [VehicleRentalDB] SET  ENABLE_BROKER 
GO
ALTER DATABASE [VehicleRentalDB] SET AUTO_UPDATE_STATISTICS_ASYNC OFF 
GO
ALTER DATABASE [VehicleRentalDB] SET DATE_CORRELATION_OPTIMIZATION OFF 
GO
ALTER DATABASE [VehicleRentalDB] SET TRUSTWORTHY OFF 
GO
ALTER DATABASE [VehicleRentalDB] SET ALLOW_SNAPSHOT_ISOLATION OFF 
GO
ALTER DATABASE [VehicleRentalDB] SET PARAMETERIZATION SIMPLE 
GO
ALTER DATABASE [VehicleRentalDB] SET READ_COMMITTED_SNAPSHOT OFF 
GO
ALTER DATABASE [VehicleRentalDB] SET HONOR_BROKER_PRIORITY OFF 
GO
ALTER DATABASE [VehicleRentalDB] SET RECOVERY FULL 
GO
ALTER DATABASE [VehicleRentalDB] SET  MULTI_USER 
GO
ALTER DATABASE [VehicleRentalDB] SET PAGE_VERIFY CHECKSUM  
GO
ALTER DATABASE [VehicleRentalDB] SET DB_CHAINING OFF 
GO
ALTER DATABASE [VehicleRentalDB] SET FILESTREAM( NON_TRANSACTED_ACCESS = OFF ) 
GO
ALTER DATABASE [VehicleRentalDB] SET TARGET_RECOVERY_TIME = 60 SECONDS 
GO
ALTER DATABASE [VehicleRentalDB] SET DELAYED_DURABILITY = DISABLED 
GO
ALTER DATABASE [VehicleRentalDB] SET ACCELERATED_DATABASE_RECOVERY = OFF  
GO
EXEC sys.sp_db_vardecimal_storage_format N'VehicleRentalDB', N'ON'
GO
ALTER DATABASE [VehicleRentalDB] SET QUERY_STORE = ON
GO
ALTER DATABASE [VehicleRentalDB] SET QUERY_STORE (OPERATION_MODE = READ_WRITE, CLEANUP_POLICY = (STALE_QUERY_THRESHOLD_DAYS = 30), DATA_FLUSH_INTERVAL_SECONDS = 900, INTERVAL_LENGTH_MINUTES = 60, MAX_STORAGE_SIZE_MB = 1000, QUERY_CAPTURE_MODE = AUTO, SIZE_BASED_CLEANUP_MODE = AUTO, MAX_PLANS_PER_QUERY = 200, WAIT_STATS_CAPTURE_MODE = ON)
GO
USE [VehicleRentalDB]
GO
/****** Object:  UserDefinedFunction [dbo].[CountBookings]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
create function [dbo].[CountBookings]()
returns int
as
begin
	declare @Bookings int;

	select  @Bookings = count(*) from bookings

	return @Bookings
end
GO
/****** Object:  UserDefinedFunction [dbo].[CountOnRent]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
create function [dbo].[CountOnRent]()
returns int
as
begin
	declare @OnRents int;

	select @OnRents = count(*) from bookings where status = 'ongoing'

	return @OnRents
end
GO
/****** Object:  UserDefinedFunction [dbo].[CountReturns]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
create function [dbo].[CountReturns]()
returns int
as
begin
	declare @Returns int;

	select @Returns = count(*) from payments where returnID is not null

	return @Returns
end
GO
/****** Object:  UserDefinedFunction [dbo].[CountVehicleAvailableByCategory]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE function [dbo].[CountVehicleAvailableByCategory](@CategoryName nvarchar(100))
returns int
as
begin
	
	declare @CountVehicles int;

	select @CountVehicles = count(*) from vehicles inner join VehicleCategories
	On Vehicles.VehicleCategoryID = VehicleCategories.CategoryID Where CategoryName = @CategoryName

	return @CountVehicles

end
GO
/****** Object:  UserDefinedFunction [dbo].[CountVehiclesUnderMaintenance]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
create function [dbo].[CountVehiclesUnderMaintenance]()
returns int
as
begin
	
	declare @count int;

	select @count = count(*) from Maintenances where Status = 'On Process'

	return @count

end
GO
/****** Object:  UserDefinedFunction [dbo].[GetNumberOfVehicleRentals]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
create function [dbo].[GetNumberOfVehicleRentals](@VehicleID int)
returns int
as
begin
		declare @NumberOfRentals int;

		select @NumberOfRentals = count(*) from Bookings Where VehicleID = @VehicleID

		return @NumberOfRentals
end

GO
/****** Object:  UserDefinedFunction [dbo].[GetRevenueByMonth]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE function [dbo].[GetRevenueByMonth](@Month INT)
returns decimal
as
begin

	declare @TotalRevenueByMonth decimal;

	select @TotalRevenueByMonth = sum(ActualTotalDueAmount) from payments where ActualTotalDueAmount is not null
	and Month(UpdatedPaymentDate) = @Month

	return @TotalRevenueByMonth

end
GO
/****** Object:  Table [dbo].[Customers]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Customers](
	[CustomerID] [int] IDENTITY(1,1) NOT NULL,
	[Name] [nvarchar](200) NOT NULL,
	[PhoneNumber] [nvarchar](20) NOT NULL,
	[Email] [nvarchar](100) NOT NULL,
	[Address] [nvarchar](200) NOT NULL,
	[DateOfBirth] [date] NOT NULL,
	[Gender] [tinyint] NOT NULL,
	[LicenseNumber] [nvarchar](20) NOT NULL,
	[ImagePath] [nvarchar](max) NULL,
 CONSTRAINT [PK_Customers] PRIMARY KEY CLUSTERED 
(
	[CustomerID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Documents]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Documents](
	[DocumentID] [int] IDENTITY(1,1) NOT NULL,
	[CustomerID] [int] NOT NULL,
	[Name] [nvarchar](50) NOT NULL,
	[Path] [nvarchar](max) NOT NULL,
	[CreatedBy] [int] NOT NULL,
 CONSTRAINT [PK_Documents] PRIMARY KEY CLUSTERED 
(
	[DocumentID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Users]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Users](
	[UserID] [int] IDENTITY(1,1) NOT NULL,
	[FullName] [nchar](100) NOT NULL,
	[PhoneNumber] [nchar](20) NOT NULL,
	[Username] [nvarchar](50) NOT NULL,
	[Password] [nvarchar](200) NOT NULL,
	[Address] [nchar](100) NOT NULL,
	[Status] [bit] NOT NULL,
	[ImagePath] [nvarchar](max) NULL,
 CONSTRAINT [PK_Users] PRIMARY KEY CLUSTERED 
(
	[UserID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  View [dbo].[viewDocuments]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[viewDocuments] AS
SELECT        Documents.DocumentID, Customers.CustomerID, Documents.Name, Documents.Path, Users.Username AS 'Created By'
FROM            Customers INNER JOIN
                         Documents ON Customers.CustomerID = Documents.CustomerID INNER JOIN
                         Users ON Documents.CreatedBy = Users.UserID

						
GO
/****** Object:  Table [dbo].[Bookings]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Bookings](
	[BookingID] [int] IDENTITY(1,1) NOT NULL,
	[CustomerID] [int] NOT NULL,
	[VehicleID] [int] NOT NULL,
	[StartDate] [date] NOT NULL,
	[EndDate] [date] NOT NULL,
	[DropoffLocation] [nvarchar](200) NOT NULL,
	[PickupLocation] [nvarchar](200) NOT NULL,
	[InitialRentalDays]  AS (datediff(day,[startdate],[enddate])) PERSISTED,
	[PricePerDay] [smallmoney] NOT NULL,
	[InitialTotalDueAmount] [smallmoney] NOT NULL,
	[Status] [nvarchar](20) NULL,
	[Notes] [nvarchar](max) NULL,
	[CreatedByUserID] [int] NOT NULL,
 CONSTRAINT [PK_Bookings] PRIMARY KEY CLUSTERED 
(
	[BookingID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Vehicles]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Vehicles](
	[VehicleID] [int] IDENTITY(1,1) NOT NULL,
	[Make] [nvarchar](50) NOT NULL,
	[Model] [nvarchar](50) NOT NULL,
	[Year] [int] NOT NULL,
	[Milage] [int] NOT NULL,
	[FuelTypeID] [int] NOT NULL,
	[PlateNumber] [nvarchar](20) NOT NULL,
	[VehicleCategoryID] [int] NOT NULL,
	[PricePerDay] [decimal](18, 0) NOT NULL,
	[IsAvailable] [bit] NOT NULL,
	[ImagePath] [nvarchar](max) NULL,
 CONSTRAINT [PK_Vehicles] PRIMARY KEY CLUSTERED 
(
	[VehicleID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  View [dbo].[viewBookings]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE VIEW [dbo].[viewBookings]
AS
SELECT        dbo.Bookings.BookingID, dbo.Customers.Name AS Customer, dbo.Vehicles.Make + ' ' + dbo.Vehicles.Model + ' ' + CAST(dbo.Vehicles.Year AS nchar) AS Vehicle, dbo.Bookings.StartDate AS [Start Date], 
                         dbo.Bookings.EndDate AS [End Date], dbo.Bookings.DropoffLocation AS [Drop Off Location], dbo.Bookings.PickupLocation AS [Pick Up Location], dbo.Bookings.InitialRentalDays AS [Initial Rental Days], 
                         dbo.Bookings.PricePerDay AS [Price Per Day], dbo.Bookings.InitialTotalDueAmount AS [Initial Total Amount], dbo.Bookings.Status, dbo.Users.Username AS [Created By]
FROM            dbo.Bookings INNER JOIN
                         dbo.Customers ON dbo.Bookings.CustomerID = dbo.Customers.CustomerID INNER JOIN
                         dbo.Vehicles ON dbo.Bookings.VehicleID = dbo.Vehicles.VehicleID INNER JOIN
                         dbo.Users ON dbo.Bookings.CreatedByUserID = dbo.Users.UserID
GO
/****** Object:  Table [dbo].[VehicleCategories]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[VehicleCategories](
	[CategoryID] [int] IDENTITY(1,1) NOT NULL,
	[CategoryName] [nvarchar](50) NOT NULL,
 CONSTRAINT [PK_VehicleCategories] PRIMARY KEY CLUSTERED 
(
	[CategoryID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[FuelTypes]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[FuelTypes](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[FuelType] [nvarchar](50) NOT NULL,
 CONSTRAINT [PK_FuelTypes] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  View [dbo].[viewVehicles]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE VIEW [dbo].[viewVehicles] AS 
SELECT        Vehicles.VehicleID, Vehicles.Make + ' ' + Vehicles.Model + ' ' + cast(Vehicles.Year as nvarchar) as Name, Vehicles.Milage, FuelTypes.FuelType, Vehicles.PlateNumber, VehicleCategories.CategoryName AS Category, Vehicles.PricePerDay,
				CASE
					WHEN Vehicles.IsAvailable = 1 THEN 'Yes'
					WHEN Vehicles.IsAvailable = 0 THEN 'No'
				END AS IsAvailable
FROM            Vehicles INNER JOIN
                         FuelTypes ON Vehicles.FuelTypeID = FuelTypes.ID INNER JOIN
                         VehicleCategories ON Vehicles.VehicleCategoryID = VehicleCategories.CategoryID
GO
/****** Object:  Table [dbo].[Maintenances]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Maintenances](
	[MaintenanceID] [int] IDENTITY(1,1) NOT NULL,
	[VehicleID] [int] NOT NULL,
	[Description] [nvarchar](max) NOT NULL,
	[MaintenanceDate] [date] NOT NULL,
	[Cost] [decimal](18, 0) NOT NULL,
	[Status] [nvarchar](50) NOT NULL,
	[CreatedByUserID] [int] NOT NULL,
 CONSTRAINT [PK_Maintenances] PRIMARY KEY CLUSTERED 
(
	[MaintenanceID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Payments]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Payments](
	[PaymentID] [int] IDENTITY(1,1) NOT NULL,
	[BookingID] [int] NOT NULL,
	[ReturnID] [int] NULL,
	[Details] [nvarchar](200) NULL,
	[InitialPaidTotalDueAmount] [smallmoney] NOT NULL,
	[ActualTotalDueAmount] [smallmoney] NULL,
	[TotalRemaining] [smallmoney] NULL,
	[TotalRefundedAmount] [smallmoney] NULL,
	[PaymentDate] [datetime] NOT NULL,
	[UpdatedPaymentDate] [datetime] NOT NULL,
	[CreatedByUserID] [int] NOT NULL,
 CONSTRAINT [PK_Payments] PRIMARY KEY CLUSTERED 
(
	[PaymentID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Returns]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Returns](
	[ReturnID] [int] IDENTITY(1,1) NOT NULL,
	[ActualReturnDate] [datetime] NOT NULL,
	[ActualRentalDays] [tinyint] NOT NULL,
	[ConsumedMilage] [smallint] NOT NULL,
	[FinalCheckNotes] [nvarchar](max) NOT NULL,
	[AdditionalCharges] [smallmoney] NOT NULL,
	[ActualTotalDueAmount] [smallmoney] NOT NULL,
	[CreatedByUserID] [int] NOT NULL,
 CONSTRAINT [PK_Returns] PRIMARY KEY CLUSTERED 
(
	[ReturnID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Index [IX_Bookings_CustomerID]    Script Date: 12/20/2026 1:52:06 AM ******/
CREATE NONCLUSTERED INDEX [IX_Bookings_CustomerID] ON [dbo].[Bookings]
(
	[CustomerID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Bookings_VehicleID]    Script Date: 12/20/2026 1:52:06 AM ******/
CREATE NONCLUSTERED INDEX [IX_Bookings_VehicleID] ON [dbo].[Bookings]
(
	[VehicleID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Maintenances_VehicleID]    Script Date: 12/20/2026 1:52:06 AM ******/
CREATE NONCLUSTERED INDEX [IX_Maintenances_VehicleID] ON [dbo].[Maintenances]
(
	[VehicleID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Payments_BookingID]    Script Date: 12/20/2026 1:52:06 AM ******/
CREATE NONCLUSTERED INDEX [IX_Payments_BookingID] ON [dbo].[Payments]
(
	[BookingID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Payments_PaymentDate]    Script Date: 12/20/2026 1:52:06 AM ******/
CREATE NONCLUSTERED INDEX [IX_Payments_PaymentDate] ON [dbo].[Payments]
(
	[PaymentDate] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_Users_Username]    Script Date: 12/20/2026 1:52:06 AM ******/
CREATE NONCLUSTERED INDEX [IX_Users_Username] ON [dbo].[Users]
(
	[Username] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Bookings]  WITH CHECK ADD  CONSTRAINT [FK_Bookings_Bookings] FOREIGN KEY([CustomerID])
REFERENCES [dbo].[Customers] ([CustomerID])
GO
ALTER TABLE [dbo].[Bookings] CHECK CONSTRAINT [FK_Bookings_Bookings]
GO
ALTER TABLE [dbo].[Bookings]  WITH CHECK ADD  CONSTRAINT [FK_Bookings_Users] FOREIGN KEY([CreatedByUserID])
REFERENCES [dbo].[Users] ([UserID])
GO
ALTER TABLE [dbo].[Bookings] CHECK CONSTRAINT [FK_Bookings_Users]
GO
ALTER TABLE [dbo].[Bookings]  WITH CHECK ADD  CONSTRAINT [FK_Bookings_Vehicles] FOREIGN KEY([VehicleID])
REFERENCES [dbo].[Vehicles] ([VehicleID])
GO
ALTER TABLE [dbo].[Bookings] CHECK CONSTRAINT [FK_Bookings_Vehicles]
GO
ALTER TABLE [dbo].[Documents]  WITH CHECK ADD  CONSTRAINT [FK_Documents_Customers] FOREIGN KEY([CustomerID])
REFERENCES [dbo].[Customers] ([CustomerID])
GO
ALTER TABLE [dbo].[Documents] CHECK CONSTRAINT [FK_Documents_Customers]
GO
ALTER TABLE [dbo].[Documents]  WITH CHECK ADD  CONSTRAINT [FK_Documents_Users] FOREIGN KEY([CreatedBy])
REFERENCES [dbo].[Users] ([UserID])
GO
ALTER TABLE [dbo].[Documents] CHECK CONSTRAINT [FK_Documents_Users]
GO
ALTER TABLE [dbo].[Maintenances]  WITH CHECK ADD  CONSTRAINT [FK_Maintenances_Users] FOREIGN KEY([CreatedByUserID])
REFERENCES [dbo].[Users] ([UserID])
GO
ALTER TABLE [dbo].[Maintenances] CHECK CONSTRAINT [FK_Maintenances_Users]
GO
ALTER TABLE [dbo].[Maintenances]  WITH CHECK ADD  CONSTRAINT [FK_Maintenances_Vehicles] FOREIGN KEY([VehicleID])
REFERENCES [dbo].[Vehicles] ([VehicleID])
GO
ALTER TABLE [dbo].[Maintenances] CHECK CONSTRAINT [FK_Maintenances_Vehicles]
GO
ALTER TABLE [dbo].[Payments]  WITH CHECK ADD  CONSTRAINT [FK_Payments_Returns] FOREIGN KEY([ReturnID])
REFERENCES [dbo].[Returns] ([ReturnID])
GO
ALTER TABLE [dbo].[Payments] CHECK CONSTRAINT [FK_Payments_Returns]
GO
ALTER TABLE [dbo].[Payments]  WITH CHECK ADD  CONSTRAINT [FK_Payments_Users] FOREIGN KEY([CreatedByUserID])
REFERENCES [dbo].[Users] ([UserID])
GO
ALTER TABLE [dbo].[Payments] CHECK CONSTRAINT [FK_Payments_Users]
GO
ALTER TABLE [dbo].[Vehicles]  WITH CHECK ADD  CONSTRAINT [FK_Vehicles_FuelTypes] FOREIGN KEY([FuelTypeID])
REFERENCES [dbo].[FuelTypes] ([ID])
GO
ALTER TABLE [dbo].[Vehicles] CHECK CONSTRAINT [FK_Vehicles_FuelTypes]
GO
ALTER TABLE [dbo].[Vehicles]  WITH CHECK ADD  CONSTRAINT [FK_Vehicles_VehicleCategories1] FOREIGN KEY([VehicleCategoryID])
REFERENCES [dbo].[VehicleCategories] ([CategoryID])
GO
ALTER TABLE [dbo].[Vehicles] CHECK CONSTRAINT [FK_Vehicles_VehicleCategories1]
GO
/****** Object:  StoredProcedure [dbo].[SP_Bookings_AddNew]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Bookings_AddNew]
     @CustomerID INT,
 @VehicleID INT,
 @StartDate DateTime,
 @EndDate DateTime,
 @DropoffLocation NVARCHAR(200),
 @PickupLocation NVARCHAR(200),
 @PricePerDay DECIMAL,
 @InitialTotalDueAmount DECIMAL,
 @Notes NVARCHAR(MAX),
 @Status NVARCHAR(20),
 @CreatedByUserID INT,

    @NewID INT OUTPUT

AS
BEGIN
    INSERT INTO Bookings ( CustomerID, VehicleID, StartDate, EndDate, DropoffLocation, PickupLocation, PricePerDay, InitialTotalDueAmount, Notes, Status, CreatedByUserID)
    VALUES ( @CustomerID, @VehicleID, @StartDate, @EndDate, @DropoffLocation, @PickupLocation, @PricePerDay, @InitialTotalDueAmount, @Notes, @Status, @CreatedByUserID);


    SET @NewID = SCOPE_IDENTITY();
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Bookings_Delete]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Bookings_Delete]
    @BookingID INT

AS
BEGIN
    DELETE FROM Bookings WHERE BookingID = @BookingID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Bookings_Find]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Bookings_Find]
    @BookingID int

AS
BEGIN
    SELECT * FROM Bookings WHERE BookingID = @BookingID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Bookings_GetAll]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Bookings_GetAll]

AS
BEGIN
    SELECT * FROM Bookings
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Bookings_Update]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Bookings_Update]
     @BookingID INT,
 @CustomerID INT,
 @VehicleID INT,
 @StartDate DateTime,
 @EndDate DateTime,
 @DropoffLocation NVARCHAR(200),
 @PickupLocation NVARCHAR(200),
 @PricePerDay DECIMAL,
 @InitialTotalDueAmount DECIMAL,
 @Notes NVARCHAR(MAX),
 @Status NVARCHAR(20),
 @CreatedByUserID INT

AS
BEGIN
    UPDATE Bookings
    SET  CustomerID = @CustomerID, VehicleID = @VehicleID, StartDate = @StartDate, EndDate = @EndDate, DropoffLocation = @DropoffLocation, PickupLocation = @PickupLocation, PricePerDay = @PricePerDay, InitialTotalDueAmount = @InitialTotalDueAmount, Notes = @Notes, CreatedByUserID = @CreatedByUserID, Status = @Status
    WHERE BookingID = @BookingID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Bookings_UpdateStatus]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Bookings_UpdateStatus]
     @BookingID INT,
 @Status NVARCHAR(20)

AS
BEGIN
    UPDATE Bookings
	SET
	Status = @Status
    WHERE BookingID = @BookingID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Customers_AddNew]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Customers_AddNew]
     @Name NVARCHAR(200),
 @PhoneNumber NVARCHAR(20),
 @Email NVARCHAR(100),
 @Address NVARCHAR(200),
 @DateOfBirth Date,
 @Gender TINYINT,
 @LicenseNumber NVARCHAR(20),
 @ImagePath NVARCHAR(MAX),


    @NewID INT OUTPUT

AS
BEGIN
    INSERT INTO Customers ( Name, PhoneNumber, Email, Address, DateOfBirth, Gender, LicenseNumber, ImagePath)
    VALUES ( @Name, @PhoneNumber, @Email, @Address, @DateOfBirth, @Gender, @LicenseNumber, @ImagePath);


    SET @NewID = SCOPE_IDENTITY();
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Customers_Delete]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Customers_Delete]
    @CustomerID INT

AS
BEGIN
    DELETE FROM Customers WHERE CustomerID = @CustomerID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Customers_Find]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Customers_Find]
    @CustomerID int

AS
BEGIN
    SELECT * FROM Customers WHERE CustomerID = @CustomerID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Customers_GetAll]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Customers_GetAll]

AS
BEGIN
    SELECT * FROM Customers
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Customers_Update]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Customers_Update]
     @CustomerID INT,
 @Name NVARCHAR(200),
 @PhoneNumber NVARCHAR(20),
 @Email NVARCHAR(100),
 @Address NVARCHAR(200),
 @DateOfBirth Date,
 @Gender TINYINT,
 @LicenseNumber NVARCHAR(20),
 @ImagePath NVARCHAR(MAX)

AS
BEGIN
    UPDATE Customers
    SET  Name = @Name, PhoneNumber = @PhoneNumber, Email = @Email, Address = @Address, DateOfBirth = @DateOfBirth, Gender = @Gender, LicenseNumber = @LicenseNumber, ImagePath = @ImagePath
    WHERE CustomerID = @CustomerID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Documents_AddNew]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Documents_AddNew]
     @CustomerID INT,
 @Name NVARCHAR(50),
 @Path NVARCHAR(MAX),
 @CreatedBy INT,


    @NewID INT OUTPUT

AS
BEGIN
    INSERT INTO Documents ( CustomerID, Name, Path, CreatedBy)
    VALUES ( @CustomerID, @Name, @Path, @CreatedBy);


    SET @NewID = SCOPE_IDENTITY();
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Documents_Delete]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Documents_Delete]
    @DocumentID INT

AS
BEGIN
    DELETE FROM Documents WHERE DocumentID = @DocumentID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Documents_Find]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Documents_Find]
    @DocumentID int

AS
BEGIN
    SELECT * FROM Documents WHERE DocumentID = @DocumentID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Documents_GetAll]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Documents_GetAll]
	@CustomerID int
AS
BEGIN
    SELECT * FROM viewDocuments WHERE CustomerID = @CustomerID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Documents_Update]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Documents_Update]
     @DocumentID INT,
 @CustomerID INT,
 @Name NVARCHAR(50),
 @Path NVARCHAR(max),
 @CreatedBy INT

AS
BEGIN
    UPDATE Documents
    SET  CustomerID = @CustomerID, Name = @Name, Path = @Path, CreatedBy = @CreatedBy
    WHERE DocumentID = @DocumentID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_FuelTypes_AddNew]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_FuelTypes_AddNew]
     @FuelType NVARCHAR(20),


    @NewID INT OUTPUT

AS
BEGIN
    INSERT INTO FuelTypes ( FuelType)
    VALUES ( @FuelType);


    SET @NewID = SCOPE_IDENTITY();
END
GO
/****** Object:  StoredProcedure [dbo].[SP_FuelTypes_Delete]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_FuelTypes_Delete]
    @ID INT

AS
BEGIN
    DELETE FROM FuelTypes WHERE ID = @ID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_FuelTypes_Find]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_FuelTypes_Find]
    @ID int

AS
BEGIN
    SELECT * FROM FuelTypes WHERE ID = @ID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_FuelTypes_FindByName]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_FuelTypes_FindByName]
    @FuelType NVARCHAR(50)

AS
BEGIN
    SELECT * FROM FuelTypes WHERE FuelType = @FuelType
END
GO
/****** Object:  StoredProcedure [dbo].[SP_FuelTypes_GetAll]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_FuelTypes_GetAll]

AS
BEGIN
    SELECT * FROM FuelTypes
END
GO
/****** Object:  StoredProcedure [dbo].[SP_FuelTypes_Update]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_FuelTypes_Update]
     @ID INT,
 @FuelType NVARCHAR(20)

AS
BEGIN
    UPDATE FuelTypes
    SET  FuelType = @FuelType
    WHERE ID = @ID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Maintenances_AddNew]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Maintenances_AddNew]
     @VehicleID INT,
 @Description NVARCHAR(MAX),
 @MaintenanceDate DateTime,
 @Cost DECIMAL,
 @Status NVARCHAR(20),
 @CreatedByUserID INT,


    @NewID INT OUTPUT

AS
BEGIN
    INSERT INTO Maintenances ( VehicleID, Description, MaintenanceDate, Cost, Status, CreatedByUserID)
    VALUES ( @VehicleID, @Description, @MaintenanceDate, @Cost, @Status, @CreatedByUserID);


    SET @NewID = SCOPE_IDENTITY();
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Maintenances_Delete]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[SP_Maintenances_Delete]
    @MaintenanceID INT

AS
BEGIN
    DELETE FROM Maintenances WHERE MaintenanceID = @MaintenanceID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Maintenances_Find]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Maintenances_Find]
    @MaintenanceID int

AS
BEGIN
    SELECT * FROM Maintenances WHERE MaintenanceID = @MaintenanceID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Maintenances_GetAll]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Maintenances_GetAll]

AS
BEGIN
    
	SELECT        Maintenances.MaintenanceID, (Vehicles.Make + ' ' + Vehicles.Model + ' ' + CAST(Vehicles.Year AS NVARCHAR)) AS Vehicle, Maintenances.Description, Maintenances.MaintenanceDate, Maintenances.Cost, Maintenances.Status, 
                         Users.Username AS 'Created By'
FROM            Maintenances INNER JOIN
                         Vehicles ON Maintenances.VehicleID = Vehicles.VehicleID INNER JOIN
                         Users ON Maintenances.CreatedByUserID = Users.UserID

END
GO
/****** Object:  StoredProcedure [dbo].[SP_Maintenances_GetAllByVehicleID]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Maintenances_GetAllByVehicleID]
	@VehicleID int
AS
BEGIN
    
	SELECT        Maintenances.MaintenanceID, (Vehicles.Make + ' ' + Vehicles.Model + ' ' + CAST(Vehicles.Year AS NVARCHAR)) AS Vehicle, Maintenances.Description, Maintenances.MaintenanceDate, Maintenances.Cost, Maintenances.Status, 
                         Users.Username AS 'Created By'
	FROM            Maintenances INNER JOIN
                         Vehicles ON Maintenances.VehicleID = Vehicles.VehicleID INNER JOIN
                         Users ON Maintenances.CreatedByUserID = Users.UserID
						 where Vehicles.VehicleID = @VehicleID

END

GO
/****** Object:  StoredProcedure [dbo].[SP_Maintenances_IsMaintenanceCompleted]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Maintenances_IsMaintenanceCompleted]
    @MaintenanceID int

AS
BEGIN
    SELECT * FROM Maintenances WHERE MaintenanceID = @MaintenanceID AND Status = 'Completed'
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Maintenances_Update]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Maintenances_Update]
     @MaintenanceID INT,
 @VehicleID INT,
 @Description NVARCHAR(MAX),
 @MaintenanceDate DateTime,
 @Cost DECIMAL,
 @Status NVARCHAR(20),
 @CreatedByUserID INT

AS
BEGIN
    UPDATE Maintenances
    SET  VehicleID = @VehicleID, Description = @Description, MaintenanceDate = @MaintenanceDate, Cost = @Cost, Status = @Status, CreatedByUserID = @CreatedByUserID
    WHERE MaintenanceID = @MaintenanceID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Maintenances_UpdateStatus]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Maintenances_UpdateStatus]
     @MaintenanceID INT,
 @Status NVARCHAR(20)

AS
BEGIN
    UPDATE Maintenances
    SET  Status = @Status
    WHERE MaintenanceID = @MaintenanceID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Payments_AddNew]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Payments_AddNew]
     @BookingID INT,
 @ReturnID INT,
 @Details NVARCHAR(200),
 @InitialPaidTotalDueAmount DECIMAL,
 @ActualTotalDueAmount DECIMAL,
 @TotalRemaining DECIMAL,
 @TotalRefundedAmount DECIMAL,
 @PaymentDate DateTime,
 @UpdatedPaymentDate DateTime,
 @CreatedByUserID INT,


    @NewID INT OUTPUT

AS
BEGIN
    INSERT INTO Payments ( BookingID, ReturnID, Details, InitialPaidTotalDueAmount, ActualTotalDueAmount, TotalRemaining, TotalRefundedAmount, PaymentDate, UpdatedPaymentDate, CreatedByUserID)
    VALUES ( @BookingID, @ReturnID, @Details, @InitialPaidTotalDueAmount, @ActualTotalDueAmount, @TotalRemaining, @TotalRefundedAmount, @PaymentDate, @UpdatedPaymentDate, @CreatedByUserID);


    SET @NewID = SCOPE_IDENTITY();
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Payments_Delete]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Payments_Delete]
    @PaymentID INT

AS
BEGIN
    DELETE FROM Payments WHERE PaymentID = @PaymentID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Payments_DeleteByBookingID]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Payments_DeleteByBookingID]
    @BookingID INT

AS
BEGIN
    DELETE FROM Payments WHERE BookingID = @BookingID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Payments_Find]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Payments_Find]
    @PaymentID int

AS
BEGIN
    SELECT * FROM Payments WHERE PaymentID = @PaymentID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Payments_FindByBookingID]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Payments_FindByBookingID]
    @BookingID int

AS
BEGIN
    SELECT * FROM Payments WHERE BookingID = @BookingID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Payments_GetAll]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[SP_Payments_GetAll]
	
AS
BEGIN
    SELECT * FROM Payments
END


GO
/****** Object:  StoredProcedure [dbo].[SP_Payments_Update]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Payments_Update]
     @PaymentID INT,
 @BookingID INT,
 @ReturnID INT,
 @Details NVARCHAR(200),
 @InitialPaidTotalDueAmount DECIMAL,
 @ActualTotalDueAmount DECIMAL,
 @TotalRemaining DECIMAL,
 @TotalRefundedAmount DECIMAL,
 @PaymentDate DateTime,
 @UpdatedPaymentDate DateTime,
 @CreatedByUserID INT

AS
BEGIN
    UPDATE Payments
    SET  BookingID = @BookingID, ReturnID = @ReturnID, Details = @Details, InitialPaidTotalDueAmount = @InitialPaidTotalDueAmount, ActualTotalDueAmount = @ActualTotalDueAmount, TotalRemaining = @TotalRemaining, TotalRefundedAmount = @TotalRefundedAmount, PaymentDate = @PaymentDate, UpdatedPaymentDate = @UpdatedPaymentDate, CreatedByUserID = @CreatedByUserID
    WHERE PaymentID = @PaymentID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Payments_UpdateByReturnID]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Payments_UpdateByReturnID]
 
  @ReturnID INT,
 @ActualTotalDueAmount DECIMAL,
 @TotalRemaining DECIMAL,
 @TotalRefundedAmount DECIMAL,
 @UpdatedPaymentDate DateTime

AS
BEGIN
    UPDATE Payments
    SET  ActualTotalDueAmount = @ActualTotalDueAmount, TotalRemaining = @TotalRemaining, TotalRefundedAmount = @TotalRefundedAmount, UpdatedPaymentDate = @UpdatedPaymentDate
    WHERE ReturnID = @ReturnID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Payments_UpdateReturnID]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Payments_UpdateReturnID]
 
  @PaymentID INT,
  @ReturnID INT

AS
BEGIN
    UPDATE Payments
    SET  ReturnID = @ReturnID
    WHERE PaymentID = @PaymentID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Returns_AddNew]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Returns_AddNew]
     @ActualReturnDate DateTime,
 @ActualRentalDays TINYINT,
 @ConsumedMilage INT,
 @FinalCheckNotes NVARCHAR(MAX),
 @AdditionalCharges DECIMAL,
 @ActualTotalDueAmount DECIMAL,
 @CreatedByUserID INT,


    @NewID INT OUTPUT

AS
BEGIN
    INSERT INTO Returns ( ActualReturnDate, ActualRentalDays, ConsumedMilage, FinalCheckNotes, AdditionalCharges, ActualTotalDueAmount, CreatedByUserID)
    VALUES ( @ActualReturnDate, @ActualRentalDays, @ConsumedMilage, @FinalCheckNotes, @AdditionalCharges, @ActualTotalDueAmount, @CreatedByUserID);


    SET @NewID = SCOPE_IDENTITY();
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Returns_Delete]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Returns_Delete]
    @ReturnID INT

AS
BEGIN
    DELETE FROM Returns WHERE ReturnID = @ReturnID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Returns_Find]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Returns_Find]
    @ReturnID int

AS
BEGIN
    SELECT * FROM Returns WHERE ReturnID = @ReturnID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Returns_GetAll]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Returns_GetAll]

AS
BEGIN
    SELECT * FROM Returns
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Returns_Update]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Returns_Update]
     @ReturnID INT,
 @ActualReturnDate DateTime,
 @ActualRentalDays TINYINT,
 @ConsumedMilage INT,
 @FinalCheckNotes NVARCHAR(MAX),
 @AdditionalCharges DECIMAL,
 @ActualTotalDueAmount DECIMAL,
 @CreatedByUserID INT

AS
BEGIN
    UPDATE Returns
    SET  ActualReturnDate = @ActualReturnDate, ActualRentalDays = @ActualRentalDays, ConsumedMilage = @ConsumedMilage, FinalCheckNotes = @FinalCheckNotes, AdditionalCharges = @AdditionalCharges, ActualTotalDueAmount = @ActualTotalDueAmount, CreatedByUserID = @CreatedByUserID
    WHERE ReturnID = @ReturnID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Users_AddNew] ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Users_AddNew]
     @FullName NVARCHAR(100),
     @Username NVARCHAR(50),
     @Password NVARCHAR(200),
     @PhoneNumber NVARCHAR(20),
     @Address NVARCHAR(100),
     @status BIT,
     @ImagePath NVARCHAR(MAX),
     @NewID INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO Users (FullName, PhoneNumber, Username, Password, Address, status, ImagePath)
    VALUES (@FullName, @PhoneNumber, @Username, @Password, @Address, @status, @ImagePath);

    SET @NewID = SCOPE_IDENTITY();
END
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Users_AddNew]
     @FullName NVARCHAR(20),
 @Username NVARCHAR(20),
 @Password NVARCHAR(20),
 @PhoneNumber NVARCHAR(20),
 @Address NVARCHAR(100),
 @status BIT,
 @ImagePath NVARCHAR(MAX),


    @NewID INT OUTPUT

AS
BEGIN
    INSERT INTO Users ( FullName, PhoneNumber, Username, Password, Address, status, ImagePath)
    VALUES ( @FullName, @PhoneNumber, @Username, @Password, @Address, @status, @ImagePath);


    SET @NewID = SCOPE_IDENTITY();
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Users_Delete]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Users_Delete]
    @UserID INT

AS
BEGIN
    DELETE FROM Users WHERE UserID = @UserID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Users_Find]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Users_Find]
    @UserID int

AS
BEGIN
    SELECT * FROM Users WHERE UserID = @UserID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Users_GetAll]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[SP_Users_GetAll]

AS
BEGIN
    SELECT UserID, FullName, Username,
	CASE 
		WHEN Status = 1 THEN 'Active'
		ELSE 'Inactive'
	END AS Status
	FROM Users 
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Users_Update] ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Users_Update]
     @UserID INT,
     @FullName NVARCHAR(100),
     @PhoneNumber NVARCHAR(20),
     @Username NVARCHAR(50),
     @Password NVARCHAR(200),
     @Address NVARCHAR(100),
     @status BIT,
     @ImagePath NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE Users
    SET FullName = @FullName,
        PhoneNumber = @PhoneNumber,
        Username = @Username,
        Password = @Password,
        Address = @Address,
        status = @status,
        ImagePath = @ImagePath
    WHERE UserID = @UserID;
END
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Users_Update]
     @UserID INT,
 @FullName NVARCHAR(100),
 @PhoneNumber NVARCHAR(20),
 @Username NVARCHAR(20),
 @Password NVARCHAR(30),
 @Address NVARCHAR(100),
 @status BIT,
 @ImagePath NVARCHAR(MAX)

AS
BEGIN
    UPDATE Users
    SET  FullName = @FullName, @PhoneNumber = @PhoneNumber, Username = @Username, Password = @Password, Address = @Address, status = @status, ImagePath = @ImagePath
    WHERE UserID = @UserID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_VehicleCategories_AddNew]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_VehicleCategories_AddNew]
     @CategoryName NVARCHAR(20),


    @NewID INT OUTPUT

AS
BEGIN
    INSERT INTO VehicleCategories ( CategoryName)
    VALUES ( @CategoryName);


    SET @NewID = SCOPE_IDENTITY();
END
GO
/****** Object:  StoredProcedure [dbo].[SP_VehicleCategories_Delete]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_VehicleCategories_Delete]
    @CategoryID INT

AS
BEGIN
    DELETE FROM VehicleCategories WHERE CategoryID = @CategoryID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_VehicleCategories_Find]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_VehicleCategories_Find]
    @CategoryID int

AS
BEGIN
    SELECT * FROM VehicleCategories WHERE CategoryID = @CategoryID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_VehicleCategories_FindByName]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_VehicleCategories_FindByName]
    @CategoryName NVARCHAR(20)

AS
BEGIN
    SELECT * FROM VehicleCategories WHERE CategoryName = @CategoryName
END
GO
/****** Object:  StoredProcedure [dbo].[SP_VehicleCategories_GetAll]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_VehicleCategories_GetAll]

AS
BEGIN
    SELECT * FROM VehicleCategories
END
GO
/****** Object:  StoredProcedure [dbo].[SP_VehicleCategories_Update]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_VehicleCategories_Update]
     @CategoryID INT,
 @CategoryName NVARCHAR(20)

AS
BEGIN
    UPDATE VehicleCategories
    SET  CategoryName = @CategoryName
    WHERE CategoryID = @CategoryID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Vehicles_AddNew]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Vehicles_AddNew]
     @Make NVARCHAR(20),
 @Model NVARCHAR(20),
 @Year INT,
 @Milage INT,
 @FuelTypeID INT,
 @PlateNumber NVARCHAR(20),
 @VehicleCategoryID INT,
 @PricePerDay DECIMAL,
 @IsAvailable BIT,
 @ImagePath NVARCHAR(MAX),

    @NewID INT OUTPUT

AS
BEGIN
    INSERT INTO Vehicles ( Make, Model, Year, Milage, FuelTypeID, PlateNumber, VehicleCategoryID, PricePerDay, IsAvailable, ImagePath)
    VALUES ( @Make, @Model, @Year, @Milage, @FuelTypeID, @PlateNumber, @VehicleCategoryID, @PricePerDay, @IsAvailable, @ImagePath);


    SET @NewID = SCOPE_IDENTITY();
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Vehicles_Delete]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Vehicles_Delete]
    @VehicleID INT

AS
BEGIN
    DELETE FROM Vehicles WHERE VehicleID = @VehicleID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Vehicles_Find]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Vehicles_Find]
    @VehicleID int

AS
BEGIN
    SELECT * FROM Vehicles WHERE VehicleID = @VehicleID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Vehicles_FindIfAvailable]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Vehicles_FindIfAvailable]
    @VehicleID int

AS
BEGIN
    SELECT * FROM Vehicles WHERE VehicleID = @VehicleID AND IsAvailable = 1
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Vehicles_GetAll]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Vehicles_GetAll]

AS
BEGIN
    SELECT * FROM Vehicles
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Vehicles_GetAllVehicleReservationsByVehicleID]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Vehicles_GetAllVehicleReservationsByVehicleID]
	@VehicleID int
AS
BEGIN
    

	SELECT        dbo.Bookings.BookingID, dbo.Customers.Name AS Customer, dbo.Vehicles.VehicleID, dbo.Bookings.StartDate AS [Start Date], 
                         dbo.Bookings.EndDate AS [End Date], dbo.Bookings.Status, dbo.Users.Username AS [Created By]
FROM            dbo.Bookings INNER JOIN
                         dbo.Customers ON dbo.Bookings.CustomerID = dbo.Customers.CustomerID INNER JOIN
                         dbo.Vehicles ON dbo.Bookings.VehicleID = dbo.Vehicles.VehicleID INNER JOIN
                         dbo.Users ON dbo.Bookings.CreatedByUserID = dbo.Users.UserID WHERE dbo.Vehicles.VehicleID = @VehicleID


END
GO
/****** Object:  StoredProcedure [dbo].[SP_Vehicles_GetAvailableVehicles]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Vehicles_GetAvailableVehicles]

AS
BEGIN
    SELECT * FROM Vehicles WHERE IsAvailable = 1
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Vehicles_Update]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Vehicles_Update]
     @VehicleID INT,
 @Make NVARCHAR(20),
 @Model NVARCHAR(20),
 @Year INT,
 @Milage INT,
 @FuelTypeID INT,
 @PlateNumber NVARCHAR(20),
 @VehicleCategoryID INT,
 @PricePerDay DECIMAL,
 @IsAvailable BIT,
 @ImagePath NVARCHAR(MAX)

AS
BEGIN
    UPDATE Vehicles
    SET  Make = @Make, Model = @Model, Year = @Year, Milage = @Milage, FuelTypeID = @FuelTypeID, PlateNumber = @PlateNumber, VehicleCategoryID = @VehicleCategoryID, PricePerDay = @PricePerDay, IsAvailable = @IsAvailable, ImagePath = @ImagePath
    WHERE VehicleID = @VehicleID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Vehicles_UpdateAfterReturn]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Vehicles_UpdateAfterReturn]
     @VehicleID INT,
 @Milage INT,
 @IsAvailable BIT

AS
BEGIN
    UPDATE Vehicles
    SET  Milage = @Milage,
	IsAvailable = @IsAvailable
    WHERE VehicleID = @VehicleID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Vehicles_UpdateAvailability]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_Vehicles_UpdateAvailability]
     @VehicleID INT,
	 @IsAvailable BIT

AS
BEGIN
    UPDATE Vehicles
    SET  
	IsAvailable = @IsAvailable
    WHERE VehicleID = @VehicleID
END
GO
/****** Object:  StoredProcedure [dbo].[SP_viewBookings_GetAll]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[SP_viewBookings_GetAll]

AS
BEGIN
    SELECT * FROM viewBookings
END

GO
/****** Object:  StoredProcedure [dbo].[SP_viewBookings_GetAllByCustomer]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_viewBookings_GetAllByCustomer]
	@Customer NVARCHAR(200)
AS
BEGIN
    SELECT * FROM viewBookings Where Customer = @Customer
END
GO
/****** Object:  StoredProcedure [dbo].[SP_viewVehicles_GetAll]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_viewVehicles_GetAll]

AS
BEGIN
    SELECT * FROM viewVehicles
END


			
GO
/****** Object:  StoredProcedure [dbo].[SP_viewVehicles_GetAllAvailable]    Script Date: 12/20/2026 1:52:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[SP_viewVehicles_GetAllAvailable]

AS
BEGIN
    SELECT * FROM viewVehicles WHERE IsAvailable = 'YES'
END
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Ongoing - Completed' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Bookings', @level2type=N'COLUMN',@level2name=N'Status'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'1 = male, 2 = female' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Customers', @level2type=N'COLUMN',@level2name=N'Gender'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Completed, On Process' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Maintenances', @level2type=N'COLUMN',@level2name=N'Status'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_DiagramPane1', @value=N'[0E232FF0-B466-11cf-A24F-00AA00A3EFFF, 1.00]
Begin DesignProperties = 
   Begin PaneConfigurations = 
      Begin PaneConfiguration = 0
         NumPanes = 4
         Configuration = "(H (1[40] 4[20] 2[20] 3) )"
      End
      Begin PaneConfiguration = 1
         NumPanes = 3
         Configuration = "(H (1 [50] 4 [25] 3))"
      End
      Begin PaneConfiguration = 2
         NumPanes = 3
         Configuration = "(H (1 [50] 2 [25] 3))"
      End
      Begin PaneConfiguration = 3
         NumPanes = 3
         Configuration = "(H (4 [30] 2 [40] 3))"
      End
      Begin PaneConfiguration = 4
         NumPanes = 2
         Configuration = "(H (1 [56] 3))"
      End
      Begin PaneConfiguration = 5
         NumPanes = 2
         Configuration = "(H (2 [66] 3))"
      End
      Begin PaneConfiguration = 6
         NumPanes = 2
         Configuration = "(H (4 [50] 3))"
      End
      Begin PaneConfiguration = 7
         NumPanes = 1
         Configuration = "(V (3))"
      End
      Begin PaneConfiguration = 8
         NumPanes = 3
         Configuration = "(H (1[56] 4[18] 2) )"
      End
      Begin PaneConfiguration = 9
         NumPanes = 2
         Configuration = "(H (1 [75] 4))"
      End
      Begin PaneConfiguration = 10
         NumPanes = 2
         Configuration = "(H (1[66] 2) )"
      End
      Begin PaneConfiguration = 11
         NumPanes = 2
         Configuration = "(H (4 [60] 2))"
      End
      Begin PaneConfiguration = 12
         NumPanes = 1
         Configuration = "(H (1) )"
      End
      Begin PaneConfiguration = 13
         NumPanes = 1
         Configuration = "(V (4))"
      End
      Begin PaneConfiguration = 14
         NumPanes = 1
         Configuration = "(V (2))"
      End
      ActivePaneConfig = 0
   End
   Begin DiagramPane = 
      Begin Origin = 
         Top = 0
         Left = 0
      End
      Begin Tables = 
         Begin Table = "Bookings"
            Begin Extent = 
               Top = 6
               Left = 38
               Bottom = 136
               Right = 247
            End
            DisplayFlags = 280
            TopColumn = 9
         End
         Begin Table = "Customers"
            Begin Extent = 
               Top = 6
               Left = 285
               Bottom = 136
               Right = 457
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "Vehicles"
            Begin Extent = 
               Top = 138
               Left = 38
               Bottom = 268
               Right = 224
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "Users"
            Begin Extent = 
               Top = 138
               Left = 262
               Bottom = 268
               Right = 432
            End
            DisplayFlags = 280
            TopColumn = 0
         End
      End
   End
   Begin SQLPane = 
   End
   Begin DataPane = 
      Begin ParameterDefaults = ""
      End
   End
   Begin CriteriaPane = 
      Begin ColumnWidths = 11
         Column = 1440
         Alias = 900
         Table = 1170
         Output = 720
         Append = 1400
         NewValue = 1170
         SortType = 1350
         SortOrder = 1410
         GroupBy = 1350
         Filter = 1350
         Or = 1350
         Or = 1350
         Or = 1350
      End
   End
End
' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'VIEW',@level1name=N'viewBookings'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_DiagramPaneCount', @value=1 , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'VIEW',@level1name=N'viewBookings'
GO
USE [master]
GO
ALTER DATABASE [VehicleRentalDB] SET  READ_WRITE 
GO

/****** Indexes used by the application queries ******/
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

/****** Triggers on dbo.Bookings ******/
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
