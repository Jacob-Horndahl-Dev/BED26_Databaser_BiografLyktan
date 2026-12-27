-- 01_create.sql -- Biograf Lyktan -- Denna query skapar databasen --


-- 01. Kontrollera så databasen inte redan finns och i så fall tar bort den och skapar en helt ny.

USE master; --Detta ställer oss i "root"/systemdatabasen som håller koll på alla databaser.
GO --GO kör queryn i en batch fram till GO så att efterföljande delar av queryn kan använda det som utförts fram till GO.

IF DB_ID(N'BiografLyktan') IS NOT NULL
BEGIN
	ALTER DATABASE BiografLyktan SET SINGLE_USER WITH ROLLBACK IMMEDIATE; -- Kopplar bort alla pågående anslutningar och transaktioner och återkallar dem.
	DROP DATABASE BiografLyktan;
END --BEGIN och END gör att all kod med flera satser ";" hänger ihop, typ som {} i c#. Annars fattar den inte hur mycket IF-satsen avser
GO

CREATE DATABASE BiografLyktan;
GO

-- 02. Databasen skapad och vi byter till den och skapar tabellerna.

USE BiografLyktan;
GO

--BEGIN TRANSACTION; -- För att se till att allt blir bra innan vi går vidare kör vi BEGIN TRANSACTION med en ROLLBACK längre ner
					-- ROLLBACK ångrar allt upp till BEGIN TRANSACTION. ROLLBACK ändras till COMMIT när allt ser bra ut.

-- Film

CREATE TABLE Movie (
Id INT IDENTITY(1,1) NOT NULL, -- Id startar på 1 och ökar med 1 för varje entitet. Primärnyckel.
Title NVARCHAR(255) NOT NULL,		-- Filmtitel
Runtime INT NOT NULL,				-- Längd i hela minuter
ContentRating NVARCHAR(50) NOT NULL,	-- Rating eller åldersgräns på filmen
TheatricalRelease DATE NOT NULL,		-- Premiärdatum YYYY-MM-DD
CONSTRAINT PK_Movie_Id PRIMARY KEY (Id)	--Väljer att skriva CONSTRAINTs på slutet så blir det inte så långa rader
);
GO

CREATE TABLE Genre (
Id INT IDENTITY(1,1) NOT NULL,
Name NVARCHAR(50) NOT NULL,
CONSTRAINT PK_Genre_Id PRIMARY KEY (Id),
CONSTRAINT UQ_Genre_Name UNIQUE (Name) -- Undviker dubletter av genres
);
GO

CREATE TABLE MovieGenre ( -- Kopplingstabell mellan Movie och Genre så en film kan ha flera genres utan att bryta mot 1NF.
MovieId INT NOT NULL,
GenreId INT NOT NULL,
CONSTRAINT PK_MovieGenre_MovieId_GenreId PRIMARY KEY (MovieId, GenreId), -- komposit och unik PK för kopplingstabellen
CONSTRAINT FK_MovieGenre_Movie FOREIGN KEY (MovieId) REFERENCES Movie(Id), -- kopplar ihop Movie med MovieGenre
CONSTRAINT FK_MovieGenre_Genre FOREIGN KEY (GenreId) REFERENCES Genre(Id)
);
GO


--Biografen

CREATE TABLE Salon (
Id INT IDENTITY(1,1) NOT NULL,
Name NVARCHAR(50) NOT NULL,
Size NVARCHAR(50) NOT NULL,
CONSTRAINT PK_Salon_Id PRIMARY KEY (Id),
CONSTRAINT UQ_Salon_Name UNIQUE (Name)
);
GO

CREATE TABLE SalonFeature (
Id INT IDENTITY(1,1) NOT NULL,
SupportedFeature NVARCHAR(50) NOT NULL,		-- tex IMAX, 3d, Digital, Analog, ljudsystem
CONSTRAINT PK_SalonFeature_Id PRIMARY KEY (Id),
CONSTRAINT UQ_SalonFeature_SupportedFeature UNIQUE (SupportedFeature)
);
GO

CREATE TABLE SalonType (	-- Kopplingstabell så att salonger kan ha flera features
SalonId INT NOT NULL,
FeatureId INT NOT NULL,
CONSTRAINT PK_SalonType_SalonId_FeatureId PRIMARY KEY (SalonId, FeatureId),
CONSTRAINT FK_SalonType_SalonId FOREIGN KEY (SalonId) REFERENCES Salon(Id),
CONSTRAINT FK_SalonType_FeatureId FOREIGN KEY (FeatureId) REFERENCES SalonFeature(Id)
);
GO

CREATE TABLE Seat (
Id INT IDENTITY(1,1) NOT NULL,
SalonId INT NOT NULL,
SeatNumber INT NOT NULL, -- Seat och Row är tydligen lika keywords som man bör undvika.
RowNumber INT NOT NULL,
Type NVARCHAR(50),	-- tex Funktionsanpassad eller plusplats med extra benutrymme
CONSTRAINT PK_Seat_Id PRIMARY KEY (Id),
CONSTRAINT FK_Seat_SalonId FOREIGN KEY (SalonId) REFERENCES Salon(Id),
CONSTRAINT UQ_Seat_SalonId_SeatNumber_RowNumber UNIQUE (SalonId, SeatNumber, RowNumber) -- gör så att det inte går att lägga in två platser med samma rad och nummer i en salong
);
GO

