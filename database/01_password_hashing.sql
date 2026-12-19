/*
    VehicleRentalDB - password hashing migration

    The application now stores user passwords as PBKDF2 hashes in the form

        PBKDF2$SHA256$<iterations>$<salt>$<hash>

    which needs more room than the original column. Run this script once
    against VehicleRentalDB before signing in with the new build.

    Existing rows are not changed here. A row that still holds a plain-text
    password keeps working: the application verifies it once and rewrites it
    as a hash on the next successful sign-in.

    The script is safe to run more than once.
*/

IF OBJECT_ID(N'dbo.Users', N'U') IS NULL
BEGIN
    PRINT 'Table dbo.Users was not found. Select VehicleRentalDB and run the script again.';
END
ELSE IF COL_LENGTH('dbo.Users', 'Password') IS NULL
BEGIN
    PRINT 'Column dbo.Users.Password was not found. Nothing was changed.';
END
ELSE IF COL_LENGTH('dbo.Users', 'Password') < 400
BEGIN
    DECLARE @Nullable bit =
        (SELECT is_nullable FROM sys.columns
         WHERE object_id = OBJECT_ID(N'dbo.Users') AND name = N'Password');

    DECLARE @sql nvarchar(400) =
        N'ALTER TABLE dbo.Users ALTER COLUMN [Password] NVARCHAR(200) '
        + CASE WHEN @Nullable = 1 THEN N'NULL' ELSE N'NOT NULL' END;

    EXEC sys.sp_executesql @sql;

    PRINT 'dbo.Users.Password widened to NVARCHAR(200).';
END
ELSE
BEGIN
    PRINT 'dbo.Users.Password is already wide enough. Nothing was changed.';
END
GO
