/*
    VehicleRentalDB - remove the legacy plain text password objects

    Two objects compared the password column directly in SQL:

        dbo.FindUserByUsernameAndPassword       (table valued function)
        dbo.SP_Users_FindByUsernameAndPassword  (stored procedure)

    The application no longer calls either of them; sign-in reads the user by username
    and verifies the PBKDF2 hash in code. They are removed so that no path exists that
    compares a password inside the database, and so nobody reuses them later.

    Safe to run more than once.
*/

IF OBJECT_ID(N'dbo.FindUserByUsernameAndPassword', N'IF') IS NOT NULL
    DROP FUNCTION [dbo].[FindUserByUsernameAndPassword];
GO

IF OBJECT_ID(N'dbo.SP_Users_FindByUsernameAndPassword', N'P') IS NOT NULL
    DROP PROCEDURE [dbo].[SP_Users_FindByUsernameAndPassword];
GO