--CREATE VIEW vw_SalonCapacity -- View - en sparad select som är användbar i vårt fall! -- Bättre att använda i query filen.
--AS
--SELECT sn.Id AS [SalonId], sn.Name AS [Salon name], COUNT(st.Id) AS [Total capacity]
--FROM Salon AS sn
--LEFT JOIN Seat st ON sn.Id = st.SalonId
--GROUP BY sn.Id, sn.Name;
--GO

-- Skapa anställd på biografen

CREATE TABLE Staff (
Id INT IDENTITY(1,1) NOT NULL,
FirstName NVARCHAR(100) NOT NULL,
LastName NVARCHAR(100) NOT NULL,
UserName NVARCHAR(100) NOT NULL,
HashSalt VARBINARY(16) NOT NULL, -- beroende på om saltet sparas ihop med lösenhash i bcrypt eller Argon2
PasswordHash VARBINARY(32) NOT NULL,
AccountCreated DATE NOT NULL CONSTRAINT DF_Staff_AccountCreated DEFAULT (CAST(GETDATE() AS DATE)), -- sätter datumet när kontot skapas
CONSTRAINT PK_Staff_Id PRIMARY KEY (Id),
CONSTRAINT UQ_Staff_UserName UNIQUE (UserName)
);
GO

-- Visning

CREATE TABLE Screening (
Id INT IDENTITY(1,1) NOT NULL,
MovieId INT NOT NULL,
SalonId INT NOT NULL,
Format NVARCHAR(50),
StartTime DATETIME2(0) NOT NULL, -- (0) ger klocklaget med hela sekunder i precision
EndTime DATETIME2(0) NOT NULL,
Price DECIMAL(10,2) NOT NULL, -- Backend lägger in biljetter med rätt pris
StaffId INT NOT NULL,				-- Vilket personalkonto som bokat in visningen
CONSTRAINT PK_Screening PRIMARY KEY (Id),
CONSTRAINT FK_Screening_MovieId FOREIGN KEY (MovieId) REFERENCES Movie(Id),
CONSTRAINT FK_Screening_SalonId FOREIGN KEY (SalonId) REFERENCES Salon(Id),
CONSTRAINT UQ_Screening_SalonId_StartTime UNIQUE (SalonId, StartTime),
CONSTRAINT CK_Screening_Price CHECK (Price >= 0),
CONSTRAINT FK_Screening_StaffId FOREIGN KEY (StaffId) REFERENCES Staff(Id)
);
GO

-- Kundkonto

CREATE TABLE Customer (
Id INT IDENTITY(1,1) NOT NULL,
FirstName NVARCHAR(100) NOT NULL,
LastName NVARCHAR(100) NOT NULL,
Email NVARCHAR(255) NOT NULL,
HashSalt VARBINARY(16) NOT NULL,
PasswordHash VARBINARY(32) NOT NULL,
JoinDate DATE NOT NULL CONSTRAINT DF_Customer_JoinDate DEFAULT (CAST(GETDATE() AS DATE)), -- sätter datumet när kunden skapas -- behövs inte men kan vara bra att ha
BonusPoints INT NOT NULL CONSTRAINT DF_Customer_BonusPoints DEFAULT (0), -- bonuspoäng
PostalCode VARCHAR(6) NOT NULL,		-- behövs inte men kan vara bra att ha
DateOfBirth DATE NOT NULL,			-- behövs inte men kan vara bra att ha
MarketingConsent BIT NOT NULL CONSTRAINT DF_Customer_MarketingConsent DEFAULT (0), --default nej på nyhetsbrev		-- nyhetsbrev etc
CONSTRAINT PK_Customer_Id PRIMARY KEY (Id),
CONSTRAINT UQ_Customer_Email UNIQUE (Email),
CONSTRAINT CK_Customer_PostalCode CHECK (PostalCode LIKE '[0-9][0-9][0-9] [0-9][0-9]') -- kontrollerar att postnumren har formatet '555 44'
);
GO

-- Biljett

CREATE TABLE Ticket (
Id INT IDENTITY(1,1) NOT NULL,
PublicGuid UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_Ticket_PublicGuid DEFAULT (NEWSEQUENTIALID()),
ScreeningId INT NOT NULL,
SeatId INT NOT NULL,
Type NVARCHAR(50) NOT NULL CONSTRAINT DF_Ticket_Type DEFAULT (N'Standard'), --Pensionärsbiljett, företagsbiljett, barnbiljett - 'Stolplus' är i Seat och IMAX i screening
Status NVARCHAR(50) NOT NULL CONSTRAINT DF_Ticket_Status DEFAULT (N'Active'), -- så att biljetten kan avbokas och ny kund köpa samma plats
CONSTRAINT PK_Ticket_Id PRIMARY KEY (Id),
CONSTRAINT FK_Ticket_ScreeningId FOREIGN KEY (ScreeningId) REFERENCES Screening(Id),
CONSTRAINT FK_Ticket_SeatId FOREIGN KEY (SeatId) REFERENCES Seat(Id),
--CONSTRAINT UQ_Ticket_ScreeningId_SeatId UNIQUE (ScreeningId, SeatId), -- Denna UQ blockerade avbokade biljetter från att säljas igen.
CONSTRAINT CK_Ticket_Status CHECK (Status IN (N'Active', N'Void'))
);
GO

