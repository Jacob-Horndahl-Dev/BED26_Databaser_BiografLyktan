-- 02_seed.sql -- Biograf Lyktan -- Denna query fyller databasen med testdata --

USE BiografLyktan;
GO
-- 01. Filmer

INSERT INTO Movie (Title, Runtime, ContentRating, TheatricalRelease)
VALUES
    (N'The Lord of the Rings: The Fellowship of the Ring', 178, N'11 år',          '2001-12-19'),
    (N'Spirited Away',                                     125, N'7 år',           '2001-07-20'),
    (N'City of God',                                        130, N'15 år',          '2002-08-30'),
    (N'The Lord of the Rings: The Return of the King',     201, N'11 år',          '2003-12-17'),
    (N'Eternal Sunshine of the Spotless Mind',              108, N'15 år',          '2004-03-19'),
    (N'The Prestige',                                       130, N'11 år',          '2006-10-20'),
    (N'The Departed',                                       151, N'15 år',          '2006-10-06'),
    (N'The Lives of Others',                                137, N'15 år',          '2006-03-23'),
    (N'The Dark Knight',                                    152, N'15 år',          '2008-07-18'),
    (N'WALL·E',                                              98, N'7 år',           '2008-06-27'),
    (N'Inception',                                          148, N'11 år',          '2010-07-16'),
    (N'Toy Story 3',                                        103, N'Barntillåten',   '2010-06-18'),
    (N'The Intouchables',                                   112, N'11 år',          '2011-11-02'),
    (N'Django Unchained',                                   165, N'15 år',          '2012-12-25'),
    (N'Interstellar',                                       169, N'11 år',          '2014-11-07'),
    (N'Whiplash',                                           106, N'15 år',          '2014-10-10'),
    (N'Your Name',                                          107, N'7 år',           '2016-08-26'),
    (N'Parasite',                                           132, N'15 år',          '2019-05-30'),
    (N'Spider-Man: Across the Spider-Verse',                140, N'7 år',           '2023-06-02'),
    (N'Dune: Part Two',                                     166, N'15 år',          '2024-03-01');
GO

-- 02. Genres

INSERT INTO Genre (Name)
VALUES
    (N'Action'),
    (N'Adventure'),
    (N'Animation'),
    (N'Biography'),
    (N'Comedy'),
    (N'Crime'),
    (N'Drama'),
    (N'Family'),
    (N'Fantasy'),
    (N'History'),
    (N'Mystery'),
    (N'Sci-Fi'),
    (N'Thriller');
GO

-- 03. MovieGenre

INSERT INTO MovieGenre (MovieId, GenreId)
SELECT m.Id, g.Id
FROM Movie AS m
JOIN Genre AS g
    ON (m.Title = N'The Lord of the Rings: The Fellowship of the Ring' AND g.Name IN (N'Adventure', N'Fantasy'))
    OR (m.Title = N'Spirited Away'                                     AND g.Name IN (N'Animation', N'Family'))
    OR (m.Title = N'City of God'                                        AND g.Name IN (N'Crime', N'Drama'))
    OR (m.Title = N'The Lord of the Rings: The Return of the King'     AND g.Name IN (N'Adventure', N'Fantasy'))
    OR (m.Title = N'Eternal Sunshine of the Spotless Mind'              AND g.Name IN (N'Drama', N'Sci-Fi'))
    OR (m.Title = N'The Prestige'                                       AND g.Name IN (N'Drama', N'Mystery'))
    OR (m.Title = N'The Departed'                                       AND g.Name IN (N'Crime', N'Thriller'))
    OR (m.Title = N'The Lives of Others'                                AND g.Name IN (N'Drama', N'Thriller'))
    OR (m.Title = N'The Dark Knight'                                    AND g.Name IN (N'Action', N'Crime'))
    OR (m.Title = N'WALL·E'                                              AND g.Name IN (N'Animation', N'Sci-Fi', N'Comedy'))
    OR (m.Title = N'Inception'                                          AND g.Name IN (N'Action', N'Sci-Fi'))
    OR (m.Title = N'Toy Story 3'                                        AND g.Name IN (N'Animation', N'Comedy'))
    OR (m.Title = N'The Intouchables'                                   AND g.Name IN (N'Biography', N'Comedy'))
    OR (m.Title = N'Django Unchained'                                   AND g.Name IN (N'Drama', N'Crime'))
    OR (m.Title = N'Interstellar'                                       AND g.Name IN (N'Adventure', N'Sci-Fi'))
    OR (m.Title = N'Whiplash'                                           AND g.Name IN (N'Drama', N'History'))
    OR (m.Title = N'Your Name'                                          AND g.Name IN (N'Animation', N'Fantasy'))
    OR (m.Title = N'Parasite'                                           AND g.Name IN (N'Drama', N'Thriller'))
    OR (m.Title = N'Spider-Man: Across the Spider-Verse'                AND g.Name IN (N'Animation', N'Action'))
    OR (m.Title = N'Dune: Part Two'                                     AND g.Name IN (N'Action', N'Sci-Fi'));
