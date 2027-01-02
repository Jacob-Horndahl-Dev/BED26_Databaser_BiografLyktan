-- 04_security.sql -- Biograf Lyktan -- Denna query skapar ett databaslogin och en användare.

USE master;
GO

--:setvar AppPassword "<InjiceratLösenord>" --Variabel för lösenordet som i en verklig db injiceras via sqlcmd och secret vault.
CREATE LOGIN BiografLyktan_StaffAppLogin
WITH    PASSWORD = N'$(AppPassword)',
        DEFAULT_DATABASE = BiografLyktan,
        CHECK_POLICY = ON;
GO

USE BiografLyktan;
GO

CREATE USER BiografLyktan_StaffAppUser FOR LOGIN BiografLyktan_StaffAppLogin;
GO

CREATE ROLE r_StaffApi;
GO

ALTER ROLE r_StaffApi ADD MEMBER BiografLyktan_StaffAppUser;
GO

-- SELECT
GRANT SELECT ON SCHEMA::dbo TO r_StaffApi;
DENY SELECT (HashSalt, PasswordHash) ON Customer TO r_StaffApi;
DENY SELECT (HashSalt, PasswordHash) ON Staff TO r_StaffApi;

-- INSERT, UPDATE
GRANT INSERT, UPDATE ON Genre TO r_StaffApi;
GRANT INSERT, UPDATE ON Movie TO r_StaffApi;
GRANT INSERT, UPDATE ON MovieGenre TO r_StaffApi;
GRANT INSERT, UPDATE ON Screening TO r_StaffApi;
GRANT INSERT, UPDATE ON Ticket TO r_StaffApi;
GRANT INSERT, UPDATE ON Customer TO r_StaffApi;
GRANT INSERT, UPDATE ON Reservation TO r_StaffApi;
GRANT INSERT, UPDATE ON Product TO r_StaffApi;
GRANT INSERT, UPDATE ON ReservationItemLine TO r_StaffApi;
GRANT INSERT, UPDATE ON ProductItemLine TO r_StaffApi;
DENY UPDATE (HashSalt, PasswordHash) ON Customer TO r_StaffApi;
DENY UPDATE (HashSalt, PasswordHash) ON Staff TO r_StaffApi;

-- ALTER
DENY ALTER ON SCHEMA::dbo TO r_StaffApi;

-- DELETE
GRANT DELETE ON Movie TO r_StaffApi;
GRANT DELETE ON Genre TO r_StaffApi;
GRANT DELETE ON MovieGenre TO r_StaffApi;
GRANT DELETE ON Screening TO r_StaffApi;
GRANT DELETE ON Product TO r_StaffApi;
DENY DELETE ON Staff TO r_StaffApi;
DENY DELETE ON Salon TO r_StaffApi;
DENY DELETE ON SalonType TO r_StaffApi;
DENY DELETE ON SalonFeature TO r_StaffApi;
DENY DELETE ON Seat TO r_StaffApi;
DENY DELETE ON Customer TO r_StaffApi;
DENY DELETE ON Reservation TO r_StaffApi;
DENY DELETE ON Ticket TO r_StaffApi;
DENY DELETE ON ReservationItemLine TO r_StaffApi;
DENY DELETE ON ProductItemLine TO r_StaffApi;
GO