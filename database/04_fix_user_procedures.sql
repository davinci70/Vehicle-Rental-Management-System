/*
    VehicleRentalDB - user procedure fixes

    Two problems in the procedures that create and edit a user:

    1. Their password parameter was NVARCHAR(20) and NVARCHAR(30). A PBKDF2 hash is
       about 90 characters, so the value was silently truncated and the stored account
       could never sign in again. Both parameters are now NVARCHAR(200), matching the
       column.
    2. SP_Users_Update assigned "@PhoneNumber = @PhoneNumber" inside its SET clause
       instead of "PhoneNumber = @PhoneNumber", so a phone number edited on the users
       form was never saved.

    Safe to run more than once.
*/

IF OBJECT_ID(N'dbo.SP_Users_AddNew', N'P') IS NOT NULL
    DROP PROCEDURE [dbo].[SP_Users_AddNew];
GO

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

IF OBJECT_ID(N'dbo.SP_Users_Update', N'P') IS NOT NULL
    DROP PROCEDURE [dbo].[SP_Users_Update];
GO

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