GO

-- 04. Salon

INSERT INTO Salon (Name, Size)
VALUES
	(N'Lyktan', N'Liten'),
	(N'Fyren', N'Mellan'),
	(N'Searchlight', N'Stor');
GO

-- 05. SalonFeature

INSERT INTO SalonFeature (SupportedFeature)
VALUES
	(N'Analog'),
    (N'Digital'),
    (N'3D'),
    (N'IMAX'),
    (N'Dolby Atmos');
GO

-- 06. SalonType

INSERT INTO SalonType (SalonId, FeatureId)  -- Det var lättare att göra en join för att se var värdena tar vägen istället för en array med id-nummer.
SELECT s.Id, f.Id
FROM Salon AS s
JOIN SalonFeature AS f
    ON (s.Name = N'Lyktan'		AND f.SupportedFeature IN (N'Analog', N'Digital'))
    OR (s.Name = N'Fyren'		AND f.SupportedFeature IN (N'Digital', N'3D', N'Dolby Atmos'))
    OR (s.Name = N'Searchlight' AND f.SupportedFeature IN (N'Digital', N'3D', N'IMAX', N'Dolby Atmos'));
GO

-- 07. Seat

DECLARE @SalonLayout TABLE (                -- För att slippa mata in alla platser för hand gör vi en tillfällig tabell med CTE (common table expression)
    SalonName NVARCHAR(50) NOT NULL,
    MaxRow    INT NOT NULL,
    MaxSeat   INT NOT NULL
);

INSERT INTO @SalonLayout (SalonName, MaxRow, MaxSeat)
VALUES
    (N'Lyktan',         4,  6),   -- 24 platser
    (N'Fyren',          7,  10),  -- 70 platser
    (N'Searchlight',    10, 14);  -- 140 platser

;WITH Seats AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1
    FROM Seats
    WHERE n < 20
)
INSERT INTO Seat (SalonId, RowNumber, SeatNumber, Type)
SELECT
    s.Id,
    r.n AS RowNumber,
    st.n AS SeatNumber,
    CASE
        -- Funktionsanpassade platser längst fram till vänster
        WHEN r.n = 1 AND st.n IN (1, 2) THEN N'Funktionsanpassad'
        -- Plusplatser i de mittre raderna i mellan/stor salong
        WHEN s.Name = N'Fyren' AND r.n = 4 AND st.n BETWEEN 4 AND 7 THEN N'Plusplats'
        WHEN s.Name = N'Searchlight' AND r.n = 6 AND st.n BETWEEN 5 AND 10 THEN N'Plusplats'
        ELSE N'Standard'
    END AS Type
FROM @SalonLayout AS l
JOIN Salon AS s
    ON s.Name = l.SalonName
JOIN Seats AS r
    ON r.n <= l.MaxRow
JOIN Seats AS st
    ON st.n <= l.MaxSeat
OPTION (MAXRECURSION 100);
GO

-- 08. Staff

INSERT INTO Staff (FirstName, LastName, UserName, HashSalt, PasswordHash)
SELECT
    FirstName,
    LastName,
    UserName,
    SaltBytes AS HashSalt,
    HASHBYTES('SHA2_256', SaltBytes + CAST(DemoPassword AS VARBINARY(200))) AS PasswordHash
