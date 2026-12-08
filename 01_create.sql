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

BEGIN TRANSACTION; -- För att se till att allt blir bra innan vi går vidare kör vi BEGIN TRANSACTION med en ROLLBACK längre ner
					-- ROLLBACK ångrar allt upp till BEGIN TRANSACTION. ROLLBACK ändras till COMMIT när allt ser bra ut.

-- Film

CREATE TABLE Movie (
Id INT IDENTITY(1,1) NOT NULL, -- Id startar på 1 och ökar med 1 för varje entitet. Primärnyckel.
Title NVARCHAR(255) NOT NULL,		-- Filmtitel
Runtime INT NOT NULL,				-- Längd i hela minuter
ContentRating NVARCHAR(50) NOT NULL,	-- Rating eller åldersgräns på filmen
TheatricalRelease DATE NOT NULL,		-- Premiärdatum YYYY-MM-DD
CONSTRAINT PK_Movie PRIMARY KEY (Id)	--Väljer att skriva CONSTRAINTs på slutet så blir det inte så långa rader
);
GO
--SELECT * FROM Movie;

CREATE TABLE Genre (
Id INT IDENTITY(1,1) NOT NULL,
Name NVARCHAR(50) NOT NULL,
CONSTRAINT PK_Genre PRIMARY KEY (Id),
CONSTRAINT UQ_Genre_Name UNIQUE (Name) -- Undviker dubletter av genres
);
GO
--SELECT * FROM Genre;

CREATE TABLE MovieGenre ( -- Kopplingstabell mellan Movie och Genre så en film kan ha flera genres utan att bryta mot 1NF.
MovieId INT NOT NULL,
GenreId INT NOT NULL,
CONSTRAINT PK_MovieGenre PRIMARY KEY (MovieId, GenreId), -- komposit och unik PK för kopplingstabellen
CONSTRAINT FK_MovieGenre_Movie FOREIGN KEY (MovieId) REFERENCES Movie(Id), -- kopplar ihop Movie med MovieGenre
CONSTRAINT FK_MovieGenre_Genre FOREIGN KEY (GenreId) REFERENCES Genre(Id)
);
GO
--SELECT * FROM MovieGenre;


--Biografen

CREATE TABLE Salon (
Id INT IDENTITY(1,1) NOT NULL,
Name NVARCHAR(50) NOT NULL,
Size NVARCHAR(50) NOT NULL,
--TotalCapacity -- denna view kan skapas här (refererar till Seat) men lägger den efter den tabellen finns.
CONSTRAINT PK_Salon PRIMARY KEY (Id),
CONSTRAINT UQ_Salon_Name UNIQUE (Name)
);
GO

CREATE TABLE SalonFeature (
Id INT IDENTITY(1,1) NOT NULL,
SupportedFeature NVARCHAR(50) NOT NULL,		-- tex IMAX, 3d, Digital, Analog, ljudsystem
CONSTRAINT PK_SalonFeature PRIMARY KEY (Id),
CONSTRAINT UQ_SalonFeature_SupportedFeature UNIQUE (SupportedFeature)
);
GO

CREATE TABLE SalonType (	-- Kopplingstabell så att salonger kan ha flera features
SalonId INT NOT NULL,
FeatureId INT NOT NULL,
CONSTRAINT PK_SalonType PRIMARY KEY (SalonId, FeatureId),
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
CONSTRAINT PK_Seat PRIMARY KEY (Id),
CONSTRAINT FK_Seat_SalonId FOREIGN KEY (SalonId) REFERENCES Salon(Id),
CONSTRAINT UQ_Seat_SalonId_SeatNumber_RowNumber UNIQUE (SalonId, SeatNumber, RowNumber) -- gör så att det inte går att lägga in två platser med samma rad och nummer i en salong
);
GO




ROLLBACK;
--COMMIT;