CREATE UNIQUE INDEX UX_Ticket_ScreeningId_SeatId_Active -- Det går inte att ha WHERE satser i CONSTRAINTS, så denna fick skapas som ett unikt index istället.
ON Ticket (ScreeningId, SeatId)
WHERE Status = N'Active'; --Dubletter av aktiva biljetter tillåts inte
GO

CREATE TABLE Reservation (
Id INT IDENTITY(1,1) NOT NULL,
CustomerId INT NOT NULL,
PointsUsed INT NOT NULL CONSTRAINT DF_Reservation_PointsUsed DEFAULT (0),
Total DECIMAL(10,2) NOT NULL,
PaymentMethod NVARCHAR(50) NOT NULL CONSTRAINT DF_Reservation_PaymentMethod DEFAULT (N'Counter'),
PaymentStatus NVARCHAR(50) NOT NULL CONSTRAINT DF_Reservation_PaymentStatus DEFAULT (N'Pending'),
ReservationDate DATETIME2 NOT NULL CONSTRAINT DF_Reservation_ReservationDate DEFAULT (SYSDATETIME()), -- enklare att skriva än att casta datetime2
PaymentDate DATETIME2 NULL,
CONSTRAINT PK_Reservation_Id PRIMARY KEY (Id),
CONSTRAINT FK_Reservation_CustomerId FOREIGN KEY (CustomerId) REFERENCES Customer(Id),
CONSTRAINT CK_Reservation_Total CHECK (Total >= 0),
CONSTRAINT CK_Reservation_PaymentMethod
CHECK (PaymentMethod = N'Counter'
OR PaymentMethod = N'Pre-paid'),
CONSTRAINT CK_Reservation_PaymentStatus
CHECK (PaymentStatus = N'Pending'
OR PaymentStatus = N'Paid'
OR PaymentStatus = N'Refunded'
OR PaymentStatus = N'Cancelled')
);
GO

CREATE TABLE ReservationItemLine (
Id INT IDENTITY(1,1) NOT NULL,
ReservationId INT NOT NULL,
TicketId INT NOT NULL,
UnitPrice DECIMAL(10,2) NOT NULL,
Amount INT NOT NULL CONSTRAINT DF_ReservationItemLine_Amount DEFAULT (1),
LineTotal AS CAST(UnitPrice * Amount AS DECIMAL(10,2)),
CONSTRAINT PK_ReservationItemLine_Id PRIMARY KEY (Id),
CONSTRAINT FK_ReservationItemLine_ReservationId FOREIGN KEY (ReservationId) REFERENCES Reservation(Id),
CONSTRAINT FK_ReservationItemLine_TicketId FOREIGN KEY (TicketId) REFERENCES Ticket(Id),
CONSTRAINT UQ_ReservationItemLine_ReservationId_TicketId UNIQUE (ReservationId, TicketId),
CONSTRAINT CK_ReservationItemLine_UnitPrice CHECK (UnitPrice >= 0),
CONSTRAINT CK_ReservationItemLine_Amount CHECK (Amount = 1)
);
GO

CREATE TABLE Product (
Id INT IDENTITY(1,1) NOT NULL,
Price DECIMAL(10,2) NOT NULL,
Name NVARCHAR(50) NOT NULL,
CONSTRAINT PK_Product_Id PRIMARY KEY (Id),
CONSTRAINT UQ_Product_Name UNIQUE (Name),
CONSTRAINT CK_Product_Price CHECK (Price >= 0)
);
GO

CREATE TABLE ProductItemLine (
Id INT IDENTITY(1,1) NOT NULL,
ReservationId INT NOT NULL,
ProductId INT NOT NULL,
UnitPrice DECIMAL(10,2) NOT NULL,
Amount INT NOT NULL,
LineTotal AS CAST(UnitPrice * Amount AS DECIMAL(10,2)),
CONSTRAINT PK_ProductItemLine_Id PRIMARY KEY (Id),
CONSTRAINT FK_ProductItemLine_ReservationId FOREIGN KEY (ReservationId) REFERENCES Reservation(Id),
CONSTRAINT FK_ProductItemLine_ProductId FOREIGN KEY (ProductId) REFERENCES Product(Id),
CONSTRAINT UQ_ProductItemLine_ReservationId_ProductId UNIQUE (ReservationId, ProductId),
CONSTRAINT CK_ProductItemLine_UnitPrice CHECK (UnitPrice >= 0),
CONSTRAINT CK_ProductItemLine_Amount CHECK (Amount > 0)
);
GO



--ROLLBACK;
--COMMIT;