FROM (VALUES
    (N'Alva',   N'Lindbom',     N'AlLi',  N'TestPass1!'), --För att hashen ska bli unika hittar vi på tre demolösenord.
    (N'Liam',   N'Bergström',   N'LiBe',  N'TestPass2!'),
    (N'Birgitta',   N'Holm',    N'BiHo',  N'TestPass3!')
) AS StaffSeed(FirstName, LastName, UserName, DemoPassword)
CROSS APPLY (       --Cross apply gör att varje rad får en egen random salt
    SELECT CRYPT_GEN_RANDOM(16) AS SaltBytes
) AS SaltGen;
GO

-- 09. Screening

DECLARE @StartDate DATE = CAST(SYSDATETIME() AS DATE); --Skapar bokrningar för dagens datum och två veckor framåt med visningar kl 15 och kl 21.

;WITH Days AS (
    SELECT @StartDate AS ShowDate, 0 AS DayIdx
    UNION ALL
    SELECT DATEADD(DAY, 1, ShowDate), DayIdx + 1
    FROM Days
    WHERE DayIdx < 13 -- 14 dagar - idag och 13 dagar fram
),
Slots AS (
    SELECT CAST('15:00:00' AS TIME(0)) AS StartClock, 0 AS SlotIdx, 129.00 AS BasePrice -- Prisskillnad mellan kl 15 och 21.
    UNION ALL
    SELECT CAST('21:00:00' AS TIME(0)) AS StartClock, 1 AS SlotIdx, 149.00 AS BasePrice -- Slot 0 är kl 15 och slot 1 kl 21.
),
SalonsRanked AS (   --Rankedfunktionerna används som räknesnurror som väljer rader i databasen att använda för att skapa data.
    SELECT
        Id AS SalonId,
        Name AS SalonName,
        ROW_NUMBER() OVER (ORDER BY Id) - 1 AS SalonIdx
    FROM Salon
    WHERE Name IN (N'Lyktan', N'Fyren', N'Searchlight')
),
MoviesRanked AS (
    SELECT
        Id AS MovieId,
        Runtime,
        ROW_NUMBER() OVER (ORDER BY Id) - 1 AS MovieIdx,
        COUNT(*) OVER () AS MovieCount
    FROM Movie
    WHERE Title NOT IN (N'Parasite', N'Dune: Part Two') -- lämnas utan visningar
),
StaffRanked AS (
    SELECT
        Id AS StaffId,
        ROW_NUMBER() OVER (ORDER BY Id) - 1 AS StaffIdx,
        COUNT(*) OVER () AS StaffCount
    FROM Staff
    WHERE UserName IN (N'AlLi', N'LiBe', N'BiHo')
),
Schedule AS (
    SELECT
        CAST(DATETIMEFROMPARTS(
            YEAR(d.ShowDate), MONTH(d.ShowDate), DAY(d.ShowDate),
            DATEPART(HOUR, sl.StartClock), DATEPART(MINUTE, sl.StartClock), 0, 0
        ) AS DATETIME2(0)) AS StartTime,
        sr.SalonId,
        sr.SalonName,
        mr.MovieId,
        mr.Runtime,
        st.StaffId,
        sl.BasePrice,
        CASE
            WHEN sr.SalonName = N'Searchlight' AND sl.SlotIdx = 1 THEN N'IMAX' -- Kvällsvisningen (slot 1) i Searchlight blir IMAX
            WHEN sr.SalonName = N'Fyren'       AND sl.SlotIdx = 1 THEN N'3D' -- Kvällsvisningen i Fyren blir 3D
            ELSE N'Digital'
        END AS Format
    FROM Days AS d
    CROSS JOIN Slots AS sl
    CROSS JOIN SalonsRanked AS sr
    JOIN MoviesRanked AS mr
        ON mr.MovieIdx = ((d.DayIdx * 6) + (sl.SlotIdx * 3) + sr.SalonIdx) % mr.MovieCount --Flyttar index så det inte blir samma filmer varje dag.
    JOIN StaffRanked AS st
        ON st.StaffIdx = ((d.DayIdx + sl.SlotIdx + sr.SalonIdx) % st.StaffCount)
)
INSERT INTO Screening (MovieId, SalonId, Format, StartTime, EndTime, Price, StaffId)
SELECT
    MovieId,
    SalonId,
    Format,
    StartTime,
    DATEADD(MINUTE, Runtime + 15, StartTime) AS EndTime, --Lägger till lite tid för städ och reklam
    CASE
        WHEN Format = N'IMAX' THEN BasePrice + 40.00    -- Dyrare visningar för 3D och IMAX filmer
        WHEN Format = N'3D'   THEN BasePrice + 20.00
        ELSE BasePrice
    END AS Price,
    StaffId
FROM Schedule
ORDER BY StartTime, SalonId
OPTION (MAXRECURSION 100);
GO

-- 10 Product

INSERT INTO Product (Name, Price)
VALUES
	(N'Biomeny liten', 59),
	(N'Biomeny mellan', 99),
	(N'Biomeny stor', 129);
GO

-- 11. Customer

WITH CustomerSeed AS (      -- 15 testkunder, WITH skapar en temporär tabell. Slipper använda CROSS APPLY som i Staff där vi använde SELECT direkt.
    SELECT
        FirstName,
        LastName,
        Email,
        PostalCode,
        DateOfBirth,
        BonusPoints,
        MarketingConsent,
        DemoPassword,
        CRYPT_GEN_RANDOM(16) AS SaltBytes
    FROM (VALUES
        (N'Emma',    N'Svensson',  N'emma.svensson@example.se',  '553 11', '1996-04-12', 120, CAST(1 AS BIT), N'KundPass1!'),
        (N'Lucas',   N'Karlsson',  N'lucas.karlsson@example.se', '554 50', '1992-09-28',  40, CAST(0 AS BIT), N'KundPass2!'),
        (N'Freja',   N'Nilsson',   N'freja.nilsson@example.se',  '561 32', '2001-01-19',   0, CAST(1 AS BIT), N'KundPass3!'),
        (N'Oscar',   N'Eriksson',  N'oscar.eriksson@example.se', '553 18', '1985-07-03', 350, CAST(1 AS BIT), N'KundPass4!'),
        (N'Alice',   N'Larsson',   N'alice.larsson@example.se',  '556 22', '1999-11-15',  100, CAST(0 AS BIT), N'KundPass5!'),
        (N'Hugo',    N'Olsson',    N'hugo.olsson@example.se',    '554 41', '1978-02-24', 1550, CAST(1 AS BIT), N'KundPass6!'),
        (N'Astrid',  N'Persson',   N'astrid.persson@example.se', '564 31', '2004-06-08',  20, CAST(0 AS BIT), N'KundPass7!'),
        (N'Liam',    N'Johansson', N'liam.johansson@example.se', '553 35', '1994-12-30', 160, CAST(1 AS BIT), N'KundPass8!'),
        (N'Saga',    N'Gustafsson',N'saga.gustafsson@example.se','552 60', '1989-03-17',  50, CAST(0 AS BIT), N'KundPass9!'),
        (N'Noah',    N'Pettersson',N'noah.pettersson@example.se','561 45', '2007-10-05',   0, CAST(0 AS BIT), N'KundPass10!'),
        (N'Klara',   N'Jonsson',   N'klara.jonsson@example.se',  '554 62', '1961-05-21', 1620, CAST(1 AS BIT), N'KundPass11!'),
        (N'Viktor',  N'Bengtsson', N'viktor.bengtsson@example.se','553 40','2006-08-14', 210, CAST(0 AS BIT), N'KundPass12!'),
        (N'Ella',    N'Jansson',   N'ella.jansson@example.se',   '556 15', '1998-01-27',  100, CAST(1 AS BIT), N'KundPass13!'),
        (N'Oliver',  N'Lindberg',  N'oliver.lindberg@example.se','563 32', '2005-11-09', 550, CAST(0 AS BIT), N'KundPass14!'),
        (N'Wilma',   N'Bergqvist', N'wilma.bergqvist@example.se','554 33', '2002-07-22',  30, CAST(1 AS BIT), N'KundPass15!')
    ) AS Seed(FirstName, LastName, Email, PostalCode, DateOfBirth, BonusPoints, MarketingConsent, DemoPassword)
)
INSERT INTO Customer (
    FirstName, LastName, Email, HashSalt, PasswordHash,
    BonusPoints, PostalCode, DateOfBirth, MarketingConsent
)
SELECT
    FirstName,
    LastName,
    Email,
    SaltBytes AS HashSalt,
    HASHBYTES('SHA2_256', SaltBytes + CAST(DemoPassword AS VARBINARY(200))) AS PasswordHash,
    BonusPoints,
    PostalCode,
    DateOfBirth,
    MarketingConsent
FROM CustomerSeed;
GO

-- 12. Reservation

DECLARE @StartDate DATETIME2 = CAST(CAST(SYSDATETIME() AS DATE) AS DATETIME2);

CREATE TABLE #ResMap (Id INT NOT NULL);                                         -- # skapar en lokal temporär tabell så vi kan använda resultat från flera CTE utan att det försvinner mellan satserna

;WITH Screenings AS (
    SELECT sc.Id AS ScreeningId, sc.SalonId, sc.Price AS BasePrice,
           ROW_NUMBER() OVER (ORDER BY sc.Id) AS rn, COUNT(*) OVER () AS cnt
    FROM Screening AS sc
),
Customers AS (
    SELECT c.Id AS CustomerId, c.BonusPoints,
           ROW_NUMBER() OVER (ORDER BY c.Id) AS rn, COUNT(*) OVER () AS cnt
    FROM Customer AS c
),
CustomerPick AS (       -- Skapar en viktad lista med 36 platser så att kunder får olika många bokningar
    SELECT
        n.n AS BookingNr,
        CASE n.n
            WHEN 1  THEN 1  WHEN 2  THEN 1  WHEN 3  THEN 1  WHEN 4  THEN 1  WHEN 5  THEN 1
            WHEN 6  THEN 2  WHEN 7  THEN 2  WHEN 8  THEN 2  WHEN 9  THEN 2
            WHEN 10 THEN 3  WHEN 11 THEN 3  WHEN 12 THEN 3  WHEN 13 THEN 3
            WHEN 14 THEN 4  WHEN 15 THEN 4  WHEN 16 THEN 4
            ELSE ((n.n - 17) % 11) + 5
        END AS CustRn
    FROM (SELECT TOP (36) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n FROM sys.all_objects) AS n
),
BookingPlan AS (        -- Sätter ihop kompletta reservationer
    SELECT
        cp.BookingNr,
        c.CustomerId,
        CASE WHEN cp.BookingNr IN (2, 7, 12, 18, 25, 31) AND c.BonusPoints >= 50 THEN 50 ELSE 0 END AS PointsUsed,                      -- Några kunder använder bonuspoäng
        CASE WHEN cp.BookingNr IN (4, 15) THEN N'Cancelled' WHEN cp.BookingNr = 33 THEN N'Pending' ELSE N'Paid' END AS PaymentStatus,   -- Några cancellerade reservationer och pending payment
        CASE WHEN cp.BookingNr % 2 = 0 THEN N'Pre-paid' ELSE N'Counter' END AS PaymentMethod,                                           -- Varannan bokning förbetald
        DATEADD(                                                                                                                        -- Sprider ut tiden för bokningarna
            MINUTE,
            ((cp.BookingNr - 1) * 540) % (14 * 24 * 60),
            @StartDate
        ) AS ResDate
    FROM CustomerPick AS cp
    JOIN Customers AS c ON c.rn = ((cp.CustRn - 1) % c.cnt) + 1
)
INSERT INTO Reservation (CustomerId, PointsUsed, Total, PaymentMethod, PaymentStatus, ReservationDate, PaymentDate) -- Nu sätter vi in all temporär data vi skapat ovan.
OUTPUT inserted.Id INTO #ResMap(Id)                                                                                 -- och sparar reservation Id i lista så vi kan lägga in i tickets och reservation item lines
SELECT
    CustomerId, PointsUsed, 0.00, PaymentMethod, PaymentStatus, ResDate,
    CASE WHEN PaymentStatus = N'Paid' THEN DATEADD(MINUTE, 15, ResDate) END
FROM BookingPlan;

CREATE TABLE #TicketLines (row_num INT IDENTITY(1,1), ReservationId INT, UnitPrice DECIMAL(10,2));

;WITH ResRanked AS (
    SELECT Id AS ReservationId, ROW_NUMBER() OVER (ORDER BY Id) AS rn FROM #ResMap
),
Screenings AS (
    SELECT sc.Id AS ScreeningId, sc.SalonId, sc.Price AS BasePrice,
           ROW_NUMBER() OVER (ORDER BY sc.Id) AS rn, COUNT(*) OVER () AS cnt
    FROM Screening AS sc
),
TicketSlots AS ( -- Räknar ut pris och platser för att lägga in i Ticket
    SELECT
        rr.ReservationId, sc.ScreeningId, seat.Id AS SeatId,
        CASE WHEN seat.Type = N'Plusplats' THEN sc.BasePrice + 25.00 ELSE sc.BasePrice END AS UnitPrice
    FROM ResRanked AS rr
    JOIN Screenings AS sc ON sc.rn = (((rr.rn - 1) * 2) % sc.cnt) + 1
    JOIN (VALUES (1), (2), (3)) AS t(num)
        ON t.num <= CASE WHEN rr.rn IN (5, 16, 27) THEN 1 WHEN rr.rn IN (8, 22) THEN 3 ELSE 2 END
    CROSS APPLY (
        SELECT s.Id, s.Type, ROW_NUMBER() OVER (ORDER BY s.RowNumber, s.SeatNumber) AS s_rn
        FROM Seat AS s WHERE s.SalonId = sc.SalonId
    ) AS seat
    WHERE seat.s_rn = ((rr.rn * 3) + t.num) % (SELECT COUNT(*) FROM Seat s2 WHERE s2.SalonId = sc.SalonId) + 1
)
INSERT INTO Ticket (ScreeningId, SeatId, Type, Status) -- Lägger in biljetterna i Ticket
OUTPUT inserted.Id, inserted.ScreeningId, inserted.SeatId
SELECT ScreeningId, SeatId, N'Standard', N'Active' FROM TicketSlots;

INSERT INTO #TicketLines (ReservationId, UnitPrice) -- Räknar ut data för att lägga in i ReservationItemLine
SELECT rr.Id,
       CASE WHEN seat.Type = N'Plusplats' THEN sc.Price + 25.00 ELSE sc.Price END -- finns några dyrare platser i varje salong
FROM (SELECT Id, ROW_NUMBER() OVER (ORDER BY Id) AS rn FROM #ResMap) AS rr
JOIN (SELECT Id, SalonId, Price, ROW_NUMBER() OVER (ORDER BY Id) AS rn, COUNT(*) OVER () AS cnt FROM Screening) AS sc
    ON sc.rn = (((rr.rn - 1) * 2) % sc.cnt) + 1
JOIN (VALUES (1), (2), (3)) AS t(num)
    ON t.num <= CASE WHEN rr.rn IN (5, 16, 27) THEN 1 WHEN rr.rn IN (8, 22) THEN 3 ELSE 2 END
CROSS APPLY (
    SELECT s.Type, ROW_NUMBER() OVER (ORDER BY s.RowNumber, s.SeatNumber) AS s_rn
    FROM Seat AS s WHERE s.SalonId = sc.SalonId
) AS seat
WHERE seat.s_rn = ((rr.rn * 3) + t.num) % (SELECT COUNT(*) FROM Seat s2 WHERE s2.SalonId = sc.SalonId) + 1;

;WITH T AS (
    SELECT Id AS TicketId, ROW_NUMBER() OVER (ORDER BY Id) AS rn
    FROM Ticket
    WHERE Id > ISNULL((SELECT MAX(TicketId) FROM ReservationItemLine), 0)
)
INSERT INTO ReservationItemLine (ReservationId, TicketId, UnitPrice, Amount) -- Lägger in Ticket datan i ReservationItemLine
SELECT tl.ReservationId, t.TicketId, tl.UnitPrice, 1
FROM #TicketLines AS tl
JOIN T AS t ON t.rn = tl.row_num;

INSERT INTO ProductItemLine (ReservationId, ProductId, UnitPrice, Amount) -- Några kunder köper biomenyer i förväg
SELECT
    mr.Id, p.Id, p.Price, 1
FROM (SELECT Id, ROW_NUMBER() OVER (ORDER BY Id) AS rn FROM #ResMap) AS mr
JOIN Product AS p
    ON p.Name = CASE ((mr.rn / 5) % 3)
                    WHEN 0 THEN N'Biomeny liten'
                    WHEN 1 THEN N'Biomeny mellan'
                    ELSE N'Biomeny stor'
                END
WHERE mr.rn % 5 = 0;

-- Lägger in avbokad biljett (Void) + återköp av samma plats
DECLARE @OrigTicketId INT, @OrigReservationId INT, @ScreeningId INT, @SeatId INT, @UnitPrice DECIMAL(10,2),
        @NewCustomerId INT, @NewResId INT, @NewTicketId INT;

SELECT TOP (1)
    @OrigTicketId = t.Id, @OrigReservationId = ril.ReservationId, @ScreeningId = t.ScreeningId,
    @SeatId = t.SeatId, @UnitPrice = ril.UnitPrice
FROM Ticket AS t
JOIN ReservationItemLine AS ril ON ril.TicketId = t.Id
WHERE t.Status = N'Active'
ORDER BY t.Id DESC;

SELECT TOP (1) @NewCustomerId = Id FROM Customer ORDER BY Id DESC;

UPDATE Ticket SET Status = N'Void' WHERE Id = @OrigTicketId;
UPDATE Reservation SET PaymentStatus = N'Cancelled' WHERE Id = @OrigReservationId;
UPDATE t -- Synkar reservationer med void biljetter
SET Status = N'Void'
FROM Ticket AS t
JOIN ReservationItemLine AS ril ON ril.TicketId = t.Id
JOIN Reservation AS r ON r.Id = ril.ReservationId
WHERE r.PaymentStatus = N'Cancelled'
  AND t.Status = N'Active';

INSERT INTO Reservation (CustomerId, PointsUsed, Total, PaymentMethod, PaymentStatus, ReservationDate, PaymentDate)
VALUES (@NewCustomerId, 0, @UnitPrice, N'Pre-paid', N'Paid', DATEADD(HOUR, 2, @StartDate), DATEADD(HOUR, 2, @StartDate));
SET @NewResId = SCOPE_IDENTITY();

INSERT INTO Ticket (ScreeningId, SeatId, Type, Status)
VALUES (@ScreeningId, @SeatId, N'Standard', N'Active');
SET @NewTicketId = SCOPE_IDENTITY();

INSERT INTO ReservationItemLine (ReservationId, TicketId, UnitPrice, Amount)
VALUES (@NewResId, @NewTicketId, @UnitPrice, 1);

UPDATE r
SET Total = CASE
    WHEN (
        ISNULL((SELECT SUM(LineTotal) FROM ReservationItemLine WHERE ReservationId = r.Id), 0)
      + ISNULL((SELECT SUM(LineTotal) FROM ProductItemLine     WHERE ReservationId = r.Id), 0)
      - CAST(r.PointsUsed AS DECIMAL(10,2))
    ) < 0 THEN 0
    ELSE (
        ISNULL((SELECT SUM(LineTotal) FROM ReservationItemLine WHERE ReservationId = r.Id), 0)
      + ISNULL((SELECT SUM(LineTotal) FROM ProductItemLine     WHERE ReservationId = r.Id), 0)
      - CAST(r.PointsUsed AS DECIMAL(10,2))
    )
END
FROM Reservation AS r;


DROP TABLE #ResMap;
DROP TABLE #TicketLines;
GO